// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;


/// <summary>
/// The run-unit emission orchestrator (the inter-program half; ISO §2023:14.9.4 / §2023:14.9.5 / §2023:14.2 /
/// §2023:8.4.6.3):
/// the module preamble, the multi-unit loop (every top-level program unit and every contained
/// program compiles, one instantiable C# class per program, side by side, one
/// <c>.g.cs</c> / one assembly, the first unit as entry), the program-class plumbing
/// (the <see cref="ICobolProgram"/> ABI, LINKAGE carrier mapping, GLOBAL bridges, EXTERNAL backings), and the
/// run-unit entry wrapper. One instance per <c>Lowerer.Lower</c>; owns the run-unit-scoped emitter state (the
/// <see cref="NameAllocator"/>, the run-unit tables, <see cref="DispatchState"/> and <see cref="EcState"/>) and the current per-unit composition root:
/// <see cref="BeginUnit"/> re-creates <see cref="Current"/> at every unit switch (program class, OO class
/// half, interface unit), and consumers that span switches (ClassUnitEmitter) read through <see cref="Current"/> live,
/// never a captured copy.
/// </summary>
internal sealed class ProgramEmitter
{
    // The run-unit-scoped emitter state, which the collaborator emitters receive explicitly. DispatchState and
    // EcState (EmitterState.cs) document their per-unit and per-statement mutation discipline; NameAllocator is
    // one per run unit so that unique-name sequences span units.
    private readonly NameAllocator _names = new(NameLifetime.RunUnit);
    private readonly GroupAtomTable _atoms = new();   // One per run unit, like _names
    private readonly EditMaskTable _masks = new();   // One per run unit, like _atoms
    private readonly MethodResolutionTable _resolution = new();   // One per run unit, like _atoms
    private readonly MethodLinkTable _links = new();   // One per run unit, like _atoms
    private readonly DispatchState _dispatchState = new();
    private readonly EcState _ecState = new();
    private OtherModules _modules = null!;
    private ProgramClassEmitter _programClasses = null!;

    /// <summary>The WHEN-COMPILED stamp for this compilation (§2023:15.99.3 RV2, "the date and time of compilation
    /// of the compilation unit that contains this function"), captured once per <c>Lowerer.Lower</c> through the
    /// injectable <see cref="WiseOwl.Cobol.Frontend.Common.CompilationInputs.CompileClock"/> seam and shared
    /// by every unit of the run unit, contained source units bake the containing compilation's stamp (that rule's
    /// second sentence). Per-compilation, not per-process: a long-lived compiler process gives
    /// each successive compilation its own capture.</summary>
    private readonly Lazy<string> _whenCompiledStamp;

    /// <summary>The clause-subscript members of the classes emitted so far (<see cref="ClauseSubscriptMembers"/>), which a contained program calls.</summary>
    private readonly Dictionary<PositionEvaluated, MethodRef> _clauseSubscriptMembers = new(ReferenceEqualityComparer.Instance);

    /// <param name="inputs">The compilation's ambient-input record. The WHEN-COMPILED capture reads
    /// the compile clock THROUGH it, and only on first use: a compilation that never renders WHEN-COMPILED never
    /// reads the clock, so its output is a function of its inputs alone.</param>
    internal ProgramEmitter(WiseOwl.Cobol.Frontend.Common.CompilationInputs? inputs = null)
    {
        var recorder = inputs ?? new WiseOwl.Cobol.Frontend.Common.CompilationInputs();
        _whenCompiledStamp = new Lazy<string>(
            () => DateTimeFunctions.Format21(recorder.ReadCompilationTime(WiseOwl.Cobol.Frontend.Common.CompilationInputs.CompileClock)),
            LazyThreadSafetyMode.None);
    }

    /// <summary>The current unit's collaborator set: re-created by <see cref="BeginUnit"/> at each unit
    /// switch (the one unit-switch entry all three unit kinds share).</summary>
    internal UnitEmitters Current
    {
        get;
        private set
        {
            field = value;
            TreeEmission.Current = value.Ctx.Tree;
        }
    } = null!;

