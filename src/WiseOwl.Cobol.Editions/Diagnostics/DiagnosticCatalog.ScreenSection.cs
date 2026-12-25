// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Editions.Diagnostics;

/// <summary>The diagnostics of the screen description entry (ISO §2023:13.17) and its clauses: one per syntax rule, reported by
/// <c>ScreenSectionBinder</c> and <c>ScreenTransferBinder</c> with the rule of the edition in force, and the warnings of
/// docs/rearchitecture/DESIGN-screen-facility.md section 2.13. The codes are COBOL9771 to COBOL9810.</summary>
public static partial class DiagnosticCatalog
{
    private const string NoScreenSectionIn1985 =
        "ANSI X3.23-1985 has no Screen Section (§1985:VI.4.5.2 lists the sections of its Data Division), so there is no 1985 rule to "
        + "cite; the message names the rule of the edition where the screen description entry begins (COBOL-2002).";

    private static DiagnosticDescriptor ScreenRule(string code, string id, string title, string iso,
        DiagnosticSeverity severity = DiagnosticSeverity.Error) =>
        new(code, id, severity, title, iso, No1985Rule: NoScreenSectionIn1985);

    /// <summary>COBOL9771: the level-number of a screen description entry.</summary>
    public static readonly DiagnosticDescriptor ScreenLevelNumber = ScreenRule("COBOL9771", "screen-level-number",
        "The level-number of a screen description entry is outside its range. ISO §2023:13.17.3 SR3, of a group screen item: "
        + "\"Level-number shall be a number from 1 through 48.\" SR5, of an elementary screen item: \"Level-number shall be a number "
        + "from 1 through 49.\"",
        "ISO §2023:13.17.3 SR3 / §2023:13.17.3 SR5");

    /// <summary>COBOL9772: GLOBAL on an entry that is not a level-1 entry with a screen-name.</summary>
    public static readonly DiagnosticDescriptor ScreenGlobalPlacement = ScreenRule("COBOL9772", "screen-global-placement",
        "The GLOBAL clause of a screen description entry is written on an entry that is not a level 1 entry with a screen-name. ISO "
        + "§2023:13.17.3 SR2: \"If the GLOBAL clause is specified, the screen-name format of the entry-name clause shall be specified "
        + "and level-number shall be 1.\"",
        "ISO §2023:13.17.3 SR2");

    /// <summary>COBOL9773: a clause that the format of a group screen item does not have.</summary>
    public static readonly DiagnosticDescriptor ScreenClauseOnGroup = ScreenRule("COBOL9773", "screen-clause-on-group",
        "A group screen description entry writes a clause that only an elementary entry has. Format 1 of the screen description entry "
        + "(ISO §2023:13.17.2) has the GLOBAL, LINE, COLUMN, BLANK SCREEN, BELL, BLINK, HIGHLIGHT, LOWLIGHT, FOREGROUND-COLOR, "
        + "BACKGROUND-COLOR, REVERSE-VIDEO, UNDERLINE, SIGN, FULL, AUTO, SECURE, REQUIRED, OCCURS and USAGE clauses; BLANK LINE, "
        + "ERASE, PICTURE, FROM, TO, USING, VALUE, BLANK WHEN ZERO and JUSTIFIED belong to format 2.",
        "ISO §2023:13.17.2");

    /// <summary>COBOL9774: more than one of the source and destination choices.</summary>
    public static readonly DiagnosticDescriptor ScreenSourceChoice = ScreenRule("COBOL9774", "screen-source-choice",
        "A screen description entry writes more than one of the choices of its source and destination: the FROM and TO clauses, the "
        + "USING clause, the VALUE clause. Format 2 of the screen description entry (ISO §2023:13.17.2) prints them as alternatives.",
        "ISO §2023:13.17.2");

    /// <summary>COBOL9775: an elementary entry with none of the combinations SR7 lists.</summary>
    public static readonly DiagnosticDescriptor ScreenElementaryIncomplete = ScreenRule("COBOL9775", "screen-elementary-incomplete",
        "An elementary screen description entry has none of the clause combinations it needs. ISO §2023:13.17.3 SR7: \"For an "
        + "elementary screen item, the associated screen description entry shall include at least one of the following\": a PICTURE "
        + "clause and a FROM, TO, or USING clause; a PICTURE clause and a VALUE clause with a numeric literal; a VALUE clause "
        + "specifying an alphanumeric, boolean, or national literal; a BLANK clause; an ERASE clause; a BELL clause.",
        "ISO §2023:13.17.3 SR7");

