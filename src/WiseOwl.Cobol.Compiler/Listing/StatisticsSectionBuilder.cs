// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Compiler.Listing;

/// <summary>
/// The statistics section: the lines by kind and by file, counted from the finished lines; the
/// diagnostics by severity, counted from the diagnostics the compilation reported; and, when the source was parsed, the programs,
/// the statements and each verb with every listing line a statement of it begins on, read off the parse tree
/// (<see cref="SourceUnitFacts.Statements"/>) and placed through the one index (<see cref="ListingLineIndex"/>). The names and their
/// references are counted from the cross-reference, when the listing holds it. It counts every
/// line of the listing whether or not the source section is asked for, and holds no timing.
/// </summary>
internal static class StatisticsSectionBuilder
{
    public static ListingStatistics Build(IReadOnlyList<ListingLine> lines, IReadOnlyList<ListingFile> files,
        IReadOnlyList<ListingDiagnostic> diagnostics, IReadOnlyList<ListingProgram> programs, SourceUnitFacts? units,
        ListingCrossReference? crossReference, ListingLineIndex index)
    {
        var byFile = lines.ToLookup(l => l.File);
        return new ListingStatistics(
            Count(lines),
            [.. files.Select(f => new ListingFileStatistics(f.Id, Count(byFile[f.Id])))],
            [.. Enum.GetValues<ListingSeverity>().Select(s => new ListingSeverityCount(s, diagnostics.Count(d => d.Severity == s)))],
            units is null ? null : new ListingParseStatistics(programs.Count, units.Statements.Count, Verbs(units.Statements, index)),
            crossReference is null ? null : NamesOf(crossReference.Symbols));
    }

    /// <summary>The counts of the cross-reference's <paramref name="symbols"/>: every kind and every use but the definition once.</summary>
    internal static ListingNameStatistics NamesOf(IReadOnlyList<ListingSymbol> symbols)
    {
        var kinds = new Dictionary<ListingSymbolKind, int>();
        var uses = new Dictionary<ListingUse, int>();
        int unreferenced = 0, references = 0;
        foreach (var symbol in symbols)
        {
            kinds[symbol.Kind] = kinds.GetValueOrDefault(symbol.Kind) + 1;
            if (symbol.Unreferenced) unreferenced++;
            foreach (var reference in symbol.References)
                if (reference.Use != ListingUse.Defined)
                {
                    references++;
                    uses[reference.Use] = uses.GetValueOrDefault(reference.Use) + 1;
                }
        }
        return new ListingNameStatistics(symbols.Count,
            [.. Enum.GetValues<ListingSymbolKind>().Select(k => new ListingNameCount(k, kinds.GetValueOrDefault(k)))], unreferenced, references,
            [.. Enum.GetValues<ListingUse>().Where(static u => u != ListingUse.Defined).Select(u => new ListingUseCount(u, uses.GetValueOrDefault(u)))]);
    }

    /// <summary>The counts of <paramref name="lines"/>: every kind once, in the order of <see cref="ListingLineKind"/>.</summary>
    internal static ListingLineCounts Count(IEnumerable<ListingLine> lines)
    {
        var kinds = Enum.GetValues<ListingLineKind>();
        var perKind = new Dictionary<ListingLineKind, int>(kinds.Length);
        int total = 0, omitted = 0, copied = 0, unlisted = 0;
        foreach (var line in lines)
        {
            total++;
            perKind[line.Kind] = perKind.GetValueOrDefault(line.Kind) + 1;
            if (line.Omitted) omitted++;
            if (line.Inclusion is not null) copied++;
            if (line.Printing != ListingLinePrinting.Printed) unlisted++;
        }
        return new ListingLineCounts(total, [.. kinds.Select(k => new ListingKindCount(k, perKind.GetValueOrDefault(k)))],
            omitted, copied, unlisted);
    }

    /// <summary>Each verb of <paramref name="statements"/> in the ordinal order of its word, its count and the listing line each of
    /// its statements begins on, in listing order; a statement on a resultant line no listing line holds counts and names no line.</summary>
    private static List<ListingVerb> Verbs(IReadOnlyList<SourceStatement> statements, ListingLineIndex index) =>
        [.. statements.GroupBy(s => s.Verb, StringComparer.Ordinal).OrderBy(g => g.Key, StringComparer.Ordinal)
            .Select(g => new ListingVerb(g.Key, g.Count(), [.. g.Select(s => index.Of(s.At.Line)).OfType<int>().Order()]))];
}
