// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE FUNNEL FOR REFUSING ANNEX A.4.2 SCREEN HANDLING — the module docs/CONFORMANCE.md §5
/// records as <b>Not claimed</b>, and the largest declined module in the standard (27 listed elements, ~150
/// traceability rows).
///
/// <para><b>The licence, and why a refusal rather than a warning.</b> A.4.1: "An implementation shall accept the
/// syntax and provide the functionality for an optional element only when support for that language element is
/// claimed by the implementor." That is a prohibition on ACCEPTING, which is why the whole module is an ERROR
/// here and not the §2023:4.2.6 recognize-and-warn the Annex A.3 processor-dependent facilities get (1580 VALIDATE). A.4.1 ¶2 — "Any associated syntax rules, general rules, other
/// rules, exception conditions, and I-O status values are also optional, even if not explicitly listed" —
/// extends the licence from the 27 printed items to the clauses' rules and to the EC-SCREEN family.</para>
///
/// <para><b>What this replaced.</b> Before it, ONE of the module's six source shapes was diagnosed — the SCREEN
/// SECTION header, and by a bare <c>"COBOL1560"</c> string literal with no descriptor, so the code had no
/// docs/DIAGNOSTICS.md row and the catalog still called its band "earmarked". The other five were a SILENT
/// REINTERPRETATION as a supported format (<c>ACCEPT screen-name</c> and <c>DISPLAY screen-name</c> are
/// token-identical to their DEVICE formats and bound as those — a declined facility that compiled and moved the
/// wrong data), a SILENT ACCEPT (the SPECIAL-NAMES CURSOR / CRT STATUS clauses parsed and no binder read them;
/// the four EC-SCREEN names sit in ExceptionCatalog with no raise site and no reader), or a generic COBOL0001.
/// </para>
///
/// <para><b>The clause table is the mechanism, not a list.</b> Every alternative of the grammar's
/// <c>screenClause</c> rule has a row here naming the clause and its ISO §, and every site passes that name to
/// <see cref="EditionContext.Declined"/> as the <c>seen</c> phrase, so the emitted message OPENS with what the
/// user wrote — <c>COBOL1560: the AUTO clause (ISO §2023:13.18.3): A SCREEN SECTION construct …</c> — because a
/// witness that could only assert "some screen thing was refused" would pass for the wrong reason on every one
/// of the nineteen clauses. <c>ScreenFacilityConstructDriftTests</c> reads <c>CobolScreen.g4</c> and fails when
/// an alternative has no row, so a clause added to the grammar cannot ship un-named
/// (feedback_measure_the_selectors_complement).</para>
/// </summary>
internal static class ScreenFacility
{
    /// <summary>One screen construct: the phrase the diagnostic opens with (the <c>seen</c> half handed to
    /// <see cref="EditionContext.Declined"/>), and the ISO clause that defines it. The phrase is the witness
    /// discriminator — a negative golden's <c>.err</c> reads <c>COBOL1560: the AUTO clause</c>, which no
    /// other site can produce.</summary>
    private readonly record struct Fact(string Phrase, string Iso);

