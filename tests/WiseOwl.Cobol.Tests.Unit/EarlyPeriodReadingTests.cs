// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary><see cref="EarlyPeriodReading"/>. "The separator period shall be used only to indicate the end of a sentence, or as shown in formats"
/// (ISO §2023:8.3.5 SR3), so one inside an entry, a header or a sentence is the one fault there: it is reported where it stands, and the source around it is
/// read as if it were not written.</summary>
public sealed class EarlyPeriodReadingTests
{
    /// <summary>Each report as its code and the line it stands at, counted from 1.</summary>
    private static string Places(string source, int edition = RecoverySources.DefaultEdition) =>
        string.Join(" ", RecoverySources.Errors(source, edition).Select(d => $"{d.Code}@{d.Location?.Line + 1}"));

    /// <summary>A program of 17 lines: a clean one but for what replaces a line of it.</summary>
    private static string Program(params (int Line, string Text)[] changes)
    {
        string[] lines =
        [
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. EPR.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.", "FILE-CONTROL.",
            "SELECT F ASSIGN TO \"epr.dat\" ORGANIZATION IS SEQUENTIAL.", "DATA DIVISION.", "FILE SECTION.", "FD F RECORD CONTAINS 4 CHARACTERS.", "01 R PIC X(4).",
            "WORKING-STORAGE SECTION.", "01 A PIC 99 VALUE 7.", "01 B PIC X(3) VALUE \"abc\".", "PROCEDURE DIVISION.", "MAIN-P.", "MOVE A TO B STOP RUN.", "END PROGRAM EPR."
        ];
        foreach (var (line, text) in changes) lines[line - 1] = text;
        return string.Join('\n', lines) + "\n";
    }

    [Theory]
    [InlineData(12, "01 A PIC 99. VALUE 7.")]
    [InlineData(12, "01 A. PIC 99 VALUE 7.")]
    [InlineData(12, "01 A PIC. 99 VALUE 7.")]
    [InlineData(13, "01 B PICTURE IS. X(3) VALUE \"abc\".")]
    [InlineData(16, "PERFORM 2 TIMES ADD 1. TO A END-PERFORM STOP RUN.")]
    [InlineData(16, "MOVE A. TO B STOP RUN.")]
    [InlineData(13, "01 B PIC X(3). VALUE \"abc\".")]
    [InlineData(9, "FD F. RECORD CONTAINS 4 CHARACTERS.")]
    [InlineData(6, "SELECT F ASSIGN TO \"epr.dat\". ORGANIZATION IS SEQUENTIAL.")]
    [InlineData(11, "WORKING-STORAGE. SECTION.")]
    [InlineData(8, "FILE. SECTION.")]
    [InlineData(14, "PROCEDURE. DIVISION.")]
    public void APeriodInsideAnEntryOrAHeader_IsTheOneReport(int line, string text)
    {
        foreach (int edition in (int[])[85, 2002, 2014, 2023])
            Assert.Equal($"{edition} COBOL2997@{line}", $"{edition} {Places(Program((line, text)), edition)}");
    }

    [Fact]
    public void EachEarlyPeriod_AndEachLaterFault_IsReported()
        => Assert.Equal("COBOL2997@6 COBOL2997@12 COBOL2997@13 COBOL5506@16", Places(Program(
            (6, "SELECT F ASSIGN TO \"epr.dat\". ORGANIZATION IS SEQUENTIAL."), (12, "01 A PIC 99. VALUE 7."), (13, "01 B PIC X(3). VALUE \"abc\"."),
            (16, "MOVE A B STOP RUN."))));

    [Fact]
    public void APictureClauseWithoutItsCharacterString_IsNoEarlyPeriod()
        => Assert.DoesNotContain("COBOL2997", Places(Program((12, "01 A PIC."))), StringComparison.Ordinal);

    /// <summary>The second entry lacks its level-number (§2023:13.18.33.3 SR1), and the program its PROCEDURE DIVISION header: the period before each ends a whole entry.</summary>
    [Theory]
    [InlineData(13, "B PIC X(3) VALUE \"abc\".")]
    [InlineData(14, "P-0. DISPLAY \"X\".")]
    public void APeriodBeforeATextThatLacksItsFirstWords_IsNotNamed(int line, string text)
        => Assert.DoesNotContain("COBOL2997", Places(Program((line, text))), StringComparison.Ordinal);

    /// <summary>The clause before the period takes the words after it, which are no clause of their own: the period is the one fault (§2023:12.4.6.2 prints one after the clauses).</summary>
    [Fact]
    public void APeriodInsideAClauseOfAParagraph_IsReportedAtThePeriod()
        => Assert.Equal("COBOL2997@7", Places(WithIoControl("SAME RECORD AREA FOR F. G.")));

    /// <summary>A name written for the first time is no operand of the clause before it: the clause it begins is one no format prints.</summary>
    [Fact]
    public void AnUnknownClauseAfterAPeriod_KeepsItsOwnReport()
        => Assert.Contains("COBOL1970@7", Places(WithIoControl("SAME AREA F G. WIBBLE X.")), StringComparison.Ordinal);

    private static string WithIoControl(string clauses)
        => Program((7, "SELECT G ASSIGN TO \"epr2.dat\". I-O-CONTROL. " + clauses + " DATA DIVISION."), (10, "01 R PIC X(4). FD G. 01 R2 PIC X."));

    /// <summary>A clause stands once in an entry, so words that write one again are an entry of their own, which lacks its level-number: that is the one fault.</summary>
    [Theory]
    [InlineData("PIC X(3) VALUE \"abc\".")]
    [InlineData("USAGE DISPLAY PIC X(3).")]
    public void WordsThatRepeatAClauseOfTheEntryBefore_AreAnEntryWithoutItsLevelNumber(string entry)
        => Assert.Equal("COBOL2998@13", Places(Program((13, entry))));

    /// <summary>Each of the two sentences is a statement's, so the IF lacks its imperative-statement (COBOL2072).</summary>
    [Fact]
    public void APeriodBetweenTwoStatements_IsNotNamed()
        => Assert.Equal("COBOL2072@16", Places(Program((16, "IF A = 1. DISPLAY A STOP RUN."))));

    /// <summary>A period that a format shows, or that ends an entry before the next, is none of them: the other fault of the text is the one report.</summary>
    [Fact]
    public void APeriodAtTheEndOfAnEntry_IsNotNamed()
        => Assert.Equal("COBOL5506@16", Places(Program((16, "MOVE A B STOP RUN."))));
}
