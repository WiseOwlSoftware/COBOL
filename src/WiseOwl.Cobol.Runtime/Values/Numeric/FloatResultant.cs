// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The one transfer of an arithmetic value into a floating-point resultant identifier: the
/// float arm of the arithmetic store, the twin of the fixed-point arm's <c>FixedPointStore.TryStore</c>/<c>Store</c>.
/// <para>§2023:14.7.4.3 rules 3-10 speak of "the resultant identifier" with no floating-point exemption, and a binary32
/// or binary64 resultant cannot represent most values exactly: 0.1 is not a FLOAT-SHORT value, and 16777217 is not
/// either. So every mode applies here exactly as it does at a decimal scale, rule 10 "If the TRUNCATION phrase is
/// specified or implied, and the arithmetic value cannot be represented exactly in the resultant identifier, the
/// arithmetic value is rounded to the nearest value nearer to zero that can be represented in the resultant
/// identifier", rule 8's TOWARD-GREATER, rule 9's TOWARD-LESSER, rule 3's AWAY-FROM-ZERO, the three
/// nearest-* tie rules (4, 5, 6), and rule 7's PROHIBITED, "the EC-SIZE-TRUNCATION exception condition is set to
/// exist, the size error condition exists, and the content of the resultant identifier is unchanged".
/// The store is therefore not a bare IEEE round-to-nearest-even cast, which under
/// implied TRUNCATION would store 0.1 into a FLOAT-SHORT as 0.10000000149 (farther from zero than the value).</para>
/// <para>The capacity half is §2023:14.7.5 case 3: "if, after radix point alignment and any applicable rounding
/// specifications, the result of an arithmetic statement is further from zero than permitted for the associated
/// resultant data item". For a binary format that is ISO/IEC 60559's overflow: the value
/// rounded under the mode with an unbounded exponent exceeds the format's largest finite magnitude. So a value
/// just past <c>MaxValue</c> truncates back to <c>MaxValue</c> and fits (exactly as 9.99 truncates to 9.9 in a
/// <c>PIC 9V9</c>), while the same value rounded AWAY-FROM-ZERO is the size error (the exponent, not the
/// significand, is a binary format's "integer part").</para>
/// <para>The other end is case 4: a nonzero result "nearer to zero than permitted for the associated resultant data
/// item": ISO/IEC 60559's underflow, taken as the value that the mode rounds to zero, since a subnormal
/// is a value the format holds. Which editions, resultants and statements make it a size error is the compiler's question
/// (<c>FloatUnderflow</c>), handed to the checked forms as <c>underflowIsSizeError</c>; the unchecked landing stores the
/// zero.</para>
/// <para>The arithmetic value is the one the carrier holds: a scaled <see cref="Int128"/>/<see cref="UInt128"/> or
/// an SDIDI is exact, and is converted in one rounding (never through a binary64 first, a double rounding lands
/// a value just above a binary32 midpoint on the even side); a binary64 intermediate is the value
/// native arithmetic produced (docs/conformance DOC-A.1-123, an expression whose resultant set is all floating-point
/// evaluates in binary64), so a binary64 resultant holds it exactly under every mode and only a binary32 resultant
/// rounds it.</para>
/// <para>A non-finite value (NaN, ±Infinity) transfers unchanged and is never the size error: it is not a result
/// that is "further from zero" than a finite one, it is the §2023:14.6.13.2 GR3 EC-DATA-NOT-FINITE content its
/// sending read already answers for (docs/conformance DOC-A.1-70).</para>
/// <para>Cost: a binary64 intermediate into a binary64 resultant is an identity; every other landing is the
/// nearest binary64 (<see cref="CobolFloat.ScaledToDouble"/>, one IEEE divide, or a decimal parse past 2^53) plus
/// at most four exact comparisons, which ride <see cref="CobolFloat.TryExactScaled"/>'s allocation-free carrier
/// path for every PICTURE-shaped scale; the tie test is integer arithmetic.</para>
/// </summary>
[GeneratedCodeCallable]
public static class FloatResultant
{
    // ── The entry points, one per value carrier; each has an unchecked form (the no-phrase store) and a checked
    //    Try form (ON SIZE ERROR / EC-SIZE checking, false is the size error condition, receiver unchanged). ──

