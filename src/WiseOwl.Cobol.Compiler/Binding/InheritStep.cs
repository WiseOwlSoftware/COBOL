// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Compiler.Binding.Procedure;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE INHERITANCE MERGE of a contained program (docs/rearchitecture/DESIGN-architecture-review.md §8.3 (1)): ISO §2023:13.18.27.4 GR1 ("A constant-name, data-name, file-name, report-name, or screen-name described using a
/// GLOBAL clause is a global name") and GR2 (a program contained directly or indirectly within the program that describes
/// a global name "may reference that name without describing it again"), with §2023:8.4.6.2.1 GR3's nearest-declaration rule.
/// The containers are read nearest first, and a parent binds before its children, so each container is complete when its
/// child reads it. Run by <c>UnitDataBinder.Bind</c> for every program unit, in two halves:
/// <list type="bullet">
/// <item><see cref="Seed"/>, BEFORE the unit's first data phase, because the unit's own data division reads it: the
/// containers' GLOBAL constant-names (compile-time substitutions), type declarations (<c>ExpandTypes</c>), file-names,
/// record areas, screens, reports and data names, and the C# member names their GLOBAL roots occupy.</item>
/// <item><see cref="Merge"/>, AFTER the unit's data phases and before its procedure division binds: the formals'
/// omitted-argument guards and the GLOBAL bridges (the C# half of every inherited root).</item>
/// </list>
/// Every inherited name joins the unit's tables with its container's distance, and which one a reference names is decided at the
/// reference (<see cref="SymbolTable.NearerNameHides"/>, §2023:8.4.6.2.1 GR3), so this step drops nothing. Its slice is <see cref="InheritedGlobals"/>; a lookup reads the unit's own declarations first and that slice after.
/// </summary>
internal static class InheritStep
{
    /// <summary>Write the seed half of <paramref name="unit"/>'s inheritance into <paramref name="data"/>, its binder,
    /// before <c>DataBinder.Bind</c>. An outermost unit has no container and is left as it was.</summary>
    public static void Seed(BoundUnit unit, DataBinder data, ElementBinders binders)
    {
        var inherited = data.State.Inherited;
        // The containers' GLOBAL reports (§2023:13.18.27.3 SR1e / §2023:13.18.27.4 GR1–GR2) and GLOBAL data roots.
        inherited.OfferContainerGlobals(ContainerGlobalReportsOf(unit, binders), [.. ContainerGlobalRootsOf(unit, binders).Select(r => (r.Root, r.Depth))],
            ContainerClausesOf(unit, binders));
        int depth = 0;   // the containment distance, 1 for the parent
        for (var anc = unit.Parent; anc is not null; anc = anc.Parent)
        {
            // The container's GLOBAL constant-names — compile-time substitutions, so they join BEFORE
            // this unit binds. EVERY container, nearest first (the nearest global declaration wins): an intermediate program's own NON-global declaration of the name hides
            // nothing from the programs it contains.
            data.Symbols.Constants.InheritConstants(binders.Of(anc).Data.Symbols.Constants, ++depth);
            // …its GLOBAL type declarations (§2023:13.18.58.4 GR3; §2023:8.4.6.2.2): ExpandTypes runs inside the
            // unit's first data phase, so a TYPE clause there already sees the container's type-name.
            data.Symbols.Types.InheritTypeDeclarations(binders.Of(anc).Data.Symbols.Types, depth);
            // …and its files' names (§2023:13.18.27.4 GR1): the data division's own resolutions ask whether a name that is no
            // data item IS a visible file-name.
            data.Symbols.Files.InheritFiles(binders.Of(anc).Data.State.Files.Declared, binders.Of(anc).Data.Linkage.GlobalRoots, depth);
            inherited.NoteContainerReports(binders.Of(anc).Data.State.Reports.Declared);
            // …and its GLOBAL screen records (§2023:13.18.27.4 GR1; "All data-names and screen-names subordinate to a global name
            // are global names", §2023:8.4.6.2.2): the record is the container's own, reached Depth programs out, and its
            // screen-names are names this unit can write.
            foreach (var record in binders.Of(anc).Data.State.Screens.Declared)
                if (record.IsGlobal && data.State.Screens.Depth(record) == 0)
                {
                    data.State.Screens.Inherit(record, depth);
                    data.Symbols.DataNames.DeclareScreenNames(null, record.Items.Select(item => item.Name).OfType<string>());
                }
        }
        // …and the names of its GLOBAL reports and data (§2023:13.18.27.4 GR1), so the unit's own clauses that name one see it.
        data.ReportSection.InheritContainerReports();
        data.InheritContainerGlobalData();
        // The member names every container's GLOBAL root will occupy in this unit's class: the bridges are
        // emitted for every global root (Merge), so a LOCAL root spelled like one (the §2023:8.4.6.2.1 GR3a shadowing case)
        // must take another C# name — its stem too, or a member DERIVED from the stem (a REDEFINES backing) would re-spell
        // the bridge (LinkageBinder.InheritedMemberNamesOf).
        foreach (var (anc, g, _) in ContainerBridgedRootsOf(unit, binders))
            data.ReserveInheritedMemberNames(binders.Of(anc).Data.Linkage.InheritedMemberNamesOf(g));
    }

