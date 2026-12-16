// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ WHETHER A FLAG OPTION IS ON, AND THE WARNING IT THEN DRAWS, ARE EACH WRITTEN ONCE. Two stages flag
/// constructs: the compiler's <c>FlagConformancePass</c> (a construct of the parse tree) and the conditional-compilation stage
/// (the frontend-inline FLAG-14 options b and c, whose constructs never reach the tree). Neither keeps its own ON/OFF fold
/// (a <c>FlagScanState</c> dictionary beside <see cref="FlagState"/>) or spells its own warning, so a change to the GR5
/// default, the ALL fan-out or the message made in one would be silently missing from the other. <see cref="FlagState"/> is the
/// one fold (its <see cref="FlagState.Scan"/> is the stage's running form) and <see cref="FlagOptions.Warning"/> the one
/// warning. The test below holds the running form to the compile-time fold.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class FlagFoldDriftTests
{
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
}
