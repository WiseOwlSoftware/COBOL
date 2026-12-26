// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>The procedure half of the group bind: the pass that binds the PROCEDURE DIVISION of every program and function unit once every
/// data division of the group is bound. A class's method bodies are bound by <c>OoDriver.BindClassBody</c>, before the group tail.</summary>
internal static class ProcedureBindPass
{
    /// <summary>The <c>ProcedureBinding</c> GROUP pass body (P6 Step 3 — <c>BindPipeline.GroupTail</c>, Requires
    /// <c>FileRecordImageLeavesMarked</c>, Produces <c>ProcedureBound</c>): bind every unit's PROCEDURE DIVISION against the
    /// group's REPOSITORY tables (<see cref="BindSession.Repository"/>, built by <c>CompilationGroupBinder.Bind</c> before the
    /// class bodies).</summary>
    internal static void Run(GroupBindContext ctx)
    {
        foreach (var unit in ctx.Units) BindUnitProcedure(unit, ctx.Session, ctx.Units);
    }

    /// <summary>The PROCEDURE half of unit binding (phase 2): every unit's DATA is already bound
    /// (<c>UnitDataBinder.Bind</c>) and the group's <see cref="RepositoryResolver"/> is built, so a
    /// <c>FUNCTION user-name(args)</c> reference resolves its callee's RETURNING/USING descriptions from the
    /// definition or prototype §2023:12.3.8.4 GR11 a) / b) selects as of this unit's position (§2023:8.4.3.2.4 GR1).</summary>
    private static void BindUnitProcedure(BoundUnit unit, BindSession session, IReadOnlyList<BoundUnit> group)
    {
        var data = session.Binders.Of(unit).Data;
        // The unit's user-defined functions (§2023:12.3.8.4 GR11, plus §2023:8.4.6.6's containing function definition: inside a
        // function definition its OWN name is a referable function-prototype-name, and §2023:12.3.8.3 SR11 makes a present
        // self-entry a no-op), the symbol table's (DESIGN-listing.md section 6.7.1, step 6b slice 7).
        RepositoryPrototypeBinder.ResolveFunctions(data, unit, session.Repository, unit.SourcePosition, session.Binders);
        var binder = new StatementBindContext(data)
        {
            OoClasses = session.OoClasses,
            Ctx =
            {
                // ISO §2023:14.2.2 SR10's enumeration of the five source elements that may carry a Format-1/2 procedure
                // division — the input to every EXIT / GOBACK placement rule, and the one "am I a function?"
                // answer of the procedure binders.
                UnitKind = SourceElementKinds.Of(unit),
                // §1985:VII.4.6.4 GR1 — the declaratives of the separately compiled program, a containing program's included, are applicable here.
                ContainerUses = unit.Parent is null ? null : () => ContainerUsesOf(unit),
            },
            // §2023:15.65.3 argument rule 1 — MODULE-NAME NESTED requires a contained program.
            InNestedProgram = unit.Parent is not null,

            // The AS NESTED callee set (§2023:14.9.4.3 SR15): the caller's directly-contained
            // children, plus every COMMON program contained in a (transitive) ancestor — the §2023:10.7.2
            // visibility the runtime ResolveVisible applies, computed statically so GR9's formal-mode
            // lookup and SR15's scope check both happen at BIND time.
            NestedCallables = ProgramNameVisibility.NestedCallablesOf(unit, session.Binders),
            ProgramReached = name => ProgramNameVisibility.ReachedFrom(unit, name, group),
            UnitRecursive = unit.Recursive,   // §2023:14.9.7.3 SR1 / §2023:14.9.36.3 SR1
        };
        // The unit's visible program prototypes (§2023:12.3.8.2 specifiers resolved through §2023:12.3.8.4 GR10, plus
        // §2023:8.4.6.8's containing-program spelling), the symbol table's (DESIGN-listing.md section 6.7.1, step 6b slice 6).
        RepositoryPrototypeBinder.ResolvePrograms(data, unit, session.Repository, unit.SourcePosition, session.Binders);
        binder.Ec.ConfigureEc(session.Checking, session.DirectiveSites, unit.Name);   // the EC bind context (TURN fold + directive sites + §2023:15.30 location element)
        // The temporaries each container's screen of its GLOBAL validation clauses made: its procedure phase has run (containers bind first).
        InheritStep.BridgeScreenTemps(unit, session.Binders);
        unit.Bound = binder.ProcedureDivision.Bind(session.Sources.Of(unit));
        // The unit as a source element, keyed by its IDENTIFICATION DIVISION: the one node a contained program
        // shares with the synthetic unit context its binder is built over (SourceUnitForest.Reparent adopts the children).
        if (session.Sources.Of(unit).identificationDivision() is { } identification)
            data.State.ResolvedOperands.RecordElement(identification, new ProcedureElement(data.Symbols.Files,
                data.State.Configuration, data.State.Configuration.Options,
                [.. unit.Bound.Declaratives ?? [], .. ContainerUsesOf(unit)]));
        // The boundary-copied GROUP formals + RETURNING item are registered whole-group-referenced (so StorageFormPass
        // flips their numeric-DISPLAY leaves to image storage, and the formal's FromImage/AsImage round trip
        // type-checks — ISO §2023:14.2.3 GR8 / §2023:14.9.25.4 MOVE GR4) by the post-bind UsageCollectionPass, from data.Linkage.Formals
        // + data.Linkage.Returning.
    }

    /// <summary>The USE declaratives of the programs that contain <paramref name="unit"/> that a statement of
    /// <paramref name="unit"/> can select, nearest first: only those written with the GLOBAL phrase (§1985:X.5.5.4 GR1 b:
    /// "The declarative in which the GLOBAL phrase is specified and which is within the program directly containing the
    /// program which was last examined for a qualifying declarative", applied outward by GR1 c; the run time's outward walk
    /// selects the same set, <c>UseTierEmitter.EmitScopeTiers</c>' globalOnly). A container's declarative without GLOBAL is
    /// never executed for a contained program's statement, so it is not applicable to it. A container binds before the
    /// programs it contains, so its declaratives are known when a statement of <paramref name="unit"/> asks.</summary>
    private static IEnumerable<BoundDeclarative> ContainerUsesOf(BoundUnit unit)
    {
        for (var u = unit.Parent; u is not null; u = u.Parent)
            foreach (var d in u.Bound?.Declaratives ?? [])
                if (d.Global)
                    yield return d;
    }
}
