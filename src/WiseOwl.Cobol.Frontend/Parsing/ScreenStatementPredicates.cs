// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The vendors' ACCEPT and DISPLAY at a screen position (docs/conformance §3.2: <see cref="ExtensionIds.PositionedDisplay"/>,
/// <see cref="ExtensionIds.PositionedAccept"/>) told from the standard's statements. The standard's screen format has one operand, a screen-name; the vendors' has
/// literals and data items, each with a position and attributes of its own. So a statement is the vendors' when it writes a position or an option and its first operand
/// is no screen-name; an option only an ACCEPT has makes no DISPLAY one. A word is an option where the program names nothing with it (<see cref="ProgramWords"/>), where it is no part of a
/// qualified name, and where it is no paragraph's header whose period before it is missing. <see cref="PositionedStatementReading"/> asks it of each DISPLAY and ACCEPT before the procedure division is parsed. A predicate type of the parser
/// (<see cref="CobolParserCoreBase.ScreenStatements"/>); the grammar's predicate actions call it for the words inside the statement.
/// </summary>
internal sealed class ScreenStatementPredicates(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>Whether the statement whose verb, DISPLAY or ACCEPT, is ahead is the vendors' at a screen position.</summary>
    internal bool StatementHere() => CellAt(2) || TokenStream.LA(1) == CobolLexer.DISPLAY && EraseAt(2) || WritesAPhrase();

    /// <summary>Whether a <c>(line, column)</c> begins at <paramref name="k"/>: a parenthesis with two numbers in it, not the one operand of <c>DISPLAY (A)</c> or an expression.</summary>
    private bool CellAt(int k) =>
        Opens(TokenStream.LA(k)) && TokenStream.LA(k + 1) is CobolLexer.IDENTIFIER or CobolLexer.INTEGERLIT
        && !Closes(TokenStream.LA(k + 2)) && TokenStream.LA(k + 2) is not (CobolLexer.PLUS or CobolLexer.MINUS or CobolLexer.STAR or CobolLexer.SLASH or CobolLexer.COLON);

    /// <summary>Whether a position or an option of such a statement is ahead, so the operands end here.</summary>
    internal bool phraseHere() =>
        PhraseAt(1, anyOption: true) || TokenStream.LA(1) == CobolLexer.NO && TokenStream.LA(2) == CobolLexer.ADVANCING
        || TokenStream.LA(1) == CobolLexer.WITH && TokenStream.LA(2) == CobolLexer.NO && TokenStream.LA(3) == CobolLexer.ADVANCING;

    /// <summary>Whether the word ahead is ERASE and no name of the program.</summary>
    internal bool eraseHere() => EraseAt(1);

    private bool EraseAt(int k) => TokenStream.LA(k) == CobolLexer.ERASE && !IsAName(k);

    /// <summary>Whether the word ahead is an option (<see cref="ScreenStatementOptions"/>) and no name of the program.</summary>
    internal bool optionHere() => OptionAt(1, anyOption: true);

    private bool OptionAt(int k, bool anyOption) => TokenStream.LT(k) is { } word && ScreenStatementOptions.Of(word.Text) is { } option
        && (anyOption || !ScreenStatementOptions.BelongsToAcceptAlone(option)) && !IsAName(k)
        && !Opens(TokenStream.LA(k + 1));   // REVERSE (X) is the function, in a program whose REPOSITORY frees the word FUNCTION

    /// <summary>Whether the word at <paramref name="k"/> stands for a name: one the program declares, a part of a qualified name, or the header of a paragraph.</summary>
    private bool IsAName(int k) =>
        TokenStream.LA(k + 1) is CobolLexer.OF or CobolLexer.IN || TokenStream.LT(k == 1 ? -1 : k - 1) is { Type: CobolLexer.OF or CobolLexer.IN }
        || BeginsAParagraph(k) || parser.OwnWords.AreTheProgramsOwn(TokenStream.LT(k));

    /// <summary>Whether the word at <paramref name="k"/> is a paragraph's header after a statement without its period: it begins its line, a period follows it,
    /// and a PERFORM or a GO TO names it or it stands no further to the right than the line the statement begins on. An option on a line of its own is indented under its statement.</summary>
    private bool BeginsAParagraph(int k)
    {
        if (TokenStream.LA(k + 1) != CobolLexer.DOT) return false;
        var word = TokenStream.LT(k);
        if (TokenSpan.PreviousWritten(TokenStream, word.TokenIndex) is { } before && before.Line == word.Line) return false;
        if (parser.Declared.ReferredToAsAProcedure(word.Text)) return true;
        var first = Verb();
        while (TokenSpan.PreviousWritten(TokenStream, first.TokenIndex) is { } earlier && earlier.Line == first.Line) first = earlier;
        return word.Line != first.Line && word.Column <= first.Column;
    }

    /// <summary>The verb of the statement ahead or around: the next token, or the last DISPLAY or ACCEPT before it.</summary>
    private IToken Verb()
    {
        for (var at = TokenStream.LT(1); at is not null; at = TokenSpan.PreviousDefault(TokenStream, at.TokenIndex))
            if (at.Type is CobolLexer.DISPLAY or CobolLexer.ACCEPT or CobolParserCore.DISPLAY_POSITIONED or CobolParserCore.ACCEPT_POSITIONED) return at;
        return TokenStream.LT(1)!;
    }

    private bool PhraseAt(int k, bool anyOption)
    {
        switch (TokenStream.LA(k))
        {
            // AT END and AT EOP belong to the statement around this one.
            case CobolLexer.AT: return TokenStream.LA(k + 1) is not (CobolLexer.END or CobolLexer.EOP or CobolLexer.END_OF_PAGE);
            case CobolLexer.LINE or CobolLexer.COLUMN: return true;
            case CobolLexer.COL or CobolLexer.COLS or CobolLexer.COLUMNS or CobolLexer.POSITION
                or CobolLexer.FOREGROUND_COLOR or CobolLexer.BACKGROUND_COLOR:
                return !IsAName(k);
            case CobolLexer.BLANK: return TokenStream.LA(k + 1) is CobolLexer.LINE or CobolLexer.SCREEN;
            case CobolLexer.WITH: return TokenStream.LA(k + 1) is not (CobolLexer.WITH or CobolLexer.AT) && PhraseAt(k + 1, anyOption);
            default: return EraseAt(k) || OptionAt(k, anyOption);
        }
    }

    /// <summary>Whether the statement ahead writes a position or an option after its first operand, which is no screen-name.</summary>
    private bool WritesAPhrase()
    {
        bool accept = TokenStream.LA(1) == CobolLexer.ACCEPT;
        int depth = 0;
        for (int k = 3; ; k++)
        {
            int type = TokenStream.LA(k);
            if (type == CobolLexer.FUNCTION) k++;   // the name of a function is no option: FUNCTION REVERSE
            else if (Opens(type)) depth++;
            else if (Closes(type)) depth--;
            else if (EndsTheOperands(type)) return false;
            else if (depth <= 0 && PhraseAt(k, anyOption: accept)) return !parser.ScreenNames.Names(TokenStream.LT(2).Text);
        }
    }

    private static bool Opens(int type) => type is CobolLexer.LPAREN or CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN;

    private static bool Closes(int type) => type is CobolLexer.RPAREN or CobolLexer.REF_RPAREN or CobolLexer.FNARG_RPAREN;

    private static bool EndsTheOperands(int type) =>
        type is TokenConstants.EOF or CobolLexer.DOT or CobolLexer.FROM or CobolLexer.UPON or CobolLexer.NOT or CobolLexer.ON or CobolLexer.EXCEPTION
            or CobolLexer.ELSE or CobolLexer.WHEN or CobolLexer.END
        || type is CobolParserCore.DISPLAY_POSITIONED or CobolParserCore.ACCEPT_POSITIONED
        || type != CobolLexer.IDENTIFIER && ParserGrammarFacts.StatementOpeners.Contains(type) || ParserGrammarFacts.ScopeTerminator(type) is not null;
}
