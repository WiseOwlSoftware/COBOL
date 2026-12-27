// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The Format-3 PERFORM decision, written once. An inline PERFORM is Format 3 (exception-checking) iff it carries
/// any WHEN phrase (ordinary / OTHER / COMMON), a FINALLY phrase, or a [WITH] LOCATION head (ISO §2023:14.9.28.2
/// Format 3). Every reader asks this predicate, the binder's format dispatch, the COBOL0900 introduction gate
/// (<c>ControlFlowConstructGate.CheckPerformStatement</c>) and the front end's §2023:14.9.28.4 GR14 implicit PUSH ALL /
/// POP ALL placement (<see cref="Preprocessor.ExceptionPerformDirectiveScope"/>), so the three cannot drift. It
/// lives in the front end because the last of them runs before binding: the implicit POP ALL must reach the
/// conditional-compilation driver's state, which only the front end holds.
/// </summary>
public static class PerformFormat
{
    /// <summary>True when <paramref name="p"/> is an exception-checking (Format-3) PERFORM.</summary>
    public static bool IsFormat3(CobolParserCore.PerformStatementContext p) =>
        p.performWhenPhrase().Length > 0 || p.performWhenOther() is not null
        || p.performWhenCommon() is not null || p.performFinally() is not null
        || p.performInlineHead()?.performLocationPhrase() is not null;

    // ── §2023:14.9.28.3 SR8: the two facts the rule asks of a PERFORM statement, written once ──────
    // "The UNTIL EXIT phrase shall not be specified in a PERFORM statement with or under a PERFORM statement with
    // the VARYING phrase or either the TEST BEFORE or TEST AFTER phrase." The binder asks both of the statement it
    // binds (the "with" arm) and the second of every PERFORM whose range it is inside (the "under" arm).

    /// <summary>The loop-control phrases written on <paramref name="p"/>, out-of-line on the statement itself, inline on its
    /// head. The list is a superset: every format prints at most one, and more than one is COBOL2117.</summary>
    public static CobolParserCore.PerformOptionsContext[] LoopControlPhrases(CobolParserCore.PerformStatementContext p) =>
        p.performInlineHead()?.performOptions() ?? p.performOptions();

    /// <summary>Does <paramref name="p"/> specify the UNTIL EXIT phrase: the until-phrase's EXIT alternative, or the
    /// superset EXIT the grammar admits after a varying-phrase's own UNTIL or an AFTER level's?</summary>
    public static bool SpecifiesUntilExit(CobolParserCore.PerformStatementContext p) =>
        LoopControlPhrases(p).Any(phrase =>
            phrase.performUntil()?.performUntilTarget().EXIT() is not null
            || phrase.performVarying() is { } v && (v.performUntilTarget().EXIT() is not null
                || v.performVaryingAfter().Any(a => a.performUntilTarget().EXIT() is not null)));

    /// <summary>Is <paramref name="p"/> "a PERFORM statement with the VARYING phrase or either the TEST BEFORE or
    /// TEST AFTER phrase"? The TEST phrase must be written: §2023:14.9.28.3 SR1 ("If neither the TEST BEFORE nor the
    /// TEST AFTER phrase is specified, the TEST BEFORE phrase is assumed") cannot make an assumed phrase count here,
    /// because SR1 governs the until-phrase that UNTIL EXIT itself is, so SR8 would then forbid every UNTIL EXIT.</summary>
    public static bool SpecifiesVaryingOrTest(CobolParserCore.PerformStatementContext p) =>
        LoopControlPhrases(p).Any(phrase => phrase.performVarying() is not null || phrase.performUntil()?.TEST() is not null);
}
