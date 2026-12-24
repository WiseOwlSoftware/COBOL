// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// THE witnesses for the <c>DOCUMENTED-NON-SUPPORT</c> traceability rows whose facility is ACCEPT-INERT — the
/// half of that verdict that is easy to skip. <c>tests/version-matrix/inventory-schema.json</c> is explicit:
/// "The notes field carries the decision reference; closing still needs a test proving we <b>diagnose</b> (or,
/// where the departure is a reported VALUE rather than a rejected construct, that the documented behaviour is
/// what actually happens) rather than silently miscompile." A declined facility a program can still write and
/// get a clean, silent compile out of is not declined — it is undiagnosed, and nothing else in the battery can
/// tell those apart.
///
/// <para>⛔ WHY THESE ARE NOT GOLDENS. The facilities left in this class are declined <b>ACCEPT-INERT</b>, so
/// their named diagnostics are <b>warnings</b> (COBOL1778, COBOL2424, docs/CONFORMANCE.md §1): the positive corpus
/// asserts a program COMPILES and byte-matches its <c>.out</c> and never looks at the warning channel, and the
/// negative corpus requires the compile to FAIL, which a warning does not. So a corpus golden can pin the
/// INERTNESS half and only a compile-diagnostic assertion can pin the DECLINE half. Each test below therefore
/// reads the SAME source the corpus runs — one source of truth for both halves — and adds the assertion the
/// corpus structurally cannot make. (feedback_green_test_can_hold_a_gap_open: a warning nothing asserts reads
/// as implemented support.)</para>
///
/// <para>⛔ SCREEN HANDLING (Annex A.4.2) IS NOT WITNESSED HERE, and its absence is the point. An accept-inert WARNING
/// is the wrong posture: A.4.1 — "An implementation shall accept the syntax and provide the functionality for an
/// optional element only when support for that language element is claimed by the implementor" — is a
/// prohibition on ACCEPTING, so an unclaimed A.4 module is REFUSED, not warned. The whole module is now an
/// ERROR by name (COBOL1560 data/environment surface, COBOL1707 procedure surface) through the one funnel
/// <see cref="WiseOwl.Cobol.Compiler.Binding.ScreenFacility"/>, which puts its witnesses where a refusal belongs: the NEGATIVE
/// refusals, 41 programs <c>a42-*</c> under <c>conformance-suite/wiseowl/cases/</c>, each refusal's expected text
/// naming the construct as well as the code. <c>ScreenFacilityConstructDriftTests</c> holds that coverage complete against
/// <c>CobolScreen.g4</c>. Adding a screen test back here would need it to COMPILE, which is exactly what the
/// module must not do.</para>
///
/// <para>THE SPEC BASIS, per remaining facility. (Commit, rollback, VALIDATE and asynchronous messaging are built
/// facilities, so no fact here witnesses them.) The OPTIONS FLOAT-DECIMAL clause (A.3
/// item 13) is processor-dependent, so its warning (COBOL2424) is a §2023:4.2.6 ¶3
/// obligation; kb/Work R43 made the rows conditioned solely on them derived verdicts that these facts witness. </para>
/// </summary>
public sealed class DocumentedNonSupportWitnessTests
{
    private const string RecordDelimiterNonSupport = "COBOL1778";   // RECORD DELIMITER STANDARD-1 — A.3 item 26
    private const string FloatDecimalClauseNonSupport = "COBOL2424"; // OPTIONS FLOAT-DECIMAL — A.3 items 13, 19

    /// <summary>The conformance-suite test's source text — the witness and the suite run the SAME file.</summary>
    private static string Golden(string id) => File.ReadAllText(TestRepo.SuiteCase(id));

