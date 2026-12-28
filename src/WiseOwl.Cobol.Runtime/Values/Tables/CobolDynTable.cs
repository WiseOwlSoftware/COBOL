// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Values.Tables;

/// <summary>
/// A dynamic-capacity table (ISO/IEC 1989:2023 §2023:13.18.38 Format 4 / §2023:8.5.1.9). Out-of-line
/// growable storage for a COBOL <c>OCCURS DYNAMIC</c> table: a backing array plus a current-capacity counter (=
/// the table's <b>current capacity</b>, the number of occurrences allocated now, §2023:8.5.1.9.1). The CAPACITY register
/// is a view over <see cref="Capacity"/>. One seed makes every occurrence, those the table opens with and those a statement
/// creates (<see cref="GrowTo"/>). Element access returns <c>ref T</c> so a subscripted write goes through the
/// single ref every <c>Place.Write</c> relies on; <c>T</c> is the element value type (a record struct) or string.
/// </summary>
[GeneratedCodeCallable]
public sealed class CobolDynTable<T>
{
    private T[] _store;
    private int _count;                 // current capacity (§2023:8.5.1.9.1)
    private int _searching;             // >0 while a SEARCH of this table is in progress (EC-FLOW-SEARCH guard)
    private T _scratch = default!;      // the benign out-of-range slot (COBOL-85 / checking-off policy)
    private readonly Func<int, T> _seedAt;   // occurrence-indexed seed (1-based); a Format 2 (table) VALUE varies by occurrence
    private readonly bool _initialized;         // INITIALIZED is written: §2023:8.5.1.9.5 defines a created element (CreatedAs)
    private readonly int _min;
    private readonly int? _expected;    // TO integer-5: the expected capacity (nonfatal to exceed)

    /// <summary>The implementor maximum occurrence count (§2023:8.5.1.9.1, resource-bounded). A growth request past it
    /// raises EC-BOUND-TABLE-LIMIT (fatal) with the current capacity left unchanged.</summary>
    public const int MaxOccurrences = 0x3FFF_FFFF;   // ~Array.MaxLength headroom

    /// <param name="seed">Produces one occurrence, whether the table opens with it or a statement creates it (§2023:8.5.1.9.3): with
    /// the INITIALIZED phrase the element as INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT leaves it (§2023:8.5.1.9.5,
    /// §2023:14.6.2.3.2 GRL2.6), without it the element's initial state.</param>
    /// <param name="min">FROM integer-4, the minimum / initial current capacity (§2023:13.18.38.4 GR16); the table opens
    /// at this capacity, seeded.</param>
    /// <param name="expected">TO integer-5, the expected capacity (§2023:13.18.38.4 GR17), or null if unbounded.</param>
    /// <param name="initialized">Whether the INITIALIZED phrase is written: the content of an occurrence a statement creates is defined
    /// only then (<see cref="CreatedAs(Func{T, CobolVarGroup})"/>).</param>
    [GeneratedCodeCallable]
    public CobolDynTable(Func<T> seed, int min, int? expected, bool initialized)
        : this((Func<int, T>)(_ => seed()), min, expected, initialized, min) { }

    /// <summary>The Format 2 (table) VALUE overload (ISO §2023:13.18.63.2/GR12-GR16): a per-occurrence seed (1-based)
    /// and an explicit initial current capacity (<paramref name="initialCapacity"/>, the GR16 value, ≥ the FROM
    /// minimum). Every occurrence takes its keyed VALUE literal; one outside the VALUE's range yields the element default.</summary>
    /// <param name="seedAt">Gives the initial content of the occurrence with the given number, from 1.</param>
    /// <param name="min">The minimum capacity, the integer of the FROM phrase; below zero counts as 0.</param>
    /// <param name="expected">The expected capacity, the integer of the TO phrase, or null without the phrase.</param>
    /// <param name="initialized">Whether the INITIALIZED phrase is written.</param>
    /// <param name="initialCapacity">The number of occurrences the table starts with; the minimum capacity when that is
    /// greater.</param>
    [GeneratedCodeCallable]
    public CobolDynTable(Func<int, T> seedAt, int min, int? expected, bool initialized, int initialCapacity)
    {
        _seedAt = seedAt;
        _initialized = initialized;
        _min = min < 0 ? 0 : min;
        _expected = expected;
        int open = Math.Max(_min, initialCapacity < 0 ? 0 : initialCapacity);
        _store = new T[Math.Max(open, 4)];
        _count = 0;
        GrowTo(open);   // initial current capacity = FROM (§2023:8.5.1.9.1) raised to the VALUE's §2023:13.18.63.4 GR16 capacity
    }

    /// <summary>The current capacity: the number of occurrences allocated now (§2023:8.5.1.9.1). The source-level
    /// CAPACITY register reads this; SEARCH/PERFORM VARYING bound to it.</summary>
    [GeneratedCodeCallable]
    public long Capacity
    {
        get
        {
            Follow();
            return _count;
        }
    }

