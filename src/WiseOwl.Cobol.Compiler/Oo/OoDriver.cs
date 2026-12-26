// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Oo;

using Core = CobolParserCore;

/// <summary>
/// The OO bind driver (P9 R1 — the OO orchestration is a real BINDER collaborator, owned and sequenced by
/// <c>CompilationGroupBinder.Bind</c>; the former emitter-hosted <c>IOoBindHost</c> seam is DELETED): binds each
/// INTERFACE's prototype formals, each class's OBJECT + FACTORY data halves and method signatures (pass-1
/// discipline — every signature before any body, deep-dive D1), and each class's method bodies into the
/// class's one pc-dispatch space. Consumes ONLY binder state (<see cref="BindSession"/> + the binder types);
/// it emits nothing — emission renders the bound facts from <c>BoundCompilation</c>.
/// </summary>
internal sealed class OoDriver(BindSession session)
{
    /// <summary>Bind one INTERFACE's prototype formals (§2023:10.6.2 SR4 — LINKAGE-only data divisions; the
    /// prototypes reuse the whole OoDataBinder.BindMethodData machinery with no bodies).</summary>
    public void BindInterfaceData(OoInterfaceSymbol iface) => session.Binders.AddInterface(iface, BindInterface(iface));

    /// <summary>⛔ A PARAMETERIZED definition binds AS ITSELF, for its own rules, and nothing emits the result
    /// (OO deep-dive D12). §2023:9.3.12 makes it a skeleton whose expansions are the classes, but it
    /// is a class definition all the same: every syntax rule of its data, environment and method headers — a BASED
    /// entry's level (§2023:13.16.3 SR16), a data-division section's placement (§2023:13.7.3 SR1), a duplicate METHOD-ID, a USAGE
    /// the targeted edition does not have — governs its text whether or not anything expands it, and without this bind
    /// those rules would be asked of an expansion only, so an unexpanded definition would compile whatever its body held. Its
    /// parameter-names resolve through the one funnel as formals (<c>OoNameResult.IsFormal</c>), and a
    /// reference typed by a formal takes the alternative its REPOSITORY specifier declares, marked
    /// <see cref="ObjectRefDescriptor.Formal"/>: what the formal names is known only in an expansion, where §2023:9.3.8.2.4
    /// asks every question that turns on it "as if the actual parameter classes or interfaces were substituted". The
    /// uid band it draws is its own and comes after every emitted class's, so emission is unchanged. The bound forests
    /// are KEPT (<see cref="SkeletonClasses"/>, <see cref="SkeletonInterfaceData"/>); no pass that produces code sees
    /// them. Its method BODIES bind through <see cref="BindClassBody"/> too, after every emitted class's
    /// (<c>CompilationGroupBinder.Bind</c>): a statement that selects a method through a formal is each expansion's
    /// (<c>BoundDeferredToExpansion</c>), every other statement rule is asked here, and the edition pass walks the
    /// result (D12 determination 6).</summary>
    public void BindParameterized(OoClassSymbol skeleton)
    {
        var unit = new OoClassUnit { Symbol = skeleton };
        BindClassData(unit);
        _skeletonClasses.Add(unit);
    }

    /// <summary>The interface twin of <see cref="BindParameterized(OoClassSymbol)"/>: the prototypes' formals bind and
    /// the forest is kept for the data gates (nothing renders an interface skeleton).</summary>
    public void BindParameterized(OoInterfaceSymbol skeleton) => _skeletonInterfaceData[skeleton] = BindInterface(skeleton);

    /// <summary>The unexpanded parameterized CLASS definitions, their data and method headers bound as themselves
    /// (<see cref="BindParameterized(OoClassSymbol)"/>), and their method bodies (<see cref="BindClassBody"/>, which
    /// <c>CompilationGroupBinder.Bind</c> runs over them after every emitted class).</summary>
    public IReadOnlyList<OoClassUnit> SkeletonClasses => _skeletonClasses;
    private readonly List<OoClassUnit> _skeletonClasses = [];

