// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE EDITION WINDOW OF A CATALOGUED ELEMENT IS ONE TYPE, AND ITS VERDICT AND SEVERITY ARE ONE METHOD.
/// <para>The construct registry, the intrinsic-function catalog, the exception-name catalog and the file description clause
/// table each carry an element's editions. Each must not compare those columns with the edition itself, nor may the intrinsic arm
/// decide its own severity: a function given a <c>RemovedIn</c> would be an error under <c>--permissive</c>, where every
/// removed construct is a warning. <see cref="EditionWindow"/> is the only reader of the columns: this class holds its
/// verdicts to <see cref="EditionSeverityPolicy"/>.</para>
/// </summary>
public sealed class EditionWindowDriftTests
{
    private static readonly EditionGateCodes Codes = new("NEW", "GONE");

    [Fact]
    public void ARemovedElement_IsAnErrorStrict_AndAWarningPermissive_WhicheverCatalogHoldsIt()
    {
        var window = new EditionWindow(85, RemovedIn: 2014);
        var strict = window.VerdictAt(EditionInfo.Of(2023), Codes, "x", "the x element");
        var permissive = window.VerdictAt(EditionInfo.Of(2023, permissive: true), Codes, "x", "the x element");
        Assert.NotNull(strict);
        Assert.NotNull(permissive);
        Assert.Equal((ConstructAvailability.Removed, DiagnosticSeverity.Error, "GONE"),
            (strict.Value.Availability, strict.Value.Severity, strict.Value.Code));
        Assert.Equal((ConstructAvailability.Removed, DiagnosticSeverity.Warning, "GONE"),
            (permissive.Value.Availability, permissive.Value.Severity, permissive.Value.Code));
        Assert.Equal(new EditionFlag(EditionFlagKind.Removed, "x", "the x element", 2014), strict.Value.Flag);
    }

    [Fact]
    public void ANotYetIntroducedElement_IsAnErrorOnBothAxes_AndNoFlag()
    {
        var window = new EditionWindow(2014);
        foreach (bool permissive in new[] { false, true })
        {
            var verdict = window.VerdictAt(EditionInfo.Of(2002, permissive), Codes, "x", "the x element");
            Assert.NotNull(verdict);
            Assert.Equal((ConstructAvailability.NotYetIntroduced, DiagnosticSeverity.Error, "NEW", (EditionFlag?)null),
                (verdict.Value.Availability, verdict.Value.Severity, verdict.Value.Code, verdict.Value.Flag));
        }
        Assert.Null(window.VerdictAt(EditionInfo.Of(2014), Codes, "x", "the x element"));
    }

    [Fact]
    public void AnObsoleteElement_IsInForce_AndAWarningWithItsFlag()
    {
        var window = new EditionWindow(85, RemovedIn: 2002, ObsoleteIn: 85);
        Assert.True(window.IsInForceAt(85));
        Assert.False(window.IsInForceAt(2002));
        var verdict = window.VerdictAt(EditionInfo.Of(85), Codes, "x", "the x element");
        Assert.NotNull(verdict);
        Assert.Equal((ConstructAvailability.Obsolete, DiagnosticSeverity.Warning, EditionCodes.ObsoleteFlag),
            (verdict.Value.Availability, verdict.Value.Severity, verdict.Value.Code));
        Assert.Equal(new EditionFlag(EditionFlagKind.Obsolete, "x", "the x element", 85), verdict.Value.Flag);
    }

    /// <summary>An element archaic in one edition and obsolete in a later one (the MOVE of QUOTE to a numeric item: archaic at
    /// 2002, §2002:G.1 item 2; obsolete at 2014, §2014:F.2 item 3; removed at 2023) is in force throughout, and its flag names the
    /// list of the edition in force: archaic at 2002, obsolete at 2014 (kb/Work PB7451).</summary>
    [Fact]
    public void AnArchaicElement_IsInForce_AndFlaggedArchaicUntilItsObsoleteEdition()
    {
        var window = new EditionWindow(85, RemovedIn: 2023, ObsoleteIn: 2014, ArchaicIn: 2002);
        Assert.Null(window.VerdictAt(EditionInfo.Of(85), Codes, "x", "the x element"));
        Assert.True(window.IsInForceAt(2002));
        var at2002 = window.VerdictAt(EditionInfo.Of(2002), Codes, "x", "the x element");
        Assert.NotNull(at2002);
        Assert.Equal((ConstructAvailability.Archaic, DiagnosticSeverity.Warning, EditionCodes.ObsoleteFlag),
            (at2002.Value.Availability, at2002.Value.Severity, at2002.Value.Code));
        Assert.Equal(new EditionFlag(EditionFlagKind.Archaic, "x", "the x element", 2002), at2002.Value.Flag);
        var at2014 = window.VerdictAt(EditionInfo.Of(2014), Codes, "x", "the x element");
        Assert.Equal(new EditionFlag(EditionFlagKind.Obsolete, "x", "the x element", 2014), at2014!.Value.Flag);
        Assert.False(window.IsInForceAt(2023));
    }
}
