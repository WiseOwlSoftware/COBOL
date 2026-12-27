// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The one selection rule of MAX / MIN / ORD-MAX / ORD-MIN: "the content of the argument-1 having
/// the greatest value", the leftmost on a tie (§2023:15.59.4 RV1/RV2, §2023:15.63.4), and ORD-MAX / ORD-MIN the ordinal of
/// that same argument (§2023:15.71.4, §2023:15.72.4). <see cref="ExtremeIndex{TOrder}"/> owns the empty-list assertion,
/// the strict-update leftmost rule and the first-ordinal rule; each carrier supplies only its §2023:8.8.4.2 comparison as
/// an <see cref="ISelectionOrder"/>: the aligned <see cref="Int128"/> and the binary64 by their own operators
/// (<see cref="ValueOrder{T}"/>), the (unscaled, scale) pair through <see cref="CobolNum.Compare"/>
/// (<see cref="ScaledOrder"/>), the SDIDI through <see cref="CobolDec.Compare"/> (<see cref="DecOrder"/>), and an
/// alphanumeric or national argument through the program collating sequence (<see cref="StringOrder"/>), the exact
/// argument values through <see cref="CobolExact.Compare"/> (<see cref="ExactOrder"/>), and the aligned
/// 256-bit values through <see cref="CobolWide.Compare"/> (<see cref="WideOrder"/>).
/// </summary>
/// <remarks>The …At bodies select without an alignment. Widening every argument to the common scale first can leave the
/// <see cref="Int128"/> intermediate (a <c>PIC 9(24)</c> beside a <c>PIC 9V9(15)</c> is 39 aligned digits), and a selection needs none: the
/// comparison is <see cref="CobolNum.Compare"/>'s, exact at each argument's own scale, and only the one selected value is rescaled to the caller's
/// scale, through <see cref="CobolNum.RescaleEscape"/>, so a result that cannot be represented there is the size error condition, never a wrap
/// (§2023:15.59.4 RV1, §2023:15.63.4 RV1).</remarks>
[GeneratedCodeCallable]
public static class SelectionFunctions
{
    /// <summary>A carrier's §2023:8.8.4.2 comparison of two of a selection's arguments, by position.</summary>
    internal interface ISelectionOrder
    {
        /// <summary>The number of arguments.</summary>
        int Count { get; }

        /// <summary>Negative, zero or positive as argument <paramref name="i"/> is less than, equal to or greater than
        /// argument <paramref name="j"/> (both 0-based).</summary>
        int Compare(int i, int j);
    }

    /// <summary>The 0-based position of the greatest (<paramref name="max"/>) or least argument under
    /// <paramref name="order"/>, the leftmost on a tie (a later argument replaces the selection only when it is strictly
    /// greater, or strictly less). An empty list is the §2023:15.3 assertion <see cref="IntrinsicArguments.RequireArguments"/> raises.</summary>
    internal static int ExtremeIndex<TOrder>(in TOrder order, bool max, string function) where TOrder : struct, ISelectionOrder, allows ref struct
    {
        IntrinsicArguments.RequireArguments(order.Count, function);
        int best = 0;
        for (int i = 1; i < order.Count; i++)
        {
            int c = order.Compare(i, best);
            if (max ? c > 0 : c < 0) best = i;
        }
        return best;
    }

    /// <summary>Arguments compared by their own ordering operators: the aligned <see cref="Int128"/> lane and binary64.
    /// An unordered pair (a binary64 NaN against anything) compares equal, so a NaN is selected only when it stands first
    /// and is never moved onto; MAX and ORD-MAX therefore name the same argument whatever the list holds.</summary>
    internal readonly ref struct ValueOrder<T>(ReadOnlySpan<T> xs) : ISelectionOrder where T : IComparisonOperators<T, T, bool>
    {
        private readonly ReadOnlySpan<T> _xs = xs;
        public int Count => _xs.Length;
        public int Compare(int i, int j) => _xs[i] > _xs[j] ? 1 : _xs[i] < _xs[j] ? -1 : 0;
    }

    /// <summary>Unaligned (unscaled, scale) pairs, compared by value without widening (<see cref="CobolNum.Compare"/>).</summary>
    internal readonly ref struct ScaledOrder(ReadOnlySpan<Int128> values, ReadOnlySpan<int> scales) : ISelectionOrder
    {
        private readonly ReadOnlySpan<Int128> _values = values;
        private readonly ReadOnlySpan<int> _scales = scales;
        public int Count => _values.Length;
        public int Compare(int i, int j) => CobolNum.Compare(_values[i], _scales[i], _values[j], _scales[j]);
    }

