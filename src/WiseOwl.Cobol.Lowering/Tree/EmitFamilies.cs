// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>Which back ends print a construct family as IL (kb/Work PB6838 plan section 2.4, PB6855). Every family builds only nodes and both IL writers print every node
/// kind, so an explicit <c>--backend cecil</c> or <c>srm</c> takes every family; <c>--backend auto</c> takes only a family promoted by evidence (<see cref="Admission"/>).</summary>
public enum EmitFamilyStatus
{
    /// <summary>Printed as IL by an explicit <c>--backend cecil</c> or <c>srm</c>; <c>auto</c> prints a program that uses it with the C# back end.</summary>
    Converted,
    /// <summary>Promoted by evidence (the plan's section 4.5): <c>auto</c> prints it as IL too.</summary>
    Lowered,
}

/// <summary>One family's row of <see cref="EmitFamilies"/>.</summary>
/// <param name="Family">The family.</param>
/// <param name="Title">How a diagnostic and the listing name it.</param>
/// <param name="Status">How far it is proven under the CIL back ends.</param>
/// <param name="Nodes">The bound-statement kinds it owns, whose lowering opens its scope (<see cref="EmitFamilies.Of(BoundStatement)"/>); empty for a property of the unit
/// or a decision no statement states, whose emitter opens its scope by name.</param>
public sealed record EmitFamilyRow(EmitFamily Family, string Title, EmitFamilyStatus Status, ImmutableArray<Type> Nodes);

