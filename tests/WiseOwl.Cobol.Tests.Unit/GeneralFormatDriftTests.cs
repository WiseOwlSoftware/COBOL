// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

/// <summary>
/// ⛔ A GENERAL FORMAT IS NAMED AND CITED ONE WAY BY EVERY TABLE THAT SCREENS IT (kb/Work PB6452).
/// <see cref="ClauseCardinalities.ByClauseContext"/>, <see cref="ClosedFormats.ByContext"/> and
/// <see cref="ParagraphPeriods.ByContext"/> each reference a <see cref="GeneralFormat"/> rather than carry their own copy of its
/// subclauses and subject; until PB6452 the copies disagreed (a repeated file description clause at <c>--std 85</c> cited
/// "ANSI X3.23-1985" while an unrecognized one cited <c>§1985:VII.3.2.2</c>). The type's private constructor keeps every
/// format in <see cref="GeneralFormat.All"/>; these tests hold the tables to that list and to one format per key, and each
/// format to the shape its messages need. The citations themselves are checked against the standards'
/// transcriptions by <c>scripts/spec/audit_code_citations.py</c>, which reads them in <c>GeneralFormat.cs</c>.
/// </summary>
public sealed class GeneralFormatDriftTests : WiseOwlCobolTestBase
{
    private static IEnumerable<(string Table, Type Key, GeneralFormat Format)> Rows() =>
        ClauseCardinalities.ByClauseContext.Select(r => ("ClauseCardinalities", r.Key, r.Value.Format))
            .Concat(ClosedFormats.ByContext.Select(r => ("ClosedFormats", r.Key, r.Value.Format)))
            .Concat(ParagraphPeriods.ByContext.Select(r => ("ParagraphPeriods", r.Key, r.Value.Format)));

    [Fact]
    public void EveryTableRow_NamesAFormatOfTheOneList()
    {
        var rows = Rows().ToList();
        Assert.True(rows.Count >= 25, $"the three tables hold {rows.Count} rows; a probe that finds few is not a green result");
        var strays = rows.Where(r => !GeneralFormat.All.Contains(r.Format)).Select(r => $"{r.Table}[{r.Key.Name}]").ToList();
        Assert.True(strays.Count == 0, "a row names a GeneralFormat that GeneralFormat.All does not list: " + string.Join(", ", strays));
        var unused = GeneralFormat.All.Where(f => rows.All(r => r.Format != f)).Select(f => f.ToString()).ToList();
        Assert.True(unused.Count == 0, "GeneralFormat.All lists a format no table screens: " + string.Join(", ", unused));
    }

    /// <summary>A context type keyed in two tables (the eight clause lists both counted and closed, the SOURCE-COMPUTER
    /// paragraph both closed and period-screened) is one general format, named and cited the same by both.</summary>
    [Fact]
    public void AKeyInSeveralTables_NamesOneFormat()
    {
        var shared = Rows().GroupBy(r => r.Key).Where(g => g.Count() > 1).ToList();
        Assert.True(shared.Count >= 9, $"only {shared.Count} context types are keyed in two tables");
        foreach (var key in shared)
            Assert.True(key.Select(r => r.Format).Distinct().Count() == 1,
                $"{key.Key.Name} names {string.Join(" and ", key.Select(r => $"{r.Format} in {r.Table}"))}");
    }

    [Fact]
    public void EveryFormat_IsWellFormed_AndOnePerFigure()
    {
        Assert.Equal(GeneralFormat.All.Count, GeneralFormat.All.Select(f => f.Clause2023).Distinct().Count());
        foreach (var f in GeneralFormat.All)
        {
            // The edition is a group, so the pattern is no citation of its own to the citation audit.
            Assert.Matches(@"^§(2023):\d+(\.\d+)+$", f.Clause2023);
            Assert.All(f.Clauses1985, c => Assert.Matches(@"^§(1985):[IVX]+(\.\d+)+$", c));
            Assert.False(string.IsNullOrWhiteSpace(f.Subject), $"{f}: empty Subject");
            Assert.Contains(f.Noun, new[] { "clause", "paragraph" });
            Assert.True(f.FormatLabel.Length == 0 || f.FormatLabel.EndsWith(' '),
                $"{f}: FormatLabel must carry its own trailing space so the message needs no second template");
        }
    }

    /// <summary>The one citation, per edition: the 1985 subclauses at COBOL-85, joined where each I-O module prints its own,
    /// and the 2023 subclause, designated, from COBOL-2002 on (and at COBOL-85 for a format COBOL-85 lacks).</summary>
    [Fact]
    public void TheCitation_IsTheEditionsOwnSubclause()
    {
        Assert.Equal("§1985:VI.4.5.2", GeneralFormat.SpecialNamesParagraph.CitationIn(EditionInfo.Of(85)));
        Assert.Equal("ISO §2023:12.3.7.2", GeneralFormat.SpecialNamesParagraph.CitationIn(EditionInfo.Of(2002)));
        Assert.Equal("ISO §2023:12.3.7.2", GeneralFormat.SpecialNamesParagraph.CitationIn(EditionInfo.Of(2023)));
        Assert.Equal("§1985:VII.3.2.2, §1985:VIII.3.2.2 and §1985:IX.3.2.2",
            GeneralFormat.FileDescriptionEntry.CitationIn(EditionInfo.Of(85)));
        Assert.Equal("ISO §2023:12.3.8.2", GeneralFormat.RepositoryParagraph.CitationIn(EditionInfo.Of(85)));
        Assert.Same(GeneralFormat.IdentificationDivision, ClauseCardinalities.ByClauseContext[typeof(Core.IdentificationParagraphContext)].Format);
    }
}
