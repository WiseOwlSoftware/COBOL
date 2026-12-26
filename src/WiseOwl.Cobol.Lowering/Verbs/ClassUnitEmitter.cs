// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ A CLASS DEFINITION AS THE TYPES OF ITS DERIVATION (ISO §2023:11.3; OO deep-dive D1-D11): its object and factory types, the copies it carries of its other superclasses'
/// definitions, and the interfaces it is known by. One routine renders every one of them (<see cref="EmitTypeHalf"/>), as a unit of its own: <see cref="ProgramEmitter.BeginUnit"/>
/// re-creates the per-unit collaborators at each, so this run-unit scoped emitter reads them through the LIVE <see cref="ProgramEmitter.Current"/>, never a captured copy.
/// <para>The adapters and the imported types arrive from the immutable <c>BoundCompilation</c> (never the bind host's session state), and no OO answer is asked of the class table: the
/// binder wrote each into the bound data.</para>
/// <para>Every class carries its <c>[CobolUnit]</c>, and under <c>--repository-update on</c> its whole record (DESIGN-external-repository §7.1, §9.1): the class's facts, each method's
/// on the CLR method that implements it, each property's on the type of its accessors (§2023:6.2). The record is the one the binder wrote (<see cref="OoClassUnit.Record"/>): this
/// emitter transcribes it and never encodes one.</para>
/// </summary>
internal sealed class ClassUnitEmitter(ProgramEmitter program, DispatchState dispatch, EcState ecState, MethodResolutionTable resolution, MethodLinkTable links, OtherModules modules,
    InterfaceAdapterEmitter adapters, ExpansionPlacements expansions)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private UnitEmitters U => program.Current;
    private EmitContext Ctx => U.Ctx;

    /// <summary>
    /// Emit one COBOL class as a real C# class (deep-dive D1/D2/D3/D7): instance fields from OBJECT data
    /// (VALUE clauses become field initializers — the generated public parameterless ctor IS the predefined
    /// NEW factory, D4: C# runs base-then-derived initialization exactly like COBOL's inherited-then-own
    /// order), one <c>public virtual</c> method per METHOD-ID whose body runs its exit-bounded pc range, and
    /// ONE <c>__Dispatch</c> over the class's whole method-paragraph space (the same dispatcher body a program
    /// class gets — the emit-into-a-type reuse). Runs on the SAME per-unit emitter-state switch as
    /// <c>ProgramClassEmitter.EmitProgramClass</c>. Returns the class unit's text, in order: each type half's and each class
    /// interface's run of the module's top-level text, which the module's builder places as the unit's body (kb/Work PB6980).
    /// </summary>
    public (ImmutableArray<TypeDecl> Halves, ImmutableArray<TypeDecl> Interfaces, ImmutableArray<TypeDecl> Copies) EmitClassUnit(OoClassUnit cls, IReadOnlyList<OoClassUnit> group)
    {
        // The INSTANCE class (D1/D2 + slice 3a: `: BASE` when the class INHERITS, else the CobolObject runtime root; Roslyn
        // needs no declaration ordering). A class with several superclasses derives from its FIRST, through the copies it
        // carries of the others' definitions, stacked above it nearest first (CopyBaseOf). The DIRECT
        // IMPLEMENTS list joins the base list (§2023:11.8 — the closure arrives transitively at the C# level), and a CARRIED
        // class's interface with it; covariant-return conformances render as EXPLICIT interface implementations (D-I1's
        // adapter cure: C# forbids covariant interface implementations that §2023:9.3.8.2.3 5a/5c2 permit).
        // A copy whose lineage holds a copy stacked above it implements its interfaces here (OoClassSymbol.CopiesImplementedAt).
        var copies = cls.Symbol.CopiedSuperclasses();
        var implementedHere = cls.Symbol.CopiesImplementedAt(0).ToList();
        var instBase = CarrierTypes.OfClass(CopyBaseOf(cls.Symbol, copies, 0, factory: false));
        var instFaces = cls.Symbol.Implements.Select(i => i.ClrName)
            .Concat(cls.Symbol.IsCarried ? [NamingConvention.ClassInterfaceName(cls.Symbol.ClrName)] : [])
            .Concat(implementedHere.SelectMany(c => c.Implements.Select(i => i.ClrName).Append(NamingConvention.ClassInterfaceName(c.ClrName))))
            .Distinct().ToList();
        var members = new EmitBuilder();
        using var memberFamily = members.Family(EmitFamily.ObjectOrientedUnits);
        var instSelf = CarrierTypes.OfModuleClass(cls.Symbol.ClrName);
        var instExtras = new List<EmitMember>(adapters.Adapters(members, cls.Symbol, instSelf, cls.Symbol, factory: false));
        foreach (var c in implementedHere) instExtras.AddRange(adapters.Adapters(members, cls.Symbol, instSelf, c, factory: false));
        instExtras.AddRange(adapters.ClassInterfaceAdapters(members, cls.Symbol, 0, instSelf, factory: false));   // §2002:11.2.2 SR7: one name, two inherited prototypes
        // §2023:16.2.2.2 GR1 — FactoryObject "determines the class of the object": the runtime BASE reads it from this
        // override, and the most-derived class's override is the runtime class's factory. Only a class that has
        // BASE's object interface has one (§2023:16.1: "This use is not required").
        bool lifeCycle = cls.Symbol.InheritsStandardBase;
        // §2023:9.3.6 match rule 3 d) 4./5. — "the class specified in the invocation" of a universal INVOKE is the class of the
        // object it runs on; each half names the other half's type, so the run-time relation can ask an ACTIVE-CLASS
        // formal's question of either (CobolObject.__FactoryClassType / __InstanceClassType).
        instExtras.Add(ClassHalfMembers.FactoryClassTypeOverride(members, cls.Symbol.FactoryClrName));
        if (lifeCycle) instExtras.Add(ClassHalfMembers.FactoryOfClassOverride(members, cls.Symbol.FactoryClrName));   // FactoryObject (ISO §2023:16.2.2.2 GR1)
        // The class's repository record (ISO §2023:8.13; DESIGN-external-repository §6.2): its [CobolUnit] always, and with
        // --repository-update on its facts and tables on this type, each method's on its CLR method, each property's on the
        // type of its accessors. The record's methods are the object roster, then the factory roster (the binder's encoder).
        var record = cls.Record;
        var methodRecords = record?.Class!.Methods;
        List<AttributeApplication> instAttributes = [RepositoryAttributes.UnitAttribute(expansions.KindOf(cls.Symbol.ClrName, RepositoryUnitKind.Class), cls.Name, cls.Symbol.ExternalizedName, record)];
        if (record is not null)
            instAttributes.AddRange(RepositoryAttributes.TableAttributes(record)
                .Concat(RepositoryAttributes.PropertyAttributes(record.Class!, factory: false))
                .Concat(record.Class!.Definition is { } definition ? [RepositoryAttributes.DefinitionAttribute(definition)] : []));
        // A class whose module publishes its record can be imported and inherited, so every type of its derivation renders each
        // method's SUPER target, which a SUPER in the importing module reaches (DESIGN-external-repository §6.2).
        bool publishes = record is not null && !cls.Symbol.IsFinal;
        var text = ImmutableArray.CreateBuilder<TypeDecl>();
        text.Add(EmitTypeHalf(new(cls.Symbol, 0, Factory: false, publishes), cls.Name, cls.Symbol.ClrName, cls.Symbol.HalfKey(factory: false), instBase, instFaces,
            cls.Data, cls.Places, cls.Bound, cls.Symbol.Methods,
            headerMembers: instExtras,
            sealedType: cls.Symbol.IsFinal,
            typeAttributes: instAttributes,
            methodRecords: methodRecords?.Take(cls.Symbol.Methods.Count).ToList()));

        // The FACTORY class (brief D11 — a REAL sibling singleton, NEVER statics: §2023:8.6.4 per-class copies of
        // inherited factory data; SELF-in-factory polymorphism SR4f + GR2; §2023:9.3.6 chain resolution). Every
        // CLASS-ID emits one — a class with no FACTORY paragraph still needs its own factory object and a
        // chain node for inherited factory methods.
        var facBase = CarrierTypes.OfClass(CopyBaseOf(cls.Symbol, copies, 0, factory: true));
        var facFaces = cls.Symbol.FactoryImplements.Select(i => i.ClrName)
            .Concat(cls.Symbol.IsCarried ? [NamingConvention.FactoryInterfaceName(cls.Symbol.ClrName)] : [])
            .Concat(implementedHere.SelectMany(c => c.FactoryImplements.Select(i => i.ClrName).Append(NamingConvention.FactoryInterfaceName(c.ClrName))))
            .Distinct().ToList();
        // The factory object (§2023:9.3.14.2), the current run unit's; a factory with any superclass hides that superclass's accessor (FactoryInstance).
        var extras = new List<EmitMember>
        {
            ClassHalfMembers.FactoryInstance(members, cls.Symbol.FactoryClrName, hides: cls.Symbol.Base is not null),
            ClassHalfMembers.InstanceClassTypeOverride(members, cls.Symbol.ClrName),
        };
        var facSelf = CarrierTypes.OfModuleClass(cls.Symbol.FactoryClrName);
        foreach (var c in implementedHere.Prepend(cls.Symbol)) extras.AddRange(adapters.Adapters(members, cls.Symbol, facSelf, c, factory: true));
        extras.AddRange(adapters.ClassInterfaceAdapters(members, cls.Symbol, 0, facSelf, factory: true));
        // New's creation step (§2023:16.2.1.2 GR1), exactly when the class has BaseFactoryInterface through INHERITS
        // (§2023:16.2; §2023:9.3.9): a covariant override of __FACTORY_BASE.__Create, so New invoked on a subclass's factory —
        // or through SELF in an inherited factory method — creates the RUNTIME factory's class. The generated
        // constructor IS the initialization (deep-dive D4); __FACTORY_BASE.__New wraps it with GR2's
        // resource-failure leg. A class that does not inherit BASE has no New at all.
        if (lifeCycle)
            extras.Add(ClassHalfMembers.CreateOverride(members, cls.Symbol.ClrName, CarrierTypes.OfClass(CopyBaseOf(cls.Symbol, copies, copies.Count, factory: true)),
                CarrierTypes.OfClass(CopyBaseOf(cls.Symbol, copies, copies.Count, factory: false))));   // New (ISO §2023:16.2.1.2 GR1)
        // The class's METHOD working-storage is static data (OO deep-dive D3), so a new run unit cannot make it fresh
        // by construction: each half that has any emits __ResetStatics (the ONE predicate, DataBindResult.EmitsStaticReset,
        // shared with RecordStructEmitter), and the factory ADOPTS both into the run unit that creates it — reset at
        // its start (§2023:14.6.2.3.2 case 1) and released at its termination (§2023:14.6.11 3/4/6). The base
        // call keeps a superclass's own adoption on the chain.
        // A copy of an imported class renders the unit its carried definition bound to (OoClassSymbol.CopySource).
        var copyUnits = CopyUnits(cls, group);
        var adopt = StaticResetOwners(cls, group);
        if (adopt.Count > 0)   // method WORKING-STORAGE → this run unit (ISO §2023:14.6.2.3.2 / §2023:14.6.11)
            extras.Add(ClassHalfMembers.AdoptRunUnitStorageOverride(members, cls.Symbol.FactoryClrName, BaseAdoption(cls.Symbol, group), adopt));
        text.Add(EmitTypeHalf(new(cls.Symbol, 0, Factory: true, publishes), cls.Name, cls.Symbol.FactoryClrName, cls.Symbol.HalfKey(factory: true), facBase, facFaces,
            cls.FactoryData, cls.FactoryPlaces, cls.FactoryBound, cls.Symbol.FactoryMethods, headerMembers: extras,
            sealedType: cls.Symbol.IsFinal,
            typeAttributes: record is null ? [] : [.. RepositoryAttributes.PropertyAttributes(record.Class!, factory: true)],
            methodRecords: methodRecords?.Skip(cls.Symbol.Methods.Count).ToList()));

        var copied = ImmutableArray.CreateBuilder<TypeDecl>();
        for (int k = 0; k < copyUnits.Count; k++)
            copied.AddRange(EmitCopy(cls.Symbol, copies, k, copyUnits[k], publishes));
        // the module's order is the types' order in its metadata: the halves, the class interfaces, then the copies
        return (text.ToImmutable(), cls.Symbol.IsCarried ? InterfaceUnitEmitter.EmitClassInterfaces(cls.Symbol) : [], copied.ToImmutable());
    }

    /// <summary>The bound unit of each class whose definitions <paramref name="cls"/> carries as a copy (<see cref="OoClassSymbol.CopiedSuperclasses"/>), in its order: a copy of an
    /// imported class renders the unit its carried definition bound to (<see cref="OoClassSymbol.CopySource"/>).</summary>
    private static List<OoClassUnit> CopyUnits(OoClassUnit cls, IReadOnlyList<OoClassUnit> group) =>
        [.. cls.Symbol.CopiedSuperclasses().Select(c => group.FirstOrDefault(u => ReferenceEquals(u.Symbol, c.CopySource ?? c)) is { } u ? u
            : throw new InvalidOperationException($"ClassUnitEmitter: class '{cls.Name}' carries a copy of '{c.Name}', which this module does not bind (OoClassTableBuilder refuses it COBOL9467 or COBOL9468)"))];

    /// <summary>The types of <paramref name="cls"/>'s derivation whose method WORKING-STORAGE its factory adopts (OO deep-dive D3): each half, its own and each copy's, that emits
    /// <c>__ResetStatics</c> (the ONE predicate, <see cref="DataBindResult.EmitsStaticReset"/>, shared with RecordStructEmitter).</summary>
    private static List<ClrTypeName> StaticResetOwners(OoClassUnit cls, IReadOnlyList<OoClassUnit> group) =>
        [.. new[] { (cls.Data, cls.Symbol.ClrName), (cls.FactoryData, cls.Symbol.FactoryClrName) }
            .Concat(CopyUnits(cls, group).SelectMany((u, k) => new[]
            {
                (u.Data, NamingConvention.CopyClassName(cls.Symbol.ClrName, k + 1)),
                (u.FactoryData, NamingConvention.FactoryClassName(NamingConvention.CopyClassName(cls.Symbol.ClrName, k + 1))),
            }))
            .Where(h => h.Item1.EmitsStaticReset)
            .Select(h => h.Item2)];

    /// <summary>The <c>__AdoptRunUnitStorage</c> a factory's own adoption runs first, by a base call: the nearest factory down the emitted bases that declares one (a class of the
    /// module whose factory adopts any storage, <see cref="StaticResetOwners"/>), else the runtime root's; a class the module only imports answers for itself, as its own
    /// factory type (Roslyn reads it; the IL emitter refuses a module that names one). A copy's factory declares none: its class's factory adopts the copy's storage.</summary>
    private static MethodRef BaseAdoption(OoClassSymbol cls, IReadOnlyList<OoClassUnit> group)
    {
        for (var below = cls.EmittedBase; below is not null && CarrierTypes.OfClass(below.ClrName) is ModuleType; below = below.EmittedBase)
        {
            var unit = group.FirstOrDefault(u => ReferenceEquals(u.Symbol, below));
            if (unit is null || StaticResetOwners(unit, group).Count > 0)
                return new MethodRef(CarrierTypes.OfModuleClass(NamingConvention.FactoryClassName(below.ClrName)), "__AdoptRunUnitStorage", [RuntimeRefs.Types.RunUnit], OoSignatureNodes.Void, false, 0);
        }
        return RuntimeRefs.CobolObject.__AdoptRunUnitStorage;
    }

    /// <summary>The C# base of the emitted type at <paramref name="position"/> of a class's derivation stack: position 0 is the
    /// class's own type, position k (1-based) its k-th copy (<see cref="EmitCopy"/>). Each derives from the copy below it, and the
    /// last from the emitted base's type — the derivation every C# base call walks.</summary>
    private static ClrTypeName CopyBaseOf(OoClassSymbol cls, IReadOnlyList<OoClassSymbol> copies, int position, bool factory)
    {
        if (position >= copies.Count && cls.EmittedBase is null) return ObjectRefDescriptor.UniversalClrName;
        ClrTypeName type = position < copies.Count ? NamingConvention.CopyClassName(cls.ClrName, position + 1) : cls.EmittedBase!.ClrName;
        return factory ? NamingConvention.FactoryClassName(type) : type;
    }

    /// <summary>⛔ ONE COPY OF A SUPERCLASS'S DEFINITIONS (§2002:9.3.9 NOTE: "the subclasses are treated as if their source code had a
    /// copy of the superclass definitions"). The <paramref name="k"/>-th class of
    /// <see cref="OoClassSymbol.CopiedSuperclasses"/> renders a second time — its object and factory halves, from its OWN bound
    /// unit, by the same <see cref="EmitTypeHalf"/> — as two types of <paramref name="cls"/>'s derivation stack, so every object of
    /// <paramref name="cls"/> has its own copy of that class's data (§2002:9.3.9: "Each instance object has its own copy of
    /// inherited data") and runs its methods with SELF the object itself. A copy renders the methods
    /// <see cref="OoClassSymbol.CopyRenders"/> names (method resolution inspects the lineage in the order §2002:9.3.5 GRL2.2
    /// gives, and a copy wins over the emitted base by C# dispatch), and each that a base call there reaches is an override. A copy
    /// implements its class's interfaces, so the object is an object of that class (§2023:9.3.9), and the interfaces of each copy
    /// stacked below it whose lineage holds it (<see cref="OoClassSymbol.CopiesImplementedAt"/>). No repository record: the copy is
    /// no unit (§2023:6.2 "Anchoring"). Returns its two halves' runs of the module's top-level text, the instance half first.</summary>
    private ImmutableArray<TypeDecl> EmitCopy(OoClassSymbol cls, IReadOnlyList<OoClassSymbol> copies, int k, OoClassUnit of, bool publishes)
    {
        var copied = of.Symbol;
        var halves = ImmutableArray.CreateBuilder<TypeDecl>(2);
        var implementedHere = cls.CopiesImplementedAt(k + 1).ToList();
        foreach (bool factory in new[] { false, true })
        {
            ClrTypeName type = NamingConvention.CopyClassName(cls.ClrName, k + 1);
            var copyBase = CarrierTypes.OfClass(CopyBaseOf(cls, copies, k + 1, factory));
            var copyFaces = implementedHere.SelectMany(c => (factory ? c.FactoryImplements : c.Implements).Select(i => i.ClrName)
                    .Append(factory ? NamingConvention.FactoryInterfaceName(c.ClrName) : NamingConvention.ClassInterfaceName(c.ClrName)))
                .Distinct().ToList();
            var members = new EmitBuilder();
            using var memberFamily = members.Family(EmitFamily.ObjectOrientedUnits);
            var self = CarrierTypes.OfModuleClass(factory ? NamingConvention.FactoryClassName(type) : type);
            List<EmitMember> adapterExtras = [.. implementedHere.SelectMany(c => adapters.Adapters(members, cls, self, c, factory)),
                .. adapters.ClassInterfaceAdapters(members, cls, k + 1, self, factory)];
            // A copy of an imported class: its factory type, initialized before any of its methods runs (RunUnit.FactoryObject), verifies the
            // deployed class still carries the definition the copy was made from (docs/OO_DESIGN.md, "A copy of an imported class", R2).
            StaticConstructorDecl? typeInitializer = factory && copied.CopyOf is { } imported ? ClassHalfMembers.CopiedDefinitionCheck(members, imported) : null;
            halves.Add(EmitTypeHalf(new(cls, k + 1, factory, publishes), copied.Name, factory ? NamingConvention.FactoryClassName(type) : type, copied.HalfKey(factory), copyBase, copyFaces,
                factory ? of.FactoryData : of.Data, factory ? of.FactoryPlaces : of.Places, factory ? of.FactoryBound : of.Bound,
                factory ? copied.FactoryMethods : copied.Methods,
                headerMembers: adapterExtras, typeInitializer: typeInitializer,
                sealedType: false, typeAttributes: [], methodRecords: null, emits: m => cls.CopyRenders(k + 1, m)));
        }
        return halves.MoveToImmutable();
    }

    /// <summary>The emit-into-a-type parameterization, realized (deep-dive Summary): ONE routine renders
    /// fields + methods + dispatch into a named type — called for the instance class and the factory class
    /// of every CLASS-ID (identical machinery; only the type identity, base, data forest, roster, and header
    /// extras differ). <paramref name="typeAttributes"/> are the type's repository attributes and
    /// <paramref name="methodRecords"/>, when the module carries signatures, the roster's method records in roster order. Returns the half as one run of the
    /// module's top-level text.</summary>
    private TypeDecl EmitTypeHalf(DerivationFrame frame, string cobolName, ClrTypeName csName, string describerPath, EmitType baseType, IReadOnlyList<ClrTypeName> interfaces,
        DataBindResult data, PlaceTable places, BoundProgram bound, IReadOnlyList<OoMethodSymbol> roster,
        IReadOnlyList<EmitMember> headerMembers, bool sealedType,
        IReadOnlyList<AttributeApplication> typeAttributes, IReadOnlyList<MethodRecord>? methodRecords, Func<OoMethodSymbol, bool>? emits = null,
        StaticConstructorDecl? typeInitializer = null)
    {
        if (methodRecords is not null && methodRecords.Count != roster.Count)
            throw new InvalidOperationException($"ClassUnitEmitter: {csName} has {roster.Count} methods and {methodRecords.Count} method records");
        // A class half is a source element of its own: its facts are built once, as the root of its unit's
        // emission context, so nothing of the program or class half emitted before it is in force here.
        program.BeginUnit(data, places, container: null, ElementEmissionScope.OfClassHalf(bound, describerPath, frame), selfType: csName.Name);
        dispatch.BeforeReportingSelectors.Clear();   // no GR4 report selector crosses into a class unit

        // The class's members, in declaration order: the nodes its producers return.
        var classMembers = ImmutableArray.CreateBuilder<EmitMember>();
        {
            if (typeInitializer is not null) classMembers.Add(typeInitializer);
            foreach (var member in headerMembers) classMembers.Add(member);
            var fields = new DataEmitter(Ctx);
            classMembers.AddRange(fields.Emit());   // WS → INSTANCE fields (D3/D11); method WS → statics; VALUE inits = field initializers (D4)
            // The class's OBJECT-COMPUTER members (ISO §2023:12.3.6 — §2023:11.3: a CLASS-ID's ENVIRONMENT DIVISION applies to its
            // methods): __COLLATE / __COLLATE_NAT as per-type constants, from the ONE helper the program emitter uses
            // (a method that compares or cases reads them, so a class that did not declare them would fail with CS0103). The
            // classification is NOT a field of a class: a method is re-entered on the same object, so each method body
            // resolves its own activation LOCAL (EmitMethod).
            foreach (var member in ObjectComputerEmit.Members(new EmitBuilder(), data, classificationField: false)) classMembers.Add(member);
            var self = CarrierTypes.OfModuleClass(csName);
            var members = new EmitBuilder();
            foreach (var member in ObjectCellEmitter.ExternalBackings(Ctx, members, data, self)) classMembers.Add(member);   // M2-OO-1i inc 5: a class EXTERNAL FD record → the shared run-unit cell
            // §2023:14.9.23.4 GR7d: each METHOD activation checks the external items its statements can
            // reference — this factory's or object's — so the half renders their registrations once, and every method
            // prologue passes them to the activation boundary with its own §2023:14.8.4.1 mask (EmitMethod).
            if (ExternalDescriptionEmitter.WantsExternalDescribes(data) && roster.Count > 0)
                classMembers.Add(ExternalDescriptionEmitter.ExternalDescribes(members, data, describerPath, classHalf: true));
            foreach (var member in ObjectCellEmitter.PointerBackings(Ctx, members, data, self)) classMembers.Add(member);   // BASED bridges + ADDRESS-OF cells of object/factory AND method data
            foreach (var member in U.ReportSection.EmitReportMembers()) classMembers.Add(member);   // M2-OO-1i review: a class REPORT SECTION's engine fields + compose methods (Report Writer is complete)
            foreach (var member in U.ScreenSection.EmitScreenMembers()) classMembers.Add(member);   // a class SCREEN SECTION's engine fields and the methods they call back
            foreach (var member in FileMembers(csName, baseType, data)) classMembers.Add(member);   // M2-OO-1i: object/factory file connectors + report construction register in an emitted ctor
            // A method file verb under >>TURN EC-I-O … CHECKING emits an __IoCheckEc call (§2023:9.1.13.1 fatal-status
            // default); the class type must declare it. A class has no USE declaratives (Declaratives == null), so
            // EcEmitIoCheckEc reduces to the status→EC bridge — no __RunUse/__EcDispatch needed (M2-OO-1i review).
            // C1 (design SSOT §9.10.1): when ANY method has an F3 PERFORM (bound.Ec.HasF3Perform is class-level true),
            // the class-member __IoCheckEc must carry its frame-first branch (GR17 — a WHEN preempts the USE) and the
            // class needs the __EcPerform raise-site funnel. Both read Ctx.Element.UnitHasF3Perform AT EMIT TIME, which is false
            // for the class half (set true only PER METHOD) — so these two class members are emitted under the class members'
            // own facts (ElementEmissionScope.OfClassMembers). Byte-identical when no method has F3 (HasF3Perform false ⇒ flag false).
            using (Ctx.EnterElement(Ctx.Element.OfClassMembers(bound, roster)))
            {
                if (bound.Ec is { HasIoChecked: true }) classMembers.Add(U.Declaratives.EmitIoCheckEc([], inMethod: false));
                if (bound.Ec is { HasF3Perform: true }) classMembers.Add(U.Declaratives.EmitEcPerformMember());   // the raise-site funnel, once per class (§9.10.1-C1)
            }
            if (bound.Paragraphs.Count > 0)
            {
                // the paragraph count of every method: one pc space
                var constants = Ctx.Tree!.Builder;
                using var constantFamily = constants.Family(EmitFamily.ObjectOrientedUnits);
                classMembers.Add(constants.Stamp(new ConstDecl("__N", Visibility.Private, constants.Constant(Int, bound.Paragraphs.Count))));
            }
            // A SUPER TARGET of this type (OoClassSymbol.SuperTargets) renders its body under the non-virtual target
            // name, which a SUPER call reaches directly, and its method slot, when the type has one, calls it.
            var targets = frame.Stack.SuperTargets.Where(t => t.Position == frame.Position && t.Method.IsFactory == frame.Factory).Select(t => t.Method).ToHashSet();
            // The CLR members for which the class has several methods an invocation can bind (§2023:9.3.6), which its own type selects among.
            List<IReadOnlyList<OoMethodSymbol>> selectors = frame.Position == 0
                ? [.. frame.Stack.UniversalSearches.Where(s => s.Factory == frame.Factory && s.Containing is null).SelectMany(s => s.Methods.GroupBy(m => m.Slot)).Select(member => member.ToList()).Where(member => member.Count > 1)]
                : [];
            // the type's emitters, over the half's own collaborators (BeginUnit)
            var slotEmitter = new MethodSlotEmitter(frame, self, U.MethodCalls, resolution);
            var methods = new MethodEmitter(Ctx, U.Places, U.MethodBoundary, slotEmitter, U.ResultLengths, U.Raises, U.SeqIo, U.ClauseSubscripts, U.ReportWriter, U.Dispatch, U.Declaratives, dispatch, ecState);
            var slots = new EmitBuilder();
            using var slotFamily = slots.Family(EmitFamily.ObjectOrientedUnits);
            for (int i = 0; i < roster.Count; i++)
            {
                bool slot = emits?.Invoke(roster[i]) ?? true;
                if (!frame.Publishes && !targets.Contains(roster[i]))
                {
                    if (slot) classMembers.Add(methods.EmitMethod(bound, roster[i], bound.Methods![i], fields, methodRecords?[i]));
                    continue;
                }
                string target = NamingConvention.SuperTargetName(roster[i].Owner, roster[i].ClrName);
                classMembers.Add(methods.EmitMethod(bound, roster[i], bound.Methods![i], fields, record: null, superTarget: target));
                if (selectors.Find(s => ReferenceEquals(s[0], roster[i])) is { } presented) classMembers.Add(slotEmitter.MethodSelector(slots, presented, methodRecords?[i]));
                else if (slot) classMembers.Add(slotEmitter.SuperTargetSlot(slots, roster[i], target, methodRecords?[i]));
            }
            foreach (var presented in selectors.Where(s => !roster.Contains(s[0]))) classMembers.Add(slotEmitter.MethodSelector(slots, presented, record: null));
            foreach (var entry in slotEmitter.SuperEntries(slots)) classMembers.Add(entry);
            // the members that evaluate the clause operands' subscripts the half's code named (ClauseSubscriptMembers), once every method is emitted
            using (Ctx.Tree!.Builder.Family(EmitFamily.ObjectOrientedUnits)) classMembers.AddRange(U.ClauseSubscripts.TakeMembers(Ctx.Tree!.Builder));
            // D10: the universal-dispatch switch (BOTH halves — a universal reference can hold a factory object)
            foreach (var member in new UniversalDispatchEmitter(Ctx, frame, self, U.MethodBoundary, U.MethodCalls, U.BoundaryItems, U.MoveSending, modules).CobolInvokeMembers(cobolName, emits is null ? roster : [.. roster.Where(emits)])) classMembers.Add(member);
            classMembers.AddRange(links.TakeMembers());   // the base calls of methods another module declares
        }
        var typeBuilder = Ctx.Tree!.Builder;
        using var family = typeBuilder.Family(EmitFamily.ObjectOrientedUnits);
        return typeBuilder.Stamp(new TypeDecl(csName.Name, sealedType ? TypeDeclKind.SealedClass : TypeDeclKind.Class, Visibility.Public,
            [.. interfaces.Select(CarrierTypes.OfClass)], classMembers.ToImmutable(), [.. typeAttributes.Select(a => RepositoryAttributeNodes.Node(typeBuilder, a))]) { BaseType = baseType });
    }

    /// <summary>⛔ THE FILE CONNECTORS OF AN OBJECT OR FACTORY (M2-OO-1i; ISO §2023:9.3.1, one connector per object; §2023:9.1.4, closed when the object is deleted): a minted-key
    /// field for each instance file, initialized once per object (a field initializer runs before the constructor's base call and body, so the registration sees it live), and
    /// the constructor that runs its base class's parameterless one, then registers each host file under its key (<see cref="UseTierEmitter.FileKey"/>), then constructs the report engines AFTER their FDs register
    /// (REPORT_WRITER_DESIGN §4), then tracks each instance file for the implicit CLOSE. An EXTERNAL file has a static literal key and no field; an SD is the runtime's sort work,
    /// never a host connector. The registration is FileRegistrationEmitter's nodes; the report construction is ReportSectionEmitter's.</summary>
    /// <para>⛔ Nothing else installs here. Dynamic file assignment (ISO §2023:12.4.5.3 GR3 b / §2023:9.1.21) and the LINAGE operand values (§2023:13.18.34.4 GR6b) travel with
    /// the OPEN/WRITE statements that read them, so this constructor and DispatchEmitter's <c>__Activate</c> cannot drift apart on them.</para>
    private ImmutableArray<EmitMember> FileMembers(ClrTypeName csName, EmitType baseType, DataBindResult data)
    {
        var hostFiles = data.Files.Declared.Where(f => !f.IsSortMerge).ToList();
        if (hostFiles.Count == 0 && data.Screens.Declared.Count == 0) return [];
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var self = CarrierTypes.OfModuleClass(csName);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var f in hostFiles)
            if (NamingConvention.InstanceFileKeyName(f) is { } field)
                members.Add(b.Stamp(new FieldDecl(field, Str, Nullability.Oblivious, false, true, Visibility.Private, [],
                    b.Call(RuntimeRefs.CobolFile.MintInstanceKey, null, b.Constant(Str, f.ConnectorKey.Text)))));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.AddRange(U.SeqIo.Registration.FileRegistration(U.KeyedIo));   // each file registers under its key: a literal, or this.__fkey_X
        body.AddRange(U.ReportSection.EmitReportConstruction());   // a REPORT SECTION's engines, after their FDs register
        members.AddRange(U.ReportControls.TakeHeldControlFields(b));   // the held CONTROL subscripts the construction named
        body.AddRange(U.ScreenSection.EmitScreenConstruction());   // a SCREEN SECTION's engines: a new object is in the initial state (§2023:14.6.2.3.2)
        foreach (var f in hostFiles.Where(f => f.ConnectorKey.IsPerObject))   // closed and dropped when the object is deleted (§2023:9.1.4)
            body.Add(b.Do(b.Call(RuntimeRefs.CobolObject.__TrackInstanceFile, b.Load(b.ThisAt(self)), UseTierEmitter.FileKey(b, f, self))));
        members.Add(b.Stamp(new ConstructorDecl([], Visibility.Public, b.Block(body.ToImmutable())) { Base = b.BaseConstructor(new CtorRef(baseType, [])) }));   // the base class's parameterless constructor runs first
        return members.ToImmutable();
    }

    /// <summary>Emit a PARAMETERIZED definition's skeleton (ISO §2023:9.3.12, §2023:9.3.13; DESIGN-external-repository §7.2): a
    /// <c>public static class</c> that carries the definition's <c>[CobolUnit]</c> and, with <c>--repository-update on</c>
    /// (<paramref name="publishesSignatures"/>, <see cref="BoundCompilation.PublishesSignatures"/>), its <c>[CobolSkeleton]</c> and its <c>[CobolDefinition]</c>.
    /// The definition itself emits nothing else — its expansions are the classes. A declaration of the module, as nodes (kb/Work PB6980): a type with no member,
    /// its records the repository attributes <see cref="RepositoryAttributeNodes"/> lowers.</summary>
    public static TypeDecl EmitSkeletonUnit(PublishedSkeleton skeleton, bool publishesSignatures)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var attributes = ImmutableArray.CreateBuilder<AttributeUse>();
        attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.SkeletonUnitAttribute(skeleton, publishesSignatures)));
        if (publishesSignatures)
        {
            attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.SkeletonAttribute(skeleton.Skeleton)));
            attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.DefinitionAttribute(skeleton.Skeleton.Definition)));
        }
        return b.Stamp(new TypeDecl(skeleton.ClrName, TypeDeclKind.StaticClass, Visibility.Public, [], [], attributes.ToImmutable()));
    }
}
