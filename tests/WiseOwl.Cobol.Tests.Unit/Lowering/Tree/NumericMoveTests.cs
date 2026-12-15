// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE FIXED-POINT NUMERIC MOVE INTO A NATIVE CARRIER IS EMIT-TREE NODES (kb/Work PB6872). Each MOVE of the class is one recorded statement node of family
/// <see cref="EmitFamily.Move"/>, with no hole and no text of its own, and prints as the receiver's store of a numeric sender (§2023:14.9.25.4 GR6d.2), aligned by
/// decimal point (§2023:14.6.8.2 GR4): <c>CobolNum.Store</c> of the sender's unscaled value at its scale through the receiver's profile, narrowed to the receiver's
/// carrier. Every
/// numeric MOVE outside the class keeps the text it always had, so the same program shows both arms side by side. The Roslyn IL of every program of the oracle is
/// unchanged by the conversion (<c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class NumericMoveTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NMOVE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC 9(5)V99 VALUE 12.34.
               01 B PIC 9(3).
               01 W PIC 9(20)V9(4).
               01 C PIC 9(4) COMP.
               01 T.
                  05 TE PIC 9(3) OCCURS 4.
               01 I PIC 9 VALUE 2.
               01 K PIC 9 VALUE 3.
               01 F COMP-2.
               01 F2 COMP-2.
               01 E PIC ZZ9.99.
               01 X PIC X(3) VALUE "123".
               01 U USAGE BINARY-DOUBLE UNSIGNED.
               01 S1 COMP-1.
               01 WI PIC S9(20).
               01 BF FLOAT-BINARY-64 VALUE 2.5.
               01 ED PIC -ZZ9.99 VALUE "-12.50".
               01 U16 PIC 9(30) COMP-5.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE A TO B.
                   MOVE 123.456 TO A.
                   MOVE A TO W.
                   MOVE W TO A.
                   MOVE ZERO TO B.
                   MOVE ALL "5" TO C.
                   MOVE TE(I) TO TE(K).
                   MOVE 12345678901234567890 TO W.
                   MOVE A TO F.
                   MOVE A TO E.
                   MOVE X TO B.
                   MOVE A TO U.
                   MOVE U TO B.
                   MOVE F TO F2.
                   MOVE A TO S1.
                   MOVE B TO F.
                   MOVE WI TO F.
                   MOVE F TO B.
                   MOVE BF TO A.
                   MOVE F TO E.
                   MOVE S1 TO F.
                   MOVE F TO S1.
                   MOVE ED TO A.
                   MOVE ED TO E.
                   MOVE ED TO F.
                   MOVE A TO U16.
                   MOVE U16 TO B.
                   MOVE U16 TO W.
                   MOVE U16 TO E.
                   MOVE U16 TO F.
                   MOVE U16 TO S1.
                   MOVE 1.5E2 TO B.
                   STOP RUN.
        """;

    private static (IReadOnlyList<RecordedOperation> Recorded, string Printed) Lower()
    {
        var module = EmitTreeLoweringTests.Lowered(Source, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    /// <summary>The thirty-two MOVEs of the class are statement nodes of the MOVE family, none of them holding a hole or text.</summary>
    [Fact]
    public void EveryMoveOfTheClass_IsOneMoveStatementNode_AndNoOtherMoveIs()
    {
        var (recorded, _) = Lower();
        var nodes = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin != EmitFamily.Termination).ToList();   // the closing STOP RUN is the termination family's (kb/Work PB6893)
        Assert.Equal(32, nodes.Count);
        Assert.All(nodes, o => Assert.Equal(EmitFamily.Move, o.Node!.Origin));
        Assert.All(nodes, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", nodes.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        Assert.DoesNotContain("Line ", dump, StringComparison.Ordinal);
    }

    /// <summary>The printed statements are the receiver's store (§2023:14.9.25.4 GR6d.2; §2023:14.6.8.2 GR4): the sender's unscaled value widened to <c>Int128</c> (a literal
    /// past 18 digits parsed as one), its scale and the receiver's profile, narrowed back to a <c>long</c> or <c>ulong</c> carrier and left as it is for an <c>Int128</c> one;
    /// a fill that sends a number stores its repeated digits
    /// (§2023:14.9.25.4 GR6d.3.b); an alphanumeric sender is its characters read as an unsigned integer (GR6d.3, checked by GR6d.1, kb/Work PB6886); a floating-point
    /// item of the receiver's own usage is copied on its carrier without change (GR6c); a floating-point receiver takes a fixed-point sender's algebraic value (GR6d.4), a
    /// binary64 one correctly rounded (an integer converted by C#, an <c>Int128</c> one by its explicit operator), a binary32 one in one rounding and checked; a numeric-edited receiver takes the sender's value edited by
    /// its mask (GR6, §2023:14.6.8.2 GR5); a floating-point sender of another usage gives its value (GR6d.2), checked for a standard floating-point usage (§2023:14.6.13.2 GR3),
    /// landed at a fixed-point or edited receiver's scale with truncation (§2023:14.6.8.2 GR4) and stored into a floating-point receiver as it is, a binary32 one checked
    /// (GR6d.4.a); a numeric-edited sender gives the value de-editing establishes (GR6d.1); an unsigned 16-byte binary item's <c>UInt128</c> is stored through
    /// <c>CobolNum.StoreU</c>, landed at an edited receiver's scale through <c>CobolNum.RescaleStoreCapU</c>, converted to binary64 by its explicit operator or to binary32
    /// through <c>CobolNum.Widen</c>, and a receiver of that kind takes the store's <c>Int128</c> through <c>Int128</c>'s explicit operator to <c>UInt128</c> (kb/Work PB6886);
    /// a floating-point literal is its exact decimal value (§2023:8.3.3.3.3 GR5) stored through <c>CobolNum.Store</c>'s decimal overload;
    /// two run-time identifications keep GR1's order through a local.</summary>
    [Fact]
    public void TheConvertedMoves_PrintAsTheReceiversStore()
    {
        var (_, printed) = Lower();
        string[] expected =
        [
            "B = (long)(CobolNum.Store((Int128)(A), 2, _P_",
            "A = (long)(CobolNum.Store((Int128)(123456L), 3, _P_",
            "W = CobolNum.Store((Int128)(A), 2, _P_",
            "A = (long)(CobolNum.Store(W, 4, _P_",
            "B = (long)(CobolNum.Store((Int128)(0L), 0, _P_",
            "C = (long)(CobolNum.Store((Int128)(5555L), 0, _P_",
            "long __sending = (long)(CobolNum.Store((Int128)(CobolTable.At(T.TE, CobolPosition<PositionUse.Subscript>.Read(I, _P_",
            "W = CobolNum.Store(Int128.Parse(\"12345678901234567890\"), 0, _P_",   // a member of a primitive is declared by the primitive (kb/Work PB6906)
            "U = (ulong)(CobolNum.Store((Int128)(A), 2, _P_",
            "B = (long)(CobolNum.Store((Int128)(U), 0, _P_",
            "B = (long)(CobolNum.Store(CobolNum.FromAlphanumericSending(X), 0, _P_",
            "F2 = F;",
            "E = CobolEdit.Format((Int128)(A), 2, \"ZZ9.99\");",
            "F = (double)(CobolFloat.ScaledToDouble((Int128)(A), 2));",
            "S1 = CobolFloat.StoreScaledSingleChecked(CobolFloat.ScaledToSingle((Int128)(A), 2));",
            "F = (double)((double)(B));",
            "F = (double)((double)(WI));",   // an Int128 integer through Int128's explicit operator to double
            "B = (long)(CobolNum.Store(CobolFloat.ToScaledUnchecked((double)(F), 0, CobolRounding.Truncation), 0, _P_",
            "A = (long)(CobolNum.Store(CobolFloat.ToScaledUnchecked(CobolFloat.Sending((double)(BF)), 2, CobolRounding.Truncation), 2, _P_",
            "E = CobolEdit.Format(CobolFloat.ToScaledUnchecked((double)(F), 2, CobolRounding.Truncation), 2, \"ZZ9.99\");",
            "F = (double)((double)(S1));",
            "S1 = CobolFloat.StoreSingleChecked((double)(F));",
            "A = (long)(CobolNum.Store(CobolEdit.DeEdit(ED, \"-ZZ9.99\"), 2, _P_",
            "E = CobolEdit.Format(CobolEdit.DeEdit(ED, \"-ZZ9.99\"), 2, \"ZZ9.99\");",
            "F = (double)(CobolFloat.ScaledToDouble(CobolEdit.DeEdit(ED, \"-ZZ9.99\"), 2));",
            "U16 = (UInt128)(CobolNum.Store((Int128)(A), 2, _P_",
            "B = (long)(CobolNum.StoreU(U16, 0, _P_",
            "W = CobolNum.StoreU(U16, 0, _P_",
            "E = CobolEdit.Format(CobolNum.RescaleStoreCapU(U16, 0, 2, CobolRounding.Truncation), 2, \"ZZ9.99\");",
            "F = (double)((double)(U16));",
            "S1 = CobolFloat.StoreScaledSingleChecked(CobolFloat.ScaledToSingle(CobolNum.Widen(U16), 0));",
            "B = (long)(CobolNum.Store(CobolDec.FromParsed((Int128)(15L), 1, CobolRounding.NearestAwayFromZero), _P_",   // a floating-point literal's exact value
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        // GR1: the sender is identified before the receiver, so the receiver's subscript is read after the sending value
        int local = printed.IndexOf("long __sending = ", StringComparison.Ordinal);
        int store = printed.IndexOf(") = __sending;", StringComparison.Ordinal);
        Assert.True(local >= 0 && store > local, "the receiver is stored after the sending value is evaluated");
    }

    private const string ContainedSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NMOUTER.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 GN PIC 9(4) GLOBAL VALUE 12.
               PROCEDURE DIVISION.
                   CALL "NMINNER".
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NMINNER.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 LN PIC 9(4) VALUE 7.
               PROCEDURE DIVISION.
                   MOVE LN TO GN.
                   GOBACK.
               END PROGRAM NMINNER.
               END PROGRAM NMOUTER.
        """;

    /// <summary>A GLOBAL item of a containing program (§2023:13.18.27.4 GR2) is a receiver of the class: its profile is the container's field, named by the class that declares it
    /// (kb/Work PB6886), so the contained program's MOVE into it is a MOVE statement node with no hole.</summary>
    [Fact]
    public void AMoveIntoAContainersGlobalItem_IsAMoveStatementNode()
    {
        var module = EmitTreeLoweringTests.Lowered(ContainedSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        var move = Assert.Single(moves);
        Assert.True(move.Holes.IsDefaultOrEmpty);
        // the container's static profile, named by its class rooted at the module's namespace inside the contained one (a member of the nested type could hide the class's name, kb/Work PB6902)
        Assert.Contains($"GN = (long)(CobolNum.Store((Int128)(LN), 0, global::{module.Declaration.Namespace}._PRG_NMOUTER._P_", CSharpPrinter.Print(module), StringComparison.Ordinal);
    }

    private const string DecimalSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NMDEC.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   DECIMAL-POINT IS COMMA.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 FE PIC +9,99E+99 VALUE "+1,25E+02".
               01 FZ PIC +9,99E+99 BLANK WHEN ZERO.
               01 A PIC S9(4)V99.
               01 W PIC S9(22)V9(4).
               01 E PIC ZZZ9,99-.
               01 F2 COMP-2.
               01 F1 COMP-1.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE FE TO A.
                   MOVE FZ TO E.
                   MOVE FE TO F2.
                   MOVE FE TO F1.
                   MOVE -2,5E-1 TO E.
                   MOVE 1234567890123456789012,5E0 TO W.
                   MOVE 3,25E+3 TO F1.
                   STOP RUN.
        """;

    /// <summary>⛔ A sender whose value is a standard decimal item is its exact value (kb/Work PB6886): a floating-point edited sender de-edited (§2023:14.9.25.4 GR6d.1,
    /// <c>CobolEdit.DeEditFloat</c> with its DECIMAL-POINT IS COMMA and BLANK WHEN ZERO as constants) and a floating-point literal (§2023:8.3.3.3.3 GR5,
    /// <c>CobolDec.FromParsed</c> of its significand and power of ten, one past 18 digits parsed as an <c>Int128</c>). A fixed-point receiver stores it through
    /// <c>CobolNum.Store</c>'s decimal overload, a mask-edited one edits it landed at its scale with truncation (§2023:14.6.8.2 GR4), and a floating-point one takes it
    /// whole through <c>CobolFloat.StoreChecked</c> (§2023:14.9.25.4 GR6d.4.a). Each is a Move statement node with no hole.</summary>
    [Fact]
    public void ADecimalSender_IsItsExactValue_AsMoveStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(DecimalSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(7, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string[] expected =
        [
            "A = (long)(CobolNum.Store(CobolEdit.DeEditFloat(FE, \"+9,99E+99\", true), _P_",
            "E = CobolEdit.Format(CobolEdit.DeEditFloat(FZ, \"+9,99E+99\", true, null, true).ToUnscaled(2, CobolRounding.Truncation), 2, \"ZZZ9,99-\", false, '$', true);",
            "F2 = (double)(CobolFloat.StoreChecked(CobolEdit.DeEditFloat(FE, \"+9,99E+99\", true), false));",
            "F1 = (float)(CobolFloat.StoreChecked(CobolEdit.DeEditFloat(FE, \"+9,99E+99\", true), true));",
            "E = CobolEdit.Format(CobolDec.FromParsed((Int128)(-25L), -2, CobolRounding.NearestAwayFromZero).ToUnscaled(2, CobolRounding.Truncation), 2, \"ZZZ9,99-\", false, '$', true);",
            "W = CobolNum.Store(CobolDec.FromParsed(Int128.Parse(\"12345678901234567890125\"), -1, CobolRounding.NearestAwayFromZero), _P_",
            "F1 = (float)(CobolFloat.StoreChecked(CobolDec.FromParsed((Int128)(325L), 1, CobolRounding.NearestAwayFromZero), true));",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string EditedSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NMEDIT.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   CURRENCY SIGN IS "EUR " WITH PICTURE SYMBOL "U"
                   DECIMAL-POINT IS COMMA.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC 9(4)V99 VALUE 1234,5.
               01 M PIC U.UU9,99.
               01 Z PIC ZZ9 BLANK WHEN ZERO.
               01 FE PIC +9,99E+99.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE A TO M.
                   MOVE 0 TO Z.
                   MOVE A TO FE.
                   STOP RUN.
        """;

    /// <summary>⛔ A numeric-edited receiver edited by its fixed-point mask (§2023:14.9.25.4 GR6; §2023:14.6.8.2 GR5) is a Move statement node whose <c>CobolEdit.Format</c> call
    /// carries the receiver's editing configuration as typed constants: its currency string (§2023:12.3.7.4 GR13), DECIMAL-POINT IS COMMA (GR14) and BLANK WHEN ZERO
    /// (§2023:13.18.8.4 GR1); the currency symbol is the parameter's default. A floating-point edited receiver (<c>CobolEdit.FormatFloatStore</c>) keeps its text (kb/Work
    /// PB6886).</summary>
    [Fact]
    public void AMaskEditedReceiver_IsAMoveStatementNode_WithItsEditingConfiguration()
    {
        var module = EmitTreeLoweringTests.Lowered(EditedSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(2, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        Assert.Contains("M = CobolEdit.Format((Int128)(A), 2, \"$.$$9,99\", false, '$', true, null, \"EUR \");", printed, StringComparison.Ordinal);
        Assert.Contains("Z = CobolEdit.Format((Int128)(0L), 0, \"ZZ9\", true);", printed, StringComparison.Ordinal);
        Assert.Contains(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.StartsWith("FE = CobolEdit.FormatFloatStore(", StringComparison.Ordinal));
    }

    private const string ImageSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NMIMAGE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 G.
                  05 N1 PIC 9(4) VALUE 3.
                  05 N2 PIC S9(3)V99 VALUE -12.34.
                  05 NU PIC 9(25) COMP-5 VALUE 9.
               01 H PIC X(40).
               01 R1 PIC S9(6)V99.
               01 R2 PIC 9(25) COMP-5.
               01 R3 PIC ZZZ9.99-.
               01 R4 COMP-2.
               01 R5 COMP-1.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE G TO H.
                   MOVE N1 TO R1.
                   MOVE NU TO R2.
                   MOVE N2 TO R3.
                   MOVE N2 TO R4.
                   MOVE N1 TO R5.
                   STOP RUN.
        """;

    /// <summary>⛔ A fixed-point sender stored as its character image (a leaf under a group the program uses as a whole, §2023:14.9.25.4 GR4) is its image decoded through its
    /// own profile, the checked sending read §2023:14.6.13.2 GR2 asks of a MOVE (<c>CobolNum.ParseImageSending</c>, an unsigned 16-byte item's
    /// <c>ParseImageU128Sending</c>), and every receiver of the class takes it as it takes a native sender's value: the store, the edit and both floating-point
    /// conversions are Move statement nodes with no hole (kb/Work PB6886).</summary>
    [Fact]
    public void AnImageStoredSender_IsItsDecodedImage_AsMoveStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(ImageSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        Assert.DoesNotContain(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.Contains("ParseImage", StringComparison.Ordinal));
        string[] expected =
        [
            "R1 = (long)(CobolNum.Store(CobolNum.ParseImageSending(G.N1, _P_",
            "R2 = (UInt128)(CobolNum.StoreU(CobolNum.ParseImageU128Sending(G.NU, _P_",
            "R3 = CobolEdit.Format(CobolNum.ParseImageSending(G.N2, _P_",
            "R4 = (double)(CobolFloat.ScaledToDouble(CobolNum.ParseImageSending(G.N2, _P_",
            "R5 = CobolFloat.StoreScaledSingleChecked(CobolFloat.ScaledToSingle(CobolNum.ParseImageSending(G.N1, _P_",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }
}
