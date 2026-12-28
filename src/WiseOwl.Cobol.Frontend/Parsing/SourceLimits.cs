// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// How deep one statement may be. An expression becomes a tree one level deep for each operator, a statement inside another one level for each, and every phase walks those trees by
/// recursion on the compilation's stack (<c>DeepStack</c>). A text past a limit is refused with COBOL9743 where it is passed, so no source can crash the compiler. Each limit is under half
/// of what the three back ends compile and run in a debug build (10,000 levels, 20,000 operators). The user guide lists them.
/// </summary>
internal sealed class SourceLimits
{
    /// <summary>Statements, conditions, expressions and signs open at once.</summary>
    public const int Nesting = 4_000;

    /// <summary>The operators of one expression or condition, arithmetic, logical and boolean, each shift among them, those within its parentheses, subscripts and arguments too, and the operands of
    /// one ADD or SUBTRACT, the arguments of one CALL or INVOKE, and the formal parameters of one program or function, which are the parameters of its .NET entry: the runtime runs no method of more
    /// than 8,192.</summary>
    public const int Operators = 8_000;

    /// <summary>The formal parameters of one method, each of which is three parameters of its .NET method.</summary>
    public const int MethodParameters = 2_500;

    /// <summary>The names and numbers in the identifiers that are the operands of one STRING, UNSTRING or INSPECT statement, their subscripts and reference modifiers among them. Each operand is
    /// identified before the statement begins and is kept for the transfer, in at most one local variable for each of them, and a .NET method holds 65,534.</summary>
    public const int IdentifiedOperands = 30_000;

    private int _nested;
    private int _identified;
    private int _expressions;
    private int _operators;

    /// <summary>The parse enters <paramref name="rule"/>.</summary>
    public void Enter(ParserRuleContext rule, IToken at)
    {
        if (JoinsAnOperand(rule) && ++_operators > Operators)
        {
            _operators = 0;   // said once: the rules round this one are left by the throw
            throw new SourceLimitException(((ParserRuleContext)rule.Parent!).Start, $"this expression has more than {Operators} operators; divide it into several statements");
        }
        if (rule is CobolParserCore.StringStatementContext or CobolParserCore.UnstringStatementContext or CobolParserCore.InspectStatementContext) _identified = 0;
        if (!Nests(rule)) return;
        if (IsExpression(rule) && _expressions++ == 0) _operators = 0;
        if (++_nested > Nesting)
            throw NestedTooDeep(at);
    }

    /// <summary>The refusal of a text with <see cref="Nesting"/> left parentheses open in one sentence, at the last of them, or null. It is asked before that sentence is parsed: an expression stands in each, so the parse would be refused
    /// at the same place, but the prediction reads a statement to its end first and keeps some 50 KB for each parenthesis open, whatever their number.</summary>
    public static SourceLimitException? Unclosed(ITokenStream tokens)
    {
        int open = 0;
        for (int i = 0; i < tokens.Size; i++)
        {
            var token = tokens.Get(i);
            switch (token.Type)
            {
                case CobolLexer.DOT: open = 0; break;
                case CobolLexer.LPAREN or CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN when ++open == Nesting: return NestedTooDeep(token);
                case CobolLexer.RPAREN or CobolLexer.REF_RPAREN or CobolLexer.FNARG_RPAREN when open > 0: open--; break;
            }
        }
        return null;
    }

    private static SourceLimitException NestedTooDeep(IToken at) => new(at, $"statements, conditions and expressions are nested more than {Nesting} deep here; "
        + "move the inner ones to a paragraph that is performed, or to statements of their own");

    /// <summary>The parse leaves <paramref name="rule"/>.</summary>
    public void Exit(ParserRuleContext? rule)
    {
        if (rule is null) return;
        if (Nests(rule))
        {
            _nested--;
            if (IsExpression(rule)) _expressions--;
        }
        if (rule is CobolParserCore.SendingOperandContext { ChildCount: > 0 } or CobolParserCore.ReceivingIdentifierContext && IsIdentifiedOnce(rule) && (_identified += NamesAndNumbers(rule)) > IdentifiedOperands)
            throw new SourceLimitException(rule.Start, $"the operands of this statement have more than {IdentifiedOperands} names and numbers, those in subscripts and reference modifiers included; divide it into several");
        if (rule.exception is null && OperandsOf(rule) > Operators)
            throw new SourceLimitException(rule.Start, $"this statement has more than {Operators} operands; divide it into several");
        if (rule.exception is null && rule is CobolParserCore.CallUsingPhraseContext or CobolParserCore.InvokeUsingContext && rule.ChildCount - 1 > Operators)
            throw new SourceLimitException(rule.Start, $"this statement has more than {Operators} arguments; pass them as the items of a group");
        if (rule.exception is null && rule is CobolParserCore.UsingClauseContext { Parent: CobolParserCore.ProcedureDivisionContext header } formals)
        {
            var (unit, most) = header.Parent is CobolParserCore.MethodDefinitionContext ? ("method", MethodParameters) : ("program or function", Operators);
            if (formals.usingParameter().Length > most)
                throw new SourceLimitException(rule.Start, $"this {unit} has more than {most} formal parameters; make them the items of a group");
        }
    }

