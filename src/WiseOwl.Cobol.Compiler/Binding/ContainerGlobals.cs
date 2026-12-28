// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Procedure;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// What one program offers to the programs it contains, directly and indirectly: every GLOBAL name it and the programs round it declare, by word, the C# member names its global storage occupies, and the
/// items a contained program's statements can reach. One object for the program, filled when the first contained program asks (<see cref="Offer"/>), once the program's data division is bound, and shared by
/// all of them, so a contained program costs what it names and not what its containers declare.
/// <para>§2023:8.4.6.2.1 GR1 puts all the global names of every container in the set of names a reference is resolved in. The words are one map: this program's over those of the program round it, which it
/// shares, so a program costs what it declares itself however deep it stands. A contained program's name tables ask it for a word when the word is looked up (<see cref="InheritedGlobals.Declarations"/>); the
/// questions that name no word have their own chains here, of the programs that have an answer alone (<see cref="GlobalTier{T}"/>).</para>
/// </summary>
internal sealed class ContainerGlobals(DataBinder container)
{
    private ImmutableDictionary<CobolName, GlobalDeclarations>? _named;

    /// <summary>What the program that directly contains this one offers, or null for an outermost program.</summary>
    internal ContainerGlobals? Outer => container.State.Inherited.Container;

    /// <summary>The containment level of this program (<see cref="Containment.Level"/>).</summary>
    internal int Level => container.State.Containment.Level;

    /// <summary>This program's validation clauses as its own division binds them.</summary>
    internal ValidationClauseBindings ValidationClauses => container.State.ValidationBindings;

    /// <summary>Whether this program or one round it declares a GLOBAL constant.</summary>
    internal bool HasConstants { get; private set; }

    /// <summary>Whether this program or one round it declares a GLOBAL screen record.</summary>
    internal bool HasScreens { get; private set; }

    /// <summary>The GLOBAL files with a LINAGE clause.</summary>
    internal GlobalTier<FileModel>? LinageFiles { get; private set; }

    /// <summary>The files, GLOBAL or not, whose LINAGE clause was refused where it is written.</summary>
    internal GlobalTier<FileModel>? RefusedLinageFiles { get; private set; }

    /// <summary>The GLOBAL files an APPLY COMMIT clause puts under commit control.</summary>
    internal GlobalTier<FileModel>? CommitFiles { get; private set; }

    /// <summary>The nearest file with a LINAGE clause and no GLOBAL clause: no name of a contained program, it words a refusal.</summary>
    internal FileModel? LocalLinageFile { get; private set; }

    /// <summary>The nearest report with no GLOBAL clause: no name of a contained program, it words a refusal.</summary>
    internal ReportModel? LocalReport { get; private set; }

    /// <summary>The items the FILE STATUS clauses of this program's files and its containers' name. A file need not be GLOBAL for the item to be named in a contained program: the item's own GLOBAL clause makes
    /// it a name there.</summary>
    internal ImmutableHashSet<DataItem> FileStatusItems { get; private set; } = [];

    /// <summary>What the USE declaratives apply to that a statement of a contained program can select in this program and those round it: only those written with the GLOBAL phrase (§1985:X.5.5.4 GR1 b:
    /// "The declarative in which the GLOBAL phrase is specified and which is within the program directly containing the
    /// program which was last examined for a qualifying declarative", applied outward by GR1 c; the run time's outward walk
    /// selects the same set, <c>UseTierEmitter.EmitScopeTiers</c>' globalOnly). A container's declarative without GLOBAL is
    /// never executed for a contained program's statement, so it is not applicable to it.</summary>
    internal UseCoverage Uses { get; private set; } = UseCoverage.None;

    /// <summary>The GLOBAL entries with VALIDATE-STATUS clauses.</summary>
    internal StatusEntries Statuses { get; private set; } = StatusEntries.None;

    /// <summary>This program's procedure division is bound, with <paramref name="declaratives"/>, and its validation clauses are screened; the programs it contains bind theirs after it.</summary>
    internal void OfferProcedure(IEnumerable<BoundDeclarative> declaratives)
    {
        Uses = (Outer?.Uses ?? UseCoverage.None).With(declaratives.Where(static d => d.Global));
        Statuses = (Outer?.Statuses ?? StatusEntries.None).With(StatusEntries.Of(ValidationClauses, container: true).Where(static e => e.Clauses.Item.IsGlobalName));
    }

