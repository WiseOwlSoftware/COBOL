// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using CompilePhase = WiseOwl.Cobol.Frontend.Diagnostics.CompilePhase;
using PhaseTimings = WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

using WiseOwl.Cobol.Compiler.Oo;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>
/// THE Binder phase (rearch PHASE-06 Step 2): binds a whole compilation group to an immutable
/// <see cref="BoundCompilation"/>, so the driver's Phase 2 is literally <c>Bind → VersionConformancePass → Emit</c>
/// and the emitter consumes the bound result instead of orchestrating binding. This class owns the formerly-hidden
/// second pass pipeline (the binder half of the once-fused bind+emit run-unit entry; the emit half is
/// <c>ProgramEmitter.Emit</c> since P7 Step 9n): TurnState → unit/class collection →
/// OO data/body binding → two-phase per-unit binding (ALL data before ANY procedure — the M2-UDF-1
/// forward-reference enabler) → the middle-end data-model passes (compiler-temp re-sync → UsageCollection →
/// image marking → OO harmonize → StorageForm) → the EC gate → file-connector registry-key qualification.
/// <para>The OO bind bodies live on <see cref="Compiler.Oo.OoDriver"/> (P9 R1 — a real binder collaborator;
/// the former emitter-hosted <c>IOoBindHost</c> seam is deleted). They only mutate binder state, never emit.</para>
/// </summary>
internal sealed class BinderDriver
{
    /// <summary>The binder-side half of this driver's bind (kb/Work PB2361): each source element's data binder and reference
    /// resolver (<see cref="BindSession.Binders"/>) and the group's class table, which the bound model handed to a backend does
    /// not carry. A binder-side reader after the bind (a test of a binder rule) asks it here; read before <see cref="Bind"/>
    /// started, it is an internal error.</summary>
    internal BindSession Session => _session
        ?? throw new InvalidOperationException("BinderDriver.Session was read before Bind made it");
    private BindSession? _session;

    /// <summary>The finished symbol table of the bind (docs/rearchitecture/DESIGN-listing.md section 6.7.1), made once the data
    /// binding is frozen when <see cref="EditionContext.RecordsSymbols"/> asks for it; null otherwise. The listing's collector
    /// takes it; nothing else reads it.</summary>
    internal global::WiseOwl.Cobol.Compiler.Symbols.SymbolTableSnapshot? Symbols { get; private set; }

