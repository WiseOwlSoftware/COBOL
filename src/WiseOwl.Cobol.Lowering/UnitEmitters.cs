// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering;

/// <summary>The PER-UNIT composition root (P7 Step 9n — the phase doc's AS-BUILT PLAN): one instance per
/// emitted unit (program class, OO class half, interface unit), constructing the per-unit
/// <see cref="EmitContext"/> and renderers and EVERY collaborator emitter over it.
/// <para>⛔ ONE WIRING RULE (DESIGN-architecture-review §8.3): every collaborator is a constructor parameter, built
/// before its consumer. The graph's one cycle, nested statement emission (statement lists nest inside verb phrases, condition
/// pre-ops and EC-checked regions), crosses one seam: <see cref="StatementEmitter"/> is built FIRST over this root, reads its own
/// collaborators from it when it emits, and is handed to every other collaborator as its <see cref="IStatementSink"/>. No
/// collaborator has a settable back-reference. KeyedIo takes SequentialIo at construction; the file
/// registration sweep, which reaches the keyed registrations, takes KeyedIo as an argument of the call.</para>
/// <para>The former god class survives only as the bind-host facade (the P6→P9 seam; the OO bind bodies live on <c>Oo/OoDriver</c>
/// since P9 Step 4). <see cref="ProgramEmitter.BeginUnit"/> re-creates this root at each unit switch — consumers that must track the
/// switch mid-run (ClassUnitEmitter) read through <see cref="ProgramEmitter.Current"/>, never a captured copy.</para></summary>
internal sealed class UnitEmitters
{
    public EmitContext Ctx { get; }
    public NumericRenderer Num { get; }
    public ConditionRenderer Cond { get; }
    public PlaceTable Places { get; }

