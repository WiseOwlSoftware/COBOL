// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>Whether a <see cref="DirectiveStackOp"/> saves (§2023:7.3.22 PUSH) or restores (§2023:7.3.20 POP).</summary>
public enum DirectiveStackKind { Push, Pop }

/// <summary>
/// One <c>&gt;&gt;PUSH</c> or <c>&gt;&gt;POP</c> directive (ISO §2023:7.3.22 / §2023:7.3.20), reduced to what the directive
/// state stack acts on: where it was written, which way it goes, and which directive's state it names, a
/// <c>constructs/</c> row id, or null for <c>ALL</c>.
/// </summary>
/// <param name="Line">1-based line in the frame of the stage that parsed it.</param>
/// <param name="Kind">PUSH or POP.</param>
/// <param name="Row">The named directive's registry row (§2023:7.3.20.2 / §2023:7.3.22.2 <c>directive-name</c>), or null
/// when <c>ALL</c> is specified. A row, never a spelling: <c>&gt;&gt;PUSH FLAG-02</c> names the FLAG-02 row and
/// nothing else.</param>
public readonly record struct DirectiveStackOp(int Line, DirectiveStackKind Kind, string? Row)
{
    /// <summary>For an implicit op (<see cref="ExceptionPerformDirectiveScope"/>) whose phrase the pass read in the wrong reference
    /// format: the 1-based physical line the phrase is written on, which need not be the one <see cref="Line"/> begins with. Null for
    /// every other op.</summary>
    public int? PhysicalLine { get; init; }

    /// <summary>Read a parsed directive line as a PUSH/POP op. False when the line is not a PUSH or POP, and also
    /// when its operand is malformed: <c>COBOL1911</c> has already said so at the one recognition point,
    /// and a malformed directive changes no state.</summary>
    public static bool TryParse(CompilerDirectiveLine directive, int line, out DirectiveStackOp op)
    {
        op = default;
        DirectiveStackKind kind;
        if (CobolKeywords.Same(directive.Word, "PUSH")) kind = DirectiveStackKind.Push;
        else if (CobolKeywords.Same(directive.Word, "POP")) kind = DirectiveStackKind.Pop;
        else return false;
        if (!CompilerDirectiveCatalog.TryOperandWord(directive.Word, directive.Operand, out string word)
            || word.Length == 0) return false;
        if (word == "ALL") { op = new DirectiveStackOp(line, kind, null); return true; }
        if (CompilerDirectiveCatalog.PushableRowOf(word) is not { } row) return false;
        op = new DirectiveStackOp(line, kind, row);
        return true;
    }

    /// <summary>Parse <paramref name="rawLine"/> as a PUSH/POP directive line (see the other overload).</summary>
    public static bool TryParse(string rawLine, int line, out DirectiveStackOp op)
    {
        op = default;
        return CompilerDirectiveLine.TryParse(rawLine, out var d) && TryParse(d, line, out op);
    }
}

/// <summary>
/// A holder of one directive's state that a PUSH saves and a POP restores: the only thing a stage writes to
/// take part in §2023:7.3.20 / §2023:7.3.22. The pairing of PUSH with POP, the ALL fan-out and the unsuccessful-POP rule
/// live in <see cref="DirectiveStateStack"/>, once; a carrier knows only how to snapshot and reinstate itself.
/// </summary>
public interface IDirectiveStateCarrier
{
    /// <summary>A snapshot of the state in effect now (§2023:7.3.22.4 GR1: "the state of the directive is saved";
    /// GR3: the directive's effects remain active, so saving changes nothing).</summary>
    object? Save();

    /// <summary>Reinstate <paramref name="saved"/> (§2023:7.3.20.4 GR1/GR3, "the state … shall be restored") from
    /// the POP directive on <paramref name="popLine"/> onward.</summary>
    void Restore(object? saved, int popLine);
}