    /// <summary>The unchecked landing of a binary64 intermediate: the mode-rounded value (an overflow lands as ISO/IEC
    /// 60559's overflow result for the mode, the no-phrase disposition, docs/conformance DOC-A.1-70), and a
    /// PROHIBITED-inexact value raises (<see cref="Unchecked"/>).</summary>
    /// <param name="v">The value to store.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    [GeneratedCodeCallable]
    public static double FromReal(double v, CobolRounding mode, bool single) =>
        Unchecked(LandReal(v, mode, single, out Outcome o), o, mode);

    /// <summary>The checked landing of a binary64 intermediate: <c>false</c> is the size error condition,
    /// §2023:14.7.5 case 3 (further from zero than the resultant permits), §2023:14.7.4.3 GR7 (PROHIBITED, inexact), or, where
    /// <paramref name="underflowIsSizeError"/> says the statement's edition makes it one, case 4 (a nonzero value the resultant
    /// would hold as zero).</summary>
    /// <param name="v">The value to store.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    /// <param name="landed">The value the item takes; not to be stored when the answer is false.</param>
    [GeneratedCodeCallable]
    public static bool TryFromReal(double v, CobolRounding mode, bool single, bool underflowIsSizeError, out double landed)
    {
        landed = LandReal(v, mode, single, out Outcome o);
        return Admits(o, mode, underflowIsSizeError);
    }

    /// <summary>The unchecked landing of an exact scaled value <c>unscaled × 10^(−scale)</c>.</summary>
    /// <param name="unscaled">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    [GeneratedCodeCallable]
    public static double FromScaled(Int128 unscaled, int scale, CobolRounding mode, bool single) =>
        Unchecked(LandExact(unscaled < 0, DecUnscaled.UAbs(unscaled), scale, mode, single, out Outcome o), o, mode);

    /// <inheritdoc cref="TryFromReal"/>
    [GeneratedCodeCallable]
    public static bool TryFromScaled(Int128 unscaled, int scale, CobolRounding mode, bool single, bool underflowIsSizeError, out double landed)
    {
        landed = LandExact(unscaled < 0, DecUnscaled.UAbs(unscaled), scale, mode, single, out Outcome o);
        return Admits(o, mode, underflowIsSizeError);
    }

    /// <summary>The unchecked landing of an exact unsigned-wide scaled value (a 16-byte unsigned COMP-5 operand,
    /// whose container range reaches 2^128 − 1).</summary>
    /// <param name="unscaled">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    [GeneratedCodeCallable]
    public static double FromUnsignedScaled(UInt128 unscaled, int scale, CobolRounding mode, bool single) =>
        Unchecked(LandExact(false, unscaled, scale, mode, single, out Outcome o), o, mode);

    /// <inheritdoc cref="TryFromReal"/>
    [GeneratedCodeCallable]
    public static bool TryFromUnsignedScaled(UInt128 unscaled, int scale, CobolRounding mode, bool single, bool underflowIsSizeError, out double landed)
    {
        landed = LandExact(false, unscaled, scale, mode, single, out Outcome o);
        return Admits(o, mode, underflowIsSizeError);
    }

    /// <summary>The unchecked landing of an SDIDI <c>Sig × 10^Exp</c> (exact, its significand never exceeds 34
    /// digits, so its magnitude always fits the carrier).</summary>
    /// <param name="v">The value to store.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    [GeneratedCodeCallable]
    public static double FromDec(CobolDec v, CobolRounding mode, bool single) => v.IsNonFinite ? v.ToDouble() :
        Unchecked(LandExact(v.Sig < 0, DecUnscaled.UAbs(v.Sig), -v.Exp, mode, single, out Outcome o), o, mode);

    /// <inheritdoc cref="TryFromReal"/>
    [GeneratedCodeCallable]
    public static bool TryFromDec(CobolDec v, CobolRounding mode, bool single, bool underflowIsSizeError, out double landed)
    {
        if (v.IsNonFinite) { landed = v.ToDouble(); return true; }   // no size error: the item holds the NaN or the infinity
        landed = LandExact(v.Sig < 0, DecUnscaled.UAbs(v.Sig), -v.Exp, mode, single, out Outcome o);
        return Admits(o, mode, underflowIsSizeError);
    }

