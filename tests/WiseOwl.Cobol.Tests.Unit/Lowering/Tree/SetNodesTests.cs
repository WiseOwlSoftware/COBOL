// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE SET STATEMENT IS EMIT-TREE NODES WHERE ITS OPERANDS HAVE A TREE (kb/Work PB6874; the plan's P1a-4). An index-name or index-data-item SET with an integer-literal,
/// index-name, index-data-item or fixed-point numeric-item amount, an external-switch SET, and a pointer copy are recorded statement nodes with no hole and no text of their own: the amount is
/// landed ONCE through <c>CobolIndex.TryAmount</c> (§2023:14.9.39.4 GR2a.1 and GR3: a value that is not an integer, or lies outside the implementor range, is the unsuccessful
/// statement with every receiver unchanged), and every receiver is stored inside the landing's success leg; a numeric receiver of Format 1 takes the occurrence number through
/// the MOVE's store (GR2c). A SET whose amount is an arithmetic expression keeps the text <c>SetEmitter</c> writes, so one program shows both arms. The Roslyn IL of every program of the oracle is unchanged by the conversion
/// (the oracle's <c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class SetNodesTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SNODES.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 T.
                  05 E PIC X OCCURS 5 INDEXED BY IX1 IX2.
               01 IXD USAGE INDEX.
               01 N PIC 9 VALUE 2.
               01 P USAGE POINTER.
               01 Q USAGE POINTER.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   SET IX1 TO 1.
                   SET IX1 IX2 UP BY 2.
                   SET IXD TO IX1.
                   SET IX2 DOWN BY IXD.
                   SET IX1 DOWN BY N.
                   SET IX1 TO N.
                   SET SW1 TO ON.
                   SET P TO NULL.
                   SET Q TO P.
                   SET P UP BY 2.
                   STOP RUN.
        """;

    private static (IReadOnlyList<RecordedOperation> Recorded, string Printed) Lower()
    {
        var module = EmitTreeLoweringTests.Lowered(Source, 2002);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    /// <summary>The converted SETs are statement nodes of the SET family (the pointer copies of the pointer family), none holding a hole or text.</summary>
    [Fact]
    public void EveryConvertedSet_IsStatementNodes_WithNoHoleAndNoText()
    {
        var (recorded, _) = Lower();
        var nodes = recorded.Where(o => o.Kind == RecordedKind.Statement).ToList();
        Assert.Equal(6, nodes.Count(o => o.Node!.Origin == EmitFamily.Set && o.Node is LocalDecl { Local.Name: var name } && name.StartsWith("__amt", StringComparison.Ordinal)));
        Assert.Contains(nodes, o => o.Node!.Origin == EmitFamily.Set && o.Node is ExprStmt);
        Assert.Equal(4, nodes.Count(o => o.Node!.Origin == EmitFamily.PointersAndAllocation));
        Assert.All(nodes, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", nodes.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        Assert.DoesNotContain("Line ", dump, StringComparison.Ordinal);
    }

    /// <summary>The printed statements land the amount once (GR2 a) 1, GR3), then store or augment each receiver inside the success leg; the switch and the pointer copies print as the
    /// calls and assignments every emitter wrote.</summary>
    [Fact]
    public void TheConvertedSets_PrintAsTheLandingAndItsStores()
    {
        var (_, printed) = Lower();
        string[] expected =
        [
            "Int128 __amt0 = (Int128)(1L);",
            "long __set0;",
            "CobolIndex.TryAmount(__amt0, 0, SetAmountRule.IndexTo, \"SET index-name TO\", out __set0)",
            "SetIndexTableRange.AugmentWithinTable(",
            "(Int128)(__set1), false, 5L, \"SET index-name UP BY\")",
            "ExternalSwitches.Set(\"SWITCH-1\", true);",
            "P = ManagedPointer.Null;",
            "Q = P;",
            "Int128 __ptrBy0 = (Int128)(2L);",
            "P = CobolPtr.UpByAmount(P, __ptrBy0, 0, false);",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        // both receivers of the one statement (COBOL-2002: tested against the table's five occurrences, §2002:14.8.35.3 GR3b) are augmented by the one landed value
        Assert.Equal(2, printed.Split("(Int128)(__set1), false, 5L", StringSplitOptions.None).Length - 1);
    }

    /// <summary>An amount that is a fixed-point numeric data item is its value at its picture's scale, widened to the landing's <c>Int128</c> (B2), and landed once like a
    /// literal (§2023:14.9.39.4 GR2a.1; kb/Work PB6874).</summary>
    [Fact]
    public void ASetWithANumericItemAmount_LandsItsValueAsNodes()
    {
        var (_, printed) = Lower();
        Assert.Contains("Int128 __amt4 = (Int128)(N);", printed, StringComparison.Ordinal);
        Assert.Contains("SetAmountRule.IndexBy, \"SET index-name DOWN BY\", out __set4)", printed, StringComparison.Ordinal);
        Assert.Contains("SetAmountRule.IndexTo, \"SET index-name TO\", out __set5)", printed, StringComparison.Ordinal);
    }

    private const string NumericReceiverSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SNUMRCV.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 T.
                  05 E PIC X OCCURS 9 INDEXED BY IX.
               01 TT.
                  05 TN PIC 9(3) OCCURS 5.
               01 K PIC 9 VALUE 2.
               01 N1 PIC 9(4).
               01 NW PIC S9(30).
               01 NB BINARY-DOUBLE UNSIGNED.
               01 NU PIC 9(25) COMP-5.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   SET IX TO 7.
                   SET N1 NW TO IX.
                   SET NB NU TO IX.
                   SET TN (K) TO IX.
                   SET IX UP BY NU.
                   STOP RUN.
        """;

    /// <summary>⛔ A numeric receiver of SET Format 1 "is set to the occurrence number of the table element referenced by index-name-2" (§2023:14.9.39.4 GR2c): the landed
    /// occurrence number is stored through the receiver's PICTURE as the MOVE's store is (<c>NumericMove.Stored</c>: <c>CobolNum.Store</c> at scale 0 through its profile,
    /// narrowed to its <c>long</c>, <c>ulong</c> or <c>UInt128</c> carrier), inside the landing's success leg; a subscripted receiver too. Every SET of the program is Set
    /// statement nodes with no hole and no text; an unsigned 16-byte amount lands through <c>CobolNum.Widen</c>, the unsigned-wide lane's funnel into the landing's
    /// <c>Int128</c> (kb/Work PB6874).</summary>
    [Fact]
    public void ANumericReceiver_TakesTheOccurrenceNumberThroughItsStore()
    {
        var module = EmitTreeLoweringTests.Lowered(NumericReceiverSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var sets = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Set).ToList();
        Assert.Equal(5, sets.Count(o => o.Node is LocalDecl { Local.Name: var name } && name.StartsWith("__amt", StringComparison.Ordinal)));
        Assert.All(sets, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        Assert.DoesNotContain(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.Contains("TryAmount", StringComparison.Ordinal));
        string[] expected =
        [
            "N1 = (long)(CobolNum.Store((Int128)(__set1), 0, _P_",
            "NW = CobolNum.Store((Int128)(__set1), 0, _P_",
            "NB = (ulong)(CobolNum.Store((Int128)(__set2), 0, _P_",
            "NU = (UInt128)(CobolNum.Store((Int128)(__set2), 0, _P_",
            "= (long)(CobolNum.Store((Int128)(__set3), 0, _P_",
            "Int128 __amt4 = CobolNum.Widen(NU);",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string ConditionSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SCONDS.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 X PIC X(3).
                  88 X-B VALUE "BBB" FALSE "CCC".
               01 N PIC 9(3).
                  88 N-SEVEN VALUE 7 8 FALSE 1.
               01 G.
                  88 G-SET VALUE "AB12".
                  05 G1 PIC X(2).
                  05 G2 PIC 9(2).
               01 BG GROUP-USAGE BIT.
                  88 BG-ON VALUE B"11110000".
                  05 B1 PIC 1(4) USAGE BIT.
                  05 B2 PIC 1(4) USAGE BIT.
               01 NG GROUP-USAGE NATIONAL.
                  88 NG-AB VALUE N"AB".
                  05 N1 PIC N.
                  05 N2 PIC N.
               01 T.
                  05 TV PIC X OCCURS 3.
                     88 TV-Y VALUE "Y".
               01 CNT PIC 9 VALUE 2.
               01 OG.
                  88 OG-SET VALUE "ABCD".
                  05 OE PIC X OCCURS 1 TO 4 DEPENDING ON CNT.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   SET X-B TO TRUE.
                   SET X-B TO FALSE N-SEVEN TO TRUE.
                   SET N-SEVEN TO FALSE.
                   SET G-SET TO TRUE.
                   SET BG-ON TO TRUE.
                   SET NG-AB TO TRUE.
                   SET TV-Y (CNT) TO TRUE.
                   SET OG-SET TO TRUE.
                   STOP RUN.
        """;

    /// <summary>⛔ SET condition-name TO TRUE or FALSE (§2023:14.9.39 Format 4) is the VALUE recipe's node stored into the conditional variable (GR6: the first VALUE literal;
    /// GR7: the FALSE literal), "according to the rules for the VALUE clause": an elementary variable by its store, an ordinary group by its image (<c>FromImage</c>), a bit
    /// group by its boolean positions (<c>FromBits</c>, §2023:13.18.29.4 GR1b) and a national group by its national positions (<c>FromNat</c>, GR2b), each a Set statement
    /// node with no hole and no text. The record structs declare the members the nodes call. An occurs-depending group's store splices its current extent
    /// (§2023:13.18.38.4 GR8), a decorator the place tree has no store for, so that SET keeps its text.</summary>
    [Fact]
    public void ASetOfConditionNames_IsTheValueRecipeStoredAsNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(ConditionSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var sets = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Set).ToList();
        Assert.Equal(8, sets.Count);
        Assert.All(sets, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", sets.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        string[] expected =
        [
            "X = CobolString.Store(\"BBB\", 3);",
            "X = CobolString.Store(\"CCC\", 3);",
            "N = 7L;",
            "N = 1L;",
            "G.FromImage(CobolString.Store(\"AB12\", 4));",
            "BG.FromBits(CobolBool.Store(\"11110000\", 8, false));",
            "NG.FromNat(CobolString.Store(\"AB\", 2));",
            "public void FromBits(string __b)",
            "public void FromNat(string __n) =>",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        // the occurs-depending group's GR8 splice keeps the text SetEmitter writes
        Assert.Contains(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.StartsWith("OG.FromImage(", StringComparison.Ordinal));
    }

    private const string SizeSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SSIZE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 D PIC X DYNAMIC LENGTH LIMIT 10 VALUE "ABC".
               01 N PIC 9(2) VALUE 5.
               01 P PIC 9V9 VALUE 2.5.
               01 F COMP-2 VALUE 3.
               01 U PIC 9(25) COMP-5 VALUE 4.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   SET SIZE OF D TO 6.
                   SET SIZE OF D TO N.
                   SET SIZE OF D TO P.
                   SET SIZE OF D TO F.
                   SET SIZE OF D TO U.
                   STOP RUN.
        """;

    /// <summary>⛔ SET SIZE OF a dynamic-length item (§2023:14.9.39 Format 16) with an amount on the scaled lane, a literal or a fixed-point item in its native carrier, is one Set
    /// statement node with no hole: the item takes <c>CobolDynString.SetSize</c> of its current content, the amount's exact unscaled value and scale, and its LIMIT, the runtime
    /// holding GR37 to GR39; an unsigned 16-byte amount takes the <c>UInt128</c> overload. A floating-point amount is the binary64 lane, which keeps its text (kb/Work PB6874).</summary>
    [Fact]
    public void ASetSizeOnTheScaledLane_IsOneSetStatementNode()
    {
        var module = EmitTreeLoweringTests.Lowered(SizeSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var sets = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Set).ToList();
        Assert.Equal(4, sets.Count);
        Assert.All(sets, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string[] expected =
        [
            "D = CobolDynString.SetSize(D, U, 0, 10);",
            "D = CobolDynString.SetSize(D, (Int128)(6L), 0, 10);",
            "D = CobolDynString.SetSize(D, (Int128)(N), 0, 10);",
            "D = CobolDynString.SetSize(D, (Int128)(P), 1, 10);",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        Assert.Contains(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.StartsWith("D = CobolDynString.SetSize(D, (double)(F), 10);", StringComparison.Ordinal));
    }

    private const string ImageAmountSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SIMGAMT.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 G.
                  05 N1 PIC 9(4) VALUE 3.
                  05 N2 PIC S9(3)V9 VALUE -1.
                  05 NU PIC 9(25) COMP-5 VALUE 2.
               01 H PIC X(40).
               01 T.
                  05 E PIC X OCCURS 9 INDEXED BY IX.
               01 P USAGE POINTER.
               01 D PIC X DYNAMIC LENGTH LIMIT 10.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE G TO H.
                   SET IX TO N1.
                   SET IX UP BY NU.
                   SET IX DOWN BY N2.
                   SET P UP BY N1.
                   SET SIZE OF D TO N1.
                   STOP RUN.
        """;

    /// <summary>⛔ An amount that is a fixed-point numeric data item stored as its character image (a leaf under a group the program uses as a whole) is its image decoded
    /// through its own profile, the checked sending read of §2023:14.6.13.2 GR2 (<c>CobolNum.ParseImageSending</c>; an unsigned 16-byte item's <c>ParseImageU128Sending</c>
    /// through <c>CobolNum.Widen</c>), at its picture's scale, landed once as a native item's value is: SET index TO and UP/DOWN BY, a pointer's amount and SET SIZE are Set
    /// statement nodes with no hole (kb/Work PB6874).</summary>
    [Fact]
    public void AnImageStoredAmount_IsItsDecodedImage_AsSetStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(ImageAmountSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var sets = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Set).ToList();
        Assert.All(sets, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        Assert.DoesNotContain(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.Contains("ParseImage", StringComparison.Ordinal));
        string[] expected =
        [
            "Int128 __amt0 = CobolNum.ParseImageSending(G.N1, _P_",
            "Int128 __amt1 = CobolNum.Widen(CobolNum.ParseImageU128Sending(G.NU, _P_",
            "Int128 __amt2 = CobolNum.ParseImageSending(G.N2, _P_",
            "SetAmountRule.IndexBy, \"SET index-name DOWN BY\", out __set2)",
            "D = CobolDynString.SetSize(D, CobolNum.ParseImageSending(G.N1, _P_",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        Assert.Contains("CobolNum.ParseImageSending(G.N1, _P_", printed[printed.IndexOf("__ptrBy", StringComparison.Ordinal)..], StringComparison.Ordinal);
    }

    private const string ContentSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SCONTENT.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 WS-SIGNED PIC S9(4)V99 SIGN IS LEADING SEPARATE.
               01 WS-C3 PIC S9(3)V9 COMP-3.
               01 WS-U PIC 9(3).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   SET CONTENT OF WS-SIGNED TO FARTHEST-FROM-ZERO.
                   SET CONTENT OF WS-C3 WS-U TO NEAREST-TO-ZERO SIGN NEGATIVE.
                   STOP RUN.
        """;

    /// <summary>⛔ SET CONTENT OF a fixed-point numeric item TO FARTHEST-FROM-ZERO or NEAREST-TO-ZERO (§2023:14.9.39 Format 15, GR32 and GR36) stores the value its
    /// description permits through the MOVE the binder built, whose sender is that value held as a literal: the numeric MOVE's nodes store it, one Move statement node per
    /// receiver with no hole and no text (kb/Work PB6874). An unsigned receiver takes the negative extreme's magnitude through the same store.</summary>
    [Fact]
    public void ANumericContentExtreme_IsTheNumericMovesStoreAsNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(ContentSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var moves = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Move).ToList();
        Assert.Equal(3, moves.Count);
        Assert.All(moves, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        Assert.DoesNotContain(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.Contains("CobolNum.Store", StringComparison.Ordinal));
        string[] expected =
        [
            "WS_SIGNED = (long)(CobolNum.Store((Int128)(999999L), 2, _P_",
            "WS_C3 = (long)(CobolNum.Store((Int128)(-1L), 1, _P_",
            "WS_U = (long)(CobolNum.Store((Int128)(-1L), 0, _P_",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string LocatedSource = """
               IDENTIFICATION DIVISION.
               FUNCTION-ID. SLOCF.
               DATA DIVISION.
               LINKAGE SECTION.
               01 L-RES PIC S9(9).
               PROCEDURE DIVISION RETURNING L-RES.
                   MOVE 7 TO L-RES
                   GOBACK.
               END FUNCTION SLOCF.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SLOCATE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   FUNCTION SLOCF.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 W-NAME PIC X(8) VALUE "SLOCATE".
               01 PP1 USAGE PROGRAM-POINTER.
               01 PP2 USAGE PROGRAM-POINTER.
               01 FP1 USAGE FUNCTION-POINTER TO SLOCF.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   SET PP1 PP2 TO ENTRY "SLOCATE".
                   SET PP1 TO ENTRY W-NAME.
                   SET FP1 TO ADDRESS OF FUNCTION SLOCF.
                   STOP RUN.
               END PROGRAM SLOCATE.
        """;

    /// <summary>⛔ SET … TO ENTRY and SET … TO ADDRESS OF FUNCTION with their not-found conditions not checked are pointer-family statement nodes with no hole and no text: the
    /// unit is located once by its literal or by the identifier's content in the edition's spelling (§2023:8.4.3.13.4 GR1, §2023:8.4.3.12.4 GR1), the result stored into
    /// each receiver in order, and a function of a compile-time signature screened first, a mismatch changing no receiver (§2023:14.9.39.4 GR14) (kb/Work PB6874).</summary>
    [Fact]
    public void AUnitLocatedByName_IsPointerStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(LocatedSource, 2014);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var pointers = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.PointersAndAllocation).ToList();
        Assert.NotEmpty(pointers);
        Assert.All(pointers, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        Assert.DoesNotContain(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t
            && (t.Contains("ProgramRegistry.EntryOf", StringComparison.Ordinal) || t.Contains("ProgramRegistry.FunctionAddressOf", StringComparison.Ordinal)));
        string[] expected =
        [
            "string __ppNm0 = \"SLOCATE\";",
            "ProgramRegistry.EntryOf(__ppNm0, out __ppNf0);",
            "PP1 = __ppE0;",
            "PP2 = __ppE0;",
            "string __ppNm1 = ExternalizedNames.FormInEdition(W_NAME, ",
            "ProgramRegistry.FunctionAddressOf(__fpNm2, out __fpNf2);",
            "bool __fpBad2 = !ProgramRegistry.FunctionSignatureMatches(__fpA2, 0);",
            "if (!__fpBad2)",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    private const string ImageReceiverSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. SIMAGE.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT F ASSIGN TO "simage.dat" ORGANIZATION SEQUENTIAL.
               DATA DIVISION.
               FILE SECTION.
               FD F.
               01 FR.
                  05 PK PIC 9(4) COMP-3.
                     88 PK-SEVEN VALUE 7.
                  05 BN PIC S9(4) COMP.
               WORKING-STORAGE SECTION.
               01 G.
                  05 ZD PIC S9(3).
                     88 ZD-FIVE VALUE 5.
               01 T.
                  05 E PIC X OCCURS 10 INDEXED BY IX.
               01 NMG.
                  05 NM1 PIC X(4) VALUE "PROG".
                  05 NM2 PIC X(4) VALUE "XXXX".
               01 NM PIC X(12) VALUE "PROGRAMXYZ  ".
               01 PP USAGE PROGRAM-POINTER.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE "1" TO ZD(1:1).
                   SET IX TO 5.
                   SET PK-SEVEN TO TRUE.
                   SET ZD-FIVE TO TRUE.
                   SET PK TO IX.
                   SET ZD BN TO IX.
                   SET PP TO ENTRY NMG.
                   SET PP TO ENTRY NM(1:7).
                   STOP RUN.
        """;

    /// <summary>⛔ A numeric receiver held as its storage image (a file record's leaf, an item a reference modification stores into) is a SET node: a conditional variable takes the
    /// VALUE recipe's image (§2023:14.9.39.4 GR6), a Format 1 receiver the occurrence number stored through its PICTURE and encoded by its own profile (GR2c), and ENTRY names a
    /// program by a group's value or a slice's characters (§2023:8.4.3.13.4 GR1): Set and pointer statement nodes with no hole and no text (kb/Work PB6874).</summary>
    [Fact]
    public void AnImageHeldReceiver_AndAUnitNamedByAGroupOrASlice_AreSetStatementNodes()
    {
        var module = EmitTreeLoweringTests.Lowered(ImageReceiverSource, 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        string printed = CSharpPrinter.Print(module);
        var sets = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin is EmitFamily.Set or EmitFamily.PointersAndAllocation).ToList();
        Assert.NotEmpty(sets);
        Assert.All(sets, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        Assert.DoesNotContain(recorded, o => o.Kind != RecordedKind.Statement && o.Text is { } t
            && (t.Contains("CobolIndex.TryAmount", StringComparison.Ordinal) || t.Contains("ProgramRegistry.EntryOf", StringComparison.Ordinal)));
        string[] expected =
        [
            "FR.PK = CobolNum.FormatImage(CobolNum.Store((Int128)(__set1), 0, _P_",
            "G.ZD = CobolNum.FormatImage(CobolNum.Store((Int128)(__set2), 0, _P_",
            "FR.BN = CobolNum.FormatImage(CobolNum.Store((Int128)(__set2), 0, _P_",
            "string __ppNm0 = NMG.AsImage();",
            "string __ppNm1 = CobolString.RefMod(NM, (Occurrence)((long)(1)), (Occurrence)((long)(7)));",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }
}