/// <summary>
/// The compiler-directive state stack (ISO/IEC 1989:2023 §2023:7.3.20 POP, §2023:7.3.22 PUSH): one
/// mechanism for every directive whose state the standard lets a PUSH save, never per-directive save code.
///
/// <list type="bullet">
/// <item>§2023:7.3.22.4 GR1, "If directive-name is specified, the state of the directive is saved."</item>
/// <item>§2023:7.3.22.4 GR2, "If ALL is specified, the state of all of the directives other than EVALUATE, IF, PAGE,
/// POP, or PUSH are saved." The set is <see cref="CompilerDirectiveCatalog.PushableRows"/>, derived from the
/// registry, so a new directive is pushed by ALL because it exists.</item>
/// <item>§2023:7.3.20.4 GR1 / GR3, a POP restores the named directive's (or, for ALL, every directive's) state
/// "previously stored by a PUSH directive and … not removed by a POP directive". Each directive therefore has a
/// STACK of saved states, and a POP removes the most recent one.</item>
/// <item>§2023:7.3.20.4 GR2, a named POP with nothing stored "is unsuccessful"; <see cref="Apply"/> answers that, and the
/// stage that sees every PUSH and POP of the directive warns (<c>COBOL2297</c>, <see cref="ReportUnsuccessfulPop"/>): the
/// normalizer for the SOURCE FORMAT directive, whose PUSH and POP act in the false path of an IF or EVALUATE directive too
/// (§2023:7.2.1 step 1), and <see cref="DirectiveSiteProcessor"/> for every other.</item>
/// </list>
///
/// <para>The state itself lives where each directive is processed (the reference format in the normalizer, the
/// compilation variables in the conditional-compilation driver, the line-scoped toggles in the post-COPY stages)
/// and each of those stages runs its own instance of this class over the same PUSH/POP sequence, registering the
/// carriers it holds (<see cref="Carry"/>). Every instance keeps a stack for every pushable row, carried or not,
/// so the PUSH/POP pairing is identical in every stage whatever subset of the state that stage holds.
/// <see cref="DirectiveStateRegistry"/> says which stage carries which directive, and its drift test says that
/// every pushable directive is accounted for.</para>
/// </summary>
public sealed class DirectiveStateStack
{
    private readonly Dictionary<string, Stack<object?>> _saved = new(StringComparer.Ordinal);
    private readonly Dictionary<string, IDirectiveStateCarrier> _carriers = new(StringComparer.Ordinal);
    private readonly IReadOnlyList<DirectiveStackOp> _program;
    private int _next;

    /// <summary>A stack that is fed ops one at a time through <see cref="Apply"/>: the shape for a stage that
    /// meets the PUSH/POP lines itself, in encounter order.</summary>
    public DirectiveStateStack() : this([]) { }

    /// <summary>A stack that replays <paramref name="program"/> (the PUSH/POP ops of the final text, recorded by
    /// <see cref="DirectiveSiteProcessor"/> before it blanked their lines) as a line-scanning stage advances
    /// (<see cref="AdvanceTo"/>).</summary>
    public DirectiveStateStack(IReadOnlyList<DirectiveStackOp> program) => _program = program;

    /// <summary>Register the carrier of <paramref name="row"/>'s state in this stage. The row must be one
    /// <see cref="DirectiveStateRegistry"/> declares carried: a carrier the registry does not know about is a
    /// directive whose PUSH/POP behaviour no test covers.</summary>
    public DirectiveStateStack Carry(string row, IDirectiveStateCarrier carrier)
    {
        if (!DirectiveStateRegistry.IsCarried(row))
            throw new InvalidOperationException(
                $"directive row '{row}' is not declared carried in DirectiveStateRegistry");
        _carriers.Add(row, carrier);
        return this;
    }

    /// <summary>Apply one PUSH or POP. Returns false exactly when the op is a POP of a named directive whose state
    /// was never stored, or was already restored: §2023:7.3.20.4 GR2's unsuccessful POP. A POP ALL with nothing
    /// stored restores nothing and returns false too; GR2 speaks of directive-name only, so callers warn only for
    /// a named POP.</summary>
    public bool Apply(DirectiveStackOp op)
    {
        bool any = false;
        foreach (string row in op.Row is { } r ? [r] : CompilerDirectiveCatalog.PushableRows)
        {
            if (op.Kind == DirectiveStackKind.Push)
            {
                if (!_saved.TryGetValue(row, out var stack)) _saved[row] = stack = new Stack<object?>();
                stack.Push(_carriers.TryGetValue(row, out var carrier) ? carrier.Save() : null);
                any = true;
            }
            else if (_saved.TryGetValue(row, out var stack) && stack.Count > 0)
            {
                object? saved = stack.Pop();
                if (_carriers.TryGetValue(row, out var carrier)) carrier.Restore(saved, op.Line);
                any = true;
            }
        }
        return any;
    }

    /// <summary>The warning of an unsuccessful POP (§2023:7.3.20.4 GR2), COBOL2297. An edition that has no POP directive has no such
    /// rule: the line is refused there as a directive of a later edition (COBOL0900), and that is all there is to say of it.</summary>
    internal static void ReportUnsuccessfulPop(DiagnosticBag diagnostics, EditionInfo edition, string operand, SourceLocation at)
    {
        if (!ConstructRegistry.IsAvailable(edition, Constructs.PopDirective2023)) return;
        diagnostics.ReportWarning(DiagnosticCatalog.PopDirectiveUnsuccessful.Code,
            $">>POP {operand.ToUpperInvariant()} is unsuccessful: no state of that directive "
            + "was saved by a PUSH directive that an earlier POP has not already restored, so nothing "
            + "is restored (ISO §2023:7.3.20.4 GR2)", at, default);
    }

