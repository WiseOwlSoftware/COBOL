// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;

using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>
/// Builds the <see cref="BoundProgram"/> from a parsed program unit: it resolves every reference to a
/// <see cref="Place"/>, decodes every literal, and binds every expression / condition / statement into a bound node
/// exactly once (DESIGN §2). The backend then renders the bound tree — it never re-walks the parse tree.
/// </summary>
public sealed partial class StatementBinder(DataBinder data) : IStatementSite
{
    private ReferenceResolver? _refs;

    /// <summary>The PROCEDURE resolver of this binder's unit: constructed with this binder as its statement site
    /// (<see cref="IStatementSite"/>), so every reference this binder resolves can carry a function-bearing
    /// position, a reference-modified occurs-depending operand and an object property whose object no word spells.</summary>
    private ReferenceResolver Refs => _refs ??= new ReferenceResolver(data, this);

    // ── The Step-10 collaborator seam (P7; the phase doc's §Step 10 AS-BUILT PLAN): ONE BinderContext per
    //    binder instance (= per unit / class roster) and ONE instance of each verb collaborator (their
    //    counters/memos are per-unit lifetime). Lazy — the primary-ctor fields are captured, not fields, so
    //    eager initializers cannot reference them. During the incremental extraction the collaborators reach
    //    sibling collaborators directly through THIS host's accessors (e.g. host.Expr.BindExpr) — the 10t
    //    final wiring: this class is now dispatch + the mark/drain wrap protocol + the composition root. ──
    private BinderContext? _binderCtx;
    private InspectBinder? _inspectBinder;
    private EvaluateBinder? _evaluateBinder;
    private StringUnstringBinder? _stringUnstringBinder;
    private MoveBinder? _moveBinder;
    private CorrespondingBinder? _corrBinder;
    private InitializeBinder? _initializeBinder;
    private BinderContext Ctx => _binderCtx ??= new BinderContext(data, Refs);
    private InspectBinder Inspect => _inspectBinder ??= new InspectBinder(Ctx, this);
    private EvaluateBinder Evaluate => _evaluateBinder ??= new EvaluateBinder(Ctx, this);
    private StringUnstringBinder Strings => _stringUnstringBinder ??= new StringUnstringBinder(Ctx, this);
    internal MoveBinder Move => _moveBinder ??= new MoveBinder(Ctx, this, Corr);   // the FROM/INTO phrases bind through it
    private ReportWriterBinder? _rwBinder;
    internal ReportWriterBinder Rw => _rwBinder ??= new ReportWriterBinder(Ctx, this);
    private FileLockBinder? _fileLockBinder;
    private FileLockBinder FileLock => _fileLockBinder ??= new FileLockBinder(Ctx, this);
    private ValidateBinder? _validateBinder;
    private ValidateBinder Validate => _validateBinder ??= new ValidateBinder(Ctx, this);
    private MessagingBinder? _messagingBinder;
    private MessagingBinder Messaging => _messagingBinder ??= new MessagingBinder(Ctx, this);
    private CommunicationBinder? _communicationBinder;
    private CommunicationBinder Communication => _communicationBinder ??= new CommunicationBinder(Ctx, this);
    private PtrBinder? _ptrBinder;
    internal PtrBinder Ptr => _ptrBinder ??= new PtrBinder(Ctx, this);
    private AddressIdentifierBinder? _addressIdentifierBinder;
    /// <summary>The ONE binder of the §2023:8.4.3.11, §2023:8.4.3.12 and §2023:8.4.3.13 address-identifier formats, asked by
    /// every surface that takes one (SET, CALL, INVOKE, a relation, EVALUATE, a function argument).</summary>
    internal AddressIdentifierBinder AddressId => _addressIdentifierBinder ??= new AddressIdentifierBinder(Ctx, this);
    private SendingIdentifierBinder? _sendingIdentifierBinder;
    /// <summary>The ONE binding of an identifier in a sending position, whatever format it is written in.</summary>
    internal SendingIdentifierBinder SendingId => _sendingIdentifierBinder ??= new SendingIdentifierBinder(Ctx, this);
    private PointerStoreScreen? _pointerStoreScreen;
    /// <summary>The ONE §2023:14.9.39.3 restriction verdict of a pointer store, asked by the SET pointer formats and by
    /// INITIALIZE … REPLACING's implicit SET.</summary>
    internal PointerStoreScreen PointerStore => _pointerStoreScreen ??= new PointerStoreScreen(Ctx, this);
    private KeyedIoBinder? _keyedIoBinder;
    private KeyedIoBinder KeyedIo => _keyedIoBinder ??= new KeyedIoBinder(Ctx, this, FileLock);
    private SequentialIoBinder? _seqIoBinder;
    internal SequentialIoBinder SeqIo => _seqIoBinder ??= new SequentialIoBinder(Ctx, this, KeyedIo, FileLock);
    private AcceptDisplayBinder? _acceptBinder;
    private AcceptDisplayBinder Accept => _acceptBinder ??= new AcceptDisplayBinder(Ctx, this);
    private SortBinder? _sortBinder;
    private SortBinder Sort => _sortBinder ??= new SortBinder(Ctx, this);
    private CallBinder? _callBinder;
    private CallBinder Call => _callBinder ??= new CallBinder(Ctx, this, CallTargets);
    private CallTargetResolver? _callTargetResolver;
    private CallTargetResolver CallTargets => _callTargetResolver ??= new CallTargetResolver(Ctx, this);
    private CancelBinder? _cancelBinder;
    private CancelBinder Cancel => _cancelBinder ??= new CancelBinder(Ctx, this, CallTargets);
    private GobackBinder? _gobackBinder;
    private GobackBinder Goback => _gobackBinder ??= new GobackBinder(Ctx, this);
    private UdfBinder? _udfBinder;
    internal UdfBinder Udf => _udfBinder ??= new UdfBinder(Ctx, this);
    private OperandEvaluationWindow? _window;
    /// <summary>The operand-evaluation window every binder marks and drains.</summary>
    internal OperandEvaluationWindow Window => _window ??= new OperandEvaluationWindow(Ctx, this);
    private ParameterConformance? _parameterConformance;
    /// <summary>The ONE argument half of ISO §2023:14.8.2 — shared by the Format-2 CALL and the function-identifier,
    /// and the activation operand screens CALL and INVOKE state in the same words (the storage
    /// section rule and the bit-alignment proof).</summary>
    internal ParameterConformance Params => _parameterConformance ??= new ParameterConformance(Ctx, this);
    private IntrinsicBinder? _intrinsicBinder;
    internal IntrinsicBinder Intrinsic => _intrinsicBinder ??= new IntrinsicBinder(Ctx, this);
    private ControlFlowBinder? _controlFlowBinder;
    internal ControlFlowBinder ControlFlow => _controlFlowBinder ??= new ControlFlowBinder(Ctx, this);
    private PerformBinder? _performBinder;
    /// <summary>The PERFORM statement (its three formats, the control phrase, the VARYING phrase).</summary>
    private PerformBinder Perform => _performBinder ??= new PerformBinder(Ctx, this);
    private TerminationStatusBinder? _terminationStatusBinder;
    /// <summary>The termination status of STOP RUN and GOBACK, asked by both statements' binders.</summary>
    internal TerminationStatusBinder TerminationStatus => _terminationStatusBinder ??= new TerminationStatusBinder(Ctx, this);
    private SetBinder? _setBinder;
    internal SetBinder Set => _setBinder ??= new SetBinder(Ctx, this);

    private ScreenStatementBinder? _screenBinder;

    /// <summary>The binder of ACCEPT format 3, DISPLAY format 2 and SET format 6.</summary>
    internal ScreenStatementBinder Screen => _screenBinder ??= new ScreenStatementBinder(Ctx, this);
    private SearchBinder? _searchBinder;
    private SearchBinder Search => _searchBinder ??= new SearchBinder(Ctx, this);
    private SetAlterBinder? _setAlterBinder;
    internal SetAlterBinder Alter => _setAlterBinder ??= new SetAlterBinder(Ctx);
    private SendingValueTemp? _sendingValue;
    /// <summary>The ONE §2023:14.9.25.4 GR1 / §2023:14.9.13.4 GR3 sending-value materializer — shared by
    /// every verb that uses one sender in more than one place.</summary>
    internal SendingValueTemp SendingValue => _sendingValue ??= new SendingValueTemp(Ctx);

    private OperandOrder? _operandOrder;
    /// <summary>The ONE §2023:8.4.3.2.4 GR2 left-to-right argument order — shared by the intrinsic
    /// call and the user-defined activation.</summary>
    internal OperandOrder OperandOrder => _operandOrder ??= new OperandOrder(Ctx, SendingValue, Window);

    private ConditionBinder? _conditionBinder;
    internal ConditionBinder Cond => _conditionBinder ??= new ConditionBinder(Ctx, this);

    private ArithmeticBinder? _arithmeticBinder;
    internal ArithmeticBinder Arith => _arithmeticBinder ??= new ArithmeticBinder(Ctx, this);

    private ArithmeticExpressionBinder? _exprBinder;
    internal ArithmeticExpressionBinder Expr => _exprBinder ??= new ArithmeticExpressionBinder(Ctx, this);
    private ArithmeticOperandScreen? _arithmeticOperandScreen;
    internal ArithmeticOperandScreen ArithmeticOperand => _arithmeticOperandScreen ??= new ArithmeticOperandScreen(Ctx, this);
    private LiteralOperandBinder? _literalOperandBinder;
    internal LiteralOperandBinder Literal => _literalOperandBinder ??= new LiteralOperandBinder(Ctx);
    private OperandBinder? _operandBinder;
    internal OperandBinder Operand => _operandBinder ??= new OperandBinder(Ctx, this);
    private ReceivingOperandBinder? _receivingOperandBinder;
    internal ReceivingOperandBinder Receiving => _receivingOperandBinder ??= new ReceivingOperandBinder(Ctx, this);
    private ArithmeticReceiverBinder? _arithmeticReceiverBinder;
    internal ArithmeticReceiverBinder Resultant => _arithmeticReceiverBinder ??= new ArithmeticReceiverBinder(Ctx, this);

    private EcBinder? _ecBinder;
    internal EcBinder Ec => _ecBinder ??= new EcBinder(Ctx);

    private EcNameSetBinder? _ecNameSetBinder;
    /// <summary>The exception-names a statement can raise and the checked wrapper every statement exits through.</summary>
    internal EcNameSetBinder EcNames => _ecNameSetBinder ??= new EcNameSetBinder(Ctx);

