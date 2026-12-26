// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// The statements open at a place of a token sequence that a WHEN phrase, an END-PERFORM or another explicit scope terminator can
/// belong to, kept by following the tokens one by one (<see cref="EndPerformLocator"/>). It decides from the words alone, and rightly for
/// text that is legal so far:
/// <list type="bullet">
/// <item>a separator period ends every statement open, and an explicit scope terminator ends the last statement of its own kind and
/// what is open in it (§2023:14.5.3.3);</item>
/// <item>a WHEN phrase belongs to the last EVALUATE, SEARCH or inline PERFORM open, a FINALLY phrase to the last inline PERFORM;</item>
/// <item>PERFORM begins an inline PERFORM when a statement, a phrase of its own or an operand followed by TIMES comes next
/// (<see cref="IsInline"/>), unless it is the word of an EXIT PERFORM statement.</item>
/// </list>
/// </summary>
internal sealed class OpenStatements
{
    /// <summary>A statement open whose WHEN phrases are its own: an EVALUATE, a SEARCH or an inline PERFORM.</summary>
    /// <param name="Depth">Where it stands among the open statements.</param>
    /// <param name="IsPerform">Whether it is a PERFORM.</param>
    /// <param name="HasLocation">Whether it is a PERFORM with a LOCATION phrase, which is exception-checking without a WHEN phrase.</param>
    /// <param name="Imperative1End">The line the imperative-statement-1 of an exception-checking PERFORM ends on; 0 until a WHEN or
    /// FINALLY phrase ends it.</param>
    /// <param name="HandlerAt">The index of the token that ended it.</param>
    public readonly record struct Holder(int Depth, bool IsPerform, bool HasLocation = false, int Imperative1End = 0, int HandlerAt = 0);

    // The statements open that an explicit scope terminator closes, by grammar rule (one never closed stays until what holds it
    // ends), and those of them that hold WHEN phrases.
    private readonly List<int> _open;
    private readonly List<Holder> _holders;
    private IToken? _last, _beforeLast;   // the last two tokens followed

    public OpenStatements() => (_open, _holders) = ([], []);

    public OpenStatements(OpenStatements other) =>
        (_open, _holders, _last, _beforeLast) = ([.. other._open], [.. other._holders], other._last, other._beforeLast);

    /// <summary>The statements open that hold WHEN phrases, outermost first.</summary>
    public IReadOnlyList<Holder> Holders => _holders;

    /// <summary>Whether the last token followed ended an inline PERFORM without its END-PERFORM, or is an END-PERFORM that closes none:
    /// what no legal text does.</summary>
    public bool Unmatched { get; private set; }

    /// <summary>Whether the last token followed is the PERFORM of an inline PERFORM.</summary>
    public bool OpensPerform { get; private set; }

    /// <summary>Follow token <paramref name="i"/>; the inline PERFORM it closes, when it is an END-PERFORM that closes one.</summary>
    public Holder? Follow(IList<IToken> tokens, int i)
    {
        var t = tokens[i];
        Unmatched = OpensPerform = false;
        if (t.Channel != TokenConstants.DefaultChannel) return null;
        Holder? closed = null;
        if (t.Type is CobolLexer.DOT or TokenConstants.EOF) CloseFrom(0);
        else if (t.Type == CobolLexer.WHEN) BeginHandler(_holders.Count - 1, i);
        else if (t.Type == CobolLexer.FINALLY) BeginHandler(Innermost, i);
        else if (t.Type == CobolLexer.END_PERFORM)
        {
            int p = Innermost;
            if (p >= 0)
            {
                if (_holders[p].HasLocation) BeginHandler(p, i);
                closed = _holders[p];
                CloseFrom(_holders[p].Depth);
            }
            Unmatched = p < 0;
        }
        else if (ParserGrammarFacts.ScopeTerminator(t.Type) is { } terminator)
        {
            int opened = _open.FindLastIndex(rule => terminator.Statements.Contains(CobolParserCore.ruleNames[rule]));
            if (opened >= 0) CloseFrom(opened);
        }
        else if (t.Type == CobolLexer.PERFORM)
        {
            // EXIT PERFORM is a statement; the EXIT of UNTIL EXIT ends the until-phrase, and the PERFORM after it is the first
            // statement of the PERFORM that has the phrase (§2023:14.9.28.2).
            bool isExitPerform = _last?.Type == CobolLexer.EXIT && _beforeLast?.Type != CobolLexer.UNTIL;
            if (!isExitPerform && IsInline(tokens, i + 1, out bool hasLocation))
            {
                _holders.Add(new Holder(_open.Count, IsPerform: true, hasLocation));
                _open.Add(CobolParserCore.RULE_performStatement);
                OpensPerform = true;
            }
        }
        else if (ParserGrammarFacts.TerminatedStatementOpenedBy(t.Type) is { } statement)
        {
            if (t.Type is CobolLexer.EVALUATE or CobolLexer.SEARCH) _holders.Add(new Holder(_open.Count, IsPerform: false));
            _open.Add(statement);
        }
        (_beforeLast, _last) = (_last, t);
        return closed;
    }

