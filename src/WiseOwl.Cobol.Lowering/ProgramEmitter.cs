// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>
/// The RUN-UNIT emission orchestrator (P7 Step 9n — the inter-program half formerly on the
/// <c>CSharpEmitter.Call</c> partial; INTERPROGRAM_DESIGN D1–D5; ISO §2023:14.9.4 / §2023:14.9.5 / §2023:14.2 /
/// §2023:8.4.6.3): the module preamble, the MULTI-UNIT unit loop (every top-level program unit and every contained
/// program compiles — one instantiable C# class per program, nested programs as nested classes, ONE
/// <c>.g.cs</c> / ONE assembly, the first unit as entry — design D3, SSOT §18 #8), the program-class plumbing
/// (the <see cref="ICobolProgram"/> ABI, LINKAGE carrier mapping, GLOBAL bridges, EXTERNAL backings), and the
/// run-unit entry wrapper. One instance per <c>Lowerer.Lower</c>; owns the run-unit-scoped emitter state (the
/// <see cref="NameAllocator"/> + the three Step-9b state objects) and the CURRENT per-unit composition root:
/// <see cref="BeginUnit"/> re-creates <see cref="Current"/> at every unit switch (program class, OO class
/// half, interface unit) — consumers that span switches (OoEmitter) read through <see cref="Current"/> LIVE,
/// never a captured copy (the Step-9m hazard).
/// </summary>
internal sealed class ProgramEmitter
{
    // The run-unit-scoped emitter state (Step 9b — EmitterState.cs): three cohesive per-scope objects the
    // collaborator emitters receive explicitly. The per-unit/per-statement mutation discipline is documented
    // on each; NameAllocator is ONE per run unit so unique-name sequences span units (Step 9a).
    private readonly NameAllocator _names = new();
    private readonly GroupAtomTable _atoms = new();   // ONE per run unit, like _names (kb/Work PB2690)
    private readonly DispatchState _dispatchState = new();
    private readonly EcState _ecState = new();
    private OoEmitter _oo = null!;
    private ProgramClassEmitter _programClasses = null!;

    /// <summary>The WHEN-COMPILED stamp for THIS compilation (§2023:15.99.3 RV2 — "the date and time of compilation
    /// of the compilation unit that contains this function"), captured once per <c>Lowerer.Lower</c> through the
    /// injectable <see cref="WiseOwl.Cobol.Frontend.Common.CompilationInputs.CompileClock"/> seam (deep-dive D6) and shared
    /// by every unit of the run unit — contained source units bake the CONTAINING compilation's stamp (r2's
    /// second sentence). Per-compilation, NOT per-process (kb/Work PB120): a long-lived compiler process gives
    /// each successive compilation its OWN capture.</summary>
    private readonly Lazy<string> _whenCompiledStamp;

    /// <param name="inputs">The compilation's ambient-input record (kb/Work PB985). The WHEN-COMPILED capture reads
    /// the compile clock THROUGH it, and only on first use — a compilation that never renders WHEN-COMPILED never
    /// reads the clock, so its output is a function of its inputs alone.</param>
    internal ProgramEmitter(WiseOwl.Cobol.Frontend.Common.CompilationInputs? inputs = null)
    {
        var recorder = inputs ?? new WiseOwl.Cobol.Frontend.Common.CompilationInputs();
        _whenCompiledStamp = new Lazy<string>(
            () => RuntimeApi.DateFormat21(recorder.ReadCompilationTime(WiseOwl.Cobol.Frontend.Common.CompilationInputs.CompileClock)),
            LazyThreadSafetyMode.None);
    }

    /// <summary>The CURRENT unit's collaborator set — re-created by <see cref="BeginUnit"/> at each unit
    /// switch (the ONE unit-switch entry all three unit kinds share, Step 9m/9n).</summary>
    internal UnitEmitters Current { get; private set; } = null!;

