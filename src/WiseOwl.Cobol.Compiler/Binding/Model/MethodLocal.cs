// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE IDENTITY OF A METHOD LOCAL, NEVER ITS NAME (DESIGN-backend-abstraction.md §1.2, §1.3 L8). A
/// statement-local value the generated method holds — a loop counter, a hoisted identification, an index vector — is
/// referenced from the model and the bound tree by WHO DECLARES IT, and each backend names it where it declares it:
/// the Roslyn backend spells a C# identifier (<c>Lowering.Roslyn.LocalNames</c>), a CIL backend allocates a slot. A local's
/// name is no ABI (no other module binds to it), so it is no fact of the neutral tree.
/// <para>The binder's locals are <see cref="StatementLocal"/>s. A backend that builds model nodes over locals of its own
/// (a position over its own loop counter) derives its own kind, which carries what that backend needs and nothing the
/// binder can produce.</para>
/// </summary>
public abstract record MethodLocal;

/// <summary>The construct that declares a <see cref="StatementLocal"/>: with the ordinal, the local's whole identity.</summary>
public enum StatementLocalRole
{
    /// <summary>An INITIALIZE per-occurrence loop counter (ISO §2023:14.9.20.4 GR5b.2): "each occurrence of the elementary data
    /// item is a possible receiving-operand"); the ordinal is the unit's INITIALIZE loop serial.</summary>
    InitializeOccurrence,

    /// <summary>A VALIDATE per-occurrence loop counter (ISO §2023:14.9.50.4 GR7 b: "each occurrence of the data item to be processed independently of the
    /// other occurrences at all five stages"); the ordinal is the unit's VALIDATE loop serial.</summary>
    ValidateOccurrence,

    /// <summary>The element loop counter of a variable-length group MOVE's corresponding tables (ISO §2023:14.6.9.2:
    /// "Correspondingly numbered elements are moved according to the rules of the MOVE statement"); the ordinal is the
    /// unit's element-loop serial.</summary>
    ElementMoveOccurrence,

    /// <summary>The occurrence counter of two corresponding tables' comparison (ISO §2023:14.6.9.3, <c>BoundTableComparison</c>); the ordinal is the
    /// table's place in its relation, plus the relation's first ordinal in the unit.</summary>
    TableComparisonOccurrence,

    /// <summary>The sending group's anchor of a CORRESPONDING statement (ISO §2023:14.7.6: "Any item identification associated
    /// with a corresponding pair of operands is done at the start of the execution of the statement containing the
    /// CORRESPONDING phrase"); the ordinal is the statement's serial in the unit.</summary>
    CorrespondingSendingAnchor,

    /// <summary>The receiving group's anchor of a CORRESPONDING statement, the twin of
    /// <see cref="CorrespondingSendingAnchor"/>; the same ordinal.</summary>
    CorrespondingReceivingAnchor,

    /// <summary>A table(ALL) enumeration's index vector (ISO §2023:15.3 AR14, one current occurrence per ALL level); the ordinal is
    /// the unit's table(ALL) serial.</summary>
    TableAllIndices,

    /// <summary>The index vector of a table(ALL) argument's held copy; the ordinal is the held table's
    /// <see cref="DataItem.Uid"/>.</summary>
    HeldTableAllIndices,

    /// <summary>The index vector of a WHOLE-TABLE reference (a table written without the subscripts of its own level: SEARCH's
    /// identifier-1, a Format-2 table SORT's data-name-2 and its key data-names), which a debugging section's DEBUG-CONTENTS enumerates; the ordinal is the referenced item's
    /// <see cref="DataItem.Uid"/>.</summary>
    WholeTableIndices,

    /// <summary>A report VARYING counter (ISO §2023:13.18.64.4 GR1: "an independent temporary integer data item"); the ordinal is
    /// the counter's compilation-unique <c>ReportVaryingModel.Uid</c>.</summary>
    ReportVaryingCounter,

    /// <summary>A data description entry's VARYING counter, read by the VALIDATE statement (ISO §2023:13.18.64.4 GR1, GR3); the ordinal is the
    /// counter's compilation-unique <c>ValidateVaryingModel.Uid</c>. A VALIDATE statement declares it once per table loop of each stage.</summary>
    ValidateVaryingCounter,

    /// <summary>A METHOD's carrier-resident formal's carrier (ISO §2023:14.2.3 GR8: "the activated runtime element operates as
    /// if the formal parameter occupies the same storage area as the argument"; <see cref="FormalCarrier.Local"/>):
    /// the method-local <c>ManagedPointer&lt;T&gt;</c> every reference to the formal reads and writes
    /// through. The ordinal is the formal's <see cref="DataItem.Uid"/>.</summary>
    MethodFormalCarrier,

