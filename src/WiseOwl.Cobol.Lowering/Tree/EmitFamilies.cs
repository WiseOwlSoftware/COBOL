// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>How far a construct family has left the migration hatch (kb/Work PB6838 plan section 2.4, PB6855). The order is the admission floor's: a family
/// below the policy's floor declines the program (<see cref="Admission"/>).</summary>
public enum EmitFamilyStatus
{
    /// <summary>The family's members may still record raw text (<see cref="UnconvertedStatements"/>), which only the C# printer prints.</summary>
    Unconverted,
    /// <summary>Its members build only nodes, and both printers print every node kind it uses. An explicit <c>--backend cecil</c> or <c>srm</c> admits it.</summary>
    Converted,
    /// <summary>Promoted by evidence (the plan's section 4.5): <c>auto</c> prints it as IL.</summary>
    Lowered,
}

/// <summary>A source file, or one member of one, that a family owns (<see cref="EmitFamilyRow.Sources"/>). A family's ownership is per member: a file several
/// families share is partitioned by member, and analyzer WOCA0006 judges each raw-text site by the member that holds it (<c>ConvertedFamilyRawTextAnalyzer</c>, whose
/// <c>Owns</c> is the one statement of what a member source owns; DESIGN-emit-tree.md section 9).</summary>
/// <param name="File">The path under <c>src/WiseOwl.Cobol.Lowering</c>, with '/' separators.</param>
/// <param name="Member">The <c>Type.Member</c> the family owns of a file several families share, or null for the whole file. It owns the member keyed
/// <c>Type.Member(ParameterTypes)</c>, every overload of it, and every member of a nested type of that name; <c>ConvertedFamilySources.txt</c> writes it as
/// <c>path#Type.Member</c> (<see cref="TableEntry"/>).</param>
public readonly record struct FamilySource(string File, string? Member = null)
{
    /// <summary>This source as a line of <c>Tree/ConvertedFamilySources.txt</c>, the table analyzer WOCA0006 reads: the repository-relative path, and <c>#Type.Member</c> for a member source.</summary>
    public string TableEntry => "src/WiseOwl.Cobol.Lowering/" + File + (Member is null ? "" : "#" + Member);
}

/// <summary>One family's row of <see cref="EmitFamilies"/>.</summary>
/// <param name="Family">The family.</param>
/// <param name="Title">How a diagnostic and the listing name it.</param>
/// <param name="Status">How far it has left the hatch.</param>
/// <param name="Nodes">The bound-statement kinds it owns; empty for a property of the unit or a decision no statement states.</param>
/// <param name="Sources">The lowering's source it owns; a converted family's members are written against <c>EmitBuilder</c> and a member of one may not record raw text.</param>
public sealed record EmitFamilyRow(EmitFamily Family, string Title, EmitFamilyStatus Status, ImmutableArray<Type> Nodes, ImmutableArray<FamilySource> Sources);

