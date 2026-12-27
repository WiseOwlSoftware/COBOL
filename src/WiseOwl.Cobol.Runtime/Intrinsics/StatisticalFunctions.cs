// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The functions whose value is a statistic of an argument list (ISO §2023:15): SUM, RANGE, MEAN, MIDRANGE, MEDIAN, VARIANCE and STANDARD-DEVIATION.
/// </summary>
/// <remarks>
/// <para>The bodies of one function stand together, one per carrier, named as <see cref="NumericFunctions"/> names them. The variadic
/// <c>…Scaled</c> and <c>…Wide</c> entries take arguments the emitter has aligned to one scale, so arithmetic on the unscaled values is arithmetic on the
/// values. MEAN has no aligned body: its value is a quotient, the SDIDI's in every mode (<see cref="MeanDec"/>).</para>
/// <para>What the native bodies round, once. A computed value (a sum, a difference, a quotient) is rounded to the SDIDI's 34 digits in
/// the native intermediate rounding mode; the median of an odd count is the content of the selected argument, every digit of it (§2023:15.61.1). SUM,
/// RANGE, MEAN, MIDRANGE and MEDIAN are exact at any size the arbitrary-precision form holds (|value| &lt; 10^6145); VARIANCE and
/// STANDARD-DEVIATION take the 256-bit wide form first and, where their work leaves it, the same identity on the arbitrary-precision form. A
/// 34-digit mean is no approximation of a variance: a mean off by δ adds exactly δ².</para>
/// <para>The binary64 list bodies form their equivalent arithmetic expression in the binary64 intermediate, so a sum or a half-sum that leaves
/// binary64's range is §2023:14.7.5 case 5 (EC-SIZE-OVERFLOW, or EC-SIZE-UNDERFLOW for a nonzero value rounded to zero) through the one check the
/// checked native operators and FUNCTION EXP use (<see cref="CobolFloat.InBinary64Range"/>), never a silent ±Infinity. A list with a non-finite
/// argument keeps its DOC-A.1-70 disposition (<see cref="ListInRange"/>), exactly as a non-finite operand does.</para>
/// </remarks>
[GeneratedCodeCallable]
public static class StatisticalFunctions
{
    // ── SUM (ISO §2023:15.88) ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>SUM (§2023:15.88.4): Σ arguments, at the common scale, exact in Int128 or not at all. (MEAN's numerator is
    /// not this body's: MEAN is the SDIDI quotient in every mode - <see cref="MeanDec"/>.)</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    /// <remarks>The accumulator is <c>checked</c> under one try for the whole loop (entering a try region is free;
    /// a per-iteration guard would not be). §2023:15.88.3 AR1 admits any class-numeric argument list, so the aligned
    /// values are bounded only by <c>NumericRenderer</c>'s per-argument escape, which says nothing about
    /// their sum: three aligned 38-digit arguments exceed the carrier while each one passes. See
    /// <see cref="NumericResults.SizeEscape"/> for why a wrap is never the answer.</remarks>
    [GeneratedCodeCallable]
    public static Int128 SumScaled(params ReadOnlySpan<Int128> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "SUM");
        try
        {
            Int128 s = 0;
            foreach (var x in xs) s = checked(s + x);
            return s;
        }
        catch (OverflowException) { return NumericResults.SizeEscape("SUM"); }
    }

    /// <summary>§2023:15.88 SUM.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double SumReal(params ReadOnlySpan<double> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "SUM");
        double t = 0;
        foreach (double x in xs) t += x;
        return ListInRange(t, xs, nonzero: false, "SUM");
    }

    /// <summary>§2023:15.88 SUM: the §2023:15.88.4 RV1 addition chain, per-op intermediate rounding.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec SumDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "SUM");
        CobolDec s = xs[0];
        for (int i = 1; i < xs.Length; i++) s = ar.Add(s, xs[i]);
        return s;
    }

    /// <summary>SUM (§2023:15.88.4): the exact sum of the arguments at their common scale, rounded once; the binary64 sum when an
    /// argument is binary64 (<see cref="TryBinary64Args"/>).</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact SumExact(CobolRounding mode, params ReadOnlySpan<CobolExact> xs) => Sum(xs, mode);

    /// <summary>SUM (§2023:15.88.4) exactly (see <see cref="MedianWhole"/>): 10000 and .9999999999999999999999999999999 stored at five places
    /// are 10000.99999, not the 10001.00000 of the sum's 34-digit image.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact SumWhole(params ReadOnlySpan<CobolExact> xs) => Sum(xs, null);

    private static CobolExact Sum(ReadOnlySpan<CobolExact> xs, CobolRounding? sdidi)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "SUM");
        if (TryBinary64Args(xs, out double[] doubles, out FloatKind kind)) return Binary64Result(SumReal(doubles), kind);
        CobolExact total = Total(xs);
        return sdidi is { } mode ? CobolExact.FromDec(total.ToDecRounded(mode)) : total;
    }

    /// <summary>The exact sum of the values at their common scale, on the wide form and, past it, the arbitrary-precision one.</summary>
    private static CobolExact Total(ReadOnlySpan<CobolExact> xs)
    {
        CobolExact sum = xs[0];
        for (int i = 1; i < xs.Length; i++) sum = CobolExact.Add(sum, xs[i]);
        return sum;
    }

    /// <summary>SUM (§2023:15.88.4): the sum of the aligned arguments, left to right.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static CobolWide SumWide(params ReadOnlySpan<CobolWide> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "SUM");
        CobolWide sum = default;
        foreach (CobolWide x in xs) sum = CobolWide.Add(sum, x);
        return sum;
    }

    // ── RANGE (ISO §2023:15.76) ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>RANGE (§2023:15.76.4 RV1): <c>FUNCTION MAX − FUNCTION MIN</c>, at the common scale. The subtraction is
    /// the escape: both operands are argument contents that individually passed the per-argument escape, and their
    /// difference is up to twice the larger, so a positive maximum less a negative minimum could wrap to a negative
    /// range, a value §2023:15.76.4 RV1 cannot produce.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static Int128 RangeScaled(params ReadOnlySpan<Int128> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "RANGE");
        return NumericResults.ExactSub(MaxScaled(xs), MinScaled(xs), "RANGE");
    }

    /// <summary>The greatest of scale-aligned values: RANGE's and MIDRANGE's operand (§2023:15.76.4 RV1, §2023:15.62.4 RV1). FUNCTION MAX
    /// itself is a selection that compares each argument at its own scale (<see cref="SelectionFunctions.MaxAt"/>).</summary>
    private static Int128 MaxScaled(ReadOnlySpan<Int128> xs) => xs[SelectionFunctions.ExtremeIndex(new SelectionFunctions.ValueOrder<Int128>(xs), true, "MAX")];

    /// <summary>The least of scale-aligned values: RANGE's and MIDRANGE's operand. FUNCTION MIN itself is <see cref="SelectionFunctions.MinAt"/>.</summary>
    private static Int128 MinScaled(ReadOnlySpan<Int128> xs) => xs[SelectionFunctions.ExtremeIndex(new SelectionFunctions.ValueOrder<Int128>(xs), false, "MIN")];

    /// <summary>§2023:15.76 RANGE: MAX minus MIN.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double RangeReal(params ReadOnlySpan<double> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "RANGE");
        return ListInRange(SelectionFunctions.MaxReal(xs) - SelectionFunctions.MinReal(xs), xs, nonzero: false, "RANGE");
    }

    /// <summary>§2023:15.76 RANGE: MAX − MIN (§2023:15.76.4 RV1), exact-aligned subtraction.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec RangeDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "RANGE");
        return ar.Sub(SelectionFunctions.MaxDec(xs), SelectionFunctions.MinDec(xs));
    }

    /// <summary>RANGE (§2023:15.76.4): <c>FUNCTION MAX − FUNCTION MIN</c>, at the two values' common scale, rounded once; the binary64
    /// difference when an argument is binary64 (<see cref="TryBinary64Args"/>).</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact RangeExact(CobolRounding mode, params ReadOnlySpan<CobolExact> xs) => Range(xs, mode);

    /// <summary>RANGE (§2023:15.76.4) exactly (see <see cref="MedianWhole"/>).</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact RangeWhole(params ReadOnlySpan<CobolExact> xs) => Range(xs, null);

    private static CobolExact Range(ReadOnlySpan<CobolExact> xs, CobolRounding? sdidi)
    {
        if (xs.Length > 0 && TryBinary64Args(xs, out double[] doubles, out FloatKind kind)) return Binary64Result(RangeReal(doubles), kind);
        CobolExact max = xs[SelectionFunctions.ExtremeIndex(new SelectionFunctions.ExactOrder(xs), true, "RANGE")], min = xs[SelectionFunctions.ExtremeIndex(new SelectionFunctions.ExactOrder(xs), false, "RANGE")];
        CobolExact difference = CobolExact.Sub(max, min);
        return sdidi is { } mode ? CobolExact.FromDec(difference.ToDecRounded(mode)) : difference;
    }

    /// <summary>RANGE (§2023:15.76.4): <c>FUNCTION MAX − FUNCTION MIN</c>, at the common scale.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static CobolWide RangeWide(params ReadOnlySpan<CobolWide> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "RANGE");
        return CobolWide.Sub(SelectionFunctions.MaxWide(xs), SelectionFunctions.MinWide(xs));
    }

    // ── MEAN (ISO §2023:15.60) ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.60 MEAN: the arithmetic mean of the arguments.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double MeanReal(params ReadOnlySpan<double> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEAN");
        double t = 0;
        foreach (double x in xs) t += x;
        _ = ListInRange(t, xs, nonzero: false, "MEAN");                  // the EAE's sum, then its quotient
        return ListInRange(t / xs.Length, xs, nonzero: t != 0, "MEAN");
    }

    /// <summary>§2023:15.60 MEAN: Σ / n (§2023:15.60.4 RV1), the one division in SDIDI form.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec MeanDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEAN");
        return ar.Div(SumDec(ar, xs), CobolDec.From(xs.Length, 0));
    }

    /// <summary>MEAN (§2023:15.60.4 RV1): <c>(argument-11 + … + argument-1n) / n</c>, the exact sum divided once, the SDIDI quotient every
    /// lane forms (<see cref="MeanWide"/> is the same quotient over a wide sum); the binary64 mean when an
    /// argument is binary64 (<see cref="TryBinary64Args"/>).</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact MeanExact(CobolRounding mode, params ReadOnlySpan<CobolExact> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEAN");
        return TryBinary64Args(xs, out double[] doubles, out FloatKind kind)
            ? Binary64Result(MeanReal(doubles), kind)
            : CobolExact.FromDec(CobolExact.Quotient(Total(xs), CobolExact.From(xs.Length, 0), mode, jam: false));
    }

    /// <summary>MEAN (§2023:15.60.4 RV1) over the exact wide sum, one SDIDI quotient: the arguments' exact sum
    /// divided by their count and rounded once to the SDIDI's 34 digits (<see cref="CobolWide.QuotientDec(int, int, CobolRounding)"/>) in
    /// <paramref name="mode"/>, the value <see cref="MeanDec"/> forms for an SDIDI list, and the value every receiver then
    /// rounds once (§2023:14.7.4.3). The arguments arrive already aligned by the emitter to the common <paramref name="scale"/>. Lowering
    /// each argument to its round-to-odd image first and dividing that sum would round twice: MEAN (BIG * BIG * K3, 1) of 18-, 18- and
    /// 3-digit items would show …000000000000100000 where one rounding of the exact …000500 is …000000000000000000.</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="scale">The number of fraction digits every argument is stated with.</param>
    /// <param name="xs">The arguments in the order written, unscaled at <paramref name="scale"/>.</param>
    [GeneratedCodeCallable]
    public static CobolDec MeanWide(CobolRounding mode, int scale, params ReadOnlySpan<CobolWide> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEAN");
        return SumWide(xs).QuotientDec(scale, xs.Length, mode);
    }

    // ── MIDRANGE (ISO §2023:15.62) ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>MIDRANGE (§2023:15.62.4): <c>(MAX + MIN) / 2</c>: returned at scale common+1 ((max+min) × 5, exact),
    /// through <see cref="NumericResults.ExactMul"/> for the headroom reason documented there.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static Int128 MidrangeScaled(params ReadOnlySpan<Int128> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MIDRANGE");
        return NumericResults.ExactMul(NumericResults.ExactAdd(MaxScaled(xs), MinScaled(xs), "MIDRANGE"), 5, "MIDRANGE");
    }

    /// <summary>§2023:15.62 MIDRANGE: the mean of the greatest and least arguments.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double MidrangeReal(params ReadOnlySpan<double> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MIDRANGE");
        return HalfSumInRange(SelectionFunctions.MaxReal(xs), SelectionFunctions.MinReal(xs), xs, "MIDRANGE");
    }

    /// <summary>§2023:15.62 MIDRANGE: (MAX + MIN) / 2 (§2023:15.62.4 RV1).</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec MidrangeDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MIDRANGE");
        return ar.Div(ar.Add(SelectionFunctions.MaxDec(xs), SelectionFunctions.MinDec(xs)), CobolDec.From(2, 0));
    }

    /// <summary>MIDRANGE (§2023:15.62.4): <c>(FUNCTION MAX + FUNCTION MIN) / 2</c>, rounded once; the binary64 mean of the two when an
    /// argument is binary64 (<see cref="TryBinary64Args"/>).</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact MidrangeExact(CobolRounding mode, params ReadOnlySpan<CobolExact> xs) => Midrange(xs, mode);

    /// <summary>MIDRANGE (§2023:15.62.4) exactly (see <see cref="MedianWhole"/>).</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact MidrangeWhole(params ReadOnlySpan<CobolExact> xs) => Midrange(xs, null);

    private static CobolExact Midrange(ReadOnlySpan<CobolExact> xs, CobolRounding? sdidi)
    {
        if (xs.Length > 0 && TryBinary64Args(xs, out double[] doubles, out FloatKind kind)) return Binary64Result(MidrangeReal(doubles), kind);
        CobolExact mean = HalfSum(xs[SelectionFunctions.ExtremeIndex(new SelectionFunctions.ExactOrder(xs), true, "MIDRANGE")], xs[SelectionFunctions.ExtremeIndex(new SelectionFunctions.ExactOrder(xs), false, "MIDRANGE")]);
        return sdidi is { } mode ? CobolExact.FromDec(mean.ToDecRounded(mode)) : mean;
    }

    /// <summary>(<paramref name="a"/> + <paramref name="b"/>) / 2 exactly: the sum times 5 at one more fraction digit (halving is exact in
    /// decimal), so a caller rounds it once, or not at all.</summary>
    private static CobolExact HalfSum(CobolExact a, CobolExact b) =>
        CobolExact.Mul(CobolExact.Add(a, b), CobolExact.From(5, 1));

    /// <summary>MIDRANGE (§2023:15.62.4): <c>(MAX + MIN) / 2</c>, returned at the common scale plus one ((max + min) × 5, exact).</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static CobolWide MidrangeWide(params ReadOnlySpan<CobolWide> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MIDRANGE");
        return CobolWide.Mul(CobolWide.Add(SelectionFunctions.MaxWide(xs), SelectionFunctions.MinWide(xs)), CobolWide.From(5));
    }

    // ── MEDIAN (ISO §2023:15.61) ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>MEDIAN (§2023:15.61.4): odd count ⇒ the middle of the sorted arguments (rule 1); even count ⇒ the mean
    /// of the two middles, <c>(b + c) / 2</c> (rule 2). Returned at scale common+1: the ×10 makes the halving
    /// exact in both branches (odd: middle × 10; even: (b + c) × 5), so no rounding decision is buried here.
    /// The scale bump costs a decimal digit of carrier headroom, which is why both branches go through
    /// <see cref="NumericResults.ExactMul"/> rather than multiplying raw.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static Int128 MedianScaled(params ReadOnlySpan<Int128> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEDIAN");
        var sorted = xs.ToArray();
        Array.Sort(sorted);
        int mid = sorted.Length / 2;
        return sorted.Length % 2 != 0
            ? NumericResults.ExactMul(sorted[mid], 10, "MEDIAN")
            : NumericResults.ExactMul(NumericResults.ExactAdd(sorted[mid - 1], sorted[mid], "MEDIAN"), 5, "MEDIAN");
    }

    /// <summary>§2023:15.61 MEDIAN: the middle value of the sorted arguments; the mean of the two middle values when
    /// the count is even (§2023:15.61.4).</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double MedianReal(params ReadOnlySpan<double> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEDIAN");
        double[] s = [.. xs];
        Array.Sort(s);
        int m = s.Length / 2;
        return (s.Length & 1) == 1 ? s[m] : HalfSumInRange(s[m - 1], s[m], xs, "MEDIAN");
    }

    /// <summary>§2023:15.61 MEDIAN: the middle value in sorted order, or the mean of the two middles (§2023:15.61.4).</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec MedianDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEDIAN");
        var sorted = xs.ToArray();
        Array.Sort(sorted, CobolDec.Compare);
        int n = sorted.Length;
        return (n & 1) == 1
            ? sorted[n / 2]
            : ar.Div(ar.Add(sorted[n / 2 - 1], sorted[n / 2]), CobolDec.From(2, 0));
    }

    /// <summary>MEDIAN (§2023:15.61.4) on the SDIDI lane: <see cref="MedianWhole"/>, with an exact mean of two fixed-point middles rounded once
    /// to the SDIDI's 34 digits in <paramref name="mode"/>.</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact MedianExact(CobolRounding mode, params ReadOnlySpan<CobolExact> xs) => Median(xs, mode);

    /// <summary>MEDIAN (§2023:15.61.4) exactly, never cut to the SDIDI's 34 digits: the lane of a list that aligns an argument of unknown
    /// bound, whose value the Int128 body holds whole before the alignment could leave it.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact MedianWhole(params ReadOnlySpan<CobolExact> xs) => Median(xs, null);

    /// <summary>MEDIAN (§2023:15.61.4), one body for both lanes. An odd count returns the middle argument whole,
    /// as its own kind (§2023:15.61.4 RV1). An even count is the mean of the two middle values (§2023:15.61.4 RV2), a new value: when a middle value
    /// is binary64 (<see cref="CobolExact.TryBinary64"/>: a float item's content or an engine's approximation, written or returned by a nested
    /// selection, which only the run time knows) the mean is evaluated in binary64 (§2023:15.4.1: "an implementor-defined approximation of the value
    /// of that expression"; docs/conformance DOC-A.1-92b), as <see cref="MedianReal"/> forms it for a count the binder knows, and is itself a
    /// binary64 of the kind its middles have (<see cref="CobolExact.OfBinary64Result"/>); when both middles are fixed-point it is their exact mean, a binary64 elsewhere
    /// in the list being no operand of it, rounded once in <paramref name="sdidi"/> when the lane returns the SDIDI. Equal values keep their
    /// written order, so the middle values are the ones <c>FunctionValueField.Median</c> picks for DISPLAY.</summary>
    private static CobolExact Median(ReadOnlySpan<CobolExact> xs, CobolRounding? sdidi)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEDIAN");
        int[] order = [.. Enumerable.Range(0, xs.Length)];
        CobolExact[] items = xs.ToArray();   // the comparer is a lambda, which cannot capture the span
        Array.Sort(order, (i, j) => CobolExact.Compare(items[i], items[j]) is var c and not 0 ? c : i.CompareTo(j));
        CobolExact high = xs[order[xs.Length / 2]];
        if (xs.Length % 2 != 0) return high;
        CobolExact low = xs[order[xs.Length / 2 - 1]];
        bool lowBinary64 = low.TryBinary64(out double lowDouble), highBinary64 = high.TryBinary64(out double highDouble);
        if (lowBinary64 || highBinary64)
            return CobolExact.OfBinary64Result(MedianReal(
                lowBinary64 ? lowDouble : FloatResultant.FromExact(low, CobolRounding.NearestEven, single: false),
                highBinary64 ? highDouble : FloatResultant.FromExact(high, CobolRounding.NearestEven, single: false)),
                FloatKinds.OfOperation(low.Kind, high.Kind));
        CobolExact mean = HalfSum(low, high);
        return sdidi is { } mode ? CobolExact.FromDec(mean.ToDecRounded(mode)) : mean;
    }

    /// <summary>MEDIAN (§2023:15.61.4): the middle of the sorted arguments for an odd count, the mean of the two middles for an even
    /// one, returned at the common scale plus one, so the halving is exact in both branches (odd: × 10; even: the sum × 5), as
    /// <see cref="MedianScaled"/> does.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static CobolWide MedianWide(params ReadOnlySpan<CobolWide> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "MEDIAN");
        var sorted = xs.ToArray();
        Array.Sort(sorted, CompareAligned);
        int mid = sorted.Length / 2;
        return sorted.Length % 2 != 0
            ? CobolWide.Up(sorted[mid], 1)
            : CobolWide.Mul(CobolWide.Add(sorted[mid - 1], sorted[mid]), CobolWide.From(5));
    }

    internal static int CompareAligned(CobolWide a, CobolWide b) => CobolWide.Compare(a, 0, b, 0);   // one scale: the emitter aligned them

    // ── VARIANCE and STANDARD-DEVIATION (ISO §2023:15.98, §2023:15.86) ────────────────────────────────────────────────────────

    /// <summary>VARIANCE (§2023:15.98.4): the mean of the squared deviations from the arguments' arithmetic mean.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double Variance(params ReadOnlySpan<double> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "VARIANCE");            // §2023:15.3: at least one argument
        double mean = 0;
        foreach (double x in xs) mean += x;
        mean /= xs.Length;
        double sum = 0;
        foreach (double x in xs) sum += (x - mean) * (x - mean);
        // The binary64 value's range (ListInRange): an overflowing mean or square reaches the
        // result as ±∞; the variance is nonzero exactly when the arguments are not all equal.
        double v = sum / xs.Length;
        return ListInRange(v, xs, nonzero: v == 0 && !AllEqual(xs), "VARIANCE");
    }

    // ── The variadic exact-intake bodies ──────────────────────────────────────────────
    // The argument list is not narrowed before it cancels, and not rounded either. The exact-intake rule of NumericFunctions holds
    // for a list too: §2023:15.4.1 licenses an approximation of the returned value of the equivalent arithmetic expression, not of
    // each argument, and these three EAEs subtract arguments from one another, §2023:15.98.4's deviations
    // argument-1ᵢ − FUNCTION MEAN (argument-list), §2023:15.86.4's SQRT over them, §2023:15.74.4's Σ of signed amounts, so
    // narrowing each exact argument first would cancel its low digits away: VARIANCE(100000000000000001
    // 100000000000000002) would answer 0 where the value is 0.25, STANDARD-DEVIATION 0 where it is 0.5, and
    // PRESENT-VALUE(0 100000000000000001 −100000000000000000) 0 where it is 1. A 34-digit SDIDI
    // evaluation would still lose the value under native arithmetic: its 34-digit mean and term
    // quotients would make VARIANCE of the 31-digit items 10^30, 10^30 + 1, 10^30 + 1 0.2222223333 for 2/9. So
    // an all-exact list enters as its exact values (CobolExact) and the EAE is formed exactly and divided once by the one
    // native body of each function (VarianceExact, StdDevExact, FinancialFunctions.PresentValueExact: the
    // bodies an SDIDI or wide argument reaches through IntrinsicRenderer's native Dec arm), and only that result is
    // narrowed, once, range-checked (NarrowResult). The binary64 bodies above stay for a list with a floating argument,
    // whose EAE is evaluated in binary64 (docs/conformance DOC-A.1-92b, the exact family's determination for the same case).

    /// <summary>§2023:15.98 VARIANCE of an all-exact argument list: §2023:15.98.4's EAE on the exact values, then narrowed.</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double Variance(CobolRounding mode, params ReadOnlySpan<CobolExact> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "VARIANCE");            // §2023:15.3: at least one argument
        return NumericResults.NarrowResult(VarianceExact(mode, xs), "VARIANCE");
    }

    /// <summary>§2023:15.98 VARIANCE under STANDARD-DECIMAL: Σ(xᵢ − mean)² / n (§2023:15.98.4 RV1's equivalent arithmetic expression over
    /// MEAN), each step on the SDIDI as §2023:15.4.1 1) requires; the native value is <see cref="VarianceExact"/>'s.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec VarianceDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "VARIANCE");            // §2023:15.3: at least one argument
        CobolDec mean = MeanDec(ar, xs);
        CobolDec acc = CobolDec.From(0, 0);
        foreach (CobolDec x in xs)
        {
            CobolDec d = ar.Sub(x, mean);
            // (argument-1 - mean) ** 2 is the integer power's equivalent expression, the one multiplication (§2002:8.8.1.3.6 GR2b).
            acc = ar.Add(acc, ar.Mul(d, d));
        }
        return ar.Div(acc, CobolDec.From(xs.Length, 0));
    }

    /// <summary>VARIANCE (§2023:15.98.4 RV1) of the exact arguments, divided once: the mean of the squared deviations from
    /// the exact mean. With every argument aligned to the common scale s as an integer Xᵢ and shifted by the first, dᵢ = Xᵢ − X₁ (the
    /// variance of a list does not move with it, and the shift makes the differences small exactly where the expression cancels),
    /// Σ(xᵢ − mean)² / n is algebraically <c>(n·Σdᵢ² − (Σdᵢ)²) / (n²·10^(2s))</c>: one numerator and one denominator on the wide form,
    /// divided once (<see cref="CobolWide.QuotientDec(int, CobolWide, int, CobolRounding, bool)"/>). The 34-digit mean of <see cref="VarianceDec"/> is no approximation of it
    /// under native arithmetic: a mean off by δ adds exactly δ² (the cross term Σ(xᵢ − m) is 0), so VARIANCE (P, P − 1) of a 39-digit
    /// P would answer 10^10 for 0.25, and VARIANCE of 10^30, 10^30 + 1, 10^30 + 1 would answer 0.2222223333 for 2/9. Deviations whose squares
    /// leave the 77 digits take the same identity on the arbitrary-precision form (<see cref="VarianceBig"/>).
    /// <para>The binary64 evaluation when an argument is binary64 (docs/conformance DOC-A.1-92b): a nested selection that returned
    /// a float item's content is binary64, a run-time fact (<see cref="TryBinary64Args"/>), so the variance is formed in binary64 as
    /// <c>VARIANCE (F M)</c> forms it, and is itself an approximation (the floating-math family's value, which lands by its shortest round-trip decimal).</para></summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact VarianceExact(CobolRounding mode, params ReadOnlySpan<CobolExact> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "VARIANCE");            // §2023:15.3: at least one argument
        return TryBinary64Args(xs, out double[] doubles, out FloatKind kind) ? Binary64Result(Variance(doubles), kind, floatFamily: true) : CobolExact.FromDec(VarianceOfExact(xs, mode));
    }

    /// <summary>The variance of arguments that are all fixed-point, exactly and rounded once (<see cref="VarianceExact"/>'s fixed-point arm).</summary>
    private static CobolDec VarianceOfExact(ReadOnlySpan<CobolExact> xs, CobolRounding mode) =>
        TryVariance(xs, mode, out CobolDec variance) ? variance : VarianceBig(xs, mode);

    /// <summary>The identity of <see cref="VarianceOfExact"/> where a step leaves the wide form: the same numerator
    /// <c>n·Σdᵢ² − (Σdᵢ)²</c> and denominator <c>n²</c> formed by <see cref="CobolExact"/>'s operations (the wide form, then the
    /// arbitrary-precision one), divided once, so a variance of arguments past 77 digits is the exact variance
    /// rounded once and never the SDIDI body's.</summary>
    private static CobolDec VarianceBig(ReadOnlySpan<CobolExact> xs, CobolRounding mode)
    {
        CobolExact sum = CobolExact.From(0, 0).Working(), squares = sum, first = xs[0].Working();
        foreach (CobolExact x in xs)
        {
            CobolExact d = CobolExact.Sub(x.Working(), first);
            sum = CobolExact.Add(sum, d);
            squares = CobolExact.Add(squares, CobolExact.Mul(d, d));
        }
        CobolExact n = CobolExact.From(xs.Length, 0).Working();
        CobolExact numerator = CobolExact.Sub(CobolExact.Mul(n, squares), CobolExact.Mul(sum, sum));
        return CobolExact.Quotient(numerator, CobolExact.Mul(n, n), mode, jam: false);
    }

    private static bool TryVariance(ReadOnlySpan<CobolExact> xs, CobolRounding mode, out CobolDec variance)
    {
        variance = default;
        if (!CobolExact.TryAlign(xs, out CobolWide[] v, out int s)) return false;
        CobolWide sum = default, squares = default, n = CobolWide.From(xs.Length);
        foreach (CobolWide x in v)
        {
            if (!CobolWide.TryAdd(x, CobolWide.Negate(v[0]), out CobolWide d)
                || !CobolWide.TryAdd(sum, d, out sum)
                || !CobolWide.TryMul(d, d, out CobolWide square)
                || !CobolWide.TryAdd(squares, square, out squares)) return false;
        }
        if (!CobolWide.TryMul(n, squares, out CobolWide scaled)
            || !CobolWide.TryMul(sum, sum, out CobolWide sumSquared)
            || !CobolWide.TryAdd(scaled, CobolWide.Negate(sumSquared), out CobolWide numerator)) return false;
        variance = numerator.QuotientDec(2 * s, CobolWide.Mul(n, n), 0, mode, jam: false);
        return true;
    }

    /// <summary>STANDARD-DEVIATION (§2023:15.86.4 RV1): the equivalent arithmetic expression is literally
    /// <c>(FUNCTION SQRT (FUNCTION VARIANCE (argument-list)))</c>, so it is written here as the two FUNCTION
    /// bodies composed, <see cref="NumericFunctions.Sqrt(double)"/>, not a bare <c>Math.Sqrt</c>, so §2023:15.84.3 AR2's domain guard and
    /// §2023:15.84.4 RV4's absolute value are inherited from the one SQRT body rather than re-decided.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double StandardDeviation(params ReadOnlySpan<double> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "STANDARD-DEVIATION");
        return NumericFunctions.Sqrt(Variance(xs));
    }

    /// <summary>§2023:15.86 STANDARD-DEVIATION of an all-exact argument list: §2023:15.86.4 RV1's
    /// <c>(FUNCTION SQRT (FUNCTION VARIANCE (argument-list)))</c> on the exact values (<see cref="StdDevExact"/>), then
    /// narrowed.</summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double StandardDeviation(CobolRounding mode, params ReadOnlySpan<CobolExact> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "STANDARD-DEVIATION");
        return NumericResults.NarrowResult(StdDevExact(mode, xs), "STANDARD-DEVIATION");
    }

    /// <summary>§2023:15.86 STANDARD-DEVIATION under STANDARD-DECIMAL (the native value is <see cref="StdDevExact"/>'s):
    /// §2023:15.86.4 RV1's equivalent arithmetic expression, which is literally
    /// <c>(FUNCTION SQRT (FUNCTION VARIANCE (argument-list)))</c>, so the two FUNCTION bodies are composed and
    /// §2023:15.84.4 RV2's own "absolute value … rounded to 34 digits" is inherited from the one SQRT body rather than
    /// re-decided.</summary>
    /// <param name="ar">The arithmetic in effect.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec StdDevDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "STANDARD-DEVIATION");
        return NumericFunctions.SqrtDec(ar, VarianceDec(ar, xs));
    }

    /// <summary>STANDARD-DEVIATION (§2023:15.86.4 RV1): <c>(FUNCTION SQRT (FUNCTION VARIANCE (argument-list)))</c>, the two bodies composed,
    /// so §2023:15.84.4's square root is the one SQRT body's (<see cref="NumericFunctions.SqrtDec"/>). The variance rounded once at 34 digits before the
    /// root is harmless: the square root's condition number is ½.
    /// <para>A binary64 argument (<see cref="TryBinary64Args"/>) takes the binary64 body, <c>StandardDeviation (F M)</c>'s.</para></summary>
    /// <param name="mode">The rounding of the intermediate results.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact StdDevExact(CobolRounding mode, params ReadOnlySpan<CobolExact> xs)
    {
        IntrinsicArguments.RequireArguments(xs.Length, "STANDARD-DEVIATION");
        return TryBinary64Args(xs, out double[] doubles, out FloatKind kind)
            ? Binary64Result(StandardDeviation(doubles), kind, floatFamily: true)
            : CobolExact.FromDec(NumericFunctions.SqrtDec(DecArithmetic.Sdidi(mode), VarianceOfExact(xs, mode)));
    }

    /// <summary>True when every argument has the first one's value: the only lists whose variance is exactly zero.</summary>
    private static bool AllEqual(ReadOnlySpan<double> xs)
    {
        foreach (double x in xs) if (x != xs[0]) return false;
        return true;
    }

    // ── The range of a binary64 list, and the binary64 content of an exact one ────────────────────────────────────────────────

    /// <summary>A list body's binary64 value, range-checked when every argument is finite.</summary>
    internal static double ListInRange(double r, ReadOnlySpan<double> xs, bool nonzero, string function)
    {
        foreach (double x in xs) if (!double.IsFinite(x)) return r;
        return NumericResults.InBinary64Range(r, nonzero, function);
    }

    /// <summary>The half-sum <c>(a + b) / 2</c> a list body forms (MIDRANGE's EAE, MEDIAN's even-count middle), each
    /// operation range-checked.</summary>
    private static double HalfSumInRange(double a, double b, ReadOnlySpan<double> xs, string function)
    {
        double s = ListInRange(a + b, xs, nonzero: false, function);
        return ListInRange(s / 2.0, xs, nonzero: s != 0, function);
    }

    /// <summary>The binary64 evaluation of an arithmetic-family body (docs/conformance DOC-A.1-92b): when any argument
    /// is binary64 (<see cref="CobolExact.TryBinary64"/>: a float item's content or an approximation, written, or returned by a nested
    /// selection, which only the run time knows) the function's equivalent arithmetic expression is evaluated in binary64
    /// (§2023:15.4.1: "an implementor-defined approximation of the value of that expression"), as the float lane evaluates it for a
    /// list whose kinds the binder knows, over each argument's binary64 (<paramref name="doubles"/>). The value is a binary64 of the
    /// kind its arguments have (<see cref="CobolExact.OfBinary64Result"/>). False, with nothing evaluated, when every argument is
    /// fixed-point: the body is then exact. A fixed-point argument enters as an operand of a sum does (<see cref="CobolFloat.OperandChecked(CobolExact, SizeChecks)"/>):
    /// as zero when it is nearer to zero than binary64 permits, and the size error condition when it is farther. SUM, MEAN, RANGE, MIDRANGE and MEDIAN share this one reading.</summary>
    internal static bool TryBinary64Args(ReadOnlySpan<CobolExact> xs, out double[] doubles, out FloatKind kind)
    {
        bool binary64 = false;
        kind = FloatKind.Approximation;
        foreach (var x in xs) { binary64 |= x.TryBinary64(out _); kind = FloatKinds.OfOperation(kind, x.Kind); }
        doubles = [];
        if (!binary64) return false;
        doubles = new double[xs.Length];
        for (int i = 0; i < xs.Length; i++) doubles[i] = CobolFloat.OperandChecked(xs[i], SizeChecks.Range);
        return true;
    }

    /// <summary>The exact value of a binary64 body's result over <see cref="TryBinary64Args"/>'s arguments, of the kind they give it unless the function is of
    /// the floating-math family (<paramref name="floatFamily"/>). The caller calls its own body directly: no delegate stands between the exact family and a binary64 body, so a body
    /// reached from here is one the drift test <c>CorrectlyRoundedDriftTests</c> can read from the IL.
    /// <para><paramref name="floatFamily"/> is true for a function of the §2023:15.4.1 floating-math family (VARIANCE, STANDARD-DEVIATION,
    /// PRESENT-VALUE, ANNUITY: <c>IntrinsicCarrierRules.Binary64ResultIsApproximation</c>): its binary64 value is always an
    /// engine approximation, whatever its arguments are.</para></summary>
    internal static CobolExact Binary64Result(double value, FloatKind kind, bool floatFamily = false) => CobolExact.OfBinary64Result(value, floatFamily ? FloatKind.Approximation : kind);
}
