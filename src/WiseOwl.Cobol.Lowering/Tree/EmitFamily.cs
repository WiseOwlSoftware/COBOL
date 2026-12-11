// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The construct family a node was built for (kb/Work PB6838, PB6848; the plan's section 2.4): <see cref="EmitNode.Origin"/>, stamped by
/// <see cref="EmitBuilder.Family"/>, is the innermost open family scope when the node is constructed, so cross-family use is recorded by the
/// code that makes the decision. Two bytes, so a node carries it for free.
/// <para>The values are the construct families of <see cref="EmitFamilies"/>, the one table of what each family owns and how far it is converted (kb/Work PB6855).
/// They are the CIL back ends' former families with <c>OtherData</c> split into its nine data families, <c>ControlFlow</c> into four, and Conditions, IntrinsicFunctions,
/// PlaceAccess and NumericExpressions added: families of a decision no one statement states.</para>
/// </summary>
public enum EmitFamily : ushort
{
    /// <summary>No family: a node built outside every <see cref="EmitBuilder.Family"/> scope. The checker reports it.</summary>
    None = 0,
    /// <summary>A run of the migration hatch's text (<see cref="UnconvertedStatements"/> or <see cref="UnconvertedMembers"/>, closed from a run of the <see cref="CodeWriter"/>): no family decided it yet, because
    /// the emitters not converted yet write text through one writer. The family packages (PB6838 section 4.2 on) replace it with the family each emitter belongs to.</summary>
    Unconverted = 1,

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
    /// <summary>Alphanumeric and alphabetic elementary items: PIC X and A, JUSTIFIED, figurative fill and VALUE.</summary>
    AlphanumericData,
    /// <summary>Group items and the records they form: group images, group VALUE, REDEFINES, RENAMES, TYPEDEF and the shape of a record.</summary>
    GroupRecords,
    /// <summary>Tables: OCCURS, OCCURS DEPENDING ON, indexes and subscripts.</summary>
    Tables,
    /// <summary>Numeric-edited and alphanumeric-edited items, and the editing and de-editing a MOVE does.</summary>
    EditedData,
    /// <summary>Binary and packed-decimal items.</summary>
    BinaryPackedData,
    /// <summary>Floating-point items.</summary>
    FloatingData,
    /// <summary>National, boolean and bit items.</summary>
    NationalAndBooleanData,
    /// <summary>Condition-names (level 88).</summary>
    ConditionNames,
    /// <summary>EXTERNAL, GLOBAL and BASED data, and the static and shared storage a unit keeps.</summary>
    ExternalAndGlobalData,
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
    /// <summary>IF, EVALUATE, CONTINUE, NEXT SENTENCE, and the receiver brackets and statement sequences that frame them.</summary>
    IfAndEvaluate,
    /// <summary>PERFORM, GO TO, and the EXIT PARAGRAPH, EXIT SECTION and EXIT PERFORM statements.</summary>
    PerformAndGoTo,
    /// <summary>SEARCH and SEARCH ALL.</summary>
    Search,
    /// <summary>ALTER and GO TO DEPENDING, the jumps whose target is data.</summary>
    AlterAndGoToDepending,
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

    // Families of a decision no one statement states: they own members, never a statement kind.
    /// <summary>Conditions: relation, class, sign, abbreviated and combined conditions, and the condition-name tests.</summary>
    Conditions,
    /// <summary>Intrinsic functions, as an operand.</summary>
    IntrinsicFunctions,
    /// <summary>Access to a data place: subscripting, reference modification, qualification and the identification hoists.</summary>
    PlaceAccess,
    /// <summary>The numeric plan: the carrier of each subexpression, scaling, rounding and size checking.</summary>
    NumericExpressions,
}
