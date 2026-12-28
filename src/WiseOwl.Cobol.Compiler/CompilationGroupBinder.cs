// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using CompilePhase = WiseOwl.Cobol.Frontend.Diagnostics.CompilePhase;
using PhaseTimings = WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Compiler.Validation;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler;

/// <summary>
/// The bind phase: binds a whole compilation group to an immutable <see cref="BoundCompilation"/>, which a back end consumes. It is the
/// composition root of the bind and holds the order of its phases; each phase's work and rules are the types it calls:
/// <list type="number">
/// <item>the pre-bind syntax screens (<see cref="ValidationSchedule.Screen"/>);</item>
/// <item>the source units and the class table (<see cref="SourceUnitForest"/>), and the session every binder is seeded from;</item>
/// <item>the class and interface data, then every unit's data (<see cref="UnitDataBinder"/>): all data before any procedure, so a reference
/// resolves a callee wherever in the group it stands;</item>
/// <item>the REPOSITORY tables, the pointer restrictions and the class signature rules;</item>
/// <item>the method bodies, then the group tail (<see cref="GroupTail"/>), whose last pass is the edition gate;</item>
/// <item>the post-bind passes (<see cref="ValidationSchedule.Run"/>) and the run unit's rules;</item>
/// <item>what the group publishes and what a back end is told.</item>
/// </list>
/// <para>The OO bind bodies live on <see cref="OoDriver"/>. They mutate binder state only and never emit.</para>
/// </summary>
internal sealed class CompilationGroupBinder
{
    /// <summary>The whole-group passes in their order: the bind pipeline's own (<see cref="BindPipeline.GroupTail"/>), then the edition gate
    /// (<see cref="ValidationSchedule.EditionGate"/>), the only edition-gate pass. The chain, with the per-unit prefix before it, is checked when
    /// the type is first used.</summary>
    internal static IReadOnlyList<GroupBindPass> GroupTail { get; } = CheckedGroupTail();

    private static IReadOnlyList<GroupBindPass> CheckedGroupTail()
    {
        GroupBindPass[] tail = [.. BindPipeline.GroupTail(), ValidationSchedule.EditionGate];
        BindPipeline.ValidateFullChainOnce();
        BindPipeline.ValidateDag([.. BindPipeline.Build(program: null!), .. tail]);
        return tail;
    }

    /// <summary>The binder-side half of this driver's bind: each source element's data binder and reference
    /// resolver (<see cref="BindSession.Binders"/>) and the group's class table, which the bound model handed to a backend does
    /// not carry. A binder-side reader after the bind (a test of a binder rule) asks it here; read before <see cref="Bind"/>
    /// started, it is an internal error.</summary>
    internal BindSession Session => _session
        ?? throw new InvalidOperationException("CompilationGroupBinder.Session was read before Bind made it");
    private BindSession? _session;

    /// <summary>The finished symbol table of the bind, made once the data
    /// binding is frozen when <see cref="EditionContext.RecordsSymbols"/> asks for it; null otherwise. The listing's collector
    /// takes it; nothing else reads it.</summary>
    internal global::WiseOwl.Cobol.Compiler.Symbols.SymbolTableSnapshot? Symbols { get; private set; }

    /// <summary>The assemblies of the external repository whose units answered a name of the last bound group, a program and a function as well as a
    /// class: files the compilation read, which its output must not replace.</summary>
    internal IReadOnlyList<string> RepositoryFilesUsed { get; private set; } = [];

