// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>The rules of file control entries, file description entries and the input-output, sort and merge statements that differ by
/// edition.</summary>
public readonly partial record struct EditionInfo
{
    /// <summary>Whether the entries of an external file agree by COBOL-85's rules: every record description of the file is the same length
    /// (§1985:VII.3.8.4 GR2), one program's included. From COBOL-2002 the file description entries agree by one list of clauses and in their
    /// smallest and largest record size (§2002:13.3.4.3 GR2; §2014:13.4.4.3 GR2; §2023:13.4.5.4 GR2).</summary>
    public bool ExternalFileRecordsAreOneLength => Year < 2002;

    /// <summary>Whether the FILE STATUS and LINAGE items of an external file are elements of the run unit that shall be external
    /// (§2023:14.8.4.2; §2023:E.2 item 9), every file control entry of the file naming the same FILE STATUS item
    /// (§2023:12.4.5.3 GR1i; §2023:E.2 item 12). Before COBOL-2023 only the file description entry's own rule reaches a LINAGE item
    /// (§1985:VII.3.7.4 GR11c; §2002:13.3.4.3 GR2c; §2014:13.4.4.3 GR2c), and none a FILE STATUS item.</summary>
    public bool ExternalFileItemsShallBeExternal => Year >= 2023;

    /// <summary>Whether a FILE STATUS item may be based: COBOL-2002 and COBOL-2014 state no bar (§2002:12.3.4.7.2; §2014:12.4.4.7.2), and
    /// COBOL-2023 does (§2023:12.4.5.8.3 SR4). COBOL-85 has no based item.</summary>
    public bool FileStatusItemMayBeBased => Year < 2023;

    /// <summary>Whether a file description entry needs a record description entry: at COBOL-85 (§1985:VII.3.2.3 SR3; §1985:VIII.3.2.3 SR3;
    /// §1985:IX.3.2.3 SR3). From COBOL-2002 a file with a RECORD clause may omit them (§2023:13.4.5.3 SR3).</summary>
    public bool FileDescriptionNeedsRecordDescription => Year < 2002;

    /// <summary>Whether the general format of a file description entry is its module's (§1985:VII.3.2.2; §1985:VIII.3.2.2; §1985:IX.3.2.2;
    /// §1985:XIII.3.2.2) and not one of the formats of one clause (§2002:13.3.4.1; §2014:13.4.4.1; §2023:13.4.5.2).</summary>
    public bool FileDescriptionFormatIsPerModule => Year < 2002;

    /// <summary>Whether the alphabet of a CODE-SET clause may be one its ALPHABET clause defines with literals: COBOL-85 bars it as a syntax
    /// rule (§1985:VII.3.4.3 SR2). From COBOL-2002 what the implementation cannot convert is its own to say.</summary>
    public bool CodeSetAdmitsLiteralAlphabet => Year >= 2002;

    /// <summary>Whether the rules of the CODE-SET clause reach the items of the file's report group description entries: COBOL-85 asks them of
    /// "all data in the file" (§1985:VII.3.4.3 SR1). From COBOL-2002 they are asked of the elementary items of the file's record
    /// description entries (§2023:13.18.13.3 SR3).</summary>
    public bool CodeSetReachesReportItems => Year < 2002;

    /// <summary>Whether the range of a RECORD CONTAINS clause is described by a general rule, whose two integers are the sizes of the smallest
    /// and largest record (§1985:VII.3.8.4 GR14). From COBOL-2002 a syntax rule orders them (§2002:13.16.41.2 SR8;
    /// §2023:13.18.43.3 SR9).</summary>
    public bool RecordRangeIsAGeneralRule => Year < 2002;

    /// <summary>Whether a system-name belongs to one of the types device-name, feature-name and switch-name alone (§2002:8.3.1.1.2;
    /// §2023:8.3.2.3.1). COBOL-85 has the one type implementor-name for all three (§1985:IV.4.2.2.1.2).</summary>
    public bool SystemNameTypesAreDisjoint => Year >= 2002;

    /// <summary>Whether READ, WRITE, REWRITE, DELETE and START need an exception phrase where no USE procedure applies
    /// (§1985:IX.4.5.3 SR7; §1985:VIII.4.6.3 SR4; §1985:VIII.4.3.3 SR2). COBOL-2002 and later print no such rule
    /// (§2023:14.9.30.4 GR24d).</summary>
    public bool ExceptionPhraseIsRequired => Year < 2002;

    /// <summary>Whether a sequential READ of a file in dynamic access mode writes NEXT (§1985:VIII.4.5.3 SR3; §1985:IX.4.5.3 SR5). From
    /// COBOL-2002 an AT END or NOT AT END phrase implies it (§2023:14.9.30.3 SR9).</summary>
    public bool DynamicReadWritesNext => Year < 2002;

    /// <summary>Whether the INTO or FROM item of READ, RETURN, WRITE, REWRITE and RELEASE shall stand outside the file's record area:
    /// COBOL-85 and COBOL-2002 (§1985:IX.4.5.3 SR1; §2002:14.8.29.2 SR2; §2002:14.8.47.2 SR4). COBOL-2014 withdraws the five rules
    /// (§2014:E.3 item 21).</summary>
    public bool PhraseOperandIsOutsideRecordArea => Year < 2014;

    /// <summary>Whether the result class a FROM phrase asks is asked of every function: from COBOL-2014 (§2014:14.9.33.2 SR7;
    /// §2023:14.9.35.3 SR8). COBOL-2002 asks it of an intrinsic function alone (§2002:14.8.33.2 SR8).</summary>
    public bool FromPhraseRuleReachesEveryFunction => Year >= 2014;

    /// <summary>Whether an input-output statement of a contained program shall not reference a file a containing program describes without the
    /// GLOBAL clause (§2002:13.16.25.2 SR3; §2014:13.18.27.2 SR3), its global record-names included. COBOL-85 lets a contained program
    /// reference a global name with no other condition (§1985:X.4.6.4 GR2).</summary>
    public bool ContainedInputOutputNeedsGlobalFile => Year >= 2002;

    /// <summary>Whether INITIATE, GENERATE and TERMINATE of a containing program's report ask the GLOBAL clause of its file description entry
    /// (§2002:14.8.20.2 SR2; §2002:14.8.15.2 SR3; §2002:14.8.42.2 SR2; §2023:14.9.21.3 SR2). COBOL-85 asks only that a report description
    /// entry define the report (§1985:XIII.4.7.3 SR1).</summary>
    public bool ContainedReportNeedsGlobalFile => Year >= 2002;

    /// <summary>Whether a record description entry of a sort-merge file is barred from an input-output statement but for FROM and INTO
    /// (§2002:13.3.5.2 SR4; §2023:13.4.6.3 SR4). COBOL-85 bars the statements of the file itself (§1985:XI.3.2.3 SR3).</summary>
    public bool SortMergeRecordIsBarredFromInputOutput => Year >= 2002;

    /// <summary>Whether two GIVING files of one SORT may share a SAME RECORD AREA clause: from COBOL-2002, which bars the SAME AREA clause alone
    /// (§2002:14.8.36.2 SR10; §2023:14.9.40.3 SR10). COBOL-85 bars every SAME clause (§1985:XI.4.4.3 SR9).</summary>
    public bool SortGivingFilesMayShareRecordArea => Year >= 2002;

    /// <summary>Whether the subject of a table SORT writes ALL as its rightmost subscript where the table is subject to more than one OCCURS
    /// clause: COBOL-2002 alone (§2002:14.8.36.2 SR13). COBOL-2014 and COBOL-2023 refer the subscripts to the rules of subscripting
    /// (§2014:14.9.36.2 SR13; §2023:14.9.40.3 SR13), which let the subject omit its own level's. COBOL-85 has no table SORT.</summary>
    public bool TableSortSubjectWritesRightmostAll => Year == 2002;

    /// <summary>Whether the range of an input or output procedure and of a USE BEFORE REPORTING procedure is a syntax rule: at COBOL-85 a RELEASE
    /// and a RETURN stand within it (§1985:XI.4.4.4 GR7; §1985:XI.4.4.4 GR10). From COBOL-2002 the run time raises EC-FLOW-RELEASE,
    /// EC-FLOW-RETURN and EC-FLOW-REPORT (§2002:14.5.12.1.5).</summary>
    public bool ProcedureRangesAreCheckedAtCompileTime => Year < 2002;

    /// <summary>Whether a RELEASE statement shall not name the record of a merge file (§2002:9.1.17; §2014:9.1.17; §2023:9.1.20). COBOL-85
    /// states no such rule.</summary>
    public bool ReleaseIsBarredFromMergeFile => Year >= 2002;

    /// <summary>Whether SORT, MERGE, COMMIT and ROLLBACK are barred from the procedures of a SORT or MERGE by syntax rules: from COBOL-2023
    /// (§2023:14.9.40.3 SR3; §2023:14.9.24.3 SR1).</summary>
    public bool SortMergePlacementIsRestricted => Year >= 2023;
}