    private RaisingBinder? _raisingBinder;
    /// <summary>RAISE, the GOBACK / EXIT RAISING phrase and the procedure division header's RAISING phrase.</summary>
    internal RaisingBinder Raising => _raisingBinder ??= new RaisingBinder(Ctx, this);

    private ExceptionPerformBinder? _exceptionPerformBinder;
    /// <summary>The exception-checking (Format 3) PERFORM.</summary>
    internal ExceptionPerformBinder ExceptionPerform => _exceptionPerformBinder ??= new ExceptionPerformBinder(Ctx, this);

    private InvokeBinder? _invokeBinder;
    internal InvokeBinder Invoke => _invokeBinder ??= new InvokeBinder(Ctx, this);
    private InvokeOperandRules? _invokeOperandRules;
    internal InvokeOperandRules InvokeOperand => _invokeOperandRules ??= new InvokeOperandRules(Ctx, this);
    private MethodSearchBinder? _methodSearchBinder;
    internal MethodSearchBinder MethodSearch => _methodSearchBinder ??= new MethodSearchBinder(Ctx, this);
    private MethodActivationBinder? _methodActivationBinder;
    internal MethodActivationBinder MethodActivation => _methodActivationBinder ??= new MethodActivationBinder(Ctx, this);
    private InvocationArgumentVerdicts? _invocationArgumentVerdicts;
    internal InvocationArgumentVerdicts ArgumentVerdicts => _invocationArgumentVerdicts ??= new InvocationArgumentVerdicts(Ctx, this);
    private UniversalInvokeBinder? _universalInvokeBinder;
    internal UniversalInvokeBinder UniversalInvoke => _universalInvokeBinder ??= new UniversalInvokeBinder(Ctx, this);
    private PropertyAccessBinder? _propertyAccessBinder;
    internal PropertyAccessBinder PropertyAccess => _propertyAccessBinder ??= new PropertyAccessBinder(Ctx, this);
    private PredefinedObjectRules? _predefinedObjectRules;
    internal PredefinedObjectRules PredefinedObject => _predefinedObjectRules ??= new PredefinedObjectRules(Ctx, this);
    private SetObjectReferenceBinder? _setObjectReferenceBinder;
    internal SetObjectReferenceBinder SetObjectReference => _setObjectReferenceBinder ??= new SetObjectReferenceBinder(Ctx, this);
    private MethodReturnBinder? _methodReturnBinder;
    internal MethodReturnBinder MethodReturn => _methodReturnBinder ??= new MethodReturnBinder(Ctx, this);
    private InlineInvocationBinder? _inlineInvocationBinder;
    internal InlineInvocationBinder InlineInvocation => _inlineInvocationBinder ??= new InlineInvocationBinder(Ctx, this);
    private InvokedMethodProbe? _invokedMethodProbe;
    internal InvokedMethodProbe InvokedMethods => _invokedMethodProbe ??= new InvokedMethodProbe(Ctx, this);
    private ObjectViewBinder? _objectViewBinder;
    internal ObjectViewBinder ObjectView => _objectViewBinder ??= new ObjectViewBinder(Ctx, this);
    private OoIdentifierBinder? _ooIdentifierBinder;
    internal OoIdentifierBinder OoIdentifier => _ooIdentifierBinder ??= new OoIdentifierBinder(Ctx, this);
    private PropertyObjectBinder? _propertyObjectBinder;
    internal PropertyObjectBinder PropertyObject => _propertyObjectBinder ??= new PropertyObjectBinder(Ctx, this);

    /// <summary>The binder's public EC entry point (BinderDriver / the OO bind half configure the compilation
    /// group's checking + this unit's PROGRAM-ID per bound unit); the state lands on <c>ctx.EcState</c>.</summary>
    internal void ConfigureEc(GroupChecking checking, IReadOnlyList<Frontend.Preprocessor.DirectiveSite> sites,
        string programName) => Ec.ConfigureEc(checking, sites, programName);

    /// <summary>The programs an AS NESTED call in THIS unit may name (§2023:14.9.4.3 SR15: directly contained in
    /// the caller, or a visible COMMON program), each with its bound PD-header formals — built per unit in
    /// BinderDriver.BindUnitProcedure, after every unit's DATA has bound (as the symbol table's prototypes are), so
    /// GR9's the-formal-decides mode derivation is a bind-time lookup. The key is the callee's externalized
    /// program-name (<see cref="ExternalizedProgramName"/>), which a CALL's literal-1 names.</summary>
    internal IReadOnlyDictionary<ExternalizedProgramName, CalleeSignature>? NestedCallables { get; set; }

    /// <summary>The program of the compilation group a CALL or CANCEL literal-1 of THIS source element reaches by an externalized name, or
    /// null when the name is of a program compiled elsewhere: the run-time resolver's four scope arms asked at bind time
    /// (<c>BinderDriver.ProgramVisibleFrom</c>). A CALL that writes a literal beside a program-prototype-name asks it whether the
    /// literal reaches the prototype's program, and the cross-reference's CALL graph reads it (DESIGN-listing.md section 6.7.1, "The
    /// program-name literal"). Set by every maker of a statement binder that binds a procedure division, a class body's included.</summary>
    internal Func<ExternalizedProgramName, BoundUnit?>? ProgramReached { get; set; }

    /// <summary>The unit's RECURSIVE attribute — explicit, or inherited per §2023:11.10.4 GR4 (§2023:14.9.7.3 SR1 bans COMMIT/ROLLBACK in a recursive source element). Set by BinderDriver.</summary>
    public bool UnitRecursive { get; set; }

    /// <summary>The kind of source element this binder's PROCEDURE DIVISION belongs to (ISO §2023:14.2.2 SR10) — the
    /// input every EXIT / GOBACK placement rule needs. Set by <c>BinderDriver</c> from the unit's
    /// facts; stored on the <see cref="BinderContext"/> so the ONE placement
    /// probe (<c>ctx.Enclosing</c>) owns it rather than a second per-verb copy. A method body binds on a CLASS
    /// unit's binder and overrides this through the entered method scope.</summary>
    internal SourceElementKind UnitKind { get => Ctx.UnitKind; set => Ctx.UnitKind = value; }

    /// <summary>The USE declaratives of the programs that contain this unit, nearest first — the cross-program half
    /// of an applicable USE AFTER STANDARD EXCEPTION procedure (§1985:VII.4.6.4 GR1). Set by
    /// <c>BinderDriver</c> beside <see cref="UnitKind"/>; stored on the <see cref="BinderContext"/> that reads it.</summary>
    internal Func<IEnumerable<BoundDeclarative>>? ContainerUses { get => Ctx.ContainerUses; set => Ctx.ContainerUses = value; }

    /// <summary>True when the unit being bound is a nested (contained) program — set from <c>BoundUnit.Parent</c>
    /// at binder construction. Gates FUNCTION MODULE-NAME NESTED (§2023:15.65.3 argument rule 1 — NESTED shall be
    /// specified only within a contained program).</summary>
    public bool InNestedProgram { get; init; }
    internal CorrespondingBinder Corr => _corrBinder ??= new CorrespondingBinder(Ctx, this);
    internal InitializeBinder Init => _initializeBinder ??= new InitializeBinder(Ctx, this);

    /// <summary>The group's pass-1 class symbol table (deep-dive D1) — set by the run-unit emitter before
    /// binding so INVOKE resolves classes/methods defined anywhere in the group. Null ⇔ empty group.</summary>
    public OoClassTable? OoClasses { get; set; }

    /// <summary>The CLASS whose method bodies this binder is binding (per-binder-instance configuration, set
    /// ONCE at construction by <c>Oo/OoDriver</c> — init-only since P9 Step 6; null in a program unit) — the
    /// SELF/SUPER resolution root (§2023:8.4.3.8: SELF resolves on the current
    /// class's chain, SUPER starts at its BASE; slice 3b).</summary>
    public OoClassSymbol? OoCurrentClass { get; init; }

    /// <summary>True when this binder binds the FACTORY roster (§2023:11.4; per-binder-instance configuration,
    /// init-only since P9 Step 6): SELF/SUPER resolve over the FACTORY interface
    /// (§2023:14.9.23.3 SR4f/h) and SELF|SUPER "NEW" binds the ACTIVE-CLASS creation form (§2023:16.2.1).</summary>
    public bool OoInFactory { get; init; }


    /// <summary>True while binding a statement inside a METHOD body — the D8 context switch (GOBACK → method
    /// return; RAISE SELF / INVOKE SELF|SUPER placement, §2023:8.4.3.8; the CALL … AS NESTED context, §2023:14.9.4.3 SR13).
    /// <para>⛔ A NAMED READING OF THE ONE BIND-POSITION PROBE, not a second derivation: it is
    /// exactly <c>ctx.Enclosing.SourceElement is MethodDefinition</c>. Keeping it as its own
    /// <c>CurrentMethodScope is not null</c> test is how the §2023:14.9.14.3 SR7 arm came to answer "is this a program
    /// procedure division?" with a method/not-method bit and admit the other three §2023:14.2.2 SR10 elements.</para></summary>
    internal bool InMethod => Ctx.SourceElement is SourceElementKind.MethodDefinition;

    // ── The statement site (IStatementSite): what the procedure resolver asks of the statement it
    //    resolves for. The resolver is constructed with this binder (Refs), so a procedure resolver is one from its
    //    first resolution; the DATA-division resolvers are constructed with no site and keep the pre-D18 loud posture. ──

    /// <summary>D18: <see cref="BindPositionTemporary"/>.</summary>
    SegmentValue IStatementSite.MaterializeSegment(Core.ArithmeticExpressionContext expression, SegmentPosition position,
        int line) => BindPositionTemporary(expression, position, line);

    /// <summary>§2023:14.6.4 steps 6 → 7: <see cref="FreezeOdoExtentBeforeRefMod"/>.</summary>
    Place IStatementSite.FreezeOdoExtent(Place inner, int preOpMark, int line) =>
        FreezeOdoExtentBeforeRefMod(inner, preOpMark, line);

    /// <summary>The literal reference-modification range screen's question, read through
    /// <c>Ctx.EcState.Turn</c> AT CALL TIME, so an exception-checking PERFORM's GR14 overlay is the state it sees.</summary>
    bool IStatementSite.RefModCheckingAt(int line) => Ctx.EcState.Turn.Enabled("EC-BOUND-REF-MOD", null, line);

    /// <summary>The object of an object property that a word cannot spell — SELF, SUPER, a view, a function (§2023:8.4.3.1.2
    /// Format 7): bound by the OO binder, which owns the method context and the view's temporaries.</summary>
    PropertyReceiver? IStatementSite.BindPropertyObject(Core.PropertyObjectContext propertyObject,
        Core.CobolWordContext? superQualifier, bool probe) => PropertyObject.OoBindPropertyObject(propertyObject, superQualifier, probe);

