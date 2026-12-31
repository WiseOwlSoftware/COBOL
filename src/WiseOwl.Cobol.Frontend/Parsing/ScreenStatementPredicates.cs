// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The vendors' ACCEPT and DISPLAY at a screen position (docs/conformance §3.2: <see cref="ExtensionIds.PositionedDisplay"/>,
/// <see cref="ExtensionIds.PositionedAccept"/>) told from the standard's statements. The standard's screen format has one operand, a screen-name; the vendors' has
/// literals and data items, each with a position and attributes of its own. So a statement is the vendors' when it writes a position or an option and its first operand
/// is no screen-name. A predicate type of the parser (<see cref="CobolParserCoreBase.ScreenStatements"/>); the grammar's predicate actions call it.
/// </summary>
internal sealed class ScreenStatementPredicates(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>Whether the DISPLAY ahead is the vendors' at a screen position.</summary>
    internal bool displayHere() =>
        TokenStream.LA(1) == CobolLexer.DISPLAY && (Opens(TokenStream.LA(2)) || EraseAt(2) || WritesAPhrase());

    /// <summary>Whether the ACCEPT ahead is the vendors' at a screen position.</summary>
    internal bool acceptHere() => TokenStream.LA(1) == CobolLexer.ACCEPT && (Opens(TokenStream.LA(2)) || WritesAPhrase());

    /// <summary>Whether a position or an option of such a statement is ahead, so the operands end here.</summary>
    internal bool phraseHere() =>
        PhraseAt(1) || TokenStream.LA(1) == CobolLexer.NO && TokenStream.LA(2) == CobolLexer.ADVANCING
        || TokenStream.LA(1) == CobolLexer.WITH && TokenStream.LA(2) == CobolLexer.NO && TokenStream.LA(3) == CobolLexer.ADVANCING;

    /// <summary>Whether the word ahead is ERASE and no item of the program.</summary>
    internal bool eraseHere() => EraseAt(1);

    /// <summary>Whether the word ahead is an option (<see cref="ScreenStatementOptions"/>) and no item of the program.</summary>
    internal bool optionHere() => OptionAt(1);

    private bool EraseAt(int k) => TokenStream.LA(k) == CobolLexer.ERASE && !Declares(TokenStream.LT(k));

    private bool OptionAt(int k) => TokenStream.LT(k) is { } word && ScreenStatementOptions.Of(word.Text) is not null && !Declares(word);

    private bool Declares(IToken word) => parser.Declared.Contains(CobolNames.UpperFold(word.Text));

    private bool PhraseAt(int k)
    {
        switch (TokenStream.LA(k))
        {
            // AT END and AT EOP belong to the statement around this one.
            case CobolLexer.AT: return TokenStream.LA(k + 1) is not (CobolLexer.END or CobolLexer.EOP or CobolLexer.END_OF_PAGE);
            case CobolLexer.LINE or CobolLexer.COLUMN: return true;
            case CobolLexer.COL or CobolLexer.COLS or CobolLexer.COLUMNS or CobolLexer.POSITION
                or CobolLexer.FOREGROUND_COLOR or CobolLexer.BACKGROUND_COLOR:
                return !Declares(TokenStream.LT(k));
            case CobolLexer.BLANK: return TokenStream.LA(k + 1) is CobolLexer.LINE or CobolLexer.SCREEN;
            case CobolLexer.WITH: return TokenStream.LA(k + 1) is not (CobolLexer.WITH or CobolLexer.AT) && PhraseAt(k + 1);
            default: return EraseAt(k) || OptionAt(k);
        }
    }

    /// <summary>Whether the statement ahead writes a position or an option after its first operand, which is no screen-name.</summary>
    private bool WritesAPhrase()
    {
        int depth = 0;
        for (int k = 3; ; k++)
        {
            int type = TokenStream.LA(k);
            if (Opens(type)) depth++;
            else if (type is CobolLexer.RPAREN or CobolLexer.REF_RPAREN or CobolLexer.FNARG_RPAREN) depth--;
            else if (EndsTheOperands(type)) return false;
            else if (depth <= 0 && PhraseAt(k)) return !parser.ScreenNames.Names(TokenStream.LT(2).Text);
        }
    }

    private static bool Opens(int type) => type is CobolLexer.LPAREN or CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN;

    private static bool EndsTheOperands(int type) =>
        type is TokenConstants.EOF or CobolLexer.DOT or CobolLexer.FROM or CobolLexer.UPON or CobolLexer.NOT or CobolLexer.ON or CobolLexer.EXCEPTION
            or CobolLexer.ELSE or CobolLexer.WHEN or CobolLexer.END
        || type != CobolLexer.IDENTIFIER && ParserGrammarFacts.StatementOpeners.Contains(type) || ParserGrammarFacts.ScopeTerminator(type) is not null;
}