    /// <summary>Begin one emitted unit: re-create the per-unit context/renderer quadruple and every
    /// collaborator emitter over the fresh writer/data/resolver (the <see cref="UnitEmitters"/> ctor wires
    /// the cycles). <paramref name="container"/> is the unit's containing program, null for an outermost program, a class or an
    /// interface: a contained program renders its containers' GLOBAL condition-names, whose THROUGH range carriers are the
    /// containers' (<see cref="RangeCollationFields"/>).</summary>
    internal void BeginUnit(CodeWriter w, DataBindResult data, PlaceTable places, BoundUnit? container, ElementEmissionScope element,
        string? selfType = null, string? unitType = null, IReadOnlySet<string>? referenceBridges = null)
        => Current = new UnitEmitters(w, data, places, _names, _atoms, _dispatchState, _ecState, _oo,
            _whenCompiledStamp, RangeCollationFields.Of(data, container), element, Containers(container), selfType, unitType, referenceBridges);

    /// <summary>The containing programs of a unit whose innermost container is <paramref name="container"/>, nearest first, each with its class's qualified name: the
    /// classes that declare the profiles of the GLOBAL items the unit references (<see cref="TreeEmission.ProfileOwners"/>).</summary>
    private static IEnumerable<(DataBindResult Data, string Class)> Containers(BoundUnit? container)
    {
        for (var c = container; c is not null; c = c.Parent)
            yield return (c.Data, ProgramClassEmitter.QualifiedClassName(c));
    }

