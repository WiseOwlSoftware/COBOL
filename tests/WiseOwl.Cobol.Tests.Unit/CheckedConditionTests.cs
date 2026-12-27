// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ISO §2023:14.6.13.1.1's raise rule for every <see cref="CheckedCondition"/>: "if checking for an exception that occurs is not enabled, no exception condition is
/// raised", and an enabled one is raised under its own name with Table 13's fatality. Each condition is probed through the one raise
/// (<see cref="ExceptionEngine.RaiseIfEnabled"/>), so a member whose catalog row names another exception, or whose checking another member's bit answers, fails here.
/// </summary>
public sealed class CheckedConditionTests
{
    public static TheoryData<CheckedCondition> Conditions() => [.. Enum.GetValues<CheckedCondition>()];

    /// <summary>The exception-name a member stands for, from the member's own spelling: <c>BoundRefMod</c> is EC-BOUND-REF-MOD.</summary>
    private static string NameOf(CheckedCondition condition) =>
        "EC-" + Regex.Replace(condition.ToString(), "(?<!^)(?=[A-Z])", "-").ToUpperInvariant();

    [Theory]
    [MemberData(nameof(Conditions))]
    public void ACondition_IsRaisedUnderItsOwnCheckingAlone_WithItsNameAndTable13Fatality(CheckedCondition condition)
    {
        Assert.True(ExceptionCatalog.TryGet(NameOf(condition), out var row), $"{NameOf(condition)} is no Table 13 exception-name");
        Assert.Equal(condition, row.Gate);
        Assert.Equal(row, ExceptionCatalog.Of(condition));

        var engine = new ExceptionEngine(new ModuleStack());
        foreach (var other in Enum.GetValues<CheckedCondition>()) engine.SetChecking(other, other != condition);
        Assert.False(engine.RaiseIfEnabled(condition, "probe"));
        Assert.Null(engine.Last.Name);   // every OTHER condition is checked, and nothing was recorded

        engine.PushAllCheckingOff();
        engine.SetChecking(condition, true);
        if (row.Fatality is EcFatality.Nonfatal)
            Assert.True(engine.RaiseIfEnabled(condition, "probe"));   // §2023:14.6.13.1.4 GR4: no declarative qualifies, and the statement goes on
        else
            Assert.Equal(row.Name, Assert.Throws<CobolFatalException>(() => engine.RaiseIfEnabled(condition, "probe")).EcName);
        Assert.Equal(row.Name, engine.Last.Name);
        Assert.Equal(row.Fatality is not EcFatality.Nonfatal, engine.Last.IsFatal);
    }

    /// <summary>The bits are the members' values: they are dense from 0, so the catalog's table of rows has no hole, and they fit <see cref="CheckingFlags"/>' 128 bits.</summary>
    [Fact]
    public void TheValues_AreTheOrdinalsOfOneBitSet()
    {
        var values = Enum.GetValues<CheckedCondition>();
        Assert.Equal(Enumerable.Range(0, values.Length), values.Select(v => (int)v));
        Assert.InRange(values.Length, 1, 128);
    }

    /// <summary>A stop that cannot return raises the condition when it is checked and is the abort that names none when it is not (§2023:14.6.13.1.1).</summary>
    [Fact]
    public void AViolation_IsTheConditionWhenChecked_AndAnAbortThatRaisesNoneOtherwise()
    {
        var engine = new ExceptionEngine(new ModuleStack());
        Assert.IsType<CobolImplementorFatalException>(engine.Violation(CheckedCondition.OoNull, "probe"));
        Assert.Null(engine.Last.Name);
        engine.SetChecking(CheckedCondition.OoNull, true);
        Assert.Equal("EC-OO-NULL", Assert.Throws<CobolFatalException>(() => engine.Violation(CheckedCondition.OoNull, "probe")).EcName);
    }

    /// <summary>§2023:14.7.6: an EC-DATA-INCOMPATIBLE of the implied statements of a CORRESPONDING phrase "is set to exist after all of the implied statements are completed":
    /// it is held inside the region, the first one is handed back at its end, and another condition is not held.</summary>
    [Fact]
    public void DataIncompatible_IsHeldInACorrespondingRegion_AndNoOtherConditionIs()
    {
        var engine = new ExceptionEngine(new ModuleStack());
        engine.SetChecking(CheckedCondition.DataIncompatible, true);
        engine.SetChecking(CheckedCondition.BoundSubscript, true);
        engine.DataIncompatibleDeferBegin();
        engine.RaiseIfEnabled(CheckedCondition.DataIncompatible, "first");
        engine.RaiseIfEnabled(CheckedCondition.DataIncompatible, "second");
        Assert.Null(engine.Last.Name);
        Assert.Throws<CobolFatalException>(() => engine.RaiseIfEnabled(CheckedCondition.BoundSubscript, "probe"));
        Assert.Equal("first", engine.DataIncompatibleDeferEnd());
        Assert.Throws<CobolFatalException>(() => engine.RaiseIfEnabled(CheckedCondition.DataIncompatible, "after"));
    }

    /// <summary>Each EC-EXTERNAL condition, alone, turns on exactly its own bit of the activating element's half (§2023:14.8.4.1).</summary>
    [Theory]
    [InlineData(CheckedCondition.ExternalFormatConflict, ExternalChecks.FormatConflict)]
    [InlineData(CheckedCondition.ExternalDataMismatch, ExternalChecks.DataMismatch)]
    [InlineData(CheckedCondition.ExternalFileMismatch, ExternalChecks.FileMismatch)]
    public void AnExternalCondition_SetsItsOwnBitOfTheActivatingMask(CheckedCondition condition, ExternalChecks expected)
    {
        var engine = new ExceptionEngine(new ModuleStack());
        Assert.Equal((int)ExternalChecks.None, engine.ExternalActivatingMask);
        engine.SetChecking(condition, true);
        Assert.Equal((int)expected, engine.ExternalActivatingMask);
    }

    /// <summary>A statement guard is emitted for every condition the run time asks about.</summary>
    [Theory]
    [MemberData(nameof(Conditions))]
    public void EveryCondition_HasAStatementGuard(CheckedCondition condition) =>
        Assert.Contains(EcCheckingEmitter.Gates, row => row.Gate == condition);
}
