// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The §2023:8.3.5 separator-context rules, decided once over the whole token stream from the SOURCE CHARACTERS around
/// each token:
/// <list type="bullet">
/// <item>rule 2, "The COBOL characters comma and semicolon, immediately followed by a space, are separators": a comma
/// or semicolon with no space after it is no separator, so <c>MOVE 1 TO N,M</c> names no second receiver
/// (<c>COBOL2631</c>);</item>
/// <item>rule 3, "The COBOL character period, when followed by a space, is a separator": <c>DISPLAY N.DISPLAY M</c>
/// ends no sentence (<c>COBOL2632</c>);</item>
/// <item>rule 5, "The opening delimiter shall be immediately preceded by a space, left parenthesis, or opening
/// pseudo-text delimiter. The closing delimiter shall be immediately followed by one of the separators space, comma,
/// semicolon, period, right parenthesis, or closing pseudo-text delimiter": <c>DISPLAY "AB"N</c>, <c>MOVE"AB" TO A</c>
/// and <c>W"AB"</c> beside a data item W (<c>COBOL2633</c>);</item>
/// <item>the three operator clauses that state their own separator context, §2023:8.7.1 "[the arithmetic operators are
/// COBOL characters] that shall be preceded by a space and followed by a space except that no space is required
/// between a left parenthesis and a unary operator or between a unary operator and a left parenthesis", §2023:8.7.3 "The
/// concatenation operator is the COBOL character '&amp;', which shall be immediately preceded and followed by a
/// separator space" and §2023:8.7.4 "The invocation operator is the two contiguous COBOL characters '::', which shall be
/// immediately preceded and followed by a separator space": <c>SPACE&amp;SPACE</c>, <c>O:: "M"</c>, <c>O ::"M"</c>,
/// <c>1*2</c>, <c>(A)+(B)</c> and <c>-Y</c> (<c>COBOL2993</c>). §2023:8.7.3 and §2023:8.7.4 are asked
/// by <see cref="Violations"/> over the token stream; §2023:8.7.1 by <see cref="ArithmeticOperatorViolations"/> over the
/// parse tree, because only the tree says whether a <c>+</c> or <c>-</c> is a binary operator, a unary operator or
/// no operator at all (a numeric literal's own sign, a <c>LINE PLUS</c> screen clause). At COBOL-85 the exception is
/// not there: §1985:VI.6.2.2 asks every arithmetic operator, unary ones included, for a space on both sides
/// (<see cref="EditionInfo.UnaryOperatorMayTouchParenthesis"/>);</item>
/// <item>at COBOL-85 only, the two condition operator clauses, §1985:VI.6.3.1.1 "A space must precede and follow each reserved
/// word comprising the relational operator" and §1985:VI.6.3.2 "The logical operators must be preceded by a space and followed
/// by a space" (<c>COBOL7672</c>), asked by <see cref="ConditionOperatorViolations"/> over the parse tree.</item>
/// </list>
/// </summary>
/// <remarks>
/// <para>Why post-lex, from the characters, and not in the grammar. The lexer skips the separator space, so the
/// parser sees the same token run whether or not a separator was written: <c>N,M</c> and <c>N, M</c>, <c>"AB"N</c>
/// and <c>"AB" N</c> are indistinguishable by the time any rule could ask. Every one of these rules is about the
/// character next to a token, and the token's own source indices say exactly where that is, so the decision is made
/// here, once per token, for every statement and entry at once: the check is not left to the parser's
/// recovery hint, which covers only the few statements whose parse the split happens to break ("Missing space before string
/// literal"). It is the sibling of <see cref="PictureSeparatorPeriodRule"/>, which decides the §2023:13.18.40.3 SR7
/// question at a PICTURE string's right edge the same way, and it is reported through the same listener.</para>
/// <para>The space-less comma of a numeric literal is not this rule's. Under DECIMAL-POINT IS COMMA the comma is a
/// numeric literal's decimal point (§2023:12.3.7.4 GR14a), and the lexer delivers <c>1,5</c> as INTEGERLIT COMMA
/// INTEGERLIT for the parser to assemble (a list region's signed <c>-1,5</c> is one SIGNED_DECIMALLIT token,
/// so no COMMA token reaches this rule for it); whether that literal is legal is the numeric-literal rules' question (the
/// binder's one normalizer reports a comma decimal point without the clause). So a comma touching a following digit,
/// with a digit or a separator before it, is left alone here. A semicolon is never a decimal point.</para>
/// <para>A period, comma or semicolon inside a literal or a PICTURE character-string is part of that token, never a
/// DOT / COMMA / SEMICOLON token, so rules 2 and 3 cannot misfire on one ("except when appearing in a literal", and
/// the PICMODE lexer owns the picture's own separators). A <c>;</c> with no space after it is a HIDDEN-channel token
/// (<c>SEMICOLON</c>) precisely so this rule can see it; the parser never does.</para>
/// <para>One report per boundary. An operator touching a literal breaks two rules at one boundary: §2023:8.3.5 SR5 for the
/// literal's delimiter and §2023:8.7.3 / §2023:8.7.4 for the operator. The operator's clause is the specific one (it names the
/// very character that touches), so the operator reports the boundary and the literal's delimiter check stands down
/// for it: <c>O ::"M"</c> is one COBOL2993, never a COBOL2633 beside it.</para>
/// <para>Edition-invariant: §2023:8.3.5's text, and COBOL-85's, carry no edition qualifier; §2023:8.7.3 and §2023:8.7.4 qualify no
/// edition either (the operators themselves are 2002 introductions, which <c>VersionConformancePass</c> gates on
/// recognition).</para>
/// </remarks>
public static class SeparatorRule
{
    /// <summary>Every §2023:8.3.5 rule 2 / 3 / 5 violation, and every §2023:8.7.3 / §2023:8.7.4 operator spacing violation, in
    /// <paramref name="tokens"/> (all channels, in source order), judged against <paramref name="text"/>, the exact character sequence the tokens were lexed from.</summary>
    public static IEnumerable<ScreenViolation> Violations(string text, IList<IToken> tokens, EditionInfo edition)
    {
        for (int i = 0; i < tokens.Count; i++)
        {
            var t = tokens[i];
            if (!ProgramText.Holds(t)) continue;   // a debugging line that is a comment, a precompiler block
            switch (t.Type)
            {
                case CobolLexer.AMPERSAND or CobolLexer.COLONCOLON:
                    if (OperatorSpacingMessage(text, t, edition) is { } message)
                        yield return Violation(t, DiagnosticCatalog.SeparatorOperatorSpacing, message);
                    break;
                case CobolLexer.COMMA or CobolLexer.SEMICOLON or CobolLexer.LIST_SEPARATOR or CobolLexer.DOT:
                    if (UnspacedSeparatorCharacter(text, t.StartIndex, edition) is { } unspaced)
                        yield return Violation(t, unspaced.Descriptor, unspaced.Message);
                    break;
                default:
                    if (!LiteralTokens.Types.Contains(t.Type)) break;
                    if (!IsOperatorTouching(tokens, i - 1, t.StartIndex - 1)
                        && OpeningDelimiterMessage(text, t.StartIndex, t.Text, edition) is { } opening)
                        yield return Violation(t, DiagnosticCatalog.SeparatorLiteralDelimiter, opening);
                    if (!IsOperatorTouching(tokens, i + 1, t.StopIndex + 1)
                        && ClosingDelimiterMessage(text, t.StopIndex, t.Text, edition) is { } closing)
                        yield return Violation(t, DiagnosticCatalog.SeparatorLiteralDelimiter, closing);
                    break;
            }
        }
    }

