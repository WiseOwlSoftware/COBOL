// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>Tokens the source does not write and the parse reads: what a program forgot where its absence is certain from the tokens alone (a separator period,
/// <see cref="MissingPeriodStream"/>; an end marker, <see cref="MissingEndMarkers"/> and <see cref="MissingProgramMarkers"/>; the header of a division, <see cref="MissingDivisionHeaders"/>). The stream then holds a program with the fault repaired, the fault is reported once, and
/// the parse needs no recovery from it.</summary>
public static class VirtualTokens
{
    /// <summary>Is <paramref name="token"/> one the source does not write? Its span is empty: it stands at the start of the token it precedes and covers no
    /// character. The end-of-file token covers none either and is no such token.</summary>
    public static bool IsVirtual(IToken token) => token.StopIndex < token.StartIndex && token.Type != TokenConstants.EOF;

    /// <summary>A token of several that stand together, an end marker or a division header, told by its type from a virtual separator period that stands alone.</summary>
    internal sealed class PhraseToken(IToken before) : CommonToken(before);

    /// <summary><paramref name="token"/>, a copy of the token it stands before, with the type and text of the missing one and no characters.</summary>
    internal static CommonToken At(CommonToken token, int type, string text)
    {
        (token.Type, token.Text, token.StopIndex) = (type, text, token.StartIndex - 1);
        return token;
    }

    /// <summary>A virtual token that a guess put in for a wrong or missing word (<see cref="WrongWordReading"/>). What holds one is not what the source wrote, so nothing but the fault is said of it
    /// (<see cref="ParseFaults"/>).</summary>
    internal sealed class Guessed(IToken before) : CommonToken(before);

    /// <summary>Put each token of <paramref name="inserted"/> before the token at its index, which is an index of the stream as it stands, in ascending order. Every token's
    /// <see cref="IToken.TokenIndex"/> is its index after it.</summary>
    internal static void Insert(CommonTokenStream stream, IReadOnlyList<(int Before, IToken Token)> inserted)
    {
        if (inserted.Count == 0) return;
        var tokens = stream.GetTokens();
        var merged = new List<IToken>(tokens.Count + inserted.Count);
        int next = 0;
        for (int i = 0; i < tokens.Count; i++)
        {
            for (; next < inserted.Count && inserted[next].Before == i; next++) merged.Add(inserted[next].Token);
            merged.Add(tokens[i]);
        }
        Replace(stream, merged);
    }

    /// <summary>Take the tokens <paramref name="removed"/> out again.</summary>
    internal static void Remove(CommonTokenStream stream, IReadOnlySet<IToken> removed)
    {
        if (removed.Count > 0) Replace(stream, [.. stream.GetTokens().Where(token => !removed.Contains(token))]);
    }

    private static void Replace(CommonTokenStream stream, List<IToken> with)
    {
        var tokens = stream.GetTokens();
        tokens.Clear();
        foreach (var token in with) tokens.Add(token);
        for (int i = 0; i < tokens.Count; i++)
            if (tokens[i] is IWritableToken writable) writable.TokenIndex = i;
        stream.Seek(0);
    }
}
