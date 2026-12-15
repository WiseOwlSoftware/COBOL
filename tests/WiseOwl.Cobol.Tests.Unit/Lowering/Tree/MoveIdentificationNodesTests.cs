// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ A RECEIVER IDENTIFIED AGAIN AT ITS STORE, AND AN OVERLAP PREFILL, ARE EMIT-TREE NODES (kb/Work PB6894). A debugging section that describes a MOVE's or a SET's
/// receiver reads the identification the store made (§1985:VI.6.19.4 GR2, §1985:VI.6.23.4 GR3d): the statement-start freeze declares each identification local as a
/// <see cref="LocalDecl"/> of family <see cref="EmitFamily.Debugging"/>, and the store, a node of its verb's family, assigns the subscript into that local where it
/// evaluates it. A JUSTIFIED RIGHT receiver that overlaps its sender has its leading positions set to spaces first (docs/CONFORMANCE.md D-OVL2), a Move node. The
/// Roslyn IL of every program of the oracle is unchanged by the conversion; these tests hold the shapes.
/// </summary>
public sealed class MoveIdentificationNodesTests
{
    private const string DebugSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. DBGID.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SOURCE-COMPUTER. X WITH DEBUGGING MODE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 T.
                  05 XE PIC X(2) OCCURS 5 TIMES.
                  05 NV PIC 9(4) COMP OCCURS 5 TIMES INDEXED BY IX.
               01 SUB PIC 9 VALUE 1.
               PROCEDURE DIVISION.
               DECLARATIVES.
               D1 SECTION.
                   USE FOR DEBUGGING ON XE NV.
               D1-P.
                   DISPLAY DEBUG-SUB-1.
               END DECLARATIVES.
               MAIN SECTION.
               MAIN-PARA.
                   SET IX TO 4.
                   MOVE 3 TO SUB.
                   MOVE "AB" TO SUB XE (SUB).
                   MOVE 1 TO SUB.
                   SET NV (SUB) TO IX.
                   STOP RUN.
        """;

    private const string OverlapSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OVLJR.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 JR PIC X(4) JUSTIFIED RIGHT VALUE "ABCD".
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE JR (1:2) TO JR.
                   STOP RUN.
        """;

    /// <summary>The identification locals of a debugged reference are declared as nodes of the debugging family, and the stores of MOVE and SET Format 1 that identify the
    /// receiver again assign into them: no store is text, and the C# shows the assignment inside the subscript.</summary>
    [Fact]
    public void AReceiverIdentifiedAgainAtItsStore_IsANodeThatAssignsTheDeclaredLocal()
    {
        var module = EmitTreeLoweringTests.Lowered(DebugSource, dialect: 85);
        var recorded = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).Where(o => o.Kind == RecordedKind.Statement).Select(o => o.Node!).ToList();
        var declarations = recorded.OfType<LocalDecl>().Where(d => d.Local.Name.StartsWith("__idn", StringComparison.Ordinal)).ToList();
        Assert.Equal(2, declarations.Count);
        Assert.All(declarations, d => Assert.Equal(EmitFamily.Debugging, d.Origin));
        var identifying = recorded.Where(n => n is not LocalDecl && declarations.Any(d => Assigns(n, d.Local.Name))).ToList();
        Assert.Contains(identifying, n => n.Origin == EmitFamily.Move);
        Assert.Contains(identifying, n => n.Origin == EmitFamily.Set);
        string printed = CSharpPrinter.Print(module);
        Assert.Contains("CobolTable.At(T.XE, __idn0 = CobolPosition<PositionUse.Subscript>.Read(SUB, _P_", printed, StringComparison.Ordinal);
        Assert.Contains("CobolTable.At(T.NV, __idn1 = CobolPosition<PositionUse.Subscript>.Read(SUB, _P_", printed, StringComparison.Ordinal);
    }

    /// <summary>The JUSTIFIED RIGHT receiver's leading positions are set to spaces by one Move node, before the store that reads the overlapping sender (a slice of the receiver,
    /// itself a Move node: §2023:8.4.3.3.4 GR6).</summary>
    [Fact]
    public void TheLeadingSpacesPrefill_IsOneMoveNodeBeforeTheStore()
    {
        var module = EmitTreeLoweringTests.Lowered(OverlapSource, dialect: 85);
        var prefills = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op)
            .Where(o => o.Kind == RecordedKind.Statement && EmitTreeDump.Dump(o.Node!).Contains("Name=\"WindowInto\"", StringComparison.Ordinal)).ToList();
        var prefill = Assert.Single(prefills);
        Assert.Equal(EmitFamily.Move, prefill.Node!.Origin);
        string printed = CSharpPrinter.Print(module);
        int at = printed.IndexOf("JR = CobolString.WindowInto(JR, 1, 2, \"  \");", StringComparison.Ordinal);
        Assert.True(at >= 0, "the prefill prints as its text");
        Assert.True(printed.IndexOf("JR = CobolString.Store(CobolString.RefMod(JR, (Occurrence)((long)(1)), (Occurrence)((long)(2))), 4, true);", at, StringComparison.Ordinal) > at,
            "the store follows the prefill");
    }

    /// <summary>Whether <paramref name="node"/> stores into the local named <paramref name="local"/>: a <see cref="Store"/> whose place is that local.</summary>
    private static bool Assigns(EmitNode node, string local)
    {
        string dump = EmitTreeDump.Dump(node);
        return System.Text.RegularExpressions.Regex.IsMatch(dump, $@"Store\n(?:.*\n){{0,3}}.*Place: LocalPlace\n(?:.*\n){{0,2}}.*Name=""{local}""");
    }
}
