// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>A record as its entries are written, before all of them are bound: the tree of its data description entries, in which
/// data-name-2 and data-name-3 of a RENAMES clause are identified ("names of elementary items or groups of elementary items in the same
/// record", §2023:13.18.45.3 SR4) and the area from the one through the other is measured, for a constant entry's length phrase that measures
/// the level-66 item (§2023:13.10.4 GR5, GR6) while the record is still being described.
/// <para><b>What the length depends on.</b> §2023:13.10.3 SR4 forbids a length that is "dependent, directly or indirectly, upon the value of
/// constant-name-1", so an entry is described ahead only when the area needs its size: the storage before data-name-2 and the storage through
/// data-name-3 are each a sequence of elementary items, and what the two sequences share is outside the area. An entry the area does not need
/// may depend on the constant. An item that redefines another begins where that one does (§2023:13.18.44.4 GR1), so a range that begins or ends
/// inside a redefinition needs the storage redefined too.</para>
/// <para><b>How it is measured.</b> The outline's items carry what the layout reads and no more, and <see cref="RenamesWindowTiler"/> measures
/// them, as it does the finished record: there is no second statement of the layout. An entry the area does not need has no size there. The
/// area then begins at a byte, as §2023:13.18.45.3 SR10 requires of it in the record.</para>
/// <para>The outline is no part of the forest: nothing refers to its items, and it reports nothing. A clause it cannot follow (an operand that
/// names no item, an area of a fractional number of bytes) is <see cref="ResolveRedefinesPass"/>'s to refuse, over the bound record.</para></summary>
internal sealed class RecordOutline
{
    private readonly DataBinder _owner;

    /// <summary>The outline's record, or the group that holds a RENAMES clause a type declaration brought (§2023:13.18.58.4 GR1).</summary>
    private readonly DataItem _root;

    /// <summary>The bound record or group <see cref="_root"/> stands for: what a file-name or a superordinate group qualifies.</summary>
    private readonly DataItem _boundRoot;

    /// <summary>The place of the entry each outline item stands for; a subordinate that a TYPE or SAME AS clause supplies has none.</summary>
    private readonly Dictionary<DataItem, DataEntryPlace> _places = new(ReferenceEqualityComparer.Instance);

    /// <summary>The open description from which the TYPE or SAME AS clause of an outline item supplies its subordinates, as written there.</summary>
    private readonly Dictionary<DataItem, DataItem> _openSources = new(ReferenceEqualityComparer.Instance);

    /// <summary>The bound item each described outline item stands for.</summary>
    private readonly Dictionary<DataItem, DataItem> _bound = new(ReferenceEqualityComparer.Instance);

    /// <summary>An entry the answer needs is being described now, so the answer depends on what that description needs: §2023:13.10.3 SR4's
    /// circle.</summary>
    internal bool DependsOnOpenEntry { get; private set; }

    /// <summary>The outline of the record whose first entry is at <paramref name="record"/>, whose walk has begun.</summary>
    internal RecordOutline(DataBinder owner, DataEntryPlace record, DataItem boundRoot)
    {
        _owner = owner;
        _boundRoot = boundRoot;
        _root = Written(record);
        LinkRedefinitions(_root);
    }

    /// <summary>The tree of the entry at <paramref name="first"/> and its subordinate entries.</summary>
    private DataItem Written(DataEntryPlace first)
    {
        var open = new Stack<DataItem>();
        for (int i = first.Index; i < first.Run.Count; i++)
        {
            var entry = first.Run[i];
            int level = DataBinder.EntryLevel(entry);
            if (i > first.Index && (DataBinder.EndsRecord(entry) || level <= open.Last().Level && level >= 1)) break;
            if (level is < 1 or 66 or 88) continue;
            var item = new DataItem
            {
                Level = level,
                CobolName = entry.dataName()?.GetText(),
                ClrName = "Outline",
                RedefinesTargetName = Clause(entry, static c => c.redefinesClause())?.dataReference()?.cobolWord()?.GetText(),
            };
            while (open.Count > 0 && open.Peek().Level >= level) open.Pop();
            if (open.Count > 0) Join(item, open.Peek());
            open.Push(item);
            _places.Add(item, first with { Index = i });
        }
        return open.Last();
    }

