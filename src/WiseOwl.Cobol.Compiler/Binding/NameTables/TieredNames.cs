// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>Which tier of <see cref="TieredNames{T}"/> answers a word.</summary>
internal enum NameTier
{
    /// <summary>The method's own table of the class declares it: that declaration is the one the word names.</summary>
    Method,

    /// <summary>The method declares the word in ANOTHER class: the element's declaration of it is inaccessible, and the word names
    /// nothing of this class.</summary>
    Hidden,

    /// <summary>No method tier answers: the element's own lookup of the class decides (its own, inherited and GLOBAL tiers).</summary>
    Element,
}

/// <summary>
/// ⛔ THE ONE METHOD-OVERLAY PRECEDENCE of a name class that a method and its element both declare (docs/rearchitecture/
/// DESIGN-architecture-review.md section 8.3 (10), "The method tier"; kb/Work PB6275, PB2157): in a method, the class's table of
/// the method's <see cref="MethodTier"/> answers first (§2023:11.7.4 GR5, "the use of that word in this method refers to the
/// declaration in this method"); a method declaration of the spelling in any other class (<see cref="MethodTiers.Declares(
/// OoMethodDataScope, CobolName)"/>) leaves nothing, because the containing object's declaration is then "inaccessible to this
/// method"; otherwise the element's lookup answers. Each tiered class (data-names, condition-names, type-names, index-names,
/// CAPACITY registers, constant-names) asks this one lookup, so no class can skip the hide; what is particular to a class (the
/// lapsed type members, the index-name's data-name-wins rule, the watermark of the registers) stays with its class.
/// </summary>
internal readonly struct TieredNames<T>(MethodTiers tiers, Func<MethodTier, CobolName, T?> table) where T : class
{
    /// <summary>The tier that answers <paramref name="key"/> in <paramref name="method"/> (null: the element's own level), and
    /// the method table's answer when it is <see cref="NameTier.Method"/>.</summary>
    internal (NameTier Tier, T? Found) Find(OoMethodDataScope? method, CobolName key)
    {
        if (method is null) return (NameTier.Element, null);
        if (tiers.Find(method) is { } own && table(own, key) is { } found) return (NameTier.Method, found);
        return tiers.Declares(method, key) ? (NameTier.Hidden, null) : (NameTier.Element, null);
    }
}
