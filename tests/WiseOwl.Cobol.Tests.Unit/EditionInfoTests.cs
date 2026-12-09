// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The rearch PHASE 02 edition leaf value types (<c>WiseOwl.Cobol.Editions</c>): <see cref="EditionInfo"/> is the
/// single immutable edition value (the one <c>DialectLevel</c> source), <see cref="EditionDiagnostic"/> +
/// <see cref="IDiagnosticSink"/> are the structured report channel. These assert the value semantics before the
/// registry moves onto them (P2.4).
/// </summary>
public sealed class EditionInfoTests
{
    [Theory]
    [InlineData(85, 18)]
    [InlineData(2002, 31)]
    [InlineData(2014, 31)]
    [InlineData(2023, 31)]
    public void MaxDigits_Is18AtLegacy_31At2002Plus(int year, int expected)
        => Assert.Equal(expected, EditionInfo.Of(year).MaxDigits);

    [Fact]
    public void Has_IsAtOrAfterIntroduction()
    {
        var ed = EditionInfo.Of(2014);
        Assert.True(ed.Has(85));
        Assert.True(ed.Has(2002));
        Assert.True(ed.Has(2014));
        Assert.False(ed.Has(2023));
    }

    [Fact]
    public void Latest_Is2023_Strict()
    {
        Assert.Equal(2023, EditionInfo.Latest.Year);
        Assert.False(EditionInfo.Latest.Permissive);
    }