    /// <summary>The outline of <paramref name="group"/>, whose description is complete.</summary>
    internal RecordOutline(DataBinder owner, DataItem group)
    {
        _owner = owner;
        _boundRoot = group;
        _root = Copy(group);
        LinkRedefinitions(_root);
    }

    /// <summary>The bound item <paramref name="operand"/> names in the record, its own entry and its subordinates bound; null when it names none
    /// or an entry its description needs is open (<see cref="DependsOnOpenEntry"/>). <paramref name="place"/> is its place in the outline.</summary>
    internal DataItem? ItemNamed(WrittenDataName operand, out DataItem? place) => Bound(place = Identify([operand], tables: true)?[0]);

    /// <summary>The bound item data-name-2 of a RENAMES clause without THROUGH names, as <see cref="ItemNamed"/> does, and null for one subject to
    /// an OCCURS clause, which it shall not be (§2023:13.18.45.3 SR3).</summary>
    internal DataItem? RenamesOperand(WrittenDataName operand) =>
        Identify([operand], tables: false) is [var named] && !IsSubjectToOccurs(named) ? Bound(named) : null;

    private DataItem? Bound(DataItem? named)
    {
        if (named is null) return null;
        var item = _bound.GetValueOrDefault(named) ?? _owner.Demand.EntryItemAhead(_places[named], withSubordinates: true);
        if (item is not null && !_owner.Demand.IsDescriptionOpen(item)) return item;
        DependsOnOpenEntry = true;
        return null;
    }

    /// <summary>The bytes of the area from <paramref name="from"/> through <paramref name="thru"/> (§2023:13.18.45.4 GR2), or null when an entry
    /// it needs is open (<see cref="DependsOnOpenEntry"/>) or refused, or the clause is one the record's own screen refuses.</summary>
    internal long? BytesThrough(WrittenDataName from, WrittenDataName thru)
    {
        if (Identify([from, thru], tables: false) is not [var first, var last]) return null;
        List<DataItem> needed;
        while ((needed = Needed(first, last)).FirstOrDefault(IsUndescribed) is { } next)
            if (!Describe(next)) return null;
        // The groups the needed items are in: a table's occurrences, a bit group's alignment.
        foreach (var group in needed.SelectMany(AncestorsOf).Distinct(ReferenceEqualityComparer.Instance).Cast<DataItem>().ToList())
            if (IsUndescribed(group) && !Describe(group)) return null;
        if (needed.Any(static item => item.Pic is null or { IsRecovery: true })) return null;
        foreach (var item in RecordTree.SelfAndDescendantsOf(_root).Except(needed, ReferenceEqualityComparer.Instance).Cast<DataItem>())
            if (item.Children.Count == 0) Blank(item);
        var layout = new RenamesWindowTiler(_root);
        long start = layout.ExtentOf(first).Start, bits = layout.ExtentOf(last).End - start + 1;
        return bits > 0 && bits % BitLayout.BitsPerCharacter == 0 && start % BitLayout.BitsPerCharacter == 0 ? bits / BitLayout.BitsPerCharacter : null;
    }

    // ── The operands ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The one item each of <paramref name="operands"/> names, or null. A subordinate of an entry with a TYPE or SAME AS clause is
    /// there to be named once that entry is described; the entries the operands name as qualifiers are asked first, and one subject to an
    /// OCCURS clause only with <paramref name="tables"/>: an operand of a RENAMES clause is subject to none (§2023:13.18.45.3 SR3).</summary>
    private List<DataItem>? Identify(IReadOnlyList<WrittenDataName> operands, bool tables)
    {
        var asked = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        while (true)
        {
            var named = operands.Select(Candidates).ToList();
            if (named.TrueForAll(static candidates => candidates.Count == 1)) return named.ConvertAll(static candidates => candidates[0]);
            if (named.Exists(static candidates => candidates.Count > 1)) return null;
            var next = RecordTree.SelfAndDescendantsOf(_root).Where(item => !asked.Contains(item) && IsComposed(item) && (tables || !IsSubjectToOccurs(item)))
                .MaxBy(item => operands.Any(o => o.Qualifiers.Any(q => CobolNames.Same(q, item.CobolName))));
            if (next is null) return null;
            asked.Add(next);
            Describe(next);
        }
    }

