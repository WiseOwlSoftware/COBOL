// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ A CONDITION OF MANY TERMS IS ONE FLAT CHAIN: a condition-name of thousands of values is a test of whether its conditional variable equals one of
/// them (§2023:8.8.4.5.3 GR3), which the emit tree holds as one short-circuit chain of equalities. The program compiles on a thread with a 1 MiB stack,
/// so a tree as deep as the condition has terms, which every walk of the tree (the checker, both printers) would recurse through, overflows it here
/// instead of in a user's compile; and the program answers as GR3 says.
/// </summary>
public sealed class ConditionChainDepthTests : WiseOwlCobolTestBase
{
    private const int Values = 4000;

    [Fact]
    public void ACondition_NameOfThousandsOfValues_CompilesAndTestsEachValue()
    {
        // HIT is associated with the even numbers 2 .. 8000. GR3: true when one of them equals X, so 2 and 8000 hit, and 7999 (odd) and 8002 (past the last) miss.
        var values = new StringBuilder();
        for (int i = 1; i <= Values; i++)
            values.Append(i % 9 == 1 ? "\n               " : " ").Append(2 * i);
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. MANYVAL.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 X PIC 9(5).
                      88 HIT VALUES{values}.
                   PROCEDURE DIVISION.
                   P1.
                       MOVE 2 TO X. PERFORM SHOW.
                       MOVE 8000 TO X. PERFORM SHOW.
                       MOVE 7999 TO X. PERFORM SHOW.
                       MOVE 8002 TO X. PERFORM SHOW.
                       STOP RUN.
                   SHOW.
                       IF HIT DISPLAY X " HIT" ELSE DISPLAY X " MISS".
            """;
        (bool ok, string stdout, string detail) run = default;
        var compiler = new Thread(() => run = CompileAndRun(source, 2023), maxStackSize: 1 << 20);
        compiler.Start();
        compiler.Join();
        Assert.True(run.ok, run.detail);
        Assert.Equal("00002 HIT\r\n08000 HIT\r\n07999 MISS\r\n08002 MISS", run.stdout);
    }
}
