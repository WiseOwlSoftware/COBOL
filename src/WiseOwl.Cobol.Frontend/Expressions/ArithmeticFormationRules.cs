// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Expressions;

using Core = CobolParserCore;

/// <summary>
/// The one screen for the two expression formation tables: ISO/IEC 1989:2023 §2023:8.8.1.2 Table 3 (arithmetic) and
/// §2023:8.8.2 Table 4 (boolean). Both tables state which ordered pairs of adjacent symbols are permissible; a '—' cell
/// is an invalid pair. Most cells are excluded structurally by the expression tiers, and this screen owns exactly
/// the cells the tiers still admit.
///
/// <para><b>The cells.</b> Of Table 3's thirteen invalid cells the grammar refuses ten. Six of them have an operator or a right
/// parenthesis as their second symbol, (binop,binop) <c>A + * B</c>, (binop,')') <c>(A + )</c>, (unary,binop)
/// <c>- * A</c>, (unary,')') <c>( - )</c>, ('(',binop) <c>( * A )</c> and ('(',')') <c>( )</c>: the syntax error is at that symbol and
/// <see cref="ExpressionSymbolPairs"/> names the pair, with Table 4's and the conditions table's like cells. In the
/// other four, (ident,ident) <c>A B</c>, (')',ident) <c>(A) B</c>, (')',unary) and (')','(') <c>(A) (B)</c>, the expression ends
/// before the second symbol, and the statement's own refusal stands. (ident,'(') and (ident,unary)
/// are not producible as an arithmetic pair at all: COBOL's own reference syntax reads a '(' after an identifier
/// as a subscript or reference-modifier, and a '+' or '-' there is the binary operator. What the grammar admits is one cell, <b>(unary, unary)</b>, and it is this
/// class's. Table 4's counterparts are <b>(B-NOT, B-NOT)</b>,
/// admitted by <c>booleanFactor</c>'s self-recursion, and the <b>boolean-shift-operator row</b>, whose only
/// permissible second symbol is an identifier or literal (rule 5's integer operand), admitted wider by
/// <c>booleanShiftSuffix</c>'s <c>arithmeticExpression</c> count (<see cref="ShiftCountNotSoleOperand"/>).</para>
///
/// <para><b>Why a screen and not a grammar tier.</b> §2023:8.8.4.11.3's Table 5 excludes its identical cell
/// structurally, because <c>unaryLogicalExpression</c> is not self-recursive. Table 3 cannot take
/// that shape, because of a property of the lexer:
/// §2023:8.3.3.3.2 SR2 makes a leading sign part of a numeric literal ("A fixed-point numeric literal is a
/// character-string … If a sign is used, it shall appear as the leftmost character of the literal"), and a
/// character-string is contiguous, so <c>- -2</c> is (unary, literal) = <b>P, permissible</b>, while <c>- - 2</c>
/// is (unary, unary) = invalid. In the DEFAULT lexer mode both spellings produce the same token sequence
/// (MINUS MINUS INTEGERLIT); the SIGNED_INTEGERLIT / SIGNED_DECIMALLIT twins that encode the adjacency exist only
/// in the FUNCTION-argument and subscript regions. A grammar tier therefore cannot separate the legal spelling
/// from the illegal one, and a tier that rejected both would reject legal source: the worse failure. Token
/// positions do carry the distinction, so the rule is applied here, over the parse tree, with the adjacency read
/// off the token stream.
/// </para>
///
/// <para><b>Why it is shared and consumer-generic</b> (the <see cref="BooleanExpressionResolver"/> pattern): the
/// same rule covers three evaluating paths, <c>ArithmeticExpressionBinder.BindExprCore</c> in the compiler, and
/// <c>CompileTimeExpressionEvaluator.EvalArith</c> and its <c>SoleNumericLiteral</c> literal-reclassification
/// probe in the frontend. Rather than a gate copied into each, the rule is screened once per tree (the compiler's
/// <c>ExpressionFormationPass</c>, the evaluator before it evaluates an operand). This class lives in the frontend
/// because the compile-time evaluator runs during compiler-directive processing, before any compiler pass exists;
/// it reports through a caller-supplied sink so each consumer keeps its own diagnostic code.</para>
/// </summary>
public static class ArithmeticFormationRules
{
    /// <summary>The Table 3 message of <paramref name="edition"/> (§2023:8.8.1.2 Table 3, or at COBOL-85 the table of
    /// §1985:VI.6.2.3 SR3) quoting the table and naming the two symbols of the invalid pair.</summary>
    public static string StackedUnaryMessage(EditionInfo edition) =>
        $"{edition.CiteRule("§1985:VI.6.2.3 SR3", "§2023:8.8.1.2 Table 3", y2002: "§2002:8.8.1.1 Table 4", y2014: "§2014:8.8.1.1 Table 4")} (combinations of symbols in arithmetic expressions): the pair "
        + "(unary '+' or '−', unary '+' or '−') is an invalid pair — a unary operator may not be immediately "
        + "followed by another unary operator. Note that a sign written ADJACENT to the digits is part of the "
        + $"numeric literal ({edition.Cite("§1985:IV.4.2.2.2.2 SR2", "§2023:8.3.3.3.2 SR2", y2002: "§2002:8.3.1.2.2.1 SR2", y2014: "§2014:8.3.1.2.2.1 SR2")}), so '- -2' is the permissible (unary, literal) pair; only a "
        + "SEPARATED second sign is a second unary operator";

