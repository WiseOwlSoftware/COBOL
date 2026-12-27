// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Editions;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// PARSE-level pins for the INVOKE <c>BY CONTENT</c> operand group (ISO §2023:14.9.23.2 — <c>arithmetic-expression-1 |
/// boolean-expression-1 | identifier-5 | literal-2</c>).
/// <para>The boolean alternative is entered on <c>{boolExprAhead()}?</c>, asked of ONE operand: an operand with a boolean
/// operator of its own takes it, and the operand before such an argument keeps its own alternative.</para>
/// </summary>
public sealed class InvokeContentOperandChannelTests
{
    private static (CobolParserCore.CompilationGroupContext? Tree, DiagnosticBag Diags) Parse(
        string src, int edition = 2023)
    {
        string path = Path.Combine(Path.GetTempPath(), "cn_ivc_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, src);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(edition) }).Parse(path, diags).Tree;
            return (tree, diags);
        }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>A minimal program whose PROCEDURE DIVISION is <paramref name="invoke"/>. The INVOKE need not
    /// BIND (no class is declared) — these assertions read the parse tree only.</summary>
    private static string Prog(string invoke) =>
        "IDENTIFICATION DIVISION.\n" +
        "PROGRAM-ID. IVCHAN.\n" +
        "DATA DIVISION.\n" +
        "WORKING-STORAGE SECTION.\n" +
        "01 O USAGE OBJECT REFERENCE.\n" +
        "01 N PIC S9(4) VALUE 5.\n" +
        "01 B1 PIC 1(4) USAGE BIT VALUE B\"1100\".\n" +
        "01 B2 PIC 1(4) USAGE BIT VALUE B\"1010\".\n" +
        "PROCEDURE DIVISION.\n" +
        "MAIN.\n    " + invoke + "\n    STOP RUN.\n";

    private static IEnumerable<T> Descendants<T>(IParseTree node) where T : class
    {
        for (int i = 0; i < node.ChildCount; i++)
        {
            var child = node.GetChild(i);
            if (child is T t) yield return t;
            foreach (var d in Descendants<T>(child)) yield return d;
        }
    }

    /// <summary>The expression brace of an argument, bare or in its BY CONTENT phrase.</summary>
    private static CobolParserCore.ExpressionArgumentContext? OperandOf(CobolParserCore.InvokeArgumentContext argument) =>
        argument.expressionArgument() ?? argument.callByContent()?.expressionArgument();

    private static List<CobolParserCore.InvokeArgumentContext> ArgsOf(string invoke, int edition = 2023)
    {
        var r = Parse(Prog(invoke), edition);
        Assert.NotNull(r.Tree);
        Assert.False(r.Diags.HasErrors, string.Join("\n", r.Diags.Diagnostics.Select(d => d.ToString())));
        return Descendants<CobolParserCore.InvokeArgumentContext>(r.Tree!).ToList();
    }

    /// <summary>The plain case: a genuine boolean expression takes the boolean alternative.</summary>
    [Fact]
    public void BooleanExpressionOperand_TakesTheBooleanAlternative()
    {
        var args = ArgsOf("INVOKE O \"M\" USING BY CONTENT B1 B-AND B2.");
        Assert.Single(args);
        Assert.NotNull(OperandOf(args[0])?.booleanExpression());
    }

    /// <summary>The predicate does NOT fire without a boolean operator: an arithmetic operand keeps its own
    /// node, so the ordinary path is untouched in the ordinary program.</summary>
    [Fact]
    public void ArithmeticOperand_Alone_DoesNotEnterTheBooleanNode()
    {
        var args = ArgsOf("INVOKE O \"M\" USING BY CONTENT N + 1.");
        Assert.Single(args);
        Assert.Null(OperandOf(args[0])?.booleanExpression());
        Assert.NotNull(OperandOf(args[0])?.arithmeticExpression());
    }

    /// <summary>An argument ends where the next one begins, so a later argument's boolean operator is not the first
    /// one's: each is the operand its own text is (§2023:14.9.23.4 GR4).</summary>
    [Theory]
    [InlineData("BY CONTENT N + 1 BY CONTENT", false)]   // arithmetic-expression-1
    [InlineData("BY CONTENT N BY CONTENT", false)]       // identifier-5
    [InlineData("BY CONTENT 42 BY CONTENT", true)]       // numeric literal-2
    [InlineData("BY CONTENT \"XY\" BY CONTENT", true)]   // alphanumeric literal-2
    [InlineData("BY CONTENT N + 1", false)]              // the phrase carries over to the next operand
    [InlineData("BY CONTENT \"XY\"", true)]
    public void ALaterBooleanArgument_LeavesTheEarlierOperandItsOwnAlternative(string firstArg, bool literal)
    {
        var args = ArgsOf($"INVOKE O \"M\" USING {firstArg} B1 B-AND B2.");
        Assert.Equal(2, args.Count);
        var first = OperandOf(args[0]);
        Assert.Null(first?.booleanExpression());
        Assert.Equal(literal, first?.literal() is not null);
        Assert.Equal(!literal, first?.arithmeticExpression() is not null);
        Assert.NotNull(OperandOf(args[1])?.booleanExpression());
    }

    /// <summary>A boolean LITERAL is literal-2, not boolean-expression-1: with no boolean OPERATOR present the
    /// predicate is false and it parses through the literal alternative — which is why the binder routes
    /// <c>BOOLLIT</c> onto the boolean value channel from the LITERAL arm, not the expression one.</summary>
    [Fact]
    public void BooleanLiteralOperand_ParsesAsALiteral()
    {
        var args = ArgsOf("INVOKE O \"M\" USING BY CONTENT B\"1010\".");
        Assert.Single(args);
        Assert.Null(OperandOf(args[0])?.booleanExpression());
        Assert.NotNull(OperandOf(args[0])?.literal()?.nonNumericLiteral()?.quotedLiteral()?.BOOLLIT());
    }

    /// <summary>BY VALUE does NOT gain the boolean arm — the §2023:14.9.23.2 format's BY VALUE branch is
    /// <c>arithmetic-expression-1 | identifier-5 | literal-2</c>, and the two phrases genuinely differ. The SAME
    /// operand text is asserted against BOTH phrases so the contrast IS the assertion: under BY CONTENT the
    /// operator is consumed and the whole thing is ONE boolean-expression argument; under BY VALUE it is not
    /// consumed at all, and at COBOL-2023 <c>B-AND</c> then stands where only an identifier or literal may stand,
    /// which §2023:8.9 reserves — so the statement is refused by name with COBOL0901 rather than parsed.
    /// <para>⚠ THAT LAST HALF DOES NOT "spill into further argument positions". It would, were the
    /// §2023:8.9 reservation gate on <c>cobolWord</c> silently INOPERATIVE for every hyphenated word, as it would be if the
    /// generator emitted <c>userWordHere("B_AND")</c>, the ANTLR token name, into a predicate that looks its
    /// argument up in <c>reserved-words.json</c> by SPELLING. With the gate working the operand
    /// list stops at the reserved word and the error strategy's §2023:8.9 report names it — the same sentence
    /// the funnel produces, at the offending token.</para></summary>
    [Fact]
    public void ByValue_HasNoBooleanAlternative_UnlikeByContent()
    {
        var byContent = ArgsOf("INVOKE O \"M\" USING BY CONTENT B1 B-AND B2.");
        Assert.Single(byContent);
        Assert.NotNull(OperandOf(byContent[0])?.booleanExpression());

        var byValue = Parse(Prog("INVOKE O \"M\" USING BY VALUE B1 B-AND B2."));
        Assert.True(byValue.Diags.HasErrors,
            "BY VALUE must not consume the boolean operator — the operand group has no boolean alternative");
        Assert.Contains(byValue.Diags.Diagnostics,
            d => d.IsError && d.Code == "COBOL0901" && d.Message.Contains("B-AND"));
    }

    /// <summary>⛔ THE EDITION SWEEP ON THE SAME LINE (feedback_edition_gate_sweep). <c>B-AND</c> is §2023:8.9-reserved
    /// only from COBOL-2002 (<c>reserved-words.json</c> r85 false), so at <c>--std 85</c> it IS an ordinary
    /// user-defined word: the BY VALUE operand list may legitimately take it as one more <c>identifier-5</c>, the
    /// statement parses, and NO §2023:8.9 diagnostic is due. The reservation gate has to make exactly this distinction,
    /// and a gate that made none would treat this arm like the 2023 one.
    /// <para>The program DECLARES B-AND: the gate is token-level, and a free word is a user word
    /// exactly when the program declares it (an undeclared one keeps its keyword reading — the only other reading
    /// is an unresolvable reference).</para></summary>
    [Fact]
    public void ByValue_BooleanOperatorSpelling_IsAnOrdinaryUserWordAtCobol85()
    {
        var r = Parse(Prog("INVOKE O \"M\" USING BY VALUE B1 B-AND B2.").Replace("01 N PIC", "01 B-AND PIC X.\n01 N PIC"), 85);
        Assert.NotNull(r.Tree);
        Assert.False(r.Diags.HasErrors, string.Join("\n", r.Diags.Diagnostics.Select(d => d.ToString())));
        var args = Descendants<CobolParserCore.InvokeArgumentContext>(r.Tree!).ToList();
        Assert.Null(OperandOf(args[0])?.booleanExpression());
        Assert.True(args.Count > 1,
            "at COBOL-85 B-AND is not reserved, so it stands as one more BY VALUE operand");
    }
}
