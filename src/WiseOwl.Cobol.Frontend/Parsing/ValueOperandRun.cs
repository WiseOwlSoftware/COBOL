// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The operands of a VALUE clause, followed along the tokens of the data division, and the one question asked of them: is the integer that
/// comes next the level-number of another entry, whose predecessor has lost its separator period?
/// <para>A VALUE clause takes a list of operands (ISO §2023:13.18.63.2: the literals of formats 2, 3 and 4), and an operand may be a
/// constant-name (§2023:13.10.3 SR2), so <c>VALUE "h"</c> then <c>05 B PIC X.</c> reads as three operands, the entry B is never
/// declared and what the program does with B is reported in its place. Every clause of another kind ends before the integer, and the
/// parse names the period there. Every entry ends with one (§2023:13.16.2, §2023:13.17.2, §2023:13.15.2).</para>
/// <para>The integer begins an entry only where no reading takes it as an operand: it is a level-number, and what follows it is FILLER,
/// a name that the period or a clause follows and that the source declares neither as a constant-name nor in its
/// configuration section (a symbolic-character), or a clause the entry cannot go on with after its list
/// (<see cref="TheEntryGoesOnWith"/>). <c>88 V VALUES 10 20 30.</c> and <c>88 V VALUES 10 20 MAX-N.</c> with a constant MAX-N
/// stay the lists they are. The layout of the lines is not asked: it means nothing in free form, and none of these is a list on any.</para>
/// </summary>
internal sealed class ValueOperandRun(ITokenStream stream)
{
    private bool _open;

    /// <summary>Does the next token begin an entry: has a separator period ended the one before it?</summary>
    private bool _atAnEntry;

    /// <summary>Is the entry one of level-number 88, a condition-name or content validation entry?</summary>
    private bool _isLevel88;

    private bool _inReportSection;
    private int _previousType;

    /// <summary>The words that begin a clause of an entry a general format prints, or what an entry holds in place of its clauses: the error
    /// production, which begins with anything a clause does not, is no clause, and a place for any name says nothing of the word.</summary>
    private static readonly Lazy<IntervalSet> ClauseOpeners = new(static () =>
    {
        var set = new IntervalSet(CobolLexer.CONSTANT, CobolLexer.RENAMES);
        foreach (int rule in new[] { CobolParserCore.RULE_dataDescriptionClause, CobolParserCore.RULE_screenClause, CobolParserCore.RULE_reportGroupClause })
            set.AddAll(ParserGrammarFacts.PrintedFirst(rule));
        set.SetReadonly(true);
        return set;
    });

    /// <summary>The tokens that end an operand: a literal, a figurative constant's word, NULL, a name.</summary>
    private static readonly Lazy<IntervalSet> OperandEnds = new(static () =>
    {
        var set = new IntervalSet();
        set.AddAll(ParserGrammarFacts.WholeLiterals);
        foreach (int rule in new[] { CobolParserCore.RULE_nonNumericLiteral, CobolParserCore.RULE_cobolWord })
            set.AddAll(ParserGrammarFacts.FirstOf(rule));
        foreach (int prefix in new[] { CobolLexer.ALL, CobolLexer.PLUS, CobolLexer.MINUS }) set.Remove(prefix);   // more of the operand follows
        set.SetReadonly(true);
        return set;
    });

    /// <summary>Reads the next token of the data division. A clause's word ends the list, and what follows it is that clause's:
    /// <c>VALUE "A" FOREGROUND-COLOR 4 HIGHLIGHT</c>.</summary>
    internal void Read(IToken token)
    {
        if (token.Type is CobolLexer.VALUE or CobolLexer.VALUES) _open = true;
        else if (_open) _open = IsWithin(token.Type) && !OpensAClause(token);
        if (token.Type == CobolLexer.SECTION) _inReportSection = _previousType == CobolLexer.REPORT;
        if (_atAnEntry) _isLevel88 = token.Type == CobolLexer.INTEGERLIT && int.TryParse(token.Text, out int level) && level == 88;
        _atAnEntry = token.Type == CobolLexer.DOT;
        _previousType = token.Type;
    }

    /// <summary>The entry has ended.</summary>
    internal void Leave() => (_open, _atAnEntry) = (false, true);

