// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using Antlr4.Runtime.Misc;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// What may follow the rules open around a context, from its own up to <paramref name="outermost"/>, or to the outermost one: the frames of ANTLR's recovery set
/// (<see cref="DefaultErrorStrategy.GetErrorRecoverySet"/>). A fault in a nest is recovered from by each rule around it in turn, so the set of a context is made from that of the one around it, and is the
/// same object where the context adds nothing.
/// </summary>
internal sealed class FollowSets(ATN atn, RuleContext? outermost = null)
{
    private static readonly IntervalSet s_none = ReadOnly(new IntervalSet());

    private readonly ConditionalWeakTable<RuleContext, IntervalSet> _around = [];

    /// <summary>The set of <paramref name="context"/>, which nobody changes.</summary>
    public IntervalSet Of(RuleContext? context)
    {
        var open = new Stack<RuleContext>();
        var around = s_none;
        for (var c = context; c is { invokingState: >= 0 }; c = c.Parent)
        {
            if (_around.TryGetValue(c, out var known))
            {
                around = known;
                break;
            }
            open.Push(c);
            if (c == outermost) break;
        }
        foreach (var c in open)
        {
            var follow = atn.NextTokens(((RuleTransition)atn.states[c.invokingState].Transition(0)).followState);
            var added = follow.Subtract(around);
            added.Remove(TokenConstants.EPSILON);
            if (added.Count > 0) around = ReadOnly(added.Or(around));
            _around.Add(c, around);
        }
        return around;
    }

    private readonly ConditionalWeakTable<RuleContext, IntervalSet> _next = [];

    /// <summary>What may follow the rule of <paramref name="context"/> where it ends: the tokens after its call, and, where the rule around it may end there too, what may follow that one. The set is
    /// ANTLR's full-context LL(1) set, which nobody changes.</summary>
    public IntervalSet Next(RuleContext? context)
    {
        var open = new Stack<RuleContext>();
        var next = s_none;
        for (var c = context; c is { invokingState: >= 0 }; c = c.Parent)
        {
            if (_next.TryGetValue(c, out var known))
            {
                next = known;
                break;
            }
            open.Push(c);
        }
        foreach (var c in open)
        {
            var follow = atn.NextTokens(((RuleTransition)atn.states[c.invokingState].Transition(0)).followState);
            if (follow.Contains(TokenConstants.EPSILON))
            {
                var both = follow.Or(next);
                both.Remove(TokenConstants.EPSILON);
                next = both.Count == next.Count ? next : ReadOnly(both);
            }
            else next = follow;
            _next.Add(c, next);
        }
        return next;
    }

    private static IntervalSet ReadOnly(IntervalSet set)
    {
        set.SetReadonly(true);
        return set;
    }
}