    /// <summary>COBOL9776: FULL with JUSTIFIED.</summary>
    public static readonly DiagnosticDescriptor ScreenFullJustified = ScreenRule("COBOL9776", "screen-full-justified",
        "A screen description entry writes the FULL clause and the JUSTIFIED clause. ISO §2023:13.17.3 SR8: \"If the FULL clause is "
        + "specified, the JUSTIFIED clause shall not be specified.\"",
        "ISO §2023:13.17.3 SR8");

    /// <summary>COBOL9777: the LOCALE phrase of PICTURE with SIGN.</summary>
    public static readonly DiagnosticDescriptor ScreenLocaleSign = ScreenRule("COBOL9777", "screen-locale-sign",
        "A screen description entry writes the LOCALE phrase of the PICTURE clause and the SIGN clause. ISO §2023:13.17.3 SR9: \"If "
        + "the LOCALE phrase of the PICTURE clause is specified, the SIGN clause shall not be specified.\"",
        "ISO §2023:13.17.3 SR9");

    /// <summary>COBOL9778: a clause written twice in one entry, or HIGHLIGHT beside LOWLIGHT.</summary>
    public static readonly DiagnosticDescriptor ScreenClauseRepeated = ScreenRule("COBOL9778", "screen-clause-repeated",
        "A screen description entry writes a clause more than once, or writes both the HIGHLIGHT and the LOWLIGHT clause. The general "
        + "format of the screen description entry (ISO §2023:13.17.2) has each clause once and HIGHLIGHT and LOWLIGHT as alternatives.",
        "ISO §2023:13.17.2");

    /// <summary>COBOL9779: a USAGE other than DISPLAY or NATIONAL.</summary>
    public static readonly DiagnosticDescriptor ScreenUsage = ScreenRule("COBOL9779", "screen-usage",
        "The USAGE clause of a screen description entry names a usage other than DISPLAY or NATIONAL. ISO §2023:13.18.60.3 SR17: \"In "
        + "a screen description entry, only DISPLAY or NATIONAL may be specified.\"",
        "ISO §2023:13.18.60.3 SR17");

    /// <summary>COBOL9780: the literal of a screen item's VALUE clause.</summary>
    public static readonly DiagnosticDescriptor ScreenValueLiteral = ScreenRule("COBOL9780", "screen-value-literal",
        "The VALUE clause of a screen description entry has a literal the screen section does not admit. ISO §2023:13.18.63.3 SR15: "
        + "\"In the screen section, literal-1 shall be an alphanumeric literal if usage display is specified or a national literal if "
        + "usage national is specified. Literal-1 shall not be a figurative constant.\"",
        "ISO §2023:13.18.63.3 SR15");

    /// <summary>COBOL9781: the identifier of a LINE or COLUMN clause.</summary>
    public static readonly DiagnosticDescriptor ScreenPositionOperand = ScreenRule("COBOL9781", "screen-position-operand",
        "The identifier of the LINE or COLUMN clause of a screen description entry is no elementary unsigned integer data item of the "
        + "file, working-storage, local-storage or linkage section. ISO §2023:13.18.35.3 SR12 and §2023:13.18.14.3 SR12: \"Identifier-1 "
        + "shall be described in the file, working-storage, local-storage, or linkage section as an elementary unsigned integer data "
        + "item.\"",
        "ISO §2023:13.18.35.3 SR12 / §2023:13.18.14.3 SR12");

    /// <summary>COBOL9782: PLUS or MINUS on the first elementary item of a screen record.</summary>
    public static readonly DiagnosticDescriptor ScreenRelativeFirstItem = ScreenRule("COBOL9782", "screen-relative-first-item",
        "The LINE or COLUMN clause of the first elementary item of a screen record writes PLUS or MINUS. ISO §2023:13.18.35.3 SR13 and "
        + "§2023:13.18.14.3 SR13: \"Neither the PLUS phrase nor the MINUS phrase shall be specified for the first elementary item in a "
        + "screen record.\"",
        "ISO §2023:13.18.35.3 SR13 / §2023:13.18.14.3 SR13");

    /// <summary>COBOL9783: the identifier of a color clause.</summary>
    public static readonly DiagnosticDescriptor ScreenColorOperand = ScreenRule("COBOL9783", "screen-color-operand",
        "The identifier of the FOREGROUND-COLOR or BACKGROUND-COLOR clause is no unsigned integer data item of the file, "
        + "working-storage, local-storage or linkage section. ISO §2023:13.18.23.3 SR1 and §2023:13.18.4.3 SR1: \"Identifier-1 shall be "
        + "described in the file, working-storage, local-storage, or linkage section as an unsigned integer data item.\"",
        "ISO §2023:13.18.23.3 SR1 / §2023:13.18.4.3 SR1");

