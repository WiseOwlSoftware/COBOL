// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE ONE CLAUSE-SUBSCRIPT FORM WISEOWL COBOL DOES NOT YET BUILD (kb/Work PB7670). A COBOL-2002 clause operand takes a subscript of any
/// form (§2002:5.1.3; §2002:8.4.1.2.1), and a subscript the direct walk cannot read (a function, a division, a power) is evaluated each
/// time the clause identifies its operand by a member of the class of the program that declares the clause. A contained program's class
/// cannot call that member, so a contained program's reference to a GLOBAL file or table whose clause holds such a subscript is refused
/// with COBOL0899 (reference-shape-not-implemented) at the reference, never compiled into a class that fails to build. The same programs
/// written with a data-name subscript compile: the refusal is that one form and no other.
/// </summary>
public sealed class ClauseSubscriptContainedProgramTests
{
    private static string GlobalFileProgram(string subscript) => $$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7670F.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT SQF ASSIGN TO "pb7670f.dat"
                       ORGANIZATION IS SEQUENTIAL
                       FILE STATUS IS FS ({{subscript}}).
               DATA DIVISION.
               FILE SECTION.
               FD  SQF IS GLOBAL.
               01  SQ-REC PIC X(4).
               WORKING-STORAGE SECTION.
               01  FS-TAB IS GLOBAL.
                   05  FS PIC XX OCCURS 2 TIMES.
               01  N  PIC 9 VALUE 1 IS GLOBAL.
               PROCEDURE DIVISION.
                   OPEN OUTPUT SQF
                   CALL "PB7670W"
                   CLOSE SQF
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7670W.
               PROCEDURE DIVISION.
                   WRITE SQ-REC FROM "AAAA"
                   GOBACK.
               END PROGRAM PB7670W.
               END PROGRAM PB7670F.
        """;

    private static string GlobalTableProgram(string subscript) => $$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7670T.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  N  PIC 9 VALUE 1 IS GLOBAL.
               01  T IS GLOBAL.
                   05  CNT PIC 9 OCCURS 2 TIMES.
                   05  E PIC X OCCURS 1 TO 4 TIMES
                           DEPENDING ON CNT ({{subscript}}).
               PROCEDURE DIVISION.
                   MOVE 2 TO CNT (1) MOVE 3 TO CNT (2)
                   CALL "PB7670R"
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB7670R.
               PROCEDURE DIVISION.
                   DISPLAY FUNCTION LENGTH (T)
                   GOBACK.
               END PROGRAM PB7670R.
               END PROGRAM PB7670T.
        """;

    [Theory]
    [InlineData("FUNCTION MOD (N, 2) + 1")]
    [InlineData("N * 2 / 2")]
    public void AGlobalFileReferencedFromAContainedProgram_IsRefusedAtTheReference(string subscript)
    {
        var (ok, diags) = EditionHarness.Compile(GlobalFileProgram(subscript), 2002);
        Assert.False(ok);
        Assert.Contains(diags, d => d.Contains("COBOL0899", StringComparison.Ordinal) && d.Contains("WRITE 'SQF'", StringComparison.Ordinal)
            && d.Contains("PB7670", StringComparison.Ordinal));
    }

    [Theory]
    [InlineData("FUNCTION MOD (N, 2) + 1")]
    [InlineData("N * 2 / 2")]
    public void AGlobalTableReferencedFromAContainedProgram_IsRefusedAtTheReference(string subscript)
    {
        var (ok, diags) = EditionHarness.Compile(GlobalTableProgram(subscript), 2002);
        Assert.False(ok);
        Assert.Contains(diags, d => d.Contains("COBOL0899", StringComparison.Ordinal) && d.Contains("'T'", StringComparison.Ordinal)
            && d.Contains("PB7670", StringComparison.Ordinal));
    }

    [Fact]
    public void TheSameProgramsWithADataNameSubscript_Compile()
    {
        foreach (var source in new[] { GlobalFileProgram("N"), GlobalTableProgram("N") })
        {
            var (ok, diags) = EditionHarness.Compile(source, 2002);
            Assert.True(ok, string.Join(" | ", diags));
        }
    }
}