    /// <summary>Begin one emitted unit: re-create the per-unit context/renderer quadruple and every
    /// collaborator emitter over the fresh data/resolver (the <see cref="UnitEmitters"/> ctor wires
    /// the cycles). <paramref name="container"/> is the unit's containing program, null for an outermost program, a class or an
    /// interface: a contained program renders its containers' GLOBAL condition-names, whose THROUGH range carriers are the
    /// containers' (<see cref="RangeCollationFields"/>).</summary>
    internal void BeginUnit(DataBindResult data, PlaceTable places, BoundUnit? container, ElementEmissionScope element,
        string? selfType = null, string? unitType = null, Func<string, CallBridge?>? bridgeTo = null,
        IReadOnlyList<DataItem>? classRegisters = null)
        => Current = new UnitEmitters(data, places, _names, _atoms, _masks, _dispatchState, _ecState, _modules, _resolution,
            _clauseSubscriptMembers, _whenCompiledStamp, RangeCollationFields.Of(data, container), element, Containers(container), _offeredProfiles, selfType, unitType, bridgeTo, classRegisters);

    /// <summary>The numeric profiles each containing program offers, made for its first contained program (<see cref="TreeEmission.ProfileOwners"/>).</summary>
    private readonly Dictionary<DataBindResult, IReadOnlySet<string>> _offeredProfiles = [];

    /// <summary>The containing programs of a unit whose innermost container is <paramref name="container"/>, nearest first, each with its class's qualified name: the
    /// classes that declare the profiles of the GLOBAL items the unit references (<see cref="TreeEmission.ProfileOwners"/>).</summary>
    private static IEnumerable<(DataBindResult Data, string Class)> Containers(BoundUnit? container)
    {
        for (var c = container; c is not null; c = c.Parent)
            yield return (c.Data, c.ClassName);
    }