    /// <summary>Bind the WHOLE compilation group in <paramref name="tree"/> under the targeted EDITION
    /// (<paramref name="edition"/> — bind-time rejection diagnostics accumulate there; the driver fails the
    /// compile when any exist, BEFORE emit). <paramref name="turnEvents"/> are the frontend's <c>&gt;&gt;TURN</c>
    /// directive events (ISO §2023:7.3.25) — they build the group's compile-time TurnState (EC deep-dive D10);
    /// null/empty means the GR1 default, EC-ALL CHECKING OFF.</summary>
    /// <param name="repository">The external repository the group's specifiers resolve against when the group cannot
    /// answer them (ISO §2023:12.3.8.4 GR10c / GR11 c); DESIGN-external-repository §8.6, §9.3); none when null.</param>
    public BoundCompilation Bind(Core.CompilationUnitContext tree, EditionContext edition,
        Frontend.Preprocessor.DirectiveResults? directives = null, RepositorySearchSpace? repository = null,
        ExpansionIdentity? publishAs = null)
    {
        BindPipeline.ValidateFullChainOnce();   // the startup DAG assert over resolve prefix + group tail
        // The frontend's directive outputs travel as ONE record (kb/Work PB65); absent ⇒ every directive's default.
        // §2023:14.9.28.4 GR14's implicit PUSH ALL / POP ALL around every exception-checking PERFORM's handlers are
        // already replayed into every event timeline: the front end places them, because the conditional-compilation
        // driver's state needs them too (kb/Work PB1004, PB1066 — Frontend.Parse).
        directives ??= Frontend.Preprocessor.DirectiveResults.None;
        var turnEvents = directives.TurnEvents;
        var refModZlEvents = directives.RefModZeroLengthEvents;
        var flagEvents = directives.FlagEvents;
        var cobolWordsMap = directives.CobolWordsMap;

        // The LEVEL-NUMBER screen (ISO §2023:13.18.33.3) — run FIRST, before any binding. It is a pure SYNTAX rule
        // (a token plus the entry's section ancestry) and needs nothing the binder produces, while a level-number
        // outside its section's permitted set makes the storage tree it heads meaningless: `78 K VALUE 5.` used to
        // bind as a memberless group nested under the preceding entry and survive to a RUN-time abort. Screening
        // first means the user sees the level-number error instead of that cascade, and no bind-time failure on the
        // malformed structure can preempt it. The three sibling passes further down run POST-bind only because they
        // consume the bound model; this one has no such reason to wait. kb/Work PB485.
        // ⛔ ONE FUSED WALK for the four raw-tree screens (LevelNumberPass, AreaPlacementPass, IntegerOperandPass, ProcedureFormatPass;
        // kb/Work PB6816): they are independent of one another and of the binder, so the tree is walked once, each screen reporting into a
        // lane of its own, and the lanes are replayed below in the order the four separate walks reported in (FusedRuleWalk).
        var level = global::WiseOwl.Cobol.Compiler.Validation.LevelNumberPass.For(edition);
        var area = global::WiseOwl.Cobol.Compiler.Validation.AreaPlacementPass.For(edition);
        var integer = global::WiseOwl.Cobol.Compiler.Validation.IntegerOperandPass.For(edition);
        var procedureFormat = global::WiseOwl.Cobol.Compiler.Validation.ProcedureFormatPass.For(edition);
        var preBind = FusedRuleWalk.Run(edition, [tree],
            area is null ? [level, integer, procedureFormat] : [level, area, integer, procedureFormat]);
        int lane = 0;
        edition.Replay(preBind[lane++]);   // LevelNumberPass
        // COBOL-85's areas A and B (kb/Work PB3147): where each token begins its fixed-form line, against the item it
        // heads. Pre-bind for the level-number screen's reason — a pure syntax rule over the raw tree — and silent from
        // COBOL-2002 on, which has no areas (ISO §2023:6.3.1).
        if (area is not null) edition.Replay(preBind[lane++]);   // AreaPlacementPass
        // ISO §2023:5.5 SR1 — every integer-n is NONZERO unless an associated rule says otherwise (kb/Work PB859). Pre-bind
        // for the level-number screen's reason: a pure syntax rule over the raw tree, and a zero OCCURS bound left to
        // the binder used to reach Roslyn as CS0029 in generated C#.
        edition.Replay(preBind[lane++]);   // IntegerOperandPass
        // The procedure division's general-format screens the superset grammar leaves to a named refusal (kb/Work
        // PB351, PB1146): a conditional statement as an imperative-statement operand (§2023:14.5.1) and a body mixing
        // §2023:14.2.1 Format 1 and Format 2 (§2023:14.4.1). Pre-bind for the same reason: pure syntax over the raw tree.
        edition.Replay(preBind[lane++]);   // ProcedureFormatPass
        // ISO §2023:10.7.3 — every end marker against the definition it ends, and SR1's presence rule (kb/Work PB988).
        // Pre-bind for the same reason: a pure syntax rule over the raw tree, asked once of EVERY definition the
        // source states (parameterized skeletons included) before the OO table renames anything.
        global::WiseOwl.Cobol.Compiler.Validation.EndMarkerPass.Run(tree, edition);
        // WHERE a directive may be written, for the placement rules that need the parse tree (kb/Work PB1005, PB1065,
        // PB1377, PB1378): PUSH ALL / POP ALL (§2023:7.3.22.3 SR3, §2023:7.3.20.3 SR3), FLAG-02 / FLAG-14 (§2023:7.3.14.3 SR1,
        // §2023:7.3.15.3 SR1) between clauses and statements; LEAP-SECOND / PROPAGATE outside every compilation unit
        // (§2023:7.3.17.3 SR1, §2023:7.3.21.3 SR1); a PUSH/POP naming one inherits its rule (§2023:7.3.20.3 SR2, §2023:7.3.22.3 SR2). Each
        // rule is data on the directive's the construct catalogue row; a pure position rule over the tree and the directive
        // sites, with no tree walk unless the source has a site the pass judges.
        global::WiseOwl.Cobol.Compiler.Validation.DirectivePlacementPass.Run(tree, directives.DirectiveSites, edition);

        // The group's compile-time TurnState (ISO §2023:7.3.25; deep-dive D10) — built BEFORE binding so every unit's
        // statement binder folds the same source-ordered directive events (GR6: checking spans the compilation
        // group). Name/edition validation happens here (SR2 + the 2023-only families).
        var turn = TurnState.Build(turnEvents, edition);
        // The group's compile-time REF-MOD-ZERO-LENGTH resolution (ISO §2023:7.3.23) — the per-line zero-length
        // allowance fold every ReferenceResolver queries when building a ref-mod Place (§2023:8.4.3.3.4 GR5c).
        var refModZl = OnOffDirectiveState.Build(refModZlEvents);
        // The group's compile-time >>PROPAGATE resolution (ISO §2023:7.3.21; kb/Work PB1119) — folded once per source
        // element below (program units in BindUnitData, methods in the roster loop).
        var propagate = OnOffDirectiveState.Build(directives.PropagateEvents);

        // The external repository's provider exists BEFORE the class table: the table asks it for a class a REPOSITORY specifier
        // names that no definition of the group claims (ISO §2023:12.3.8.3 SR6 b; DESIGN-external-repository §8.4 step 3), while it
        // resolves INHERITS and IMPLEMENTS in pass 1. Zero cost when unused: nothing is listed or opened until a question.
        var searchSpace = repository ?? RepositorySearchSpace.None;
        var external = new MetadataRepositoryProvider(searchSpace, edition);
        var words = cobolWordsMap ?? WiseOwl.Cobol.Editions.CobolWordsMap.Empty;
        var leapSecond = OnOffDirectiveState.Build(directives.LeapSecondEvents);
        // The compile-time inputs a skeleton is published under and an expansion of one is made under (CompileState, DESIGN-external-repository §6.1).
        var compileInputs = new CompileInputs(edition, words, turn, Propagate: propagate, RefModZeroLength: refModZl,
            LeapSecond: leapSecond, Variables: directives.CompilationVariables);
        var (units, classes, table, elements, texts, sources) = CollectUnits(tree, edition, compileInputs, external);
        external.UseClassTable(table);
        var session = new BindSession
        {
            External = external,
            Turn = turn, OoClasses = table, Elements = elements, RepositoryAnswers = new RepositorySpecifierAnswers(table, elements), Edition = edition, RefModZeroLength = refModZl, Propagate = propagate,
            DirectiveSites = directives.DirectiveSites,
            CobolWords = words,
            Retypes = tree.TokenRetypes,
            LeapSecond = leapSecond,
            CompilationVariables = directives.CompilationVariables,
            SearchSpace = searchSpace,
            Sources = sources,
            CopyNames = CopyNameCensus.Build(edition, units, u => (UnitFirstLine(sources.Of(u)), UnitLastLine(sources.Of(u)))),
        };
        _session = session;
        var oo = new OoDriver(session);   // P9 R1 — the OO bind driver is a binder collaborator, not an emitter seam
        foreach (var iface in table.Interfaces) oo.BindInterfaceData(iface);   // prototype formals (§2023:10.6.2 SR4)
        foreach (var cls in classes) oo.BindClassData(cls);   // ALL signatures before ANY body (D1 pass-1)
        // The PARAMETERIZED definitions nothing expands bind as themselves, for their own rules, after every emitted
        // class (their uid bands follow) and outside every later pass that produces code: nothing emits a skeleton (kb/Work
        // PB2051; OO deep-dive D12). An expanded one is bound through its expansions only (ExpansionNames.IsExpanded).
        // They bind BEFORE the override resolution: a skeleton's PROPERTY clause accessors are a fact of its bound data, and
        // OVERRIDE / FINAL are asked of it like any class definition (kb/Work PB6235).
        foreach (var iface in table.ParameterizedInterfaces) oo.BindParameterized(iface);
        foreach (var cls in table.ParameterizedClasses) oo.BindParameterized(cls);
        // OVERRIDE / FINAL over COMPLETE rosters — a PROPERTY clause's accessors exist only once its class's data has
        // bound (ISO §2023:13.18.42.4 GR1/GR2; kb/Work PB1274), and every signature comparison below reads the marking.
        // The checks over the group's class and interface DEFINITIONS are entered only when it has some: each is a loop over those
        // rosters, and entering one costs the JIT of its whole body (kb/Work PB6817). Each step is gated on the rosters it READS:
        // ResolveOverrides marks the class rosters and then names every method slot, an interface prototype's included
        // (NameMethodSlots, CS0542), so an interface-only group enters it too.
        bool hasClassDefinitions = table.ClassDefinitions.Any();
        bool hasInterfaceDefinitions = table.InterfaceDefinitions.Any();
        if (hasClassDefinitions || hasInterfaceDefinitions) OverrideResolver.ResolveOverrides(table, sources, edition);
        // The checking slices of every class half and every method (kb/Work PB2296; CheckingFold), folded once every method
        // symbol exists and before any body binds: §2023:14.9.23.4 GR7c's METHOD-side half at the method's PROCEDURE
        // DIVISION HEADER (TurnState.EnabledAtHeader; kb/Work PB1381), §2023:14.8.4.1's activated-method EC-EXTERNAL mask and
        // §2023:7.3.21.4's automatic propagation; and the group-level Describe gate, which reaches the class halves too (kb/Work
        // PB1138): a method activation registers its factory's or object's external descriptions (§2023:14.9.23.4 GR7d).
        foreach (var cls in table.Classes)
            foreach (var m in cls.Methods.Concat(cls.FactoryMethods))
                m.Checking = CheckingFold.Method(turn, propagate, m, cls, sources);
        foreach (var cls in classes)
        {
            session.Binders.ObjectOf(cls).Data.State.UnitChecking = CheckingFold.ClassHalf(turn);
            session.Binders.FactoryOf(cls).Data.State.UnitChecking = CheckingFold.ClassHalf(turn);
        }

        // TWO-PHASE binding (M2-UDF-1 key enabler): EVERY unit's DATA division binds before ANY procedure body
        // binds — a class's method bodies (below) as well as a program unit's (the ProcedureBinding group pass) —
        // so a function-identifier reference resolves the callee's RETURNING / USING signatures from a unit whose
        // DATA is bound, wherever in the group that unit sits (§2023:8.4.3.2.4 GR1 — the caller-side temporary takes the
        // callee's RETURNING description; the same forward-reference discipline OoClassTable D1 gives typed object
        // references). WHICH unit a REPOSITORY entry may take its details from is §2023:12.3.8.4 GR10 / GR11's order
        // rule, not this phase's: a definition that FOLLOWS the element is not "specified previously" and a
        // prototype ahead of it stands in (GroupRepositoryProvider, kb/Work PB989).
        foreach (var unit in units) BindUnitData(unit, session);
        // §2023:12.3.8.3 SR16, once every roster is complete (the classes' data bound above, ResolveOverrides run) and every REPOSITORY
        // paragraph seen: a PROPERTY specifier needs a property of the classes and interfaces of its own paragraph (kb/Work PB2104).
        session.RepositoryAnswers.CheckPropertySpecifiers((entry, word, externalized) =>
        {
            using var at = edition.At(entry);
            edition.Error(DiagnosticCatalog.RepositorySpecifierUnanswered,
                $"REPOSITORY PROPERTY {word}{(externalized is null ? "" : $" AS \"{externalized}\"")} names no property: no class or interface "
                + $"declared in the same REPOSITORY paragraph has an accessor of the property \"{externalized ?? word}\", in the compilation group "
                + "or in the external repository — ISO §2023:12.3.8.3 SR16");
        });
        // The group's REPOSITORY resolution tables (§2023:12.3.8.4 GR10 / GR11), built once every DATA division is
        // bound and BEFORE the first body: a CLASS definition's REPOSITORY reaches its methods (§2023:12.3.4 GR1 — "apply
        // to each directly or indirectly contained source unit"), and until kb/Work PB1100 the class bodies bound
        // first, against no table, so every user-function reference in a method drew COBOL1505.
        session.Repository = BuildRepositoryResolver(units, classes, session);
        // The unexpanded parameterized definitions' forests are resolved with the rest (kb/Work PB2937): their method
        // bodies bind below, and a restricted pointer in them is resolved to the prototype it names exactly as anywhere.
        ResolvePointerRestrictions(units, [.. classes, .. oo.SkeletonClasses],
            [.. session.Binders.Interfaces, .. oo.SkeletonInterfaceData], session);
        // ⛔ EVERY SIGNATURE COMPARISON RUNS AFTER THE POINTER RESTRICTIONS ARE RESOLVED (kb/Work PB2495): a formal or
        // returning item that is a restricted program- or function-pointer is described by the EXTERNALIZED name of the
        // prototype its TO phrase names (ISO §2023:13.18.60.4 GR25 / GR26; kb/Work PB4107, PB4491), which
        // ResolvePointerRestrictions has just attached. A check that runs before it reads the word as WRITTEN, and refuses
        // an override, an implementation or a prototype / definition pair whose two units name ONE prototype by two words
        // (a REPOSITORY specifier's AS phrase, §2023:12.3.8.2). Running after the DATA phase is NOT enough:
        // CheckPrototypeSignaturePairs refused such pairs from inside the resolver's builder, after every BindUnitData. So
        // each check is a top-level statement of Bind, after this call, and PrototypePointerTypeDriftTests pins that
        // execution order.
        CheckPrototypeSignaturePairs(units, session.Sources, session.Edition, session.Binders);   // §2023:10.6.2 SR2 / SR3
        // ISO §2023:8.13's "flag differences in prototypes and definitions in the compilation group from the information in
        // the external repository" (--repository-check, REPO-9 / REPO-12; DESIGN-external-repository §9.2) — after the
        // pointer types exist, as every signature comparison is.
        RepositoryCheck.Run(units, session);
        // §2023:11.6.3 SR5's presented prototype is a RESOLUTION fact (kb/Work PB6252): the IMPLEMENTS check, the class bodies'
        // INVOKE binding and StorageFormPass below read it, so it resolves here, after the pointer types exist and before them all
        // (InheritedPrototypeOrderDriftTests pins this order); the validation after it only reports what it could not choose.
        if (hasInterfaceDefinitions) table.ResolveInheritedPrototypes();
        if (hasInterfaceDefinitions) OoConformance.ValidateInterfaceInheritance(table, sources, edition);   // §2023:11.6.3 SR5 — an inheriting interface conforms to all it inherits (kb/Work PB1502)
        if (hasClassDefinitions) OoConformance.ValidateOverrideSignatures(table, sources, edition);   // §2023:9.3.8.2 — after all formals resolve (slice 3a)
        if (hasClassDefinitions) OoConformance.ValidateMultipleInheritance(table, sources, edition);   // §2023:11.3.3 SR6, §2002:11.2.2 SR7 (kb/Work PB5580)
        if (hasClassDefinitions) OoConformance.ValidatePropertyAccessorPairs(table, sources, edition);   // §2023:8.4.3.9.3 SR7 — get RETURNING = set USING, over the formals just resolved
        var ooAdapters = hasClassDefinitions ? OoConformance.ValidateImplements(table, sources, edition) : [];   // §2023:9.3.11 via §2023:9.3.8.2.3 (D-I1 — the binder is the authority; returns the covariant adapters)
        foreach (var cls in classes) oo.BindClassBody(cls, units);
        if (table.Classes.Any()) table.ResolveSuperCalls();   // every SUPER reaches its method, an unqualified one the runtime class's (kb/Work PB5580)
        // The method BODIES of a parameterized definition nothing expands bind as themselves too, after every emitted
        // class's (kb/Work PB2937; OO deep-dive D12 determination 6): every rule of their text is asked, and a statement
        // that selects a method through a parameter-name is each expansion's (BoundDeferredToExpansion). Nothing emits
        // them; the edition pass walks them (VersionConformancePass.Run).
        foreach (var skeleton in oo.SkeletonClasses) oo.BindClassBody(skeleton, units);

        // The whole-group middle-end (P6 Steps 3–4): the DECLARED manifest — ProcedureBinding →
        // UsageCollectionPass → StorageFormPass → VersionConformancePass (the NAMED terminal pass, the SOLE
        // edition gate; each pass's doc lives with its body; the ORDER lives in BindPipeline.GroupTail,
        // DAG-validated against the resolve prefix above). Once the tail completes, the edition sink carries
        // EVERY edition diagnostic — the driver's CheckOnly verdict needs nothing beyond this Bind.
        var ctx = new GroupBindContext(tree, texts, units, classes, session.Binders.Interfaces, oo.SkeletonClasses, oo.SkeletonInterfaceData, session);
        foreach (var pass in BindPipeline.GroupTail())
        {
            RequireAll(ctx, pass);      // watermark gate: the prerequisite RAN on every binder (P6 Step 6)
            // kb/Work PB6810: the one span of a group pass; the edition gate is the Validate phase, the rest Bind.
            using (PhaseTimings.Begin(pass.Produces == PassPhase.EditionConformanceChecked ? CompilePhase.Validate : CompilePhase.Bind))
            using (PhaseTimings.BeginPass(pass.Name))
                pass.Run(ctx);
            foreach (var d in ctx.AllBinders()) d.State.MarkProduced(pass.Produces);
        }

        // The migration-flagging pass (ISO §2023:7.3.14 FLAG-02 / §2023:7.3.15 FLAG-14) — a SIBLING to the terminal
        // VersionConformancePass, run right after it: it is an orthogonal axis (directive-state-driven, always a
        // Warning, fires regardless of --std), so it is NOT a GroupTail manifest pass. A no-op (no parse-tree walk)
        // when the source carries no >>FLAG directive — the zero-overhead invariant.
        global::WiseOwl.Cobol.Compiler.Validation.FlagConformancePass.Run(ctx, FlagState.Build(flagEvents), edition);

        // The expression-formation pass (ISO §2023:8.8.1.2 Table 3 / §2023:8.8.2 Table 4) — a THIRD sibling on the same
        // "orthogonal axis ⇒ separate pass" precedent. It is not edition gating (the tables have no introducedIn:
        // an invalid symbol pair is invalid in 1985, 2002, 2014 and 2023 alike) and not directive-state flagging,
        // so neither existing pass's charter covers it. It walks the RAW parse tree once, never once per binding
        // site; the rule itself is the shared frontend ArithmeticFormationRules, which the compile-time
        // expression evaluator invokes on its own trees. kb/Work PB158.
        // ⛔ ONE FUSED WALK of every text for the three post-bind raw-tree screens (this one, DeclinedFacilityPass and ClosedFormatPass;
        // kb/Work PB6816), each reporting into a lane of its own: the screens between them (the literal and word-character token screens)
        // keep their positions, and each lane is replayed at its screen's original place below.
        var formation = global::WiseOwl.Cobol.Compiler.Validation.ExpressionFormationPass.For(edition);
        var declinedScreen = global::WiseOwl.Cobol.Compiler.Validation.DeclinedFacilityPass.For(edition);
        var closedScreen = global::WiseOwl.Cobol.Compiler.Validation.ClosedFormatPass.For(edition);
        var postBind = FusedRuleWalk.Run(edition, ctx.Texts,
            declinedScreen is null ? [formation, closedScreen] : [formation, declinedScreen, closedScreen]);
        edition.Replay(postBind[0]);   // ExpressionFormationPass

        // The literal-syntax pass (ISO §2023:8.3.3.2.3 SR1/SR6, §2023:8.3.3.4.3 SR1, §2023:8.3.3.5.3 SR1/SR5) — a sibling on the
        // same footing: the length and hexadecimal-grouping rules are properties of the literal TOKEN, whatever
        // position it is written in, so they are asked once per token of the raw tree rather than once per
        // consuming funnel (which is how VALUE / CONSTANT / ALL / concatenation-operand literals escaped them).
        // kb/Work PB1393. Over every text the group compiles (GroupBindContext.Texts), the text of an expansion of a skeleton read from the
        // repository too, whose tokens name their DiagnosticRegion so a report is attributed as the group's other screens attribute it (kb/Work PB4649).
        foreach (var text in ctx.Texts)
            global::WiseOwl.Cobol.Frontend.Parsing.LiteralScreen.Run(text, edition.Edition, edition, gateFormats: true, edition.ClientWritten);

        // The word-character screen (ISO §2023:8.3.2.1, §2023:8.1.3.2 GR4, Annex B.3) — the character half of the COBOL-word rule is a
        // property of the word TOKEN, whatever position it is written in, so it is asked once per word of the tree rather
        // than once per name slot. A compilation whose frontend reported ANY error (a failed parse, or a parse beside a
        // separator, PICTURE or preprocessor error) never reaches the binder and was screened by the frontend over the
        // lexer's whole stream (the same body), so this is the clean frontend's half. kb/Work PB3845. Each text of the group is screened as
        // a compilation of its own, so the once-per-word rule is per text (a word an expansion's text raises is not hidden by the same word in
        // another text), the expansion of a skeleton read from the repository included (kb/Work PB4649).
        foreach (var text in ctx.Texts)
            global::WiseOwl.Cobol.Frontend.Parsing.WordCharacterScreen.RunOnTree(text, edition.Edition, edition, edition.ClientWritten);

        // The declined-optional-element pass (ISO Annex A.4.1) — a THIRD sibling on the same footing: it answers
        // "does this implementation claim support for this optional module", which is orthogonal to both the
        // edition axis (VersionConformancePass) and the directive axis (FlagConformancePass). It refuses the
        // DATA DIVISION clauses of the A.4.14 VALIDATE facility that no stage builds yet, by name (COBOL1708; kb/Work PB5577); the
        // statement itself binds (ValidateBinder), and a declined module's EXCEPTION-NAMES are refused in the one written-name
        // funnel (EcNameResolution; EC-SCREEN). A no-op below COBOL-2002.
        if (declinedScreen is not null) edition.Replay(postBind[1]);   // DeclinedFacilityPass

        // The closed-general-format pass (ISO §2023:4.2.2) — a FOURTH sibling on the same footing, and the one that
        // ends the grammar's last total sink. `genericClause : IDENTIFIER (IDENTIFIER|literal)*` was reached from
        // six sites spanning eight closed general formats and swallowed any word run the format did not define,
        // at every edition and every strictness; it now spells the error production at every site (`unrecognizedClause`,
        // or `unrecognizedDataClause` in the data division, kb/Work PB3390) and this pass
        // refuses each instance by name, naming the format and its § from ClosedFormats.ByContext (COBOL1941
        // for §2023:13.16.2, 1970 for the clause-list formats, 1971 for the paragraph-list ones). Runs at EVERY
        // edition — unlike the declined pass there is no edition below which the sink cannot fire. kb/Work PB829.
        edition.Replay(postBind[^1]);   // ClosedFormatPass

        // The data binding is done (DESIGN-architecture-review §8.3 (1), step 11; kb/Work PB2361): the group tail has run, so the
        // procedure binders' two late doors (a compiler temporary's root, a function result temporary's cell) are shut and every
        // fact set is complete. Each element's DataBindResult — what a backend reads in place of the binder — is made here, once;
        // everything below reads the bound model, and the binders stay with the session.
        var interfaceData = session.Binders.Freeze(units, classes);

        // The group EC gate: ANY use of the EC model (an enabling TURN, a RAISE/RESUME/F3/RAISING, an
        // EXCEPTION-* function) turns the machinery on; otherwise the generated source is byte-identical to a
        // pre-EC build (the zero-scaffolding invariant, SSOT §18.16).
        bool ecActive = turn.AnyEnabled || units.Any(u => u.Bound.Ec is { Any: true })
            || classes.Any(c => c.Bound.Ec is { Any: true } || c.FactoryBound.Ec is { Any: true });

        // Per-program file-connector namespace (moved from the emit half — a BIND-phase model fact, so no CodeGen
        // write into the binding model remains; P6 exit criterion #2): the runtime file registry is
        // run-unit-global, but a file connector is INTERNAL to its program (ISO §2023:8.6.3): two programs declaring
        // the same file-name (the IC-suite PRINT-FILE pattern, e.g. IC101A's two units) must not clobber each
        // other's connectors. Name resolution is done (bound nodes hold FileModel references), so qualifying the
        // runtime key is purely a rename. An EXTERNAL FD instead keys by its run-unit EXTERNALIZED name
        // (ISO §2023:13.18.22.4 GR4a: ONE external file connector per run unit, shared by every describer — two units'
        // FileModels with the same external name converge on ONE registry key, hence one connector; GR5: the name
        // is the FD name). Each FileModel lives in exactly ONE unit's Files list (a container's GLOBAL file is
        // reached through the contained unit's VisibleFiles only), so no model is renamed twice.
        foreach (var unit in units)
            foreach (var file in unit.Data.Files.Declared)
                file.CobolName = file is { IsExternal: true, ExternalName: { } ext }
                    ? NamingConvention.ExternalFileBand + ext
                    : unit.RegistryKey + "::" + file.CobolName;
        foreach (var unit in units)
            foreach (var cd in unit.Data.Communication.Declared)
                cd.Key = unit.RegistryKey + "::" + cd.Name;

        // The run unit's rules for an EXTERNAL file connector's file control entries, at every edition: their agreement
        // and the externality of the items their clauses name (ExternalFileConnectorRules; kb/Work PB5069).
        ExternalFileConnectorRules.Check(units, classes, edition);
        ExternalFileConnectorRules.ShareAdvancing(units, classes);   // the connector's print-file fact is the group's, not each describer's (kb/Work PB5570)
        // The external RECORD rules, over every source element of the group: the external half of the data-name uniqueness rule
        // (kb/Work PB5427) and the agreement of one external record's descriptions (kb/Work PB5996).
        ExternalRecordNameRules.Element[] externalRecordDescribers = [.. units.Select(u => new ExternalRecordNameRules.Element(u, u.Data, session.Binders.Of(u).Data.Symbols)),
            .. classes.SelectMany(c => new[] { new ExternalRecordNameRules.Element(null, c.Data, session.Binders.ObjectOf(c).Data.Symbols),
                new ExternalRecordNameRules.Element(null, c.FactoryData, session.Binders.FactoryOf(c).Data.Symbols) })];
        ExternalRecordNameRules.Check(externalRecordDescribers, edition);
        ExternalRecordDescriptionRules.Check(externalRecordDescribers, edition);
        // The OO analogue (M2-OO-1i): an OBJECT/FACTORY file connector is scoped to its class, not a program unit,
        // so the program loop above never sees it. A factory or instance file keys per object (a minted key held
        // in a __fkey field — see QualifyClassFiles); an EXTERNAL class file keys
        // by its run-unit external name, exactly like a program's.
        foreach (var cls in classes) QualifyClassFiles(cls);
        // The finished symbol table, once every file connector has its run-unit name (DESIGN-listing.md sections 6.6 and 6.7.1).
        if (edition.RecordsSymbols) Symbols = SymbolTableFinish.Of(units, classes, interfaceData, session.Binders, session.Elements.Entries,
            edition.RecordsNames);

        // Declaratives emit the __IoCheck/__RunUse machinery, which reads CobolFile even when the unit declares
        // NO files (IC401M: mode-scoped USE procedures in a file-less flagging program) — the IO using must
        // cover both. A class-only file program (M2-OO-1i — an OBJECT/FACTORY file with no program-unit file)
        // needs it too, or the generated <c>CobolFile.Register</c>/OPEN in the class body has no WiseOwl.Cobol.Runtime.IO
        // import (CS0103). So does a file-less unit whose statements carry EC-I-O checking: its __IoCheckEc reads
        // CobolFile too, and a COMMIT or ROLLBACK raises EC-I-O-PERMANENT-ERROR for a refused file of ANOTHER element's
        // APPLY COMMIT clause in an element that describes no file (kb/Work PB3338, review finding w1154a R1-3).
        bool anyFiles = units.Any(u => u.Data.Files.Declared.Count > 0)
            || units.Any(u => u.Bound.Declaratives is { Count: > 0 })
            || units.Any(u => u.Bound.Ec is { HasIoChecked: true })
            || classes.Any(c => c.Data.Files.Declared.Count > 0 || c.FactoryData.Files.Declared.Count > 0)
            // a METHOD's own declaratives emit the same __IoCheck (kb/Work PB1010)
            || classes.Any(c => (c.Bound.Methods ?? []).Concat(c.FactoryBound.Methods ?? []).Any(m => m.Declaratives.Count > 0));

        // The group is bound: what it publishes for its parameterized definitions, and where each expansion lives (§2023:10.5).
        var expansions = ExpansionPlacementPass.Run(table, elements, sources, classes, session.Binders, external, edition, compileInputs, publishAs);
        // What the module publishes (ISO §2023:8.13; DESIGN-external-repository §7.2, §9.1; kb/Work PB4319): the entry units always, and
        // under --repository-update on each published unit's record, encoded LAST, over the finished bound data, so the backend
        // carries a value across the seam and never runs the encoder. A group the binder refused is never emitted (the driver
        // stops at its diagnostics), so it publishes nothing and the encoder never reads a tree the binder did not accept.
        var entryUnits = RepositoryPublication.EntryUnitsOf(units);
        bool publishes = edition.RepositoryUpdate && !edition.HasErrors;
        var interfaceRecords = publishes
            ? RepositoryPublication.Publish(entryUnits, classes, table, expansions, session.Binders)
            : new Dictionary<OoInterfaceSymbol, RepositoryRecord>();
        // The answers the backend reads of the binder's rule families (the activation descriptions, the RAISING resolution, an
        // external file's entry identity), written over the finished bind, so no backend asks the class table (kb/Work PB2403).
        BackendAnswers.Write(units, classes, table, entryUnits);
        return new BoundCompilation(units, classes, table.Interfaces, interfaceData, ooAdapters,
            new ImportedTypes(table.ImportedClasses, table.ImportedInterfaces), turn, ecActive,
            anyFiles, edition.DialectLevel, edition.SignEncoding, expansions,
            entryUnits, publishes, interfaceRecords);
    }

    /// <summary>Flatten the compilation group into the ordered unit lists — top-level program units in source
    /// order, each followed by its contained programs (containers precede containees; load-bearing for GLOBAL
    /// inheritance), plus the group's CLASS-ID units (the Phase-3 OO spine). The pass-1 class symbol table
    /// (deep-dive D1) is built HERE — before ANY unit binds — so a driver's typed object references and INVOKEs
    /// resolve classes defined later in the file. A contained <c>nestedProgram</c> parse context is re-shaped
    /// into a synthetic <c>programUnit</c> context (identical child shape) so the per-unit binders consume one
    /// context type.</summary>
    private static (List<BoundUnit> Programs, List<OoClassUnit> Classes, OoClassTable Table, SourceElementScopes Elements, IReadOnlyList<ParserRuleContext> Texts, SourceMap Sources) CollectUnits(
        Core.CompilationUnitContext tree, EditionContext edition, CompileInputs inputs, IOoImporter importer)
    {
        var variables = inputs.Variables;
        var all = new List<BoundUnit>();
        var sources = new SourceMap();
        var usedClassNames = new HashSet<string>(StringComparer.Ordinal);
        var classDefs = new List<Core.ClassDefinitionContext>();
        var ifaceDefs = new List<Core.InterfaceDefinitionContext>();

        foreach (var group in tree.compilationGroup())
        {
            PrototypeUnitRules.ScreenOrder(group, edition);   // §2023:10.6.2 SR1 (kb/Work PB894)
            classDefs.AddRange(group.classDefinition());
            ifaceDefs.AddRange(group.interfaceDefinition());   // §2023:11.6 — collected, NEVER silently dropped (the W2 rule)
            foreach (var pu in group.programUnit())
                Collect(pu, null);
        }
        // §2023:9.3.12 / §2023:9.3.13 (kb/Work PB759): a parameterized definition is a SKELETON, never a class; each
        // REPOSITORY EXPANDS phrase creates one, and from here on an expansion is an ordinary definition.
        var expanded = OoExpansion.Expand(tree, classDefs, ifaceDefs, edition, inputs.Words, importer, inputs);
        // The group's per-source-element tier first, so a program-only group has it without the class table (kb/Work PB6234).
        var elements = new SourceElementScopes(edition, variables);
        var table = OoClassTableBuilder.Build(expanded, elements, sources, edition, variables, importer);
        var classes = table.Classes.Select(sym => new OoClassUnit { Symbol = sym }).ToList();
        // The texts this compilation screens (GroupBindContext.Texts, kb/Work PB4483): the written tree, then each expansion of a skeleton
        // read from the repository whose recorded state binds as this group's at the entry. Under another state the group's screens of the
        // text would not say what the skeleton's own compilation said (an edition gate, a permissive downgrade); such an expansion is
        // never compiled here (its own assembly, an imported one, or COBOL2240: ExpansionPlacementPass), and its own compilation screens it.
        List<ParserRuleContext> texts = [tree, .. expanded.RepositoryTexts()
            .Where(e => e.Origin.Skeleton.State.BindsAs(inputs.At(e.Origin.Entry.Start.Line))).Select(e => e.Text)];
        return (all, classes, table, elements, texts, sources);

        void Collect(Core.ProgramUnitContext ctx, BoundUnit? parent)
        {
            var unit = MakeUnit(ctx, parent, all.Count, usedClassNames, edition, variables);
            sources.Add(unit, ctx);
            all.Add(unit);
            parent?.Children.Add(unit);
            foreach (var nested in ctx.nestedProgram())
                Collect(Reparent(nested), unit);
        }
    }

    /// <summary>Build one <see cref="BoundUnit"/> from a program unit's IDENTIFICATION DIVISION: the DECLARED
    /// name (program-name-1 / user-function-name-1), the EXTERNALIZED name the <c>AS</c> phrase gives it, and the
    /// COMMON / INITIAL / RECURSIVE attributes with their per-edition + placement gates (§2023:11.10.3 SR4–6).
    /// <para>ISO §2023:11.10.4 GR1 keeps the two names DISTINCT — "Program-name-1 names the program declared by this
    /// program definition. Literal-1, if specified, is the name of the program that is externalized to the
    /// operating environment" — and this used to collapse them onto one field (kb/Work PB303), which would have
    /// broken §2023:10.7.3 SR2's END PROGRAM match, §2023:14.9.4.3 SR15's AS NESTED lookup and the §2023:15.65.4 RV4 MODULE-NAME
    /// determination the moment the phrase parsed. They are separate fields now.</para></summary>
    private static BoundUnit MakeUnit(
        Core.ProgramUnitContext ctx, BoundUnit? parent, int index, HashSet<string> usedClassNames, EditionContext edition,
        DirectiveTimeline<CompilationVariableEvent> variables)
    {
        var idBody = ctx.identificationDivision()?.identificationBody();
        var pid = idBody?.programIdParagraph();
        var fid = idBody?.functionIdParagraph();
        string name = pid?.programName()?.GetText()
            ?? fid?.programName()?.GetText()
            ?? $"PROGRAM{index}";
        bool isFunction = pid is null && fid is not null;
        // A signature-only prototype unit — a FUNCTION-ID prototype (M2-UDF-3) or a §2023:11.10.2 Format-2 PROGRAM-ID
        // prototype (kb/Work PB894; §2023:11.10.4 GR6 — program-prototype-name-1 identifies the prototype, literal-1
        // its externalized name, which the AS arm below already reads for either paragraph). ONE grammar node,
        // `prototypePhrase`, answers for both kinds — until PB894 this read the FUNCTION-ID paragraph alone, so
        // IsPrototype could never be true for a program. The COBOL-2002 introduction gates are
        // VersionConformancePass.Run (bound-arm over group.Units — BoundUnit.IsPrototype is drop-proof).
        bool isPrototype = (pid?.prototypePhrase() ?? fid?.prototypePhrase()) is not null;
        string what = $"{(isFunction ? "FUNCTION-ID" : "PROGRAM-ID")} '{name}'{(isPrototype ? " IS PROTOTYPE" : "")}";
        var unitKind = SourceUnitShape.KindOf(isFunction, isPrototype);
        // A unit kind the edition's gate already refuses (COBOL0900 at --std 85) is asked nothing more (kb/Work PB6587).
        if (!SourceUnitShape.GateRefuses(unitKind, edition))
        {
            if (isPrototype)
                // §2023:10.6.2 SR4 — the BODY of a prototype, one screen for every prototype kind.
                PrototypeUnitRules.ScreenBody(what,
                    idBody?.identificationParagraph().Select(p => p.optionsParagraph()).FirstOrDefault(o => o is not null),
                    ctx.environmentDivision(), ctx.dataDivision(), ctx.procedureDivision(), methodPrototype: false, edition);
            // §2023:10.6.1 — the SHAPE of EVERY unit kind (containment, end marker, the procedure-division bracket), one
            // table (kb/Work PB1507; it used to be asked of the prototype kinds alone).
            SourceUnitShape.Screen(what, unitKind,
                parent is null ? null : SourceUnitShape.KindOf(parent.IsFunction, parent.IsPrototype), ctx, edition);
        }
        // §2023:11.10.2 Format 1's attribute group is a §2023:5.2.6.4 choice-indicator group — any order, each alternative at
        // most ONCE — and the grammar's `programIdAttribute+` is the superset the only-once half is read from.
        var attributes = pid?.programIdAttributes()?.programIdAttribute() ?? [];
        string group = $"PROGRAM-ID '{name}'";
        using var attributePosition = edition.At(pid);   // the PROGRAM-ID paragraph, for the repeat / 0886 / 0887 messages
        var initialAttr = ChoiceIndicators.AtMostOnce(edition,
            attributes.Where(a => a.commonProgramAttribute().INITIAL_() is not null).ToArray(),
            group, "the INITIAL attribute", "11.10.2", clause1985: "X.3.1.2", construct: null);
        var commonAttr = ChoiceIndicators.AtMostOnce(edition,
            attributes.Where(a => a.commonProgramAttribute().COMMON() is not null).ToArray(),
            group, "the COMMON attribute", "11.10.2", clause1985: "X.3.1.2", construct: null);
        var recursiveAttr = ChoiceIndicators.AtMostOnce(edition,
            attributes.Where(a => a.commonProgramAttribute().RECURSIVE() is not null).ToArray(),
            group, "the RECURSIVE attribute", "11.10.2", clause1985: null, ConstructRegistry.Row(Constructs.ProgramIdRecursive2002));
        bool initial = initialAttr is not null, common = commonAttr is not null, recursive = recursiveAttr is not null;

        // §2023:11.10.3 SR5 / SR6 — the CONTAINER chain ("directly or indirectly contains this program"). SR5 reads the
        // container's EFFECTIVE recursive attribute (the one §2023:11.10.4 GR4 hands down is still "a recursive program");
        // SR6 reads a container's INITIAL clause, which is never inherited. The nearest offending container is named.
        if (initialAttr is not null)
            for (var anc = parent; anc is not null; anc = anc.Parent)
                if (anc.Recursive)
                {
                    using var _ = edition.At(initialAttr);
                    edition.Error(DiagnosticCatalog.ProgramAttributeContainment,
                        $"program '{name}' is INITIAL but is contained in the recursive program '{anc.Name}': the "
                        + "INITIAL clause shall not be specified if any program that directly or indirectly "
                        + "contains this program is a recursive program (ISO §2023:11.10.3 SR5)");
                    break;
                }
        if (recursiveAttr is not null)
            for (var anc = parent; anc is not null; anc = anc.Parent)
                if (anc.Initial)
                {
                    using var _ = edition.At(recursiveAttr);
                    edition.Error(DiagnosticCatalog.ProgramAttributeContainment,
                        $"program '{name}' is RECURSIVE but is contained in the initial program '{anc.Name}': the "
                        + "RECURSIVE clause shall not be specified if any program that directly or indirectly "
                        + "contains this program is an initial program (ISO §2023:11.10.3 SR6)");
                    break;
                }

        // §2023:11.10.2 / §2023:11.5.2's `[ AS literal-1 ]` — the externalized name (kb/Work PB303). Absent, §2023:8.3.2.2 2)
        // externalizes the user-defined word itself, so the two names coincide.
        string externalized = name;
        if ((pid?.externalizedNamePhrase() ?? fid?.externalizedNamePhrase()) is { } asPhrase)
        {
            using var _ = edition.At(asPhrase);
            string kind = isFunction ? "FUNCTION-ID" : "PROGRAM-ID";
            string rule = isFunction ? "ISO §2023:11.5.3 SR1" : "ISO §2023:11.10.3 SR1";
            // §2023:11.10.3 SR2 — FORMAT 1 only: "Literal-1 shall not be specified in a program that is contained
            // within another program." §2023:8.3.2.2 2) externalizes "program-names of OUTERMOST programs", so a
            // containee has no externalized name for the phrase to give. §2023:11.5.3 states no such rule (a
            // function definition is never contained), so the gate keys on the containment, not the kind.
            if (parent is not null)
                edition.Error(DiagnosticCatalog.ExternalizedNameContained,
                    $"{kind} '{name}' AS {ExternalizedName.Written(asPhrase)}: literal-1 shall not be specified in a "
                    + "program that is contained within another program (ISO §2023:11.10.3 SR2)");
            // The unit's DATA DIVISION is not bound yet, so a constant-name operand (§2023:13.10.3 SR2) is read off the
            // parse tree (kb/Work PB2588).
            else if (ExternalizedName.Screen(asPhrase, k => PreBindConstants.Identify(k, variables), edition,
                         DiagnosticCatalog.ExternalizedNameLiteral,
                         $"{kind} '{name}' AS {ExternalizedName.Written(asPhrase)}", "literal-1", rule,
                         LiteralEnvironment.Unscoped) is { } lit1)
                externalized = lit1;
        }

        // program-id-recursive-2002: the pass owns the edition gate (Exec Step E).
        if (initial && recursive)
            edition.Error(DiagnosticCatalog.ProgramInitialRecursiveExclusive,
                $"program '{name}': INITIAL and RECURSIVE are mutually exclusive — §2023:11.10.2 Format 1 prints them as "
                + "the alternatives of ONE brace (ISO §2023:11.10.2); the containment conflicts of the two attributes are "
                + "§2023:11.10.3 SR5–6, checked above against the container chain");
        if (common && parent is null)
            edition.Error(DiagnosticCatalog.CommonProgramNotContained,
                $"program '{name}': COMMON may be specified only in a CONTAINED program ("
                + edition.Edition.CiteRuleByChain("§2023:11.10.3 SR4") + ")");

        // §2023:8.6.6 (:8821) "Functions and methods are always recursive" / §2023:9.4 (:12529) "a user defined
        // function always possesses the recursive attribute and may call itself" — implicit, never the
        // explicit PROGRAM-ID attribute, so it rides AFTER the 0885/0886 gates. Registering Recursive here
        // is what keeps ProgramTable's §2023:14.9.4.4 GR3f re-entry rejection (EC-PROGRAM-RECURSIVE-CALL) from
        // firing on a function's self-activation and selects the per-activation instance model (D3/D4).
        if (isFunction) recursive = true;
        // §2023:11.10.4 GR4 (kb/Work PB133): "The RECURSIVE clause specifies that the program AND ANY PROGRAMS
        // CONTAINED WITHIN IT are recursive" — the attribute inherits down the containment tree (parents are
        // built before their children, so one parent read cascades transitively). The inherited attribute is
        // what SR5 reads of a container ("a recursive program"), so an INITIAL containee of a recursive
        // container is the nonconforming source SR5 refuses above — never a legal program carrying both
        // attributes (kb/Work PB1507; this comment used to call that shape legal). This is what lets the legal
        // R→C→R→C cycle through GR3f's re-entry check and lets a contained program call ITSELF (§2023:8.4.6.3 SR1's "in
        // the program itself") — both drew EC-PROGRAM-RECURSIVE-CALL / NOT-FOUND before.
        if (parent is { Recursive: true }) recursive = true;

        string baseName = "_PRG_" + DataItem.WordIdentifier(name);
        string className = baseName;
        for (int n = 2; !usedClassNames.Add(className); n++) className = $"{baseName}_{n}";
        return new BoundUnit
        {
            Name = name, ExternalizedName = externalized, ClassName = className,
            SourcePosition = FirstToken(ctx)?.StartIndex ?? 0,
            DeclaredAt = FirstToken(ctx) is { } first ? new(first.Line, first.Column) : default,
            Parent = parent, Initial = initial, Common = common, Recursive = recursive,
            IsFunction = isFunction, IsPrototype = isPrototype,
        };
    }

    /// <summary>Re-shape a <c>nestedProgram</c> context into a synthetic <c>programUnit</c> context by adopting
    /// its children (the two rules have the identical child sequence — the generated <c>dataDivision()</c> /
    /// <c>procedureDivision()</c> accessors scan DIRECT children only, so each unit binds exactly its own
    /// subtree, never a containee's — the IC235A nested-scoping lesson).</summary>
    private static Core.ProgramUnitContext Reparent(Core.NestedProgramContext nested)
    {
        var unit = new Core.ProgramUnitContext(null!, -1);
        for (int i = 0; i < nested.ChildCount; i++)
            switch (nested.GetChild(i))
            {
                case ParserRuleContext rc: unit.AddChild(rc); break;
                case ITerminalNode t: unit.AddChild(t); break;
            }
        return unit;
    }

    /// <summary>The line of a unit's first token — where §2023:7.3.4 GR5's "all of the source text … that follows" is folded.
    /// A unit whose context carries no start token of its own (a header-less nested program, §2023:11.2.1) takes its first
    /// descendant's line.</summary>
    private static int UnitFirstLine(Antlr4.Runtime.ParserRuleContext c) => FirstToken(c)?.Line ?? 0;

    /// <summary>The line of a unit's last token (its END PROGRAM when it has one) — where its text ends, so a COPY statement written after it
    /// belongs to the container (<see cref="CopyNameCensus"/>). A re-shaped contained program (<see cref="Reparent"/>) has no stop
    /// token of its own and takes its last descendant's line.</summary>
    private static int UnitLastLine(Antlr4.Runtime.ParserRuleContext c) => LastToken(c)?.Line ?? int.MaxValue;

    /// <summary>The first token of <paramref name="c"/>'s text — its own start token, or, for a re-shaped contained
    /// program (<see cref="Reparent"/>) that has none, the first token of its first descendant. The ONE reader of a
    /// unit's source position: the line (<see cref="UnitFirstLine"/>) and the character offset
    /// (<see cref="BoundUnit.SourcePosition"/>) both come from this token.</summary>
    private static Antlr4.Runtime.IToken? FirstToken(Antlr4.Runtime.ParserRuleContext c)
    {
        if (c.Start is { } s) return s;
        for (int i = 0; i < c.ChildCount; i++)
        {
            var token = c.GetChild(i) switch
            {
                Antlr4.Runtime.ParserRuleContext p => FirstToken(p),
                Antlr4.Runtime.Tree.ITerminalNode t => t.Symbol,
                _ => null,
            };
            if (token is not null) return token;
        }

        return null;
    }

    /// <summary>The mirror of <see cref="FirstToken"/>: <paramref name="c"/>'s own stop token, else the last token of its last descendant.</summary>
    private static Antlr4.Runtime.IToken? LastToken(Antlr4.Runtime.ParserRuleContext c)
    {
        if (c.Stop is { } s) return s;
        for (int i = c.ChildCount - 1; i >= 0; i--)
        {
            var token = c.GetChild(i) switch
            {
                Antlr4.Runtime.ParserRuleContext p => LastToken(p),
                Antlr4.Runtime.Tree.ITerminalNode t => t.Symbol,
                _ => null,
            };
            if (token is not null) return token;
        }

        return null;
    }

    /// <summary>The DATA half of unit binding (phase 1 of the two-phase bind): the unit's DATA DIVISION on a
    /// per-unit <see cref="DataBinder"/> with a disjoint uid band (so nested-class struct/profile names never
    /// shadow a container's), then inject the containers' GLOBAL names (ISO §2023:13.18.27.4 GR1–2 — nearest container
    /// first, each at its nesting depth; which one a reference names is §2023:8.4.6.2.1 GR3's question, asked at the
    /// reference by <c>DataNames.NearestDeclaring</c>) and record the <c>ref</c>-bridges the nested class needs to reach the
    /// container's storage. Every unit passes through here BEFORE any unit's procedure binds
    /// (<see cref="BindUnitProcedure"/>) — the forward-reference enabler for user-function signatures.</summary>
    private static void BindUnitData(BoundUnit unit, BindSession session)
    {
        var definition = session.Sources.Of(unit);
        // The static-WS discriminator (ISO §2023:13.5.4 GR1 + §2023:14.6.2.3.2/.3; the full derivation is on
        // DataBinder.UnitStaticWs): a RECURSIVE-and-not-INITIAL unit — including every FUNCTION-ID unit
        // (§2023:8.6.6 :8821 / §2023:9.4 :12529, the implicit attribute set in MakeUnit) — owns ONE last-used WS copy
        // shared across activations, so its WS roots emit STATIC — with or without contained programs. A
        // containee's GLOBAL bridges alias the container's members (§2023:13.18.27.4 GR2): an INSTANCE member is reached
        // through the `__outer` chain, a STATIC one through the container's class name, which C# requires
        // (CS0176: `instance.staticField` is not a C# expression). BoundUnit.AnchorOf chooses per member, so the
        // composition is one rule in one place (kb/Work PB1133; the staged COBOL0899 refusal is gone).
        // The unit's own §2023:8.3.2.2 census is its identification division's, the one its class-name references record into
        // too (kb/Work PB3132); >>LEAP-SECOND is asked at its first line.
        var data = session.NewDataBinder(definition.identificationDivision(), UnitFirstLine(definition), new SourceElementFacts(
            CopyWordList: session.CopyNames.Of(unit),   // below COBOL-2002 a COPY statement's names are this program's user-defined words (kb/Work PB5482)
            // The ANY LENGTH placement facts (ISO §2023:13.18.2.3 SR2–SR4 — the rules differ for a contained
            // program, a function, and an outermost program): the unit kind is known only here.
            IsContained: unit.Parent is not null,
            IsFunction: unit.IsFunction,
            IsRecursive: unit.Recursive,   // §2023:12.4.6.3.3 SR5 (kb/Work PB3338)
            StaticWs: unit.Recursive && !unit.Initial));
        // §2023:8.4.6.6 / §2023:8.4.6.8 — the no-specifier leg of the two prototype-name scope rules: the ONE set the prototype
        // tables read (ContainingDefinitions; kb/Work PB452/PB817, PB3121), the symbol table's (DESIGN-listing.md section 6.7.1,
        // step 6b slice 7), declared before the unit's data binds so its USAGE TO screen reads it.
        data.Symbols.Prototypes.DeclareProgram(unit, definition.endProgramHeader()?.programName());   // the unit's own name is an entry of the table (section 6.7.1), and a containing definition
        data.Symbols.Prototypes.DeclareContainingDefinitions(unit);
        data.CallSeedUids(session.TakeUidBand());

        // The configuration slice (ISO §2023:12.3.4 GR1 / §2023:11.9.4 GR1; §2023:12.3.3 SR1 — a contained program cannot have its own
        // configuration section; kb/Work PB2296): ConfigurationStep, the slice's one producer, takes the WHOLE
        // configuration-derived state of the container — SPECIAL-NAMES (DECIMAL-POINT, CURRENCY, classes, alphabets,
        // switches, mnemonic-names), the PROGRAM COLLATING SEQUENCE, DEBUGGING MODE, the REPOSITORY specifiers — and the
        // OPTIONS baseline, BEFORE this unit binds so its first literal and PICTURE already see them (kb/Work PB60 /
        // AR-15.67.3-5: only the REPOSITORY sets were inherited, after Bind, and a contained program under
        // DECIMAL-POINT IS COMMA parsed NUMVAL("123,45") as 0). One level suffices: the container inherited
        // from ITS container before it bound (units bind container-first).
        ConfigurationStep.Produce(unit.Parent is { } container
            ? new ConfigurationSource.Contained(session.Binders.Of(container).Data.State.Configuration, session.Binders.Of(container).Data.Symbols)
            : new ConfigurationSource.Own(), data);
        // The inheritance merge's seed half (InheritStep.Seed; ISO §2023:13.18.27.4 GR1–GR2; kb/Work PB2296): every container's
        // GLOBAL constant-names, type declarations, file-names, reports and data roots, and the C# member names their
        // GLOBAL roots occupy, nearest container first, BEFORE this unit binds, because its own data division reads them.
        InheritStep.Seed(unit, data, session.Binders);
        data.Bind(definition);
        session.Binders.Add(unit, data);

        // The unit's checking slice (kb/Work PB2296): its EC-EXTERNAL enablement facts (ISO §2023:14.8.4.1), its
        // EC-PROGRAM-ARG-MISMATCH header fold (§2023:14.9.4.4 GR3d), the group-level Describe and EC-BOUND-ODO gates and its
        // automatic propagation (§2023:7.3.21.4 GR1/GR3), folded after its data phases and before its procedure division binds.
        data.State.UnitChecking = CheckingFold.Unit(session.Turn, session.Propagate, definition);

        // The inheritance merge's second half (InheritStep.Merge; kb/Work PB2296): the formals' omitted-argument guards,
        // the GLOBAL bridges and the drop of an inherited constant a nearer data-name hides. A container's GLOBAL FD needs
        // no merge into the own file-names: every file-name lookup reads the unit's own files first and its containers' GLOBAL
        // ones after (SymbolTable's file lookup), and the child's bound verbs hold the SHARED FileModel, so the owner's
        // one-time PROG::FILE qualification keys them to the owner's connector.
        InheritStep.Merge(unit, SourceElementKindOf(unit), session.Turn, session.Binders, session.Edition.DialectLevel);
    }

    /// <summary>ALWAYS-ON (P6 Step 6): assert <paramref name="pass"/>'s declared prerequisite phase has been
    /// PRODUCED on every binder of the group before it runs (a per-pass integer compare per binder — immaterial;
    /// was Debug-only until CI's Release leg exposed the divergence, DEVLOG 774).</summary>
    private static void RequireAll(GroupBindContext ctx, GroupBindPass pass)
    {
        foreach (var d in ctx.AllBinders()) d.State.Require(pass.Requires, pass.Name);
    }

    /// <summary>The <c>ProcedureBinding</c> GROUP pass body (P6 Step 3 — <c>BindPipeline.GroupTail</c>, Requires
    /// <c>FileRecordImageLeavesMarked</c>, Produces <c>ProcedureBound</c>): bind every unit's PROCEDURE DIVISION against the
    /// group's REPOSITORY tables (<see cref="BindSession.Repository"/>, built by <see cref="Bind"/> before the
    /// class bodies).</summary>
    internal static void BindProcedures(GroupBindContext ctx)
    {
        foreach (var unit in ctx.Units) BindUnitProcedure(unit, ctx.Session, ctx.Units);
    }

    /// <summary>Build the group's REPOSITORY specifier resolver (§2023:12.3.8.4 GR10 / GR11 — <see cref="RepositoryResolver"/>
    /// over <see cref="GroupRepositoryProvider"/> and <see cref="MetadataRepositoryProvider"/>, in that search order) —
    /// once, between the DATA phase and the first procedure body.</summary>
    private static RepositoryResolver BuildRepositoryResolver(IReadOnlyList<BoundUnit> units,
                                                              IReadOnlyList<OoClassUnit> classes, BindSession session)
    {
        // BEFORE the repository is read (kb/Work PB660): a compilation group that DEFINES one name twice
        // is nonconforming source, and the search silently keeps the first definition and drops the
        // second — the shape §2023:8.3.2.2 exists to forbid.
        CheckDefinitionNameUniqueness(units, classes, session.OoClasses, session.Sources, session.Edition, session.Binders);
        // The group tier's function units by word (§2023:8.4.6.7), the symbol table's (docs/rearchitecture/DESIGN-listing.md
        // section 6.7.1, "Step 6b, remainder slice 5"): the same-word screen and the repository's word search both ask it.
        var unitNames = new FunctionUnitNames(units);
        CheckFunctionUnits(units, unitNames, session.Sources, session.Edition, session.Binders);
        // kb/Work PB237 / PB894 / PB989 — the compilation group's program and function units, the search space
        // §2023:12.3.8.4 GR10 / GR11 a) and b) name. Built once; each source element searches it AS OF ITS OWN POSITION.
        // c) is the external repository's (kb/Work PB2103): it reads nothing until a specifier the group cannot answer.
        return new RepositoryResolver(new GroupRepositoryProvider(units, unitNames, session.Binders), session.External);
    }

    /// <summary>⛔ Give every restricted program- or function-pointer in the group its two restrictions — the prototype its
    /// TO phrase names (<see cref="DataBinder.ResolveRestrictedPrototypes"/>; the identity rules read its externalized
    /// name) and what it may contain, the identity of that prototype's signature (kb/Work PB2464; ISO §2023:13.18.60.4 GR25 /
    /// GR26; <see cref="PrototypeSignatures.StampContentRestrictions"/>) — once the REPOSITORY tables exist and BEFORE any
    /// signature is compared, any body binds or any description is built (the §2023:10.6.2 SR2 / SR3 prototype pairs and the
    /// §2023:9.3.8.2.3 method conformance checks run after it, kb/Work PB2495: before it, a TO phrase is the word as written,
    /// not the externalized name of the prototype it names). It covers EVERY forest that declares one — each program
    /// unit's, each class's OBJECT and FACTORY forests and each interface's prototype formals — through the same
    /// per-forest tables the procedure binders read, so that two items compared by the typed comparator or by a universal
    /// INVOKE's descriptions are never one resolved and one not.
    /// <para>TWO passes over the forests: the first attaches each pointer's resolved prototype, the second stamps what it
    /// may contain. A signature's identity describes its formals, and a formal that is itself a restricted pointer is
    /// described by the externalized name of the prototype IT names (kb/Work PB4491) — which may be declared in a forest
    /// later in the group, so every forest is resolved before any is stamped.</para></summary>
    private static void ResolvePointerRestrictions(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes,
        IReadOnlyList<KeyValuePair<OoInterfaceSymbol, DataBinder>> interfaces, BindSession session)
    {
        var repository = session.Repository;
        var forests = new List<(DataBinder Data, BoundUnit? Unit, int Position)>();
        foreach (var unit in units) forests.Add((session.Binders.Of(unit).Data, unit, unit.SourcePosition));
        foreach (var cls in classes)
        {
            int position = session.Sources.Of(cls.Symbol).Start.StartIndex;   // the position OoDriver.BindClassBody searches the group at
            forests.Add((session.Binders.ObjectOf(cls).Data, null, position));
            forests.Add((session.Binders.FactoryOf(cls).Data, null, position));
        }
        foreach (var (iface, data) in interfaces) forests.Add((data, null, session.Sources.Of(iface).Start.StartIndex));
        foreach (var (data, unit, position) in forests)
        {
            RepositoryPrototypeBinder.ResolvePrograms(data, unit, repository, position, session.Binders);
            RepositoryPrototypeBinder.ResolveFunctions(data, unit, repository, position, session.Binders);
            data.ResolveRestrictedPrototypes();
        }
        PrototypeSignatures.StampContentRestrictions(forests.SelectMany(f => f.Data.RestrictedPrototypePointers()));
    }

    /// <summary>The PROCEDURE half of unit binding (phase 2): every unit's DATA is already bound
    /// (<see cref="BindUnitData"/>) and the group's <see cref="RepositoryResolver"/> is built, so a
    /// <c>FUNCTION user-name(args)</c> reference resolves its callee's RETURNING/USING descriptions from the
    /// definition or prototype §2023:12.3.8.4 GR11 a) / b) selects as of this unit's position (§2023:8.4.3.2.4 GR1).</summary>
    private static void BindUnitProcedure(BoundUnit unit, BindSession session, IReadOnlyList<BoundUnit> group)
    {
        var data = session.Binders.Of(unit).Data;
        // The unit's user-defined functions (§2023:12.3.8.4 GR11, plus §2023:8.4.6.6's containing function definition: inside a
        // function definition its OWN name is a referable function-prototype-name, and §2023:12.3.8.3 SR11 makes a present
        // self-entry a no-op), the symbol table's (DESIGN-listing.md section 6.7.1, step 6b slice 7).
        RepositoryPrototypeBinder.ResolveFunctions(data, unit, session.Repository, unit.SourcePosition, session.Binders);
        var binder = new StatementBinder(data)
        {
            OoClasses = session.OoClasses,
            // ISO §2023:14.2.2 SR10's enumeration of the five source elements that may carry a Format-1/2 procedure
            // division — the input to every EXIT / GOBACK placement rule (kb/Work PB403), and the one "am I a function?"
            // answer of the procedure binders.
            UnitKind = SourceElementKindOf(unit),
            // §2023:15.65.3 argument rule 1 — MODULE-NAME NESTED requires a contained program.
            InNestedProgram = unit.Parent is not null,
            // §1985:VII.4.6.4 GR1 — the declaratives of the separately compiled program, a containing program's included, are applicable here (kb/Work PB5076).
            ContainerUses = unit.Parent is null ? null : () => ContainerUsesOf(unit),
            // kb/Work PB131 — the AS NESTED callee set (§2023:14.9.4.3 SR15): the caller's directly-contained
            // children, plus every COMMON program contained in a (transitive) ancestor — the §2023:10.7.2
            // visibility the runtime ResolveVisible applies, computed statically so GR9's formal-mode
            // lookup and SR15's scope check both happen at BIND time.
            NestedCallables = NestedCallablesOf(unit, session.Binders),
            ProgramsInScope = ProgramsInScopeOf(unit, group, session),
            UnitRecursive = unit.Recursive,   // §2023:14.9.7.3 SR1 / §2023:14.9.36.3 SR1 (kb/Work PB137)
        };
        // kb/Work PB237 — the unit's visible program prototypes (§2023:12.3.8.2 specifiers resolved through §2023:12.3.8.4 GR10, plus
        // §2023:8.4.6.8's containing-program spelling), the symbol table's (DESIGN-listing.md section 6.7.1, step 6b slice 6).
        RepositoryPrototypeBinder.ResolvePrograms(data, unit, session.Repository, unit.SourcePosition, session.Binders);
        binder.ConfigureEc(session.Turn, session.DirectiveSites, unit.Name);   // the EC bind context (TURN fold + directive sites + §2023:15.30 location element)
        unit.Bound = binder.Bind(session.Sources.Of(unit));
        // The unit as a source element (kb/Work PB6388), keyed by its IDENTIFICATION DIVISION: the one node a contained program
        // shares with the synthetic unit context its binder is built over (Reparent adopts the children).
        if (session.Sources.Of(unit).identificationDivision() is { } identification)
            data.State.ResolvedOperands.RecordElement(identification, new ProcedureElement(data.Symbols.Files,
                data.State.Configuration, data.State.Configuration.Options, unit.Bound.Declaratives ?? []));
        // The boundary-copied GROUP formals + RETURNING item are registered whole-group-referenced (so StorageFormPass
        // flips their numeric-DISPLAY leaves to image storage, and the formal's FromImage/AsImage round trip
        // type-checks — ISO §2023:14.2.3 GR8 / §2023:14.9.25.4 MOVE GR4) by the post-bind UsageCollectionPass, from data.Linkage.Formals
        // + data.Linkage.Returning. The pre-flip early-resolve of every formal existed ONLY for that side effect (which
        // ReferenceResolver no longer performs) — deleted, PHASE-05 Step 5.
    }

    /// <summary>⛔ THE PROGRAMS A LITERAL PROGRAM-NAME OF <paramref name="caller"/> REACHES, at bind time, by their externalized names: the scope of
    /// a program-name for the CALL and CANCEL statements (§2023:8.4.6.3 SR1, SR2, SR3), as <c>ProgramTable.ResolveVisible</c> applies it at run
    /// time, in its order and with its COMMON exception (<see cref="WiseOwl.Cobol.Runtime.ProgramNameScope"/>): (1) a program directly contained
    /// in the caller, (2) the caller itself when RECURSIVE, (3) a COMMON program contained in a container of the caller, the nearest container
    /// first, (4) an OUTERMOST program of the compilation group, which any source element of the run unit may reference (SR3). The name is the
    /// externalized name (<see cref="BoundUnit.ExternalizedName"/>), which a literal names and which is the program-name for a contained program
    /// (§2023:11.10.3 SR2). A name the group does not define is absent: the call reaches a program compiled elsewhere. A function is no program
    /// (§2023:8.4.6.3). A null <paramref name="caller"/> is a method or factory method of a class definition, which contains no program and is
    /// contained in none, so arm 4 alone reaches (kb/Work PB5963).</summary>
    private static Dictionary<ExternalizedProgramName, BoundUnit> ProgramsVisibleFrom(BoundUnit? caller, IReadOnlyList<BoundUnit> group)
    {
        var visible = new Dictionary<ExternalizedProgramName, BoundUnit>();
        foreach (var unit in group)
        {
            var name = new ExternalizedProgramName(unit.ExternalizedName);
            if (!visible.ContainsKey(name) && ProgramVisibleFrom(caller, name, group) is { } reached) visible.Add(name, reached);
        }
        return visible;
    }

    /// <summary>The program <paramref name="name"/> reaches from <paramref name="caller"/> (<see cref="ProgramsVisibleFrom"/>'s one question).</summary>
    private static BoundUnit? ProgramVisibleFrom(BoundUnit? caller, ExternalizedProgramName name, IReadOnlyList<BoundUnit> group)
    {
        bool Named(BoundUnit u) => !u.IsFunction && !u.IsPrototype && new ExternalizedProgramName(u.ExternalizedName).Equals(name);
        return (caller is null ? null : WiseOwl.Cobol.Runtime.ProgramNameScope.FirstVisible(caller, (u, _) => Named(u), u => u.Children,
                u => u.Parent, u => u.Recursive, u => u.Common))
            ?? group.FirstOrDefault(u => u.Parent is null && Named(u));   // arm 4: an outermost program of the compilation group
    }

    /// <summary>⛔ THE <see cref="StatementBinder.ProgramsInScope"/> OF EVERY STATEMENT BINDER, whatever source element it binds (kb/Work PB5963:
    /// the class-body and factory binders were built without it, so a method's CALL of a program of the run unit was listed as an EXTERNAL
    /// program): the programs a CALL or CANCEL literal of <paramref name="caller"/> reaches (<see cref="ProgramsVisibleFrom"/>; null
    /// <paramref name="caller"/> for a method), and null unless the listing records references (DESIGN-listing.md section 9).</summary>
    internal static IReadOnlyDictionary<ExternalizedProgramName, BoundUnit>? ProgramsInScopeOf(BoundUnit? caller,
        IReadOnlyList<BoundUnit> group, BindSession session) =>
        session.Edition.RecordsReferences ? ProgramsVisibleFrom(caller, group) : null;

    /// <summary>Classify a bound unit as one of ISO §2023:14.2.2 SR10's source elements (kb/Work PB403). The two unit
    /// facts the classification needs — FUNCTION-ID vs PROGRAM-ID, and the <c>IS PROTOTYPE</c> tail — are already
    /// carried by <see cref="BoundUnit"/>; a method definition is NOT classified here, because a method's
    /// statements bind on its CLASS unit's binder under an entered method scope (<c>BinderContext.SourceElement</c>).
    /// <para>A FUNCTION prototype's procedure division is BOUND by this compiler — the §2023:10.1 general format
    /// admits one and the parser accepts its paragraphs, measured: a prototype carrying <c>EXIT PROGRAM</c>
    /// reaches <c>BindExit</c> (and is refused there by §2023:10.6.2 SR4f) — COBOL2272 — before any placement
    /// rule matters). A PROGRAM prototype classifies the same way since kb/Work PB894 made §2023:11.10.2 Format 2
    /// writable and <c>MakeUnit</c> read <c>IsPrototype</c> off the shared <c>prototypePhrase</c>.</para></summary>
    private static SourceElementKind SourceElementKindOf(BoundUnit unit) => unit.IsFunction
        ? (unit.IsPrototype ? SourceElementKind.FunctionPrototype : SourceElementKind.FunctionDefinition)
        : (unit.IsPrototype ? SourceElementKind.ProgramPrototype : SourceElementKind.Program);

    /// <summary>The AS NESTED callee table for one caller (kb/Work PB131; §2023:14.9.4.3 SR15 + §2023:10.7.2):
    /// name → the callee's bound PD-header SIGNATURE. Directly-contained children first; a COMMON program
    /// contained in an ancestor is visible too (nearest wins on a name clash, matching §2023:10.7.2's scope) — EXCEPT from
    /// within that common program's own subtree unless it is RECURSIVE (§2023:8.4.6.3 SR2; kb/Work PB1460), the exception
    /// the run-time resolver applies through the same <see cref="WiseOwl.Cobol.Runtime.ProgramNameScope"/>.
    /// <para>The key is the child's program-name, and that IS its externalized name: §2023:11.10.3 SR2 ("Literal-1 shall not
    /// be specified in a program that is contained within another program", COBOL1795) means no contained program
    /// has an AS literal, so the run-time <c>ProgramTable</c>'s match on the externalized name finds the unit this
    /// table was keyed on (kb/Work PB1756 — no spelling pair exists that could disagree).</para>
    /// <para>The signature carries the RETURNING item as well as the formals (kb/Work PB204): §2023:14.9.4.3 SR25
    /// makes §2023:14.8.3, Returning items apply to a Format-2 CALL exactly as §2023:14.8.2 applies to its arguments, and
    /// with AS NESTED both halves of that pair are statically known. Carrying only the formals is what left the
    /// RETURNING half unchecked — the same shape as <c>UserFunctionSignature</c>, which has carried both since
    /// it was written.</para></summary>
    private static Dictionary<ExternalizedProgramName, CalleeSignature> NestedCallablesOf(BoundUnit unit, ElementBinders binders)
    {
        // Arms 1 and 3 of the one scope rule, every candidate in its order (the first of a name wins); AS NESTED does not reach the
        // caller itself (arm 2).
        var map = new Dictionary<ExternalizedProgramName, CalleeSignature>();
        WiseOwl.Cobol.Runtime.ProgramNameScope.FirstVisible(unit, (c, arm) =>
        {
            if (arm is not WiseOwl.Cobol.Runtime.ProgramNameArm.RecursiveSelf) map.TryAdd(new(c.Name), binders.SignatureOf(c));
            return false;
        }, u => u.Children, u => u.Parent, u => u.Recursive, u => u.Common);
        return map;
    }

    // ── The program-prototype registry (kb/Work PB237; ISO §2023:12.3.8.2 program-specifier → §2023:12.3.8.4 GR10) ──────
    // The PROGRAM twin of the function resolution below: GR10 a)/b)/c) has the identical shape to GR11 a)/b)/c), so
    // both are answered by the ONE search GroupRepositoryProvider.Find, built at the same point for the same reason — every
    // unit's DATA has bound, so a callee's PD-header signature is a fact — and run as of the referencing element's
    // position, because a) and GR11 a) say "specified PREVIOUSLY" (kb/Work PB989).

    /// <summary>⛔ THE ONE UNIQUENESS CHECK OVER A COMPILATION GROUP'S DEFINITION NAMES (kb/Work PB660), in
    /// the two scopes the standard gives them.
    /// <list type="number">
    /// <item><b>The EXTERNALIZED scope — the whole group</b> (§2023:8.3.2.2, COBOL2213). Its list item 1
    /// externalizes "program-names of OUTERMOST programs … and user-function-names", and the clause then states
    /// the rule twice over that one population: a CROSS-KIND pair is refused by <i>"all instances of a given
    /// name that is externalized to the operating environment shall identify the same kind of entity or
    /// item"</i>, and a SAME-KIND pair by <i>"when two or more source elements identify something with the same
    /// externalized name, they refer to the same instance"</i> — two distinct definitions cannot be ONE
    /// instance. Programs and functions are therefore ONE namespace here, not two, which is why this replaced
    /// the function-only duplicate report that used to live in <see cref="CheckFunctionUnits"/>.</item>
    /// <item><b>The CONTAINED scope — one outermost program</b> (§2023:8.4.6.3, COBOL2214): <i>"The names
    /// assigned to programs that are contained directly or indirectly within the same outermost program shall
    /// be unique within that outermost program."</i> A containee's name is not externalized at all, so its
    /// scope is its outermost program and two different outermost programs may each contain an <c>X</c>.</item>
    /// </list>
    /// <para>MEASURED BEFORE WRITING, because the note claimed the contained half was already enforced:
    /// NEITHER half was. Two outermost <c>PROGRAM-ID. P3DND.</c> definitions compiled and ran the SECOND; the
    /// same pair under one <c>AS "P3DUPX"</c> ran the FIRST; two same-named CONTAINED programs ran the first;
    /// and a program and a function sharing one name both registered and both ran. The registrar emitted
    /// <c>ProgramRegistry.Register("P3DND", …)</c> twice under one path — order-dependent, and silent.</para>
    /// <para>PROTOTYPES ARE EXCLUDED BY THE RULE, NOT FOR CONVENIENCE. §2023:10.6.2 says so twice, once per kind:
    /// SR2 — <i>"If a compilation group contains both a program definition and a program prototype definition
    /// with the same externalized name, the signatures of these two compilation units shall be the same"</i> —
    /// and SR3, the function twin. A prototype sharing a definition's externalized name is the shape the
    /// standard legislates FOR, and §2023:12.3.8.4 GR10a is what consumes it.</para></summary>
    private static void CheckDefinitionNameUniqueness(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes,
                                                      OoClassTable oo, SourceMap sources, EditionContext edition, ElementBinders binders)
    {
        // (1) The group-wide EXTERNALIZED namespace. Its population is §2023:8.3.2.2's list items 1 AND 2 as far as
        //     this compiler models them: outermost program definitions, function definitions, object-class
        //     definitions and interface definitions (item 1), and the EXTERNAL data items, records and file
        //     connectors of every source element (item 2, kb/Work PB1404). A FUNCTION-ID unit is never
        //     contained, so one containment test covers both unit kinds; a class/interface definition is never a
        //     unit at all, which is why it arrives from the OO table (and is why a CLASS-ID sharing a PROGRAM-ID's
        //     externalized name used to compile clean — each namespace policed only ITSELF; the EXTERNAL items
        //     were the same hole, one list further down the same clause).
        var externalized =
            new Dictionary<string, (string Kind, string Spelling)>(WiseOwl.Cobol.Runtime.ExternalizedNames.Comparer);
        foreach (var (kind, spelling, name, at, shared) in ExternalizedDefinitions(units, classes, oo, sources, binders))
        {
            if (externalized.TryGetValue(name, out var first))
            {
                // §2023:8.4.6.4 states its OWN compilation-group uniqueness for object-class-names and
                // interface-names, and the group tier enforces it on the declared WORD where it declares the second
                // (COBOL0820, OoDefinitionNameNotUnique) and admits only the first: oo.Classes and oo.Interfaces hold one
                // definition per word, so no pair this check sees was reported there. Two class definitions whose words
                // DIFFER and whose AS literals coincide are §2023:8.3.2.2's business alone (kb/Work PB5932, listing step
                // 6b-r5 review round 1: the skip of a same-word pair that stood here could not be reached).
                // Two EXTERNAL items of ONE kind under one name are the SAME INSTANCE — that sharing is what the
                // EXTERNAL clause is for ("they refer to the same instance"), and whether their descriptions agree is
                // §2023:13.18.22.4 / EC-EXTERNAL-*'s question. Only a pair of DIFFERENT kinds conflicts.
                if (shared && first.Kind == kind) continue;
                using var _ = edition.At(at);
                string why = first.Kind == kind
                    ? $"two {kind} definitions cannot be one instance ("
                      + edition.Edition.Cite("§1985:X.1.3.8.1: \"when two programs in a run unit are identically named, at least one of "
                          + "those two programs must be directly or indirectly contained within another separately compiled program "
                          + "which does not contain the other\"",
                          "§2023:8.3.2.2: \"when two or more source elements identify something with the same externalized name, "
                          + "they refer to the same instance\"") + ")"
                    : $"{Noun(kind)} and {Noun(first.Kind)} are not the same kind of entity or item ("
                      + edition.Edition.Cite("§1985:IV.4.2.2.1.1: \"All user-defined words, except segment-numbers and level-numbers, "
                          + "can belong to one and only one of these disjoint sets\"",
                          "§2023:8.3.2.2: \"all instances of a given name that is externalized to the operating "
                          + "environment shall identify the same kind of entity or item\"") + ")";
                edition.Error(DiagnosticCatalog.DuplicateExternalizedDefinition,
                    $"{spelling} and {first.Spelling} both externalize the name "
                    + $"'{name}' in this compilation group — {why}");
                continue;   // the FIRST stays the survivor, so one duplicated name reports exactly once
            }
            externalized[name] = (kind, spelling);
        }

        // (2) The per-OUTERMOST-PROGRAM contained namespace (§2023:8.4.6.3). "Directly or indirectly", so the
        //     walk is each outermost program's whole containment subtree, flattened onto ONE set per root.
        foreach (var root in units)
        {
            if (root.Parent is not null || root.IsFunction) continue;
            var contained = new Dictionary<string, BoundUnit>(WiseOwl.Cobol.Runtime.ExternalizedNames.Comparer);
            foreach (var c in Containees(root))
                if (!contained.TryAdd(c.Name, c))
                {
                    using var _ = edition.At(sources.NameOf(c));
                    edition.Error(DiagnosticCatalog.DuplicateContainedProgramName,
                        $"program '{c.Name}' contained in '{root.Name}' repeats the name of another program "
                        + $"contained in '{root.Name}' — "
                        + edition.Edition.Cite(
                            "when two programs in a run unit are identically named, at least one of them must be directly or indirectly "
                            + "contained within another separately compiled program which does not contain the other (§1985:X.1.3.8.1)",
                            "the names assigned to programs that are contained directly or indirectly within the same outermost program "
                            + "shall be unique within that outermost program (ISO §2023:8.4.6.3)"));
                }
        }

        // Every program contained directly or indirectly in `root` — §2023:8.4.6.3's own scope words.
        static IEnumerable<BoundUnit> Containees(BoundUnit root)
        {
            foreach (var child in root.Children)
            {
                yield return child;
                foreach (var g in Containees(child)) yield return g;
            }
        }

        // §2023:8.3.2.2's list item 1, as this compiler models it — ONE sequence, so a definition kind cannot be
        // policed by its own namespace and by nothing else. Each element carries the KIND (for the two
        // messages), the SPELLING shown to the user, the EXTERNALIZED name that is the key, and where to
        // report. The list's remaining members are not definitions in a compilation group: method-names and
        // property-names are the two §2023:8.3.2.2 EXEMPTS from the same-instance sentence by name, and a
        // function-prototype-name / program-prototype-name names a definition elsewhere (§2023:12.3.8.4 GR10).
        static IEnumerable<(string Kind, string Spelling, string Name, DiagnosticCursor At, bool Shared)>
            ExternalizedDefinitions(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, OoClassTable oo, SourceMap sources,
                ElementBinders binders)
        {
            foreach (var u in units)
            {
                if (u.IsPrototype || u.Parent is not null) continue;
                string kind = u.IsFunction ? "FUNCTION-ID" : "PROGRAM-ID";
                yield return (kind, Spell(kind, u.Name, u.ExternalizedName), u.ExternalizedName,
                              CursorOf(sources.NameOf(u)), false);
            }
            foreach (var c in oo.Classes)
                yield return ("CLASS-ID", Spell("CLASS-ID", c.Name, c.ExternalizedName),
                              c.ExternalizedName, CursorOf(sources.Of(c)), false);
            foreach (var i in oo.Interfaces)
                yield return ("INTERFACE-ID", Spell("INTERFACE-ID", i.Name, i.ExternalizedName),
                              i.ExternalizedName, CursorOf(sources.Of(i)), false);
            // §2023:8.3.2.2 list item 2 — the EXTERNAL data items, records and files of EVERY source element: a
            // contained program's and a class's (object and factory halves) included, since the clause names the
            // item, not the unit that holds it (kb/Work PB1404). ONE producer per source element
            // (LinkageBinder.ExternalizedSubjects), the same one its own §2023:13.18.22.3 SR2 screen reads.
            foreach (var data in units.Where(u => !u.IsPrototype).Select(u => binders.Of(u).Data)
                         .Concat(classes.SelectMany(cu => new[] { binders.ObjectOf(cu).Data, binders.FactoryOf(cu).Data })))
                foreach (var s in data.Linkage.ExternalizedSubjects())
                    yield return (s.Kind == ExternalizedSubjectKind.File ? "EXTERNAL file" : "EXTERNAL data item",
                                  $"EXTERNAL {s.Spelling}", s.Name, s.At, true);
        }

        // A parse node's first token as a diagnostic position (an unset cursor leaves the current one standing).
        static DiagnosticCursor CursorOf(ParserRuleContext? ctx) => ExpansionToken.CursorOf(ctx?.Start);

        // How a KIND reads in the cross-kind sentence: a definition of the unit kinds, or the EXTERNAL item itself.
        static string Noun(string kind) => kind.StartsWith("EXTERNAL", StringComparison.Ordinal) ? $"an {kind}" : $"a {kind} definition";

        // How a definition is named back to the user: the DECLARED word, plus the AS literal whenever one gave
        // the externalized name a different spelling (§2023:11.10.4 GR1 / §2023:11.5.4 GR1 / §2023:11.3.4 GR1 /
        // §2023:11.6.4 GR1) — without it a clash between two different words reads as a message about one word
        // written twice.
        static string Spell(string kind, string name, string externalized) =>
            string.Equals(name, externalized, StringComparison.Ordinal)
                ? $"{kind} '{name}'"
                : $"{kind} '{name}' AS \"{externalized}\"";
    }

    /// <summary>§2023:10.6.2 SR2 and SR3 — the SAME sentence written once per kind: "If a compilation group contains
    /// both a program definition and a program prototype definition with the same externalized name, the
    /// signatures of these two compilation units shall be the same" (SR2), and its function twin (SR3). ONE check
    /// for both, over the ONE signature comparison (<see cref="PrototypeSignatures.Same"/> — mode, OPTIONAL and
    /// §2023:14.8.2's description per formal, and the returning item). kb/Work PB894: SR2 had no check at all (a
    /// program prototype could not be written), and SR3's was an argument-COUNT comparison keyed on the
    /// declared word rather than the externalized name the rule names.</summary>
    private static void CheckPrototypeSignaturePairs(IReadOnlyList<BoundUnit> units, SourceMap sources, EditionContext edition,
        ElementBinders binders)
    {
        foreach (var proto in units)
        {
            if (!proto.IsPrototype) continue;
            var definition = units.FirstOrDefault(d => d is { IsPrototype: false, Parent: null }
                && d.IsFunction == proto.IsFunction && WiseOwl.Cobol.Runtime.ExternalizedNames.Same(d.ExternalizedName, proto.ExternalizedName));
            if (definition is null
                || PrototypeSignatures.Same(binders.SignatureOf(proto), binders.SignatureOf(definition)))
                continue;
            string kind = proto.IsFunction ? "function" : "program";
            using var _ = edition.At(sources.NameOf(proto));
            edition.Error(DiagnosticCatalog.PrototypeDefinitionSignatureMismatch,
                $"{kind} prototype '{proto.Name}' and the {kind} definition '{definition.Name}' share the "
                + $"externalized name \"{proto.ExternalizedName}\" but not a signature — the USING formals (count, "
                + "BY REFERENCE / BY VALUE, OPTIONAL, description — a group's subordinate entries included) or the "
                + "RETURNING item differ; the signatures of these two compilation units shall be the same (ISO "
                + $"§2023:10.6.2 {(proto.IsFunction ? "SR3" : "SR2")}; §2023:13.7.3 SR2)");
        }

    }

    /// <summary>⛔ THE ONE "CONTAINING DEFINITION" SET of the two prototype-name scope rules (kb/Work PB3121): ISO
    /// §2023:8.4.6.6 admits "the user-function-name of the containing function definition" and §2023:8.4.6.8 "the program-name of
    /// a containing program definition" with no REPOSITORY entry. The two are the same sentence over two namespaces,
    /// and in §2023:8.4.6.6 "the containing function definition" can only be the element's OWN definition (a function
    /// definition contains no other source unit — §2023:10.2 gives nested programs to "a program definition for an
    /// outermost program" alone), so "containing" names the definition the reference is written in and every one
    /// enclosing it: <paramref name="unit"/> itself, then each program that contains it. All of them are of
    /// <paramref name="unit"/>'s own kind. A class forest (<paramref name="unit"/> null) has none: a class is
    /// neither definition kind. The program registry (<see cref="RepositoryPrototypeBinder.ResolvePrograms"/>), the function registry's
    /// self entry (<see cref="RepositoryPrototypeBinder.ResolveFunctions"/>) and the DATA-phase TO-phrase screen
    /// (<see cref="PrototypeNames.DeclaresPrototypeName"/>, declared from here) all read THIS set, so "is this name in
    /// scope" has one answer in every phase — they used to disagree in both directions: the screen admitted the
    /// element's own program-name, which the registry registered only under a written specifier, and refused a
    /// containing program's, which the registry always held.</summary>
    internal static IEnumerable<BoundUnit> ContainingDefinitions(BoundUnit? unit)
    {
        for (var u = unit; u is not null; u = u.Parent) yield return u;
    }

    /// <summary>The USE declaratives of the programs that contain <paramref name="unit"/> that a statement of
    /// <paramref name="unit"/> can select, nearest first: only those written with the GLOBAL phrase (§1985:X.5.5.4 GR1 b:
    /// "The declarative in which the GLOBAL phrase is specified and which is within the program directly containing the
    /// program which was last examined for a qualifying declarative", applied outward by GR1 c; the run time's outward walk
    /// selects the same set, <c>UseTierEmitter.EmitScopeTiers</c>' globalOnly). A container's declarative without GLOBAL is
    /// never executed for a contained program's statement, so it is not applicable to it. A container binds before the
    /// programs it contains, so its declaratives are known when a statement of <paramref name="unit"/> asks (kb/Work PB5076).</summary>
    private static IEnumerable<BoundDeclarative> ContainerUsesOf(BoundUnit unit)
    {
        for (var u = unit.Parent; u is not null; u = u.Parent)
            foreach (var d in u.Bound?.Declaratives ?? [])
                if (d.Global)
                    yield return d;
    }

    /// <summary>The per-unit screens of the group's FUNCTION-ID units, run once before any source element searches the
    /// group (<see cref="GroupRepositoryProvider"/> is the search; the table this method used to build is its
    /// <see cref="GroupRepositoryProvider.FunctionsVisibleAt"/>). The §2023:14.2 procedure-division-header rule "The RETURNING phrase
    /// shall be specified in a function definition" (:23666) is checked HERE, once per unit — even an uncalled
    /// function without RETURNING is ill-formed — and so is the same-word duplicate (COBOL1508).</summary>
    private static void CheckFunctionUnits(IReadOnlyList<BoundUnit> units, FunctionUnitNames unitNames, SourceMap sources,
        EditionContext edition, ElementBinders binders)
    {
        // The group's FUNCTION-ID units by name are DEFINITIONS (a real body) and PROTOTYPES (signature-only, §2023:11.5
        // Format 2), each kind compared only with its own (FunctionUnitNames.EarlierOfSameWord). A prototype precedes all
        // other units (§2023:10.6.2 SR1), so comparing across the kinds would false-report the FOLLOWING same-name definition as
        // a duplicate (1508).
        foreach (var u in units)
        {
            if (!u.IsFunction) continue;
            using var functionAt = edition.At(sources.NameOf(u));   // the FUNCTION-ID word: a group-level pass has no walker cursor (kb/Work PB2034)
            if (binders.Of(u).Data.Linkage.Returning is null)
                edition.Error(DiagnosticCatalog.FunctionIdReturningRequired,
                    $"FUNCTION-ID '{u.Name}': the RETURNING phrase shall be specified in a function {(u.IsPrototype ? "prototype" : "definition")} "
                    + "(ISO §2023:14.2, procedure division header) — the function cannot deliver a result without it");
            // The duplicate report moved (kb/Work PB660). It used to key on the WORD and cite §2023:8.4.6.6,
            // which is the scope of function-prototype-NAMES and says nothing about uniqueness — a real
            // clause answering a different question. Two function DEFINITIONS collide because they
            // externalize one name (§2023:8.3.2.2), the same sentence two outermost PROGRAM definitions
            // collide under, so ONE check reports both: CheckDefinitionNameUniqueness, run before this.
            // COBOL1508 survives for the clash §2023:8.4.6.7 does own — a REPOSITORY `FUNCTION word` entry
            // names the user-function-NAME, so two definitions sharing a word are ambiguous even when
            // their AS literals differ — and for PROTOTYPE units, which the externalized check excludes
            // (§2023:10.6.2 SR3 pairs a function prototype with a same-name definition on purpose).
            if (unitNames.EarlierOfSameWord(u) is { } firstSameWord)
            {
                if (u.IsPrototype || !WiseOwl.Cobol.Runtime.ExternalizedNames.Same(u.ExternalizedName, firstSameWord.ExternalizedName))
                    edition.Error(DiagnosticCatalog.FunctionIdDuplicated,
                        $"duplicate FUNCTION-ID '{u.Name}' in the compilation group — two function "
                        + $"{(u.IsPrototype ? "prototypes" : "definitions")} share one user-function-name, which "
                        + "a REPOSITORY paragraph entry can no longer name unambiguously (ISO §2023:8.4.6.7: \"A "
                        + "user-function-name may be referenced in the REPOSITORY paragraph of any source element "
                        + "that follows that function definition within the compilation group\")");
            }
        }
    }

    /// <summary>Qualify a class's OBJECT/FACTORY file connectors into the run-unit registry namespace (M2-OO-1i —
    /// the OO analogue of the per-program qualification in <see cref="Bind"/>). Both halves key a file
    /// per OBJECT (§2023:9.3.9: a subclass's factory object has its own copy of the inherited file definitions, as an
    /// instance object does): a class-qualified BASE key — <c>Class::INST::name</c> / <c>Class::FACT::name</c>, where
    /// <c>Class</c> is the class's run-unit root (<see cref="OoClassSymbol.RunUnitKey"/>: its EXTERNALIZED name,
    /// §2023:8.3.2.2 2), never the declared C# name — kb/Work PB2920) — plus a minted per-object <c>__fkey</c> field
    /// (inc 4; the FACTORY half, PB1086). An EXTERNAL class file keys by its run-unit
    /// external name (§2023:13.18.22.4 GR4a — one connector shared by every describer, inc 5). Name
    /// resolution is done (bound nodes hold FileModel references), so this is a pure rename. (Relocated from the
    /// emitter, P6 Step 5 — a Bind-phase FileModel mutation.)</summary>
    private static void QualifyClassFiles(OoClassUnit cls)
    {
        // OBJECT (instance) files: one connector per object (§2023:9.3.1). A non-EXTERNAL file keeps a class-qualified
        // BASE key (the seed MintInstanceKey suffixes with a per-object #N) and a minted-key FIELD; an EXTERNAL
        // instance file keys by its run-unit external name like any describer (§2023:13.18.22.4 GR4a — inc 5).
        foreach (var f in cls.Data.Files.Declared)
            if (f is { IsExternal: true, ExternalName: { } ext })
                f.CobolName = NamingConvention.ExternalFileBand + ext;
            else if (f.IsSortMerge)
                // An SD is NOT a host connector — its store is the name-keyed in-memory CobolSort (§2023:13.4.6), and
                // OoEmitFileMembers / EmitFileRegistration both skip SDs (host = !IsSortMerge). So it must keep a
                // STATIC key (no InstanceKeyField), or FileKeyExpr would emit an undeclared this.__fkey_X for a
                // SORT/MERGE/RELEASE/RETURN in a method (M2-OO-1i review). Class-qualified for cross-class uniqueness.
                f.CobolName = cls.Symbol.RunUnitKey + "::SORT::" + f.CobolName;
            else
            {
                f.InstanceKeyField = NamingConvention.InstanceFileKeyName(f.CobolName);
                f.CobolName = cls.Symbol.RunUnitKey + NamingConvention.InstanceFileBand + f.CobolName;
            }
        // FACTORY files: a factory object is an object too (§2023:9.3.14.2). §2023:9.3.9: "Each factory object has its own copy
        // of inherited data, distinct from the copy belonging to a factory object of an inherited class", and "The
        // subclass inherits all the file definitions in the same way as the data definitions". So a non-EXTERNAL
        // factory file keeps a class-qualified
        // BASE key (::FACT::) plus a minted-key FIELD, exactly as an instance file does: a subclass factory inherits
        // the base's constructor and field initializers and runs them on its OWN factory object, so its connector is
        // a second one (a static literal made it re-register, and so replace, the base factory's). An EXTERNAL factory
        // file keys by its run-unit external name; an SD keeps a STATIC key, as in the OBJECT loop above.
        foreach (var f in cls.FactoryData.Files.Declared)
            if (f is { IsExternal: true, ExternalName: { } ext })
                f.CobolName = NamingConvention.ExternalFileBand + ext;
            else if (f.IsSortMerge)
                f.CobolName = cls.Symbol.RunUnitKey + NamingConvention.FactoryFileBand + f.CobolName;
            else
            {
                f.InstanceKeyField = NamingConvention.InstanceFileKeyName(f.CobolName);
                f.CobolName = cls.Symbol.RunUnitKey + NamingConvention.FactoryFileBand + f.CobolName;
            }
    }
}