    /// <summary>Bind the whole compilation group in <paramref name="tree"/> under the targeted edition
    /// (<paramref name="edition"/>, bind-time rejection diagnostics accumulate there; the driver fails the
    /// compile when any exist, before emit). <paramref name="directives"/> holds the frontend's <c>&gt;&gt;TURN</c>
    /// directive events (ISO §2023:7.3.25): they build the group's compile-time TurnState;
    /// null/empty means the GR1 default, EC-ALL CHECKING OFF.</summary>
    /// <param name="tree">The parsed compilation group.</param>
    /// <param name="edition">The edition in force, and where every diagnostic of the bind goes.</param>
    /// <param name="directives">What the front end read from the compiler directives; null when the source has none.</param>
    /// <param name="repository">The external repository the group's specifiers resolve against when the group cannot
    /// answer them (ISO §2023:12.3.8.4 GR10c / GR11 c)); none when null.</param>
    /// <param name="publishAs">The identity the expansion is published under when the group is the text of one expansion,
    /// compiled to an assembly of its own; null for every other compilation.</param>
    /// <param name="main">Which program is the main one; the first of the text when null.</param>
    public BoundCompilation Bind(CobolParserCore.CompilationGroupContext tree, EditionContext edition,
        DirectiveResults? directives = null, RepositorySearchSpace? repository = null, ExpansionIdentity? publishAs = null,
        MainProgramRule? main = null)
    {
        // The frontend's directive outputs travel as one record; absent ⇒ every directive's default.
        // §2023:14.9.28.4 GR14's implicit PUSH ALL / POP ALL around every exception-checking PERFORM's handlers are
        // already replayed into every event timeline: the front end places them, because the conditional-compilation
        // driver's state needs them too (Frontend.Parse).
        directives ??= DirectiveResults.None;
        // The exception-names a WHEN phrase names, gathered by the screens' own walk of the tree (GroupChecking).
        var whenNames = new WhenPhraseNames();
        // The pre-bind syntax screens run first, over the raw tree, so no bind-time failure on a malformed structure preempts their
        // diagnostics (ValidationSchedule.Screen).
        ValidationSchedule.Screen(tree, edition, directives.DirectiveSites, whenNames);

        var (session, forest, compileInputs) = OpenSession(tree, edition, directives, whenNames, repository ?? RepositorySearchSpace.None,
            expansionAssembly: publishAs is not null);
        _session = session;
        var (units, classes, table) = (forest.Units, forest.Classes, forest.Table);

        var oo = new OoDriver(session);
        BindClassData(oo, forest, session);
        // Two-phase binding: every unit's DATA division binds before any procedure body
        // binds, a class's method bodies (below) as well as a program unit's (the ProcedureBinding group pass),
        // so a function-identifier reference resolves the callee's RETURNING / USING signatures from a unit whose
        // DATA is bound, wherever in the group that unit sits (§2023:8.4.3.2.4 GR1, the caller-side temporary takes the
        // callee's RETURNING description; typed object references in OoClassTable rely on the same forward-reference
        // ordering). Which unit a REPOSITORY entry may take its details from is §2023:12.3.8.4 GR10 / GR11's order
        // rule, not this phase's: a definition that follows the element is not "specified previously" and a
        // prototype ahead of it stands in (GroupRepositoryProvider).
        foreach (var unit in units) UnitDataBinder.Bind(unit, session);
        CompilationGroupRules.CheckPropertySpecifiers(session.RepositoryAnswers, edition);
        session.OoClasses.Names.RecordSpecifiers();   // every REPOSITORY specifier has its answer
        // The group's REPOSITORY resolution tables (§2023:12.3.8.4 GR10 / GR11), built once every DATA division is
        // bound and before the first body: a CLASS definition's REPOSITORY reaches its methods (§2023:12.3.4 GR1, "apply
        // to each directly or indirectly contained source unit"), so every user-function reference in a method finds its table.
        session.Repository = BuildRepositoryResolver(units, classes, session);
        // The unexpanded parameterized definitions' forests are resolved with the rest: their method
        // bodies bind below, and a restricted pointer in them is resolved to the prototype it names exactly as anywhere.
        PointerRestrictionResolver.Resolve(units, [.. classes, .. oo.SkeletonClasses],
            [.. session.Binders.Interfaces, .. oo.SkeletonInterfaceData], session);
        var ooAdapters = CheckClassSignatures(table, forest.Sources, edition);
        var programs = new ProgramNameVisibility(units);
        foreach (var cls in classes) oo.BindClassBody(cls, programs);
        if (table.Classes.Any()) table.ResolveSuperCalls(edition.Edition);   // every SUPER reaches its method, an unqualified one the runtime class's
        // The method bodies of a parameterized definition nothing expands bind as themselves too, after every emitted
        // class's: every rule of their text is asked, and a statement
        // that selects a method through a parameter-name is each expansion's (BoundDeferredToExpansion). Nothing emits
        // them; the edition pass walks them (VersionConformancePass.Run).
        foreach (var skeleton in oo.SkeletonClasses) oo.BindClassBody(skeleton, programs);

        // The whole-group middle-end: the declared manifest, ProcedureBinding → UsageCollectionPass → StorageFormPass →
        // PlaceTablePass, then VersionConformancePass (the named terminal pass, the sole
        // edition gate; each pass's doc lives with its body; the order lives in GroupTail,
        // DAG-validated against the resolve prefix above). Once the tail completes, the edition sink carries
        // every edition diagnostic: the driver's CheckOnly verdict needs nothing beyond this Bind.
        var ctx = new GroupBindContext(tree, forest.Texts, units, classes, session.Binders.Interfaces, oo.SkeletonClasses, oo.SkeletonInterfaceData, session);
        RunGroupTail(ctx);

        CompilationGroupRules.CheckPrototypeSignaturePairs(units, session.Sources, edition, session.Binders);   // §2023:10.6.2 SR2 / SR3

        // §2023:13.18.62.3 SR4 asks every VALIDATE statement of the group (a GLOBAL entry's VALIDATE-STATUS clause may name an item only a contained
        // program validates), so it is asked once the procedure binding of every element has run.
        ValidationClauseScreen.ScreenStatusOperands(
            [.. ctx.AllBinders().Select(b => b.State.ValidationBindings)]);

        ValidationSchedule.Run(ctx, directives.FlagEvents);

        // The data binding is done: the group tail has run, so the
        // procedure binders' two late doors (a compiler temporary's root, a function result temporary's cell) are shut and every
        // fact set is complete. Each element's DataBindResult (what a backend reads in place of the binder) is made here, once;
        // everything below reads the bound model, and the binders stay with the session.
        var interfaceData = session.Binders.Freeze(units, classes);

        bool ecActive = UsesConditions(session.Checking, units, classes);
        FileConnectorKeys.QualifyPrograms(units);
        CheckExternalItems(units, classes, session);
        edition.WithdrawReportsBehindAGate(forest.Texts);   // every report of the group is made: a gate's message stands alone
        // An OBJECT or FACTORY file connector is scoped to its class, not a program unit, so the program loop above never sees it.
        foreach (var cls in classes) FileConnectorKeys.QualifyClass(cls);
        // The finished symbol table, once every file connector has its run-unit name.
        // A copy source's text is its own module's, whose compilation reported every warning of it: the group answers for its errors only
        // (a definition that does not bind here), never again for a warning.
        foreach (var region in table.CopyRegions) edition.WithdrawWarningsOf(region);
        // The group's own classes, without the copy sources (OoClassTable.CopySources): only those are listed, placed, published and emitted as types.
        List<OoClassUnit> groupClasses = [.. classes.Where(c => c.Symbol.CopyOf is null)];
        if (edition.RecordsSymbols) Symbols = SymbolTableFinish.Of(units, groupClasses, interfaceData, session.Binders, session.Sources, session.Elements.Entries,
            edition.RecordsNames);
        CheckNoSilentRefusal(ctx, edition);

        // ISO §2023:8.13's "flag differences in prototypes and definitions in the compilation group from the information in
        // the external repository" (--repository-check, REPO-9 / REPO-12): over the finished
        // bind, which holds every fact a record states (a program's RAISING phrase is its procedure binding's).
        RepositoryCheck.Run(units, groupClasses, table, forest.Sources, session);
        // The group is bound: what it publishes for its parameterized definitions, and where each expansion lives (§2023:10.5).
        var expansions = ExpansionPlacementPass.Run(table, forest.Elements, forest.Sources, groupClasses, session.Binders, session.External, edition, compileInputs, publishAs);
        RepresentationCheck.Run(units, groupClasses, expansions, forest.Sources, session.External, edition);
        RepositoryFilesUsed = [.. session.External.Used.Select(u => u.Origin.Path).Distinct(StringComparer.Ordinal)];
        // What the module publishes (ISO §2023:8.13): the entry units always, and
        // under --repository-update on each published unit's record, encoded LAST, over the finished bound data, so the backend
        // carries a value across the seam and never runs the encoder. A group the binder refused is never emitted (the driver
        // stops at its diagnostics), so it publishes nothing and the encoder never reads a tree the binder did not accept.
        var entryUnits = RepositoryPublication.EntryUnitsOf(units);
        bool publishes = edition.RepositoryUpdate && !edition.HasErrors;
        var interfaceRecords = publishes
            ? RepositoryPublication.Publish(entryUnits, groupClasses, table, expansions, session.Binders, forest.Sources, forest.Elements, compileInputs, edition)
            : new Dictionary<OoInterfaceSymbol, RepositoryRecord>();
        // The answers the backend reads of the binder's rule families (the activation descriptions, the RAISING resolution, an
        // external file's entry identity), written over the finished bind, so no backend asks the class table.
        BackendAnswers.Write(units, classes, table, entryUnits, edition.Edition);
        return new BoundCompilation(units, groupClasses, table.Interfaces, interfaceData, ooAdapters,
            new ImportedTypes(table.ImportedClasses, table.ImportedInterfaces), ecActive,
            UsesFiles(units, classes), edition.DialectLevel, edition.SignEncoding, expansions,
            entryUnits, publishes, interfaceRecords, [.. classes.Where(c => c.Symbol.CopyOf is not null)],
            (main ?? MainProgramRule.FirstProgram).Select(units));
    }

