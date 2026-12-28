// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Frontend.Preprocessor;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The compile-time <c>&gt;&gt;TURN</c> resolution (ISO/IEC 1989:2023 §2023:7.3.25): the source-ordered
/// directive events, folded per query to decide whether an EC guard is emitted at a statement at all, checking
/// OFF (the §2023:7.3.25.4 GR1 default) compiles to nothing: a statement with no checking enabled gets no guard code. A query
/// names a level-3 exception-name; an event matches it per the hierarchy expansion rules: EC-ALL covers every
/// name except EC-I-O-WARNING (GR2), a level-2 name covers its level-3 children except EC-I-O-WARNING (GR3),
/// EC-I-O-WARNING toggles only explicitly (GR4); a file-scoped event applies only to that file (GR6/GR8). The
/// fold is over events with <c>Line &lt; statementLine</c>, strict for real directives, which occupy their own
/// line and apply to succeeding statements only (GR5), plus the synthetic Inclusive events (the GR14 implicit
/// enable and handler floor), which also govern a statement starting on their own line; the last
/// matching event wins (GR6/GR8, enabled/disabled "until" the next toggle).
/// </summary>
public sealed class TurnState
{
    /// <summary>One flattened (line, name, file) toggle in source order. <paramref name="Inclusive"/> marks a
    /// synthetic event that governs statements starting on its own line: a real directive
    /// occupies its own line, so no statement can share one and the fold's strict <c>Line &lt;
    /// statementLine</c> is right for it, but the GR14 implicit enable is placed at the PERFORM's line and
    /// imperative-statement-1 can legally start there (`PERFORM WITH LOCATION GO TO … WHEN …` on one line),
    /// and the GR14 handler floor is placed at the first WHEN's line, where a handler statement can also
    /// start. Both synthetics must cover their own line, or the same-line statement silently escapes the checking state
    /// they set.
    /// <paramref name="RevokedAt"/> is the line of the <c>&gt;&gt;POP</c> that restored the checking state saved
    /// before this directive (§2023:7.3.20.4 GR1/GR3), from that line on the event is as though it had
    /// never been written. <see cref="int.MaxValue"/> for a directive no POP undid, and for every synthetic.
    /// <para>The file an EC-I-O event is scoped to is one of two (§2023:7.3.25.4 GR6, GR8): <paramref name="File"/>, the file-name a
    /// real directive writes, or <paramref name="Identified"/>, the file a WHEN phrase's file-name identified, for the GR14 implicit
    /// enable an exception-checking PERFORM assumes (§2023:14.9.28.4 GR14). Both null for an event that names no file.</para>
    /// <para><paramref name="Modes"/> is not zero for the event a WHEN phrase that names an open mode adds: it enables the name for the files that are
    /// in one of those modes when the condition is detected, which the run time alone knows (<see cref="EnabledInModes"/>).</para></summary>
    private readonly record struct Ev(int Line, string Ec, string? File, bool On, bool WithLocation,
        bool Inclusive = false, int RevokedAt = int.MaxValue, FileModel? Identified = null, int Modes = 0)
    {
        /// <summary>Does this event apply to a statement that references <paramref name="file"/> (null: a statement that references
        /// none)? An event that names no file applies to every statement; a file-scoped one only to a statement that references that
        /// file (GR6, GR8): the identified file by identity, a directive's file-name by the symbol table's one name equality
        /// (<see cref="FileNames.DirectiveNamesFile"/>).</summary>
        public bool AppliesTo(FileModel? file) =>
            (File is null && Identified is null)
            || (file is not null && (Identified is not null ? ReferenceEquals(Identified, file) : FileNames.DirectiveNamesFile(File!, file)));

        /// <summary>Is this event written after the statement starting on <paramref name="statementLine"/>? GR5:
        /// a directive governs succeeding statements only; an Inclusive synthetic also governs its own line. The
        /// events are line-ordered, so a fold stops at the first such event.</summary>
        public bool After(int statementLine) => Line >= statementLine && !(Inclusive && Line == statementLine);

        /// <summary>The first line of a statement this event governs: the start of the lines <see cref="After"/> is false for.</summary>
        public int From => Inclusive ? Line : Line + 1;

        /// <summary>Has a POP revoked this event before the statement starting on <paramref name="statementLine"/>
        /// (§2023:7.3.20.4 GR1/GR3)? A revoked event is skipped, never a stopping point: later events still apply.</summary>
        public bool RevokedFor(int statementLine) => statementLine >= RevokedAt;

        /// <summary>Is this the implicit TURN directive of a WHEN phrase (§2023:14.9.28.4 GR14)? It is assumed for the conditions it covers whose
        /// checking is not enabled before it, and for no other: one that is enabled keeps the directive that enabled it, and its LOCATION.</summary>
        public bool AssumedWhereNotEnabled => Inclusive && On;
    }