    /// <summary>The occurrences that exist now (1..current capacity) as one span over the store, for an operation
    /// that ranges over the whole current table in place: the Format-2 table SORT (ISO §2023:14.9.40.4 GR20, whose
    /// "number of occurrences … determined by the rules in the OCCURS clause" is the current capacity for a
    /// dynamic-capacity table, §2023:8.5.1.9.1). Never past the capacity: the store's spare slots are
    /// not occurrences.</summary>
    [GeneratedCodeCallable]
    public Span<T> CurrentOccurrences
    {
        get
        {
            Follow();
            return _store.AsSpan(0, _count);
        }
    }

    // ── A table of a formal parameter over storage of its argument ─────

    private TableStorage<T>? _storage;

    /// <summary>The table lies over storage of an argument (<see cref="LayOver"/>).</summary>
    internal bool HasStorage => _storage is not null;

    /// <summary>Make the occurrences of this table, as the formal's description creates it, those of <paramref name="storage"/>.</summary>
    internal void LayOver(TableStorage<T> storage)
    {
        _storage = storage;
        _count = 0;
        if (storage.Occurs is not { } occurs) return;
        int open = Math.Max(occurs, _min);
        if (open > _store.Length) _store = Enlarged(_store, open);
        for (int i = 0; i < open; i++) _store[i] = storage.Over(i + 1, _seedAt(i + 1), created: i >= occurs);
        _count = open;
    }

    /// <summary>The argument's dynamic-capacity table whose occurrences these are, or null: this table has a capacity of its own.</summary>
    private CobolDynTable<T>? Shared(bool receiving) => _storage is { Occurs: null } storage ? storage.Table(receiving) : null;

    /// <summary>Before a reference: have the occurrences the argument's table has now, which another name of it may have changed.</summary>
    private void Follow()
    {
        if (_storage is null || Shared(receiving: false) is not { } shared) return;
        int count = (int)shared.Capacity;
        if (count > _store.Length) _store = Enlarged(_store, count);
        for (int i = _count; i < count; i++) _store[i] = _storage.Over(i + 1, _seedAt(i + 1), created: false);
        if (count < _count) Array.Clear(_store, count, _count - count);
        _count = count;
    }

    /// <summary>The element occurrence <paramref name="occurrence"/> would be created as; the default value when the table is not INITIALIZED, whose
    /// created contents are undefined (§2023:8.5.1.9.5). For a table over an argument's it is what that one would create, which this one shows.</summary>
    internal T? CreatedOccurrence(int occurrence) =>
        _storage is { Occurs: null } storage ? storage.Over(occurrence, _seedAt(occurrence), created: false)
        : _initialized ? _seedAt(occurrence) : default;

    /// <summary>Have <paramref name="count"/> occurrences, each created anew. False when there are not the resources for them.</summary>
    private bool Reopen(int count)
    {
        if (Shared(receiving: true) is { } shared)
        {
            if (!shared.Reopen(count)) return false;
            _count = 0;
            Follow();
            return true;
        }
        int before = _count;
        _storage?.Deleted(_store.AsSpan(Math.Min(count, before), Math.Max(0, before - count)), count + 1);
        _count = 0;
        GrowTo(count);
        if (_count == count) return true;
        _count = before;
        return false;
    }

    /// <summary>A sending element reference (§2023:8.5.1.9.2): a 1-based occurrence in 1..current-capacity, "the result
    /// of the operation is the same as for a fixed-capacity table whose number of occurrences is the current
    /// capacity of the table", so an occurrence outside it is §2023:8.4.2.3.4 GR2's out-of-range subscript and sets
    /// EC-BOUND-SUBSCRIPT exactly as <see cref="CobolTable.At{T}(T[], Occurrence)"/> does. With checking off the reference continues
    /// benignly through a fresh scratch slot, the same policy. The subscript is an <see cref="Occurrence"/>,
    /// as <see cref="CobolTable.At{T}(T[], Occurrence)"/>'s is: the detail names the value the program holds even when it
    /// left <c>long</c>'s range.</summary>
    /// <param name="occurrence">The occurrence number, from 1.</param>
    [GeneratedCodeCallable]
    public ref T RefSending(Occurrence occurrence)
    {
        Follow();
        long occ = occurrence.Value;
        if (CobolTable.Permissible(occ, _count)) return ref _store[(int)(occ - 1)];
        CobolTable.SubscriptOutOfRange(occurrence, _count, range: "the current capacity", clause: "§2023:8.5.1.9.2");
        return ref OutOfRange(occ);
    }

