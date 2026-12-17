// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE GROUP MOVE AND THE ANCHORS OF MOVE CORRESPONDING ARE EMIT-TREE NODES (kb/Work PB6873). A MOVE into a group, or from a group into an elementary item whose
/// storage is its characters, is one recorded statement node of family <see cref="EmitFamily.Move"/> with no hole and no text of its own, and prints as §2023:14.9.25.4
/// GR4's unconverted transfer: the sending storage image fitted to the receiver's width (<c>CobolString.Store</c>) and distributed by the receiving struct's
/// <c>FromImage</c>, or stored as the elementary receiver's characters. A MOVE CORRESPONDING's group operands are <c>ref</c> locals declared as nodes (§2023:14.7.6 GR6), so
/// its pairs build as the elementary MOVEs they are (§2023:14.9.25.4 GR11). The Roslyn IL of every program of the oracle is unchanged by the conversion (the oracle's
/// <c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class GroupMoveTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GMOVE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 G1.
                  05 A PIC X(3).
                  05 B PIC 9(3).
               01 G2.
                  05 C PIC X(4).
                  05 D PIC 9(2).
               01 G3.
                  05 A PIC X(3).
                  05 B PIC X(3).
               01 GT.
                  05 GE OCCURS 3.
                     10 GA PIC X(2).
                     10 GB PIC X(2).
               01 X PIC X(5).
               01 J PIC X(9) JUSTIFIED RIGHT.
               01 N PIC 9(4) COMP.
               01 M PIC 9(4) COMP.
               01 I PIC 9 VALUE 2.
               01 K PIC 9 VALUE 1.
               01 NI PIC N(3).
               01 BI PIC 1(8) USAGE BIT.
               01 BD PIC 1(4).
               01 OG.
                  05 OC PIC 9 VALUE 2.
                  05 OE PIC X OCCURS 1 TO 3 DEPENDING ON OC.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE G1 TO G2.
                   MOVE SPACES TO G1.
                   MOVE ALL "AB" TO G2.
                   MOVE "HELLO" TO G1.
                   MOVE X TO G1.
                   MOVE M TO G1.
                   MOVE -123 TO G1.
                   MOVE G1 TO X.
                   MOVE G1 TO J.
                   MOVE GE(I) TO GE(K).
                   MOVE CORRESPONDING G1 TO G3.
                   MOVE G1 TO N.
                   MOVE NI TO G1.
                   MOVE BI TO G1.
                   MOVE N"AB" TO G1.
                   MOVE G1 TO NI.
                   MOVE G1 TO BI.
                   MOVE G1 TO BD.
                   MOVE OG TO X.
                   STOP RUN.
        """;

    private static (IReadOnlyList<RecordedOperation> Recorded, string Printed) Lower()
    {
        var module = EmitTreeLoweringTests.Lowered(Source, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    /// <summary>The eighteen group MOVEs of the class (an occurs-depending sender, national, usage-bit and boolean operands and a numeric receiver among them), the two anchors
    /// of the MOVE CORRESPONDING and its alphanumeric pair are statement nodes of the MOVE family, none holding a hole or text; the CORRESPONDING pair of a numeric sender
    /// (an alphanumeric receiver of a numeric item is PB6886's text) stays a line of text.</summary>
    [Fact]
    public void EveryMoveOfTheClass_IsOneMoveStatementNode_AndNoOtherMoveIs()
    {
        var (recorded, _) = Lower();
        var nodes = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin != EmitFamily.Termination).ToList();   // the closing STOP RUN is the termination family's (kb/Work PB6893)
        Assert.Equal(21, nodes.Count);
        Assert.All(nodes, o => Assert.Equal(EmitFamily.Move, o.Node!.Origin));
        Assert.All(nodes, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", nodes.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        Assert.DoesNotContain("Line ", dump, StringComparison.Ordinal);
    }

    /// <summary>The printed statements are GR4's transfer (§2023:14.9.25.4 GR4): the sending image (a group's <c>AsImage()</c>, an item's characters or its native bytes, a
    /// numeric literal's digits, D-B4) fitted to the receiver and taken by its <c>FromImage</c>; a figurative or <c>ALL literal</c> fills the whole width (§2023:8.3.3.6.4 GR2);
    /// a JUSTIFIED receiver is fitted on the right (§2023:13.18.32.4 GR2); two run-time identifications keep GR1's order through a local; the CORRESPONDING operands are
    /// <c>ref</c> locals. A national sender is its UTF-16BE pairs and a usage-bit sender its packed bits (D-N1; §2023:8.5.1.6.3), and an elementary receiver decodes its
    /// characters from the fitted area by its usage (a boolean one's made boolean positions, D-B5). An occurs-depending sender sends its current extent (§2023:13.18.38.4 GR8).</summary>
    [Fact]
    public void TheConvertedMoves_PrintAsTheTransfer()
    {
        var (_, printed) = Lower();
        string[] expected =
        [
            "G2.FromImage(CobolString.Store(G1.AsImage(), 6));",
            "G1.FromImage(new string(' ', 6));",
            "G2.FromImage(\"ABABAB\");",
            "G1.FromImage(CobolString.Store(\"HELLO\", 6));",
            "G1.FromImage(CobolString.Store(X, 6));",
            "G1.FromImage(CobolString.Store(CobolNum.FormatImage((Int128)(M), _P_",
            "G1.FromImage(CobolString.Store(\"123\", 6));",
            "X = CobolString.Store(G1.AsImage(), 5);",
            "J = CobolString.Store(G1.AsImage(), 9, true);",
            "string __sending = CobolString.Store(CobolTable.At(GT.GE, ",
            "ref _T_0 __corr0s = ref G1;",
            "__corr0t.A = CobolString.Store(__corr0s.A, 3);",
            "G1.FromImage(CobolString.Store(NationalImage.Bytes(NI), 6));",
            "G1.FromImage(CobolString.Store(CobolBits.Pack(BI, 8), 6));",
            "G1.FromImage(CobolString.Store(NationalImage.Bytes(\"AB\"), 6));",
            "NI = NationalImage.ReadWindow(CobolString.Store(G1.AsImage(), 6), 0, 3);",
            "BI = CobolBits.Unpack(CobolString.Store(G1.AsImage(), 1), 8);",
            "BD = CobolBool.FromCharacters(CobolString.Store(G1.AsImage(), 4));",
            "X = CobolString.Store(OG.AsImage().Substring(0, CobolTable.OdoExtentChars(CobolPosition<PositionUse.Subscript>.Read(OG.OC, _P_",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        // GR1: the sender is identified before the receiver, so the receiver's subscript is read after the sending value
        int local = printed.IndexOf("string __sending = ", StringComparison.Ordinal);
        int store = printed.IndexOf(".FromImage(__sending);", StringComparison.Ordinal);
        Assert.True(local >= 0 && store > local, "the receiver is stored after the sending value is evaluated");
    }

    /// <summary>A group MOVE into a numeric item is its storage-area store as a node (kb/Work PB6894; §2023:14.9.25.4 GR4: "there is no conversion of data from one form of
    /// internal representation to another"): this receiver of a group is stored as its image, so it takes the image fitted to its bytes as it is.</summary>
    [Fact]
    public void AGroupMoveIntoANumericItem_IsItsImageStore()
    {
        var (recorded, printed) = Lower();
        Assert.DoesNotContain(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.StartsWith("N = ", StringComparison.Ordinal));
        Assert.Contains("N = CobolString.Store(G1.AsImage(), 2);", printed, StringComparison.Ordinal);
    }

    private const string RunTimeWidthSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GMRUNW.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 G1.
                  05 A PIC X(3).
                  05 B PIC X(3).
               01 DA PIC X DYNAMIC LENGTH.
               01 DN PIC N DYNAMIC LENGTH.
               01 NI PIC N(6).
               01 BI PIC 1(16) USAGE BIT.
               01 L PIC 9 VALUE 2.
               01 NA PIC N(4).
               01 NG GROUP-USAGE NATIONAL.
                  05 N1 PIC N(3).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE G1 TO DA.
                   MOVE G1 TO DN.
                   MOVE G1 TO NI(2:3).
                   MOVE G1 TO NI(L:).
                   MOVE G1 TO BI(L:8).
                   MOVE G1 TO DN(2:).
                   MOVE "XY" TO DA.
                   MOVE NI TO DN.
                   MOVE "XY" TO G1(2:2).
                   MOVE N"Q" TO NG(2:1).
                   CALL "GMRUNWIN" USING NA.
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GMRUNWIN.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 G2.
                  05 C PIC X(4).
               LINKAGE SECTION.
               01 AL PIC N ANY LENGTH.
               PROCEDURE DIVISION USING AL.
                   MOVE G2 TO AL.
                   MOVE SPACE TO AL.
                   MOVE C TO AL.
                   GOBACK.
               END PROGRAM GMRUNWIN.
               END PROGRAM GMRUNW.
        """;

    /// <summary>⛔ A group MOVE into a receiver whose width is a run-time value is one Move statement node (kb/Work PB6894, PB6878): a dynamic-length receiver takes the
    /// sending image whole as its new content (§2023:8.5.1.10.4: "the new value becomes the content of the item"), a national one decoding its pairs from it; a national or
    /// usage-bit slice decodes its positions from the image fitted to the bytes its run-time length occupies (§2023:14.9.25.4 GR4: "there is no conversion of data from one
    /// form of internal representation to another"; §2023:8.4.3.3.4 GR6: "an elementary data item without the JUSTIFIED clause"), an omitted length running to the end of
    /// identifier-1 (§2023:8.4.3.3.4 GR5c); and an ANY LENGTH receiver is fitted to its carrier's current length (§2023:13.18.2.4 GR1b). The elementary MOVEs into the same
    /// receivers are nodes too: the sending characters become a dynamic-length item's whole content, and an ANY LENGTH item is filled or fitted at its carrier's length; and
    /// so is a store into a slice of a group's image or of a national group's positions.</summary>
    [Fact]
    public void TheRunTimeWidthReceivers_AreMoveStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(RunTimeWidthSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(13, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", moves.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        Assert.DoesNotContain("Line ", dump, StringComparison.Ordinal);
        string printed = CSharpPrinter.Print(module);
        string[] expected =
        [
            "DA = CobolDynString.Store(G1.AsImage(), ",
            "DN = CobolDynString.Store(NationalImage.FromStorage(G1.AsImage()), ",
            // NI(2:3): three national positions, six bytes, decoded from the fitted area
            "NationalImage.ReadWindow(CobolString.Store(G1.AsImage(), global::System.Math.Max(0, 3) * 2), 0, global::System.Math.Max(0, 3))",
            // NI(L:): the positions from L to the end of NI's six
            "global::System.Math.Max(0L, (((long)(6)) - ((long)(CobolPosition<PositionUse.RefMod>.Read(L, _P_",
            // BI(L:8): eight bit positions, one byte
            "CobolBits.Unpack(CobolString.Store(G1.AsImage(), (global::System.Math.Max(0, 8) + 7) / 8), global::System.Math.Max(0, 8))",
            // DN(2:): a dynamic-length item's positions are its current length (§2023:8.5.1.10.4)
            "global::System.Math.Max(0L, (((long)(DN.Length)) - ((long)(2))) + ((long)(1)))",
            // AL: the carrier's current length in national positions, two bytes each
            ".Value = NationalImage.ReadWindow(CobolString.Store(G2.AsImage(), __lnk",
            "DA = CobolDynString.Store(\"XY\", ",
            "DN = CobolDynString.Store(NI, ",
            ".Value = new string(' ', __lnk",
            ".Value = CobolString.Store(G2.C, __lnk",
            // a slice of a group's image, and of a national group's positions, spliced and distributed back (§2023:8.4.3.3.3 SR1; §2023:8.4.3.3.4 GR5a)
            "G1.FromImage(CobolString.SpliceInto(G1.AsImage(), ",
            "NG.FromNat(CobolString.SpliceInto(NG.AsNat(), ",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string DeferredSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GMDEFER.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 G.
                  05 A PIC X(3) VALUE "1X3".
                  05 B PIC X(2) VALUE "OK".
               01 H.
                  05 A PIC 9(3).
                  05 B PIC X(2).
               PROCEDURE DIVISION.
               MAIN-PARA.
               >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
                   MOVE CORRESPONDING G TO H.
                   STOP RUN.
        """;

    /// <summary>⛔ Under EC-DATA-INCOMPATIBLE checking, MOVE CORRESPONDING's implied MOVEs run inside the §2023:14.7.6 GR6 deferral region ("the EC-DATA-INCOMPATIBLE exception
    /// condition is set to exist after all of the implied statements are completed"), and the region is Move statement nodes (kb/Work PB6894): the latching local, the region's
    /// begin, a <c>try</c> whose body is the pairs' own nodes and whose <c>finally</c> leaves the region, and the one raise after it.</summary>
    [Fact]
    public void TheDeferralRegionOfMoveCorresponding_IsMoveStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(DeferredSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        // the statement's own checking scope (ExceptionMachinery's try/finally) holds the region's try: one statement node whose tree names the region's end
        var region = Assert.Single(recorded, o => o.Kind == RecordedKind.Statement && o.Node is Try { Origin: EmitFamily.ExceptionMachinery } scope
            && EmitTreeDump.Dump(scope).Contains("DataIncompatibleDeferEnd", StringComparison.Ordinal));
        string dump = EmitTreeDump.Dump(region.Node!);
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        string printed = CSharpPrinter.Print(module);
        int begin = printed.IndexOf("ExceptionState.DataIncompatibleDeferBegin();", StringComparison.Ordinal);
        int pair = printed.IndexOf("__corr0t.A = (long)(CobolNum.Store(CobolNum.FromAlphanumericSending(__corr0s.A), 0, _P_", StringComparison.Ordinal);
        int end = printed.IndexOf(" = global::WiseOwl.Cobol.Runtime.Exceptions.ExceptionState.DataIncompatibleDeferEnd();", StringComparison.Ordinal);
        int raise = printed.IndexOf("ExceptionState.DataIncompatibleError(__corrInc", StringComparison.Ordinal);
        Assert.True(begin >= 0 && pair > begin && end > pair && raise > end, "the region begins, the pairs run, the finally leaves it, then the latched detail is raised");
    }

    private const string ZeroLengthSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GMZERO.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 N PIC 9 VALUE 0.
               01 ZG.
                  05 ZE PIC X OCCURS 0 TO 5 DEPENDING ON N.
               01 D PIC X DYNAMIC LENGTH.
               01 R PIC X(4).
               01 Q PIC 9(4).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE ZG TO R.
                   MOVE D TO R.
                   MOVE D TO Q.
                   STOP RUN.
        """;

    /// <summary>⛔ §2023:14.9.25.4 GR1's zero-length-item route is one <c>If</c> statement node of the MOVE family (kb/Work PB6894) when its length and both stores build: "If
    /// identifier-1 is a zero-length item, it is as if literal-1 were specified as a zero-length literal", so a zero current length stores GR2's SPACE and any other stores the
    /// statement's own move. The occurs-depending group's length is its sending value's (§2023:13.18.38.4 GR8: only the part of the table area data-name-1 specifies), the
    /// dynamic-length item's its string's (§2023:8.5.1.10.4). The route into a numeric item, which its zero arm's SPACE makes an item stored as its image, stores GR2's SPACE
    /// as that image and the move's value encoded through its profile (kb/Work PB6886).</summary>
    [Fact]
    public void TheZeroLengthItemRoute_IsOneIfNodeOfTheMoveFamily()
    {
        var module = EmitTreeLoweringTests.Lowered(ZeroLengthSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        var routes = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node is If).ToList();
        Assert.Equal(3, routes.Count);
        Assert.All(routes, o => Assert.Equal(EmitFamily.Move, o.Node!.Origin));
        Assert.All(routes, o => Assert.DoesNotContain("Unconverted", EmitTreeDump.Dump(o.Node!), StringComparison.Ordinal));
        Assert.DoesNotContain(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.StartsWith("if (", StringComparison.Ordinal));
        string printed = CSharpPrinter.Print(module);
        string[] expected =
        [
            "if (ZG.AsImage().Substring(0, CobolTable.OdoExtentChars(CobolPosition<PositionUse.Subscript>.Read(N, _P_",
            "if (D.Length == 0)",
            "R = new string(' ', 4);",
            "R = CobolString.Store(ZG.AsImage().Substring(0, CobolTable.OdoExtentChars(",
            "R = CobolString.Store(D, 4);",
            "Q = new string(' ', 4);",
            "Q = CobolNum.FormatImage((Int128)((long)(CobolNum.Store(CobolNum.FromAlphanumericSending(D), 0, _P_",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    /// <summary>The loud statement of a Tier-C island has one node form, which prints as its text form does (<c>NotImplemented.Run(feature);</c>, DESIGN §1.4).</summary>
    [Fact]
    public void TheLoudStatementNode_PrintsAsItsText()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var loud = WiseOwl.Cobol.Lowering.Emit.EmitText.LoudStmt(b, "MOVE to group 'G' with \"x\"");
        Assert.Equal(EmitFamily.Move, loud.Origin);
        Assert.Equal(WiseOwl.Cobol.Lowering.Emit.EmitText.LoudStmt("MOVE to group 'G' with \"x\""),
            WiseOwl.Cobol.Backend.CSharp.Printing.CSharpExprPrinter.OutsideAnyType.Print(loud.Expr) + ";");
    }

    /// <summary>The members a converted node calls on a record struct (<c>RecordStructMembers</c>) are the ones the struct's text declares, by name, parameters and result.</summary>
    [Fact]
    public void TheRecordStructDeclaresTheMembersTheTreeNames()
    {
        var (_, printed) = Lower();
        Assert.Contains("public readonly string AsImage()", printed, StringComparison.Ordinal);
        Assert.Contains("public void FromImage(string __s)", printed, StringComparison.Ordinal);
    }

    private const string FloatSenderSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GMFLOAT.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 F2 COMP-2 VALUE 2.5.
               01 F1 COMP-1 VALUE 1.5.
               01 UW PIC 9(25) COMP-5 VALUE 77.
               01 G.
                  05 GA PIC X(8).
                  05 GB PIC X(8).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE F2 TO G.
                   MOVE F1 TO G.
                   MOVE UW TO G.
                   STOP RUN.
        """;

    /// <summary>⛔ A floating-point or unsigned 16-byte binary sender of a group MOVE is its storage image (§2023:14.9.25.4 GR4: no conversion of representation), the IEEE
    /// interchange bytes of a binary64 or binary32 item (§2023:13.18.60.4 GR15) or the radix-2 bytes of a 16-byte one, as a Move statement node with no hole (kb/Work PB6886).</summary>
    [Fact]
    public void AFloatingPointSender_OfAGroupMove_IsItsStorageImage()
    {
        var module = EmitTreeLoweringTests.Lowered(FloatSenderSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(3, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string[] expected =
        [
            "G.FromImage(CobolString.Store(CobolNum.FormatImageFloat(F2, _P_",
            "G.FromImage(CobolString.Store(CobolNum.FormatImageSingle((float)(F1), _P_",
            "G.FromImage(CobolString.Store(CobolNum.FormatImage(UW, _P_",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string VariableLengthSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GMVAR.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 N  PIC 9(2) VALUE 2.
               01 D1.
                  05 DA PIC X(3).
                  05 DD PIC X DYNAMIC LENGTH.
                  05 DB PIC X(2).
               01 D2.
                  05 EA PIC X(3).
                  05 ED PIC X DYNAMIC LENGTH.
                  05 EB PIC X(2).
               01 D3.
                  05 FA PIC X(3).
                  05 FDX PIC X DYNAMIC LENGTH LIMIT 10.
               01 FG.
                  05 FGT PIC X(3) OCCURS 3.
               01 DO1.
                  05 DO-D PIC X DYNAMIC LENGTH.
                  05 DO-T PIC X(2) OCCURS 1 TO 4 DEPENDING ON N.
               01 DO2.
                  05 DO2-D PIC X DYNAMIC LENGTH.
                  05 DO2-T PIC X(2) OCCURS 1 TO 4 DEPENDING ON N.
               01 DT1.
                  05 DT-E PIC X(3) OCCURS DYNAMIC CAPACITY IN DT-C.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE D1 TO D2.
                   MOVE D1 TO D3.
                   MOVE FG TO DT1.
                   MOVE DT1 TO FG.
                   MOVE DO1 TO DO2.
                   STOP RUN.
        """;

    /// <summary>⛔ §2023:14.9.25.4 GR9's move between groups one or both of which is variable-length is one Move statement node (kb/Work PB6894): the receiver's
    /// <c>FromVarImage</c> of the sender's §2023:8.5.1.12 carrier, reshaped when the two shapes differ (§2023:8.5.1.12.3); a fixed-length sender is its image with no components
    /// and a fixed-length receiver takes the carrier's fixed run; an occurs-depending operand whose data-name-1 lies outside it passes its current count both ways
    /// (§2023:13.18.38.4 GR8a), the sender evaluated first (GR1).</summary>
    [Fact]
    public void AVariableLengthGroupMove_IsAMoveStatementNode()
    {
        var module = EmitTreeLoweringTests.Lowered(VariableLengthSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(5, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string[] expected =
        [
            "D2.FromVarImage(D1.AsVarImage(true));",
            "D3.FromVarImage(VarGroupConversion.Reshape(D1.AsVarImage(true), __GroupAtoms.",
            "DT1.FromVarImage(VarGroupConversion.Reshape(new CobolVarGroup(FG.AsImage(), global::System.Array.Empty<VarComponent>()), __GroupAtoms.",
            "FG.FromImage(CobolString.Store(VarGroupConversion.Reshape(DT1.AsVarImage(true), __GroupAtoms.",
            "CobolVarGroup __sending = DO1.AsVarImage(CobolTable.OdoExtent(CobolPosition<PositionUse.Subscript>.Read(N, _P_",
            "DO2.FromVarImage(__sending, false, CobolTable.OdoExtent(CobolPosition<PositionUse.Subscript>.Read(N, _P_",
            "public readonly CobolVarGroup AsVarImage(bool __agree = false, bool __byReference = false)",
            "public void FromVarImage(CobolVarGroup __v, bool __storage = false, int __odo = 2147483647)",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string OccursDependingSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. GMODO.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 N  PIC 9(2) VALUE 3.
               01 V1.
                  05 VC PIC 9(2) VALUE 3.
                  05 VT PIC X(2) OCCURS 1 TO 5 DEPENDING ON VC.
               01 V3.
                  05 VT3 PIC X(2) OCCURS 1 TO 5 DEPENDING ON N.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE "ABCDEFGHIJ" TO V1.
                   MOVE "ABCDEFGHIJ" TO V3.
                   STOP RUN.
        """;

    /// <summary>An occurs-depending group receiving a group MOVE is a Move statement node (kb/Work PB6894): with data-name-1 inside it takes the image at its maximum length,
    /// and with data-name-1 outside only the part of its table area data-name-1 names, spliced over its image (§2023:13.18.38.4 GR8a and GR8b).</summary>
    [Fact]
    public void AnOccursDependingReceiver_IsAMoveStatementNode()
    {
        var module = EmitTreeLoweringTests.Lowered(OccursDependingSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(2, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        Assert.Contains("V1.FromImage(CobolString.Store(\"ABCDEFGHIJ\", 12));", printed, StringComparison.Ordinal);
        Assert.Contains("V3.FromImage(CobolString.WindowInto(V3.AsImage(), 1, CobolTable.OdoExtentChars(CobolPosition<PositionUse.Subscript>.Read(N, _P_", printed, StringComparison.Ordinal);
    }
}