    /// <summary>The unchecked landing of an exact native value (<see cref="CobolExact"/>) - every digit of it, on
    /// whichever form holds it: a float item's 41-digit binary expansion lands as the item (the SDIDI's 34-digit image of it, truncated,
    /// would sit one binary64 below), and a value past the 256-bit form lands from its arbitrary-precision integer. An engine's approximation
    /// that entered the exact lane (<see cref="CobolExact.FromApproximation"/>) lands as the binary64 it is.</summary>
    /// <param name="v">The value to store.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    [GeneratedCodeCallable]
    public static double FromExact(CobolExact v, CobolRounding mode, bool single) =>
        Unchecked(LandExactValue(v, mode, single, out Outcome o), o, mode);

    /// <inheritdoc cref="TryFromReal"/>
    [GeneratedCodeCallable]
    public static bool TryFromExact(CobolExact v, CobolRounding mode, bool single, bool underflowIsSizeError, out double landed)
    {
        landed = LandExactValue(v, mode, single, out Outcome o);
        return Admits(o, mode, underflowIsSizeError);
    }

    // ── The raising forms: the third caller shape, an expression with no SIZE ERROR phrase to offer and no
    //    arithmetic statement to hang a flag on, compiled when EC-SIZE-TRUNCATION checking is enabled at the
    //    activating statement (§2023:14.7.5 case 3 + no-phrase rule 4; the float twin of FixedPointStore.StoreOrRaise). Callers
    //    include the §2023:14.2.3 GR9/GR10 argument crossings ("a COMPUTE statement without the ROUNDED phrase" into
    //    a floating-point formal) on the CALL lane (CobolArgAdapt.LandForFormal) and the INVOKE lane.
    //   ──

    /// <summary>The raising landing of a binary64 intermediate.</summary>
    /// <param name="v">The value to store.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    [GeneratedCodeCallable]
    public static double FromRealOrRaise(double v, CobolRounding mode, bool single, bool underflowIsSizeError) =>
        TryFromReal(v, mode, single, underflowIsSizeError, out double landed) ? landed : throw CobolSizeError.FloatTruncation(single, underflowIsSizeError);

    /// <summary>The raising landing of an exact scaled value.</summary>
    /// <param name="unscaled">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    [GeneratedCodeCallable]
    public static double FromScaledOrRaise(Int128 unscaled, int scale, CobolRounding mode, bool single, bool underflowIsSizeError) =>
        TryFromScaled(unscaled, scale, mode, single, underflowIsSizeError, out double landed) ? landed : throw CobolSizeError.FloatTruncation(single, underflowIsSizeError);

    /// <summary>The raising landing of an exact unsigned-wide scaled value.</summary>
    /// <param name="unscaled">The value to store, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the value; below zero for the positions of a trailing P.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    [GeneratedCodeCallable]
    public static double FromUnsignedScaledOrRaise(UInt128 unscaled, int scale, CobolRounding mode, bool single, bool underflowIsSizeError) =>
        TryFromUnsignedScaled(unscaled, scale, mode, single, underflowIsSizeError, out double landed) ? landed : throw CobolSizeError.FloatTruncation(single, underflowIsSizeError);

    /// <summary>The raising landing of an SDIDI.</summary>
    /// <param name="v">The value to store.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    [GeneratedCodeCallable]
    public static double FromDecOrRaise(CobolDec v, CobolRounding mode, bool single, bool underflowIsSizeError) =>
        TryFromDec(v, mode, single, underflowIsSizeError, out double landed) ? landed : throw CobolSizeError.FloatTruncation(single, underflowIsSizeError);

    /// <summary>The raising landing of an exact native value.</summary>
    /// <param name="v">The value to store.</param>
    /// <param name="mode">The rounding to a value the resultant item can hold.</param>
    /// <param name="single">Whether the resultant item is binary32, and not binary64.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error.</param>
    [GeneratedCodeCallable]
    public static double FromExactOrRaise(CobolExact v, CobolRounding mode, bool single, bool underflowIsSizeError) =>
        TryFromExact(v, mode, single, underflowIsSizeError, out double landed) ? landed : throw CobolSizeError.FloatTruncation(single, underflowIsSizeError);