    /// <summary>A run-time address fragment a statement's identification point evaluated (ISO §2023:14.6.4 GR7: "the identifiers within a
    /// statement are evaluated in left to right order as the first operation of the execution of that statement"; <c>BoundIdentify</c>):
    /// a subscript, a reference-modification start or length, a window offset or a storage cell held for the statement. The ordinal is
    /// the unit's identified-operand serial.</summary>
    IdentifiedOperand,
}

/// <summary>A method local the BINDER declares: the construct that declares it (<paramref name="Role"/>) and its ordinal among
/// that role's locals of the unit (<paramref name="Ordinal"/>). Two references to the same local are equal values, so the
/// declaration and every read name the one local.</summary>
public sealed record StatementLocal(StatementLocalRole Role, int Ordinal) : MethodLocal;

/// <summary>⛔ THE STORAGE OF A METHOD'S LEVEL-1 DATA ROOT, a local of the generated method (DESIGN-backend-abstraction §1.2, §1.3 L8): a LOCAL-STORAGE root, whose items "are automatic items. Their storage is
/// allocated and set to initial state each time the runtime element containing them is activated" (ISO §2023:8.6.4), and a
/// LINKAGE root that holds its own copy for the activation (a formal copied in, the RETURNING item, an unattached record), and a compiler temporary of a method's
/// statements or of a clause operand's evaluation (<c>CompilerTemps.Create</c>).
/// <paramref name="Root"/> is the root itself, so the identity is the root's and two references to it are equal values
/// (<see cref="DataItem"/> compares by reference). Set as <see cref="DataItem.ActivationLocal"/> by
/// <c>OoDataBinder.BindMethodData</c> or <c>CompilerTemps.Create</c>; every access path to the root's own storage starts at a
/// <see cref="LocalRootSegment"/> over it (<c>PlaceBuilder.AddRoot</c>).</summary>
public sealed record MethodDataLocal(DataItem Root) : MethodLocal;

/// <summary>The ONE character-string backing of a METHOD's Tier-B REDEFINES class whose canonical is a level-1 method root
/// (<see cref="RedefinesClass.BackingLocal"/>): the class's storage area, held by the activation as a local
/// of the generated method exactly as the root's own storage would be (<see cref="MethodDataLocal"/>), every member a
/// window over it.</summary>
public sealed record MethodRedefinesBackingLocal(RedefinesClass Class) : MethodLocal;

/// <summary>⛔ ONE SUBSCRIPT OF A CONTROL OPERAND, HELD FOR ONE GENERATE OR TERMINATE (<c>ReportControlModel.Held</c>): the prior control is saved,
/// tested against, swapped in and restored by one statement (§2002:13.16.15.3 GR3, GR4a; §2002:14.8.42.3 GR3), so the control data item those acts
/// address is identified once, as the statement's first act, and the operand's place reads the subscript's value from this variable, which the
/// report engine's identification assigns (<c>CobolReport.SetControlIdentification</c>). <paramref name="Report"/> is the report's index among the
/// element's reports, <paramref name="Level"/> the control's level, <paramref name="Subscript"/> the subscript's place in the written list.</summary>
public sealed record HeldControlPosition(int Report, int Level, int Subscript) : MethodLocal;

/// <summary>⛔ A RUN-TIME POSITION IDENTIFIED AGAIN, AT A STORE, INTO THE STATEMENT LOCAL AN IDENTIFICATION POINT DECLARED (<c>BoundIdentify</c>): read, it evaluates
/// <paramref name="Fragment"/>, assigns the value to <paramref name="Into"/> and is that value, so the store and every later reader of the identified place (a debugging
/// section's DEBUG-SUB-n and DEBUG-CONTENTS) describe one identification. A rule that identifies a receiver "immediately before the data is moved to the respective
/// data item" (§1985:VI.6.19.4 GR2) stores through the place the binder built over it (<c>DebugTriggerIdentification</c>); a backend spells the assignment.</summary>
public sealed record IdentifyingLocal(MethodLocal Into, Position Fragment) : MethodLocal;

/// <summary>The storage cell of a class's root identified again at a store into the statement local an identification point held it in (<see cref="IdentifyingLocal"/>'s twin
/// for <c>IIdentificationHoist.HoistCell</c>).</summary>
public sealed record IdentifyingCell(MethodLocal Into, RootFieldSegment Root) : MethodLocal;