    /// <summary>Collect the group's source units and make the session every binder of the bind is seeded from.</summary>
    private static (BindSession Session, SourceUnitForest Forest, CompileInputs Inputs) OpenSession(CobolParserCore.CompilationGroupContext tree,
        EditionContext edition, DirectiveResults directives, WhenPhraseNames whenNames, RepositorySearchSpace searchSpace, bool expansionAssembly)
    {
        // The group's compile-time TurnState (ISO §2023:7.3.25), built BEFORE binding so every unit's
        // statement binder folds the same source-ordered directive events (GR6: checking spans the compilation
        // group). Name/edition validation happens here (SR2 + the 2023-only families).
        var turn = TurnState.Build(directives.TurnEvents, edition);
        // The group's compile-time REF-MOD-ZERO-LENGTH resolution (ISO §2023:7.3.23): the per-line zero-length
        // allowance fold every ReferenceResolver queries when building a ref-mod Place (§2023:8.4.3.3.4 GR5c).
        var refModZl = OnOffDirectiveState.Build(directives.RefModZeroLengthEvents);
        // The group's compile-time >>PROPAGATE resolution (ISO §2023:7.3.21): folded once per source
        // element (program units in UnitDataBinder, methods in BindClassData).
        var propagate = OnOffDirectiveState.Build(directives.PropagateEvents);

        // The external repository's provider exists BEFORE the class table: the table asks it for a class a REPOSITORY specifier
        // names that no definition of the group claims (ISO §2023:12.3.8.3 SR6 b), while it
        // resolves INHERITS and IMPLEMENTS in pass 1. Zero cost when unused: nothing is listed or opened until a question.
        var external = new RepositoryIndexCache(searchSpace, edition);
        var words = directives.CobolWordsMap;
        var leapSecond = OnOffDirectiveState.Build(directives.LeapSecondEvents);
        // The compile-time inputs a skeleton is published under and an expansion of one is made under (CompileState).
        var compileInputs = new CompileInputs(edition, words, turn, Propagate: propagate, RefModZeroLength: refModZl,
            LeapSecond: leapSecond, Variables: directives.CompilationVariables);
        var forest = SourceUnitForest.Collect(tree, edition, compileInputs, new ImportedOoSymbols(external), expansionAssembly);
        external.UseClassTable(forest.Table);
        // The text of an expansion read from the external repository is not in the tree the screens walked.
        if (forest.Texts.Count > 1) FusedRuleWalk.Run(edition, forest.Texts.Skip(1), whenNames);
        var checking = new GroupChecking(turn, whenNames.Names, edition.DialectLevel);
        var session = new BindSession
        {
            External = external,
            Checking = checking, OoClasses = forest.Table, Elements = forest.Elements, RepositoryAnswers = new RepositorySpecifierAnswers(forest.Table, forest.Elements), Edition = edition, RefModZeroLength = refModZl, Propagate = propagate,
            DirectiveSites = directives.DirectiveSites,
            CobolWords = words,
            Retypes = tree.TokenRetypes,
            DebuggingMode = tree.DebuggingModeUnits,
            LeapSecond = leapSecond,
            CompilationVariables = directives.CompilationVariables,
            SearchSpace = searchSpace,
            Sources = forest.Sources,
            CopyNames = CopyNameCensus.Build(edition, forest.Units,
                u => (SourceUnitExtent.FirstLine(forest.Sources.Of(u)), SourceUnitExtent.LastLine(forest.Sources.Of(u)))),
        };
        return (session, forest, compileInputs);
    }

