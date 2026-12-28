// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The text ahead of a decision as a prediction needs it: the parentheses after a name or a function that hold further parentheses are read as if they held one
/// literal, or a literal and a colon where they hold a reference modification. What stands in them is the same operand whichever alternative the text around them takes. A
/// reference n parentheses deep is then read in as many steps as it has levels, where reading each level to its end is a step for every pair of levels, each with a
/// parser state as deep as the nest.
/// <para>The position is the one of the stream beneath, so what reads that stream meanwhile, a predicate of the grammar, stands at the same token.</para>
/// </summary>
/// <param name="tokens">The stream the parser reads.</param>
/// <param name="outlined">The stream index of the closing parenthesis of the pair that opens at an index, and whether the pair holds a colon of its own; null where the pair is read as it stands.</param>
internal sealed class OutlinedTokens(ITokenStream tokens, Func<int, (int Close, bool HoldsColon)?> outlined) : ITokenStream
{
    private static readonly int[] List = [CobolLexer.INTEGERLIT], Modifier = [CobolLexer.INTEGERLIT, CobolLexer.COLON];

    private int[]? _held;    // what the pair under the position is read as, once its opening parenthesis is behind
    private int _at, _close;

    /// <summary>Whether a pair has been read as something else than it holds.</summary>
    public bool Outlined => Through >= 0;

    /// <summary>The stream index of the closing parenthesis of the last such pair, or -1.</summary>
    public int Through { get; private set; } = -1;

    public void Consume()
    {
        if (_held is not null)
        {
            if (++_at < _held.Length) return;
            _held = null;
            tokens.Seek(_close);
        }
        else if (tokens.LA(1) is CobolLexer.REF_LPAREN or CobolLexer.FNARG_LPAREN && outlined(tokens.Index) is { } pair)
        {
            (_held, _at, _close) = (pair.HoldsColon ? Modifier : List, 0, pair.Close);
            Through = pair.Close;
        }
        else tokens.Consume();
    }

    public int LA(int i) => _held is not null && i == 1 ? _held[_at] : tokens.LA(i);

    public void Seek(int index)
    {
        _held = null;
        tokens.Seek(index);
    }

    public int Index => tokens.Index;
    public int Size => tokens.Size;
    public string SourceName => tokens.SourceName;
    public ITokenSource TokenSource => tokens.TokenSource;
    public int Mark() => tokens.Mark();
    public void Release(int marker) => tokens.Release(marker);
    public IToken LT(int k) => tokens.LT(k);
    public IToken Get(int i) => tokens.Get(i);
    public string GetText(Interval interval) => tokens.GetText(interval);
    public string GetText() => tokens.GetText();
    public string GetText(RuleContext ctx) => tokens.GetText(ctx);
    public string GetText(IToken start, IToken stop) => tokens.GetText(start, stop);
}
