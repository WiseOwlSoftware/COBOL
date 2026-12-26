// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The group phase that resolves what the restricted program- and function-pointers of every data forest may contain.</summary>
internal static class PointerRestrictionResolver
{
    /// <summary>⛔ Give every restricted program- or function-pointer in the group its two restrictions — the prototype its
    /// TO phrase names (<see cref="DataBinder.ResolveRestrictedPrototypes"/>; the identity rules read its externalized
    /// name) and what it may contain, the identity of that prototype's signature (ISO §2023:13.18.60.4 GR25 /
    /// GR26; <see cref="PrototypeSignatures.StampContentRestrictions"/>) — once the REPOSITORY tables exist and BEFORE any
    /// signature is compared, any body binds or any description is built (the §2023:10.6.2 SR2 / SR3 prototype pairs and the
    /// §2023:9.3.8.2.3 method conformance checks run after it: before it, a TO phrase is the word as written,
    /// not the externalized name of the prototype it names). It covers EVERY forest that declares one — each program
    /// unit's, each class's OBJECT and FACTORY forests and each interface's prototype formals — through the same
    /// per-forest tables the procedure binders read, so that two items compared by the typed comparator or by a universal
    /// INVOKE's descriptions are never one resolved and one not.
    /// <para>TWO passes over the forests: the first attaches each pointer's resolved prototype, the second stamps what it
    /// may contain. A signature's identity describes its formals, and a formal that is itself a restricted pointer is
    /// described by the externalized name of the prototype IT names — which may be declared in a forest
    /// later in the group, so every forest is resolved before any is stamped.</para></summary>
    internal static void Resolve(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes,
        IReadOnlyList<KeyValuePair<OoInterfaceSymbol, DataBinder>> interfaces, BindSession session)
    {
        var repository = session.Repository;
        var forests = new List<(DataBinder Data, BoundUnit? Unit, int Position)>();
        foreach (var unit in units) forests.Add((session.Binders.Of(unit).Data, unit, unit.SourcePosition));
        foreach (var cls in classes)
        {
            int position = session.Sources.Of(cls.Symbol).Start.StartIndex;   // the position OoDriver.BindClassBody searches the group at
            forests.Add((session.Binders.ObjectOf(cls).Data, null, position));
            forests.Add((session.Binders.FactoryOf(cls).Data, null, position));
        }
        foreach (var (iface, data) in interfaces) forests.Add((data, null, session.Sources.Of(iface).Start.StartIndex));
        foreach (var (data, unit, position) in forests)
        {
            RepositoryPrototypeBinder.ResolvePrograms(data, unit, repository, position, session.Binders);
            RepositoryPrototypeBinder.ResolveFunctions(data, unit, repository, position, session.Binders);
            data.ResolveRestrictedPrototypes();
        }
        PrototypeSignatures.StampContentRestrictions(forests.SelectMany(f => f.Data.RestrictedPrototypePointers()));
    }
}
