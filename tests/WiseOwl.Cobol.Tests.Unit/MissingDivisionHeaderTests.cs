// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A division whose header is not written before its first section is one fault, reported where the section begins. ISO §2023:5.2.1: "The words, phrases, clauses, punctuation, and operands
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
