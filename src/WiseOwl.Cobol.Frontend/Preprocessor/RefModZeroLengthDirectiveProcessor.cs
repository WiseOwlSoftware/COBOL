// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The WiseOwl COBOL <c>&gt;&gt;REF-MOD-ZERO-LENGTH</c> directive stage (ISO §2023:7.3.23): parses each surviving
/// <c>&gt;&gt;REF-MOD-ZERO-LENGTH {ON | OFF}</c> line of the FINAL preprocessed text into an
/// <see cref="OnOffDirectiveEvent"/> and blanks the line (line-count preserving, so every later token line number is
/// stable — the <c>&gt;&gt;TURN</c> H3 discipline). The binder's <c>OnOffDirectiveState</c> folds the timeline per
/// reference-modification site to decide whether a zero-length result is ALLOWED there (§2023:8.4.3.3.4 GR5c); OFF,
/// the §2023:7.3.23.3 GR1 default, raises EC-BOUND-REF-MOD. The introduction gate (§2023:7.3.23 is a COBOL-2023
/// addition, Annex E.3.3 item 23) is the <see cref="ConstructRegistry"/> row's, asked at the directive-recognition
/// point, so the message is single-sourced and the construct enters the version matrix.
/// </summary>
public static class RefModZeroLengthDirectiveProcessor
{
    private const string Keyword = "REF-MOD-ZERO-LENGTH";   // 19 characters

    /// <summary>Process <paramref name="lines"/>: collect the toggle events and blank the directive lines.
    /// ⛔ It takes NO diagnostic channel. The introduction gate (COBOL0900, kb/Work PB725) and the OPERAND
    /// check (COBOL1911, kb/Work PB794) both fire at the ONE directive-recognition point, from the same
    /// registry row, so this stage has nothing left to report — the same removal PB725 made to four stages'
    /// dialect parameters. Line-count preserving.</summary>
    /// <para><paramref name="stackOps"/> are the PUSH/POP directives of the same text, replayed over the toggles
    /// (§2023:7.3.20 / §2023:7.3.22; kb/Work PB941).</para>
    public static DirectiveTimeline<OnOffDirectiveEvent> Process(DirectiveLines lines, IReadOnlyList<DirectiveStackOp>? stackOps = null) =>
        OnOffDirectiveStage.Collect(lines, Keyword, Constructs.RefModZeroLength2023, stackOps);
}
