// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The citation the word-character screen records beside its refusal is the COBOL-word rule of the edition in force
/// (kb/Work PB7726). No channel prints the field, so it is read here, at the sink.</summary>
public sealed class WordCharacterCitationTests
{
    [Theory]
    [InlineData(2002, "ISO §2002:8.3.1.1; §2002:8.1.2.1 GR4")]
    [InlineData(2014, "ISO §2014:8.3.1.1; §2014:8.1.2.1 GR4")]
    [InlineData(2023, "ISO §2023:8.3.2.1; Annex B.3")]
    public void CheckWord_CitesTheRuleOfTheEditionInForce(int year, string expected)
    {
        var captured = new List<EditionDiagnostic>();

        // "The hyphen or underscore shall not appear as the first or last character in such words" (§2002:8.3.1.1).
        WordCharacterScreen.CheckWord("AB_", EditionInfo.Of(year), new ListSink(captured));

        Assert.Equal(expected, Assert.Single(captured).Citation);
    }

    private sealed class ListSink(List<EditionDiagnostic> sink) : IDiagnosticSink
    {
        public void Report(in EditionDiagnostic d) => sink.Add(d);
    }
}
