// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Expressions;

using Core = CobolParserCore;

/// <summary>⛔ THE INVALID PAIRS OF THE THREE COMBINATION TABLES THAT THE EXPRESSION TIERS REFUSE, NAMED. ISO §2023:8.8.1.2
/// Table 3 (arithmetic expressions), §2023:8.8.2 Table 4 (boolean expressions) and §2023:8.8.4.11.3 Table 5 (conditions)
/// each state which symbol may immediately follow which. The grammar's tiers refuse an operator or a right parenthesis
/// written where a table gives '—', so those cells arrive as syntax errors at the second symbol of the pair; this names the pair
/// and the table of the edition compiled at (COBOL1719, the code of the cells the tiers admit, which
/// <see cref="ArithmeticFormationRules"/> screens). One rule over the tokens for the three tables, because the cells are the same:
/// after a binary operator, a unary operator or a left parenthesis neither a binary operator nor a right parenthesis may stand.
/// <para>A binary operator that BEGINS an expression (<c>COMPUTE B = B-AND A</c>, <c>IF OR A = 1</c>) breaks the rule beside the
/// table: §2023:8.8.1.2 GR5 for arithmetic, §2023:8.8.2 SR1 for boolean, and for conditions the table's own column "May element be
/// first?". It is named after a word or symbol that an expression always follows.</para>
/// <para>The remaining '—' cells (an operand or a unary operator after an operand or a right parenthesis) end the statement
/// before the second symbol, which the statement's own refusal names (COBOL2269).</para></summary>
internal static class ExpressionSymbolPairs
{
    /// <summary>The kind of expression whose table states a pair.</summary>
    private enum Table { Arithmetic, Boolean, Condition }

    /// <summary>The invalid pair whose second symbol is <paramref name="second"/>, as the message of COBOL1719 states it, or
    /// null when the two adjacent tokens are no such pair. A pair of parentheses is an expression's only when the operator
    /// before it is; the parenthesis of an argument or subscript list belongs to no expression.</summary>
    internal static string? InvalidPairMessage(ITokenStream stream, IToken second, EditionInfo edition)
    {
        var secondTable = BinaryOperator(second, edition);
        if (secondTable is null && second.Type != Core.RPAREN) return null;
        if (Before(stream, second.TokenIndex) is not { } first) return null;

        Table table;
        if (OperatorTable(first, edition) is { } firstTable)
        {
            // Two operators of different tables stand in two expressions, one inside the other: no table pairs them.
            if (secondTable is { } other && other != firstTable) return null;
            if (secondTable is null && !ClosesAnExpression(stream, second)) return null;
            table = firstTable;
        }
        else if (first.Type == Core.LPAREN)
        {
            if ((secondTable ?? EnclosingOperator(stream, first, edition)) is not { } known) return null;
            table = known;
        }
        else
            return secondTable is { } begun && ExpressionFollows(first.Type, begun)
                ? $"{Beginning(begun, edition)}, and '{WrittenSource.Of(second)}' begins this one"
                : null;

        return $"{Citation(table, edition)}: the pair ('{WrittenSource.Of(first)}', '{WrittenSource.Of(second)}') is an invalid "
            + $"pair — {(second.Type == Core.RPAREN ? "a right parenthesis" : OperatorPhrase(table, edition))} may not immediately follow "
            + (first.Type == Core.LPAREN ? "a left parenthesis" : $"the operator '{WrittenSource.Of(first)}'");
    }

    /// <summary>The table and its title, as <paramref name="edition"/> numbers it.</summary>
    private static string Citation(Table table, EditionInfo edition) => table switch
    {
        Table.Arithmetic => edition.CiteRule("§1985:VI.6.2.3 SR3", "§2023:8.8.1.2 Table 3", y2002: "§2002:8.8.1.1 Table 4",
            y2014: "§2014:8.8.1.1 Table 4") + " (combinations of symbols in arithmetic expressions)",
        Table.Boolean => edition.CiteRuleFrom2002("§2002:8.8.2 Table 5", "§2023:8.8.2 Table 4", y2014: "§2014:8.8.2 Table 5")
            + " (combination of symbols in boolean expressions)",
        Table.Condition => edition.CiteRule("§1985:VI.6.3.2.3 Table 1", "§2023:8.8.4.11.3 Table 5", y2002: "§2002:8.8.4.2.3 Table 6",
            y2014: "§2014:8.8.4.2.3 Table 6") + " (combinations of conditions, logical operators, and parentheses)",
        _ => throw new ArgumentOutOfRangeException(nameof(table), table, "a table with no citation"),
    };

    /// <summary>What an expression may begin with, by the rule of <paramref name="edition"/>.</summary>
    private static string Beginning(Table table, EditionInfo edition) => table switch
    {
        Table.Arithmetic => "An arithmetic expression may begin only with '(', '+', '-', an identifier or a literal ("
            + edition.CiteRule("§1985:VI.6.2.3 SR4", "§2023:8.8.1.2 GR5", y2002: "§2002:8.8.1.1 SR5", y2014: "§2014:8.8.1.1 SR5") + ")",
        Table.Boolean => "A boolean expression shall begin with '(', B-NOT, an identifier or a literal ("
            + edition.CiteRuleFrom2002("§2002:8.8.2 SR1", "§2023:8.8.2 SR1", y2014: "§2014:8.8.2 SR1") + ")",
        Table.Condition => $"{OperatorPhrase(table, edition)} may not be the first element of a conditional expression ("
            + edition.CiteRule("§1985:VI.6.3.2.3 Table 1", "§2023:8.8.4.11.3 Table 5", y2002: "§2002:8.8.4.2.3 Table 6",
                y2014: "§2014:8.8.4.2.3 Table 6") + ")",
        _ => throw new ArgumentOutOfRangeException(nameof(table), table, "a table with no beginning rule"),
    };