    /// <summary>The §2023:8.8.2 Table 4 message: the boolean counterpart of the same cell, as the edition numbers the
    /// two tables (§2002 and §2014 print them as Table 5 and Table 6).</summary>
    public static string StackedNotMessage(EditionInfo edition) =>
        "ISO " + edition.CiteFrom2002("§2002:8.8.2 Table 5", "§2023:8.8.2 Table 4", y2014: "§2014:8.8.2 Table 5")
        + " (combination of symbols in boolean expressions): the pair (B-NOT, B-NOT) is an "
        + "invalid pair — B-NOT may not be immediately followed by another B-NOT. ("
        + edition.CiteFrom2002("§2002:8.8.4.2.3's Table 6", "§2023:8.8.4.11.3's Table 5", y2014: "§2014:8.8.4.2.3's Table 6")
        + " states the same restriction for conditions outright: \"the pair 'NOT NOT' is not permissible\".)";

    /// <summary>Screen every expression under <paramref name="tree"/> with a plain recursive walk. This is the
    /// convenience entry for a consumer that has no traversal of its own: the frontend's compile-time evaluator,
    /// which is handed one expression at a time. The compiler consumer does not use it: its
    /// <c>ExpressionFormationPass</c> registers handlers on the fused rule walk, positions the diagnostic cursor
    /// itself and calls the per-node tests (<see cref="StackedUnarySign"/>, <see cref="StackedNot"/>,
    /// <see cref="ShiftCountNotSoleOperand"/>) directly. The rule is those per-node tests; this is only a way to
    /// reach them.</summary>
    /// <param name="tree">The parse tree to screen; null is a no-op.</param>
    /// <param name="report">Receives the offending token and the message. The CODE is the caller's.</param>
    /// <param name="edition">The edition in force, whose own rule each message cites.</param>
    public static void Check(IParseTree? tree, Action<IToken, string> report, EditionInfo edition)
    {
        if (tree is null) return;
        switch (tree)
        {
            case Core.UnaryExpressionContext u when StackedUnarySign(u) is { } sign:
                report(sign, StackedUnaryMessage(edition));
                break;
            case Core.BooleanFactorContext bf when StackedNot(bf) is { } not:
                report(not, StackedNotMessage(edition));
                break;
            case Core.BooleanShiftSuffixContext shift when ShiftCountNotSoleOperand(shift) is { } count:
                report(count, ShiftCountMessage(shift));
                break;
        }
        for (int i = 0; i < tree.ChildCount; i++) Check(tree.GetChild(i), report, edition);
    }

    /// <summary>The §2023:8.8.2 Table 4 (B-NOT, B-NOT) test. <c>booleanFactor : B_NOT booleanFactor | …</c>
    /// self-recurses, so <c>B-NOT B-NOT x</c> parses; Table 4's B-NOT row gives its B-NOT column '—'. Returns the
    /// second B-NOT's token, else null. There is no literal-sign subtlety here (B-NOT is a reserved word and can
    /// never be part of an operand) so the nesting alone decides.</summary>
    public static IToken? StackedNot(Core.BooleanFactorContext bf) =>
        bf.B_NOT() is not null && bf.booleanFactor()?.B_NOT() is { } second ? second.Symbol : null;