    /// <summary>Does the list end before <paramref name="token"/>, because it is the level-number of the next entry?</summary>
    /// <param name="previous">The program-text token before it.</param>
    /// <param name="token">The token ahead.</param>
    internal bool EndsBefore(IToken previous, IToken token)
    {
        if (!_open || token.Type != CobolLexer.INTEGERLIT || !OperandEnds.Value.Contains(previous.Type)
            || !LevelNumberCst.IsLevelNumber(token.Text)
            || TokenSpan.NextDefault(stream, token.TokenIndex) is not { } word) return false;
        if (word.Type == CobolLexer.FILLER) return true;
        if (TheEntryGoesOnWith(word)) return false;
        if (!ParserGrammarFacts.IsNameToken(word.Type)) return OpensAClause(word);
        return TokenSpan.NextDefault(stream, word.TokenIndex) is { } after && (after.Type == CobolLexer.DOT || OpensAClause(after))
               && !IsDeclaredAsAValue(word);
    }

    /// <summary>May <paramref name="word"/> go on with the entry after its list of literals? The format of the entry decides, not the word:
    /// <list type="bullet">
    /// <item>a report group entry takes "all other clauses ... in any order" (ISO §2023:13.15.3 SR2), so any clause may follow
    /// <c>VALUES ARE 1 5</c>;</item>
    /// <item>an entry of level-number 88 goes on with <c>[ WHEN SET TO FALSE IS literal-4 ]</c>, of which FALSE alone is required, and with
    /// <c>[ IS | ARE ] { INVALID | VALID } [ WHEN condition-1 ]</c> (§2023:13.18.63.2 formats 3 and 5), and with no clause;</item>
    /// <item>a data item's clause has one literal and a table's has its FROM (formats 1 and 2), so a clause after a second literal is
    /// another entry's.</item>
    /// </list></summary>
    private bool TheEntryGoesOnWith(IToken word)
    {
        if (_inReportSection) return OpensAClause(word);
        if (!_isLevel88) return false;
        if (word.Type is CobolLexer.IS or CobolLexer.ARE) word = TokenSpan.NextDefault(stream, word.TokenIndex) ?? word;
        return word.Type switch
        {
            CobolLexer.WHEN or CobolLexer.SET or CobolLexer.TO or CobolLexer.FALSE_ or CobolLexer.INVALID => true,
            // A free word at COBOL-85, where it may name the next entry.
            CobolLexer.VALID => TokenSpan.NextDefault(stream, word.TokenIndex) is { Type: CobolLexer.DOT or CobolLexer.WHEN },
            _ => false,
        };
    }

    private static bool IsWithin(int type) => OperandEnds.Value.Contains(type)
        || type is CobolLexer.IS or CobolLexer.ARE or CobolLexer.ALL or CobolLexer.PLUS or CobolLexer.MINUS or CobolLexer.COMMA
            or CobolLexer.THRU or CobolLexer.THROUGH or CobolLexer.AMPERSAND;

    /// <summary>Does <paramref name="token"/> begin a clause? The FROM of a table's VALUE clause (§2023:13.18.63.2 format 2) has its subscripts
    /// in parentheses and belongs to the list; the FROM clause of a screen item names its source.</summary>
    private bool OpensAClause(IToken token) => ClauseOpeners.Value.Contains(token.Type)
        && !(token.Type == CobolLexer.FROM && TokenSpan.NextDefault(stream, token.TokenIndex) is { Text: "(" });

    /// <summary>Does the source declare <paramref name="word"/> as a name that stands for a value, at another place than this one: a constant
    /// entry (<c>01 W CONSTANT AS 5</c>; <c>01 W CONSTANT RECORD</c> is a record), or a word of a configuration section?</summary>
    private bool IsDeclaredAsAValue(IToken word)
    {
        bool inConfiguration = false;
        IToken? previous = null;
        for (var token = TokenSpan.NextDefault(stream, -1); token is { Type: not TokenConstants.EOF };
             token = TokenSpan.NextDefault(stream, token.TokenIndex))
        {
            if (token.Type == CobolLexer.DIVISION) inConfiguration = previous?.Type == CobolLexer.ENVIRONMENT;
            else if (token.TokenIndex != word.TokenIndex && WiseOwl.Cobol.Runtime.CobolNames.Same(token.Text, word.Text))
            {
                if (inConfiguration) return true;
                if (TokenSpan.NextDefault(stream, token.TokenIndex) is { Type: CobolLexer.CONSTANT } constant
                    && TokenSpan.NextDefault(stream, constant.TokenIndex) is not { Type: CobolLexer.RECORD }) return true;
            }
            previous = token;
        }
        return false;
    }
}