    /// <summary>Grammar rule → the construct it recognizes, keyed by the generated rule INDEX (<c>CobolParserCore.RULE_*</c>): a grammar
    /// rule is no COBOL word, so the table is keyed by a value of its own (docs/rearchitecture/DESIGN-listing.md section 6.7.2's last
    /// row), and a rule renamed in the grammar breaks the build here. The drift test compares the rule NAMES
    /// (<see cref="CoveredClauseRules"/>) against the <c>.g4</c> text.</summary>
    private static readonly Dictionary<int, Fact> ClauseFacts = new()
    {
        // The screen-only clauses (Annex A.4.2 items 2-7, 12-19, 23, 26, 27 — each optional WHOLE).
        [Core.RULE_screenAutoClause]            = new("the AUTO clause", "13.18.3"),
        [Core.RULE_screenBackgroundColorClause] = new("the BACKGROUND-COLOR clause", "13.18.4"),
        [Core.RULE_screenBellClause]            = new("the BELL clause", "13.18.6"),
        [Core.RULE_screenBlankClause]           = new("the BLANK clause", "13.18.7"),
        [Core.RULE_screenBlinkClause]           = new("the BLINK clause", "13.18.9"),
        [Core.RULE_screenColumnClause]          = new("the COLUMN clause, format 2 (screen item)", "13.18.14"),
        [Core.RULE_screenEraseClause]           = new("the ERASE clause", "13.18.21"),
        [Core.RULE_screenForegroundColorClause] = new("the FOREGROUND-COLOR clause", "13.18.23"),
        [Core.RULE_screenFromClause]            = new("the FROM clause", "13.18.25"),
        [Core.RULE_screenFullClause]            = new("the FULL clause", "13.18.26"),
        [Core.RULE_screenHighlightClause]       = new("the HIGHLIGHT clause", "13.18.30"),
        [Core.RULE_screenLineClause]            = new("the LINE clause, format 2 (screen item)", "13.18.35"),
        [Core.RULE_screenLowlightClause]        = new("the LOWLIGHT clause", "13.18.36"),
        [Core.RULE_screenRequiredClause]        = new("the REQUIRED clause", "13.18.47"),
        [Core.RULE_screenReverseVideoClause]    = new("the REVERSE-VIDEO clause", "13.18.48"),
        [Core.RULE_screenSecureClause]          = new("the SECURE clause", "13.18.50"),
        [Core.RULE_screenToClause]              = new("the TO clause", "13.18.56"),
        [Core.RULE_screenUnderlineClause]       = new("the UNDERLINE clause", "13.18.59"),
        // ⚠ A.4.2 OMITS THE USING CLAUSE, and that is a defect in the standard, not a licence gap. §2023:13.18.61.1:
        // "The USING clause identifies data to be used both as the destination in an ACCEPT screen statement and
        // the source for a DISPLAY screen statement" — it is purely screen and is reachable only from a screen
        // description entry, which item 20 makes optional in BOTH its formats. The licence is item 20 (the entry
        // has no other syntactic context), NOT A.4.1 ¶2, whose "even if not explicitly listed" attaches to the
        // RULES hanging off a listed element and cannot make an unlisted CLAUSE optional. The LINE clause format
        // 2 is omitted from the printed list the same way and rides the same licence.
        [Core.RULE_screenUsingClause]           = new("the USING clause", "13.18.61"),
        // The clauses a screen description entry SHARES with a data description entry. They are refused HERE
        // because the entry that contains them has no other syntactic context (§2023:13.17 — item 20), never because
        // the clause itself is optional: PICTURE, VALUE, OCCURS, USAGE, SIGN, JUSTIFIED, BLANK WHEN ZERO and
        // GLOBAL are all core language everywhere else, and nothing in this file may be read as declining them.
        [Core.RULE_pictureClause]               = new("the PICTURE clause of a screen description entry", "13.18.40"),
        [Core.RULE_valueClause]                 = new("the VALUE clause of a screen description entry", "13.18.63"),
        [Core.RULE_occursClause]                = new("the OCCURS clause of a screen description entry", "13.18.38"),
        [Core.RULE_usageClause]                 = new("the USAGE clause of a screen description entry", "13.18.60"),
        [Core.RULE_signClause]                  = new("the SIGN clause of a screen description entry", "13.18.52"),
        [Core.RULE_justifiedClause]             = new("the JUSTIFIED clause of a screen description entry", "13.18.32"),
        [Core.RULE_blankWhenZeroClause]         = new("the BLANK WHEN ZERO clause of a screen description entry", "13.18.8"),
        [Core.RULE_globalClause]                = new("the GLOBAL clause of a screen description entry", "13.18.27"),
    };

    /// <summary>The rule names the drift test expects to find as <c>screenClause</c> alternatives.</summary>
    internal static IReadOnlyCollection<string> CoveredClauseRules => [.. ClauseFacts.Keys.Select(rule => Core.ruleNames[rule])];

