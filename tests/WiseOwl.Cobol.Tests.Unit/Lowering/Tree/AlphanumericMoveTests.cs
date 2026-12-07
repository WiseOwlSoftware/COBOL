// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE MOVE OF AN ELEMENTARY ALPHANUMERIC SENDER TO AN ELEMENTARY ALPHANUMERIC RECEIVER IS EMIT-TREE NODES (kb/Work PB6871; the plan's P1a-3). Each MOVE of the class is one recorded
/// statement node of family <see cref="EmitFamily.Move"/>, with no hole and no text of its own, and prints as the assignment of the receiving fit of §2023:14.9.25.4 GR6
/// (alignment and space filling as 14.6.8 defines; right-justified for a JUSTIFIED receiver, §2023:13.18.32.4 GR2). Every MOVE outside the class keeps
/// the text it always had, so the same program shows both arms side by side. The Roslyn IL of every program of the oracle is unchanged by the conversion (PB2116's
/// <c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class AlphanumericMoveTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. AMOVE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC X(5) VALUE "HELLO".
               01 B PIC X(8).
               01 J PIC X(4) JUSTIFIED RIGHT.
               01 T.
                  05 TE PIC X(3) OCCURS 4.
               01 I PIC 9 VALUE 2.
               01 K PIC 9 VALUE 3.
               01 N PIC 9(3) VALUE 7.
               01 G.
                  05 GA PIC X(2).
               01 E PIC XX/XX.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE A TO B.
                   MOVE "ABC" TO B.
                   MOVE ALL "AB" TO B.
                   MOVE SPACE TO B.
                   MOVE A TO J.
                   MOVE A TO TE(2).
                   MOVE TE(I) TO TE(K).
                   MOVE N TO B.
                   MOVE A TO G.
                   MOVE G TO B.
                   MOVE A TO E.
                   MOVE A(2:3) TO B.
                   MOVE A TO B(2:3).
                   STOP RUN.
        """;

    private static (IReadOnlyList<RecordedOperation> Recorded, string Printed) Lower()
    {
        var module = EmitTreeLoweringTests.Lowered(Source);
        var recorded = module.Units.Select(u => u.Body).OfType<UnconvertedStatements>().SelectMany(u => u.Recording).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    /// <summary>The seven MOVEs of the class and the two group MOVEs (<c>MOVE A TO G</c>, <c>MOVE G TO B</c>: kb/Work PB6873's <c>GroupMove</c>) are statement nodes of the MOVE
    /// family, none of them holding a hole or text; the four others stay lines of text.</summary>
    [Fact]
    public void EveryMoveOfTheClass_IsOneMoveStatementNode_AndNoOtherMoveIs()
    {
        var (recorded, _) = Lower();
        var nodes = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin != EmitFamily.Termination).ToList();   // the closing STOP RUN is the termination family's (kb/Work PB6893)
        Assert.Equal(9, nodes.Count);
        Assert.All(nodes, o => Assert.Equal(EmitFamily.Move, o.Node!.Origin));
        Assert.All(nodes, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", nodes.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        Assert.DoesNotContain("Line ", dump, StringComparison.Ordinal);
    }

    /// <summary>The printed statements are the receiving fit of §2023:14.9.25.4 GR6 (§2023:13.18.32.4 GR2 for a JUSTIFIED receiver): the sender's characters, the receiver's width, right-justified when JUSTIFIED; an ALL literal and a figurative are
    /// the whole-width fill of §2023:8.3.3.6.4 GR2; two run-time identifications keep GR1's order through a local.</summary>
    [Fact]
    public void TheConvertedMoves_PrintAsTheReceivingFit()
    {
        var (_, printed) = Lower();
        string[] expected =
        [
            "B = CobolString.Store(A, 8);",
            "B = CobolString.Store(\"ABC\", 8);",
            "B = \"ABABABAB\";",
            "B = new string(' ', 8);",
            "J = CobolString.Store(A, 4, true);",
            "CobolTable.At(T.TE, (Occurrence)((long)(2))) = CobolString.Store(A, 3);",
            "string __sending = CobolString.Store(CobolTable.At(T.TE, CobolPosition<PositionUse.Subscript>.Read(I, _P_",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        // GR1: the sender is identified before the receiver, so the receiver's subscript is read after the sending value
        int local = printed.IndexOf("string __sending = ", StringComparison.Ordinal);
        int store = printed.IndexOf(") = __sending;", StringComparison.Ordinal);
        Assert.True(local >= 0 && store > local, "the receiver is stored after the sending value is evaluated");
    }

    /// <summary>The census walks the converted nodes a recording holds (kb/Work PB6861 review R3-1): the MOVE family is a family used, with nodes, and the recordings are still raw nodes.</summary>
    [Fact]
    public void TheCensus_SeesTheConvertedNodes_WhereTheRecordingStands()
    {
        var census = EmitCensus.Of(EmitTreeLoweringTests.Lowered(Source));
        Assert.Contains(EmitFamily.Move, census.FamiliesUsed);
        Assert.True(census.Families[EmitFamily.Move].Nodes >= 7 * 5, "each of the seven stores is a statement over a place and a call");
        Assert.Equal(0, census.Families[EmitFamily.Move].RawNodes);
        Assert.True(census.RawNodes > 0, "the text of the program is still raw");
    }

    /// <summary>A numeric sender (§2023:14.9.25.4 GR6: its operational sign is not moved), a group sender or receiver (GR4: <c>GroupMove</c>'s nodes, kb/Work PB6873, which
    /// print the same text), an edited receiver (GR6 editing) and a reference-modified sender or receiver (§2023:8.4.3.3.4 GR6) are not the class: each prints the text its
    /// emitter writes.</summary>
    [Fact]
    public void TheOtherMoves_KeepTheirText()
    {
        var (_, printed) = Lower();
        Assert.Contains("B = CobolString.Store(CobolNum.FormatUnsignedDisplay(N, 3), 8);", printed, StringComparison.Ordinal);
        Assert.Contains("G.FromImage(CobolString.Store(A, 2));", printed, StringComparison.Ordinal);
        Assert.Contains("B = CobolString.Store(G.AsImage(), 8);", printed, StringComparison.Ordinal);
    }
}