    public DebugTriggerEmitter Debug { get; }
    public ReceiverBracketEmitter Brackets { get; }
    public ElementaryMoveConverter Converter { get; }
    public MoveEmitter Move { get; }
    /// <summary>The §2023:14.2.3 GR9 record a MOVE fills at the activation boundary.</summary>
    public MovedRecordBuilder Records { get; }
    /// <summary>The record of a known formal parameter, which the activating element fills.</summary>
    public ParameterRecord ParameterRecord { get; }
    /// <summary>The raise sites' processing of an exception condition: its status, the selection of a procedure, the RESUME landing and the fatal default.</summary>
    public ConditionRaiseEmitter Raises { get; }
    /// <summary>The save and restore scopes of the run-time checking flags.</summary>
    public CheckingScopeEmitter CheckingScopes { get; }
    /// <summary>The guard of a statement under exception checking.</summary>
    public EcCheckingEmitter Checking { get; }
    /// <summary>The operand-evaluation steps and the arguments of what they activate.</summary>
    public OperandEvaluationEmitter OperandEvaluation { get; }
    public RaiseStatementEmitter RaiseStatements { get; }
    /// <summary>The USE machinery of the unit: the invoker and the selectors of its declaratives and Format-3 PERFORM handlers.</summary>
    public DeclarativeDispatchEmitter Declaratives { get; }
    /// <summary>The one store of an arithmetic value into a receiver, which the arithmetic statements and every verb that stores a count or a length call.</summary>
    public NumericStoreEmitter NumericStore { get; }
    /// <summary>The size-error scope of a statement that takes size error conditions: the arithmetic statements and ADD and SUBTRACT CORRESPONDING.</summary>
    public SizeErrorScope SizeErrorScope { get; }
    public ArithmeticEmitter Arith { get; }
    /// <summary>DIVIDE ... REMAINDER and its subsidiary quotient.</summary>
    public DivideRemainderEmitter DivideRemainder { get; }
    public AlterSwitchEmitter AlterSwitch { get; }
    public SetSwitchesEmitter SetSwitches { get; }
    public ExceptionPerformEmitter ExceptionPerform { get; }
    public SearchEmitter Search { get; }
    public AcceptDisplayEmitter AcceptDisplay { get; }
    public EvaluateEmitter Evaluate { get; }
    public InitializeEmitter Initialize { get; }
    public ValidateEmitter Validate { get; }
    public CorrespondingEmitter Corresponding { get; }
    public OperandCharacters Characters { get; }
    public InspectEmitter Inspect { get; }
    public StringEmitter Strings { get; }
    public PtrEmitter Ptr { get; }
    public SetEmitter Set { get; }
    public TableHoldEmitter TableHold { get; }
    public KeyedIoEmitter KeyedIo { get; }
    public SequentialIoEmitter SeqIo { get; }
    /// <summary>SORT format 1 and MERGE.</summary>
    public SortEmitter Sort { get; }
    /// <summary>SORT format 2, the table sort.</summary>
    public TableSortEmitter TableSort { get; }
    public ReleaseReturnEmitter ReleaseReturn { get; }
    public TransactionEmitter Transactions { get; }
    public CommunicationEmitter Communication { get; }
    public MessagingEmitter Messaging { get; }
    public ReportWriterEmitter ReportWriter { get; }
    public ReportSectionEmitter ReportSection { get; }
    /// <summary>The CONTROL clause of the report section, which names the fields of its held subscripts.</summary>
    public ReportControlEmitter ReportControls { get; }
    /// <summary>The SCREEN SECTION's engines and their callbacks.</summary>
    public ScreenSectionEmitter ScreenSection { get; }
    /// <summary>ACCEPT and DISPLAY of a screen, and SET of a screen item's attributes.</summary>
    public ScreenStatementEmitter ScreenStatements { get; }
    public ControlFlowEmitter ControlFlow { get; }
    /// <summary>The CALL and CANCEL statements and the function activation.</summary>
    public CallSiteEmitter Call { get; }
    /// <summary>The arguments and the RETURNING item of an activation.</summary>
    public CallArgumentRenderer CallArguments { get; }
    /// <summary>The one read and the one store of a place at the activation boundary.</summary>
    public BoundaryImages Boundary { get; }
    /// <summary>What an argument or a receiver states beside its value: its area, atoms, description and presence.</summary>
    public ArgumentFacts ArgumentFacts { get; }
    /// <summary>The sending half of an argument's MOVE.</summary>
    public MoveSendingNodes MoveSending { get; }
    /// <summary>The registered description of a formal or a returning item.</summary>
    public BoundaryItemNodes BoundaryItems { get; }
    /// <summary>The length of a result only part of which can be in use.</summary>
    public ResultLengthNodes ResultLengths { get; }
    /// <summary>The tail of an activating statement.</summary>
    public ActivationReturnEmitter ActivationReturn { get; }
    /// <summary>How an item crosses a method boundary.</summary>
    public MethodBoundary MethodBoundary { get; }
    /// <summary>The C# method a call of a COBOL method names, SUPER calls included.</summary>
    public MethodCallNodes MethodCalls { get; }
    public InvokeEmitter Invoke { get; }
    /// <summary>The activating half of an invocation by name: the universal INVOKE.</summary>
    public UniversalObjectEmitter UniversalInvoke { get; }
    /// <summary>INVOKE NULL, SET of an object reference, object views and SELF.</summary>
    public ObjectReferenceEmitter ObjectReferences { get; }
    public StatementEmitter Statements { get; }
    /// <summary>The references into the program class that every emitter calling the dispatcher builds nodes with (the <c>__Dispatch</c> signature, its bounded call).</summary>
    public ProgramClassRefs ClassRefs { get; }
    /// <summary>The debugging members of a debug-active program class (the DEBUG-ITEM fields and the debug runners).</summary>
    public DebugRunnerEmitter DebugRunner { get; }
    public DispatchEmitter Dispatch { get; }

    /// <summary>The exception-condition emission state the unit's emitters share.</summary>
    public EcState EcState { get; }

    /// <summary>The members that evaluate the clause operands' subscripts the unit's code reads (<see cref="ClauseSubscriptMembers"/>).</summary>
    public ClauseSubscriptMembers ClauseSubscripts { get; }