    /// <summary>Where the edition in force defines and lists a screen element: COBOL-2023 in Annex A.4.2, COBOL-2014 in Annex A.4.1,
    /// and COBOL-2002, whose screen handling is no optional module, by its clause and §2002:B.3 item 1, which lists the screen
    /// section, the CURSOR and CRT STATUS clauses and the screen formats of ACCEPT and DISPLAY as processor-dependent (kb/Work PB7652). At COBOL-85, which has no screen
    /// handling, the 2023 text (the descriptor's <see cref="DiagnosticDescriptor.No1985Rule"/>).</summary>
    private static string Listed(EditionContext edition, string y2023, string y2002, string y2014) =>
        edition.Edition.Cite(y2023, y2023, y2002, y2014);

    /// <summary>The construction switch (docs/rearchitecture/DESIGN-screen-facility.md section 8): whether this compilation builds
    /// the screen module instead of refusing it. This is the one reader of <see cref="EditionContext.ScreenUnderConstruction"/>:
    /// every report of this funnel says nothing when it is on, and a binder that goes on to bind a screen construct asks here.
    /// ANSI X3.23-1985 has no screen handling (<see cref="EditionInfo.HasScreenHandling"/>), so at that edition the answer is no and
    /// every screen construct is refused as it is with the switch off.</summary>
    [WiseOwl.Cobol.Runtime.EditionDerived]
    internal static bool Constructing(EditionContext edition) => edition.ScreenUnderConstruction && edition.Edition.HasScreenHandling;

    // ── The data / environment division surface — COBOL1560 ────────────────────────────────────────────────

    /// <summary>Refuse a SCREEN SECTION (ISO §2023:13.9) and everything in it: the section header, each screen
    /// description entry (§2023:13.17) that names a screen-name (the entry-name clause format 2, §2023:13.18.20), and each
    /// clause written inside one. One diagnostic per DISTINCT clause kind, not per occurrence — a fifty-item
    /// screen record should not print fifty copies of the same refusal, and the witness only needs the kind.
    /// <para>The section goes on the refusal ledger (<see cref="EditionContext.NoteEntryRefusalReported"/>) keyed by
    /// <paramref name="scr"/>, the key <see cref="DataNames.DeclinedScreenSection"/> names to a reference.</para>
    /// <para>Appends each screen-name an entry writes to <paramref name="screenNames"/>, in source order (the symbol table
    /// declares them, <see cref="DataNames.DeclareScreenNames"/>), so the reference sites can suppress the §2023:8.4.2.1 UNDEFINED report:
    /// "declared in a refused section" and "not defined at all" are different verdicts, and only the first is
    /// true here (kb/Work R32 — the differential's <c>syn_screen:221</c> flip came from conflating them).</para>
    /// </summary>
    public static void ReportSection(EditionContext edition, Core.ScreenSectionContext scr, ICollection<string> screenNames)
    {
        if (Constructing(edition)) return;
        using (edition.At(scr))
            edition.Declined(DiagnosticCatalog.ScreenFacilityUnsupported, "the SCREEN SECTION " + Listed(edition,
                "(ISO §2023:13.9; Annex A.4.2 items 8 and 22)", "(ISO §2002:13.8; §2002:B.3 item 1)", "(ISO §2014:13.9; Annex A.4.1 items 8 and 22)"));
        // Every entry of the section is refused with it: on the refusal ledger, so a reference to a screen-name is this one
        // report's consequence (NameResolution; kb/Work PB7440).
        if (edition.Refuses(DiagnosticCatalog.ScreenFacilityUnsupported)) edition.NoteEntryRefusalReported(scr);

        var seen = new HashSet<int>();
        foreach (var entry in scr.screenDescriptionEntry())
        {
            if (entry.dataName()?.cobolWord()?.GetText() is { } sn) screenNames.Add(sn);
            foreach (var clause in entry.screenDescriptionBody()?.screenClause() ?? [])
                ReportClause(edition, clause, seen);
        }
    }

    /// <summary>Name the ONE clause a <c>screenClause</c> node matched. The rule name is read off the matched
    /// child context, so the table above is the only place a clause's identity is written down.</summary>
    private static void ReportClause(EditionContext edition, Core.ScreenClauseContext clause, HashSet<int> seen)
    {
        if (clause.GetChild(0) is not ParserRuleContext inner) return;
        if (!ClauseFacts.TryGetValue(inner.RuleIndex, out var fact) || !seen.Add(inner.RuleIndex)) return;
        using var _ = edition.At(inner);
        // The clause number is the edition's: every screen clause is written under the same heading in 2002 and 2014
        // (kb/Work PB7540), so the one-citation string carries across.
        edition.Declined(DiagnosticCatalog.ScreenFacilityUnsupported, $"{fact.Phrase} (ISO {edition.Edition.CitingInForce($"§2023:{fact.Iso}")})");
    }