    bool IStatementSite.TryBindPropertyFunction(Core.DataReferenceContext written, bool probe, out PropertyReceiver? receiver) =>
        PropertyObject.OoTryBindPropertyFunction(written, probe, out receiver);

    /// <summary>The view of a qualified data item written as one chain (<c>A OF G AS C</c>, §2023:8.4.3.1.4 GR1a before c)),
    /// bound by the OO binder like every object view.</summary>
    Place? IStatementSite.ApplyObjectView(Place subject, Core.ObjectViewContext view, Core.DataReferenceContext written, int subjectProperties) =>
        ObjectView.OoApplyObjectView(subject, view, written, subjectProperties);

    /// <summary>The signature probe of the binder that owns each activation.</summary>
    DataItem? IStatementSite.ProbeActivationResult(Antlr4.Runtime.ParserRuleContext activation) => activation switch
    {
        Core.FunctionCallContext call => Intrinsic.SignatureOf(call)?.Returning,
        Core.DataReferenceContext { } reference when reference.cobolWord() is { } word => Intrinsic.SignatureOf(word.Start)?.Returning,
        Core.InlineMethodInvocationContext invocation => InvokedMethods.InvocationResultOf(invocation),
        _ => null,
    };

    IntrinsicSig? IStatementSite.ProbeIntrinsic(Antlr4.Runtime.ParserRuleContext reference) => Intrinsic.IntrinsicReferencedBy(reference);

    /// <summary>The procedure phase of the data division's clause operands. The ONE guard in front of <see cref="ReportWriterBinder.BindReportGroupClauses"/>: bind the report-section
    /// clause expressions of the reports THIS unit declares, when it declares any. A program unit and a class's method
    /// roster both ask it, so no unit kind can forget the procedure phase of its own reports or of its DEFAULT and DESTINATION clauses.</summary>
    private void BindDeclaredDataClauses()
    {
        // The clause operands' run-time subscripts, read again over the settled storage before anything reads them.
        BindClauseOccurrences();
        if (Ctx.Data.State.Reports.Declared.Count > 0) Rw.BindReportGroupClauses();
        // The operands and transfers of the screen records (ScreenTransferBinder); there are none unless the screen module is under construction.
        if (Ctx.Data.State.Screens.Declared.Count > 0) new ScreenSection.ScreenTransferBinder(Ctx, this).BindScreenRecords();
        // The DEFAULT and DESTINATION clauses' syntax rules: their operands are data references this phase resolves, asked
        // once per entry beside the report clauses, whether or not a VALIDATE statement reaches the entry.
        Validate.ScreenClauses();
    }

    /// <summary>Bind a program unit's PROCEDURE DIVISION into a <see cref="BoundProgram"/>.</summary>
    public BoundProgram Bind(Core.ProgramUnitContext program)
    {
        // Report-section PRESENT WHEN conditions + VARYING expressions (§2023:13.18.41/§2023:13.18.64) bind through the
        // procedure-phase binders (they resolve ordinary data references) — before statement binding, and even
        // for a PD-less unit (the report emission does not require a PROCEDURE DIVISION).
        // ⛔ AFTER the procedure-names are collected when there is a PROCEDURE DIVISION: a clause operand that names a
        // paragraph or section as a counter's qualifier is explained as a procedure-name only once the names exist.
        if (program.procedureDivision() is not { } pd)
        {
            BindDeclaredDataClauses();
            return new BoundProgram([]);
        }
        var raising = Raising.EcCollectPdRaising(pd);   // the PD-header RAISING list (§2023:14.2.1) — consumed by the GOBACK/EXIT SR2 check
        var table = Ctx.Table;
        table.CollectParagraphs(pd);
        BindDeclaredDataClauses();

        var (bound, handlerBase) = BindPcSpace(enterMethod: null);   // a program unit has no method overlay
        return new BoundProgram(bound, table.EntryPc, table.Declaratives, Ctx.EcState.BuildFeatures(),
            DebugSubjects: table.DebugSubjects.Count > 0 ? table.DebugSubjects : null,
            DebugTargets: table.DebugTargets.Count > 0 ? table.DebugTargets : null,
            DebugContentsWidth: table.DebugContentsWidth,
            DebugSubRegisters: table.DebugSubRegisters,
            F3HandlerBasePc: table.F3Handlers.Count > 0 ? handlerBase : null,
            F3HandlerOwners: table.F3Handlers.Count > 0 ? table.F3HandlerOwners : null,
            Raising: raising,
            Segments: table.SegmentsPerPc(bound.Count));
    }

    // ⛔ `OoScopeHint` IS GONE. It appended "names resolve METHOD-LOCALLY (§2023:11.7)" to the four
    //    unknown-procedure BoundUnsupported guards — a hint on a RUN-TIME abort that told the user WiseOwl COBOL had
    //    not implemented a feature. The hint survives where it belongs: on the compile-time diagnostic, composed
    //    once by StatementValidation.RejectProcedureName from the ONE resolution's own method-scope fact, so no
    //    site can carry the hint without the report or the report without the hint.

    /// <summary>
    /// Bind a CLASS body: every method's paragraphs flatten into the class's ONE pc space (source order), each
    /// method holding its contiguous exit-bounded range — the emit-into-a-type spine's binding half. A method's
    /// DECLARATIVES (§2023:14.2.2 SR10 admits Format 1 in a method definition) are collected first,
    /// at the head of its range exactly as a program's are (§2023:14.2.3 GR1 — execution begins with the first
    /// nondeclarative procedure), so the method's slice is [DeclStartPc..EndPc] and its entry is EntryPc.
    /// </summary>
    public BoundProgram BindMethodRoster(OoClassSymbol cls, IReadOnlyList<OoMethodSymbol> roster)
    {
        // The report section of an object or factory binds its PRESENT WHEN / VARYING / SOURCE / SUM operands exactly
        // as a program unit's does, once, before any method body — a report operand is a written reference bound in the
        // PROCEDURE phase, and a class's methods are where that phase runs for it.
        BindDeclaredDataClauses();
        var used = new HashSet<string>(StringComparer.Ordinal);
        var methods = new List<BoundMethod>(roster.Count);
        var table = Ctx.Table;
        // scope → owning method, so the appended Format-3 handler pc-ranges (keyed by their binding-time
        // OoMethodScope) map back to each method's OoMethodBinding for the per-method slice (design SSOT §9.10).
        var scopeToMethod = new Dictionary<OoMethodScope, OoMethodSymbol>();

        foreach (var m in roster)
        {
            if (m.PropertySubject is not null)
            {
                // A PROPERTY-clause-SYNTHESIZED accessor: no COBOL body exists — the emitter renders the
                // direct field read/write (D-P1; observably identical to the §2023:13.18.42.4 GR1/GR2 implicit
                // MOVE methods). It still occupies a roster slot (override/implements machinery applies).
                m.Binding!.EntryPc = table.Paragraphs.Count;
                m.Binding!.DeclStartPc = m.Binding!.EntryPc;
                m.Binding!.EndPc = table.Paragraphs.Count - 1;   // empty body by construction
                methods.Add(new BoundMethod(m.Name, m.ClrName, m.Binding!.EntryPc, m.Binding!.EndPc, []));
                continue;
            }
            // The method's DATA (LINKAGE → params-as-locals, LOCAL-STORAGE → locals, method-WS → statics) was
            // bound by OoDataBinder.BindMethodData before any body binds; here we link its name scope so the
            // per-pc switch below activates §2023:11.7.4 GR5 shadowing while this method's statements bind.
            var scope = new OoMethodScope { Data = m.DataScope, MethodName = m.Name, Formals = m.Binding!.Formals, Temporaries = m.Binding!.Temporaries };
            scopeToMethod[scope] = m;         // §9.10 — handler pc-ranges map back to this method via its scope
            Ctx.CurrentMethodScope = scope;   // the COLLECTION cursor (AddParagraph registers method-locally)
            // …and its procedure-names are words of the METHOD's source element, declared in its own §2023:8.3.2.2 census,
            // released at the end of this iteration.
            using var declaring = Ctx.Data.Oo.EnterMethodDeclarations(m);
            m.Binding!.DeclStartPc = table.Paragraphs.Count;
            m.Binding!.EntryPc = table.Paragraphs.Count;
            IReadOnlyList<BoundDeclarative> declaratives = [];
            if (Ctx.Data.Oo.BodyOf(m) is { } pd)   // the body OoDataBinder.BindMethodData was handed
            {
                // The method's declaratives portion (§2023:14.2.1 Format 1; §2023:14.2.2 SR10): the declarative sections take
                // the pcs BELOW the method's entry, reached only through its USE selection or an explicit PERFORM
                // (§2023:14.9.49.3 SR4) — the program layout, one method at a time.
                declaratives = table.CollectMethodDeclaratives(pd, used);
                m.Binding!.EntryPc = table.Paragraphs.Count;
                // The program's walk, at the method's ENTRY pc set just above: unnamed lead sentences (§2023:14.4.3), then
                // paragraphs and sections, each a method-local name and a section a method-local pc range (with
                // per-method scopes the range cannot truncate or leak — trap #5).
                table.CollectNondeclaratives(pd, used);
            }
            m.Binding!.EndPc = table.Paragraphs.Count - 1;
            methods.Add(new BoundMethod(m.Name, m.ClrName, m.Binding!.EntryPc, m.Binding!.EndPc, declaratives));
        }
        Ctx.CurrentMethodScope = null;

        // The program's per-pc pass (BindPcSpace) over the class's ONE pc space, with the method overlay: what a
        // method is as a source element enters while ITS pcs bind.
        OoMethodSymbol? raisingLoadedFor = null;
        var (bound, handlerBase) = BindPcSpace(enterMethod: mScope =>
        {
            if (!scopeToMethod.TryGetValue(mScope, out var mSym)) return null;
            // A method IS a source element (§2023:14.9.18.3 SR2/SR4, §2023:14.9.14.3 SR3/SR5 — "the procedure division
            // header of the source element containing this … statement"): ITS OWN header RAISING phrase is
            // the per-element state while ITS statements bind. ⛔ It is loaded HERE, in the per-pc pass where
            // statements bind — loading it in the roster-registration loop above, which binds no
            // statement, would check every method's GOBACK/EXIT RAISING against the LAST method's header
            // (measured: a class whose last method raised CS815 refused the first method's
            // `GOBACK RAISING` of a FACTORY OF CE815 its own header listed).
            if (!ReferenceEquals(raisingLoadedFor, mSym))
            {
                Raising.EcLoadPdRaising(mSym.Raising);
                raisingLoadedFor = mSym;
            }
            // §2023:11.9.4 GR1: a method's own OPTIONS model governs ITS body only — swapped in
            // for this pc's sentences (the binder reads ctx.Options per statement; statements bind in the per-pc
            // pass, not in the roster registration loop above) and restored after.
            return mSym.MethodOptions is { } mOpt ? data.Procedure.Options.Push(mOpt) : null;
        });
        StampMethodHandlerSlices(handlerBase, table.F3HandlerMethods, scopeToMethod, roster);
        return new BoundProgram(bound, 0, null, Ctx.EcState.BuildFeatures(), methods,
            F3HandlerBasePc: table.F3Handlers.Count > 0 ? handlerBase : null,
            F3HandlerOwners: table.F3Handlers.Count > 0 ? table.F3HandlerOwners : null);
    }

