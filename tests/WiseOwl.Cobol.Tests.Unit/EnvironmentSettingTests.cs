// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// An implementor setting the runtime cannot read stops the run, naming the variable, its value and what it accepts
/// (<see cref="EnvironmentSetting"/>, kb/Work PB5918); an unset or blank one is the setting's default. Every case reads a
/// VALUE, never the process environment: an unreadable value set there would stop each run unit that another test class
/// starts meanwhile.
/// </summary>
public sealed class EnvironmentSettingTests
{
    [Theory]
    [InlineData(null, true, true)]
    [InlineData("", false, false)]
    [InlineData("   ", true, true)]
    [InlineData("on", false, true)]
    [InlineData(" 1 ", false, true)]
    [InlineData("True", false, true)]
    [InlineData("yes", false, true)]
    [InlineData("OFF", true, false)]
    [InlineData("0", true, false)]
    [InlineData("false", true, false)]
    [InlineData(" No ", true, false)]
    public void Switch_ReadsTheOnOffVocabulary(string? value, bool whenUnset, bool expected) =>
        Assert.Equal(expected, EnvironmentSetting.Switch("WISEOWL_COBOL_TEST", value, whenUnset));

    [Theory]
    [InlineData("of", true, "WISEOWL_COBOL_TEST='of' is not ON, 1, TRUE or YES (on) or OFF, 0, FALSE or NO (off); unset it to leave it on")]
    [InlineData(" maybe ", false, "WISEOWL_COBOL_TEST='maybe' is not ON, 1, TRUE or YES (on) or OFF, 0, FALSE or NO (off); unset it to leave it off")]
    [InlineData("2", false, "WISEOWL_COBOL_TEST='2' is not ON, 1, TRUE or YES (on) or OFF, 0, FALSE or NO (off); unset it to leave it off")]
    public void Switch_StopsTheRun_OnAnyOtherValue(string value, bool whenUnset, string message)
    {
        var e = Assert.Throws<CobolImplementorFatalException>(() => EnvironmentSetting.Switch("WISEOWL_COBOL_TEST", value, whenUnset));
        Assert.Equal(message, e.Message);
    }

    /// <summary>The warm-up switch shares the vocabulary: before kb/Work PB5918 it compared case-sensitively, so <c>OFF</c>
    /// warmed up, and any typo warmed up too.</summary>
    [Fact]
    public void TheWarmupSwitch_IsOffForOff_AndStopsTheRunForATypo()
    {
        Assert.False(EnvironmentSetting.Switch(CollationRuntime.WarmupVariable, "OFF", whenUnset: false));
        var e = Assert.Throws<CobolImplementorFatalException>(() => EnvironmentSetting.Switch(CollationRuntime.WarmupVariable, "of", whenUnset: false));
        Assert.StartsWith("COBOL_COLLATION_WARMUP='of' is not ", e.Message, StringComparison.Ordinal);
    }
}
