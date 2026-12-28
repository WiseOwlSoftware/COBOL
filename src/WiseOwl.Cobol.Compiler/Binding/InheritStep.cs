// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Compiler.Binding.Procedure;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The inheritance merge of a contained program: ISO §2023:13.18.27.4 GR1 ("A constant-name, data-name, file-name, report-name, or screen-name described using a
/// GLOBAL clause is a global name") and GR2 (a program contained directly or indirectly within the program that describes
/// a global name "may reference that name without describing it again"), with §2023:8.4.6.2.1 GR3's nearest-declaration rule.
/// The containers are read nearest first, and a parent binds before its children, so each container is complete when its
/// child reads it. <c>UnitDataBinder.Bind</c> runs two halves for every program unit:
/// <list type="bullet">
/// <item><see cref="Seed"/>, before the unit's first data phase, because the unit's own data division reads it: the
/// containers' GLOBAL constant-names (compile-time substitutions), type declarations (<c>ExpandTypes</c>), file-names,
/// record areas, screens and reports, and its way to their GLOBAL data by name (<see cref="ContainerGlobals"/>).</item>
/// <item><see cref="Merge"/>, after the unit's data phases and before its procedure division binds: the formals'
/// omitted-argument guards and the containing program's table of bridged members (the C# half of every inherited root).</item>
/// </list>
/// The procedure bind pass then runs <see cref="OfferScreenTemps"/> for the temporaries that exist only once a container's procedure
/// phase has run.
/// Every inherited name joins the unit's tables with its container's distance, a data-name when it is first looked up, and which one a reference names is decided at the
/// reference (<see cref="NameTables.SymbolTable.NearerNameHides"/>, §2023:8.4.6.2.1 GR3), so this step drops nothing. Its slice is
/// <see cref="InheritedGlobals"/>; a lookup reads the unit's own declarations first and that slice after.
/// </summary>
internal static class InheritStep
{
    /// <summary>Write the seed half of <paramref name="unit"/>'s inheritance into <paramref name="data"/>, its binder,
    /// before <c>DataBinder.Bind</c>. An outermost unit has no container and is left as it was.</summary>
    public static void Seed(BoundUnit unit, DataBinder data, ElementBinders binders)
    {
        var inherited = data.State.Inherited;
        // The containers' GLOBAL reports (§2023:13.18.27.3 SR1e / §2023:13.18.27.4 GR1–GR2) and GLOBAL data roots.
        inherited.OfferContainerGlobals(unit.Parent is { } parent ? binders.Of(parent).Data.Globals : null, ContainerGlobalReportsOf(unit, binders), ContainerClausesOf(unit, binders));
        // The containers' GLOBAL data by name: a word is looked up in them when the unit's own division names it (§2023:13.18.27.4 GR1, GR2).
        if (unit.Parent is not null) data.InheritContainerGlobalData(binders.Of(unit.Parent).Data);
        int depth = 0;   // the containment distance, 1 for the parent
        for (var anc = unit.Parent; anc is not null; anc = anc.Parent)
        {
            // The container's GLOBAL constant-names: compile-time substitutions, so they join before
            // this unit binds. Every container, nearest first (the nearest global declaration wins): an intermediate program's own
            // non-global declaration of the name hides nothing from the programs it contains.
            data.Symbols.Constants.InheritConstants(binders.Of(anc).Data.Symbols.Constants, ++depth);
            // …its GLOBAL type declarations (§2023:13.18.58.4 GR3; §2023:8.4.6.2.2): ExpandTypes runs inside the
            // unit's first data phase, so a TYPE clause there already sees the container's type-name.
            data.Symbols.Types.InheritTypeDeclarations(binders.Of(anc).Data.Symbols.Types);
            // …and its files' names (§2023:13.18.27.4 GR1): the data division's own resolutions ask whether a name that is no
            // data item is a visible file-name.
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
        // …and the names of its GLOBAL reports (§2023:13.18.27.4 GR1), so the unit's own clauses that name one see it.
        data.ReportSection.InheritContainerReports();
    }

    /// <summary>Write the merge half of <paramref name="unit"/>'s inheritance, after its data phases: its binder is
    /// <c>unit.Data</c>, <paramref name="kind"/> its source-element kind and <paramref name="checking"/> what the group
    /// can enable.</summary>
    public static void Merge(BoundUnit unit, SourceElementKind kind, GroupChecking checking, ElementBinders binders, int editionYear)
    {
        var data = binders.Of(unit).Data;
        // The formals' *-ARG-OMITTED guards, set before any contained program binds (a parent binds before
        // its children), so the GLOBAL bridge below can carry a guarded root's presence member.
        OmittedArgumentBinder.MarkFormals(data.Linkage.Formals, kind, checking, editionYear);

        // The members a reference to a GLOBAL root of the containing program can render, from the one list its binder owns: one table for every program it contains, and a class declares the
        // bridges its code names. A local root never collides with a bridge's member name (CsNameScope.HeldOutside).
        if (unit.Parent is { GlobalMembers: null } container)
        {
            var from = binders.Of(container).Data;
            container.GlobalMembers = new GlobalMembers(from.State.StorageTier);
            container.GlobalMembers.Add(from.Globals.BridgedRoots().SelectMany(from.Linkage.GlobalMembersOf));
        }
    }

    /// <summary>The third half of the inheritance, when the procedure division of <paramref name="unit"/> is bound and before that of any program it contains: the members of the temporaries the
    /// unit's screen of its GLOBAL entries' validation clauses made (<see cref="ValidationClauseBindings.ScreenTemps"/>). The operands and conditions that screen binds are the ones a VALIDATE
    /// statement of a contained program moves through and evaluates (§2002:14.8.46.3 GR6), function activations and the §2023:15.4 temporaries of their identification
    /// included, so the temporaries they read and write are the container's, reached as its GLOBAL roots are. They exist only once the
    /// container's procedure phase has run, which is why <see cref="Merge"/> cannot list them; their names are the container's own uid band's, so
    /// no name of a contained program spells one.</summary>
    public static void OfferScreenTemps(BoundUnit unit, ElementBinders binders)
    {
        var data = binders.Of(unit).Data;
        unit.GlobalMembers?.Add(data.State.ValidationBindings.ScreenTemps.SelectMany(data.Linkage.GlobalMembersOf));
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
    /// storage renders through, <see cref="ReportScope.Depth"/>). Like a GLOBAL FD, the report is shared, never
    /// re-declared: the child's verbs hold the container's <see cref="ReportModel"/> (ISO §2023:13.18.27.4 GR1-GR2).</summary>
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
