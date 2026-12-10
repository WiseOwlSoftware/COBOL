// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One cell of <see cref="SubscriptedClauseOperand"/>: whether the edition's text admits a subscript on the operand, and
/// the designator of the rule that decides it (the clause's own refusing rule, or the operand rule that refuses nothing).</summary>
internal sealed record SubscriptAdmission(bool Admits, string Rule);

/// <summary>
/// ⛔ WHETHER A data-name-n CLAUSE OPERAND MAY BE WRITTEN SUBSCRIPTED IS A FACT OF ITS CLAUSE IN EACH EDITION, NOT OF THE EDITION
/// (kb/Work PB6984, PB6993; docs/conformance/3/D-CLAUSE-SUBSCRIPT.md). Every edition from COBOL-2002 on defines the data-name-n
/// operand as a user-defined word including qualification and subscripting if needed (§2002:5.1.3, §2023:5.2.4), and §2014:E.2
/// item 25 states the default outright: "wherever data-name-n appears in a general format, it may be subscripted, qualified, or
/// both", restricted only by "Syntax rules ... added to specific syntactic structures". So each clause's own rule decides, per
/// edition: COBOL-2014 and COBOL-2023 added a refusing rule to the file-control keys, FILE STATUS and CONTROL, and none to ASSIGN
/// USING or the RECORD clause's DEPENDING ON. COBOL-85 refuses every one: its data-name "must not be reference-modified,
/// subscripted, or qualified unless specifically permitted by the rules of the format" (§1985:III.2 p69).
/// <para>One row per operand, one cell per edition, each citing its rule; a new edition is a new column, and a caller names its
/// row instead of asking an edition predicate. An admitted subscript is an integer literal (D-CLAUSE-SUBSCRIPT, COBOL7354), screened
/// against the item it selects by <see cref="DataBinder.ScreenOperandOccurrence"/>.</para>
/// </summary>
internal sealed record SubscriptedClauseOperand(SubscriptAdmission Y2002, SubscriptAdmission Y2014, SubscriptAdmission Y2023)
{
    /// <summary>COBOL-85's cell, the same for every operand: the data-name definition refuses what the format does not permit.</summary>
    private static readonly SubscriptAdmission Refused1985 = new(false, "§1985:III.2 p69");

    /// <summary>The cell of the edition in force.</summary>
    public SubscriptAdmission At(EditionInfo edition) => edition.Choose(Refused1985, Y2023, Y2002, Y2014);

    /// <summary>Whether the edition in force admits a subscript on the operand.</summary>
    public bool AdmitsAt(EditionInfo edition) => At(edition).Admits;

