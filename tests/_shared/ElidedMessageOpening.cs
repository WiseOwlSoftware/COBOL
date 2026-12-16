// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ THE ONE DEFINITION OF "A DIAGNOSTIC MESSAGE THAT OPENS WITH AN ELIDED STATEMENT".
/// <para>A message that begins <c>CALL … USING BY VALUE</c> or <c>READ … KEY IS X</c> echoes a statement the programmer
/// never wrote: the general format's ellipsis stands for operands the binder HAS in hand, and the console renders the
/// U+2026 as <c>.</c> (<c>CALL . USING BY VALUE</c>). The cure is to name the phrase the message is about, as the
/// programmer wrote it. A mid-sentence <c>…</c> is the general format's own notation (<c>"the receiving operand of
/// SET … TO ENTRY"</c>) and is deliberately not matched: the pattern keys on the message's HEAD.</para>
/// <para><see cref="Rendered"/> finds the head in a diagnostic a compile really produced (the conformance suite's refusal
/// test, which sees whatever string-building a message passed through).</para>
/// </summary>
internal static class ElidedMessageOpening
{
    /// <summary>The head: one to four upper-case words (or a <c>{value}</c> hole standing for one), then an ellipsis in
    /// its U+2026 or three-dot spelling. <c>VERB …</c>, <c>INITIALIZE REPLACING …</c>, <c>PERFORM VARYING …</c>,
    /// <c>{verb} …</c>.</summary>
    private const string Head = @"(?:[A-Z][A-Z-]*|\{[\w.]+\})(?: (?:[A-Z][A-Z-]*|\{[\w.]+\})){0,3} (?:…|\.\.\.)";

    /// <summary>A rendered diagnostic (<c>file(l,c): error COBOLnnnn: message</c>) whose message has the head.</summary>
    public static readonly Regex Rendered = new(
        @"(?:error|warning|info) COBOL\d{4}: " + Head, RegexOptions.Compiled);
}