    /// <summary>Write the merge half of <paramref name="unit"/>'s inheritance, after its data phases: its binder is
    /// <c>unit.Data</c>, <paramref name="kind"/> its source-element kind and <paramref name="checking"/> what the group
    /// can enable.</summary>
    public static void Merge(BoundUnit unit, SourceElementKind kind, GroupChecking checking, ElementBinders binders, int editionYear)
    {
        var data = binders.Of(unit).Data;
        // The formals' *-ARG-OMITTED guards, set BEFORE any contained program binds (a parent binds before
        // its children), so the GLOBAL bridge below can carry a guarded root's presence member.
        OmittedArgumentBinder.MarkFormals(data.Linkage.Formals, kind, checking, editionYear);

        var bridgedMembers = new HashSet<string>(StringComparer.Ordinal);
        foreach (var (anc, g, depth) in ContainerBridgedRootsOf(unit, binders))
        {
            // The root's NAMES are inherited already (Seed); what is left here is the C# half. Every container
            // member a reference to the root can render, from the ONE list the container's binder owns (spelling the per-residence arms here
            // would miss the carrier-resident formal and the BASED item's address pointer). A local root never collides with a bridge's member name:
            // ReserveInheritedMemberNames ran in Seed. A SET keyed on the emitted member: two global roots
            // can name ONE member — the records of a GLOBAL FD share a Tier-B class's backing, a GLOBAL redefiner and its
            // anchor share one field — and a member declared twice is CS0102. The member names are unique along the
            // container chain (ReserveInheritedMemberNames), so equal names are the same member.
            var container = binders.Of(anc).Data;
            foreach (var bridge in container.Linkage.GlobalBridgesOf(g, member => container.State.StorageTier.AnchorOf(member, depth)))   // consumed here, within this iteration
                if (bridgedMembers.Add(bridge.MemberClrName)) unit.Bridges.Add(bridge);
        }
    }

    /// <summary>The third half of <paramref name="unit"/>'s inheritance, before its procedure division binds and after every container's: the
    /// bridges of the temporaries each container's screen of its GLOBAL entries' validation clauses made
    /// (<see cref="ValidationClauseBindings.ScreenTemps"/>). The operands and conditions that screen binds are the ones a VALIDATE statement of this
    /// unit moves through and evaluates (§2002:14.8.46.3 GR6), function activations and the §2023:15.4 temporaries of their identification
    /// included, so the temporaries they read and write are the container's, reached as its GLOBAL roots are. They exist only once the
    /// container's procedure phase has run, which is why <see cref="Merge"/> cannot bridge them; their names are the container's own uid band's, so
    /// no name of this unit spells one.</summary>
    public static void BridgeScreenTemps(BoundUnit unit, ElementBinders binders)
    {
        var bridgedMembers = unit.Bridges.Select(b => b.MemberClrName).ToHashSet(StringComparer.Ordinal);
        int depth = 0;
        for (var anc = unit.Parent; anc is not null; anc = anc.Parent)
        {
            depth++;
            var container = binders.Of(anc).Data;
            int d = depth;
            foreach (var temp in container.State.ValidationBindings.ScreenTemps)
                foreach (var bridge in container.Linkage.GlobalBridgesOf(temp, member => container.State.StorageTier.AnchorOf(member, d)))
                    if (bridgedMembers.Add(bridge.MemberClrName)) unit.Bridges.Add(bridge);
        }
    }

