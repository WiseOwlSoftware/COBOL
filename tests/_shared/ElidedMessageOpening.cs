// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ THE ONE DEFINITION OF "A DIAGNOSTIC MESSAGE THAT OPENS WITH AN ELIDED STATEMENT" (kb/Work PB388, PB4121, PB4160).
/// <para>A message that begins <c>CALL … USING BY VALUE</c> or <c>READ … KEY IS X</c> echoes a statement the programmer
/// never wrote: the general format's ellipsis stands for operands the binder HAS in hand, and the console renders the
/// U+2026 as <c>.</c> (<c>CALL . USING BY VALUE</c>). The cure is to name the phrase the message is about, as the
/// programmer wrote it. A mid-sentence <c>…</c> is the general format's own notation (<c>"the receiving operand of
/// SET … TO ENTRY"</c>) and is deliberately not matched: both patterns key on the message's HEAD.</para>
/// <para>The two halves share one head shape so they cannot drift apart: <see cref="Source"/> finds the head in the
/// C# that builds a message (<c>DiagnosticOpeningElisionDriftTests</c>, which sees every call form, reached or not),
/// and <see cref="Rendered"/> finds it in a diagnostic a compile really produced (the conformance suite's refusal
/// test, which sees whatever string-building a message passed through).</para>
/// </summary>
internal static class ElidedMessageOpening
{
    /// <summary>The head: one to four upper-case words (or a <c>{value}</c> hole standing for one), then an ellipsis in
    /// its U+2026 or three-dot spelling. <c>VERB …</c>, <c>INITIALIZE REPLACING …</c>, <c>PERFORM VARYING …</c>,
    /// <c>{verb} …</c>.</summary>
    private const string Head = @"(?:[A-Z][A-Z-]*|\{[\w.]+\})(?: (?:[A-Z][A-Z-]*|\{[\w.]+\})){0,3} (?:…|\.\.\.)";

    /// <summary>A hole standing for a deferred construct's own text (<c>{n.Construct}</c>, <c>{construct}</c>) followed by
    /// the colon that opens the sentence: the construct text is a statement the binder named, and may itself be elided
    /// (<c>SET … TO X</c>). Source-only — a rendered message has no hole to see.</summary>
    private const string ConstructHole = @"\{[\w.]*[Cc]onstruct\}:";

    /// <summary>A leading call argument that is not the message, ended by its comma: a <c>"COBOLnnnn"</c> code literal,
    /// any non-delimiter, or a parenthesized group. ONE alternation under ONE star, so the match is linear — two
    /// adjacent unbounded classes would backtrack catastrophically on the many calls that do not match.</summary>
    private const string LeadingArgument = @"(?:""COBOL\d{4}""|[^,()""]|\([^()]*\))*,";

    /// <summary>The message-reporting call forms of the compiler, followed by up to four leading arguments (the
    /// edition, the code, the severity, the id) and then the FIRST string literal: <c>Error(</c>, <c>Report(</c>,
    /// <c>BoundRejected.Report(</c>, <c>BoundFailure.Refused<BoundOperandError>(</c>, <c>InitializeErrorAction(</c>,
    /// <c>EditionDiagnostic(</c>, the warning form and the three <c>EditionContext</c> seams whose caller string IS the
    /// head of the message they write: <c>Extension(id, seen)</c> (<c>"{seen} is a nonstandard extension"</c>),
    /// <c>Removed(code, message)</c> and <c>Declined(descriptor, seen)</c> (<c>"{seen}: title"</c>).
    /// <para>The messages of the RUNNING program (kb/Work PB4212) open the same way and are caught by the same head:
    /// the emitter's <c>detail</c> that <c>CobolIndex</c> puts in front of its exception text (<c>LandAmount(…, detail, …)</c>,
    /// <c>AugmentSetTarget(…, detail)</c>), <c>FileRegistry.MisroutedVerb(verb, …)</c>, and any <c>new …Exception(</c>.</para>
    /// <para>⛔ A CONSTRUCT'S TEXT IS A HEAD TOO (kb/Work PB4268). <c>NoteExpansionDeferred(</c> and <c>BoundDeferredToExpansion(</c>
    /// carry the text of a statement the binder deferred to an expansion, and the emitter's pipeline-defect exception once
    /// opened with it (<c>$"{n.Construct}: a statement of an unexpanded …"</c>) — so the text opened a message through a
    /// <c>{…Construct}</c> hole no <c>VERB …</c> pattern can see. <see cref="ConstructHole"/> is that head: a lone hole
    /// named for a construct, then its colon.</para></summary>
    public static readonly Regex Source = new(
        @"\b(?:Error|Report|Refused|Warning|InitializeErrorAction|EditionDiagnostic|Extension|Removed|Declined"
        + @"|LandAmount|AugmentSetTarget|MisroutedVerb|NoteExpansionDeferred|BoundDeferredToExpansion|\w+Exception)\((?:" + LeadingArgument
        + @"){0,4}\s*\$?""(?:" + Head + "|" + ConstructHole + ")",
        RegexOptions.Compiled);

    /// <summary>A text that BEGINS with the head — for a string that becomes the head of a message when a registry
    /// splices it in front of one (a construct's <c>display</c> opens <c>"{display} requires COBOL-2002"</c>).</summary>
    public static readonly Regex Opening = new("^" + Head, RegexOptions.Compiled);

    /// <summary>A rendered diagnostic (<c>file(l,c): error COBOLnnnn: message</c>) whose message has the head.</summary>
    public static readonly Regex Rendered = new(
        @"(?:error|warning|info) COBOL\d{4}: " + Head, RegexOptions.Compiled);
}
