// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>What a name class other than a data item, an index-name or a record key says when a reference to it is not unique: the
/// part of the one ISO §2023:8.4.2.2.3 SR1 verdict (<see cref="ReferenceUniqueness.UniqueOrReportAmbiguous{T}"/>) that differs by name class.
/// The verdict keeps the count, the rule it cites in the edition in force and the <c>--permissive</c>
/// disposition; the class supplies only these words.</summary>
/// <param name="Code">The descriptor the verdict reports under: the class's own (COBOL1920 for a report group, COBOL2145 for a sum
/// counter), so a refusal keeps the code the class's goldens name.</param>
/// <param name="What">The noun after "does not uniquely identify", with its article: "a report group".</param>
/// <param name="Homonyms">Which declarations share the spelling, written in place of the verdict's "n declarations match the
/// written reference": the reports that describe the group, the data items beside a counter.</param>
/// <param name="Remedy">How to write the reference so it is unique, after the citation: "qualify the reference (e.g. 'DET OF R1')".</param>
internal readonly record struct AmbiguityWording(DiagnosticDescriptor Code, string What, string Homonyms, string Remedy)
{
    /// <summary>How a sum counter reference is made unique: a counter is qualified by the entries above it and its report-name
    /// (§2023:8.4.2.2.3 SR4).</summary>
    internal const string SumCounterRemedy =
        "qualify it by report group entry, group or report-name, or give the entries distinct data-names";

    /// <summary>The words of a reference that the counters of several SUM entries, <paramref name="families"/>, share
    /// (§2023:13.18.54.4 GR1 "gives each entry its own counter"; §1985:XIII.3.19.4 GR1 at COBOL-85), for every resolution that
    /// counts sum counters alone: the procedure division's (<c>CounterResolver.SumCounterFamilyFor</c>) and COBOL-85's data
    /// division clause operand (<c>ReportItemReferences.SumCounterOperand85</c>).</summary>
    internal static AmbiguityWording SumCounters(EditionInfo edition, IReadOnlyList<ReportSumFamily> families) =>
        new(DiagnosticCatalog.ReportSumCounterReference, "a sum counter",
            $"{families.Count} entries establish a sum counter named '{families[0].Name}' ("
            + edition.CiteRule("§1985:XIII.3.19.4 GR1", "§2023:13.18.54.4 GR1",
                y2002: "§2002:13.16.52.3 GR1",
                y2014: "§2014:13.18.54.3 GR1") + " gives each entry its own counter)",
            SumCounterRemedy);
}
