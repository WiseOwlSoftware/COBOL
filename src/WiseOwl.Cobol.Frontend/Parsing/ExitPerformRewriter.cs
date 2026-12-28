// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The PERFORM of an EXIT PERFORM statement is a token of its own, <c>EXIT_PERFORM</c>, which begins no statement.
/// <para>EXIT alone is a statement too (ISO §2023:14.9.14.2 format 1), so by the general formats <c>EXIT PERFORM 2 TIMES</c> begins with
/// either EXIT PERFORM (format 3) or EXIT and a PERFORM statement. No program holds the second: "The EXIT statement shall appear in a
/// sentence by itself that shall be the only sentence in the paragraph" (§2023:14.9.14.3 SR1). A parse that carried both would carry them to the END-PERFORM that may tell them apart,
/// and in a nest of n such statements would read 2ⁿ combinations. The word before settles it here, once for every reader of the
/// tokens.</para>
/// <para>The EXIT of an UNTIL EXIT phrase is no statement: the PERFORM after it is the first statement of the PERFORM that has the phrase
/// (§2023:14.9.28.2).</para>
/// </summary>
internal static class ExitPerformRewriter
{
    /// <summary>Retypes the PERFORM of each EXIT PERFORM of <paramref name="tokens"/>, a stream no parse has read.</summary>
    public static void Rewrite(CommonTokenStream tokens)
    {
        tokens.Fill();
        int last = TokenConstants.InvalidType, beforeLast = TokenConstants.InvalidType;
        foreach (var token in tokens.GetTokens())
        {
            if (token.Channel != TokenConstants.DefaultChannel) continue;
            if (token.Type == CobolLexer.PERFORM && last == CobolLexer.EXIT && beforeLast != CobolLexer.UNTIL)
                ((IWritableToken)token).Type = CobolParserCore.EXIT_PERFORM;
            (beforeLast, last) = (last, token.Type);
        }
        tokens.Seek(0);
    }
}
