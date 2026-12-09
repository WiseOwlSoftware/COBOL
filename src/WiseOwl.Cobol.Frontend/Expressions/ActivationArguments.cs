// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Expressions;

using Core = CobolParserCore;

/// <summary>⛔ THE PARSE-TREE REDUCTIONS OF AN OPERAND THE <c>{boolExprAhead()}?</c>-GATED <c>booleanExpression</c> MAY HOLD
/// (kb/Work PB6331): the activation argument of §2023:14.9.4.4 GR8 / §2023:14.9.23.4 GR4 (<see cref="Reduce"/>) and the bare
/// operand a condition re-binds (<see cref="UnwrapBareBool"/>). They read parse contexts, resolve nothing and report
/// nothing, so they live beside <see cref="SoleOperand"/> in the layer the parse trees are defined in, not in the
/// condition binder that once hosted them; CALL, INVOKE, the storage-claim scan and the condition binder ask them.</summary>
public static class ActivationArguments
{
    /// <summary>One activation argument's operand after <see cref="Reduce"/>: at most one of the shapes is the
    /// operand's meaning, and the consumer reads them in its own order.</summary>
    /// <param name="Literal">The <c>literal</c> alternative as written.</param>
    /// <param name="NonNumericLiteral">The nonnumeric literal the operand consists of: the written one, or the one an
    /// operator-free boolean node held.</param>
    /// <param name="SoleNumericLiteral">The text of the numeric literal (sign included) the arithmetic operand consists
    /// of, else null. <see cref="Arith"/> still carries the node, so a consumer that binds it as an expression keeps
    /// it.</param>
    /// <param name="Reference">The identifier the operand consists of: the written <c>dataReference</c>, or the sole one
    /// of the arithmetic operand.</param>
    /// <param name="Bool">A genuine boolean expression (one that carries a boolean operator), else null.</param>
    /// <param name="Arith">The arithmetic operand, the one an operator-free boolean node held bare included. Its sole shapes
    /// (a function-identifier, an OO identifier, a keyword-omitted function) are GR8's identifiers.</param>
    /// <param name="Grouped">The CONTENT of the grouping parentheses an operator-free boolean node held an arithmetic
    /// operand in, else null. The argument is "an arithmetic expression enclosed in parentheses" (§2023:8.8.1.1), so it does
    /// not consist merely of a single identifier or literal: no sole shape is read of it, and every lane binds it as the
    /// computed operand it is (<c>ConditionBinder.CompoundOperand</c>), never as the literal or identifier it encloses. The
    /// boolean node holds no context for the parenthesized expression itself, which is why it is a field of its own and
    /// <see cref="Arith"/> is then null (kb/Work PB3760 review R1-1).</param>
    public readonly record struct ArgumentOperand(
        Core.LiteralContext? Literal, Core.NonNumericLiteralContext? NonNumericLiteral, string? SoleNumericLiteral,
        Core.DataReferenceContext? Reference, Core.BooleanExpressionContext? Bool, Core.ArithmeticExpressionContext? Arith,
        Core.ArithmeticExpressionContext? Grouped);

