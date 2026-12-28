// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The members of a list that only grows, by name: a question costs the members of the name it asks for and not the list. Members added since the last
/// question are taken in at the next. A member <paramref name="nameOf"/> gives no name is in none of the answers; the members of a name stand in the order of the list.</summary>
public sealed class NameIndex<T>(IReadOnlyList<T> members, Func<T, string?> nameOf)
{
    private readonly Dictionary<string, List<T>> _named = new(CobolNames.Comparer);
    private int _taken;

    /// <summary>The members named <paramref name="name"/>.</summary>
    public IReadOnlyList<T> this[string name]
    {
        get
        {
            for (; _taken < members.Count; _taken++)
                if (nameOf(members[_taken]) is { } of)
                {
                    if (!_named.TryGetValue(of, out var same)) _named.Add(of, same = []);
                    same.Add(members[_taken]);
                }
            return _named.TryGetValue(name, out var found) ? found : [];
        }
    }
}