    /// <summary>⛔ THE ONE BIND OF A PC SPACE: the per-pc pass over <see cref="BinderContext.Table"/>'s collected
    /// paragraphs, which a program unit (<see cref="Bind"/>) and a class's method roster (<see cref="BindMethodRoster"/>) both ask,
    /// so a per-pc or per-pc-space rule is written once and no unit kind can skip it (a rule written per kind needs two copies). Per pc: the section, method scope, §2023:11.7.4 GR5 data shadowing and cursor enter as ONE scoped bind
    /// position (<see cref="BinderContext.EnterMethodScope"/>: in-section resolution and statement-location anchoring); the owning method's
    /// own per-element state enters through <paramref name="enterMethod"/> (null for a program unit, which has no method); the
    /// debugging-section flag is set (§1985:XV.3.2.4 GR1: a debugging section's own statements trigger no debugging section); every
    /// sentence binds; and the paragraph keeps its LAST executable statement's source line, the X3.23-1985 DEBUG-LINE of a FALL
    /// THROUGH trigger (VCR 7.17; read only when the debug facility is active, 0 for an empty paragraph). Then the
    /// exception-checking (Format-3) PERFORM handler pc-ranges are appended above the whole space (§2023:14.9.28.4 GR17;
    /// design SSOT §9.10), so <c>bound[HandlerBase + k]</c> is the k-th handler, the pc AddF3Handler stored on its
    /// BoundExceptionMatch; and §2023:14.9.28.3 SR8's out-of-line "under", the 1985 segmentation range rules
    /// and the control data items a USE BEFORE REPORTING procedure's PERFORMs change (COBOL9760) are asked once the whole space, handler
    /// paragraphs included, is bound, because a range anywhere in it may reach any
    /// paragraph.</summary>
    private (List<BoundParagraph> Bound, int HandlerBase) BindPcSpace(
        Func<OoMethodScope, Scoped<OptionsModel>.RestoreScope?>? enterMethod)
    {
        var table = Ctx.Table;
        var bound = new List<BoundParagraph>(table.Paragraphs.Count);
        for (int i = 0; i < table.Paragraphs.Count; i++)
        {
            using var _ = Ctx.EnterMethodScope(table.ParaSections[i], table.ParaMethods[i], i);
            using var methodState = table.ParaMethods[i] is { } method ? enterMethod?.Invoke(method) : null;
            _inDebuggingSection = table.ParaSections[i] is { IsDebugging: true };
            var sentences = new List<IReadOnlyList<BoundStatement>>();
            foreach (var sentence in table.Paragraphs[i].Sentences) Intrinsic.ReadListsByDefinition(sentence);
            foreach (var sentence in table.Paragraphs[i].Sentences)
                sentences.Add(sentence.statement().Select(BindStatement).ToList());
            int lastLine = table.Paragraphs[i].Sentences
                .SelectMany(s => s.statement()).LastOrDefault() is { } last ? Ctx.SourceLine(last) : 0;
            bound.Add(new BoundParagraph(table.Paragraphs[i].Cobol, sentences, lastLine, EndsSection: table.ParaSections[i]?.EndParagraphPc == i));
        }
        int handlerBase = bound.Count;
        bound.AddRange(table.F3Handlers);
        Ctx.DecideBoundRangeRules(bound);
        Rw.WarnOfPerformedControlDataStores(bound);
        return (bound, handlerBase);
    }

    /// <summary>Stamp each method's contiguous Format-3 handler sub-range onto its <see cref="OoMethodBinding"/>
    /// (design SSOT §9.10). The class handler pc-space partitions into per-method runs in method order — a method's
    /// handlers are all appended while its paragraphs bind (the pc-order second bind loop). Asserts that invariant
    /// LOUDLY (a future reorder that breaks contiguity must fail here, never emit a mis-sliced dispatch).</summary>
    private static void StampMethodHandlerSlices(int handlerBase, IReadOnlyList<OoMethodScope?> handlerMethods,
        Dictionary<OoMethodScope, OoMethodSymbol> scopeToMethod, IReadOnlyList<OoMethodSymbol> roster)
    {
        if (handlerMethods.Count == 0) return;
        int k = 0;
        while (k < handlerMethods.Count)
        {
            var sc = handlerMethods[k];
            int start = k;
            while (k < handlerMethods.Count && ReferenceEquals(handlerMethods[k], sc)) k++;
            if (sc is null || !scopeToMethod.TryGetValue(sc, out var m)) continue;   // a program-unit handler (no method)
            if (m.Binding!.HandlerCount != 0)
                throw new InvalidOperationException(
                    $"Format-3 handler contiguity invariant violated: method '{m.DisplayName}' has a non-contiguous handler run "
                    + "(design SSOT §9.10 assumes per-method handler pc-ranges are appended consecutively)");
            m.Binding!.HandlerStartPc = handlerBase + start;
            m.Binding!.HandlerCount = k - start;
        }
    }

