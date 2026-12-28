// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// An entry of the data division without its level-number is one fault. ISO §2023:13.18.33.3 SR1: "A level-number is required as the first element in each data description or screen description entry."
/// The entries and the statements after it are judged as they are written.
/// </summary>
public sealed class MissingLevelNumberReadingTests
{
    private static string Places(string source, int edition) =>
        string.Join(" ", RecoverySources.Errors(source, edition).Select(d => $"{d.Code}@{d.Location?.Line + 1}"));

    /// <summary>A program of 45 lines: a clean one but for the line that <paramref name="line"/> names, which is <paramref name="text"/>, and for a fault of its own in line 41 where
    /// <paramref name="late"/> is true.</summary>
    private static string Program(int line, string text, bool late = false)
    {
        string[] lines =
        [
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. MLN.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.", "FILE-CONTROL.",
            "SELECT F ASSIGN TO \"mln.dat\".", "SELECT PRT ASSIGN TO \"mln.rpt\".", "DATA DIVISION.", "FILE SECTION.", "FD F.",
            "01 F-R.", "05 F-A PIC X(3).", "05 F-B PIC 9.", "FD PRT REPORT IS RPT.", "WORKING-STORAGE SECTION.",
            "77 N7 PIC 9(4) VALUE 7.", "01 A PIC 9 VALUE 1.", "88 A1 VALUE 1.", "01 G.", "05 G1 PIC X.",
            "05 G2.", "10 G3 PIC X.", "10 G4 USAGE IS DISPLAY PIC 9(2).", "05 T PIC 9 OCCURS 3 TIMES INDEXED BY IX.", "66 RN RENAMES G1 THRU G2.",
            "01 G9 REDEFINES G.", "05 GA PIC X.", "LINKAGE SECTION.", "01 LK PIC X.", "REPORT SECTION.",
            "RD RPT PAGE LIMIT 60 LINES HEADING 1 FIRST DETAIL 5.", "01 TYPE PAGE HEADING.", "05 LINE 1 COLUMN 1 PIC X(3) VALUE \"ABC\".", "01 DET TYPE DETAIL.", "05 LINE PLUS 1.",
            "10 COLUMN 1 PIC 9 SOURCE A.", "10 C2 COLUMN 5 PIC 9 SOURCE N7.", "PROCEDURE DIVISION.", "P1.", "DISPLAY G1 N7.",
            late ? "MOVE A TO." : "MOVE A TO N7.", "OPEN OUTPUT PRT.", "CLOSE PRT.", "STOP RUN.", "END PROGRAM MLN."
        ];
        lines[line - 1] = text;
        return string.Join('\n', lines) + "\n";
    }

    private static readonly int[] s_editions = [85, 2002, 2014, 2023];

    [Theory]
    [InlineData(12, "F-A PIC X(3).")]                            // the record of a file
    [InlineData(13, "F-B PIC 9.")]
    [InlineData(16, "N7 PIC 9(4) VALUE 7.")]                     // the first entry of a section
    [InlineData(17, "A PIC 9 VALUE 1.")]
    [InlineData(18, "A1 VALUE 1.")]                              // a condition-name
    [InlineData(19, "G.")]                                       // a group
    [InlineData(20, "G1 PIC X.")]
    [InlineData(21, "G2.")]
    [InlineData(23, "G4 USAGE IS DISPLAY PIC 9(2).")]
    [InlineData(24, "T PIC 9 OCCURS 3 TIMES INDEXED BY IX.")]
    [InlineData(25, "RN RENAMES G1 THRU G2.")]
    [InlineData(26, "G9 REDEFINES G.")]
    [InlineData(29, "LK PIC X.")]
    [InlineData(32, "TYPE PAGE HEADING.")]                       // a report group without a name
    [InlineData(34, "DET TYPE DETAIL.")]
    [InlineData(37, "C2 COLUMN 5 PIC 9 SOURCE N7.")]
    [InlineData(37, "COLUMN 5 PIC 9 SOURCE N7.")]                // a clause that the entry before has already
    [InlineData(20, "05G1 PIC X.")]                              // no space after it, so it is part of the name
    public void AnEntryWithoutItsLevelNumber_IsTheOneReport_AndALaterFaultHasItsOwn(int line, string text)
        => Assert.All(s_editions, edition =>
        {
            Assert.Equal($"{edition} COBOL2998@{line}", $"{edition} {Places(Program(line, text), edition)}");
            Assert.Equal($"{edition} COBOL2998@{line} COBOL5506@41", $"{edition} {Places(Program(line, text, late: true), edition)}");
        });

    [Theory]
    [InlineData("SC.", 3)]
    [InlineData("S1 LINE 1 COLUMN 1 VALUE \"A\".", 4)]
    [InlineData("S2 LINE 2 COLUMN 1 PIC 9 FROM A.", 5)]
    [InlineData("LINE 2 COLUMN 1 PIC 9 FROM A.", 5)]
    public void AScreenEntryWithoutItsLevelNumber_IsTheOneReport(string text, int line)
    {
        string[] entries = ["01 A PIC 9.", "SCREEN SECTION.", "01 SC.", "05 S1 LINE 1 COLUMN 1 VALUE \"A\".", "05 S2 LINE 2 COLUMN 1 PIC 9 FROM A."];
        entries[line - 1] = text;
        string source = "IDENTIFICATION DIVISION. PROGRAM-ID. MLS. DATA DIVISION. WORKING-STORAGE SECTION. " + string.Join('\n', entries) + "\nPROCEDURE DIVISION. P1. MOVE A TO.\nSTOP RUN.\n";
        Assert.All((int[])[2002, 2014, 2023], edition => Assert.Equal($"COBOL2998@{line} COBOL5506@6", Places(source, edition)));
    }

    /// <summary>Each of many such entries has its report.</summary>
    [Fact]
    public void EachEntryWithoutItsLevelNumber_HasItsReport()
    {
        var entries = Enumerable.Range(1, 40).Select(i => i % 2 == 0 ? $"D{i} PIC 9(3)." : $"01 D{i} PIC 9(3).");
        string source = "IDENTIFICATION DIVISION. PROGRAM-ID. MLM. DATA DIVISION. WORKING-STORAGE SECTION.\n" + string.Join('\n', entries) + "\nPROCEDURE DIVISION. P1. STOP RUN.\n";
        Assert.Equal(string.Join(" ", Enumerable.Range(1, 20).Select(i => $"COBOL2998@{2 * i + 1}")), Places(source, 2023));
    }

    /// <summary>Where the PROCEDURE DIVISION header or the level indicator of a file or report is what is missing, no level-number is.</summary>
    [Theory]
    [InlineData(38, "P0.")]
    [InlineData(10, "F.")]
    [InlineData(31, "RPT.")]
    public void AnotherHeadThatIsMissing_IsNoLevelNumber(int line, string text)
        => Assert.DoesNotContain("COBOL2998", Places(Program(line, text), 2023), StringComparison.Ordinal);
}
