// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Expressions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⛔ IS THE OPERAND AHEAD A BOOLEAN EXPRESSION? The one reading of the token stream behind the grammar's two predicates,
/// <c>boolExprAhead</c> (one operand) and <c>boolRelationAhead</c> (the operands of one relation or simple condition).
/// <para>ISO §2023:8.8.2 lists what a boolean expression may be. Three of its forms are told from every other operand by
/// their own tokens: "a boolean expression preceded by a unary boolean operator", two operands with a binary or a shift
/// operator between them, and "a boolean expression enclosed in parentheses", whose content is one of the first two, or a
/// boolean literal, which is no operand of an arithmetic expression (§2023:8.8.1.1). An identifier, a literal or a
/// figurative constant alone is left to the operand's other alternatives: its category is a fact of the binder.</para>
/// <para>⛔ THE READING STEPS OVER WHOLE OPERANDS, so an operator counts only where it stands beside an operand of THIS
/// expression, at this expression's nesting level. An identifier is stepped over with its qualifiers, its subscripts and
/// reference modifier, a function-identifier with its argument list, and an inline method invocation with its arguments
/// (§2023:8.4.3.1.2): a boolean operator in an argument or a subscript belongs to that argument, and the class of
/// <c>FUNCTION INTEGER-OF-BOOLEAN(A B-OR B)</c> is the function's, numeric, whatever its argument is. The reading ends where
/// the operand ends (a comparison operator, the next operand of a list, a connective, a statement's verb), so no list of
/// the tokens that may follow an operand is kept. Which tokens begin an operand is the grammar's fact:
/// <c>BooleanExpressionLookaheadTests</c> holds <see cref="Atom"/> to FIRST(<c>valueOperand</c>).</para>
/// <para>It is a superset reading like the grammar it serves: an operand joined by an arithmetic operator is stepped over
/// with it, so <c>A + 1 B-AND B</c> parses as the boolean expression whose operand the binder then refuses by its
/// rule. One forward pass over the tokens by their stream index; nothing is changed or consumed.</para>
/// </summary>
internal ref struct BooleanExpressionLookahead
{
    private readonly ITokenStream _tokens;
    private IToken _token;

    private BooleanExpressionLookahead(ITokenStream tokens)
    {
        _tokens = tokens;
        _token = tokens.LT(1);
    }

    /// <summary>Is the next operand of <paramref name="tokens"/> a boolean expression? A <c>NOT</c> before it is the EVALUATE
    /// selection object's (<c>[NOT] boolean-expression-2</c>, §2023:14.9.13.2) and is stepped over.</summary>
    public static bool AtExpression(ITokenStream tokens)
    {
        var reader = new BooleanExpressionLookahead(tokens);
        reader.Take(CobolLexer.NOT);
        return reader.Expression();
    }

    /// <summary>Does the next relation or simple condition of <paramref name="tokens"/> hold a boolean expression, as its
    /// only operand (§2023:8.8.4.3.2) or on either side of its relational operator (§2023:8.8.4.2.2 Format 2)?</summary>
    public static bool AtRelation(ITokenStream tokens)
    {
        var reader = new BooleanExpressionLookahead(tokens);
        return reader.Expression() || (reader.ComparisonOperator() && reader.Expression());
    }

    private readonly int Type => _token.Type;

    /// <summary>Step to the next default-channel token; the end of the file is never passed.</summary>
    private void Advance() => _token = TokenSpan.NextDefault(_tokens, _token.TokenIndex) ?? _token;

    /// <summary>Step over the token here when it is a <paramref name="type"/>.</summary>
    private bool Take(int type) => Type == type && Step();

    private bool Step()
    {
        Advance();
        return true;
    }

    /// <summary>Is the expression here a boolean one? True at its first boolean operator; when false, the reader stands at the
    /// first token after the operand.</summary>
    private bool Expression()
    {
        while (true)
        {
            while (Type is CobolLexer.PLUS or CobolLexer.MINUS) Advance();
            if (BooleanOperatorTokens.IsPrefix(Type)) return StandsBeforeAnOperand();
            if (Type == CobolLexer.LPAREN)
            {
                if (Group()) return true;
            }
            else if (!Operand())
            {
                return false;
            }
            if (BooleanOperatorTokens.IsInfix(Type)) return true;
            if (Type is not (CobolLexer.PLUS or CobolLexer.MINUS or CobolLexer.STAR or CobolLexer.SLASH or CobolLexer.POWER)) return false;
            Advance();
        }
    }

    /// <summary>B-NOT is the operator only where an operand follows it: below COBOL-2002 it is a word a program may use, and
    /// <c>IF B-NOT = 5</c> with no such item declared names an undeclared item.</summary>
    private readonly bool StandsBeforeAnOperand()
    {
        var next = this;
        next.Advance();
        return next.Type == CobolLexer.LPAREN || BooleanOperatorTokens.IsPrefix(next.Type) || next.Operand();
    }

    /// <summary>Does the parenthesized group here hold a boolean expression (§2023:8.8.2, "a boolean expression enclosed in
    /// parentheses")? A boolean literal, or ALL and one, right after the parenthesis decides it. When false, the
    /// reader stands after the group, an arithmetic expression or a condition.</summary>
    private bool Group()
    {
        var literal = this;
        literal.Advance();
        literal.Take(CobolLexer.ALL);
        if (literal.Type == CobolLexer.BOOLLIT) return true;
        var content = this;
        content.Advance();
        if (content.Expression()) return true;
        Parentheses();
        return false;
    }

    /// <summary>Step over the parenthesized text here, and answer whether it holds a colon of its own (a reference modifier,
    /// §2023:8.4.3.3.2). A separator period ends an unbalanced one: none stands inside parentheses.</summary>
    private bool Parentheses()
    {
        bool colon = false;
        int depth = 0;
        do
        {
            switch (Type)
            {
                case CobolLexer.LPAREN or CobolLexer.FNARG_LPAREN or CobolLexer.REF_LPAREN: depth++; break;
                case CobolLexer.RPAREN or CobolLexer.FNARG_RPAREN or CobolLexer.REF_RPAREN: depth--; break;
                case CobolLexer.COLON: colon |= depth == 1; break;
                case CobolLexer.DOT or TokenConstants.EOF: return colon;
            }
            Advance();
        }
        while (depth > 0);
        return colon;
    }

    /// <summary>Step over one operand that is neither parenthesized nor signed: a literal, a figurative constant or an
    /// identifier of any format (§2023:8.4.3.1.2). False, and no step, at a token no operand begins with.</summary>
    private bool Operand()
    {
        if (!Atom()) return false;
        while (Take(CobolLexer.AMPERSAND) && Atom()) { }   // a concatenation expression (§2023:8.8.3) is one literal
        return true;
    }

    private bool Atom()
    {
        switch (Type)
        {
            case CobolLexer.ALL:                           // ALL literal, ALL symbolic-character, [ALL] ZERO
                Advance();
                return Literal() || Figurative() || Word();
            case CobolLexer.FUNCTION:
                Advance();
                Advance();                                 // the function's name, whatever token spells it
                Suffixes();
                return true;
            case CobolLexer.LENGTH or CobolLexer.SIGN or CobolLexer.SUM or CobolLexer.RANDOM
                or CobolLexer.LINAGE_COUNTER or CobolLexer.LINE_COUNTER or CobolLexer.PAGE_COUNTER
                or CobolLexer.SELF or CobolLexer.SUPER:
                Advance();
                Suffixes();
                return true;
            default:
                return Literal() || Figurative() || Word();
        }
    }

    /// <summary>Step over a literal, a comma decimal of several tokens included.</summary>
    private bool Literal()
    {
        int width = LiteralTokens.Types.Contains(Type) || Type is CobolLexer.SIGNED_INTEGERLIT or CobolLexer.SIGNED_DECIMALLIT
            ? 1
            : CobolParserCoreBase.NumericLiteralWidth(_token, _tokens);
        for (int i = 0; i < width; i++) Advance();
        return width > 0;
    }

    private bool Figurative() => Type is
        CobolLexer.ZERO or CobolLexer.ZEROS or CobolLexer.ZEROES or CobolParserCore.ZERO_ARITH
        or CobolLexer.SPACE or CobolLexer.SPACES or CobolLexer.HIGH_VALUE or CobolLexer.HIGH_VALUES
        or CobolLexer.LOW_VALUE or CobolLexer.LOW_VALUES or CobolLexer.QUOTE_ or CobolLexer.QUOTES or CobolLexer.NULL_
        && Step();

    /// <summary>Step over a user-defined word and what belongs to the identifier it begins. A context-sensitive word
    /// (§2023:8.10: CYCLE, STATEMENT) is a user-defined word in an operand.</summary>
    private bool Word()
    {
        if (!IsWord(Type)) return false;
        Advance();
        Suffixes();
        return true;
    }

    private static bool IsWord(int type) => type == CobolLexer.IDENTIFIER || ParserGrammarFacts.IsKeywordNameToken(type);

    /// <summary>Step over what follows an identifier's first word and belongs to it, in any order (the grammar's superset,
    /// whose refusals are the binder's): subscripts, arguments and a reference modifier; OF or IN with a qualifier or the
    /// object of a property; an object-view; the segments of an inline method invocation.</summary>
    private void Suffixes()
    {
        while (true)
        {
            switch (Type)
            {
                case CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN:
                    Parentheses();
                    break;
                case CobolLexer.LPAREN:                    // the identifier's only as a reference modifier, X (I) (1:4)
                    var group = this;
                    if (!group.Parentheses()) return;      // else the next operand of a list, F (X) (A + B)
                    this = group;
                    break;
                case CobolLexer.OF or CobolLexer.IN:
                    Advance();
                    Atom();
                    break;
                case CobolLexer.AS:                        // [FACTORY OF] class-name [ONLY] | interface-name | UNIVERSAL
                    Advance();
                    if (Take(CobolLexer.FACTORY)) Take(CobolLexer.OF);
                    Advance();
                    Take(CobolLexer.ONLY);
                    break;
                case CobolLexer.COLONCOLON:                // :: literal-1 [ ( argument … ) ]
                    Advance();
                    do
                    {
                        if (!Literal() && !Figurative() && IsWord(Type)) Advance();
                    }
                    while (Take(CobolLexer.AMPERSAND));
                    break;                                 // its argument list is the FNARG_LPAREN above
                default:
                    return;
            }
        }
    }

    /// <summary>Step over a relational operator in any spelling §2023:8.8.4.2.2 prints (the grammar's
    /// <c>comparisonOperator</c>). False when none stands here.</summary>
    private bool ComparisonOperator()
    {
        Take(CobolLexer.IS);
        Take(CobolLexer.NOT);
        switch (Type)
        {
            case CobolLexer.EQUALS or CobolLexer.NOTEQUAL or CobolLexer.LTEQUAL or CobolLexer.GTEQUAL or CobolLexer.LT or CobolLexer.GT:
                Advance();
                return true;
            case CobolLexer.EQUAL:
                Advance();
                Take(CobolLexer.TO);
                return true;
            case CobolLexer.GREATER or CobolLexer.LESS:
                Advance();
                Take(CobolLexer.THAN);
                var extended = this;                       // OR EQUAL TO; an OR with no EQUAL is the next connective
                if (extended.Take(CobolLexer.OR) && extended.Take(CobolLexer.EQUAL))
                {
                    extended.Take(CobolLexer.TO);
                    this = extended;
                }
                return true;
            default:
                return false;
        }
    }
}
