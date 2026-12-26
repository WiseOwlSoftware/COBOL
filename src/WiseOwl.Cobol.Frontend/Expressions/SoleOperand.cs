// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Expressions;

using Core = CobolParserCore;

/// <summary>⛔ THE ONE "is this arithmetic expression a single unparenthesized primary?" DESCENT, for BOTH
/// assemblies.
///
/// <para>The reduction is load-bearing in three different rules at once: §2023:8.8.4.7.3 SR2's "a single data item …
/// and that name shall not be enclosed in parentheses", §2023:8.8.1.1's sole-vs-compound operand boundary, and the
/// compile-time-directive operand of §2023:7.3.11 / §2023:13.10.3. Any operator, unary sign, or enclosing parenthesis
/// gives some node on the way down more than one child and stops the descent — which is exactly what all three
/// rules mean by "single".</para>
///
/// <para>⚠ IT REPLACED SIX COPIES OF ITSELF, and the last two were in DIFFERENT ASSEMBLIES, which is why the
/// first collapse (four copies inside <c>ConditionBinder</c>) could not finish the job: a compiler-side
/// helper is unreachable from <c>CompileTimeExpressionEvaluator</c>, which lives one layer down in
/// <c>WiseOwl.Cobol.Frontend</c>. The descent operates on PARSE TREES and on nothing else, so the frontend is where
/// it belongs and both layers can read it. The fifth copy was <c>IntrinsicBinder.SoleDataReference</c>, an
/// independently-written tier-by-tier list-pattern version that agreed with the others by coincidence rather
/// than by construction; the sixth was this file's former twin inside the compile-time evaluator.</para>
/// <para>⛔ AND EVERY CALLER READS IT HERE, UNDER ITS OWN NAME. A seventh copy survived in
/// <c>SearchAllFormat2Rules</c> (the same tier-by-tier list walk, deciding SEARCH ALL Format 2's data-name positions),
/// and four forwarders (<c>ConditionBinder.SoleDataRef</c> / <c>SoleDataReference</c> / <c>SolePrimary</c>,
/// <c>IntrinsicBinder.SoleDataReference</c>, the evaluator's <c>SoleDataRef</c>) gave one question five names. The sole
/// function-call, OO-identifier, predefined-object and literal-or-ZERO reductions moved here from the condition binder
/// with them: they are this descent with a different accessor on the last line, and a parse-tree reduction has no
/// binder state to need.</para></summary>
public static class SoleOperand
{
    /// <summary>The sole unparenthesized <c>primaryExpression</c> of <paramref name="expr"/>, or
    /// <see langword="null"/> when the expression is compound, signed, or parenthesized (or absent).</summary>
    public static Core.PrimaryExpressionContext? Primary(Core.ArithmeticExpressionContext? expr) =>
        Unary(expr)?.primaryExpression();

    /// <summary>The sole <c>unaryExpression</c> of <paramref name="expr"/>, or <see langword="null"/> when the expression has an
    /// operator at the additive, multiplicative or power tier (or is absent). It is the same sole-child descent
    /// <see cref="Primary"/> makes, stopped one tier higher so a sign is still visible: a signed operand
    /// (<c>unaryExpression : addOp unaryExpression</c>) answers its unary node here and no primary there. The
    /// questions that read a sign — <see cref="NumericLiteral(Core.ArithmeticExpressionContext?)"/> and the COBOL-85
    /// signed-integer readers — ask it, so no caller walks the tiers itself.</summary>
    public static Core.UnaryExpressionContext? Unary(Core.ArithmeticExpressionContext? expr)
    {
        IParseTree? n = expr;
        if (n is null) return null;
        while (n is not Core.UnaryExpressionContext)
        {
            if (n.ChildCount != 1) return null;
            n = n.GetChild(0);
        }
        return (Core.UnaryExpressionContext)n;
    }

    /// <summary>The expression INSIDE the enclosing parentheses of <paramref name="expr"/> — through any number of
    /// them, <c>((X))</c> giving <c>X</c> — or <paramref name="expr"/> itself when it is not wholly enclosed. It is the
    /// one reading of a parenthesized operand for a caller whose rule says the parentheses change nothing:
    /// §2023:8.8.4.2.1 — "The inclusion in parentheses of simple conditions does not change the simple condition truth
    /// value" — makes <c>(X1)</c>, <c>(S1-OFF)</c> and <c>(BW)</c> the simple conditions <c>X1</c>, <c>S1-OFF</c> and
    /// <c>BW</c>. <see cref="Primary"/> is deliberately the OPPOSITE reading (§2023:8.8.4.7.3 SR2's "not
    /// enclosed in parentheses"), so the two are separate members and a caller names the rule it asks.</summary>
    public static Core.ArithmeticExpressionContext? Unparenthesized(Core.ArithmeticExpressionContext? expr)
    {
        // GROUPING-PAREN-ONLY: a primaryExpression parenthesis is always the arithmetic grouping one, never the
        // §2023:8.4.3.2.3 SR6 argument-list twin, which belongs to functionCall (its tokens are FNARG_LPAREN/RPAREN).
        while (Primary(expr) is { } p && p.LPAREN() is not null && p.arithmeticExpression() is { } inner)
            expr = inner;
        return expr;
    }

