// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>⛔ A DATA ITEM DEMANDED BEFORE THE WALK OR THE PIPELINE REACHES IT: the ONE home of the state and the
/// steps that let a constant entry's length phrase (and a TYPE-typed formal's composition, <c>ProcedureHeaderBinder</c>) measure
/// an item described later or not yet completed. It holds the entry walk's open descriptions, the records and entries bound out
/// of source order, the table bounds still pending, and the subtrees completed ahead of the pipeline; the data binder's section
/// walk (<see cref="DataEntryBinder.BindEntries"/>) reports each entry to it and asks it what was bound ahead. Owned by the data
/// binder (<see cref="DataBinder.Demand"/>), like its other carved binders.
/// <para><b>The order.</b></para>
/// The ORDER in which the data division's records bind. The binder walks each section's entries in
/// source order, and a record's description is read once, as it is bound. A constant entry, though, may measure a data
/// item described AFTER it — §2023:13.10.3 SR4 ("The length of data-name-1 or data-name-2 shall not be dependent, directly
/// or indirectly, upon the value of constant-name-1") forbids only the circular case, and no clause of §2023:13.10 or §2023:8.4
/// orders the two — and an entry BEFORE that item may need the constant's value: <c>01 A PIC X(K). 01 K CONSTANT AS
/// LENGTH OF W. 01 W PIC X(7).</c> describes A as X(7).
/// <para>So the records bind in DEPENDENCY order and stand in SOURCE order. When a constant's value is demanded and
/// its operand's record has not been reached, that record — its level-01 or level-77 entry and every entry up to the
/// next one, its 66 and 88 entries included — is bound then, through the same <see cref="DataEntryBinder.BindEntries"/> walk, and
/// parked (<see cref="_preboundRecordRoots"/>). The section's own walk, on reaching it, places the parked roots
/// exactly where it would have placed them and skips the entries, so the forest, the file's record list and every
/// later pass see source order. An item later in a record that is still being described is bound the same way at the
/// granularity of its own entry (<see cref="BindLaterEntriesOfOpenRecord"/>): the entry, its
/// subordinates and each group entry between it and its nearest bound ancestor bind now, and the walk attaches them
/// where they stand — an entry SUBORDINATE to the entry whose OCCURS bound demanded the constant included, since that
/// entry's item exists before its table bounds bind (<see cref="EntryRunWalk.BindTableBounds"/>). Measuring an item whose own
/// description is open — the description that referenced the constant — is the SR4 cycle.</para>
/// <para><b>The completion.</b></para>
/// ⛔ A LENGTH PHRASE MEASURES THE COMPLETED DESCRIPTION. §2023:13.10.4 GR5 / GR6 determine a constant's
/// BYTE-LENGTH OF / LENGTH OF value "as specified in the BYTE-LENGTH intrinsic function" / "the LENGTH intrinsic
/// function", which measure the item AS DESCRIBED — after every clause that decides its size has applied. Four of those
/// clauses apply through the description-completion passes of <see cref="Passes.BindPipeline"/>, which run once over
/// the whole forest after the DATA DIVISION is bound: the §2023:13.16.3 SR9 VALUE-implied PICTURE
/// (<see cref="SynthesizeImpliedPicturesPass.Run"/>), TYPE and SAME AS composition (<see cref="ExpandTypesPass.Run"/>), group USAGE
/// (§2023:13.18.60.4 GR1, <see cref="UsageInheritancePass.Run"/>) and group SIGN (§2023:13.18.52.4 GR1, <see cref="InheritSignClausesPass.Run"/>).
/// A constant entry is bound when the section walk reaches it or when a reference demands its value — both BEFORE the
/// pipeline — so an operand measured as bound would be half-described: a COMP-5 group's PIC 9(4) leaf 4 bytes where it
/// occupies 2, a record holding a TYPE'd member 1 position where it is 6, a VALUE-implied picture 1 where it is 4, a
/// group SIGN LEADING SEPARATE leaf 3 where it is 4 — and the program would compile and run on the wrong value.
/// <para><see cref="CompleteDescriptionAhead"/> brings the operand's subtree to its completed description at the
/// moment it is measured, through the SAME bodies those passes run (one rule in one place): the subtree's implied
/// PICTUREs, its TYPE / SAME AS expansions (a type declaration or SAME AS source described later is bound on demand,
/// as a length operand is), and the usage and SIGN walks started at the operand with what its ancestors hand down
/// (<see cref="DescriptionInheritance.InheritedUsageAt"/>, <see cref="DescriptionInheritance.InheritedSignAt"/>). The subtree is recorded, and the pipeline's walks
/// pass over it (<see cref="DescriptionInheritance.UsageInheritanceWalk"/>, <see cref="DescriptionInheritance.InheritSignWalk"/>); the other two passes are
/// idempotent. A subtree inside a record whose description is still OPEN (an entry bound ahead of the walk) completes the same way: its ancestors' clauses are already bound, and they are what it inherits.</para>
/// </summary>
internal sealed class DescriptionDemand(DataBinder owner)
{
    /// <summary>The entries whose bind has begun, in or out of source order — a record whose first entry is here is
    /// bound or being bound.</summary>
    private readonly HashSet<Core.DataDescriptionEntryContext> _entriesBound = [];

