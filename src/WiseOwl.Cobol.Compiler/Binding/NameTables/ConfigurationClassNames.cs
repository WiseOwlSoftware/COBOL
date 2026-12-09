// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// ⛔ ONE TABLE OF NAMES A CONFIGURATION SECTION DECLARES, WHOSE EVERY REFERENCE IS A §2023:8.3.2.2 USE (kb/Work PB3153;
/// docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, slice 4"), one class's of the nine <see cref="ConfigurationNames"/> holds. The types of user-defined word ISO §2023:8.4.6.1
/// lists as "<i>declared within a configuration section</i>" (alphabet-name, class-name, a SPECIAL-NAMES condition-name,
/// dynamic-length-structure-name, locale-name, mnemonic-name, ordering-name, symbolic-character) "<i>may be referenced only by
/// statements and entries either in that source element that contains a configuration section or in any source element
/// contained within that source element</i>", so a contained program, and a class's OBJECT or FACTORY half, resolves names
/// no declaration of its own announced (§2023:12.3.4 GR1 hands them down; <see cref="SymbolTable.InheritConfigurationNames"/>).
/// §2023:8.3.2.2 says "<i>Within a source element, a given user-defined word may be used as only one type of user-defined
/// word</i>", so a reference <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>
/// resolves with <c>report: true</c> is recorded in the census of the element it is written in
/// (<see cref="UserWordDeclarations.RecordConfigurationNameUse"/>), and a probe (<c>report: false</c>) records nothing.
/// </summary>
internal sealed class ConfigurationClassNames<T> where T : notnull
{
    private readonly Dictionary<CobolName, NameDeclaration<T>> _entries = [];

    /// <summary>The containment distance of each name <see cref="InheritFrom"/> took from a containing element, still
    /// unredeclared here: 1 for the direct container's own declaration, one more per level it came down. A name absent here
    /// but in <see cref="_entries"/> is this source element's OWN declaration (§2023:8.4.6.1).</summary>
    private readonly Dictionary<CobolName, int> _inherited = [];

    public int Count => _entries.Count;

    /// <summary>The declared names as written, in declaration order (a diagnostic's "declared:" list).</summary>
    public IEnumerable<string> Names => _entries.Keys.Select(static k => k.Word);

    /// <summary>The inherited names with their containment distances: the tier a same-spelled name declared in a NEARER
    /// source element hides them at (§2023:8.4.6.2.1 GR3).</summary>
    public IEnumerable<KeyValuePair<string, int>> InheritedDepths =>
        _inherited.Select(static p => KeyValuePair.Create(p.Key.Word, p.Value));

    /// <summary>Declare a name; false (the first declaration kept) when it is already declared.</summary>
    public bool TryAdd(CobolName name, NameDeclaration<T> value) => _entries.TryAdd(name, value);

    /// <summary>Declare a name, replacing an INHERITED entry of the same name.</summary>
    public void Set(CobolName name, NameDeclaration<T> value)
    {
        _entries[name] = value;
        _inherited.Remove(name);
    }

    public bool Declares(CobolName name) => _entries.ContainsKey(name);

    public T? Of(CobolName name) => _entries.TryGetValue(name, out var declared) ? declared.Value : default;

    /// <summary>The declaration of <paramref name="name"/> (its entry's symbol), or null.</summary>
    public NameDeclaration<T>? DeclarationOf(CobolName name) => _entries.GetValueOrDefault(name);

    /// <summary>-1 when the name is not declared, 0 when THIS source element declares it, n when only the n-th containing
    /// element did (§2023:8.4.6.2.1 GR3).</summary>
    public int ContainmentDepth(CobolName name) => !_entries.ContainsKey(name) ? -1 : _inherited.GetValueOrDefault(name);

    /// <summary>Take every entry of a CONTAINING element's table this one does not declare (§2023:12.3.4 GR1), each one level
    /// farther out than the container had it.</summary>
    public void InheritFrom(ConfigurationClassNames<T> container)
    {
        foreach (var (k, v) in container._entries)
            if (_entries.TryAdd(k, v))
                _inherited[k] = container._inherited.GetValueOrDefault(k) + 1;
    }
}
