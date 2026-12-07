// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE INITIAL VALUE OF AN ELEMENTARY ALPHANUMERIC FIELD IS EMIT-TREE NODES (kb/Work PB6882, plan r2 P2 step 2a): no VALUE is the category's spaces (§2023:13.18.63.4 GR4), a
/// figurative VALUE fills the item (§2023:8.3.3.6.4 GR3), <c>ALL literal</c> repeats to the item's width (§2023:8.3.3.6.4 GR2) and a literal is stored by the MOVE rules (§2023:13.18.63.4 GR7).
/// Each is a node of family <see cref="EmitFamily.AlphanumericData"/> standing as a hole in the field's line; a numeric item and a field inside a table element
/// keep the text. The Roslyn IL of every program of the oracle is unchanged (PB2116's <c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class AlphanumericSeedTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. ASEED.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 NOV PIC X(5).
               01 LIT PIC X(8) VALUE "ABC".
               01 ALLV PIC X(7) VALUE ALL "AB".
               01 SP PIC X(3) VALUE SPACE.
               01 HV PIC X(2) VALUE HIGH-VALUE.
               01 NUM PIC 9(3) VALUE 7.
               01 TB.
                  05 TE PIC X(3) OCCURS 4.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   STOP RUN.
        """;

    private static IReadOnlyList<RecordedOperation> FieldLines()
    {
        var module = EmitTreeLoweringTests.Lowered(Source);
        return module.Units.Select(u => u.Body).OfType<UnconvertedStatements>().SelectMany(u => u.Recording)
            .Where(o => o.Kind == RecordedKind.Line && !o.Holes.IsDefaultOrEmpty).ToList();
    }

    /// <summary>The five alphanumeric fields of the class (no VALUE, a literal, ALL literal, SPACE, HIGH-VALUE) each hold one node of the family, none of them text.</summary>
    [Fact]
    public void EveryAlphanumericFieldOfTheClass_HoldsOneAlphanumericDataNode()
    {
        var holes = FieldLines().SelectMany(o => o.Holes).ToList();
        Assert.Equal(5, holes.Count(h => h.Origin == EmitFamily.AlphanumericData));
        Assert.DoesNotContain("Unconverted", string.Join("\n", holes.Select(h => EmitTreeDump.Dump(h))), StringComparison.Ordinal);
    }

    /// <summary>The printed initializers: the spaces, the stored literal at the item's width, the repeated ALL literal (7 positions: ABABABA) and the fill of a figurative.</summary>
    [Fact]
    public void TheNodes_PrintAsTheInitialValuesTheStandardGives()
    {
        string printed = CSharpPrinter.Print(EmitTreeLoweringTests.Lowered(Source));
        Assert.Contains("new string(' ', 5)", printed, StringComparison.Ordinal);
        Assert.Contains("CobolString.Store(\"ABC\", 8)", printed, StringComparison.Ordinal);
        Assert.Contains("\"ABABABA\"", printed, StringComparison.Ordinal);
        Assert.Contains("new string(' ', 3)", printed, StringComparison.Ordinal);
        Assert.Matches(@"new string\('[^']{2,}', 2\)", printed);   // the HIGH-VALUE fill, an escaped character
    }
}