    // ── The rounding ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>What a landing did: stored the value itself, rounded it (the mode chose a neighbor), or found it
    /// further from zero than the resultant permits (§2023:14.7.5 case 3) or nearer to zero (case 4: a nonzero value whose
    /// rounded form is zero, the smallest nonzero magnitude being a subnormal).</summary>
    private enum Outcome { Exact, Rounded, Overflow, Underflow }

    /// <summary>The §2023:14.7.4.3 mode on the landing's magnitude, the one rounding decision's step
    /// (<see cref="RoundingRule.StepOf"/>), with PROHIBITED landing as TRUNCATION: r7's inexact value is
    /// never stored, and this lane measures first and lets <see cref="Admits"/> / <see cref="Unchecked"/> refuse it.</summary>
    private static MagnitudeStep StepOf(CobolRounding mode, bool neg) =>
        RoundingRule.StepOf(mode == CobolRounding.Prohibited ? CobolRounding.Truncation : mode, neg);

    /// <summary>Whether a checked store commits: never on an overflow (§2023:14.7.5 case 3), on an underflow only where the
    /// edition does not make it a size error (case 4), and under PROHIBITED only when the value was representable exactly
    /// (§2023:14.7.4.3 GR7).</summary>
    private static bool Admits(Outcome o, CobolRounding mode, bool underflowIsSizeError) => o switch
    {
        Outcome.Exact => true,
        Outcome.Rounded => mode != CobolRounding.Prohibited,
        Outcome.Underflow => mode != CobolRounding.Prohibited && !underflowIsSizeError,
        _ => false,
    };

    /// <summary>The unchecked (no-phrase) landing's disposition: the landed value, an overflow included (ISO/IEC 60559's
    /// overflow result for the mode, docs/conformance DOC-A.1-70), except a PROHIBITED value the format cannot represent
    /// exactly, one past its range included, which raises <see cref="CobolSizeError.ProhibitedInexact"/>, §2023:14.7.4.3 GR7 leaves the resultant
    /// identifier unchanged whether or not checking is enabled.</summary>
    private static double Unchecked(double landed, Outcome o, CobolRounding mode) =>
        o != Outcome.Exact && mode == CobolRounding.Prohibited ? throw CobolSizeError.ProhibitedInexact() : landed;


    /// <summary>A binary64 intermediate. Into a binary64 resultant it is representable: every mode stores it
    /// unchanged; into a binary32 resultant it is the exact value <paramref name="v"/> to round (sticky 0).</summary>
    private static double LandReal(double v, CobolRounding mode, bool single, out Outcome outcome)
    {
        outcome = Outcome.Exact;
        if (!single || !double.IsFinite(v) || v == 0) return v;
        bool neg = v < 0;
        return Signed(neg, LandBinary32(Math.Abs(v), 0, StepOf(mode, neg), out outcome));
    }

    /// <summary>An exact value <c>±magnitude × 10^(−scale)</c>: its correctly rounded binary64 (the nearest,
    /// ties-to-even) plus the one exact comparison that says which side of it the value lies on, then the mode's
    /// choice between the two representable neighbors.</summary>
    private static double LandExact(bool neg, UInt128 mag, int scale, CobolRounding mode, bool single, out Outcome outcome)
    {
        outcome = Outcome.Exact;
        return mag == 0 ? 0.0 : LandMagnitude(neg, new ExactMagnitude(mag, scale), mode, single, out outcome);
    }

    /// <summary>An exact native value (<see cref="CobolExact"/>): one that is a binary64 (a float item's content, an approximation) as that binary64
    /// (identity into a binary64 resultant, the one rounding into a binary32 one; an infinity or a NaN transfers unchanged), a value of at most
    /// 128 bits as every scaled value lands, and a wider one as the magnitude its arbitrary-precision form writes out.</summary>
    private static double LandExactValue(CobolExact v, CobolRounding mode, bool single, out Outcome outcome)
    {
        if (v.TryBinary64(out double binary64)) return LandReal(binary64, mode, single, out outcome);
        outcome = Outcome.Exact;
        if (v.IsNaN) return double.NaN;
        return v.TryMagnitude(out UInt128 magnitude, out int scale)
            ? LandExact(v.Sign < 0, magnitude, scale, mode, single, out outcome)
            : LandMagnitude(v.Sign < 0, v.BinaryMagnitude(), mode, single, out outcome);
    }