    // ── Statements ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Bind one statement, then apply the compile-time TurnState fold (StatementBinder.Exceptions.cs):
    /// a statement under enabled EC checking wraps in <see cref="BoundEcChecked"/>; checking-off binds the bare
    /// node — the zero-scaffolding gate (ISO §2023:7.3.25.4 GR1 default OFF; deep-dive D10).</summary>
    private BoundStatement BindStatement(Core.StatementContext s)
    {
        // The diagnostic cursor: every diagnostic reported while THIS statement binds — its own
        // verb binder, its operands, its conditions — carries the statement's source position; a nested statement
        // positions its own and restores this one on exit.
        using var _ = data.Edition.At(s);
        // Object-property references (D-P2) and user-function activations (M2-UDF-1): mark-on-entry /
        // drain-own-suffix — a reference resolved while THIS statement bound (including in its condition)
        // belongs to THIS statement's wrap; one resolved inside a nested statement was already drained by
        // that statement's own BindStatement. The UDF wrap is the INNER sequence (function activations are
        // always pre-ops, §2023:8.4.3.2.3 SR1), so a property argument's GET — a pre-op of the OUTER property
        // wrap — still runs before the activation that consumes its temp.
        var marks = Window.Mark;
        // The receivers this statement identifies as it stores them: mark-on-entry / drain-own-suffix like the
        // two pending queues, so a nested statement's receivers are its own.
        int identificationMark = data.Procedure.ReceiverIdentifications.Mark();
        // The symbol table's occurrences this statement's names record (DESIGN-listing.md section 6.7.1, "Store kind"): its MARK in
        // the table's append order, classified below once the statement is bound; a nested statement classifies its own first.
        var occurrenceMark = data.OccurrenceMark;
        // The operand-activation scope: THIS statement's line is the one whose §2023:7.3.25 profile an
        // operand activation carries, and THIS statement counts only the activations it drains itself — both are
        // saved around a nested statement's bind and restored after it.
        int? savedLine = StatementLine;
        StatementLine = s.Start.Line;
        // What checking can be enabled for at THIS statement: a group that can enable nothing has nothing to narrow.
        using var reach = data.State.UnitChecking.Reach == default ? (Scoped<CheckingReach>.RestoreScope?)null
            : data.Procedure.StatementReach.Push(Ctx.EcState.Turn.ReachAt(s.Start.Line));
        var evaluations = data.Procedure.OperandEvaluations.Enter(default);
        int errorMark = data.Edition.ErrorsRecorded, refusalMark = data.Edition.RefusalMark;
        int unbuiltMark = data.Edition.UnbuiltMark;
        int deferredMark = data.Edition.ExpansionDeferredMark;
        int controlStoreMark = _controlStoreReports;
        // ISO §2023:13.4.6.3 SR4 — asked HERE, of every statement, because this is the one funnel every statement
        // passes through: the screen asks whether the statement is an input-output statement of the edition, so a
        // new operand position in any of them is screened without a verb binder remembering to ask.
        Ctx.Validation.ScreenSortMergeRecordReferences(s, Ctx.Refs);
        // ⛔ BELOW THE MESSAGE-TAG INTRODUCTION A STATEMENT NAMING A GATED TAG IS THE GATE'S, WHATEVER ITS VERB: asked
        // HERE, once, because this is the one funnel every statement passes through, so no verb binder has to remember to stay quiet beside COBOL0900.
        // ⛔ THE ARITHMETIC IN FORCE FOR THE STATEMENT, decided HERE, once, before it binds (BinderContext.NativeArithmeticOperation).
        bool? nativeOperation = Ctx.NativeArithmeticOperation(s);
        using var arithmetic = nativeOperation is { } native ? data.Procedure.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
        var core = NamesGatedMessageTag(s) ? new BoundNop() : BindStatementCore(s);   // no-op: the tag's entry draws COBOL0900 in this compilation
        // The statement's position goes onto the node: the cursor is this statement's here, and the
        // conformance pass — which has no parse tree — positions its bound-arm diagnostics from it. A node the verb
        // binder returned from a nested statement keeps that statement's own.
        if (!core.At.IsSet) core.At = data.Edition.Cursor;
        if (core.DebugLine == 0 && Ctx.Table.DebugsUseProcedure) core.DebugLine = Ctx.SourceLine(s);   // §1985:XV.3.2.4 GR21 a
        // ISO §2023:14.9.14.3 SR1, §2023:14.9.17.3 SR2, §2023:14.9.42.3 SR1 — the three rules stated over a
        // statement SEQUENCE (a bare EXIT alone in its paragraph; a Format 1 GO TO and a STOP RUN last in their
        // consecutive sequence of imperative statements), asked HERE because this is the one funnel every statement passes through and the position is a
        // function of the parse tree alone. The verb has bound as usual, so its own operand errors still report.
        if (PlacementRules.RefusedOutOfSequence(Ctx, s)) core = BoundRejected.Reported(data.Edition);
        // ISO §2023:14.9.49.3 SR11 — asked HERE, of every statement bound in a USE BEFORE REPORTING
        // procedure, because this is the one funnel every statement passes through. A nested statement binds (and
        // is asked) first, at its own position; the enclosing statement is asked only when none of its nested
        // statements already reported, so one store is one diagnostic.
        if (Ctx.Enclosing.InBeforeReportingProcedure && _controlStoreReports == controlStoreMark
            && Rw.CheckControlDataStores(core))
            _controlStoreReports++;
        // ISO §2023:13.7.3 SR5 and §2023:13.18.15.3 SR2 — asked HERE, of every statement, because an operand a statement stores into
        // without writing it (a conditional variable, a FILE STATUS item) passes no verb binder's receiving resolution.
        Receiving.ScreenImplicitStores(core);
        // §1985:XIII.3.20.3 SR5, the USE half: asked HERE for the same reason, of the references each statement
        // of a USE BEFORE REPORTING procedure writes itself.
        if (Ctx.Enclosing.InBeforeReportingProcedure) Rw.CheckControlDataReferences(core);
        // X3.23-1985 USE FOR DEBUGGING syntax rule 11 — asked HERE, of every statement, because this is the one funnel and
        // BoundReferences reads the statement's OWN references (a nested statement is asked at its own position).
        if (!_inDebuggingSection && Ctx.Table.HasDebugRegisters && ReferencesDebugItem(core, marks.PreOps, identificationMark))
            data.Edition.Error(DiagnosticCatalog.DebugItemOutsideDebuggingSection, NameTables.DebugRegisterNames.OutsideDebuggingSectionMessage);
        // The USAGE rules that list where an index data item, a data-pointer and a program-pointer may be referenced
        // explicitly (§2023:13.18.60.3 SR8-SR10): asked HERE, of every name the statement writes, so no verb binder has
        // to remember to ask (ExplicitReferenceRules).
        // A statement bound to nothing is a gated one, whose gate is the whole answer.
        if (data.Edition.ErrorsRecorded == errorMark && core is not BoundNop)
            ExplicitReferenceRules.Screen(s, data);
        bool drewError = data.Edition.ErrorsRecorded != errorMark;
        // ⛔ A STATEMENT AN EXPANSION OWNS: a site of this statement met a question only an expansion of
        // the parameterized definition being bound as itself can answer (EditionContext.NoteExpansionDeferred). Its own
        // operands' rules were asked and reported as usual; what the verb binder built over the deferred part is not a
        // refusal and not a gap, so neither ledger check below speaks for it. What it built is KEPT inside the deferral: the statements nested in it — an IF's branches under a condition read through a formal — are
        // the same in every expansion, so the edition pass walks them in the skeleton as in any class.
        string? deferred = data.Edition.TakeExpansionDeferredSince(deferredMark);
        if (deferred is not null && core is not BoundDeferredToExpansion) core = new BoundDeferredToExpansion(deferred, core);
        // ⛔ THE REFUSAL LEDGER'S CHECK. A refusal node — a BoundRejected, or a refused operand or
        // condition — says the SOURCE is wrong and that its site reported why. If this statement bound one and
        // drew no error, the site lied, and the node would compile clean and abort the run unit when reached: fail
        // the compile instead. The factories' own backstop only sees "no error ANYWHERE", which an unrelated
        // earlier error satisfies; this is the per-statement answer. TAKEN, like the two ledgers beside it: a nested
        // statement already answered for its own refusals, so they are never this statement's.
        if (data.Edition.TakeRefusalsSince(refusalMark) && !drewError && deferred is null)
            data.Edition.Error(DiagnosticCatalog.UnreportedRefusal,
                EditionContext.UnreportedRefusalMessage($"a {s.Start.Text.ToUpperInvariant()} statement"));
        // An UNBUILT operand is the operand-level BoundUnsupported: announced (below) unless the statement drew an
        // error, and always taken off the ledger here so an enclosing statement does not answer for it again.
        string? unbuiltOperand = data.Edition.TakeUnbuiltSince(unbuiltMark);
        // ⛔ THE DEFERRAL ANNOUNCES ITSELF. `BoundUnsupported` was the carrier for three
        // incompatible jobs — a feature WiseOwl COBOL has not built, an ill-formed OPERAND, and an illegal
        // PLACEMENT — and the emitter rendered all three as the same run-time `NotImplemented.Run(...)`. The two
        // user-error jobs have moved to bind-time diagnostics at their own sites; what is left here is job ONE,
        // and it is reported so it can never again be invisible: before this, a program carrying an
        // unimplemented statement on a path the flow skipped compiled clean, ran to normal completion and said
        // NOTHING, at any stage, ever.
        // ⛔ THIS IS THE INVARIANT, AND IT IS HERE BECAUSE HERE IS THE ONLY PLACE IT CANNOT BE FORGOTTEN. Every
        // statement the grammar accepted funnels through this method, which already positions the diagnostic
        // cursor, so a NEW `BoundUnsupported` written anywhere in any verb binder inherits the
        // report by construction — never a per-site habit, which produces an asymmetry
        // (two of START's five refusals carry a diagnostic and three do not). A WARNING, not an
        // error: the gap is the COMPILER's, so it must not fail a compile the standard gives a meaning to —
        // §1.4's staged-loud posture is unchanged, it merely stopped being silent.
        // ⛔ AND ONLY FOR A STATEMENT NOTHING REFUSED. A site that knows the SOURCE is wrong builds
        // a BoundRejected, which reported its own error; but an operand the resolver returned null for is the one
        // case a site cannot classify — the null is either REPORTED (an undefined name, a subscript on a
        // non-table item) or a shape the resolver has not built — and the error count since this statement began
        // is what tells the two apart. A statement whose bind already drew an error is a refused statement: the
        // compile fails anyway, and announcing a gap in WiseOwl COBOL on top of it (`INSPECT A(1) …` on a non-table
        // item would draw COBOL2096 AND "not implemented") sends the user after the wrong party.
        if (!drewError && deferred is null && (core is BoundUnsupported { Feature: var f } ? f : unbuiltOperand) is { } gap)
        {
            data.Edition.Warning(DiagnosticCatalog.StatementNotImplemented,
                $"{gap} — not implemented; reaching this statement aborts the run unit "
                + "(DESIGN §1.4)");
            // ⛔ AND THE STATEMENT IS THE DEFERRAL, so what the warning says is what runs. An unbuilt OPERAND leaves an
            // error node inside the verb's bound node, and a verb emitter has no character image, place or value for it:
            // lowering the verb crashed the compiler (kb/Work PB7370, INSPECT … FOR ALL LINAGE-COUNTER). The statement
            // is replaced HERE, once, by the statement-level deferral the emitter renders as the run-time refusal, so no
            // verb emitter has to know about unbuilt operands.
            if (core is not BoundUnsupported)
                core = new BoundUnsupported(gap) { At = core.At, DebugLine = core.DebugLine };
        }
        // ⛔ THROUGH Rewrap, NOT AROUND: a multi-operand CLOSE/FREE/INITIALIZE/INITIATE/OPEN/TERMINATE/VALIDATE
        // binds to a BoundImplicitSeries — N separate statements per the seven identically-worded general rules
        // (ISO §2023:14.9.20.4 GR3 and siblings) — and EcWrap distributes the checked wrapper over its members to give
        // each one the statement site a RESUME … NEXT STATEMENT resumes AFTER. A desugar wrap that enclosed the
        // series in a BoundSequence would hide it from EcWrap and silently restore the lost-resume defect for every
        // such statement carrying a function-identifier or an object-property reference; Rewrap therefore lands
        // the hoist on the FIRST implicit statement and leaves the series outermost. An operand of an implicit statement
        // of its own (an identifier-1 of INITIALIZE, FREE or VALIDATE) is not among what is left here: ImplicitStatement
        // gave that implicit statement its steps. A non-series statement goes through untouched.
        core = BoundImplicitSeries.Rewrap(core, n => WithOperandSteps(n, marks, identificationMark));
        StatementLine = savedLine;
        evaluations.Dispose();
        // ⛔ THE ONE PLACE A STATEMENT BECOMES A DEBUG TRIGGER (X3.23-1985 USE FOR DEBUGGING general rules 5-8;
        // docs/CONTROL_FLOW_DESIGN.md D20), because this is the funnel every statement passes through, nested ones included — rule 7
        // makes each imperative verb a statement of its own, so each plans for itself. OUTSIDE the EC wrapper: a debugging section
        // is no part of the statement's checked scope. No node when no target is referenced, so a program without one binds as before.
        var bound = EcNames.EcWrap(s, core);
        if (!_inDebuggingSection && Ctx.Table.DebugTargets is { Count: > 0 } debugTargets
            && DebugTriggerPlanner.Plan(core, debugTargets) is { Count: > 0 } planned)
        {
            // The references the fires describe are identified once, when the statement begins (§1985:IV.4.3.8): the binder's identification point, ahead of everything the node encloses.
            var (fires, identify, identifications) = DebugTriggerIdentification.Identify(data, planned);
            bound = new BoundDebugTriggered(bound, fires, Ctx.SourceLine(s)) { At = core.At, Identify = identify, Identifications = identifications };
        }
        // DESIGN-listing.md section 6.9: the outermost node is the one the backend meets first, so it carries where the statement is written.
        // A node the verb binder returned from a nested statement keeps that statement's own.
        bound.Span ??= SpanOf(s);
        bound.NativeArithmeticOperation ??= nativeOperation;
        // ⛔ THE ONE CLASSIFICATION OF A STATEMENT'S OCCURRENCES (DESIGN-listing.md section 6.7.1): each occurrence its names recorded
        // since the mark is this statement's, read or at the store position its linked place stands at.
        data.ClassifyOccurrences(occurrenceMark, core.At, s.Start, bound);
        return bound;
    }

    /// <summary>Where statement <paramref name="s"/> is written in the file the user edits
    /// (<see cref="StatementSpan"/>): its first token's position, the position after that token and the position after its last token's
    /// last character, each through the one resultant-to-physical mapping. Null for a statement of a skeleton read from the repository (no file of this compilation holds it).
    /// A last token in another file than the first (or before it) ends the span where it begins.</summary>
    private StatementSpan? SpanOf(Core.StatementContext s)
    {
        var at = WiseOwl.Cobol.Frontend.Common.ExpansionToken.CursorOf(s.Start);   // the statement's own first token, as this funnel's cursor
        if (!at.IsSet || at.Region is { IsRepositoryText: true }) return null;
        var stopToken = s.Stop is { } stop && stop.TokenIndex >= s.Start.TokenIndex ? stop : s.Start;
        var last = WiseOwl.Cobol.Frontend.Common.ExpansionToken.CursorOf(stopToken);
        return StatementSpan.Of(data.Edition.LocationOf(at.Line, at.Column),
            data.Edition.LocationOf(at.Line, at.Column + Math.Max(s.Start.Text?.Length ?? 1, 1) - 1),
            data.Edition.LocationOf(last.Line, last.Column + Math.Max(stopToken.Text?.Length ?? 1, 1) - 1));
    }

