// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A division whose header is not written is one fault, reported where its first section, statement, procedure or method begins. ISO §2023:5.2.1: "The words, phrases, clauses, punctuation, and operands
/// in each general format shall be written in the compilation group in the sequence given in the general format", and the format of a division begins with its header (§2023:12.2.1,
/// §2023:13.2.1). Every section, and every entry in it, is read as it would be with the header.
/// </summary>
public sealed class MissingDivisionHeaderTests : WiseOwlCobolTestBase
{
    private static readonly string[] s_program =
    [
        "IDENTIFICATION DIVISION.", "PROGRAM-ID. MDH.", "ENVIRONMENT DIVISION.", "CONFIGURATION SECTION.", "SPECIAL-NAMES. DECIMAL-POINT IS COMMA.",
        "INPUT-OUTPUT SECTION.", "FILE-CONTROL. SELECT F ASSIGN TO \"mdh.dat\".", "DATA DIVISION.", "FILE SECTION.", "FD F.",
        "01 F-R PIC X(3).", "WORKING-STORAGE SECTION.", "01 A PIC 9V9 VALUE 1,5.", "LINKAGE SECTION.", "01 L PIC X.",
        "PROCEDURE DIVISION.", "P1.", "OPEN OUTPUT F. MOVE \"ABC\" TO F-R. WRITE F-R.", "CLOSE F. DISPLAY A.", "STOP RUN."
    ];

    /// <summary>The program without the lines numbered <paramref name="absent"/>, and each error as its code and the text of its line.</summary>
    private static (string[] Errors, string Message) Judge(int edition, params int[] absent)
    {
        string[] lines = [.. s_program.Where((_, i) => !absent.Contains(i + 1))];
        var errors = RecoverySources.Errors(string.Join('\n', lines) + "\n", edition).ToList();
        return ([.. errors.Select(d => $"{d.Code} {lines[d.Location!.Value.Line]}")], errors.Count == 0 ? "" : errors[0].Message);
    }

    [Theory]
    [InlineData("DATA", "FILE SECTION.", new[] { 8 })]
    [InlineData("DATA", "WORKING-STORAGE SECTION.", new[] { 3, 4, 5, 6, 7, 8, 9, 10, 11 })]    // and no division before it but the first
    [InlineData("ENVIRONMENT", "CONFIGURATION SECTION.", new[] { 3 })]
    [InlineData("ENVIRONMENT", "INPUT-OUTPUT SECTION.", new[] { 3, 4, 5 })]
    public void ASectionWithoutTheHeaderOfItsDivision_IsTheOneParseReport(string division, string section, int[] absent)
        => Assert.All(new[] { 85, 2002, 2014, 2023 }, edition =>
        {
            var (errors, message) = Judge(edition, absent);
            Assert.Equal($"COBOL5506 {section}", errors.FirstOrDefault());
            Assert.Contains($"the {division} DIVISION header is missing before {section.TrimEnd('.')}", message, StringComparison.Ordinal);
            Assert.DoesNotContain(errors.Skip(1), e => e.StartsWith("COBOL0001", StringComparison.Ordinal) || e.StartsWith("COBOL5506", StringComparison.Ordinal));
        });

    [Theory]
    [InlineData(new[] { 8 })]
    [InlineData(new[] { 3 })]
    public void NothingElseOfTheProgramIsReported(int[] absent)
        => Assert.All(new[] { 85, 2002, 2014, 2023 }, edition => Assert.Single(Judge(edition, absent).Errors));

    private const string Identification = "IDENTIFICATION DIVISION.|PROGRAM-ID. MDP.|";
    private const string Data = "DATA DIVISION.|WORKING-STORAGE SECTION.|01 A PIC 9 VALUE 1.|";
    private const string Body = "DISPLAY \"A\".|DISPLAY \"B\".|STOP RUN.|";
    private const string Method = "METHOD-ID. N.|PROCEDURE DIVISION.|DISPLAY \"N\".|END METHOD N.|";

    private static string Class(string definition, string text) => $"IDENTIFICATION DIVISION.|CLASS-ID. K.|{definition}.|{text}END {definition}.|END CLASS K.|";

