// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE TERMINATION STATEMENTS ARE EMIT-TREE NODES (kb/Work PB6893; the plan's P1b). STOP RUN with or without a valueless status phrase, STOP literal, GOBACK (its named RAISING
/// staging and valueless status under <c>__asCalled</c>, and the return) and EXIT PROGRAM are recorded statement nodes of the termination family with no hole and no text; the
/// return to the activator is <c>return ElementReturn.Returned</c> where the frame's <c>__direct</c> parameter says every frame above tests for it, the thrown
/// <c>ProgramReturn</c> otherwise (kb/Work PB6140). A status VALUE keeps the text <c>CallEmitter</c> writes (kb/Work PB6896), so one program shows both arms. The Roslyn IL of
/// every program of the oracle is unchanged by the conversion (PB2116's <c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class TerminationNodesTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. TNODES.
               PROCEDURE DIVISION.
                   CALL "TB"
                   CALL "TC"
                   STOP RUN WITH ERROR STATUS.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. TB.
               PROCEDURE DIVISION.
               P1.
                   EXIT PROGRAM.
                   GOBACK RAISING EXCEPTION EC-SIZE-OVERFLOW.
               END PROGRAM TB.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. TC.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 S PIC 9 VALUE 3.
               PROCEDURE DIVISION.
               P1.
                   GOBACK WITH NORMAL STATUS.
               P2.
                   GOBACK WITH ERROR STATUS S.
               END PROGRAM TC.
               END PROGRAM TNODES.
        """;

    private const string Source85 = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. TSTOP85.
               PROCEDURE DIVISION.
               P1.
                   STOP "OPERATOR".
                   STOP RUN.
        """;

    private static (IReadOnlyList<RecordedOperation> Recorded, string Printed) Lower(string source, int dialect)
    {
        var module = EmitTreeLoweringTests.Lowered(source, dialect);
        var recorded = module.Units.Select(u => u.Body).OfType<UnconvertedStatements>().SelectMany(u => u.Recording).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    private static List<EmitStmt> TerminationNodes(IReadOnlyList<RecordedOperation> recorded)
    {
        var nodes = recorded.Where(o => o.Kind == RecordedKind.Statement && o.Node!.Origin == EmitFamily.Termination).ToList();
        Assert.All(nodes, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", nodes.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        Assert.DoesNotContain("Line ", dump, StringComparison.Ordinal);
        return [.. nodes.Select(o => o.Node!)];
    }

    /// <summary>STOP RUN WITH ERROR STATUS is the status then the signal; EXIT PROGRAM is one guarded block; each GOBACK is its guarded phrase, the direct return and the signal.
    /// The value-status GOBACK is the text's, so it adds no termination node.</summary>
    [Fact]
    public void EveryConvertedTermination_IsStatementNodes_WithNoHoleAndNoText()
    {
        var nodes = TerminationNodes(Lower(Source, 2023).Recorded);
        Assert.Equal(2 + 1 + 3 + 3, nodes.Count);
        Assert.Equal(2, nodes.Count(n => n is Throw { Exception: New { Ctor.DeclaringType: RuntimeType { Type.Name: "ProgramReturn" } } }));
        Assert.Single(nodes, n => n is Throw { Exception: New { Ctor.DeclaringType: RuntimeType { Type.Name: "StopRun" } } });
        // the EXIT PROGRAM's guard holds its own direct return and signal
        var exit = Assert.IsType<If>(nodes[2]);
        Assert.Equal(2, exit.Then.Statements.Length);
    }

    /// <summary>The printed nodes are the statements the text wrote: the status before the signal, the RAISING staging and the status under the activation flag, and the return
    /// through the frame's <c>__direct</c> parameter.</summary>
    [Fact]
    public void TheConvertedTerminations_PrintAsTheStatementsTheTextWrote()
    {
        string printed = Lower(Source, 2023).Printed;
        string[] expected =
        [
            "RunUnit.SetExitStatus(1L);",
            "throw new StopRun();",
            "if (__asCalled)",
            "ExceptionState.SetPropagating(\"EC-SIZE-OVERFLOW\", true);",
            "if (!__asCalled)",
            "RunUnit.SetExitStatus(0L);",
            "if (__direct)",
            "return -2147483648;",
            "throw new ProgramReturn();",
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    /// <summary>A status VALUE is <c>NumericRenderer.ExitStatus</c>'s text (the numeric-expression family's): the GOBACK keeps the text it always wrote, the return included.</summary>
    [Fact]
    public void AGobackWithAStatusValue_KeepsItsText()
    {
        string printed = Lower(Source, 2023).Printed;
        Assert.Contains("RunUnit.SetExitStatus(CobolNum.Position((Int128)(S)));", printed, StringComparison.Ordinal);
        Assert.Contains("if (__direct) return ElementReturn.Returned; throw new ProgramReturn();   // return to the activator", printed, StringComparison.Ordinal);
    }

    /// <summary>X3.23-1985 STOP literal is one line on the standard error stream, a node of the termination family, and execution continues to the STOP RUN after it.</summary>
    [Fact]
    public void StopLiteral_IsOneLineOnTheErrorStream()
    {
        var (recorded, printed) = Lower(Source85, 85);
        var nodes = TerminationNodes(recorded);
        Assert.Equal(2, nodes.Count);
        Assert.IsType<ExprStmt>(nodes[0]);
        Assert.Contains("global::System.Console.Error.WriteLine(\"OPERATOR\");", printed, StringComparison.Ordinal);
    }
}
