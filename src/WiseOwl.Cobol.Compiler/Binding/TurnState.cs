// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Frontend.Preprocessor;

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The open modes, as a bit mask of <c>FileOpenMode</c> ordinals, for whose files checking for a name is enabled at a statement, and those of them for which
/// the location information of a source statement is available too (<see cref="TurnState.EnabledInModes"/>).</summary>
public readonly record struct EnabledModes(int Modes, int WithLocation);

/// <summary>
/// The compile-time <c>&gt;&gt;TURN</c> resolution (ISO/IEC 1989:2023 §2023:7.3.25; deep-dive D10): the source-ordered
/// directive events, folded per query to decide WHETHER an EC guard is emitted at a statement at all — checking
/// OFF (the §2023:7.3.25.4 GR1 default) compiles to NOTHING, the zero-scaffolding invariant (SSOT §18.16). A query
/// names a LEVEL-3 exception-name; an event matches it per the hierarchy expansion rules: EC-ALL covers every
/// name except EC-I-O-WARNING (GR2), a level-2 name covers its level-3 children except EC-I-O-WARNING (GR3),
/// EC-I-O-WARNING toggles only explicitly (GR4); a file-scoped event applies only to that file (GR6/GR8). The
/// fold is over events with <c>Line &lt; statementLine</c> — strict for REAL directives, which occupy their own
/// line and apply to SUCCEEDING statements only (GR5) — plus the SYNTHETIC Inclusive events (the GR14 implicit
/// enable and handler floor), which also govern a statement starting on their own line (kb/Work R14); the LAST
/// matching event wins (GR6/GR8 — enabled/disabled "until" the next toggle).
/// </summary>
public sealed class TurnState
{
    /// <summary>One flattened (line, name, file) toggle in source order. <paramref name="Inclusive"/> marks a
    /// SYNTHETIC event that governs statements starting ON its own line (kb/Work R14): a REAL directive
    /// occupies its own line, so no statement can share one and the fold's strict <c>Line &lt;
    /// statementLine</c> is right for it — but the GR14 implicit enable is placed AT the PERFORM's line and
    /// imperative-statement-1 can legally START there (`PERFORM WITH LOCATION GO TO … WHEN …` on one line),
    /// and the GR14 handler floor is placed AT the first WHEN's line, where a handler statement can also
    /// start. Both synthetics must cover their own line or the same-line statement silently escapes checking
    /// — measured: the one-line form raised nothing while the two-line form raised and caught.
    /// <paramref name="RevokedAt"/> is the line of the <c>&gt;&gt;POP</c> that restored the checking state saved
    /// before this directive (§2023:7.3.20.4 GR1/GR3) — from that line on the event is as though it had
    /// never been written. <see cref="int.MaxValue"/> for a directive no POP undid, and for every synthetic.
    /// <para>The file an EC-I-O event is scoped to is one of two (§2023:7.3.25.4 GR6, GR8): <paramref name="File"/>, the file-name a
    /// REAL directive writes, or <paramref name="Identified"/>, the file a WHEN phrase's file-name identified, for the GR14 implicit
    /// enable an exception-checking PERFORM assumes (§2023:14.9.28.4 GR14). Both null for an event that names no file.</para>
    /// <para><paramref name="Modes"/> is not zero for the event a WHEN phrase that names an open mode adds: it enables the name for the files that are
    /// in one of those modes when the condition is detected, which the run time alone knows (<see cref="EnabledInModes"/>).</para></summary>
    private readonly record struct Ev(int Line, string Ec, string? File, bool On, bool WithLocation,
        bool Inclusive = false, int RevokedAt = int.MaxValue, FileModel? Identified = null, int Modes = 0)
    {
        /// <summary>Does this event apply to a statement that references <paramref name="file"/> (null: a statement that references
        /// none)? An event that names no file applies to every statement; a file-scoped one only to a statement that references that
        /// file (GR6, GR8): the identified file by identity, a directive's file-name by the symbol table's one name equality
        /// (<see cref="FileNames.DirectiveNamesFile"/>; docs/rearchitecture/DESIGN-listing.md section 6.7.1).</summary>
        public bool AppliesTo(FileModel? file) =>
            (File is null && Identified is null)
            || (file is not null && (Identified is not null ? ReferenceEquals(Identified, file) : FileNames.DirectiveNamesFile(File!, file)));

        /// <summary>Is this event written AFTER the statement starting on <paramref name="statementLine"/>? GR5 —
        /// a directive governs SUCCEEDING statements only; an Inclusive synthetic also governs its own line. The
        /// events are line-ordered, so a fold stops at the first such event.</summary>
        public bool After(int statementLine) => Line >= statementLine && !(Inclusive && Line == statementLine);

        /// <summary>Has a POP revoked this event before the statement starting on <paramref name="statementLine"/>
        /// (§2023:7.3.20.4 GR1/GR3)? A revoked event is skipped, never a stopping point — later events still apply.</summary>
        public bool RevokedFor(int statementLine) => statementLine >= RevokedAt;
    }

