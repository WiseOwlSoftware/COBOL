// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>A refusal stands at the entry, line or operand that breaks the rule, and says of it what is so. Each program breaks one
/// rule; the whole list of its diagnostics is pinned (code and line, <c>&lt;&lt;</c> marks the line in the program), with the words the
/// message owes. A mark is taken off before the program is compiled.</summary>
public sealed class DiagnosticNamesTheFaultTests
{
    private static readonly int[] Since2002 = [2002, 2014, 2023];
    private static readonly int[] Since2014 = [2014, 2023];

    private const string TwoFiles = """
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "a.dat".
            SELECT H ASSIGN TO "a.dat".
        DATA DIVISION.
        FILE SECTION.
        """;

    /// <summary>§2023:13.18.22.3 SR2: the externalized name of "the entry that includes the EXTERNAL clause", which is the file
    /// description entry and not the file control entry.</summary>
    [Fact]
    public void TwoExternalFilesOfOneName_AreReportedAtTheFileDescriptionEntry()
    {
        foreach (int year in Since2002)
            Check(year, "COBOL2159", ["file 'H'", "file 'F'"], $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PRB.
                {TwoFiles}
                FD F IS EXTERNAL AS "ONE".
                01 FR PIC X.
                FD H IS EXTERNAL AS "ONE". <<
                01 HR PIC X.
                PROCEDURE DIVISION.
                P-1.
                    STOP RUN.
                """);
    }

    /// <summary>§1985:VII.3.7.4 GR11, §2023:13.4.5.4 GR2c: the LINAGE clause that a file description entry of the external file lacks is
    /// lacking there, not in the file control entry. The rules of the records' sizes and formats stand at the same place.</summary>
    [Theory]
    [InlineData(85, "LINAGE IS 20 LINES", "")]
    [InlineData(2002, "LINAGE IS 20 LINES", "")]
    [InlineData(2023, "LINAGE IS 20 LINES", "")]
    [InlineData(2002, "", "0")]
    [InlineData(2023, "", "0")]
    public void AnExternalFileDescriptionThatDiffersInWhatItLacks_IsReportedAtThatEntry(int year, string clause, string longer) =>
        Check(year, "COBOL6847", ["this file description entry"], $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PRB.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "a.dat".
            DATA DIVISION.
            FILE SECTION.
            FD F IS EXTERNAL {clause}.
            01 FR PIC X(1{longer}).
            PROCEDURE DIVISION.
            P-1.
                STOP RUN.
            END PROGRAM PRB.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PRB2.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "a.dat".
            DATA DIVISION.
            FILE SECTION.
            FD F IS EXTERNAL. <<
            01 GR PIC X(1).
            PROCEDURE DIVISION.
            P-1.
                CONTINUE.
            END PROGRAM PRB2.
            """);

    /// <summary>§2023:13.18.35.3 SR6 d): of two alternatives "this rule applies only to the vertically largest of them", wherever it
    /// stands among them; lines that are not each subject to a different clause count together, and the last of them is reported.</summary>
    [Theory]
    [InlineData("LINE PLUS 2 PRESENT WHEN K = 2. <<", "LINE PLUS 1 PRESENT WHEN K = 1.", "to line 16, past the group's lower limit 15, when LINE PLUS 2 is present")]
    [InlineData("LINE PLUS 1 PRESENT WHEN K = 2.", "LINE PLUS 2 PRESENT WHEN K = 1. <<", "to line 16, past the group's lower limit 15, when LINE PLUS 2 is present")]
    [InlineData("LINE PLUS 2 PRESENT WHEN K = 2.", "LINE PLUS 1. <<", "to line 17, past the group's lower limit 15, when LINE PLUS 2 is present")]
    [InlineData("LINE PLUS 1 PRESENT WHEN K = 2.", "LINE PLUS 2. <<", "to line 17, past the group's lower limit 15, when LINE PLUS 1 is present")]
    [InlineData("LINE PLUS 1.", "LINE PLUS 1. <<", "to line 16, past the group's lower limit 15, in every presentation of the group")]
    public void RelativeLinesPastTheLowerLimit_AreReportedAtTheLineTheRuleAppliesTo(string first, string second, string words)
    {
        foreach (int year in Since2002)
            Check(year, "COBOL2199", [words], $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PRB.
                ENVIRONMENT DIVISION.
                INPUT-OUTPUT SECTION.
                FILE-CONTROL.
                    SELECT PRT ASSIGN TO "p.txt".
                DATA DIVISION.
                FILE SECTION.
                FD PRT REPORT IS R1.
                WORKING-STORAGE SECTION.
                01 K PIC 9 VALUE 0.
                REPORT SECTION.
                RD R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2 LAST DETAIL 15 FOOTING 17.
                01 D1 TYPE DETAIL.
                   03 LINE 14.
                      05 COLUMN 1 PIC X VALUE "A".
                   03 {first}
                      05 COLUMN 1 PIC X VALUE "B".
                   03 {second}
                      05 COLUMN 1 PIC X VALUE "C".
                PROCEDURE DIVISION.
                P-1.
                    STOP RUN.
                """);
    }

    /// <summary>The same place for a heading of relative lines (§2023:13.18.39.4 GR2 d)): the lines that are always present reach past
    /// the region, and the conditional line after them is not the one that does. A clause of the level 01 entry takes the whole group
    /// away or leaves it (§2023:13.18.41.4 GR2 b)), so it changes nothing.</summary>
    [Theory]
    [InlineData("")]
    [InlineData(" PRESENT WHEN K = 2")]
    public void RelativeLinesOfAHeadingPastItsRegion_AreReportedAtTheLastLineThatIsAlwaysPresent(string whole)
    {
        foreach (int year in Since2002)
            Check(year, "COBOL2199", ["reach line 4"], $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PRB.
                ENVIRONMENT DIVISION.
                INPUT-OUTPUT SECTION.
                FILE-CONTROL.
                    SELECT PRT ASSIGN TO "p.txt".
                DATA DIVISION.
                FILE SECTION.
                FD PRT REPORT IS R1.
                WORKING-STORAGE SECTION.
                01 K PIC 9 VALUE 0.
                REPORT SECTION.
                RD R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3 LAST DETAIL 15 FOOTING 17.
                01 TYPE PAGE HEADING{whole}.
                   03 LINE PLUS 1.
                      05 COLUMN 1 PIC X VALUE "A".
                   03 LINE PLUS 3. <<
                      05 COLUMN 1 PIC X VALUE "B".
                   03 LINE PLUS 1 PRESENT WHEN K = 1.
                      05 COLUMN 1 PIC X VALUE "C".
                01 D1 TYPE DETAIL LINE PLUS 1.
                   03 COLUMN 1 PIC X VALUE "D".
                PROCEDURE DIVISION.
                P-1.
                    STOP RUN.
                """);
    }

    /// <summary>§2023:13.18.39.4 GR2 g): a report footing not on a page by itself "shall be defined so that it begins after" the FOOTING
    /// integer. LINE PLUS 0 as its first line is that line (§2023:13.18.35.4 GR5 b)), whether a clause makes the group conditional or not.</summary>
    [Theory]
    [InlineData("")]
    [InlineData(" PRESENT WHEN K = 2")]
    public void AFootingWhoseFirstLineIsTheFootingLine_IsReported(string whole)
    {
        foreach (int year in Since2002)
            Check(year, "COBOL2199", ["LINE PLUS 0 is the first line of report footing"], $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PRB.
                ENVIRONMENT DIVISION.
                INPUT-OUTPUT SECTION.
                FILE-CONTROL.
                    SELECT PRT ASSIGN TO "p.txt".
                DATA DIVISION.
                FILE SECTION.
                FD PRT REPORT IS R1.
                WORKING-STORAGE SECTION.
                01 K PIC 9 VALUE 0.
                REPORT SECTION.
                RD R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5 LAST DETAIL 15 FOOTING 17.
                01 D1 TYPE DETAIL LINE PLUS 1.
                   03 COLUMN 1 PIC X VALUE "D".
                01 TYPE REPORT FOOTING{whole}.
                   03 LINE PLUS 0. <<
                      05 COLUMN 1 PIC X VALUE "A".
                PROCEDURE DIVISION.
                P-1.
                    STOP RUN.
                """);
    }

    /// <summary>§2023:13.18.37.3 SR6 a): the line number of the NEXT GROUP clause of a report heading is greater than the least the group's last
    /// line can have, which a clause of the level 01 entry does not lower.</summary>
    [Theory]
    [InlineData("")]
    [InlineData(" PRESENT WHEN K = 2")]
    public void ANextGroupLineAboveTheLastLineOfAReportHeading_IsReported(string whole)
    {
        foreach (int year in Since2002)
            Check(year, "COBOL2284", [], $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PRB.
                ENVIRONMENT DIVISION.
                INPUT-OUTPUT SECTION.
                FILE-CONTROL.
                    SELECT PRT ASSIGN TO "p.txt".
                DATA DIVISION.
                FILE SECTION.
                FD PRT REPORT IS R1.
                WORKING-STORAGE SECTION.
                01 K PIC 9 VALUE 0.
                REPORT SECTION.
                RD R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 5 LAST DETAIL 15 FOOTING 17.
                01 TYPE REPORT HEADING NEXT GROUP 2{whole}. <<
                   03 LINE PLUS 1.
                      05 COLUMN 1 PIC X VALUE "A".
                   03 LINE PLUS 1.
                      05 COLUMN 1 PIC X VALUE "B".
                01 D1 TYPE DETAIL LINE PLUS 1.
                   03 COLUMN 1 PIC X VALUE "D".
                PROCEDURE DIVISION.
                P-1.
                    STOP RUN.
                """);
    }

    /// <summary>§2023:11.7.3 SR4: "If the OVERRIDE phrase is not specified". A prototype that specifies it breaks SR2 alone.</summary>
    [Theory]
    [InlineData(2002, "OVERRIDE", "COBOL4212", "§2002:11.6.2 SR2")]
    [InlineData(2014, "OVERRIDE", "COBOL4212", "§2014:11.7.2 SR2")]
    [InlineData(2023, "OVERRIDE", "COBOL4212", "§2023:11.7.3 SR2")]
    [InlineData(2002, "", "COBOL2761", "§2002:11.6.2 SR4b")]
    [InlineData(2023, "", "COBOL2761", "§2023:11.7.3 SR4b")]
    public void AnInheritedPrototypeDeclaredAgain_BreaksTheRuleOfThePhraseItWritesOrLacks(int year, string phrase, string code, string rule) =>
        Check(year, code, [rule], $"""
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFA.
            PROCEDURE DIVISION.
            METHOD-ID. PING.
            PROCEDURE DIVISION.
            END METHOD PING.
            END INTERFACE IFA.
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFB INHERITS FROM IFA.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                INTERFACE IFA.
            PROCEDURE DIVISION.
            METHOD-ID. PING {phrase}. <<
            PROCEDURE DIVISION.
            END METHOD PING.
            END INTERFACE IFB.
            """);

    /// <summary>§2002:8.4.2.11.2 SR4, §2014:8.4.2.11.2 SR5: identifier-1 "shall be defined with a TYPE clause referencing a type
    /// declaration described with the STRONG phrase". The message says which half of it the group lacks.</summary>
    [Theory]
    [InlineData("TYPE T-WK.", "with a TYPE clause referencing 'T-WK', a type declaration without the STRONG phrase")]
    [InlineData(".\n      10 T-Y PIC X.", "without a TYPE clause of its own")]
    public void TheAddressOfAGroupOfAStrongType_SaysWhatTheGroupLacks(string description, string words)
    {
        foreach (int year in new[] { 2002, 2014 })
            Check(year, "COBOL2785", [words], $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PRB.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 T-WK IS TYPEDEF.
                   05 T-W PIC X(4).
                01 T-REC IS TYPEDEF STRONG.
                   05 T-X PIC X(2).
                   05 T-G {description}
                01 S TYPE T-REC.
                PROCEDURE DIVISION.
                P-1.
                    IF ADDRESS OF T-G OF S NOT = NULL <<
                        DISPLAY "A"
                    END-IF
                    STOP RUN.
                """);
    }

    /// <summary>§2023:13.18.38.3 SR32: the capacity item "shall not be referenced as a receiving item, except as the operand of a
    /// variable-table format SET statement", which has one receiving operand (§2023:14.9.39.2 Format 14). The other receivers may stand
    /// in the statement, so the capacity item is the one refused, wherever it is written.</summary>
    [Theory]
    [InlineData("SET N C <<\n        TO IX")]
    [InlineData("SET C N <<\n        TO IX")]
    [InlineData("SET N\n        C <<\n        TO 5")]
    [InlineData("SET IX C UP BY 1 <<")]
    public void ACapacityItemAmongTheReceiversOfASet_IsTheOneRefused(string statement)
    {
        foreach (int year in Since2014)
            Check(year, "COBOL6001", ["SET 'C': the CAPACITY register shall not be a receiving operand", "2 receiving operands"], $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PRB.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 R.
                   05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9 INDEXED BY IX.
                01 N PIC 9.
                PROCEDURE DIVISION.
                P-1.
                    {statement}
                    STOP RUN.
                """);
    }

    /// <summary>§2023:14.9.39.2 Format 16 prints one receiving operand: the list is refused by its count, and the integer item in it is
    /// not told that it should be a dynamic-length item.</summary>
    [Theory]
    [InlineData("SET N D TO 5")]
    [InlineData("SET D N TO 5")]
    public void ADynamicLengthItemAmongTheReceiversOfASet_IsRefusedByTheCount(string statement)
    {
        var message = Check(2023, "COBOL2112", ["ONE operand", "2 receiving operands", "§2023:14.9.39.2"], $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PRB.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 D PIC X DYNAMIC LENGTH LIMIT 9.
            01 N PIC 9.
            PROCEDURE DIVISION.
            P-1.
                {statement} <<
                STOP RUN.
            """);
        Assert.DoesNotContain("'N' is", message, StringComparison.Ordinal);
    }

    /// <summary>Compile <paramref name="marked"/> at <paramref name="year"/> and require one diagnostic: <paramref name="code"/> at the
    /// marked line, holding every one of <paramref name="words"/>. Returns it.</summary>
    private static string Check(int year, string code, string[] words, string marked)
    {
        marked = marked.ReplaceLineEndings("\n") + "\n";
        int mark = marked.IndexOf("<<", StringComparison.Ordinal);
        Assert.True(mark >= 0, "the program marks no line");
        int line = marked[..mark].Count(static c => c == '\n') + 1;
        string path = Path.Combine(Path.GetTempPath(), $"fault_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, marked.Replace("<<", ""));
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(year) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, $"at {year}: {string.Join("\n", diags.Diagnostics)}");
            var edition = new EditionContext(EditionInfo.Of(year));
            new CompilationGroupBinder().Bind(tree!, edition);
            string message = Assert.Single(edition.Diagnostics.Concat(edition.Warnings));
            var at = Regex.Match(message, @"\((\d+),\d+\).*?(COBOL\d{4})", RegexOptions.Singleline);
            Assert.True($"{at.Groups[2].Value}@{at.Groups[1].Value}" == $"{code}@{line}", $"at {year}, expected {code}@{line}: {message}");
            foreach (string w in words) Assert.Contains(w, message, StringComparison.Ordinal);
            return message;
        }
        finally { FileHarness.TryDelete(path); }
    }
}