    /// <summary>Refuse the SPECIAL-NAMES CURSOR and CRT STATUS clauses (ISO §2023:12.3.7; Annex A.4.2 item 25). Both
    /// parsed and were read by NO binder at all before this — <c>CRT STATUS IS WS-CRT</c> compiled clean with
    /// zero diagnostics of any kind, which is the exact shape a "documented non-support" verdict may not have.
    /// The CRT status is the §2023:9.2.3 conceptual entity an ACCEPT screen statement sets; with no screen statement
    /// it can never be written, so a program reading it would silently see its VALUE clause content forever.</summary>
    public static void ReportCursorClause(EditionContext edition, Core.CursorClauseContext cur)
    {
        if (Constructing(edition)) return;
        using var _ = edition.At(cur);
        edition.Declined(DiagnosticCatalog.ScreenFacilityUnsupported,
            "the SPECIAL-NAMES CURSOR clause " + Listed(edition, "(ISO §2023:12.3.7; Annex A.4.2 item 25)", "(ISO §2002:12.2.6; §2002:B.3 item 1)",
                "(ISO §2014:12.3.6; Annex A.4.1 item 24)") + " — the cursor position it names is set only by an ACCEPT screen statement");
    }

    /// <summary>Refuse the OPTIONS paragraph's <c>INITIALIZE … SCREEN …</c> target (ISO §2023:11.9.10.4 GR3).
    /// <para>⛔ ONLY THE EXPLICIT LEG. GR1 makes <c>ALL</c> imply LOCAL-STORAGE, SCREEN and WORKING-STORAGE, and
    /// two of those three are supported — so <c>INITIALIZE ALL SECTION TO SPACES</c> is legal source and stays
    /// legal. The standard wrote GR1 and GR3 as separate rules; this refusal follows that split exactly.</para>
    /// <para>This is the module's SEVENTH source shape, and the A.4.2 selector's
    /// witness object does not name it: the clause parses, <c>OptionsBinder</c> sets <c>OptionsSections.Screen</c>, and
    /// nothing anywhere reads the flag.</para></summary>
    public static void ReportOptionsInitializeScreen(EditionContext edition, Core.OptionsInitializeSectionContext s)
    {
        if (Constructing(edition)) return;
        using var _ = edition.At(s);
        edition.Declined(DiagnosticCatalog.ScreenFacilityUnsupported,
            // The INITIALIZE clause of OPTIONS is COBOL-2023's: below it the edition gate beside this refusal names it, and
            // this message cites no clause the edition in force lacks.
            "the SCREEN target of the OPTIONS paragraph's INITIALIZE clause"
            + Listed(edition, " (ISO §2023:11.9.10)", "", "") + " initializes the screen section — write LOCAL-STORAGE and/or "
            + "WORKING-STORAGE, or ALL, which stays legal because "
            + Listed(edition, "§2023:11.9.10.4 GR1's other two targets are supported", "its other two targets are supported",
                "its other two targets are supported"));
    }

    /// <summary>The CRT STATUS twin of <see cref="ReportCursorClause"/> — same clause, same item 25.</summary>
    public static void ReportCrtStatusClause(EditionContext edition, Core.CrtStatusClauseContext crt)
    {
        if (Constructing(edition)) return;
        using var _ = edition.At(crt);
        edition.Declined(DiagnosticCatalog.ScreenFacilityUnsupported,
            "the SPECIAL-NAMES CRT STATUS clause " + Listed(edition, "(ISO §2023:12.3.7; Annex A.4.2 item 25) — the CRT status (§2023:9.2.3)",
                "(ISO §2002:12.2.6; §2002:B.3 item 1) — the CRT status (§2002:9.2.3)", "(ISO §2014:12.3.6; Annex A.4.1 item 24) — the CRT status (§2014:9.2.3)")
            + " is set only by an ACCEPT screen statement");
    }

