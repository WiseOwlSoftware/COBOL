// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Families;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Backend.Cil.Lowering;

/// <summary>What lowering a compilation gave: the module, or why there is none.</summary>
/// <param name="Module">The finished module; null when the program was refused.</param>
/// <param name="Refusals">Every construct family and shape the program uses that the lowering does not compile; empty
/// exactly when <paramref name="Module"/> is set.</param>
/// <param name="Library">The compilation group has no main program, so its assembly is a library.</param>
internal sealed record CilLoweringResult(IlModule? Module, IReadOnlyList<CilRefusal> Refusals, bool Library);

/// <summary>The refusals of one lowering, each family and shape once, in the order met.</summary>
internal sealed class RefusalLog
{
    private readonly List<CilRefusal> _refusals = [];
    private readonly HashSet<(EmitFamily, string?)> _seen = [];

    /// <summary>The refusals so far.</summary>
    public IReadOnlyList<CilRefusal> All => _refusals;

    /// <summary>Whether anything was refused.</summary>
    public bool Any => _refusals.Count > 0;

    /// <summary>Refuse <paramref name="shape"/> of <paramref name="family"/> (null: the whole family), met at <paramref name="at"/>.</summary>
    public void Refuse(EmitFamily family, string? shape = null, StatementSpan? at = null)
    {
        if (_seen.Add((family, shape))) _refusals.Add(new CilRefusal(family, shape, at));
    }
}

/// <summary>
/// THE CIL LOWERING'S ENTRY (kb/Work PB6834; DESIGN-backend-abstraction section 3): the bound compilation to one
/// writer-neutral <see cref="IlModule"/>. It refuses at the place that cannot lower and returns a module only when
/// nothing was refused, so a refused construct can never be skipped into a program that runs. The refusals come in two
/// tiers: <see cref="Admit"/> gathers every one the compilation and its one unit draw; only a unit it admits is lowered,
/// so the refusals of data items and statements are reported for an admitted unit alone.
/// <para>⛔ ADMISSION IS A WHITELIST. A program is lowered only when every fact of it that the C# back end reads to
/// decide what to emit is one this lowering states a rule for: <see cref="Admit"/> names each fact of the compilation and
/// of the unit, <see cref="ProgramLowering"/> each fact of a data item, and <see cref="StatementLowering"/> each fact of a
/// statement. A new statement kind has no arm and does not compile; a new property of the compilation, a unit, a data
/// item or a lowered statement fails <c>CilAdmissionCensusDriftTests</c> until it is admitted or refused here.</para>
/// </summary>
internal static class CilLowering
{
    /// <summary>Lower <paramref name="program"/>.</summary>
    public static CilLoweringResult Lower(BoundCompilation program, BackendOptions options)
    {
        ArgumentNullException.ThrowIfNull(options);
        bool library = program.MainUnit is null;
        var refusals = new RefusalLog();
        if (Admit(program, options, refusals) is not { } unit) return new CilLoweringResult(null, refusals.All, library);

        var module = new IlModule(options.AssemblyName, IlModuleKind.ConsoleApplication);
        var imports = new ReferenceImporter(module);
        new ProgramLowering(module, imports, program, unit, options, refusals).Lower();
        return refusals.Any ? new CilLoweringResult(null, refusals.All, library) : new CilLoweringResult(module, [], library);
    }

