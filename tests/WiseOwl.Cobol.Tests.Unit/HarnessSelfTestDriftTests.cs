// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY CONFORMANCE-SUITE HARNESS MODULE PASSES ITS CASES (kb/Work PB7497): <c>generate.py --self-test</c>, the harness's
/// one self-test, runs its own cases and then every case file of <c>conformance-suite/harness/selftests/</c>. Nothing ran
/// those case files, so the point catalog's (<c>test_points.py</c>) failed on main unnoticed when the 1985 transcription's
/// running heads left their <c>&lt;pre&gt;</c> blocks and the figure verdicts on them came to name the general formats.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class HarnessSelfTestDriftTests
{
    [Fact]
    public void TheHarnessSelfTest_AndEveryCaseFile_Pass()
    {
        string harness = TestRepo.At("conformance-suite", "harness");
        int caseFiles = Directory.EnumerateFiles(Path.Combine(harness, "selftests"), "test_*.py", SearchOption.AllDirectories).Count();
        Assert.True(caseFiles > 0, "conformance-suite/harness/selftests/ holds no case file");
        var r = PythonInstrument.Run(ObservationBudget.ForChildren(caseFiles, parallel: 1, "generate.py --self-test and its case files"),
            Path.Combine(harness, "generate.py"), "--self-test");
        Assert.True(r.ExitCode == 0,
            $"python conformance-suite/harness/generate.py --self-test failed (exit {r.ExitCode}):\n{r.Stdout}{r.Stderr}");
    }
}
