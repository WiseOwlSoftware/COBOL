// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A refused address-identifier argument cites the rule of the edition it was compiled under (<c>PtrBinder.AddressConformanceReason</c> names that edition's clauses, never COBOL-2023's at every edition). The two regimes of a program-pointer
/// argument are each pinned at 2002, 2014 and 2023 on the refused goldens: BY REFERENCE (the class-pointer
/// paragraph of §2023:14.8.2.3.2 GR4b, unnumbered prose of §2002:14.7.1.2.1 and §2014:14.8.1.2.1) and BY CONTENT (the SET of
/// §2023:14.8.2.3.3 GR2, whose program-pointer rule is §2023:14.9.39.3 SR22, §2014:14.9.35.2 SR22 and §2002:14.8.35.2 SR21).
/// </summary>
public sealed class PointerArgumentCitationTests
{
    private const string Folder = "14.8.2-Formal-parameters-and-arguments";

    [Theory]
    [InlineData(2002, "ISO §2002:14.7.1.2.1; ISO §2002:8.4.2.12.3 GR3")]
    [InlineData(2014, "ISO §2014:14.8.1.2.1; ISO §2014:8.4.2.13.3 GR3")]
    [InlineData(2023, "ISO §2023:14.8.2.3.2 GR4b; ISO §2023:8.4.3.13.4 GR3")]
    public void ARestrictedAddressByReferenceToAnUnrestrictedFormal_CitesItsEditionsRule(int level, string citation)
    {
        var d = BindDiagnostics("pb6342-call-by-reference-restricted-address-unrestricted-formal.cob", level);
        Assert.Single(d, x => x.Contains("COBOL1688", StringComparison.Ordinal) && x.Contains(citation, StringComparison.Ordinal));
    }

    [Theory]
    [InlineData(2002, "ISO §2002:14.7.1.2.2, which applies the SET rules; ISO §2002:14.8.35.2 SR21; ISO §2002:8.4.2.12.3 GR3")]
    [InlineData(2014, "ISO §2014:14.8.1.2.2, which applies the SET rules; ISO §2014:14.9.35.2 SR22; ISO §2014:8.4.2.13.3 GR3")]
    [InlineData(2023, "ISO §2023:14.8.2.3.3 GR2, which applies the SET rules; ISO §2023:14.9.39.3 SR22; ISO §2023:8.4.3.13.4 GR3")]
    public void AnUnrestrictedAddressByContentToARestrictedFormal_CitesItsEditionsRule(int level, string citation)
    {
        var d = BindDiagnostics("pb6342-call-content-unrestricted-address-restricted-formal.cob", level);
        Assert.Single(d, x => x.Contains("COBOL1688", StringComparison.Ordinal) && x.Contains(citation, StringComparison.Ordinal));
    }

    private static IReadOnlyList<string> BindDiagnostics(string golden, int level)
    {
        var diags = new DiagnosticBag();
        var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(level) })
            .Parse(TestRepo.At("conformance-suite", "cases", Folder, golden), diags).Tree;
        Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
        var edition = new EditionContext(EditionInfo.Of(level));
        new CompilationGroupBinder().Bind(tree!, edition);
        return [.. edition.Diagnostics];
    }
}
