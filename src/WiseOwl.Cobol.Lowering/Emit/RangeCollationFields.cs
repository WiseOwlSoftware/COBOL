// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The one reader of a THROUGH range's <c>IN alphabet-name-1</c> carrier for the unit being emitted (ISO §2023:14.7.8 GR2):
/// the <c>CobolCollation</c> field a <see cref="RangeCollationId"/> names, as seen from this unit's type.
/// <para>A carrier is declared in the type of the unit whose binder made it (<c>ObjectComputerEmit</c>), and the node that
/// names it crosses units: a container's GLOBAL condition-name is rendered in every contained program that references it
/// (§2023:13.18.27.4 GR1, §2023:13.18.27.4 GR2), and a clone of a GLOBAL TYPEDEF's condition-name keeps the template's phrase. So
/// the lookup is by the node's identity, in this unit's own carriers first and then in each container's, outward; a container's
/// field is reached through the container's type (a carrier is a static field, internal in a class whose program contains
/// others). A position in the rendering unit's own list would name a different carrier or none, which is why the lookup is by identity.
/// </para>
/// <para>An identity no unit of the chain made is a compiler defect and fails loudly: the backend never guesses a sequence.</para>
/// </summary>
internal sealed class RangeCollationFields
{
    private readonly Dictionary<RangeCollationId, Carrier?> _fields;
    private readonly ContainerOffers? _containers;

    /// <summary>The fields seen from the type of the unit whose data is <paramref name="own"/>, contained in the programs of <paramref name="containers"/> (null for an outermost program, a class or an interface).</summary>
    public RangeCollationFields(DataBindResult own, ContainerOffers? containers)
    {
        _fields = new(Declared(own, null));
        _containers = containers;
    }

    /// <summary>A carrier field and the type that declares it: a container's qualified class name, or null for the unit being emitted.</summary>
    internal readonly record struct Carrier(string? Owner, string Field);

    /// <summary>The carriers the unit whose data is <paramref name="data"/> declares, as fields of <paramref name="owner"/> (<see cref="Carrier"/>).</summary>
    internal static IEnumerable<KeyValuePair<RangeCollationId, Carrier?>> Declared(DataBindResult data, string? owner)
    {
        foreach (var (id, field) in ObjectComputerEmit.RangeCollationFieldsOf(data)) yield return KeyValuePair.Create(id, field is null ? (Carrier?)null : new Carrier(owner, field));
    }

    /// <summary>The carrier's declaring type and field, or null for an identity alphabet (the native two-argument comparison is its sequence).</summary>
    internal Carrier? FieldOf(RangeCollationId id) => _fields.TryGetValue(id, out var f) || _containers?.RangeCollations.TryGetValue(id, out f) == true ? f
        : throw new InvalidOperationException($"range collation '{id.Name}' was made by no unit this one is contained in");
}