    /// <summary>Is <paramref name="expr"/> nothing but the figurative constant ZERO, within any enclosing parentheses:
    /// <c>(ZERO)</c>, or the ZERO inside a boolean expression's own parentheses? It is an arithmetic expression (§2023:8.8.1.1)
    /// and a boolean expression (§2023:8.8.2: ZERO is one, and so is "a boolean expression enclosed in parentheses"), so
    /// the operand beside it, or the receiver, says which. <c>(0)</c> is only the first.</summary>
    public static bool IsFigurativeZero(Core.ArithmeticExpressionContext? expr) =>
        Primary(Unparenthesized(expr))?.ZERO_ARITH() is not null;

    /// <summary>What <paramref name="expr"/> consists of (<see cref="SoleOperandForm"/>): the one reading of an operand that is an
    /// identifier or a literal when it is nothing else, and an arithmetic expression otherwise (§2023:14.9.4.4 GR8,
    /// §2023:14.9.23.4 GR4, §2023:14.9.13.4 GR1).</summary>
    public static SoleOperandForm FormOf(Core.ArithmeticExpressionContext expr)
    {
        if (Primary(expr) is { } primary)
        {
            if (primary.dataReference() is { } reference) return new SoleOperandForm.DataReference(reference);
            if (primary.functionCall() is { } function) return new SoleOperandForm.Function(function);
            if (((Antlr4.Runtime.ParserRuleContext?)primary.inlineMethodInvocation() ?? primary.objectView()) is { } identifier)
                return new SoleOperandForm.OoIdentifier(identifier);
            if (primary.selfAndSuper() is { } predefined) return new SoleOperandForm.PredefinedObject(predefined);
        }
        return NumericLiteralOrZero(expr) is { } literal ? new SoleOperandForm.NumericLiteral(literal) : new SoleOperandForm.Compound();
    }

    /// <summary>The sole <c>dataReference</c> primary of <paramref name="expr"/>, or null.</summary>
    public static Core.DataReferenceContext? DataRef(Core.ArithmeticExpressionContext? expr) =>
        Primary(expr)?.dataReference();

    /// <summary>The sole <c>functionCall</c> primary of <paramref name="expr"/> (no operators, signs or parentheses around
    /// it), or null — the function-identifier twin of <see cref="DataRef"/>. A function-identifier IS an identifier
    /// referencing a temporary data item whose category is the function's type (§2023:15.2), so a position that admits an
    /// identifier reads a sole one here before the expression spine.</summary>
    public static Core.FunctionCallContext? FunctionCall(Core.ArithmeticExpressionContext? expr) =>
        Primary(expr)?.functionCall();

    /// <summary>The sole primary of <paramref name="expr"/> when it is an OO identifier — an INLINE METHOD INVOCATION
    /// (§2023:8.4.3.1.2 Format 4), an object-view (Format 5) or SELF / SUPER (Format 6) — else
    /// null. The construct is an IDENTIFIER that <c>arithmeticExpression</c> subsumes, and a caller that reads the parse node
    /// instead of the meaning applies an expression rule to an identifier. Every consumer binds the answer through the ONE
    /// door, <c>OoIdentifierBinder.OoBindOoIdentifier</c>; a consumer whose rule treats SELF by name (SET Format 5, the INVOKE
    /// argument) asks <see cref="PredefinedObject"/> first. It only RECOGNIZES the shape: the edition question of the SELF
    /// and SUPER words is its consumers'.</summary>
    public static Antlr4.Runtime.ParserRuleContext? OoIdentifier(Core.ArithmeticExpressionContext? expr) =>
        Primary(expr) is { } p
            ? (Antlr4.Runtime.ParserRuleContext?)p.inlineMethodInvocation()
              ?? (Antlr4.Runtime.ParserRuleContext?)p.objectView() ?? p.selfAndSuper()
            : null;

    /// <summary>An expression that is nothing but SELF or [object-class-name-1 OF] SUPER (§2023:8.4.3.1.2 Format 6) — for
    /// the positions whose rules name SELF itself (§2023:14.9.39.3's SELF sender, §2023:14.8.2.3.3's SET-rule argument).</summary>
    public static Core.SelfAndSuperContext? PredefinedObject(Core.ArithmeticExpressionContext? expr) =>
        Primary(expr)?.selfAndSuper();

    /// <summary>The raw text of an arithmetic expression that CONSISTS OF a sole numeric literal — sign included — else
    /// null, with the figurative ZERO in an arithmetic context answering that literal's <c>"0"</c> (§2023:8.3.3.6.4 GR1).
    /// The literal half is <see cref="NumericLiteral(Core.ArithmeticExpressionContext?)"/>, deliberately NOT
    /// <see cref="Primary"/>: "consists of a single literal" puts an adjacent sign INSIDE the literal
    /// (§2023:8.3.3.3.2 SR2), where the single-data-item question makes it compound. ZERO has no sign to carry, so its
    /// half is the primary descent. The EVALUATE operand kind (§2023:14.9.13.4 GR1), the relation operand and the activation
    /// argument (§2023:14.9.4.4 GR8) ask it.</summary>
    public static string? NumericLiteralOrZero(Core.ArithmeticExpressionContext? expr) =>
        NumericLiteral(expr) ?? (Primary(expr)?.ZERO_ARITH() is not null ? "0" : null);

