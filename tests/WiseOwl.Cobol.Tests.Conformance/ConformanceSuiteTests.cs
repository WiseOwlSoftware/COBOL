// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ WISEOWL COBOL RUNS THE CONFORMANCE SUITE ON ITSELF, IN-PROCESS (DESIGN-conformance-suite.md §5 "In Wise Owl's own
/// pipeline", §13 S1c, S2): every test of the generator's <c>wiseowl</c> manifest (both trees,
/// portable or not) at every edition it names, through <see cref="ConformanceSuiteRunner"/>, and every refusal of
/// <c>conformance-suite/wiseowl/diagnostics/</c> at every edition it names. Since S2 that is the whole corpus the
/// former <c>tests/conformance/</c> held: its positive programs are accepted tests, its negative programs refusals.
/// </summary>
/// <remarks>
/// <para><b>A row is red exactly where <c>run.py</c> is red with no baseline</b> (§5): on FAIL or NO VERDICT. NOT
/// APPLICABLE is the profile speaking (a module Wise Owl does not claim; a flagged test whose control does not
/// compile, which the control's own row reports as a FAIL), never a pass over a test that ran.</para>
/// <para><b>A refusal</b> is Wise Owl's own stricter check, outside the compiler-neutral cases (§2023:3.2): at each edition
/// its entry names, the ordinary compile (the warning mechanism not invoked) must refuse the source (the front end or
/// the binder, never the backend, whose refusal is the compiler's own failure) and report the entry's code or message
/// substring.</para>
/// <para>⛔ <b>THIS FAMILY IS PARTITIONED</b> (<see cref="TestPartitioning"/>): xUnit 2 runs one test
/// class as one collection, serially, so one class would be the Conformance leg's wall. <see cref="Partitions"/>
/// classes run in parallel, each holding its even share of the rows (<see cref="TestPartitionAudit"/>);
/// <c>ConformancePartitioningDriftTests</c> keeps the count at its measured floor, and <see cref="ArchOracle"/> enrolls
/// both row sources.</para>
/// </remarks>
/// <typeparam name="TSlot">This partition's slot.</typeparam>
public abstract class ConformanceSuiteTestsBase<TSlot>
    where TSlot : ITestPartitionSlot
{
    /// <summary>Partition count: 32, one per processor of the 32-way gate host (the measured floor is 24). The suite is most of the Conformance leg's work, so a partition (the suite's time over 32) stays under
    /// the leg's ideal wall (the leg's time over 32 workers) at any suite size. The count is the host's, never the row
    /// total's: the stride gives each partition a 32nd of the rows, so the suite grows with no edit here
    /// (DESIGN-test-build-ci.md section 3.11).</summary>
    public const int Partitions = 32;

    [PartitionedRowSource(nameof(Tests))]
    public static IEnumerable<object[]> AllTests() => SuiteManifest.Tests();

    /// <summary>This partition's share of the suite's tests.</summary>
    public static IEnumerable<object[]> Tests() => TestPartitioning.SliceRows<TSlot>(AllTests(), Partitions);

    [PartitionedRowSource(nameof(Refusals))]
    public static IEnumerable<object[]> AllRefusals() => SuiteManifest.Refusals();

    /// <summary>This partition's share of the refusals.</summary>
    public static IEnumerable<object[]> Refusals() => TestPartitioning.SliceRows<TSlot>(AllRefusals(), Partitions);

    [Theory]
    [MemberData(nameof(Tests))]
    public void SuiteTest_IsNoWorseThanItsVerdictAllows(string edition, string id)
    {
        SuiteTest test = SuiteManifest.Manifest.Editions[edition][id];
        SuiteResult result = JudgedSuite.Of(edition, test).Result;   // once per host: the runner-drift comparison reads the same judgement
        // A test with a recorded Wise Owl failure is held to that failure and fails when it passes; any other to a pass.
        string? violation = RecordedFailureJudgement.Violation(edition, test, result);
        Assert.True(violation is null, violation);
    }

    [Theory]
    [MemberData(nameof(Refusals))]
    public void WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic(string id, string edition)
    {
        SuiteRefusal refusal = SuiteManifest.Manifest.Refusals[id];
        CompilerDriver.Result result = ConformanceSuiteRunner.CompileRefusal(refusal, edition);
        Assert.True(result.Status is CompilerDriver.Outcome.FrontendError or CompilerDriver.Outcome.BindError,
            $"[{edition}/{id}] must be REFUSED by the front end or the binder at --std {edition}; the compile ended "
            + $"{result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        EditionHarness.AssertHasDiagnostic(result.Diagnostics.Errors(), refusal.Expect);
        if (refusal.Beside is { } beside)
            EditionHarness.AssertHasDiagnostic(result.Diagnostics.Warnings(), beside);
        // ⛔ AND EVERY DIAGNOSTIC THE REFUSAL DREW NAMES ITS FILE AND LINE: the one net under every
        // producer of a diagnostic that sits outside a cursor-setting walker.
        EditionHarness.AssertEveryDiagnosticPositioned(result.Diagnostics, $"[{edition}/{id}]");
        // ⛔ NO MESSAGE OPENS WITH AN ELIDED STATEMENT: `CALL … USING BY VALUE` renders as `CALL . USING`,
        // a statement nobody wrote. Asked of the RENDERED text of every negative golden, so a head that string-building
        // assembled from a label is seen too. Warnings
        // ride along: a --permissive Removed(...) or a declined element's accept-inert warning has the same head.
        string[] printed = [.. result.Diagnostics.Select(d => d.ToString())];
        string? elided = printed.FirstOrDefault(ElidedMessageOpening.Rendered.IsMatch);
        Assert.True(elided is null,
            $"[{edition}/{id}] a diagnostic OPENS with a statement whose phrase it elided (kb/Work PB4160): {elided}");
        // ⛔ AND AT --std 85 EVERY DIAGNOSTIC CITES THE 1985 RULE (kb/Work PB4950): the net under every producer that
        // spells a later edition's rule where the edition in force has its own.
        EditionCitationNet.AssertCitesTheEditionInForce(printed, edition, $"[{edition}/{id}]");
        // ⛔ AND NONE NAMES A FACILITY THE EDITION DOES NOT HAVE (a national literal or a class index at 85, a dynamic-length item at 2002).
        EditionCitationNet.AssertNamesOnlyWhatTheEditionHas(printed, edition, $"[{edition}/{id}]");
    }
}

// ⛔ THE 32 PARTITIONS — each its own xUnit collection. TestPartitionAudit proves they cover both row sources exactly
// once, each partition its even share; ConformancePartitioningDriftTests keeps the count at its floor.

/// <summary>Conformance-suite partition 0 of <see cref="ConformanceSuiteTestsBase{TSlot}.Partitions"/>.</summary>
public sealed class ConformanceSuiteTests_P0 : ConformanceSuiteTestsBase<Slot0>;

/// <summary>Conformance-suite partition 1.</summary>
public sealed class ConformanceSuiteTests_P1 : ConformanceSuiteTestsBase<Slot1>;

/// <summary>Conformance-suite partition 2.</summary>
public sealed class ConformanceSuiteTests_P2 : ConformanceSuiteTestsBase<Slot2>;

/// <summary>Conformance-suite partition 3.</summary>
public sealed class ConformanceSuiteTests_P3 : ConformanceSuiteTestsBase<Slot3>;

/// <summary>Conformance-suite partition 4.</summary>
public sealed class ConformanceSuiteTests_P4 : ConformanceSuiteTestsBase<Slot4>;

/// <summary>Conformance-suite partition 5.</summary>
public sealed class ConformanceSuiteTests_P5 : ConformanceSuiteTestsBase<Slot5>;

/// <summary>Conformance-suite partition 6.</summary>
public sealed class ConformanceSuiteTests_P6 : ConformanceSuiteTestsBase<Slot6>;

/// <summary>Conformance-suite partition 7.</summary>
public sealed class ConformanceSuiteTests_P7 : ConformanceSuiteTestsBase<Slot7>;

/// <summary>Conformance-suite partition 8.</summary>
public sealed class ConformanceSuiteTests_P8 : ConformanceSuiteTestsBase<Slot8>;

/// <summary>Conformance-suite partition 9.</summary>
public sealed class ConformanceSuiteTests_P9 : ConformanceSuiteTestsBase<Slot9>;

/// <summary>Conformance-suite partition 10.</summary>
public sealed class ConformanceSuiteTests_P10 : ConformanceSuiteTestsBase<Slot10>;

/// <summary>Conformance-suite partition 11.</summary>
public sealed class ConformanceSuiteTests_P11 : ConformanceSuiteTestsBase<Slot11>;

/// <summary>Conformance-suite partition 12.</summary>
public sealed class ConformanceSuiteTests_P12 : ConformanceSuiteTestsBase<Slot12>;

/// <summary>Conformance-suite partition 13.</summary>
public sealed class ConformanceSuiteTests_P13 : ConformanceSuiteTestsBase<Slot13>;

/// <summary>Conformance-suite partition 14.</summary>
public sealed class ConformanceSuiteTests_P14 : ConformanceSuiteTestsBase<Slot14>;

/// <summary>Conformance-suite partition 15.</summary>
public sealed class ConformanceSuiteTests_P15 : ConformanceSuiteTestsBase<Slot15>;

/// <summary>Conformance-suite partition 16.</summary>
public sealed class ConformanceSuiteTests_P16 : ConformanceSuiteTestsBase<Slot16>;

/// <summary>Conformance-suite partition 17.</summary>
public sealed class ConformanceSuiteTests_P17 : ConformanceSuiteTestsBase<Slot17>;

/// <summary>Conformance-suite partition 18.</summary>
public sealed class ConformanceSuiteTests_P18 : ConformanceSuiteTestsBase<Slot18>;

/// <summary>Conformance-suite partition 19.</summary>
public sealed class ConformanceSuiteTests_P19 : ConformanceSuiteTestsBase<Slot19>;

/// <summary>Conformance-suite partition 20.</summary>
public sealed class ConformanceSuiteTests_P20 : ConformanceSuiteTestsBase<Slot20>;

/// <summary>Conformance-suite partition 21.</summary>
public sealed class ConformanceSuiteTests_P21 : ConformanceSuiteTestsBase<Slot21>;

/// <summary>Conformance-suite partition 22.</summary>
public sealed class ConformanceSuiteTests_P22 : ConformanceSuiteTestsBase<Slot22>;

/// <summary>Conformance-suite partition 23.</summary>
public sealed class ConformanceSuiteTests_P23 : ConformanceSuiteTestsBase<Slot23>;

/// <summary>Conformance-suite partition 24.</summary>
public sealed class ConformanceSuiteTests_P24 : ConformanceSuiteTestsBase<Slot24>;

/// <summary>Conformance-suite partition 25.</summary>
public sealed class ConformanceSuiteTests_P25 : ConformanceSuiteTestsBase<Slot25>;

/// <summary>Conformance-suite partition 26.</summary>
public sealed class ConformanceSuiteTests_P26 : ConformanceSuiteTestsBase<Slot26>;

/// <summary>Conformance-suite partition 27.</summary>
public sealed class ConformanceSuiteTests_P27 : ConformanceSuiteTestsBase<Slot27>;

/// <summary>Conformance-suite partition 28.</summary>
public sealed class ConformanceSuiteTests_P28 : ConformanceSuiteTestsBase<Slot28>;

/// <summary>Conformance-suite partition 29.</summary>
public sealed class ConformanceSuiteTests_P29 : ConformanceSuiteTestsBase<Slot29>;

/// <summary>Conformance-suite partition 30.</summary>
public sealed class ConformanceSuiteTests_P30 : ConformanceSuiteTestsBase<Slot30>;

/// <summary>Conformance-suite partition 31.</summary>
public sealed class ConformanceSuiteTests_P31 : ConformanceSuiteTestsBase<Slot31>;

/// <summary>The suite's whole-manifest facts, run once (an inherited fact would run once per partition).</summary>
public sealed class ConformanceSuiteTests
{
    /// <summary>A Wise Owl compile option (<c>wiseowl/options/</c>, kb/Work PB803) reaches the compile: the
    /// golden of the alternative sign convention carries it in the manifest the runner reads, so the option is
    /// exercised by a program that runs and compares its output, never only by the generator's validation.</summary>
    [Fact]
    public void TheAlternativeSignConventionTest_CarriesItsWiseOwlOption()
    {
        SuiteTest test = SuiteManifest.Manifest.Editions["2023"]["pb803_sign_encoding_ascii"];
        Assert.Equal("ascii", test.Options["sign-encoding"]);
        Assert.Equal(ConformanceSuiteRunner.Pass, ConformanceSuiteRunner.Judge("2023", test).Verdict);
    }
}
