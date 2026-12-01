// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>⛔ THE ISO §2023:8.4.2.2 CANDIDATE SET OF A QUALIFIABLE NAME REFERENCE — AND IT HAS NO INDEXER (kb/Work PB978;
/// generalized over the name class by kb/Work PB919). §2023:8.4.2.2.1 makes the number of survivors the whole answer
/// ("uniqueness shall be established through qualification for each user-defined name explicitly referenced";
/// §2023:8.4.2.2.3 SR1 — "uniqueness shall be established through a sequence of qualifiers that precludes any ambiguity
/// of reference"): one survivor resolves, and zero or several is a resolution failure. Every DATA DIVISION resolver
/// that returned a <c>List&lt;DataItem&gt;</c> invited its caller to read <c>[0]</c>, and three did — the report
/// binder's CONTROL / SOURCE / SUM lookup, the OCCURS DEPENDING ON fallback and the file-control key and ASSIGN
/// USING operands — so an ambiguous reference compiled clean and ran on whichever item was declared first. This type
/// is the fix the way <see cref="ReferenceResolver.ProbeResult"/> was PB221's: the set can be COUNTED and NARROWED,
/// and its one member read only when there is exactly one (<see cref="Single"/>). The first-declared member is
/// reachable only through <see cref="DataBinder.UniqueOrReportAmbiguous{T}"/>, the ONE ambiguity verdict, which
/// grants it solely under <c>--permissive</c> (the procedure division's disposition, kb/Work R33).
/// <para>⛔ ONE TYPE FOR EVERY NAME CLASS SR1 COVERS, NOT ONE PER CLASS. SR1 is written about "each non unique
/// user-defined name", so the data-name (<see cref="DataItem"/>) and index-name (<see cref="IndexDeclaration"/>)
/// sets are the same type over different members and meet the same verdict — kb/Work PB919 measured the cost of
/// the alternative: index-names had no candidate set at all, and two tables' <c>INDEXED BY IX</c> silently shared
/// one cell.</para></summary>
public readonly struct NameCandidates<T> where T : class
{
    private readonly List<T>? _items;
    private readonly int _reportEntries;
    private readonly int _conditionNames;
    private readonly int _dataItems;

    internal NameCandidates(List<T> items) => _items = items;

    /// <summary>The survivors, the REPORT SECTION entries and the condition-names beside them, and <paramref name="dataItems"/> ordinary
    /// DATA ITEMS of the same spelling that a set of ANOTHER name class counts: the report groups of a GENERATE, USE BEFORE REPORTING or
    /// UPON operand (kb/Work PB5775), whose homonym data item is one more declaration of the name and no member of the set
    /// (<see cref="DataItemCount"/>; kb/Work PB6302).</summary>
    private NameCandidates(List<T>? items, int reportEntries, int conditionNames, int dataItems)
    {
        _items = items;
        _reportEntries = reportEntries;
        _conditionNames = conditionNames;
        _dataItems = dataItems;
    }

    /// <summary>The survivors plus <paramref name="reportEntries"/> REPORT SECTION entries of the same spelling in the same source
    /// element: names §2023:8.4.2.2.3 SR1 counts with the ordinary ones, which <see cref="Count"/> counts and no member stands for
    /// (<see cref="ReportEntryCount"/>; kb/Work PB5775).</summary>
    internal NameCandidates(List<T> items, int reportEntries)
    {
        _items = items;
        _reportEntries = reportEntries;
    }

    /// <summary>The survivors, the REPORT SECTION entries beside them, and <paramref name="conditionNames"/> condition-names of the
    /// same spelling the qualifiers reach in the same source element where the edition puts condition-names in the data-names' disjoint
    /// set (§1985:IV.4.2.2.1.1's fourth set; kb/Work PB5972): names SRL2.1 counts with the data items, which no member stands for
    /// (<see cref="ConditionNameCount"/>).</summary>
    internal NameCandidates(List<T> items, int reportEntries, int conditionNames)
    {
        _items = items;
        _reportEntries = reportEntries;
        _conditionNames = conditionNames;
    }

    /// <summary>How many declarations survive the reference's qualification, the REPORT SECTION entries of the same spelling
    /// included: a report entry's data-name is a user-defined name like any other (§1985:IV.4.3.8.1 SRL2.1; §2023:8.4.2.2.3 SR1),
    /// so a data item that shares its name with one is not unique and the reference is the ambiguity.</summary>
    public int Count => (_items?.Count ?? 0) + _reportEntries + _conditionNames + _dataItems;

    /// <summary>How many survivors are ITEMS (<see cref="Count"/> less the report entries, which resolve to no <typeparamref name="T"/>).</summary>
    public int ItemCount => _items?.Count ?? 0;

    /// <summary>How many of <see cref="Count"/> are REPORT SECTION entries (kb/Work PB5775).</summary>
    public int ReportEntryCount => _reportEntries;

    /// <summary>How many of <see cref="Count"/> are condition-names of COBOL-85's shared disjoint set (kb/Work PB5972).</summary>
    public int ConditionNameCount => _conditionNames;

    /// <summary>How many of <see cref="Count"/> are ordinary data items a set of another name class counts (kb/Work PB6302).</summary>
    public int DataItemCount => _dataItems;

    /// <summary>These survivors with <paramref name="reportEntries"/> REPORT SECTION entries of the same spelling counted beside them, in
    /// place of any the set carried: the ordinary data items a sum counter shares its spelling with, and the counters themselves
    /// (<c>CounterResolver.SumCounterFamilyFor</c>; kb/Work PB3232, PB6302).</summary>
    internal NameCandidates<T> WithReportEntries(int reportEntries) => new(_items, reportEntries, _conditionNames, _dataItems);

    /// <summary>These survivors with <paramref name="dataItems"/> ordinary data items of the same spelling counted beside them: the
    /// homonyms of a report group (<c>ReportGroupResolution.Resolve</c>; kb/Work PB5775, PB6302).</summary>
    internal NameCandidates<T> WithDataItems(int dataItems) => new(_items, _reportEntries, _conditionNames, dataItems);

    /// <summary>The declaration the reference identifies — non-null only when exactly one survives.</summary>
    public T? Single => Count == 1 && ItemCount == 1 ? _items![0] : null;

    /// <summary>The survivors a clause's OWN rule narrows the set to (e.g. §2023:12.4.5.12.3 SR2's "a record of this
    /// file"); the result is counted like any other set.</summary>
    public NameCandidates<T> Where(Func<T, bool> predicate) =>
        new(_items is null ? [] : _items.Where(predicate).ToList());

    /// <summary>The containment depth of the nearest survivor's declaring source element (<paramref name="depthOf"/>,
    /// <see cref="ForestSlice.DeclaringDepth"/>'s measure), 0 when none survives: the tier ISO §2023:8.4.6.2.1 GR3 ranks the
    /// set in against a declaration of another name class (kb/Work PB4219).</summary>
    internal int NearestDepth(Func<T, int> depthOf) => _items is { Count: > 0 } items ? items.Min(depthOf) : 0;

    /// <summary>The first survivor, in declaration order, that satisfies <paramref name="predicate"/>, or null: for a position that
    /// picks among the candidates BY KIND (a dynamic-capacity table, a FUNCTION-POINTER), always over this narrowed set
    /// (<c>SymbolTable.TryResolveUnqualified</c>'s warning).</summary>
    internal T? FirstWhere(Func<T, bool> predicate) => _items?.Find(i => predicate(i));

    /// <summary>The one survivor that satisfies <paramref name="predicate"/>, or null when none or several do (the report
    /// entries, which no member stands for, are not counted).</summary>
    internal T? SingleWhere(Func<T, bool> predicate)
    {
        T? only = null;
        if (_items is null) return null;
        foreach (var i in _items)
        {
            if (!predicate(i)) continue;
            if (only is not null) return null;
            only = i;
        }
        return only;
    }

    /// <summary>Whether any survivor satisfies <paramref name="predicate"/>.</summary>
    internal bool Any(Func<T, bool> predicate) => _items is not null && _items.Exists(i => predicate(i));

    /// <summary>The survivors followed by <paramref name="more"/> — further declarations that COUNT for the
    /// uniqueness verdict (ISO §2023:8.4.2.2.1 SR4's lapsed type-declaration members); the existing survivors keep
    /// their places, so <see cref="FirstDeclaredForPermissive"/> is unchanged.</summary>
    internal NameCandidates<T> Including(IReadOnlyCollection<T> more) =>
        more.Count == 0 ? this : new([.. _items ?? [], .. more], _reportEntries, _conditionNames, _dataItems);

    /// <summary>The survivors followed by another set's — one count over declarations of different origin that the
    /// same reference can name (the record-key-names of several files, kb/Work PB1099 review R1-2).</summary>
    internal NameCandidates<T> Plus(NameCandidates<T> other) =>
        other.Count == 0 ? this : Count == 0 ? other : new([.. _items ?? [], .. other._items ?? []], _reportEntries + other._reportEntries,
            _conditionNames + other._conditionNames, _dataItems + other._dataItems);

    /// <summary>The survivors as another member type, in the same order — so a position whose format admits TWO
    /// name classes (data-name-1 or record-key-name-1) counts both in one set and meets the one verdict.</summary>
    internal NameCandidates<TOut> Select<TOut>(Func<T, TOut> map) where TOut : class =>
        new(_items is null ? [] : _items.ConvertAll(i => map(i)), _reportEntries, _conditionNames, _dataItems);

    /// <summary>The first-declared survivor — read ONLY by <see cref="DataBinder.UniqueOrReportAmbiguous{T}"/>'s
    /// <c>--permissive</c> arm (<c>DataNameResolutionDriftTests</c> holds every other reader out).</summary>
    internal T FirstDeclaredForPermissive => _items![0];
}