    /// <summary>The unexpanded parameterized INTERFACE definitions' prototype forests
    /// (<see cref="BindParameterized(OoInterfaceSymbol)"/>).</summary>
    public IReadOnlyDictionary<OoInterfaceSymbol, DataBinder> SkeletonInterfaceData => _skeletonInterfaceData;
    private readonly Dictionary<OoInterfaceSymbol, DataBinder> _skeletonInterfaceData = [];

    private DataBinder BindInterface(OoInterfaceSymbol iface)
    {
        var definition = session.Sources.Of(iface);
        var data = ElementBinder(definition, definition, ownerClass: null, session.Sources.ExpansionOf(iface));
        data.CallSeedUids(session.TakeUidBand());
        // §2023:10.6.1 / §2023:11.9.4 GR1: the INTERFACE skeleton carries its own OPTIONS paragraph, which BindDeclarations binds
        // — unbound, its clauses would have no effect on the prototypes AND, because OptionsBinder is where the
        // processor-dependence screens live, an interface could select a declined arithmetic mode in silence
        // (every optionsParagraph-bearing production is bound this way,
        // not only the METHOD one).
        ConfigurationStep.Produce(new ConfigurationSource.Own(definition.optionsParagraph()), data, session.DebuggingMode.IsOn(definition));
        OoEnvironmentRules.Screen(OoDefinition.Interface, $"interface '{iface.DisplayName}'",
            definition.environmentDivision(), session.Edition);
        var synthetic = OoReparent(definition.environmentDivision(), dataDivision: null);
        data.BindDeclarations(synthetic);
        using (session.Edition.At(definition)) data.Words.DeclareUserWord(iface.Name, UserWordKind.InterfaceName);
        foreach (var proto in iface.Prototypes)
            data.Oo.BindMethodData(proto, session.Sources.Of(proto));
        data.BindResolve(synthetic);
        return data;
    }