    /// <summary>The EMIT half (rearch PHASE-03 Step 14a / PHASE-06 Step 2): lower the run unit to its <see cref="EmitModule"/> from an
    /// already-bound immutable <see cref="BoundCompilation"/> — reached ONLY after the driver confirmed the edition
    /// sink is clean, so codegen never runs on an errored tree (exit criterion 9). Reads the compilation
    /// READ-ONLY — the storage-form decision and the file-connector qualification already ran inside Bind; the
    /// OO class table and interface-data forests arrive ON the compilation (P6 Step 2), so emission no longer
    /// touches the bind host's session state.</summary>
    /// <param name="assemblySimpleName">The emitted assembly's simple name: every emitted type lives in its
    /// one-segment namespace <c>Cobol.&lt;S&gt;</c> (<see cref="CsNames.ModuleNamespaceOf"/>; DESIGN-external-repository
    /// §2023:4.5).</param>
    internal EmitModule Emit(BoundCompilation comp, string assemblySimpleName)
    {
        _ecState.Active = comp.EcActive;
        _oo = new OoEmitter(_dispatchState, _ecState, this, comp.InterfaceData, comp.InterfaceRecords, comp.OoAdapters,
            comp.Imported, comp.Expansions);
        _programClasses = new ProgramClassEmitter(this, _dispatchState, _ecState, _oo,
            new ActivatedFormalEmitter(_atoms, _oo));
        var units = comp.Units;
        var classes = comp.ClassUnits;
        bool anyFiles = comp.AnyFiles;

        var w = new CodeWriter();
        // The module's namespace, imports and record (DESIGN-external-repository §4.5, §6.2; kb/Work PB2097, PB6939): a declaration of the program shell, which the C# printer
        // writes as the file's header (the generated-code banner, the nullable and warning pragmas, the line mapping DESIGN-listing.md section 6.9 needs, the assembly
        // attribute, the namespace and its using directives) and the IL printer as the assembly's attributes. Every emitted type lives in Cobol.<S>, and every name outside
        // it is global::-rooted: the using directives sit INSIDE the namespace and name their namespaces from global::, so a simple name such as CobolNum finds the
        // runtime's type before C# searches the enclosing Cobol namespace, and a qualified one is written global::System.… — an assembly named System, WiseOwl or CobolNum
        // (whose namespace Cobol.System … is a member of Cobol) captures neither (CS0234 / CS0118 on legal source otherwise).
        var ns = CsNames.ModuleNamespaceOf(assemblySimpleName);
        var header = new EmitBuilder();
        using (header.Family(EmitFamily.ProgramShell))
        {
            // ⛔ Every namespace imported here is listed in CsNames.ImportedNamespaces, whose types' simple names no C# name generated from a COBOL word may spell
            // (kb/Work PB3270); ImportedTypeNameDriftTests reads this list.
            var imports = ImmutableArray.CreateBuilder<ImportDecl>();
            ImportDecl Import(string name) => header.Stamp(new ImportDecl(name));
            imports.Add(Import(CsNames.SystemNamespace));            // Int128, the wide arithmetic carrier (numeric design D1)
            imports.Add(Import(CsNames.RuntimeNamespace));           // CobolNum / CobolString substrates and the inter-program ABI (ManagedPointer / ICobolProgram / ProgramRegistry)
            if (anyFiles) imports.Add(Import(CsNames.RuntimeIoNamespace));   // CobolFile, the sequential file-I/O facade (§8)
            // The EC model, OR any class (D10): every class's generated __CobolInvoke switch raises CobolFatalException (EC-OO-UNIVERSAL, §2023:14.9.23.4 GR7c). A
            // class-less EC-free program keeps the zero-scaffolding invariant (SSOT §18.16: the test greps the namespace).
            if (_ecState.Active || classes.Count > 0) imports.Add(Import(CsNames.RuntimeExceptionsNamespace));
            // A CHARACTER CLASSIFICATION clause anywhere in the compilation group (a program, or a CLASS-ID whose methods carry it as an activation local): the
            // Globalization types (CharacterClassification / LocalePhraseKind, ISO §2023:12.3.6; kb/Work PB64 T5 / PB111). Zero-scaffolding otherwise.
            if (UnitsOf(comp).Any(u => u.Data.Configuration.Classification is not null)
                || classes.Any(c => c.Data.Configuration.Classification is not null || c.FactoryData.Configuration.Classification is not null))
                imports.Add(Import(CsNames.RuntimeGlobalizationNamespace));
            // An expansion that lives in another assembly (imported, or written to one of its own; DESIGN-external-repository §10.5) is named by its simple name,
            // as one of this module's classes is, so the code bound against it needs no second spelling.
            foreach (var placement in comp.Expansions.All.Where(e => e.Where is not ExpansionWhere.InGroup))
            {
                imports.Add(header.Stamp(new ImportDecl(placement.ClrNamespace!, placement.LocalName, placement.TypeName)));
                if (placement.LocalFactoryName is not null)
                    imports.Add(header.Stamp(new ImportDecl(placement.ClrNamespace!, placement.LocalFactoryName, placement.FactoryTypeName)));
            }
            w.DeclareModule(header.Stamp(new ModuleDecl(assemblySimpleName, [], [RepositoryAttributeNodes.Node(header, RepositoryAttributes.ModuleAttribute(ns.RegistrarClrName,
                RepositoryAttributes.IndexOf(comp.Interfaces, classes, comp.Expansions, comp.EntryUnits), comp.Edition, comp.PublishesSignatures))])
            {
                Namespace = ns.ClrName,
                Imports = imports.ToImmutable(),
            }));
        }

        // Interfaces first (readability only — Roslyn needs no ordering), then classes (source order), then
        // the program classes and the run-unit entry wrapper. A class-only/interface-only compilation unit is
        // legal (§2023:10.6) — its module emits the types, a registrar with nothing to register (the record names it), and an
        // empty Main.
        foreach (var iface in comp.Interfaces)
            if (comp.Expansions.EmittedHere(iface.ClrName))
            {
                w.StartUnit($"interface {iface.ClrName}");
                _oo.EmitInterfaceUnit(iface, w);
            }
        foreach (var cls in classes)
            if (comp.Expansions.EmittedHere(cls.Symbol.ClrName))
            {
                w.StartUnit($"class {cls.Symbol.ClrName}");
                _oo.EmitClassUnit(cls, classes, w);
            }
        foreach (var skeleton in comp.Expansions.Skeletons)
        {
            w.StartUnit($"skeleton {skeleton.ClrName}");
            _oo.EmitSkeletonUnit(skeleton, comp.PublishesSignatures, w);
        }
        // the types the OO emitter declares as text, which a host entry's object-reference formal names (EmitModule.OoTypes, kb/Work PB6912)
        var textTypes = classes.SelectMany(c => c.Symbol.FactoryOrInstanceClrNames)
            .Concat(comp.Interfaces.Select(i => i.ClrName))
            .Concat(comp.Expansions.Skeletons.Select(s => s.ClrName))
            .ToList();
        // A record's object-reference field names them too (kb/Work PB6939), by every type a reference to the class may be typed by (OoClassSymbol.ReferenceClrNames:
        // a carried class's class and factory interfaces, which the OO emitter declares as text), and so do the imported classes and interfaces, which live in another
        // assembly and reserve no name here (kb/Work PB6927; an imported carried class by its library's interfaces). The standard class BASE is no entry: a reference to it is the
        // runtime's type (CarrierTypes, kb/Work PB6947), so a ModuleType naming BASE that no group class declares is refused. Interim until the imported ones are typed by their assembly.
        // A class-only module's are the same: its classes' methods name them too (the exception-object selector's type patterns, kb/Work PB6909).
        var ooTypes = textTypes
            .Concat(classes.SelectMany(c => c.Symbol.ReferenceClrNames))
            .Concat(comp.Imported.Classes.SelectMany(c => c.ReferenceClrNames))
            .Concat(comp.Imported.Interfaces.Select(i => i.ClrName));
        if (units.Count == 0)
        {
            w.StartUnit("module trailer");
            ModuleRegistrarEmitter.EmitEmptyEntry(w, ns);
            w.StartUnit("group atoms");   // after the declared registrar and entry, where the atoms always stood
            _atoms.Emit(w);
            return w.ToModule(assemblySimpleName, ooTypes);
        }

        foreach (var unit in units)
            if (unit.Parent is null && !unit.IsPrototype)   // a prototype has no body (§2023:10.6.2 SR4f) — no class
            {
                w.StartUnit($"program {unit.ClassName}", unit.ClassName);
                w.Declare(_programClasses.EmitProgramClass(unit, w));
            }
        // The .NET host surface (DESIGN-external-repository §4.3; kb/Work PB2099): one public class per outermost unit, named
        // in the module namespace's type scope beside every type the module already declares there. The over-punch convention
        // is the compilation's one (kb/Work PB803): a group of prototypes alone — the library that publishes them to the
        // external repository (DESIGN-external-repository §7.2) — emits no program class, so no unit emitter is current here.
        w.StartUnit("host entries");
        new HostEntryEmitter(comp.SignEncoding, _atoms,
            (data, entryClass) => new DataEmitter(new EmitContext(w, data, _names, _atoms, _whenCompiledStamp, RangeCollationFields.Of(data, null), ElementEmissionScope.None, unitType: entryClass)),
            comp.Edition).Emit(comp.EntryUnits,
            units.Where(u => u.Parent is null).Select(u => u.ClassName).Concat(textTypes).Concat(ModuleNamespace.ReservedTypeNames), w);
        w.StartUnit("module trailer");
        ModuleRegistrarEmitter.EmitEntryWrapper(units, comp.MainUnit, w, anyFiles, ns, units.Any(u => !u.IsPrototype) ? Current.Call : null);
        w.StartUnit("group atoms");   // after the declared registrar and entry, where the atoms always stood
        _atoms.Emit(w);   // every §2023:8.5.1.12 atom array a unit named, once (kb/Work PB2690)
        return w.ToModule(assemblySimpleName, ooTypes);
    }

    /// <summary>Every program unit of the compilation — the top-level units and, recursively, their contained
    /// programs (the walk the usings header needs: a CHARACTER CLASSIFICATION clause on any unit, including an
    /// inherited one, puts the Globalization types in the generated source).</summary>
    private static IEnumerable<BoundUnit> UnitsOf(BoundCompilation comp)
    {
        var stack = new Stack<BoundUnit>(comp.Units);
        while (stack.Count > 0)
        {
            var u = stack.Pop();
            yield return u;
            foreach (var c in u.Children) stack.Push(c);
        }
    }
}