    private static ScreenViolation Violation(IToken at, DiagnosticDescriptor descriptor, string message) =>
        new(at, descriptor, message, RelaxedBy(descriptor));

    /// <summary>The register row that describes a separator <paramref name="descriptor"/> reports as missing. The tokens are the same with the
    /// separator and without it, so the relaxed reading is the parse as it stands.</summary>
    internal static RelaxedRule? RelaxedBy(DiagnosticDescriptor descriptor) =>
        descriptor == DiagnosticCatalog.SeparatorLiteralDelimiter ? RelaxedRules.SeparatorSpaceAtLiteral
        : descriptor == DiagnosticCatalog.SeparatorOperatorSpacing || descriptor == DiagnosticCatalog.SeparatorConditionOperatorSpacing
            ? RelaxedRules.SeparatorSpaceAtOperator
        : descriptor == DiagnosticCatalog.SeparatorCommaWithoutSpace ? RelaxedRules.SeparatorSpaceAfterComma
        : descriptor == DiagnosticCatalog.SeparatorPeriodWithoutSpace ? RelaxedRules.SeparatorSpaceAfterPeriod
        : null;

    /// <summary>The separators one literal breaks in a text no lexer has read: characters <paramref name="start"/> through
    /// <paramref name="stop"/> of <paramref name="text"/>, a closed literal the text-word scanner delimited. "Alphanumeric, boolean,
    /// and national literals" are among the elements that, with "the separators required to distinguish them", "shall be
    /// syntactically correct in the initial source text and library text" (§2002:7.1; §2014:7.2; §2023:7.2.1), so text
    /// manipulation asks this rule of the literals no token stream holds (<see cref="Preprocessor.InitialTextLiterals"/>), in the
    /// words <see cref="Violations"/> uses. This reading judges the literal alone, so two answers differ from the stream's: a
    /// period, comma or semicolon directly after the literal that is no separator is the literal's missing separator here (the
    /// stream has a token of its own for it), and an operator touching the literal does not stand in for its separator, because no
    /// report of the operator exists.</summary>
    internal static IEnumerable<(DiagnosticDescriptor Descriptor, string Message, int At)> LiteralViolations(string text, int start, int stop,
        EditionInfo edition)
    {
        string literal = text[start..(stop + 1)];
        if (OpeningDelimiterMessage(text, start, literal, edition) is { } opening)
            yield return (DiagnosticCatalog.SeparatorLiteralDelimiter, opening, start);
        if (ClosingDelimiterMessage(text, stop, literal, edition) is { } closing)
            yield return (DiagnosticCatalog.SeparatorLiteralDelimiter, closing, start);
        else if (UnspacedSeparatorCharacter(text, stop + 1, edition) is { } unspaced)
            yield return (unspaced.Descriptor, unspaced.Message, stop + 1);
    }