    /// <summary>Phase A of class binding — the DATA + SIGNATURES: the OBJECT paragraph's data division binds
    /// through the STANDARD DataBinder over a synthetic program-unit context (the <c>CallReparent</c>
    /// discipline — direct-children accessors see exactly the class's own divisions) producing INSTANCE
    /// fields; each METHOD's LINKAGE/LOCAL-STORAGE/WS sections and PD USING/RETURNING formals bind between
    /// the declaration and resolve halves (slice 2 — <c>OoDataBinder.BindMethodData</c>). Runs for EVERY class
    /// before ANY body binds, so a method of class A INVOKEing class B sees B's full signature regardless of
    /// source order (the pass-1 discipline, deep-dive D1).</summary>
    public void BindClassData(OoClassUnit cls)
    {
        var edition = session.Edition;
        // The environment-division placement of each definition of the class, judged once.
        var classCtx = session.Sources.Of(cls.Symbol);
        OoEnvironmentRules.Screen(OoDefinition.Class, $"class '{cls.Symbol.DisplayName}'", classCtx.environmentDivision(), edition);
        OoEnvironmentRules.Screen(OoDefinition.Factory, $"class '{cls.Symbol.DisplayName}' FACTORY paragraph",
            classCtx.factoryParagraph()?.environmentDivision(), edition);
        OoEnvironmentRules.Screen(OoDefinition.Instance, $"class '{cls.Symbol.DisplayName}' OBJECT paragraph",
            classCtx.objectParagraph()?.environmentDivision(), edition);
        // The DATA-division twin: a factory or instance definition carries no LINKAGE or LOCAL-STORAGE SECTION
        // (§2023:13.7.3 SR1, §2023:13.6.3 SR1) and no GLOBAL clause in any entry (§2023:13.18.27.3 SR4).
        // Its methods' own data divisions are asked in OoDataBinder.BindMethodData.
        OoDefinitionRules.Screen(OoDefinition.Factory, $"class '{cls.Symbol.DisplayName}' FACTORY paragraph",
            classCtx.factoryParagraph()?.dataDivision(), edition);
        OoDefinitionRules.Screen(OoDefinition.Instance, $"class '{cls.Symbol.DisplayName}' OBJECT paragraph",
            classCtx.objectParagraph()?.dataDivision(), edition);
        // ⛔ THE CLASS DEFINITION IS A SOURCE ELEMENT OF ITS OWN. §2023:10.5: "A source element is a source
        // unit excluding any contained source units", and the factory and instance definitions are source units the
        // class definition contains (§2023:3.165). So the words of the class definition's environment division (its
        // REPOSITORY specifiers, its SPECIAL-NAMES names) and its CLASS-ID are declared ONCE, here, in the class's
        // §2023:8.3.2.2 census, and the factory and instance binders INHERIT the configuration they establish (§2023:12.3.4
        // GR1; ConfigurationStep.Produce, the contained-program model) without declaring a word
        // of it: §2023:8.4.6.1 lets a contained source element "use identical user-defined words to name items independent
        // of the use of these user-defined words by other source elements". A half that bound the class's
        // environment division as its own would refuse a factory or object data item spelled like a class the REPOSITORY
        // names, an alphabet SPECIAL-NAMES declares or the CLASS-ID itself (COBOL2692) on legal source.
        // Nothing here draws a uid (the division declares names, never data items), so it takes no uid band.
        var expansion = session.Sources.ExpansionOf(cls.Symbol);
        var classData = ElementBinder(classCtx, classCtx, cls.Symbol, expansion);
        // §2023:10.6.1 / §2023:11.9.4 GR1: the class skeleton's OPTIONS paragraph is the contained
        // definitions' baseline (ConfigurationStep carries the class OPTIONS model to them); the OBJECT and FACTORY
        // paragraphs' own override it clause by clause. Each binds in its binder's BindDeclarations, after the
        // definition's constant entries are declared.
        ConfigurationStep.Produce(new ConfigurationSource.Own(classCtx.optionsParagraph()), classData, session.DebuggingMode.IsOn(classCtx));
        var classSynthetic = OoReparent(classCtx.environmentDivision(), dataDivision: null);
        classData.BindDeclarations(classSynthetic);
        // §2023:12.3.7.3 SR1: the outer level of a class definition specifies neither CURSOR nor CRT STATUS (OoEnvironmentRules
        // refuses each), so the class names no item for them and its halves share none.
        ScreenSpecialNameClauses.Discard(classData);
        using (edition.At(classCtx)) classData.Words.DeclareUserWord(cls.Name, UserWordKind.ObjectClassName);
        classData.BindResolve(classSynthetic);
        var classConfiguration = ConfigurationStep.ForClass(classData);   // what both halves inherit

        // The INSTANCE half: the OBJECT paragraph's own source element.
        var obj = classCtx.objectParagraph();
        var data = ElementBinder(obj, classCtx, cls.Symbol, expansion);
        data.CallSeedUids(session.TakeUidBand());
        // The class's configuration and OPTIONS model (the §2023:11.9.4 GR1 baseline), then the half's own OPTIONS paragraph.
        ConfigurationStep.Produce(new ConfigurationSource.ClassHalf(classConfiguration, obj?.optionsParagraph()), data, session.DebuggingMode.IsOn(classCtx));
        var synthetic = OoReparent(obj?.environmentDivision(), obj?.dataDivision());
        data.Oo.ReserveClassMemberNames(cls.Symbol.ClrName.Name, cls.Symbol.Methods);   // one C# class holds the object data AND the methods
        data.BindDeclarations(synthetic);
        foreach (var m in cls.Symbol.Methods.ToList())   // snapshot — property synthesis appends accessors
            data.Oo.BindMethodData(m, session.Sources.Of(m));
        data.BindResolve(synthetic);
        data.Oo.BindPropertyClauses(cls.Symbol, factory: false);   // over the composed data: a TYPE or SAME AS clause brings PROPERTY clauses in
        // The class's symbolic-characters an OBJECT data-name of the spelling hides (§2023:8.4.6.1).
        InheritStep.DropShadowed(data);
        session.Binders.AddObject(cls, data);

        // The FACTORY half (§2023:11.4; brief D11/D13): its OWN forest + uid band — factory data names are
        // invisible to instance methods and vice versa (separate source elements, §2023:10.6), realized exactly
        // like method scoping: a second binder, never a merged namespace. SR 10 (INVOKE-argument ban on
        // factory WS) works free: the factory binder's WS roots are not method-scoped → OoDataBinder.IsObjectData.
        var fac = classCtx.factoryParagraph();
        var fdata = ElementBinder(fac, classCtx, cls.Symbol, expansion);
        fdata.CallSeedUids(session.TakeUidBand());
        ConfigurationStep.Produce(new ConfigurationSource.ClassHalf(classConfiguration, fac?.optionsParagraph()), fdata, session.DebuggingMode.IsOn(classCtx));   // §2023:11.9.4 GR1
        var fsynthetic = OoReparent(fac?.environmentDivision(), fac?.dataDivision());
        fdata.Oo.ReserveClassMemberNames(cls.Symbol.FactoryClrName.Name, cls.Symbol.FactoryMethods);   // the factory class holds both, likewise
        fdata.BindDeclarations(fsynthetic);
        foreach (var m in cls.Symbol.FactoryMethods.ToList())
            fdata.Oo.BindMethodData(m, session.Sources.Of(m));
        fdata.BindResolve(fsynthetic);
        fdata.Oo.BindPropertyClauses(cls.Symbol, factory: true);
        InheritStep.DropShadowed(fdata);   // …and a FACTORY data-name, likewise
        session.Binders.AddFactory(cls, fdata);
    }