    /// <summary>COBOL9784: a color integer outside 0 to 7.</summary>
    public static readonly DiagnosticDescriptor ScreenColorRange = ScreenRule("COBOL9784", "screen-color-range",
        "The integer of the FOREGROUND-COLOR or BACKGROUND-COLOR clause is not a color number. ISO §2023:13.18.23.3 SR2 and "
        + "§2023:13.18.4.3 SR2: \"Integer-1 shall have a value in the range of 0 to 7.\"",
        "ISO §2023:13.18.23.3 SR2 / §2023:13.18.4.3 SR2");

    /// <summary>COBOL9785: the operand of FROM or USING is no legal MOVE sender for the item.</summary>
    public static readonly DiagnosticDescriptor ScreenSourceCategory = ScreenRule("COBOL9785", "screen-source-category",
        "The operand of the FROM or USING clause of a screen description entry cannot be moved to the screen item. ISO §2023:13.18.25.3 "
        + "SR2: \"The category of identifier-1 and literal-1 shall be a permissible category as a sending operand in a MOVE statement "
        + "where the receiving operand has the same PICTURE clause as the subject of the entry.\" §2023:13.18.61.3 SR2 says the same of "
        + "the USING clause.",
        "ISO §2023:13.18.25.3 SR2 / §2023:13.18.61.3 SR2");

    /// <summary>COBOL9786: the operand of TO or USING is no legal MOVE receiver for the item.</summary>
    public static readonly DiagnosticDescriptor ScreenDestinationCategory = ScreenRule("COBOL9786", "screen-destination-category",
        "The screen item cannot be moved to the operand of its TO or USING clause. ISO §2023:13.18.56.3 SR1: \"The category of "
        + "identifier-1 shall be a permissible category as a receiving operand in a MOVE statement where the sending operand has the "
        + "same PICTURE clause as the subject of the entry.\" §2023:13.18.61.3 SR1 says the same of the USING clause.",
        "ISO §2023:13.18.56.3 SR1 / §2023:13.18.61.3 SR1");

    /// <summary>COBOL9787: the operand of FROM, TO or USING is a variable-length group, or is not defined in one of the four sections.</summary>
    public static readonly DiagnosticDescriptor ScreenOperandItem = ScreenRule("COBOL9787", "screen-operand-item",
        "The identifier of the FROM, TO or USING clause of a screen description entry is an item the clause does not admit. ISO "
        + "§2023:13.18.56.3 SR2 and §2023:13.18.61.3 SR3: \"Identifier-1 shall be defined in the file, working-storage, local-storage, "
        + "or linkage section. Identifier-1 shall not specify a variable-length group.\" §2023:13.18.25.3 SR4: \"Identifier-1 shall not "
        + "reference a variable-length group.\" The rule of the variable-length group begins with COBOL-2014.",
        "ISO §2023:13.18.56.3 SR2 / §2023:13.18.61.3 SR3 / §2023:13.18.25.3 SR4");

    /// <summary>COBOL9788: a zero-length literal in FROM.</summary>
    public static readonly DiagnosticDescriptor ScreenFromZeroLength = ScreenRule("COBOL9788", "screen-from-zero-length",
        "The literal of the FROM clause of a screen description entry is a zero-length literal. ISO §2023:13.18.25.3 SR5: \"Literal-1 "
        + "shall not be a zero-length literal.\" The rule begins with COBOL-2014.",
        "ISO §2023:13.18.25.3 SR5");

    /// <summary>COBOL9789: an OCCURS clause with an optional phrase.</summary>
    public static readonly DiagnosticDescriptor ScreenOccursFormat = ScreenRule("COBOL9789", "screen-occurs-format",
        "The OCCURS clause of a screen description entry writes a phrase beside its integer. ISO §2023:13.18.38.3 SR11: \"An OCCURS "
        + "clause specified in a screen description entry shall be a format 1 OCCURS clause without any optional phrases.\"",
        "ISO §2023:13.18.38.3 SR11");

    /// <summary>COBOL9790: more than two dimensions.</summary>
    public static readonly DiagnosticDescriptor ScreenOccursDimensions = ScreenRule("COBOL9790", "screen-occurs-dimensions",
        "A screen description entry is in a table of more than two dimensions. ISO §2023:13.18.38.3 SR12: \"The maximum number of "
        + "dimensions for a table described in a screen description entry is two.\"",
        "ISO §2023:13.18.38.3 SR12");