    /// <summary>Bind the data and the signatures of every class and interface of the group, resolve OVERRIDE and FINAL over the complete
    /// rosters, and fold the checking slice of every method and class half.</summary>
    private static void BindClassData(OoDriver oo, SourceUnitForest forest, BindSession session)
    {
        var (table, classes) = (forest.Table, forest.Classes);
        foreach (var iface in table.Interfaces) oo.BindInterfaceData(iface);   // prototype formals (§2023:10.6.2 SR4)
        foreach (var cls in classes) oo.BindClassData(cls);   // all signatures before any body
        // The parameterized definitions nothing expands bind as themselves, for their own rules, after every emitted
        // class (their uid bands follow) and outside every later pass that produces code: nothing emits a skeleton.
        // An expanded one is bound through its expansions only (ExpansionNames.IsExpanded).
        // They bind BEFORE the override resolution: a skeleton's PROPERTY clause accessors are a fact of its bound data, and
        // OVERRIDE / FINAL are asked of it like any class definition.
        foreach (var iface in table.ParameterizedInterfaces) oo.BindParameterized(iface);
        foreach (var cls in table.ParameterizedClasses) oo.BindParameterized(cls);
        // OVERRIDE / FINAL over complete rosters: a PROPERTY clause's accessors exist only once its class's data has
        // bound (ISO §2023:13.18.42.4 GR1/GR2), and every signature comparison below reads the marking.
        if (table.ClassDefinitions.Any()) OverrideResolver.ResolveOverrides(table, forest.Sources, session.Edition);
        // The checking slices of every class half and every method (CheckingFold), folded once every method
        // symbol exists and before any body binds: §2023:14.9.23.4 GR7c's METHOD-side half at the method's procedure
        // division header (TurnState.EnabledAtHeader), §2023:14.8.4.1's activated-method EC-EXTERNAL mask and
        // §2023:7.3.21.4's automatic propagation; and the group-level gates of a class half.
        foreach (var cls in table.Classes.Concat(table.CopySources))
            foreach (var m in cls.Methods.Concat(cls.FactoryMethods))
                m.Checking = CheckingFold.Method(session.Checking, session.Propagate, m, cls, forest.Sources);
        foreach (var cls in classes)
        {
            session.Binders.ObjectOf(cls).Data.State.UnitChecking = CheckingFold.ClassHalf(session.Checking);
            session.Binders.FactoryOf(cls).Data.State.UnitChecking = CheckingFold.ClassHalf(session.Checking);
        }
    }