    private readonly List<Ev> _events = [];

    /// <summary>The edition the group is compiled for (its <c>--std</c> year): a hierarchy name in a directive expands to that
    /// edition's own exception-names (<see cref="ExceptionCatalog.DirectiveCovers"/>; §2002:7.2.19.3 GR2/GR3).</summary>
    private readonly int _dialectLevel;

    private TurnState(int dialectLevel) => _dialectLevel = dialectLevel;

    /// <summary>The state of a group with no TURN directive in the edition <paramref name="dialectLevel"/>: every query is disabled
    /// (GR1 default). It carries the edition because an exception-checking PERFORM's implicit enable
    /// (<see cref="WithImplicitEnable"/>) adds events to it, and a level-2 name there expands to that edition's names.</summary>
    public static TurnState None(int dialectLevel) => new(dialectLevel);

    /// <summary>Build the state from the frontend's directive events. The names in an event are ALREADY resolved:
    /// §2023:7.3.25.3 SR2 (a name shall be one of the §2023:14.6.13.1 names, here or in an edition that has it) is a syntax
    /// rule of the directive, asked by the directive stage for a compiled line and an omitted-branch line alike
    /// (<c>TurnDirectiveProcessor</c> through <see cref="ExceptionNameRule"/>), so this fold reports
    /// no COBOL0711/0878. What it still asks is the policy half of the funnel
    /// (<see cref="EcNameResolution.AdviseResolved"/>): a declined module's names are refused, the width advisory is
    /// raised.</summary>
    public static TurnState Build(IReadOnlyList<TurnEvent>? events, EditionContext edition)
    {
        if (events is null || events.Count == 0) return None(edition.DialectLevel);
        var timeline = DirectiveTimeline<TurnEvent>.Of(events);   // the PUSH/POP history
        var s = new TurnState(edition.DialectLevel);
        for (int k = 0; k < timeline.Count; k++)
        {
            var ev = timeline[k];
            // Position every diagnostic of this directive at ITS line (the event's resultant-text line, which the
            // sink maps to the source file and line): the declined-module and width diagnostics of `>>TURN` would
            // otherwise carry no location at all.
            using var _ = edition.At(ev.Line, 0);
            foreach (var (ec, file) in ev.Names)
            {
                // The 1636 width advisory and the declined-module postures live in the ONE funnel (kb/Work R05).
                if (!EcNameResolution.AdviseResolved(edition, ec, ">>TURN", out var info)) continue;
                s._events.Add(new Ev(ev.Line, info.Name, file, ev.On, ev.WithLocation, RevokedAt: timeline.RevokedAt(k)));
            }
        }
        return s;
    }

