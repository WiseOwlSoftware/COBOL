// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// An operand refused by the rule it breaks draws that rule's message alone: the statement or entry that holds it adds no
/// message about an operand it never had (kb/Work PB7831). Each program breaks one rule once, and the test asserts the exact
/// error codes in report order, so a second check of the same operand fails it.
/// </summary>
public sealed partial class RefusedOperandSecondMessageTests
{
    [GeneratedRegex(@"\berror (COBOL\d{4})\b")]
    private static partial Regex ErrorCode();

    private static void AssertOnly(string source, int edition, string code)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(source, edition);
        Assert.False(ok, $"the program breaks a rule at --std {edition} and must be refused");
        Assert.Equal([code], errors.Select(e => ErrorCode().Match(e.ToString())).Where(m => m.Success).Select(m => m.Groups[1].Value));
    }

    /// <summary>A function whose formals are of the categories the statements need (a function-pointer is COBOL-2014's).</summary>
    private static string FunctionThat(int edition, string statement) => $"""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. KEEPS.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION KEEPS.
        DATA DIVISION.
        LINKAGE SECTION.
        01  DATA-P          USAGE POINTER.
        01  PROGRAM-P       USAGE PROGRAM-POINTER.
        01  THIRD-P         USAGE {(edition >= 2014 ? "FUNCTION-POINTER KEEPS" : "POINTER")}.
        01  QUOTIENT        PIC 9(4).
        01  RESULT          PIC 9(4).
        PROCEDURE DIVISION USING DATA-P PROGRAM-P THIRD-P QUOTIENT RETURNING RESULT.
            {statement}
            GOBACK.
        END FUNCTION KEEPS.
        """;

    /// <summary>§2023:13.7.3 SR5: "A formal parameter of a function shall not be used as a receiving operand." The formal has the
    /// category the statement needs, so its rule about the category (COBOL0869, COBOL1668, COBOL1689) is not broken.</summary>
    [Theory]
    [InlineData(2002, "SET DATA-P TO NULL")]
    [InlineData(2014, "SET DATA-P TO NULL")]
    [InlineData(2023, "SET DATA-P TO NULL")]
    [InlineData(2002, "SET PROGRAM-P TO NULL")]
    [InlineData(2023, "SET PROGRAM-P TO NULL")]
    [InlineData(2014, "SET THIRD-P TO NULL")]
    [InlineData(2023, "SET THIRD-P TO NULL")]
    [InlineData(2002, "SET DATA-P TO LOCALE LC_ALL")]
    [InlineData(2023, "SET DATA-P TO LOCALE LC_ALL")]
    [InlineData(2002, "DIVIDE 7 BY 2 GIVING QUOTIENT REMAINDER RESULT")]
    [InlineData(2023, "DIVIDE 7 BY 2 GIVING QUOTIENT REMAINDER RESULT")]
    public void AFormalParameterReceiver_IsSr5Only(int edition, string statement) => AssertOnly(FunctionThat(edition, statement), edition, "COBOL2747");

    /// <summary>§2023:13.10.3 SR5: the value of literal-1 shall not "be dependent, directly or indirectly, upon the value of
    /// constant-name-1". The class of a constant whose value is refused is not known, so no rule about the class of an operand
    /// (§2023:8.8.3.2 SR1) is asked of a reference to it, and neither is one that needs its value.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ACircularConstantInAConcatenation_IsSr5Only(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ROUNDC.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  K               CONSTANT AS "A" & J.
        01  J               CONSTANT AS K.
        01  L               CONSTANT AS J.
        01  M               CONSTANT AS K & "B".
        01  T-ITEM          PIC X(4) VALUE "A" & L.
        PROCEDURE DIVISION.
            DISPLAY K J L M T-ITEM
            STOP RUN.
        """, edition, "COBOL1547");

    /// <summary>The same for a numeric circle: an arithmetic constant over a refused constant has no value either.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ACircularNumericConstant_IsSr5Only(int edition) => AssertOnly("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ROUNDN.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  K               CONSTANT AS J + 1.
        01  J               CONSTANT AS K.
        01  L               CONSTANT AS K + 1.
        01  M               CONSTANT AS L.
        01  T.
            05  E           PIC X(L) OCCURS M TIMES.
        01  V               PIC 9(4) VALUE L.
        PROCEDURE DIVISION.
            COMPUTE V = M + 1
            DISPLAY E (M) V (L:1)
            STOP RUN.
        """, edition, "COBOL1547");

    /// <summary>§2023:13.15.3 SR16: a PRESENT WHEN condition shall not reference another report section data item. ITEM-A is also a
    /// WORKING-STORAGE item, and its qualifier makes the reference one to the report's: the message names the reference, not the
    /// qualifier (kb/Work PB7832).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void APresentWhenOfAQualifiedReportItem_NamesTheItem(int edition)
    {
        var (ok, errors, _) = EditionHarness.CompileFull("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. WHENQ.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT RPT ASSIGN TO "whenq.rpt".
            DATA DIVISION.
            FILE SECTION.
            FD  RPT REPORT IS R1.
            WORKING-STORAGE SECTION.
            01  WS-A            PIC 9 VALUE 1.
            01  ITEM-A          PIC 9 VALUE 0.
            REPORT SECTION.
            RD  R1.
            01  DL TYPE DE.
                05  LINE PLUS 1.
                    10  ITEM-A COLUMN 1 PIC 9 SOURCE WS-A.
                05  LINE PLUS 1 PRESENT WHEN ITEM-A OF DL > 0.
                    10  COLUMN 1 PIC X VALUE "Z".
            PROCEDURE DIVISION.
                STOP RUN.
            """, edition);
        Assert.False(ok);
        Assert.Equal("COBOL1559", Assert.Single(errors).Code);
        Assert.Contains("the report section data item 'ITEM-A OF DL'", errors[0].Message);
    }

    /// <summary>A numeric literal past the digit capacity (31 digits, §2023:8.3.3.3.2; 18 at COBOL-85, §1985:IV.4.2.2.2.2) is
    /// reported once, by the capacity's own code, wherever it is written: in a constant entry, as an operand of its arithmetic
    /// expression, and in a DEFINE directive. A literal within the capacity draws nothing.</summary>
    [Theory]
    [InlineData(2002, "1234567890123456789")]
    [InlineData(2023, "1234567890123456789")]
    [InlineData(2002, "12345678901234567890123456789012", "COBOL0801")]
    [InlineData(2023, "12345678901234567890123456789012", "COBOL0801")]
    public void ALiteralPastTheDigitCapacity_IsReportedOnce(int edition, string literal, params string[] codes)
    {
        AssertCodes($"01  C CONSTANT AS {literal}.", "");
        AssertCodes($"01  C CONSTANT AS {literal} - 1.", "");
        AssertCodes("", $">>DEFINE D AS {literal}");

        void AssertCodes(string entry, string directive) => Assert.Equal(codes, EditionHarness.GetDiagnostics($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. DIGITS.
            {directive}
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            {entry}
            01  X PIC 9.
            PROCEDURE DIVISION.
                GOBACK.
            """, edition).Select(d => d.Code));
    }

    /// <summary>The diagnostics of a source that does not parse stand in source order, whichever stage found each: the category
    /// rule of a COBOL-WORDS directive (§2023:7.3.10.3 SR3) before the syntax error of the line after it.</summary>
    [Fact]
    public void AFaultOfADirective_StandsBeforeTheSyntaxErrorAfterIt() => Assert.Equal(["COBOL1623", "COBOL5506"],
        EditionHarness.GetDiagnostics("""
            >>COBOL-WORDS EQUATE "FOOBAR" WITH "ZORG"
            IDENTIFICATION DIVISION.
            PROGRAM-ID. ORDERED.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01  X PIC 9.
            PROCEDURE DIVISION.
                MOVE TO X.
                GOBACK.
            """, 2023).Select(d => d.Code));
}
