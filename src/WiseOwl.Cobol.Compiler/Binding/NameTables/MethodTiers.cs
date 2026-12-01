// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>
/// ⛔ ONE SOURCE ELEMENT'S METHOD TIERS, BY THE METHOD'S NAME SCOPE (docs/rearchitecture/DESIGN-architecture-review.md section
/// 8.3 (10), "The method tier"; kb/Work PB6275): each method's own tables of every name class (<see cref="MethodTier"/>), made on
/// its first declaration, and THE ONE ANSWER to "does this method declare this word?" (<see cref="Declares(OoMethodDataScope,
/// CobolName)"/>). §2023:11.7.4 GR5: "If a given user-defined word is defined in the data division of this method definition and in
/// the data division of the containing object definition, the use of that word in this method refers to the declaration in this
/// method"; §2023:8.4.6.1 "even when it is a different type of user-defined word": the hide crosses classes, so no class table can
/// answer it. Every tiered lookup asks it through <see cref="TieredNames{T}"/>, and <c>OoDataBinder.ActiveMethodDeclares</c> from
/// outside the store.
/// </summary>
internal sealed class MethodTiers
{
    private readonly Dictionary<OoMethodDataScope, MethodTier> _tiers = new(ReferenceEqualityComparer.Instance);

    /// <summary>The method's tier, made on its first declaration (every method has one, empty until its data division declares).</summary>
    internal MethodTier Of(OoMethodDataScope method)
    {
        if (!_tiers.TryGetValue(method, out var tier)) _tiers[method] = tier = new();
        return tier;
    }

    /// <summary>The method's tier, or null when it has declared nothing.</summary>
    internal MethodTier? Find(OoMethodDataScope method) => _tiers.GetValueOrDefault(method);

    /// <summary>Does the method declare <paramref name="word"/> in any class: one of its tables, its constant entries, or a data
    /// description entry of its data division declared before any entry binds (kb/Work PB3164, PB3192, PB2402, PB5932)?</summary>
    internal bool Declares(OoMethodDataScope method, CobolName word) => _tiers.TryGetValue(method, out var tier) && tier.Declares(word);

    /// <summary>The same question of a word the binder holds as written (<c>OoDataBinder.ActiveMethodDeclares</c>).</summary>
    internal bool Declares(OoMethodDataScope method, string word) => Declares(method, NameKeys.Key(word));
}
