// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// WHERE THE PARSE OF A TREE FAILED, and so which of its nodes hold what the source wrote. A rule that caught an error, and a token
/// the recovery skipped or conjured, are faults, and so is one that stands for a wrong word (<see cref="VirtualTokens.Guessed"/>). Up to its first fault a unit (a sentence, an entry, a paragraph: a rule that ends at a
/// separator period) was read as written; after it, the recovery chose where the parse went on, so a unit that begins there, with no
/// period between, may be the tail of the one that failed.
/// </summary>
public sealed class ParseFaults
{
    private readonly HashSet<ParserRuleContext> _faulted = [];

    // For each unit with a fault of its own, the index of the last token the parse took before the first one.
    private readonly Dictionary<ParserRuleContext, int> _soundThrough = [];

    // The last token the parse took before each fault, and the first one it took after it.
    private readonly HashSet<int> _cutAt = [], _resumedAt = [];
    private bool _resuming;

    /// <summary>The faults of <paramref name="tree"/>, a tree this compiler's parse built.</summary>
    public ParseFaults(ParserRuleContext tree)
    {
        int taken = -1;
        RuleContext? unit = tree;
        while (unit is not null && !ParserGrammarFacts.EndsWithPeriod(unit.RuleIndex)) unit = unit.Parent;
        Collect(tree, (ParserRuleContext?)unit, ref taken);
    }

    /// <summary>May a screen judge <paramref name="node"/>: did the parse read it as written? Not where it holds a fault, ends at one,
    /// which may have cut it short (<c>ADD 1 % TO C</c>), follows one in its unit, or stands in a unit that begins where a recovery
    /// resumed.</summary>
    public bool Judges(ParserRuleContext node)
    {
        if (_faulted.Contains(node) || node.Stop is not { } stop || _cutAt.Contains(stop.TokenIndex) || _resumedAt.Contains(node.Start.TokenIndex)) return false;
        for (RuleContext? c = node; c is not null; c = c.Parent)
            if (ParserGrammarFacts.EndsWithPeriod(c.RuleIndex))
                return !_resumedAt.Contains(((ParserRuleContext)c).Start.TokenIndex)
                       && (!_soundThrough.TryGetValue((ParserRuleContext)c, out int through) || stop.TokenIndex < through);
        return true;
    }

    /// <summary>Collects the faults of <paramref name="node"/>, whose innermost unit, itself or one around it, is <paramref name="unit"/>.</summary>
    private void Collect(ParserRuleContext node, ParserRuleContext? unit, ref int taken)
    {
        for (int i = 0; i < node.ChildCount; i++)
            switch (node.GetChild(i))
            {
                case IErrorNode error:
                    Fault(node, unit, taken);
                    // A period the recovery put in where the source lacks it ends the unit: what follows begins one of its own.
                    if (error.Symbol is { TokenIndex: < 0, Type: CobolLexer.DOT }) _resuming = false;
                    break;
                case ITerminalNode { Symbol: VirtualTokens.Guessed guessed }:
                    Fault(node, unit, taken);
                    taken = guessed.TokenIndex;
                    break;
                case ITerminalNode { Symbol.TokenIndex: >= 0 and var index }:
                    taken = index;
                    if (_resuming) _resumedAt.Add(index);
                    _resuming = false;
                    break;
                case ParserRuleContext child: Collect(child, ParserGrammarFacts.EndsWithPeriod(child.RuleIndex) ? child : unit, ref taken); break;
            }
        if (node.exception is not null) Fault(node, unit, taken);   // the rule gave up after what it holds
    }

    private void Fault(ParserRuleContext node, ParserRuleContext? unit, int taken)
    {
        _cutAt.Add(taken);
        _resuming = true;
        if (unit is not null) _soundThrough.TryAdd(unit, taken);
        for (var c = node; c is not null && _faulted.Add(c); c = c.Parent as ParserRuleContext) ;   // the rules around a faulted one are
    }
}
