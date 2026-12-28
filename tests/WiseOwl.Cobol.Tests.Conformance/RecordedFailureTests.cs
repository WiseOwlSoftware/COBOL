// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A TEST WITH A RECORDED WISEOWL FAILURE IS AN EXPECTED FAILURE (DESIGN-conformance-suite.md §5). Each arm of
/// <see cref="RecordedFailureJudgement"/> is exercised by a REAL judgement of a planted manifest test: the kind of failure the record names
/// must still happen, a test that now passes is a stale record, and a failure of another kind is named. Every assertion fails when the arm
/// it names is missing: no arm is a skip, and none is a pass that hides a failure.
/// </summary>
public sealed class RecordedFailureTests
{
    private const string Edition = "2023";

    private static RecordedFailure Record(string bucket, string verdict = "FAIL") => new(verdict, bucket, "unclassified", null);

    /// <summary>The first accepted test of the suite that one compile and one run judge by its own stdout alone, and that Wise Owl passes.</summary>
    private static SuiteTest Passing() =>
        SuiteManifest.Manifest.Editions[Edition].Values.OrderBy(t => t.Id, StringComparer.Ordinal).First(t =>
            t.Expect == "accept" && t.InSuite && t.Failure is null && t.Build is null && t.Servers is null && t.Stdin is null
            && t.OutputFile is null && t.Environment is null && t.Options.Count == 0 && t.Warns is null && t.Files.Count == 0
            && t.Requires.Count == 0 && t.ExpectedOutput.ContainsKey(""));

    /// <summary>The first flagged test of the suite whose control is such a test and that Wise Owl passes.</summary>
    private static SuiteTest PassingFlagged() =>
        SuiteManifest.Manifest.Editions[Edition].Values.OrderBy(t => t.Id, StringComparer.Ordinal).First(t =>
            t.Expect == "flag" && t.InSuite && t.Failure is null && t.Options.Count == 0 && t.Warns is null && t.Files.Count == 0
            && t.Requires.Count == 0
            && ConformanceSuiteRunner.Judge(Edition, t).Verdict == ConformanceSuiteRunner.Pass);

    [Fact]
    public void ThePlantedBaseTests_PassWithNoRecord()
    {
        Assert.Null(RecordedFailureJudgement.Violation(Edition, Passing(), ConformanceSuiteRunner.Judge(Edition, Passing())));
        Assert.Null(RecordedFailureJudgement.Violation(Edition, PassingFlagged(), ConformanceSuiteRunner.Judge(Edition, PassingFlagged())));
    }

    [Fact]
    public void ATestWithNoRecord_IsHeldToAPass()
    {
        SuiteTest test = Passing();
        string? violation = RecordedFailureJudgement.Violation(Edition, test,
            new SuiteResult(ConformanceSuiteRunner.Fail, "it did not translate", FailureKind.RefusedLegal));
        Assert.NotNull(violation);
        Assert.Contains($"[{Edition}/{test.Clause}/{test.Id}] FAIL: it did not translate", violation);
    }

    [Fact]
    public void ARecordedPassingTest_IsAStaleRecordNamingTheFileToDelete()
    {
        SuiteTest test = Passing() with { Failure = Record("refused-legal: unexpected 'N'") };
        string? violation = RecordedFailureJudgement.Violation(Edition, test, ConformanceSuiteRunner.Judge(Edition, test));
        Assert.NotNull(violation);
        Assert.Contains("the record is stale", violation);
        Assert.Contains($"measurements/wiseowl/{Edition}/{test.Id}.json", violation);
        Assert.Contains("refused-legal: unexpected 'N'", violation);
    }

    [Fact]
    public void ARecordedPassingFlaggedTest_IsAStaleRecord()
    {
        SuiteTest test = PassingFlagged() with { Failure = Record("accepted-must-reject: 1.1.1") };
        Assert.Contains("the record is stale", RecordedFailureJudgement.Violation(Edition, test, ConformanceSuiteRunner.Judge(Edition, test)));
    }

    [Fact]
    public void ARecordedNotApplicableTest_IsAStaleRecord()
    {
        SuiteTest test = Passing() with { Failure = Record("refused-legal: x") };
        string? violation = RecordedFailureJudgement.Violation(Edition, test, new SuiteResult(ConformanceSuiteRunner.NotApplicable, "the profile does not claim it"));
        Assert.Contains("NOT APPLICABLE", violation);
        Assert.Contains("the record is stale", violation);
    }

