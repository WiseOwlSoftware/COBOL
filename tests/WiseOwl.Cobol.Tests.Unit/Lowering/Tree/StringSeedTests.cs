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
public sealed class StringSeedTests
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
        var holes = FieldLines().SelectMany(o => o.Holes).Where(h => h is not ObjectInit).ToList();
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

    private const string EditedSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. ESEED.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 NOV PIC ZZ9.
               01 NUMV PIC ZZ9.99 VALUE 5.
               01 NAT PIC N(3) VALUE N"AB".
               01 NATN PIC N(2).
               01 BOO PIC 1(4) VALUE B"101".
               01 BOZ PIC 1(3).
               01 BOA PIC 1(2) VALUE ALL B"1".
               PROCEDURE DIVISION.
               MAIN-PARA.
                   STOP RUN.
        """;

    /// <summary>A numeric-edited field (no VALUE: spaces; a numeric VALUE: the edited image of 5, "  5.00", §2023:13.18.63.3 SR6) is a node of EditedData and a national field one of NationalAndBooleanData.</summary>
    [Fact]
    public void TheEditedAndNationalFields_HoldOneNodeOfTheirOwnFamily()
    {
        var module = EmitTreeLoweringTests.Lowered(EditedSource, 2023);
        var holes = module.Units.Select(u => u.Body).OfType<UnconvertedStatements>().SelectMany(u => u.Recording)
            .Where(o => o.Kind == RecordedKind.Line && !o.Holes.IsDefaultOrEmpty).SelectMany(o => o.Holes).Where(h => h is not ObjectInit).ToList();
        Assert.Equal(2, holes.Count(h => h.Origin == EmitFamily.EditedData));
        Assert.Equal(5, holes.Count(h => h.Origin == EmitFamily.NationalAndBooleanData));
        Assert.Contains("CobolBool.Store(\"101\", 4, false)", CSharpPrinter.Print(module), StringComparison.Ordinal);
        Assert.Contains("new string('0', 3)", CSharpPrinter.Print(module), StringComparison.Ordinal);
        Assert.Contains("\"  5.00\"", CSharpPrinter.Print(module), StringComparison.Ordinal);
    }

    /// <summary>A COMP-2 and a COMP-1 field are one FloatingData node each (no VALUE, a literal; the literal is the carrier's type) and the printed values are the standard's.</summary>
    [Fact]
    public void TheFloatFields_HoldOneNodeEach()
    {
        const string src = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. FSEED.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 D1 COMP-2.
               01 D2 COMP-2 VALUE 1.5.
               01 S1 COMP-1 VALUE 2.25.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   STOP RUN.
        """;
        var module = EmitTreeLoweringTests.Lowered(src);
        var holes = module.Units.Select(u => u.Body).OfType<UnconvertedStatements>().SelectMany(u => u.Recording)
            .Where(o => o.Kind == RecordedKind.Line && !o.Holes.IsDefaultOrEmpty).SelectMany(o => o.Holes).Where(h => h is not ObjectInit).ToList();
        Assert.Equal(3, holes.Count(h => h.Origin == EmitFamily.FloatingData));
        string printed = CSharpPrinter.Print(module);
        Assert.Contains("= 1.5", printed, StringComparison.Ordinal);
        Assert.Contains("2.25f", printed, StringComparison.Ordinal);
    }
}