    /// <summary>The checking-off continuation of this table's out-of-range reference, reached only after
    /// <see cref="CobolTable.SubscriptOutOfRange"/> returned (or after a growth the table declined): a scratch cell
    /// freshly seeded as the occurrence's seed composes it, and a store into it is discarded.</summary>
    private ref T OutOfRange(long occ)
    {
        _scratch = _seedAt((int)occ);
        return ref _scratch;
    }

    /// <summary>A receiving element reference (§2023:8.5.1.9.3): an occurrence &gt; the current capacity grows the table to
    /// it, seeding any skipped intermediate occurrences. An occurrence &lt; 1 is not a growth case (§2023:8.4.2.3.4 GR2's
    /// "not a positive integer") so it sets EC-BOUND-SUBSCRIPT, as the fixed-table accessor does,
    /// and with checking off continues through the benign scratch slot. An implicit growth
    /// past the expected capacity (TO integer-5) raises the nonfatal EC-BOUND-OVERFLOW through
    /// <see cref="RaiseImplicitOverflow"/> (the one §2023:8.5.1.9.6 GR1 raise every implicit capacity change shares) and
    /// the growth proceeds regardless, a declarative's RESUME AT NEXT STATEMENT included. Every
    /// detail text names the subscript's value as the program holds it, even past <c>long</c> (<see cref="Occurrence"/>).</summary>
    /// <param name="occurrence">The occurrence number, from 1.</param>
    [GeneratedCodeCallable]
    public ref T RefReceiving(Occurrence occurrence)
    {
        long occ = occurrence.Value;
        if (!CobolTable.Permissible(occ, long.MaxValue))
        {
            CobolTable.SubscriptOutOfRange(occurrence, highest: null);
            return ref OutOfRange(occ);
        }
        if (_storage is not null)
        {
            // an occurrence that is the formal's own lies in one of the argument's all the same, which the reference creates
            if (occ > _storage.Occurs) _storage.Create();
            Follow();
            if (occ > _count && Shared(receiving: true) is { } shared)
            {
                shared.RefReceiving(occurrence);
                Follow();
                if (occ > _count) return ref OutOfRange(occ);
            }
        }
        if (occ > _count)
        {
            // The growth diagnostics take the requested capacity as an Int128; a subscript that saturated is named by
            // its exact text instead (null for every other, so the common growth builds no string).
            string? shown = occurrence.IsSaturated ? occurrence.ToString() : null;
            RaiseImplicitOverflow(occ, "implicit growth", shown);
            // `occ`, not `(int)occ`: narrowed, a receiving reference to occurrence 5 000 000 000 would wrap to
            // 705 032 704 and silently grow the table to it instead of raising GR30's EC-BOUND-TABLE-LIMIT;
            // the `long` widens to GrowTo's Int128 parameter.
            GrowTo(occ, shown);
            // GrowTo may decline (GR30 leaves the capacity unchanged when checking is off), so the
            // occurrence it was asked for can still not exist. Falling through to `_store[occ-1]` here would be
            // an IndexOutOfRangeException: a raw .NET failure on user source, from the one path where a benign
            // scratch slot is exactly what the model already provides for an unreachable occurrence.
            if (occ > _count) return ref OutOfRange(occ);
        }
        return ref _store[(int)(occ - 1)];
    }