    /// <summary>Whether <paramref name="statement"/> itself references the DEBUG-ITEM register or a member, whole, reference-modified or as a
    /// subscript or window position (<see cref="BoundReferences"/>: a place or a position that reads the register's item).
    /// ⛔ ITS OPERAND-EVALUATION PRE-OPS ARE ITS OWN REFERENCES: a subscript or reference-modifier position that is not a
    /// storage item's (DEBUG-SUB-1 has none: the register is the runtime's) is evaluated into a temporary by a pre-op still pending on
    /// <c>PendingPreOps</c> from <paramref name="preOpMark"/>, and the node reads only the temporary, so the walk asks those pre-ops too.
    /// A nested statement drained its own before this one is asked.</summary>
    private bool ReferencesDebugItem(BoundStatement statement, int preOpMark, int identificationMark)
    {
        if (BoundReferences.Of(statement).Places.Any(place => Ctx.Table.IsDebugRegister(place.NamedItem))) return true;
        foreach (var preOp in data.Procedure.PendingPreOps.Since(preOpMark))
            if (BoundReferences.Of(preOp).Places.Any(place => Ctx.Table.IsDebugRegister(place.NamedItem))) return true;
        // A receiver's identification is the same evaluation, taken off the pre-op queue to run at the receiver's store.
        foreach (var identification in data.Procedure.ReceiverIdentifications.Since(identificationMark))
            foreach (var step in identification.Open)
                if (BoundReferences.Of(step).Places.Any(place => Ctx.Table.IsDebugRegister(place.NamedItem))) return true;
        return false;
    }

    /// <summary><paramref name="core"/> with the operand-evaluation steps registered past <paramref name="marks"/> and the receivers' identifications
    /// past <paramref name="identificationMark"/>: the identification brackets innermost (the emitter opens each at its receiver's store), then the
    /// hoisted pre-ops, then the object-property accessors. When a step activates something the whole is a <see cref="BoundActivationSite"/>: the
    /// statement an operand activation was specified in is where a RESUME AT NEXT STATEMENT for the condition it propagates lands
    /// (ISO §2023:14.9.33.4 GR2a 2./3.).</summary>
    private BoundStatement WithOperandSteps(BoundStatement core, OperandEvaluationWindow.PendingMark marks, int identificationMark)
    {
        core = WrapReceiverIdentifications(core, identificationMark);
        core = Window.Hoist(core, marks.PreOps);
        core = PropertyAccess.OoWrapPropertyOps(core, marks.PropertyOps);
        return data.Procedure.OperandEvaluations.Current is { Steps: > 0 } count ? new BoundActivationSite(core) { EvaluatesClauses = count.OfClauses, EvaluatesArguments = count.OfArguments } : core;
    }

    /// <summary>⛔ ONE IMPLICIT STATEMENT OF A MULTI-OPERAND STATEMENT, WITH ITS OWN OPERANDS' EVALUATION: INITIALIZE (ISO §2023:14.9.20.4 GR3), FREE
    /// (§2023:14.9.15.4 GR2) and VALIDATE (§2023:14.9.50.4 GR3) with several identifiers are each "the same as if a separate … statement had been
    /// written for each" of them "in the same order", so what identifies an operand (a subscript or reference modifier lowered to a §2023:15.4
    /// temporary, a function activation in one, an object property's accessors) runs when that implicit statement begins, after the ones before it have
    /// stored (§2023:14.6.4: "as the first operation of the execution of that statement"), never ahead of the written statement. Null when
    /// <paramref name="bind"/> refused the operand.
    /// <para><paramref name="repeated"/> are the steps of an operand the written statement names once and every implicit statement has
    /// (INITIALIZE's identifier-2): each implicit statement evaluates it for itself, after its identifier-1 (left to right).</para></summary>
    internal BoundStatement? ImplicitStatement(Func<BoundStatement?> bind, IReadOnlyList<BoundStatement>? repeated = null)
    {
        var marks = Window.Mark;
        int identificationMark = data.Procedure.ReceiverIdentifications.Mark();
        using var evaluations = data.Procedure.OperandEvaluations.Enter(default);
        if (bind() is not { } core) return null;
        if (!core.At.IsSet) core.At = data.Edition.Cursor;
        if (repeated is { Count: > 0 }) core = new BoundSequence([.. Window.OperandSteps([.. repeated]), core], OwnScope: true);
        return WithOperandSteps(core, marks, identificationMark);
    }

    /// <summary>The receivers <paramref name="core"/> identifies as it stores each one (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>), drained from <paramref name="mark"/> into the <see cref="BoundReceiverBrackets"/> whose scope the emitter opens
    /// at each receiver's store. The statement unchanged when it has none.</summary>
    private BoundStatement WrapReceiverIdentifications(BoundStatement core, int mark) =>
        data.Procedure.ReceiverIdentifications.AnyAfter(mark)
            ? new BoundReceiverBrackets(core, data.Procedure.ReceiverIdentifications.DrainFrom(mark))
            : core;

    /// <summary>Whether the paragraph now binding is in a debugging section (X3.23-1985 USE FOR DEBUGGING general rule 1).</summary>
    private bool _inDebuggingSection;

    /// <summary>The source line of the statement now binding — the §2023:7.3.25 line an operand activation's checking
    /// profile is taken at (<c>OperandEvaluationWindow.DrainPending</c>). Saved and restored around a nested
    /// statement by <see cref="BindStatement"/>. Null while the clauses of files, items and reports bind, whose activations take the state of the statement that
    /// evaluates them (<see cref="WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile.OfEvaluatingStatement"/>).</summary>
    internal int? StatementLine { get; private set; }

    /// <summary>How many §2023:14.9.49.3 SR11 violations <see cref="BindStatement"/> has reported — compared across a
    /// statement's bind so an enclosing statement does not report again the store its nested statement reported.</summary>
    private int _controlStoreReports;

    /// <summary>⛔ WHETHER THE INTRODUCTION GATE HAS ALREADY REFUSED THIS STATEMENT'S COMPILE: below 2023 (<c>usage-message-tag-2023</c>, §2023:8.9) a
    /// message-tag entry draws COBOL0900, and DESIGN-message-control.md §7.1 says each refusal also runs at 2014, "where COBOL0900 is the expected
    /// diagnosis and no second one may appear". So a statement whose OWN operands (a nested statement is
    /// asked on its own) name a message-tag item whose entry this compilation walks (<see cref="IsGatedMessageTag"/>) binds to a no-op, and the
    /// class refusals of its verb speak only where the usage exists. An operand names such a tag when it is a data reference to one, or when it
    /// ACTIVATES a function or method whose signature has one — its RETURNING item, which the operand's temporary takes the description of
    /// (§2023:8.4.3.2.4 GR1, §2023:8.4.3.4.4 GR1b), or a formal parameter its argument conforms to (§2023:14.8.2): a function-identifier
    /// (<see cref="IntrinsicBinder.SignatureOf(Core.FunctionCallContext)"/>; the keyword-omitted form is a data reference no data item answers
    /// to), a Format-2 CALL (<see cref="CallTargetResolver.CalleeSignatureOf"/>), an inline method invocation through any receiver (<see cref="InvokedMethodProbe.InvokedMethodsOf"/>: a typed data item, a class-name, SELF,
    /// SUPER, an object view, a function-identifier, a previous segment) and an INVOKE statement, RETURNING phrase or not
    /// (<see cref="InvokedMethodProbe.InvokedMethodOf"/>). Each is the diagnostic-free answer the binding reads again when it binds.
    /// ⛔ THE NO-OP IS EARNED BY A GATED OPERAND, NOT BY THE EDITION: an operand that is
    /// imported has no entry here and no gate fires on it, so the statement is bound and checked at every edition and SR35 refuses it as at 2023,
    /// rather than the statement vanishing unrefused. Pure: the probes report nothing.</summary>
    private bool NamesGatedMessageTag(Core.StatementContext s)
    {
        if (!GateRefuses(Constructs.UsageMessageTag2023)) return false;
        // The statement's OWN nodes, in document order, on a stack of this method's own (a walk of its own): the tree under a nested statement,
        // which is asked on its own, is never touched.
        var pending = new Stack<IParseTree>();
        for (int i = s.ChildCount - 1; i >= 0; i--) pending.Push(s.GetChild(i));
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            if (node is Core.StatementContext) continue;
            switch (node)
            {
                case Core.DataReferenceContext dref:
                    // A data name is looked up without identifying the reference, so this screen records nothing: what the statement's
                    // own binder records is what ExplicitReferenceRules reads at every edition.
                    if ((Ctx.Refs.ProbeDeclaration(dref) ?? Ctx.Refs.NamedItem(dref)) is { } named
                        ? IsGatedMessageTag(named)
                        : dref.cobolWord() is { } word && Intrinsic.SignatureOf(word.Start) is { } keywordOmitted && NamesGatedMessageTag(keywordOmitted))
                        return true;
                    break;
                case Core.FunctionCallContext call:
                    if (Intrinsic.SignatureOf(call) is { } function && NamesGatedMessageTag(function)) return true;
                    break;
                case Core.InlineMethodInvocationContext invocation:
                    if (InvokedMethods.InvokedMethodsOf(invocation).Any(NamesGatedMessageTag)) return true;
                    break;
                case Core.InvokeStatementContext invoke:
                    if (InvokedMethods.InvokedMethodOf(invoke) is { } method && NamesGatedMessageTag(method)) return true;
                    break;
                case Core.CallStatementContext call:
                    if (CallTargets.CalleeSignatureOf(call) is { } callee && NamesGatedMessageTag(callee)) return true;
                    break;
            }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
        return false;
    }

    /// <summary>Whether <paramref name="item"/> is a message-tag data item whose DATA DIVISION entry THIS compilation walks, so that entry's
    /// <c>usage-message-tag-2023</c> gate (COBOL0900) refuses the compile below 2023: any item of the compilation's own sources, a same-file
    /// function's RETURNING item and a same-file class's property or method result included. An IMPORTED item (<see cref="DataItem.IsImported"/>:
    /// a repository function's, method's or class property's description, read from an assembly) has no entry here and so no gate.</summary>
    private static bool IsGatedMessageTag(DataItem item) => !item.IsImported && ItemCategory.IsMessageTag(item);