    /// <summary>One entry whose description is being bound right now: the entry, its walk's level stack and the level
    /// the entry nests at. The stack items of a LOWER level are its ancestors — open groups whose subordinates are
    /// still being described; the stack items at or above it are complete siblings and their subordinates.</summary>
    internal sealed record OpenDescription(Core.DataDescriptionEntryContext Entry, Stack<DataItem> Stack, int Level)
    {
        /// <summary>The entry's own item, once it exists while its description is still open: while its table bounds
        /// bind (<see cref="EntryRunWalk.BindTableBounds"/>).</summary>
        public DataItem? Item { get; set; }
    }

    /// <summary>The descriptions being bound right now, outermost first (an out-of-order record bind nests).</summary>
    private readonly List<OpenDescription> _openDescriptions = [];

    /// <summary>The records bound out of source order, by their first entry: the roots the section walk places there.</summary>
    private readonly Dictionary<Core.DataDescriptionEntryContext, List<DataItem>> _preboundRecordRoots = [];

    /// <summary>Every entry of a record bound out of source order — the section walk skips them.</summary>
    private readonly HashSet<Core.DataDescriptionEntryContext> _preboundEntries = [];

    /// <summary>The item each data description entry bound to, by its entry — how an entry bound ahead of its
    /// record's walk finds the already-bound item it is subordinate to (<see cref="BindLaterEntriesOfOpenRecord"/>).</summary>
    private readonly Dictionary<Core.DataDescriptionEntryContext, DataItem> _entryItems = [];

    /// <summary>The entries of an OPEN record bound ahead of its walk, by entry: the item the walk
    /// attaches when it reaches the entry (an operand's own entry, or a group entry it is subordinate to), or null
    /// for an entry bound as part of an operand's subordinate run, which the walk skips.</summary>
    private readonly Dictionary<Core.DataDescriptionEntryContext, DataItem?> _preboundEntryItems = [];

    /// <summary>Is <paramref name="name"/> declared by a data description entry whose bind has not begun?</summary>
    internal bool IsDescribedLater(string name) =>
        owner.Symbols.DataNames.DataEntriesDeclaring(name).Any(p => !_entriesBound.Contains(p.Entry));

    /// <summary>Is <paramref name="name"/> declared by an entry whose own description is being bound right now?</summary>
    internal bool IsBeingDescribed(string name) =>
        _openDescriptions.Any(d => owner.Symbols.Declared.EntryDeclares(d.Entry, name));

    /// <summary>Is <paramref name="item"/>'s description still open — the item of the entry being bound, or an ancestor
    /// of it, so a group whose subordinates are still being described, or one that holds an entry whose TYPE or SAME AS clause copies an open
    /// description (<see cref="OpenSourceOf(DataItem)"/>)? A level-66 item has no description of its own: what it needs of its record is
    /// <see cref="RecordOutline"/>'s question.</summary>
    internal bool IsDescriptionOpen(DataItem item) => IsDescriptionOpen(item, new(ReferenceEqualityComparer.Instance));

    private bool IsDescriptionOpen(DataItem item, HashSet<DataItem> asked) =>
        _openDescriptions.Count > 0 && item.Renames is null
        && (_openDescriptions.Any(d => ReferenceEquals(d.Item, item)) || HasSubordinatesBeingDescribed(item)
            || RecordTree.SelfAndDescendantsOf(item).Any(i => OpenSourceOf(i, asked) is not null));

    /// <summary>The type declaration or data-name-1 whose description <paramref name="item"/>'s TYPE or SAME AS clause has still to copy, while that
    /// description is open; null otherwise. The clause is "as though the data description … had been coded in place of" it (§2023:13.18.57.4
    /// GR1, §2023:13.18.49.4 GR1), all of it, so it copies nothing before the source is whole.</summary>
    internal DataItem? OpenSourceOf(DataItem item) => OpenSourceOf(item, new(ReferenceEqualityComparer.Instance));

    private DataItem? OpenSourceOf(DataItem item, HashSet<DataItem> asked)
    {
        if (_openDescriptions.Count == 0 || !IsUncomposed(item) || !asked.Add(item)) return null;
        return SourceOf(item) is { } source && IsDescriptionOpen(source, asked) ? source : null;
    }

    private static bool IsUncomposed(DataItem item) => item.TypeRefName is not null || item.SameAs is not null;

    /// <summary>What the TYPE or SAME AS clause of the uncomposed <paramref name="item"/> names, or null.</summary>
    private DataItem? SourceOf(DataItem item) =>
        item.SameAs is not { } operand ? owner.Symbols.Types.TypeDeclarationOf(item, TypeNameCarried.TypeClause)
            : owner.Symbols.IdentifyEntryClauseOperand(item, operand, owner.ScopeOf(item.Root)).Single;

    /// <summary>Binds what the TYPE and SAME AS clauses of <paramref name="item"/> and its subordinates name, and what these name in turn, where
    /// it is described later. An entry there may need the constant being evaluated, which then finds the subject whole or not begun.</summary>
    private void BindLaterSources(DataItem item, HashSet<DataItem> asked)
    {
        foreach (var entry in RecordTree.SelfAndDescendantsOf(item).Where(IsUncomposed).ToList())
        {
            if (!asked.Add(entry)) continue;
            if (entry.SameAs is { Name: var name })
            {
                if (IsDescribedLater(name)) BindLaterRecords(name);
            }
            else BindLaterTypeDeclaration(entry, entry.TypeRefName!);
            if (IsUncomposed(entry) && SourceOf(entry) is { } source) BindLaterSources(source, asked);
        }
    }