    /// <summary>The rules over the signatures of the group's classes and interfaces; the answer is the covariant adapters
    /// <c>OoConformance.ValidateImplements</c> returns.</summary>
    private static IReadOnlyList<AdapterPair> CheckClassSignatures(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        // The checks over the group's class and interface definitions are entered only when it has some: each is a loop over those
        // rosters, and entering one costs the JIT of its whole body. Each step is gated on the rosters it reads:
        // ResolveOverrides marks the class rosters, and NameMethodSlots names every method slot, an interface prototype's included
        // (CS0542), so an interface-only group enters that one too.
        bool hasClassDefinitions = table.ClassDefinitions.Any();
        bool hasInterfaceDefinitions = table.InterfaceDefinitions.Any();
        // Every signature comparison runs after the pointer restrictions are resolved: a formal or
        // returning item that is a restricted program- or function-pointer is described by the externalized name of the
        // prototype its TO phrase names (ISO §2023:13.18.60.4 GR25 / GR26), which
        // PointerRestrictionResolver.Resolve has just attached. A check that runs before it reads the word as written, and refuses
        // an override, an implementation or a prototype / definition pair whose two units name one prototype by two words
        // (a REPOSITORY specifier's AS phrase, §2023:12.3.8.2). Running after the DATA phase is not enough, so
        // Bind asks these checks after that call. CheckPrototypeSignaturePairs also reads the RAISING
        // phrases, so it runs after the group tail, which binds the procedure divisions.
        // §2023:11.6.3 SR5's presented prototype is a resolution fact: the IMPLEMENTS check, the class bodies'
        // INVOKE binding and StorageFormPass below read it, so it resolves here, after the pointer types exist and before them all;
        // the validation after it only reports what it could not choose.
        if (hasClassDefinitions || hasInterfaceDefinitions) OverrideResolver.NameMethodSlots(table);   // a method's C# name states its parameters
        if (hasClassDefinitions || hasInterfaceDefinitions) OverrideResolver.DescribeSignatures(table, edition);   // §2023:9.3.5.3: what §2023:9.3.6 tells two methods of one name apart by
        table.DescribeImports(edition);   // the same two facts of an imported type, which a group with no class or interface of its own reads as well
        if (hasInterfaceDefinitions) OverrideResolver.CheckPrototypes(table, sources, edition);   // §2023:11.7.3 SR4 b), SR9: a prototype of a name its interface inherits
        if (hasInterfaceDefinitions) table.ResolveInheritedPrototypes(edition.Edition);
        if (hasInterfaceDefinitions) OoConformance.ValidateInterfaceInheritance(table, sources, edition);   // §2023:11.6.3 SR5: an inheriting interface conforms to all it inherits
        if (hasClassDefinitions) OoConformance.ValidateOverrideSignatures(table, sources, edition);   // §2023:9.3.8.2: after all formals resolve
        if (hasClassDefinitions) OverrideResolver.CheckSignatures(table, sources, edition);   // §2023:11.7.3 SR3, SR4 a): an OVERRIDE has the signature of what it overrides
        if (hasClassDefinitions) OoConformance.ValidateMultipleInheritance(table, sources, edition);   // §2023:11.3.3 SR6, §2002:11.2.2 SR7
        if (hasClassDefinitions) OoConformance.ValidatePropertyAccessorPairs(table, sources, edition);   // §2023:8.4.3.9.3 SR7: get RETURNING = set USING, over the formals just resolved
        return hasClassDefinitions ? OoConformance.ValidateImplements(table, sources, edition) : [];   // §2023:9.3.11 via §2023:9.3.8.2.3 (the binder is the authority; returns the covariant adapters)
    }