    private static double LandMagnitude<T>(bool neg, in T x, CobolRounding mode, bool single, out Outcome outcome)
        where T : struct, IBinary64Magnitude
    {
        double near = x.NearestBinary64();
        int sticky = double.IsInfinity(near) ? 1 : -x.SignAgainst(near);   // sign(|V| − near)
        MagnitudeStep step = StepOf(mode, neg);
        double landed = single ? LandBinary32(near, sticky, step, out outcome) : LandBinary64(near, sticky, x, step, out outcome);
        return Signed(neg, landed);
    }

    private static double Signed(bool neg, double magnitude) => neg ? -magnitude : magnitude;

    /// <summary>2^128: the first magnitude past binary32's largest finite value, as the virtual "next value up"
    /// from <see cref="float.MaxValue"/> (the ISO/IEC 60559 unbounded-exponent successor).</summary>
    private static readonly double Binary32Top = Math.ScaleB(1.0, 128);

    /// <summary>Round the magnitude <c>near + sticky·ε</c> (<paramref name="near"/> ≥ 0 a binary64 or +∞; ε smaller
    /// than any binary64 spacing, so <paramref name="sticky"/> only breaks a tie or decides an exact landing) to
    /// binary32. Everything is exact in binary64: two adjacent binary32 values and their midpoint all are.</summary>
    private static double LandBinary32(double near, int sticky, MagnitudeStep step, out Outcome outcome)
    {
        double lo, hi;
        if (near > Binary32Top || (near == Binary32Top && sticky >= 0))
            return Overflowed(step, float.MaxValue, out outcome);           // at or past 2^128: every mode overflows
        if (near > float.MaxValue) { lo = float.MaxValue; hi = Binary32Top; }
        else
        {
            double f = (float)near;                                         // a binary32 neighbor of near
            if (f == near)
            {
                if (sticky == 0) { outcome = Outcome.Exact; return f; }
                if (sticky > 0) { lo = f; hi = UpBinary32(f); } else { lo = DownBinary32(f); hi = f; }
            }
            else if (f > near) { lo = DownBinary32(f); hi = f; }
            else { lo = f; hi = UpBinary32(f); }
        }
        // The one rounding decision between the two binary32 neighbours: the midpoint measures the value, and r5's even
        // choice is the one whose significand's last bit is 0.
        bool loIsOdd = (BitConverter.SingleToInt32Bits((float)lo) & 1) != 0;
        double pick = RoundingRule.Bumps(step, loIsOdd, CompareToMidpoint(near, sticky, lo, hi)) ? hi : lo;
        if (pick == Binary32Top) return Overflowed(step, float.MaxValue, out outcome);
        outcome = pick == 0 ? Outcome.Underflow : Outcome.Rounded;
        return pick;
    }

    /// <summary>The sign of <c>(near + sticky·ε) − (lo + hi)/2</c>: the midpoint of two adjacent binary32 values is
    /// exact in binary64.</summary>
    private static int CompareToMidpoint(double near, int sticky, double lo, double hi)
    {
        int c = near.CompareTo((lo + hi) * 0.5);
        return c != 0 ? c : sticky;
    }

    private static double UpBinary32(double f) => f == float.MaxValue ? Binary32Top : MathF.BitIncrement((float)f);

    private static double DownBinary32(double f) => MathF.BitDecrement((float)f);