    /// <summary>How many states of <paramref name="row"/> a PUSH saved and no POP restored, and the last of them.</summary>
    public (int Count, object? Last) SavedOf(string row) =>
        _saved.TryGetValue(row, out var stack) && stack.TryPeek(out object? last) ? (stack.Count, last) : (0, null);

    /// <summary>Take the last <paramref name="restored"/> saved states of <paramref name="row"/> off and put
    /// <paramref name="saved"/> on, the oldest first, the state in effect untouched: what a text this instance does not read did to
    /// the stack, for a stage that reads each text with an instance of its own (<see cref="SavedFormatFlow"/>).</summary>
    public void Exchange(string row, int restored, IEnumerable<object?> saved)
    {
        if (!_saved.TryGetValue(row, out var stack)) _saved[row] = stack = new Stack<object?>();
        for (int i = 0; i < restored && stack.Count > 0; i++) stack.Pop();
        foreach (var state in saved) stack.Push(state);
    }

    /// <summary>Apply every op of the replayed program written on a line before <paramref name="line"/>: call it
    /// before acting on a directive at <paramref name="line"/>, so a PUSH saves the state its predecessors built
    /// and a POP restores before the next directive is read.</summary>
    public void AdvanceTo(int line)
    {
        while (_next < _program.Count && _program[_next].Line < line) Apply(_program[_next++]);
    }

    /// <summary>Apply the rest of the replayed program.</summary>
    public void AdvanceToEnd() => AdvanceTo(int.MaxValue);
}

/// <summary>
/// A carrier over a mutable value the stage snapshots by copy: the shape of a sequential stage's state (the
/// reference format, the compilation-variable table, the running flag options).
/// </summary>
public sealed class DirectiveValueCarrier<T>(Func<T> save, Action<T> restore) : IDirectiveStateCarrier
{
    /// <inheritdoc/>
    public object? Save() => save();

    /// <inheritdoc/>
    public void Restore(object? saved, int popLine) => restore((T)saved!);
}

/// <summary>
/// The line-scoped directive events one stage collects (raw, in line order, each tagged with the directive row it
/// belongs to) for every directive whose state is a fold over its events (TURN, DEFINE, PROPAGATE,
/// REF-MOD-ZERO-LENGTH, LEAP-SECOND and the flag directives). Collecting is all a stage does: the PUSH/POP history is applied by <see cref="ToTimeline"/>, which
/// replays the op program through the one <see cref="DirectiveStateStack"/> (<see cref="DirectiveTimeline{T}"/>).
/// </summary>
public sealed class DirectiveEventLog<T>
{
    private readonly List<DirectiveTimeline<T>.Entry> _entries = [];

    /// <summary>Record <paramref name="ev"/>, a directive of <paramref name="row"/> written on resultant line
    /// <paramref name="line"/>, in line order.</summary>
    public void Add(string row, int line, T ev) => _entries.Add(new(row, line, ev));

    /// <summary>The events with the PUSH/POP <paramref name="program"/> of the same text applied.</summary>
    public DirectiveTimeline<T> ToTimeline(IReadOnlyList<DirectiveStackOp> program) =>
        _entries.Count == 0 ? DirectiveTimeline<T>.Empty : DirectiveTimeline<T>.Replay([.. _entries], program);
}

/// <summary>
/// A directive's line-ordered events plus, per event, the line of the POP that revoked it (or
/// <see cref="int.MaxValue"/>): what the binder's compile-time directive states fold over. It is
/// the event list (<see cref="IReadOnlyList{T}"/>), so a consumer that only enumerates sees just the events; a fold asks
/// <see cref="InEffectAt"/> in addition to its own line test.
///
/// <para>For such a directive "the state" at a line is the fold of the events in effect there, so saving it is
/// remembering how many of the row's events were in effect, and restoring it is revoking every one recorded since:
/// an event is revoked at the POP line, and from that line on it is as though it had never been written, which is
/// exactly §2023:7.3.20.4 GR1's "the state … shall be restored". The events are never reordered or synthesized.</para>
///
/// <para>A timeline keeps its events and its op program, and its revocations are always a replay of the one
/// over the other through <see cref="DirectiveStateStack"/>, never patched. That is what lets a later phase add
/// the PUSH/POP ops only it can see (<see cref="WithStackOps"/>): §2023:14.9.28.4 GR14's implicit PUSH ALL / POP ALL
/// around an exception-checking PERFORM's handlers are placed by the parse tree, after every frontend stage has
/// run, and they pair with the explicit ops on the same stacks (the conditional-compilation
/// driver, which runs before any parse, receives the same ops by re-running).</para>
/// </summary>
public sealed class DirectiveTimeline<T> : IReadOnlyList<T>
{
    /// <summary>One collected event: its directive row, its resultant line, and the event.</summary>
    public readonly record struct Entry(string Row, int Line, T Event);

