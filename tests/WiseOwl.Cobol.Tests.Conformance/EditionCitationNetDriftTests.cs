// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>Diagnostics whose citation is chosen by edition, compiled from their suite refusals: each names the rule of
/// the edition in force, and at COBOL-85 no later edition.</summary>
public sealed class EditionCitationNetDriftTests
{
    /// <summary>The 2023 arm reports a message whose clauses the code's descriptor does not name (kb/Work PB9337), and takes a clause for its
    /// subdivisions: COBOL0710 records §2023:14.9.18.3 and not §2023:14.9.4.3, and COBOL1627 records §2023:15 for the rules of every
    /// function. §2023:1 is no clause above §2023:14.9.18.3.</summary>
    [Theory]
    [InlineData("COBOL0710", "§2023:14.9.18.3 SR2", false)]
    [InlineData("COBOL0710", "§2023:14.9.18", false)]
    [InlineData("COBOL0710", "§2023:14.9.4.3 SR2", true)]
    [InlineData("COBOL0710", "§2023:1", true)]
    [InlineData("COBOL1627", "§2023:15.22.3", false)]
    [InlineData("COBOL1627", "§2023:14.9.4.3", true)]
    public void AMessageAt2023_CitesAClauseItsDescriptorNames(string code, string citation, bool reported) =>
        Assert.Equal(reported, EditionCitationNet.MisRecordedAt2023([$"P.cob(1,1): error {code}: a message (ISO {citation})"]).Count == 1);