    /// <summary>Return a NEW state = the base events with a synthetic ENABLING event at <paramref name="imp1Line"/>
    /// spliced in for each named exception that is NOT already enabled there — the GR14 implicit TURN of an
    /// exception-checking PERFORM over imperative-statement-1 (§2023:14.9.28.4 GR14): "if checking … is NOT enabled for
    /// imperative-statement-1 by a TURN directive, an implicit TURN directive … is assumed BEFORE the first
    /// statement in imperative-statement-1" (WITH LOCATION iff the PERFORM specified LOCATION). Correctness of the
    /// fold demands the event list stay LINE-SORTED (Fold keeps the last match with <c>Line &lt; statementLine</c>),
    /// so the synthetic is placed at imp-1's line — AFTER everything that already governs that line (a pre-PERFORM
    /// <c>&gt;&gt;TURN OFF</c> therefore LOSES to it, per GR14's "not enabled ⇒ assume on", and so does the synthetic of an enclosing
    /// PERFORM written on the same line) and BEFORE any real
    /// <c>&gt;&gt;TURN OFF</c> inside imp-1 (which overrides it). The "not already enabled" guard means a real
    /// enable BEFORE the PERFORM keeps its own settings (GR22 — no implicit is assumed); a level-1 or level-2 name of which a
    /// directive enables only some level-3 names is enabled for the others (<see cref="NotEnabled"/>). This overlay is discarded
    /// after imp-1; imp-2..5 then bind under <see cref="WithAllDisabledFrom"/>, which is GR14's other half — NOT
    /// against the base state.
    /// The synthetic is INCLUSIVE (kb/Work R14): imperative-statement-1 can start on the PERFORM's own line
    /// and must bind under the enable — measured, the one-line form silently escaped checking.
    /// (Known edge: WITH LOCATION precedence when a real enable precedes — a refinement for the interceptor
    /// wave.)</summary>
    /// <param name="names">What the WHEN phrases name: an exception-name, one for a file, or EC-I-O for the file of a phrase that names a file alone.</param>
    /// <param name="modes">The bit mask of the open modes (<c>FileOpenMode</c> ordinals) the WHEN phrases name. Such a phrase names no exception-name and no file, so
    /// it enables EC-I-O for the files in its modes and for no other: a condition of a file in another mode is not enabled by it, and the WHEN OTHER phrase
    /// processes "only those exception conditions that are enabled" (docs/conformance/3/D-PERFORM-WHEN-FILE-ENABLES.md).</param>
    /// <param name="withLocation">The PERFORM specifies LOCATION.</param>
    /// <param name="imp1Line">The line imperative-statement-1 is governed from.</param>
    public TurnState WithImplicitEnable(IEnumerable<(string Ec, FileModel? File)> names, int modes, bool withLocation, int imp1Line)
    {
        var s = new TurnState(_dialectLevel);
        foreach (var e in _events) if (!e.After(imp1Line)) s._events.Add(e);   // what governs imp-1's first line already (line-sorted)
        foreach (var (ec, file) in names)
            foreach (string missing in NotEnabled(ec, file, imp1Line))   // GR14 implicit ON only when not already enabled (else GR22 persists)
                s._events.Add(new Ev(imp1Line, missing, null, On: true, WithLocation: withLocation, Inclusive: true, Identified: file));
        if (modes != 0)
            foreach (string missing in NotEnabled("EC-I-O", null, imp1Line))
                s._events.Add(new Ev(imp1Line, missing, null, On: true, WithLocation: withLocation, Inclusive: true, Modes: modes));
        foreach (var e in _events) if (e.After(imp1Line)) s._events.Add(e);   // imp-1+ directives (line-sorted)
        return s;
    }

    /// <summary>The names GR14's implicit TURN enables for a WHEN phrase that names <paramref name="ec"/>: none when checking for it is enabled at
    /// <paramref name="line"/>, the name itself when checking is enabled for nothing it covers, and otherwise the level-3 names it covers whose checking
    /// is not enabled, so that the ones a directive enabled keep the LOCATION that directive gave them (§2023:7.3.25.4 GR2, GR3, GR7).</summary>
    private IEnumerable<string> NotEnabled(string ec, FileModel? file, int line)
    {
        if (!ExceptionCatalog.TryGet(ec, out var info) || info.Level == 3) return Enabled(ec, file, line) ? [] : [ec];
        var covered = ExceptionCatalog.Level3Rows.Where(row => NameMatches(ec, row.Name)).Select(row => row.Name).ToList();
        var missing = covered.Where(name => !Enabled(name, file, line)).ToList();
        // A hierarchy name covers more than the catalogued rows (EC-USER-suffix is open), so the name itself answers for what no row states.
        return missing.Count == covered.Count && !Enabled(ec, file, line) ? [ec] : missing;
    }