    /// <summary>Whether the signature of the user function an operand activates has a gated message-tag item: its RETURNING item or a formal.</summary>
    private static bool NamesGatedMessageTag(UserFunctionSignature function) => function.SignatureItems.Any(IsGatedMessageTag);

    /// <summary>Whether the signature a Format-2 CALL activates (<see cref="CallTargetResolver.CalleeSignatureOf"/>) has a gated message-tag item: its RETURNING item or a formal.</summary>
    private static bool NamesGatedMessageTag(CalleeSignature callee) => callee.SignatureItems.Any(IsGatedMessageTag);

    /// <summary>Whether the signature of the method an invocation activates has a gated message-tag item: its RETURNING item or a formal.</summary>
    private static bool NamesGatedMessageTag(OoMethodSymbol method) => method.Binding?.SignatureItems.Any(IsGatedMessageTag) == true;

    /// <summary>ENTER language-name-1 [routine-name-1] (§1985:VI.6.12.2): not provided. §1985:I.1.5.2.5.5 lets
    /// an implementation "include the ENTER statement or not", ISO 2023 has no ENTER and GnuCOBOL refuses it (CLAUDE.md
    /// rule 1), and no language-name is "specified by the implementor" (§1985:VI.6.12.3 SR1), so every ENTER is refused by
    /// name rather than compiled to nothing, which ran a program as if the other-language routine had run.
    /// <para>The statement's edition gate (the construct <c>enter-removed-2002</c>) is asked where every statement gate is, on
    /// recognition by the version-conformance pass (<c>VersionConformancePass.ParseArm.VisitEnterStatement</c>). The
    /// statement is deleted from COBOL-2002, so from 2002 that gate's error is the one report and the binder binds the no-op. Under <c>--permissive</c> the gate only warns, and the statement, which is not provided at any edition, still draws
    /// the refusal.</para></summary>
    private BoundStatement BindEnter(Core.EnterStatementContext enter) =>
        GateRefuses(Constructs.EnterRemoved2002)
            ? new BoundNop()
            : BoundRejected.Report(data.Edition, DiagnosticCatalog.EnterStatementNotProvided,
                $"ENTER {enter.enterOperand().GetText().ToUpperInvariant()}: this implementation does not provide the ENTER "
                + "statement (§1985:I.1.5.2.5.5 leaves it to the implementor; no language-name is specified, §1985:VI.6.12.3 SR1)");

    private BoundStatement BindStatementCore(Core.StatementContext s) => s switch
    {
        _ when s.displayStatement() is { } d => Accept.BindDisplay(d),
        _ when s.moveStatement() is { } m => Move.Bind(m),
        _ when s.addStatement() is { } a => Arith.BindAdd(a),
        _ when s.subtractStatement() is { } sub => Arith.BindSubtract(sub),
        _ when s.multiplyStatement() is { } mul => Arith.BindMultiply(mul),
        _ when s.divideStatement() is { } div => Arith.BindDivide(div),
        _ when s.computeStatement() is { } c => Arith.BindCompute(c),
        _ when s.ifStatement() is { } iff => ControlFlow.BindIf(iff),
        _ when s.performStatement() is { } p => Perform.BindPerform(p),
        _ when s.setStatement() is { } set => Set.BindSet(set),
        _ when s.searchStatement() is { } se => Search.BindSearch(se),
        _ when s.evaluateStatement() is { } ev => Evaluate.Bind(ev),
        _ when s.inspectStatement() is { } ins => Inspect.Bind(ins),
        _ when s.searchAllStatement() is { } sa => Search.BindSearchAll(sa),
        _ when s.goToStatement() is { } g => ControlFlow.BindGoTo(g),
        _ when s.alterStatement() is { } al => Alter.BindAlter(al),   // 85-only; rejected ≥2002 inside the pass gate (deleted by ISO/IEC 1989:2002)
        _ when s.exitStatement() is { } e => ControlFlow.BindExit(e),
        _ when s.openStatement() is { } o => SeqIo.BindOpen(o),
        _ when s.closeStatement() is { } c => SeqIo.BindClose(c),
        _ when s.writeStatement() is { } w => SeqIo.BindWrite(w),
        _ when s.readStatement() is { } r => SeqIo.BindRead(r),
        _ when s.rewriteStatement() is { } rw => SeqIo.BindRewrite(rw),
        _ when s.startStatement() is { } st => KeyedIo.BindStart(st),
        _ when s.deleteStatement() is { } del => KeyedIo.BindDelete(del),
        _ when s.deleteFileStatement() is { } dfs => KeyedIo.BindDeleteFile(dfs),
        _ when s.unlockStatement() is { } ul => FileLock.BindUnlock(ul),
        _ when s.stringStatement() is { } sstr => Strings.BindString(sstr),
        _ when s.unstringStatement() is { } suns => Strings.BindUnstring(suns),
        _ when s.acceptStatement() is { } ac => Accept.BindAccept(ac),
        // The communication facility (ISO/IEC 1989:2002 Annex A.2). The edition pass gates it.
        _ when s.acceptMessageCountStatement() is { } amc => Communication.BindAcceptMessageCount(amc),
        _ when s.enableStatement() is { } en => Communication.BindEnable(en),
        _ when s.disableStatement() is { } dis => Communication.BindDisable(dis),
        _ when s.purgeStatement() is { } pur => Communication.BindPurge(pur),
        _ when s.communicationReceiveStatement() is { } crv => Communication.BindReceive(crv),
        _ when s.communicationSendStatement() is { } csn => Communication.BindSend(csn),
        _ when s.initializeStatement() is { } ini => Init.Bind(ini),
        // ── The asynchronous messaging facility (ISO §2023:14.9.31 RECEIVE, §2023:14.9.38 SEND; DESIGN-message-control.md §4.3). It exists from 2023
        //    (Constructs.AsyncMessaging2023): below that the statement binds to a no-op and the edition pass's COBOL0900 is the whole answer. ──
        _ when s.messagingReceiveStatement() is { } rcv => BindIntroducedAt(Constructs.AsyncMessaging2023, () => Messaging.BindReceive(rcv)),
        _ when s.messagingSendStatement() is { } snd => BindIntroducedAt(Constructs.AsyncMessaging2023, () => Messaging.BindSend(snd)),
        _ when s.commitFacilityStatement() is not null || s.rollbackFacilityStatement() is not null
            => BindCommitRollback(s.commitFacilityStatement() is not null),
        // ── The VALIDATE facility (ISO/IEC 1989:2002 §14.8.46, §2023:14.9.50; DESIGN-validate-facility.md). It exists from 2002
        //    (Constructs.ValidateStatement2002): below that the statement binds to a no-op and the edition pass's COBOL0900 is the whole answer. ──
        _ when s.validateFacilityStatement() is { } val => BindIntroducedAt(Constructs.ValidateStatement2002, () => Validate.Bind(val)),
        _ when s.continueStatement() is { } cont => ControlFlow.BindContinue(cont),
        // NEXT SENTENCE is a PHRASE, not a statement: the grammar parses it as one so `statementBlock` spells the
        // printed `{ statement | NEXT SENTENCE }` braces, and THIS is where its position is decided — admitted only
        // as a whole brace alternative (IsNextSentenceArm), refused everywhere else.
        _ when s.nextSentenceStatement() is not null => IsNextSentenceArm(s.Parent as Core.StatementBlockContext)
            ? new BoundNextSentence(Ctx.SourceLine(s))
            : BoundRejected.Report(data.Edition, DiagnosticCatalog.StatementFormatShape, "NEXT SENTENCE: it is a "
                + data.Edition.Edition.Cite(
                    "phrase of exactly two general formats — IF (§1985:VI.6.16.2), as the whole of the THEN or "
                    + "ELSE phrase, and both SEARCH formats (§1985:VI.6.22.2), as the whole of a WHEN phrase's body",
                    "phrase of exactly three general formats — IF Format 2 (§2023:14.9.19.2), as the whole of the THEN or "
                    + "ELSE phrase, and both SEARCH formats (§2023:14.9.37.2), as the whole of a WHEN phrase's body",
                    y2002: "phrase of exactly three general formats — IF Format 2 (§2002:14.8.18.1), as the whole of the THEN or "
                    + "ELSE phrase, and both SEARCH formats (§2002:14.8.34.1), as the whole of a WHEN phrase's body",
                    y2014: "phrase of exactly three general formats — IF Format 2 (§2014:14.9.18.1), as the whole of the THEN or "
                    + "ELSE phrase, and both SEARCH formats (§2014:14.9.34.1), as the whole of a WHEN phrase's body")
                + " — and "
                + "this position is none of them: not an AT END or other conditional phrase, not an inline PERFORM "
                + "or EVALUATE body, not a sentence of its own, and never beside another statement in the same "
                + "phrase. Use CONTINUE, or restructure with a scope terminator"),
        // STOP RUN vs STOP literal (X3.23-1985 Format 2 — communicate to the operator, then CONTINUE): the
        // literal form does not bind as STOP RUN (it is edition-gated ≥2002 by
        // the validator, its 85 semantics implemented via BoundStopLiteral).
        _ when s.stopStatement() is { } stop => ControlFlow.BindStop(stop),
        _ when s.gobackStatement() is { } gb => Goback.BindGoback(gb),   // §2023:14.9.18 — called-program return; 2002+ gated
        _ when s.invokeStatement() is { } inv => Invoke.OoBindInvoke(inv),   // §2023:14.9.23 — OO method invocation (2002+ grammar-gated)
        _ when s.callStatement() is { } call => Call.BindCall(call),
        _ when s.cancelStatement() is { } cancel => Cancel.BindCancel(cancel),
        // ENTRY: ISO/IEC 1989 defines no ENTRY statement — a vendor extension, which this implementation admits under
        // no dialect (the COBOL1941/1970 posture). It is not a DEFERRAL (a COBOL1756
        // warning and a run-time abort), which would be a promise to build something the standard does not contain.
        _ when s.entryStatement() is not null => BoundRejected.Report(data.Edition, DiagnosticCatalog.StatementFormatShape, "ENTRY: ISO/IEC 1989 defines no ENTRY statement — a secondary entry point is a vendor extension, and "
            + "this implementation admits none ("
            + data.Edition.Edition.CiteRule("§1985:I.1.5.2.5.2", "§2023:4.2.2",
                y2002: "§2002:3.1.1",
                y2014: "§2014:3.2.1") + "). Make the entry point a separate program, or a "
            + "nested program, and CALL it"),
        // ENTER language-name [routine-name] (X3.23-1985 Nucleus, deleted by ISO 2002 — 0902-gated >=2002 by the
        // version-conformance pass's parse arm, VCR Table 7 row 7.16): not provided at 85, refused by name.
        _ when s.enterStatement() is { } enter => BindEnter(enter),
        // USE (ISO §2023:14.9.49.3 SR1). The ONE legal position, the first sentence of a declarative
        // section, is consumed by ProcedureTableBuilder.DeclCollectSection and never reaches this binder, so a USE
        // statement bound HERE is misplaced by construction: in a nondeclarative paragraph, in a declarative
        // paragraph, or after the section's first sentence. It must not fall to the bottom arm and be announced as
        // a feature WiseOwl COBOL has not implemented.
        _ when s.useStatement() is not null => BoundRejected.Report(data.Edition, DiagnosticCatalog.UseStatementPlacement,
            "USE: a USE statement shall immediately follow a section header in the declaratives portion of the "
            + $"procedure division and shall appear in a sentence by itself ({Ctx.UsePlacementRule(s.useStatement())}); this one is "
            + (Ctx.Enclosing.InDeclarative
                ? "inside a declarative section, after its first sentence"
                : "in the nondeclarative portion of the procedure division")),
        _ when s.sortStatement() is { } srt => Sort.BindSort(srt),
        _ when s.mergeStatement() is { } mrg => Sort.BindMerge(mrg),
        _ when s.releaseStatement() is { } rls => Sort.BindRelease(rls),
        _ when s.returnStatement() is { } ret => Sort.BindReturn(ret),
        _ when s.initiateStatement() is { } rwi => Rw.BindInitiate(rwi),     // Report Writer (ISO §2023:14.9.21)
        _ when s.generateStatement() is { } rwg => Rw.BindGenerate(rwg),     // Report Writer (ISO §2023:14.9.16)
        _ when s.terminateStatement() is { } rwt => Rw.BindTerminate(rwt),   // Report Writer (ISO §2023:14.9.46)
        _ when s.suppressStatement() is { } rws => Rw.BindSuppress(rws),     // Report Writer (ISO §2023:14.9.45)
        _ when s.raiseStatement() is { } ra => Raising.BindRaise(ra),               // EC model (ISO §2023:14.9.29; 2002+ gated)
        _ when s.resumeStatement() is { } rs => Ec.BindResume(rs),             // EC model (ISO §2023:14.9.33; 2002+ gated)
        _ when s.allocateStatement() is { } al => Ptr.BindAllocate(al),      // dynamic storage (ISO §2023:14.9.3; Phase-4b inc 2)
        _ when s.freeStatement() is { } fr => Ptr.BindFree(fr),              // dynamic storage (ISO §2023:14.9.15; Phase-4b inc 2)
        _ => new BoundUnsupported($"statement '{FirstToken(s)}'"),
    };

