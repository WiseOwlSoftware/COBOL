// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>Where a source unit's text begins and ends, for every unit: a contained program's re-shaped context has no token of its own.</summary>
internal static class SourceUnitExtent
{
    /// <summary>The line of a unit's first token — where §2023:7.3.4 GR5's "all of the source text … that follows" is folded.
    /// A unit whose context carries no start token of its own (a header-less nested program, §2023:11.2.1) takes its first
    /// descendant's line.</summary>
    internal static int FirstLine(Antlr4.Runtime.ParserRuleContext c) => FirstToken(c)?.Line ?? 0;

    /// <summary>The line of a unit's last token (its END PROGRAM when it has one) — where its text ends, so a COPY statement written after it
    /// belongs to the container (<see cref="CopyNameCensus"/>). A re-shaped contained program (<c>SourceUnitForest.Reparent</c>) has no stop
    /// token of its own and takes its last descendant's line.</summary>
    internal static int LastLine(Antlr4.Runtime.ParserRuleContext c) => LastToken(c)?.Line ?? int.MaxValue;

    /// <summary>The first token of <paramref name="c"/>'s text — its own start token, or, for a re-shaped contained
    /// program (<c>SourceUnitForest.Reparent</c>) that has none, the first token of its first descendant. The ONE reader of a
    /// unit's source position: the line (<see cref="FirstLine"/>) and the character offset
    /// (<see cref="BoundUnit.SourcePosition"/>) both come from this token.</summary>
    internal static Antlr4.Runtime.IToken? FirstToken(Antlr4.Runtime.ParserRuleContext c)
    {
        if (c.Start is { } s) return s;
        for (int i = 0; i < c.ChildCount; i++)
        {
            var token = c.GetChild(i) switch
            {
                Antlr4.Runtime.ParserRuleContext p => FirstToken(p),
                Antlr4.Runtime.Tree.ITerminalNode t => t.Symbol,
                _ => null,
            };
            if (token is not null) return token;
        }

        return null;
    }

    /// <summary>The mirror of <see cref="FirstToken"/>: <paramref name="c"/>'s own stop token, else the last token of its last descendant.</summary>
    private static Antlr4.Runtime.IToken? LastToken(Antlr4.Runtime.ParserRuleContext c)
    {
        if (c.Stop is { } s) return s;
        for (int i = c.ChildCount - 1; i >= 0; i--)
        {
            var token = c.GetChild(i) switch
            {
                Antlr4.Runtime.ParserRuleContext p => LastToken(p),
                Antlr4.Runtime.Tree.ITerminalNode t => t.Symbol,
                _ => null,
            };
            if (token is not null) return token;
        }

        return null;
    }
}