    public UnitEmitters(DataBindResult data, PlaceTable places, NameAllocator names, GroupAtomTable atoms, EditMaskTable masks,
        DispatchState dispatchState, EcState ecState, OtherModules modules, MethodResolutionTable resolution,
        Dictionary<PositionEvaluated, MethodRef> clauseSubscriptMembers, Lazy<string> whenCompiledStamp, RangeCollationFields rangeCollations, ElementEmissionScope element,
        IEnumerable<(DataBindResult Data, string Class)> containers, string? selfType = null, string? unitType = null, IReadOnlySet<string>? referenceBridges = null, IReadOnlySet<string>? cellBridges = null,
        IReadOnlyList<DataItem>? classRegisters = null)
    {
        Places = places;
        EcState = ecState;
        var containerUnits = containers.ToArray();
        Ctx = new EmitContext(data, names, atoms, masks, whenCompiledStamp, rangeCollations, element,
            selfType is null ? null : new TreeEmission(selfType, data.StorageTier.IsStaticMember,
                TreeEmission.ProfileOwners(data, selfType, containerUnits, places, classRegisters ?? []), referenceBridges ?? new HashSet<string>(), CellProperties(data, cellBridges), [.. containerUnits.Select(c => c.Class)], ObjectCellEmitter.PointerFieldStatics(data)), unitType);
        Statements = new StatementEmitter(this, dispatchState);   // the one seam of the graph's cycle: it reads its collaborators when it emits
        Num = new NumericRenderer(Ctx, ecState);
        Raises = new ConditionRaiseEmitter(Ctx, ecState, dispatchState);
        CheckingScopes = new CheckingScopeEmitter(Ctx, ecState);
        Checking = new EcCheckingEmitter(Ctx, ecState, dispatchState, Statements, Places, CheckingScopes, Raises);
        OperandEvaluation = new OperandEvaluationEmitter(Ctx, ecState, dispatchState);
        RaiseStatements = new RaiseStatementEmitter(Ctx, dispatchState, Raises);
        Brackets = new ReceiverBracketEmitter(Ctx, Statements);
        Ptr = new PtrEmitter(Ctx, Num, ecState, Raises, Brackets);
        Cond = new ConditionRenderer(Num, Ctx, Statements, Ptr);   // an address-identifier relation operand reads through Ptr

        Debug = new DebugTriggerEmitter(Ctx, Places, Num);   // the data-name, file-name and cd-name USE FOR DEBUGGING triggers (docs/CONTROL_FLOW_DESIGN.md D20)
        dispatchState.OwedBeforeTransferNodesOf = Debug.OwedStatements;
        Converter = new ElementaryMoveConverter(Ctx, Num);
        Move = new MoveEmitter(Ctx, Num, Places, Brackets, Debug, Converter);
        Records = new MovedRecordBuilder(Converter);
        ParameterRecord = new ParameterRecord(Ctx, Num, ecState, Records, Ptr);
        NumericStore = new NumericStoreEmitter(Ctx, Num, ecState);
        SizeErrorScope = new SizeErrorScope(Ctx, ecState, Raises, OperandEvaluation, Brackets, Debug, Statements);
        Arith = new ArithmeticEmitter(Ctx, Num, NumericStore, SizeErrorScope, Brackets);
        DivideRemainder = new DivideRemainderEmitter(Ctx, Num, Arith, SizeErrorScope, NumericStore);
        AlterSwitch = new AlterSwitchEmitter(Ctx, dispatchState, Debug);
        SetSwitches = new SetSwitchesEmitter(Ctx);
        AcceptDisplay = new AcceptDisplayEmitter(Ctx, Num, Move);
        Evaluate = new EvaluateEmitter(Cond, Statements, Debug, dispatchState);
        Initialize = new InitializeEmitter(Ctx, Move, Ptr, Debug, dispatchState);
        Corresponding = new CorrespondingEmitter(Ctx, Num, Move, Arith, SizeErrorScope, ecState, Statements);
        Characters = new OperandCharacters(Num);
        Inspect = new InspectEmitter(Ctx, NumericStore, Characters);
        Strings = new StringEmitter(Ctx, Num, NumericStore, ecState, Raises, Move, Brackets, Statements, Characters);
        Set = new SetEmitter(Ctx, Num, NumericStore, Ptr, Move, Brackets, Debug);
        TableHold = new TableHoldEmitter(Ctx, NumericStore, Statements);   // the held form of a table(ALL) function argument
        SeqIo = new SequentialIoEmitter(Ctx, Num, Places, dispatchState, ecState, NumericStore, Raises, Move, Statements, Debug, Cond);
        Validate = new ValidateEmitter(Ctx, Cond, Num, ecState, Raises, Move, Initialize, SeqIo, Places, Statements);   // the VALIDATE statement
        KeyedIo = new KeyedIoEmitter(Ctx, Num, Places, Move, SeqIo, Statements, Debug);   // over SequentialIo's file-I/O common services
        Communication = new CommunicationEmitter(Ctx, Num, Places, SeqIo, Statements, Debug);   // the communication facility
        Messaging = new MessagingEmitter(Ctx, Num, ecState, Raises, SeqIo, NumericStore, Statements);   // the asynchronous messaging facility
        var sortKeys = new SortKeyEmitter(Ctx);
        Sort = new SortEmitter(Ctx, dispatchState, SeqIo, sortKeys, new SortTransferEmitter(Ctx, Places, SeqIo, NumericStore, ecState), ecState, Statements);
        TableSort = new TableSortEmitter(Ctx, Places, sortKeys);
        ReleaseReturn = new ReleaseReturnEmitter(Ctx, SeqIo, Move, NumericStore, Statements, Debug);
        ReportWriter = new ReportWriterEmitter(Ctx, dispatchState, ecState, CheckingScopes);
        ControlFlow = new ControlFlowEmitter(Ctx, Num, Cond, dispatchState, Set, Brackets, Statements, Debug, Raises);
        ExceptionPerform = new ExceptionPerformEmitter(Ctx, dispatchState, Statements);
        Search = new SearchEmitter(Ctx, Cond, Set, Brackets, Statements, Debug, Raises, dispatchState);
        Boundary = new BoundaryImages(Ctx, Num);
        ArgumentFacts = new ArgumentFacts(Ctx);
        MoveSending = new MoveSendingNodes(Ctx, Num, ParameterRecord, ArgumentFacts);
        BoundaryItems = new BoundaryItemNodes(Ctx, Records);
        ResultLengths = new ResultLengthNodes(Ctx, Places);
        ActivationReturn = new ActivationReturnEmitter(Ctx, ecState, Raises, dispatchState);
        CallArguments = new CallArgumentRenderer(Ctx, Num, ecState, ParameterRecord, Ptr, Boundary, ArgumentFacts, MoveSending);
        Call = new CallSiteEmitter(Ctx, Num, ecState, Raises, OperandEvaluation, Ptr, CallArguments, ResultLengths, ActivationReturn, Brackets, Statements);
        MethodBoundary = new MethodBoundary(Ctx, Boundary);
        MethodCalls = new MethodCallNodes(Ctx, modules);
        UniversalInvoke = new UniversalObjectEmitter(Ctx, Num, Ptr, OperandEvaluation, CallArguments, Boundary, ArgumentFacts, BoundaryItems, ResultLengths, ActivationReturn, MethodBoundary, ecState);
        Invoke = new InvokeEmitter(Ctx, Num, Move, OperandEvaluation, ArgumentFacts, ResultLengths, ActivationReturn, new InvokeArgumentEmitter(Ctx, Num, Converter, ParameterRecord, Ptr, Boundary, MethodBoundary, modules, ecState), MethodCalls, UniversalInvoke, modules, resolution);
        ObjectReferences = new ObjectReferenceEmitter(Ctx, modules);
        Transactions = new TransactionEmitter(Ctx, Places, SeqIo, ArgumentFacts);   // APPLY COMMIT, COMMIT, ROLLBACK; an item's area is the activation boundary's
        var reportClauses = new ReportClauseEmitter(Ctx, Cond, ecState);
        var reportVarying = new ReportVaryingEmitter(Ctx, Num, ecState, reportClauses);
        var reportPresence = new ReportPresenceEmitter(Ctx, Places, Cond, ecState, reportClauses, reportVarying);
        ReportControls = new ReportControlEmitter(Ctx, Num, Cond, Boundary, reportClauses);
        ReportSection = new ReportSectionEmitter(Ctx, ecState, Boundary, reportClauses, reportPresence,
            new ReportLineEmitter(Ctx, Converter, ecState, reportClauses, reportVarying, reportPresence), ReportControls,
            new ReportSumEmitter(Ctx, Num, ecState, reportClauses, reportVarying, reportPresence));
        ScreenSection = new ScreenSectionEmitter(Ctx, Num, Cond, NumericStore, ecState);   // the SCREEN SECTION's engines and the methods they call back
        ScreenStatements = new ScreenStatementEmitter(Ctx, Num, NumericStore, Raises, CheckingScopes, ecState, Statements);
        ClauseSubscripts = new ClauseSubscriptMembers(Ctx, Statements, clauseSubscriptMembers);   // a clause operand's evaluated subscript, a member of the class
        if (Ctx.Tree is { } tree) tree.Places.EvaluatedPosition = ClauseSubscripts.Call;
        ClassRefs = new ProgramClassRefs(dispatchState);
        DebugRunner = new DebugRunnerEmitter(Ctx, ClassRefs);
        Declaratives = new DeclarativeDispatchEmitter(Ctx, ecState, dispatchState, ClassRefs);
        Dispatch = new DispatchEmitter(Ctx, dispatchState, ClassRefs, DebugRunner, ReportSection, ScreenSection, SeqIo, KeyedIo, Declaratives, Statements, Transactions, Communication);
    }

    /// <summary>The cells of the unit's class that are properties, each to whether it is static: its own (<see cref="ObjectCellEmitter.CellProperties"/>) and the by-value bridges over a
    /// containing program's cells, which are instance properties (<c>ProgramClassEmitter.CellBridges</c>).</summary>
    private static IReadOnlyDictionary<string, bool> CellProperties(DataBindResult data, IReadOnlySet<string>? cellBridges)
    {
        var properties = new Dictionary<string, bool>(ObjectCellEmitter.CellProperties(data), StringComparer.Ordinal);
        foreach (var bridge in cellBridges ?? new HashSet<string>()) properties[bridge] = false;
        return properties;
    }
}