    /// <summary>Standard-decimal intermediates (<see cref="CobolDec.Compare"/>).</summary>
    internal readonly ref struct DecOrder(ReadOnlySpan<CobolDec> xs) : ISelectionOrder
    {
        private readonly ReadOnlySpan<CobolDec> _xs = xs;
        public int Count => _xs.Length;
        public int Compare(int i, int j) => CobolDec.Compare(_xs[i], _xs[j]);
    }

    /// <summary>Alphanumeric or national arguments under the program collating sequence: the native one
    /// (<see cref="CobolString.Compare(string?, string?, char)"/>, §2023:8.8.4.2.7 GR2's space padding) when <paramref name="collation"/> is null,
    /// else the alphanumeric or national program collating sequence the emitter passes.</summary>
    internal readonly ref struct StringOrder(ReadOnlySpan<string> xs, CobolCollation? collation) : ISelectionOrder
    {
        private readonly ReadOnlySpan<string> _xs = xs;
        private readonly CobolCollation? _collation = collation;
        public int Count => _xs.Length;
        public int Compare(int i, int j) => _collation is null ? CobolString.Compare(_xs[i], _xs[j]) : _collation.Compare(_xs[i], _xs[j]);
    }

    /// <summary>Exact argument values on the native SDIDI lane, compared by algebraic value (<see cref="CobolExact.Compare"/>,
    /// §2023:8.8.4.2.4).</summary>
    internal readonly ref struct ExactOrder(ReadOnlySpan<CobolExact> xs) : ISelectionOrder
    {
        private readonly ReadOnlySpan<CobolExact> _xs = xs;
        public int Count => _xs.Length;
        public int Compare(int i, int j) => CobolExact.Compare(_xs[i], _xs[j]);
    }

    /// <summary>Aligned 256-bit values (the emitter brought every argument to one scale), compared by value
    /// (<see cref="StatisticalFunctions.CompareAligned"/>).</summary>
    internal readonly ref struct WideOrder(ReadOnlySpan<CobolWide> xs) : ISelectionOrder
    {
        private readonly ReadOnlySpan<CobolWide> _xs = xs;
        public int Count => _xs.Length;
        public int Compare(int i, int j) => StatisticalFunctions.CompareAligned(_xs[i], _xs[j]);
    }

    // ── MAX (ISO §2023:15.59) ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.59 MAX by value selection: the leftmost greatest argument, rescaled to
    /// <paramref name="toScale"/>. A receiver-bound result (<paramref name="store"/>) rescales with the
    /// store-cap (§2023:14.9.25.4 GR6 high-order truncation semantics, the receiver's own capacity mod finishes
    /// the job); a receiverless result stays loud on the escape check, because a comparison consuming a
    /// capped value would silently compare the wrong number.</summary>
    /// <param name="toScale">The number of fraction digits the result is stated with.</param>
    /// <param name="store">Whether the result goes to a receiving item, which cuts the high-order digits it has no room
    /// for.</param>
    /// <param name="v">The arguments, each unscaled: its digits without the decimal point.</param>
    /// <param name="s">The number of fraction digits of each argument in <paramref name="v"/>.</param>
    [GeneratedCodeCallable]
    public static Int128 MaxAt(int toScale, bool store, ReadOnlySpan<Int128> v, ReadOnlySpan<int> s)
    {
        int i = ExtremeIndex(new ScaledOrder(v, s), true, "MAX");
        return store ? CobolNum.RescaleStoreCap(v[i], s[i], toScale, CobolRounding.Truncation)
                     : CobolNum.RescaleEscape(v[i], s[i], toScale, CobolRounding.Truncation);
    }

    /// <summary>§2023:15.59 MAX: the leftmost argument with the greatest value (the one selection rule).</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double MaxReal(params ReadOnlySpan<double> xs) => xs[ExtremeIndex(new ValueOrder<double>(xs), true, "MAX")];

    /// <summary>§2023:15.59 MAX: the leftmost argument with the greatest value (§2023:15.59.4 RV1/r2).</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec MaxDec(params ReadOnlySpan<CobolDec> xs) => xs[ExtremeIndex(new DecOrder(xs), true, "MAX")];