    /// <summary>Rules 2 and 3 for the character at <paramref name="at"/>: the violation when it is a comma, semicolon or period no
    /// space follows (a comma that is a numeric literal's decimal point apart), else null. A closing pseudo-text delimiter after it
    /// is as good as the space: §2023:8.3.5 SR8 makes the separator space before that separator optional, the reading
    /// <c>TextWordScanner</c> takes of <c>==STOP RUN.==</c>.</summary>
    private static (DiagnosticDescriptor Descriptor, string Message)? UnspacedSeparatorCharacter(string text, int at, EditionInfo edition)
    {
        int c = CharAt(text, at), next = CharAt(text, at + 1);
        if (c is not (',' or ';' or '.') || IsSeparatorSpace(next) || (next == '=' && CharAt(text, at + 2) == '=')) return null;
        if (c == '.')
            return (DiagnosticCatalog.SeparatorPeriodWithoutSpace,
                $"the period is not followed by a space, so it is not a separator period — "
                + $"{EditionInfo.Designated(edition.Cite("§1985:IV.4.2.1 SR3", "§2023:8.3.5 SR3", y2002: "§2002:8.3.2 SR3", y2014: "§2014:8.3.2 SR3"))} makes a period a separator only when a space follows it; write a space after it");
        if (c == ',' && IsDecimalComma(text, at)) return null;
        return (DiagnosticCatalog.SeparatorCommaWithoutSpace,
            $"the {(c == ',' ? "comma" : "semicolon")} is not immediately followed by a space, so it is not a separator — "
            + $"{EditionInfo.Designated(edition.Cite("§1985:IV.4.2.1 SR2", "§2023:8.3.5 SR2", y2002: "§2002:8.3.2 SR2", y2014: "§2014:8.3.2 SR2"))} makes a comma or semicolon a separator only when a space follows it; write a space "
            + "after it");
    }

    /// <summary>Rule 5 for the opening delimiter at <paramref name="start"/> of <paramref name="literal"/>: the message when no
    /// separator it admits precedes it, else null. A quotation symbol directly before an opening delimiter closed the literal before
    /// it, and that closing delimiter's report covers the boundary.</summary>
    private static string? OpeningDelimiterMessage(string text, int start, string literal, EditionInfo edition)
    {
        if (OpeningDelimiterSeparated(text, start)) return null;
        char before = (char)CharAt(text, start - 1);
        if (CobolSourceText.IsQuotationSymbol(before)) return null;
        return $"the literal {Abbreviated(literal)} begins immediately after '{before}' — "
            + $"{edition.CiteRuleByChain("§2023:8.3.5 SR5", y2002: "§2002:8.3.2 SR5", y2014: "§2014:8.3.2 SR5")} requires an opening delimiter to be immediately preceded by a space, a "
            + "left parenthesis or an opening pseudo-text delimiter";
    }