    /// <summary>Phase B — the method BODIES bind into the class's one pc space (per-method paragraph AND data
    /// scopes — §2023:11.7; <c>ProcedureDivisionBinder.BindMethodRoster</c>). Runs after every program unit's DATA division and
    /// the group's REPOSITORY tables (<see cref="BindSession.Repository"/>): the class definition's REPOSITORY
    /// paragraph applies to its factory, its object and every method (ISO §2023:12.3.4 GR1: "The entries explicitly or
    /// implicitly specified in the configuration section of a source unit that contains other source units apply to
    /// each directly or indirectly contained source unit"), so a method's function-identifier and CALL
    /// program-prototype-name resolve through the SAME two lookups a program's do.</summary>
    public void BindClassBody(OoClassUnit cls, IReadOnlyList<BoundUnit> group)
    {
        var repository = session.Repository;
        // §2023:12.3.8.4 GR10a / GR11 a): "specified PREVIOUSLY" is relative to the class definition whose REPOSITORY
        // paragraph holds the specifier — an expansion's text starts where its skeleton does.
        int position = session.Sources.Of(cls.Symbol).Start.StartIndex;
        var data = session.Binders.ObjectOf(cls).Data;
        RepositoryPrototypeBinder.ResolveFunctions(data, unit: null, repository, position, session.Binders);
        // A method contains no program and is contained in none: a CALL or CANCEL literal of its body reaches an outermost program of
        // the compilation group (§2023:8.4.6.3 SR3), the scope both rosters' binders carry.
        Func<ExternalizedProgramName, BoundUnit?> programReached = name => ProgramNameVisibility.ReachedFrom(caller: null, name, group);
        var binder = new StatementBindContext(data)
        {
            OoClasses = session.OoClasses,
            OoCurrentClass = cls.Symbol,   // the SELF/SUPER resolution root (§2023:8.4.3.8; slice 3b)
            ProgramReached = programReached,
        };
        RepositoryPrototypeBinder.ResolvePrograms(data, unit: null, repository, position, session.Binders);
        binder.Ec.ConfigureEc(session.Checking, session.DirectiveSites, cls.Name);   // methods fold the same source-ordered >>TURN state (§2023:7.3.25.4 GR6)
        // The method formals' EC-OO-ARG-OMITTED guards (§2023:14.9.23.4 GR10), before any body binds.
        Binding.Procedure.Verbs.OmittedArgumentBinder.MarkFormals(cls.Symbol.Methods, session.Checking, session.Edition.DialectLevel);
        Binding.Procedure.Verbs.OmittedArgumentBinder.MarkFormals(cls.Symbol.FactoryMethods, session.Checking, session.Edition.DialectLevel);
        cls.Bound = binder.ProcedureDivision.BindMethodRoster(cls.Symbol, cls.Symbol.Methods);

        // The FACTORY roster binds through a SEPARATE binder over the factory forest, with the factory
        // SELF/SUPER context (§2023:14.9.23.3 SR4f/h; §2023:16.2.1 SELF|SUPER "NEW" — OoInFactory).
        var fdata = session.Binders.FactoryOf(cls).Data;
        RepositoryPrototypeBinder.ResolveFunctions(fdata, unit: null, repository, position, session.Binders);
        var fbinder = new StatementBindContext(fdata)
        {
            OoClasses = session.OoClasses,
            OoCurrentClass = cls.Symbol,
            OoInFactory = true,
            ProgramReached = programReached,
        };
        RepositoryPrototypeBinder.ResolvePrograms(fdata, unit: null, repository, position, session.Binders);
        fbinder.Ec.ConfigureEc(session.Checking, session.DirectiveSites, cls.Name);
        cls.FactoryBound = fbinder.ProcedureDivision.BindMethodRoster(cls.Symbol, cls.Symbol.FactoryMethods);
        RecordMethodElements(data, cls.Symbol.Methods, cls.Bound);
        RecordMethodElements(fdata, cls.Symbol.FactoryMethods, cls.FactoryBound);
    }

