// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// the invariants of the exact Int128 carrier, pinned at and just inside its boundary.
/// </summary>
/// <remarks>
/// <para><b>1. Never wrap.</b> D1 evaluates the exact intrinsic family as unscaled <see cref="Int128"/> values, and
/// §2023:14.7.5 GR5 makes an arithmetic operation that takes the intermediate outside the implementor's checked range
/// the SIZE ERROR condition — not a modular wrap. A policy implemented only for MEDIAN and
/// MIDRANGE, with helpers named after MEDIAN's halving, would leave SUM's <c>s += x</c> and RANGE's <c>max - min</c>
/// unguarded and returning a SIGN-FLIPPED value through an <c>ON SIZE ERROR</c> phrase that was not
/// taken. Each carrier entry that can leave the carrier is pinned below AND at the boundary.</para>
/// <para><b>2. A standard mode never touches the carrier's boundary at all.</b> §2023:15.4.1 r1 admits no approximation
/// under STANDARD-DECIMAL / STANDARD-BINARY: the returned value shall EQUAL the equivalent arithmetic expression,
/// and §2023:8.8.1.5.2 GR1 converts each argument to the SDIDI individually — so no common scale is ever formed. The
/// NATIVE arms align first, and alignment multiplies (a 31-digit integer beside a scale-18 operand needs 49
/// digits), so exactly the arms that CROSS-ALIGN must route to their <c>…Dec</c> bodies under a standard mode.
/// That routing is not built one arm at a time (the summing family, MOD and REM must not stay
/// on the Int128 lane), and the pure selection arms, which form no common scale, stay out of it.</para>
/// </remarks>
public sealed class ExactCarrierBoundaryDriftTests
{
    private static readonly Int128 Max = Int128.MaxValue;

    // ── 1. The carrier boundary ────────────────────────────────────────────────────────────────────────────

    /// <summary>At the boundary every guarded entry raises the §2023:14.7.5 GR5 size error, carrying the Table 13
    /// level-3 name that <c>EcEmitter</c>'s ON SIZE ERROR arm filters on.</summary>
    [Theory]
    [InlineData("SUM")]
    [InlineData("RANGE")]
    [InlineData("MEDIAN-ODD")]
    [InlineData("MEDIAN-EVEN")]
    [InlineData("MIDRANGE")]
    [InlineData("MOD")]
    [InlineData("ABS")]
    [InlineData("COMBINED-DATETIME")]
    [InlineData("COMBINED-DATETIME-SCALE")]
    public void AtTheBoundary_TheExactCarrierRaisesEcSizeOverflow(string which)
    {
        var e = Assert.Throws<CobolSizeError>(() => AtBoundary(which));
        Assert.Equal("EC-SIZE-OVERFLOW", e.EcName);
        Assert.Contains("outside the Int128 carrier's range", e.Message);
        Assert.Contains("§2023:14.7.5 GR5", e.Message);
    }

    private static Int128 AtBoundary(string which) => which switch
    {
        // Three arguments each individually inside the carrier whose SUM is not: the shape RescaleEscape's
        // per-argument bound cannot see, and the one measurable from COBOL source.
        "SUM" => CobolIntrinsics.SumScaled(Max / 2, Max / 2, Max / 2),
        // A positive maximum less a negative minimum — the difference is up to twice the larger operand.
        "RANGE" => CobolIntrinsics.RangeScaled(Max, Int128.MinValue + 1),
        // The ×10 / ×5 that keeps the halving exact spends a decimal digit of headroom.
        "MEDIAN-ODD" => CobolIntrinsics.MedianScaled(Max / 2),
        "MEDIAN-EVEN" => CobolIntrinsics.MedianScaled(Max / 2, Max / 2),
        "MIDRANGE" => CobolIntrinsics.MidrangeScaled(Max / 2, Max / 2),
        // b × FUNCTION INTEGER(a/b) reaches |a| + |b| once the floor adjustment fires on opposite signs.
        "MOD" => CobolIntrinsics.ModScaled(Max, -(Max - 1)),
        // -Int128.MinValue wraps to itself: the magnitude 2^127 is the one value past the carrier.
        "ABS" => CobolIntrinsics.AbsScaled(Int128.MinValue),
        // §2023:15.17.4 RV1 at seconds scale 27 is read at scale 32: the last integer date (3,067,671, §2023:15.5.2)
        // × 10^32 is 3.07e38, past the carrier's 1.7e38 — the product the exact lane formed raw.
        "COMBINED-DATETIME" => CobolDate.CombinedDatetime(3067671, 0, 27),
        // Scale 34 + 5 is past the 10^38 power table; the date is at least 1, so the value is past the carrier too.
        "COMBINED-DATETIME-SCALE" => CobolDate.CombinedDatetime(1, 5, 34),
        _ => throw new ArgumentOutOfRangeException(nameof(which)),
    };