    private List<DataItem> Candidates(WrittenDataName operand) =>
        [.. RecordTree.SelfAndDescendantsOf(_root).Where(item => CobolNames.Same(item.CobolName, operand.Name)
            && QualifierChains.QualifierWalk(AncestorsOf(item).Concat(AncestorsOf(_boundRoot)).Select(static a => a.CobolName), operand.Qualifiers,
                q => _owner.Symbols.Files.FileQualifies(q, _boundRoot.Root)))];

    /// <summary>An entry whose subordinates a TYPE or SAME AS clause supplies.</summary>
    private bool IsComposed(DataItem item) =>
        IsUndescribed(item) && Clause(EntryOf(item), static c => (object?)c.typeClause() ?? c.sameAsClause()) is not null;

    private bool IsSubjectToOccurs(DataItem item) => AncestorsOf(item).Prepend(item).Any(i =>
        _places.TryGetValue(i, out var place) ? Clause(place.Entry, static c => c.occursClause()) is not null : i.Occurs is not null || i.OccursSpec is not null);

    // ── The storage the area needs ────────────────────────────────────────────────────────────────────────────────

    /// <summary>The elementary items whose sizes decide the area from <paramref name="from"/> through <paramref name="thru"/>.</summary>
    private List<DataItem> Needed(DataItem from, DataItem thru)
    {
        List<DataItem> before = [], through = [];
        AddBefore(from, before);
        AddBefore(thru, through);
        AddElementary(thru, through);
        int shared = 0;
        while (shared < before.Count && shared < through.Count && ReferenceEquals(before[shared], through[shared])) shared++;
        var needed = before.Skip(shared).Concat(through.Skip(shared)).ToList();
        // An area that begins inside a redefinition is measured from the storage redefined, which may begin inside a byte: the bit items that
        // lead up to it decide where (§2023:8.5.1.6.3). Any other area begins at a byte itself.
        if (before.Count > shared)
            for (int i = shared - 1; i >= 0 && MayEndInsideByte(before[i]); i--) needed.Insert(0, before[i]);
        return needed;
    }

    /// <summary>Adds the elementary items that occupy the storage before <paramref name="item"/>.</summary>
    private static void AddBefore(DataItem item, List<DataItem> sequence)
    {
        if (item.Parent is not { } group) return;
        AddBefore(group, sequence);
        var original = item;
        while (original.RedefinesTarget is { } target) original = target;
        foreach (var member in group.StorageChildren)
        {
            if (ReferenceEquals(member, original)) return;
            AddElementary(member, sequence);
        }
    }

    private static void AddElementary(DataItem item, List<DataItem> sequence)
    {
        if (item.Children.Count == 0) sequence.Add(item);
        else foreach (var member in item.StorageChildren) AddElementary(member, sequence);
    }

    /// <summary>Whether <paramref name="item"/> can be a bit item. A PICTURE character-string of any symbol but '1' says that it is none, and is
    /// read as written: the entry may be the one that is open.</summary>
    private bool MayEndInsideByte(DataItem item) =>
        !IsUndescribed(item) ? BitLayout.IsBitItem(item)
        : Clause(EntryOf(item), static c => c.pictureClause())?.PIC_STRING()?.GetText().TrimStart() is not { Length: > 0 } picture || picture[0] == '1';

    // ── The descriptions ──────────────────────────────────────────────────────────────────────────────────────────

    private bool IsUndescribed(DataItem item) => _places.ContainsKey(item) && !_bound.ContainsKey(item);

