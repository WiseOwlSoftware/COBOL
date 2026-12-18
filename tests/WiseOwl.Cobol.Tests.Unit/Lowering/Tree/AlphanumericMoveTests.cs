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
/// (alignment and space filling as 14.6.8 defines; right-justified for a JUSTIFIED receiver, §2023:13.18.32.4 GR2). The MOVEs outside the class (a numeric sender, a group
/// operand, an edited receiver) are MOVE statement nodes as well, so the program holds no text. The Roslyn IL of every program of the oracle is unchanged by the conversion (the oracle's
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
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    /// <summary>The seven MOVEs of the class, the two group MOVEs (<c>MOVE A TO G</c>, <c>MOVE G TO B</c>: kb/Work PB6873's <c>GroupMove</c>), the store into a slice
    /// (<c>MOVE A TO B(2:3)</c>, kb/Work PB6878), a slice sender (<c>MOVE A(2:3) TO B</c>, §2023:8.4.3.3.4 GR6), the numeric sender (<c>MOVE N TO B</c>) and the edited
    /// receiver (<c>MOVE A TO E</c>): all thirteen are statement nodes of the MOVE family, none of them holding a hole or text.</summary>
    [Fact]
    public void EveryMoveOfTheClass_IsOneMoveStatementNode_AndNoOtherMoveIs()
    {
        var (recorded, _) = Lower();
        var nodes = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin != EmitFamily.Termination).ToList();   // the closing STOP RUN is the termination family's (kb/Work PB6893)
        Assert.Equal(13, nodes.Count);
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
            "B = CobolString.SpliceInto(B, (Occurrence)((long)(2)), (Occurrence)((long)(3)), A);",
            "B = CobolString.Store(CobolString.RefMod(A, (Occurrence)((long)(2)), (Occurrence)((long)(3))), 8);",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        // GR1: the sender is identified before the receiver, so the receiver's subscript is read after the sending value
        int local = printed.IndexOf("string __sending = ", StringComparison.Ordinal);
        int store = printed.IndexOf(") = __sending;", StringComparison.Ordinal);
        Assert.True(local >= 0 && store > local, "the receiver is stored after the sending value is evaluated");
    }

    /// <summary>The census walks the converted nodes a recording holds: the MOVE family is a family used, with nodes, and the program holds no raw node.</summary>
    [Fact]
    public void TheCensus_SeesTheConvertedNodes_WhereTheRecordingStands()
    {
        var census = EmitCensus.Of(EmitTreeLoweringTests.Lowered(Source));
        Assert.Contains(EmitFamily.Move, census.FamiliesUsed);
        Assert.True(census.Families[EmitFamily.Move].Nodes >= 7 * 5, "each of the seven stores is a statement over a place and a call");
        Assert.Equal(0, census.Families[EmitFamily.Move].RawNodes);
        Assert.Equal(0, census.RawNodes);
    }

    /// <summary>A numeric sender (§2023:14.9.25.4 GR6: its operational sign is not moved), a group sender or receiver (GR4: <c>GroupMove</c>'s nodes, kb/Work PB6873, which
    /// print the same text) and an edited receiver (GR6 editing) are not the class: each prints its own store.</summary>
    [Fact]
    public void TheOtherMoves_PrintTheirOwnStores()
    {
        var (_, printed) = Lower();
        Assert.Contains("B = CobolString.Store(CobolNum.FormatUnsignedDisplay((Int128)(N), 3), 8);", printed, StringComparison.Ordinal);
        Assert.Contains("G.FromImage(CobolString.Store(A, 2));", printed, StringComparison.Ordinal);
        Assert.Contains("B = CobolString.Store(G.AsImage(), 8);", printed, StringComparison.Ordinal);
    }

    private const string SliceSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SMOVE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC X(5) VALUE "HELLO".
               01 B PIC X(8).
               01 I PIC 9 VALUE 2.
               01 K PIC 9 VALUE 3.
               01 G.
                  05 GA PIC X(2) VALUE "GG".
               01 F PIC 1(6).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE ALL "*" TO B(2:3).
                   MOVE SPACE TO B(4:).
                   MOVE "XY" TO B(I:K).
                   MOVE G TO B(1:4).
                   MOVE B"101" TO F(2:3).
                   STOP RUN.
        """;

    /// <summary>⛔ A STORE INTO A REFERENCE-MODIFIED RECEIVER IS THE SLICE'S OWN SPLICE (kb/Work PB6878; §2023:8.4.3.3.4 GR5 and GR6): a figurative constant and an <c>ALL literal</c>
    /// fill every position of the slice (§2023:8.3.3.6.4 GR2, the runtime's repetition over the slice's run-time length), a literal's characters are stored unfitted because
    /// the splice is the §2023:14.6.8 alignment of the slice, a group sender's image lands in the slice's storage the same way (§2023:14.9.25.4 GR4), and a boolean slice takes
    /// boolean positions padded with boolean zero (§2023:14.6.8.6). Each MOVE is one Move statement node with no hole and no text.</summary>
    [Fact]
    public void AStoreIntoASlice_IsTheSlicesSplice_AsAMoveStatementNode()
    {
        var module = EmitTreeLoweringTests.Lowered(SliceSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(5, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string[] expected =
        [
            "B = CobolString.SpliceInto(B, (Occurrence)((long)(2)), (Occurrence)((long)(3)), \"*\", ' ', false, true);",
            "B = CobolString.SpliceInto(B, (Occurrence)((long)(4)), (Occurrence)((long)(",
            "\" \", ' ', false, true);",
            "B = CobolString.SpliceInto(B, CobolPosition<PositionUse.RefMod>.Read(I, _P_",
            "B = CobolString.SpliceInto(B, (Occurrence)((long)(1)), (Occurrence)((long)(4)), G.AsImage());",
            "F = CobolString.SpliceInto(F, (Occurrence)((long)(2)), (Occurrence)((long)(3)), CobolBool.FromCharacters(\"101\"), '0');",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string NationalSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NMOVE2.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 N1 PIC N(4).
               01 N2 PIC N(6) JUSTIFIED RIGHT.
               01 X1 PIC X(3) VALUE "abc".
               01 NG GROUP-USAGE NATIONAL.
                  05 NA PIC N(2).
                  05 NB PIC N(2).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE N"XY" TO N1.
                   MOVE N1 TO N2.
                   MOVE X1 TO N1.
                   MOVE ALL N"Z" TO N1.
                   MOVE N"PQRSTU" TO NG.
                   MOVE HIGH-VALUE TO NG.
                   STOP RUN.
        """;

    /// <summary>⛔ A national receiver takes the same fit as an alphanumeric one (§2023:14.9.25.4 GR6: "When an alphanumeric, alphanumeric-edited, national, or national-edited data
    /// item is a receiving operand, alignment and any necessary space filling shall take place as defined in 14.6.8"; right-justified for a JUSTIFIED receiver), and a national
    /// group receives as its as-if elementary item N(m) (§2023:13.18.29.4 GR2b), its value distributed by the record struct's <c>FromNat</c> (kb/Work PB6894): each MOVE is
    /// one Move statement node with no hole and no text.</summary>
    [Fact]
    public void ANationalReceiver_AndANationalGroup_AreMoveStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(NationalSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(6, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string[] expected =
        [
            "N1 = CobolString.Store(\"XY\", 4);",
            "N2 = CobolString.Store(N1, 6, true);",
            "N1 = CobolString.Store(X1, 4);",
            "N1 = \"ZZZZ\";",
            "NG.FromNat(CobolString.Store(\"PQRSTU\", 4));",
            "NG.FromNat(new string('\\uffff', 4));",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string FillSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. AFILL.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 DA PIC X DYNAMIC LENGTH.
               01 DN PIC N DYNAMIC LENGTH.
               01 ZD PIC 9(6) VALUE 123456.
               01 ZW PIC 9(6) VALUE 654321.
               01 X4 PIC X(4).
               01 XA PIC X(4).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE ALL "AB" TO DA.
                   MOVE SPACE TO DA.
                   MOVE ALL N"Q" TO DN.
                   MOVE ZD(2:3) TO X4.
                   MOVE "99" TO ZW(3:2).
                   CALL "AFILLSUB" USING XA.
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. AFILLSUB.
               DATA DIVISION.
               LINKAGE SECTION.
               01 AL PIC X ANY LENGTH.
               PROCEDURE DIVISION USING AL.
                   MOVE ALL "AB" TO AL.
                   GOBACK.
               END PROGRAM AFILLSUB.
               END PROGRAM AFILL.
        """;

    /// <summary>⛔ A figurative constant or an <c>ALL literal</c> into a receiver of a run-time width, and a slice over a numeric item's bytes, are Move statement nodes (kb/Work PB6894,
    /// PB6878): into a dynamic-length item a figurative other than ALL literal is one character and an ALL literal its literal (§2023:8.3.3.6.4 GR3b, GR3c), stored as the whole
    /// new content (§2023:8.5.1.10.4); into an ANY LENGTH item the literal is repeated to the carrier's current length and fitted to it (§2023:8.3.3.6.4 GR2; §2023:13.18.2.4
    /// GR1b); a slice of a numeric item is over the bytes it occupies (§2023:8.4.3.3.4 GR6), read through its profile's image and stored back through it.</summary>
    [Fact]
    public void AFillIntoARunTimeWidth_AndANumericSlice_AreMoveStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(FillSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(6, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string[] expected =
        [
            "DA = CobolDynString.Store(\"AB\", ",
            "DA = CobolDynString.Store(new string(' ', 1), ",
            "DN = CobolDynString.Store(\"Q\", ",
            "X4 = CobolString.Store(CobolString.RefMod(CobolNum.FormatImage((Int128)(ZD), _P_",
            "ZW = CobolNum.StoreImage(CobolString.SpliceInto(CobolNum.FormatImage(ZW, _P_",
            ".Value = CobolString.Store(CobolString.Repeat(\"AB\", __lnk",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }
}
