// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⭐ THE SECOND ROUND OF THE QUESTION "IS THIS REPORT-ENTRY <c>SUM (</c> THE SUM CLAUSE OR THE SUM FUNCTION?", ASKED OF THE
/// GRAMMAR. The lexer answers first, from the token before the SUM (<c>CobolLexerBase.IsReportSumClauseKeyword</c>): in a
/// report description entry, a SUM that stands where a clause can begin (after a complete operand) is the clause keyword,
/// and its '(' opens a parenthesized addend, a plain group paren. That is the reading of ISO §2023:13.18.54.3 SR9 (from
/// COBOL 2014, §2014:13.18.54.2 SR9), and at every edition the reading wherever it parses.
/// <para>COBOL 2002 has no SR9. §2002:12.2.7.3 GR13 and §2002:8.4.2.2.2 SR2 let a REPOSITORY-declared SUM drop the word
/// FUNCTION in a report entry as anywhere, and the SUM clause's format repeats <c>SUM [OF] addend...</c> (§2002:13.16.52.1),
/// so after a complete addend a SUM is either a second SUM group or a further addend that calls the function. Where the
/// clause reading does not parse — <c>SUM WA SUM (WB WC)</c>: <c>(WB WC)</c> is no arithmetic expression (§2002:8.4.2.2.2
/// SR4 reads that '(' as the argument list) — the function reading is the only one the text has. The parse shows it by
/// failing INSIDE the paren.</para>
/// <para>One instance serves one whole-group parse (<see cref="ReservationGateRewriter.ParseToFixpoint"/>). After each pass
/// <see cref="Revise"/> takes the pass's syntax-error offenders: an offender inside the group paren right after a SUM turns
/// that paren pair into the argument list (<c>REF_LPAREN</c>/<c>REF_RPAREN</c>, the tokens the lexer gives a keyword-omitted
/// call everywhere else), and the caller parses again. The tokens inside keep the lexer's reading; the binder reads the
/// arguments from the items the parse holds (<c>IntrinsicBinder.ArgumentsOf</c>), which gives a paren no argument can own to
/// the next argument. The function reading is a HYPOTHESIS: if the next pass still fails inside the paren, the text is wrong
/// either way, the paren goes back to its group token and is never tried again, so the clause reading's error is the one
/// reported. The EDITION decides nothing here: from 2014 the tree this round makes is the SUM clause written as a function
/// call, which the binder refuses by name (<c>IntrinsicBinder.ReportSumClauseWord</c>, COBOL7933), a better report than the
/// clause reading's parse error. Where both readings parse (<c>SUM WA SUM (WB * WC) UPON DET2</c>) nothing fails and the
/// clause reading stands, the implementor's choice recorded in <c>docs/conformance/report-sum-keyword-or-function.md</c>.</para>
/// </summary>
internal sealed class ReportSumReading(CommonTokenStream tokenStream)
{
    /// <summary>A paren pair read as an argument list on trial: the group tokens it replaced.</summary>
    private readonly record struct Trial(int Close, IToken Open, IToken CloseToken);

    private readonly Dictionary<int, Trial> _tried = [];   // '(' token index -> its trial
    private readonly HashSet<int> _refuted = [];

    /// <summary>Adjusts the stream to the pass that just ran. Returns whether any token changed, in which case the stream is
    /// rewound and the caller parses again; false ends the caller's loop for this decision.</summary>
    public bool Revise(IReadOnlyList<IToken> offenders)
    {
        if (offenders.Count == 0 && _tried.Count == 0) return false;
        var tokens = tokenStream.GetTokens();
        bool changed = false;
        foreach (var (open, trial) in _tried.ToList())
        {
            if (!offenders.Any(o => o.TokenIndex > open && o.TokenIndex <= trial.Close)) continue;
            tokens[open] = trial.Open;
            tokens[trial.Close] = trial.CloseToken;
            _tried.Remove(open);
            _refuted.Add(open);
            changed = true;
        }
        foreach (var offender in offenders)
        {
            if (ClauseParenHolding(tokens, offender.TokenIndex) is not { } pair) continue;
            var (open, close) = pair;
            if (_refuted.Contains(open) || _tried.ContainsKey(open)) continue;
            _tried[open] = new Trial(close, tokens[open], tokens[close]);
            tokens[open] = new CommonToken(tokens[open]) { Type = CobolLexer.REF_LPAREN };
            tokens[close] = new CommonToken(tokens[close]) { Type = CobolLexer.REF_RPAREN };
            changed = true;
        }
        if (changed) tokenStream.Seek(0);
        return changed;
    }

    /// <summary>The innermost paren pair holding the token at <paramref name="at"/> (its ')' included) whose '(' is a group
    /// paren that follows a SUM — the lexer gives a SUM that group paren only as the report SUM clause's
    /// keyword — or null.</summary>
    private static (int Open, int Close)? ClauseParenHolding(IList<IToken> tokens, int at)
    {
        if ((uint)at >= (uint)tokens.Count) return null;
        int depth = 0;
        for (int i = IsClose(tokens[at].Type) ? at - 1 : at; i >= 0; i--)
        {
            var t = tokens[i];
            if (t.Channel != Lexer.DefaultTokenChannel) continue;
            if (t.Type == CobolLexer.DOT) return null;   // the entry ended before the token
            if (IsClose(t.Type)) depth++;
            else if (IsOpen(t.Type))
            {
                if (depth > 0) { depth--; continue; }
                if (t.Type == CobolLexer.LPAREN && Previous(tokens, i) is { Type: CobolLexer.SUM })
                    return Closing(tokens, i) is { } close && close >= at ? (i, close) : null;
            }
        }
        return null;
    }

    private static bool IsOpen(int type) => type is CobolLexer.LPAREN or CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN;

    private static bool IsClose(int type) => type is CobolLexer.RPAREN or CobolLexer.REF_RPAREN or CobolLexer.FNARG_RPAREN;

    private static IToken? Previous(IList<IToken> tokens, int i)
    {
        for (int j = i - 1; j >= 0; j--)
            if (tokens[j].Channel == Lexer.DefaultTokenChannel) return tokens[j];
        return null;
    }

    private static int? Closing(IList<IToken> tokens, int open)
    {
        int depth = 0;
        for (int i = open; i < tokens.Count; i++)
        {
            var t = tokens[i];
            if (t.Channel != Lexer.DefaultTokenChannel) continue;
            if (IsOpen(t.Type)) depth++;
            else if (IsClose(t.Type) && --depth == 0) return i;
            else if (t.Type == CobolLexer.DOT) return null;
        }
        return null;
    }
}