    /// <summary>Statements, methods and sections whose header is absent: the edition, the source, its line the one report stands at, and the division.</summary>
    public static TheoryData<int, string, string, string> OneHeaderAbsent => new()
    {
        { 85, Identification + "MAIN.|" + Body, "MAIN.", "PROCEDURE" },
        { 85, Identification + "MAIN SECTION 50.|P1.|" + Body, "MAIN SECTION 50.", "PROCEDURE" },
        { 85, Identification + Data + "100.|" + Body, "100.", "PROCEDURE" },
        { 85, Identification + "ENVIRONMENT DIVISION.|CONFIGURATION SECTION.|SOURCE-COMPUTER. PC.|OBJECT-COMPUTER. PC.|MAIN.|" + Body, "MAIN.", "PROCEDURE" },
        { 85, Identification + "ENVIRONMENT DIVISION.|CONFIGURATION SECTION.|SPECIAL-NAMES. DECIMAL-POINT IS COMMA.|MAIN.|" + Body, "MAIN.", "PROCEDURE" },
        { 85, Identification + "DATA DIVSION.|WORKING-STORAGE SECTION.|01 A PIC 9.|PROCEDURE DIVISION.|MAIN.|" + Body, "DATA DIVSION.", "" },
        { 2002, Identification + Body, "DISPLAY \"A\".", "PROCEDURE" },
        { 2023, Identification + "OPTIONS. DEFAULT ROUNDED MODE IS TRUNCATION.|" + Body, "DISPLAY \"A\".", "PROCEDURE" },
        { 2023, Identification + Data + Body, "DISPLAY \"A\".", "PROCEDURE" },
        { 2023, Identification + "ENVIRONMENT DIVISION.|INPUT-OUTPUT SECTION.|FILE-CONTROL.|SELECT F ASSIGN TO \"X\".|DATA DIVISION.|FILE SECTION.|FD F.|01 R PIC X.|DECLARATIVES.|D1 SECTION.|"
            + "USE AFTER ERROR PROCEDURE ON F.|D2.|DISPLAY \"E\".|END DECLARATIVES.|S1 SECTION.|P1.|STOP RUN.|", "DECLARATIVES.", "PROCEDURE" },
        { 2002, "IDENTIFICATION DIVISION.|FUNCTION-ID. FF.|DATA DIVISION.|LINKAGE SECTION.|01 R PIC 9.|MOVE 1 TO R.|GOBACK.|END FUNCTION FF.|", "MOVE 1 TO R.", "PROCEDURE" },
        { 2002, Class("OBJECT", "PROCEDURE DIVISION.|METHOD-ID. M.|" + "DISPLAY \"M\".|DISPLAY \"O\".|END METHOD M.|" + Method), "DISPLAY \"M\".", "PROCEDURE" },
        { 2002, Class("OBJECT", Method + Method.Replace(" N.", " O.", StringComparison.Ordinal)), "METHOD-ID. N.", "PROCEDURE" },
        { 2002, Class("FACTORY", "IDENTIFICATION DIVISION.|" + Method), "METHOD-ID. N.", "PROCEDURE" },
        { 2002, "IDENTIFICATION DIVISION.|INTERFACE-ID. IK.|METHOD-ID. N.|PROCEDURE DIVISION.|END METHOD N.|END INTERFACE IK.|", "METHOD-ID. N.", "PROCEDURE" },
        { 2002, Class("OBJECT", "PROCEDURE DIVISION.|METHOD-ID. M.|LOCAL-STORAGE SECTION.|01 L PIC 9.|PROCEDURE DIVISION.|MOVE 1 TO L.|END METHOD M.|" + Method), "LOCAL-STORAGE SECTION.", "DATA" },
        { 2002, Class("OBJECT", "PROCEDURE DIVISION.|METHOD-ID. M.|LINKAGE SECTION.|01 L PIC 9.|PROCEDURE DIVISION USING L.|MOVE 1 TO L.|END METHOD M.|" + Method), "LINKAGE SECTION.", "DATA" },
        { 2002, Class("OBJECT", "WORKING-STORAGE SECTION.|01 W PIC 9.|PROCEDURE DIVISION.|" + Method), "WORKING-STORAGE SECTION.", "DATA" },
        { 2002, Class("FACTORY", "WORKING-STORAGE SECTION.|01 W PIC 9.|PROCEDURE DIVISION.|" + Method), "WORKING-STORAGE SECTION.", "DATA" },
    };

    [Theory]
    [MemberData(nameof(OneHeaderAbsent))]
    public void AnAbsentHeader_IsTheOneReport_InEverySourceElement(int introducedAt, string source, string line, string division)
        => Assert.All(new[] { 85, 2002, 2014, 2023 }.Where(e => e >= introducedAt || introducedAt == 85), edition =>
        {
            string[] lines = source.Split('|');
            var error = Assert.Single(RecoverySources.Errors(string.Join('\n', lines), edition), d => d.Code != "COBOL0902");   // SECTION 50 is of COBOL-85 alone
            Assert.Equal($"COBOL5506 {line}", $"{error.Code} {lines[error.Location!.Value.Line]}");
            Assert.Contains(division.Length == 0 ? "expected DIVISION" : $"the {division} DIVISION header is missing before", error.Message, StringComparison.Ordinal);
        });

