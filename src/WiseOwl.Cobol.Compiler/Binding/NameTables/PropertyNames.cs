// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>
/// The REPOSITORY paragraph's PROPERTY specifiers:
/// each property-name-1 a specifier declares (ISO §2023:12.3.8.2), with the name the declared classes know the
/// property by (literal-4 when the specifier writes <c>AS literal-4</c>, otherwise property-name-1 itself), inherited
/// by a contained unit and a class half with the configuration-section names (§2023:12.3.4 GR1), a unit's own specifier of a name
/// winning. Keyed by <see cref="CobolName"/>; its questions answer a fact (whether the word is specified, §2023:8.4.3.9.3 SR1, and
/// what the classes call it), never a symbol: the accessor is found on the receiver's roster by the name it answers.
/// </summary>
internal sealed class PropertyNames
{
    private readonly Dictionary<CobolName, (string KnownAs, Core.RepositoryEntryContext Specifier)> _propertySpecifiers = [];

    /// <summary>Declare the PROPERTY specifier of <paramref name="word"/>, known to the declared classes as
    /// <paramref name="knownAs"/>, which the REPOSITORY entry <paramref name="specifier"/> writes. The word stays declared (§2023:8.4.3.9.3 SR1) even when literal-4 was refused, and a later
    /// specifier of the same word replaces an earlier one.</summary>
    internal void DeclarePropertySpecifier(string word, string knownAs, Core.RepositoryEntryContext specifier) =>
        _propertySpecifiers[NameKeys.Key(word)] = (knownAs, specifier);

    /// <summary>The REPOSITORY entry of the PROPERTY specifier in scope that declares <paramref name="name"/>, or null.</summary>
    internal Core.RepositoryEntryContext? SpecifierOf(string name) => _propertySpecifiers.GetValueOrDefault(NameKeys.Key(name)).Specifier;

    /// <summary>Whether a PROPERTY specifier in scope declares <paramref name="name"/> (§2023:8.4.3.9.3 SR1).</summary>
    internal bool DeclaresPropertySpecifier(string name) => _propertySpecifiers.ContainsKey(NameKeys.Key(name));

    /// <summary>The name the declared classes know the property <paramref name="name"/> by: its specifier's literal-4, else the
    /// name as written (also when no specifier declares it, whose reference SR1 refuses).</summary>
    internal string PropertyKnownAs(string name) => _propertySpecifiers.GetValueOrDefault(NameKeys.Key(name)).KnownAs ?? name;

    /// <summary>The container's PROPERTY specifiers, each one this unit does not specify itself (§2023:12.3.4 GR1).</summary>
    internal void InheritFrom(PropertyNames container)
    {
        foreach (var (name, specifier) in container._propertySpecifiers) _propertySpecifiers.TryAdd(name, specifier);
    }
}