    /// <summary>Run <see cref="GroupTail"/> over the group, each pass once the phase it requires has run on every binder.</summary>
    private static void RunGroupTail(GroupBindContext ctx)
    {
        foreach (var pass in GroupTail)
        {
            RequireAll(ctx, pass);      // watermark gate: the prerequisite ran on every binder
            // The one span of a group pass; the edition gate is the Validate phase, the rest Bind.
            using (PhaseTimings.Begin(pass.Produces == PassPhase.EditionConformanceChecked ? CompilePhase.Validate : CompilePhase.Bind))
            using (PhaseTimings.BeginPass(pass.Name))
                pass.Run(ctx);
            foreach (var d in ctx.AllBinders()) d.State.MarkProduced(pass.Produces);
        }
    }

    /// <summary>Assert, in every build configuration, that <paramref name="pass"/>'s declared prerequisite phase has been
    /// produced on every binder of the group before it runs (a per-pass integer compare per binder, immaterial).</summary>
    private static void RequireAll(GroupBindContext ctx, GroupBindPass pass)
    {
        foreach (var d in ctx.AllBinders()) d.State.Require(pass.Requires, pass.Name);
    }

    /// <summary>The run unit's rules for the group's EXTERNAL files and records, over every source element that describes one.</summary>
    private static void CheckExternalItems(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, BindSession session)
    {
        var edition = session.Edition;
        // The run unit's rules for its external file connectors and external records, each asked of every source element of the group (ExternalDescribers): the
        // agreement of a connector's entries and the externality of the items their clauses name, the external half of the data-name uniqueness rule, and the
        // agreement of one external record's descriptions.
        var externalDescribers = new ExternalDescribers(units, classes, u => session.Binders.Of(u).Data.Symbols,
            (c, factory) => (factory ? session.Binders.FactoryOf(c) : session.Binders.ObjectOf(c)).Data.Symbols);
        ExternalFileConnectorRules.Check(externalDescribers, edition);
        ExternalFileConnectorRules.ShareAdvancing(externalDescribers);   // the connector's print-file fact is the group's, not each describer's
        ExternalRecordNameRules.Check(externalDescribers, edition);
        ExternalRecordDescriptionRules.Check(externalDescribers, edition);
    }

