// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Backend.Cil.Families;

/// <summary>How much of a construct family the CIL lowering compiles.</summary>
public enum CilFamilyStatus
{
    /// <summary>Nothing: every program that uses the family is refused by name.</summary>
    Refused,
    /// <summary>Some shapes: the others are refused, each by the family's name and the shape's.</summary>
    Partial,
    /// <summary>Every shape.</summary>
    Lowered,
}

/// <summary>The construct families the CIL back ends' coverage is counted in (kb/Work PB6834; DESIGN-backend-abstraction
/// section 3.6). A family is a set of bound-statement kinds, or a property of a source unit that no statement states
/// (its data, its files, its place among the group's units). A program that uses a family the lowering does not
/// compile is REFUSED with a diagnostic that names the family; it is never compiled to something else.</summary>
public enum CilFamily
{
    // ── Properties of the unit and its data ─────────────────────────────────────────────────────────────────────
    /// <summary>The unit itself: one outermost program, its class, activation, dispatcher, host entry and registration.</summary>
    ProgramShell,
    /// <summary>Programs contained in another, and COMMON, INITIAL and RECURSIVE programs.</summary>
    ContainedAndAttributedPrograms,
    /// <summary>FUNCTION-ID units and program or function prototypes.</summary>
    FunctionsAndPrototypes,
    /// <summary>CLASS-ID and INTERFACE-ID units, methods, and parameterized definitions.</summary>
    ObjectOrientedUnits,
    /// <summary>PROCEDURE DIVISION USING and RETURNING, and the LINKAGE and LOCAL-STORAGE sections.</summary>
    ParametersAndLinkage,
    /// <summary>Elementary numeric items of usage DISPLAY held as native integers.</summary>
    ZonedIntegerData,
    /// <summary>Every other data description: groups, tables, REDEFINES, alphanumeric, national, edited, binary, packed,
    /// floating, pointer, object and bit items, condition-names, and EXTERNAL or GLOBAL data.</summary>
    OtherData,
    /// <summary>Files: the FILE SECTION, file-control entries and declaratives.</summary>
    FilesAndDeclaratives,
    /// <summary>The exception-condition machinery: checking TURNed on, last-exception state, and what it wraps statements in.</summary>
    ExceptionMachinery,
    /// <summary>The REPORT SECTION, the SCREEN SECTION and the COMMUNICATION SECTION.</summary>
    ReportScreenCommunicationSections,
    /// <summary>Debugging: USE FOR DEBUGGING and debugging lines' triggers.</summary>
    Debugging,
    /// <summary>The external repository: imported classes, interfaces and expansions, and published signatures beyond the
    /// program's own record.</summary>
    Repository,

    // ── Statements ──────────────────────────────────────────────────────────────────────────────────────────────
    /// <summary>DISPLAY.</summary>
    Display,
    /// <summary>ACCEPT.</summary>
    Accept,
    /// <summary>MOVE, and MOVE, ADD and SUBTRACT CORRESPONDING.</summary>
    Move,
    /// <summary>ADD, SUBTRACT, MULTIPLY, DIVIDE and COMPUTE.</summary>
    Arithmetic,
    /// <summary>STOP, GOBACK and EXIT PROGRAM.</summary>
    Termination,
    /// <summary>IF, EVALUATE, PERFORM, GO TO, SEARCH, ALTER, CONTINUE, NEXT SENTENCE and the EXIT statements.</summary>
    ControlFlow,
    /// <summary>SET of conditions, switches, indexes, capacities, sizes and content.</summary>
    Set,
    /// <summary>Pointers and dynamic storage: SET of addresses, program and function pointers, ALLOCATE and FREE.</summary>
    PointersAndAllocation,
    /// <summary>INSPECT, STRING and UNSTRING.</summary>
    StringHandling,
    /// <summary>INITIALIZE and VALIDATE.</summary>
    InitializeAndValidate,
    /// <summary>OPEN, CLOSE, READ, WRITE, REWRITE, DELETE, START and UNLOCK.</summary>
    FileInputOutput,
    /// <summary>SORT, MERGE, RELEASE and RETURN.</summary>
    SortAndMerge,
    /// <summary>INITIATE, GENERATE, TERMINATE and SUPPRESS.</summary>
    ReportWriter,
    /// <summary>CALL and CANCEL.</summary>
    InterProgramCommunication,
    /// <summary>INVOKE, object references, object views and method return.</summary>
    ObjectOrientedStatements,
    /// <summary>RAISE, RESUME, exception-checked statements and exception PERFORM.</summary>
    ExceptionStatements,
    /// <summary>SEND, RECEIVE, the communication statements, COMMIT and ROLLBACK.</summary>
    MessagingAndTransactions,
    /// <summary>SET LOCALE and the locale save.</summary>
    Locale,
    /// <summary>Nodes that never reach a back end in a program that compiled: a refused or unsupported statement, one
    /// deferred to an expansion.</summary>
    BinderResidue,
}