    /// <summary>The records, each once, that hold an entry outside a type declaration whose TYPE or SAME AS clause copies an open description.</summary>
    internal List<RecordOutline> OutlinesWithOpenSource() =>
        [.. _entryItems.Values.Where(i => !DataForests.InTypeDeclaration(i) && OpenSourceOf(i) is not null).Select(static i => i.Root)
            .Distinct<DataItem>(ReferenceEqualityComparer.Instance).ToList().Select(root => PlaceOf(root) is { } place ? new RecordOutline(owner, place, root) : null)
            .OfType<RecordOutline>()];

    /// <summary>The outline in which the operands of <paramref name="renames"/>, a bound level-66 item, are identified: its record as written, or,
    /// for one that a type declaration brought, the group it is brought to (§2023:13.18.58.4 GR1), whose description is then complete.</summary>
    internal RecordOutline OutlineOf(DataItem renames)
    {
        var group = renames.Parent!;
        if (renames.ClonedFrom is null && PlaceOf(group) is { } place) return new RecordOutline(owner, place, group);
        CompleteDescriptionAhead(group);
        return new RecordOutline(owner, group);
    }

    /// <summary>Where the entry of the bound <paramref name="item"/> is written in this source element; null for an item no entry of it describes.</summary>
    internal DataEntryPlace? PlaceOf(DataItem item)
    {
        foreach (var place in owner.Symbols.DataNames.DataEntriesDeclaring(item.CobolName ?? ""))
            if (ReferenceEquals(_entryItems.GetValueOrDefault(place.Entry), item)) return place;
        return null;
    }

    /// <summary>The RENAMES clause of the level-66 entry that <paramref name="name"/> and <paramref name="qualifiers"/> name in a record still
    /// being described, its own entry not reached, and the record as written; or null. No item can stand for the entry yet: it follows the
    /// record's last entry (§2023:13.18.45.3 SR2).</summary>
    internal (Core.RenamesClauseContext Clause, RecordOutline Record)? RenamesOfOpenRecord(string name, IReadOnlyList<string> qualifiers)
    {
        foreach (var place in owner.Symbols.DataNames.DataEntriesDeclaring(name))
        {
            var (run, index, _) = place;
            if (DataBinder.EntryLevel(run[index]) != 66 || _entriesBound.Contains(run[index])) continue;
            int start = index;
            while (start > 0 && !DataBinder.EndsRecord(run[start])) start--;
            // "Data-name-1 may be qualified only by the names of the associated level 01, FD, or SD entries" (§2023:13.18.45.3 SR3); that of a
            // type declaration by the names of the subject it is brought to and of its superordinates (§2023:13.18.58.4 GR1).
            if (_entryItems.TryGetValue(run[start], out var record) && run[index].dataDescriptionBody()?.renamesClause() is { } renames
                && (record.IsTypedef ? _entryItems.Values.Where(i => !DataForests.InTypeDeclaration(i) && ReferenceEquals(OpenSourceOf(i), record)) : [record])
                    .Any(subject => NameTables.QualifierChains.QualifierWalk(NamesUp(subject), qualifiers,
                        q => owner.Symbols.Files.FileQualifies(q, subject.Root))))
                return (renames, new RecordOutline(owner, place with { Index = start }, record));
        }
        return null;
    }

    private static IEnumerable<string?> NamesUp(DataItem? item)
    {
        for (; item is not null; item = item.Parent) yield return item.CobolName;
    }

    /// <summary>The item the entry at <paramref name="place"/>, of a record whose walk has begun, describes: bound now when its bind has not begun,
    /// alone or <paramref name="withSubordinates"/>. Null while the entry is being described, or when it is subordinate to one that is.</summary>
    internal DataItem? EntryItemAhead(DataEntryPlace place, bool withSubordinates)
    {
        if (_openDescriptions.Any(d => ReferenceEquals(d.Entry, place.Entry))) return null;
        if (!_entriesBound.Contains(place.Entry)) BindLaterEntry(place);
        if (_entryItems.GetValueOrDefault(place.Entry) is not { } item) return null;
        if (!withSubordinates) return item;
        CompletePreboundGroup(item);
        return HasSubordinatesBeingDescribed(item) ? null : item;
    }

    /// <summary>Is <paramref name="item"/> an ANCESTOR of an entry being bound — a group whose subordinate entries are
    /// still being described? The other half of <see cref="IsDescriptionOpen"/>: an entry's OWN item, open only while
    /// its table bounds bind (<see cref="EntryRunWalk.BindTableBounds"/>), has every other clause applied already.</summary>
    private bool HasSubordinatesBeingDescribed(DataItem item) =>
        _openDescriptions.Any(d => item.Level < d.Level && d.Stack.Contains(item));

    /// <summary>The OCCURS clause of each entry whose item exists and whose table bounds are not yet bound
    /// (<see cref="DataItem.TableBoundsPending"/>).</summary>
    private readonly Dictionary<DataItem, Core.OccursClauseContext> _pendingTableBounds = new(ReferenceEqualityComparer.Instance);

    /// <summary>Take <paramref name="item"/>'s OCCURS clause whose bounds are still to bind (<see cref="EntryRunWalk.BindTableBounds"/>):
    /// false when it has none pending.</summary>
    internal bool TakePendingTableBounds(DataItem item, out Core.OccursClauseContext occurs) =>
        _pendingTableBounds.Remove(item, out occurs!);