    /// <summary>Whether the generated module carries the EC machinery.</summary>
    private static bool UsesConditions(GroupChecking checking, IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes)
    {
        // The group EC gate: any use of the EC model (an enabling TURN, a RAISE/RESUME/F3/RAISING, an
        // EXCEPTION-* function, automatic propagation) turns the machinery on; otherwise the generated source carries no
        // EC scaffolding. Each term is something an element of the group does with a condition,
        // never whether one can reach it: the element an activation returns from can be another compilation group's, and an exception object
        // it propagates needs no TURN here. An element under >>PROPAGATE ON passes that object on (§2014:14.6.12.1.4) in a group that raises nothing itself.
        return checking.CanEnableAny || units.Any(u => u.Bound.Ec is { Any: true } || u.Data.UnitChecking.AutomaticPropagation)
            || classes.Any(c => c.Bound.Ec is { Any: true } || c.FactoryBound.Ec is { Any: true }
                || c.Symbol.Methods.Concat(c.Symbol.FactoryMethods).Any(static m => m.Checking.AutomaticPropagation));
    }

    /// <summary>Whether the generated module reads the file runtime.</summary>
    private static bool UsesFiles(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes)
    {
        // Declaratives emit the __IoCheck/__RunUse machinery, which reads CobolFile even when the unit declares
        // no files (IC401M: mode-scoped USE procedures in a file-less flagging program), the IO using must
        // cover both. A class-only file program (an OBJECT/FACTORY file with no program-unit file)
        // needs it too, or the generated <c>CobolFile.Register</c>/OPEN in the class body has no WiseOwl.Cobol.Runtime.IO
        // import (CS0103). So does a file-less unit whose statements carry EC-I-O checking: its __IoCheckEc reads
        // CobolFile too, and a COMMIT or ROLLBACK raises EC-I-O-PERMANENT-ERROR for a refused file of another element's
        // APPLY COMMIT clause in an element that describes no file.
        return units.Any(u => u.Data.Files.Declared.Count > 0)
            || units.Any(u => u.Bound.Declaratives is { Count: > 0 })
            || units.Any(u => u.Bound.Ec is { HasIoChecked: true })
            || classes.Any(c => c.Data.Files.Declared.Count > 0 || c.FactoryData.Files.Declared.Count > 0)
            // a METHOD's own declaratives emit the same __IoCheck
            || classes.Any(c => (c.Bound.Methods ?? []).Concat(c.FactoryBound.Methods ?? []).Any(m => m.Declaratives.Count > 0));
    }

