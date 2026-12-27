// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>An arm (<see cref="DiagnosticArm"/>) reports its text with the values of the site, the clause of each
/// edition, the descriptor and the severity.</summary>
public sealed class DiagnosticArmTests
{
    private static readonly DiagnosticArm NamedTwice = new(DiagnosticCatalog.InheritsClauseRule,
        "class '{0}': INHERITS FROM names '{1}' more than once {{{2}}} ({rule0}; {cite1})",
        new ArmCitation("§2023:11.3.3 SR7", "§2023:11.3.3 SR7", "§2002:11.2.2 SR8", "§2014:11.3.2 SR7"),
        new ArmCitation("§1985:VI.6.22.3 SR1", "§2023:9.3.9", "§2002:9.3.9", "§2014:9.3.9"));

    private static string Composed(EditionInfo edition, string name, string inherited, int times) =>
        $"class '{name}': INHERITS FROM names '{inherited}' more than once {{{times}}} "
        + $"({edition.CiteRule("§2023:11.3.3 SR7", "§2023:11.3.3 SR7", y2002: "§2002:11.2.2 SR8", y2014: "§2014:11.3.2 SR7")}; "
        + $"{edition.Cite("§1985:VI.6.22.3 SR1", "§2023:9.3.9", y2002: "§2002:9.3.9", y2014: "§2014:9.3.9")})";

    public static TheoryData<int> Editions => [.. EditionInfo.All];

    [Theory]
    [MemberData(nameof(Editions))]
    public void AnArm_ReportsTheTextAndTheClauseOfEachEdition(int year)
    {
        var error = (DiagnosticCatalog.InheritsClauseRule, DiagnosticSeverity.Error, Composed(EditionInfo.Of(year), "C", "B", 2));
        AssertReported(error, year, e => e.Error(NamedTwice, "C", "B", 2));
        AssertReported(error, year, e => e.Error(NamedTwice.With("C", "B", 2)));
        AssertReported(error, year, e => BoundRejected.Report(e, NamedTwice, "C", "B", 2));
        AssertReported(error, year, e => BoundRejected.Report(e, NamedTwice.With("C", "B", 2)));
        AssertReported(error, year, e => BoundFailure.Report<BoundExprError>(e, NamedTwice, "a class", "C", "B", 2));
        var warning = error with { Item2 = DiagnosticSeverity.Warning };
        AssertReported(warning, year, e => e.Warning(NamedTwice, "C", "B", 2));
        AssertReported(warning, year, e => e.Warning(NamedTwice.With("C", "B", 2)));
    }

    /// <summary>A message two diagnostics share keeps its text and takes the other's code, id and descriptor.</summary>
    [Theory]
    [MemberData(nameof(Editions))]
    public void AnArmReportedAsAnotherDiagnostic_KeepsItsText(int year)
    {
        var other = DiagnosticCatalog.UndefinedReference;
        var expected = (other, DiagnosticSeverity.Error, Composed(EditionInfo.Of(year), "C", "B", 2));
        AssertReported(expected, year, e => e.Error(NamedTwice.For(other), "C", "B", 2));
        AssertReported(expected, year, e => e.Error(NamedTwice.With("C", "B", 2).For(other)));
    }

    private static void AssertReported((Editions.Diagnostics.DiagnosticDescriptor Descriptor, DiagnosticSeverity Severity, string Message) expected, int year, Action<EditionContext> report)
    {
        var context = new EditionContext(EditionInfo.Of(year));
        report(context);
        var reported = Assert.Single(context.Records);
        Assert.Equal((expected.Descriptor.Code, expected.Severity, expected.Message, expected.Descriptor),
            (reported.Code, reported.Severity, reported.Message, reported.Descriptor));
    }

    [Fact]
    public void ACitationWithoutItsOwn1985Rule_IsTheLineages()
    {
        const string Rule = "§2023:14.9.43.3 SR4";
        foreach (int year in EditionInfo.All)
            Assert.Equal(EditionInfo.Of(year).CiteByChain(Rule, y2002: "§2002:14.8.39.2 SR3", y2014: "§2014:14.9.39.2 SR4"),
                new ArmCitation(null, Rule, "§2002:14.8.39.2 SR3", "§2014:14.9.39.2 SR4").At(EditionInfo.Of(year)));
    }

    /// <summary>A message with a hole left in it, or a value left out of it, never reaches a user.</summary>
    [Fact]
    public void ASiteThatPassesAnotherCountOfValues_IsRefused()
    {
        var edition = EditionInfo.Of(2023);
        Assert.Throws<InvalidOperationException>(() => NamedTwice.Render(edition, "C", "B"));
        Assert.Throws<InvalidOperationException>(() => NamedTwice.Render(edition, "C", "B", 2, 3));
        Assert.Throws<InvalidOperationException>(() => new DiagnosticArm(DiagnosticCatalog.InheritsClauseRule, "{rule0}").Render(edition));
        Assert.Throws<InvalidOperationException>(() => new DiagnosticArm(DiagnosticCatalog.InheritsClauseRule, "a } brace").Render(edition));
    }
}
