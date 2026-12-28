// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The entries a REDEFINES clause's data-name-2 is looked for among: the clause's siblings, or for a level-01 or level-77 entry the
/// roots of its own section's records, in declaration order (§2023:13.18.44.3 SR2, SR10). A scope answers every clause in it, and an area can
/// be redefined any number of times, so an entry is found by its name and by its place and not by a walk.</summary>
internal sealed class RedefinitionScope
{
    private readonly IReadOnlyList<DataItem> _entries;
    private readonly Dictionary<DataItem, int> _places = new(ReferenceEqualityComparer.Instance);
    private readonly ILookup<string, int> _named;
    private int[]? _storage;   // for each place, the first place at or after it whose entry defines storage

    public RedefinitionScope(IReadOnlyList<DataItem> entries)
    {
        _entries = entries;
        for (int i = 0; i < entries.Count; i++) _places.TryAdd(entries[i], i);
        _named = Enumerable.Range(0, entries.Count).Where(i => entries[i].CobolName is not null).ToLookup(i => entries[i].CobolName!, CobolNames.Comparer);
    }

    /// <summary>Whether <paramref name="entry"/> stands in this scope.</summary>
    public bool Holds(DataItem entry) => _places.ContainsKey(entry);

    /// <summary>A record is redefined within its own section.</summary>
    public static bool Shares(DataItem redefiner, DataItem entry) => redefiner.Parent is not null || entry.Section == redefiner.Section;

    /// <summary>The entries named <paramref name="name"/> that precede <paramref name="redefiner"/>, in declaration order.</summary>
    public List<DataItem> PrecedingNamed(DataItem redefiner, string name)
    {
        int end = _places.TryGetValue(redefiner, out int place) ? place : _entries.Count;
        return [.. _named[name].TakeWhile(i => i < end).Select(i => _entries[i]).Where(entry => Shares(redefiner, entry))];
    }

    /// <summary>The first entry after <paramref name="target"/> and before <paramref name="item"/> that
    /// defines storage (§2023:13.18.44.3 SR10): an entry with no REDEFINES clause of its own that is not a based entry; null when the
    /// pair is adjacent or only such entries lie between them. Several redefinitions of one area are the clause's whole purpose
    /// (SR7), and a based entry is "a template that is dynamically associated with storage" (§2023:13.18.5.4 GR1), whether the BASED
    /// clause is its own or comes from its TYPE or SAME AS operand, so it defines no storage area. Asked once every clause of the scope is
    /// linked.</summary>
    public DataItem? FirstInterveningStorage(DataItem item, DataItem target)
    {
        if (!_places.TryGetValue(target, out int from) || !_places.TryGetValue(item, out int to)) return null;
        if (_storage is null)
        {
            _storage = new int[_entries.Count + 1];
            _storage[^1] = _entries.Count;
            for (int i = _entries.Count - 1; i >= 0; i--)
                _storage[i] = _entries[i] is { RedefinesTargetName: null, IsBased: false, IsCompilerTemp: false } ? i : _storage[i + 1];
        }
        for (int at = _storage[Math.Min(from + 1, _entries.Count)]; at < to; at = _storage[at + 1])
            if (Shares(item, _entries[at])) return _entries[at];
        return null;
    }
}
