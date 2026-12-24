// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;


/// <summary>
/// The RUN-UNIT emission orchestrator (the inter-program half;
/// INTERPROGRAM_DESIGN D1–D5; ISO §2023:14.9.4 / §2023:14.9.5 / §2023:14.2 /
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
    private readonly NameAllocator _names = new(NameLifetime.RunUnit);
    private readonly GroupAtomTable _atoms = new();   // ONE per run unit, like _names
    private readonly MethodResolutionTable _resolution = new();   // ONE per run unit, like _atoms
    private readonly MethodLinkTable _links = new();   // ONE per run unit, like _atoms
    private readonly DispatchState _dispatchState = new();
    private readonly EcState _ecState = new();
    private OoEmitter _oo = null!;
    private ProgramClassEmitter _programClasses = null!;

    /// <summary>The WHEN-COMPILED stamp for THIS compilation (§2023:15.99.3 RV2 — "the date and time of compilation
    /// of the compilation unit that contains this function"), captured once per <c>Lowerer.Lower</c> through the
    /// injectable <see cref="WiseOwl.Cobol.Frontend.Common.CompilationInputs.CompileClock"/> seam (deep-dive D6) and shared
    /// by every unit of the run unit — contained source units bake the CONTAINING compilation's stamp (r2's
    /// second sentence). Per-compilation, NOT per-process: a long-lived compiler process gives
    /// each successive compilation its OWN capture.</summary>
    private readonly Lazy<string> _whenCompiledStamp;

    /// <summary>The clause-subscript members of the classes emitted so far (<see cref="ClauseSubscriptMembers"/>), which a contained program calls.</summary>
    private readonly Dictionary<PositionEvaluated, MethodRef> _clauseSubscriptMembers = new(ReferenceEqualityComparer.Instance);

    /// <param name="inputs">The compilation's ambient-input record. The WHEN-COMPILED capture reads
    /// the compile clock THROUGH it, and only on first use — a compilation that never renders WHEN-COMPILED never
    /// reads the clock, so its output is a function of its inputs alone.</param>
    internal ProgramEmitter(WiseOwl.Cobol.Frontend.Common.CompilationInputs? inputs = null)
    {
        var recorder = inputs ?? new WiseOwl.Cobol.Frontend.Common.CompilationInputs();
        _whenCompiledStamp = new Lazy<string>(
            () => CobolDate.Format21(recorder.ReadCompilationTime(WiseOwl.Cobol.Frontend.Common.CompilationInputs.CompileClock)),
            LazyThreadSafetyMode.None);
    }

    /// <summary>The CURRENT unit's collaborator set — re-created by <see cref="BeginUnit"/> at each unit
    /// switch (the ONE unit-switch entry all three unit kinds share, Step 9m/9n).</summary>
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
        string? selfType = null, string? unitType = null, IReadOnlySet<string>? referenceBridges = null, IReadOnlySet<string>? cellBridges = null,
        IReadOnlyList<DataItem>? classRegisters = null)
        => Current = new UnitEmitters(data, places, _names, _atoms, _dispatchState, _ecState, _oo,
            _clauseSubscriptMembers, _whenCompiledStamp, RangeCollationFields.Of(data, container), element, Containers(container), selfType, unitType, referenceBridges, cellBridges, classRegisters);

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
    /// OO class table and interface-data forests arrive ON the compilation (P6 Step 2), so emission does not
    /// touch the bind host's session state.</summary>
    /// <param name="assemblySimpleName">The emitted assembly's simple name: every emitted type lives in its
    /// one-segment namespace <c>Cobol.&lt;S&gt;</c> (<see cref="CsNames.ModuleNamespaceOf"/>; DESIGN-external-repository
    /// §2023:4.5).</param>
    internal EmitModule Emit(BoundCompilation comp, string assemblySimpleName)
    {
        _ecState.Active = comp.EcActive;
        _oo = new OoEmitter(_dispatchState, _ecState, this, _resolution, _links, comp.InterfaceData, comp.InterfaceRecords, comp.OoAdapters,
            comp.Imported, comp.Expansions);
        _programClasses = new ProgramClassEmitter(this, _dispatchState, _ecState, _oo,
            new ActivatedFormalEmitter(_atoms));
        var units = comp.Units;
        var classes = comp.ClassUnits;
        bool anyFiles = comp.AnyFiles;

        // The module, its units and its declared types are this builder's values (kb/Work PB6980).
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        // The module's namespace, imports and record (DESIGN-external-repository §4.5, §6.2): a declaration of the program shell, which the C# printer
        // writes as the file's header (the generated-code banner, the nullable and warning pragmas, the line mapping DESIGN-listing.md section 6.9 needs, the assembly
        // attribute, the namespace and its using directives) and the IL emitter as the assembly's attributes. Every emitted type lives in Cobol.<S>, and every name outside
        // it is global::-rooted: the using directives sit INSIDE the namespace and name their namespaces from global::, so a simple name such as CobolNum finds the
        // runtime's type before C# searches the enclosing Cobol namespace, and a qualified one is written global::System.… — an assembly named System, WiseOwl or CobolNum
        // (whose namespace Cobol.System … is a member of Cobol) captures neither (CS0234 / CS0118 on legal source otherwise).
        var ns = CsNames.ModuleNamespaceOf(assemblySimpleName);
        // ⛔ Every namespace imported here is listed in CsNames.ImportedNamespaces, whose types' simple names no C# name generated from a COBOL word may spell;
        // ImportedTypeNameDriftTests reads this list.
        var imports = ImmutableArray.CreateBuilder<ImportDecl>();
        ImportDecl Import(string name) => b.Stamp(new ImportDecl(name));
        imports.Add(Import(CsNames.SystemNamespace));            // Int128, the wide arithmetic carrier (numeric design D1)
        imports.Add(Import(CsNames.RuntimeNamespace));           // CobolNum / CobolString substrates and the inter-program ABI (ManagedPointer / ICobolProgram / ProgramRegistry)
        if (anyFiles) imports.Add(Import(CsNames.RuntimeIoNamespace));   // CobolFile, the sequential file-I/O facade (§8)
        // The EC model, OR any class (D10): every class's generated __CobolInvoke switch raises CobolFatalException (EC-OO-UNIVERSAL, §2023:14.9.23.4 GR7c). A
        // class-less EC-free program keeps the zero-scaffolding invariant (SSOT §18.16: the test greps the namespace).
        if (_ecState.Active || classes.Count > 0) imports.Add(Import(CsNames.RuntimeExceptionsNamespace));
        // A CHARACTER CLASSIFICATION clause anywhere in the compilation group (a program, or a CLASS-ID whose methods carry it as an activation local): the
        // Globalization types (CharacterClassification / LocalePhraseKind, ISO §2023:12.3.6). Zero-scaffolding otherwise.
        if (UnitsOf(comp).Any(u => u.Data.Configuration.Classification is not null)
            || classes.Any(c => c.Data.Configuration.Classification is not null || c.FactoryData.Configuration.Classification is not null))
            imports.Add(Import(CsNames.RuntimeGlobalizationNamespace));
        // An expansion that lives in another assembly (imported, or written to one of its own; DESIGN-external-repository §10.5) is named by its simple name,
        // as one of this module's classes is, so the code bound against it needs no second spelling.
        foreach (var placement in comp.Expansions.All.Where(e => e.Where is not ExpansionWhere.InGroup))
        {
            imports.Add(b.Stamp(new ImportDecl(placement.ClrNamespace!, placement.LocalName, placement.TypeName)));
            if (placement.LocalFactoryName is not null)
                imports.Add(b.Stamp(new ImportDecl(placement.ClrNamespace!, placement.LocalFactoryName, placement.FactoryTypeName)));
        }
        var attribute = RepositoryAttributeNodes.Node(b, RepositoryAttributes.ModuleAttribute(ns.RegistrarClrName,
            RepositoryAttributes.IndexOf(comp.Interfaces, classes, comp.Expansions, comp.EntryUnits), comp.Edition, comp.PublishesSignatures));

        // ⛔ THE MODULE'S UNITS, IN THE ORDER THE PROGRAM IS WRITTEN (EmitModule.Units): each one an empty body at the module's top level and the types it declares, which
        // the printers print in that order. The module's types are the units' declared types, in that order.
        var emitted = new List<EmitUnit>();
        var types = ImmutableArray.CreateBuilder<TypeDecl>();
        void Unit(string name, string? selfType, params IEnumerable<TypeDecl?> declared)
        {
            ImmutableArray<TypeDecl> own = [.. declared.OfType<TypeDecl>()];
            types.AddRange(own);
            emitted.Add(new EmitUnit(name, b.Block(), selfType, own.IsEmpty ? default : [.. own.Select(t => t.Name)]));
        }

        // Interfaces first (readability only — Roslyn needs no ordering), then classes (source order), then
        // the program classes and the run-unit entry wrapper. A class-only/interface-only compilation unit is
        // legal (§2023:10.6) — its module emits the types, a registrar with nothing to register (the record names it), and an
        // empty Main.
        foreach (var iface in comp.Interfaces)
            if (comp.Expansions.EmittedHere(iface.ClrName))
                Unit($"interface {iface.ClrName}", null, _oo.EmitInterfaceUnit(iface));
        // A class's copies render from the units of the group's classes and from the copy sources of the imported classes it carries.
        IReadOnlyList<OoClassUnit> rendered = comp.CopyUnits.Count == 0 ? classes : [.. classes, .. comp.CopyUnits];
        foreach (var cls in classes)
            if (comp.Expansions.EmittedHere(cls.Symbol.ClrName))
            {
                var (halves, interfaces, copies) = _oo.EmitClassUnit(cls, rendered);
                Unit($"class {cls.Symbol.ClrName}", null, [.. halves, .. interfaces]);
                if (!copies.IsEmpty) Unit($"class {cls.Symbol.ClrName} copies", null, [.. copies]);
            }
        foreach (var skeleton in comp.Expansions.Skeletons)
            Unit($"skeleton {skeleton.ClrName}", null, OoEmitter.EmitSkeletonUnit(skeleton, comp.PublishesSignatures));
        // the class halves, class interfaces and skeletons are TypeDecls of the module, in one type scope with the host entries
        var oneScopeTypes = classes.SelectMany(c => c.Symbol.FactoryOrInstanceClrNames)
            .Concat(comp.Interfaces.Select(i => i.ClrName))
            .Concat(comp.Expansions.Skeletons.Select(s => s.ClrName)).ToList();
        // ⛔ THE OBJECT TYPES THE MODULE NAMES AND DOES NOT DECLARE (EmitModule.OoTypes), each with the metadata identity of its home (DESIGN-external-repository §10.1,
        // §10.5): the instance and factory types, class interfaces and copy types of every imported class (OoClassSymbol.ReferenceClrNames, CopiedSuperclasses), each in the
        // namespace of the module it was imported from; every imported interface; and an expansion written apart, by the local name it is imported under, in the assembly that
        // holds it. The module's own class halves, class interfaces and skeletons are its TypeDecls, so they are no entry (an expansion this module emits is one). The standard class BASE is no entry either: a reference
        // to it is the runtime's type (CarrierTypes), so a ModuleType naming BASE that no group class declares is refused.
        var ooTypes = new Dictionary<string, OoType>(StringComparer.Ordinal);
        void Named(string name, TypeRef home)
        {
            if (ooTypes.TryGetValue(name, out var known) && known.Home != home)
                throw new InvalidOperationException($"the object type {name} is imported from {known.Home} and from {home}");
            ooTypes[name] = new OoType(name, home);
        }
        foreach (var c in comp.Imported.Classes)
            foreach (var name in c.ReferenceClrNames.Concat(ImportedCopyTypes(c)))
                Named(name, ImportedHome(name, c.Imported!));
        foreach (var i in comp.Imported.Interfaces) Named(i.ClrName, ImportedHome(i.ClrName, i.Imported!));
        foreach (var placement in comp.Expansions.All.Where(e => e.Where is not ExpansionWhere.InGroup))
        {
            string assembly = Path.GetFileNameWithoutExtension(placement.HoldingFile!);   // the file of an expansion is named for its assembly (ExpansionPlacementPass's HomeOf)
            Named(placement.LocalName!, new TypeRef(assembly, placement.ClrNamespace!, placement.TypeName!, 0));
            if (placement.LocalFactoryName is not null) Named(placement.LocalFactoryName, new TypeRef(assembly, placement.ClrNamespace!, placement.FactoryTypeName!, 0));
        }
        // The modules whose types this one names: the homes of the types above, so no type can be named whose module the registration does not state
        // (DESIGN-external-repository §15.4). Asked when every unit but the trailer is declared, because each states the types the code names.
        List<ModuleReference> References()
        {
            var references = new List<ModuleReference>();
            var used = ooTypes.Count == 0 ? [] : ModuleTypeNames.In(types);
            foreach (var home in ooTypes.Values.GroupBy(t => (t.Home.Assembly, t.Home.Namespace)).ToList())
            {
                var (assembly, clrNamespace) = home.Key;
                string registrar = NamingConvention.ImportedTypeName(new ModuleNamespace(clrNamespace), ModuleNamespace.RegistrarClass);
                Named(registrar, new TypeRef(assembly, clrNamespace, ModuleNamespace.RegistrarClass, 0));
                references.Add(new ModuleReference(new ModuleType(registrar), [.. home.Where(t => used.Contains(t.Name)).Select(t => new ModuleType(t.Name))]));
            }
            return references;
        }
        ModuleNeeds Needs() => ooTypes.Count == 0 ? new ModuleNeeds([], [], []) : new ModuleNeeds(References(),
            ModuleConversions.In(types, comp.Imported.Classes.Concat(classes.Select(c => c.Symbol)), comp.Imported.Interfaces.Concat(comp.Interfaces), ooTypes.ContainsKey),
            [.. types.Where(t => t.Interfaces.Append(t.BaseType).Any(s => s is ModuleType super && ooTypes.ContainsKey(super.QualifiedName))).Select(t => new ModuleType(t.Name))]);
        if (units.Count == 0)
            Unit("module trailer", null, ModuleRegistrarEmitter.EmitEmptyEntry(ns, Needs()));
        else
        {
            foreach (var unit in units)
                if (unit.Parent is null && !unit.IsPrototype)   // a prototype has no body (§2023:10.6.2 SR4f) — no class
                    Unit($"program {unit.ClassName}", unit.ClassName, _programClasses.EmitProgramClass(unit));
            // The .NET host surface (DESIGN-external-repository §4.3): one public class per outermost unit, named
            // in the module namespace's type scope beside every type the module already declares there. The over-punch convention
            // is the compilation's one (kb/Work PB803): a group of prototypes alone — the library that publishes them to the
            // external repository (DESIGN-external-repository §7.2) — emits no program class, so no unit emitter is current here.
            Unit("host entries", null, new HostEntryEmitter(comp.SignEncoding, _atoms,
                (data, entryClass, profiled) => new DataEmitter(new EmitContext(data, _names, _atoms, _whenCompiledStamp, RangeCollationFields.Of(data, null), ElementEmissionScope.None,
                    TreeEmission.OfHostEntry(entryClass, profiled))),
                comp.Edition).Emit(comp.EntryUnits,
                units.Where(u => u.Parent is null).Select(u => u.ClassName).Concat(oneScopeTypes).Concat(ModuleNamespace.ReservedTypeNames)));
            Unit("module trailer", null,
                ModuleRegistrarEmitter.EmitEntryWrapper(units, comp.MainUnit, anyFiles, ns, units.Any(u => !u.IsPrototype) ? Current.Call : null, Needs()));
        }
        Unit("method resolution", null, _resolution.Emit());   // every invocation and returning description §2023:9.3.6 reads at run time, once, after the units that named them
        Unit("method links", null, _links.Emit());   // every member of another module a statement names, once, after the units that named them
        Unit("group atoms", null, _atoms.Emit());   // every §2023:8.5.1.12 atom array a unit named, once, after the declared registrar and entry, where the atoms always stood
        return new EmitModule(emitted, b.Stamp(new ModuleDecl(assemblySimpleName, types.ToImmutable(), [attribute])
        {
            Namespace = ns.ClrName,
            Imports = imports.ToImmutable(),
        }), [.. ooTypes.Values.Where(t => !types.Any(d => d.Name == t.Name))]);
    }

    /// <summary>The home of <paramref name="name"/>, a type of the module <paramref name="from"/> names (<see cref="NamingConvention.ImportedTypeName"/>): its type name in that
    /// module's namespace, in the assembly it was imported from.</summary>
    private static TypeRef ImportedHome(string name, ImportedFrom from)
    {
        string prefix = NamingConvention.ImportedTypeName(new ModuleNamespace(from.ClrNamespace), "");
        return name.StartsWith(prefix, StringComparison.Ordinal) && name.IndexOf('.', prefix.Length) < 0
            ? new TypeRef(from.AssemblyName, from.ClrNamespace, name[prefix.Length..], 0)
            : throw new InvalidOperationException($"the imported type {name} is no type of the module {from.ClrNamespace} it was imported from");
    }

    /// <summary>The copy types of an imported class's derivation (<see cref="OoClassSymbol.CopiedSuperclasses"/>, §2002:9.3.9 NOTE), both halves of each, which its library
    /// declares: a SUPER call or an override in this module names the copy that defines the method it reaches.</summary>
    private static IEnumerable<string> ImportedCopyTypes(OoClassSymbol imported) =>
        Enumerable.Range(1, imported.CopiedSuperclasses().Count).Select(k => NamingConvention.CopyClassName(imported.ClrName, k))
            .SelectMany(copy => new[] { copy, NamingConvention.FactoryClassName(copy) });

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