    /// <summary>⛔ A MESSAGE THAT CITES BOTH A 1985 RULE AND A 2023 CLAUSE PASSES THE NET (a 1985 citation beside it is a way out), yet
    /// one arm of it can still name only the later edition: COBOL2318's switch-mnemonic arm, COBOL1639's unreserved-word arm and
    /// COBOL0862's START NOT EQUAL arm did. The net cannot tell such an arm from a message that quotes 2023 on purpose, so each arm that note
    /// closed is pinned here: the refusal's rendered diagnostic at --std 85 names no later edition at all.</summary>
    [Theory]
    [InlineData("pb6712-switch-mnemonic-as-condition", "COBOL2318")]
    [InlineData("pb6712-address-unreserved-receiver", "COBOL1639")]
    [InlineData("pb6761-alphabet-name-as-condition", "COBOL2318")]
    [InlineData("pb6746-use-before-reporting-not-a-report-group", "COBOL0897")]
    [InlineData("pb6712-start-not-equal", "COBOL0862")]
    public void AnArmClosedByPb6712_CitesNoLaterEditionAt85(string id, string code)
    {
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals[id], "85");
        var lines = result.Diagnostics.Errors().Concat(result.Diagnostics.Warnings()).Where(l => l.Code == code).ToList();
        Assert.NotEmpty(lines);
        Assert.All(lines, l =>
        {
            Assert.DoesNotContain("§2023", l.Message, StringComparison.Ordinal);
            Assert.Contains("§1985:", l.Message, StringComparison.Ordinal);
        });
    }

    /// <summary>⛔ COBOL2318's alphabet-name arm is edition-chosen in its prefix as well as its suffix: COBOL-85's class condition
    /// names a class-name only (§1985:VI.6.3.1.2), so the 85 text never says an alphabet-name forms a class condition, and it states what does.
    /// Every later edition's class condition takes an alphabet-name (§2002:8.8.4.1.3, §2014:8.8.4.1.3, §2023:8.8.4.4.2), and says so.</summary>
    [Theory]
    [InlineData("85", false)]
    [InlineData("2002", true)]
    [InlineData("2014", true)]
    [InlineData("2023", true)]
    public void AnAlphabetNameAsACondition_ClaimsAClassConditionOnlyWhereTheEditionHasOne(string edition, bool claims)
    {
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals["pb6761-alphabet-name-as-condition"], edition);
        var line = Assert.Single(result.Diagnostics.Errors(), l => l.Code == "COBOL2318");
        Assert.Equal(claims, line.Message.Contains("forms a class condition", StringComparison.Ordinal));
        if (!claims) Assert.Contains("is no class-name", line.Message, StringComparison.Ordinal);
    }

    /// <summary>⛔ USE BEFORE REPORTING naming no report group cites the rule of the edition in force: §1985:XIII.4.9.3 SR2,
    /// §2002:14.8.45.2 SR9, §2014:14.9.45.2 SR9, §2023:14.9.49.3 SR9.</summary>
    [Theory]
    [InlineData("85", "(§1985:XIII.4.9.3 SR2)")]
    [InlineData("2002", "(ISO §2002:14.8.45.2 SR9)")]
    [InlineData("2014", "(ISO §2014:14.9.45.2 SR9)")]
    [InlineData("2023", "(ISO §2023:14.9.49.3 SR9)")]
    public void AUseBeforeReportingNamingNoReportGroup_CitesTheRuleOfTheEdition(string edition, string cite)
    {
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals["pb6746-use-before-reporting-not-a-report-group"], edition);
        var line = Assert.Single(result.Diagnostics.Errors(), l => l.Code == "COBOL0897");
        Assert.EndsWith(cite, line.ToString().TrimEnd(), StringComparison.Ordinal);
    }

    /// <summary>⛔ TWO METHODS OF ONE NAME ARE WHAT EACH EDITION'S TEXT MAKES OF THEM (kb/Work PB7671). COBOL-2002 distinguishes methods by
    /// name alone, so a second definition breaks its scope rule: §2002:8.4.5.4 p2, "The methods declared in a class definition shall
    /// have unique method-names within that class definition", and p3, the same of an interface definition; it is no declined
    /// feature there. COBOL-2014 and COBOL-2023 ask unique method resolution signatures (§2014:8.4.5.4, §2023:8.4.6.5) and make
    /// overloading by signature the optional parametric polymorphism (§2014:A.4.9 item 3, §2023:A.4.10 item 3).</summary>
    [Theory]
    [InlineData("2002-SR-8_4_5_4-p2", "2002", new[] { "§2002:8.4.5.4 p2", "unique method-names" })]
    [InlineData("2002-SR-8_4_5_4-p3", "2002", new[] { "§2002:8.4.5.4 p3", "unique method-names" })]
    [InlineData("oo-parametric-polymorphism", "2002", new[] { "§2002:8.4.5.4 p2" })]
    [InlineData("oo-parametric-polymorphism", "2014", new[] { "§2014:8.4.5.4", "§2014:9.3.5.2", "§2014:3.2.6; Annex A.4.9 item 3" })]
    [InlineData("oo-parametric-polymorphism", "2023", new[] { "§2023:8.4.6.5", "§2023:9.3.5.3", "§2023:4.2.7; Annex A.4.10 item 3" })]
    public void TwoMethodsOfOneName_CiteTheScopeRuleOfTheEdition(string id, string edition, string[] cites)
    {
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals[id], edition);
        var line = Assert.Single(result.Diagnostics.Errors(), l => l.Code == "COBOL0822");
        foreach (var cite in cites) Assert.Contains(cite, line.ToString(), StringComparison.Ordinal);
        if (edition != "2023") Assert.DoesNotContain("§2023", line.Message, StringComparison.Ordinal);
        // COBOL-2002 has no optional parametric polymorphism to decline: its message names no annex.
        if (edition == "2002") Assert.DoesNotContain("Annex", line.Message, StringComparison.Ordinal);
    }

    /// <summary>⛔ A RULE THE EDITION PRINTS UNDER ITS OWN NUMBER IS CITED THERE (kb/Work PB7672). Each quotation checked with
    /// <c>cite.py --check</c> in its edition: a BY VALUE argument of a user-defined function, "argument-1 shall be of class numeric,
    /// object, or pointer" (§2002:8.4.2.2.2 SR8, §2014:8.4.2.2.2 SR10, §2023:8.4.3.2.3 SR10); an address-identifier as a receiver, "This
    /// identifier format shall not be specified as a receiving operand" (data-address §2002:8.4.2.11.2 SR5, §2014:8.4.2.11.2 SR6,
    /// §2023:8.4.3.11.3 SR5; function-address, a COBOL-2014 construct, §2014:8.4.2.12.2 SR3, §2023:8.4.3.12.3 SR3; program-address
    /// §2002:8.4.2.12.2 SR4, §2014:8.4.2.13.2 SR4, §2023:8.4.3.13.3 SR4); and an OPEN that shares with all others a file with no LOCK
    /// MODE clause, "the LOCK MODE clause shall be specified in the file control entry for file-name-1" (§2002:14.8.26.2 SR6,
    /// §2014:14.9.26.2 SR6, §2023:14.9.27.3 SR8); and an INHERITS name no REPOSITORY entry declares, "Class-name-2 shall be the name of a
    /// class specified in the REPOSITORY paragraph of this source element" (§2002:11.2.2 SR2, §2014:11.3.2 SR2, §2023:11.3.3 SR2);
    /// and the general format of a migration-flagging directive (kb/Work PB7766); and "National literals may be continued only with a
    /// floating literal continuation indicator" (§2002:6.2.4 p6, §2014:6.3.4 p6, §2023:6.3.5 p5; kb/Work PB7780); and READ PREVIOUS
    /// of a line-delimited file, a rule of COBOL-2023 and before it this implementation's limit (kb/Work PB7783); and the literal-1 of
    /// WRITE FILE and of REWRITE FILE, "shall not be a figurative constant", each statement's own rule (kb/Work PB8400); and, of the messages that cited no rule of their edition
    /// (kb/Work PB9336), the first entry of a report that is not at level 1, a WRITE FILE or REWRITE FILE without its FROM phrase, a date and
    /// time format that is no literal, a COPY statement whose library text or library is not there or that copies itself, and a SUM clause that
    /// adds the counter of a higher control level.</summary>
    [Theory]
    [InlineData("2002-SR-8_4_2_2_2-8", "2002", "COBOL1554", "(ISO §2002:8.4.2.2.2 SR8)")]
    [InlineData("udf-by-value-arg-class", "2002", "COBOL1554", "(ISO §2002:8.4.2.2.2 SR8)")]
    [InlineData("udf-by-value-arg-class", "2014", "COBOL1554", "(ISO §2014:8.4.2.2.2 SR10)")]
    [InlineData("udf-by-value-arg-class", "2023", "COBOL1554", "(ISO §2023:8.4.3.2.3 SR10)")]
    [InlineData("gn1-data-address-receiving-initialize", "2002", "COBOL3979", "(ISO §2002:8.4.2.11.2 SR5)")]
    [InlineData("gn1-data-address-receiving-initialize", "2014", "COBOL3979", "(ISO §2014:8.4.2.11.2 SR6)")]
    [InlineData("gn1-data-address-receiving-initialize", "2023", "COBOL3979", "(ISO §2023:8.4.3.11.3 SR5)")]
    [InlineData("pb1551-function-address-receiving", "2014", "COBOL3979", "(ISO §2014:8.4.2.12.2 SR3)")]
    [InlineData("pb1551-function-address-receiving", "2023", "COBOL3979", "(ISO §2023:8.4.3.12.3 SR3)")]
    [InlineData("l1m7-program-address-receiving", "2002", "COBOL3979", "(ISO §2002:8.4.2.12.2 SR4)")]
    [InlineData("l1m7-program-address-receiving", "2014", "COBOL3979", "(ISO §2014:8.4.2.13.2 SR4)")]
    [InlineData("l1m7-program-address-receiving", "2023", "COBOL3979", "(ISO §2023:8.4.3.13.3 SR4)")]
    [InlineData("g2002_open_sharing_all_clause_no_lock_refused", "2002", "COBOL5994", "(ISO §2002:14.8.26.2 SR6)")]
    [InlineData("g2002_open_sharing_all_phrase_no_lock_refused", "2002", "COBOL5994", "(ISO §2002:14.8.26.2 SR6)")]
    [InlineData("g2002_open_sharing_all_clause_no_lock_refused", "2014", "COBOL5994", "(ISO §2014:14.9.26.2 SR6)")]
    [InlineData("g2002_open_sharing_all_clause_no_lock_refused", "2023", "COBOL5994", "(ISO §2023:14.9.27.3 SR8)")]
    [InlineData("pb1086-inherits-class-not-in-repository", "2002", "COBOL0821", "(ISO §2002:11.2.2 SR2; ISO §2002:8.4.5.3)")]
    [InlineData("pb1086-inherits-class-not-in-repository", "2014", "COBOL0821", "(ISO §2014:11.3.2 SR2; ISO §2014:8.4.5.3)")]
    [InlineData("pb1086-inherits-class-not-in-repository", "2023", "COBOL0821", "(ISO §2023:11.3.3 SR2; ISO §2023:8.4.6.4)")]
    [InlineData("pb5600-flag85-trailing-text", "2002", "COBOL1622", "(ISO §2002:7.2.11.1)")]
    [InlineData("pb5600-flag85-trailing-text", "2014", "COBOL1622", "(ISO §2014:7.3.12.1)")]
    [InlineData("pb5600-flag-native-arithmetic-option-word", "2002", "COBOL1622", "(ISO §2002:7.2.12.1)")]
    [InlineData("pb5600-flag-native-arithmetic-option-word", "2014", "COBOL1622", "(ISO §2014:7.3.13.1)")]
    [InlineData("pb1374-flag02-all-repeated", "2014", "COBOL1622", "(ISO §2014:7.3.11.1)")]
    [InlineData("pb1374-flag02-all-repeated", "2023", "COBOL1622", "(ISO §2023:7.3.14.2)")]
    [InlineData("pb7783-read-previous-line-delimited-refused", "2002", "COBOL1720", "DOC-A.1-150; the PREVIOUS phrase is processor-dependent, ISO §2002:B.3 item 25)")]
    [InlineData("pb7783-read-previous-line-delimited-refused", "2014", "COBOL1720", "DOC-A.1-150; the PREVIOUS phrase is processor-dependent, ISO §2014:A.3 item 33)")]
    [InlineData("pb7783-read-previous-line-delimited-refused", "2023", "COBOL1720", "(ISO §2023:14.9.30.3 SR7)")]
    [InlineData("pb1492-national-literal-fixed-continuation", "2002", "COBOL2685", "(ISO §2002:6.2.4 p6)")]
    [InlineData("pb1492-national-literal-fixed-continuation", "2014", "COBOL2685", "(ISO §2014:6.3.4 p6)")]
    [InlineData("pb1492-national-literal-fixed-continuation", "2023", "COBOL2685", "(ISO §2023:6.3.5 p5)")]
    [InlineData("pb8400-write-file-literal-cites-write", "2002", "COBOL7352", "(ISO §2002:14.8.47.2 SR7b)")]
    [InlineData("pb8400-write-file-literal-cites-write", "2014", "COBOL7352", "(ISO §2014:14.9.47.2 SR7b)")]
    [InlineData("pb8400-write-file-literal-cites-write", "2023", "COBOL7352", "(ISO §2023:14.9.51.3 SR7b)")]
    [InlineData("pb8400-rewrite-file-literal-cites-rewrite", "2002", "COBOL7352", "(ISO §2002:14.8.33.2 SR10b)")]
    [InlineData("pb8400-rewrite-file-literal-cites-rewrite", "2014", "COBOL7352", "(ISO §2014:14.9.33.2 SR9b)")]
    [InlineData("pb8400-rewrite-file-literal-cites-rewrite", "2023", "COBOL7352", "(ISO §2023:14.9.35.3 SR10b)")]
    [InlineData("l1m8-report-first-entry-not-level-1", "85", "COBOL2772", "(§1985:XIII.3.9.3 SR4a: \"The first entry that describes a report group must be a format 1 entry\")")]
    [InlineData("l1m8-report-first-entry-not-level-1", "2002", "COBOL2772", "(ISO §2002:13.13.2 SR4: \"The first entry that follows a report description entry shall be a level 1 entry.\")")]
    [InlineData("l1m8-report-first-entry-not-level-1", "2014", "COBOL2772", "(ISO §2014:13.15.2 SR4: \"The first entry that follows a report description entry shall be a level 1 entry.\")")]
    [InlineData("l1m8-report-first-entry-not-level-1", "2023", "COBOL2772", "(ISO §2023:13.15.3 SR4: \"The first entry that follows a report description entry shall be a level 1 entry.\")")]
    [InlineData("fd-write-file-without-from", "2002", "COBOL7351", "(ISO §2002:14.8.47.2 SR7)")]
    [InlineData("fd-write-file-without-from", "2014", "COBOL7351", "(ISO §2014:14.9.47.2 SR7)")]
    [InlineData("fd-write-file-without-from", "2023", "COBOL7351", "(ISO §2023:14.9.51.3 SR7)")]
    [InlineData("fd-rewrite-file-without-from", "2002", "COBOL7351", "(ISO §2002:14.8.33.2 SR10)")]
    [InlineData("fd-rewrite-file-without-from", "2014", "COBOL7351", "(ISO §2014:14.9.33.2 SR9)")]
    [InlineData("fd-rewrite-file-without-from", "2023", "COBOL7351", "(ISO §2023:14.9.35.3 SR10)")]
    [InlineData("l1-formatted-date-format-not-literal", "2014", "COBOL1517", "(ISO §2014:15.35.2 AR1)")]
    [InlineData("l1-formatted-date-format-not-literal", "2023", "COBOL1517", "(ISO §2023:15.39.3 AR1)")]
    [InlineData("pb1355-library-text-not-found", "85", "COBOL3620", "(§1985:XII.2.4 GR2)")]
    [InlineData("pb1355-library-text-not-found", "2002", "COBOL3620", "(ISO §2002:7.1.2.3 GR1)")]
    [InlineData("pb1355-library-not-available", "2014", "COBOL3620", "(ISO §2014:7.2.2.3 GR2)")]
    [InlineData("pb1355-library-not-available", "2023", "COBOL3620", "(ISO §2023:7.2.3.4 GR2)")]
    [InlineData("2014-GR-7_2_2_3-13", "2014", "COBOL3621", "(ISO §2014:7.2.2.3 GR13)")]
    [InlineData("c13n2-sum-counter-of-higher-footing-85", "85", "COBOL2731", "(§1985:XIII.3.19.3 SR1)")]
    [InlineData("pb2490-debugging-line-between-literal-parts-source", "2002", "COBOL3473", "(ISO §2002:6.2.4 p8)")]
    [InlineData("pb2490-debugging-line-between-literal-parts-source", "2014", "COBOL3473", "(ISO §2014:6.3.4 p8)")]
    [InlineData("pb2490-debugging-line-between-literal-parts-source", "2023", "COBOL3473", "(ISO §2023:6.3.5 p7)")]
    public void ARuleTheEditionNumbersItsOwnWay_IsCitedByItsNumberThere(string id, string edition, string code, string cite)
    {
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals[id], edition);
        var line = Assert.Single(result.Diagnostics.Errors(), l => l.Code == code);
        Assert.Contains(cite, line.ToString(), StringComparison.Ordinal);
        if (edition != "2023") Assert.DoesNotContain("§2023", line.Message, StringComparison.Ordinal);
        if (edition != "2002") Assert.DoesNotContain("§2002", line.Message, StringComparison.Ordinal);
    }

    /// <summary>⛔ AT 2002 AND 2014 A MESSAGE CITES NO LATER EDITION AT ALL (kb/Work PB7540; P2.3a's "never half in one edition's
    /// numbers"): its own edition's citation beside a later one is an offence, and so is a later one alone. An edition gate and a
    /// code with a recorded reason are not.</summary>
    [Theory]
    [InlineData("2002", "error COBOL9999: x (ISO §2002:8.5.3)", false)]
    [InlineData("2002", "error COBOL9999: x (ISO §2023:8.5.3.1)", true)]
    [InlineData("2002", "error COBOL9999: x (ISO §2002:8.5.3; ISO §2023:8.5.3.1)", true)]
    [InlineData("2002", "error COBOL9999: x (§2002:8.5.3; §2014:8.5.3)", true)]
    [InlineData("2002", "error COBOL9999: x (ISO/IEC 1989:2023)", true)]
    [InlineData("2014", "error COBOL9999: x (ISO §2014:8.5.3; ISO §2023:8.5.3.1)", true)]
    [InlineData("2014", "error COBOL9999: x (ISO §2014:8.5.3; ISO §2002:8.5.3)", false)]
    [InlineData("2014", "error COBOL9999: x requires COBOL-2023 (targeting COBOL-2014) (ISO §2023:8.5.3.1)", false)]
    [InlineData("2002", "warning COBOL0903: x (ISO §2002:G.1 item 1; removed, ISO §2014:E.2 item 19)", false)]
    public void ALaterEditionCitationAt2002Or2014_IsAnOffence(string edition, string line, bool offends) =>
        Assert.Equal(offends, EditionCitationNet.OffencesAt([line], edition).Count == 1);

    /// <summary>⛔ AT EVERY EDITION A MESSAGE CITES A RULE OF THAT EDITION: none at all is an offence, and so is another edition's alone. An
    /// edition gate, a code with a recorded reason at the edition and a code that no rule stands behind are not.</summary>
    [Theory]
    [InlineData("85", "error COBOL2772: report group entry before any 01-level entry", true)]
    [InlineData("2002", "error COBOL2772: report group entry before any 01-level entry", true)]
    [InlineData("2014", "error COBOL2772: report group entry before any 01-level entry", true)]
    [InlineData("2023", "error COBOL2772: report group entry before any 01-level entry", true)]
    [InlineData("2023", "error COBOL2772: x (ISO §2023:13.15.3 SR4)", false)]
    [InlineData("2023", "error COBOL2772: x (ISO §2014:13.15.2 SR4)", true)]
    [InlineData("2014", "error COBOL2772: x (ISO §2002:13.13.2 SR4)", true)]
    [InlineData("2002", "error COBOL9999: x (ISO/IEC 1989:2002 13.13.2 SR4)", true)]
    [InlineData("85", "error COBOL9999: x (X3.23-1985 syntax rule 4)", true)]
    [InlineData("85", "error COBOL9999: x (§1989:A-88 SR1)", false)]
    [InlineData("85", "error COBOL7351: x (ISO §2002:14.8.47.2 SR7)", false)]
    [InlineData("2023", "error COBOL0900: x requires COBOL-2027 (targeting COBOL-2023)", false)]
    [InlineData("2023", "error COBOL0001: cannot parse construct near '+'", false)]
    [InlineData("2023", "error COBOL6169: x (ISO §2002:A.1.2.2)", false)]
    [InlineData("2002", "error COBOL6169: x", true)]
    public void AMessageThatCitesNoRuleOfItsEdition_IsAnOffence(string edition, string line, bool offends) =>
        Assert.Equal(offends, EditionCitationNet.UncitedAt([line], edition).Count == 1);

    public static TheoryData<string> CodesWithNoRule() => [.. EditionCitationNet.NoRule.Keys];

    /// <summary>A code no rule stands behind is one a message still needs: its witness refusal draws a line of that code that cites no
    /// rule of the edition.</summary>
    [Theory]
    [MemberData(nameof(CodesWithNoRule))]
    public void ACodeWithNoRule_IsStillNeeded(string code)
    {
        var recorded = EditionCitationNet.NoRule[code];
        Assert.NotEmpty(recorded.Reason);
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals[recorded.Witness], recorded.Edition);
        Assert.Contains(result.Diagnostics.Errors().Concat(result.Diagnostics.Warnings()),
            l => EditionCitationNet.CodeOf(l.ToString()) == code && !EditionCitationNet.CitesARuleOf(l.ToString(), recorded.Edition));
    }

    public static TheoryData<string, string> RecordedReasons()
    {
        var data = new TheoryData<string, string>();
        foreach (var (edition, codes) in EditionCitationNet.Recorded)
            foreach (var code in codes.Keys) data.Add(edition, code);
        return data;
    }

    /// <summary>A recorded reason is one a message still needs: its witness refusal draws a line of that code that cites a later
    /// edition, or that cites no rule of the edition in force. A code is either recorded or in the open sweep, never both.</summary>
    [Theory]
    [MemberData(nameof(RecordedReasons))]
    public void ARecordedReason_IsStillNeeded(string edition, string code)
    {
        var recorded = EditionCitationNet.Recorded[edition][code];
        Assert.NotEmpty(recorded.Reason);
        Assert.False(EditionCitationNet.OpenSweep.TryGetValue(edition, out var open) && open.Contains(code));
        var result = ConformanceSuiteRunner.CompileRefusal(SuiteManifest.Manifest.Refusals[recorded.Witness], edition);
        Assert.Contains(result.Diagnostics.Errors().Concat(result.Diagnostics.Warnings()),
            l => EditionCitationNet.CodeOf(l.ToString()) == code
                && (!EditionCitationNet.CitesARuleOf(l.ToString(), edition) || EditionCitationNet.CitesALaterEditionAt(l.ToString(), edition)));
    }

    /// <summary>The net's vocabulary arm: a message at 85 that offers a national literal is an offence, the same message at 2002 is not; what the
    /// program wrote between apostrophes is not asked, nor is a compilation whose edition gate speaks.</summary>
    [Theory]
    [InlineData("85", "p.cob(1,1): error COBOL2405: the operand shall be an alphanumeric or national literal", 1)]
    [InlineData("2002", "p.cob(1,1): error COBOL2405: the operand shall be an alphanumeric or national literal", 0)]
    [InlineData("85", "p.cob(1,1): error COBOL2405: 'NATIONAL' is not a file-name", 0)]
    [InlineData("85", "p.cob(1,1): error COBOL0900: a national literal requires COBOL-2002 (targeting COBOL-85)", 0)]
    [InlineData("85", "p.cob(1,1): error COBOL1547: COBOL-85 has no constant-name to stand for one", 0)]
    [InlineData("2002", "p.cob(1,1): error COBOL2713: the item shall not be a dynamic-length elementary item", 1)]
    [InlineData("2014", "p.cob(1,1): error COBOL2713: the item shall not be a dynamic-length elementary item", 0)]
    public void AMessageThatNamesAFacilityOfALaterEdition_IsAnOffence(string edition, string line, int offences) =>
        Assert.Equal(offences, EditionCitationNet.NamesALaterFacilityAt([line], edition).Count);
}
