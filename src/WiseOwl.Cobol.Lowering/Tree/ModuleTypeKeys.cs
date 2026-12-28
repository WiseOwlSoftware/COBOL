// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The one key a declared type is found by, and the one rule a name of the tree finds it by. A declared type's key is its
/// qualified name, <c>Outer.Inner</c>. A <see cref="ModuleType"/> is read as C# reads a type name (ECMA-334 clause 7.8): from the innermost enclosing type outward, then at the module's top
/// level. So the record struct a data description declares for a group (<c>_T_&lt;uid&gt;</c>, <c>RecordStructEmitter</c>) is named by its simple name wherever it is in scope, a contained
/// program's class included, and each copy of a superclass's definitions (<c>ClassUnitEmitter.EmitCopy</c>) declares the structs of that class again and finds its own.
/// The checker (<c>DeclaredTypes</c>) and the IL emitter (<c>IlReferences.Enter</c>) read both from here.
/// <para>A name is looked for once in each type: programs contained in one another nest their classes as deep as themselves, and every one names types of the ones round it.</para>
/// </summary>
public sealed class ModuleTypeKeys
{
    /// <summary>A declared type: its key, the type it is nested in and the types nested in it, by name.</summary>
    private sealed class Declared(string key, Declared? outer)
    {
        public string Key => key;
        public Declared? Outer => outer;
        public Dictionary<string, Declared> Nested { get; } = new(StringComparer.Ordinal);
    }

    private readonly Dictionary<string, Declared> _types = new(StringComparer.Ordinal);
    private readonly HashSet<string> _nestedNames = new(StringComparer.Ordinal);
    private readonly Dictionary<(Declared Scope, string Name), string?> _found = [];

    /// <summary>Declares <paramref name="type"/> inside the type whose key is <paramref name="outerKey"/> (null at the module's top level) and returns its key.</summary>
    public string Declare(TypeDecl type, string? outerKey)
    {
        var outer = outerKey is null ? null : _types[outerKey];
        string key = outer is null ? type.Name : outer.Key + "." + type.Name;
        var declared = new Declared(key, outer);
        _found.Clear();
        if (_types.TryAdd(key, declared) && outer is not null)
        {
            outer.Nested.Add(type.Name, declared);
            _nestedNames.Add(type.Name);
        }
        return key;
    }

    /// <summary>The key of the type <paramref name="name"/> names inside the type whose key is <paramref name="scope"/> (null outside every type);
    /// <paramref name="name"/> itself when no enclosing type declares it.</summary>
    public string Resolve(string name, string? scope)
    {
        if (scope is null || !_nestedNames.Contains(name[(name.LastIndexOf('.') + 1)..]) || !_types.TryGetValue(scope, out var innermost)) return name;
        string? key = null;
        var at = innermost;
        if (name.IndexOf('.', StringComparison.Ordinal) is > 0 and var dot)
        {
            // Only a type that has the first name in it can have the qualified one.
            if (_found.TryGetValue((innermost, name), out key)) return key ?? name;
            var outermost = name.AsSpan(0, dot);
            for (; at is not null && key is null; at = at.Outer)
                if (at.Nested.GetAlternateLookup<ReadOnlySpan<char>>().ContainsKey(outermost)) key = Within(at, name);
            _found.Add((innermost, name), key);
            return key ?? name;
        }
        while (at is not null && !_found.TryGetValue((at, name), out key) && (key = Within(at, name)) is null) at = at.Outer;
        for (var passed = innermost; passed is not null && _found.TryAdd((passed, name), key) && !ReferenceEquals(passed, at); passed = passed.Outer) { }
        return key ?? name;
    }

    /// <summary>The key of the type nested in <paramref name="scope"/> that <paramref name="name"/> names, a qualified name one type at a time, or null.</summary>
    private static string? Within(Declared scope, string name)
    {
        if (scope.Nested.TryGetValue(name, out var simple)) return simple.Key;
        Declared? at = scope;
        foreach (string part in name.Split('.'))
            if (!at.Nested.TryGetValue(part, out at)) return null;
        return at.Key;
    }

    /// <summary>The key of the type the type whose key is <paramref name="key"/> is nested in, or null for a type of the module's top level.</summary>
    public string? Enclosing(string key) => _types[key].Outer?.Key;
}