    /// <summary>Record each source method of one class half as a source element: its statements reach the
    /// half's files and configuration, its own OPTIONS paragraph governs its body (§2023:11.9.4 GR1) and its own USE
    /// declaratives are its body's. <paramref name="bound"/>'s methods bind <paramref name="roster"/>'s in order
    /// (<see cref="ProcedureDivisionBinder.BindMethodRoster"/>).</summary>
    private void RecordMethodElements(DataBinder data, IReadOnlyList<OoMethodSymbol> roster, BoundProgram bound)
    {
        var declaratives = new Dictionary<OoMethodSymbol, IReadOnlyList<BoundDeclarative>>(ReferenceEqualityComparer.Instance);
        foreach (var (m, b) in roster.Zip(bound.Methods ?? [])) declaratives[m] = b.Declaratives;
        foreach (var m in data.Oo.BoundMethods)
            if (m.Origin is OoSymbolOrigin.Source)
                data.State.ResolvedOperands.RecordElement(session.Sources.Of(m), new ProcedureElement(data.Symbols.Files,
                    data.State.Configuration, m.MethodOptions ?? data.State.Configuration.Options, declaratives.GetValueOrDefault(m, [])));
    }

    /// <summary>Re-shape one OO source element's own divisions into a synthetic <c>programUnit</c> context for the
    /// per-element DataBinder (the CallReparent pattern — the generated accessors scan DIRECT children only, so the
    /// binder sees exactly this element's environment and data divisions): a class, factory, instance or interface
    /// definition. A containing definition's environment division is never one of them: its configuration reaches
    /// the element through <c>ConfigurationStep.Produce</c> (§2023:12.3.4 GR1).</summary>
    private static Core.ProgramUnitContext OoReparent(Core.EnvironmentDivisionContext? environmentDivision,
        Core.DataDivisionContext? dataDivision)
    {
        var unit = new Core.ProgramUnitContext(null!, -1);
        if (environmentDivision is not null) unit.AddChild(environmentDivision);
        if (dataDivision is not null) unit.AddChild(dataDivision);
        return unit;
    }

    /// <summary>A DataBinder for one OO source element (§2023:10.5): <paramref name="element"/> is the parse node whose
    /// §2023:8.3.2.2 census the binder declares into (<see cref="Binding.SourceElementScopes.CensusOf"/>, the census the element's
    /// class-name references record into too; a null node, an absent FACTORY or OBJECT paragraph, gets a census of
    /// its own), <paramref name="definition"/> the class or interface definition whose first line decides the
    /// >>LEAP-SECOND state, and <paramref name="ownerClass"/> what USAGE OBJECT REFERENCE [FACTORY OF]
    /// ACTIVE-CLASS binds to — §2023:13.18.60.4 GR22e, the class of the object that invoked the containing method;
    /// null for an interface; <paramref name="expansion"/> what made the definition an expansion, if it is one.</summary>
    private DataBinder ElementBinder(Antlr4.Runtime.RuleContext? element, Antlr4.Runtime.ParserRuleContext definition,
        OoClassSymbol? ownerClass, ExpansionOrigin? expansion) =>
        session.NewDataBinder(element, definition.Start.Line, new SourceElementFacts(OoRole: new OoUnitRole(ownerClass), Expansion: expansion));
}