    /// <summary>Return a NEW state = the base events with a synthetic <c>EC-ALL OFF</c> floor spliced in at
    /// <paramref name="handlerLine"/> — the GR14 implicit disable that governs an exception-checking PERFORM's
    /// HANDLER bodies (§2023:14.9.28.4 GR14): "An implicit PUSH ALL followed by TURN OFF ALL is assumed AT THE END OF
    /// imperative-statement-1. Immediately preceding the END PERFORM phrase, there is an implicit POP ALL …".
    /// imp-2/3/4 (WHEN / OTHER / COMMON) and imp-5 (FINALLY) all execute between those two points, so NO exception
    /// checking is in effect inside them and §2023:14.6.13.1.1 applies — "if checking for an exception that occurs is
    /// not enabled, no exception condition is raised".
    /// <para>⚠ GR21 is NOT the governing rule here: it says only that an
    /// exception raised in imp-2..5 "will not cause transfer of control to any of these imperative-statements"
    /// — re-entry, not the checking state. GR22 governs what survives AFTER the PERFORM. GR14 controls during.</para>
    /// <para><c>EcAll</c> matches every name in <c>NameMatches</c>/<c>Fold</c>, so the floor shadows every prior
    /// enable; real handler-local <c>&gt;&gt;TURN</c> directives are appended AFTER it and therefore still win,
    /// which is what keeps the fold's line-sorted invariant meaningful rather than flattening the state.</para></summary>
    public TurnState WithAllDisabledFrom(int handlerLine)
    {
        var s = new TurnState(_dialectLevel);
        foreach (var e in _events) if (!e.After(handlerLine)) s._events.Add(e);   // the enable of an enclosing PERFORM on this line too
        // Inclusive: a handler statement can START on the first WHEN's own line and must bind under the floor
        // (kb/Work R14 — the same same-line rule as the GR14 enable, in the disabling direction).
        s._events.Add(new Ev(handlerLine, ExceptionCatalog.EcAll, null, On: false, WithLocation: false, Inclusive: true));
        foreach (var e in _events) if (e.After(handlerLine)) s._events.Add(e);
        return s;
    }

    /// <summary>The 1-based lines of every <c>&gt;&gt;TURN</c> directive that NAMES one of <paramref name="ecNames"/>
    /// (matched on the canonical exception-name, ON or OFF alike) — the FLAG-02 b EC-PROGRAM-EXCEPTIONS detector
    /// flags such a directive when its source element calls a function or invokes a method (§2023:7.3.14.4 GR4b). A
    /// directive naming several of the set contributes its line once per name; the caller de-duplicates.</summary>
    public IEnumerable<int> DirectiveLinesNaming(IReadOnlySet<string> ecNames)
        => _events.Where(e => ecNames.Contains(e.Ec)).Select(e => e.Line);

    /// <summary>The <c>&gt;&gt;TURN</c> directives in force for a source element whose first line is <paramref name="elementLine"/>, as
    /// the (exception-name, file, ON, WITH LOCATION) toggles written before it and not undone by a <c>&gt;&gt;POP</c>, in the order
    /// written: replayed in that order they leave exactly the checking state the fold (<c>Enabled</c>) answers at that line, whatever
    /// the hierarchy expansion makes of each name. A skeleton publishes this replay (<c>CompileState.DirectiveFolds</c>,
    /// DESIGN-external-repository §6.1), so an expansion made elsewhere is bound under the checking it was written under.</summary>
    public IEnumerable<(string Ec, string? File, bool On, bool WithLocation)> DirectivesInForceAt(int elementLine) =>
        _events.Where(e => !e.Inclusive && e.Line < elementLine && !e.RevokedFor(elementLine)).Select(e => (e.Ec, e.File, e.On, e.WithLocation));

    /// <summary>True when no event of THIS state enables anything: every query answers "disabled". ⛔ It is no answer about the compilation
    /// group: an exception-checking PERFORM adds events to the state its imperative-statement-1 is bound under, and the group's state does not hold them.
    /// What the group can enable is asked of <c>GroupChecking</c>.</summary>
    public bool EnablesNothing => !_events.Exists(e => e.On);

    /// <summary>The exception-names an enabling event of this state names, each once.</summary>
    internal IEnumerable<string> EnablingNames => _events.Where(e => e.On).Select(e => e.Ec).Distinct(StringComparer.Ordinal);

