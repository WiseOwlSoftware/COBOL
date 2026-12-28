// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The one reading of a COMPUTE right side that both general formats print.
///
/// <para><c>computeStatement</c> parses Format 1's <c>arithmeticExpression</c> first and falls to Format 2's
/// <c>booleanExpression</c> only when that fails (ISO §2023:14.9.8.2). A bare figurative <c>ZERO</c> (<c>ZEROS</c>,
/// <c>ZEROES</c>) is the one right side that fails the arithmetic alternative although §2023:8.8.1.1 makes it an arithmetic
/// expression ("An arithmetic expression may be … the figurative constant ZERO (ZEROS, ZEROES)"):
/// <c>ZeroTokenRewriter</c> leaves a ZERO that no operator or parenthesis touches figurative, and only the boolean
/// operand admits the figurative. So the <c>booleanExpression</c> alternative does not by itself select Format 2: a
/// sole figurative ZERO is written in both formats, and the receiver's class decides which one the statement is.</para>
///
/// <para>Two readers ask this, and must agree: the binder's Format 2 → Format 1 re-route
/// (<c>ArithmeticBinder.BindComputeBoolean</c>) and §2023:14.5.3.3's phrase association
/// (<see cref="ConditionalPhraseAssociation"/>'s COMPUTE selector), which lets the SIZE ERROR pair associate with a
/// COMPUTE whose right side may be Format 1. If they disagreed, the parse would refuse <c>COMPUTE X = ZERO ON SIZE ERROR
/// …</c> (COBOL2269) and move a nested COMPUTE's NOT ON SIZE ERROR to the enclosing statement.</para>
/// </summary>
public static class ComputeFormats
{
    /// <summary>The operand a parsed boolean right side consists of when it is a sole figurative ZERO (<c>ZERO</c> /
    /// <c>ZEROS</c> / <c>ZEROES</c>, and <c>ALL ZERO</c>, whose ALL is the figurative constant's optional word,
    /// §2023:8.3.3.6.2, and which the arithmetic operand's edition gate then reads), or null for
    /// anything else, including <c>ALL B"…"</c> (the ALL literal, §2023:8.3.3.6.3) and any boolean operator.</summary>
    public static CobolParserCore.NonNumericLiteralContext? SoleFigurativeZero(CobolParserCore.BooleanExpressionContext? b)
    {
        var literal = SoleNonNumericLiteral(b);
        return literal?.figurativeConstant()?.zeroWord() is not null ? literal : null;
    }

    /// <summary>Whether the edition prints COMPUTE Format 2 (boolean-compute): COBOL-2002 introduced boolean data and
    /// expressions (§2002:14.8.7 p1: the COMPUTE statement assigns the value of "an arithmetic or boolean expression";
    /// §2002:14.8.7.1 Format 2), so below it a boolean-expression alternative is never Format 2.</summary>
    [EditionDerived]
    public static bool PrintsBooleanFormat(EditionInfo edition) => ConstructRegistry.IsAvailable(edition, Constructs.BooleanData2002);

    /// <summary>The nonnumeric literal a parsed boolean right side consists of alone AND that is a Format 1 operand at
    /// <paramref name="edition"/>: a sole figurative ZERO, and any sole nonnumeric literal that is no operand of a boolean expression
    /// (<c>"12"</c>, SPACE). No format prints one of those, and the numeric receiver beside it says which was meant: it is refused as the
    /// non-numeric arithmetic operand it is (§2023:8.8.1.1, §1985:VI.6.2.1 p2). Below the editions that print Format 2 every sole
    /// nonnumeric literal is one. The one reading both the conditional-phrase selector (through <see cref="IsFormat1"/>) and the
    /// binder's re-route ask.</summary>
    public static CobolParserCore.NonNumericLiteralContext? SoleFormat1Literal(CobolParserCore.BooleanExpressionContext? b,
        EditionInfo edition) =>
        SoleNonNumericLiteral(b) is { } literal && (!PrintsBooleanFormat(edition) || !MayBeBoolean(literal)) ? literal : null;

    /// <summary>May the literal be an operand of a boolean expression and of no arithmetic one (§2023:8.8.2): a boolean literal, the ALL literal of
    /// one, a concatenation of them; or a word after ALL, whose declaration alone tells?</summary>
    private static bool MayBeBoolean(CobolParserCore.NonNumericLiteralContext literal) =>
        literal.figurativeConstant()?.cobolWord() is not null || Holds(literal, CobolLexer.BOOLLIT);

    private static bool Holds(Antlr4.Runtime.Tree.IParseTree node, int type)
    {
        if (node is Antlr4.Runtime.Tree.ITerminalNode word) return word.Symbol.Type == type;
        for (int i = 0; i < node.ChildCount; i++)
            if (Holds(node.GetChild(i), type)) return true;
        return false;
    }

    /// <summary>Whether a parsed boolean right side is written in Format 1 at <paramref name="edition"/>, so it selects no
    /// COMPUTE format and the SIZE ERROR pair may associate with the statement (§2023:14.5.3.3): below the editions that
    /// print Format 2 every such right side is (there is no boolean COMPUTE to select, and a boolean operator in it is
    /// refused as 1985 lacking it); from COBOL-2002 a <see cref="SoleFormat1Literal"/> is.</summary>
    public static bool IsFormat1(CobolParserCore.BooleanExpressionContext? b, EditionInfo edition) =>
        !PrintsBooleanFormat(edition) || SoleFormat1Literal(b, edition) is not null;

    /// <summary>The nonnumeric literal (a quoted or hexadecimal literal, a figurative constant, NULL) a parsed boolean
    /// right side consists of alone, within any enclosing parentheses, or null for any other right side. Below COBOL-2002,
    /// where the boolean alternative is no Format 2, the binder reads it as the arithmetic operand it was written as:
    /// `("5")` is "an arithmetic expression enclosed in parentheses" (§1985:VI.6.2.1 p1), and breaks
    /// §1985:VI.6.2.1's operand rule exactly as `"5"` does.</summary>
    public static CobolParserCore.NonNumericLiteralContext? SoleNonNumericLiteral(CobolParserCore.BooleanExpressionContext? b) =>
        SoleValueOperand(b)?.nonNumericLiteral();

    /// <summary>The value operand (an arithmetic expression or a nonnumeric literal) a parsed boolean right side consists of
    /// alone, within any enclosing parentheses, or null when it writes a boolean operator. The grammar makes the two cases
    /// exhaustive: a right side with one term at every tier and no shift is a <c>booleanFactor</c>, which is a B-NOT, a
    /// parenthesized expression (read through) or a value operand.</summary>
    public static CobolParserCore.ValueOperandContext? SoleValueOperand(CobolParserCore.BooleanExpressionContext? b)
    {
        for (; ; )
        {
            if (b?.booleanXorTerm() is not [{ } xor]) return null;
            if (xor.booleanAndTerm() is not [{ } and]) return null;
            if (and.booleanShiftTerm() is not [{ } shift]) return null;
            if (shift.booleanShiftSuffix().Length != 0) return null;
            if (shift.booleanFactor() is not { } factor) return null;
            if (factor.valueOperand() is { } value) return value;
            if (factor.B_NOT() is not null) return null;
            b = factor.booleanExpression();
        }
    }
}