    /// <summary>This program's data division is bound: its GLOBAL names are offered from now on. The first contained program asks it; a later one adds nothing.</summary>
    internal void Offer()
    {
        if (_named is not null) return;
        var outer = Outer;
        var named = (outer?._named ?? ImmutableDictionary<CobolName, GlobalDeclarations>.Empty).ToBuilder();
        List<GlobalDeclarations> own = [];
        var state = container.State;

        List<DataItem> records = [.. container.Linkage.GlobalRoots.Where(static g => g.CobolName is not null)];
        foreach (var record in records) IndexData(record, Of);

        List<DataItem> types = [.. container.Symbols.Types.GlobalDeclarations];
        foreach (var type in types)
        {
            Of(NameKeys.Key(type.CobolName!)).TypeDeclaration ??= type;
            TypeMembers.Collect(type, word => Of(word).TypeMembers);
        }

        HasConstants = outer?.HasConstants == true;
        foreach (var (name, constant) in container.Symbols.Constants.GlobalConstants)
        {
            Of(name).Constant = constant;
            HasConstants = true;
        }

        List<FileModel> files = [];
        foreach (var file in state.Files.Declared)
        {
            var name = Of(NameKeys.Key(file.CobolName));
            if (!file.IsGlobal)
            {
                name.LocalFiles.Add(file);
                continue;
            }
            files.Add(file);
            name.Files.Add(file);
            foreach (var key in FileNames.RecordKeyNamesDeclared(file)) Of(key).KeyedFiles.Add(file);
        }
        LinageFiles = GlobalTier<FileModel>.Over(outer?.LinageFiles, files.Where(static f => f.Linage is not null));
        CommitFiles = GlobalTier<FileModel>.Over(outer?.CommitFiles, files.Where(static f => f.SubjectToApplyCommit));
        RefusedLinageFiles = GlobalTier<FileModel>.Over(outer?.RefusedLinageFiles, state.Files.Declared.Where(FileNames.IsLinageRefused));
        LocalLinageFile = state.Files.Declared.FirstOrDefault(static f => f is { IsGlobal: false, Linage: not null }) ?? outer?.LocalLinageFile;
        FileStatusItems = (outer?.FileStatusItems ?? ImmutableHashSet.Create<DataItem>(ReferenceEqualityComparer.Instance)).Union(state.Files.Declared.Select(static f => f.FileStatusItem).OfType<DataItem>());

        List<ReportModel> reports = [.. state.Reports.Declared.Where(static r => r.IsGlobal)];
        foreach (var report in reports)
        {
            Of(NameKeys.Key(report.Name)).Reports.Add(report);
            foreach (var entry in report.NamedEntries) Of(NameKeys.Key(entry.Name!)).ReportEntries.Add((report, entry));
        }
        LocalReport = state.Reports.Declared.FirstOrDefault(static r => !r.IsGlobal) ?? outer?.LocalReport;

        List<ScreenModel> screens = [.. state.Screens.Declared.Where(static s => s.IsGlobal)];
        foreach (var screen in screens)
            foreach (var item in screen.Items)
                if (item.Name is { } name) Of(NameKeys.Key(name)).ScreenItems.Add(item);
        HasScreens = screens.Count != 0 || outer?.HasScreens == true;

        state.Containment.Offer([.. records, .. types, .. files, .. reports, .. screens]);
        foreach (var declarations in own) declarations.Settle();
        _named = named.ToImmutable();

        // This program's declarations of a word, over those of the programs round it.
        GlobalDeclarations Of(CobolName word)
        {
            if (!named.TryGetValue(word, out var declarations) || declarations.Level != Level) own.Add(named[word] = declarations = new(Level, declarations));
            return declarations;
        }
    }

    /// <summary>What the nearest program that declares <paramref name="name"/> as a GLOBAL name offers under it, this program or one round it, or null when none does.</summary>
    internal GlobalDeclarations? Named(CobolName name) =>
        (_named ?? throw new InvalidOperationException("the names of a containing program are read before it offers them")).GetValueOrDefault(name);