    /// <summary>The §2023:8.8.2 Table 4 shift-operator row, with rule 2's ending and rule 5's operand.
    /// Table 4 permits exactly one symbol after B-SHIFT-L / B-SHIFT-R / B-SHIFT-LC / B-SHIFT-RC
    /// ("Identifier or literal") and rule 5 makes it "an integer operand"; rule 2 then requires the expression to
    /// END there (or continue with a boolean operator / ')'). The grammar parses the count as a whole
    /// <c>arithmeticExpression</c>, so a parenthesized count <c>(1)</c> (the invalid (shift, '(') cell), a signed
    /// operator <c>- 1</c> (a unary operator is no Table 4 symbol at all) and a compound count <c>1 + 1</c> (an
    /// arithmetic operator where rule 2 requires the end) all parse. Returns the count's first token when the count
    /// is not a single identifier or literal, else null.
    /// <para><b>Why a screen and not a narrower grammar rule</b>, the same measured lexer fact as
    /// <see cref="StackedUnarySign"/>: a signed integer literal <c>-1</c> is an integer literal (§2023:5.5 SR2a routes
    /// to §2023:8.3.3.3.2, which admits the leftmost sign) while <c>- 1</c> is a unary operator, and the default-mode
    /// lexer emits MINUS INTEGERLIT for both. Only the token positions separate them, through
    /// <see cref="SoleOperand.NumericLiteral(Core.ArithmeticExpressionContext?)"/>'s contiguity test, so the one rule that must read positions owns
    /// the whole cell rather than splitting it between a grammar tier and a screen. Whether the single operand is
    /// an INTEGER (an integer literal, an integer data item, an integer function, §2023:5.5 SR2) is a binding fact
    /// each lane asks after this: the runtime binder through the one integer classifier, the compile-time
    /// evaluator through the literal's form.</para></summary>
    public static IToken? ShiftCountNotSoleOperand(Core.BooleanShiftSuffixContext shift)
    {
        var count = shift.arithmeticExpression();
        if (count is null) return null;                                   // an already-errored parse
        if (SoleOperand.NumericLiteral(count) is not null) return null;   // a literal, its sign contiguous (§2023:8.3.3.3.2 SR2)
        // An identifier, a data reference, a function-identifier or an inline method invocation (§2023:8.4.3.1.2),
        // or the figurative ZERO the token rewriter hands an arithmetic slot. A parenthesized primary is the
        // invalid (shift, '(') pair.
        return SoleOperand.Primary(count) is { } primary && primary.arithmeticExpression() is null ? null : count.Start;
    }

    /// <summary>The §2023:8.8.2 Table 4 / rule 5 message for a shift count that is not a single identifier or literal.</summary>
    public static string ShiftCountMessage(Core.BooleanShiftSuffixContext shift) =>
        $"ISO §2023:8.8.2 SR5 and Table 4 (combination of symbols in boolean expressions): the second operand of "
        + $"{WrittenSource.Of(shift.GetChild(0))} shall be an integer operand, and the only symbol Table 4 permits after a "
        + $"boolean shift operator is a single identifier or literal — '{Parsing.WrittenSource.Of(shift.arithmeticExpression())}' is "
        + "an arithmetic expression. A parenthesized count or a separated sign is an invalid pair, and an arithmetic "
        + "operator cannot follow the count (rule 2: the expression ends with the integer operand, ')' or a boolean "
        + "operator)";

    /// <summary>The §2023:8.8.1.2 Table 3 (unary, unary) test. Returns the second sign's token when this
    /// <c>unaryExpression</c> is a unary operator immediately followed by another unary operator, else null.
    ///
    /// <para>The whole subtlety is the second sign: <c>unaryExpression : addOp unaryExpression |
    /// primaryExpression</c> nests, so a nested <c>addOp</c> is present for both <c>- - 2</c> (two unary
    /// operators, invalid) and <c>- -2</c> (a unary operator then a signed numeric literal, permissible,
    /// row 'Unary + or −' × column 'Identifier or literal' = P). The trees are identical because the default-mode
    /// lexer emits MINUS MINUS INTEGERLIT for both. §2023:8.3.3.3.2 SR2 decides between them, and its criterion is
    /// contiguity, the literal is "a character-string", and a space is a separator (§2023:8.3.5), so the test is
    /// whether the second sign abuts a numeric literal that is the whole operand.</para></summary>
    public static IToken? StackedUnarySign(Core.UnaryExpressionContext u)
    {
        if (u.addOp() is null) return null;                       // not a unary operator at all
        if (u.unaryExpression() is not { } inner) return null;    // operand is a primary: nothing stacked
        if (inner.addOp() is not { } innerSign) return null;      // operand is not itself signed
        return SignIsPartOfLiteral(innerSign.Stop, inner.unaryExpression()) ? null : innerSign.Start;
    }

    /// <summary>The one §2023:8.3.3.3.2 rule-2 test,"A literal shall not contain more than one sign character.
    /// If a sign is used, it shall appear as the leftmost character of the literal." The sign is part of the
    /// numeric literal exactly when the literal is one contiguous character-string, the sign's last character
    /// immediately precedes the literal's first, on the same line, and the operand is that literal alone (an
    /// operator, a second sign, or a parenthesis anywhere in the operand means the sign governs an expression,
    /// not a literal, and is therefore a unary operator).
    /// <para>Two rules consult it, and they are the two halves of the same fact. <see cref="StackedUnarySign"/>
    /// asks it to separate Table 3's permissible <c>- -2</c> (unary, literal) from its invalid <c>- - 2</c>
    /// (unary, unary); <see cref="SoleOperand.NumericLiteral(Core.ArithmeticExpressionContext?)"/> asks it to decide whether an operand "consists
    /// of a single literal": the question §2023:7.3.11.4 GR5 (DEFINE), §2023:13.10.3 SR1 (CONSTANT) and §2023:14.9.13.4 GR1
    /// (EVALUATE) each ask in their own words. A second copy of the contiguity test is how a signed literal
    /// becomes an arithmetic expression on one path and a literal on another.</para></summary>
    public static bool SignIsPartOfLiteral(IToken sign, Core.UnaryExpressionContext? operand)
    {
        if (operand?.primaryExpression() is not { } primary) return false;
        if (!SignAbuts(sign, primary.Start)) return false;   // separated ⇒ unary
        // The operand must be the bare literal. `- -2 * 3` reaches here with primary = 2 only, so the spine test is
        // over `primary` itself.
        return IsBareNumericLiteral(primary);
    }

