// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE EXACT COMBINED-DATETIME LANE NEVER WRAPS (kb/Work PB6560). §2023:15.17.4 RV1 makes the value equal
/// argument-1 + argument-2/100000; a result the Int128 carrier cannot hold is the §2023:14.7.5 size error
/// (EC-SIZE-OVERFLOW), not a modular wrap.
/// </summary>
public sealed class CobolDateCombinedDatetimeBoundaryTests
{
    [Fact]
    public void FineScaledSecondsPastTheCarrierRaiseSizeError()
    {
        // 150000 * 10^(31+5) = 1.5e41 > Int128.MaxValue (1.7e38): the old arm wrapped and answered a plausible value.
        Assert.Throws<CobolSizeError>(() => CobolDate.CombinedDatetime(150000, Int128.Parse("5000000000000000000000000000000"), 31));
    }

    [Fact]
    public void ScalePastThePowerTableRaisesSizeErrorNotAnArgumentFault()
    {
        // scale 34 + 5 = 39: 10^39 is outside the carrier, and the date is >= 1, so the value is unrepresentable.
        Assert.Throws<CobolSizeError>(() => CobolDate.CombinedDatetime(1, 5, 34));
    }

    [Fact]
    public void ResultInsideTheCarrierIsUnchanged()
    {
        // 1 + 0.5/100000 at seconds scale 1: unscaled 10^6 + 5 at scale 6.
        Assert.Equal((Int128)1000005, CobolDate.CombinedDatetime(1, 5, 1));
    }
}
