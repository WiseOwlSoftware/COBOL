// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A DIAGNOSTIC CITES THE RULE OF THE EDITION IT IS COMPILED UNDER, NEVER A RULE ANOTHER EDITION NUMBERS (the kb/Work PB4950 rule). <c>CiteRuleArgumentDriftTests</c> reads the SOURCE (no citing call writes another edition's rule as an edition's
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
    /// REPOSITORY paragraph" (§2002:14.1.2 SR9), numbered as §2014:14.2.2 SR9 and §2023:14.2.2 SR9.</summary>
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

    /// <summary>kb/Work PB7022: the PROGRAM-ID clause's syntax rules are numbered alike in every edition (§2002:11.9.2, §2014:11.10.2,
    /// §2023:11.10.3); each message cites the clause of the edition compiled at.</summary>
    [Theory]
    [InlineData(2002, "§2002:11.9.2")]
    [InlineData(2014, "§2014:11.10.2")]
    [InlineData(2023, "§2023:11.10.3")]
    public void ProgramIdClauseRules_CiteTheirEditionsClause(int edition, string clause)
    {
        const string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB7022R RECURSIVE.\n       PROCEDURE DIVISION.\n"
            + "           STOP RUN.\n       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB7022I AS \"X\" INITIAL.\n"
            + "       PROCEDURE DIVISION.\n           GOBACK.\n       END PROGRAM PB7022I.\n       END PROGRAM PB7022R.\n";
        var errors = EditionHarness.CompileFull(source, edition).Errors;
        Assert.Contains(errors, e => e.Contains("COBOL2755", StringComparison.Ordinal) && e.Contains($"(ISO {clause} SR5)", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.Contains("COBOL1795", StringComparison.Ordinal) && e.Contains($"(ISO {clause} SR2)", StringComparison.Ordinal));
    }

    /// <summary>kb/Work PB7022: the end-marker rules are numbered alike in every edition (§2002:10.6.2, §2014:10.7.2, §2023:10.7.3),
    /// the function-name rule included (SR7); each message cites its edition's clause.</summary>
    [Theory]
    [InlineData(2002, "§2002:10.6.2")]
    [InlineData(2014, "§2014:10.7.2")]
    [InlineData(2023, "§2023:10.7.3")]
    public void EndMarkerRules_CiteTheirEditionsClause(int edition, string clause)
    {
        const string source = "       IDENTIFICATION DIVISION.\n       FUNCTION-ID. PB7022F.\n       PROCEDURE DIVISION.\n"
            + "           GOBACK.\n       END FUNCTION PB7022G.\n";
        Assert.Contains($"(ISO {clause} SR7)", Rendered(source, edition, "COBOL2793"));
    }

    /// <summary>kb/Work PB7022: OCCURS DYNAMIC is COBOL-2014's, so below it the edition gate (COBOL0900) refuses the phrase and the
    /// phrase's own rules (§2014:13.18.38.2 SR30) are not asked; at 2014 and 2023 COBOL1523 cites its edition's rule.</summary>
    [Theory]
    [InlineData(2002, null)]
    [InlineData(2014, "§2014:13.18.38.2 SR30")]
    [InlineData(2023, "§2023:13.18.38.3 SR30")]
    public void OccursDynamicRules_BelowCobol2014_TheEditionGateAloneSpeaks(int edition, string? citation)
    {
        const string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB7022D.\n       DATA DIVISION.\n"
            + "       WORKING-STORAGE SECTION.\n       01 CAP1 PIC 9.\n       01 T.\n"
            + "          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP1.\n       PROCEDURE DIVISION.\n           STOP RUN.\n";
        var errors = EditionHarness.CompileFull(source, edition).Errors;
        if (citation is null)
        {
            Assert.Contains(errors, e => e.Contains("COBOL0900", StringComparison.Ordinal));
            Assert.DoesNotContain(errors, e => e.Contains("COBOL1523", StringComparison.Ordinal));
        }
        else
            Assert.Contains(errors, e => e.Contains("COBOL1523", StringComparison.Ordinal) && e.Contains($"(ISO {citation})", StringComparison.Ordinal));
    }
}