    /// <summary>⛔ THE ONE LIST OF A UNIT'S INHERITED GLOBAL DATA ROOTS: every named GLOBAL root of every container of
    /// <paramref name="unit"/>, nearest container first, each with its container and how many containment levels out it
    /// lives (the nesting distance ISO §2023:8.4.6.2.1 GR3) selects on). EVERY global root joins, shadowed spelling or not: §2023:8.4.6.2.1 GR1 puts "all global names that are defined in source element A and in any source
    /// elements that directly or indirectly contain source element A" in the set, and §2023:8.4.6.2.2 makes every data-name
    /// subordinate to a global name a global name in its own right — so a local 01 G hides the container's G, never its
    /// subordinate Y. WHICH candidate a reference names is §2023:8.4.6.2.1 GR3's nearest-declaring-element rule, applied after
    /// qualification (DataNames.NearestDeclaring); the depth is what it reads. The names are inherited from it by
    /// <c>DataBinder.InheritContainerGlobalData</c>, the C# bridges are built from it by <see cref="Merge"/>.</summary>
    private static List<(BoundUnit Container, DataItem Root, int Depth)> ContainerGlobalRootsOf(BoundUnit unit, ElementBinders binders)
    {
        var roots = new List<(BoundUnit Container, DataItem Root, int Depth)>();
        int depth = 0;
        for (var anc = unit.Parent; anc is not null; anc = anc.Parent)
        {
            depth++;
            foreach (var g in binders.Of(anc).Data.Linkage.GlobalRoots)
                if (g.CobolName is not null)
                    roots.Add((anc, g, depth));
        }
        return roots;
    }

    /// <summary>⛔ THE ONE LIST OF THE CONTAINER ROOTS A UNIT'S CLASS BRIDGES (the C# half, <see cref="Merge"/>) AND WHOSE
    /// MEMBER NAMES IT RESERVES (<see cref="Seed"/>): the inherited GLOBAL roots (<see cref="ContainerGlobalRootsOf"/>) and,
    /// after them, the roots a container's GLOBAL files' own clauses and its GLOBAL entries' DEFAULT and DESTINATION clauses name
    /// (<see cref="DataForests.GlobalOperandRoots"/>). The second kind is reached by the unit's I-O
    /// statements on the file and by the stage two of its VALIDATE statements on a GLOBAL record, never by a name it writes (ISO
    /// §2023:13.18.27.4 GR2), so it is bridged and placed and is not offered as a name.</summary>
    private static List<(BoundUnit Container, DataItem Root, int Depth)> ContainerBridgedRootsOf(BoundUnit unit, ElementBinders binders)
    {
        var roots = ContainerGlobalRootsOf(unit, binders);
        int depth = 0;
        for (var anc = unit.Parent; anc is not null; anc = anc.Parent)
        {
            depth++;
            // GlobalOperandRoots excludes every global record, so no root is listed twice.
            roots.AddRange(binders.Of(anc).Data.Forests.GlobalOperandRoots().Select(root => (anc, root, depth)));
        }
        return roots;
    }

    /// <summary>The DEFAULT and DESTINATION clauses of every container of <paramref name="unit"/>, nearest container first
    /// (<see cref="InheritedGlobals.ContainerValidationClauses"/>): each container's own <see cref="ValidationClauseBindings"/>, whose written
    /// clauses its data division recorded before this unit is seeded and whose bound operands its procedure phase records before this unit's
    /// procedure division binds (a container precedes the programs it contains in both phases).</summary>
    private static List<ValidationClauseBindings> ContainerClausesOf(BoundUnit unit, ElementBinders binders)
    {
        var clauses = new List<ValidationClauseBindings>();
        for (var anc = unit.Parent; anc is not null; anc = anc.Parent)
            clauses.Add(binders.Of(anc).Data.State.ValidationBindings);
        return clauses;
    }

    /// <summary>The GLOBAL report description entries of every container of <paramref name="unit"/>, nearest container
    /// first, each with how many containment levels out it lives (the <c>__outer</c> chain length a reference to its
    /// storage renders through, <see cref="ReportScope.Depth"/>). Like a GLOBAL FD, the report is SHARED, never
    /// re-declared: the child's verbs hold the container's <see cref="ReportModel"/> (ISO §2023:13.18.27.4 GR1–GR2).</summary>
    private static List<(ReportModel Report, int Depth)> ContainerGlobalReportsOf(BoundUnit unit, ElementBinders binders)
    {
        var reports = new List<(ReportModel Report, int Depth)>();
        int depth = 0;
        for (var anc = unit.Parent; anc is not null; anc = anc.Parent)
        {
            depth++;
            foreach (var r in binders.Of(anc).Data.State.Reports.Declared)
                if (r.IsGlobal)
                    reports.Add((r, depth));
        }
        return reports;
    }
}