    /// <summary>Bind, now and out of source order, every record that declares <paramref name="name"/> and whose bind has
    /// not begun; true when one was bound. The roots are parked for the section walk to place
    /// (<see cref="TakePreboundRecord"/>). A record whose first entry has begun binding is skipped: it is bound
    /// already, or open — and an item later in an open record cannot be measured yet.</summary>
    internal bool BindLaterRecords(string name)
    {
        bool any = false;
        foreach (var (run, index, section) in owner.Symbols.DataNames.DataEntriesDeclaring(name).ToList())   // a copy: a bind may declare more
        {
            int start = index;
            while (start > 0 && !DataBinder.EndsRecord(run[start])) start--;
            if (!DataBinder.OpensRecord(run[start]) || _entriesBound.Contains(run[start])) continue;
            int end = start + 1;
            while (end < run.Count && !DataBinder.EndsRecord(run[end])) end++;
            var record = run.Skip(start).Take(end - start).ToList();
            var roots = owner.Constants.WhileWaiting(() => owner.DataEntries.BindRecordOutOfOrder(record, section));
            _preboundRecordRoots[run[start]] = roots;
            _preboundEntries.UnionWith(record);
            any = true;
        }
        return any;
    }

    /// <summary>⛔ PART OF AN OPEN RECORD, BOUND AHEAD OF ITS WALK. <c>01 R. 05 A PIC X(K). 05 W PIC
    /// X(7). 01 K CONSTANT AS LENGTH OF W.</c> — A's PICTURE demands K while R is being described, and W is a later
    /// entry of R. §2023:13.10.3 SR4 ("The length of data-name-1 or data-name-2 shall not be dependent, directly or
    /// indirectly, upon the value of constant-name-1") is not violated: W's length does not depend on K, so W can be
    /// measured before the walk reaches it.
    /// <para>For every entry declaring <paramref name="name"/> whose bind has not begun inside a record whose walk HAS
    /// begun: the entry and its subordinate entries are bound now, through the same <see cref="DataEntryBinder.BindEntries"/> walk,
    /// and so is each group entry between it and its nearest already-bound ancestor (that entry alone — its other
    /// subordinates are the walk's). Each item links to its parent at once, so qualification, the OCCURS depth and the
    /// ancestor screens see the real chain, and the walk ATTACHES it when it reaches the entry
    /// (<see cref="TakePreboundEntry"/>), so the parent's members keep source order. A description that does depend
    /// on the constant meets the constant's own cycle check while it binds here — the SR4 violation, reported as such.</para>
    /// <para>An entry subordinate to the entry whose description is being bound right now links to that entry's item,
    /// which exists while the entry's table bounds bind (<see cref="EntryRunWalk.BindTableBounds"/>) — the one place an entry with
    /// subordinates may demand a constant. Before the item exists only the elementary-only clauses read a constant
    /// (PICTURE, VALUE, DYNAMIC LENGTH), so there an entry with a subordinate has no ancestor to link to and its own
    /// clause rule reports the source.</para></summary>
    /// <returns>True when at least one entry was bound.</returns>
    internal bool BindLaterEntriesOfOpenRecord(string name)
    {
        bool any = false;
        foreach (var place in owner.Symbols.DataNames.DataEntriesDeclaring(name).ToList())   // a copy: a bind may declare more
            any |= !_entriesBound.Contains(place.Entry) && BindLaterEntry(place);
        return any;
    }

    /// <summary><see cref="BindLaterEntriesOfOpenRecord"/> for the one entry at <paramref name="place"/>, whose bind has not begun.</summary>
    private bool BindLaterEntry(DataEntryPlace place)
    {
        var (run, index, section) = place;
        if (DataBinder.EntryLevel(run[index]) == 66) return false;   // it follows the record's last entry (§2023:13.18.45.3 SR2): RenamesOfOpenRecord
        bool any = false;
        int start = index;
        while (start > 0 && !DataBinder.EndsRecord(run[start])) start--;
        if (!DataBinder.OpensRecord(run[start]) || !_entriesBound.Contains(run[start])) return false;   // not begun: BindLaterRecords
        if (UnboundAncestry(run, start, index) is not ({ } parent, var chain)) return false;
        foreach (int j in chain)
        {
            // The operand's own entry carries its subordinate run; an ancestor group entry binds alone.
            int end = j == index ? SubordinateRunEnd(run, j) : j + 1;
            var entries = run.Skip(j).Take(end - j).ToList();
            owner.DataEntries.BindEntriesAheadOfWalk(entries, section, parent);
            if (!_entryItems.TryGetValue(run[j], out var bound)) break;   // the entry described no item (reported)
            _preboundEntryItems[run[j]] = bound;
            foreach (var subordinate in entries.Skip(1)) _preboundEntryItems[subordinate] = null;
            if (j != index) _preboundGroups[bound] = new DataEntryPlace(run, j, section);
            parent = bound;
            any = true;
        }
        return any;
    }

    /// <summary>The group entries bound ALONE ahead of the walk (<see cref="BindLaterEntriesOfOpenRecord"/>) whose
    /// other subordinates are not bound yet, so whose description is not complete.</summary>
    private readonly Dictionary<DataItem, DataEntryPlace> _preboundGroups = new(ReferenceEqualityComparer.Instance);