/// <summary>
/// THE CONSTRUCT FAMILIES, AS DATA (kb/Work PB6838 plan section 2.4, PB6855; docs/rearchitecture/DESIGN-emit-tree.md): one row per <see cref="EmitFamily"/>, the CIL back ends'
/// former coverage table moved here and split. A row names the family (its title, which a refusal and the census print), the bound-statement kinds whose lowering opens
/// its scope, and whether <c>auto</c> prints it as IL (<see cref="EmitFamilyStatus"/>). <see cref="Admission"/> reads the statuses, and a program's back-end composition
/// keys <see cref="EmitFamilyStatuses.Fingerprint"/>. A promotion to <see cref="EmitFamilyStatus.Lowered"/> is one row's status changed; demotion is the change back. The
/// CIL witnesses (<c>CilWitnesses</c>, <c>CilRefusalWitnesses</c>) prove each family's programs run under both writers as they run under the C# back end. Which code
/// builds a family's nodes is the scope it opens (<see cref="EmitBuilder.Family"/>), which stamps each node's <see cref="EmitNode.Origin"/>.
/// </summary>
public static class EmitFamilies
{
    /// <summary>Every family but <see cref="EmitFamily.None"/>, in <see cref="EmitFamily"/> order.</summary>
    public static ImmutableArray<EmitFamilyRow> All { get; } =
    [
        Unit(EmitFamily.ProgramShell, "program definitions"),
        Unit(EmitFamily.ContainedAndAttributedPrograms, "contained, COMMON, INITIAL and RECURSIVE programs"),
        Unit(EmitFamily.FunctionsAndPrototypes, "function definitions and prototypes"),
        Unit(EmitFamily.ObjectOrientedUnits, "class, interface and method definitions"),
        Unit(EmitFamily.ParametersAndLinkage, "parameters, RETURNING, LINKAGE and LOCAL-STORAGE data"),
        Unit(EmitFamily.ZonedIntegerData, "numeric DISPLAY integer data items"),
        Unit(EmitFamily.AlphanumericData, "alphanumeric data items"),
        Unit(EmitFamily.GroupRecords, "group items and records"),
        Unit(EmitFamily.Tables, "tables (OCCURS)"),
        Unit(EmitFamily.EditedData, "edited data items"),
        Unit(EmitFamily.BinaryPackedData, "binary and packed-decimal data items"),
        Unit(EmitFamily.FloatingData, "floating-point data items"),
        Unit(EmitFamily.NationalAndBooleanData, "national, boolean and bit data items"),
        Unit(EmitFamily.ConditionNames, "condition-names"),
        Unit(EmitFamily.ExternalAndGlobalData, "EXTERNAL, GLOBAL, BASED and static storage"),
        Unit(EmitFamily.FilesAndDeclaratives, "files and declaratives"),
        Unit(EmitFamily.ExceptionMachinery, "exception-condition checking"),
        Unit(EmitFamily.ReportScreenCommunicationSections, "the REPORT, SCREEN and COMMUNICATION sections"),
        Unit(EmitFamily.Debugging, "debugging declaratives"),
        Unit(EmitFamily.Repository, "the external repository"),

        Row(EmitFamily.Display, "the DISPLAY statement", [typeof(BoundDisplay)]),
        Row(EmitFamily.Accept, "the ACCEPT statement", [typeof(BoundAccept)]),
        Row(EmitFamily.Move, "the MOVE statement", [typeof(BoundMove), typeof(BoundCorresponding)]),
        Row(EmitFamily.Arithmetic, "the arithmetic statements",
            [typeof(BoundAddTo), typeof(BoundAddGiving), typeof(BoundSubtractFrom), typeof(BoundSubtractGiving), typeof(BoundMultiplyBy), typeof(BoundMultiplyGiving),
             typeof(BoundDivideInto), typeof(BoundDivideGiving), typeof(BoundDivideRemainder), typeof(BoundCompute), typeof(BoundComputeBoolean),
             typeof(BoundPositionValue), typeof(BoundHoldValue), typeof(BoundHoldContent)]),
        Row(EmitFamily.Termination, "the STOP, GOBACK and EXIT PROGRAM statements",
            [typeof(BoundStop), typeof(BoundStopLiteral), typeof(BoundGoback), typeof(BoundExitProgram)]),
        Row(EmitFamily.IfAndEvaluate, "the IF and EVALUATE statements",
            [typeof(BoundIf), typeof(BoundEvaluate), typeof(BoundNextSentence), typeof(BoundNop), typeof(BoundContinueAfter), typeof(BoundSequence),
             typeof(BoundImplicitSeries), typeof(BoundReceiverBrackets)]),
        Row(EmitFamily.PerformAndGoTo, "the PERFORM, GO TO and EXIT statements",
            [typeof(BoundInlinePerform), typeof(BoundOutOfLinePerform), typeof(BoundGoTo), typeof(BoundExitParagraph), typeof(BoundExitSection), typeof(BoundExitPerform)]),
        Row(EmitFamily.Search, "the SEARCH statement", [typeof(BoundSearch)]),
        Row(EmitFamily.AlterAndGoToDepending, "the ALTER and GO TO DEPENDING statements", [typeof(BoundAlter), typeof(BoundGoToDepending), typeof(BoundGoToAlterable)]),
        Row(EmitFamily.Set, "the SET statement",
            [typeof(BoundSetConditions), typeof(BoundSetSwitches), typeof(BoundSetTo), typeof(BoundSetUpDown), typeof(BoundSetCapacity), typeof(BoundSetSize),
             typeof(BoundSetContent), typeof(BoundHoldTableAll)]),
        Row(EmitFamily.PointersAndAllocation, "pointers, ALLOCATE and FREE",
            [typeof(BoundSetPointer), typeof(BoundSetProgramPointer), typeof(BoundSetFunctionPointer), typeof(BoundSetFunctionAddress), typeof(BoundSetEntry),
             typeof(BoundSetPointerUpDown), typeof(BoundAllocate), typeof(BoundFree)]),
        Row(EmitFamily.StringHandling, "the INSPECT, STRING and UNSTRING statements",
            [typeof(BoundInspect), typeof(BoundStringStmt), typeof(BoundUnstringStmt), typeof(BoundIdentify)]),
        Row(EmitFamily.InitializeAndValidate, "the INITIALIZE and VALIDATE statements", [typeof(BoundInitialize), typeof(BoundValidate)]),
        Row(EmitFamily.FileInputOutput, "the input-output statements",
            [typeof(BoundOpen), typeof(BoundClose), typeof(BoundUnlock), typeof(BoundWrite), typeof(BoundRead), typeof(BoundRewrite), typeof(BoundKeyedRead),
             typeof(BoundKeyedWrite), typeof(BoundKeyedRewrite), typeof(BoundKeyedDelete), typeof(BoundKeyedStart), typeof(BoundKeyedDeleteFile)]),
        Row(EmitFamily.SortAndMerge, "the SORT, MERGE, RELEASE and RETURN statements",
            [typeof(BoundSort), typeof(BoundTableSort), typeof(BoundMerge), typeof(BoundRelease), typeof(BoundReturn)]),
        Row(EmitFamily.ReportWriter, "the report writer statements", [typeof(BoundInitiate), typeof(BoundGenerate), typeof(BoundTerminate), typeof(BoundSuppress)]),
        Row(EmitFamily.InterProgramCommunication, "the CALL and CANCEL statements", [typeof(BoundCallProgram), typeof(BoundCancel)]),
        Row(EmitFamily.ObjectOrientedStatements, "the object-oriented statements",
            [typeof(BoundInvoke), typeof(BoundInvokeUniversal), typeof(BoundInvokeNull), typeof(BoundSetObjectRef), typeof(BoundObjectView), typeof(BoundSelfReference),
             typeof(BoundMethodReturn), typeof(BoundRaiseObject)]),
        Row(EmitFamily.ExceptionStatements, "the exception-condition statements",
            [typeof(BoundEcChecked), typeof(BoundRaise), typeof(BoundResume), typeof(BoundSetLastException), typeof(BoundExceptionPerform), typeof(BoundDebugTriggered),
             typeof(BoundActivationSite)]),
        Row(EmitFamily.MessagingAndTransactions, "the messaging, communication and transaction statements",
            [typeof(BoundCommunicationStatement), typeof(BoundSendToServer), typeof(BoundSendResponse), typeof(BoundReceiveMessage), typeof(BoundSetMessageTag),
             typeof(BoundCommitRollback)]),
        Row(EmitFamily.Locale, "the SET LOCALE statement", [typeof(BoundSetLocale), typeof(BoundSaveLocale)]),
        Row(EmitFamily.ScreenStatements, "the screen statements", [typeof(BoundAcceptScreen), typeof(BoundDisplayScreen), typeof(BoundSetScreenAttribute)]),
        Row(EmitFamily.BinderResidue, "a statement the binder refused or deferred", [typeof(BoundUnsupported), typeof(BoundDeferredToExpansion), typeof(BoundRejected)]),

        Unit(EmitFamily.Conditions, "conditions"),
        Unit(EmitFamily.IntrinsicFunctions, "intrinsic functions"),
        Unit(EmitFamily.PlaceAccess, "data place access"),
        Unit(EmitFamily.NumericExpressions, "numeric expressions"),
    ];

