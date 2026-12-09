// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ WHETHER A FLAG OPTION IS ON, AND THE WARNING IT THEN DRAWS, ARE EACH WRITTEN ONCE (kb/Work PB2737). Two stages flag
/// constructs: the compiler's <c>FlagConformancePass</c> (a construct of the parse tree) and the conditional-compilation stage
/// (the frontend-inline FLAG-14 options b and c, whose constructs never reach the tree). Each used to keep its own ON/OFF fold
/// (a <c>FlagScanState</c> dictionary beside <see cref="FlagState"/>) and spell its own warning, so a change to the GR5
/// default, the ALL fan-out or the message made in one was silently missing from the other. Now <see cref="FlagState"/> is the
/// one fold (its <see cref="FlagState.Scan"/> is the stage's running form) and <see cref="FlagOptions.Warning"/> the one
/// warning; these tests keep it so.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class FlagFoldDriftTests
{
    private static readonly TreeScope Sources = new(Under: ["src/"],
        Except: ["src/WiseOwl.Cobol.Editions/Diagnostics/DiagnosticCatalog.cs"], Kinds: [".cs"]);

    private static string Code(string repoRelative) =>
        Regex.Replace(File.ReadAllText(TestRepo.Within("src/", repoRelative)), @"//[^\r\n]*", "");

    /// <summary>A directive toggle is produced, carried and folded by these files only; a fifth file that names
    /// <see cref="FlagEvent"/> in code is a second fold in the making.</summary>
    [Fact]
    public void FlagEvents_AreFoldedOnlyByFlagState()
    {
        var namers = TrackedTree.Files(Sources)
            .Where(f => Regex.IsMatch(Code(f), @"\bFlagEvent\b"))
            .Select(f => f.Replace('\\', '/'))
            .Order(StringComparer.Ordinal)
            .ToList();
        Assert.Equal(
            [
                "src/WiseOwl.Cobol.Frontend/Preprocessor/DirectiveResults.cs",          // carries the timeline
                "src/WiseOwl.Cobol.Frontend/Preprocessor/FlagDirective.cs",             // defines the event and Affects
                "src/WiseOwl.Cobol.Frontend/Preprocessor/FlagDirectiveProcessor.cs",    // produces the events
                "src/WiseOwl.Cobol.Frontend/Preprocessor/FlagState.cs",                 // folds them
            ],
            namers);
    }

    /// <summary>The four flag-warning descriptors are read by <see cref="FlagOptions.Warning"/> alone.</summary>
    [Fact]
    public void FlagWarningDescriptors_AreReadOnlyByFlagOptionsWarning()
    {
        var readers = TrackedTree.Files(Sources)
            .Where(f => Regex.IsMatch(Code(f), @"\bDiagnosticCatalog\s*\.\s*(Flag02|Flag14|Flag85|FlagNativeArithmetic)Warning\b"))
            .Select(f => f.Replace('\\', '/'))
            .ToList();
        Assert.Equal(["src/WiseOwl.Cobol.Frontend/Preprocessor/FlagDirective.cs"], readers);
    }

    /// <summary>The stage's running form folds like the compile-time form: default OFF (§2023:7.3.15.4 GR5), ALL fans out
    /// over its own directive only (GR2), the last toggle wins, and a POP restores what the PUSH saved (§2023:7.3.20.4 GR1).</summary>
    [Fact]
    public void Scan_FoldsLikeTheCompileTimeState()
    {
        var scan = new FlagState.Scan();
        Assert.False(scan.IsOn(FlagOption.Flag14Evaluate));

        scan.Apply(FlagDirective.Flag14, [], on: true);
        Assert.True(scan.IsOn(FlagOption.Flag14Evaluate));
        Assert.True(scan.IsOn(FlagOption.Flag14CompileTimeArithmeticExpressions));
        Assert.False(scan.IsOn(FlagOption.Flag02MoveToSameName));

        var flag14 = scan.CarrierFor(FlagDirective.Flag14);
        var flag02 = scan.CarrierFor(FlagDirective.Flag02);
        object? saved14 = flag14.Save();
        object? saved02 = flag02.Save();
        scan.Apply(FlagDirective.Flag14, [FlagOption.Flag14Evaluate], on: false);
        scan.Apply(FlagDirective.Flag02, [], on: true);
        Assert.False(scan.IsOn(FlagOption.Flag14Evaluate));
        Assert.True(scan.IsOn(FlagOption.Flag14CompileTimeArithmeticExpressions));

        flag14.Restore(saved14, popLine: 0);
        Assert.True(scan.IsOn(FlagOption.Flag14Evaluate));
        Assert.True(scan.IsOn(FlagOption.Flag02MoveToSameName));   // FLAG-02 is a directive of its own: not restored by FLAG-14's POP
        flag02.Restore(saved02, popLine: 0);
        Assert.False(scan.IsOn(FlagOption.Flag02MoveToSameName));
    }

    /// <summary>The one warning names the directive and the option word, except FLAG-NATIVE-ARITHMETIC, whose one option is
    /// spelled as the directive.</summary>
    [Fact]
    public void Warning_NamesTheDirectiveAndOption()
    {
        var evaluate = FlagOptions.Warning(FlagOption.Flag14Evaluate, "the >>EVALUATE directive");
        Assert.Equal(DiagnosticCatalog.Flag14Warning.Code, evaluate.Code);
        Assert.Equal(DiagnosticSeverity.Warning, evaluate.Severity);
        Assert.Equal("flag-14-evaluate", evaluate.ConstructId);
        Assert.EndsWith("— flagged by >>FLAG-14 EVALUATE", evaluate.Message, StringComparison.Ordinal);
        Assert.Equal(FlagOptions.Info(FlagOption.Flag14Evaluate).Citation, evaluate.Citation);

        var native = FlagOptions.Warning(FlagOption.FlagNativeArithmeticOperation, "an arithmetic operation");
        Assert.Equal("flag-native-arithmetic", native.ConstructId);
        Assert.EndsWith("— flagged by >>FLAG-NATIVE-ARITHMETIC", native.Message, StringComparison.Ordinal);
    }
}