    /// <summary>Complete a group bound alone ahead of the walk before it is measured: bind its subordinate entries now,
    /// under it and in source order (an entry already bound ahead attaches at its position), so its description is
    /// whole. The walk then skips those entries and attaches the group itself where it stands. A subordinate whose
    /// description depends on the constant being evaluated meets that constant's cycle check — §2023:13.10.3 SR4, since the
    /// group's length then depends on it.</summary>
    internal void CompletePreboundGroup(DataItem group)
    {
        if (!_preboundGroups.Remove(group, out var at)) return;
        int end = SubordinateRunEnd(at.Run, at.Index);
        var entries = at.Run.Skip(at.Index + 1).Take(end - at.Index - 1).ToList();
        owner.DataEntries.BindSubordinatesOfOpenGroup(entries, at.Section, group);
        foreach (var subordinate in entries)
        {
            _preboundEntryItems[subordinate] = null;
            if (_entryItems.TryGetValue(subordinate, out var nested)) _preboundGroups.Remove(nested);
        }
    }

    /// <summary>The nearest already-bound item the entry at <paramref name="index"/> is subordinate to, and the indices
    /// of the entries from the outermost unbound ancestor down to the entry itself; null when an ancestor's bind has
    /// begun but produced no item yet — the entry being described right now — or produced none at all.</summary>
    private (DataItem Parent, List<int> Chain)? UnboundAncestry(
        IReadOnlyList<Core.DataDescriptionEntryContext> run, int start, int index)
    {
        var chain = new List<int> { index };
        int level = DataBinder.EntryLevel(run[index]);
        for (int j = index - 1; j >= start; j--)
        {
            int l = DataBinder.EntryLevel(run[j]);
            if (l is < 1 or 66 or 88 || run[j].dataDescriptionBody()?.constantEntryBody() is not null) continue;
            int nest = l == 77 ? 1 : l;
            if (nest >= level) continue;
            if (_entryItems.TryGetValue(run[j], out var bound)) return (bound, chain);
            if (_entriesBound.Contains(run[j])) return null;
            chain.Insert(0, j);
            level = nest;
        }
        return null;
    }

    /// <summary>One past the last entry subordinate to the entry at <paramref name="index"/>: the next entry at its
    /// level or a lower one, a level-66 entry (which follows the record's last data description entry, §2023:13.18.45.3
    /// SR2) or the next record. Its level-88 entries are inside the run.</summary>
    private static int SubordinateRunEnd(IReadOnlyList<Core.DataDescriptionEntryContext> run, int index)
    {
        int level = DataBinder.EntryLevel(run[index]);
        int end = index + 1;
        while (end < run.Count && !DataBinder.EndsRecord(run[end]) && DataBinder.EntryLevel(run[end]) is var l && l != 66 && (l == 88 || l > level))
            end++;
        return end;
    }

    /// <summary>For the section walk: whether <paramref name="entry"/> was bound ahead of the walk as part of an open
    /// record (<see cref="BindLaterEntriesOfOpenRecord"/>) — with the item to attach at its source position, or null
    /// for an entry bound inside an earlier entry's subordinate run.</summary>
    internal bool TakePreboundEntry(Core.DataDescriptionEntryContext entry, out DataItem? item) =>
        _preboundEntryItems.Remove(entry, out item);

    /// <summary>For the section walk: whether <paramref name="entry"/> belongs to a record already bound out of source
    /// order (skip it), and, at the record's first entry, the roots to place there.</summary>
    internal bool TakePreboundRecord(Core.DataDescriptionEntryContext entry, out List<DataItem>? roots)
    {
        roots = _preboundRecordRoots.Remove(entry, out var parked) ? parked : null;
        return _preboundEntries.Contains(entry);
    }

    /// <summary>The subtrees completed ahead of the pipeline — each the operand of a constant's length phrase.</summary>
    private readonly HashSet<DataItem> _completedAhead = new(ReferenceEqualityComparer.Instance);

    /// <summary>The PICTURE profile each entry of a subtree completed ahead had before its ancestors' USAGE and SIGN
    /// reached it — what a clause copy of that entry reads (<see cref="DescriptionCopier.Copy"/>).</summary>
    private readonly Dictionary<DataItem, PictureAsWritten> _picAsWrittenAhead = new(ReferenceEqualityComparer.Instance);

    /// <summary>What the usage walk rewrites on an entry's PICTURE side: the profile, whether entry bind synthesized it for
    /// a picture-less usage (<see cref="DataItem.PicIsUsageSynthesized"/> — the walk sheds it from a group header and
    /// clears the flag with it) and the deferred NATIONAL / BIT mark. A copy of a group completed ahead needs all three
    /// as they were: the header's profile without its provenance reads as a WRITTEN PICTURE on a group (COBOL2191), and
    /// without it its leaves have no profile to take.</summary>
    internal readonly record struct PictureAsWritten(PicInfo? Pic, bool UsageSynthesized, PicPending Pending)
    {
        /// <summary>Hand this PICTURE side to <paramref name="receiver"/>: the profile, with its provenance, when the
        /// receiver holds none; the deferred mark when it holds none. THE ONE hand-over — the description copy
        /// (<see cref="DescriptionCopier.Copy"/>) and the §2023:13.18.49.4 GR3 transfer of a group's picture-less usage onto a
        /// SAME AS subject both end here, so neither spells the fields beside the other.</summary>
        public void GiveTo(DataItem receiver)
        {
            if (receiver.Pic is null && Pic is not null)
            {
                receiver.Pic = Pic;
                receiver.PicIsUsageSynthesized = UsageSynthesized;   // the profile's provenance travels with it
            }
            if (receiver.Pending is PicPending.None) receiver.Pending = Pending;
        }
    }

