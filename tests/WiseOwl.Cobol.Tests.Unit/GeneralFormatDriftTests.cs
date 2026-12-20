// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

/// <summary>
/// ⛔ A GENERAL FORMAT IS NAMED AND CITED ONE WAY BY EVERY TABLE THAT SCREENS IT.
/// <see cref="ClauseCardinalities.ByClauseContext"/>, <see cref="ClosedFormats.ByContext"/> and
/// <see cref="ParagraphPeriods.ByContext"/> each reference a <see cref="GeneralFormat"/> rather than carry their own copy of its
/// subclauses and subject; two copies could disagree (a repeated file description clause at <c>--std 85</c> cited
/// "ANSI X3.23-1985" while an unrecognized one cited <c>§1985:VII.3.2.2</c>). These tests hold a key that several tables
/// screen to one format, and each format's citation to the edition in force. The citations themselves are checked against the standards'
/// transcriptions by <c>scripts/spec/audit_code_citations.py</c>, which reads them in <c>GeneralFormat.cs</c>.
/// </summary>
public sealed class GeneralFormatDriftTests : WiseOwlCobolTestBase
{
    private static IEnumerable<(string Table, Type Key, GeneralFormat Format)> Rows() =>
        ClauseCardinalities.ByClauseContext.Select(r => ("ClauseCardinalities", r.Key, r.Value.Format))
            .Concat(ClosedFormats.ByContext.Select(r => ("ClosedFormats", r.Key, r.Value.Format)))
            .Concat(ParagraphPeriods.ByContext.Select(r => ("ParagraphPeriods", r.Key, r.Value.Format)));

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

    /// <summary>The one citation, per edition: the 1985 subclauses at COBOL-85, joined where each I-O module prints its own,
    /// and each later edition's own subclause, designated (the 2023 one at COBOL-85 for a format COBOL-85 lacks). The 2002 and
    /// 2014 subclauses are those editions' "General format" headings (§2002:12.2.6.1, §2014:12.3.6.1; kb/Work PB7377).</summary>
    [Fact]
    public void TheCitation_IsTheEditionsOwnSubclause()
    {
        Assert.Equal("§1985:VI.4.5.2", GeneralFormat.SpecialNamesParagraph.CitationIn(EditionInfo.Of(85)));
        Assert.Equal("ISO §2002:12.2.6.1", GeneralFormat.SpecialNamesParagraph.CitationIn(EditionInfo.Of(2002)));
        Assert.Equal("ISO §2014:12.3.6.1", GeneralFormat.SpecialNamesParagraph.CitationIn(EditionInfo.Of(2014)));
        Assert.Equal("ISO §2002:13.14.1", GeneralFormat.DataDescriptionEntry.CitationIn(EditionInfo.Of(2002)));
        Assert.Equal("ISO §2014:12.3.1", GeneralFormat.ConfigurationSection.CitationIn(EditionInfo.Of(2014)));
        Assert.Equal("ISO §2023:12.3.7.2", GeneralFormat.SpecialNamesParagraph.CitationIn(EditionInfo.Of(2023)));
        Assert.Equal("§1985:VII.3.2.2, §1985:VIII.3.2.2 and §1985:IX.3.2.2",
            GeneralFormat.FileDescriptionEntry.CitationIn(EditionInfo.Of(85)));
        Assert.Equal("ISO §2023:12.3.8.2", GeneralFormat.RepositoryParagraph.CitationIn(EditionInfo.Of(85)));
        Assert.Same(GeneralFormat.IdentificationDivision, ClauseCardinalities.ByClauseContext[typeof(Core.IdentificationParagraphContext)].Format);
    }
}