    /// <summary>MAX (§2023:15.59.4): the content of the argument having the greatest value.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact MaxExact(params ReadOnlySpan<CobolExact> xs) => xs[ExtremeIndex(new ExactOrder(xs), true, "MAX")];

    /// <summary>MAX (§2023:15.59.4): the content of the argument having the greatest value, at the common scale.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static CobolWide MaxWide(params ReadOnlySpan<CobolWide> xs) => xs[ExtremeIndex(new WideOrder(xs), true, "MAX")];

    /// <summary>MAX (§2023:15.59): the greatest argument per the effective collating sequence; the value is the selected string.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static string MaxString(params ReadOnlySpan<string> xs) => xs[ExtremeIndex(new StringOrder(xs, null), true, "MAX")];
    /// <summary><see cref="MaxString(ReadOnlySpan{string})"/> under a program collating sequence that is not the native
    /// one.</summary>
    /// <param name="collation">The program collating sequence that orders the characters.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static string MaxString(CobolCollation collation, params ReadOnlySpan<string> xs) => xs[ExtremeIndex(new StringOrder(xs, collation), true, "MAX")];

    // ── MIN (ISO §2023:15.63) ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.63 MIN by value selection: the leftmost least argument (rescale semantics as
    /// <see cref="MaxAt"/>).</summary>
    /// <param name="toScale">The number of fraction digits the result is stated with.</param>
    /// <param name="store">Whether the result goes to a receiving item, which cuts the high-order digits it has no room
    /// for.</param>
    /// <param name="v">The arguments, each unscaled: its digits without the decimal point.</param>
    /// <param name="s">The number of fraction digits of each argument in <paramref name="v"/>.</param>
    [GeneratedCodeCallable]
    public static Int128 MinAt(int toScale, bool store, ReadOnlySpan<Int128> v, ReadOnlySpan<int> s)
    {
        int i = ExtremeIndex(new ScaledOrder(v, s), false, "MIN");
        return store ? CobolNum.RescaleStoreCap(v[i], s[i], toScale, CobolRounding.Truncation)
                     : CobolNum.RescaleEscape(v[i], s[i], toScale, CobolRounding.Truncation);
    }

    /// <summary>§2023:15.63 MIN: the leftmost argument with the least value.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double MinReal(params ReadOnlySpan<double> xs) => xs[ExtremeIndex(new ValueOrder<double>(xs), false, "MIN")];

    /// <summary>§2023:15.63 MIN: the leftmost argument with the least value (§2023:15.63.4 RV1/r2).</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolDec MinDec(params ReadOnlySpan<CobolDec> xs) => xs[ExtremeIndex(new DecOrder(xs), false, "MIN")];

    /// <summary>MIN (§2023:15.63.4): the content of the argument having the least value.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static CobolExact MinExact(params ReadOnlySpan<CobolExact> xs) => xs[ExtremeIndex(new ExactOrder(xs), false, "MIN")];

    /// <summary>MIN (§2023:15.63.4): the content of the argument having the least value, at the common scale.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static CobolWide MinWide(params ReadOnlySpan<CobolWide> xs) => xs[ExtremeIndex(new WideOrder(xs), false, "MIN")];

    /// <summary>MIN (§2023:15.63): the least argument per the effective collating sequence.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static string MinString(params ReadOnlySpan<string> xs) => xs[ExtremeIndex(new StringOrder(xs, null), false, "MIN")];
    /// <summary><see cref="MinString(ReadOnlySpan{string})"/> under a program collating sequence that is not the native
    /// one.</summary>
    /// <param name="collation">The program collating sequence that orders the characters.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static string MinString(CobolCollation collation, params ReadOnlySpan<string> xs) => xs[ExtremeIndex(new StringOrder(xs, collation), false, "MIN")];

    // ── ORD-MAX (ISO §2023:15.71) ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.71 ORD-MAX: the 1-based ordinal of the first greatest argument. Pure selection: no
    /// rescale ever, so every legal argument list has its defined answer.</summary>
    /// <param name="v">The arguments, each unscaled: its digits without the decimal point.</param>
    /// <param name="s">The number of fraction digits of each argument in <paramref name="v"/>.</param>
    [GeneratedCodeCallable]
    public static long OrdMaxAt(ReadOnlySpan<Int128> v, ReadOnlySpan<int> s) => ExtremeIndex(new ScaledOrder(v, s), true, "ORD-MAX") + 1;