    /// <summary>The PICTURE side <paramref name="entry"/> had before its ancestors' USAGE and SIGN reached it, when a constant's
    /// length phrase completed it ahead of the pipeline; null when nothing did (a clause copy then reads the entry as it is,
    /// <see cref="DataBinder.CopyClauseDescription"/>).</summary>
    internal PictureAsWritten? WrittenAhead(DataItem entry) =>
        _picAsWrittenAhead.TryGetValue(entry, out var written) ? written : null;

    /// <summary><paramref name="entry"/>'s PICTURE side as WRITTEN: what a constant's length phrase recorded before the walk
    /// rewrote it, else what the entry holds now (the walk has not reached it). Read where a copy takes a clause from an
    /// ANCESTOR of the entry it copies (§2023:13.18.49.4 GR3), whose profile the walk may already have shed.</summary>
    internal PictureAsWritten PictureAsWrittenOf(DataItem entry) =>
        _picAsWrittenAhead.TryGetValue(entry, out var written)
            ? written
            : new PictureAsWritten(entry.Pic, entry.PicIsUsageSynthesized, entry.Pending);

    /// <summary>Complete <paramref name="item"/>'s description now — the subtree's SR9 implied PICTUREs, TYPE and SAME
    /// AS expansions, and §2023:13.18.60.4 GR1 / §2023:13.18.52.4 GR1 inheritance from its ancestors — unless it, or a subtree
    /// holding it, is complete already. See the class remarks.</summary>
    internal void CompleteDescriptionAhead(DataItem item)
    {
        for (var d = item; d is not null; d = d.Parent)
            if (_completedAhead.Contains(d)) return;
        ComposeAhead(item);
        // The inheriting passes below replace each entry's PICTURE profile with the effective one; a later TYPE or SAME AS
        // clause that names an entry of this subtree copies the profile as written (CopyClauseDescription).
        foreach (var d in RecordTree.SelfAndDescendantsOf(item)) _picAsWrittenAhead.TryAdd(d, new PictureAsWritten(d.Pic, d.PicIsUsageSynthesized, d.Pending));
        foreach (var pass in BindPipeline.DescriptionCompletion)
            if (pass.Stage is DescriptionStage.Inheritance) pass.CompleteAhead(owner, item);
        _completedAhead.Add(item);
    }

    /// <summary>The COMPOSITION half of <see cref="CompleteDescriptionAhead"/>: <paramref name="item"/>'s subtree is composed by every
    /// composing pass the pipeline declares (<see cref="BindPipeline.DescriptionCompletion"/>), in the pipeline's
    /// order: today its §2023:13.16.3 SR9 implied PICTUREs, then its TYPE and SAME AS expansions. Every step is idempotent (an
    /// expanded clause is marked expanded), so the pipeline passes over what this did.</summary>
    private void ComposeAhead(DataItem item)
    {
        BindLaterSources(item, new(ReferenceEqualityComparer.Instance));
        foreach (var pass in BindPipeline.DescriptionCompletion)
            if (pass.Stage is DescriptionStage.Composition) pass.CompleteAhead(owner, item);
    }

    /// <summary>⛔ A LENGTH OPERAND MAY BE A SUBORDINATE THAT A TYPE OR SAME AS CLAUSE SUPPLIES.
    /// §2023:13.18.57.4 GR2a makes a TYPE'd group's subject "a group whose subordinate elements have the same names,
    /// descriptions, and hierarchy as the subordinate elements of type-name-1" (§2023:13.18.49.4 GR2a) says the same of SAME
    /// AS), so `01 V TYPE T.` has the subordinate `M OF V` — but those subordinates exist only once the clause is
    /// expanded, and the pipeline expands after the DATA DIVISION is bound, while a constant's length phrase is
    /// evaluated during it. When a length operand's name finds no item, every bound subject whose composition is still
    /// pending (outside a type declaration, which <see cref="TypeExpansion.ExpandTemplate"/> composes) and whose source is whole
    /// (<see cref="OpenSourceOf(DataItem)"/>) is composed now (<see cref="ComposeAhead"/>); true when one was.
    /// <para>That includes the subject of the entry whose OCCURS bound demanded the constant: `05 V TYPE
    /// T OCCURS K.` with `01 K CONSTANT AS LENGTH OF M OF V (1).` §2023:13.18.57.4 GR1 makes the clause "as though the data
    /// description identified by type-name-1 had been coded in place of the TYPE clause", so the source is `05 V OCCURS
    /// K. 10 M …` — a legal shape: an element's subordinate whose length does not depend on the occurrence count
    /// (§2023:13.10.3 SR4). V's item exists with every clause but its bounds applied, so its composition is complete; only a
    /// group whose subordinate ENTRIES are still being described is not (<see cref="HasSubordinatesBeingDescribed"/>),
    /// and measuring V itself stays the SR4 cycle (<see cref="ConstantLengthOperand.LengthOperandItem"/>).</para></summary>
    internal bool ComposePendingSubjectsAhead()
    {
        var pending = _entryItems.Values
            .Where(i => (i.TypeRefName is not null || i.SameAs is not null)
                && !DataForests.InTypeDeclaration(i) && !HasSubordinatesBeingDescribed(i) && OpenSourceOf(i) is null)
            .ToList();
        foreach (var subject in pending) ComposeAhead(subject);
        return pending.Count > 0;
    }