    /// <summary>⛔ The failure branch of the guard above must be reachable ONLY at the boundary: one step inside
    /// it, every one of these returns its exact §2023:15.4.1 value. A guard that raised early would be just as wrong
    /// as one that wrapped, and a green boundary theory alone cannot tell the two apart.</summary>
    [Fact]
    public void JustInsideTheBoundary_TheExactCarrierStillAnswersExactly()
    {
        Assert.Equal(Max, CobolIntrinsics.SumScaled(Max - 1, 1));
        Assert.Equal(Max, CobolIntrinsics.SumScaled(Max - 3, 1, 1, 1));
        Assert.Equal(Max, CobolIntrinsics.RangeScaled(Max, 0));
        Int128 tenth = Max / 10;
        Assert.Equal(tenth * 10, CobolIntrinsics.MedianScaled(tenth));               // odd ⇒ middle × 10
        Assert.Equal(tenth * 5, CobolIntrinsics.MidrangeScaled(tenth, 0));           // (max + min) × 5
        Assert.Equal(4, CobolIntrinsics.ModScaled(-11, 5));                          // §2023:15.64.4 NOTE's sign table
        Assert.Equal(-1, CobolIntrinsics.RemScaled(-11, 5));                         // §2023:15.77.4 truncates
        Assert.Equal(Max, CobolIntrinsics.AbsScaled(Int128.MinValue + 1));           // -(2^127 - 1): the largest magnitude that fits
        Assert.Equal(Max, CobolIntrinsics.AbsScaled(Max));
        // One scale digit inside COMBINED-DATETIME's boundary: 3,067,671 × 10^31 fits, and the seconds add exactly.
        Assert.Equal(3067671 * Int128.Parse("10000000000000000000000000000000") + 5,
                     CobolDate.CombinedDatetime(3067671, 5, 26));
        Assert.Equal(1000005, CobolDate.CombinedDatetime(1, 5, 1));                 // 1 + 0.5/100000 at scale 6
    }

    /// <summary>The pure-SELECTION arms are the complement, and they must STAY out: §2023:15.59.4 / §2023:15.63.4 / §2023:15.71.4
    /// / §2023:15.72.4 return the content or the ordinal of an argument, so re-routing them onto the SDIDI would undo
    /// the own-scale comparison. Measuring the complement is the half a membership test always omits.</summary>
    [Fact]
    public void ThePureSelectionArms_AreNotRoutedAsCrossAligning()
    {
        foreach (var sel in new[] { IntrinsicFunction.Max, IntrinsicFunction.Min, IntrinsicFunction.OrdMax, IntrinsicFunction.OrdMin })
        {
            Assert.False(IntrinsicCarrierRules.CrossAligningFunctions.Contains(sel),
                $"{sel} is pure selection (RawArgPairs rescales each argument to its OWN scale) — it forms no "
                + "common scale and has no boundary to escape (kb/Work PB65)");
        }
    }

    /// <summary>The selection arms stay OUT of the set of equivalent expressions for the reason MAX / MIN left the cross-aligned set: the
    /// returned value is the CONTENT of an argument (§2023:15.59.4 RV1, §2023:15.63.4 RV1), not an expression over it. A standard mode
    /// converts their arguments for the comparison (§2023:8.8.4.2.4), through <c>SelectionFunctions</c>.</summary>
    [Fact]
    public void ThePureSelectionArms_AreNotRoutedByTheirArgumentLift()
    {
        foreach (var sel in new[] { IntrinsicFunction.Max, IntrinsicFunction.Min, IntrinsicFunction.OrdMax, IntrinsicFunction.OrdMin, IntrinsicFunction.Integer })
            Assert.False(IntrinsicCarrierRules.EquivalentExpressionUnaryArms.Contains(sel),
                $"{sel} returns a value defined without an equivalent arithmetic expression (§2023:15.59.4 r1, §2023:15.63.4 r1, "
                + "§2023:15.71.4 r1, §2023:15.72.4 r1, §2023:15.44.4 r1), so it is no member of the set of equivalent expressions (kb/Work PB2965)");
    }
}