    /// <summary>§2023:15.71 ORD-MAX: the 1-based ordinal position of the greatest argument, leftmost on a tie
    /// (§2023:15.71.4 RV3). Returns a position, never a value, so the count (not the arguments) bounds the result.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double OrdMaxReal(params ReadOnlySpan<double> xs) => ExtremeIndex(new ValueOrder<double>(xs), true, "ORD-MAX") + 1;

    /// <summary>§2023:15.71 ORD-MAX: the 1-based ordinal of the first greatest argument (§2023:15.71.4 RV1/r2).</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static long OrdMaxDec(params ReadOnlySpan<CobolDec> xs) => ExtremeIndex(new DecOrder(xs), true, "ORD-MAX") + 1;

    /// <summary>ORD-MAX (§2023:15.71.4): the ordinal position of the argument having the greatest value.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static long OrdMaxExact(params ReadOnlySpan<CobolExact> xs) => ExtremeIndex(new ExactOrder(xs), true, "ORD-MAX") + 1;

    /// <summary>ORD-MAX (§2023:15.71.4): the ordinal position of the argument having the greatest value.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static long OrdMaxWide(params ReadOnlySpan<CobolWide> xs) => ExtremeIndex(new WideOrder(xs), true, "ORD-MAX") + 1;

    /// <summary>ORD-MAX (§2023:15.71): 1-based position of the greatest; tie = first.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static long OrdMaxString(params ReadOnlySpan<string> xs) => ExtremeIndex(new StringOrder(xs, null), true, "ORD-MAX") + 1;
    /// <summary><see cref="OrdMaxString(ReadOnlySpan{string})"/> under a program collating sequence that is not the native
    /// one.</summary>
    /// <param name="collation">The program collating sequence that orders the characters.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static long OrdMaxString(CobolCollation collation, params ReadOnlySpan<string> xs) => ExtremeIndex(new StringOrder(xs, collation), true, "ORD-MAX") + 1;

    // ── ORD-MIN (ISO §2023:15.72) ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:15.72 ORD-MIN: the 1-based ordinal of the first least argument.</summary>
    /// <param name="v">The arguments, each unscaled: its digits without the decimal point.</param>
    /// <param name="s">The number of fraction digits of each argument in <paramref name="v"/>.</param>
    [GeneratedCodeCallable]
    public static long OrdMinAt(ReadOnlySpan<Int128> v, ReadOnlySpan<int> s) => ExtremeIndex(new ScaledOrder(v, s), false, "ORD-MIN") + 1;

    /// <summary>§2023:15.72 ORD-MIN: the 1-based ordinal position of the least argument, leftmost on a tie.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double OrdMinReal(params ReadOnlySpan<double> xs) => ExtremeIndex(new ValueOrder<double>(xs), false, "ORD-MIN") + 1;

    /// <summary>§2023:15.72 ORD-MIN: the 1-based ordinal of the first least argument (§2023:15.72.4 RV1/r2).</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static long OrdMinDec(params ReadOnlySpan<CobolDec> xs) => ExtremeIndex(new DecOrder(xs), false, "ORD-MIN") + 1;

    /// <summary>ORD-MIN (§2023:15.72.4): the ordinal position of the argument having the least value.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static long OrdMinExact(params ReadOnlySpan<CobolExact> xs) => ExtremeIndex(new ExactOrder(xs), false, "ORD-MIN") + 1;

    /// <summary>ORD-MIN (§2023:15.72.4): the ordinal position of the argument having the least value.</summary>
    /// <param name="xs">The arguments in the order written, unscaled at one common scale.</param>
    [GeneratedCodeCallable]
    public static long OrdMinWide(params ReadOnlySpan<CobolWide> xs) => ExtremeIndex(new WideOrder(xs), false, "ORD-MIN") + 1;

    /// <summary>ORD-MIN (§2023:15.72): 1-based position of the least; tie = first.</summary>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static long OrdMinString(params ReadOnlySpan<string> xs) => ExtremeIndex(new StringOrder(xs, null), false, "ORD-MIN") + 1;
    /// <summary><see cref="OrdMinString(ReadOnlySpan{string})"/> under a program collating sequence that is not the native
    /// one.</summary>
    /// <param name="collation">The program collating sequence that orders the characters.</param>
    /// <param name="xs">The arguments in the order written.</param>
    [GeneratedCodeCallable]
    public static long OrdMinString(CobolCollation collation, params ReadOnlySpan<string> xs) => ExtremeIndex(new StringOrder(xs, collation), false, "ORD-MIN") + 1;
}
