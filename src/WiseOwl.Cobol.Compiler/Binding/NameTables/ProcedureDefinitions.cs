// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>⛔ THE procedure-name declaration map: a name → definition map that REMEMBERS THAT A NAME WAS DECLARED MORE THAN ONCE
/// (kb/Work PB466). A bare <c>Dictionary.TryAdd</c> keeps the first and discards the rest, so it cannot even represent the
/// question §2023:8.4.2.2.1 makes the whole of resolution ("uniqueness shall be established through qualification for each
/// user-defined name explicitly referenced", excused by rule 1, "No other name has the identical spelling", or for a paragraph
/// by rule 6, "the section containing the reference also contains the named paragraph"). The first declaration lives in
/// <see cref="_first"/>; a repeated spelling also lands in <see cref="_duplicated"/>, which is empty for every well-formed source
/// unit, so the ordinary path costs one probe and <see cref="Definitions"/> allocates nothing until a program collides.</summary>
/// <typeparam name="T">What a declaration denotes: a <see cref="ParagraphDefinition"/> for a paragraph, a <see cref="SectionInfo"/>
/// for a section; each is its entry's symbol.</typeparam>
internal sealed class ProcedureDefinitions<T> where T : class
{
    private readonly Dictionary<CobolName, T> _first = [];

    /// <summary>Every definition of a spelling declared more than once, in declaration order, the first included.</summary>
    private readonly Dictionary<CobolName, List<T>> _duplicated = [];

    /// <summary>Records one declaration. A repeat is KEPT: the first stays the one <see cref="TryResolve"/> answers.</summary>
    public void Declare(CobolName name, T definition)
    {
        if (_first.TryAdd(name, definition)) return;
        if (!_duplicated.TryGetValue(name, out var all)) _duplicated[name] = all = [_first[name]];
        all.Add(definition);
    }

    /// <summary>The FIRST declaration of <paramref name="name"/>; says nothing about uniqueness (ask <see cref="IsDuplicated"/>).</summary>
    public bool TryResolve(CobolName name, out T definition) => _first.TryGetValue(name, out definition!);

    /// <summary>Whether this scope declares <paramref name="name"/> more than once (§2023:8.4.2.2.1 SR1 is then false for it).</summary>
    public bool IsDuplicated(CobolName name) => _duplicated.Count != 0 && _duplicated.ContainsKey(name);

    /// <summary>How many times this scope declares <paramref name="name"/>: rule 1's candidate count is a SUM over the scopes a
    /// reference reaches (paragraphs and sections).</summary>
    public int CountOf(CobolName name) =>
        _duplicated.TryGetValue(name, out var all) ? all.Count : _first.ContainsKey(name) ? 1 : 0;

    /// <summary>Every definition of <paramref name="name"/>, in declaration order.</summary>
    public IReadOnlyList<T> Definitions(CobolName name) =>
        _duplicated.TryGetValue(name, out var all) ? all
        : _first.TryGetValue(name, out var one) ? [one]
        : [];
}
