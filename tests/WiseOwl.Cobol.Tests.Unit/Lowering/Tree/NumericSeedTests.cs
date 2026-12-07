// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE INITIAL VALUE OF A NATIVE-<c>long</c> NUMERIC FIELD IS ONE EMIT-TREE NODE (kb/Work PB6882, plan r2 P2 step 2a): no VALUE is zero (§2023:13.18.63.4 GR4), a figurative is the category
/// baseline zero (§2023:8.3.3.6.4 GR3), a literal is its unscaled value at the item's scale (§2023:13.18.63.4 GR7). A wide item (more than 18 digits, from 2002) and a field inside a table element keep the text.
/// The IL of every oracle program is unchanged (RoslynIlHash); these tests hold the shape.
/// </summary>
public sealed class NumericSeedTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NSEED.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 NOV PIC 9(3).
               01 LIT PIC S9(4)V99 VALUE -12.5.
               01 ZER PIC 9(2) VALUE ZERO.
               01 BIN PIC 9(4) COMP VALUE 42.
               01 TB.
                  05 TE PIC 9(3) OCCURS 4.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   STOP RUN.
        """;

    /// <summary>Four fields (no VALUE, a scaled literal, a figurative, a binary) hold one node each, in the zoned or binary family by usage.</summary>
    [Fact]
    public void TheNativeLongFields_HoldOneNodeEach()
    {
        var module = EmitTreeLoweringTests.Lowered(Source);
        var holes = module.Units.Select(u => u.Body).OfType<UnconvertedStatements>().SelectMany(u => u.Recording)
            .Where(o => o.Kind == RecordedKind.Line && !o.Holes.IsDefaultOrEmpty).SelectMany(o => o.Holes).Where(h => h is not ObjectInit).ToList();
        Assert.Equal(3, holes.Count(h => h.Origin == EmitFamily.ZonedIntegerData));
        Assert.Equal(1, holes.Count(h => h.Origin == EmitFamily.BinaryPackedData));
    }

    /// <summary>The printed initializers: -12.5 at scale 2 is -1250, the figurative and the absent VALUE are zero, 42 stays 42.</summary>
    [Fact]
    public void TheNodes_PrintAsTheUnscaledValuesTheStandardGives()
    {
        string printed = CSharpPrinter.Print(EmitTreeLoweringTests.Lowered(Source));
        Assert.Contains("-1250L", printed, StringComparison.Ordinal);
        Assert.Contains("= 42L", printed, StringComparison.Ordinal);
        Assert.Contains("= 0L", printed, StringComparison.Ordinal);
    }
}