    /// <summary>The one program of a compilation the shell family compiles, or null with the refusals that say why not:
    /// a compilation group of exactly one outermost program definition with no attribute, parameter, file, declarative,
    /// report, screen, communication description, exception checking, debugging section or repository reference.</summary>
    private static BoundUnit? Admit(BoundCompilation program, BackendOptions options, RefusalLog refusals)
    {
        if (program.ClassUnits.Count > 0 || program.Interfaces.Count > 0 || program.OoAdapters.Count > 0
            || program.InterfaceData.Count > 0 || program.InterfaceRecords.Count > 0 || program.CopyUnits.Count > 0)
            refusals.Refuse(EmitFamily.ObjectOrientedUnits);
        if (program.Expansions.All.Any() || program.Expansions.Skeletons.Count > 0 || program.Expansions.ToWrite.Count > 0
            || program.Imported.Assemblies.Count > 0 || options.RepositoryReferences is { Count: > 0 })
            refusals.Refuse(EmitFamily.Repository);
        if (program.EcActive || program.Turn.AnyEnabled) refusals.Refuse(EmitFamily.ExceptionMachinery);
        if (program.AnyFiles) refusals.Refuse(EmitFamily.FilesAndDeclaratives);

        if (program.Units.Any(u => u.IsFunction || u.IsPrototype)) refusals.Refuse(EmitFamily.FunctionsAndPrototypes);
        if (program.Units.Any(u => u.Children.Count > 0 || u.Parent is not null || u.Initial || u.Common || u.Recursive))
            refusals.Refuse(EmitFamily.ContainedAndAttributedPrograms);
        if (program.Units.Count == 0) refusals.Refuse(EmitFamily.ProgramShell, "a compilation group that defines no program");
        else if (program.Units.Count > 1) refusals.Refuse(EmitFamily.ProgramShell, "a compilation group of more than one program");
        // The unit's own facts are read even when the compilation is already refused: the user is told every reason at once.
        if (program.Units is not [var unit]) return null;
        if (program.EntryUnits is not [var entry] || !ReferenceEquals(entry, unit) || !ReferenceEquals(program.MainUnit, unit))
        {
            // A unit of a kind already refused above (a function, a contained program) is not the entry for that reason;
            // the shape is named only when nothing else explains it.
            if (!refusals.Any)
                refusals.Refuse(EmitFamily.ProgramShell, "a program that is not the compilation group's one host entry and main program");
            return null;
        }

        DataBindResult data = unit.Data;
        if (unit.Bridges.Count > 0 || data.Forest.InheritsGlobalData) refusals.Refuse(EmitFamily.ContainedAndAttributedPrograms);
        if (data.Linkage.Formals.Count > 0 || data.Linkage.Returning is not null || data.Linkage.Roots.Count > 0
            || data.Linkage.SuppressedRootFields.Count > 0 || data.Linkage.ExternalBackings.Count > 0
            || unit.FormalDescriptions.Count > 0 || unit.ReturningDescription is not null || data.Forest.LocalStorageRoots.Count > 0)
            refusals.Refuse(EmitFamily.ParametersAndLinkage);
        if (data.Files.Declared.Count > 0 || unit.Bound.Declaratives is { Count: > 0 } || data.ApplyCommit is not null)
            refusals.Refuse(EmitFamily.FilesAndDeclaratives);
        if (data.Reports.Declared.Count > 0 || data.Communication.Declared.Count > 0)
            refusals.Refuse(EmitFamily.ReportScreenCommunicationSections);
        if (unit.Bound.Ec is not null and not { HasChecked: false, HasIoChecked: false, HasRaise: false, HasResume: false, HasF3: false, HasEcFunctions: false, HasRaising: false, HasF3Perform: false }
            || unit.Bound.F3HandlerBasePc is not null || unit.Bound.Raising is { Count: > 0 } || unit.RaisingObjects.Count > 0
            || data.UnitChecking != UnitChecking.None)
            refusals.Refuse(EmitFamily.ExceptionMachinery);
        if (unit.Bound.DebugSubjects is { Count: > 0 } || unit.Bound.DebugTargets is { Count: > 0 } || unit.Bound.DebugSubRegisters is { Count: > 0 })
            refusals.Refuse(EmitFamily.Debugging);
        if (unit.Bound.Methods is { Count: > 0 }) refusals.Refuse(EmitFamily.ObjectOrientedUnits);
        if (unit.Bound.Segments is not null) refusals.Refuse(EmitFamily.PerformAndGoTo, "independent segments");

        // The environment the first families state no rule for: an OPTIONS paragraph, an OBJECT-COMPUTER classification,
        // a collating sequence, PROGRAM specifiers, and the storage a static or cell-backed description takes.
        ConfigurationFacts configuration = data.Configuration;
        if (configuration.Options != OptionsModel.Default) refusals.Refuse(EmitFamily.ProgramShell, "an OPTIONS paragraph");
        if (configuration.Classification is not null || configuration.Collating is not null || configuration.NationalCollating is not null
            || data.RangeCollations.Count > 0)
            refusals.Refuse(EmitFamily.ProgramShell, "an OBJECT-COMPUTER classification or collating sequence");
        if (configuration.ProgramSpecifierNames.Count > 0) refusals.Refuse(EmitFamily.InterProgramCommunication, "program specifiers");
        if (data.SignEncoding != program.SignEncoding)
            refusals.Refuse(EmitFamily.ProgramShell, "a unit whose sign encoding is not the compilation's");
        if (data.UnitStaticWs || data.EmitsStaticReset || data.StorageTier.HasStaticMembers || data.CellLifetimes.Count > 0
            || data.StorageTier.AddressableBackings.Count > 0 || data.StorageTier.BasedBridges.Count > 0
            || data.DeclaredCapacityRegisterTables.Count > 0 || data.Forest.OwnIndexes.Count > 0 || data.Forest.TypeDeclarations.Count > 0)
            refusals.Refuse(EmitFamily.ExternalAndGlobalData);
        if (data.NumericDisplay is not NumericDisplayForm.Decimal)
            refusals.Refuse(EmitFamily.Display, "the digit-image form of a numeric item (--numeric-display digits)");
        return refusals.Any ? null : unit;
    }
}
