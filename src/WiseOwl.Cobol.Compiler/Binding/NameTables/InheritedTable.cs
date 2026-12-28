// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections;
using System.Diagnostics.CodeAnalysis;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// The entries of one kind a configuration section makes in a source element, over those of the source element that contains it: "The entries explicitly or implicitly specified in the configuration section
/// of a source unit that contains other source units apply to each directly or indirectly contained source unit" (ISO §2023:12.3.4 GR1). A contained program has no configuration section of its own
/// (§2023:12.3.3 SR1), so it is a reference to the table of the element that has one, however many programs that element contains and however deep they stand. An element's own entry of a key hides the
/// container's, in its place: the entries in scope are the container's, in the order it has them, and then the element's own.
/// </summary>
internal sealed class InheritedTable<TKey, T> : IReadOnlyDictionary<TKey, T> where TKey : notnull
{
    private readonly Dictionary<TKey, T> _own = [];
    private InheritedTable<TKey, T>? _outer;   // the nearest containing element with an entry of its own, or the farthest
    private int _distance;                     // how many levels out it is

    /// <summary>The entries of <paramref name="container"/>, the element that directly contains this one, whose own are complete, apply to this one.</summary>
    public void InheritFrom(InheritedTable<TKey, T> container) =>
        (_outer, _distance) = container._own.Count == 0 && container._outer is { } farther ? (farther, container._distance + 1) : (container, 1);

    /// <summary>Whether this element has an entry of its own.</summary>
    public bool HasOwn => _own.Count != 0;

    /// <summary>Makes an entry of this element unless one of the key is in scope; whether it did.</summary>
    public bool TryAdd(TKey key, T value) => !ContainsKey(key) && _own.TryAdd(key, value);

    /// <summary>Makes an entry of this element unless it has one of the key itself; whether it did.</summary>
    public bool TryAddOwn(TKey key, T value) => _own.TryAdd(key, value);

    public T this[TKey key]
    {
        get => TryGetValue(key, out var value) ? value : throw new KeyNotFoundException();
        set => _own[key] = value;
    }

    public bool TryGetValue(TKey key, [MaybeNullWhen(false)] out T value)
    {
        for (var table = this; table is not null; table = table._outer)
            if (table._own.TryGetValue(key, out value)) return true;
        value = default;
        return false;
    }

    public bool ContainsKey(TKey key) => TryGetValue(key, out _);

    /// <summary>How many levels out the element whose entry of <paramref name="key"/> is in scope here stands: 0 for this element's own, -1 when none is in scope.</summary>
    public int DepthOf(TKey key)
    {
        int depth = 0;
        for (var table = this; table is not null; table = table._outer)
        {
            if (table._own.ContainsKey(key)) return depth;
            depth += table._distance;
        }
        return -1;
    }

    public int Count => _outer is null ? _own.Count : _outer.Count + _own.Keys.Count(key => !_outer.ContainsKey(key));

    public IEnumerator<KeyValuePair<TKey, T>> GetEnumerator()
    {
        if (_outer is not null)
            foreach (var entry in _outer)
                yield return _own.TryGetValue(entry.Key, out var own) ? KeyValuePair.Create(entry.Key, own) : entry;
        foreach (var entry in _own)
            if (_outer?.ContainsKey(entry.Key) != true) yield return entry;
    }

    IEnumerator IEnumerable.GetEnumerator() => GetEnumerator();
    public IEnumerable<TKey> Keys => this.Select(static entry => entry.Key);
    public IEnumerable<T> Values => this.Select(static entry => entry.Value);
}
