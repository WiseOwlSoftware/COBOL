// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>The rules of the source text, the shape of a source unit and the environment division that differ by edition.</summary>
public readonly partial record struct EditionInfo
{
    /// <summary>The most characters a COBOL word holds: "a character-string of not more than 30 characters" at COBOL-85
    /// (§1985:IV.4.2.2.1), 31 at COBOL-2002 and COBOL-2014 (§2002:8.3.1.1; §2014:8.3.1.1), 63 at COBOL-2023 (§2023:8.3.2.1).</summary>
    public int MaxWordLength => Year switch { < 2002 => 30, < 2023 => 31, _ => 63 };

    /// <summary>Whether the edition converts reference format to logical lines before the text is read (§2002:6.4 p1; §2014:6.5; §2023:6.5):
    /// the parts of a continued literal are joined before a debugging line between them can be a comment line (§2002:6.2.7 p3), and an
    /// opening delimiter of more than one character is a separator no line boundary divides (§2002:6.2.4 p7; §2014:6.3.4 p7; §2023:6.3.5 p6).
    /// COBOL-85 has no such conversion, and its one separator of several characters is <c>==</c> (§1985:IV.7.2.2).</summary>
    public bool HasLogicalConversion => Year >= 2002;

    /// <summary>Whether the debugging lines of a source unit begin after its OBJECT-COMPUTER paragraph (§1985:VI.7.3) and not after its
    /// SOURCE-COMPUTER paragraph (§2002:6.2.7). COBOL-2014 removed the facility.</summary>
    public bool DebuggingLinesFollowObjectComputer => Year < 2002;

    /// <summary>Whether a program shall be syntactically correct with its debugging lines read as source lines and as comment lines: a rule of
    /// COBOL-85 (§1985:VI.7.3). COBOL-2002, which keeps the facility as obsolete (§2002:6.2.7), does not state it.</summary>
    public bool ProgramIsCorrectWithoutDebuggingLines => Year < 2002;

    /// <summary>Whether spaces may stand between a PICTURE character-string that ends with a period and the separator period of its entry:
    /// COBOL-2002 alone (§2002:F.2 item 101). COBOL-85, COBOL-2014 and COBOL-2023 require the period to follow at once.</summary>
    public bool SpacesMayPrecedePicturePeriod => Year == 2002;

    /// <summary>Whether the I-O-CONTROL paragraph prints two sentences, each closed by a period of its own: from COBOL-2023
    /// (§2023:12.4.6.2). The earlier editions print one (§2002:12.3.6.1; §2014:12.4.6.1).</summary>
    public bool IoControlPrintsTwoSentences => Year >= 2023;

    /// <summary>Whether a computer-name shall differ from every implementor-name: at COBOL-85 the types of system-name "form disjoint sets",
    /// computer-name and implementor-name among them (§1985:IV.4.2.2.1.2). From COBOL-2002 only device-name, feature-name and switch-name
    /// are disjoint (§2002:8.3.1.1.2; §2023:8.3.2.3.1).</summary>
    public bool ComputerNameIsInADisjointSet => Year < 2002;

    /// <summary>Whether a currency symbol outside the edition's COBOL character repertoire has equivalents, which the implementor defines: from
    /// COBOL-2014 (§2014:12.3.6.2 SR20; §2023:12.3.7.3 SR20). COBOL-2002 gives a lowercase letter its uppercase one (§2002:12.2.6.3 GR13), and a
    /// character outside the repertoire is no letter there, so it is only itself.</summary>
    public bool CurrencySymbolOutsideRepertoireHasEquivalents => Year >= 2014;

    /// <summary>Whether a program that contains another has a procedure division, which the contained program follows: from COBOL-2002 the
    /// contained slot stands inside the procedure division's bracket (§2023:10.6.1). COBOL-85 prints the two as separate brackets
    /// (§1985:X.2.3.1), so there a program with no procedure division may contain programs.</summary>
    public bool ContainedProgramFollowsProcedureDivision => Year >= 2002;

    /// <summary>Whether a report file may be named in a SAME SORT AREA or SAME SORT-MERGE AREA clause: COBOL-85 bars it from the RECORD form
    /// alone (§1985:XIII.2.4.3 SR2). From COBOL-2002 a report file is specified in one file-area format SAME clause and in no other
    /// (§2002:12.3.6.2 SR5; §2023:12.4.6.4.3 SR5).</summary>
    public bool SameSortAreaAdmitsReportFile => Year < 2002;
}
