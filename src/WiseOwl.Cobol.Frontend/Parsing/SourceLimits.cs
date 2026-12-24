// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⛔ HOW DEEP ONE STATEMENT MAY BE. An expression becomes a tree one level deep for each operator, a statement inside another one level for each, and every phase walks those trees by
/// recursion on the compilation's stack (<c>DeepStack</c>). A text past a limit is refused with COBOL9743 where it is passed, so no source ends the compiler. Each limit is under half
/// of what the three back ends compile and run in a debug build (10,000 levels, 20,000 operators). The user reads them in docs/manual/user-guide/limits.md.
/// </summary>
internal sealed class SourceLimits
{
    /// <summary>Statements, conditions, expressions and signs open at once.</summary>
    public const int Nesting = 4_000;

    /// <summary>The operators of one expression or condition, those within its parentheses, subscripts and arguments among them, and the operands of one ADD or SUBTRACT.</summary>
    public const int Operators = 8_000;

    private int _nested;
    private int _expressions;
    private int _operators;

    /// <summary>The parse enters <paramref name="rule"/>.</summary>
    public void Enter(ParserRuleContext rule, IToken at)
    {
        if (!Nests(rule)) return;
        if (IsExpression(rule) && _expressions++ == 0) _operators = 0;
        if (++_nested > Nesting)
            throw new SourceLimitException(at, $"statements, conditions and expressions are nested more than {Nesting} deep here; "
                + "move the inner ones to a paragraph that is performed, or to statements of their own");
    }

    /// <summary>The parse leaves <paramref name="rule"/>.</summary>
    public void Exit(ParserRuleContext? rule)
    {
        if (rule is null) return;
        if (Nests(rule))
        {
            _nested--;
            if (IsExpression(rule)) _expressions--;
        }
        if (rule.exception is not null) return;
        if (rule is CobolParserCore.AddStatementContext or CobolParserCore.SubtractStatementContext && rule.ChildCount > Operators)
            throw new SourceLimitException(rule.Start, $"this statement has more than {Operators} operands; divide it into several");
        if (!IsChain(rule) || (_operators += rule.ChildCount / 2) <= Operators) return;
        _operators = 0;   // said once: the rules round this one are left by the throw
        throw new SourceLimitException(rule.Start, $"this expression has more than {Operators} operators; divide it into several statements");
    }

    /// <summary>Nothing is open.</summary>
    public void Reset() => _nested = _expressions = _operators = 0;

    /// <summary>The rules that can hold themselves: each level of the source is one of them.</summary>
    private static bool Nests(ParserRuleContext rule) =>
        rule is CobolParserCore.StatementContext || IsExpression(rule)
        || (rule is CobolParserCore.UnaryExpressionContext or CobolParserCore.BooleanFactorContext && rule.Parent?.GetType() == rule.GetType());

    private static bool IsExpression(ParserRuleContext rule) =>
        rule is CobolParserCore.ArithmeticExpressionContext or CobolParserCore.LogicalOrExpressionContext or CobolParserCore.BooleanExpressionContext;

    /// <summary>The rules that write operands with an operator between each two.</summary>
    private static bool IsChain(ParserRuleContext rule) =>
        rule is CobolParserCore.AdditiveExpressionContext or CobolParserCore.MultiplicativeExpressionContext or CobolParserCore.PowerExpressionContext
            or CobolParserCore.LogicalOrExpressionContext or CobolParserCore.LogicalXorExpressionContext or CobolParserCore.LogicalAndExpressionContext
            or CobolParserCore.SucceedingXorExpressionContext or CobolParserCore.SucceedingAndExpressionContext
            or CobolParserCore.BooleanExpressionContext or CobolParserCore.BooleanXorTermContext or CobolParserCore.BooleanAndTermContext
            or CobolParserCore.BooleanShiftTermContext;
}

/// <summary>The source passes one of the <see cref="SourceLimits"/> at <paramref name="at"/>. It ends the parse, and no error strategy recovers from it.</summary>
internal sealed class SourceLimitException(IToken at, string message) : Exception(message)
{
    /// <summary>The token the limit is passed at.</summary>
    public IToken At => at;
}