    /// <summary>Rule 5 for the closing delimiter at <paramref name="stop"/> of <paramref name="literal"/>: the message when no
    /// separator it admits follows it, else null.</summary>
    private static string? ClosingDelimiterMessage(string text, int stop, string literal, EditionInfo edition) =>
        ClosingDelimiterSeparated(text, stop) ? null
            : $"the literal {Abbreviated(literal)} is immediately followed by '{(char)CharAt(text, stop + 1)}' — "
              + $"{edition.CiteRuleByChain("§2023:8.3.5 SR5", y2002: "§2002:8.3.2 SR5", y2014: "§2014:8.3.2 SR5")} requires a closing delimiter to be immediately followed by a space, "
              + "comma, semicolon, period, right parenthesis or closing pseudo-text delimiter";

    /// <summary>Whether <paramref name="u"/> heads a literal-only slot rather than an arithmetic expression: the VALUE
    /// clauses' <c>valueClauseOperand : unaryExpression | …</c> parses its signs as unary operators (a superset parse), but
    /// the position admits a literal and nothing else, so a sign there is the literal's, `--5` is "more than one sign
    /// character" (§2023:8.3.3.3.2 SR2), <c>COBOL2155</c>, which the literal rules own, and no operator exists to be spaced.</summary>
    private static bool InLiteralSlot(Core.UnaryExpressionContext u)
    {
        IParseTree top = u;
        while (top.Parent is Core.UnaryExpressionContext outer) top = outer;
        return top.Parent is Core.ValueClauseOperandContext;
    }

    /// <summary>Is an operand written after the arithmetic operator that is child <paramref name="at"/> of <paramref name="expression"/>? An expression may end only with an operand or a right parenthesis (§2023:8.8.1.2 GR5).
    /// Where the parse failed at the operand, the tree may hold the operator without it: the missing operand is the fault there, and a hyphen that
    /// touches the word before it is that word's last character (<c>IF S = 5- DISPLAY S</c>), which <see cref="WordCharacterScreen"/>
    /// reports. This rule and that screen ask here, so each such character has one reading whatever the recovery left of the tree.</summary>
    internal static bool HasRightOperand(IParseTree expression, int at)
    {
        return at + 1 < expression.ChildCount && HoldsAWrittenToken(expression.GetChild(at + 1));

        static bool HoldsAWrittenToken(IParseTree node)
        {
            if (node is ITerminalNode token) return token is not IErrorNode && token.Symbol.StartIndex >= 0;
            for (int i = 0; i < node.ChildCount; i++) if (HoldsAWrittenToken(node.GetChild(i))) return true;
            return false;
        }
    }

    /// <summary>The §2023:8.7.3 / §2023:8.7.4 verdict on a concatenation or invocation operator: null when a separator space
    /// immediately precedes and follows it, otherwise the message naming the side (or sides) that touch.</summary>
    private static string? OperatorSpacingMessage(string text, IToken op, EditionInfo edition)
    {
        var (name, clause) = op.Type == CobolLexer.COLONCOLON
            ? ("invocation operator", edition.CiteFrom2002("§2002:8.7.4", "§2023:8.7.4", y2014: "§2014:8.7.4"))
            : ("concatenation operator", edition.CiteFrom2002("§2002:8.7.3", "§2023:8.7.3", y2014: "§2014:8.7.3"));
        return OperatorSpacingMessage(text, op, name, clause, parenthesisBefore: false, parenthesisAfter: false);
    }

