// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⛔ A RIGHT PARENTHESIS THAT CLOSES NOTHING IS ONE FAULT, AND NOTHING AROUND IT IS (kb/Work PB9202). ISO §2023:8.3.5 SR4: "Except in
/// pseudo-text, parentheses may appear only in balanced pairs of left and right parentheses". The parse ends the statement
/// before such a parenthesis, and with it every statement around it whose terminator is still to come, so a recovery there blames
/// the next WHEN and the END-EVALUATE, both correct. So the parenthesis is taken out of the text the parse reads
/// and the source is parsed again (<see cref="ReservationGateRewriter.ParseToFixpoint"/>, the loop of every decision only
/// the parse can make): the rest is judged as written, and the parenthesis is reported once (<see cref="Violations"/>).
/// <para>Only a parenthesis a pass REFUSED is taken: where the parse fails before it (<c>FUNCTION MAX A B)</c>, the left
/// parenthesis missing), the fault is where the parse failed. Unbalanced is counted over the sentence or entry, because a
/// separator period stands inside no pair. A comment-entry's text holds no separators
/// (<see cref="CommentEntryTokens"/>).</para>
/// </summary>
internal sealed class UnbalancedParenthesisReading(CommonTokenStream tokenStream)
{
    private readonly List<IToken> _taken = [];

    /// <summary>Was any parenthesis taken out of the text?</summary>
    public bool Any => _taken.Count > 0;

    /// <summary>Takes the unbalanced right parentheses the pass that just ran refused out of the stream. Returns whether there was
    /// one, in which case the caller parses again; each round takes at least one more token, so the loop ends.</summary>
    public bool Revise(IParseTree tree, IReadOnlyList<IToken> offenders)
    {
        HashSet<int>? commentEntries = null;
        bool changed = false;
        foreach (var offender in offenders)
        {
            if (!CobolErrorStrategy.IsCloseParen(offender.Type) || offender.Channel != Lexer.DefaultTokenChannel
                || offender is not IWritableToken token || !ClosesNothing(offender)
                || (commentEntries ??= CommentEntryTokens.Of(tree)).Contains(offender.TokenIndex))
                continue;
            token.Channel = Lexer.Hidden;
            _taken.Add(offender);
            changed = true;
        }
        if (changed) tokenStream.Seek(0);
        return changed;
    }

    /// <summary>Is no left parenthesis of the sentence or entry open where <paramref name="close"/> stands?</summary>
    private bool ClosesNothing(IToken close)
    {
        int depth = 0;
        for (var token = TokenSpan.PreviousDefault(tokenStream, close.TokenIndex); token is not null && token.Type != CobolLexer.DOT;
             token = TokenSpan.PreviousDefault(tokenStream, token.TokenIndex))
        {
            if (CobolErrorStrategy.IsCloseParen(token.Type)) depth++;
            else if (CobolErrorStrategy.IsOpenParen(token.Type) && depth-- == 0) return false;
        }
        return true;
    }

    /// <summary>The report of each parenthesis taken, in source order.</summary>
    public IEnumerable<ScreenViolation> Violations(EditionInfo edition)
        => _taken.OrderBy(t => t.TokenIndex).Select(t => new ScreenViolation(t, DiagnosticCatalog.UnbalancedRightParenthesis,
            "this right parenthesis closes no left parenthesis: parentheses are written in balanced pairs "
            + $"({EditionInfo.Designated(edition.Cite("§1985:IV.4.2.1 SR4", "§2023:8.3.5 SR4", y2002: "§2002:8.3.2 SR4", y2014: "§2014:8.3.2 SR4"))})"));
}
