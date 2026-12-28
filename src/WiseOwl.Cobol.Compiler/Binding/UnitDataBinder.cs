// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The data half of the group bind for one program or function unit; <c>ProcedureBindPass</c> is the procedure half, and
/// <c>OoDriver.BindClassData</c> the twin for a class.</summary>
internal static class UnitDataBinder
{
    /// <summary>The data half of unit binding (phase 1 of the two-phase bind): the unit's DATA DIVISION on a
    /// per-unit <see cref="DataBinder"/> with a disjoint uid band (so nested-class struct/profile names never
    /// shadow a container's), then inject the containers' GLOBAL names (ISO §2023:13.18.27.4 GR1-2, nearest container
    /// first, each at its nesting depth; which one a reference names is §2023:8.4.6.2.1 GR3's question, asked at the
    /// reference by <c>DataNames.NearestDeclaring</c>) and record the <c>ref</c>-bridges the nested class needs to reach the
    /// container's storage. Every unit passes through here before any unit's procedure binds
    /// (<c>ProcedureBindPass</c>), which lets a procedure reference a user function's signature ahead of its definition.</summary>
    internal static void Bind(BoundUnit unit, BindSession session)
    {
        var definition = session.Sources.Of(unit);
        // The static-WS discriminator (ISO §2023:13.5.4 GR1 + §2023:14.6.2.3.2/.3; the full derivation is on
        // DataBinder.UnitStaticWs): a RECURSIVE-and-not-INITIAL unit, including every FUNCTION-ID unit
        // (§2023:8.6.6 / §2023:9.4, the implicit attribute set in ProgramIdParagraphBinder), owns one last-used WS copy
        // shared across activations, so its WS roots are in its static storage, with or without contained programs. A
        // containee's GLOBAL bridges alias the container's members (§2023:13.18.27.4 GR2) through the `__outer` chain, and a
        // static item from there through the container's static storage. StorageTierSlice.AnchorOf chooses per member, so the
        // composition is one rule in one place.
        // The unit's own §2023:8.3.2.2 census is its identification division's, the one its class-name references record into
        // too; >>LEAP-SECOND is asked at its first line.
        var data = session.NewDataBinder(definition.identificationDivision(), SourceUnitExtent.FirstLine(definition), new SourceElementFacts(
            CopyWordList: session.CopyNames.Of(unit),   // below COBOL-2002 a COPY statement's names are this program's user-defined words
            // The ANY LENGTH placement facts (ISO §2023:13.18.2.3 SR2-SR4, the rules differ for a contained
            // program, a function, and an outermost program): the unit kind is known only here.
            IsContained: unit.Parent is not null,
            ContainsPrograms: unit.Children.Count > 0,   // §2023:12.3.7.3 SR4
            IsFunction: unit.IsFunction,
            IsRecursive: unit.Recursive,   // §2023:12.4.6.3.3 SR5
            StaticWs: unit.Recursive && !unit.Initial));
        // §2023:8.4.6.6 / §2023:8.4.6.8: the no-specifier leg of the two prototype-name scope rules: the one set the prototype
        // tables read, held by the symbol table and
        // declared before the unit's data binds so its USAGE TO screen reads it.
        data.Symbols.Prototypes.DeclareProgram(unit, definition.WrittenEnd()?.programName());   // the unit's own name is an entry of the symbol table
        data.Symbols.Prototypes.DeclareContainingDefinitions(unit, unit.Parent is { } direct ? session.Binders.Of(direct).Data.Symbols.Prototypes : null);
        data.CallSeedUids(session.TakeUidBand(), sharedBy: unit.Children.Count > 0 ? unit.ClassName : null);

        // The configuration slice (ISO §2023:12.3.4 GR1 / §2023:11.9.4 GR1; §2023:12.3.3 SR1, a contained program cannot have its own
        // configuration section): ConfigurationStep, the slice's one producer, takes the whole
        // configuration-derived state of the container, SPECIAL-NAMES (DECIMAL-POINT, CURRENCY, classes, alphabets,
        // switches, mnemonic-names), the PROGRAM COLLATING SEQUENCE, the REPOSITORY specifiers, and the
        // OPTIONS baseline, before this unit binds so its first literal and PICTURE already see them (a contained program under
        // DECIMAL-POINT IS COMMA reads NUMVAL("123,45") under the container's setting). One level suffices: the container inherits
        // from its container before it binds (units bind container-first).
        // WITH DEBUGGING MODE is not inherited here: DebuggingLineRewriter decided it per unit, containment included, and the slice is seeded from that fact.
        ConfigurationStep.Produce(unit.Parent is { } container
            ? new ConfigurationSource.Contained(session.Binders.Of(container).Data.State.Configuration, session.Binders.Of(container).Data.Symbols)
            : new ConfigurationSource.Own(), data, session.DebuggingMode.IsOn(definition));
        // The inheritance merge's seed half (InheritStep.Seed; ISO §2023:13.18.27.4 GR1-GR2): every container's
        // GLOBAL constant-names, type declarations, file-names, reports and data roots, and the C# member names their
        // GLOBAL roots occupy, nearest container first, before this unit binds, because its own data division reads them.
        InheritStep.Seed(unit, data, session.Binders);
        data.Bind(definition);
        session.Binders.Add(unit, data);

        // The unit's checking slice: its EC-EXTERNAL enablement facts (ISO §2023:14.8.4.1), its
        // EC-PROGRAM-ARG-MISMATCH header fold (§2023:14.9.4.4 GR3d), the group-level EC-BOUND-ODO gate and its
        // automatic propagation (§2023:7.3.21.4 GR1/GR3), folded after its data phases and before its procedure division binds.
        data.State.UnitChecking = CheckingFold.Unit(session.Checking, session.Propagate, definition);

        // The inheritance merge's second half (InheritStep.Merge): the formals' omitted-argument guards
        // and the GLOBAL bridges. A container's GLOBAL FD needs
        // no merge into the own file-names: every file-name lookup reads the unit's own files first and its containers' GLOBAL
        // ones after (SymbolTable's file lookup), and the child's bound verbs hold the shared FileModel, so the owner's
        // one-time PROG::FILE qualification keys them to the owner's connector.
        InheritStep.Merge(unit, SourceElementKinds.Of(unit), session.Checking, session.Binders, session.Edition.DialectLevel);
    }
}