    /// <summary>The one spacing verdict of the operator clauses (§2023:8.7.1, §2023:8.7.3, §2023:8.7.4): null when a separator space
    /// immediately precedes and follows <paramref name="op"/>, otherwise the message naming the side (or sides) that
    /// touch. <paramref name="parenthesisBefore"/> and <paramref name="parenthesisAfter"/> name the sides on which a left
    /// parenthesis stands in for the space: §2023:8.7.1's one exception (a unary arithmetic operator needs no space against a
    /// left parenthesis, on either side) and, at COBOL-85, the left parenthesis before a unary operator or a logical not that the
    /// determination D-85-OPERATOR-SPACING (<c>docs/conformance/3/</c>) admits. A comma or semicolon
    /// immediately followed by a space is "a separator that may be used anywhere the separator space is used"
    /// (§2023:8.3.5 SR2), so <c>1 *, 1</c> follows its operator with one, while <c>1 *,1</c> does not: that comma is the
    /// literal's decimal point (<see cref="IsDecimalComma"/>), no separator.</summary>
    private static string? OperatorSpacingMessage(string text, IToken op, string name, string clause,
        bool parenthesisBefore, bool parenthesisAfter)
    {
        bool before = IsSeparatorSpace(CharAt(text, op.StartIndex - 1))
            || (parenthesisBefore && CharAt(text, op.StartIndex - 1) == '(');
        int next = CharAt(text, op.StopIndex + 1);
        bool after = IsSeparatorSpace(next) || (parenthesisAfter && next == '(')
            || (next is ',' or ';' && IsSeparatorSpace(CharAt(text, op.StopIndex + 2)));   // §2023:8.3.5 SR2: usable anywhere the space is
        if (before && after) return null;
        var (missing, fix) = (before, after) switch
        {
            (false, false) => ("preceded or followed", "on both sides of it"),
            (false, true) => ("preceded", "before it"),
            _ => ("followed", "after it"),
        };
        const string spaceOrParenthesis = "a separator space or a left parenthesis";
        string what = (before, after) switch
        {
            (false, false) => parenthesisBefore && parenthesisAfter ? spaceOrParenthesis : "a separator space",
            (false, true) => parenthesisBefore ? spaceOrParenthesis : "a separator space",
            _ => parenthesisAfter ? spaceOrParenthesis : "a separator space",
        };
        return $"the {name} '{op.Text}' is not immediately {missing} by {what} — {EditionInfo.Designated(clause)} requires it to be "
            + $"immediately preceded and followed by {what}; write a space {fix}";
    }