    /// <summary>Bind, out of source order, the type declaration <paramref name="typeName"/> names when the section walk
    /// has not reached it — a TYPE clause expanded ahead of the pipeline (<see cref="CompleteDescriptionAhead"/>) may
    /// name one declared later, which §2023:13.18.57 permits — and give it its §2023:13.16.3 SR9 implied PICTUREs, which it must
    /// own before it is copied. False when nothing was bound; after the walk nothing is described later, so in the
    /// pipeline this is a no-op. <paramref name="typed"/> is the entry whose TYPE clause, <paramref name="typeName"/>, names it,
    /// resolved in the element that writes it.</summary>
    internal bool BindLaterTypeDeclaration(DataItem typed, string typeName)
    {
        if (!IsDescribedLater(typeName) || !BindLaterRecords(typeName)) return false;
        if (owner.Symbols.Types.TypeDeclarationOf(typed, TypeNameCarried.TypeClause) is { } declaration)
            SynthesizeImpliedPicturesPass.SynthesizeImpliedPicturesUnder(owner, declaration);
        return true;
    }

    // ── The CAPACITY registers (§2023:13.18.38.3 SR30) ────────────────────────────────────────────────────────────

    /// <summary>The registers a constant entry's length phrase measured before they were minted, each with the table that defines it (or the
    /// table's entry, whose item did not exist yet) and the word that names it.</summary>
    private readonly List<(DataItem? Table, Core.DataDescriptionEntryContext? Entry, Antlr4.Runtime.IToken Word)> _registersMeasured = [];

    private readonly HashSet<DataItem> _registersAhead = new(ReferenceEqualityComparer.Instance);

    /// <summary>Is <paramref name="item"/> a register <see cref="CapacityRegisterNamed"/> answered? Its description is whole: no clause of an
    /// ancestor reaches an implicitly defined item.</summary>
    internal bool IsRegisterAhead(DataItem item) => _registersAhead.Contains(item);

