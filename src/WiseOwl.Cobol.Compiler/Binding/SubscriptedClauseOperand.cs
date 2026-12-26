// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One cell of <see cref="SubscriptedClauseOperand"/>: whether the edition's text admits a subscript on the operand, and
/// the designator of the rule that decides it (the clause's own refusing rule, or the operand rule that refuses nothing).</summary>
internal sealed record SubscriptAdmission(bool Admits, string Rule);

/// <summary>
/// ⛔ WHETHER A data-name-n CLAUSE OPERAND MAY BE WRITTEN SUBSCRIPTED IS A FACT OF ITS CLAUSE IN EACH EDITION, NOT OF THE EDITION
/// (kb/Work PB6984; docs/conformance/3/D-CLAUSE-SUBSCRIPT.md). Every edition from COBOL-2002 on defines the data-name-n
/// operand as a user-defined word including qualification and subscripting if needed (§2002:5.1.3, §2023:5.2.4), and §2014:E.2
/// item 25 states the default outright: "wherever data-name-n appears in a general format, it may be subscripted, qualified, or
/// both", restricted only by "Syntax rules ... added to specific syntactic structures". So each clause's own rule decides, per
/// edition: COBOL-2014 and COBOL-2023 added a refusing rule to the file-control keys, FILE STATUS and CONTROL, and none to ASSIGN
/// USING or the RECORD clause's DEPENDING ON. COBOL-85 refuses every one: its data-name "must not be reference-modified,
/// subscripted, or qualified unless specifically permitted by the rules of the format" (§1985:III.2 p69).
/// <para>One row per operand, one cell per edition, each citing its rule; a new edition is a new column, and a caller names its
/// row instead of asking an edition predicate. Where the clause's item is identified each time a statement references it
/// (<see cref="IdentifiedAtReference"/>), an admitted subscript takes any form a subscript takes (§2002:8.4.1.2.1) and is evaluated
/// then; elsewhere it is an integer literal (D-CLAUSE-SUBSCRIPT, COBOL7354). A literal is screened against the item it selects by
/// <see cref="DataNameOccurrences.ScreenOperandOccurrence"/>.</para>
/// </summary>
internal sealed record SubscriptedClauseOperand(SubscriptAdmission Y2002, SubscriptAdmission Y2014, SubscriptAdmission Y2023)
{
    /// <summary>⛔ WHETHER THE CLAUSE'S ITEM IS IDENTIFIED WHEN A STATEMENT REFERENCES IT, so an admitted subscript is evaluated then:
    /// "Unless otherwise specified, item identification is done for an identifier as the first step in the evaluation of that
    /// identifier" (§2002:14.5.4), and the clause's own general rule says when the statement references the item. True for FILE STATUS
    /// ("the data item referenced by data-name-1 is updated ... when the I-O status associated with that file connector is updated as a
    /// result of an input-output statement", §2002:12.3.4.7.3 GR1) and RELATIVE KEY ("The relative key data item associated with the
    /// execution of an input-output statement is the data item referenced by data-name-1", §2002:12.3.4.13.3 GR2): any subscript form
    /// is admitted (data-name, index-name, arithmetic expression) and each input-output statement stores into, and reads, the element
    /// the subscript names when it executes. False where the clause needs one occurrence fixed when the program is compiled, or where
    /// that is not yet built (docs/conformance/3/D-CLAUSE-SUBSCRIPT.md names which), and an admitted subscript is then an integer
    /// literal (COBOL7354).</summary>
    public bool IdentifiedAtReference { get; init; }

    /// <summary>⛔ WHETHER THE OPERAND NAMES ONLY A DESCRIPTION, so its subscript is never evaluated: SAME AS copies "the data description
    /// identified by data-name-1" (§2002:13.16.47.3 GR1), and every occurrence of a table element has the one description, so any subscript
    /// form the operand admits is screened as a subscript (§2002:8.4.1.2.2) and its value is not read.</summary>
    public bool DescribesOnly { get; init; }

    /// <summary>Whether an admitted subscript may take any form a subscript takes (§2002:8.4.1.2.1), not only an integer literal: the item
    /// is identified when a statement references it (<see cref="IdentifiedAtReference"/>), or only its description is named
    /// (<see cref="DescribesOnly"/>).</summary>
    public bool AdmitsAnySubscriptForm => IdentifiedAtReference || DescribesOnly;

    /// <summary>Why a non-literal subscript is refused on this operand (COBOL7354's reason), for a row whose item is not
    /// <see cref="IdentifiedAtReference"/>: the rule that fixes the occurrence when the program is compiled, or the open note that
    /// builds the run-time occurrence.</summary>
    public string LiteralReason { get; init; } = "";

