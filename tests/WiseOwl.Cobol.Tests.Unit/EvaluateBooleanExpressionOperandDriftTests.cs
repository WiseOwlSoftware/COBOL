// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ AN EVALUATE SELECTION OPERAND THAT CARRIES A BOOLEAN OPERATOR IS TABLE 15's BOOLEAN-EXPRESSION KIND, NOT A
/// CONDITION. ISO §2023:14.9.13.2 prints <c>boolean-expression-1</c> as a selection subject and
/// <c>[ NOT ] boolean-expression-2</c> as a selection object, and §2023:14.9.13.3 SR10's Table 15 has a Boolean-expression
/// column and row. The grammar's <c>evaluateSubject</c> and <c>evaluateWhenItem</c> had no such alternative, so
/// <c>EVALUATE A B-AND C WHEN B"1000"</c> parsed as a <c>condition</c> and was refused (COBOL1511 + COBOL1634) on
/// legal source.
/// <para>These parse cases pin it: the parse tree lands in the boolean-expression alternative for an operator-bearing
/// operand, and stays out of it where it must (a relation tail, a bare operand beside a later operator-bearing one — the
/// scan stops at ALSO).</para>
/// </summary>
public sealed class EvaluateBooleanExpressionOperandDriftTests
{
    private static CobolParserCore.EvaluateStatementContext ParseEvaluate(string evaluate)
    {
        string src = "IDENTIFICATION DIVISION.\nPROGRAM-ID. EVALBOOL.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
            + "01 A PIC 1(4) VALUE B\"1100\".\n01 C PIC 1(4) VALUE B\"1010\".\n01 X PIC 1(4) VALUE B\"1000\".\n"
            + "PROCEDURE DIVISION.\nMAIN.\n" + evaluate + "\n";
        string path = Path.Combine(Path.GetTempPath(), "cn_evalbool_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, src);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, DialectLevel = 2023 }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics.Select(d => d.ToString())));
            Assert.NotNull(tree);
            var ev = Descendants(tree).OfType<CobolParserCore.EvaluateStatementContext>().SingleOrDefault();
            Assert.NotNull(ev);
            return ev;
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static IEnumerable<IParseTree> Descendants(IParseTree node)
    {
        yield return node;
        for (int i = 0; i < node.ChildCount; i++)
            foreach (var d in Descendants(node.GetChild(i))) yield return d;
    }

    [Fact]
    public void AnOperatorBearingSubjectAndObject_ParseAsBooleanExpressions()
    {
        var ev = ParseEvaluate("EVALUATE A B-AND C\nWHEN X B-OR C CONTINUE\nWHEN OTHER CONTINUE\nEND-EVALUATE.");
        var subject = Assert.Single(ev.evaluateSubject());
        Assert.NotNull(subject.booleanExpression());
        Assert.Null(subject.condition());
        var item = ev.evaluateWhenClause(0).evaluateWhenPhrase(0).evaluateWhenItem(0);
        Assert.NotNull(item.booleanExpression());
        Assert.Null(item.condition());
    }

    [Fact]
    public void ARelationTail_StaysACondition()
    {
        var ev = ParseEvaluate("EVALUATE A B-AND C = X\nWHEN TRUE CONTINUE\nEND-EVALUATE.");
        var subject = Assert.Single(ev.evaluateSubject());
        Assert.NotNull(subject.condition());
        Assert.Null(subject.booleanExpression());
    }

    /// <summary>The scan stops at ALSO: the first subject is a bare operand and keeps its value-operand parse,
    /// the second carries the operator.</summary>
    [Fact]
    public void ABareSubject_BesideALaterOperatorBearingOne_KeepsItsValueOperandParse()
    {
        var ev = ParseEvaluate("EVALUATE X ALSO A B-AND C\nWHEN X ALSO B\"1000\" CONTINUE\nEND-EVALUATE.");
        var subjects = ev.evaluateSubject();
        Assert.Equal(2, subjects.Length);
        Assert.NotNull(subjects[0].valueOperand());
        Assert.Null(subjects[0].booleanExpression());
        Assert.NotNull(subjects[1].booleanExpression());
    }

    [Fact]
    public void ABareBooleanOperand_KeepsItsValueOperandParse()
    {
        var ev = ParseEvaluate("EVALUATE X\nWHEN B\"1000\" CONTINUE\nEND-EVALUATE.");
        Assert.NotNull(Assert.Single(ev.evaluateSubject()).valueOperand());
        Assert.NotNull(ev.evaluateWhenClause(0).evaluateWhenPhrase(0).evaluateWhenItem(0).valueOperand());
    }
}