    /// <summary>Some of the events, in line order, and which of them are in effect at a line.</summary>
    private sealed class Selection(Ev[] events)
    {
        private readonly EventsInEffect _inEffect = new(events.Length, k => events[k].From, k => events[k].RevokedAt);

        /// <summary>The events in effect at the statement starting on <paramref name="statementLine"/>, the last written first.</summary>
        public IEnumerable<Ev> InEffectAt(int statementLine)
        {
            for (int k = _inEffect.At(statementLine); k >= 0; k = _inEffect.Below(k))
                if (!events[k].RevokedFor(statementLine)) yield return events[k];
        }

        /// <summary>The events, in line order.</summary>
        public IReadOnlyList<Ev> Events => events;

        /// <summary>The place among these events of the last written one in effect at the statement starting on <paramref name="statementLine"/>, or -1.</summary>
        public int NewestAt(int statementLine)
        {
            int k = _inEffect.At(statementLine);
            while (k >= 0 && events[k].RevokedFor(statementLine)) k = _inEffect.Below(k);
            return k;
        }
    }

    /// <summary>
    /// The TURN directives of the group, and what is selected from them. The states of the PERFORMs share it: a group of n directives and n exception-checking PERFORMs reads the
    /// directives once, whichever state asks.
    /// </summary>
    /// <param name="dialectLevel">The edition the group is compiled for (its <c>--std</c> year): a hierarchy name in a directive expands to that
    /// edition's own exception-names (<see cref="ExceptionCatalog.DirectiveCovers"/>; §2002:7.2.19.3 GR2/GR3).</param>
    /// <param name="events">The toggles, in line order.</param>
    private sealed class Directives(int dialectLevel, IReadOnlyList<Ev> events)
    {
        private readonly Dictionary<string, Selection> _naming = new(StringComparer.Ordinal);

        public int DialectLevel => dialectLevel;
        public IReadOnlyList<Ev> Events => events;

        /// <summary>How many events the selections were made from: the work the states of a group cause here.</summary>
        public int EventsRead { get; private set; }

        /// <summary>Does directive name <paramref name="evName"/> cover level-3 <paramref name="level3"/> in the group's edition?
        /// The §2023:7.3.25.4 GR2/GR3/GR4 expansion, owned by <see cref="ExceptionCatalog.DirectiveCovers"/>: the
        /// runtime fold (<see cref="EcCheckingProfile"/>, which answers the same question about a name chosen at
        /// run time) walks the identical rule, and a second copy here is how the two would drift.
        /// </summary>
        public bool NameMatches(string evName, string level3) => ExceptionCatalog.DirectiveCovers(evName, level3, dialectLevel);

        /// <summary>The events whose name covers <paramref name="level3"/>. What covers a name is asked once for each name the events write.</summary>
        public Selection Naming(string level3)
        {
            if (_naming.TryGetValue(level3, out var selected)) return selected;
            var covering = EventNames.Where(name => NameMatches(name, level3)).ToHashSet(StringComparer.Ordinal);
            return _naming[level3] = Select(e => covering.Contains(e.Ec));
        }

        /// <summary>The events that disable something.</summary>
        public Selection Disabling => field ??= Select(static e => !e.On);

        /// <summary>The enabling events no level-3 row of the catalog answers for (<see cref="IsUnlisted"/>).</summary>
        public Selection Unlisted => field ??= Select(static e => e.On && IsUnlisted(e));

        /// <summary>The events that name no file, by the name each writes.</summary>
        public (string Ec, Selection Events)[] OfEachName => field ??= [.. Read().Where(static e => e.File is null).GroupBy(static e => e.Ec, CobolNames.Comparer)
            .Select(static named => (named.Key, new Selection([.. named])))];