    /// <summary>Whether a primary is a bare numeric literal: its sole-child spine ends at the numeric literal
    /// core (no parenthesis, identifier or function on the way down).</summary>
    private static bool IsBareNumericLiteral(Core.PrimaryExpressionContext primary)
    {
        IParseTree n = primary;
        while (n.ChildCount == 1) n = n.GetChild(0);
        return n is Core.NumericLiteralCoreContext or ITerminalNode { Parent: Core.NumericLiteralCoreContext };
    }

    /// <summary>The one contiguity test of §2023:8.3.3.3.2 SR2,the sign and the literal's first character are
    /// one character-string exactly when the sign's last character index immediately precedes the literal's first
    /// on the input stream (a space, and equally a line break, is a separator, §2023:8.3.5). Measured on the tokens'
    /// stream indices, never on <c>GetText()</c>, which concatenates a node's tokens with the whitespace stripped
    /// so <c>- 5</c> and <c>-5</c> read back alike. <see cref="SignIsPartOfLiteral"/> asks it of an arithmetic
    /// operand; <c>LiteralScreen</c> asks it of every signed literal slot (<c>signedNumericLiteral</c>,
    /// <c>signedIntegerLiteral</c>, the error production's <c>residueOpening</c>), <c>SignedIntegerLiteral.Read</c> of the
    /// one it reads and <c>ZeroTokenRewriter</c> of the sign after a ZERO.</summary>
    public static bool SignAbuts(IToken sign, IToken first) => TokenSpan.Abut(sign, first);

    /// <summary>§2023:8.3.3.3.2 SR2 as written, for every diagnostic that cites it, in the words and the citation of the
    /// edition in force: COBOL-85 states it as "A literal must not contain more than one sign character"
    /// (§1985:IV.4.2.2.2.2 SR2).</summary>
    public static string SignRuleQuote(EditionInfo edition) => edition.Cite(
        "\"A literal must not contain more than one sign character. If a sign is used, it must appear as the leftmost "
        + "character of the literal\" (§1985:IV.4.2.2.2.2 SR2)",
        SignRuleQuote2023, y2002: SignRuleQuoteWords + " (ISO §2002:8.3.1.2.2.1 SR2)",
        y2014: SignRuleQuoteWords + " (ISO §2014:8.3.1.2.2.1 item 2)");

    /// <summary>§2023:8.3.3.3.2 SR2's words, which §2002:8.3.1.2.2.1 SR2 and §2014:8.3.1.2.2.1 item 2 print the same.</summary>
    private const string SignRuleQuoteWords = "\"A literal shall not contain more than one sign character. If a sign is "
        + "used, it shall appear as the leftmost character of the literal\"";

    private const string SignRuleQuote2023 = SignRuleQuoteWords + " (ISO §2023:8.3.3.3.2 2))";

    /// <summary>What is wrong with a unary-tier operand written as signs in front of a bare numeric literal, where
    /// the position admits only a literal (no arithmetic expression) ("it contains more than one sign character"
    /// for <c>--5</c> / <c>+-5</c>, "its sign is separated from its digits" for <c>- 5</c>) or null when the
    /// operand is not that shape or is a well-formed signed literal. The shape test is
    /// <see cref="SignIsPartOfLiteral"/>'s own: the innermost operand must be a bare numeric literal.</summary>
    public static string? SignedLiteralViolation(Core.UnaryExpressionContext u)
    {
        if (u.addOp() is null) return null;
        int signs = 0;
        IToken lastSign = u.Start;
        var cur = u;
        while (cur.addOp() is { } s)
        {
            signs++;
            lastSign = s.Stop;
            if (cur.unaryExpression() is not { } inner) return null;
            cur = inner;
        }
        if (cur.primaryExpression() is not { } primary || !IsBareNumericLiteral(primary)) return null;
        return signs > 1 ? "it contains more than one sign character"
            : !SignAbuts(lastSign, primary.Start) ? "its sign is separated from its digits"
            : null;
    }
}
