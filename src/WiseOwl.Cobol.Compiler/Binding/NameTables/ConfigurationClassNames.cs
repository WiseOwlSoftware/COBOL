// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// One table of names a configuration section declares, whose every reference is a §2023:8.3.2.2 use:
/// the table of one class of those <see cref="ConfigurationNames"/> holds. The types of user-defined word ISO §2023:8.4.6.1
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
    private readonly InheritedTable<CobolName, NameDeclaration<T>> _entries = new();

    public int Count => _entries.Count;

    /// <summary>The declared names as written, in declaration order (a diagnostic's "declared:" list).</summary>
    public IEnumerable<string> Names => _entries.Keys.Select(static k => k.Word);

    /// <summary>Declare a name; false (the first declaration kept) when it is already declared.</summary>
    public bool TryAdd(CobolName name, NameDeclaration<T> value) => _entries.TryAdd(name, value);

    /// <summary>Declare a name, hiding an inherited entry of the same name.</summary>
    public void Set(CobolName name, NameDeclaration<T> value) => _entries[name] = value;

    public bool Declares(CobolName name) => _entries.ContainsKey(name);

    public T? Of(CobolName name) => _entries.TryGetValue(name, out var declared) ? declared.Value : default;

    /// <summary>The declaration of <paramref name="name"/> (its entry's symbol), or null.</summary>
    public NameDeclaration<T>? DeclarationOf(CobolName name) => _entries.GetValueOrDefault(name);

    /// <summary>-1 when the name is not declared, 0 when this source element declares it, n when only the n-th containing
    /// element did (§2023:8.4.6.2.1 GR3).</summary>
    public int ContainmentDepth(CobolName name) => _entries.DepthOf(name);

    /// <summary>The names of a containing element's table are names here (§2023:12.3.4 GR1).</summary>
    public void InheritFrom(ConfigurationClassNames<T> container) => _entries.InheritFrom(container._entries);
}