/// <summary>
/// THE CONSTRUCT FAMILIES, AS DATA (kb/Work PB6838 plan section 2.4, PB6855; docs/rearchitecture/DESIGN-emit-tree.md): one row per <see cref="EmitFamily"/>, the CIL back ends'
/// former coverage table moved here and split. A row says what a family owns (the bound-statement kinds, the lowering's source) and how far it has left the migration hatch
/// (<see cref="EmitFamilyStatus"/>). <see cref="Admission"/> reads the statuses, analyzer WOCA0006 reads the Converted and Lowered rows' <see cref="Sources"/> (as
/// <c>Tree/ConvertedFamilySources.txt</c>), and a program's back-end composition keys <see cref="EmitFamilyStatuses.Fingerprint"/>. A family moves up one row flip at a
/// time; demotion is one flip back. The CIL witnesses (<c>CilWitnesses</c>, <c>CilRefusalWitnesses</c>) prove a Converted family's programs run under both writers as
/// they run under the C# back end, and that a program waiting on a family is refused naming it. A shared renderer no row names (<c>PlaceRenderer</c>'s siblings in <c>Roslyn/RuntimeApi.cs</c>, <c>Roslyn/LocalNames.cs</c>) is partitioned by member
/// as each family's package converts its members.
/// </summary>
public static class EmitFamilies
{
    /// <summary>Every family but <see cref="EmitFamily.None"/> and the hatch's own <see cref="EmitFamily.Unconverted"/>, in <see cref="EmitFamily"/> order.</summary>
    public static ImmutableArray<EmitFamilyRow> All { get; } =
    [
        Unit(EmitFamily.ProgramShell, "program definitions",
            [
                S("ProgramEmitter.cs"),
                // every member but the door, ClassBody (kb/Work PB6939, PB6906 decision 9)
                .. M("ProgramClassEmitter.cs", "ProgramClassEmitter", "ProgramClassEmitter", "EmitProgramClass", "ActivateBody", "QualifiedClassName", "FormalPresence",
                    "GlobalPresence", "ReferenceBridges", "IsByReference", "GlobalBridge", "Anchored", "OutTo", "AreaCarrier", "Note", "ChainHasGlobalUse", "EmitRunGlobalUse"),
                // every member but the three doors, EmitDispatcher, EmitDispatchMethod and EmitUseMachinery (kb/Work PB6906 decision 9)
                .. M("DispatchEmitter.cs", "DispatchEmitter", "Dispatcher", "DispatchBody", "UseMachinery", "EmitDebugRunner", "DebugFields", "RunDebugMethod", "DispatchMethod",
                    "BoundedDispatch", "LastElementPc", "Param", "AddRun", "This", "UnitSelf", "Field", "Set", "ContainsNextSentence", "HasNextSentence", "UseProcedureExitFilter",
                    "ProgramDoors", "BodyDoors", "UseDoors", "LocalUse"),
                S("HostEntryEmitter.cs"),
                // every member but EmitEntryWrapper, the door of a formal the MOVE's record builder writes as text (kb/Work PB6906 decision 9)
                .. M("ModuleRegistrarEmitter.cs", "ModuleRegistrarEmitter", "EmitModuleRegistrar", "RegisterUnit", "Registration", "Call", "EmitMain", "EmitEmptyEntry"),
                S("UnitEmitters.cs"), S("UseTierEmitter.cs"), S("Roslyn/ObjectComputerEmit.cs"), S("Roslyn/CollationEmit.cs"), S("Emit/RangeCollationFields.cs"),
            ]).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.ContainedAndAttributedPrograms, "contained, COMMON, INITIAL and RECURSIVE programs").At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.FunctionsAndPrototypes, "function definitions and prototypes").At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.ObjectOrientedUnits, "class, interface and method definitions"),
        Unit(EmitFamily.ParametersAndLinkage, "parameters, RETURNING, LINKAGE and LOCAL-STORAGE data", S("ActivatedFormalEmitter.cs"), S("ActivationDescriptionTree.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.ZonedIntegerData, "numeric DISPLAY integer data items", S("DataDivision/ValueInitializer.cs"), S("DataDivision/NumProfileTree.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.AlphanumericData, "alphanumeric data items", S("DataDivision/FieldInitializer.cs"), S("Roslyn/FigurativeLiterals.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.GroupRecords, "group items and records",
            [
            S("DataDivision/RecordStructEmitter.cs"), S("DataDivision/GroupImageCodec.cs"), S("DataDivision/PhysicalModel.cs"), S("DataDivision/GroupValueSlicer.cs"), S("DataDivision/SeedNodes.cs"),
            S("DataDivision/ImageInitializer.cs"), S("DataDivision/InitialStateBackground.cs"), S("DataDivision/DataEmitter.cs"), S("GroupAtomTable.cs"),
            // every member but the door Expr, the one place a converted member's record-area image still becomes text (kb/Work PB6977)
            .. M("Emit/RecordAreaImage.cs", "RecordAreaImage", "UsesWholeTable", "Of", "TryNode", "Node", "Text", "Extents", "SendImage", "SendExtents", "IsVarGroupRecord", "CurrentRecord",
                "CurrentRecordLength"),
            S("Emit/StorageImage.cs"), S("DataDivision/GroupImageMembers.cs"), S("DataDivision/GroupVarMembers.cs"), S("DataDivision/LeafVectorMembers.cs"),
            S("DataDivision/StructScope.cs"), S("DataDivision/RecordStructMembers.cs"),
            ]).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.Tables, "tables (OCCURS)",
            [
                S("DataDivision/OccurrenceRunEmit.cs"),
                S("Verbs/TableHoldEmitter.cs"),
                S("Roslyn/PositionRenderer.cs"),
            ]).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.EditedData, "edited data items", S("Emit/NumValue.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.BinaryPackedData, "binary and packed-decimal data items", S("Emit/NumNodes.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.FloatingData, "floating-point data items").At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.NationalAndBooleanData, "national, boolean and bit data items", S("DataDivision/BitImageCodec.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.ConditionNames, "condition-names", S("Emit/MembershipRenderer.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.ExternalAndGlobalData, "EXTERNAL, GLOBAL, BASED and static storage", S("EmitterState.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.FilesAndDeclaratives, "files and declaratives",
            [.. M("Verbs/SequentialIoEmitter.cs", "SequentialIoEmitter", "EmitImageInto", "EmitStoreFileStatus"), .. M("Verbs/KeyedIoEmitter.cs", "KeyedIoEmitter", "EmitRegistration", "AlternateRegistrations", "ConnectorKeyIndex", "KeyDescriptorOrder", "KeySegments", "KeyWindows", "KeyWindow", "CollationLit")]),
        Unit(EmitFamily.ExceptionMachinery, "exception-condition checking", S("EcEmitter.cs"), S("EcRaiseSites.cs"), S("ExceptionSelectionEmitter.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.ReportScreenCommunicationSections, "the REPORT, SCREEN and COMMUNICATION sections",
            // the report's engine construction, presence probes and compose methods: every member of the report writer's file but the statements' (the ReportWriter row)
            [.. M("Verbs/ReportWriterEmitter.cs", "ReportWriterEmitter", "Data", "EmitReportMembers", "Note", "PlanOf", "EmitPresenceProbe", "PresenceSlotCount", "EmitCompose",
                "EmitFieldPlacements", "EmitAnchorSeeds", "RepetitionTest", "LinePresent", "EmitVaryingCounters", "VaryValue", "VaryInteger", "PresentExpr", "EmitSteps", "StepsText",
                "StepsOf", "InnerOf", "FieldImage", "UnderPresentingChecking", "RenderChecked", "KeptOnProhibitedInexact", "TransferImage", "FieldReferenceSource", "FieldComputeSource",
                "EmitReportConstruction", "SumAddition", "RegisterCrossEngineAdditions", "RolledRegistration", "InDependencyOrder", "RegisterInDefinitionOrder", "RegisterRolled")]),
        Unit(EmitFamily.Debugging, "debugging declaratives", S("Verbs/DebugTriggerEmitter.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.Repository, "the external repository", S("PublishedRecordEmitter.cs"), S("RepositoryAttributeRenderer.cs")),

        Row(EmitFamily.Display, "the DISPLAY statement", [typeof(BoundDisplay)],
            S("Verbs/AcceptDisplayEmitter.cs", "AcceptDisplayEmitter.EmitDisplay"), S("Verbs/DisplayNodes.cs"), S("Emit/DisplayDeviceText.cs"), S("Emit/FunctionDeviceText.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.Accept, "the ACCEPT statement", [typeof(BoundAccept)],
            S("Verbs/AcceptDisplayEmitter.cs", "AcceptDisplayEmitter.EmitAccept"), S("Verbs/AcceptDisplayEmitter.cs", "AcceptDisplayEmitter.EmitAcceptDevice"),
            S("Verbs/AcceptDisplayEmitter.cs", "AcceptDisplayEmitter.EmitAcceptTemporal"), S("Verbs/AcceptNodes.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.Move, "the MOVE statement", [typeof(BoundMove), typeof(BoundCorresponding)],
            [
                // every member but the doors, the text stores of the shapes the unconverted place and data families still render (kb/Work PB6939, PB6906 decision 9)
                .. M("Verbs/MoveEmitter.cs", "MoveEmitter", "Emit", "EmitReceiver", "TryNode", "EmitElementMoves", "ElementLoopHeadOf", "ElementLoop", "ElementLoopHead",
                    "TryOverlapPrefill", "TryInPlaceStore", "GroupRoute"),
                S("Verbs/ElementaryMoveConverter.cs"), S("Verbs/AlphanumericMove.cs"), S("Verbs/NumericMove.cs"), S("Verbs/ComputedNumericMove.cs"), S("Verbs/GroupMove.cs"), S("Verbs/ZeroLengthItemMove.cs"),
                S("Verbs/MovedRecordBuilder.cs"),
                // every member but the doors DeferredText and HoistText
                .. M("Verbs/CorrespondingEmitter.cs", "CorrespondingEmitter", "Emit", "Deferred", "DeferralRegion", "PendingName", "EmitHoists"),
            ]).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.Arithmetic, "the arithmetic statements",
            [typeof(BoundAddTo), typeof(BoundAddGiving), typeof(BoundSubtractFrom), typeof(BoundSubtractGiving),
             typeof(BoundMultiplyBy), typeof(BoundMultiplyGiving), typeof(BoundDivideInto), typeof(BoundDivideGiving),
             typeof(BoundDivideRemainder), typeof(BoundCompute), typeof(BoundComputeBoolean), typeof(BoundPositionValue)],
            [S("Verbs/ArithmeticEmitter.cs"), S("Verbs/ArithmeticEmitter.SizeError.cs"), S("Verbs/ArithmeticEmitter.Stores.cs"), S("Verbs/ArithmeticEmitter.Remainder.cs"),
            // the node pair and its private statement run; EmitPair and EmitNot are the text twins the unconverted verbs still call (Doors)
            .. M("Verbs/ConditionalPhrase.cs", "ConditionalPhrase", "Pair", "Not", "Imperative")]).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.Termination, "the STOP, GOBACK and EXIT PROGRAM statements",
            [typeof(BoundStop), typeof(BoundStopLiteral), typeof(BoundGoback), typeof(BoundExitProgram)], S("Verbs/TerminationNodes.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.IfAndEvaluate, "the IF and EVALUATE statements",
            [typeof(BoundIf), typeof(BoundEvaluate), typeof(BoundNextSentence), typeof(BoundNop), typeof(BoundContinueAfter), typeof(BoundSequence),
             typeof(BoundImplicitSeries), typeof(BoundReceiverBrackets)],
            [
                S("Verbs/EvaluateEmitter.cs"), S("Verbs/StatementNodes.cs"),
                // every member but the door Receive, whose stores other families still write as text around the statement's size-error flag (kb/Work PB6838 package 2-7)
                .. M("Verbs/ReceiverBracketEmitter.cs", "ReceiverBracketEmitter", "Emit", "Identify", "Settle", "HasBrackets", "Settles", "ClosesAfterStore", "Unsettled", "Find", "Scope"),
            ]).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.PerformAndGoTo, "the PERFORM, GO TO and EXIT statements",
            [typeof(BoundInlinePerform), typeof(BoundOutOfLinePerform), typeof(BoundGoTo), typeof(BoundExitParagraph), typeof(BoundExitSection), typeof(BoundExitPerform)],
            S("Verbs/ControlFlowEmitter.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.Search, "the SEARCH statement", [typeof(BoundSearch)], S("Verbs/SearchEmitter.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.AlterAndGoToDepending, "the ALTER and GO TO DEPENDING statements",
            [typeof(BoundAlter), typeof(BoundGoToDepending), typeof(BoundGoToAlterable)], S("Verbs/AlterSwitchEmitter.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.Set, "the SET statement",
            [typeof(BoundSetConditions), typeof(BoundSetSwitches), typeof(BoundSetTo), typeof(BoundSetUpDown),
             typeof(BoundSetCapacity), typeof(BoundSetSize), typeof(BoundSetContent), typeof(BoundHoldTableAll)],
            [
                // every member but the doors (the text stores of the shapes the unconverted place and numeric lanes still render, and the stores PERFORM VARYING and SEARCH ride) and
                // the pointer statements', which PointersAndAllocation owns
                .. M("Verbs/SetEmitter.cs", "SetEmitter", "SetEmitter", "EmitSetTo", "WriteNodes", "SetIndexTableRange", "IdentifiedAtStore", "EmitSetUpDown", "EmitSetCapacity",
                    "EmitSetSize", "EmitSetContent", "EmitSet", "ConditionLiteral", "TakesGroupImage", "Data", "SetSizeCall", "LandingNames"),
                S("Verbs/SetNodes.cs"),
            ]).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.PointersAndAllocation, "pointers, ALLOCATE and FREE",
            [typeof(BoundSetPointer), typeof(BoundSetProgramPointer), typeof(BoundSetFunctionPointer), typeof(BoundSetFunctionAddress), typeof(BoundSetEntry),
             typeof(BoundSetPointerUpDown), typeof(BoundAllocate), typeof(BoundFree)],
            [
                S("Verbs/PtrEmitter.cs"), S("Roslyn/PlaceTreeAddresses.cs"),
                .. M("Verbs/SetEmitter.cs", "SetEmitter", "EmitSetPointer", "PointerAmountName", "EmitSetProgramPointer", "EmitSetFunctionPointer", "EmitSetMessageTag"),
            ]).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.StringHandling, "the INSPECT, STRING and UNSTRING statements",
            [typeof(BoundInspect), typeof(BoundStringStmt), typeof(BoundUnstringStmt), typeof(BoundIdentify)], S("Verbs/InspectEmitter.cs"), S("Verbs/StringEmitter.cs"), S("Emit/CharacterOperands.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.InitializeAndValidate, "the INITIALIZE and VALIDATE statements",
            [typeof(BoundInitialize), typeof(BoundValidate)], S("Verbs/InitializeEmitter.cs"), S("Verbs/ValidateEmitter.cs")),
        Row(EmitFamily.FileInputOutput, "the input-output statements",
            [typeof(BoundOpen), typeof(BoundClose), typeof(BoundUnlock), typeof(BoundWrite), typeof(BoundRead), typeof(BoundRewrite), typeof(BoundKeyedRead),
             typeof(BoundKeyedWrite), typeof(BoundKeyedRewrite), typeof(BoundKeyedDelete), typeof(BoundKeyedStart), typeof(BoundKeyedDeleteFile)],
            // the sequential WRITE and REWRITE; the rest of the input-output emitters are the files' text until their members convert (the FilesAndDeclaratives unit)
            [.. M("Verbs/WriteEmitter.cs", "WriteEmitter", "EmitWrite", "EmitRewrite", "AdvanceArg", "RewriteLengthArg", "LinesExpr"),
             .. M("Verbs/ReadEmitter.cs", "ReadEmitter", "EmitRead", "FlagName"), S("Verbs/OpenCloseEmitter.cs"), S("Verbs/ReleasedRecordEmitter.cs"), S("Verbs/IoStatusClass.cs"), S("Verbs/RecordAreaStore.cs"),
             .. M("Verbs/SequentialIoEmitter.cs", "SequentialIoEmitter", "OpenClose", "Write", "Read", "Released", "Registration", "EmitUseHook", "EmitPlainIoCheck", "IoCheckCall", "EmitIoCheckEc", "EmitItem8Question", "CheckingEnabled", "EmitItem8Rollback", "Item8Applies", "EmitForeignFileIoCheck", "ForeignFileCheckedApart", "EmitUncoveredFatalTermination", "EmitNotPhrase", "InvalidPhrase", "LinageOpExpr", "RuntimeSharing", "RenderRetry", "RetryTimes", "RetrySeconds", "RuntimeRecordLock", "VaryingDepending", "VaryingLengthArg", "FloorLengthArg", "EmitRecordAreaStore", "AreaCharacterViewFor", "UseHookResult", "UncoveredFatal", "PlainIoCheck"),
             .. M("Verbs/KeyedIoEmitter.cs", "KeyedIoEmitter", "EmitRead", "EmitWrite", "EmitRewrite", "EmitDelete", "EmitDeleteFile", "EmitStart", "StartLength", "Rrn")]).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.SortAndMerge, "the SORT, MERGE, RELEASE and RETURN statements",
            [typeof(BoundSort), typeof(BoundTableSort), typeof(BoundMerge), typeof(BoundRelease), typeof(BoundReturn)], S("Verbs/SortEmitter.cs")),
        Row(EmitFamily.ReportWriter, "the report writer statements",
            [typeof(BoundInitiate), typeof(BoundGenerate), typeof(BoundTerminate), typeof(BoundSuppress)],
            [
                // the statements and the USE BEFORE REPORTING selectors they hand the engine; the report's own members and compose methods are the REPORT section's text
                .. M("Verbs/ReportWriterEmitter.cs", "ReportWriterEmitter", "EmitInitiate", "EmitGenerate", "EmitTerminate", "EmitSuppress", "EmitPresenting", "SelectorArgument", "Engine",
                    "Builder", "ChainSelects", "EmitBeforeReportingSelectors", "EmitMethodBeforeReportingSelectors", "LocalSelectorText", "SelectorBody", "SelectorMethod",
                    "SelectorParameters", "SelectorName", "SelectorField"),
            ]).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.InterProgramCommunication, "the CALL and CANCEL statements", [typeof(BoundCallProgram), typeof(BoundCancel)], S("Verbs/CallEmitter.cs"),
            S("Verbs/CallArgumentNodes.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.ObjectOrientedStatements, "the object-oriented statements",
            [typeof(BoundInvoke), typeof(BoundInvokeUniversal), typeof(BoundInvokeNull), typeof(BoundSetObjectRef), typeof(BoundObjectView), typeof(BoundSelfReference),
             typeof(BoundMethodReturn), typeof(BoundRaiseObject)],
            S("Verbs/OoEmitter.cs")),
        Row(EmitFamily.ExceptionStatements, "the exception-condition statements",
            [typeof(BoundEcChecked), typeof(BoundRaise), typeof(BoundResume), typeof(BoundSetLastException), typeof(BoundExceptionPerform), typeof(BoundDebugTriggered),
             typeof(BoundActivationSite)], S("Verbs/ExceptionPerformEmitter.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.MessagingAndTransactions, "the messaging, communication and transaction statements",
            [typeof(BoundCommunicationStatement), typeof(BoundSendToServer), typeof(BoundSendResponse), typeof(BoundReceiveMessage), typeof(BoundSetMessageTag),
             typeof(BoundCommitRollback)],
            S("Verbs/CommunicationEmitter.cs"), S("Verbs/MessagingEmitter.cs"), S("Verbs/TransactionEmitter.cs")).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.Locale, "the SET LOCALE statement", [typeof(BoundSetLocale), typeof(BoundSaveLocale)],
            [.. M("Verbs/SetEmitter.cs", "SetEmitter", "EmitSetLocale", "EmitSaveLocale")]).At(EmitFamilyStatus.Converted),
        Row(EmitFamily.BinderResidue, "a statement the binder refused or deferred", [typeof(BoundUnsupported), typeof(BoundDeferredToExpansion), typeof(BoundRejected)], S("Verbs/BinderResidueNodes.cs")).At(EmitFamilyStatus.Converted),

        Unit(EmitFamily.Conditions, "conditions", S("Emit/ConditionRenderer.cs"), S("Emit/ClassConditionRenderer.cs"), S("Emit/ConditionNodes.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.IntrinsicFunctions, "intrinsic functions", S("Emit/IntrinsicRenderer.cs"), S("Emit/IntrinsicRenderer.Nodes.cs"), S("Emit/IntrinsicNodes.cs"),
            S("Emit/IntrinsicBodies.cs"), S("Emit/IntrinsicCarrierBodies.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.PlaceAccess, "data place access",
            S("Roslyn/PlaceRenderer.cs"), S("Roslyn/ReceiverContext.cs"), S("Roslyn/PlaceIdentification.cs"), S("Emit/OperandText.cs"), S("Emit/SendingRef.cs"),
            S("Verbs/ReceivingStore.cs"), S("Roslyn/PlaceTree.cs"), S("Roslyn/PlaceTreeRegisters.cs"), S("Roslyn/PlaceFacts.cs")).At(EmitFamilyStatus.Converted),
        Unit(EmitFamily.NumericExpressions, "numeric expressions", S("Emit/NumericRenderer.cs")).At(EmitFamilyStatus.Converted),
    ];

    private static readonly Dictionary<Type, EmitFamilyRow> s_byNode = All
        .SelectMany(static row => row.Nodes.Select(node => (node, row)))
        .ToDictionary(static pair => pair.node, static pair => pair.row);

    /// <summary>The row of <paramref name="family"/>. The hatch's <see cref="EmitFamily.Unconverted"/> and <see cref="EmitFamily.None"/> have none: they are no construct family.</summary>
    public static EmitFamilyRow Of(EmitFamily family) =>
        family is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions
            ? All[(int)family - (int)EmitFamily.ProgramShell]
            : throw new ArgumentOutOfRangeException(nameof(family), family, "no construct family has this value");

    /// <summary>The family that owns the bound statement <paramref name="statement"/>. A statement kind no row owns is a defect of this table, and it throws: the lowering
    /// never guesses a family.</summary>
    public static EmitFamilyRow Of(BoundStatement statement) =>
        s_byNode.TryGetValue(statement.GetType(), out EmitFamilyRow? row) ? row
            : throw new InvalidOperationException($"the bound statement {statement.GetType().Name} belongs to no construct family (EmitFamilies.All)");

    /// <summary>Every family's source, as (family, source), in table order.</summary>
    public static IEnumerable<(EmitFamily Family, FamilySource Source)> Sources => All.SelectMany(static row => row.Sources.Select(source => (row.Family, source)));

    /// <summary>⛔ THE DOORS (kb/Work PB6906 decision 9): the raw-text members of a file the table splits by member that NO family owns, each one a member that opens the runs of
    /// text its unconverted producers write and hands them to a converted family's builders; it leaves this list when its producers convert. A member of a split file that writes raw text
    /// is a family's (a row names it) or a door (named here): <c>EmitFamiliesSplitFileDriftTests</c> holds that every raw-text member of a split file is exactly one of the two, so a
    /// split that leaves a raw-text member out cannot let it escape conversion unseen.</summary>
    public static ImmutableArray<FamilySource> Doors { get; } =
    [
        S("DispatchEmitter.cs", "DispatchEmitter.EmitDispatcher"), S("DispatchEmitter.cs", "DispatchEmitter.EmitDispatchMethod"), S("DispatchEmitter.cs", "DispatchEmitter.EmitUseMachinery"),
        S("ModuleRegistrarEmitter.cs", "ModuleRegistrarEmitter.EmitEntryWrapper"), S("ProgramClassEmitter.cs", "ProgramClassEmitter.ClassBody"),
        S("Verbs/AcceptDisplayEmitter.cs", "AcceptDisplayEmitter.DisplayText"), S("Verbs/AcceptDisplayEmitter.cs", "AcceptDisplayEmitter.AcceptDeviceText"),
        S("Verbs/AcceptDisplayEmitter.cs", "AcceptDisplayEmitter.AcceptClockText"), S("StatementDoor.cs", "StatementDoor.Capture"), S("Roslyn/UnconvertedCallerStoreHole.cs", "UnconvertedCallerStoreHole.TryWrite"),
        .. M("Verbs/MoveEmitter.cs", "MoveEmitter", "ZeroLengthItemText", "ElementMovesText", "EmitStore", "EmitOverlapStore", "EmitInPlaceStore", "EmitGroupToElementaryMove",
            "EmitGroupMove", "VariableLengthGroupMove"),
        .. M("Verbs/CorrespondingEmitter.cs", "CorrespondingEmitter", "DeferredText", "HoistText"),
        S("Verbs/StringHandlingDoors.cs"), S("Emit/CharacterOperandDoors.cs"), S("Verbs/SearchDoors.cs"), S("Verbs/InitializeDoors.cs"),
        S("Verbs/MessagingDoors.cs"), S("Verbs/ReportWriterDoors.cs"), S("Verbs/FileDoors.cs"),
        .. M("Verbs/SetEmitter.cs", "SetEmitter", "SetToText", "SetUpDownText", "SetCapacityText", "SetSizeText", "SetIeeeText", "SetConditionsText", "SetLocaleText", "SaveLocaleText",
            "LandAmount", "StoreSetTarget", "AugmentSetTargetText", "CsLiteral"),
        S("Verbs/ControlFlowDoors.cs"), S("Verbs/ReceiverBracketEmitter.cs", "ReceiverBracketEmitter.Receive"),
        S("Verbs/ArithmeticEmitter.Text.cs"), .. M("Verbs/ConditionalPhrase.cs", "ConditionalPhrase", "EmitPair", "EmitNot"),
        S("Verbs/DebugDoors.cs"), S("EcDoors.cs"), S("ExceptionSelectionDoors.cs"), S("Verbs/ExceptionPerformDoors.cs"),
        // the pointer, CALL, CANCEL and activation families' doors (wave D2)
        S("Verbs/InterProgramDoors.cs"), S("Verbs/CallEmitter.Doors.cs"), S("Verbs/PtrEmitter.Doors.cs"), S("EmitterState.Doors.cs"),
    ];

    /// <summary>The members of a file several owners share that a family owns, each <c>type.member</c>: a member the list leaves out is no family's, as
    /// a door is (kb/Work PB6906 decision 9: a member that opens the runs of text its unconverted producers write belongs to no family until they convert; <see cref="Doors"/> lists them).</summary>
    private static IEnumerable<FamilySource> M(string file, string type, params string[] members) => members.Select(member => S(file, type + "." + member));

    private static EmitFamilyRow Unit(EmitFamily family, string title, params ImmutableArray<FamilySource> sources) =>
        new(family, title, EmitFamilyStatus.Unconverted, [], sources);

    private static EmitFamilyRow Row(EmitFamily family, string title, ImmutableArray<Type> nodes, params ImmutableArray<FamilySource> sources) =>
        new(family, title, EmitFamilyStatus.Unconverted, nodes, sources);

    private static FamilySource S(string file, string? member = null) => new(file, member);

    /// <summary>The row <paramref name="row"/> moved to <paramref name="status"/>: a row flip (the evidence for it is its family's tests under both IL writers).</summary>
    private static EmitFamilyRow At(this EmitFamilyRow row, EmitFamilyStatus status) => row with { Status = status };
}

/// <summary>
/// A SNAPSHOT OF EVERY FAMILY'S STATUS (kb/Work PB6855): what <see cref="Admission"/> and <c>AutoBackend</c> read, and what a back end's cache composition keys
/// (<see cref="Fingerprint"/>). <see cref="Current"/> is <see cref="EmitFamilies.All"/>'s; <see cref="With"/> is how a test states a table in which a family has moved, without
/// editing the table.
/// </summary>
public sealed class EmitFamilyStatuses
{
    private readonly ImmutableArray<EmitFamilyStatus> _status;

    private EmitFamilyStatuses(ImmutableArray<EmitFamilyStatus> status) => _status = status;

    /// <summary>The statuses <see cref="EmitFamilies.All"/> states.</summary>
    public static EmitFamilyStatuses Current { get; } = new([.. EmitFamilies.All.Select(static row => row.Status)]);

    /// <summary>The status of <paramref name="family"/>. The hatch's own family is <see cref="EmitFamilyStatus.Unconverted"/> by definition.</summary>
    public EmitFamilyStatus Of(EmitFamily family) =>
        family == EmitFamily.Unconverted ? EmitFamilyStatus.Unconverted
        : family is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions ? _status[(int)family - (int)EmitFamily.ProgramShell]
        : throw new ArgumentOutOfRangeException(nameof(family), family, "no construct family has this value");

    /// <summary>Whether any family is <see cref="EmitFamilyStatus.Lowered"/>: false means <c>auto</c> is the C# back end exactly (the plan's F9), and no IL printer is ever constructed.</summary>
    public bool AnyLowered => _status.Contains(EmitFamilyStatus.Lowered);

    /// <summary>These statuses with <paramref name="family"/> at <paramref name="status"/>.</summary>
    public EmitFamilyStatuses With(EmitFamily family, EmitFamilyStatus status)
    {
        _ = Of(family);
        return new(_status.SetItem((int)family - (int)EmitFamily.ProgramShell, status));
    }

    /// <summary>The statuses as a short stable text: the first 12 hex digits of the SHA-256 of <c>Family=Status</c> lines. Part of a composition, so a promotion or a demotion is a different compiler.</summary>
    public string Fingerprint
    {
        get
        {
            var text = new StringBuilder();
            foreach (EmitFamilyRow row in EmitFamilies.All)
                text.Append(row.Family.ToString()).Append('=').Append(Of(row.Family).ToString()).Append('\n');
            return Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(text.ToString())))[..12].ToLowerInvariant();
        }
    }
}
