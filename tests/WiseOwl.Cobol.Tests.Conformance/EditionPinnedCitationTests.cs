// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A DIAGNOSTIC CITES THE RULE OF THE EDITION IT IS COMPILED UNDER, NEVER A RULE ANOTHER EDITION NUMBERS (kb/Work PB6219, the
/// PB4950 rule). <c>CiteRuleArgumentDriftTests</c> reads the SOURCE (no citing call writes another edition's rule as an edition's
/// text); these tests read the RENDERED message at each edition for the sites that pinned the 2023 text: the uniqueness-of-reference
/// rule (§2002:8.4.1, §2014:8.4.1, §2023:8.4.2.1), the procedure division header's RAISING phrase, GOBACK RAISING's object and
/// EC-USER rules, the REPOSITORY EXPANDS phrase's rules and the PERFORM VARYING FROM index-name rule that COBOL-85 numbers SR8.
/// Each expected citation is the one <c>cite.py --check</c> placed in its edition's own text.
/// </summary>
public sealed class EditionPinnedCitationTests
{
    private static string Rendered(string source, int edition, string code) =>
        EditionHarness.CompileFull(source, edition).Errors.FirstOrDefault(e => e.Contains(code, StringComparison.Ordinal))
        ?? throw new Xunit.Sdk.XunitException($"--std {edition}: no {code} among the diagnostics");

    [Theory]
    [InlineData(2002, "§2002:8.4.1:")]
    [InlineData(2014, "§2014:8.4.1:")]
    [InlineData(2023, "§2023:8.4.2.1:")]
    public void UniquenessOfReference_CitesItsEditionsRule(int edition, string citation)
    {
        const string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6219A.\n       PROCEDURE DIVISION.\n"
            + "       M-P.\n           DISPLAY NOSUCH.\n           STOP RUN.\n";
        string message = Rendered(source, edition, "COBOL1639");
        Assert.Contains(citation, message);
        Assert.DoesNotContain(edition == 2023 ? "§2002:" : "§2023:", message);
    }

    [Theory]
    [InlineData(2002, "§2002:14.1.2 SR7")]
    [InlineData(2014, "§2014:14.2.2 SR7")]
    [InlineData(2023, "§2023:14.2.2 SR7")]
    public void ProcedureHeaderRaising_CitesItsEditionsSyntaxRule(int edition, string citation)
    {
        const string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6219B.\n"
            + "       PROCEDURE DIVISION RAISING EC-SIZE.\n       M-P.\n           GOBACK.\n";
        string message = Rendered(source, edition, "COBOL0858");
        Assert.Contains(citation, message);
        Assert.Single(System.Text.RegularExpressions.Regex.Matches(message, "§20(02|14|23):").Cast<System.Text.RegularExpressions.Match>());
    }

    /// <summary>An unknown RAISING name is none of the phrase's three alternatives, so the message cites SR7 through SR9 in every
    /// edition: COBOL-2002 states the interface-name-1 rule too, "Interface-name-1 shall be the name of an interface specified in the
    /// REPOSITORY paragraph" (§2002:14.1.2 SR9), numbered as §2014:14.2.2 SR9 and §2023:14.2.2 SR9 (the branch review's R1-1).</summary>
    [Theory]
    [InlineData(2002, "§2002:14.1.2 SR7–SR9")]
    [InlineData(2014, "§2014:14.2.2 SR7–SR9")]
    [InlineData(2023, "§2023:14.2.2 SR7–SR9")]
    public void ProcedureHeaderRaisingUnknownName_CitesSr7ThroughSr9(int edition, string citation)
    {
        const string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6219R.\n"
            + "       PROCEDURE DIVISION RAISING NOSUCHNAME.\n       M-P.\n           GOBACK.\n";
        string message = Rendered(source, edition, "COBOL0858");
        Assert.Contains(citation, message);
    }

    [Theory]
    [InlineData(2002, "§2002:14.8.13.3 GR3b")]
    [InlineData(2014, "§2014:14.9.13.3 GR3b")]
    [InlineData(2023, "§2023:14.9.18.4 GR1b.2")]
    public void GobackRaisingNull_CitesTheEditionsExceptionObjectRule(int edition, string citation)
    {
        const string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6219C.\n       PROCEDURE DIVISION.\n"
            + "       M-P.\n           GOBACK RAISING NULL.\n";
        string message = Rendered(source, edition, "COBOL4211");
        Assert.Contains(citation, message);
        Assert.DoesNotContain("GR1 b) 2.", message);
    }

    [Theory]
    [InlineData(2002, "§2002:14.5.12.1.5 Table 14")]
    [InlineData(2014, "§2014:14.6.12.1.5 Table 14")]
    [InlineData(2023, "§2023:14.6.13.1.6 Table 13")]
    public void GobackRaisingEcUser_CitesTheEditionsExceptionNameTable(int edition, string citation)
    {
        const string source = ">>TURN EC-USER-FOO CHECKING ON\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6219D.\n"
            + "       PROCEDURE DIVISION.\n       M-P.\n           GOBACK RAISING EXCEPTION EC-USER-FOO.\n";
        string message = Rendered(source, edition, "COBOL0717");
        Assert.Contains(citation, message);
    }

    [Theory]
    [InlineData(2002, "§2002:12.2.7.2 SR4", "§2002:12.2.7.3 GR5")]
    [InlineData(2014, "§2014:12.3.7.2 SR4", "§2014:12.3.7.3 GR5")]
    [InlineData(2023, "§2023:12.3.8.3 SR4", "§2023:12.3.8.4 GR5")]
    public void ExpandsPhrase_CitesItsEditionsRepositoryRules(int edition, string sameRepository, string expansion)
    {
        const string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6219E.\n       ENVIRONMENT DIVISION.\n"
            + "       CONFIGURATION SECTION.\n       REPOSITORY.\n           CLASS BOXX EXPANDS BOXQ USING ELEM.\n"
            + "       PROCEDURE DIVISION.\n       M-P.\n           STOP RUN.\n";
        var errors = EditionHarness.CompileFull(source, edition).Errors.Where(e => e.Contains("COBOL2240", StringComparison.Ordinal)).ToList();
        Assert.Contains(errors, e => e.Contains(sameRepository, StringComparison.Ordinal));
        Assert.Contains(errors, e => e.Contains(expansion, StringComparison.Ordinal));
        Assert.DoesNotContain(errors, e => e.Contains(edition == 2023 ? "§2002:" : "§2023:", StringComparison.Ordinal));
    }

    [Fact]
    public void PerformVaryingFromIndexName_AtCobol85_CitesSr8OfTheAnsiRule()
    {
        const string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB6219F.\n       DATA DIVISION.\n"
            + "       WORKING-STORAGE SECTION.\n       01 T.\n          05 E OCCURS 5 INDEXED BY IX PIC X.\n"
            + "       77 N PIC 9.\n       PROCEDURE DIVISION.\n       M-P.\n"
            + "           PERFORM VARYING N FROM IX BY 1.5 UNTIL N > 5\n               DISPLAY N\n           END-PERFORM.\n"
            + "           STOP RUN.\n";
        string message = Rendered(source, 85, "COBOL2120");
        Assert.Contains("§1985:VI.6.21.3 SR8c", message);
        Assert.DoesNotContain("§2023:", message);
    }
}