    /// <summary>Round an exact magnitude whose correctly rounded (ties-to-even) binary64 is <paramref name="near"/>
    /// and which lies on the <paramref name="sticky"/> side of it. The two representable neighbors are
    /// <paramref name="near"/> and its successor/predecessor; the nearest-even choice is <paramref name="near"/>
    /// itself, and the other two nearest modes differ from it only on an exact tie (<see cref="ExactMagnitude.IsBinary64Tie"/>).</summary>
    private static double LandBinary64<T>(double near, int sticky, in T x, MagnitudeStep step, out Outcome outcome)
        where T : struct, IBinary64Magnitude
    {
        if (double.IsInfinity(near))
        {
            // |V| ≥ MaxValue + ½ulp. At or past 2^1024 every mode overflows; below it the neighbors are MaxValue and
            // the virtual 2^1024, and a nearest mode takes the virtual one unless the value is exactly the tie and
            // the mode rounds a tie toward zero.
            if (x.AtLeastTwoTo1024()) return Overflowed(step, double.MaxValue, out outcome);
            // The value lies at or above the midpoint of MaxValue (an odd significand) and 2^1024; only a nearest mode
            // asks which (IsBinary64Tie is an exact computation).
            int againstHalf = step is MagnitudeStep.Down or MagnitudeStep.Up || !x.IsBinary64Tie() ? 1 : 0;
            if (RoundingRule.Bumps(step, truncatedIsOdd: true, againstHalf)) return Overflowed(step, double.MaxValue, out outcome);
            outcome = Outcome.Rounded;
            return double.MaxValue;
        }
        if (sticky == 0) { outcome = Outcome.Exact; return near; }
        double lo = sticky > 0 ? near : Math.BitDecrement(near);
        double hi = sticky > 0 ? Math.BitIncrement(near) : near;             // MaxValue's successor is +∞ (virtual)
        // A nearest mode takes `near` (the correctly rounded binary64 is the nearer neighbour, and on a tie is r5's even
        // choice) unless the value is an exact tie, where the one rounding decision picks; a directed mode always picks.
        // (Only those cases ask IsBinary64Tie, an exact computation.)
        double pick = step == MagnitudeStep.NearestTieEven
                      || (step is not (MagnitudeStep.Down or MagnitudeStep.Up) && !x.IsBinary64Tie())
            ? near
            : RoundingRule.Bumps(step, truncatedIsOdd: false, againstHalf: 0) ? hi : lo;
        if (double.IsInfinity(pick)) return Overflowed(step, double.MaxValue, out outcome);
        outcome = pick == 0 ? Outcome.Underflow : Outcome.Rounded;
        return pick;
    }

    /// <summary>An overflow (§2023:14.7.5 case 3). The checked store rejects it; the unchecked one stores ISO/IEC
    /// 60559's overflow result for the direction: the largest finite magnitude when the mode rounds toward zero,
    /// +∞ otherwise.</summary>
    private static double Overflowed(MagnitudeStep step, double max, out Outcome outcome)
    {
        outcome = Outcome.Overflow;
        return step == MagnitudeStep.Down ? max : double.PositiveInfinity;
    }