    /// <summary>Every name <paramref name="item"/> and its subordinates declare: every data-name (§2023:8.4.6.2.2: "All data-names and screen-names subordinate to a global name are global
    /// names"), every condition-name associated with one ("All condition-names associated with a global name are global names"), every level-66 RENAMES of the record, and, by §2023:8.4.6.2.3,
    /// "the scope of an index-name is identical to that of the data-name that names the table", every index-name, and the register of every named OCCURS DYNAMIC CAPACITY phrase, which
    /// §2023:13.18.38.3 SR30 treats "as though implicitly defined at the same level as the entry containing the OCCURS clause", subordinate to the global record, so a global name. These are every
    /// name class a data description entry declares, and the list is total: a name table the binder gains is asked here or excluded with its reason. A register the container refused (SR30's
    /// COBOL1523) failed that compile and is not offered.</summary>
    private static void IndexData(DataItem item, Func<CobolName, GlobalDeclarations> of)
    {
        if (item.CobolName is { } name) of(NameKeys.Key(name)).Items.Add(item);
        foreach (var condition in item.Own88s) of(NameKeys.Key(condition.Name)).Conditions.Add(condition);
        foreach (var index in item.Indexes) of(NameKeys.Key(index.Name)).Indexes.Add(index);
        if (item.OccursSpec is { CapacityName: { } capacity, CapacityRegister: not null }) of(NameKeys.Key(capacity)).CapacityTables.Add(item);
        foreach (var child in item.Children) IndexData(child, of);
        foreach (var renames in item.Renames66) IndexData(renames, of);
    }

    private ImmutableHashSet<string>? _memberNames;
    private ImmutableHashSet<DataItem>? _reachable;

    /// <summary>Whether a member of this program's class, or of one round it, that a contained program's class may declare as a bridge, or the stem one is spelled from, has the name <paramref name="member"/>
    /// (<see cref="LinkageBinder.InheritedMemberNamesOf"/>): a root of the contained program spelled like it takes another C# name.</summary>
    internal bool HoldsMember(string member) => MemberNames.Contains(member);

    private ImmutableHashSet<string> MemberNames =>
        _memberNames ??= (Outer?.MemberNames ?? ImmutableHashSet.Create<string>(StringComparer.Ordinal)).Union(BridgedRoots().SelectMany(container.Linkage.InheritedMemberNamesOf));

    /// <summary>The roots whose storage a contained program's class reaches: the named GLOBAL roots and, after them, the roots this program's GLOBAL files' own clauses and its GLOBAL entries' DEFAULT and
    /// DESTINATION clauses name (<see cref="DataForests.GlobalOperandRoots"/>). The second kind is reached by a contained program's I-O statements on the file and by the stage two of its VALIDATE
    /// statements on a GLOBAL record, never by a name it writes (ISO §2023:13.18.27.4 GR2), so it is bridged and placed and is not offered as a name. That list excludes every global record, so no root is listed twice.</summary>
    internal IEnumerable<DataItem> BridgedRoots() => container.Linkage.GlobalRoots.Where(static g => g.CobolName is not null).Concat(container.Forests.GlobalOperandRoots());

    /// <summary>Whether a contained program's statement can ask a place of <paramref name="item"/>: an item of <see cref="DataForests.GlobalPlaceableItems"/>, the register of a sum counter of a GLOBAL report
    /// or the register of a CAPACITY phrase, of this program or of one round it. Asked when every element of the group is bound.</summary>
    internal bool Reaches(DataItem item) => Reachable.Contains(item);

    private ImmutableHashSet<DataItem> Reachable =>
        _reachable ??= (Outer?.Reachable ?? ImmutableHashSet.Create<DataItem>(ReferenceEqualityComparer.Instance)).Union(container.Forests.GlobalPlaceableItems()
            .Concat(DataForests.SumCounterRegistersOf(container.State.Reports.Declared.Where(static r => r.IsGlobal))).Concat(container.Symbols.CapacityRegisters.ReferenceableRegisters));
}
