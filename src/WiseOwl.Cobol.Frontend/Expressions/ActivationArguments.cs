// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Expressions;

using Core = CobolParserCore;

/// <summary>The parse-tree reductions of an operand to what it consists of: the activation argument of §2023:14.9.4.4 GR8 /
/// §2023:14.9.23.4 GR4 (<see cref="Reduce(CobolParserCore.ExpressionArgumentContext?)"/>) and the bare
/// operand a condition re-binds (<see cref="UnwrapBareBool"/>). They read parse contexts, resolve nothing and report
/// nothing, so they live beside <see cref="SoleOperand"/> in the layer the parse trees are defined in;
/// CALL, INVOKE, the storage-claim scan and the condition binder ask them.</summary>
public static class ActivationArguments
{
    /// <summary>One activation argument's operand after <see cref="Reduce(Core.LiteralContext?, Core.DataReferenceContext?, Core.BooleanExpressionContext?, Core.ArithmeticExpressionContext?)"/>: at most one of the shapes is the
    /// operand's meaning, and the consumer reads them in its own order.</summary>
    /// <param name="Literal">The <c>literal</c> alternative as written.</param>
    /// <param name="NonNumericLiteral">The nonnumeric literal the operand consists of.</param>
    /// <param name="SoleNumericLiteral">The text of the numeric literal (sign included) the arithmetic operand consists
    /// of, else null. <see cref="Arith"/> still carries the node, so a consumer that binds it as an expression keeps
    /// it.</param>
    /// <param name="Reference">The identifier the operand consists of: the written <c>dataReference</c>, or the sole one
    /// of the arithmetic operand.</param>
    /// <param name="Bool">The boolean expression, else null.</param>
    /// <param name="Arith">The arithmetic operand. Its sole shapes (a function-identifier, an OO identifier, a
    /// keyword-omitted function) are GR8's identifiers.</param>
    public readonly record struct ArgumentOperand(
        Core.LiteralContext? Literal, Core.NonNumericLiteralContext? NonNumericLiteral, string? SoleNumericLiteral,
        Core.DataReferenceContext? Reference, Core.BooleanExpressionContext? Bool, Core.ArithmeticExpressionContext? Arith);

    /// <summary>The one parse-tree reduction of an activation argument, ISO §2023:14.9.4.4 GR8 (CALL) and §2023:14.9.23.4 GR4
    /// (INVOKE), the same sentence: "An argument that consists merely of a single identifier or literal is regarded as
    /// an identifier or literal rather than an arithmetic or boolean expression". Every CALL spelling (BY CONTENT, BY
    /// VALUE, keyword-less) and every INVOKE argument asks it.
    /// <para>The parse node an operand lands in is not its meaning: <c>arithmeticExpression</c> subsumes a
    /// <c>dataReference</c> and every numeric literal, so a sole one of either is recovered from it.</para>
    /// <para>It is written once: a second copy in the CALL or the INVOKE argument binder would let the two disagree
    /// on whether a sole numeric literal folds. Pure: it reads
    /// parse contexts, resolves nothing and reports nothing. It has no bound-tree twin, and must not have one:
    /// the expression binder drops grouping parentheses, so a literal "recovered" from a bound expression would take
    /// <c>(3)</c> for the literal 3. Each lane binds the <see cref="ArgumentOperand.SoleNumericLiteral"/> this answers as the
    /// literal operand (<c>-1.5E-3</c>, which the expression binder takes as a negation, included).</para>
    /// <para>The reduction never crosses a grouping parenthesis. A condition may unwrap one (§2023:8.8.4.2.1: parentheses
    /// around a simple condition change nothing, which is <see cref="UnwrapBareBool"/>'s job); an argument may not, because
    /// GR8's test is what the argument consists of. <c>(3)</c> and <c>(N)</c> are arithmetic expressions: unwrapped,
    /// <c>(3)</c> would be the literal 3 into a plain-group formal and <c>(N)</c> would cross BY REFERENCE, so the callee's
    /// store would reach N.<c>(B"1")</c> is "a boolean expression enclosed in parentheses" (§2023:8.8.2), never literal-2.</para></summary>
    public static ArgumentOperand Reduce(Core.LiteralContext? literal, Core.DataReferenceContext? reference,
        Core.BooleanExpressionContext? boolExpr, Core.ArithmeticExpressionContext? arith)
    {
        string? soleNumeric = arith is not null ? SoleOperand.NumericLiteralOrZero(arith) : null;
        return new(literal, literal?.nonNumericLiteral(), soleNumeric, reference ?? SoleOperand.DataRef(arith), boolExpr, arith);
    }

    /// <summary>The reduction of the one <c>expressionArgument</c> operand brace (CALL's keyword-less and BY
    /// CONTENT operand, the INVOKE statement's, and the inline method invocation's argument) read off the rule that writes
    /// it once. Null (an argument written with another phrase) reduces to no operand. Its address-identifier arm is not an
    /// operand shape: the caller reads it first.</summary>
    public static ArgumentOperand Reduce(Core.ExpressionArgumentContext? argument) =>
        Reduce(argument?.literal(), null, argument?.booleanExpression(), argument?.arithmeticExpression());

    /// <summary>The single leaf <c>valueOperand</c> of a B-op-FREE boolean expression (walking single-child
    /// tiers and paren groups), for re-binding as a normal operand; null if the shape is not a bare operand.</summary>
    /// <remarks>Such a node is one side of a boolean relation whose other side holds the operator
    /// (<c>L = B-NOT M</c>), or a parenthesized boolean literal (<c>(B"1")</c>). An activation argument is never one:
    /// <see cref="Reduce(CobolParserCore.ExpressionArgumentContext?)"/> takes no operand out of its parentheses.</remarks>
    public static Core.ValueOperandContext? UnwrapBareBool(Core.BooleanExpressionContext ctx) =>
        SoleFactor(ctx) switch
        {
            { } f when f.valueOperand() is { } vo => vo,
            { } f when f.booleanExpression() is { } inner => UnwrapBareBool(inner),   // ( … ) group
            _ => null,   // a B-NOT factor carries a B-op
        };

    /// <summary>The one <c>booleanFactor</c> of a boolean expression with no binary or shift operator, else null.</summary>
    private static Core.BooleanFactorContext? SoleFactor(Core.BooleanExpressionContext ctx)
    {
        var xor = ctx.booleanXorTerm();
        if (xor.Length != 1) return null;
        var and = xor[0].booleanAndTerm();
        if (and.Length != 1) return null;
        var shift = and[0].booleanShiftTerm();
        // A bare operand has a single shift term with no shift suffix (a shift op means it is a real expression).
        if (shift.Length != 1 || shift[0].booleanShiftSuffix().Length != 0) return null;
        return shift[0].booleanFactor();
    }
}
