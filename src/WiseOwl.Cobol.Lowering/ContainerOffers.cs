// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// What the class of one program, <see cref="Unit"/>, and the classes of the programs round it offer to the class of a program it contains: the class that declares each numeric profile and each range
/// collation a contained program's code can name (GLOBAL names, §2023:13.18.27.4 GR2), and the programs whose GLOBAL declaratives a contained program's statement can select (§2023:14.9.49.4 GR4 b)). Each map is
/// this program's entries over those of the program round it, which it shares: one object per containing program, for every program it contains, which costs what the program declares however deep it stands.
/// </summary>
internal sealed class ContainerOffers
{
    /// <summary>The program.</summary>
    internal BoundUnit Unit { get; }

    /// <summary>The class that declares each <c>NumProfile</c> field, by the field's name (<see cref="TreeEmission.ProfileOwners"/>).</summary>
    internal ImmutableDictionary<string, string> Profiles { get; }

    /// <summary>The carrier of each THROUGH range's <c>IN alphabet-name-1</c> phrase (<see cref="RangeCollationFields"/>).</summary>
    internal ImmutableDictionary<RangeCollationId, RangeCollationFields.Carrier?> RangeCollations { get; }

    /// <summary>The nearest program with a GLOBAL USE BEFORE REPORTING declarative for a group of each report (<see cref="BeforeReportingSelectors"/>).</summary>
    internal ImmutableDictionary<ReportModel, BoundUnit> BeforeReporting { get; }

    /// <summary>Whether the program or one round it declares a Format 1 <c>USE GLOBAL AFTER …</c> declarative (ISO §2023:14.9.49.4 GR4b, the containment chain a contained program's I-O check walks outward). A
    /// Format 2 <c>USE GLOBAL BEFORE REPORTING</c> is GR4's other half (<see cref="BeforeReporting"/>): it never reaches an I-O check.</summary>
    internal bool HasGlobalUse { get; }

    /// <summary>What <paramref name="unit"/> offers over <paramref name="outer"/>, what the program round it does. <paramref name="contained"/> is the place table of a program directly contained in it, which
    /// says what such a program can reach.</summary>
    internal ContainerOffers(BoundUnit unit, ContainerOffers? outer, PlaceTable contained)
    {
        Unit = unit;
        Profiles = (outer?.Profiles ?? ImmutableDictionary.Create<string, string>(StringComparer.Ordinal))
            .SetItems(TreeEmission.OfferedProfiles(unit.Data, contained).Select(profile => KeyValuePair.Create(profile, unit.ClassName)));
        RangeCollations = (outer?.RangeCollations ?? ImmutableDictionary<RangeCollationId, RangeCollationFields.Carrier?>.Empty)
            .SetItems(RangeCollationFields.Declared(unit.Data, unit.ClassName));
        var global = (unit.Bound.Declaratives ?? []).Where(static d => d.Global).ToList();
        BeforeReporting = (outer?.BeforeReporting ?? ImmutableDictionary.Create<ReportModel, BoundUnit>(ReferenceEqualityComparer.Instance))
            .SetItems(global.Select(static d => d.ReportGroup?.Report).OfType<ReportModel>().Select(report => KeyValuePair.Create(report, unit)));
        HasGlobalUse = outer?.HasGlobalUse == true || global.Exists(static d => d.ReportGroup is null);
    }
}