    /// <summary>Does an expression of <paramref name="table"/>'s kind follow the token <paramref name="type"/> wherever it is written?
    /// A condition follows IF, UNTIL and WHEN; an arithmetic or boolean expression those and a relational operator or the '=' of
    /// COMPUTE.</summary>
    private static bool ExpressionFollows(int type, Table table) => type switch
    {
        Core.IF or Core.UNTIL or Core.WHEN => true,
        Core.EQUALS or Core.NOTEQUAL or Core.LTEQUAL or Core.GTEQUAL or Core.LT or Core.GT => table is not Table.Condition,
        _ => false,
    };

    private static string OperatorPhrase(Table table, EditionInfo edition) => table switch
    {
        Table.Arithmetic => "a binary arithmetic operator",
        Table.Boolean => "a boolean operator",
        Table.Condition => edition.Choose("AND or OR", "AND, OR or EXCLUSIVE-OR", y2002: "AND or OR", y2014: "AND or OR"),
        _ => throw new ArgumentOutOfRangeException(nameof(table), table, "a table with no operator"),
    };

    /// <summary>The table of a token that is always a BINARY operator, or null. '+' and '-' after an operator or a left
    /// parenthesis are unary, a pair the tables permit. The words of an operator an edition does not have are user-defined words
    /// there.</summary>
    private static Table? BinaryOperator(IToken token, EditionInfo edition) => token.Type switch
    {
        Core.STAR or Core.SLASH or Core.POWER => Table.Arithmetic,
        Core.B_AND or Core.B_OR or Core.B_XOR or Core.B_SHIFT_L or Core.B_SHIFT_R or Core.B_SHIFT_LC or Core.B_SHIFT_RC
            when IsReserved(token, edition) => Table.Boolean,
        Core.AND or Core.OR => Table.Condition,
        Core.XOR or Core.EXCLUSIVE_OR when IsReserved(token, edition) => Table.Condition,
        _ => null,
    };

    private static bool IsReserved(IToken token, EditionInfo edition) =>
        ReservedWords.Find(token.Text)?.IsReservedAt(edition.Year) == true;

    /// <summary>The table of an operator token, unary ones included, or null.</summary>
    private static Table? OperatorTable(IToken token, EditionInfo edition) => BinaryOperator(token, edition) ?? token.Type switch
    {
        Core.PLUS or Core.MINUS => Table.Arithmetic,
        Core.B_NOT when IsReserved(token, edition) => Table.Boolean,
        Core.NOT => Table.Condition,
        _ => (Table?)null,
    };

    /// <summary>Is <paramref name="close"/> the right parenthesis of a parenthesized expression, not of a list?</summary>
    private static bool ClosesAnExpression(ITokenStream stream, IToken close) =>
        OpenParenthesisAround(stream, close) is { Type: Core.LPAREN };

    /// <summary>The left parenthesis still open before <paramref name="token"/> in its sentence, of whichever kind, or null.</summary>
    internal static IToken? OpenParenthesisAround(ITokenStream stream, IToken token)
    {
        int closed = 0;
        for (var t = Before(stream, token.TokenIndex); t is not null && t.Type != Core.DOT; t = Before(stream, t.TokenIndex))
            if (IsRightParenthesis(t)) closed++;
            else if (t.Type is Core.LPAREN or Core.REF_LPAREN or Core.FNARG_LPAREN && closed-- == 0) return t;
        return null;
    }

    /// <summary>Is the left parenthesis that is open before <paramref name="token"/> closed at the token or after it, in its sentence?</summary>
    internal static bool IsClosedLater(ITokenStream stream, IToken token)
    {
        int opened = 0;
        for (int i = token.TokenIndex; stream.Get(i) is { } t && t.Type is not (Core.DOT or TokenConstants.EOF); i++)
            if (t.Channel != TokenConstants.DefaultChannel) continue;
            else if (IsRightParenthesis(t) && opened-- == 0) return true;
            else if (t.Type is Core.LPAREN or Core.REF_LPAREN or Core.FNARG_LPAREN) opened++;
        return false;
    }

    private static bool IsRightParenthesis(IToken token) => token.Type is Core.RPAREN or Core.FNARG_RPAREN or Core.REF_RPAREN;

    /// <summary>The table of the operator whose operand the left parenthesis <paramref name="open"/> begins, further left
    /// parentheses skipped, or null.</summary>
    private static Table? EnclosingOperator(ITokenStream stream, IToken open, EditionInfo edition)
    {
        var t = Before(stream, open.TokenIndex);
        while (t?.Type == Core.LPAREN) t = Before(stream, t.TokenIndex);
        return t is null ? null : OperatorTable(t, edition);
    }

    /// <summary>The token of the parse before the one at <paramref name="index"/>, or null.</summary>
    private static IToken? Before(ITokenStream stream, int index)
    {
        for (int i = index - 1; i >= 0; i--)
            if (stream.Get(i) is { Channel: TokenConstants.DefaultChannel } t) return t;
        return null;
    }
}
