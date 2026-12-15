// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ HOW A RUNNER JUDGES A TEST THAT WISEOWL HAS A RECORDED FAILURE ON (DESIGN-conformance-suite.md §5, kb/Work PB7194, PB7228). A spec-correct test
/// lands before the compiler satisfies it, and its failure is recorded (<c>measurements/wiseowl/&lt;edition&gt;/&lt;id&gt;.json</c>, carried in the
/// manifest as <see cref="SuiteTest.Failure"/>). The test is then an EXPECTED failure of its kind: refused-legal still refuses, output-differs
/// still differs, accepted-must-reject still accepts, abend and hang still do. It never passes silently and it is never skipped: when it passes,
/// its record is stale and the judgement fails, naming the file to delete, so a compiler fix forces the record's removal. A test with no record is
/// held to PASS or NOT APPLICABLE as before.
/// </summary>
internal static class RecordedFailureJudgement
{
    /// <summary>What is wrong with <paramref name="result"/>, the verdict of <paramref name="test"/> at <paramref name="edition"/>, or null when it is
    /// what the test is to be: a pass for a test with no record, the recorded kind of failure for one with a record.</summary>
    internal static string? Violation(string edition, SuiteTest test, SuiteResult result)
    {
        bool passes = result.Verdict is ConformanceSuiteRunner.Pass or ConformanceSuiteRunner.NotApplicable;
        string where = $"[{edition}/{test.Clause}/{test.Id}]";
        if (test.Failure is not { } recorded)
            return passes ? null : $"{where} {result.Verdict}: {result.Reason}";
        string file = $"conformance-suite/measurements/wiseowl/{edition}/{test.Id}.json";
        if (passes)
            return $"{where} the record is stale: WiseOwl now {(result.Verdict == ConformanceSuiteRunner.Pass ? "passes" : "has no verdict on (NOT APPLICABLE)")} this test, "
                + $"which {file} records as {recorded.Bucket}. Delete the file (`measurements.py record --compiler wiseowl` removes it from a run)";
        return Matches(recorded.Kind, result.Kind) ? null
            : $"{where} WiseOwl fails this test otherwise than recorded: {file} records {recorded.Bucket}, and it now ends {result.Verdict} "
              + $"as {(result.Kind == FailureKind.None ? "none of the recorded kinds" : result.Kind.ToString())}: {result.Reason}. Re-record it (`measurements.py record --compiler wiseowl`)";
    }

    /// <summary>Whether a failure of kind <paramref name="observed"/> is the failure <paramref name="recorded"/>. A runaway (output past the harness's
    /// limit) is observed in process as a program that does not finish, or as its output differing from the expected.</summary>
    private static bool Matches(FailureKind recorded, FailureKind observed) =>
        recorded == observed || (recorded == FailureKind.Runaway && observed is FailureKind.Hang or FailureKind.OutputDiffers);
}