    /// <summary>COBOL9791: the table of a FROM, TO or USING operand does not match the screen item's.</summary>
    public static readonly DiagnosticDescriptor ScreenOccursOperandTable = ScreenRule("COBOL9791", "screen-occurs-operand-table",
        "The operand of the FROM, TO or USING clause of a screen item in a table is not an element of a table of the same shape, or is "
        + "written with subscripts. ISO §2023:13.18.38.3 SR13 requires that the screen description entry \"be part of a table with the "
        + "same number of dimensions and number of occurrences in each dimension as the identifier representing the receiving or "
        + "sending operand\", and §2023:13.18.25.3 SR3 that \"identifier-1 shall be specified without the subscripting normally "
        + "required\".",
        "ISO §2023:13.18.38.3 SR13 / §2023:13.18.25.3 SR3 / §2023:13.18.56.3 SR3 / §2023:13.18.61.3 SR4");

    /// <summary>COBOL9792: an absolute LINE or COLUMN in an entry with OCCURS.</summary>
    public static readonly DiagnosticDescriptor ScreenOccursPosition = ScreenRule("COBOL9792", "screen-occurs-position",
        "A screen description entry with the OCCURS clause writes a LINE or COLUMN clause without PLUS or MINUS, and its other "
        + "position clause is not relative either. ISO §2023:13.18.38.3 SR14: \"If a screen description entry that includes the OCCURS "
        + "clause also contains the COLUMN clause, then the COLUMN clause shall include the PLUS or MINUS phrase, unless the screen "
        + "description entry also includes a LINE clause with a PLUS or MINUS phrase.\" SR15 says the same of the LINE clause.",
        "ISO §2023:13.18.38.3 SR14 / §2023:13.18.38.3 SR15");

    /// <summary>COBOL9793: a word that is neither PLUS nor MINUS before the operand of LINE or COLUMN.</summary>
    public static readonly DiagnosticDescriptor ScreenPositionSign = ScreenRule("COBOL9793", "screen-position-sign",
        "The LINE or COLUMN clause of a screen description entry writes a word before its operand that is neither PLUS nor MINUS. "
        + "Format 2 of the LINE clause (ISO §2023:13.18.35.2) and of the COLUMN clause (§2023:13.18.14.2) admit PLUS, +, MINUS or - "
        + "there.",
        "ISO §2023:13.18.35.2 / §2023:13.18.14.2");

    /// <summary>COBOL9794: two screen-names that cannot be told apart.</summary>
    public static readonly DiagnosticDescriptor ScreenNameNotUnique = ScreenRule("COBOL9794", "screen-name-not-unique",
        "Two entries of the screen section have the same screen-name and the same qualifiers, so no reference can name either. ISO "
        + "§2023:8.4.2.2.3 SR1 requires that a name which is not unique can be made unique by qualification.",
        "ISO §2023:8.4.2.2.3 SR1");

    /// <summary>COBOL9795 (warning): two items of a screen record overlap at every execution.</summary>
    public static readonly DiagnosticDescriptor ScreenItemsOverlap = ScreenRule("COBOL9795", "screen-items-overlap",
        "Two items of a screen record whose LINE and COLUMN operands are all integers occupy the same character position, so every "
        + "DISPLAY or ACCEPT of both sets the EC-SCREEN-FIELD-OVERLAP exception condition to exist (ISO §2023:14.9.11.4 GR13, "
        + "§2023:14.9.1.4 GR22). The program is legal: the later item is shown over the earlier.",
        "ISO §2023:14.9.11.4 GR13 / §2023:14.9.1.4 GR22", DiagnosticSeverity.Warning);

    /// <summary>COBOL9796 (warning): a numeric screen item whose field cannot show all its values.</summary>
    public static readonly DiagnosticDescriptor ScreenNumericFieldNarrow = ScreenRule("COBOL9796", "screen-numeric-field-narrow",
        "A numeric screen item has values its field cannot show. The field has the character positions of the PICTURE, and the item "
        + "appears as an argument of NUMVAL (ISO §2023:14.9.1.4 GR22): with the decimal separator when it has decimal places, and "
        + "with a minus sign when it is negative. An assumed decimal point, a P, or a sign that is not SIGN SEPARATE has no character "
        + "position, so such a value appears as asterisks. No value is lost. A numeric-edited PICTURE, the SIGN SEPARATE clause or "
        + "more integer positions give every value a place.",
        "ISO §2023:14.9.1.4 GR14 / §2023:14.9.1.4 GR22", DiagnosticSeverity.Warning);
}
