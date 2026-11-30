// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The level-88 condition-names of ONE source element (docs/rearchitecture/DESIGN-architecture-review.md section 8.3 (10)
/// step 12): its own and the containers' GLOBAL ones (a multimap), each method's in its <see cref="MethodTier"/>, with the tiered
/// lookup (<see cref="TryResolveCondition"/>, the lapsed type conditions added), the candidates the written qualifiers reach and their
/// nearest declaring tier. The element's table composes it (<see cref="SymbolTable.ConditionNames"/>); its typed funnel
/// <see cref="SymbolTable.IdentifyConditionName"/> asks it, and the cross-class rules (the nearer declaration of another class, the
/// COBOL-85 data-name set) stay the element's. <paramref name="scopeOf"/> is the binder's scope question.</summary>
internal sealed class ConditionNames(ElementEntries entries, MethodTiers tiers, TypeNames types, DataNames dataNames,
    QualifierChains qualifiers, Func<DataItem, Scope> scopeOf)
{
    /// <summary>The level-88 condition-names of this source element and the GLOBAL ones a container offered → the conditions of
    /// that name (a list: one name may be declared under several conditional variables and told apart by qualification).</summary>
    private readonly Dictionary<CobolName, List<Condition88>> _conditionNames = [];

    /// <summary>Index a level-88 condition-name in the table of the source element that owns its conditional variable's record
    /// (<paramref name="method"/>'s when it is a method's; kb/Work PB3192).</summary>
    internal void DeclareConditionName(Condition88 cond, OoMethodDataScope? method)
    {
        var table = method is null ? _conditionNames : tiers.Of(method).ConditionNames;
        var key = NameKeys.Key(cond.Name);
        if (!table.TryGetValue(key, out var list)) table[key] = list = [];
        list.Add(cond);
    }

    /// <summary>The entry of a level-88 condition-name, made where the binder declares it (<see cref="DataNames.EnterDataItem"/>): at its own
    /// level-number, or, for a copy a TYPE or SAME AS clause made, on the line of the entry that wrote the clause.</summary>
    internal void EnterConditionName(Condition88 cond) =>
        entries.Enter(NameClass.Condition, cond.Name,
            NameKeys.PositionOf(cond.ClonedFrom is null ? cond.DeclaredAt : cond.Parent.ReferenceSite.DeclaredAt), cond);

    /// <summary>Resolve a level-88 CONDITION-name in <paramref name="scope"/>: the method overlay first, else the
    /// unit's global multimap (the same §2023:8.4.6.2.1 rule-3a precedence the data-name lookup applies). A method-local
    /// name of the spelling in any other class hides the object's condition-name (§2023:11.7.4 GR5, as in
    /// <see cref="DataNames.TryResolve"/>).</summary>
    internal bool TryResolveCondition(CobolName key, Scope scope, out List<Condition88> conds)
    {
        bool declared = DataNames.Nearest(key, scope, new(tiers, static (own, k) => own.ConditionNames.TryGetValue(k, out var l) && l.Count > 0 ? l : null), _conditionNames, out var found, out var tier);
        conds = declared ? types.WithLapsedTypeConditions(key, found, tier) : found;   // the tier's own type declarations (kb/Work PB3192)
        return declared;
    }

    /// <summary>The element's own and inherited condition-names of <paramref name="key"/>'s spelling, the method tiers not read, or
    /// null (the name set's declared view).</summary>
    internal List<Condition88>? ElementConditions(CobolName key) => _conditionNames.GetValueOrDefault(key);

    /// <summary>The level-88 condition-names of <paramref name="key"/>'s spelling in <paramref name="scope"/> that the written
    /// <paramref name="written"/> qualifiers reach (§2023:8.4.2.2.3 SR5), before any narrowing.</summary>
    internal List<Condition88> ConditionsUnderQualifiers(CobolName key, IReadOnlyList<string> written, Scope scope)
    {
        if (!TryResolveCondition(key, scope, out var list)) return [];
        return written.Count == 0 ? list : list.Where(c => qualifiers.ConditionQualifierChainMatches(c, written)).ToList();
    }

    /// <summary>The nearest declaring source element's condition-names of <paramref name="key"/>'s spelling that the written
    /// <paramref name="written"/> qualifiers reach (§2023:8.4.6.2.1 GR3, <see cref="DataNames.NearestDeclaring{T}"/>).</summary>
    internal List<Condition88> ConditionTier(CobolName key, IReadOnlyList<string> written, Scope scope) =>
        dataNames.NearestDeclaring(ConditionsUnderQualifiers(key, written, scope), static c => c.Parent);

    /// <summary>The level-88 entries a SELECT WHEN clause of <paramref name="record"/> may name (§2023:13.18.51.1: the clause
    /// "specifies a condition-name condition under which a record description entry is associated" with a record): every condition-name of the spelling the clause carries, resolved from the record that carries it as slice 6 resolved a
    /// restricted pointer's prototype from its item (section 6.7.1, "A name a SYMBOL carries is resolved by the table from the
    /// symbol"), in the scope that owns the record (<c>DataBinder.ScopeOf</c> of its root) through the one condition lookup
    /// <see cref="TryResolveCondition"/>: a method's own LOCAL-STORAGE or LINKAGE record names the method's own level-88, which
    /// hides the object's of the spelling (§2023:11.7.4 GR5; kb/Work PB6276). Empty when the record has no SELECT WHEN condition-name.</summary>
    internal IReadOnlyList<Condition88> SelectWhenConditionsOf(DataItem record) =>
        record.SelectWhen is { ConditionName: { } name } && TryResolveCondition(NameKeys.Key(name), scopeOf(record.Root), out var list) ? list : [];
}
