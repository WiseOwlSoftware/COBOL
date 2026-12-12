// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ A NUMERIC RECEIVER THAT TAKES A STORAGE IMAGE IS A MOVE STATEMENT NODE (kb/Work PB6894): a receiver held as its image stores the image as it is, and a native one decodes
/// its carrier from it through the one crossing decode (<c>NumValue.CarrierOfImage</c>, <c>NumericRenderer.CarrierOfImage</c>'s twin): a group MOVE into an elementary numeric
/// item (§2023:14.9.25.4 GR4: "there is no conversion of data from one form of internal representation to another"), a pre-2023 figurative fill into a numeric item
/// (§2023:14.9.25.3 SR5's removed construct), and the in-place store of an overlapping MOVE (D-OVL2). A sender held as its image sends that image. The Roslyn IL of every
/// program of the oracle is unchanged by the conversion (<c>compare_oracle.py --conversion</c>); these tests hold the shapes.
/// </summary>
public sealed class NumericReceiverStoreTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NRECV.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 G.
                  05 GA PIC X(4) VALUE "0042".
               01 NC PIC 9(4) COMP.
               01 NH PIC 9(4) COMP.
               01 NF COMP-2.
               01 ND PIC 9(4).
               01 A1.
                  05 AD PIC 9(6) VALUE 123456.
               01 A2 REDEFINES A1.
                  05 AP PIC 9(5) PACKED-DECIMAL.
                  05 FILLER PIC X(3).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE G TO NC.
                   MOVE G TO NF.
                   MOVE HIGH-VALUE TO NH.
                   MOVE QUOTE TO ND.
                   MOVE ND TO G.
                   MOVE AD TO AP.
                   STOP RUN.
        """;

    /// <summary>Each MOVE is one Move statement node with no hole and no text, and prints as the decode or the image store the text writes: the group's image fitted to the
    /// bytes of a binary receiver held as its image (a group MOVE makes it one) and stored as it is, or of a binary64 receiver and parsed on its own lane; a fill decoded
    /// into a native binary carrier (<c>CobolNum.StoreImage</c>) or stored as the image of a receiver that holds one; the image of a receiver held as its image sent as it
    /// is; and an overlapping MOVE converted in place.</summary>
    [Fact]
    public void EachNumericReceiverOfAnImage_IsAMoveStatementNode()
    {
        var module = EmitTreeLoweringTests.Lowered(Source, 85);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(6, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string[] expected =
        [
            "NC = CobolString.Store(G.AsImage(), 2);",
            "NF = (double)(CobolNum.ParseImageFloat(CobolString.Store(G.AsImage(), 8), _P_",
            $"NH = CobolNum.StoreImage(new string('{(char)92}uffff', 2), _P_3, default(long));",
            "ND = new string('\"', 4);",
            "G.FromImage(CobolString.Store(ND, 4));",
            "OverlappingMove.DisplayToPacked(",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }
}