    /// <summary>The recognize-and-warn contract: at every named edition the source COMPILES (the facility is
    /// declined ACCEPT-INERT, not refused) and the NAMED non-support diagnostic rides the non-failing
    /// channel.</summary>
    private static void AssertRecognizedAndNamed(string source, string code, params int[] editions)
    {
        foreach (int edition in editions)
        {
            var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, format: TestSourceFormat.OfSuiteCase(source));
            Assert.True(ok, $"--std {edition}: an ACCEPT-INERT declined facility must still COMPILE "
                + $"(docs/CONFORMANCE.md §1): {string.Join("\n", errors)}");
            EditionHarness.AssertHasDiagnostic(warnings, code);
        }
    }

    /// <summary>RECORD DELIMITER STANDARD-1 → COBOL1778, at EVERY edition (the clause is in the '85 file control entry
    /// and every edition since). §2023:4.2.6 ¶3 compels the warning: Annex A.3 item 26 makes the phrase
    /// processor-dependent and §2023:12.4.5.11.4 GR2 makes its medium a tape drive this implementation has none of. The
    /// other arm, feature-name-1, is PROVIDED: BINARY-SEQUENTIAL and LINE-SEQUENTIAL select their
    /// methods and draw nothing (<see cref="RecordDelimiterImplementorName_DrawsNoWarning"/>).
    /// <para>⛔ THE ASSERTION IS ON THE ARM, NOT ON THE CODE: each fact demands the diagnostic that quotes ITS OWN
    /// clause spelling back, which is exactly the `seen` half <see cref="WiseOwl.Cobol.Compiler.Binding.EditionContext.Declined"/>
    /// composes at the site, so a warning on another file cannot pass for it.</para>
    /// <para>⚠ The golden's <c>.out</c> pins INERTNESS only and cannot pin the decline: §2023:12.4.5.11.4 GR1 —
    /// "Any method used shall not be reflected in the record area or the record size used within the function,
    /// method, or program" — means a conforming processor honouring STANDARD-1 and this one ignoring it print
    /// the SAME lengths. Only the compile-time name discriminates.</para></summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RecordDelimiterStandard1_NamedNonSupportWarning_PinnedToSpec(int edition) =>
        AssertArmNamed(edition, "RECORD DELIMITER IS STANDARD-1");

    /// <summary>The feature-name-1 arm of the same required choice is not declined: file F2 of the golden
    /// names BINARY-SEQUENTIAL, the implementor-name of the method every record sequential file has
    /// (docs/CONFORMANCE.md DOC-A.1-150), so it compiles with no COBOL1778 naming it, and its records read back as
    /// the other three files' do.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RecordDelimiterImplementorName_DrawsNoWarning(int edition)
    {
        string source = Golden("pb292_record_delimiter_witness");
        Assert.Contains("RECORD DELIMITER IS BINARY-SEQUENTIAL", source, StringComparison.Ordinal);
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, format: TestSourceFormat.OfSuiteCase(source));
        Assert.True(ok, $"--std {edition}: {string.Join("\n", errors)}");
        Assert.DoesNotContain(warnings, w => w.Contains("on file 'F2'", StringComparison.OrdinalIgnoreCase));
    }

    /// <summary>The same STANDARD-1 arm written WITHOUT the optional word. §2023:12.4.5.11.2's printed diagram
    /// underlines RECORD, DELIMITER and STANDARD-1 and leaves IS unmarked, so `RECORD DELIMITER STANDARD-1` is
    /// the same clause and must draw the same decline — a decline keyed on the optional word would be a
    /// spelling test wearing a conformance test's clothes.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RecordDelimiterOptionalWordOmitted_NamedNonSupportWarning_PinnedToSpec(int edition) =>
        AssertArmNamed(edition, "RECORD DELIMITER STANDARD-1");

    /// <summary>⛔ THE COMPLEMENT (feedback_measure_the_selectors_complement). The two STANDARD-1 facts above prove the
    /// warning FIRES; this one proves it fires on the declined PHRASE and not on the file, the file's organization or
    /// the RECORD VARYING clause — file F4 of the same golden is variable-length, sequential and opened,
    /// written and read exactly like the other three, and writes NO RECORD DELIMITER clause, and F2 names an
    /// implementor-name, which is provided. F4 is also the only file in the program under which §2023:12.4.5.11.4 GR5
    /// speaks at all ("If the RECORD DELIMITER clause is not specified …"), so a warning there would contradict the
    /// determination filed as Annex A.1 item 151. A diagnostic that cannot be silent is not evidence of anything.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RecordDelimiterAbsent_DrawsNoWarning_AndOnlyTheStandard1ClausesDo(int edition)
    {
        string source = Golden("pb292_record_delimiter_witness");
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, format: TestSourceFormat.OfSuiteCase(source));
        Assert.True(ok, $"--std {edition}: {string.Join("\n", errors)}");
        var raised = warnings.Where(w => w.Contains(RecordDelimiterNonSupport, StringComparison.Ordinal))
            .ToList();
        Assert.Equal(2, raised.Count);
        Assert.DoesNotContain(raised, w => w.Contains("on file 'F4'", StringComparison.OrdinalIgnoreCase)
                                           || w.Contains("on file 'F2'", StringComparison.OrdinalIgnoreCase));
    }

    /// <summary>BELOW 2023 THE FORMATS ARE AN INTRODUCTION, NOT THE FACILITY. RECEIVE and SEND are
    /// §2023:8.9-reserved at COBOL-85 too (the '85 communication module), so a reservation test recognized the 2023 formats
    /// at --std 85 and compiled them as the 2023 facility. Every edition below 2023 now refuses each
    /// statement with the introduction gate, once each, and nothing else: the negative corpus asserts the error code only,
    /// so the count is asserted here.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    public void McsStatements_Below2023_AnswerTheIntroductionGate_NotTheFacility(int edition)
    {
        string source = Golden("pb374-async-messaging-below-2023");
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, format: TestSourceFormat.OfSuiteCase(source));
        Assert.False(ok, $"the asynchronous messaging formats compiled at COBOL-{edition}");
        Assert.Equal(2, errors.Count(e => e.Contains("COBOL0900", StringComparison.Ordinal)));
        Assert.Empty(warnings);
    }

    /// <summary>An inert screen statement would move the wrong data, so <c>--permissive</c> still refuses EC-SCREEN's names: the one declined module
    /// left in the exception-name funnel (<c>EcNameResolution.DeclinedEcFamilies</c>) keeps its posture. (The EC-VALIDATE family is not in the table:
    /// VALIDATE is built.)</summary>
    [Fact]
    public void DeclinedModuleExceptionName_Permissive_ScreenStillRefused()
    {
        var (screenOk, screenErrors, _) = EditionHarness.CompileFull(Golden("a42-ec-screen-raise"), 2023, format: TestSourceFormat.OfSuiteCase(Golden("a42-ec-screen-raise")),
                                                                     permissive: true);
        Assert.False(screenOk, "EC-SCREEN is refused; --permissive must not accept its names");
        Assert.Contains(screenErrors, e => e.Contains("COBOL1707", StringComparison.Ordinal));
    }

    /// <summary>The OPTIONS FLOAT-DECIMAL clause → COBOL2424 (kb/Work R43 / PB579). Annex A.3 item 13 makes
    /// the clause processor-dependent and dependent on the standard decimal floating-point usages, which are not
    /// provided (item 19); §2023:4.2.6 ¶3 compels the warning. It is the decline that LEAKED — the clause compiled
    /// with no diagnostic at all at 2014 and 2023 until this change. The complement is asserted too: the same
    /// program with the claimed FLOAT-BINARY clause in its place draws no COBOL2424, so the warning is about
    /// the declined clause and not about the OPTIONS paragraph.</summary>
    [Theory]
    [InlineData(2014)]
    [InlineData(2023)]
    public void FloatDecimalClause_NamedNonSupportWarning_PinnedToSpec(int edition)
    {
        string source = Golden("w59_float_decimal_clause_witness");
        AssertRecognizedAndNamed(source, FloatDecimalClauseNonSupport, edition);

        string claimed = source.Replace("FLOAT-DECIMAL DEFAULT IS BINARY-ENCODING HIGH-ORDER-RIGHT.",
            "FLOAT-BINARY DEFAULT IS HIGH-ORDER-LEFT.", StringComparison.Ordinal);
        Assert.NotEqual(source, claimed);
        var (ok, errors, warnings) = EditionHarness.CompileFull(claimed, edition, format: TestSourceFormat.OfSuiteCase(claimed));
        Assert.True(ok, string.Join("\n", errors));
        Assert.DoesNotContain(warnings, w => w.Contains(FloatDecimalClauseNonSupport, StringComparison.Ordinal));
    }

    /// <summary>Below its 2014 introduction the clause is the COBOL0900 gate's alone (the same mechanism as for every
    /// sibling): the A.3 item 13 decline names a 2014 facility, so a COBOL2424 beside the gate told a
    /// COBOL-2002 program about a facility its edition does not have.</summary>
    [Fact]
    public void FloatDecimalClause_At2002_DrawsTheIntroductionGateAndNotTheDecline()
    {
        var (ok, errors, warnings) = EditionHarness.CompileFull(Golden("w59_float_decimal_clause_witness"), 2002, format: TestSourceFormat.OfSuiteCase(Golden("w59_float_decimal_clause_witness")));
        Assert.False(ok);
        EditionHarness.AssertHasDiagnostic(errors, "COBOL0900");
        EditionHarness.AssertHasDiagnostic(errors, "OPTIONS FLOAT-DECIMAL requires COBOL-2014");
        EditionHarness.AssertNoDiagnostic(warnings, FloatDecimalClauseNonSupport);
        EditionHarness.AssertNoDiagnostic(errors, FloatDecimalClauseNonSupport);
    }

    /// <summary>EVERY legal spelling of the declined FLOAT-DECIMAL clause reaches the COBOL2424 warning — never a
    /// parse error (kb/Work R43 item 5: a decline that diagnoses legal source
    /// wrongly is a leak). §2023:11.9.9.2's phrases are enclosed in CHOICE INDICATORS, and §2023:5.2.6.4 says "The
    /// alternatives may be specified in any order": the endianness-first order is accepted, not refused with an anonymous
    /// COBOL0307 by an ORDERED copy of the USAGE clause's phrase group.</summary>
    [Theory]
    [InlineData("FLOAT-DECIMAL IS HIGH-ORDER-RIGHT DECIMAL-ENCODING.")]
    [InlineData("FLOAT-DECIMAL DEFAULT HIGH-ORDER-LEFT BINARY-ENCODING.")]
    [InlineData("FLOAT-DECIMAL IS DECIMAL-ENCODING.")]
    [InlineData("FLOAT-DECIMAL HIGH-ORDER-LEFT.")]
    public void FloatDecimalClause_EveryPhraseOrder_ReachesTheWarning_NotAParseError(string clause)
    {
        string source = Golden("w59_float_decimal_clause_witness")
            .Replace("FLOAT-DECIMAL DEFAULT IS BINARY-ENCODING HIGH-ORDER-RIGHT.", clause, StringComparison.Ordinal);
        Assert.Contains(clause, source, StringComparison.Ordinal);
        AssertRecognizedAndNamed(source, FloatDecimalClauseNonSupport, 2014, 2023);
    }

    /// <summary>The declined clause keeps its general format: §2023:11.9.9.2 (§2014:11.9.8.1) encloses encoding-phrase and
    /// endianness-phrase in choice indicators, and "any single alternative shall be specified only once" (§2023:5.2.6.4,
    /// §2014:5.2.5.3). A phrase written twice and a contradictory pair are both one alternative written twice, wherever the other
    /// phrase stands. Each repeated alternative draws one error, and COBOL-2002, which has no such clause, reports only that.</summary>
    [Theory]
    [InlineData("HIGH-ORDER-LEFT HIGH-ORDER-LEFT", "endianness-phrase")]
    [InlineData("HIGH-ORDER-LEFT HIGH-ORDER-RIGHT", "endianness-phrase")]
    [InlineData("DECIMAL-ENCODING DECIMAL-ENCODING", "encoding-phrase")]
    [InlineData("BINARY-ENCODING DECIMAL-ENCODING", "encoding-phrase")]
    [InlineData("BINARY-ENCODING HIGH-ORDER-LEFT DECIMAL-ENCODING", "encoding-phrase")]
    [InlineData("HIGH-ORDER-LEFT BINARY-ENCODING HIGH-ORDER-RIGHT", "endianness-phrase")]
    [InlineData("HIGH-ORDER-LEFT BINARY-ENCODING HIGH-ORDER-LEFT BINARY-ENCODING", "encoding-phrase", "endianness-phrase")]
    public void FloatDecimalClause_AnAlternativeWrittenTwice_IsRefused(string phrases, params string[] repeated)
    {
        string onLines = string.Concat(phrases.Split(' ').Select(p => "\n           " + p)) + ".";   // one a line, within margin R
        string source = Golden("w59_float_decimal_clause_witness")
            .Replace("BINARY-ENCODING HIGH-ORDER-RIGHT.", onLines, StringComparison.Ordinal);
        Assert.Contains(onLines, source, StringComparison.Ordinal);
        foreach (int edition in new[] { 2014, 2023 })
        {
            var (ok, errors, _) = EditionHarness.CompileFull(source, edition, format: TestSourceFormat.OfSuiteCase(source));
            Assert.False(ok);
            Assert.Equal(repeated.Length, errors.Count(e => e.Contains("COBOL2104", StringComparison.Ordinal)));
            foreach (string alternative in repeated)
                Assert.Contains(errors, e => e.Contains("COBOL2104", StringComparison.Ordinal)
                    && e.Contains($"{alternative} is specified 2 times", StringComparison.Ordinal));
        }
        var (_, at2002, _) = EditionHarness.CompileFull(source, 2002, format: TestSourceFormat.OfSuiteCase(source));
        EditionHarness.AssertHasDiagnostic(at2002, "OPTIONS FLOAT-DECIMAL requires COBOL-2014");
        EditionHarness.AssertNoDiagnostic(at2002, "COBOL2104");
    }

    /// <summary>One arm of the RECORD DELIMITER decline, at one edition: the source COMPILES (accept-inert) and
    /// a COBOL1778 warning quotes back <paramref name="armSpelling"/>. Reads the corpus golden, so the
    /// inertness half and the decline half never diverge.</summary>
    private static void AssertArmNamed(int edition, string armSpelling)
    {
        string source = Golden("pb292_record_delimiter_witness");
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, format: TestSourceFormat.OfSuiteCase(source));
        Assert.True(ok, $"--std {edition}: an ACCEPT-INERT declined facility must still COMPILE "
            + $"(docs/CONFORMANCE.md §1): {string.Join("\n", errors)}");
        var armed = warnings.Where(w => w.Contains(RecordDelimiterNonSupport, StringComparison.Ordinal)
                                        && w.Contains(armSpelling, StringComparison.OrdinalIgnoreCase)).ToList();
        Assert.True(armed.Count > 0, $"--std {edition}: expected a {RecordDelimiterNonSupport} warning naming "
            + $"'{armSpelling}' (ISO §2023:4.2.6 ¶3 — the warning mechanism is mandatory for a syntactically-"
            + $"detectable unsupported processor-dependent element); got:\n"
            + string.Join("\n", warnings.DefaultIfEmpty("(none)")));
    }
}
