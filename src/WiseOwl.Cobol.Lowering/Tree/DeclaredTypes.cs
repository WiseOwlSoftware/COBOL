// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections;
using System.Diagnostics.CodeAnalysis;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>The types a module declares, by their keys, as the code inside one of them names them (<see cref="ModuleTypeKeys"/>): a lookup resolves the name from
/// <paramref name="scope"/> among the <paramref name="keys"/>, and an enumeration gives every type by its key.</summary>
internal sealed class DeclaredTypes(IReadOnlyDictionary<string, TypeDecl> all, ModuleTypeKeys keys, string? scope) : IReadOnlyDictionary<string, TypeDecl>
{
    /// <summary>The same types as the code inside the type whose key is <paramref name="inner"/> names them.</summary>
    public DeclaredTypes In(string? inner) => new(all, keys, inner);

    /// <summary>The key of the type <paramref name="name"/> names here.</summary>
    public string KeyOf(string name) => keys.Resolve(name, scope);

    public bool ContainsKey(string key) => all.ContainsKey(KeyOf(key));

    public bool TryGetValue(string key, [MaybeNullWhen(false)] out TypeDecl value) => all.TryGetValue(KeyOf(key), out value);

    public TypeDecl this[string key] => all[KeyOf(key)];

    public IEnumerable<string> Keys => all.Keys;

    public IEnumerable<TypeDecl> Values => all.Values;

    public int Count => all.Count;

    public IEnumerator<KeyValuePair<string, TypeDecl>> GetEnumerator() => all.GetEnumerator();

    IEnumerator IEnumerable.GetEnumerator() => GetEnumerator();
}
