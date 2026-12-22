// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A CONTAINED PROGRAM READS ITS CONTAINER'S CLAUSE SUBSCRIPT, WHATEVER ITS FORM (kb/Work PB7670). A COBOL-2002 clause operand takes a
/// subscript of any form (§2002:5.1.3; §2002:8.4.1.2.1), and one the direct walk cannot read (a function, a division, a power, or an item of a
/// record held in a storage cell) is evaluated by a member of the class of the program that declares the clause, which a contained program's
/// statement calls. What the programs display is the conformance suite's (<c>pb7670_*</c>); this holds that each form compiles.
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
    [InlineData("N")]
    [InlineData("FUNCTION MOD (N, 2) + 1")]
    [InlineData("N * 2 / 2")]
    [InlineData("N ** 2")]
    public void AGlobalFileAndAGlobalTable_AreReferencedFromAContainedProgram(string subscript)
    {
        foreach (var source in new[] { GlobalFileProgram(subscript), GlobalTableProgram(subscript) })
        {
            var (ok, diags) = EditionHarness.Compile(source, 2002);
            Assert.True(ok, string.Join(" | ", diags));
        }
    }

    [Fact]
    public void ASubscriptInAStorageCell_IsReadFromAContainedProgram()
    {
        string source = GlobalFileProgram("N")
            .Replace("01  N  PIC 9 VALUE 1 IS GLOBAL.", "01  NR.\n                   05  N  PIC 9 VALUE 1.\n               01  P USAGE POINTER.", StringComparison.Ordinal)
            .Replace("OPEN OUTPUT SQF", "SET P TO ADDRESS OF NR\n                   OPEN OUTPUT SQF", StringComparison.Ordinal);
        var (ok, diags) = EditionHarness.Compile(source, 2002);
        Assert.True(ok, string.Join(" | ", diags));
    }
}