    [Fact]
    public void ARefusedLegalRecord_IsHeldToTheRefusal()
    {
        SuiteRefusal refusal = SuiteManifest.Manifest.Refusals.Values.OrderBy(r => r.Id, StringComparer.Ordinal)
            .First(r => r.Files.Count == 0 && r.Options.Count == 0);
        string edition = refusal.RefuseAt[0];
        // The source Wise Owl refuses, presented as a positive test: the judgement is a FAIL that did not translate.
        SuiteTest refused = Passing() with { Source = refusal.Source, SourceFormat = refusal.SourceFormat, Files = [], Failure = Record("refused-legal: x") };
        SuiteResult result = ConformanceSuiteRunner.Judge(edition, refused with { Failure = null });
        Assert.Equal((ConformanceSuiteRunner.Fail, FailureKind.RefusedLegal), (result.Verdict, result.Kind));
        Assert.Null(RecordedFailureJudgement.Violation(edition, refused, result));
        string? other = RecordedFailureJudgement.Violation(edition, refused with { Failure = Record("output-differs: 1.1.1") }, result);
        Assert.NotNull(other);
        Assert.Contains("otherwise than recorded", other);
        Assert.Contains("RefusedLegal", other);
    }

    [Fact]
    public void AnOutputDiffersRecord_IsHeldToTheDifference()
    {
        SuiteTest test = Passing();
        SuiteTest wrong = test with { ExpectedOutput = new Dictionary<string, string> { [""] = test.Source }, Failure = Record("output-differs: 1.1.1") };
        SuiteResult result = ConformanceSuiteRunner.Judge(Edition, wrong with { Failure = null });
        Assert.Equal((ConformanceSuiteRunner.Fail, FailureKind.OutputDiffers), (result.Verdict, result.Kind));
        Assert.Null(RecordedFailureJudgement.Violation(Edition, wrong, result));
        Assert.Contains("otherwise than recorded", RecordedFailureJudgement.Violation(Edition, wrong with { Failure = Record("refused-legal: x") }, result));
    }

    [Fact]
    public void AnAcceptedMustRejectRecord_IsHeldToTheAcceptance()
    {
        SuiteTest test = PassingFlagged();
        SuiteTest unmarked = test with { Lines = [9999], Failure = Record("accepted-must-reject: 1.1.1") };
        SuiteResult result = ConformanceSuiteRunner.Judge(Edition, unmarked with { Failure = null });
        Assert.Equal((ConformanceSuiteRunner.Fail, FailureKind.AcceptedMustReject), (result.Verdict, result.Kind));
        Assert.Null(RecordedFailureJudgement.Violation(Edition, unmarked, result));
    }

    /// <summary>What a control draws at the place it marks is no flag of its test, however often it is said (design §3.2): only a severity or
    /// a code the control does not draw there is, at any one of the lines the test marks. <c>run.py --self-test</c> has the same arms.</summary>
    [Theory]
    [InlineData("4 warning W1", "", "4", true)]
    [InlineData("4 warning W1", "warning W1", "4", false)]
    [InlineData("4 warning W1;4 warning W1", "warning W1", "4", false)]
    [InlineData("4 warning W1;4 warning W2", "warning W1", "4", true)]
    [InlineData("4 error W1", "warning W1", "4", true)]
    [InlineData("4 warning W1;5 error E1", "warning W1", "4", false)]
    [InlineData("4 warning W1;7 error E1", "warning W1", "4 7", true)]
    [InlineData("5 error E1", "", "4 7", false)]
    public void AFlaggedTest_PassesOnADiagnosticItsControlDoesNotDraw(string reported, string control, string lines, bool passes)
    {
        static ConformanceSuiteRunner.DiagnosticKind Kind(string[] words) => new(words[^2], words[^1]);
        ConformanceSuiteRunner.Diagnostic[] diagnostics =
            [.. reported.Split(';').Select(d => d.Split(' ')).Select(w => new ConformanceSuiteRunner.Diagnostic(int.Parse(w[0]), Kind(w)))];
        IReadOnlySet<ConformanceSuiteRunner.DiagnosticKind> unflagged =
            control.Length == 0 ? ConformanceSuiteRunner.NoKinds : new HashSet<ConformanceSuiteRunner.DiagnosticKind> { Kind(control.Split(' ')) };
        SuiteTest test = PassingFlagged() with { Lines = [.. lines.Split(' ').Select(int.Parse)] };
        Assert.Equal(passes, ConformanceSuiteRunner.NotFlagged(test, diagnostics, unflagged) is null);
    }

    /// <summary>A construct that is never closed may be reported where it opens or at any later line of its text (design §3.2), and at no other.</summary>
    [Theory]
    [InlineData(4, "", true, true)]
    [InlineData(9, "", true, true)]
    [InlineData(9, "", false, false)]
    [InlineData(3, "", true, false)]
    [InlineData(9, "B.cpy", true, false)]
    public void AnUnclosedConstruct_MayBeReportedAtALaterLine(int line, string file, bool unclosed, bool passes)
    {
        SuiteTest test = PassingFlagged() with { Lines = [4], Unclosed = unclosed };
        ConformanceSuiteRunner.Diagnostic[] reported = [new(line, new("error", "E1"), file)];
        Assert.Equal(passes, ConformanceSuiteRunner.NotFlagged(test, reported, ConformanceSuiteRunner.NoKinds) is null);
    }

