// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Compiler.Binding.Procedure;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The inheritance merge of a contained program: ISO §2023:13.18.27.4 GR1 ("A constant-name, data-name, file-name, report-name, or screen-name described using a
/// GLOBAL clause is a global name") and GR2 (a program contained directly or indirectly within the program that describes
/// a global name "may reference that name without describing it again"), with §2023:8.4.6.2.1 GR3's nearest-declaration rule.
/// A parent binds before its children, so each container is complete when its
/// child reads it. <c>UnitDataBinder.Bind</c> runs two halves for every program unit:
/// <list type="bullet">
/// <item><see cref="Seed"/>, before the unit's first data phase, because the unit's own data division reads it: its way to
/// the GLOBAL names of the containing programs by word (<see cref="ContainerGlobals"/>), of every kind: data, constants, types, files, reports and screens.</item>
/// <item><see cref="Merge"/>, after the unit's data phases and before its procedure division binds: the formals'
/// omitted-argument guards and the containing program's table of bridged members (the C# half of every inherited root).</item>
/// </list>
/// The procedure bind pass then runs <see cref="OfferScreenTemps"/> for the temporaries that exist only once a container's procedure
/// phase has run.
/// No name is copied into the unit: a table asks for a word when it is looked up, each declaration has its container's distance (<see cref="Model.Containment"/>), and which one a reference names is decided at the
/// reference (<see cref="NameTables.SymbolTable.NearerNameHides"/>, §2023:8.4.6.2.1 GR3), so this step drops nothing. Its slice is
/// <see cref="InheritedGlobals"/>; a lookup reads the unit's own declarations first and that slice after.
/// </summary>
internal static class InheritStep
{
    /// <summary>Write the seed half of <paramref name="unit"/>'s inheritance into <paramref name="data"/>, its binder,
    /// before <c>DataBinder.Bind</c>. An outermost unit has no container and is left as it was.</summary>
    public static void Seed(BoundUnit unit, DataBinder data, ElementBinders binders)
    {
        // The containers' GLOBAL names (§2023:13.18.27.4 GR1, GR2; §2023:8.4.6.2.2): a word is looked up in them when the unit names it, its own data division included.
        if (unit.Parent is { } parent) data.InheritContainerGlobals(binders.Of(parent).Data);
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
            container.GlobalMembers = new GlobalMembers(from.State.StorageTier, container.Parent?.GlobalMembers);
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
}