    // ── File I/O (ISO §2023:14.9; DESIGN §8) ───────────────────────────────────────────────────────────────

    /// <summary>Bind a RETRY phrase (ISO §2023:14.7.9) — the FORM and, for the two that carry one, its arithmetic
    /// expression. NOTHING about the outcome is decided here: §2023:14.7.9 has no Syntax rules clause at all, so a
    /// non-integer or out-of-range amount is legal source that §2023:14.7.9.3 GR1/GR2/GR4 a) define at RUN time, and
    /// the one place that executes them is <c>FileRegistry.RetryLoop</c> (docs/FILES_DESIGN.md "D8").
    /// The three forms stay three: GR1's count is a bounded loop, GR2's timeout period is clamped to this
    /// implementation's maximum meaningful value of zero, and GR3's unbounded wait is the only one whose
    /// failure is reported as the §2023:9.1.13.8 GR2 deadlock — collapsing any two of them upstream is the defect.</summary>
    internal RetrySpec BindRetry(Core.RetryPhraseContext rp) =>
        rp.FOREVER() is not null ? new RetrySpec(RetryKind.Forever, null)
        : rp.SECONDS() is not null ? new RetrySpec(RetryKind.Seconds, Expr.BindExpr(rp.arithmeticExpression()))
        : new RetrySpec(RetryKind.Times, Expr.BindExpr(rp.arithmeticExpression()));

    internal List<BoundStatement> BindBlocks(IEnumerable<Core.StatementBlockContext> blocks) =>
        blocks.SelectMany(b => b.statement()).Select(BindStatement).ToList();

    /// <summary>⛔ THE ONE READING OF THE PRINTED <c>{ statement | NEXT SENTENCE }</c> BRACES. True
    /// when <paramref name="block"/> is exactly the NEXT SENTENCE alternative of one of the three general formats
    /// that print it — IF Format 2's THEN or ELSE phrase (ISO §2023:14.9.19.2) and a WHEN phrase of either SEARCH
    /// format (§2023:14.9.37.2) — and so the WHOLE of that phrase: a brace offers alternatives, one of which is
    /// written (§2023:5.2.6.3), never both. Read from the parse tree's own shape, so the funnel that binds the
    /// statement and the SEARCH SR4 screen (<c>StatementValidation.CheckSearchEndSearchNextSentence</c>) ask the
    /// same question. Anywhere else the grammar lets NEXT SENTENCE through — an AT END phrase (whose operand is
    /// an imperative-statement), an inline PERFORM or EVALUATE body, a sentence of its own, beside another
    /// statement — no format prints it. IF Format 2's arms under an END-IF are refused by
    /// <c>VersionConformancePass.VisitIfStatement</c> (COBOL7486).</summary>
    internal static bool IsNextSentenceArm(Core.StatementBlockContext? block) =>
        block is { Parent: Core.IfStatementContext or Core.SearchWhenClauseContext or Core.SearchAllWhenClauseContext }
        && block.statement() is [{ } only] && only.nextSentenceStatement() is not null;

    // ── ON SIZE ERROR phrase (ISO §2023:14.7.5) ───────────────────────────────────────────────────────────────────

    /// <summary>The statement's [NOT] ON SIZE ERROR pair through the ONE <see cref="PhraseBlocks.Bind"/>, or null when
    /// neither phrase is written.</summary>
    internal SizeErrorPhrase? BindSizeError(Core.ConditionalPhrasesContext phrases)
    {
        var (onErr, notErr) = PhraseBlocks.Bind(phrases, ConditionalPhraseFamily.SizeError, b => BindBlocks([b]));
        return onErr is null && notErr is null ? null : new SizeErrorPhrase(onErr, notErr);
    }

    // ── Parse-tree helpers ─────────────────────────────────────────────────────────────────────────────────

    internal static IEnumerable<IParseTree> Children(IParseTree node)
    {
        for (int i = 0; i < node.ChildCount; i++) yield return node.GetChild(i);
    }

    private static string FirstToken(IParseTree node) =>
        node.ChildCount > 0 ? node.GetChild(0).GetText() : node.GetText();

    /// <summary>A statement of a facility that exists from an edition on (<paramref name="construct"/>): bound by <paramref name="bind"/> where it exists, and below
    /// that edition a no-op, because the statement parses at EVERY edition (the union grammar) and the edition pass's COBOL0900 is the whole
    /// answer there, with no second diagnosis of operands the edition does not give a meaning.</summary>
    private BoundStatement BindIntroducedAt(string construct, Func<BoundStatement> bind) =>
        GateRefuses(construct) ? new BoundNop() : bind();

    /// <summary>⛔ THE STATEMENT BINDER READS A CONSTRUCT'S EDITION GATE, IT NEVER ASKS ONE (D7, DESIGN-version-conformance-pipeline.md:
    /// <c>VersionConformancePass</c> is THE ONE edition gate): whether the gate of <paramref name="construct"/> reports an ERROR at this compilation,
    /// read from the one verdict <see cref="ConstructRegistry.Check"/> reports (<see cref="ConstructRegistry.GateErrorCodeAt"/>), so the binder's
    /// quiet branch and the pass's report cannot disagree. Where it does, that report is the whole answer and the binder adds no diagnostic of its
    /// own: a facility statement below its introduction (<see cref="BindIntroducedAt"/>; a not-yet-introduced construct is an error on both axes),
    /// ENTER from its removal (<see cref="BindEnter"/>; a removed construct only warns under <c>--permissive</c>, where the binder still refuses it)
    /// and the message-tag operand screen (<see cref="NamesGatedMessageTag(Core.StatementContext)"/>).</summary>
    private bool GateRefuses(string construct) => Ctx.Edition.GateRefuses(construct);

    /// <summary>COMMIT / ROLLBACK (ISO §2023:14.9.7, §2023:14.9.36): §2023:14.9.7.3/§2023:14.9.36.3 SR1 rejects the
    /// statement in a RECURSIVE source element at bind (a function and a method are ALWAYS recursive, §2023:8.6.6), and the
    /// IDENTITY node lets the VersionConformancePass enforce SR2's SORT/MERGE procedure ban. The statement is the run
    /// unit's whatever element executes it (§2023:14.9.7.1: "all files subject to active APPLY COMMIT clauses in the run
    /// unit"): the emitter calls the run unit's commit control, which raises EC-FLOW-COMMIT / EC-FLOW-ROLLBACK for GR2's
    /// dynamic reach (§2023:9.1.18.7). The node carries this element's files under commit control, the ones whose refusal the
    /// statement tells through its own exception processing (<see cref="BoundCommitRollback.Files"/>).</summary>
    private BoundStatement BindCommitRollback(bool isCommit)
    {
        string verb = isCommit ? "COMMIT" : "ROLLBACK";
        string cite = isCommit ? "§2023:14.9.7.3 SR1" : "§2023:14.9.36.3 SR1";
        if (UnitRecursive || InMethod || UnitKind is SourceElementKind.FunctionDefinition or SourceElementKind.FunctionPrototype)
        {
            return BoundRejected.Report(Ctx.Edition, DiagnosticCatalog.CommitRollbackContext,
                $"{verb} shall not be specified in a recursive source element ({EditionInfo.Designated(cite)}; a function or "
                + "method is always recursive, §2023:8.6.6)");
        }
        // The files of a CONTAINER's clause this element names (FileControlBinder.ForeignCommitFiles): a refusal of one is told by
        // its describing element, and a TURN directive here that names it still decides the checking of that refusal
        // (BoundCommitRollback.ForeignFiles).
        return new BoundCommitRollback(isCommit, [.. Ctx.Data.FileControl.ApplyCommit?.Files ?? []], Ctx.Data.FileControl.ForeignCommitFiles());
    }
}