    /// <summary>What checking can be enabled for at the statement starting on <paramref name="statementLine"/> (§2023:7.3.25.4 GR6, GR8). The state changes only at an
    /// event's line, so the answer is kept for each run of lines between two changes.</summary>
    public CheckingReach ReachAt(int statementLine)
    {
        if (EnablesNothing) return default;
        _changeLines ??= [.. _events.Select(e => e.Inclusive ? e.Line : e.Line + 1).Concat(_events.Where(e => e.RevokedAt != int.MaxValue).Select(e => e.RevokedAt)).Distinct().Order()];
        int at = Array.BinarySearch(_changeLines, statementLine);
        int run = at >= 0 ? at + 1 : ~at;   // the changes made at or before the line
        _reaches ??= new CheckingReach?[_changeLines.Length + 1];
        return _reaches[run] ??= GroupChecking.ReachOf(name => Enabled(name, null, statementLine),
            // An event no level-3 row answers for: a file's or an open mode's, which governs the statements on such a file, or an EC-USER name's.
            _events.Exists(e => e.On && !e.After(statementLine) && !e.RevokedFor(statementLine)
                && (e.File is not null || e.Identified is not null || e.Modes != 0 || CobolNames.StartsWith(e.Ec, "EC-USER"))));
    }

    private int[]? _changeLines;
    private CheckingReach?[]? _reaches;

    /// <summary>Is checking for level-3 name <paramref name="level3"/> (for <paramref name="file"/>, when the
    /// name is EC-I-O-scoped) enabled at the statement starting on <paramref name="statementLine"/>?</summary>
    public bool Enabled(string level3, FileModel? file, int statementLine) =>
        Fold(level3, file, statementLine) is { On: true };

    /// <summary>The open modes for whose files checking for <paramref name="level3"/> is enabled at the statement starting on
    /// <paramref name="statementLine"/> though <see cref="Enabled"/> says no: the modes of the WHEN phrases of the exception-checking PERFORMs around the statement,
    /// back to the last directive that decides for <paramref name="file"/> (§2023:14.9.28.4 GR14). Zero when none does, and when checking is enabled whatever the
    /// mode. A mode two nested PERFORMs name has the LOCATION of the outer one: checking is enabled already where the inner one begins, so it assumes no directive.</summary>
    public EnabledModes EnabledInModes(string level3, FileModel? file, int statementLine)
    {
        var result = default(EnabledModes);
        var events = EventsNaming(level3);
        for (int k = CountBefore(events, statementLine) - 1; k >= 0; k--)
        {
            var e = events[k];
            if (e.RevokedFor(statementLine)) continue;
            if (e.Modes != 0) result = new(result.Modes | e.Modes, e.WithLocation ? result.WithLocation | e.Modes : result.WithLocation & ~e.Modes);
            else if (e.AppliesTo(file)) return e.On ? default : result;
        }
        return result;
    }

    /// <summary>⛔ THE ACTIVATED ELEMENT'S HALF OF AN "ENABLED IN BOTH" GATE — asked at its PROCEDURE DIVISION HEADER.
    /// The parameter-conformance conditions §2023:14.9.4.4 GR3d (EC-PROGRAM-ARG-MISMATCH) and
    /// §2023:14.9.23.4 GR7c (EC-OO-UNIVERSAL) are set "if checking for it is enabled in both the activated program
    /// [method] and activating runtime element", and a TURN reaches the activated side through its header: §2023:7.3.25.4
    /// GR6 / GR8 enable or disable checking "for the procedure division statements and procedure division headers
    /// that follow in the compilation group". So the fold point is the header's line — NOT the Environment division
    /// line §2023:14.8.4.1 fixes for the EC-EXTERNAL conditions alone (a TURN between the DATA DIVISION and the header
    /// is not ignored), and NOT the METHOD-ID line. <paramref name="header"/> is the element's
    /// <c>procedureDivision</c>; <paramref name="absentLine"/> answers for an element that has none.</summary>
    public bool EnabledAtHeader(string level3, Antlr4.Runtime.ParserRuleContext? header, int absentLine) =>
        Enabled(level3, null, header?.Start.Line ?? absentLine);

    /// <summary>Did the event that ENABLED <paramref name="level3"/> at this statement carry WITH LOCATION
    /// (§2023:7.3.25.4 GR7 — the EXCEPTION-LOCATION/-STATEMENT information capture)?</summary>
    public bool WithLocation(string level3, FileModel? file, int statementLine) =>
        Fold(level3, file, statementLine) is { On: true, WithLocation: true };