    /// <summary>The emit half: lower the run unit to its <see cref="EmitModule"/> from an
    /// already-bound immutable <see cref="BoundCompilation"/>, reached only after the driver confirmed the edition
    /// sink is clean, so codegen never runs on an errored tree. Reads the compilation
    /// read-only, the storage-form decision and the file-connector qualification already ran inside Bind; the
    /// OO class table and interface-data forests arrive on the compilation, so emission does not
    /// touch the bind host's session state.</summary>
    /// <param name="comp">The bound run unit, free of errors.</param>
    /// <param name="assemblySimpleName">The emitted assembly's simple name: every emitted type lives in its
    /// one-segment namespace <c>Cobol.&lt;S&gt;</c> (<see cref="CsNames.ModuleNamespaceOf"/>).
    /// </param>
    /// <param name="attributes">What the assembly states of itself (<see cref="Compiler.Backend.BackendOptions.Attributes"/>).</param>
    internal EmitModule Emit(BoundCompilation comp, string assemblySimpleName, IReadOnlyList<Compiler.Backend.AssemblyAttributeValue> attributes)
    {
        _ecState.Active = comp.EcActive;
        _modules = new OtherModules(_links, comp.Imported, comp.Expansions);
        var interfaceUnits = new InterfaceUnitEmitter(this, comp.InterfaceData, comp.InterfaceRecords, comp.Expansions);
        var classUnits = new ClassUnitEmitter(this, _dispatchState, _ecState, _resolution, _links, _modules, new InterfaceAdapterEmitter(comp.OoAdapters, _modules), comp.Expansions);
        _programClasses = new ProgramClassEmitter(this, _dispatchState, _ecState,
            new ActivatedFormalEmitter(_atoms));
        var units = comp.Units;
        var classes = comp.ClassUnits;
        bool anyFiles = comp.AnyFiles;

        // The module, its units and its declared types are this builder's values.
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        // The module's namespace, imports and record: a declaration of the program shell, which the C# printer
        // writes as the file's header (the generated-code banner, the nullable and warning pragmas, the line mapping the compiler listing needs, the assembly
        // attribute, the namespace and its using directives) and the IL emitter as the assembly's attributes. Every emitted type lives in Cobol.<S>, and every name outside
        // it is global::-rooted: the using directives sit inside the namespace and name their namespaces from global::, so a simple name such as CobolNum finds the
        // runtime's type before C# searches the enclosing Cobol namespace, and a qualified one is written global::System.…, an assembly named System, WiseOwl or CobolNum
        // (whose namespace Cobol.System … is a member of Cobol) captures neither (CS0234 / CS0118 on legal source otherwise).
        var ns = CsNames.ModuleNamespaceOf(assemblySimpleName);
        // Every namespace imported here is listed in CsNames.ImportedNamespaces, whose types' simple names no C# name generated from a COBOL word may spell;
        // ImportedTypeNameDriftTests reads this list.
        var imports = ImmutableArray.CreateBuilder<ImportDecl>();
        ImportDecl Import(string name) => b.Stamp(new ImportDecl(name));
        imports.Add(Import(CsNames.SystemNamespace));            // Int128, the wide arithmetic carrier
        foreach (string core in CsNames.CoreRuntimeNamespaces) imports.Add(Import(core));   // the value library, the functions and the inter-program ABI
        if (anyFiles) imports.Add(Import(CsNames.RuntimeIoNamespace));   // CobolFile, the sequential file-I/O facade
        // The EC model, or any class: every class's generated __CobolInvoke switch raises CobolFatalException (EC-OO-UNIVERSAL, §2023:14.9.23.4 GR7c). A
        // class-less EC-free program keeps the zero-scaffolding invariant (it imports no exceptions namespace).
        if (_ecState.Active || classes.Count > 0) imports.Add(Import(CsNames.RuntimeExceptionsNamespace));
        // A CHARACTER CLASSIFICATION clause anywhere in the compilation group (a program, or a CLASS-ID whose methods carry it as an activation local): the
        // Globalization types (CharacterClassification / LocalePhraseKind, ISO §2023:12.3.6). Zero-scaffolding otherwise.
        if (UnitsOf(comp).Any(u => u.Data.Configuration.Classification is not null)
            || classes.Any(c => c.Data.Configuration.Classification is not null || c.FactoryData.Configuration.Classification is not null))
            imports.Add(Import(CsNames.RuntimeGlobalizationNamespace));
        // An expansion that lives in another assembly (imported, or written to one of its own) is named by its simple name,
        // as one of this module's classes is, so the code bound against it needs no second spelling.
        foreach (var placement in comp.Expansions.All.Where(e => e.Where is not ExpansionWhere.InGroup))
            foreach (var type in placement.Types!)
                imports.Add(b.Stamp(new ImportDecl(placement.ClrNamespace!, type.LocalName.Name, type.HomeName)));

        // The module's units, in the order the program is written (EmitModule.Units): each one an empty body at the module's top level and the types it declares, which
        // the printers print in that order. The module's types are the units' declared types, in that order.
        var emitted = new List<EmitUnit>();
        var types = ImmutableArray.CreateBuilder<TypeDecl>();
        void Unit(string name, string? selfType, params IEnumerable<TypeDecl?> declared)
        {
            ImmutableArray<TypeDecl> own = [.. declared.OfType<TypeDecl>()];
            types.AddRange(own);
            emitted.Add(new EmitUnit(name, b.Block(), selfType, own.IsEmpty ? default : [.. own.Select(t => t.Name)]));
        }

        // Interfaces first (readability only, Roslyn needs no ordering), then classes (source order), then
        // the program classes and the run-unit entry wrapper. A class-only/interface-only compilation unit is
        // legal (§2023:10.6): its module emits the types, a registrar with nothing to register (the record names it), and an
        // empty Main.
        foreach (var iface in comp.Interfaces)
            if (comp.Expansions.EmittedHere(iface.ClrName))
                Unit($"interface {iface.ClrName}", null, interfaceUnits.EmitInterfaceUnit(iface));
        // A class's copies render from the units of the group's classes and from the copy sources of the imported classes it carries.
        IReadOnlyList<OoClassUnit> rendered = comp.CopyUnits.Count == 0 ? classes : [.. classes, .. comp.CopyUnits];
        foreach (var cls in classes)
            if (comp.Expansions.EmittedHere(cls.Symbol.ClrName))
            {
                var (halves, interfaces, copies) = classUnits.EmitClassUnit(cls, rendered);
                Unit($"class {cls.Symbol.ClrName}", null, [.. halves, .. interfaces]);
                if (!copies.IsEmpty) Unit($"class {cls.Symbol.ClrName} copies", null, [.. copies]);
            }
        foreach (var skeleton in comp.Expansions.Skeletons)
            Unit($"skeleton {skeleton.ClrName}", null, ClassUnitEmitter.EmitSkeletonUnit(skeleton, comp.PublishesSignatures));
        // the class halves, class interfaces and skeletons are TypeDecls of the module, in one type scope with the host entries
        var oneScopeTypes = classes.SelectMany(c => c.Symbol.FactoryOrInstanceClrNames)
            .Concat(comp.Interfaces.Select(i => i.ClrName)).Select(t => t.Name)
            .Concat(comp.Expansions.Skeletons.Select(s => s.ClrName)).ToList();
        // The object types the module names and does not declare (EmitModule.OoTypes), each with the metadata identity of its home:
        // the instance and factory types, class interfaces and copy types of every imported class (OoClassSymbol.ClrNamesAs), each in the
        // namespace of the module it was imported from; every imported interface; and an expansion written apart, by the local name it is imported under, in the assembly that
        // holds it. The module's own class halves, class interfaces and skeletons are its TypeDecls, so they are no entry (an expansion this module emits is one). The standard class BASE is no entry either: a reference
        // to it is the runtime's type (CarrierTypes), so a ModuleType naming BASE that no group class declares is refused.
        var ooTypes = new Dictionary<string, OoType>(StringComparer.Ordinal);
        void Named(ClrTypeName type, TypeRef home)
        {
            string name = CarrierTypes.OfModuleClass(type).QualifiedName;
            if (ooTypes.TryGetValue(name, out var known) && known.Home != home)
                throw new InvalidOperationException($"the object type {name} is imported from {known.Home} and from {home}");
            ooTypes[name] = new OoType(name, home);
        }
        foreach (var c in comp.Imported.Classes)
            foreach (var name in c.ClrNamesAs(c.ClrName))
                Named(name, ImportedHome(name, c.Imported!));
        foreach (var i in comp.Imported.Interfaces) Named(i.ClrName, ImportedHome(i.ClrName, i.Imported!));
        foreach (var placement in comp.Expansions.All.Where(e => e.Where is not ExpansionWhere.InGroup))
        {
            string assembly = Path.GetFileNameWithoutExtension(placement.HoldingFile!);   // the file of an expansion is named for its assembly (ExpansionPlacementPass's HomeOf)
            foreach (var type in placement.Types!) Named(type.LocalName, new TypeRef(assembly, placement.ClrNamespace!, type.HomeName, 0));
        }
        // The registrar types of the modules whose types this one names: the homes of the types above, so no type can be named whose module the registration does not state.
        var references = new List<ModuleType>();
        foreach (var (assembly, clrNamespace) in ooTypes.Values.Select(t => (t.Home.Assembly, t.Home.Namespace)).Distinct().ToList())
        {
            var registrar = new ClrTypeName(ModuleNamespace.RegistrarClass, new ModuleNamespace(clrNamespace));
            Named(registrar, new TypeRef(assembly, clrNamespace, ModuleNamespace.RegistrarClass, 0));
            references.Add(CarrierTypes.OfModuleClass(registrar));
        }
        // The representation the module states where it registers and in its record, of every type that holds code or data: the trailer below
        // adds only the profiles of the units' formals and returning items, which their own classes and host entries hold.
        SignEncoding? signEncoding = null;
        if (units.Count == 0)
        {
            signEncoding = ModuleSignEncoding.Of(types, comp.SignEncoding);
            Unit("module trailer", null, ModuleRegistrarEmitter.EmitEmptyEntry(ns, references, signEncoding));
        }
        else
        {
            foreach (var unit in units)
                if (unit.Parent is null && !unit.IsPrototype)   // a prototype has no body (§2023:10.6.2 SR4f), no class
                    foreach (var program in _programClasses.EmitProgramClasses(unit)) Unit($"program {program.Name}", program.Name, program);
            // The .NET host surface: one public class per outermost unit, named
            // in the module namespace's type scope beside every type the module already declares there. The over-punch convention
            // is the compilation's one: a group of prototypes alone (the library that publishes them to the
            // external repository) emits no program class, so no unit emitter is current here.
            Unit("host entries", null, new HostEntryEmitter(comp.SignEncoding, _atoms,
                (data, entryClass, profiled) => new DataEmitter(new EmitContext(data, _names, _atoms, _masks, _resolution, _whenCompiledStamp, RangeCollationFields.Of(data, null), ElementEmissionScope.None,
                    TreeEmission.OfHostEntry(entryClass, profiled))),
                comp.Edition).Emit(comp.EntryUnits,
                units.Select(u => u.ClassName).Concat(oneScopeTypes).Concat(ModuleNamespace.ReservedTypeNames)));
            signEncoding = ModuleSignEncoding.Of(types, comp.SignEncoding);
            Unit("module trailer", null,
                ModuleRegistrarEmitter.EmitEntryWrapper(units, comp.MainUnit, anyFiles, ns, units.Any(u => !u.IsPrototype) ? Current.BoundaryItems : null, references, signEncoding));
        }
        Unit("method resolution", null, _resolution.Emit());   // every invocation and returning description §2023:9.3.6 reads at run time, once, after the units that named them
        Unit("method links", null, _links.Emit());   // every member of another module a statement names, once, after the units that named them
        Unit("group atoms", null, _atoms.Emit());   // every §2023:8.5.1.12 atom array a unit named, once, after the declared registrar and entry
        Unit("edit masks", null, _masks.Emit());   // every mask of an edited item a unit named, once, after the units that named them
        var attribute = RepositoryAttributeNodes.Node(b, RepositoryAttributes.ModuleAttribute(ns.RegistrarClrName,
            RepositoryAttributes.IndexOf(comp.Interfaces, classes, comp.Expansions, comp.EntryUnits), comp.Edition, comp.PublishesSignatures, signEncoding));
        var declaration = b.Stamp(new ModuleDecl(assemblySimpleName, types.ToImmutable(), [attribute, .. attributes.Select(a => RepositoryAttributeNodes.Node(b, a))])
        {
            Namespace = ns.ClrName,
            Imports = imports.ToImmutable(),
        });
        return new EmitModule(emitted, ooTypes.Count == 0 ? declaration : ForeignConversions.Asked(declaration, ooTypes.ContainsKey), [.. ooTypes.Values.Where(t => !types.Any(d => d.Name == t.Name))]);
    }

    /// <summary>The home of <paramref name="name"/>, a type of the module <paramref name="from"/> states: its type name in that module's namespace, in the assembly it was imported from.</summary>
    private static TypeRef ImportedHome(ClrTypeName name, ImportedFrom from) =>
        name.Module?.ClrName == from.ClrNamespace
            ? new TypeRef(from.AssemblyName, from.ClrNamespace, name.Name, 0)
            : throw new InvalidOperationException($"the imported type {name} is no type of the module {from.ClrNamespace} it was imported from");

    /// <summary>Every program unit of the compilation, the top-level units and, recursively, their contained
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