    /// <summary>The one §2023:8.5.1.9.6 GR1 raise for an implicit capacity change, "The nonfatal EC-BOUND-OVERFLOW
    /// exception condition shall exist when a dynamic-capacity table has an expected capacity and an operation
    /// causes this expected capacity to be exceeded. If the change in capacity was implicit and the expected
    /// capacity had already been exceeded before the operation, no exception shall exist." Every capacity change
    /// that is not a SET Format 14 (§2023:8.5.1.9.4 makes the SET the only explicit one) is implicit: a receiving
    /// subscript past the current capacity (§2023:8.5.1.9.3, <see cref="RefReceiving"/>) and the recreation of a
    /// receiving table by a variable-length group transfer (§2023:14.6.9.2, <see cref="FromCurrentImage(string, int, string, Func{T, string, T})"/>). Both come
    /// here, so neither can raise the explicit SET's EC-BOUND-SET instead or forget the
    /// already-exceeded exemption.
    /// <para>Called before the change, like its explicit twin in <see cref="SetCapacity"/>: a declarative that
    /// completes normally, or one that executes RESUME AT NEXT STATEMENT, returns here and the change is made,
    /// §2023:8.5.1.9.6 GR1) names that continuation for exactly this condition ("the operation shall be allowed to
    /// continue, thus exceeding the receiving table's specified expected capacity"), which is why
    /// the raise of <see cref="CheckedCondition.BoundOverflow"/> does not unwind on the NEXT STATEMENT resume.
    /// A RESUME AT procedure-name still transfers control out of the statement.</para></summary>
    private void RaiseImplicitOverflow(Int128 newCapacity, string operation, string? shown = null)
    {
        if (_expected is { } exp && newCapacity > exp && _count <= exp)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.BoundOverflow,
                $"OCCURS DYNAMIC {operation} to {shown ?? newCapacity.ToString()} exceeds the expected capacity {exp} (ISO §2023:8.5.1.9.6 GR1)");
    }

    /// <summary>Raise the current capacity to <paramref name="newCount"/>, seeding new occurrences [old..new)
    /// (§2023:8.5.1.9.5). A request the table cannot reach (past <see cref="MaxOccurrences"/>, or past what the
    /// runtime's resources can hold) raises EC-BOUND-TABLE-LIMIT (fatal) with the capacity unchanged
    /// (<see cref="TableLimit"/>). This is the pure grow primitive: EC-BOUND-OVERFLOW on an implicit change
    /// (§2023:8.5.1.9.6 GR1) is raised by <see cref="RaiseImplicitOverflow"/> before calling here; EC-BOUND-SET on an
    /// explicit SET past the expected capacity (§2023:14.9.39.4 GR30's second arm) is raised by
    /// <see cref="SetCapacity"/> before the capacity changes, as this one is.</summary>
    /// <remarks><paramref name="newCount"/> is <see cref="Int128"/>, and that is the point:
    /// the implementor-maximum test is written once, here, and it has to see the request before any narrowing.
    /// The explicit-SET path must not hand this an <c>(int)</c> cast of a <c>long</c>: a capacity request of
    /// 5 000 000 000 would wrap to 705 032 704 (a small VALID capacity, silently allocated) instead of raising.</remarks>
    private void GrowTo(Int128 newCount, string? shown = null)
    {
        if (newCount <= _count) return;
        if (newCount > MaxOccurrences) { TableLimit(shown ?? newCount.ToString(), $"the implementor maximum ({MaxOccurrences})"); return; }
        int target = (int)newCount;   // ≤ MaxOccurrences by the test above
        var before = _store;
        try
        {
            if (target > _store.Length) _store = Enlarged(_store, target);
            for (int i = _count; i < target; i++)
                _store[i] = _storage is null ? _seedAt(i + 1) : _storage.Over(i + 1, _seedAt(i + 1), created: true);
        }
        catch (OutOfMemoryException)
        {
            // The maximum capacity is also limited by "current resource availability". §2023:8.5.1.9.1 SR3:
            // "The actual limit for the current capacity imposed by the implementor and by current resource
            // availability is referred to as the maximum capacity", and §2023:8.5.1.9.6 GR2 makes the attempt to pass
            // it "based on the resources available at runtime" the fatal EC-BOUND-TABLE-LIMIT, never a .NET
            // OutOfMemoryException killing the process. The larger array, if one was allocated, is dropped and
            // the table keeps its old storage and capacity (the slots seeded above the count are invisible).
            _store = before;
            TableLimit(shown ?? newCount.ToString(), "the resources available at runtime");
            return;
        }
        _count = target;
    }

    /// <summary>§2023:8.5.1.9.6 GR2 / §2023:14.9.39.4 GR30: the fatal EC-BOUND-TABLE-LIMIT with the capacity unchanged. GR30
    /// states the outcome outright ("the EC-BOUND-TABLE-LIMIT exception condition is set to exist and the capacity
    /// of the table is unchanged"), so with checking off this returns and the table keeps its capacity, rather
    /// than an unconditional throw that would abort the run unit; with checking on it throws the fatal
    /// condition for the statement's EC dispatch.</summary>
    private static void TableLimit(string requested, string limit) =>
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.BoundTableLimit,
            $"OCCURS DYNAMIC growth to {requested} exceeds {limit} — ISO §2023:8.5.1.9.6 GR2");

    /// <summary>A store at least <paramref name="target"/> long holding <paramref name="store"/>'s occurrences,
    /// doubled for amortized growth, and when the doubled size cannot be allocated, exactly
    /// <paramref name="target"/>: a request the runtime can hold is never refused for the headroom this
    /// implementation would have liked (§2023:8.5.1.9.6 GR2 is about the capacity requested, not the array's slack).
    /// Throws <see cref="OutOfMemoryException"/> only when even the exact size cannot be had.</summary>
    private static T[] Enlarged(T[] store, int target)
    {
        int cap = store.Length < 4 ? 4 : store.Length;
        while (cap < target) cap = cap >= MaxOccurrences / 2 ? MaxOccurrences : cap * 2;
        var grown = store;
        try { Array.Resize(ref grown, cap); }
        catch (OutOfMemoryException) when (cap > target) { grown = store; Array.Resize(ref grown, target); }
        return grown;
    }

    /// <summary>SET Format 14 <c>… TO n</c> (§2023:14.9.39.4 GR29): set the current capacity to n (raise OR lower), clamped
    /// to ≥ the minimum. Lowering frees the highest occurrences. Illegal during a SEARCH of this same table
    /// (EC-FLOW-SEARCH, GR31). Growth beyond the implementor max raises EC-BOUND-TABLE-LIMIT (capacity unchanged).</summary>
    /// <param name="n">The capacity to set, zero or more.</param>
    [GeneratedCodeCallable]
    public void SetCapacity(Int128 n)
    {
        if (Shared(receiving: true) is { } shared)
        {
            shared.SetCapacity(n);
            return;
        }
        if (_searching > 0)
        {
            // §2023:14.9.39.4 GR31 states the outcome outright ("the EC-FLOW-SEARCH exception condition is set to
            // exist AND THE SET STATEMENT IS NOT EXECUTED") so with checking off this returns having done
            // nothing, rather than an unconditional throw that would abort the run unit.
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.FlowSearch,
                "SET of a dynamic-capacity table's capacity during a SEARCH of that same table "
                + "(ISO §2023:14.9.39.4 GR31)");
            return;   // GR31: the SET statement is not executed
        }
        // The new capacity arrives and travels as Int128. GR30 computes it from
        // arithmetic-expression-4 ("the new capacity is obtained by adding … to the current capacity" for UP BY,
        // subtracting for DOWN BY) so the UP/DOWN twins below form `_count ± n` wider than the carrier: in the
        // `long` it could overflow before this call was even made. The implementor-maximum test that GR30 states
        // next is not repeated here: it is written once, in GrowTo, which the IMPLICIT-growth path needs too. A
        // new capacity above the maximum can never be clamped to the minimum (min ≤ max), so reaching GrowTo
        // through the growth arm below applies GR30's two tests in their stated order anyway.
        // GR30's second arm: "… the EC-BOUND-TABLE-LIMIT exception condition is set to exist and
        // the capacity of the table is unchanged; otherwise, if an expected maximum capacity is specified for the
        // table and the new capacity of the table exceeds that expected maximum capacity, the EC-BOUND-SET
        // exception condition is set to exist." "Otherwise" is the request NOT above the implementor maximum
        // (GrowTo raises the first arm for that one). Unlike implicit growth's EC-BOUND-OVERFLOW (§2023:8.5.1.9.6 GR1,
        // first crossing only), nothing here exempts a table already past its expected capacity: every explicit
        // SET whose new capacity exceeds it raises, a TO / UP BY / DOWN BY that leaves it above as much as one
        // that takes it there. The rule does not make the capacity unchanged (contrast its first arm), so the
        // change is made. Order: the same shape as the implicit twin in RefReceiving, and §2023:8.5.1.9.6's model
        // of an exceeded expected capacity ("the operation shall be allowed to continue"): the condition is
        // raised first and the change follows. With checking off, a declarative that completes normally
        // (§2023:14.6.13.1.4 GR3) or one that executes RESUME AT NEXT STATEMENT, the change is made; RESUME AT
        // procedure-name abandons it with the rest of the statement. Nonfatal (Table 13): it records the status only while checking is enabled.
        if (n <= MaxOccurrences && _expected is { } exp && n > exp)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.BoundSet,
                $"SET of an OCCURS DYNAMIC capacity to {n} exceeds the expected capacity {exp} (ISO §2023:14.9.39.4 GR30)");
        if (n > _count) { GrowTo(n); return; }               // grow: n > _count ≥ _min, so no clamp can apply
        // GR30's minimum clamp ("If the new capacity of the table is less than the minimum capacity defined in
        // the corresponding OCCURS clause, the new capacity of the table shall be the minimum capacity") over a
        // shrink, where n < _count ≤ MaxOccurrences makes the narrowing exact.
        if (n < _count)
        {
            // §2023:8.5.1.9.4: "the appropriate number of higher occurrences is deleted and any resources they were
            // using are freed": the slots are cleared so the deleted occurrences hold no references; the array
            // itself is kept, as that clause's NOTE permits.
            int kept = n < _min ? _min : (int)n;
            if (kept < _count) { _storage?.Deleted(_store.AsSpan(kept, _count - kept), kept + 1); Array.Clear(_store, kept, _count - kept); _count = kept; }
        }
    }

    /// <summary>SET Format 14 <c>… UP BY n</c> (§2023:14.9.39.4 GR30b): raise the current capacity by n.</summary>
    /// <param name="n">The number of occurrences to add or to take away.</param>
    [GeneratedCodeCallable]
    public void CapacityUpBy(long n) => SetCapacity((Int128)Capacity + n);

    /// <summary>SET Format 14 <c>… DOWN BY n</c> (§2023:14.9.39.4 GR30c): lower the current capacity by n.</summary>
    /// <param name="n">The number of occurrences to add or to take away.</param>
    [GeneratedCodeCallable]
    public void CapacityDownBy(long n) => SetCapacity((Int128)Capacity - n);

    /// <summary>This table with no occurrence, the form it has in an empty record (<see cref="IOccurrenceRecord.FormEmpty"/>):
    /// a read selects the value a new occurrence has, and the group that holds it has no character of it.</summary>
    [GeneratedCodeCallable]
    public CobolDynTable<T> WithoutOccurrences()
    {
        _count = 0;
        return this;
    }

    /// <summary>A detached copy of the table: the same description (its FROM minimum, its TO expected
    /// capacity, its seeds and its INITIALIZED recipe) at the same current capacity, each occurrence copied by
    /// <paramref name="copyElement"/>, so no store through the copy reaches this table. It is the dynamic-capacity table
    /// component of a detached area (<see cref="StorageCell.CopyArea(long, int, int, int)"/>: ISO §2023:14.2.3 GR9's record "as if
    /// this record does not occupy the same storage area as the argument") and of a RETURNING delivery into the receiver's
    /// area. No SEARCH of the copy is in progress.</summary>
    /// <param name="copyElement">Gives a copy of an element that shares no storage with it.</param>
    public CobolDynTable<T> CopyOf(Func<T, T> copyElement)
    {
        Follow();
        var copy = (CobolDynTable<T>)MemberwiseClone();
        copy._storage = null;
        copy._store = new T[_store.Length];
        for (int i = 0; i < _count; i++) copy._store[i] = copyElement(_store[i]);
        copy._searching = 0;
        copy._scratch = default!;
        return copy;
    }

    /// <summary>A NEW table of this description recreated from <paramref name="parts"/> (<see cref="Recreate{TPart}"/>,
    /// ISO §2023:14.6.9.2), leaving this one unchanged: the dynamic-capacity table member of a strongly-typed group's leaf
    /// vector stored into a record struct, whose store builds a new value rather than mutating the
    /// storage it was read from.</summary>
    /// <param name="parts">The content of each occurrence, the first one first.</param>
    /// <param name="blank">The content that fills an occurrence with spaces.</param>
    /// <param name="store">Stores one content into an element and gives the element back.</param>
    [GeneratedCodeCallable]
    public CobolDynTable<T> Recreated<TPart>(IReadOnlyList<TPart> parts, TPart blank, Func<T, TPart, T> store)
    {
        var copy = CopyOf(static e => e);
        copy.Recreate(parts, blank, store);
        return copy;
    }

    /// <summary>The table's current-extent character image: every occurrence up to the current capacity,
    /// rendered by <paramref name="imageOf"/> and concatenated in occurrence order (the
    /// §2023:14.9.11.4 GR7 documented DISPLAY format for a variable-length group renders each dynamic-capacity
    /// table "at its current capacity", the same extent §2023:15.50.4 RV7c counts for FUNCTION LENGTH).</summary>
    /// <param name="imageOf">Gives the characters of an element.</param>
    [GeneratedCodeCallable]
    public string CurrentImage(Func<T, string> imageOf)
    {
        Follow();
        var sb = new System.Text.StringBuilder();
        for (int i = 0; i < _count; i++) sb.Append(imageOf(_store[i]));
        return sb.ToString();
    }

    /// <summary>Each occurrence up to the current capacity, mapped by <paramref name="map"/>, in occurrence order: the
    /// occurrence carriers of a table whose elements are variable-length groups (ISO §2023:14.6.9.2 moves it
    /// "Correspondingly numbered elements … according to the rules of the MOVE statement", so each occurrence travels as
    /// its own §2023:8.5.1.12 carrier).</summary>
    /// <param name="map">Gives what an element becomes in the result.</param>
    [GeneratedCodeCallable]
    public TOut[] CurrentOccurrencesAs<TOut>(Func<T, TOut> map)
    {
        Follow();
        var outp = new TOut[_count];
        for (int i = 0; i < _count; i++) outp[i] = map(_store[i]);
        return outp;
    }

    /// <summary><see cref="CurrentOccurrencesAs{TOut}"/> with the state the mapping needs handed to it, so the emitted mapping is a static lambda that captures nothing (a record
    /// struct's <c>AsVarImage</c> passes its <see cref="VarImageMode"/>).</summary>
    /// <param name="state">The value given to every call of <paramref name="map"/>.</param>
    /// <param name="map">Gives what an element becomes in the result.</param>
    [GeneratedCodeCallable]
    public TOut[] CurrentOccurrencesAs<TState, TOut>(TState state, Func<T, TState, TOut> map)
    {
        Follow();
        var outp = new TOut[_count];
        for (int i = 0; i < _count; i++) outp[i] = map(_store[i], state);
        return outp;
    }

    /// <summary>The element a statement creates at a 1-based occurrence number (§2023:8.5.1.9.3) as the carrier
    /// <paramref name="carrierOf"/> makes of it, when §2023:8.5.1.9.5 defines that element (the table writes INITIALIZED, whose
    /// recipe is the seed <see cref="RefReceiving"/> grows with), else null: "Otherwise, the content of any unreferenced
    /// locations in the new table element and the content of the other new occurrences are undefined". It is what a
    /// variable-length group carrier of this table's storage states as its creation (<see cref="VarComponent.Created"/>),
    /// so a BY REFERENCE formal whose FIXED table reaches past the current capacity sees and creates the
    /// occurrences this table would. Null without the phrase is not an economy: the formal then sees those occurrences
    /// as the MOVE's space fill, and the write-back recognises a store there by any image but spaces, so a store of the
    /// element's value (a numeric zero) still raises the capacity to its subscript, which a view of the initial state
    /// could not tell from no store at all (<c>VarGroupConversion.OverlaidTable</c>'s determination). A table whose elements are variable-length groups maps each to its own carrier.</summary>
    /// <param name="carrierOf">Gives the content of an element.</param>
    [GeneratedCodeCallable]
    public Func<int, CobolVarGroup>? CreatedAs(Func<T, CobolVarGroup> carrierOf) =>
        _initialized ? occurrence => carrierOf(_seedAt(occurrence)) : null;

    /// <summary><see cref="CreatedAs(Func{T, CobolVarGroup})"/> with the state the carrier needs handed to it (a static lambda that captures nothing).</summary>
    /// <param name="state">The value given to every call of <paramref name="carrierOf"/>.</param>
    /// <param name="carrierOf">Gives the content of an element.</param>
    [GeneratedCodeCallable]
    public Func<int, CobolVarGroup>? CreatedAs<TState>(TState state, Func<T, TState, CobolVarGroup> carrierOf) =>
        _initialized ? occurrence => carrierOf(_seedAt(occurrence), state) : null;

    /// <summary><see cref="CreatedAs(Func{T, CobolVarGroup})"/> for a table of fixed-length elements, each rendered by
    /// <paramref name="imageOf"/> (the lambda <see cref="CurrentImage"/> concatenates) and carried as its image.</summary>
    /// <param name="imageOf">Gives the characters of an element.</param>
    [GeneratedCodeCallable]
    public Func<int, CobolVarGroup>? CreatedAs(Func<T, string> imageOf) =>
        _initialized ? occurrence => CobolVarGroup.OfImage(imageOf(_seedAt(occurrence))) : null;

    /// <summary>The write half of <see cref="CurrentImage"/>: distribute a carried current-extent image back
    /// into the table. The capacity becomes the number of whole
    /// <paramref name="elementWidth"/>-wide occurrences the content holds (raised to the FROM minimum by
    /// space-filled elements), which is sound only because
    /// §2023:8.5.1.12.3 admits corresponding tables at an activation boundary only "when the byte length of their
    /// elements is equal": the bind-time compatibility check is what makes this division meaningful.
    /// <paramref name="store"/> distributes one occurrence's image into a freshly seeded element, so a group
    /// element keeps whatever storage its initializer allocated. <paramref name="blank"/> is the image of a space-filled
    /// element; a national element's is national spaces.</summary>
    /// <remarks>This is §2023:14.6.9.2's recreation, not a SET. "The operation recreates or overwrites
    /// the receiving table with a copy of the sending table, after freeing, if applicable, all the resources
    /// previously occupied by the receiving table", and then "If the receiving table is a dynamic-capacity table
    /// specifying a minimum capacity that is higher than its current capacity, further elements are created and
    /// filled with spaces until the current capacity of the table is equal to its minimum capacity" (§2023:14.6.9.4's
    /// fill: each element space-filled). This does not route through <see cref="SetCapacity"/>, the explicit SET
    /// Format 14 primitive, which is wrong three ways: its minimum clamp keeps the receiver's stale occurrences
    /// between the sender's count and the minimum instead of creating space-filled ones; it raises the SET's
    /// EC-BOUND-SET, whose checking only a SET statement enables, so the implicit change's EC-BOUND-OVERFLOW
    /// (§2023:8.5.1.9.6 GR1) is never reported; and it applies the SET's no-exemption rule where §2023:8.5.1.9.6 GR1 exempts
    /// an implicit change to a table already past its expected capacity. The new table is built whole and swapped
    /// in, so a table that cannot be recreated (EC-BOUND-TABLE-LIMIT, <see cref="TableLimit"/>) is left exactly as
    /// it was.</remarks>
    internal void FromCurrentImage(string content, int elementWidth, string blank, Func<T, string, T> store) =>
        Recreate(CobolVarGroup.Occurrences(content, elementWidth), blank, store);

    /// <summary>§2023:14.6.9.2's recreation, over whatever one occurrence travels as: the table becomes
    /// <paramref name="parts"/>.Count occurrences, each a freshly seeded element <paramref name="store"/> distributes one
    /// part into, raised to the FROM minimum by elements filled from <paramref name="blank"/> ("further elements are
    /// created and filled with spaces"). <see cref="FromCurrentImage(string, int, string, Func{T, string, T})"/> recreates from an occurrence image; a table whose
    /// elements are variable-length groups recreates from each occurrence's own §2023:8.5.1.12 carrier, because "Correspondingly
    /// numbered elements are moved according to the rules of the MOVE statement": a group MOVE per element. See
    /// <see cref="FromCurrentImage(string, int, string, Func{T, string, T})"/>'s remarks for why this is a recreation and not a SET.</summary>
    /// <param name="parts">The content of each occurrence, the first one first.</param>
    /// <param name="blank">The content that fills an occurrence with spaces.</param>
    /// <param name="store">Stores one content into an element and gives the element back.</param>
    [GeneratedCodeCallable]
    public void Recreate<TPart>(IReadOnlyList<TPart> parts, TPart blank, Func<T, TPart, T> store)
    {
        RaiseImplicitOverflow(Math.Max(parts.Count, _min), "recreation by a variable-length group transfer");
        Reform(parts, blank, store);
    }

    /// <summary><see cref="Recreate{TPart}"/> for a store that is no change of the capacity by a statement, such as the occurrences a copy brings
    /// back: §2023:8.5.1.9.6 GR1's EC-BOUND-OVERFLOW does not apply.</summary>
    internal void Reform<TPart>(IReadOnlyList<TPart> parts, TPart blank, Func<T, TPart, T> store)
    {
        int target = Math.Max(parts.Count, _min);   // §2023:14.6.9.2: the minimum-capacity fill
        if (target > MaxOccurrences) { TableLimit(target.ToString(), $"the implementor maximum ({MaxOccurrences})"); return; }
        if (_storage is not null)
        {
            if (!Reopen(target)) return;
            for (int i = 0; i < target; i++) _store[i] = store(_store[i], i < parts.Count ? parts[i] : blank);
            return;
        }
        T[] fresh;
        try
        {
            fresh = new T[Math.Max(target, 4)];
            for (int i = 0; i < target; i++)
                fresh[i] = store(_seedAt(i + 1), i < parts.Count ? parts[i] : blank);
        }
        catch (OutOfMemoryException)
        {
            TableLimit(target.ToString(), "the resources available at runtime");   // §2023:8.5.1.9.6 GR2: the table is unchanged
            return;
        }
        _store = fresh;
        _count = target;
    }

    /// <summary>ISO §2023:14.6.9.4, Space filling a dynamic table: "If a dynamic table is subordinate
    /// to a variable-length group that is to be space filled as part of the execution of a MOVE statement, the
    /// current capacity of the dynamic table is unaffected, and each element of the dynamic table is
    /// space-filled." It is §2023:14.9.25.4 GR9b step 2 (the receiving group's excess part) so it is deliberately
    /// NOT <see cref="FromCurrentImage(string, int, string, Func{T, string, T})"/> with an empty content: that one recreates the table at capacity zero,
    /// which is §2023:14.6.9.2's rule for a sender that really did carry an empty table. The two cases arrive as the
    /// same zero-length string and are told apart by <c>CobolVarGroup.HasDyn</c>.
    /// <para>A numeric element holds those spaces because the compiler stores it as its character image, a
    /// <c>CobolDynTable&lt;string&gt;</c> whose <paramref name="store"/> passes the image through;
    /// a native carrier would decode them to zero.</para>
    /// <para><paramref name="blank"/> is a space-filled occurrence in the form <paramref name="store"/> distributes: an
    /// image of spaces, or, for a table whose elements are variable-length groups, the empty carrier,
    /// which §2023:14.9.25.4 GR9b's own steps space-fill (a dynamic-length item at length zero, a nested table §2023:14.6.9.4 again,
    /// everything else spaces).</para></summary>
    /// <param name="blank">The content that fills an occurrence with spaces.</param>
    /// <param name="store">Stores one content into an element and gives the element back.</param>
    public void SpaceFillElements<TPart>(TPart blank, Func<T, TPart, T> store)
    {
        for (int i = 0; i < _count; i++) _store[i] = store(_seedAt(i + 1), blank);
    }

    /// <summary>Mark the start of a SEARCH of this table (a SET Format 14 on it while active raises EC-FLOW-SEARCH,
    /// §2023:14.9.39.4 GR31). Nestable (re-entrant SEARCH).</summary>
    [GeneratedCodeCallable]
    public void EnterSearch()
    {
        if (Shared(receiving: false) is { } shared) shared.EnterSearch();
        else _searching++;
    }

    /// <inheritdoc cref="EnterSearch"/>
    [GeneratedCodeCallable]
    public void ExitSearch()
    {
        if (Shared(receiving: false) is { } shared) shared.ExitSearch();
        else if (_searching > 0) _searching--;
    }
}
