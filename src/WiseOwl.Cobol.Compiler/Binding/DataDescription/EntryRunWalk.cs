// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// One walk over a run of data description entries (a section's, an FD's records, or a part of a record bound ahead of its place): a level-number
/// stack attaches each entry under the nearest open item of a lower level (ISO §2023:8.5.1.3.2), a level-88 entry becomes a condition-name and a
/// level-66 entry a RENAMES alias. What the walk is inside of — the open record, the type declaration, the entry a condition-name would follow —
/// is its state; the entry itself is <see cref="DataEntryBinder.BindEntry"/>'s.
/// </summary>
/// <param name="run">The entries, in source order.</param>
/// <param name="rootNames">The C#-field-name scope the run's level-1 and level-77 items are allocated in.</param>
/// <param name="section">The DATA DIVISION section the run belongs to.</param>
internal sealed class EntryRunWalk(DataBinder host, IReadOnlyList<Core.DataDescriptionEntryContext> run, CsNameScope rootNames,
    EntrySection section) : DataDescriptionPart(host)
{
    /// <summary>The run is ONE record bound ahead of its section's walk (<see cref="DataEntryBinder.BindRecordOutOfOrder"/>).</summary>
    internal bool OutOfOrder { get; init; }

    /// <summary>The item the run's first item links to, when the run is ONE entry and its subordinates of a record whose walk is in progress
    /// (<see cref="DataEntryBinder.BindEntriesAheadOfWalk"/>).</summary>
    internal DataItem? AheadOfWalkParent { get; init; }

    /// <summary>The group the run's entries are subordinate to, when it was bound alone ahead of the walk
    /// (<see cref="DataEntryBinder.BindSubordinatesOfOpenGroup"/>).</summary>
    internal DataItem? OpenGroup { get; init; }

    private readonly List<DataItem> _newRoots = [];
    private readonly Stack<DataItem> _open = new();

    /// <summary>True while the current level-1 subtree is a TYPEDEF template (D17).</summary>
    private bool _rootIsTemplate;

    /// <summary>That template's level-1 entry: its level-66 entries ride IT (ISO §2023:13.18.58.4 GR1).</summary>
    private DataItem? _templateRoot;

    /// <summary>⛔ THE ENTRY A LEVEL-88 ENTRY IMMEDIATELY FOLLOWS — ISO §2023:13.16.3 SR24's own subject, and NOT
    /// the top of <see cref="_open"/>. The two coincide for every entry that opens or extends the level hierarchy and DIVERGE
    /// for the entries that never enter the stack: a level-66 RENAMES alias (SR24 exclusion b) and a CONSTANT
    /// entry (§2023:13.10, which describes no data item). The stack's top would walk BACK PAST those to an unrelated
    /// item, so <c>66 R1 RENAMES A THRU B.</c> / <c>88 COND-R VALUE "CD".</c> would silently bind COND-R to the preceding
    /// <c>05 B</c> and answer about it (a wrong answer, not a permissiveness). Null = the 88
    /// follows no entry describing a data item; the screen reports that instead of dropping it silently.</summary>
    private DataItem? _lastDescribed;

    /// <summary>The current record's level-66 entries have begun: §2023:13.18.45.3 SR2.</summary>
    private bool _renamesBegun;

    /// <summary>The record description this walk is INSIDE — the record a level-66 entry belongs to (§2023:13.18.45.3 SR2) —
    /// or null once nothing is open: before the first record, and after a constant entry closed one.</summary>
    private DataItem? _openRecord;

    /// <summary>The entries since the last level 1 or 77 are of a record whose first entry COBOL2771 refused.</summary>
    private bool _openingRefused;

    /// <summary>Where one entry stands. <paramref name="Level"/> is its level-number, or, when <paramref name="LevelRefused"/>, the place it is
    /// given; an entry that stands <paramref name="Beside"/> its neighbours opens no level and closes none; <paramref name="DescribesItem"/>
    /// says that its own clauses describe an item, so that no entry is subordinate to it.</summary>
    private readonly record struct Place(int Level, bool LevelRefused, bool Beside, bool DescribesItem);

    /// <summary>Bind the run. Returns its new top-level (01/77) items, in order.</summary>
    internal List<DataItem> Walk()
    {
        if (OpenGroup is not null) _open.Push(OpenGroup);
        _lastDescribed = OpenGroup;   // a completed group's own level-88 entries follow it in the run
        for (int position = 0; position < run.Count; position++)
            if (!AttachPrebound(run[position])) BindNext(position);
        return _newRoots;
    }

    /// <summary>Give an entry that was bound ahead of this walk its place. False when the entry is still to be bound.</summary>
    private bool AttachPrebound(Core.DataDescriptionEntryContext entry)
    {
        // An entry of the record being walked that a constant's value needed ahead of its position:
        // its item was bound then, its Parent already linked, and it ATTACHES here, at its source
        // position, through the same nesting tail as an entry bound now. An entry inside a parked subtree was
        // bound with its subtree and is skipped.
        if (_d.Demand.TakePreboundEntry(entry, out var item))
        {
            if (item is null) return true;
            using var _ = Edition.At(entry);
            AttachToHierarchy(item, StandsBeside(item));
            if (!StandsBeside(item)) _open.Push(item);
            _lastDescribed = item;
            return true;
        }
        // A record a constant's value already needed was bound ahead of this walk: its roots
        // take their place HERE, in source order, and its entries are not bound twice. Its whole extent (its
        // level-66 entries included) was bound with it, so the walk resumes with nothing on the level stack and
        // the prebound root as the open record.
        if (!_d.Demand.TakePreboundRecord(entry, out var parked)) return false;
        foreach (var root in parked ?? [])
        {
            _d.State.Forest.AddRoot(root);
            _newRoots.Add(root);
        }
        CloseRecord(_newRoots.Count > 0 ? _newRoots[^1] : null);
        return true;
    }

    /// <summary>⛔ ONE PLACE A RECORD DESCRIPTION ENDS SHORT OF THE NEXT LEVEL-1 DATA ENTRY. A constant entry
    /// is a separate alternative of the section's entry list (ISO §2023:13.5.2: constant-entry beside
    /// record-description-entry), not a data description entry, so it ENDS the record before it; the entry after it
    /// begins a new record description, whose first entry "shall have level-number 1" (§2023:13.11.1). Leaving the level
    /// stack open would make <c>01 D. 05 A. 01 K CONSTANT AS 3. 05 B.</c> bind B into D's storage. The out-of-order binder
    /// draws the same boundary (<see cref="DataBinder.EndsRecord"/>), and a prebound record closes here too.</summary>
    private void CloseRecord(DataItem? stillOpen)
    {
        _open.Clear();
        _lastDescribed = null;
        _renamesBegun = false;
        _rootIsTemplate = false;
        _templateRoot = null;
        _openRecord = stillOpen;
        _openingRefused = false;
    }

    private void BindNext(int position)
    {
        var entry = run[position];
        _d.Demand.Begin(entry);
        using var _ = Edition.At(entry);   // the entry cursor: every diagnostic below names this entry
        // A CONSTANT entry (ISO §2023:13.10; the constantEntryBody alternative) is a COMPILE-TIME substitution,
        // not storage: fold it into the constant table and produce NO DataItem. Asked BEFORE the 66/88
        // arms so a mis-leveled constant entry gets its §2023:13.10.2 level diagnostic, never a RENAMES/
        // condition-name misbind.
        if (entry.dataDescriptionBody().constantEntryBody() is { } constant)
        {
            _d.Constants.BindConstantEntry(entry, entry.levelNumber(), entry.dataName(), constant);
            // A constant entry describes NO data item, so a level-88 entry written after one has no
            // conditional variable to associate with (ISO §2023:13.16.3 SR24 — "the entry describing the item"); and
            // it ends the record description before it, so nothing stays open for a 02-49 or 66 entry to join.
            CloseRecord(null);
            return;
        }
        var place = PlaceOf(entry, position);
        if (place.Level == 88) BindLevel88(entry);
        else if (place.Level == 66) BindLevel66(entry);
        else BindItem(entry, place);
    }

    /// <summary>Where <paramref name="entry"/> stands.
    /// <para>The level-number arrives PRE-SCREENED: LevelNumberPass ran over the whole parse tree before any
    /// binding and rejected every value outside the set §2023:13.18.33.3 permits for this entry's section, so
    /// it is 1–49, 66, 77 or 88 in a compile that reaches emit. Do
    /// NOT re-decide the set here — there are four grammar arms that spell a level-number and only one of
    /// them is this one (LevelNumberArmDriftTests holds the list honest).</para>
    /// <para>⛔ A REFUSED LEVEL-NUMBER STATES NO PLACE, AND THE ENTRY KEEPS ONE (kb/Work PB9120, PB9221). An entry that describes an elementary item,
    /// or that has no entry below it, stands beside its neighbours: it opens no level and closes none. The header of
    /// subordinate entries stands where the entry written after it can be subordinate to it, or that entry and all that follow would be judged
    /// by a hierarchy the program does not have. Read as a level-number, 50 would make the elementary entry before it a group with a PICTURE.</para></summary>
    private Place PlaceOf(Core.DataDescriptionEntryContext entry, int position)
    {
        int? writtenLevel = entry.levelNumber().Value();
        bool levelRefused = !entry.levelNumber().IsLevelNumber() || Compiler.Validation.LevelNumberRules.IsOfAnotherFormat(entry, writtenLevel!.Value);
        // (Level-numbers 66 and 88 name the format too: written with none of its clauses, the entry is one that has no subordinates.)
        bool describesItem = EntryLevelRules.DescribesElementaryItem(entry) || entry.dataDescriptionBody().renamesClause() is not null
            || writtenLevel is 66 or 88 && entry.dataDescriptionBody().dataDescriptionClauses() is null or { ChildCount: 0 };
        int? levelBelow = describesItem ? null : EntryLevelRules.LevelOfFirstSubordinate(run, position);
        if (writtenLevel == 77 && levelBelow is not null)
        {
            if (section is not (EntrySection.File or EntrySection.Communication)) _d.EntryLevels.ReportSubdivided77(entry, run[position + 1]);   // (77 is COBOL1746 there)
            levelRefused = true;
        }
        int level = !levelRefused ? writtenLevel!.Value   // (a level-66 or level-88 entry of another format, and a RENAMES entry at another level, state none either)
            : levelBelow is { } below ? HeaderLevel(below)
            : NearestGroup() is null || (writtenLevel == 0 && !describesItem) ? 1 : 49;
        bool beside = levelRefused && level == 49;
        if (level is 1 or 77) _openingRefused = false;
        // ⛔ A RECORD BEGINS AT LEVEL 1: "the first of which shall have level-number 1" (ISO §2023:13.11.1; §2023:13.18.33.4 GR1: "The level-number 1
        // identifies the first entry in each record description, type declaration, or report group"). A 77 is the one other entry that stands alone
        // (§2023:8.5.1.3.2 GR3), and because it is on the stack with its own number, a 02-49 entry written after it finds nothing open
        // either. The refusal is the record's, so it is reported at its first entry alone; a header takes the level it should have, so that its
        // subordinates have their record.
        else if (!levelRefused && level is not (66 or 88) && AheadOfWalkParent is null && !_open.Any(open => open.Level < level))
        {
            if (!_openingRefused) _d.EntryLevels.ReportOpensNoRecord(entry, level);
            _openingRefused = levelRefused = true;
            if (levelBelow is not null) level = 1;
        }
        // An elementary item at a level that no other member of its group has is still a member of that group: it stands beside the others.
        else if (!levelRefused && describesItem && level is not (66 or 88) && _open.FirstOrDefault(open => open.Level < level) is { } group
                 && MemberLevel(group) is { } members && members != level)
            beside = true;
        return new Place(level, levelRefused, beside, describesItem);
    }

    /// <summary>A level-88 entry is a condition-name on the immediately superior item — not a node in the tree.
    /// <para>The association is RECORDED here — source order is a fact only this walk has — and ADJUDICATED
    /// by <see cref="Passes.CheckConditionNameAssociationsPass"/> once the forest is complete. ⛔ <see cref="_lastDescribed"/> is
    /// deliberately LEFT ALONE by this arm: SR24 exclusion a) ("Another level 88 entry") is what makes
    /// a run of consecutive 88s all associate with the one entry they follow.</para>
    /// <para>SR24 opens "Format 3 or 4 is used for each condition-name", and §2023:13.16.2 format 4 (validation) prints its
    /// condition-name in brackets, so an entry of either format, with or without a name, is recorded: what it may follow
    /// does not depend on the name. An 88 of neither format (no name and no VALID or INVALID phrase) is LevelNumberPass's to
    /// report and names no format this rule speaks of.</para></summary>
    private void BindLevel88(Core.DataDescriptionEntryContext entry)
    {
        string? condName = entry.dataName()?.GetText();
        if (condName is null && ContentValidationEntry.PhraseOf(entry) is null) return;
        _d.ConditionNameEntries.RecordConditionAssociation(condName, _lastDescribed);
        if (_lastDescribed is not { } condVar) return;
        _d.ConditionNameEntries.RefuseLevel88AfterType(condVar, condName is null ? $"the content-validation entry of '{condVar.DisplayName}'" : $"condition-name '{condName}'");
        // A TYPEDEF template's condition-names are NOT globally referenceable (§2023:13.18.58.4 GR1) — bind
        // them onto the item (so CloneItem can carry them into each TYPE reference) but keep them off
        // the global by-name index; a non-template 88 registers globally as usual (D17 inc 3). Bound
        // even when SR24 excludes the variable: the entry has been reported, and binding it keeps the
        // condition-name resolvable so the procedure division adds no cascade of "unknown name". An entry that
        // writes no name is bound for the VALIDATE statement's stage three alone (§2023:13.16.4 GR4).
        _d.ConditionNameEntries.BindCondition(entry, condVar, registerGlobal: !_rootIsTemplate);
    }

    /// <summary>A level-66 RENAMES entry is a re-grouping alias on the owning record — not a node in the storage tree.
    /// <para>A RENAMES INSIDE a TYPEDEF template is part of the type (§2023:13.18.58.4 GR1: "Subordinate data
    /// description entries, condition-name entries, and RENAMES clauses are part of the type declaration"),
    /// so it rides the TEMPLATE's root exactly as a record's level-66 entries ride the record, and
    /// ExpandType clones it onto every item the type is applied to (CloneRenamesOnto) — the level-88 arm's
    /// twin.</para>
    /// <para>The alias IS "the entry describing the item" for a level-88 entry written after it — and
    /// ISO §2023:13.16.3 SR24b then excludes it. The record it belongs to is the one this walk last opened — §2023:13.18.45.3 SR2.</para></summary>
    private void BindLevel66(Core.DataDescriptionEntryContext entry)
    {
        var owner = _rootIsTemplate ? _templateRoot : _openRecord;
        _d.RenamesEntries.ScreenRenamesPlacement(owner, entry.dataName()?.GetText() ?? "FILLER");
        _renamesBegun = true;
        _lastDescribed = _d.RenamesEntries.BindRenames(entry, owner);
    }

    private void BindItem(Core.DataDescriptionEntryContext entry, Place place)
    {
        var item = BindInPlace(entry, place);
        // CONSTANT RECORD placement. §2023:13.18.15.3 SR1: the clause may be specified only in the
        // local-storage or working-storage sections. (The same-entry SR13/SR3/SR6 conflicts are checked in
        // EntryClausePlacement.ScreenConstantRecord.)
        if (item.IsConstantRecord && section is not (EntrySection.WorkingStorage or EntrySection.LocalStorage))
            Edition.Error(DiagnosticCatalog.ConstantRecordRule, $"'{item.DisplayName}': the "
                + "CONSTANT RECORD clause may be specified only in the local-storage or working-storage "
                + $"sections ({Edition.Edition.CiteRuleFrom2014("§2014:13.18.15.2 SR1", "§2023:13.18.15.3 SR1")})");
        // (The subordinate halves — §2023:13.16.3 SR13's excluded clauses, §2023:13.18.40.3 SR32 and §2023:13.18.38.3 SR19/SR23/SR33
        // — are asked of the COMPOSED forest by CheckConstantRecordSubtrees, so a TYPE or SAME AS clone is asked too.)
        // (The VALUE clause's placement, §2023:13.18.63.3 SR12/SR16/SR25, is asked of the composed forest too, by CheckValuePlacement.)
        if (!place.Beside && !(place.LevelRefused && place.DescribesItem)) _open.Push(item);   // (a refused elementary entry is no entry's group)
        _lastDescribed = item;   // ISO §2023:13.16.3 SR24's "the entry describing the item", for a following 88
        // A TYPEDEF template's items (root + subordinates) are NOT globally referenceable (ISO §2023:13.18.58.4 GR1) —
        // keep them off ByName; the clones ExpandTypes produces ARE registered.
        if (!_rootIsTemplate) _d.RegisterName(item);
        // Every named entry is DECLARED here (§2023:8.3.2.2) — a template's subordinate data-names
        // too, although they stay off ByName; the template root's type-name is declared by RegisterTypeDecl, and
        // the clones ExpandTypes registers are the same words, already declared here.
        if (item.CobolName is { } declared && !item.IsTypedef)
            _d.Words.DeclareUserWord(declared, section == EntrySection.File && item.Level == 1
                ? UserWordKind.RecordName : UserWordKind.DataName);
    }

    /// <summary>Bind the entry and link its item, its description OPEN meanwhile: a constant the entry references that measures it or one of its
    /// ancestors (the stack items of a lower level) is the §2023:13.10.3 SR4 cycle (IsBeingDescribed / IsDescriptionOpen).</summary>
    private DataItem BindInPlace(Core.DataDescriptionEntryContext entry, Place place)
    {
        int nestLevel = place.Level == 77 ? 1 : place.Level;
        var description = _d.Demand.Open(entry, _open, nestLevel);
        try
        {
            var item = _d.DataEntries.BindEntry(entry, place.Level, place.LevelRefused, section, DescriptionInheritance.UsageHandedDownBy(
                place.Level == 77 ? null
                : place.LevelRefused && place.Beside ? NearestGroup()
                : _open.FirstOrDefault(open => open.Level < place.Level) ?? (_open.Count == 0 ? AheadOfWalkParent : null)));
            _d.Demand.Placed(entry, item);
            if (item.Level is 1 or 77) item.RootSection = section;   // DataItem.Section — a subordinate reads its root's
            // The root of a run bound AHEAD of its record's walk links to the parent the walk
            // will attach it to — so qualification, the OCCURS depth and every ancestor screen below see its
            // real chain — and joins that parent's members only when the walk reaches it (TakePreboundEntry).
            if (AheadOfWalkParent is not null && _open.Count == 0) item.Parent = AheadOfWalkParent;
            else AttachToHierarchy(item, place.Beside);
            Symbols.DataNames.EnterDataItem(item);   // the entry's symbol table entry, where it is declared (DESIGN-listing.md section 6.7.1)
            // The entry's table bounds, now that its item exists and is linked, its description still open:
            // a bound's constant may measure an entry subordinate to this one.
            BindTableBounds(item, description);
            item.Uid = _d.TakeUid();
            return item;
        }
        finally
        {
            _d.Demand.Close(description);
        }
    }

    /// <summary>⛔ AN ENTRY'S TABLE BOUNDS BIND AFTER ITS ITEM EXISTS. <c>05 A3 OCCURS K3. 10 W3 PIC
    /// X(4).</c> with <c>01 K3 CONSTANT AS LENGTH OF W3 (1).</c>: A3's OCCURS bound demands K3, and K3 measures W3, an
    /// entry subordinate to A3. §2023:13.10.3 SR4 ("The length of data-name-1 or data-name-2 shall not be dependent,
    /// directly or indirectly, upon the value of constant-name-1") is not violated — an element's length does not
    /// depend on the occurrence count — so W3 binds ahead of the walk (<see cref="DescriptionDemand.BindLaterEntriesOfOpenRecord"/>)
    /// under A3's item, which therefore exists, linked into its record and known as a table
    /// (<see cref="DataItem.TableBoundsPending"/>), before the bounds are evaluated. A3's description stays open
    /// meanwhile (<see cref="DescriptionDemand.IsDescriptionOpen"/>): a constant that measures A3 or an ancestor is the SR4 cycle.
    /// <para>Each bound is an integer literal or an integer constant-name (§2023:13.10.3 SR2), read by
    /// <see cref="IntegerOperandConstants.IntegerOperandValue"/>. The table is allocated at its MAXIMUM occurrence count — the last fixed
    /// bound (integer-2 of a Format 2 table, the sole bound of a fixed one) — per §2023:8.5.1.8; the minimum, DEPENDING,
    /// KEY and dynamic-capacity surface is the <see cref="OccursSpec"/>.</para></summary>
    private void BindTableBounds(DataItem item, DescriptionDemand.OpenDescription description)
    {
        if (!_d.Demand.TakePendingTableBounds(item, out var occ)) return;
        description.Item = item;
        string where = $"data item '{item.DisplayName}'";
        int? occurs = occ.integerOperand() is { Length: > 0 } bounds && _d.IntegerOperands.IntegerOperandValue(bounds[^1], where) is { } n
            ? n : null;
        var spec = _d.OdoBindOccursSpec(occ, where, occurs);
        // A table whose placement is refused, or whose number of occurrences is none, is no table, and a reference to it is judged by neither count.
        if (occurs is null && occ.integerOperand() is { Length: > 0 } && spec is not { IsDynamic: true } || item.OccursRefused) item.RefuseTable();
        else item.BindTableBounds(occurs, spec);
    }

    /// <summary>The nearest open entry that can have subordinate entries: the one with no description of its own.</summary>
    private DataItem? NearestGroup() => _open.FirstOrDefault(static open => open is { Pic: null, TypeRefName: null, SameAs: null });

    /// <summary>An item bound ahead of the walk whose refused level-number gives it a place beside its neighbours: an entry written after it
    /// belongs where it would without it.</summary>
    private static bool StandsBeside(DataItem item) => item is { LevelRefused: true, Pic: not null };

    /// <summary>The level-number the group's immediate members have, by the first one that states its own.</summary>
    private static int? MemberLevel(DataItem group) => group.Children.FirstOrDefault(static member => !member.LevelRefused)?.Level;

    /// <summary>The level of a header whose own level-number is refused and whose first subordinate has level <paramref name="below"/>. The open
    /// entry that <paramref name="below"/> would join without the header is the header's group when it has no member yet. Otherwise the header is
    /// that entry's neighbour: an elementary entry has no members, and the members of a group are at one level, which
    /// <paramref name="below"/> cannot be if the header is one of them.</summary>
    private int HeaderLevel(int below) => _open.FirstOrDefault(open => open.Level < below) is not { } open ? 1
        : open is { Pic: null, TypeRefName: null, SameAs: null } && MemberLevel(open) is null && below - 1 > open.Level ? below - 1
        : open.Level;

    /// <summary>Place a bound item in the level hierarchy: pop the stack to the nearest open item of a lower level, then
    /// root the item there or join it to that item's members, with the hierarchy rules each placement asks.</summary>
    private void AttachToHierarchy(DataItem item, bool standsBeside)
    {
        // Level 77 is an INDEPENDENT elementary item (ISO §2023:13.18.38): always top-level, like 01, regardless of its
        // numeric value. Treat it as level 1 for the nesting pop so it attaches as a ROOT — never nested under an
        // open subordinate item just because 77 > that item's level (which would mis-qualify every later reference).
        int nestLevel = item.Level == 77 ? 1 : item.Level;
        // (An entry that stands beside its neighbours closes none of them: it joins the group its level states, or, when its level-number is
        // refused, the nearest one.)
        var beside = !standsBeside ? null : item.LevelRefused ? NearestGroup() : _open.FirstOrDefault(open => open.Level < nestLevel);
        while (beside is null && _open.Count > 0 && _open.Peek().Level >= nestLevel) _open.Pop();
        if (_open.Count == 0) AttachRoot(item);
        else AttachMember(item, beside ?? _open.Peek());
    }

    private void AttachRoot(DataItem item)
    {
        _renamesBegun = false;   // a new record (or 77): the previous record's RENAMES entries are over
        // A METHOD's record or type declaration is the method's from here on: every name
        // declared under it joins the method's own scope (NameScopeOf), never the class's.
        if (_d.Oo.BindingMethod is { } owner) _d.Oo.RootOwner[item] = owner;
        // A TYPEDEF entry is a type DECLARATION (ISO §2023:13.18.58; D17): a named level-01 template that
        // allocates NO storage — declared by TypeNames.DeclareType (ForestSlice.TypeDeclarations), kept OFF Roots (and off ByName).
        _rootIsTemplate = item.IsTypedef;
        _templateRoot = item.IsTypedef ? item : null;
        if (item.IsTypedef)
        {
            RegisterTypeDecl(item);
            return;
        }
        // A 01/77 emits as a Program-level static field — its C# name must be unique across every root
        // (FILE SECTION records and WORKING-STORAGE alike), so record it in the shared scope.
        item.ClrName = CsNames.Allocate(item.ClrName, rootNames);
        if (!OutOfOrder) _d.State.Forest.AddRoot(item);   // an out-of-order record joins the forest at its source position
        _newRoots.Add(item);
        _openRecord = item;
    }

    private void AttachMember(DataItem item, DataItem parent)
    {
        if (item.IsTypedef)   // §2023:13.18.58 SR — a TYPEDEF is a level-01 entry only, never a subordinate.
            Edition.Error(DiagnosticCatalog.TypeDeclarationShape, $"TYPEDEF on '{item.DisplayName}': the TYPEDEF clause "
                + "shall be specified only in a level-01 record-description entry (ISO " + Edition.Edition.CiteFrom2002("§2002:13.16.56", "§2023:13.18.58", y2014: "§2014:13.18.58") + ")");
        // ⛔ ONE LEVEL-NUMBER FOR ALL OF A GROUP'S IMMEDIATE MEMBERS. The pop loop
        // already guarantees §2023:8.5.1.3.2's "greater than"; this is the "numerically equal" half — `01 G. 05 A.
        // 03 B.` would bind B under G beside A, two members of one group at two levels. The first member sets the
        // group's level. The report arm asks the same rule (ScreenReportLevelNumbers).
        if (!item.LevelRefused)
            _d.EntryLevels.ScreenImmediateMemberLevel(MemberLevel(parent), item.Level, $"'{item.DisplayName}'", $"the group '{parent.DisplayName}'");
        if (_renamesBegun && !item.LevelRefused) _d.RenamesEntries.ScreenEntryAfterRenames(item.CobolName);   // §2023:13.18.45.3 SR2
        // §2023:13.18.57.3 SR2: a TYPE-clause entry shall not be followed immediately by
        // a subordinate entry — the entry IS the whole type (§2023:13.18.57.4 GR1). Without this the explicit
        // subordinate merges ahead of the cloned members (a silent-wrong record image for a group type; a
        // member-on-a-string CS1061 leak for an elementary type).
        if (parent.TypeRefName is not null)
            Edition.Error(DiagnosticCatalog.TypeEntryFollowedBySubordinate, $"'{item.DisplayName}': a data description entry that "
                + "specifies a TYPE clause shall not be followed immediately by a subordinate entry "
                + Edition.Edition.Cite("", "(ISO §2023:13.18.57.3 SR2)", y2002: "(ISO §2002:13.16.55.2 SR2)",
                        y2014: "(ISO §2014:13.18.57.2 SR2)"));
        // A member name need only be unique within its containing struct — AddMember allocates it there,
        // clear of the struct's own members too.
        item.Parent = parent;
        parent.AddMember(item);
    }

    /// <summary>Register a TYPEDEF type declaration (ISO §2023:13.18.58; data-model D17): a named level-01 template.
    /// SR checks (→ COBOL1529): the entry shall be level-01 and named (not FILLER), and the type-name unique.</summary>
    private void RegisterTypeDecl(DataItem item)
    {
        if (item.Level != 1)
            Edition.Error(DiagnosticCatalog.TypeDeclarationShape, $"TYPEDEF '{item.DisplayName}': a type declaration shall be a "
                + "level-01 data description entry (ISO " + Edition.Edition.CiteFrom2002("§2002:13.14.2 SR14", "§2023:13.16.3 SR15", y2014: "§2014:13.16.2 SR15") + ")");
        if (item.CobolName is null)
        {
            Edition.Error(DiagnosticCatalog.TypeDeclarationShape, "a TYPEDEF entry shall be named (not FILLER): the TYPEDEF clause may be "
                + "specified only in an entry whose level-number is 1 and that writes a data-name, which names the type (ISO "
                + Edition.Edition.CiteFrom2002("§2002:13.14.2 SR14", "§2023:13.16.3 SR15", y2014: "§2014:13.16.2 SR15") + ")");
            return;
        }
        if (item.RedefinesTargetName is not null)
            Edition.Error(DiagnosticCatalog.TypeDeclarationShape, $"TYPEDEF '{item.DisplayName}': the REDEFINES clause shall not be "
                + "specified in the same data description entry as the TYPEDEF clause (ISO " + Edition.Edition.CiteFrom2002("§2002:13.14.2 SR3", "§2023:13.16.3 SR3", y2014: "§2014:13.16.2 SR3") + ")");
        // §2023:13.18.58.3 SR1 (an elementary subject shall not specify STRONG) is asked when the declaration is
        // COMPLETED (ExpandTemplate): a subject that is elementary through its own TYPE clause has no PICTURE yet
        // here.
        _d.Words.DeclareUserWord(item.CobolName, UserWordKind.TypeName);   // the template is off ByName, so RegisterName never sees it
        // The declaring element's own table: a method's type-name is local to the method (§2023:8.4.6.2.2),
        // so it neither collides with nor replaces its object's of the spelling.
        if (!Symbols.Types.DeclareType(item, item.CobolName, _d.ScopeOf(item)))
            Edition.Error(DiagnosticCatalog.TypeDeclarationShape, $"duplicate type-name '{item.DisplayName}' — a type-name shall be unique "
                + "(ISO " + Edition.Edition.CiteFrom2002("§2002:13.16.56", "§2023:13.18.58", y2014: "§2014:13.18.58") + ")");
    }
}
