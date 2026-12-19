// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// Which rule a mistake is reported under, and that it is reported once: the defects the diagnostics-reference writers
/// filed where the compiler named a rule the program did not break, beside or instead of the one it did. Each expectation is
/// the rule's own text, cited in the test.
/// </summary>
public sealed class ReportedRuleTests
{
    private const string ExternalTwiceInOneProgram = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7382A.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  CONTROL-AREA    EXTERNAL.
                   05  RUN-DATE    PIC X(8).
               01  CONTROL-AREA    EXTERNAL.
                   05  RUN-COUNT   PIC 9(4).
               PROCEDURE DIVISION.
               MAIN-PARAGRAPH.
                   MOVE 5 TO RUN-COUNT
                   DISPLAY RUN-COUNT
                   STOP RUN.
        """;

    /// <summary>kb/Work PB7382 — a second EXTERNAL record of one name in ONE program breaks §1985:X.4.5.3 SR2 (§2023:13.18.22.3
    /// SR2), COBOL2159, and that alone: the agreement rule COBOL7735 enforces is written about "two or more programs" of a run
    /// unit (§1985:X.4.5.4 GR2), and there is one program here. (COBOL-2023 leaves the agreement to the run time.)</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TwoExternalRecordsOfOneNameInOneProgram_AreTheSameElementRuleAlone(int edition) =>
        Assert.Contains("COBOL2159", Assert.Single(EditionHarness.GetDiagnostics(ExternalTwiceInOneProgram, edition)));

    /// <summary>…and the agreement rule still compares two PROGRAMS of the compilation group that describe one external
    /// record of different sizes (§1985:X.4.5.4 GR2: "the records must define the same number of standard data format
    /// characters"), the first description of each program being the one compared.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    public void ExternalRecordsOfDifferentSizesInTwoPrograms_DisagreeUnderTheRunUnitRule(int edition)
    {
        const string source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7382B.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  CONTROL-AREA    EXTERNAL.
                   05  RUN-DATE    PIC X(8).
               PROCEDURE DIVISION.
               MAIN-PARAGRAPH.
                   STOP RUN.
               END PROGRAM PB7382B.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7382C.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  CONTROL-AREA    EXTERNAL.
                   05  RUN-COUNT   PIC 9(4).
               PROCEDURE DIVISION.
               MAIN-PARAGRAPH.
                   STOP RUN.
               END PROGRAM PB7382C.
        """;
        Assert.Contains("COBOL7735", Assert.Single(EditionHarness.GetDiagnostics(source, edition)));
    }

    private const string AlphabetNameClassTest = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7384.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   ALPHABET CODE-LETTERS IS "A" THRU "Z".
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  CODE-VALUE      PIC 9(4) USAGE BINARY VALUE 12.
               PROCEDURE DIVISION.
               MAIN-PARAGRAPH.
                   IF CODE-VALUE IS CODE-LETTERS
                       DISPLAY "LETTERS"
                   END-IF
                   STOP RUN.
        """;

    /// <summary>kb/Work PB7384 — the class condition that tests an alphabet-name is COBOL-2002 (ISO/IEC 1989:2002 Annex F.2
    /// item 16; §1985:VI.6.3.1.2 prints NUMERIC, ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER and class-name only), so at
    /// COBOL-85 its edition gate (COBOL0900) is the one report and §2023:8.8.4.4.3 SR3's usage rule is not asked; from 2002 the
    /// binary operand breaks SR3 (COBOL2202), alone.</summary>
    [Theory]
    [InlineData(85, "COBOL0900")]
    [InlineData(2002, "COBOL2202")]
    [InlineData(2023, "COBOL2202")]
    public void AlphabetNameClassTest_IsItsGateAloneBelowItsEdition(int edition, string code) =>
        Assert.Contains(code, Assert.Single(EditionHarness.GetDiagnostics(AlphabetNameClassTest, edition)));

    private static string FileWith(string clause) => $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7375.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT NOTE-FILE ASSIGN TO "PB7375.DAT".
               DATA DIVISION.
               FILE SECTION.
               FD  NOTE-FILE
                   {clause}.
               01  NOTE-RECORD     PIC X(12).
               PROCEDURE DIVISION.
               MAIN-PARAGRAPH.
                   STOP RUN.
        """;

    /// <summary>kb/Work PB7375 — the BLOCK CONTAINS and format 3 RECORD CONTAINS pairs at COBOL-85. The 1985 text orders neither
    /// by a syntax rule, but its general rules name what the integers are: "they refer to the minimum and maximum size of the
    /// physical record, respectively" (§1985:VII.3.3.3 GR4), and "integer-4 and integer-5 refer to the minimum number of
    /// characters in the smallest size data record and the maximum number of characters in the largest size data record"
    /// (§1985:VII.3.8.4 GR14). An equal pair is a physical record (or a file) of one size and is legal; an inverted pair names a
    /// minimum above its maximum and is refused (COBOL2009, citing the 1985 rule). From COBOL-2002 both pairs are ordered by a
    /// syntax rule, "integer-2 shall be greater than integer-1" (§2002:13.16.10.2 SR1), which refuses equal bounds too.</summary>
    [Theory]
    [InlineData(85, "BLOCK CONTAINS 10 TO 5 RECORDS", "§1985:VII.3.3.3 GR4")]
    [InlineData(85, "BLOCK CONTAINS 10 TO 5 CHARACTERS", "§1985:VII.3.3.3 GR4")]
    [InlineData(85, "RECORD CONTAINS 12 TO 5 CHARACTERS", "§1985:VII.3.8.4 GR14")]
    [InlineData(2002, "BLOCK CONTAINS 10 TO 10 RECORDS", "§2002:13.16.10.2 SR1")]
    [InlineData(2023, "BLOCK CONTAINS 10 TO 5 RECORDS", "§2023:13.18.10.3 SR1")]
    public void AnInvertedSizePair_IsRefusedUnderTheEditionsRule(int edition, string clause, string rule)
    {
        string diagnostic = Assert.Single(EditionHarness.GetDiagnostics(FileWith(clause), edition));
        Assert.Contains("COBOL2009", diagnostic);
        Assert.Contains(rule, diagnostic);
    }

    /// <summary>…and the equal pairs COBOL-85 admits stay legal there.</summary>
    [Theory]
    [InlineData("BLOCK CONTAINS 10 TO 10 RECORDS")]
    [InlineData("RECORD CONTAINS 12 TO 12 CHARACTERS")]
    public void AnEqualSizePair_IsLegalAtCobol85(string clause) =>
        Assert.Empty(EditionHarness.GetDiagnostics(FileWith(clause), 85));
}