    /// <summary>The exact magnitude <c>Mag × 10^(−Scale)</c> and the three exact questions the rounding asks of it,
    /// all answered in integer arithmetic over the carrier (no arbitrary-precision type: CobolFloat.TryExactScaled's
    /// exact expansion is the one place a binary64's decimal value is written down).</summary>
    private readonly record struct ExactMagnitude(UInt128 Mag, int Scale) : IBinary64Magnitude
    {
        /// <summary>The correctly rounded (ties-to-even) binary64 of the magnitude: <c>CobolFloat.ScaledToDouble</c>,
        /// the one scaled→double conversion, or its unsigned twin <c>CobolFloat.ScaledMagnitudeToDouble</c> past the
        /// signed carrier.</summary>
        public double NearestBinary64() => Mag <= (UInt128)Int128.MaxValue
            ? CobolFloat.ScaledToDouble((Int128)Mag, Scale)
            : CobolFloat.ScaledMagnitudeToDouble(Mag, Scale);

        /// <summary>sign(c − magnitude) for a finite binary64 <paramref name="c"/> ≥ 0. A magnitude past the signed
        /// carrier compares halves: c/2 is exact (c is nowhere near the subnormals there) and Mag/2 splits into an
        /// integer part and a half bit.</summary>
        public int SignAgainst(double c) => Mag <= (UInt128)Int128.MaxValue
            ? CompareScaled(c, Scale, (Int128)Mag, half: false)
            : CompareScaled(c * 0.5, Scale, (Int128)(Mag >> 1), half: (Mag & 1) != 0);

        /// <summary>|V| ≥ 2^1024, compared as 2^1023 against |V|/2, both of which the arithmetic here holds.</summary>
        public bool AtLeastTwoTo1024() =>
            CompareScaled(Math.ScaleB(1.0, 1023), Scale, (Int128)(Mag >> 1), half: (Mag & 1) != 0) <= 0;

        /// <summary>True when the magnitude is exactly the midpoint of two adjacent binary64 values (normal or
        /// subnormal, or MaxValue and the virtual 2^1024). A midpoint is a dyadic rational <c>O × 2^e</c> with O odd
        /// sitting half a quantum above a grid point, so a value with any factor of 5 left over (10^−Scale's odd
        /// cofactor not cancelled by the digits) can never be one, which is why this is integer arithmetic.</summary>
        public bool IsBinary64Tie()
        {
            UInt128 w = Mag;
            int e2;
            if (Scale > 0)
            {
                if (Scale > 55) return false;                               // 5^56 > 2^128 > Mag: no multiple of it
                UInt128 p5 = Scale <= 54 ? (UInt128)Pow10.FiveAsWide(Scale) : (UInt128)Pow10.FiveAsWide(54) * 5;
                if (w % p5 != 0) return false;
                w /= p5;
                e2 = -Scale;
            }
            else e2 = -Scale;                                               // 10^k = 5^k × 2^k (k = −Scale ≥ 0)
            int tz = (int)UInt128.TrailingZeroCount(w);
            w >>= tz;
            e2 += tz;
            if (Scale < 0)
            {
                // The odd part gains 5^k; a binary64 midpoint's odd part has at most 54 bits, and 5^24 > 2^55.
                int k = -Scale;
                if (k > 23) return false;
                UInt128 p5 = (UInt128)Pow10.FiveAsWide(k);
                if (w > (UInt128.One << 54) / p5) return false;
                w *= p5;
            }
            int bits = 128 - (int)UInt128.LeadingZeroCount(w);
            // V = w·2^e2 (w odd). The grid quantum at V's binade is 2^max(e2 + bits − 53, −1074); a midpoint sits
            // exactly half a quantum off the grid.
            return e2 == Math.Max(e2 + bits - 53, -1074) - 1;
        }

        /// <summary>sign(x·10^s − (h + half/2)) for a finite binary64 <paramref name="x"/> ≥ 0 and an integer
        /// <paramref name="h"/> ≥ 0: through <see cref="CobolFloat.TryExactScaled"/>'s exact expansion of x.</summary>
        private static int CompareScaled(double x, int s, Int128 h, bool half)
        {
            if (!CobolFloat.TryExactScaled(x, s, CobolRounding.TowardLesser, out Int128 floor)) return 1;   // past the carrier
            if (floor != h) return floor > h ? 1 : -1;                      // |x·10^s − floor| < 1, and h is an integer
            bool integral = CobolFloat.TryExactScaled(x, s, CobolRounding.TowardGreater, out Int128 ceil) && ceil == floor;
            if (integral) return half ? -1 : 0;
            if (!half) return 1;                                            // x·10^s ∈ (h, h + 1)
            // x·10^s ∈ (h, h + 1) against h + ½: the two nearest roundings disagree exactly on the half. Each lands
            // on h or h + 1, and a landing the carrier cannot hold is h + 1 = 2^127 (h is Int128.MaxValue there).
            bool awayUp = !CobolFloat.TryExactScaled(x, s, CobolRounding.NearestAwayFromZero, out Int128 away) || away != h;
            bool towardUp = !CobolFloat.TryExactScaled(x, s, CobolRounding.NearestTowardZero, out Int128 toward) || toward != h;
            return awayUp != towardUp ? 0 : awayUp ? 1 : -1;
        }
    }
}

/// <summary>
/// The four exact questions <see cref="FloatResultant"/>'s binary64 rounding asks of a magnitude, whatever form writes it down: the
/// 128-bit carrier's (<c>ExactMagnitude</c>) and the arbitrary-precision form's (<see cref="CobolBig.Binary64Magnitude"/>)
/// - one rounding rule over two spellings of the value.
/// </summary>
internal interface IBinary64Magnitude
{
    /// <summary>The correctly rounded (ties-to-even) binary64 of the magnitude, +infinity past the range.</summary>
    double NearestBinary64();

    /// <summary>sign(c - magnitude) for a finite binary64 <c>c</c> of at least 0.</summary>
    int SignAgainst(double c);

    /// <summary>|V| is at least 2^1024.</summary>
    bool AtLeastTwoTo1024();

    /// <summary>True when the magnitude is exactly the midpoint of two adjacent binary64 values (MaxValue and the virtual 2^1024 included).</summary>
    bool IsBinary64Tie();
}