    /// <summary>A site in a library text is the marked line of that text or the line of the COPY statement (design §3.2); a path names the declared file
    /// whose place it ends in.</summary>
    [Theory]
    [InlineData("x/LIB/B.cpy(2,8): error COBOL0001: said", true)]
    [InlineData("LIB\\B.cpy(2,8): error COBOL0001: said", true)]
    [InlineData("B.cpy(2,8): error COBOL0001: said", false)]
    [InlineData("x/LIB/B.cpy(3,8): error COBOL0001: said", false)]
    [InlineData("x/{id}.cob(4,8): error COBOL0001: said", true)]
    [InlineData("x/{id}.cob(2,8): error COBOL0001: said", false)]
    public void ASiteInALibraryText_IsFoundThereOrAtTheCopyStatement(string printed, bool passes)
    {
        SuiteTest flagged = PassingFlagged();
        string folder = Path.GetDirectoryName(flagged.Source)!.Replace('\\', '/');
        SuiteTest test = flagged with
        {
            Files = [$"{folder}/B.cpy", $"{folder}/LIB/B.cpy"], Lines = [4],
            LibraryLines = new Dictionary<string, IReadOnlyList<int>> { ["LIB/B.cpy"] = [2] },
        };
        var read = Assert.NotNull(ConformanceSuiteRunner.ReadDiagnostic(printed.Replace("{id}", test.Id), test));
        Assert.Equal(passes, ConformanceSuiteRunner.NotFlagged(test, [read], ConformanceSuiteRunner.NoKinds) is null);
    }

    [Theory]
    [InlineData("hang: the program exceeded the hang guard", "Hang", true)]
    [InlineData("abend: the compiler crashed", "Abend", true)]
    [InlineData("abend: the compiler crashed", "Hang", false)]
    [InlineData("hang: the program exceeded the hang guard", "Abend", false)]
    [InlineData("runaway: the program wrote past the harness's output limit", "Hang", true)]
    [InlineData("runaway: the program wrote past the harness's output limit", "OutputDiffers", true)]
    [InlineData("runaway: the program wrote past the harness's output limit", "RefusedLegal", false)]
    [InlineData("refused-legal: x", "None", false)]
    public void ANoVerdictRecord_IsHeldToItsKind(string bucket, string observedKind, bool held)
    {
        FailureKind observed = Enum.Parse<FailureKind>(observedKind);
        SuiteTest test = Passing() with { Failure = Record(bucket, "NO VERDICT") };
        string? violation = RecordedFailureJudgement.Violation(Edition, test, new SuiteResult(ConformanceSuiteRunner.NoVerdict, "observed", observed));
        Assert.Equal(held, violation is null);
    }

    [Theory]
    [InlineData("""{"verdict":"FAIL","bucket":"refused-legal: x","cause":"unclassified"}""", true)]
    [InlineData("""{"verdict":"NO VERDICT","bucket":"hang: x","cause":"test-defect"}""", true)]
    [InlineData("""{"verdict":"FAIL","bucket":"output-differs: 1.1","cause":"wiseowl-defect","note":"PB7228"}""", true)]
    [InlineData("""{"verdict":"PASS","bucket":"refused-legal: x","cause":"unclassified"}""", false)]
    [InlineData("""{"verdict":"FAIL","bucket":"output: x","cause":"unclassified"}""", false)]
    [InlineData("""{"verdict":"FAIL","bucket":"","cause":"unclassified"}""", false)]
    [InlineData("""{"verdict":"FAIL","bucket":"refused-legal: x","cause":"non-portable-test"}""", false)]
    [InlineData("""{"verdict":"FAIL","bucket":"refused-legal: x","cause":"wiseowl-defect"}""", false)]
    [InlineData("""{"verdict":"FAIL","bucket":"refused-legal: x","cause":"unclassified","note":"PB1"}""", false)]
    [InlineData("""{"verdict":"FAIL","bucket":"refused-legal: x","cause":"wiseowl-defect","note":"x"}""", false)]
    [InlineData("""{"verdict":"FAIL","bucket":"refused-legal: x"}""", false)]
    public void TheRecordReader_ReadsAWellFormedFailureAndRefusesTheRest(string json, bool wellFormed)
    {
        using JsonDocument doc = JsonDocument.Parse(json);
        if (wellFormed) Assert.NotNull(RecordedFailure.Parse(doc.RootElement));
        else Assert.ThrowsAny<Exception>(() => RecordedFailure.Parse(doc.RootElement));
    }

    [Theory]
    [InlineData("refused-legal: x", true)]
    [InlineData("abend: the compiler crashed", true)]
    [InlineData("hang: the program exceeded the hang guard", true)]
    [InlineData("output-differs: 1.1.1", false)]
    [InlineData("accepted-must-reject: 1.1.1", false)]
    [InlineData("runaway: x", false)]
    public void ATestWhoseFailureIsInTheTranslation_HasNoProgramToBind(string bucket, bool inTranslation)
    {
        SuiteTest test = Passing() with { Failure = Record(bucket) };
        Assert.Equal(!inTranslation, test.Translates);
        Assert.True(Passing().Translates);
    }
}