    private readonly IReadOnlyList<T> _events;
    private readonly IReadOnlyList<int>? _revokedAt;
    private readonly IReadOnlyList<Entry>? _entries;             // null for a hand-built list (Of)
    private readonly IReadOnlyList<DirectiveStackOp> _program;

    private DirectiveTimeline(IReadOnlyList<T> events, IReadOnlyList<int>? revokedAt, IReadOnlyList<Entry>? entries,
        IReadOnlyList<DirectiveStackOp> program)
    {
        _events = events;
        _revokedAt = revokedAt;
        _entries = entries;
        _program = program;
    }

    /// <summary>No events.</summary>
    public static readonly DirectiveTimeline<T> Empty = new([], null, [], []);

    /// <summary><paramref name="events"/> as a timeline: itself when it already is one, otherwise with no event
    /// ever revoked (a source with no PUSH/POP, or a hand-built test list).</summary>
    public static DirectiveTimeline<T> Of(IReadOnlyList<T>? events) =>
        events as DirectiveTimeline<T> ?? (events is null || events.Count == 0 ? Empty : new(events, null, null, []));

    /// <summary>Replay <paramref name="program"/> over <paramref name="entries"/> through one
    /// <see cref="DirectiveStateStack"/>, each row's events carried by its own carrier: a PUSH saves how many of
    /// the row's events are in effect, a POP revokes those recorded since, at the POP's line (§2023:7.3.22.4 GR1/GR2,
    /// §2023:7.3.20.4 GR1/GR3). Every op written before an event's line applies before it (the stages' own
    /// <c>AdvanceTo</c> discipline); the ops after the last event apply too.</summary>
    internal static DirectiveTimeline<T> Replay(IReadOnlyList<Entry> entries, IReadOnlyList<DirectiveStackOp> program)
    {
        var revokedAt = new int[entries.Count];
        Array.Fill(revokedAt, int.MaxValue);
        var stack = new DirectiveStateStack(program);
        var live = new Dictionary<string, List<int>>(StringComparer.Ordinal);
        foreach (var e in entries)
            if (!live.ContainsKey(e.Row))
            {
                var rowLive = live[e.Row] = [];
                stack.Carry(e.Row, new RowCarrier(rowLive, revokedAt));
            }
        for (int i = 0; i < entries.Count; i++)
        {
            stack.AdvanceTo(entries[i].Line);   // the PUSH/POP written before this event
            live[entries[i].Row].Add(i);
        }
        stack.AdvanceToEnd();
        var events = new T[entries.Count];
        for (int i = 0; i < entries.Count; i++) events[i] = entries[i].Event;
        return new(events, revokedAt, entries, program);
    }

    /// <summary>This timeline with <paramref name="ops"/> (PUSH/POP ops placed by a later phase) merged into its
    /// op program (line order; an op on the same line as another keeps the order given, which is source order for
    /// the ops of one phase) and the whole program replayed. Itself when there is nothing to add
    /// or no event to revoke.</summary>
    public DirectiveTimeline<T> WithStackOps(IReadOnlyList<DirectiveStackOp> ops)
    {
        if (ops.Count == 0 || _events.Count == 0) return this;
        if (_entries is null)
            throw new InvalidOperationException(
                "a hand-built DirectiveTimeline has no directive rows, so no PUSH/POP op can be replayed over it");
        return Replay(_entries, [.. _program.Concat(ops).OrderBy(op => op.Line)]);   // OrderBy is stable
    }