    /// <summary>The place of the innermost inline PERFORM open, the one the next END-PERFORM closes; -1 when none is.</summary>
    private int Innermost => _holders.FindLastIndex(h => h.IsPerform);

    /// <summary>A WHEN, FINALLY or END-PERFORM phrase of holder <paramref name="h"/> begins; the first one of a PERFORM ends its
    /// imperative-statement-1.</summary>
    private void BeginHandler(int h, int at)
    {
        if (h >= 0 && _last is not null && _holders[h] is { IsPerform: true, Imperative1End: 0 } p)
            _holders[h] = p with { Imperative1End = _last.Line, HandlerAt = at };
    }

    private void CloseFrom(int depth)
    {
        _open.RemoveRange(depth, _open.Count - depth);
        for (; _holders.Count > 0 && _holders[^1].Depth >= depth; _holders.RemoveAt(_holders.Count - 1))
            Unmatched |= _holders[^1].IsPerform;
    }

    /// <summary>Whether the PERFORM before token <paramref name="i"/> is an inline one (§2023:14.9.28.2 Formats 2 and 3): a statement, a
    /// phrase of its own or an operand followed by TIMES comes next. An out-of-line PERFORM has a procedure-name there, and the
    /// operand of its TIMES phrase is a second one.</summary>
    private static bool IsInline(IList<IToken> tokens, int i, out bool hasLocation)
    {
        hasLocation = false;
        bool first = true, connected = true;   // connected: the next word goes on with the operand
        int depth = 0;
        for (; i < tokens.Count; i++)
        {
            var t = tokens[i];
            if (t.Channel != TokenConstants.DefaultChannel) continue;
            if (first)
            {
                if (t.Type == CobolLexer.WITH) continue;
                hasLocation = t.Type == CobolLexer.LOCATION && BeginsStatement(tokens, i + 1);
                if (hasLocation || t.Type is CobolLexer.UNTIL or CobolLexer.VARYING or CobolLexer.TEST or CobolLexer.FUNCTION
                    || ParserGrammarFacts.StatementOpeners.Contains(t.Type)) return true;
                first = false;
            }
            if (t.Text == "(") depth++;
            else if (t.Text == ")") depth--;
            else if (depth > 0) continue;
            else if (t.Type is CobolLexer.OF or CobolLexer.IN or CobolLexer.COLONCOLON) connected = true;
            else if (!connected) return t.Type == CobolLexer.TIMES;
            else connected = false;
        }
        return false;
    }

    private static bool BeginsStatement(IList<IToken> tokens, int i)
    {
        while (i < tokens.Count && tokens[i].Channel != TokenConstants.DefaultChannel) i++;
        return i < tokens.Count && ParserGrammarFacts.StatementOpeners.Contains(tokens[i].Type);
    }
}
