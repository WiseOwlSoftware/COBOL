// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The declarations one source element can name, of one name class, by word: its own, and those of the GLOBAL records of the programs that contain it (§2023:8.4.6.2.1 GR1), which
/// <paramref name="inherited"/> answers for a word, the nearest container's first (null while no container is known, and then the word is asked again). They join when the word is first looked up, so an element that names few of many global names holds few.
/// <paramref name="insert"/> places a declaration in the list of its word (the nearest declaring element's first), and so the list is the same whether the element's own declaration or the
/// look-up comes first.</summary>
internal sealed class ElementNames<T>(Func<CobolName, IEnumerable<T>?> inherited, Action<List<T>, T> insert)
{
    private readonly Dictionary<CobolName, List<T>> _byName = [];

    /// <summary>The words whose inherited declarations have joined.</summary>
    private readonly HashSet<CobolName> _joined = [];

    /// <summary>Records a declaration of <paramref name="name"/>.</summary>
    internal void Add(CobolName name, T declaration)
    {
        if (!_byName.TryGetValue(name, out var list)) _byName[name] = list = [];
        insert(list, declaration);
    }

    /// <summary>The declarations of <paramref name="name"/>, or null when there is none.</summary>
    internal List<T>? Of(CobolName name)
    {
        if (!_joined.Contains(name) && inherited(name) is { } declarations)
        {
            _joined.Add(name);
            foreach (var declaration in declarations) Add(name, declaration);
        }
        return _byName.GetValueOrDefault(name);
    }

    /// <summary>The words this element declares, in the order each was first declared, with their declarations; one that has been looked up holds the inherited declarations too, and the caller
    /// tells them apart by the element that declares them.</summary>
    internal IReadOnlyList<KeyValuePair<CobolName, List<T>>> Declared() => [.. _byName];
}
