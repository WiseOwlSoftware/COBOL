// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ A DYNAMIC-CAPACITY TABLE IN THE ELEMENT OF ANOTHER ONE, compared (ISO §2023:14.6.9.3): the comparison of the inner table is evaluated for each
/// occurrence of the outer one, so its lambda reads the outer loop's counter, which the emit tree states as a captured variable of the loop's environment.
/// The tree is sound at two and three levels, in a program and in a method (whose parameters are locals of the same body), and every back end's program
/// compares as the rule says.
/// </summary>
public sealed class NestedTableComparisonTests : WiseOwlCobolTestBase
{
    /// <summary>1: one equal element each. 2: G2's innermost table has a remaining element of spaces, equal to spaces. 3: G2's outermost table has a remaining
    /// element "B", greater than spaces. 4: G1 has that element too, and "C" is greater than "B". 5: the innermost remaining element of the first outermost
    /// element is "X", and it is compared before the second one. The method then compares the same two groups.</summary>
    private const string Expected = "1 EQ LE GE\n2 EQ LE GE\n3 NE LT LE\n4 NE GT GE\n5 NE LT LE\nMETHOD LT NE";

    private static string Source(int levels)
    {
        string middle = levels == 3 ? "             10 B OCCURS DYNAMIC FROM 0 TO 3.\n" : "";
        string type = "       01 T TYPEDEF STRONG.\n          05 A OCCURS DYNAMIC FROM 0 TO 3.\n" + middle
            + "                15 C PIC X OCCURS DYNAMIC FROM 0 TO 3.";
        string At(int outer, int innermost) => levels == 3 ? $"({outer} 1 {innermost})" : $"({outer} {innermost})";
        return $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. NESTCMP.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       CLASS NESTCLS.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
            {type}
                   01 G1 TYPE T.
                   01 G2 TYPE T.
                   PROCEDURE DIVISION.
                   P1.
                       MOVE "A" TO C OF G1 {At(1, 1)} C OF G2 {At(1, 1)}.
                       DISPLAY "1" WITH NO ADVANCING. PERFORM SHOW.
                       MOVE SPACE TO C OF G2 {At(1, 2)}.
                       DISPLAY "2" WITH NO ADVANCING. PERFORM SHOW.
                       MOVE "B" TO C OF G2 {At(2, 1)}.
                       DISPLAY "3" WITH NO ADVANCING. PERFORM SHOW.
                       MOVE "C" TO C OF G1 {At(2, 1)}.
                       DISPLAY "4" WITH NO ADVANCING. PERFORM SHOW.
                       MOVE "X" TO C OF G2 {At(1, 2)}.
                       DISPLAY "5" WITH NO ADVANCING. PERFORM SHOW.
                       INVOKE NESTCLS "CMP" USING G1 G2.
                       STOP RUN.
                   SHOW.
                       IF G1 = G2 DISPLAY " EQ" WITH NO ADVANCING.
                       IF G1 NOT = G2 DISPLAY " NE" WITH NO ADVANCING.
                       IF G1 < G2 DISPLAY " LT" WITH NO ADVANCING.
                       IF G1 > G2 DISPLAY " GT" WITH NO ADVANCING.
                       IF G1 <= G2 DISPLAY " LE" WITH NO ADVANCING.
                       IF G1 >= G2 DISPLAY " GE" WITH NO ADVANCING.
                       DISPLAY " ".
                   END PROGRAM NESTCMP.

                   IDENTIFICATION DIVISION.
                   CLASS-ID. NESTCLS.
                   FACTORY.
                   PROCEDURE DIVISION.
                   METHOD-ID. CMP.
                   DATA DIVISION.
                   LINKAGE SECTION.
            {type}
                   01 L1 TYPE T.
                   01 L2 TYPE T.
                   PROCEDURE DIVISION USING L1 L2.
                       IF L1 < L2 DISPLAY "METHOD LT" WITH NO ADVANCING.
                       IF L1 > L2 DISPLAY "METHOD GT" WITH NO ADVANCING.
                       IF L1 = L2 DISPLAY " EQ" ELSE DISPLAY " NE".
                       GOBACK.
                   END METHOD CMP.
                   END FACTORY.
                   END CLASS NESTCLS.
            """;
    }

    [Theory]
    [InlineData(2)]
    [InlineData(3)]
    public void TheLoweredTree_IsSound(int levels) =>
        Assert.Empty(EmitTreeChecker.Check(EmitTreeLoweringTests.Lowered(Source(levels), 2023)));

    [Theory]
    [InlineData(2, "csharp")]
    [InlineData(2, "srm")]
    [InlineData(2, "cecil")]
    [InlineData(3, "csharp")]
    [InlineData(3, "srm")]
    [InlineData(3, "cecil")]
    public void EveryBackEndsProgram_ComparesTheInnerTablesWithinTheOuter(int levels, string backEnd)
    {
        CodeGenBackend backend = backEnd switch { "srm" => new SrmBackend(), "cecil" => new CecilBackend(), _ => new RoslynBackend() };
        string source = Path.Combine(TempDir, "nestcmp.cob"), dll = Path.Combine(TempDir, "nestcmp.dll");
        File.WriteAllText(source, Source(levels));
        CompilerDriver.Result result = CompilerDriver.Compile(
            new CompilerDriver.Options(source, EditionInfo.Of(2023), dll, SourceFormat: TestSourceFormat.Inline), backend);
        Assert.True(result.Success, $"{result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        var (ok, stdout, detail) = RunAssembly(dll);
        Assert.True(ok, detail);
        Assert.Equal(Expected, string.Join('\n', stdout.ReplaceLineEndings("\n").Split('\n').Select(l => l.TrimEnd())));
    }
}