    /// <summary>Binds and completes the entry <paramref name="item"/> stands for and gives the item its description, and the subordinates its
    /// TYPE or SAME AS clause supplies, which are entries of their own while the description it copies is open; false when the entry is open,
    /// or copies an open elementary one or, in a circle, itself. Binding it may demand the constant that is being evaluated, which is
    /// that constant's own circle to report.</summary>
    private bool Describe(DataItem item)
    {
        if (_owner.Demand.EntryItemAhead(_places[item], withSubordinates: false) is not { } bound)
        {
            DependsOnOpenEntry = true;
            return false;
        }
        bool isGroup = item.Children.Count > 0;
        if (!isGroup && _owner.Demand.OpenSourceOf(bound) is { } source)
        {
            var written = AncestorsOf(item).Any(a => ReferenceEquals(_openSources.GetValueOrDefault(a), source)) ? null
                : _owner.Demand.PlaceOf(source) is { } place ? Written(place) : null;
            if (written is not { Children.Count: > 0 })
            {
                DependsOnOpenEntry = true;
                return false;
            }
            _openSources[item] = source;
            _bound[item] = bound;
            Give(item, bound);
            item.Pic = null;
            foreach (var member in written.Children.ToList()) Join(member, item);
            LinkRedefinitions(_root);
            return true;
        }
        if (!isGroup) _owner.Demand.CompleteDescriptionAhead(bound);
        _bound[item] = bound;
        Give(item, bound);
        if (isGroup)
        {
            item.Pic = null;   // a group's USAGE clause is its members' (§2023:13.18.60.4 GR1)
            return true;
        }
        foreach (var member in bound.Children) Join(Copy(member), item);
        LinkRedefinitions(_root);
        return true;
    }

    private DataItem Copy(DataItem bound)
    {
        var item = new DataItem
        {
            Level = bound.Level,
            CobolName = bound.CobolName,
            ClrName = "Outline",
            RedefinesTargetName = bound.RedefinesTargetName,
        };
        Give(item, bound);
        _bound[item] = bound;
        foreach (var member in bound.Children) Join(Copy(member), item);
        return item;
    }

    /// <summary>What <see cref="RecordLayout"/> and <see cref="BitLayout"/> read of an entry beside its place in the tree.</summary>
    private static void Give(DataItem item, DataItem bound)
    {
        item.Pic = bound.Pic;
        item.GroupUsage = bound.GroupUsage;
        item.Synchronized = bound.Synchronized;
        item.IsAligned = bound.IsAligned;
        item.AlignedAsLevelOne = bound.AlignedAsLevelOne;
        item.IsDynamicLength = bound.IsDynamicLength;
        item.BindTableBounds(bound.Occurs, bound.OccursSpec);
    }

    /// <summary>Leaves an item the area does not need without a size.</summary>
    private static void Blank(DataItem item)
    {
        item.Pic = null;
        item.GroupUsage = GroupUsage.None;
        item.Synchronized = null;
        item.IsAligned = item.AlignedAsLevelOne = false;
        item.BindTableBounds(null, null);
    }

    private void LinkRedefinitions(DataItem root)
    {
        var scopes = new Passes.RedefinitionScopes(_owner);
        foreach (var item in RecordTree.DescendantsOf(root))
        {
            if (item.RedefinesTargetName is null || item.RedefinesTarget is not null) continue;
            item.SetRedefinition(_owner.Symbols.RedefinedEntryOf(item, scopes.Of(item)), RedefinitionKind.Clause);
            if (item.RedefinesTarget is null) item.RedefinesTargetName = null;   // as LinkRedefinitionsPass leaves a clause it refuses
        }
    }

    private static void Join(DataItem item, DataItem group)
    {
        item.Parent = group;
        group.AddMember(item);
    }

    private static IEnumerable<DataItem> AncestorsOf(DataItem item)
    {
        for (var group = item.Parent; group is not null; group = group.Parent) yield return group;
    }

    private Core.DataDescriptionEntryContext EntryOf(DataItem item) => _places[item].Entry;

    private static T? Clause<T>(Core.DataDescriptionEntryContext entry, Func<Core.DataDescriptionClauseContext, T?> of) where T : class =>
        entry.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause().Select(of).FirstOrDefault(static c => c is not null);
}