    /// <summary>The last event that governs <paramref name="level3"/> for <paramref name="file"/> at the statement starting on
    /// <paramref name="statementLine"/>. Events are in line order; GR5: a directive governs SUCCEEDING statements only. A synthetic
    /// Inclusive event (the GR14 implicit enable / handler floor) also governs a statement starting ON its own line (see the Ev remark,
    /// kb/Work R14). A POP-revoked event is skipped, and a file-scoped one applies only to that file (GR6/GR8).
    /// <para>Every exception-name every statement can raise is asked here, so the events that name it are selected once
    /// (<see cref="EventsNaming"/>) and read from the statement's line back to the first that governs. An event of open modes is
    /// <see cref="EnabledInModes"/>'s.</para></summary>
    private Ev? Fold(string level3, FileModel? file, int statementLine)
    {
        var events = EventsNaming(level3);
        for (int k = CountBefore(events, statementLine) - 1; k >= 0; k--)
            if (events[k].Modes == 0 && !events[k].RevokedFor(statementLine) && events[k].AppliesTo(file)) return events[k];
        return null;
    }

    /// <summary>How many of <paramref name="events"/>, in line order, are written before the statement starting on <paramref name="statementLine"/> or govern it.</summary>
    private static int CountBefore(Ev[] events, int statementLine)
    {
        int low = 0, high = events.Length;
        while (low < high)
        {
            int middle = (low + high) / 2;
            if (events[middle].After(statementLine)) high = middle; else low = middle + 1;
        }
        return low;
    }

    /// <summary>The events whose name covers <paramref name="level3"/>, in line order. The events of a state do not change once it is
    /// built, so the selection is kept.</summary>
    private Ev[] EventsNaming(string level3)
    {
        if (!_eventsNaming.TryGetValue(level3, out var events))
            _eventsNaming[level3] = events = [.. _events.Where(e => NameMatches(e.Ec, level3))];
        return events;
    }

    private readonly Dictionary<string, Ev[]> _eventsNaming = new(StringComparer.Ordinal);

    /// <summary>Does directive name <paramref name="evName"/> cover level-3 <paramref name="level3"/> in the group's edition?
    /// The §2023:7.3.25.4 GR2/GR3/GR4 expansion, owned by <see cref="ExceptionCatalog.DirectiveCovers"/> — the
    /// RUNTIME fold (<see cref="EcCheckingProfile"/>, which answers the same question about a name chosen at
    /// run time) walks the identical rule, and a second copy here is how the two would drift.
    /// </summary>
    private bool NameMatches(string evName, string level3) =>
        ExceptionCatalog.DirectiveCovers(evName, level3, _dialectLevel);

    /// <summary>The §2023:7.3.25 checking state that governs the statement starting on <paramref name="statementLine"/>,
    /// as a RUNTIME-queryable profile — the carrier for §2023:14.9.18.4 GR1b, whose enablement question is asked in
    /// the ACTIVATING runtime element about an exception-name a callee may not choose until run time
    /// (<c>GOBACK … RAISING LAST EXCEPTION</c>). It is the same event prefix <see cref="Fold"/> walks, so
    /// <c>profile.Enabled(n)</c> and <c>Enabled(n, null, statementLine)</c> agree for every level-3 <c>n</c> —
    /// asserted by <c>ExceptionCheckingProfileDriftTests</c>.
    /// <para>The events of a file or of open modes are excluded, matching the <c>file: null</c> fold: an activating statement
    /// references no file, and §2023:7.3.25.4 GR6/GR8 scope a FILE-phrase directive to the statements that do.</para>
    /// </summary>
    public EcCheckingProfile ProfileAt(int statementLine)
    {
        List<(string Ec, bool On)>? evs = null;
        foreach (var e in _events)
        {
            if (e.After(statementLine)) break;
            if (e.File is not null || e.Identified is not null || e.Modes != 0 || e.RevokedFor(statementLine)) continue;   // a POP-revoked event is gone
            // Only the LAST event naming a given exception-name can ever be a query's last match, so an earlier
            // one with the same name is dead weight in the emitted literal. Dropping it preserves the fold
            // exactly (the relative order of the surviving, differently-named events is untouched) and bounds
            // the literal by the count of DISTINCT names the element mentions rather than by directive count.
            evs ??= [];
            evs.RemoveAll(x => CobolNames.Same(x.Ec, e.Ec));
            evs.Add((e.Ec, e.On));
        }
        return evs is null ? EcCheckingProfile.None : EcCheckingProfile.FromEvents(evs, _dialectLevel);
    }
}