    /// <summary>§2023:8.7.1, "[the arithmetic operators are COBOL characters] that shall be preceded by a space and followed
    /// by a space except that no space is required between a left parenthesis and a unary operator or between a unary
    /// operator and a left parenthesis", decided over the parse tree of <paramref name="tree"/>, lexed from
    /// <paramref name="text"/>, in source order.
    /// <para>Why the tree, when the rest of this class reads tokens. Whether a <c>+</c> or <c>-</c> is a binary
    /// operator (spaced on both sides), a unary operator (a left parenthesis may stand where the space does) or no
    /// operator at all is a question of grammar, not of the character beside it: <c>N -1</c> is a subtraction written
    /// without its second space, <c>-1</c> alone is a numeric literal whose sign is its leftmost character
    /// (§2023:8.3.3.3.2 SR2, the one contiguity test, <see cref="ArithmeticFormationRules.SignIsPartOfLiteral"/>), and the
    /// same <c>+</c> in <c>LINE + 1</c> is a screen clause's relative-line symbol. Only the expression tiers know, so the
    /// verdict is read off <c>addOp</c> / <c>mulOp</c> / <c>POWER</c> under <c>additiveExpression</c>,
    /// <c>multiplicativeExpression</c>, <c>powerExpression</c> (binary) and <c>unaryExpression</c> (unary): every
    /// arithmetic expression of every statement, subscript, reference modifier and function argument at once, with no
    /// consumer to forget. A hyphen touching a word that the tree did not make an operator is no operator at all but the
    /// edge of the word it touches (§2023:8.3.1, a character-string is delimited by separators), as is one the tree gave no right operand
    /// (<see cref="HasRightOperand"/>), which
    /// <see cref="WordCharacterScreen"/> names by §2023:8.3.2.1. The screen leaves every other <c>addOp</c> hyphen
    /// to this rule, so no boundary draws both reports; a sign in the VALUE clause's literal slot is neither's (the VALUE
    /// rules refuse <c>-A</c> there as no literal, COBOL1902).</para>
    /// <para>Tokens are judged by their own source indices, so the tree may come from the unit's text or from a
    /// directive operand lexed apart: each caller passes the text its tree was lexed from.</para></summary>
    public static IReadOnlyList<ScreenViolation> ArithmeticOperatorViolations(string text, IParseTree tree, EditionInfo edition)
    {
        List<ScreenViolation>? found = null;
        List<(int Start, int End)>? malformed = null;   // the character-strings FloatingLiteralWithoutPoint names, exponent sign included
        void Judge(IToken? op, string name, bool unary)
        {
            if (op is null || op.StartIndex < 0) return;   // a missing token of an error-recovered parse has no characters
            if (OperatorSpacingMessage(text, op, name, edition.Cite("§1985:VI.6.2.2", "§2023:8.7.1", y2002: "§2002:8.7.1", y2014: "§2014:8.7.1"),
                    parenthesisBefore: unary, parenthesisAfter: unary && edition.UnaryOperatorMayTouchParenthesis) is { } message)
                (found ??= []).Add(Violation(op, DiagnosticCatalog.SeparatorOperatorSpacing, message));
        }

        var pending = new Stack<IParseTree>();
        pending.Push(tree);
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            if (node is ITerminalNode) continue;
            switch (node)
            {
                case Core.AdditiveExpressionContext or Core.MultiplicativeExpressionContext or Core.PowerExpressionContext:
                    for (int i = 0; i < node.ChildCount; i++)
                        if (BinaryOperator(node.GetChild(i)) is { } op && HasRightOperand(node, i)) Judge(op, "binary arithmetic operator", unary: false);
                    break;
                case Core.UnaryExpressionContext u when u.addOp() is { } sign && HasRightOperand(u, 0) && !InLiteralSlot(u)
                        && !ArithmeticFormationRules.SignIsPartOfLiteral(sign.Start, u.unaryExpression()):
                    if (FloatingLiteralWithoutPoint(text, sign.Start, edition) is { } literal)
                    {
                        (found ??= []).Add(new(sign.Start, DiagnosticCatalog.FloatingLiteral, literal.Message));
                        (malformed ??= []).Add((sign.Start.StartIndex, literal.End));
                    }
                    else Judge(sign.Start, "unary arithmetic operator", unary: true);
                    break;
            }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
        static IToken? BinaryOperator(IParseTree child) => child switch
        {
            Core.AddOpContext or Core.MulOpContext => ((ParserRuleContext)child).Start,
            ITerminalNode { Symbol.Type: CobolLexer.POWER } and not IErrorNode => ((ITerminalNode)child).Symbol,
            _ => null,
        };

        if (found is null) return [];
        // The sign of the exponent (+1E+2) is no operator of an expression either: the report of its character-string covers it.
        if (malformed is not null)
            found.RemoveAll(v => v.Descriptor == DiagnosticCatalog.SeparatorOperatorSpacing
                && malformed.Any(m => v.Token.StartIndex >= m.Start && v.Token.StartIndex < m.End));
        found.Sort(static (a, b) => a.Token.StartIndex.CompareTo(b.Token.StartIndex));
        return found;
    }

    /// <summary>The message for, and the end of, a sign that begins a character-string written as a floating-point literal whose significand has no decimal
    /// point (<c>+1E2</c>, <c>-1E-2</c>), else null. The significand "may be signed and shall include a decimal point" (§2023:8.3.3.3.3 SR2),
    /// so the lexer makes no literal of it and the sign reaches the tree as an operator on the word <c>1E2</c>; the missing point is the
    /// fault to name, and a space after the sign is the other repair, where a data item of that name is meant. An edition without the
    /// floating-point literal has no such rule. Without a sign, <c>1E2</c> is a correctly formed word.</summary>
    private static (string Message, int End)? FloatingLiteralWithoutPoint(string text, IToken sign, EditionInfo edition)
    {
        if (!ConstructRegistry.IsAvailable(edition, Constructs.FloatingPointLiteral2002)) return null;
        int at = sign.StopIndex + 1, digits = at;
        while (char.IsAsciiDigit(At(at))) at++;
        if (at == digits || At(at) is not ('E' or 'e')) return null;
        int exponentSign = At(at + 1) is '+' or '-' ? 1 : 0, exponent = at + 1 + exponentSign, end = exponent;
        while (char.IsAsciiDigit(At(end))) end++;
        if (end == exponent || CobolCharacterRepertoire.IsWordCharacter(At(end))) return null;
        string written = text[sign.StartIndex..end], word = text[digits..end];
        return ($"'{written}' is no floating-point numeric literal: its significand '{text[sign.StartIndex..at]}' has no decimal point, and "
            + edition.CiteRuleFrom2002("§2002:8.3.1.2.2.2 SR2", "§2023:8.3.3.3.3 SR2", y2014: "§2014:8.3.1.2.2.2 SR2")
            + $" requires the significand to \"include a decimal point\"; write '{text[sign.StartIndex..at]}.0{text[at..end]}'"
            + (exponentSign == 0 ? $", or a space after the '{sign.Text}' if {word} is a data item" : ""), end);

        char At(int index) => (char)Math.Max(0, CharAt(text, index));
    }