    [Fact]
    public void Of_RejectsUnknownYear()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => EditionInfo.Of(2000));
        Assert.Throws<ArgumentOutOfRangeException>(() => EditionInfo.Of(0));
    }

    /// <summary>kb/Work PB6082: a <c>default(EditionInfo)</c> (Year 0, which no constructor validated) is refused at the first
    /// read of its year and by every question asked through it, rather than answering for an edition that does not exist; its
    /// text still prints, so an assertion message or a debugger can show it.</summary>
    [Fact]
    public void Default_IsRefusedAtTheFirstRead()
    {
        EditionInfo none = default;
        Assert.Throws<InvalidOperationException>(() => none.Year);
        Assert.Throws<InvalidOperationException>(() => none.Has(2002));
        Assert.Throws<InvalidOperationException>(() => none.MaxDigits);
        Assert.Throws<InvalidOperationException>(() => none.Cite("§1985:X.5.4.3 SR2", "§2023:14.9.14.3 SR2"));
        Assert.Equal("EditionInfo { Year = 0, Permissive = False }", none.ToString());
    }

    /// <summary>kb/Work PB6082: the one constructor is private, so the only way to an edition value is <see cref="EditionInfo.Of"/>
    /// (or <see cref="EditionInfo.Latest"/>), and a <c>with</c> expression can flip the permissive axis but not the year.</summary>
    [Fact]
    public void TheYearIsSetOnlyThroughOf()
    {
        var type = typeof(EditionInfo);
        Assert.Empty(type.GetConstructors());   // no public constructor: new EditionInfo(1999) does not compile
        Assert.Null(type.GetProperty(nameof(EditionInfo.Year))!.SetMethod);   // nor does `with { Year = 1999 }`
        var permissive = EditionInfo.Of(2014) with { Permissive = true };
        Assert.Equal(2014, permissive.Year);
        Assert.True(permissive.Permissive);
    }

    [Fact]
    public void Of_CarriesThePermissiveAxis()
    {
        Assert.True(EditionInfo.Of(2023, permissive: true).Permissive);
        Assert.False(EditionInfo.Of(2023).Permissive);
    }

    /// <summary>kb/Work PB6175: a rule an edition introduced stands for every earlier edition, and each later edition cites its
    /// own, so no edition prints an empty citation.</summary>
    [Theory]
    [InlineData(85, "ISO §2002:11.2.2 SR9", "ISO §2014:11.3.2 SR9")]
    [InlineData(2002, "ISO §2002:11.2.2 SR9", "ISO §2014:11.3.2 SR9")]
    [InlineData(2014, "ISO §2014:11.3.2 SR8", "ISO §2014:11.3.2 SR9")]
    [InlineData(2023, "ISO §2023:11.3.3 SR8", "ISO §2023:11.3.3 SR9")]
    public void CiteRuleFrom_TheIntroducingEditionStandsForTheEarlierOnes(int year, string from2002, string from2014)
    {
        var e = EditionInfo.Of(year);
        Assert.Equal(from2002, e.CiteRuleFrom2002("§2002:11.2.2 SR9", "§2023:11.3.3 SR8", y2014: "§2014:11.3.2 SR8"));
        Assert.Equal(from2014, e.CiteRuleFrom2014("§2014:11.3.2 SR9", "§2023:11.3.3 SR9"));
    }

    /// <summary>kb/Work PB6219: a construct COBOL-2014 removed cites its own rule at COBOL-85 and COBOL-2002, and at COBOL-2014 and
    /// COBOL-2023, whose texts no longer state it, the 2014 text that records the removal (the PADDING CHARACTER clause's
    /// §2014:E.2 item 19) — never the COBOL-2002 rule as though it still governed; the plain form carries no "ISO" lead-in.</summary>
    [Theory]
    [InlineData(85, "§1985:VII.2.7.4 GR6")]
    [InlineData(2002, "ISO §2002:12.3.4.3 GR1h")]
    [InlineData(2014, "ISO §2014:E.2 item 19")]
    [InlineData(2023, "ISO §2014:E.2 item 19")]
    public void CiteRuleRemoved2014_NamesTheRuleWhileTheEditionStatesItAndTheRemovalAfter(int year, string expected)
    {
        var e = EditionInfo.Of(year);
        Assert.Equal(expected, e.CiteRuleRemoved2014("§1985:VII.2.7.4 GR6", "§2002:12.3.4.3 GR1h", "§2014:E.2 item 19"));
        Assert.Equal(expected.Replace("ISO ", ""), e.CiteRemoved2014("§1985:VII.2.7.4 GR6", "§2002:12.3.4.3 GR1h", "§2014:E.2 item 19"));
    }

    /// <summary>kb/Work PB6219: <c>CiteFrom2014</c> is <c>CiteRuleFrom2014</c> without the lead-in, so the two agree at every edition.</summary>
    [Theory]
    [InlineData(85, "§2014:14.9.4.2 SR14")]
    [InlineData(2002, "§2014:14.9.4.2 SR14")]
    [InlineData(2014, "§2014:14.9.4.2 SR14")]
    [InlineData(2023, "§2023:14.9.4.3 SR14")]
    public void CiteFrom2014_IsTheIntroducingEditionsRuleForTheEarlierOnes(int year, string expected)
    {
        var e = EditionInfo.Of(year);
        Assert.Equal(expected, e.CiteFrom2014("§2014:14.9.4.2 SR14", "§2023:14.9.4.3 SR14"));
        Assert.Equal(EditionInfo.Designated(expected), e.CiteRuleFrom2014("§2014:14.9.4.2 SR14", "§2023:14.9.4.3 SR14"));
    }

    [Fact]
    public void EditionDiagnostic_And_Sink_CarryTheStructuredValue()
    {
        var captured = new List<EditionDiagnostic>();
        IDiagnosticSink sink = new ListSink(captured);
        var d = new EditionDiagnostic("COBOL0900", DiagnosticSeverity.Error, "invoke-2002",
            "INVOKE requires COBOL-2002", "statement in paragraph M", "ISO §2023:14.9.23");
        sink.Report(d);

        var got = Assert.Single(captured);
        Assert.Equal("COBOL0900", got.Code);
        Assert.Equal(DiagnosticSeverity.Error, got.Severity);
        Assert.Equal("invoke-2002", got.ConstructId);
    }

    private sealed class ListSink(List<EditionDiagnostic> sink) : IDiagnosticSink
    {
        public void Report(in EditionDiagnostic d) => sink.Add(d);
    }
}