    /// <summary>The timelines of several sources as one of their joined text (<c>SourceJoin</c>): each source's events moved down by the
    /// lines before it, and every one of them revoked at the first line after it, because the state a source's directives set ends with
    /// the source. The PUSH and POP ops of each are already replayed into its events, so none can be replayed over the joined one.</summary>
    /// <param name="parts">Each source's timeline, the lines before the source and the first line after it.</param>
    /// <param name="moved">The event a number of lines further down.</param>
    internal static DirectiveTimeline<T> Join(IEnumerable<(DirectiveTimeline<T> Timeline, int Before, int End)> parts, Func<T, int, T> moved)
    {
        var events = new List<T>();
        var revokedAt = new List<int>();
        foreach (var (timeline, before, end) in parts)
            for (int i = 0; i < timeline.Count; i++)
            {
                events.Add(moved(timeline[i], before));
                revokedAt.Add(timeline.RevokedAt(i) is var own && own < end - before ? own + before : end);
            }
        return events.Count == 0 ? Empty : new(events, revokedAt, null, []);
    }

    /// <summary>Is event <paramref name="index"/> still in effect at a construct on <paramref name="siteLine"/>?
    /// False from the line of the POP that restored the state saved before it (§2023:7.3.20.4 GR1/GR3). An explicit
    /// directive occupies its own line, so no construct shares an explicit POP's line; §2023:14.9.28.4 GR14's implicit
    /// POP ALL is placed at the END-PERFORM line, which the statements after END-PERFORM share.</summary>
    public bool InEffectAt(int index, int siteLine) => _revokedAt is null || siteLine < _revokedAt[index];

    /// <summary>The line of the POP that revoked event <paramref name="index"/>, or <see cref="int.MaxValue"/>.</summary>
    public int RevokedAt(int index) => _revokedAt?[index] ?? int.MaxValue;

    /// <summary>The fold of a single-valued ON/OFF directive at a construct on <paramref name="siteLine"/>: the most
    /// recent event written strictly before the site (a directive occupies its own line and applies to the text that
    /// follows it, the <c>&gt;&gt;TURN</c> GR5 discipline) and still in effect there (<see cref="InEffectAt"/>, a
    /// POP-revoked event is gone). False when no such event exists: the directive is unspecified at the site, and
    /// each caller applies its own default. The REF-MOD-ZERO-LENGTH and PROPAGATE states are this fold,
    /// so neither re-spells the line test or the revocation test. <paramref name="lineOf"/> is an event's line, the same function
    /// at every question. <paramref name="where"/> passes over the events that changed nothing; the events of one instance of a
    /// multi-instance directive are a timeline of their own (<see cref="By"/>).</summary>
    public bool TryLastInEffectBefore(int siteLine, Func<T, int> lineOf, out T ev, Func<T, bool>? where = null)
    {
        _inEffect ??= new EventsInEffect(_events.Count, k => lineOf(_events[k]) + 1, RevokedAt);
        for (int k = _inEffect.At(siteLine); k >= 0; k = _inEffect.Below(k))
            if (InEffectAt(k, siteLine) && (where is null || where(_events[k]))) { ev = _events[k]; return true; }
        ev = default!;
        return false;
    }

    private EventsInEffect? _inEffect;

    /// <summary>The events of this timeline that have a key, as one timeline for each key: the events of one instance of a directive that has
    /// several (a compilation variable's name, a flagging option), so that a question about one passes none of the others.</summary>
    public Dictionary<TKey, DirectiveTimeline<T>> By<TKey>(Func<T, IEnumerable<TKey>> keysOf, IEqualityComparer<TKey>? comparer = null) where TKey : notnull
    {
        var indices = new Dictionary<TKey, List<int>>(comparer);
        for (int k = 0; k < _events.Count; k++)
            foreach (var key in keysOf(_events[k]))
            {
                if (!indices.TryGetValue(key, out var of)) indices[key] = of = [];
                of.Add(k);
            }
        var by = new Dictionary<TKey, DirectiveTimeline<T>>(indices.Count, comparer);
        foreach (var (key, of) in indices)
            by[key] = new([.. of.Select(k => _events[k])], _revokedAt is null ? null : [.. of.Select(RevokedAt)], null, []);
        return by;
    }

    /// <inheritdoc/>
    public T this[int index] => _events[index];

    /// <inheritdoc/>
    public int Count => _events.Count;

    /// <inheritdoc/>
    public IEnumerator<T> GetEnumerator() => _events.GetEnumerator();

    System.Collections.IEnumerator System.Collections.IEnumerable.GetEnumerator() => GetEnumerator();

    /// <summary>The carrier of one row's events: its state is how many of them are live.</summary>
    private sealed class RowCarrier(List<int> live, int[] revokedAt) : IDirectiveStateCarrier
    {
        public object? Save() => live.Count;

        public void Restore(object? saved, int popLine)
        {
            int keep = (int)saved!;
            for (int k = keep; k < live.Count; k++) revokedAt[live[k]] = popLine;
            live.RemoveRange(keep, live.Count - keep);
        }
    }
}