/// <summary>One family's row of the coverage table.</summary>
/// <param name="Family">The family.</param>
/// <param name="Title">How a diagnostic names it.</param>
/// <param name="Status">How much of it the lowering compiles.</param>
/// <param name="Nodes">The bound-statement kinds it owns; empty for a property of the unit.</param>
public sealed record CilFamilyRow(CilFamily Family, string Title, CilFamilyStatus Status, ImmutableArray<Type> Nodes);

/// <summary>
/// THE COVERAGE OF THE CIL LOWERING, AS DATA (kb/Work PB6834; DESIGN-backend-abstraction section 3.6). One row per
/// <see cref="CilFamily"/>: its status and the bound-statement kinds it owns. The lowering asks this table which family
/// a statement it cannot compile belongs to, so the refusal a user reads and the count a report states come from one
/// place. <c>CilCoverageDriftTests</c> holds it: every concrete bound statement belongs to exactly one family; every
/// family that is <see cref="CilFamilyStatus.Lowered"/> or <see cref="CilFamilyStatus.Partial"/> has a witness program
/// that compiles under both writers and runs as the C# back end's does; every family that is
/// <see cref="CilFamilyStatus.Refused"/> or <see cref="CilFamilyStatus.Partial"/> has a witness that is refused by its
/// title. Lowering the next family is: write its arms, change its status here, and the tests demand its witnesses.
/// </summary>
public static class CilFamilies
{
    /// <summary>Every family, in <see cref="CilFamily"/> order.</summary>
    public static ImmutableArray<CilFamilyRow> All { get; } =
    [
        Unit(CilFamily.ProgramShell, "program definitions", CilFamilyStatus.Partial),
        Unit(CilFamily.ContainedAndAttributedPrograms, "contained, COMMON, INITIAL and RECURSIVE programs", CilFamilyStatus.Refused),
        Unit(CilFamily.FunctionsAndPrototypes, "function definitions and prototypes", CilFamilyStatus.Refused),
        Unit(CilFamily.ObjectOrientedUnits, "class, interface and method definitions", CilFamilyStatus.Refused),
        Unit(CilFamily.ParametersAndLinkage, "parameters, RETURNING, LINKAGE and LOCAL-STORAGE data", CilFamilyStatus.Refused),
        Unit(CilFamily.ZonedIntegerData, "numeric DISPLAY integer data items", CilFamilyStatus.Partial),
        Unit(CilFamily.OtherData, "data descriptions other than elementary numeric DISPLAY integers", CilFamilyStatus.Refused),
        Unit(CilFamily.FilesAndDeclaratives, "files and declaratives", CilFamilyStatus.Refused),
        Unit(CilFamily.ExceptionMachinery, "exception-condition checking", CilFamilyStatus.Refused),
        Unit(CilFamily.ReportScreenCommunicationSections, "the REPORT, SCREEN and COMMUNICATION sections", CilFamilyStatus.Refused),
        Unit(CilFamily.Debugging, "debugging declaratives", CilFamilyStatus.Refused),
        Unit(CilFamily.Repository, "the external repository", CilFamilyStatus.Refused),

        Row(CilFamily.Display, "the DISPLAY statement", CilFamilyStatus.Partial, typeof(BoundDisplay)),
        Row(CilFamily.Accept, "the ACCEPT statement", CilFamilyStatus.Refused, typeof(BoundAccept)),
        Row(CilFamily.Move, "the MOVE statement", CilFamilyStatus.Partial, typeof(BoundMove), typeof(BoundCorresponding)),
        Row(CilFamily.Arithmetic, "the arithmetic statements", CilFamilyStatus.Partial,
            typeof(BoundAddTo), typeof(BoundAddGiving), typeof(BoundSubtractFrom), typeof(BoundSubtractGiving),
            typeof(BoundMultiplyBy), typeof(BoundMultiplyGiving), typeof(BoundDivideInto), typeof(BoundDivideGiving),
            typeof(BoundDivideRemainder), typeof(BoundCompute), typeof(BoundComputeBoolean), typeof(BoundPositionValue)),
        Row(CilFamily.Termination, "the STOP, GOBACK and EXIT PROGRAM statements", CilFamilyStatus.Partial,
            typeof(BoundStop), typeof(BoundStopLiteral), typeof(BoundGoback), typeof(BoundExitProgram)),
        Row(CilFamily.ControlFlow, "the control-flow statements", CilFamilyStatus.Refused,
            typeof(BoundIf), typeof(BoundEvaluate), typeof(BoundInlinePerform), typeof(BoundOutOfLinePerform),
            typeof(BoundGoTo), typeof(BoundGoToDepending), typeof(BoundGoToAlterable), typeof(BoundAlter), typeof(BoundSearch),
            typeof(BoundExitParagraph), typeof(BoundExitSection), typeof(BoundExitPerform), typeof(BoundNextSentence),
            typeof(BoundNop), typeof(BoundContinueAfter), typeof(BoundSequence), typeof(BoundImplicitSeries),
            typeof(BoundReceiverBrackets)),
        Row(CilFamily.Set, "the SET statement", CilFamilyStatus.Refused,
            typeof(BoundSetConditions), typeof(BoundSetSwitches), typeof(BoundSetTo), typeof(BoundSetUpDown),
            typeof(BoundSetCapacity), typeof(BoundSetSize), typeof(BoundSetContent), typeof(BoundHoldTableAll)),
        Row(CilFamily.PointersAndAllocation, "pointers, ALLOCATE and FREE", CilFamilyStatus.Refused,
            typeof(BoundSetPointer), typeof(BoundSetProgramPointer), typeof(BoundSetFunctionPointer),
            typeof(BoundSetFunctionAddress), typeof(BoundSetEntry), typeof(BoundSetPointerUpDown), typeof(BoundAllocate),
            typeof(BoundFree)),
        Row(CilFamily.StringHandling, "the INSPECT, STRING and UNSTRING statements", CilFamilyStatus.Refused,
            typeof(BoundInspect), typeof(BoundStringStmt), typeof(BoundUnstringStmt)),
        Row(CilFamily.InitializeAndValidate, "the INITIALIZE and VALIDATE statements", CilFamilyStatus.Refused,
            typeof(BoundInitialize), typeof(BoundValidate)),
        Row(CilFamily.FileInputOutput, "the input-output statements", CilFamilyStatus.Refused,
            typeof(BoundOpen), typeof(BoundClose), typeof(BoundUnlock), typeof(BoundWrite), typeof(BoundRead),
            typeof(BoundRewrite), typeof(BoundKeyedRead), typeof(BoundKeyedWrite), typeof(BoundKeyedRewrite),
            typeof(BoundKeyedDelete), typeof(BoundKeyedStart), typeof(BoundKeyedDeleteFile)),
        Row(CilFamily.SortAndMerge, "the SORT, MERGE, RELEASE and RETURN statements", CilFamilyStatus.Refused,
            typeof(BoundSort), typeof(BoundTableSort), typeof(BoundMerge), typeof(BoundRelease), typeof(BoundReturn)),
        Row(CilFamily.ReportWriter, "the report writer statements", CilFamilyStatus.Refused,
            typeof(BoundInitiate), typeof(BoundGenerate), typeof(BoundTerminate), typeof(BoundSuppress)),
        Row(CilFamily.InterProgramCommunication, "the CALL and CANCEL statements", CilFamilyStatus.Refused,
            typeof(BoundCallProgram), typeof(BoundCancel), typeof(BoundActivationSite)),
        Row(CilFamily.ObjectOrientedStatements, "the object-oriented statements", CilFamilyStatus.Refused,
            typeof(BoundInvoke), typeof(BoundInvokeUniversal), typeof(BoundInvokeNull), typeof(BoundSetObjectRef),
            typeof(BoundObjectView), typeof(BoundSelfReference), typeof(BoundMethodReturn), typeof(BoundRaiseObject)),
        Row(CilFamily.ExceptionStatements, "the exception-condition statements", CilFamilyStatus.Refused,
            typeof(BoundEcChecked), typeof(BoundRaise), typeof(BoundResume), typeof(BoundSetLastException),
            typeof(BoundExceptionPerform), typeof(BoundDebugTriggered)),
        Row(CilFamily.MessagingAndTransactions, "the messaging, communication and transaction statements", CilFamilyStatus.Refused,
            typeof(BoundCommunicationStatement), typeof(BoundSendToServer), typeof(BoundSendResponse),
            typeof(BoundReceiveMessage), typeof(BoundSetMessageTag), typeof(BoundCommitRollback)),
        Row(CilFamily.Locale, "the SET LOCALE statement", CilFamilyStatus.Refused, typeof(BoundSetLocale), typeof(BoundSaveLocale)),
        Row(CilFamily.BinderResidue, "a statement the binder refused or deferred", CilFamilyStatus.Refused,
            typeof(BoundUnsupported), typeof(BoundDeferredToExpansion), typeof(BoundRejected)),
    ];

    private static readonly Dictionary<Type, CilFamilyRow> s_byNode = All
        .SelectMany(static row => row.Nodes.Select(node => (node, row)))
        .ToDictionary(static pair => pair.node, static pair => pair.row);

    /// <summary>The row of <paramref name="family"/>.</summary>
    public static CilFamilyRow Of(CilFamily family) => All[(int)family];

    /// <summary>The family that owns the bound statement <paramref name="statement"/>. A statement kind no row owns is a
    /// defect of this table, and it throws: the lowering never guesses a family (<c>CilCoverageDriftTests</c> proves none exists).</summary>
    internal static CilFamilyRow Of(BoundStatement statement) =>
        s_byNode.TryGetValue(statement.GetType(), out CilFamilyRow? row) ? row
            : throw new InvalidOperationException($"the bound statement {statement.GetType().Name} belongs to no CIL construct family (CilFamilies.All)");

    private static CilFamilyRow Unit(CilFamily family, string title, CilFamilyStatus status) => new(family, title, status, []);

    private static CilFamilyRow Row(CilFamily family, string title, CilFamilyStatus status, params ImmutableArray<Type> nodes) =>
        new(family, title, status, nodes);
}