    // ── The procedure division surface — COBOL1707 ─────────────────────────────────────────────────────────

    /// <summary>Refuse ACCEPT format 3 (ISO §2023:14.9.1; Annex A.4.2 item 1). <paramref name="why"/> records HOW the
    /// screen format was recognized, because the two recognitions are not equally obvious: a positioning or
    /// exception phrase is unmistakable, while a bare <c>ACCEPT screen-name-1</c> is token-identical to the
    /// format-1 device ACCEPT and is told apart ONLY by the operand being a screen-name.</summary>
    public static void ReportAcceptScreen(EditionContext edition, string why)
    {
        if (Constructing(edition)) return;
        edition.Declined(DiagnosticCatalog.ScreenStatementUnsupported,
            "the ACCEPT statement's screen format 3 " + Listed(edition, "(ISO §2023:14.9.1; Annex A.4.2 item 1)", "(ISO §2002:14.8.1; §2002:B.3 item 1)",
                "(ISO §2014:14.9.1; Annex A.4.1 item 1)") + $" — {why}; it is refused "
            + "rather than re-read as the format-1 device ACCEPT, which would transfer device input into a "
            + "screen record");
    }

    /// <summary>Refuse DISPLAY format 2 (ISO §2023:14.9.11; Annex A.4.2 item 9 — whose printed cross-reference reads
    /// "(14.9.10)", the DELETE statement, a defect in the standard, re-derived
    /// independently by the A.4.2 selector; the element is named unambiguously by its text, so the licence
    /// holds and only the number is wrong).</summary>
    public static void ReportDisplayScreen(EditionContext edition, string why)
    {
        if (Constructing(edition)) return;
        edition.Declined(DiagnosticCatalog.ScreenStatementUnsupported,
            "the DISPLAY statement's screen format 2 " + Listed(edition, "(ISO §2023:14.9.11; Annex A.4.2 item 9)", "(ISO §2002:14.8.10; §2002:B.3 item 1)",
                "(ISO §2014:14.9.10; Annex A.4.1 item 9)") + $" — {why}; it is refused "
            + "rather than re-read as the format-1 device DISPLAY, which would print the screen record's "
            + "characters instead of painting a screen");
    }

    /// <summary>Refuse SET format 6 (ISO §2023:14.9.39; Annex A.4.2 item 24) — <c>SET screen-name-1 ATTRIBUTE
    /// {BELL|BLINK|HIGHLIGHT|LOWLIGHT|REVERSE-VIDEO|UNDERLINE} {ON|OFF}</c>. Note the printed format has no
    /// <c>TO</c>; the attribute words are followed directly by ON or OFF.</summary>
    public static void ReportSetAttribute(EditionContext edition, string screenName)
    {
        if (Constructing(edition)) return;
        edition.Declined(DiagnosticCatalog.ScreenStatementUnsupported,
            "the SET statement's screen attribute format 6 " + Listed(edition, "(ISO §2023:14.9.39; Annex A.4.2 item 24)",
                "(ISO §2002:14.8.35)", "(ISO §2014:14.9.35; Annex A.4.1 item 23)") + $" applied to '{screenName}'");
    }

    // ⛔ THE EC-SCREEN EXCEPTION-NAMES ARE NOT REFUSED HERE. Annex A.4.2 item 10's six written-name sites
    // — the RAISING phrases of EXIT (§2023:14.9.14), GOBACK (§2023:14.9.18) and the procedure division header
    // (§2023:14.2.1; legality §2023:14.2.2 SR7–SR9), the USE statement (§2023:14.9.49), the WHEN phrase of PERFORM
    // (§2023:14.9.28), RAISE (§2023:14.9.29) and the &gt;&gt;TURN directive (§2023:7.3.25) — are the SAME six every
    // declined module owns, so the refusal lives in the ONE resolution funnel that serves them all:
    // `EcNameResolution.Advise`, over the `DeclinedEcFamilies` table, where this module is one row
    // carrying COBOL1707 as its descriptor. This wave shipped a second predicate for that job and the
    // A.4.14/A.4.3 wave shipped the table; the table won (feedback_one_mechanism_per_job).
}