    /// <summary>The term the clause's general format prints for the operand, as a message names it.</summary>
    public string Term { get; init; } = "data-name-n";

    /// <summary>COBOL-85's cell, the same for every operand: the data-name definition refuses what the format does not permit.</summary>
    private static readonly SubscriptAdmission Refused1985 = new(false, "§1985:III.2 p69");

    /// <summary>The cell of the edition in force.</summary>
    public SubscriptAdmission At(EditionInfo edition) => edition.Choose(Refused1985, Y2023, Y2002, Y2014);

    /// <summary>Whether the edition in force admits a subscript on the operand.</summary>
    public bool AdmitsAt(EditionInfo edition) => At(edition).Admits;

    /// <summary>FILE STATUS data-name-1: "Data-name-1 may be qualified." (§2002:12.3.4.7.2 SR1); "Data-name-1 shall not be
    /// subscripted." (§2014:12.4.4.7.2 SR1); "Data-name-1 shall not be subject to any OCCURS clauses." (§2023:12.4.5.8.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand FileStatus = new(
        new(true, "§2002:12.3.4.7.2 SR1"), new(false, "§2014:12.4.4.7.2 SR1"), new(false, "§2023:12.4.5.8.3 SR1"))
    { IdentifiedAtReference = true };

    /// <summary>RECORD KEY data-name-1 and its SOURCE data-name-2: "Data-name-1 and data-name-2 may be qualified."
    /// (§2002:12.3.4.12.2 SR1); "... shall not be subscripted." (§2014:12.4.4.11.2 SR1); "... shall not be subject to any OCCURS
    /// clauses." (§2023:12.4.5.12.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand RecordKey = new(
        new(true, "§2002:12.3.4.12.2 SR1"), new(false, "§2014:12.4.4.11.2 SR1"), new(false, "§2023:12.4.5.12.3 SR1"))
    { LiteralReason = "the key's place in the record is fixed: its \"relative location within a record shall be the same as that used when the file was created\" (§2002:12.3.4.12.3 GR3), and \"the identical byte positions referenced by data-name-1 or data-name-2 in any one record description entry are implicitly referenced as keys for all other record description entries of that file\" (§2002:12.3.4.12.3 GR4)" };

    /// <summary>ALTERNATE RECORD KEY data-name-1 and its SOURCE data-name-2, in the same words as <see cref="RecordKey"/>
    /// (§2002:12.3.4.5.2 SR1, §2014:12.4.4.5.2 SR1, §2023:12.4.5.6.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand AlternateRecordKey = new(
        new(true, "§2002:12.3.4.5.2 SR1"), new(false, "§2014:12.4.4.5.2 SR1"), new(false, "§2023:12.4.5.6.3 SR1"))
    { LiteralReason = "the key's place in the record is fixed: its \"relative location within a record shall be the same as that used when the physical file was created\" (§2002:12.3.4.5.3 GR3), and §2002:12.3.4.5.2 SR4 compares its leftmost byte position with every other key's when the program is compiled" };

    /// <summary>RELATIVE KEY data-name-1, in the same words as <see cref="FileStatus"/> (§2002:12.3.4.13.2 SR1, §2014:12.4.4.12.2
    /// SR1, §2023:12.4.5.13.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand RelativeKey = new(
        new(true, "§2002:12.3.4.13.2 SR1"), new(false, "§2014:12.4.4.12.2 SR1"), new(false, "§2023:12.4.5.13.3 SR1"))
    { IdentifiedAtReference = true };

    /// <summary>The key-level COLLATING SEQUENCE OF data-name-1: at COBOL-2002 a name of a RECORD KEY or ALTERNATE RECORD KEY
    /// clause, with no rule of its own (§2002:12.3.4.6.2 SR4); "Data-name-1 and record-key-name-1 shall not be subscripted."
    /// (§2014:12.4.4.6.2 SR6, §2023:12.4.5.7.3 SR6).</summary>
    public static readonly SubscriptedClauseOperand KeyCollatingSequence = new(
        new(true, "§2002:12.3.4.6.2 SR4"), new(false, "§2014:12.4.4.6.2 SR6"), new(false, "§2023:12.4.5.7.3 SR6"))
    { LiteralReason = "it names a record key of the file, whose place in the record is fixed (§2002:12.3.4.12.3 GR3, §2002:12.3.4.5.3 GR3)" };

    /// <summary>CONTROL data-name-1, and so the TYPE CONTROL HEADING / FOOTING and SUM RESET ON operands that repeat it:
    /// "Data-name-1 may be qualified." (§2002:13.16.15.2 SR3); "Data-name-1 shall not be subscripted." (§2014:13.18.16.2 SR3);
    /// "Data-name-1 shall not be subject to any OCCURS clauses." (§2023:13.18.16.3 SR3). The item is identified by each GENERATE and
    /// TERMINATE that processes the report, as its first act: "Subsequent executions of any GENERATE statement for that report automatically
    /// test the current value of each control data item" (§2002:13.16.15.3 GR3), and the save, swap and restore of GR4a and of TERMINATE
    /// (§2002:14.8.42.3 GR3) address the same item (<c>ReportControlModel.Held</c>).</summary>
    public static readonly SubscriptedClauseOperand Control = new(
        new(true, "§2002:13.16.15.2 SR3"), new(false, "§2014:13.18.16.2 SR3"), new(false, "§2023:13.18.16.3 SR3"))
    { IdentifiedAtReference = true };

    /// <summary>The READ and START KEY phrase's data-name-1, which names a record key of the file: "Data-name-1 or
    /// record-key-name-1 may be qualified." (§2002:14.8.29.2 SR11); from COBOL-2014 the key it names is refused a subscript by
    /// <see cref="RecordKey"/>'s own rule, so no table element is a record key (§2014:12.4.4.11.2 SR1, §2023:12.4.5.12.3 SR1;
    /// START says it of its own operand, §2014:14.9.37.2 SR4, §2023:14.9.41.3 SR4).</summary>
    public static readonly SubscriptedClauseOperand KeyPhrase = new(
        new(true, "§2002:14.8.29.2 SR11"), new(false, "§2014:12.4.4.11.2 SR1"), new(false, "§2023:14.9.41.3 SR4"))
    { LiteralReason = "it names a record key of the file, whose place in the record is fixed (§2002:12.3.4.12.3 GR3, §2002:12.3.4.5.3 GR3)" };

    /// <summary>The START statement's KEY phrase data-name-1 on a relative file, which "shall be the data item specified in the RELATIVE KEY
    /// clause" (§2002:14.8.37.2 SR5) and "may be qualified" (SR4): the operand names the clause's item, so it takes the subscript the clause
    /// takes, evaluated when the statement executes (<see cref="RelativeKey"/>). From COBOL-2014 the RELATIVE KEY item is refused a subscript
    /// (§2014:12.4.4.12.2 SR1), and START says it of its own operand at COBOL-2023 (§2023:14.9.41.3 SR4).</summary>
    public static readonly SubscriptedClauseOperand StartRelativeKeyPhrase = new(
        new(true, "§2002:14.8.37.2 SR4"), new(false, "§2014:12.4.4.12.2 SR1"), new(false, "§2023:14.9.41.3 SR4"))
    { IdentifiedAtReference = true };

    /// <summary>ASSIGN USING data-name-1: "Data-name-1 may be qualified." (§2002:12.3.4.2 SR8); from COBOL-2014 the only operand
    /// rule is "Data-name-1 shall reference an alphanumeric data item and shall not be subordinate to the file description entry
    /// for file-name-1." (§2014:12.4.4.2 SR7, §2023:12.4.5.2 SR7), which refuses no subscript. The item is identified at each OPEN,
    /// SORT or MERGE: the file connector "is associated with a physical file identified by the content of the data item referenced
    /// by data-name-1 in the runtime element that executes the OPEN, SORT, or MERGE statement" (§2002:12.3.4.3 GR3b,
    /// §2014:12.4.4.3 GR3b, §2023:12.4.5.3 GR3b).</summary>
    public static readonly SubscriptedClauseOperand AssignUsing = new(
        new(true, "§2002:12.3.4.2 SR8"), new(true, "§2014:12.4.4.2 SR7"), new(true, "§2023:12.4.5.2 SR7"))
    { IdentifiedAtReference = true };

    /// <summary>The RECORD clause's VARYING ... DEPENDING ON data-name-1 (FD and SD): "Data-name-1 shall describe an elementary
    /// unsigned integer in the working-storage, local-storage, or linkage section." (§2002:13.16.41.2 SR5, §2014:13.18.43.2 SR5,
    /// §2023:13.18.43.3 SR6), which refuses no subscript. The item is identified at each input-output statement that reads or sets it:
    /// "During the execution of a RELEASE, REWRITE, or WRITE statement, the number of bytes in the record is determined ... by the
    /// content of the data item referenced by data-name-1" (§2002:13.16.41.3 GR13a), and "after the successful execution of a READ or
    /// RETURN statement for the file, the contents of the data item referenced by data-name-1 will indicate the number of bytes in the
    /// record just read" (§2002:13.16.41.3 GR15).</summary>
    public static readonly SubscriptedClauseOperand RecordDependingOn = new(
        new(true, "§2002:13.16.41.2 SR5"), new(true, "§2014:13.18.43.2 SR5"), new(true, "§2023:13.18.43.3 SR6"))
    { IdentifiedAtReference = true };

    /// <summary>LINAGE data-name-1 through data-name-4: "Data-name-1, data-name-2, data-name-3, data-name-4 may be qualified and
    /// shall reference elementary unsigned numeric integer data items." (§2002:13.16.32.2 SR1); "Data-name-1, data-name-2,
    /// data-name-3, and data-name-4 shall not be subscripted." (§2014:13.18.34.2 SR1); "... shall not be subject to any OCCURS
    /// clauses." (§2023:13.18.34.3 SR1). The item is identified only when a statement reads the operand: "at the following times when
    /// the indicated statement references the associated file" (§2002:13.16.32.3 GR6b), the completion of an OPEN OUTPUT, a WRITE
    /// ADVANCING PAGE and a WRITE that overflows the page.</summary>
    public static readonly SubscriptedClauseOperand Linage = new(
        new(true, "§2002:13.16.32.2 SR1"), new(false, "§2014:13.18.34.2 SR1"), new(false, "§2023:13.18.34.3 SR1"))
    { IdentifiedAtReference = true };

    /// <summary>The OCCURS clause's DEPENDING ON data-name-1, in the data division's Format 2 and the report writer's Format 3:
    /// "Data-name-1 and data-name-2 may be qualified." (§2002:13.16.36.2 SR2); "Data-name-1 and data-name-2 shall not be
    /// subscripted." (§2014:13.18.38.2 SR2, §2023:13.18.38.3 SR2). The item is identified at each reference to the table: "At the time
    /// the subject of entry is referenced or any data item subordinate or superordinate to the subject of entry is referenced, the value of
    /// the data item referenced by data-name-1 shall fall within the bounds" (§2002:13.16.36.3 GR7; <c>PlaceBuilder.ResolveDepending</c>).</summary>
    public static readonly SubscriptedClauseOperand OccursDependingOn = new(
        new(true, "§2002:13.16.36.2 SR2"), new(false, "§2014:13.18.38.2 SR2"), new(false, "§2023:13.18.38.3 SR2"))
    { IdentifiedAtReference = true };

    /// <summary>SAME AS data-name-1: "Data-name-1 may be qualified." (§2002:13.16.47.2 SR1); "Data-name-1 shall not be
    /// subscripted." (§2014:13.18.49.2 SR1); "Data-name-1 shall not be subject to any OCCURS clauses." (§2023:13.18.49.3 SR1).</summary>
    public static readonly SubscriptedClauseOperand SameAs = new(
        new(true, "§2002:13.16.47.2 SR1"), new(false, "§2014:13.18.49.2 SR1"), new(false, "§2023:13.18.49.3 SR1"))
    { DescribesOnly = true };

    /// <summary>PADDING CHARACTER data-name-1: "Data-name-1 may be qualified." (§2002:12.3.4.10.2 SR2). COBOL-2014 deleted the
    /// clause (§2014:E.2 item 19) and COBOL-2023 does not have it, so neither cell admits anything. The item is read "at the time the OPEN
    /// statement that creates the file is executed" (§2002:12.3.4.10.3 GR3), so any subscript form is admitted.</summary>
    public static readonly SubscriptedClauseOperand PaddingCharacter = new(
        new(true, "§2002:12.3.4.10.2 SR2"), new(false, "§2014:E.2 item 19"), new(false, "§2014:E.2 item 19"))
    { IdentifiedAtReference = true };

    /// <summary>The SELECT WHEN clause's condition-name-1: a user-defined word "including qualification and subscription if needed"
    /// (§2014:5.2.3; §2002:5.1.3, §2023:5.2.4), which no rule of the clause restricts (§2002:13.16.49.2, §2014:13.18.51.2,
    /// §2023:13.18.51.3). The subscript is an integer literal: "all instances of condition-name-1 shall be associated with a conditional
    /// variable defined at the same position in the record" (§2023:13.18.51.3 SR4), and a subscript read when a statement executes
    /// names no one position (docs/conformance/3/D-CLAUSE-SUBSCRIPT.md).</summary>
    public static readonly SubscriptedClauseOperand SelectWhen = new(
        new(true, "§2002:13.16.49.2 SR4"), new(true, "§2014:13.18.51.2 SR4"), new(true, "§2023:13.18.51.3 SR4"))
    {
        Term = "condition-name-1",
        LiteralReason = "its conditional variable is \"defined at the same position in the record\" as every other of the file, and a subscript evaluated at run time names no one position",
    };
}
