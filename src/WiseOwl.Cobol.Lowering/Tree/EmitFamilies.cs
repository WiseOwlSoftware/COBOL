// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One family's row of <see cref="EmitFamilies"/>.</summary>
/// <param name="Family">The family.</param>
/// <param name="Nodes">The bound-statement kinds it owns, whose lowering opens its scope (<see cref="EmitFamilies.Of(BoundStatement)"/>); empty for a property of the unit
/// or a decision no statement states, whose emitter opens its scope by name.</param>
public sealed record EmitFamilyRow(EmitFamily Family, ImmutableArray<Type> Nodes);

/// <summary>
/// The construct families, as data: one row per <see cref="EmitFamily"/>. A row names the family and the bound-statement kinds whose lowering opens
/// its scope. Every back end prints every family; the CIL witnesses (<c>CilWitnesses</c>, <c>CilRefusalWitnesses</c>) prove each family's programs run under both IL writers as
/// they run under the C# back end. Which code builds a family's nodes is the scope it opens (<see cref="EmitBuilder.Family"/>), which stamps each node's <see cref="EmitNode.Origin"/>.
/// </summary>
public static class EmitFamilies
{
    /// <summary>Every family but <see cref="EmitFamily.None"/>, in <see cref="EmitFamily"/> order.</summary>
    public static ImmutableArray<EmitFamilyRow> All { get; } =
    [
        Unit(EmitFamily.ProgramShell),
        Unit(EmitFamily.ContainedAndAttributedPrograms),
        Unit(EmitFamily.FunctionsAndPrototypes),
        Unit(EmitFamily.ObjectOrientedUnits),
        Unit(EmitFamily.ParametersAndLinkage),
        Unit(EmitFamily.ZonedIntegerData),
        Unit(EmitFamily.AlphanumericData),
        Unit(EmitFamily.GroupRecords),
        Unit(EmitFamily.Tables),
        Unit(EmitFamily.EditedData),
        Unit(EmitFamily.BinaryPackedData),
        Unit(EmitFamily.FloatingData),
        Unit(EmitFamily.NationalAndBooleanData),
        Unit(EmitFamily.ConditionNames),
        Unit(EmitFamily.ExternalAndGlobalData),
        Unit(EmitFamily.FilesAndDeclaratives),
        Unit(EmitFamily.ExceptionMachinery),
        Unit(EmitFamily.ReportScreenCommunicationSections),
        Unit(EmitFamily.Debugging),
        Unit(EmitFamily.Repository),

        Row(EmitFamily.Display, [typeof(BoundDisplay)]),
        Row(EmitFamily.Accept, [typeof(BoundAccept), typeof(BoundAcceptOmitted)]),
        Row(EmitFamily.Move, [typeof(BoundMove), typeof(BoundCorresponding)]),
        Row(EmitFamily.Arithmetic,
            [typeof(BoundAddTo), typeof(BoundAddGiving), typeof(BoundSubtractFrom), typeof(BoundSubtractGiving), typeof(BoundMultiplyBy), typeof(BoundMultiplyGiving),
             typeof(BoundDivideInto), typeof(BoundDivideGiving), typeof(BoundDivideRemainder), typeof(BoundCompute), typeof(BoundComputeBoolean),
             typeof(BoundPositionValue), typeof(BoundHoldValue), typeof(BoundHoldContent)]),
        Row(EmitFamily.Termination,
            [typeof(BoundStop), typeof(BoundStopLiteral), typeof(BoundGoback), typeof(BoundExitProgram)]),
        Row(EmitFamily.IfAndEvaluate,
            [typeof(BoundIf), typeof(BoundEvaluate), typeof(BoundNextSentence), typeof(BoundNop), typeof(BoundContinueAfter), typeof(BoundSequence),
             typeof(BoundImplicitSeries), typeof(BoundReceiverBrackets)]),
        Row(EmitFamily.PerformAndGoTo,
            [typeof(BoundInlinePerform), typeof(BoundOutOfLinePerform), typeof(BoundGoTo), typeof(BoundExitParagraph), typeof(BoundExitSection), typeof(BoundExitPerform)]),
        Row(EmitFamily.Search, [typeof(BoundSearch)]),
        Row(EmitFamily.AlterAndGoToDepending, [typeof(BoundAlter), typeof(BoundGoToDepending), typeof(BoundGoToAlterable)]),
        Row(EmitFamily.Set,
            [typeof(BoundSetConditions), typeof(BoundSetSwitches), typeof(BoundSetTo), typeof(BoundSetUpDown), typeof(BoundSetCapacity), typeof(BoundSetSize),
             typeof(BoundSetContent), typeof(BoundHoldTableAll)]),
        Row(EmitFamily.PointersAndAllocation,
            [typeof(BoundSetPointer), typeof(BoundSetProgramPointer), typeof(BoundSetFunctionPointer), typeof(BoundSetFunctionAddress), typeof(BoundSetEntry),
             typeof(BoundSetPointerUpDown), typeof(BoundAllocate), typeof(BoundFree)]),
        Row(EmitFamily.StringHandling,
            [typeof(BoundInspect), typeof(BoundStringStmt), typeof(BoundUnstringStmt), typeof(BoundIdentify)]),
        Row(EmitFamily.InitializeAndValidate, [typeof(BoundInitialize), typeof(BoundValidate)]),
        Row(EmitFamily.FileInputOutput,
            [typeof(BoundOpen), typeof(BoundClose), typeof(BoundUnlock), typeof(BoundWrite), typeof(BoundRead), typeof(BoundRewrite), typeof(BoundKeyedRead),
             typeof(BoundKeyedWrite), typeof(BoundKeyedRewrite), typeof(BoundKeyedDelete), typeof(BoundKeyedStart), typeof(BoundKeyedDeleteFile)]),
        Row(EmitFamily.SortAndMerge,
            [typeof(BoundSort), typeof(BoundTableSort), typeof(BoundMerge), typeof(BoundRelease), typeof(BoundReturn)]),
        Row(EmitFamily.ReportWriter, [typeof(BoundInitiate), typeof(BoundGenerate), typeof(BoundTerminate), typeof(BoundSuppress)]),
        Row(EmitFamily.InterProgramCommunication, [typeof(BoundCallProgram), typeof(BoundCancel)]),
        Row(EmitFamily.ObjectOrientedStatements,
            [typeof(BoundInvoke), typeof(BoundInvokeUniversal), typeof(BoundInvokeNull), typeof(BoundSetObjectRef), typeof(BoundObjectView), typeof(BoundSelfReference),
             typeof(BoundMethodReturn), typeof(BoundRaiseObject)]),
        Row(EmitFamily.ExceptionStatements,
            [typeof(BoundEcChecked), typeof(BoundRaise), typeof(BoundResume), typeof(BoundSetLastException), typeof(BoundExceptionPerform), typeof(BoundDebugTriggered),
             typeof(BoundActivationSite)]),
        Row(EmitFamily.MessagingAndTransactions,
            [typeof(BoundCommunicationStatement), typeof(BoundSendToServer), typeof(BoundSendResponse), typeof(BoundReceiveMessage), typeof(BoundSetMessageTag),
             typeof(BoundCommitRollback)]),
        Row(EmitFamily.Locale, [typeof(BoundSetLocale), typeof(BoundSaveLocale)]),
        Row(EmitFamily.ScreenStatements, [typeof(BoundAcceptScreen), typeof(BoundDisplayScreen), typeof(BoundPositionedAccept), typeof(BoundPositionedDisplay), typeof(BoundSetScreenAttribute)]),
        Row(EmitFamily.BinderResidue, [typeof(BoundUnsupported), typeof(BoundDeferredToExpansion), typeof(BoundRejected)]),

        Unit(EmitFamily.Conditions),
        Unit(EmitFamily.IntrinsicFunctions),
        Unit(EmitFamily.PlaceAccess),
        Unit(EmitFamily.NumericExpressions),
    ];

    private static readonly Dictionary<Type, EmitFamilyRow> s_byNode = All
        .SelectMany(static row => row.Nodes.Select(node => (node, row)))
        .ToDictionary(static pair => pair.node, static pair => pair.row);

    /// <summary>The family that owns the bound statement <paramref name="statement"/>. A statement kind no row owns is a defect of this table, and it throws: the lowering
    /// never guesses a family.</summary>
    public static EmitFamilyRow Of(BoundStatement statement) =>
        s_byNode.TryGetValue(statement.GetType(), out EmitFamilyRow? row) ? row
            : throw new InvalidOperationException($"the bound statement {statement.GetType().Name} belongs to no construct family (EmitFamilies.All)");

    /// <summary>The row of a family no statement kind opens (a property of the unit, or a decision no statement states).</summary>
    private static EmitFamilyRow Unit(EmitFamily family) => new(family, []);

    /// <summary>The row of a family whose scope the lowering of each of <paramref name="nodes"/> opens.</summary>
    private static EmitFamilyRow Row(EmitFamily family, ImmutableArray<Type> nodes) => new(family, nodes);
}