    /// <summary>⛔ THE ONE PARSE-TREE REDUCTION OF AN ACTIVATION ARGUMENT, ISO §2023:14.9.4.4 GR8 (CALL) and §2023:14.9.23.4 GR4
    /// (INVOKE), the same sentence: "An argument that consists merely of a single identifier or literal is regarded as
    /// an identifier or literal rather than an arithmetic or boolean expression". Every CALL spelling (BY CONTENT, BY
    /// VALUE, keyword-less) and every INVOKE argument asks it (kb/Work PB613, PB3101).
    /// <para>The parse node an operand lands in is not its meaning. <c>arithmeticExpression</c> subsumes a
    /// <c>dataReference</c> and every numeric literal, and the <c>{boolExprAhead()}?</c>-gated
    /// <c>booleanExpression</c> subsumes both, its leaf being <c>valueOperand</c> (<c>arithmeticExpression |
    /// nonNumericLiteral</c>). The predicate's scan runs to the statement's period, so in <c>USING BY CONTENT "AB"
    /// BY CONTENT B1 B-AND B2</c> the first argument reaches the boolean node on the second one's operator. A boolean
    /// node with no boolean operator therefore reduces to its bare <c>valueOperand</c> (its <see cref="SoleFactor"/>),
    /// BOTH legs: the CALL copy once recovered only the arithmetic leg, and "AB" then bound as nothing (PB238).</para>
    /// <para>It used to be written twice, <c>CallBinder.Gr8Classify</c> and an inline block in
    /// <c>OoBinder.OoBindInvocationArg</c>, and only the INVOKE copy folded a sole numeric literal. Pure: it reads
    /// parse contexts, resolves nothing and reports nothing. It has NO bound-tree twin, and must not regain one (kb/Work
    /// PB3760): the expression binder drops grouping parentheses, so a literal "recovered" from a bound expression took
    /// <c>(3)</c> for the literal 3. Each lane binds the <see cref="ArgumentOperand.SoleNumericLiteral"/> this answers as the
    /// literal operand (<c>-1.5E-3</c>, which the expression binder takes as a negation, included).</para>
    /// <para>⛔ THE REDUCTION NEVER CROSSES A GROUPING PARENTHESIS. A condition may unwrap one (§2023:8.8.4.2.1: parentheses
    /// around a simple condition change nothing, which is <see cref="UnwrapBareBool"/>'s job); an argument may not, because
    /// GR8's test is what the argument CONSISTS of. <c>(3)</c> and <c>(N)</c> held in the boolean node's
    /// <c>( booleanExpression )</c> factor are the arithmetic expression <see cref="ArgumentOperand.Grouped"/> names, as they
    /// are when no later B-operator steers them there; unwrapped, <c>(3)</c> was the literal 3 into a plain-group formal and
    /// <c>(N)</c> crossed BY REFERENCE, so the callee's store reached N (kb/Work PB3760 review R1-1). A parenthesized
    /// NONNUMERIC operand stays the boolean expression it is written as: <c>(B"1")</c> is "a boolean expression enclosed in
    /// parentheses" (§2023:8.8.2), never literal-2.</para></summary>
    public static ArgumentOperand Reduce(Core.LiteralContext? literal, Core.DataReferenceContext? reference,
        Core.BooleanExpressionContext? boolExpr, Core.ArithmeticExpressionContext? arith)
    {
        var nonNumeric = literal?.nonNumericLiteral();
        Core.ArithmeticExpressionContext? grouped = null;
        if (boolExpr is not null && SoleFactor(boolExpr) is { } factor)
        {
            if (factor.valueOperand() is { } bare)
            {
                boolExpr = null;
                arith = bare.arithmeticExpression();
                nonNumeric = bare.nonNumericLiteral();
            }
            else if (factor.booleanExpression() is { } inner && UnwrapBareBool(inner)?.arithmeticExpression() is { } content)
            {
                boolExpr = null;
                grouped = content;
            }
        }
        string? soleNumeric = arith is not null ? SoleOperand.NumericLiteralOrZero(arith) : null;
        return new(literal, nonNumeric, soleNumeric, reference ?? SoleOperand.DataRef(arith), boolExpr, arith, grouped);
    }

    /// <summary>The reduction of the ONE <c>expressionArgument</c> operand brace (kb/Work PB6437) — CALL's keyword-less and BY
    /// CONTENT operand, the INVOKE statement's, and the inline method invocation's argument — read off the rule that writes
    /// it once. Null (an argument written with another phrase) reduces to no operand. Its address-identifier arm is not an
    /// operand shape: the caller reads it first.</summary>
    public static ArgumentOperand Reduce(Core.ExpressionArgumentContext? argument) =>
        Reduce(argument?.literal(), null, argument?.booleanExpression(), argument?.arithmeticExpression());

    /// <summary>The single leaf <c>valueOperand</c> of a B-op-FREE boolean expression (walking single-child
    /// tiers and paren groups), for re-binding as a normal operand; null if the shape is not a bare operand.</summary>
    /// <remarks>THE discriminator for every <c>{boolExprAhead()}?</c>-gated alternative, not just this one:
    /// the predicate's scan is condition-shaped and may fire on a B-operator that belongs elsewhere in the
    /// statement, so a parse tree reaching a boolean alternative is not proof of a boolean expression. A
    /// non-null result means "this operand carries NO boolean operator and is a bare operand" — reduce it and
    /// bind it through the ordinary channel. An activation argument is reduced by <see cref="Reduce"/>
    /// instead, which stops at the grouping parentheses this walks through (fix-queue PB46, kb/Work PB613, PB3760).</remarks>
    public static Core.ValueOperandContext? UnwrapBareBool(Core.BooleanExpressionContext ctx) =>
        SoleFactor(ctx) switch
        {
            { } f when f.valueOperand() is { } vo => vo,
            { } f when f.booleanExpression() is { } inner => UnwrapBareBool(inner),   // ( … ) group
            _ => null,   // a B-NOT factor carries a B-op
        };

    /// <summary>The ONE <c>booleanFactor</c> of a boolean expression with no binary or shift operator, else null — the
    /// node <see cref="UnwrapBareBool"/> walks through and <see cref="Reduce"/> stops at.</summary>
    private static Core.BooleanFactorContext? SoleFactor(Core.BooleanExpressionContext ctx)
    {
        var xor = ctx.booleanXorTerm();
        if (xor.Length != 1) return null;
        var and = xor[0].booleanAndTerm();
        if (and.Length != 1) return null;
        var shift = and[0].booleanShiftTerm();
        // A bare operand has a single shift term with NO shift suffix (a shift op means it is a real expression).
        if (shift.Length != 1 || shift[0].booleanShiftSuffix().Length != 0) return null;
        return shift[0].booleanFactor();
    }
}
