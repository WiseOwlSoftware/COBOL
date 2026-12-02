// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using Antlr4.Runtime.Atn;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ THE DISCARD OF A UNIT'S TAIL ENDS AT ITS PERIOD, OR WHERE THE STRUCTURE AROUND THE UNIT RESUMES
/// (kb/Work PB3843, PB4134, PB4214). The tail of a faulted sentence or entry belongs to the unit up to its separator
/// period, but a unit may lack its period, and the tokens after it then are not its tail: <c>END PROGRAM A.</c>, the
/// next program's <c>IDENTIFICATION DIVISION.</c>, <c>END DECLARATIVES.</c>, the next section's header, the next
/// entry of the same list. Discarded up to the first period they were eaten with the fault's tail, the program was
/// left without its end, and a true fault after it, or the structure's own refusal, was lost or drew a false
/// diagnostic. So the discard also stops at a position where some rule AROUND the unit, completed, takes the next two
/// tokens: the walk of the parse (<see cref="ResimulationWalk"/>) from the end of each enclosing rule, in its real
/// context, the ATN's own follow of the unit and not a list of words. Two tokens, because <c>END</c> alone is also the
/// AT END phrase of a READ.
/// <para>A word and the period after it is never a resumption: the unit's own last operand then its period, or a
/// paragraph header, and no layout rule of the parser tells them apart (a missing period before a paragraph header
/// costs the header, as before). It is a resumption where the unit itself cannot hold the word at all
/// (<c>PROGRAM-ID.</c> of a nested program).</para>
/// <para>⛔ THE UNIT'S OWN LIST RESUMES TOO, WHERE THE UNIT BEGINS WITH ONE TOKEN (kb/Work PB4214). The entry that
/// follows a faulted entry without its period is the same list's next element, and was eaten with the tail up to ITS
/// period, so a true fault in it was lost (<c>01 X PIC X OCCURS "A" TIMES</c> then <c>01 Y PIC 9 VALUE IS.</c> drew two
/// diagnostics where three are due). A sentence cannot do it: its next sentence begins with a verb the sentence
/// itself may hold, so only a unit that opens with ONE token type (<see cref="SoleOpener"/>, the level-number of an
/// entry) can be told from its own tail by that token. And that token alone cannot be told from the entry's own tail
/// either, which holds integers (<c>OCCURS 2 STEP 3</c>, where STEP is a word behind a text predicate), so the unit's
/// opener and the TWO tokens after it must be what the unit's own follow takes, the head of an entry (<c>01 Y PIC</c>,
/// <c>01 Y.</c>) with the error productions of the grammar left out: a residue run takes any word, and
/// <c>2 STEP W-STEP</c> would read as an entry with an unrecognized clause. A head the list does not take (<c>01 Y
/// PIK 9.</c>) is not resumed at: that entry is eaten with the tail, as before.</para></summary>
internal sealed class UnitTailDiscard
{
    private readonly Parser _recognizer;
    private readonly ParserRuleContext _unit;
    private readonly int _unitRule;
    private readonly int _opener;
    private readonly List<(ParserRuleContext Container, IntervalSet Follow)> _containers = [];
    private readonly Dictionary<ParserRuleContext, ResimulationWalk> _walks = [];
    private ResimulationWalk? _nextUnit;

    private UnitTailDiscard(Parser recognizer, ParserRuleContext unit)
    {
        (_recognizer, _unit, _unitRule) = (recognizer, unit, unit.RuleIndex);
        _opener = ParserGrammarFacts.SoleOpener(unit.RuleIndex);
        var atn = recognizer.Atn;
        for (var c = unit.Parent as ParserRuleContext; c is not null; c = c.Parent as ParserRuleContext)
        {
            var follow = atn.NextTokens(atn.ruleToStopState[c.RuleIndex], c);
            if (follow.Count > 0) _containers.Add((c, follow));
        }
    }

    /// <summary>The discard of the innermost unit that ends at a period around the parser's position, or null
    /// outside every such unit.</summary>
    public static UnitTailDiscard? Of(Parser recognizer)
    {
        for (var c = recognizer.Context; c is not null; c = c.Parent as ParserRuleContext)
            if (ParserGrammarFacts.EndsWithPeriod(c.RuleIndex)) return new(recognizer, c);
        return null;
    }

    /// <summary>The tokens a resynchronization inside the unit stops at on the unit's own account (kb/Work PB4299):
    /// what may follow each rule invocation from the parser's up to the unit itself (the frames of ANTLR's own
    /// recovery set, <see cref="DefaultErrorStrategy.GetErrorRecoverySet"/>, the unit's own list's next element
    /// among them), with <paramref name="added"/>, what the caller put in the set beside the recovery set (a loop's
    /// continuation). Every other token of the set is held only by the rules around the unit.</summary>
    public IntervalSet HeldWithin(IntervalSet added)
    {
        var atn = _recognizer.Atn;
        var held = new IntervalSet();
        held.AddAll(added);
        for (RuleContext? c = _recognizer.Context; c is not null && c.invokingState >= 0; c = c.Parent)
        {
            held.AddAll(atn.NextTokens(((RuleTransition)atn.states[c.invokingState].Transition(0)).followState));
            if (c == _unit) break;
        }
        return held;
    }

    /// <summary>Does the structure around the unit resume at the next token: do the next two tokens (the next only,
    /// at the end of the file) continue some enclosing rule completed, is the word before a period not the unit's
    /// own, and does the next unit of the unit's own list begin here (<see cref="BeginsTheNextUnit"/>)?</summary>
    public bool Resumes(ITokenStream input)
    {
        int first = input.LA(1), second = input.LA(2);
        if (first is TokenConstants.EOF or CobolLexer.DOT) return false;
        if (second == CobolLexer.DOT && ParserGrammarFacts.TokensWithin(_unitRule).Contains(first)) return false;
        if (_opener >= 0 && first == _opener && BeginsTheNextUnit(input)) return true;
        foreach (var (container, follow) in _containers)
        {
            if (!follow.Contains(first)) continue;
            if (!_walks.TryGetValue(container, out var walk)) _walks[container] = walk = ResimulationWalk.After(_recognizer, container);
            if (second == TokenConstants.EOF ? walk.Takes(first) : walk.TakesAll([first, second])) return true;
        }
        return false;
    }

    /// <summary>Do the opener and the two tokens after it (fewer at the end of the file) form the head of the unit's
    /// next element: does the unit's own follow, with the error productions left out, take them?</summary>
    private bool BeginsTheNextUnit(ITokenStream input)
    {
        _nextUnit ??= ResimulationWalk.After(_recognizer, _unit, skipsErrorProductions: true);
        Span<int> head = stackalloc int[3];
        int length = 0;
        for (; length < head.Length && input.LA(length + 1) != TokenConstants.EOF; length++)
            head[length] = input.LA(length + 1);
        return _nextUnit.TakesAll(head[..length]);
    }
}
