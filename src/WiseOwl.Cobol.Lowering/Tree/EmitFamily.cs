// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The construct family a node was built for (kb/Work PB6838, PB6848; the plan's section 2.4): <see cref="EmitNode.Origin"/>, stamped by
/// <see cref="EmitBuilder.Family"/>, is the innermost open family scope when the node is constructed, so cross-family use is recorded by the
/// code that makes the decision. Two bytes, so a node carries it for free.
/// <para>The values are the CIL back ends' construct families (<c>CilFamily</c>), the seed of the table W1-3 (PB6838) moves here and splits
/// (<c>OtherData</c> into its data families, <c>ControlFlow</c> into four, and the new Conditions, IntrinsicFunctions, PlaceAccess and
/// NumericExpressions); it replaces <c>CilFamily</c> there and with it this seed's copy of the names.</para>
/// </summary>
public enum EmitFamily : ushort
{
    /// <summary>No family: a node built outside every <see cref="EmitBuilder.Family"/> scope. The checker reports it.</summary>
    None = 0,
    /// <summary>The whole-program recording of the migration hatch (<see cref="UnconvertedStatements"/> made by <see cref="CodeWriter.ToModule"/>): no family decided it yet, because
    /// the emitters write one program's text through one writer. The family packages (PB6838 section 4.2 on) replace it with the family each emitter belongs to.</summary>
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
