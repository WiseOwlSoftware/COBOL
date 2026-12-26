// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The presentation of one report's groups (ISO §2023:13.18.35.4 LINE, §2023:13.18.37.4 NEXT GROUP, §2023:13.18.57.4
/// TYPE, §2023:14.9.16.4 GR6 page advance): the group registry, each group's processing prologue (its rolled additions,
/// its USE BEFORE REPORTING declarative and SUPPRESS, its presence snapshot — §2023:14.9.49.4 GR8, §2023:14.9.45,
/// §2023:13.18.41.4 GR2), the page-fit test and the page advance it causes, the line numbers of a group's lines, the
/// NEXT GROUP clause, GROUP INDICATE (§2023:13.18.28.4) and the CODE clause (§2023:13.18.12). ONE mechanism composes
/// every report line: a generated compose delegate invoked at presentation time (§2023:13.18.53.4 GR3 — the implicit
/// MOVE executes when the line is printed), after LINE-COUNTER is set to the line's number (§2023:13.18.35.4 GR6).
/// An owned collaborator of <see cref="CobolReport"/>: it places lines through <see cref="PageAdvance"/>, adds and
/// resets through <see cref="SumCounters"/> and reads the control values a page group sees from
/// <see cref="ReportControlBreaks"/> (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class ReportGroupPresentation(CobolReport report, ReportState state, PageAdvance page, SumCounters sums,
    ReportControlBreaks controls, int lastControlHeading, int lastDetail)
{
    private readonly CobolReport _report = report;
    private readonly ReportState _state = state;
    private readonly PageAdvance _page = page;
    private readonly SumCounters _sums = sums;
    private readonly ReportControlBreaks _controls = controls;

    // Page regions the page-fit test reads (§2023:13.18.39.4 GR2, binder-supplied GR3 defaults; §2023:13.18.57.4 GR8).
    private readonly int _lastControlHeading = lastControlHeading;
    private readonly int _lastDetail = lastDetail;

    /// <summary>The <see cref="ReportGroup.Index"/> of the group whose USE BEFORE REPORTING declarative is running
    /// NOW (−1 = none) — the only group a §2023:14.9.45 SUPPRESS can still inhibit (see <see cref="SuppressPrinting"/>).</summary>
    private int _hookGroup = -1;

    /// <summary>A SUPPRESS naming <see cref="_hookGroup"/> executed during that group's own hook (§2023:14.9.45.4 GR1/GR2).</summary>
    private bool _hookSuppressed;

    // ── The CODE clause (ISO §2023:13.18.12) ──────────────────────────────────────────────────────────────────────
    private Func<string>? _codeRead;       // literal-1 (a constant) or identifier-1 (read at each evaluation); null = no CODE clause

    /// <summary>Register the report's CODE clause (§2023:13.18.12.2): <paramref name="read"/> yields literal-1, or the
    /// character image of identifier-1 each time it is called. The engine calls it at the points GR3 names
    /// (<see cref="EvaluateCode"/>); until the first evaluation the code is empty.</summary>
    internal void SetCode(Func<string> read) => _codeRead = read;

    /// <summary>The characters in force: what an evaluation of identifier-1 that gave no value leaves (§2023:13.18.12.4 GR3). Before any evaluation has given one they are spaces,
    /// <paramref name="positions"/> of them, because the characters of the code "are included in the logical record size" (GR2) whatever they are.</summary>
    internal string CodeInForce(int positions) => _state.Code.Length > 0 ? _state.Code : new string(' ', positions);

    /// <summary>⛔ THE ONE EVALUATION OF THE CODE CLAUSE (§2023:13.18.12.4 GR3 — "If identifier-1 is specified, it is evaluated
    /// at the start of the processing for each body group, either during page advance processing, as detailed in the
    /// GENERATE statement, or whenever page advance processing is not performed. The resultant value is used until the
    /// next evaluation."). An evaluation is always for the body group about to be
    /// presented (<see cref="_codeIsForNextBody"/>). It is made where that group's first record is written: before the headings of the
    /// report's first page or of a new page (the first GENERATE; <see cref="AdvancePage"/>, §2023:14.9.16.4 GR6c), whose records carry
    /// the code too, else by <see cref="PresentBody"/>. A literal re-reads as the same constant.</summary>
    internal void EvaluateCode()
    {
        _state.Code = _codeRead?.Invoke() ?? "";
        _codeIsForNextBody = true;
    }

    /// <summary>The code in force was evaluated for a body group that is not presented yet, so <see cref="PresentBody"/> does not evaluate
    /// it again. The group's presentation ends it, and so does the statement.</summary>
    private bool _codeIsForNextBody;

    /// <summary>Every group of the report, indexed by <see cref="ReportGroup.Index"/> (report-description order).</summary>
    private readonly List<ReportGroup> _groups = [];

    /// <summary>Slot <paramref name="slot"/> of group <paramref name="group"/>'s current presence snapshot — what a
    /// generated compose asks for a conditioned printable item (ISO §2023:13.18.41.4 GR2). The compose
    /// runs only inside that group's presentation, after <see cref="BeginPresentation"/> took the snapshot.</summary>
    internal bool IsPresent(int group, int slot) => _groups[group].IsPresent(slot);

    /// <summary>The executing statement's USE BEFORE REPORTING selector (ISO §2023:14.9.49.4 GR4/GR8): asked with a
    /// group's <see cref="ReportGroup.Index"/> just before that group is produced, it runs the qualifying
    /// declarative — the one in the source element containing the GENERATE / TERMINATE, else a GLOBAL one of a
    /// container — and answers its <see cref="DispatchResult"/>: <see cref="DispatchResult.NoHandler"/> when none
    /// qualified, else the action of the one that ran (a RESUME's, <see cref="RunBeforeReporting"/>). Set for the
    /// duration of one GENERATE or TERMINATE and cleared after it; null when no declarative anywhere in the
    /// statement's scope names a group of this report.</summary>
    private Func<int, int>? _beforeReporting;

    private ReportGroup? _reportHeading, _pageHeading, _pageFooting, _reportFooting;
    private readonly Dictionary<string, ReportGroup> _details = new(CobolNames.Comparer);
    private readonly SortedDictionary<int, ReportGroup> _controlHeadings = [];   // by control level (0 = most major)
    private readonly SortedDictionary<int, ReportGroup> _controlFootings = [];

    /// <summary>Register <paramref name="g"/> (<see cref="CobolReport.AddGroup"/>): its <see cref="ReportGroup.Index"/> is
    /// its ordinal in report-description order, and each type keeps one slot (one per control level for CH and CF).</summary>
    internal void Add(ReportGroup g)
    {
        g.Index = _groups.Count;
        g.Indicated = _state.Indicated(g.Index);
        _groups.Add(g);
        _page.Add(g);
        switch (g.Kind)
        {
            case ReportGroupKind.ReportHeading: _reportHeading = g; break;
            case ReportGroupKind.PageHeading: _pageHeading = g; break;
            case ReportGroupKind.PageFooting: _pageFooting = g; break;
            case ReportGroupKind.ReportFooting: _reportFooting = g; break;
            case ReportGroupKind.ControlHeading: _controlHeadings[g.ControlLevel] = g; break;
            case ReportGroupKind.ControlFooting: _controlFootings[g.ControlLevel] = g; break;
            default: _details[g.Name] = g; break;
        }
    }

    /// <summary>The detail group a GENERATE names (§2023:14.9.16.3 SR1), or false.</summary>
    internal bool TryDetail(string detailName, out ReportGroup detail) => _details.TryGetValue(detailName, out detail!);

    /// <summary>Install one GENERATE's or TERMINATE's USE BEFORE REPORTING selector (<see cref="_beforeReporting"/>) and
    /// answer the one in force, which the statement hands back to <see cref="EndStatement"/> from a <c>finally</c>: the
    /// selector is RESTORED, not cleared, so a nested statement refused by §2023:14.9.49.4 GR10 cannot clobber the
    /// enclosing one's.</summary>
    internal Func<int, int>? BeginStatement(Func<int, int>? beforeReporting)
    {
        var saved = _beforeReporting;
        _beforeReporting = beforeReporting;
        return saved;
    }

    /// <summary>Restore the selector <see cref="BeginStatement"/> answered. A CODE evaluation for a body group this statement did not
    /// present after all (a summary GENERATE) serves no later group.</summary>
    internal void EndStatement(Func<int, int>? saved)
    {
        _beforeReporting = saved;
        _codeIsForNextBody = false;
    }

    /// <summary>The first GENERATE since INITIATE (§2023:14.9.16.4 GR4a/GR4b): the report heading, exactly once — an RH
    /// whose NEXT GROUP clause is NEXT PAGE is on a page by itself, and its page advance happens inside the presentation
    /// (ApplyNextGroup, §2023:13.18.37.4 GR3c) — then the page heading that precedes the chronologically first body
    /// group (GR6).</summary>
    internal void PresentOpeningHeadings()
    {
        if (_reportHeading is { } rh) PresentHeadingFooting(rh);
        if (_pageHeading is not null) PresentPageHeading();
    }

    /// <summary>The control headings from level <paramref name="fromLevel"/> to the most minor, major → minor
    /// (§2023:14.9.16.4 GR4c, GR5a).</summary>
    internal void PresentControlHeadings(int fromLevel)
    {
        foreach (var (level, ch) in _controlHeadings)
            if (level >= fromLevel) PresentBody(ch);
    }

    /// <summary>The control footing of level <paramref name="level"/>, if the report declares one; only the footing at the
    /// break level applies its NEXT GROUP clause (§2023:13.18.37.4 GR1).</summary>
    internal void PresentControlFooting(int level, bool applyNextGroup)
    {
        if (_controlFootings.TryGetValue(level, out var cf)) PresentBody(cf, applyNextGroup);
    }

    /// <summary>TERMINATE's closing groups (§2023:14.9.46.4 GR3c; §2023:13.18.57.4 GR6f): the page footing of the last
    /// page, with the control values a page group sees (<paramref name="current"/>, the values saved at the start of the
    /// TERMINATE, or null), then the report footing.</summary>
    internal void PresentClosingFootings(string[]? current)
    {
        if (_pageFooting is not null) _controls.WithPageGroupControlValues(current, PresentPageFooting);
        if (_reportFooting is { } rf) PresentHeadingFooting(rf);
    }

    /// <summary>A GENERATE report-name's processing of the sole detail (§2023:14.9.16.4 GR2): the group prologue and
    /// no presentation (see <see cref="BeginGroup"/>).</summary>
    internal void ProcessWithoutPrinting(ReportGroup detail) => BeginGroup(detail, out _, print: false);

    /// <summary>ISO §2023:13.18.28.4 GR1 a/b/c — an INITIATE, a page advance or a control break makes the next
    /// GENERATE of EVERY detail group its "first occasion" again.</summary>
    internal void ArmGroupIndicate()
    {
        foreach (var d in _details.Values) d.GroupIndicatePending = true;
    }

    /// <summary>The ISO §2023:13.18.28.4 GR1 condition that holds when the group about to be processed prints its lines, asked before the
    /// page-fit test: it is true now, or the page advance that the group's own presentation takes will make it true (GR1 b), and the group is then the first of
    /// the new page. The sum additions read it, because they take place before the group's lines are printed (§2023:13.18.54.4 GR7 b) and an entry
    /// that prints is not "declared to be absent" (GR11). <paramref name="prints"/> is whether the group is to print at all; a group that does not takes no
    /// page advance. docs/conformance/3/D-RW-GROUP-INDICATE.md.</summary>
    private bool IndicatedWhenPrinted(ReportGroup group, bool prints) =>
        group.GroupIndicatePending
        || prints && group.Kind == ReportGroupKind.Detail && group.FirstPresentLine() is >= 0 and var first && TakesPageAdvance(group, first);

    /// <summary>Whether the presentation of body group <paramref name="group"/>, whose first present line is <paramref name="first"/>, begins with a page advance: the
    /// save location of an absolute NEXT GROUP clause forces it, or the page-fit test (§2023:13.18.35.4 GR4) is unsuccessful. The chronologically first body group
    /// since INITIATE takes no page-fit test.</summary>
    private bool TakesPageAdvance(ReportGroup group, int first)
    {
        // From 2002 the save location forces the page advance whatever the page-fit test would say
        // (DialectBehavior.SavedNextGroupForcesPageAdvance). §1985:XIII.3.10.8 GR3 consults the saved
        // integer only AFTER a page advance: while a body group has been presented on the current page (the one whose
        // NEXT GROUP filled the save) the ordinary fit test 3a/3b/3c decides, and only a group that does not fit takes
        // the advance and meets the saved integer.
        if (_page.NextGroupSave != 0 && DialectBehaviors.IsActive(DialectBehavior.SavedNextGroupForcesPageAdvance, _report.Edition)) return true;
        if (!_page.Paged || _page.FirstBodySinceInitiate) return false;
        // §2023:13.18.35.4 GR4b (absolute): fit iff integer-1 > LINE-COUNTER. GR4c (relative): trial =
        // LINE-COUNTER + Σ integer-2 over the group's relative LINE clauses; fit iff trial ≤ the group's
        // lower limit (§2023:13.18.57.4 GR8: detail → LAST DETAIL; CH → LAST CH; CF → FOOTING). Which LINE
        // clause is "first" — and which contribute — depends on the PRESENT WHEN values (§2023:13.18.35.4
        // GR4/§2023:13.18.41.4 GR3a/GR3d: absent lines are disregarded by the page fit test).
        // ⚠ The 2023 GR4c wording — "incremented by integer-2 for each *subsequent* LINE clause" — is
        // ambiguous about the FIRST relative line's integer-2; the NIST goldens
        // resolve it as the sum over ALL relative lines (RW103A overflows exactly at LINE-COUNTER 25 with
        // LAST DETAIL 25 and one PLUS 1 line: 25+1 > 25), and GR5b3 then IGNORES the first line's relative
        // value anyway (first body group on the new page lands at FIRST DETAIL). Encoded as Σ over all.
        var line = group.Lines[first];
        if (line.NextPage) return true;   // GR4a — "no page fit test takes place and the page fit is declared unsuccessful"
        return line.Kind == ReportLineKind.Absolute ? line.Value <= _page.LineCounter : !RelativeGroupFits(group);
    }

    // ── SUPPRESS (ISO §2023:14.9.45) ──────────────────────────────────────────────────────────────────────────────

    /// <summary>The SUPPRESS statement (ISO §2023:14.9.45) of the USE BEFORE REPORTING procedure for the group whose
    /// <see cref="ReportGroup.Index"/> is <paramref name="groupIndex"/> — the group "named in the USE procedure
    /// within which the SUPPRESS statement appears" (GR1), fixed at bind from the statement's lexical declarative.
    /// <para>⛔ KEYED BY THE GROUP, AND HONOURED ONLY DURING THAT GROUP'S OWN HOOK. GR1 inhibits
    /// "only" that group and GR2 limits the effect to "the current instance of the report group", so a SUPPRESS
    /// takes effect exactly when the named group is the one about to be produced — i.e. while
    /// <see cref="RunBeforeReporting"/> runs ITS declarative. Reached any other way — a PERFORM of the declarative
    /// section from the main program or from another group's declarative, which §2023:14.9.49.3 SR4 makes legal — no
    /// instance of the named group is current, and the statement has no effect. It does not set a per-report
    /// one-shot flag that the NEXT presentation of ANY group would consume: a SUPPRESS performed from outside the
    /// hook would then suppress a different group, or a later instance of its own.</para>
    /// SUPPRESS inhibits only printing, page advance, NEXT GROUP and LINE-COUNTER changes (GR3 a–d); it does NOT
    /// inhibit sum-counter accumulation (§2023:13.18.54.4 GR7) or the end-of-group sum reset (GR2).</summary>
    internal void SuppressPrinting(int groupIndex)
    {
        if (groupIndex == _hookGroup) _hookSuppressed = true;
    }

    /// <summary>Invoke a report group's USE BEFORE REPORTING declarative (ISO §2023:14.9.49 Format 2 GR8, just before
    /// the group is produced) and report whether that declarative executed a SUPPRESS statement naming THIS group
    /// (§2023:14.9.45.4 GR1/GR2). The suppression state is scoped to the hook: cleared on entry (no earlier SUPPRESS
    /// carries into this instance) and restored on exit (a nested presentation's hook cannot leak into, or erase,
    /// an enclosing one). A true result tells the caller to skip the PRINTING half of this presentation (GR3 a–d);
    /// the group's remaining PROCESSING — notably the end-of-group sum reset (§2023:13.18.54.4 GR2) — is NOT skipped.
    /// <para>⛔ A RESUME IN THE DECLARATIVE ENDS THE STATEMENT. The declarative is "implicitly performed" by the
    /// GENERATE or TERMINATE (§2002:14.8.45.3 GR9), so that is "the statement that was executing when control was
    /// transferred to the declarative", and RESUME AT NEXT STATEMENT transfers control to the implicit CONTINUE after
    /// it (§2002:14.8.31.3 GR2); RESUME AT procedure-name is "as if a GO TO procedure-name-1 were executed" (GR3). The
    /// selector hands back the action, and this throws it as <see cref="RaiseResumeSignal"/>, the one landing a runtime
    /// raise site's RESUME has: the statement's emitted catch (<c>EcRaiseSites.EmitActivationSite</c>) transfers or falls
    /// through. Nothing after the declarative is performed: the group is not produced, and LINE-COUNTER does not move
    /// for it (GR9 c), d)). What the statement did before the declarative stands; the control items the statement
    /// swapped are put back by the brackets that swapped them (<c>CobolReport.GenerateCore</c>, <c>TerminateCore</c>).
    /// The determination is docs/conformance/3/D-RESUME-BEFORE-REPORTING.md.</para></summary>
    private bool RunBeforeReporting(ReportGroup group)
    {
        if (_beforeReporting is not { } select) return false;   // no declarative ⇒ no SUPPRESS can name this instance
        var (outerGroup, outerSuppressed) = (_hookGroup, _hookSuppressed);
        _hookGroup = group.Index;
        _hookSuppressed = false;
        // §2023:14.9.49.4 GR10 — THE ONE PLACE the BEFORE REPORTING range is entered. Every presentation path
        // (PresentBody / PresentPageHeading / PresentPageFooting / PresentHeadingFooting) funnels through
        // this method, so the range cannot be half-tracked. try/finally: the declarative can throw a fatal
        // EC out of the hook. The range is entered around the SELECTION as well as the run: a selection that
        // finds no qualifying declarative executes no statement, so the wider bracket observes nothing.
        var flow = RunUnit.Current.ReportFlow;
        flow.Enter();
        try
        {
            int action = select(group.Index);
            if (DispatchResult.SuppressesFatal(action)) throw new RaiseResumeSignal(action);   // §2002:14.8.31.3 GR2, GR3
            return _hookSuppressed;
        }
        finally
        {
            flow.Exit();
            (_hookGroup, _hookSuppressed) = (outerGroup, outerSuppressed);
        }
    }

    // ── Group presentation (ISO §2023:13.18.35.4 / §2023:13.18.57.4 / §2023:14.9.16.4 GR6) ──────────────────────────────────

    /// <summary>Present a BODY group (detail / CH / CF — §2023:13.18.57.3 SR15): the §2023:13.18.35.4 GR4 page-fit test
    /// (skipped for the chronologically first body group since INITIATE), a failed fit's §2023:14.9.16.4 GR6 page
    /// advance, then each line per GR5 (first line) / GR7 (subsequent lines). <paramref name="reprint"/> is the
    /// OR PAGE reprint of a control heading (<see cref="PresentOrPageHeadings"/>): it is part of a page advance, so it
    /// takes no page-fit test and evaluates no CODE. In everything else it is the processing of the group, like any other
    /// printing: §2023:13.18.57.4 GR6c has the heading "printed in addition", and the rules that say what a printing does
    /// except none, so its sum additions (§2023:13.18.54.4 GR7), its USE procedure, its NEXT GROUP clause (§2023:13.18.37.4
    /// GR2, "after the printing of the last line, if any, of the report group") and the reset of the sum counters it
    /// printed (§2023:13.18.54.4 GR2) take place (docs/conformance/3/D-RW-OR-PAGE-REPEATED-HEADING.md). Returns whether the
    /// group was PRESENTED — false for a dummy group (no present line) and for one a USE procedure's SUPPRESS inhibited.</summary>
    internal bool PresentBody(ReportGroup group, bool applyNextGroup = true, bool reprint = false)
    {
        if (!BeginGroup(group, out int first)) return false;
        var lines = group.Lines;

        // The first line's position when the preceding body group's absolute NEXT GROUP filled the save location
        // (§2023:13.18.37.4 GR4a 3) — the ordinary GR5 placement otherwise.
        long? firstTarget = null;
        // An OR PAGE reprint never finds the save location filled: the group whose advance reprints it has emptied it (PlaceAfterSavedNextGroup), and a reprinted heading does not fill it (ApplyNextGroup).
        if (!reprint && TakesPageAdvance(group, first))
        {
            // §2023:13.18.35.4 GR4 tail → the §2023:14.9.16.4 GR6 sequence. The save location is met by the group after its page advance,
            // at every edition (PlaceAfterSavedNextGroup).
            if (_page.NextGroupSave != 0) firstTarget = PlaceAfterSavedNextGroup(group);
            else AdvancePage(group);
            first = group.FirstPresentLine();   // the advance has made the GROUP INDICATE condition true (§2023:13.18.28.4 GR1 b)
        }
        // §2023:13.18.12.4 GR3 — the CODE identifier is evaluated "either during page advance processing … or whenever page
        // advance processing is not performed": this is the second arm. (An OR PAGE reprint is the first body group of
        // a page whose advance just evaluated it.)
        if (!reprint)
        {
            if (!_codeIsForNextBody) EvaluateCode();
            _codeIsForNextBody = false;
        }
        // The group the OR PAGE headings were reprinted for: when the lines their NEXT GROUP clauses leave blank take it past
        // its lower limit it follows the last of them directly, for every further page would hold the same headings.
        if (firstTarget is null && _state.ReprintedHeadingEnd is { } end && lines[first].Kind != ReportLineKind.Absolute && !RelativeGroupFits(group))
            firstTarget = end + ReportLinePlacement.RelativeOperand(lines[first].Kind, lines[first].Value, lines[first].RelativeBase);

        // §2023:13.18.35.4 GR5 for the first PRESENT line — unless the preceding body group's absolute NEXT GROUP placed
        // it (§2023:13.18.37.4 GR4a 3); §2023:13.18.35.4 GR7 for the rest. An absent line leaves the next relative one on LINE-COUNTER.
        bool whole = PresentLines(group, firstTarget);
        _page.FirstBodySinceInitiate = false;
        // The save location is for the body group after the one that filled it (§1985:XIII.3.16.4 GR4), so this group's presentation ends it, and only its
        // own NEXT GROUP clause (ApplyNextGroup) sets it again: §1985:XIII.3.10.8 GR3 asks whether it "was set when the final body group was
        // presented on the preceding page". It is still filled here at --std 85 alone, for a group that fitted on the page of the one that filled it.
        _page.NextGroupSave = 0;
        _state.ReprintedHeadingEnd = reprint ? _page.LineCounter : null;
        if (!whole) return true;   // a raised EC-REPORT-PAGE-LIMIT — resume at the next report group (PresentLine)
        if (applyNextGroup) ApplyNextGroup(group, reprint);   // §2023:13.18.37.4 GR2 — after the group's last line is printed
        _sums.EndOfGroupSumReset(group);
        return true;
    }

    /// <summary>The trial sum of §2023:13.18.35.4 GR4c: whether a group of relative lines placed from LINE-COUNTER ends within its lower
    /// limit.</summary>
    private bool RelativeGroupFits(ReportGroup group)
    {
        var line = group.Lines[group.FirstPresentLine()];
        return LowestLine(group, _page.LineCounter + ReportLinePlacement.RelativeOperand(line.Kind, line.Value, line.RelativeBase)) <= LowerLimit(group);
    }

    /// <summary>The lowest line on the page that <paramref name="group"/> prints with its first line on <paramref name="firstLine"/>: "the
    /// expected position of the last line of the report group" (§2023:13.18.35.4 GR4c). The lines are placed as <see cref="PresentLines"/>
    /// places them, so a STEP phrase counts once for each occurrence beyond the first and an absent line not at all (§2023:13.18.41.4
    /// GR3d). It is not always the line printed last: a repetition can end above the last line of the one before (§2023:13.18.38.4
    /// GR12 d, with a line that is absent from the later one).</summary>
    private long LowestLine(ReportGroup group, long firstLine)
    {
        Array.Clear(_lineAnchors);
        long lowest = long.MinValue, at = 0;
        foreach (var line in group.Lines)
        {
            if (!group.IsPresent(line.PresentSlot)) continue;
            at = lowest == long.MinValue ? firstLine : SubsequentTarget(line, at);
            SeedAnchor(line, at);
            lowest = Math.Max(lowest, at);
        }
        return lowest;
    }

    /// <summary>⛔ ISO §2023:13.18.37.4 GR4a — THE NEXT NON-DUMMY BODY GROUP AFTER A SAVED ABSOLUTE NEXT GROUP. The
    /// preceding body group's integer-1 was not below LINE-COUNTER, so it went into the save location and
    /// LINE-COUNTER was set to the FOOTING integer, "causing a page advance to take place just before any other
    /// non-dummy body group is printed for the report" — the advance is the GR's stated effect, so it is taken
    /// here unconditionally rather than re-derived from a page-fit test — from 2002. At <c>--std 85</c> this method is reached only after
    /// a page-fit test failed (§1985:XIII.3.10.8 GR3: the saved integer is read after the page advance;
    /// <see cref="DialectBehavior.SavedNextGroupForcesPageAdvance"/>), and the advance it takes IS that test's. Then:
    /// <list type="number">
    /// <item>a first LINE clause that is absolute: "the save location is moved to LINE-COUNTER and the page fit
    /// test is re-applied before the first line of the body group is printed" (GR4a 1; the returned null lets
    /// the ordinary absolute placement stand);</item>
    /// <item>a first LINE clause that is absolute WITH the NEXT PAGE phrase: "a page advance takes place, the save
    /// location is moved to LINE-COUNTER and a new page fit test and subsequent processing take place as for an
    /// identical report group without the NEXT PAGE phrase" (GR4a 2). ⚠ The advance GR4a 2 names is the one the
    /// save location already forces — not a second one: where §2023:13.18.37.4 means a second advance it says so
    /// ("a second page advance takes place, resulting in a page devoid of body groups", GR4a 3), and a second
    /// one here would leave a page with no report group on it at all. So GR4a 2 IS GR4a 1, and the phrase has
    /// no further effect on this path (docs/CONFORMANCE.md, the LINE NEXT PAGE block);</item>
    /// <item>only relative LINE clauses: "its first line will be printed on the next line following the line
    /// number in the save location, unless this will result in some line of this body group being printed
    /// beyond its lower permitted limit. In the latter case, a second page advance takes place, resulting in a
    /// page devoid of body groups, and the next body group is printed on the following page with no reference to
    /// the save location" (GR4a 3). The group is the one the page was advanced for, and not the OR PAGE heading the advance reprints, a
    /// choice between two readings (docs/conformance/3/D-RW-OR-PAGE-REPEATED-HEADING.md, c). An OR PAGE heading the advance reprinted may itself have printed past the save location, on that
    /// very line; the group then follows it by the ordinary rule (§2023:13.18.35.4 GR5b 3), within the upper limit of §2023:13.18.57.4
    /// GR7 d). A heading that ends on the save location leaves the line free, and where its own NEXT GROUP clause left LINE-COUNTER
    /// does not matter: GR4a 3 places the line from the save location alone.</item>
    /// </list>
    /// At <c>--std 85</c> the saved integer goes to LINE-COUNTER before a group of relative lines too: "the report writer
    /// control system (RWCS) moves the saved next group integer into LINE-COUNTER, resets saved next group integer to zero,
    /// and computes a trial sum in a work location" (§1985:XIII.3.10.8 GR3b), so the page footing of the second
    /// advance reads it there. The later editions place the line from the save location and do not move it
    /// (<see cref="DialectBehavior.RelativeGroupLeavesSavedNextGroupInPlace"/>).
    /// A dummy group (no lines, or every line absent under PRESENT WHEN) and a SUPPRESSed one never reach here,
    /// so they leave the save location for the next non-dummy group, as the GR requires.</summary>
    private long? PlaceAfterSavedNextGroup(ReportGroup group)
    {
        var lines = group.Lines;
        long saved = _page.NextGroupSave;
        _page.NextGroupSave = 0;
        AdvancePage(group);
        int first = group.FirstPresentLine();                                      // an indicated line is present on the new page (§2023:13.18.28.4 GR1 b)
        if (lines[first].Kind == ReportLineKind.Absolute)
        {
            _page.LineCounter = saved;                                             // GR4a 1 (and GR4a 2 — see above)
            if (lines[first].Value <= _page.LineCounter) AdvancePage(group);            // the re-applied §2023:13.18.35.4 GR4b test
            return null;
        }
        if (!DialectBehaviors.IsActive(DialectBehavior.RelativeGroupLeavesSavedNextGroupInPlace, _report.Edition))
            _page.LineCounter = saved;                                             // §1985:XIII.3.10.8 GR3b
        else if (_state.ReprintedHeadingEnd > saved)
            return null;                                                           // a reprinted OR PAGE heading occupies the line saved + 1
        if (LowestLine(group, saved + 1) <= LowerLimit(group)) return saved + 1;  // GR4a 3
        AdvancePage(group);                                                       // the page devoid of body groups
        return null;                                                         // FIRST DETAIL, no save reference
    }

    /// <summary>⛔ THE ONE PLACE A NEXT GROUP CLAUSE TAKES EFFECT (ISO §2023:13.18.37.4), called after the group's
    /// last line is printed (GR2 — "modifies the value of the current report's LINE-COUNTER after the printing of
    /// the last line, if any, of the report group in whose description the clause appears"). Every presentation
    /// path that can carry the clause reaches it — body groups (GR4), the report heading (GR3) and the page
    /// footing (GR5); §2023:13.18.37.3 SR4 keeps it out of a page heading and a report footing, which the binder
    /// enforces. A dummy group and a SUPPRESSed one return before this call (§2023:8.4.3.15.4 GR5: neither affects
    /// LINE-COUNTER or PAGE-COUNTER; §2023:14.9.45.4 GR3 names NEXT GROUP among what SUPPRESS inhibits).
    /// <para>For an OR PAGE heading reprinted by a page advance (<paramref name="reprint"/>) one effect cannot take place: the
    /// further page advance GR4a's save location causes "just before any other non-dummy body group is printed". The group
    /// about to be printed is the one this advance was taken for, and the next page would hold the same heading and ask for
    /// another, without end, so the save location stays empty.</para></summary>
    private void ApplyNextGroup(ReportGroup group, bool reprint = false)
    {
        if (group.NextGroup is not { } ng) return;
        switch (group.Kind)
        {
            case ReportGroupKind.ReportHeading:
                switch (ng.Kind)
                {
                    case ReportNextGroupKind.Absolute or ReportNextGroupKind.Relative:   // GR3a, GR3b
                        _page.LineCounter = ReportLinePlacement.AfterHeadingOrFootingNextGroup(ng, _page.LineCounter);
                        break;
                    default:
                        // GR3c — "the report heading is printed on the first page of the report as the only report
                        // group on that page and LINE-COUNTER is then set equal to zero"; §2023:14.9.16.4 GR4a — "an
                        // advance is made to the next physical page, and PAGE-COUNTER is either incremented by 1
                        // or, if the report heading's NEXT GROUP clause has the WITH RESET phrase, set to 1". No
                        // page footing closes that page (§2023:13.18.57.4 GR6f 1 — "on the first page, if it is
                        // occupied only by a report heading group") and the page heading follows through the
                        // ordinary GENERATE flow (GR4b).
                        _page.ResetPageCounterAtAdvance = ng.Reset;
                        PageFeed();
                        break;
                }
                break;
            case ReportGroupKind.PageFooting:
                // GR5 — the clause "affects any report footing defined in the current report using only relative
                // LINE clauses": the footing is placed from LINE-COUNTER (§2023:13.18.35.4 GR5b.5), so moving it here IS
                // the effect. (SR5 forbids NEXT PAGE in a page footing.)
                _page.LineCounter = ReportLinePlacement.AfterHeadingOrFootingNextGroup(ng, _page.LineCounter);   // GR5a, GR5b
                break;
            case ReportGroupKind.ControlHeading or ReportGroupKind.Detail or ReportGroupKind.ControlFooting:
                switch (ng.Kind)
                {
                    case ReportNextGroupKind.Absolute:                                       // GR4a
                        if (_page.LineCounter < ng.Value) _page.LineCounter = ng.Value;
                        else
                        {
                            if (!reprint)
                            {
                                _page.NextGroupSave = ng.Value;
                                _page.LineCounterBeforeSave = _page.LineCounter;
                            }
                            _page.LineCounter = _page.Footing;
                        }
                        break;
                    case ReportNextGroupKind.Relative:                                       // GR4b
                        // An unpaged report has no FOOTING integer to clamp against (§2023:13.18.39.4 GR2a — one page of
                        // indefinite length), so the relative distance is simply added there.
                        _page.LineCounter = !_page.Paged || _page.LineCounter + ng.Value < _page.Footing ? _page.LineCounter + ng.Value : _page.Footing;
                        break;
                    default:                                                                 // GR4c
                        _page.LineCounter = _page.Footing;
                        if (ng.Reset) _page.ResetPageCounterAtAdvance = true;                     // GR6
                        break;
                }
                break;
        }
    }

    /// <summary>⛔ THE ONE PLACEMENT RULE FOR A SUBSEQUENT LINE OF A REPORT GROUP (ISO §2023:13.18.35.4 GR7 with
    /// §2023:13.18.38.4 GR12c/GR12d). All four group presentations (body, page heading, page footing, report
    /// heading/footing) reach it, so the STEP arm cannot be live in one of them and missing in the others —
    /// the two-arm dispatch this repo keeps paying for was here as FOUR copies of
    /// <c>LineCounter + l.Value</c>.</summary>
    private long SubsequentTarget(ReportGroupLine l, long previous) =>
        ReportLinePlacement.SubsequentLine(l.Kind, l.Value, l.RelativeBase, previous, Anchor(l.Anchor));

    /// <summary>The step anchors of the presentation in progress (ISO §2023:13.18.38.4 GR12), indexed by
    /// <see cref="ReportGroupLine.Anchor"/>; 0 = not yet seeded (a page line number is always ≥ 1). Cleared before
    /// the first line of a group is placed (<see cref="PresentLines"/>, <see cref="LowestLine"/>), so no group reads what
    /// another, a page heading of the advance it caused for one, has seeded.</summary>
    private long[] _lineAnchors = [];

    private long Anchor(int id) => (uint)id < (uint)_lineAnchors.Length ? _lineAnchors[id] : 0;

    /// <summary>ISO §2023:13.18.38.4 GR12c/GR12d: the datum a later occurrence of <paramref name="line"/> steps from is the page
    /// line THIS one landed on. A Step line re-anchors only when its own anchor was never seeded (the first
    /// occurrence was absent, §2023:13.18.41.4 GR2b) — otherwise its Value is the displacement FROM the seed, and
    /// moving the seed would compound it.</summary>
    private void SeedAnchor(ReportGroupLine line, long target)
    {
        int id = line.Anchor;
        if (id == 0 || (line.Kind == ReportLineKind.Step && Anchor(id) != 0)) return;
        if (id >= _lineAnchors.Length) Array.Resize(ref _lineAnchors, id + 1);
        _lineAnchors[id] = ReportLinePlacement.AnchorSeed(line.Kind, line.Value, target);
    }

    /// <summary>⛔ THE ONE PROLOGUE OF EVERY GROUP PRESENTATION — body, page heading, page footing, report heading
    /// and report footing alike. It performs the group's own sum additions (<see cref="SumCounters.ApplyRolled"/>), runs the
    /// group's USE BEFORE REPORTING declarative (§2023:14.9.49.4 GR8, after the additions per GR9 b), takes the
    /// group's presence snapshot (<see cref="BeginPresentation"/>), and answers whether the group has anything to
    /// PRINT. When it has not, the group's processing still ENDS, so its end-of-group sum reset (§2023:13.18.54.4 GR2)
    /// runs here:
    /// <list type="bullet">
    /// <item>a group with no present line — no LINE clause at all, or every line absent under PRESENT WHEN /
    /// OCCURS … DEPENDING. §2023:13.18.41.4 GR2b omits the ENTIRE group only when "the entry is a level-01 entry"
    /// whose condition is false; an absent LINE entry is "as though the entry were omitted", which leaves a
    /// present 01-level entry alone — the very shape §2023:13.18.54.4 GR2 still treats as a control footing that is
    /// processed. A counter whose own entry is absent — which includes every counter of an absent
    /// 01-level entry, since its chain carries the 01 condition — is not reset (§2023:13.18.41.4 GR3g). No line
    /// prints, so nothing moves LINE-COUNTER or PAGE-COUNTER and no NEXT GROUP applies (§2023:8.4.3.15.4 GR5 — a dummy
    /// report group);</item>
    /// <item>a group whose declarative executed SUPPRESS (§2023:14.9.45.4 GR3a to GR3d): only the PRINTING half is
    /// inhibited — no page fit, no lines, no LINE-COUNTER movement, no NEXT GROUP — and the reset still runs.</item>
    /// </list>
    /// The reset runs in the first case too: a return before it would leave a control footing whose every line is
    /// absent with its
    /// ended group's total standing, and a page footing's page total would never restart.
    /// <para><paramref name="print"/> false is the third case: the sole detail of a GENERATE report-name (summary
    /// reporting, <see cref="CobolReport.GenerateSummary"/>) is PROCESSED but never printed (§2023:14.9.16.4 GR2; §1985:XIII.3.20.4
    /// GR11 b) runs its USE procedure, GR11 d) stops there), so it takes this prologue and its end, never the
    /// presentation.</para></summary>
    private bool BeginGroup(ReportGroup group, out int first, bool print = true)
    {
        // ⛔ THE GROUP'S OWN SUM ADDITIONS PRECEDE ITS USE PROCEDURE. §1985:XIII.3.20.4 GR10a to GR10c orders a control
        // footing's processing: a) crossfoot, b) roll forward, c) "the USE procedure is executed"; §2023:14.9.49.4 GR9b
        // invokes the declarative "After incrementing sum counters defined in the report group". A USE procedure that
        // reads (or SUPPRESSes on) its group's crossfooted or rolled totals therefore sees them current, never the
        // previous instance's.
        // §2023:13.18.54.4 GR7a and GR7b — a rolled total is added when the group is PROCESSED, before any of its lines is
        // printed, whether or not anything prints (a SUPPRESSed group and a dummy group are still processed, and
        // SUPPRESS inhibits only printing, page advance, NEXT GROUP and LINE-COUNTER changes — see SuppressPrinting).
        // The additions read the presence snapshot
        // (§2023:13.18.54.4 GR11), so a group that owes any takes one BEFORE the declarative; the group's printing then
        // takes its own AFTER it (below), because a declarative decides its group's presence (kb/Work PB367b — the
        // order the standard leaves to the implementor between GR9 d) and §2023:13.18.41.4 GR2).
        bool rolls = group.Rolled.Count > 0;
        if (rolls)
        {
            group.SnapshotPresence();
            SumCounters.ApplyRolled(group, crossFoot: true, IndicatedWhenPrinted(group, print));
        }
        bool suppressed = RunBeforeReporting(group);   // §2023:14.9.49.4 GR8; true ⇒ a §2023:14.9.45 SUPPRESS executed
        first = BeginPresentation(group);
        // A data entry's contribution into ANOTHER group's counter follows the declarative (which may compute the entry's
        // SOURCE) and reads the presentation's ONE snapshot, taken after it (§2023:13.18.54.4 GR11).
        bool prints = print && first >= 0 && !suppressed;
        if (rolls) SumCounters.ApplyRolled(group, crossFoot: false, IndicatedWhenPrinted(group, prints));
        if (prints) return true;
        _sums.EndOfGroupSumReset(group);
        return false;
    }

    /// <summary>Begin ONE group presentation: take the group's
    /// presence snapshot (ISO §2023:13.18.41.4 GR2 / §2023:13.18.38.4 GR13 — once per presentation, before any LINE clause
    /// is processed; <see cref="ReportGroup.SetPresence"/>). Returns the index of the first present line (−1 =
    /// none).</summary>
    private int BeginPresentation(ReportGroup group)
    {
        group.SnapshotPresence();
        return group.FirstPresentLine();
    }

    /// <summary>The lowest line a line of <paramref name="group"/> may take (ISO §2023:13.18.57.4 GR8 d to g): what the page-fit test of a body group
    /// is measured against, and what every line is held to when it is printed (<see cref="PresentLine"/>). A heading that runs into the region of the
    /// body groups is held to the page limit here: its lines and theirs then overlap, which is a rule of its own
    /// (docs/conformance/4/REPORT-LAYOUT-SCREENS.md).</summary>
    private int LowerLimit(ReportGroup group) => group.Kind switch
    {
        ReportGroupKind.ControlHeading => _lastControlHeading,   // GR8d
        ReportGroupKind.ControlFooting => _page.Footing,              // GR8f
        ReportGroupKind.Detail => _lastDetail,                   // GR8e
        _ => _page.PageLimit,                                    // GR8g
    };

    /// <summary>The §2023:14.9.16.4 GR6 page advance, in the GR's order: (a) the page footing, (b) the physical
    /// advance to the next page, (c) CODE evaluation (<see cref="EvaluateCode"/> — the new page's records carry
    /// the new value, and the page footing of step (a) was written with the old one), (d) PAGE-COUNTER + 1, or 1 after a NEXT GROUP NEXT PAGE WITH RESET, (e) LINE-COUNTER ←
    /// 0, (f) the page heading — and then the control headings written with OR PAGE (§2023:13.18.57.4 GR6c), see
    /// <see cref="PresentOrPageHeadings"/>). <paramref name="causing"/> is the body group whose presentation needed
    /// the advance: the headings reprinted depend on it.</summary>
    internal void AdvancePage(ReportGroup causing) =>
        _controls.WithFootingPhasePageGroupValues(() =>
        {
            if (_pageFooting is not null) PresentPageFooting();              // GR6a
            PageFeed();                                                      // GR6b–e
            EvaluateCode();                                                  // GR6c — §2023:13.18.12.4 GR3
            if (_pageHeading is not null) PresentPageHeading();              // GR6f
            PresentOrPageHeadings(causing);                                  // §2023:13.18.57.4 GR6c
        });

    /// <summary>⛔ ISO §2023:13.18.57.4 GR6c — "The OR PAGE phrase causes the associated control heading to be printed
    /// in addition after each page advance, following any page heading, provided that the page advance did not
    /// take place just before the printing of a control footing at a lower control level."
    /// The headings are presented major → minor, like every run of control headings (GR6 c) 1.), each as the FIRST
    /// body group of the new page: no page-fit test (nothing fits better than the top of a page). Its NEXT GROUP clause and
    /// its sum counters are processed as at its every other printing (<see cref="PresentBody"/>).
    /// <list type="bullet">
    /// <item>causing a CONTROL HEADING at level j: that heading prints itself on the new page, as does every
    /// heading below it in the same break, so only the headings ABOVE j (more major) are the "in addition" ones.</item>
    /// <item>causing a CONTROL FOOTING at level j: the headings at level j and every HIGHER level (more major) are
    /// reprinted, the headings BELOW j (more minor) are skipped. ⚠ The proviso's "lower control level" is elliptical
    /// and its referent is the HEADING's level: "not before a control footing at a lower control level" read with
    /// the footing as the referent would skip the headings of the groups the break leaves OPEN, which §2023:13.18.57.4
    /// GR7 d) 4. contradicts by giving such a footing an upper limit after "the lowest-level control heading with
    /// an OR PAGE phrase at the same level as the control footing, or higher" (docs/CONFORMANCE.md A.4.11).</item>
    /// <item>causing a detail (or any other body group): every OR PAGE heading.</item>
    /// </list></summary>
    private void PresentOrPageHeadings(ReportGroup causing)
    {
        foreach (var ch in _controlHeadings.Values)
        {
            if (!ch.OrPage) continue;
            bool skip = causing.Kind switch
            {
                ReportGroupKind.ControlHeading => ch.ControlLevel >= causing.ControlLevel,
                ReportGroupKind.ControlFooting => ch.ControlLevel > causing.ControlLevel,
                _ => false,
            };
            if (!skip) PresentBody(ch, reprint: true);
        }
    }

    /// <summary>The PAGE FEED itself — §2023:14.9.16.4 GR6b to GR6e, shared by the body-group page advance
    /// (<see cref="AdvancePage"/>) and by the report heading that stands on a page by itself (§2023:14.9.16.4 GR4a /
    /// §2023:13.18.37.4 GR3c), which takes the feed without a page footing or a page heading around it. A page advance is
    /// an event that re-arms GROUP INDICATE (§2023:13.18.28.4 GR1b).</summary>
    private void PageFeed()
    {
        _page.Feed(_state.Code);                                                   // GR6b precedes GR6c: the ended page has the old value
        _state.ReprintedHeadingEnd = null;
        ArmGroupIndicate();                                                  // §2023:13.18.28.4 GR1b — a page advance
    }

    /// <summary>Present the page heading (placement ISO §2023:13.18.35.4 GR5b.2: absolute → integer-1; relative with no
    /// report heading on the page → HEADING + integer-2 − 1, with one → LINE-COUNTER + integer-2). "First" =
    /// the first PRESENT line (§2023:13.18.41.4 GR2/GR5); an all-absent PH prints nothing (GR2b).</summary>
    private void PresentPageHeading()
    {
        var ph = _pageHeading!;
        if (!BeginGroup(ph, out _)) return;
        if (PresentLines(ph))                                               // GR5b2 / GR7
            _sums.EndOfGroupSumReset(ph);                                         // §2023:13.18.54.4 GR2
    }

    /// <summary>Place every PRESENT line of a heading or footing group: the first by the one §2023:13.18.35.4 GR5 rule
    /// (<see cref="FirstLineTarget"/>, or <paramref name="firstTarget"/> when the caller owns that placement), the
    /// rest by GR7. An absent line is skipped as though its entry were omitted (§2023:13.18.41.4 GR2b). False when a
    /// raised EC-REPORT-PAGE-LIMIT abandoned the rest of the group (<see cref="PresentLine"/>): the caller then
    /// resumes at the next report group, skipping the group's NEXT GROUP clause and its end-of-group reset. ⛔ THE ONE
    /// PLACE the page records that a group of this kind has been presented on it (<see cref="PageAdvance.Presented"/>), after
    /// the first line's placement has read what the page held before it.</summary>
    private bool PresentLines(ReportGroup group, long? firstTarget = null)
    {
        Array.Clear(_lineAnchors);
        bool isFirst = true, whole = true;
        foreach (var l in group.Lines)
        {
            if (!group.IsPresent(l.PresentSlot)) continue;                  // §2023:13.18.41.4 GR2b
            long target = !isFirst ? SubsequentTarget(l, _page.LineCounter) : firstTarget ?? FirstLineTarget(group, l);
            isFirst = false;
            if (!PresentLine(group, target, l)) { whole = false; break; }
        }
        _page.Presented(group.Kind);
        _page.Settle();
        return whole;
    }

    /// <summary>Present the page footing (placement ISO §2023:13.18.35.4 GR5b.4: absolute → integer-1; relative →
    /// FOOTING + integer-2). "First" = the first PRESENT line (§2023:13.18.41.4 GR2/GR5); an all-absent PF prints
    /// nothing (GR2b).</summary>
    private void PresentPageFooting()
    {
        var pf = _pageFooting!;
        if (!BeginGroup(pf, out _)) return;
        bool whole = PresentLines(pf);                                      // GR5b4 / GR7
        if (!whole) return;   // a raised EC-REPORT-PAGE-LIMIT — resume at the next report group
        ApplyNextGroup(pf);   // §2023:13.18.37.4 GR5
        _sums.EndOfGroupSumReset(pf);   // §2023:13.18.54.4 GR2 — a page total restarts with the page footing that printed it
    }

    /// <summary>Present the report heading or report footing in flow (placement ISO §2023:13.18.35.4 GR5b.1 for RH —
    /// relative → HEADING + integer-2 − 1; GR5b5 for RF — relative → FOOTING + integer-2 unless a page footing
    /// printed on the same page, then LINE-COUNTER + integer-2; absolute → integer-1 for both; in a report NOT
    /// divided into pages, relative → LINE-COUNTER + integer-2 for both, GR5c — all in <see cref="FirstLineTarget"/>). "First" = the
    /// first PRESENT line (§2023:13.18.41.4 GR2/GR5); an all-absent group prints nothing (GR2b).
    /// <para>A report footing whose first present line carries the NEXT PAGE phrase is ON A PAGE BY ITSELF:
    /// "the first line is printed beginning on a new page" (§2023:13.18.35.4 GR5a). The page feed is the bare
    /// §2023:14.9.16.4 GR6b to GR6e one — no page footing after it (§2023:13.18.57.4 GR6f 2, "on the last page, if it is
    /// occupied only by a report footing group") and no page heading before the footing (GR6b, "except when the
    /// report group about to be printed is a report footing on a page by itself"). Its first line is integer-1
    /// (GR5a); the bare <c>ON NEXT PAGE</c> form, which writes no integer, starts at the upper limit of a report
    /// footing on a page by itself, the HEADING integer (§2023:13.18.57.4 GR7f — ⚠ a determination,
    /// docs/CONFORMANCE.md).</para>
    /// <para>⛔ THE ADVANCE IS THE 2002 AND LATER RULE (<see cref="DialectBehavior.ReportFootingNextPageAlwaysAdvances"/>).
    /// §1985:XIII.3.10.10 GR3c presents the footing "on a page on which no other report group has been presented": at
    /// <c>--std 85</c> the page feed is taken only when some report group (a report heading, page heading, body group or the
    /// page footing TERMINATE has just presented) is on the current page; a page that holds none IS such a page, and the
    /// footing is presented on it with PAGE-COUNTER unchanged. Its placement is the same either way.</para></summary>
    private void PresentHeadingFooting(ReportGroup group)
    {
        if (!BeginGroup(group, out int first)) return;
        bool ownPage = _page.Paged && group.Kind == ReportGroupKind.ReportFooting && group.Lines[first].NextPage;
        if (ownPage && (_page.AnyGroupOnThisPage
                        || DialectBehaviors.IsActive(DialectBehavior.ReportFootingNextPageAlwaysAdvances, _report.Edition)))
            PageFeed();                                                                            // GR5a; §1985:XIII.3.10.10 GR3c
        // §2023:13.18.35.4 GR5a / GR5b1 / GR5b5 / GR5c, and §2023:13.18.57.4 GR7f for a relative first line on a page by
        // itself: all in ReportLinePlacement.FirstLine.
        bool whole = PresentLines(group);
        if (!whole) return;   // a raised EC-REPORT-PAGE-LIMIT — resume at the next report group
        ApplyNextGroup(group);   // §2023:13.18.37.4 GR3 (a report footing carries none — §2023:13.18.37.3 SR4)
        _sums.EndOfGroupSumReset(group);   // §2023:13.18.54.4 GR2 — a report footing's own counters (§2023:13.18.54.3 SR4)
    }

    /// <summary>The line number of a report group's FIRST (present) line: the one §2023:13.18.35.4 GR5 rule
    /// (<see cref="ReportLinePlacement.FirstLine"/>, which the binder's compile-time screens ask too),
    /// asked with the final LINE-COUNTER of the group GR5 places this one after when that group is on the page: the
    /// report heading before a page heading (GR5b2), the page footing before a report footing (GR5b5), an earlier body
    /// group before a body group (GR5b3), and every earlier group of a report not divided into pages (GR5c). All four
    /// presentation methods ask it; a body group's §2023:13.18.37.4 GR4a save-location placement stays
    /// its caller's.</summary>
    private long FirstLineTarget(ReportGroup group, ReportGroupLine l)
    {
        long? preceding = !_page.Paged ? _page.LineCounter : group.Kind switch
        {
            ReportGroupKind.PageHeading => _page.ReportHeadingOnThisPage ? _page.LineCounter : null,
            ReportGroupKind.ReportFooting => _page.PageFootingOnThisPage ? _page.LineCounter : null,
            ReportGroupKind.ReportHeading or ReportGroupKind.PageFooting => null,
            _ => _page.FirstBodyOnPage ? null : _page.LineCounter,
        };
        return ReportLinePlacement.FirstLine(group.Kind, l.Kind, l.Value, l.RelativeBase, l.NextPage, _page.Regions, preceding);
    }

    /// <summary>Present ONE report line: LINE-COUNTER is set to the computed line number FIRST (ISO §2023:13.18.35.4
    /// GR6 — load-bearing: a <c>SOURCE IS LINE-COUNTER</c> item prints THIS line's number), then the line is
    /// composed (§2023:13.18.53.4 GR3 — the implicit MOVEs execute when the line is printed) and placed at the line's
    /// vertical position. The single method ordering makes the GR6-before-compose sequence impossible to reorder
    /// per group.
    /// <para>⛔ A LINE ON ONE ALREADY PRINTED. §2023:13.18.35.4 GR3 allows one case: a relative line with integer-2 zero
    /// OVERWRITES the preceding line's characters, so the page carries one line and LINE-COUNTER still names it (GR1 /
    /// §2023:8.4.3.15.4 GR4). Every other line whose number the page already holds violates GR3: EC-REPORT-LINE-OVERLAP is
    /// set to exist, and when it is RAISED (checking enabled) §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 resume "at the next
    /// report item, line, or report group": this line is abandoned. With checking off GR3's "the results are undefined"
    /// stands, and the line is printed over the other.</para>
    /// <para>⛔ A LINE ABOVE ONE ALREADY PRINTED does not overlap it. §2023:13.18.35.3 SR6 states two rules, a) for absolute lines
    /// "that are not in increasing numerical order" and b) for lines that "overlap each other", and GR3 names the second
    /// alone. GR7 gives the line integer-1 and prints it "on the page at that vertical location": line 3 after line 5 stands
    /// above it, and LINE-COUNTER is then 3 (GR1). <see cref="PageAdvance"/> holds back the lines this needs (kb/Work PB9610).</para>
    /// <para>⛔ A LINE PAST THE GROUP'S LOWER LIMIT. §2023:13.18.35.4 GR2: "each report group shall be described such that it
    /// may be printed on one page. A report group shall never be split between two pages. If this rule is violated the
    /// EC-REPORT-PAGE-LIMIT exception condition is set to exist and the results are undefined." The page fit of a body group is measured
    /// against its lower limit (GR4 c), and "each report group shall be confined within one or more of these regions" (§2023:13.18.39.4 GR1),
    /// so a detail that passes LAST DETAIL fits no page, though the page has lines below. The first group since INITIATE takes no page-fit test,
    /// and one that fails it is printed from FIRST DETAIL of the next page: both meet the limit here. When the condition is RAISED, §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 resume at the next unit "whichever
    /// follows in logical order", and the unit that cannot be printed on one page is the GROUP: the line and the
    /// rest of its group are abandoned (false is returned), so the group's remaining processing — its NEXT GROUP
    /// clause and its end-of-group sum reset — does not take place. With checking off GR2's undefined result is
    /// the line printed below the limit.</para></summary>
    /// <returns>False when the rest of the group is abandoned (a raised EC-REPORT-PAGE-LIMIT).</returns>
    private bool PresentLine(ReportGroup group, long target, ReportGroupLine line)
    {
        // ⛔ NO CLAMP TO LINE 1. The rules compute the line, and 0 is one of them: in a report not
        // divided into pages INITIATE leaves LINE-COUNTER 0 and a first LINE PLUS 0 adds zero to it — "The sum of the
        // content of LINE-COUNTER and the integer of the first LINE NUMBER clause defines the line number on which the
        // first print line is presented" (§1985:XIII.3.10.8 GR4d; §2023:13.18.35.4 GR5c, the same arithmetic) — and the
        // final LINE-COUNTER is that line (§1985:XIII.3.10.8 GR6d). Where line 0 sits on the device is the travel's
        // business below, never LINE-COUNTER's.
        if (_page.Paged && target > LowerLimit(group)
            && ExceptionState.RaiseIfEnabled(CheckedCondition.ReportPageLimit, $"report {_report.Name}: line {target} is past line {LowerLimit(group)}, the last line a report group "
                + "of its type may take - the group cannot be printed on one page (ISO §2023:13.18.35.4 GR2)"))
            return false;                         // §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 — resume at the next report group
        SeedAnchor(line, target);
        // An abandoned line is never printed, so LINE-COUNTER keeps naming the line that was (GR1 — "the line
        // number within the page of the most recent line to have been printed"): the raise precedes GR6's set.
        // A later occurrence of a relative line with an integer-2 of zero is one too (§2023:13.18.38.4 GR10 d).
        bool overwrites = line.Kind != ReportLineKind.Absolute && target == _page.PrecedingLine
            && ReportLinePlacement.RelativeOperand(line.Kind, line.Value, line.RelativeBase) == 0;
        if (_page.IsPrinted(target) && !overwrites
            && ExceptionState.RaiseIfEnabled(CheckedCondition.ReportLineOverlap, $"report {_report.Name}: line {target} is already printed on this page "
                + "(ISO §2023:13.18.35.4 GR3)"))
            return true;                            // §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 — resume at the next line
        _page.LineCounter = target;                     // §2023:13.18.35.4 GR6 — BEFORE the compose
        // §2023:13.18.53.4 GR1/GR3 — evaluated at presentation time; the CODE characters are no part of the line (§2023:13.18.12.4 GR2).
        _page.Print(target, _state.Code, line.Compose());
        return true;
    }
}