    /// <summary>The sole primary of <paramref name="expr"/> when it is an identifier that references a TEMPORARY rather than
    /// a declared data item — a function-identifier (§2023:8.4.3.1.2 Format 1's <c>FUNCTION</c> form), an inline method
    /// invocation (Format 4), an object-view (Format 5) or SELF / SUPER (Format 6) — else null. It is
    /// <see cref="DataRef"/>'s twin for the positions whose general format prints identifier beside arithmetic-expression
    /// and whose operand is an identifier whenever it is written as one (the SOURCE clause): §2023:15.2
    /// lets a function "be used anywhere a sending data item of that class and category may be specified".</summary>
    public static Antlr4.Runtime.ParserRuleContext? TemporaryIdentifier(Core.ArithmeticExpressionContext? expr) =>
        Primary(expr) is { } p
            ? (Antlr4.Runtime.ParserRuleContext?)p.functionCall() ?? p.inlineMethodInvocation()
              ?? (Antlr4.Runtime.ParserRuleContext?)p.objectView() ?? p.selfAndSuper()
            : null;

    /// <summary>⛔ THE ONE "does this operand CONSIST OF A SINGLE NUMERIC LITERAL?" TEST — the operand's literal
    /// text INCLUDING a leading sign, or <see langword="null"/> when the operand is anything else.
    ///
    /// <para><b>It is deliberately NOT <see cref="Primary"/>.</b> Every other member of this class answers
    /// §2023:8.8.4.7.3 SR2's question ("a single data item … not enclosed in parentheses"), for which a leading sign
    /// makes the operand compound. THIS one answers a different question, and §2023:8.3.3.3.2 SR2 gives it the
    /// opposite answer: "A literal shall not contain more than one sign character. If a sign is used, it shall
    /// appear as the leftmost character of the literal" — so a sign written ADJACENT to the digits is INSIDE the
    /// literal, and <c>-5</c> consists of a single literal. (There is no signed data reference and no signed
    /// function-identifier, which is why only the LITERAL member of the family diverges.) Routing this question
    /// through <see cref="Primary"/> is what classified <c>EVALUATE -5</c> as an arithmetic expression —
    /// accepting non-conforming source on one side of Table 15 and crashing conforming source on the other
    ///.</para>
    ///
    /// <para><b>Three clauses ask it, in three subsystems, in the same words.</b> §2023:7.3.11.4 GR5 — "If the operand
    /// of the DEFINE directive consists of a single numeric literal, that operand is treated as a literal, not as
    /// an arithmetic-expression"; §2023:13.10.3 SR1 for the CONSTANT clause; §2023:14.9.13.4 GR1 — "If an operand of the
    /// EVALUATE statement consists of a single literal, that operand is treated as a literal, not as an
    /// expression". §2023:8.8.4.2.1 asks it once more of a relation operand, where a sole numeric literal against an
    /// alphanumeric operand participates as its WRITTEN character form.</para>
    ///
    /// <para>The contiguity half is <see cref="ArithmeticFormationRules.SignIsPartOfLiteral"/>, so the spelling
    /// that makes <c>- -2</c> a permissible (unary, literal) pair in Table 3 and the spelling that makes
    /// <c>-5</c> a single literal here are ONE test: <c>-5</c> is a literal, <c>- 5</c> (separated) is a unary
    /// operator applied to one, and <c>- -5</c> is a unary operator applied to the literal <c>-5</c> — an
    /// expression under all three clauses, since it does not CONSIST OF a single literal.</para></summary>
    public static string? NumericLiteral(Core.ArithmeticExpressionContext? expr) => NumericLiteral(Unary(expr));

    /// <summary>The same question asked of a unary-tier operand directly — the VALUE clause's
    /// <c>valueClauseOperand : unaryExpression</c> slot, whose every format writes <i>literal-n</i> (§2023:13.18.63.2), so
    /// its operand is a literal only when it IS one: unsigned, or ONE sign abutting a bare numeric literal
    /// (<c>-5</c>). <c>--5</c>, <c>+-5</c> and <c>- 5</c> answer null (stripping
    /// any number of signs would let <c>VALUE --5</c> reach the C# backend as a decrement operator).</summary>
    public static string? NumericLiteral(Core.UnaryExpressionContext? u)
    {
        if (u is null) return null;
        if (u.addOp() is not { } sign)
            return u.primaryExpression()?.numericLiteral()?.GetText();     // unsigned, or a lexer-fused SIGNED_*LIT
        var operand = u.unaryExpression();
        return ArithmeticFormationRules.SignIsPartOfLiteral(sign.Stop, operand)
            ? sign.GetText() + operand!.GetText()
            : null;
    }
}