    /// <summary>§1985:VI.6.3.1.1 and §1985:VI.6.3.2, "A space must precede and follow each reserved word comprising the
    /// relational operator" and "The logical operators must be preceded by a space and followed by a space", decided over the
    /// parse tree of <paramref name="tree"/>, lexed from <paramref name="text"/>, at the editions that state them (<see cref="EditionInfo.ConditionOperatorsNeedSeparatorSpaces"/>: COBOL-85 only, no later edition carries either sentence).
    /// <para>The sibling of <see cref="ArithmeticOperatorViolations"/> for the other two operator kinds, and for the same reason
    /// it reads the tree: the lexer skips the separator space, so <c>IF (A = 1)AND(B = 2)</c> and <c>IF N=M</c> are the token
    /// runs of their spaced spellings, and only the tree says which AND, OR or not is a logical connective and which tokens make
    /// up a relational operator (<c>GREATER THAN OR EQUAL TO</c> holds an OR that is no connective). A relation character is a
    /// special character word, so a reserved word (§1985:IV.4.2.2.1.3.1), and each of its tokens is judged like a word's. A left
    /// parenthesis stands in for the space only directly before a NOT (the determination D-85-OPERATOR-SPACING,
    /// <c>docs/conformance/3/</c>); on every other side of these operators it does not.</para></summary>
    public static IReadOnlyList<ScreenViolation> ConditionOperatorViolations(string text, IParseTree tree, EditionInfo edition)
    {
        if (!edition.ConditionOperatorsNeedSeparatorSpaces) return [];
        List<ScreenViolation>? found = null;
        void Judge(ITerminalNode word, string name, string clause, bool parenBefore = false)
        {
            var op = word.Symbol;
            if (op.StartIndex < 0) return;   // a missing token of an error-recovered parse has no characters
            // A token error recovery consumed (an IErrorNode, which the callers skip) is not the operator: the parse that
            // refused it already reported the cause, and judging it as an operator would cascade a spurious COBOL7672 onto
            // the next word, e.g. END-IF after a refused NOT NOT.
            if (OperatorSpacingMessage(text, op, name, clause, parenthesisBefore: parenBefore, parenthesisAfter: false) is { } message)
                (found ??= []).Add(Violation(op, DiagnosticCatalog.SeparatorConditionOperatorSpacing, message));
        }

        var pending = new Stack<IParseTree>();
        pending.Push(tree);
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            if (node is ITerminalNode) continue;
            switch (node)
            {
                case Core.ComparisonOperatorContext relational:
                    for (int i = 0; i < relational.ChildCount; i++)
                        if (relational.GetChild(i) is ITerminalNode word and not IErrorNode) Judge(word, "relational operator", "§1985:VI.6.3.1.1");
                    break;
                case Core.LogicalOrExpressionContext or Core.LogicalAndExpressionContext or Core.SucceedingAndExpressionContext
                        or Core.PartialExpressionContext or Core.PartialAndExpressionContext or Core.UnaryLogicalExpressionContext
                        or Core.NegatedAbbreviatedRelationContext:
                    for (int i = 0; i < node.ChildCount; i++)
                        if (node.GetChild(i) is ITerminalNode { Symbol.Type: CobolLexer.AND or CobolLexer.OR or CobolLexer.NOT } connective
                            and not IErrorNode)
                            Judge(connective, "logical operator", "§1985:VI.6.3.2", parenBefore: connective.Symbol.Type == CobolLexer.NOT);
                    break;
            }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
        if (found is null) return [];
        found.Sort(static (a, b) => a.Token.StartIndex.CompareTo(b.Token.StartIndex));
        return found;
    }

