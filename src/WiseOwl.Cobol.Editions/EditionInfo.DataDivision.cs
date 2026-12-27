// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>The rules of data description entries, PICTURE character-strings, special registers and the communication section that differ by
/// edition.</summary>
public readonly partial record struct EditionInfo
{
    /// <summary>Whether the SYNCHRONIZED clause may be specified for an item of usage index: COBOL-85 bars it (§1985:VI.5.14.3 SR6). From
    /// COBOL-2002 no rule does, and the item's alignment is the implementor's (§2002:13.16.58.3 GR9).</summary>
    public bool IndexItemMayBeSynchronized => Year >= 2002;

    /// <summary>Whether the size of a communication description's record and of a message counts standard data format characters, where a binary
    /// or packed item counts its digits: at COBOL-85 (§1985:XIV.2.2.3 SR5; §1985:IV.4.3.4). COBOL-2002 counts the record's character
    /// positions in storage. COBOL-2014 removed the facility (§2014:E.2 item 19).</summary>
    public bool CommunicationSizesAreStandardDataFormat => Year < 2002;

    /// <summary>Whether RECEIVE and SEND ask a class of the item that holds the message: from COBOL-2002, whose Annex A.2 adds the rules
    /// (§2002:A.2.5.2 SR2; §2002:A.2.6.2 SR2). At COBOL-85 no rule names the class of RECEIVE's identifier-1 (§1985:XIV.3.5.3), and
    /// SEND's is restricted when it is a function-identifier alone (§1985:XIV.3.6.3 SR6).</summary>
    public bool MessageItemHasAClassRule => Year >= 2002;

    /// <summary>Whether an external CONSTANT RECORD needs a TYPE clause that names a strongly typed definition: from COBOL-2023
    /// (§2023:13.16.3 SR13; §2023:E.2 item 10). COBOL-2014, which introduced the clause, states no such requirement
    /// (§2014:13.16.2 SR13).</summary>
    public bool ExternalConstantRecordNeedsStrongType => Year >= 2023;

    /// <summary>Whether the rule on strong typing and external data reaches every external record, an external file's included
    /// (§2023:13.18.22.3 SR5). Before COBOL-2023 it reaches the entry that writes the EXTERNAL clause (§2002:13.16.20.2 SR4;
    /// §2014:13.18.22.2 SR4).</summary>
    public bool StrongTypeRuleReachesEveryExternalRecord => Year >= 2023;

    /// <summary>Whether two runtime elements that describe one external item differently are a condition of the run unit: EC-EXTERNAL-FORMAT-CONFLICT
    /// for a record (§2023:14.8.4.3), EC-EXTERNAL-FILE-MISMATCH and EC-EXTERNAL-DATA-MISMATCH for a file connector (§2023:14.8.4.4, §2023:14.8.4.2). Before COBOL-2023 no text states a result, and the descriptions of a compilation group break the rule of the
    /// EXTERNAL clause (§1985:X.4.5.4 GR2; §2002:13.16.20.3 GR4; §2014:13.18.22.3 GR4).</summary>
    public bool ExternalDisagreementIsRunTime => Year >= 2023;

    /// <summary>Whether the descriptions of one external record agree in the VALUE clause of the record-name (§2002:13.16.20.3 GR4;
    /// §2014:13.18.22.3 GR4). A COBOL-85 external record writes no VALUE clause (§1985:X.4.5.3 SR3), so its descriptions agree in size.</summary>
    public bool ExternalRecordsAgreeInValue => Year >= 2002;

    /// <summary>Whether the name of an external record names no other external item of the run unit (§2002:8.4.1.1; §2014:8.4.1;
    /// §2023:8.4.2.1), and not only none of a program contained within or containing the one that describes it (§1985:IV.4.3.8.1 p2).</summary>
    public bool ExternalRecordNameIsUniqueInRunUnit => Year >= 2002;

    /// <summary>Whether a property may be an object reference described with the ACTIVE-CLASS phrase: COBOL-2002 asks only the shape of a
    /// property method's header (§2002:11.6.2 SR6) and nothing of the PROPERTY clause's subject (§2002:13.16.40.2). COBOL-2014 bars the
    /// phrase from both (§2014:11.7.2 SR6; §2014:11.7.2 SR7; §2014:13.18.42.2 SR6), as COBOL-2023 does (§2023:13.18.42.3 SR6).</summary>
    public bool PropertyMayBeActiveClass => Year < 2014;

    /// <summary>Whether the edition has variable-length groups: from COBOL-2014 (§2014:8.5.1.9). Before it a rule that excludes a strongly-typed
    /// group and a variable-length group excludes the first alone.</summary>
    public bool HasVariableLengthGroup => Year >= 2014;

    /// <summary>Whether the VALUE clause of a content-validation entry follows the rule of a group-level VALUE clause, so that none stands below
    /// a group that has one: from COBOL-2023, whose rules of format 5 list it (§2023:13.18.63.3 SR36, SR13). COBOL-2002 and COBOL-2014 state it
    /// for formats 1 and 2 alone (§2002:13.16.61.2 SR11; §2014:13.18.63.2 SR12).</summary>
    public bool ContentEntryTakesGroupValueRule => Year >= 2023;

    /// <summary>Whether no entry that contains an OCCURS clause may stand between the entry of a table and the entry of its key
    /// (§1985:VI.5.8.3 SR12). From COBOL-2002 the bar is on a group of the key's own hierarchy (§2002:F.2 item 84;
    /// §2023:13.18.38.3 SR4).</summary>
    public bool OccursKeyBarsInterveningTable => Year < 2002;

    /// <summary>Whether a PICTURE that holds the symbol S may stand beside a BLANK WHEN ZERO clause: COBOL-85 makes the item numeric edited
    /// (§1985:VI.5.4.4 GR2). From COBOL-2002 the symbol is barred there (§2002:13.16.38.2 SR18; §2014:13.18.40.2 SR19;
    /// §2023:13.18.40.3 SR22).</summary>
    public bool BlankWhenZeroAdmitsSignedPicture => Year < 2002;

    /// <summary>Whether a parenthesized repetition factor follows any symbol of a PICTURE character-string (§2002:13.16.38.2 SR7;
    /// §2023:13.18.40.3 SR6), and not only the symbols COBOL-85 lists (§1985:VI.5.9.4 GR7), which leave out S, V, the decimal point, CR and DB.</summary>
    public bool PictureFactorFollowsAnySymbol => Year >= 2002;

    /// <summary>Whether every lowercase letter of a PICTURE character-string is its uppercase letter (§2002:13.16.38.2 SR3). COBOL-85 folds the
    /// letters of A, B, P, S, V, X, Z, CR and DB alone (§1985:VI.5.9.3 SR3).</summary>
    public bool PictureFoldsEveryLetter => Year >= 2002;

    /// <summary>Whether a currency symbol may stand at the right of a PICTURE character-string (§2002:13.16.38.2 SR23; §2023:13.18.40.3 SR26).
    /// At COBOL-85 it is the leftmost symbol, or follows a sign (§1985:VI.5.9.5 GR6).</summary>
    public bool CurrencySymbolMayTrail => Year >= 2002;

    /// <summary>Whether the literal of a condition-name is bounded by the size of its conditional variable: at COBOL-85, whose rule names "an
    /// item" (§1985:VI.5.15.3 SR3) and gives a condition-name its variable's characteristics (§1985:VI.5.15.5 GR1). From COBOL-2002 the
    /// rule names an elementary item's explicit PICTURE clause (§2002:13.16.61.2 SR4), which a condition-name has not.</summary>
    public bool ConditionNameLiteralIsSizedByItsVariable => Year < 2002;

    /// <summary>Whether the LINAGE-COUNTER register is a temporary data item (§2002:8.4.2.13.3 GR1; §2014:8.4.2.14.3 GR1;
    /// §2023:8.4.3.14.4 GR1). COBOL-85 generates it for the LINAGE clause of a file description entry (§1985:VII.1.3.7), and so in the
    /// file section.</summary>
    public bool LinageCounterIsTemporary => Year >= 2002;

    /// <summary>Whether reference modification takes every identifier that references an admitted item (§2002:8.4.2.3.1; §2014:8.4.2.3.1;
    /// §2023:8.4.3.3.2). COBOL-85 modifies a data-name or a function (§1985:IV.4.3.8.4.2), and a special register is neither.</summary>
    public bool ReferenceModificationTakesAnyIdentifier => Year >= 2002;

    /// <summary>Whether the LINAGE-COUNTER a source element names is chosen among all the LINAGE files it can reference (§2014:8.4.1.1.2 SR8;
    /// §2023:8.4.2.2.3 SR8). Before COBOL-2014 it is the counter of the nearest program that describes such a file
    /// (§1985:X.1.3.8.2 GR3b.1).</summary>
    public bool LinageCounterCountsEveryVisibleFile => Year >= 2014;

    /// <summary>Whether the keyword SUM in a report description entry is the SUM clause unless FUNCTION precedes it: from COBOL-2014
    /// (§2014:13.18.54.2 SR9; §2023:13.18.54.3 SR9). COBOL-2002, whose repository may drop the keyword FUNCTION, states no such rule
    /// (§2002:13.16.52.2).</summary>
    public bool SumInReportEntryIsTheClause => Year >= 2014;
}