    /// <summary>⛔ A CAPACITY REGISTER ASKED FOR BEFORE <see cref="DynamicResolvePass"/> MINTS IT. data-name-3 is a data item (§2023:13.18.38.4
    /// GR15), so a length phrase may measure it (§2023:13.10.2), and a constant is evaluated while the data division binds. The registers
    /// are read off the tables bound so far (each placed entry with the subordinates a TYPE or SAME AS clause supplied), the entry being
    /// described, whose register's length depends on nothing it says, and the containers' GLOBAL records. The written qualifiers pick among
    /// them as they do among data items (SR30: "at the same level as the entry containing the OCCURS clause"), and the nearest declaring
    /// source element's are the answer (§2023:8.4.6.2.1 GR3). <paramref name="found"/> is the data item the same words named, which wins
    /// in the register's own element or a nearer one. Null when no register is named; <paramref name="ambiguous"/> when copies of one
    /// written entry are left undistinguished (§2023:8.4.2.2.3 SR1).</summary>
    internal DataItem? CapacityRegisterNamed(WrittenQualifiedName written, DataItem? found, out bool ambiguous)
    {
        ambiguous = false;
        var reached = new List<(DataItem Register, DataItem? Table, Core.DataDescriptionEntryContext? Entry, int Distance)>();
        void Reach(DataItem? parent, DataItem? table, Core.DataDescriptionEntryContext? entry, string? spelling)
        {
            if (parent is null || DataForests.InTypeDeclaration(parent) || Distance(parent) is not { } distance) return;
            var register = DynamicResolvePass.RegisterOf(parent, table, written.Name, spelling, uid: 0);
            if (owner.Symbols.QualifierChains.QualifierChainMatches(register, written.QualifierWords)) reached.Add((register, table, entry, distance));
        }
        var seen = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var table in _entryItems.Values.Concat(owner.State.Inherited.DataRoots.Select(static r => r.Root)).SelectMany(RecordTree.SelfAndDescendantsOf))
            if (table.OccursSpec is { IsDynamic: true, CapacityName: { } name } spec && CobolNames.Same(name, written.Name) && seen.Add(table)
                && (spec.CapacityRegister is not null || !owner.IsDescribedInContainer(table)))   // a refused register is not inherited
                Reach(table.Parent, table, null, spec.CapacityNameWritten);
        foreach (var open in _openDescriptions)
            if (DataBinder.CapacityRegisterWord(open.Entry) is { } word && CobolNames.Same(word.GetText(), written.Name) && open.Item?.OccursSpec is null)
                Reach(open.Item?.Parent ?? open.Stack.Where(i => i.Level < open.Level).MaxBy(static i => i.Level), open.Item, open.Entry, null);
        if (reached.Count == 0) return null;
        int nearest = reached.Min(static r => r.Distance);
        if (found is not null && Distance(found) is { } dataItem && dataItem <= nearest) return null;
        if (nearest > OwnElement && owner.Symbols.NearerNameHides(written.Name, written.QualifierWords, nearest - OwnElement))
            return null;
        reached.RemoveAll(r => r.Distance != nearest);
        var (answer, definedBy, definingEntry, _) = reached[0];
        // Two different written entries that define the name are SR30's duplicate, which the pass reports.
        ambiguous = reached.Count > 1 && reached.TrueForAll(r => ReferenceEquals(r.Table?.WrittenDefinition, definedBy?.WrittenDefinition));
        _registersAhead.Add(answer);
        if (!ambiguous) _registersMeasured.Add((definedBy, definingEntry, written.Head));
        if (definedBy?.OccursSpec?.CapacityRegister is not null) RecordRegisterReferences(definedBy);
        return answer;
    }

    /// <summary>The <see cref="Distance"/> of this source element's own data, a method's own being nearer.</summary>
    private const int OwnElement = 1;

    /// <summary>How far out the source element that declares <paramref name="item"/> is from the one being bound: 0 for the method whose data
    /// division binds, <see cref="OwnElement"/> for this unit, one more for each container; null for another method's item.</summary>
    private int? Distance(DataItem item)
    {
        foreach (var (root, depth) in owner.State.Inherited.DataRoots)
            if (ReferenceEquals(root, item.Root)) return OwnElement + depth;
        var scope = owner.ScopeOf(item.Root);
        return scope.Method is null ? OwnElement : scope == owner.ActiveScope ? 0 : null;
    }

    /// <summary><paramref name="table"/>'s register is minted: the length phrases that measured it ahead reference its entry
    /// (the cross-reference; docs/rearchitecture/DESIGN-listing.md section 9).</summary>
    internal void RecordRegisterReferences(DataItem table)
    {
        foreach (var (defines, entry, word) in _registersMeasured)
            if (ReferenceEquals(defines ?? (entry is null ? null : ItemOf(entry)), table))
                owner.Symbols.Entries.Record(owner.Symbols.Entries.EntryOf(table.OccursSpec!.CapacityRegister!), word, report: true);
    }

    // ── The section walk's reports (DataEntryBinder.BindEntries) ───────────────────────────────────────────────────────────

    /// <summary>The walk has begun <paramref name="entry"/>'s bind: a record whose first entry is begun is bound or being bound.</summary>
    internal void Begin(Core.DataDescriptionEntryContext entry) => _entriesBound.Add(entry);

    /// <summary>The walk opens <paramref name="entry"/>'s description; it is open until <see cref="Close"/>.</summary>
    internal OpenDescription Open(Core.DataDescriptionEntryContext entry, Stack<DataItem> stack, int level)
    {
        var description = new OpenDescription(entry, stack, level);
        _openDescriptions.Add(description);
        return description;
    }

    /// <summary>The walk has finished reading the description <see cref="Open"/> opened.</summary>
    internal void Close(OpenDescription description) => _openDescriptions.Remove(description);

    /// <summary><paramref name="entry"/> bound to <paramref name="item"/>: how an entry bound ahead of its walk finds its item.</summary>
    internal void Placed(Core.DataDescriptionEntryContext entry, DataItem item) => _entryItems[entry] = item;

    /// <summary>The item <paramref name="entry"/> bound to, or null for an entry that described none: how a later pass reads the
    /// description an entry stands for, its TYPE clause expanded (§2023:13.18.57.4 GR1; the FLAG-14 data-description detectors),
    /// instead of re-deriving it from the clauses written on the entry.</summary>
    internal DataItem? ItemOf(Core.DataDescriptionEntryContext entry) => _entryItems.GetValueOrDefault(entry);

    private readonly Dictionary<Core.ReportGroupEntryContext, PicInfo> _reportPictures = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<Core.ValueClauseOperandContext, string> _valueTexts = new(ReferenceEqualityComparer.Instance);

    /// <summary>The printable item of <paramref name="entry"/> has <paramref name="picture"/>, written or implied by its VALUE literal
    /// (<see cref="DataBinder.ReportPrintablePicture"/>).</summary>
    internal void DescribedPrintable(Core.ReportGroupEntryContext entry, PicInfo picture) => _reportPictures[entry] = picture;

    /// <summary>The picture of the printable item <paramref name="entry"/> describes, or null for an entry that describes none.</summary>
    internal PicInfo? ReportPictureOf(Core.ReportGroupEntryContext entry) => _reportPictures.GetValueOrDefault(entry);

    /// <summary>The VALUE operand <paramref name="operand"/> stands for the literal <paramref name="text"/>
    /// (<see cref="ValueOperandReader.RawValueOperandText"/>).</summary>
    internal void ReadValueOperand(Core.ValueClauseOperandContext operand, string text) => _valueTexts[operand] = text;

    /// <summary>The text of the literal the VALUE operand <paramref name="operand"/> stands for (a constant-name's literal, a
    /// concatenation expression's equivalent one), or null for an operand that stands for none.</summary>
    internal string? ValueTextOf(Core.ValueClauseOperandContext operand) => _valueTexts.GetValueOrDefault(operand);

    /// <summary><paramref name="item"/>'s OCCURS clause, whose bounds bind once the item exists and is linked
    /// (<see cref="EntryRunWalk.BindTableBounds"/>).</summary>
    internal void DeferTableBounds(DataItem item, Core.OccursClauseContext occurs) => _pendingTableBounds[item] = occurs;

    /// <summary>Is <paramref name="item"/> the root of a subtree completed ahead of the pipeline? Its walks have run there.</summary>
    internal bool IsCompletedAhead(DataItem item) => _completedAhead.Contains(item);
}
