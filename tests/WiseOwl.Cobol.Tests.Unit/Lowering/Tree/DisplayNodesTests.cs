// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE DISPLAY STATEMENT IS EMIT-TREE NODES (kb/Work PB6892). A DISPLAY whose every operand is a literal, a figurative constant, an elementary item held in its own carrier or an alphanumeric group is
/// one recorded statement node of family <see cref="EmitFamily.Display"/>, with no hole and no text of its own: the display device's write (§2023:14.9.11.4 GR8, §2023:14.9.11.3 SR2; WITH NO ADVANCING,
/// GR9) of the operands' characters concatenated (GR1, GR6), each operand in DISPLAY's GR1 device form. A DISPLAY with an operand of another shape (a numeric function's returned value)
/// keeps the text its emitter writes (kb/Work PB6895), so the same program shows both arms. The Roslyn IL of every program of the oracle is unchanged by the conversion
/// (the oracle's <c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class DisplayNodesTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. DNODES.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   SYSERR IS ERRDEV.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC 9(5)V99 VALUE 12.34.
               01 S PIC S9(3) VALUE -5.
               01 W PIC 9(20)V9(4).
               01 X PIC X(3) VALUE "ABC".
               01 E PIC ZZ9.99.
               01 B PIC 1(4) VALUE B"1010".
               01 F COMP-2 VALUE 1.5.
               01 G.
                  05 G1 PIC X(2).
               01 NG GROUP-USAGE NATIONAL.
                  05 NG1 PIC N(2).
               01 OG.
                  05 OC PIC 9 VALUE 2.
                  05 OE PIC X OCCURS 1 TO 3 DEPENDING ON OC.
               01 VN PIC 9 VALUE 2.
               01 VG.
                  05 VG1 PIC X(2) VALUE "VG".
                  05 VGD PIC X DYNAMIC LENGTH LIMIT 5.
               01 VO.
                  05 VOD PIC X DYNAMIC LENGTH LIMIT 4.
                  05 VOT PIC X OCCURS 1 TO 3 DEPENDING ON VN.
               01 VT.
                  05 VTE OCCURS 2.
                     10 VTA PIC X(2).
                     10 VTD PIC X DYNAMIC LENGTH LIMIT 3.
               01 BN PIC 9 VALUE 2.
               01 BO GROUP-USAGE BIT.
                  05 BOE PIC 1 OCCURS 0 TO 8 DEPENDING ON BN.
               01 NOG GROUP-USAGE NATIONAL.
                  05 NOE PIC N OCCURS 0 TO 4 DEPENDING ON BN.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   DISPLAY "A=" A.
                   DISPLAY S W WITH NO ADVANCING.
                   DISPLAY X E B F UPON ERRDEV.
                   DISPLAY SPACE ALL "*" 42.
                   DISPLAY FUNCTION HIGHEST-ALGEBRAIC(S).
                   DISPLAY FUNCTION MAX(A S).
                   DISPLAY G.
                   DISPLAY NG.
                   DISPLAY OG.
                   DISPLAY VG.
                   DISPLAY VO.
                   DISPLAY VTE(2).
                   DISPLAY BO.
                   DISPLAY NOG.
                   STOP RUN.
        """;

    private static (IReadOnlyList<RecordedOperation> Recorded, string Printed) Lower()
    {
        var module = EmitTreeLoweringTests.Lowered(Source, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    /// <summary>The fourteen DISPLAYs of the class are statement nodes of the DISPLAY family, none of them holding a hole or text.</summary>
    [Fact]
    public void EveryDisplayOfTheClass_IsOneDisplayStatementNode_AndNoOtherDisplayIs()
    {
        var (recorded, _) = Lower();
        var nodes = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Display).ToList();
        Assert.Equal(14, nodes.Count);
        Assert.All(nodes, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", nodes.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        Assert.DoesNotContain("Line ", dump, StringComparison.Ordinal);
    }

    /// <summary>The printed statements: a fixed-point item in the decimal device form (its carrier widened to <c>Int128</c>, B2), an alphanumeric or edited item as its characters,
    /// a boolean item checked (§2023:14.6.13.2 GR1), a float through its display image, a figurative as one character (§2023:14.9.11.4 GR3) and an <c>ALL literal</c> once, and a mnemonic bound to
    /// SYSERR writing the standard-error stream; a call the binder folded to a literal shows the temporary its value describes (DOC-A.1-92); an alphanumeric group shows its
    /// storage image (DOC-A.1-56, kb/Work PB6895) and a national group its national positions (§2023:13.18.29.4 GR2b); an occurs-depending group sends the part of its table
    /// area its data-name-1 names (§2023:13.18.38.4 GR8), a bit or national one in its value's positions (bit positions without the last occurrence's trailing filler, national
    /// positions as the character extent over two bytes each), and a variable-length group shows its current-extent image (DOC-A.1-57), given the current count of the table it
    /// holds.</summary>
    [Fact]
    public void TheConvertedDisplays_PrintAsTheDevicesWrite()
    {
        var (_, printed) = Lower();
        string[] expected =
        [
            "global::System.Console.WriteLine(\"A=\" + CobolNum.DisplayDecimal((Int128)(A), _P_",
            "global::System.Console.Write(CobolNum.DisplayDecimal((Int128)(S), _P_",
            "global::System.Console.Error.WriteLine(X + E + CobolBool.Sending(B) + CobolFloat.Display(F));",
            "global::System.Console.WriteLine(new string(' ', 1) + \"*\" + \"42\");",
            "global::System.Console.WriteLine(\"000000999\");",   // CobolNum.DeviceFunctionText(999, 0, false), evaluated at compile time (ConstantFold)
            "global::System.Console.WriteLine(G.AsImage());",
            "global::System.Console.WriteLine(NG.AsNat());",
            "global::System.Console.WriteLine(OG.AsImage().Substring(0, CobolTable.OdoExtentChars(CobolPosition<PositionUse.Subscript>.Read(OG.OC, _P_",
            "global::System.Console.WriteLine(VG.CurrentImage());",
            "global::System.Console.WriteLine(VO.CurrentImage(CobolTable.OdoExtent(CobolPosition<PositionUse.Subscript>.Read(VN, _P_",
            "global::System.Console.WriteLine(CobolTable.At(VT.VTE, (Occurrence)((long)(2))).CurrentImage());",
            "global::System.Console.WriteLine(BO.AsBits().Substring(0, CobolTable.OdoExtentTrimmed(CobolPosition<PositionUse.Subscript>.Read(BN, _P_",
            "global::System.Console.WriteLine(NOG.AsNat().Substring(0, CobolTable.OdoExtentChars(CobolPosition<PositionUse.Subscript>.Read(BN, _P_",
            "), 0, 8, 0, 1, 0)));",
            "), 0, 4, 0, 2, 0, 1) / 2));",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
        Assert.Contains("CobolNum.DisplayDecimal(W, _P_", printed, StringComparison.Ordinal);
        // the record structs declare the members the nodes call (RecordStructMembers.AsNatName, CurrentImageName)
        Assert.Contains("public readonly string AsNat()", printed, StringComparison.Ordinal);
        Assert.Contains("public readonly string CurrentImage()", printed, StringComparison.Ordinal);
        Assert.Contains("public readonly string CurrentImage(int __odo)", printed, StringComparison.Ordinal);
    }

    /// <summary>A numeric function's returned value is the class too: its DISPLAY is a node (the temporary its value describes, <c>FunctionValueField.DeviceText</c>, DOC-A.1-92), and no DISPLAY
    /// keeps its text.</summary>
    [Fact]
    public void TheNumericFunctionDisplay_IsANode()
    {
        var (recorded, printed) = Lower();
        Assert.Contains("FunctionValueField.Max(", printed, StringComparison.Ordinal);
        Assert.Equal(0, recorded.Count(o => o.Kind != RecordedKind.Statement && o.Text is { } t && t.Contains("global::System.Console.WriteLine(", StringComparison.Ordinal)));
    }

    private const string CounterSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. DCOUNT.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT PRTF ASSIGN TO "DCOUNT.TXT"
                       ORGANIZATION IS LINE SEQUENTIAL.
               DATA DIVISION.
               FILE SECTION.
               FD PRTF LINAGE IS 10 LINES.
               01 PR PIC X(20).
               PROCEDURE DIVISION.
               MAIN-PARA.
                   OPEN OUTPUT PRTF.
                   DISPLAY "LC=" LINAGE-COUNTER.
                   CLOSE PRTF.
                   STOP RUN.
        """;

    /// <summary>⛔ The LINAGE-COUNTER register is "a temporary unsigned integer data item" (§2023:8.4.3.14.4 GR1) read from the file connector: DISPLAY shows it as an unsigned
    /// integer item of its implicit description's digits, its <c>long</c> widened to the <c>Int128</c> parameter (B2), in a Display statement node with no hole (kb/Work PB6895).</summary>
    [Fact]
    public void TheLinageCounter_IsShownAsAnUnsignedIntegerItem_InADisplayNode()
    {
        var module = EmitTreeLoweringTests.Lowered(CounterSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        var display = Assert.Single(recorded, o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Display);
        Assert.True(display.Holes.IsDefaultOrEmpty);
        Assert.Contains("global::System.Console.WriteLine(\"LC=\" + CobolNum.FormatUnsignedDisplay((Int128)(global::WiseOwl.Cobol.Runtime.IO.CobolFile.LinageCounter(\"DCOUNT::PRTF\")), 2));",
            CSharpPrinter.Print(module), StringComparison.Ordinal);
    }

    private const string ReportCounterSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. DRCOUNT.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT RFIL ASSIGN TO "DRCOUNT.TXT"
                       ORGANIZATION IS LINE SEQUENTIAL.
               DATA DIVISION.
               FILE SECTION.
               FD RFIL REPORT IS RPT.
               REPORT SECTION.
               RD RPT PAGE LIMIT 20 LINES.
               01 DL TYPE DETAIL LINE PLUS 1.
                  05 COLUMN 1 PIC X(5) VALUE "LINE".
               PROCEDURE DIVISION.
               MAIN-PARA.
                   OPEN OUTPUT RFIL.
                   INITIATE RPT.
                   GENERATE DL.
                   DISPLAY "PC=" PAGE-COUNTER " LC=" LINE-COUNTER OF RPT.
                   TERMINATE RPT.
                   CLOSE RFIL.
                   STOP RUN.
        """;

    /// <summary>⛔ PAGE-COUNTER and LINE-COUNTER "reference temporary unsigned integer data items" maintained for each report (§2023:8.4.3.15.4 GR1), read from the report's engine
    /// field: DISPLAY shows each as an unsigned integer item of its implicit description's ten digits, its <c>long</c> widened to the <c>Int128</c> parameter (B2), in a Display
    /// statement node with no hole (kb/Work PB6895).</summary>
    [Fact]
    public void TheReportCounters_AreShownAsUnsignedIntegerItems_InADisplayNode()
    {
        var module = EmitTreeLoweringTests.Lowered(ReportCounterSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        var display = Assert.Single(recorded, o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Display);
        Assert.True(display.Holes.IsDefaultOrEmpty);
        Assert.Contains("global::System.Console.WriteLine(\"PC=\" + CobolNum.FormatUnsignedDisplay((Int128)(__RPT_0.PageCounter), 10) + \" LC=\" + CobolNum.FormatUnsignedDisplay((Int128)(__RPT_0.LineCounter), 10));",
            CSharpPrinter.Print(module), StringComparison.Ordinal);
    }

    private const string GlobalReportCounterSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. DGRPT.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT RFIL ASSIGN TO "DGRPT.TXT"
                       ORGANIZATION IS LINE SEQUENTIAL.
               DATA DIVISION.
               FILE SECTION.
               FD RFIL GLOBAL REPORT IS RPT.
               REPORT SECTION.
               RD RPT IS GLOBAL PAGE LIMIT 20 LINES.
               01 DL TYPE DETAIL LINE PLUS 1.
                  05 COLUMN 1 PIC X(5) VALUE "LINE".
               PROCEDURE DIVISION.
               MAIN-PARA.
                   OPEN OUTPUT RFIL.
                   INITIATE RPT.
                   CALL "DGRPTB".
                   TERMINATE RPT.
                   CLOSE RFIL.
                   STOP RUN.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. DGRPTB.
               PROCEDURE DIVISION.
               B-PARA.
                   CALL "DGRPTC".
                   GOBACK.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. DGRPTC.
               PROCEDURE DIVISION.
               C-PARA.
                   GENERATE DL.
                   DISPLAY "PC=" PAGE-COUNTER " LC=" LINE-COUNTER OF RPT.
                   GOBACK.
               END PROGRAM DGRPTC.
               END PROGRAM DGRPTB.
               END PROGRAM DGRPT.
        """;

    /// <summary>⛔ A GLOBAL report's PAGE-COUNTER and LINE-COUNTER are global (§2023:13.14.4 GR1), so a program it contains references them (§2023:8.4.6.2.1): the report is
    /// the declaring program's one engine, read two programs out through each contained class's containing instance, in a Display statement node with no hole (kb/Work PB6895).</summary>
    [Fact]
    public void AGlobalReportsCounters_AreReadThroughTheContainingInstances_InADisplayNode()
    {
        var module = EmitTreeLoweringTests.Lowered(GlobalReportCounterSource, dialect: 2023);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).ToList();
        var display = Assert.Single(recorded, o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Display);
        Assert.True(display.Holes.IsDefaultOrEmpty);
        Assert.Contains("global::System.Console.WriteLine(\"PC=\" + CobolNum.FormatUnsignedDisplay((Int128)(__outer.__outer.__RPT_0.PageCounter), 10) + \" LC=\" + CobolNum.FormatUnsignedDisplay((Int128)(__outer.__outer.__RPT_0.LineCounter), 10));",
            CSharpPrinter.Print(module), StringComparison.Ordinal);
    }
}