    /// <summary>Whether <paramref name="tokens"/>[<paramref name="at"/>] is a §2023:8.7.3 / §2023:8.7.4 operator whose own
    /// characters include <paramref name="boundary"/>: a boundary that operator's report already covers.</summary>
    private static bool IsOperatorTouching(IList<IToken> tokens, int at, int boundary) =>
        (uint)at < (uint)tokens.Count
        && tokens[at] is { Type: CobolLexer.AMPERSAND or CobolLexer.COLONCOLON } op
        && boundary >= op.StartIndex && boundary <= op.StopIndex;

    /// <summary>The source character at <paramref name="index"/>, or -1 before the first or after the last.</summary>
    public static int CharAt(string text, int index) => (uint)index < (uint)text.Length ? text[index] : -1;

    /// <summary>Rule 3 for the period token <paramref name="period"/>, read from the characters its own lexer read: "The
    /// COBOL character period, when followed by a space, is a separator". The question a reader of the token stream asks
    /// where a separator period ends a unit and any other period is text inside it (an embedded block's qualified SQL
    /// name, <c>T.A</c>: <see cref="EmbeddedBlockReading"/>). A token with no character source (a synthetic one)
    /// is taken as the separator its type says it stands for.</summary>
    public static bool IsSeparatorPeriod(IToken period)
    {
        if (period.InputStream is not { } chars) return true;
        int next = period.StopIndex + 1;
        return IsSeparatorSpace(next < chars.Size ? chars.GetText(Antlr4.Runtime.Misc.Interval.Of(next, next))[0] : -1);
    }

    /// <summary>The separator space as the lexer reads it, the characters of its skipped <c>WS</c> rule (the space and
    /// the line end: the line-entry stage leaves no tab or CR LF), or the start or end of the text,
    /// which no character-string can extend past.</summary>
    private static bool IsSeparatorSpace(int c) => c == -1 || CobolSpace.IsSeparator((char)c);

    /// <summary>§2023:8.3.5 SR5: space, left parenthesis, or the opening pseudo-text delimiter <c>==</c>.</summary>
    private static bool OpeningDelimiterSeparated(string text, int start)
    {
        int before = CharAt(text, start - 1);
        return IsSeparatorSpace(before) || before == '(' || (before == '=' && CharAt(text, start - 2) == '=');
    }

    /// <summary>§2023:8.3.5 SR5: space, comma, semicolon, period, right parenthesis, or the closing pseudo-text delimiter
    /// <c>==</c>. (A comma, semicolon or period with no space after it is rule 2's or 3's violation,
    /// <see cref="UnspacedSeparatorCharacter"/>.)</summary>
    private static bool ClosingDelimiterSeparated(string text, int stop)
    {
        int after = CharAt(text, stop + 1);
        return IsSeparatorSpace(after) || after is ',' or ';' or '.' or ')'
            || (after == '=' && CharAt(text, stop + 2) == '=');
    }

    /// <summary>A comma that is a numeric literal's decimal point under DECIMAL-POINT IS COMMA: a digit follows it, and a
    /// digit, an operator character, a left parenthesis or a separator space precedes it (<c>1,5</c>, <c>,5</c>,
    /// <c>-,5</c>, <c>*,5</c>, <c>=,5</c>). §2023:8.3.3.3.2 SR3 lets the decimal point be the leftmost character of a literal,
    /// so a literal that begins with it can follow anything that ends a character-string; an operator touching it is
    /// the operator's violation (§2023:8.7.1, <see cref="ArithmeticOperatorViolations"/>), and calling the comma a missing
    /// separator advises a space that changes the program's meaning: <c>1 *,1</c> is 1 times 0,1, and <c>1 *, 1</c>
    /// (conforming, clean) is 1 times 1.</summary>
    private static bool IsDecimalComma(string text, int at)
    {
        if (!char.IsAsciiDigit((char)Math.Max(0, CharAt(text, at + 1)))) return false;
        int before = CharAt(text, at - 1);
        return IsSeparatorSpace(before) || before is '+' or '-' or '*' or '/' or '=' or '<' or '>' or '('
            || char.IsAsciiDigit((char)Math.Max(0, before));
    }

    private static string Abbreviated(string raw) => CobolLiteral.Abbreviated(raw);
}