    private static readonly Dictionary<Type, EmitFamilyRow> s_byNode = All
        .SelectMany(static row => row.Nodes.Select(node => (node, row)))
        .ToDictionary(static pair => pair.node, static pair => pair.row);

    /// <summary>The row of <paramref name="family"/>. <see cref="EmitFamily.None"/> has none: it is no construct family.</summary>
    public static EmitFamilyRow Of(EmitFamily family) =>
        family is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions
            ? All[(int)family - (int)EmitFamily.ProgramShell]
            : throw new ArgumentOutOfRangeException(nameof(family), family, "no construct family has this value");

    /// <summary>The family that owns the bound statement <paramref name="statement"/>. A statement kind no row owns is a defect of this table, and it throws: the lowering
    /// never guesses a family.</summary>
    public static EmitFamilyRow Of(BoundStatement statement) =>
        s_byNode.TryGetValue(statement.GetType(), out EmitFamilyRow? row) ? row
            : throw new InvalidOperationException($"the bound statement {statement.GetType().Name} belongs to no construct family (EmitFamilies.All)");

    /// <summary>The row of a family no statement kind opens (a property of the unit, or a decision no statement states), which <c>auto</c> does not print as IL.</summary>
    private static EmitFamilyRow Unit(EmitFamily family, string title) => new(family, title, EmitFamilyStatus.Converted, []);

    /// <summary>The row of a family whose scope the lowering of each of <paramref name="nodes"/> opens, which <c>auto</c> does not print as IL.</summary>
    private static EmitFamilyRow Row(EmitFamily family, string title, ImmutableArray<Type> nodes) => new(family, title, EmitFamilyStatus.Converted, nodes);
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

    /// <summary>The status of <paramref name="family"/>.</summary>
    public EmitFamilyStatus Of(EmitFamily family) =>
        family is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions ? _status[(int)family - (int)EmitFamily.ProgramShell]
        : throw new ArgumentOutOfRangeException(nameof(family), family, "no construct family has this value");

    /// <summary>Whether any family is <see cref="EmitFamilyStatus.Lowered"/>: false means <c>auto</c> is the C# back end exactly (the plan's F9), and no IL emitter is ever constructed.</summary>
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