        /// <summary>The lines at which the checking state changes, ascending.</summary>
        public int[] ChangeLines => field ??= [.. Read().Select(static e => e.From).Concat(events.Where(static e => e.RevokedAt != int.MaxValue).Select(static e => e.RevokedAt)).Distinct().Order()];

        public bool EnablesNothing { get; } = !events.Any(static e => e.On);

        /// <summary>The names the events write, each once.</summary>
        private string[] EventNames => field ??= [.. Read().Select(static e => e.Ec).Distinct(StringComparer.Ordinal)];

        private Selection Select(Func<Ev, bool> which) => new([.. Read().Where(which)]);

        private IReadOnlyList<Ev> Read()
        {
            EventsRead += events.Count;
            return events;
        }
    }

    /// <summary>A directive an exception-checking PERFORM assumes (§2023:14.9.28.4 GR14), over those that the PERFORMs around it assume: they are written at lines that do not descend, so the
    /// newest is the first.</summary>
    private sealed class Assumed(Ev directive, Assumed? below)
    {
        public Ev Directive => directive;
        public Assumed? Below => below;

        public static IEnumerable<Assumed> From(Assumed? newest)
        {
            for (var at = newest; at is not null; at = at.Below) yield return at;
        }
    }

    private readonly Directives _directives;
    private readonly Assumed? _assumed;

    private TurnState(Directives directives, Assumed? assumed = null) => (_directives, _assumed) = (directives, assumed);

    /// <summary>The state of a group with no TURN directive in the edition <paramref name="dialectLevel"/>: every query is disabled
    /// (GR1 default). It carries the edition because an exception-checking PERFORM's implicit enable
    /// (<see cref="WithImplicitEnable"/>) adds events to it, and a level-2 name there expands to that edition's names.</summary>
    public static TurnState None(int dialectLevel) => new(new Directives(dialectLevel, []));