    /// <summary>The internal-error net over refusals: an accepted group holds no node a refusal left behind unreported.</summary>
    private static void CheckNoSilentRefusal(GroupBindContext ctx, EditionContext edition)
    {
        // The description face's net: a refused description (PicInfo.IsRecovery) makes every rule that
        // would judge it stand down, which is sound only because its refusal was reported where it is written. A group that recorded
        // no error and still holds one would compile a placeholder as if the program had declared it, so the compile fails under the
        // internal-error net COBOL2362 instead, as a refusal node bound with no report does (EditionContext.NoteRefusal).
        if (!edition.HasErrors
            && ctx.AllBinders().SelectMany(static d => d.Forests.ClauseResolutionForest()).FirstOrDefault(static i => i.Pic is { IsRecovery: true }) is { } unreported)
            edition.Error(DiagnosticArms.UnreportedRefusal.DataDescriptionRefusedWithoutDiagnosticNaming, unreported.DisplayName);
        if (!edition.HasErrors && edition.RestsOnRefusedClause)
            edition.Error(DiagnosticArms.UnreportedRefusal.StatementOverRefusedClauseRefusedWithout);
    }

    /// <summary>Build the group's REPOSITORY specifier resolver (§2023:12.3.8.4 GR10 / GR11, <see cref="RepositoryResolver"/>
    /// over <see cref="GroupRepositoryProvider"/> and <see cref="RepositoryIndexCache"/>, in that search order),
    /// once, between the DATA phase and the first procedure body.</summary>
    private static RepositoryResolver BuildRepositoryResolver(IReadOnlyList<BoundUnit> units,
                                                              IReadOnlyList<OoClassUnit> classes, BindSession session)
    {
        // Before the repository is read: a compilation group that defines one name twice
        // is nonconforming source, and the search silently keeps the first definition and drops the
        // second, the shape §2023:8.3.2.2 exists to forbid.
        CompilationGroupRules.CheckDefinitionNameUniqueness(units, classes, session);
        // The group tier's program and function units by word (§2023:12.3.8.3 SR10, SR14), the symbol table's:
        // the same-word screen and the repository's word search both ask it.
        var unitNames = new ProcedureUnitNames(units);
        CompilationGroupRules.CheckFunctionUnits(units, session.Sources, session.Edition, session.Binders);
        // The compilation group's program and function units, the search space
        // §2023:12.3.8.4 GR10 / GR11 a) and b) name. Built once; each source element searches it as of its own position.
        // c) is the external repository's: it reads nothing until a specifier the group cannot answer.
        return new RepositoryResolver(new GroupRepositoryProvider(units, unitNames, session.Binders,
            session.Edition.LaterSourcesAnswer ? session.Edition.Sources : []), session.External);
    }}
