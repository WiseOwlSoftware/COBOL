// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>One toggle of an <c>{ ON | OFF }</c> directive whose ON is un-underlined (<c>&gt;&gt;LEAP-SECOND</c>
/// §2023:7.3.17, <c>&gt;&gt;PROPAGATE</c> §2023:7.3.21, <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> §2023:7.3.23), anchored to its
/// 1-based line in the FINAL preprocessed text, directly comparable to an ANTLR token's <c>Start.Line</c>. The
/// <see cref="DirectiveResults"/> member that holds the timeline names the directive; the binder's one fold of every
/// such timeline is <c>OnOffDirectiveState</c> (kb/Work PB6668).</summary>
/// <param name="Line">The directive's 1-based line in the final preprocessed text. A compiler directive applies to the
/// text that FOLLOWS it (§2023:7.3.4 GR5) and occupies its own whole line, so every fold is strict
/// <c>Line &lt; siteLine</c>.</param>
/// <param name="On">ON (written, or implied by the bare directive, since each of the three formats leaves ON
/// un-underlined) versus OFF.</param>
public sealed record OnOffDirectiveEvent(int Line, bool On);

/// <summary>
/// The ONE collection loop of an <c>{ ON | OFF }</c> toggle directive whose ON is un-underlined (<c>&gt;&gt;LEAP-SECOND</c>
/// §2023:7.3.17.2, <c>&gt;&gt;PROPAGATE</c> §2023:7.3.21.2, <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> §2023:7.3.23.2; kb/Work PB2156,
/// census R0-0054): each line the directive parse recognizes as the directive becomes one toggle event, in line order,
/// and the line is blanked, line-count preserving (the <c>&gt;&gt;TURN</c> H3 discipline). The PUSH/POP program of the
/// same text is replayed over the events (§2023:7.3.20 / §2023:7.3.22; kb/Work PB941).
/// <para>⛔ It takes NO diagnostic channel: the EDITION question was answered at the directive-recognition point
/// (<c>CompilerDirectiveCatalog</c>, kb/Work PB725), the OPERAND question by the row's <c>directiveOperand</c> column
/// (COBOL1911, kb/Work PB794) and the PLACEMENT question by <c>DirectivePlacementPass</c> (kb/Work PB1378), so a malformed
/// operand was reported there and adds no event here. Each directive's own stage keeps only its keyword and its
/// registry row; the loop and the event type <see cref="OnOffDirectiveEvent"/> are these ones (kb/Work PB6668).</para>
/// </summary>
internal static class OnOffDirectiveStage
{
    /// <summary>Collect the toggles of the directive <paramref name="keyword"/> (registry row <paramref name="row"/>)
    /// from <paramref name="lines"/>, each one <see cref="OnOffDirectiveEvent"/> of its 1-based line and its ON (written,
    /// or implied by the bare directive) versus OFF, and consume the directive lines.</summary>
    public static DirectiveTimeline<OnOffDirectiveEvent> Collect(
        DirectiveLines lines, string keyword, string row, IReadOnlyList<DirectiveStackOp>? stackOps)
    {
        if (!lines.Any) return DirectiveTimeline<OnOffDirectiveEvent>.Empty;
        var events = new DirectiveEventLog<OnOffDirectiveEvent>();
        // The ONE compiler-directive line parse (kb/Work PB794), done once by DirectiveLines: it removes the §2023:7.3.3
        // SR3/SR4 inline comment, so `>>LEAP-SECOND ON *> on` folds ON instead of drawing a malformed-operand error.
        foreach (var line in lines.Of(keyword))
        {
            if (CompilerDirectiveCatalog.TryOperandWord(keyword, line.Parsed.Operand, out string word)
                && word is "" or "ON" or "OFF")
                events.Add(row, line.Line, new OnOffDirectiveEvent(line.Line, word != "OFF"));   // ON is un-underlined, so the bare directive selects it
            lines.Consume(line);   // blank, never delete — line-count preserving (the >>TURN H3 discipline)
        }
        return events.ToTimeline(stackOps ?? []);
    }
}