    /// <summary>Build the state from the frontend's directive events. The names in an event are already resolved:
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
        var toggles = new List<Ev>();
        for (int k = 0; k < timeline.Count; k++)
        {
            var ev = timeline[k];
            // Position every diagnostic of this directive at its line (the event's resultant-text line, which the
            // sink maps to the source file and line): the declined-module and width diagnostics of `>>TURN` would
            // otherwise carry no location at all.
            using var _ = edition.At(ev.Line, 0);
            foreach (var (ec, file) in ev.Names)
            {
                // The 1636 width advisory and the declined-module postures live in the one funnel.
                if (!EcNameResolution.AdviseResolved(edition, ec, ">>TURN", out var info)) continue;
                toggles.Add(new Ev(ev.Line, info.Name, file, ev.On, ev.WithLocation, RevokedAt: timeline.RevokedAt(k)));
            }
        }
        return new(new Directives(edition.DialectLevel, toggles));
    }

    /// <summary>How many directives the states of this group have read (<see cref="Directives.EventsRead"/>).</summary>
    internal int DirectivesRead => _directives.EventsRead;

    /// <summary>How many directives the exception-checking PERFORMs around the statements of this state assume.</summary>
    internal int DirectivesAssumed => Assumed.From(_assumed).Count();

    /// <summary>Return a new state = the base events with a synthetic enabling event at <paramref name="imp1Line"/>
    /// spliced in for each name of a WHEN phrase, the GR14 implicit TURN of an
    /// exception-checking PERFORM over imperative-statement-1 (§2023:14.9.28.4 GR14): "if checking … is NOT enabled for
    /// imperative-statement-1 by a TURN directive, an implicit TURN directive … is assumed BEFORE the first
    /// statement in imperative-statement-1" (WITH LOCATION iff the PERFORM specified LOCATION). Whether checking is enabled already is a question
    /// about one condition, for a level-1 or level-2 name stands for every name under it (§2023:7.3.25.4 GR2, GR3), the EC-USER names too, which no list
    /// holds. So the event carries the name as written, and the fold asks what governs the condition before the event (<see cref="Fold"/>): an
    /// enabling directive keeps its own settings (GR22, no implicit is assumed), and a disabled condition is enabled. The fold
    /// reads the events in line order (<see cref="Merged"/>), and the synthetic stands at imp-1's line: after everything that already governs that line (a pre-PERFORM
    /// <c>&gt;&gt;TURN OFF</c> therefore loses to it, per GR14's "not enabled ⇒ assume on", and it follows the synthetic of an enclosing
    /// PERFORM written on the same line) and before any real
    /// <c>&gt;&gt;TURN OFF</c> inside imp-1 (which overrides it). This overlay is discarded
    /// after imp-1; imp-2..5 then bind under <see cref="WithAllDisabledFrom"/>, which is GR14's other half, and not
    /// against the base state.
    /// The synthetic is inclusive: imperative-statement-1 can start on the PERFORM's own line
    /// and must bind under the enable.</summary>
    /// <param name="names">What the WHEN phrases name: an exception-name, one for a file, or EC-I-O for the file of a phrase that names a file alone.</param>
    /// <param name="modes">The bit mask of the open modes (<c>FileOpenMode</c> ordinals) the WHEN phrases name. Such a phrase names no exception-name and no file, so
    /// it enables EC-I-O for the files in its modes and for no other: a condition of a file in another mode is not enabled by it, and the WHEN OTHER phrase
    /// processes "only those exception conditions that are enabled" (docs/conformance/3/D-PERFORM-WHEN-FILE-ENABLES.md).</param>
    /// <param name="withLocation">The PERFORM specifies LOCATION.</param>
    /// <param name="imp1Line">The line imperative-statement-1 is governed from.</param>
    public TurnState WithImplicitEnable(IEnumerable<(string Ec, FileModel? File)> names, int modes, bool withLocation, int imp1Line)
    {
        var assumed = _assumed;
        foreach (var (ec, file) in names)
            if (!EnablesAll(assumed, ec, file, 0, imp1Line))
                assumed = new(new Ev(imp1Line, ec, null, On: true, WithLocation: withLocation, Inclusive: true, Identified: file), assumed);
        if (modes != 0 && !EnablesAll(assumed, "EC-I-O", null, modes, imp1Line))
            assumed = new(new Ev(imp1Line, "EC-I-O", null, On: true, WithLocation: withLocation, Inclusive: true, Modes: modes), assumed);
        return ReferenceEquals(assumed, _assumed) ? this : new(_directives, assumed);
    }

    /// <summary>Does one event of this state enable everything <paramref name="ec"/> covers (for <paramref name="file"/>, or for the files in <paramref name="modes"/>), with none after it
    /// that disables anything? An implicit TURN of that name would then govern nothing, so none is written: PERFORMs nested inside each other keep one event for all of
    /// them and not one each, which every statement in them would read. False says nothing: the event is written and the fold decides.</summary>
    private bool EnablesAll(Assumed? assumed, string ec, FileModel? file, int modes, int line)
    {
        foreach (var e in Merged(_directives.Naming(ec).InEffectAt(line), Assumed.From(assumed).Select(static a => a.Directive).Where(e => _directives.NameMatches(e.Ec, ec)), line))
        {
            if (!e.On) return false;
            if (!e.AppliesTo(file) || e.Modes != 0 && (modes == 0 || (modes & ~e.Modes) != 0)) continue;
            // Nothing written after it disables a name under this one.
            return !_directives.Disabling.InEffectAt(line).Take(1).Any(off => off.Line > e.Line)
                && !Assumed.From(assumed).Select(static a => a.Directive).TakeWhile(a => !a.Equals(e) && !e.After(a.Line)).Any(static a => !a.On);
        }
        return false;
    }

    /// <summary>The events of <paramref name="written"/> and <paramref name="assumed"/>, both newest first, as one list for the statement starting on <paramref name="statementLine"/>. An assumed
    /// directive follows what governs its own line and precedes what is written after it.</summary>
    private static IEnumerable<Ev> Merged(IEnumerable<Ev> written, IEnumerable<Ev> assumed, int statementLine)
    {
        using var next = assumed.Where(e => !e.After(statementLine)).GetEnumerator();
        bool more = next.MoveNext();
        foreach (var e in written)
        {
            for (; more && !e.After(next.Current.Line); more = next.MoveNext()) yield return next.Current;
            yield return e;
        }
        for (; more; more = next.MoveNext()) yield return next.Current;
    }

    /// <summary>Return a new state = the base events with a synthetic <c>EC-ALL OFF</c> floor spliced in at
    /// <paramref name="handlerLine"/>, the GR14 implicit disable that governs an exception-checking PERFORM's
    /// handler bodies (§2023:14.9.28.4 GR14): "An implicit PUSH ALL followed by TURN OFF ALL is assumed AT THE END OF
    /// imperative-statement-1. Immediately preceding the END PERFORM phrase, there is an implicit POP ALL …".
    /// imp-2/3/4 (WHEN / OTHER / COMMON) and imp-5 (FINALLY) all execute between those two points, so no exception
    /// checking is in effect inside them and §2023:14.6.13.1.1 applies, "if checking for an exception that occurs is
    /// not enabled, no exception condition is raised".
    /// <para>GR21 is not the governing rule here: it says only that an
    /// exception raised in imp-2..5 "will not cause transfer of control to any of these imperative-statements",
    /// re-entry, not the checking state. GR22 governs what survives AFTER the PERFORM. GR14 controls during.</para>
    /// <para><c>EcAll</c> matches every name in <c>NameMatches</c>/<c>Fold</c>, so the floor shadows every prior
    /// enable; real handler-local <c>&gt;&gt;TURN</c> directives are written AFTER it and therefore still win.</para></summary>
    public TurnState WithAllDisabledFrom(int handlerLine)
    {
        // Inclusive: a handler statement can start on the first WHEN's own line and must bind under the floor
        // (the same same-line rule as the GR14 enable, in the disabling direction).
        return new(_directives, new(new Ev(handlerLine, ExceptionCatalog.EcAll, null, On: false, WithLocation: false, Inclusive: true), _assumed));
    }

    /// <summary>The 1-based lines of every <c>&gt;&gt;TURN</c> directive that names one of <paramref name="ecNames"/>
    /// (matched on the canonical exception-name, ON or OFF alike): the FLAG-02 b EC-PROGRAM-EXCEPTIONS detector
    /// flags such a directive when its source element calls a function or invokes a method (§2023:7.3.14.4 GR4b). A
    /// directive naming several of the set contributes its line once per name; the caller de-duplicates.</summary>
    public IEnumerable<int> DirectiveLinesNaming(IReadOnlySet<string> ecNames)
        => _directives.Events.Where(e => ecNames.Contains(e.Ec)).Select(e => e.Line);

    /// <summary>The <c>&gt;&gt;TURN</c> directives in force for a source element whose first line is <paramref name="elementLine"/>, as
    /// the (exception-name, file, ON, WITH LOCATION) toggles written before it and not undone by a <c>&gt;&gt;POP</c>, in the order
    /// written: replayed in that order they leave exactly the checking state the fold (<c>Enabled</c>) answers at that line, whatever
    /// the hierarchy expansion makes of each name. A skeleton publishes this replay (<c>CompileState.DirectiveFolds</c>),
    /// so an expansion made elsewhere is bound under the checking it was written under.</summary>
    public IEnumerable<(string Ec, string? File, bool On, bool WithLocation)> DirectivesInForceAt(int elementLine) =>
        _directives.Events.Where(e => e.Line < elementLine && !e.RevokedFor(elementLine)).Select(e => (e.Ec, e.File, e.On, e.WithLocation));

    /// <summary>True when no event of this state enables anything: every query answers "disabled". It is no answer about the compilation
    /// group: an exception-checking PERFORM adds events to the state its imperative-statement-1 is bound under, and the group's state does not hold them.
    /// What the group can enable is asked of <c>GroupChecking</c>.</summary>
    public bool EnablesNothing => _directives.EnablesNothing && !Assumed.From(_assumed).Any(static a => a.Directive.On);

    /// <summary>The exception-names an enabling event of this state names, each once.</summary>
    internal IEnumerable<string> EnablingNames => _directives.Events.Concat(Assumed.From(_assumed).Select(static a => a.Directive)).Where(e => e.On).Select(e => e.Ec).Distinct(StringComparer.Ordinal);

    /// <summary>What checking can be enabled for at the statement starting on <paramref name="statementLine"/> (§2023:7.3.25.4 GR6, GR8). The state changes only at an
    /// event's line, so the answer is kept for each run of lines between two changes.</summary>
    public CheckingReach ReachAt(int statementLine)
    {
        if (EnablesNothing) return default;
        int at = Array.BinarySearch(_directives.ChangeLines, statementLine);
        int run = at >= 0 ? at + 1 : ~at;   // the changes made at or before the line
        var newest = Assumed.From(_assumed).FirstOrDefault(a => !a.Directive.After(statementLine));
        if (_reaches.TryGetValue((run, newest), out var known)) return known;
        return _reaches[(run, newest)] = GroupChecking.ReachOf(name => Enabled(name, null, statementLine),
            // What no level-3 row answers for: an event of a file or of an open mode, which governs the statements on such a file, and the EC-USER names, those
            // an event names and, by the name of their family, all the others.
            Enabled("EC-USER", null, statementLine)
            || Merged(_directives.Unlisted.InEffectAt(statementLine), Assumed.From(_assumed).Select(static a => a.Directive).Where(static e => e.On && IsUnlisted(e)), statementLine)
                .Any(e => IsOfAFile(e) || Enabled(e.Ec, null, statementLine)));
    }

    private static bool IsOfAFile(Ev e) => e.File is not null || e.Identified is not null || e.Modes != 0;

    private static bool IsUnlisted(Ev e) => IsOfAFile(e) || ExceptionCatalog.UnderLevel2(e.Ec, "EC-USER");

    private readonly Dictionary<(int Run, Assumed? Newest), CheckingReach> _reaches = [];

    /// <summary>Is checking for level-3 name <paramref name="level3"/> (for <paramref name="file"/>, when the
    /// name is EC-I-O-scoped) enabled at the statement starting on <paramref name="statementLine"/>? A name need not be listed anywhere: what governs it is found by
    /// the hierarchy above it. Asked for EC-USER itself, the answer is that of every EC-USER name no directive names.</summary>
    public bool Enabled(string level3, FileModel? file, int statementLine) =>
        Fold(level3, file, statementLine) is { On: true };

    /// <summary>The open modes for whose files checking for <paramref name="level3"/> is enabled at the statement starting on
    /// <paramref name="statementLine"/> though <see cref="Enabled"/> says no: the modes of the WHEN phrases of the exception-checking PERFORMs around the statement,
    /// back to the last directive that decides for <paramref name="file"/> (§2023:14.9.28.4 GR14). Zero when none does, and when checking is enabled whatever the
    /// mode. A mode two nested PERFORMs name has the LOCATION of the outer one: checking is enabled already where the inner one begins, so it assumes no directive.</summary>
    public EnabledModes EnabledInModes(string level3, FileModel? file, int statementLine)
    {
        var result = default(EnabledModes);
        foreach (var e in EventsNaming(level3, statementLine))
        {
            if (e.Modes != 0) result = new(result.Modes | e.Modes, e.WithLocation ? result.WithLocation | e.Modes : result.WithLocation & ~e.Modes);
            else if (e.AppliesTo(file)) return e.On ? default : result;
        }
        return result;
    }

    /// <summary>The activated element's half of an "ENABLED IN BOTH" gate: asked at its procedure division header.
    /// The parameter-conformance conditions §2023:14.9.4.4 GR3d (EC-PROGRAM-ARG-MISMATCH) and
    /// §2023:14.9.23.4 GR7c (EC-OO-UNIVERSAL) are set "if checking for it is enabled in both the activated program
    /// [method] and activating runtime element", and a TURN reaches the activated side through its header: §2023:7.3.25.4
    /// GR6 / GR8 enable or disable checking "for the procedure division statements and procedure division headers
    /// that follow in the compilation group". So the fold point is the header's line, not the Environment division
    /// line §2023:14.8.4.1 fixes for the EC-EXTERNAL conditions alone (a TURN between the DATA DIVISION and the header
    /// is not ignored), and not the METHOD-ID line. <paramref name="header"/> is the element's
    /// <c>procedureDivision</c>; <paramref name="absentLine"/> answers for an element that has none.</summary>
    public bool EnabledAtHeader(string level3, Antlr4.Runtime.ParserRuleContext? header, int absentLine) =>
        Enabled(level3, null, header?.Start.Line ?? absentLine);

    /// <summary>Did the event that enabled <paramref name="level3"/> at this statement carry WITH LOCATION
    /// (§2023:7.3.25.4 GR7, the EXCEPTION-LOCATION/-STATEMENT information capture)?</summary>
    public bool WithLocation(string level3, FileModel? file, int statementLine) =>
        Fold(level3, file, statementLine) is { On: true, WithLocation: true };

    /// <summary>The last event that governs <paramref name="level3"/> for <paramref name="file"/> at the statement starting on
    /// <paramref name="statementLine"/>. Events are in line order; GR5: a directive governs succeeding statements only. A synthetic
    /// Inclusive event (the GR14 implicit enable / handler floor) also governs a statement starting ON its own line (see the Ev remark).
    /// A POP-revoked event is skipped, and a file-scoped one applies only to that file (GR6/GR8).
    /// <para>The implicit TURN of a WHEN phrase is assumed only where checking is not enabled before it (§2023:14.9.28.4 GR14), so an event before it that
    /// enables the condition governs in its place.</para>
    /// <para>Every exception-name every statement can raise is asked here, so the events that name it are selected once
    /// (<see cref="Directives.Naming"/>) and read from the statement's line back to the first that governs. An event of open modes is
    /// <see cref="EnabledInModes"/>'s.</para></summary>
    private Ev? Fold(string level3, FileModel? file, int statementLine)
    {
        Ev? assumed = null;
        foreach (var e in EventsNaming(level3, statementLine))
        {
            if (e.Modes != 0 || !e.AppliesTo(file)) continue;
            if (e.AssumedWhereNotEnabled) assumed = e;      // of nested PERFORMs, the outermost: the inner ones find checking enabled
            else return e.On ? e : assumed ?? e;
        }
        return assumed;
    }

    /// <summary>The events in effect at the statement starting on <paramref name="statementLine"/> whose name covers <paramref name="level3"/>, the last written first. The assumed directives of a
    /// state do not change, so those that cover a name are kept.</summary>
    private IEnumerable<Ev> EventsNaming(string level3, int statementLine)
    {
        var written = _directives.Naming(level3).InEffectAt(statementLine);
        if (_assumed is null) return written;
        if (!_assumedNaming.TryGetValue(level3, out var assumed))
            _assumedNaming[level3] = assumed = [.. Assumed.From(_assumed).Select(static a => a.Directive).Where(e => _directives.NameMatches(e.Ec, level3))];
        return assumed.Length == 0 ? written : Merged(written, assumed, statementLine);
    }

    private readonly Dictionary<string, Ev[]> _assumedNaming = new(StringComparer.Ordinal);

    /// <summary>The §2023:7.3.25 checking state that governs the statement starting on <paramref name="statementLine"/>,
    /// as a run-time-queryable profile: the carrier for §2023:14.9.18.4 GR1b, whose enablement question is asked in
    /// the ACTIVATING runtime element about an exception-name a callee may not choose until run time
    /// (<c>GOBACK … RAISING LAST EXCEPTION</c>). It is the same event prefix <see cref="Fold"/> walks, so
    /// <c>profile.Enabled(n)</c> and <c>Enabled(n, null, statementLine)</c> agree for every level-3 <c>n</c>:
    /// asserted by <c>EcCheckingProfileDriftTests</c>.
    /// <para>The events of a file or of open modes are excluded, matching the <c>file: null</c> fold: an activating statement
    /// references no file, and §2023:7.3.25.4 GR6/GR8 scope a FILE-phrase directive to the statements that do.</para>
    /// </summary>
    public EcCheckingProfile ProfileAt(int statementLine)
    {
        // Only the last event naming a given exception-name can ever be a query's last match, so an earlier
        // one with the same name is dead weight in the emitted literal. Dropping it preserves the fold
        // exactly (the relative order of the surviving, differently-named events is untouched) and bounds
        // the literal by the count of distinct names the element mentions rather than by directive count.
        var newest = _directives.OfEachName.Select(named => (named.Events, At: named.Events.NewestAt(statementLine))).Where(static named => named.At >= 0)
            .Select(static named => named.Events.Events[named.At]);
        var assumed = Assumed.From(_assumed).Select(static a => a.Directive).Where(static e => e.Identified is null && e.Modes == 0);
        var last = Merged(newest.OrderByDescending(static e => e.Line), assumed, statementLine).DistinctBy(static e => e.Ec, CobolNames.Comparer)
            .Reverse().Select(static e => (e.Ec, e.On)).ToList();
        return last.Count == 0 ? EcCheckingProfile.None : EcCheckingProfile.FromEvents(last, _directives.DialectLevel);
    }
}