    /// <summary>FILE STATUS data-name-1: "Data-name-1 may be qualified." (§2002:12.3.4.7.2 SR1); "Data-name-1 shall not be
    /// subscripted." (§2014:12.4.4.7.2 SR1); "Data-name-1 shall not be subject to any OCCURS clauses." (§2023:12.4.5.8.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand FileStatus = new(
        new(true, "§2002:12.3.4.7.2 SR1"), new(false, "§2014:12.4.4.7.2 SR1"), new(false, "§2023:12.4.5.8.3 SR1"));

    /// <summary>RECORD KEY data-name-1 and its SOURCE data-name-2: "Data-name-1 and data-name-2 may be qualified."
    /// (§2002:12.3.4.12.2 SR1); "... shall not be subscripted." (§2014:12.4.4.11.2 SR1); "... shall not be subject to any OCCURS
    /// clauses." (§2023:12.4.5.12.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand RecordKey = new(
        new(true, "§2002:12.3.4.12.2 SR1"), new(false, "§2014:12.4.4.11.2 SR1"), new(false, "§2023:12.4.5.12.3 SR1"));

    /// <summary>ALTERNATE RECORD KEY data-name-1 and its SOURCE data-name-2, in the same words as <see cref="RecordKey"/>
    /// (§2002:12.3.4.5.2 SR1, §2014:12.4.4.5.2 SR1, §2023:12.4.5.6.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand AlternateRecordKey = new(
        new(true, "§2002:12.3.4.5.2 SR1"), new(false, "§2014:12.4.4.5.2 SR1"), new(false, "§2023:12.4.5.6.3 SR1"));

    /// <summary>RELATIVE KEY data-name-1, in the same words as <see cref="FileStatus"/> (§2002:12.3.4.13.2 SR1, §2014:12.4.4.12.2
    /// SR1, §2023:12.4.5.13.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand RelativeKey = new(
        new(true, "§2002:12.3.4.13.2 SR1"), new(false, "§2014:12.4.4.12.2 SR1"), new(false, "§2023:12.4.5.13.3 SR1"));

    /// <summary>The key-level COLLATING SEQUENCE OF data-name-1: at COBOL-2002 a name of a RECORD KEY or ALTERNATE RECORD KEY
    /// clause, with no rule of its own (§2002:12.3.4.6.2 SR4); "Data-name-1 and record-key-name-1 shall not be subscripted."
    /// (§2014:12.4.4.6.2 SR6, §2023:12.4.5.7.3 SR6).</summary>
    public static readonly SubscriptedClauseOperand KeyCollatingSequence = new(
        new(true, "§2002:12.3.4.6.2 SR4"), new(false, "§2014:12.4.4.6.2 SR6"), new(false, "§2023:12.4.5.7.3 SR6"));

    /// <summary>CONTROL data-name-1, and so the TYPE CONTROL HEADING / FOOTING and SUM RESET ON operands that repeat it:
    /// "Data-name-1 may be qualified." (§2002:13.16.15.2 SR3); "Data-name-1 shall not be subscripted." (§2014:13.18.16.2 SR3);
    /// "Data-name-1 shall not be subject to any OCCURS clauses." (§2023:13.18.16.3 SR3).</summary>
    public static readonly SubscriptedClauseOperand Control = new(
        new(true, "§2002:13.16.15.2 SR3"), new(false, "§2014:13.18.16.2 SR3"), new(false, "§2023:13.18.16.3 SR3"));

    /// <summary>The READ and START KEY phrase's data-name-1, which names a record key of the file: "Data-name-1 or
    /// record-key-name-1 may be qualified." (§2002:14.8.29.2 SR11); from COBOL-2014 the key it names is refused a subscript by
    /// <see cref="RecordKey"/>'s own rule, so no table element is a record key (§2014:12.4.4.11.2 SR1, §2023:12.4.5.12.3 SR1;
    /// START says it of its own operand, §2014:14.9.37.2 SR4, §2023:14.9.41.3 SR4).</summary>
    public static readonly SubscriptedClauseOperand KeyPhrase = new(
        new(true, "§2002:14.8.29.2 SR11"), new(false, "§2014:12.4.4.11.2 SR1"), new(false, "§2023:14.9.41.3 SR4"));

    /// <summary>ASSIGN USING data-name-1: "Data-name-1 may be qualified." (§2002:12.3.4.2 SR8); from COBOL-2014 the only operand
    /// rule is "Data-name-1 shall reference an alphanumeric data item and shall not be subordinate to the file description entry
    /// for file-name-1." (§2014:12.4.4.2 SR7, §2023:12.4.5.2 SR7), which refuses no subscript.</summary>
    public static readonly SubscriptedClauseOperand AssignUsing = new(
        new(true, "§2002:12.3.4.2 SR8"), new(true, "§2014:12.4.4.2 SR7"), new(true, "§2023:12.4.5.2 SR7"));

    /// <summary>The RECORD clause's VARYING ... DEPENDING ON data-name-1 (FD and SD): "Data-name-1 shall describe an elementary
    /// unsigned integer in the working-storage, local-storage, or linkage section." (§2002:13.16.41.2 SR5, §2014:13.18.43.2 SR5,
    /// §2023:13.18.43.3 SR6), which refuses no subscript.</summary>
    public static readonly SubscriptedClauseOperand RecordDependingOn = new(
        new(true, "§2002:13.16.41.2 SR5"), new(true, "§2014:13.18.43.2 SR5"), new(true, "§2023:13.18.43.3 SR6"));

    /// <summary>LINAGE data-name-1 through data-name-4: "Data-name-1, data-name-2, data-name-3, data-name-4 may be qualified and
    /// shall reference elementary unsigned numeric integer data items." (§2002:13.16.32.2 SR1); "Data-name-1, data-name-2,
    /// data-name-3, and data-name-4 shall not be subscripted." (§2014:13.18.34.2 SR1); "... shall not be subject to any OCCURS
    /// clauses." (§2023:13.18.34.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand Linage = new(
        new(true, "§2002:13.16.32.2 SR1"), new(false, "§2014:13.18.34.2 SR1"), new(false, "§2023:13.18.34.3 SR1"));

    /// <summary>The OCCURS clause's DEPENDING ON data-name-1, in the data division's Format 2 and the report writer's Format 3:
    /// "Data-name-1 and data-name-2 may be qualified." (§2002:13.16.36.2 SR2); "Data-name-1 and data-name-2 shall not be
    /// subscripted." (§2014:13.18.38.2 SR2, §2023:13.18.38.3 SR2).</summary>
    public static readonly SubscriptedClauseOperand OccursDependingOn = new(
        new(true, "§2002:13.16.36.2 SR2"), new(false, "§2014:13.18.38.2 SR2"), new(false, "§2023:13.18.38.3 SR2"));

    /// <summary>SAME AS data-name-1: "Data-name-1 may be qualified." (§2002:13.16.47.2 SR1); "Data-name-1 shall not be
    /// subscripted." (§2014:13.18.49.2 SR1); "Data-name-1 shall not be subject to any OCCURS clauses." (§2023:13.18.49.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand SameAs = new(
        new(true, "§2002:13.16.47.2 SR1"), new(false, "§2014:13.18.49.2 SR1"), new(false, "§2023:13.18.49.3 SR1"));

    /// <summary>PADDING CHARACTER data-name-1: "Data-name-1 may be qualified." (§2002:12.3.4.10.2 SR2). COBOL-2014 deleted the
    /// clause (§2014:E.2 item 19) and COBOL-2023 does not have it, so neither cell admits anything.</summary>
    public static readonly SubscriptedClauseOperand PaddingCharacter = new(
        new(true, "§2002:12.3.4.10.2 SR2"), new(false, "§2014:E.2 item 19"), new(false, "§2014:E.2 item 19"));
}