    /// <summary>A header after an entry without its period is written: only the period is missing.</summary>
    [Theory]
    [InlineData("PROGRAM-ID. MDH.")]
    [InlineData("SPECIAL-NAMES. DECIMAL-POINT IS COMMA.")]
    [InlineData("FILE-CONTROL. SELECT F ASSIGN TO \"mdh.dat\".")]
    [InlineData("01 L PIC X.")]
    public void AHeaderAfterAMissingPeriod_IsWritten(string line)
        => Assert.All(new[] { 85, 2002, 2014, 2023 }, edition =>
            Assert.DoesNotContain(RecoverySources.Errors(string.Join('\n', s_program.Select(l => l == line ? l.TrimEnd('.') : l)) + "\n", edition),
                d => d.Message.Contains("header is missing", StringComparison.Ordinal)));

    /// <summary>A block for a precompiler, an entry without its level-number and a reserved word for a name stand in the DATA DIVISION: the fault is another one, and no header is absent.</summary>
    [Theory]
    [InlineData("EXEC SQL INCLUDE SQLCA END-EXEC.|01 B PIC X.")]
    [InlineData("01 B PIC X.|EXEC SQL INCLUDE SQLCA END-EXEC.")]
    [InlineData("FREE PIC X.")]
    [InlineData("01 PROGRAM-ID PIC X.|LINKAGE SECTION.|01 L PIC X.")]
    public void AFaultOfTheDataDivision_LacksNoHeader(string entries)
        => Assert.Single(RecoverySources.Errors((Identification + Data + entries + "|PROCEDURE DIVISION.|MAIN.|" + Body + "END PROGRAM MDP.|").Replace('|', '\n'), 85),
            e => !e.Message.Contains("header is missing", StringComparison.Ordinal));

    /// <summary>Words that begin a statement, or a name before one, stand after a period in these divisions too, and no header is absent.</summary>
    [Theory]
    [InlineData(85, "IDENTIFICATION DIVISION.|PROGRAM-ID. RAISE.|AUTHOR. MOVE ON. DISPLAY A.|SECURITY. MAIN. STOP RUN.|ENVIRONMENT DIVISION.|CONFIGURATION SECTION.|SOURCE-COMPUTER. FREE.|OBJECT-COMPUTER. VALIDATE.|PROCEDURE DIVISION.|P1.|DISPLAY \"RUNS\".|STOP RUN.|")]
    [InlineData(2023, "IDENTIFICATION DIVISION.|PROGRAM-ID. MDO.|OPTIONS.|INITIALIZE ALL SECTION TO BINARY ZEROES.|PROCEDURE DIVISION.|DISPLAY \"RUNS\".|STOP RUN.|")]
    [InlineData(2002, "IDENTIFICATION DIVISION.|PROGRAM-ID. MDQ IS PROTOTYPE.|PROCEDURE DIVISION.|END PROGRAM MDQ.|IDENTIFICATION DIVISION.|PROGRAM-ID. MDO.|PROCEDURE DIVISION.|DISPLAY \"RUNS\".|STOP RUN.|END PROGRAM MDO.|")]
    public void AVerbInAnotherDivision_LacksNoHeader(int edition, string source)
    {
        var (ok, stdout, detail) = CompileAndRun(source.Replace('|', '\n'), edition);
        Assert.True(ok, detail);
        Assert.Equal("RUNS", stdout);
    }

    /// <summary>The INITIALIZE clause of the OPTIONS paragraph names a section (§2023:11.9.10.2) and heads none.</summary>
    [Theory]
    [InlineData("WORKING-STORAGE")]
    [InlineData("LOCAL-STORAGE")]
    [InlineData("SCREEN")]
    public void ASectionNamedInTheOptionsParagraph_LacksNoHeader(string section)
    {
        var (ok, stdout, detail) = CompileAndRun(
            $"IDENTIFICATION DIVISION.\nPROGRAM-ID. MDO.\nOPTIONS. INITIALIZE {section} SECTION TO BINARY ZEROES.\nPROCEDURE DIVISION.\nP1.\nDISPLAY \"RUNS\".\nSTOP RUN.\n", 2023);
        Assert.True(ok, detail);
        Assert.Equal("RUNS", stdout);
    }

    [Theory]
    [InlineData(85)]
    [InlineData(2023)]
    public void WithItsHeaders_TheProgramRuns(int edition)
    {
        var (ok, stdout, detail) = CompileAndRun(string.Join('\n', s_program.Where(l => !l.StartsWith("LINKAGE", StringComparison.Ordinal) && !l.StartsWith("01 L ", StringComparison.Ordinal))) + "\n", edition);
        Assert.True(ok, detail);
        Assert.Equal("1,5", stdout);
    }
}