    /// <summary>The operands written in an ADD or SUBTRACT, sent and receiving, each once; 0 for another rule.</summary>
    private static int OperandsOf(ParserRuleContext rule) => rule switch
    {
        CobolParserCore.AddStatementContext add => add.sendingOperand().Length + (add.addToPhrase()?.arithmeticPhraseOperand().Length ?? 0) + Receivers(add.arithmeticGivingPhrase()),
        CobolParserCore.SubtractStatementContext subtract => subtract.sendingOperand().Length + (subtract.subtractFromPhrase()?.arithmeticPhraseOperand().Length ?? 0)
            + Receivers(subtract.arithmeticGivingPhrase()),
        _ => 0,
    };

    private static int Receivers(CobolParserCore.ArithmeticGivingPhraseContext? giving) => giving?.receivingArithmeticOperand().Length ?? 0;

    /// <summary>Nothing is open.</summary>
    public void Reset() => _nested = _expressions = _operators = _identified = 0;

    /// <summary>Whether <paramref name="operand"/> is an identifier in one of the repeated phrases of a STRING, UNSTRING or INSPECT statement.</summary>
    private static bool IsIdentifiedOnce(ParserRuleContext operand) =>
        operand.Parent is CobolParserCore.StringSendingPhraseContext or CobolParserCore.DelimitedByPhraseContext or CobolParserCore.UnstringDelimiterItemContext
            or CobolParserCore.UnstringIntoTargetContext or CobolParserCore.InspectTallyingItemContext or CobolParserCore.InspectCountOperandContext
            or CobolParserCore.InspectReplacingItemContext or CobolParserCore.InspectReplacingPairContext or CobolParserCore.InspectDelimitersContext
        && operand.GetChild(0) is not CobolParserCore.LiteralContext;

    private static int NamesAndNumbers(ParserRuleContext operand)
    {
        int count = 0;
        var pending = new Stack<IParseTree>([operand]);
        while (pending.TryPop(out var node))
        {
            if (node is ITerminalNode { Symbol.Text: [var first, ..] } && char.IsLetterOrDigit(first)) count++;
            for (int i = 0; i < node.ChildCount; i++) pending.Push(node.GetChild(i));
        }
        return count;
    }

    /// <summary>The rules that can hold themselves: each level of the source is one of them.</summary>
    private static bool Nests(ParserRuleContext rule) =>
        rule is CobolParserCore.StatementContext || IsExpression(rule)
        || (rule is CobolParserCore.UnaryExpressionContext or CobolParserCore.BooleanFactorContext && rule.Parent?.GetType() == rule.GetType());

    private static bool IsExpression(ParserRuleContext rule) =>
        rule is CobolParserCore.ArithmeticExpressionContext or CobolParserCore.LogicalOrExpressionContext or CobolParserCore.BooleanExpressionContext;

    /// <summary>Whether <paramref name="rule"/>, just entered, is an operand after an operator of a chain. A chain is a rule that writes operands with an operator between each two, so an operand
    /// after the first is its third child, its fifth, and so on; each shift of a boolean expression is one rule, which holds the operator and its operand.</summary>
    private static bool JoinsAnOperand(ParserRuleContext rule) =>
        rule.Parent is ParserRuleContext chain && (rule.RuleIndex == CobolParserCore.RULE_booleanShiftSuffix || (chain.ChildCount & 1) == 1 && chain.ChildCount > 1 && IsChain(chain.RuleIndex));

    private static bool IsChain(int rule) =>
        rule is CobolParserCore.RULE_additiveExpression or CobolParserCore.RULE_multiplicativeExpression or CobolParserCore.RULE_powerExpression
            or CobolParserCore.RULE_logicalOrExpression or CobolParserCore.RULE_logicalXorExpression or CobolParserCore.RULE_logicalAndExpression
            or CobolParserCore.RULE_succeedingXorExpression or CobolParserCore.RULE_succeedingAndExpression
            or CobolParserCore.RULE_booleanExpression or CobolParserCore.RULE_booleanXorTerm or CobolParserCore.RULE_booleanAndTerm;
}

/// <summary>The source passes one of the <see cref="SourceLimits"/> at <paramref name="at"/>. It ends the parse, and no error strategy recovers from it.</summary>
internal sealed class SourceLimitException(IToken at, string message) : Exception(message)
{
    /// <summary>The token the limit is passed at.</summary>
    public IToken At => at;
}
