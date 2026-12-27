// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The CONTINUE AFTER timed-pause facility (ISO/IEC 1989:2023 §2023:14.9.9, a COBOL-2023 addition).
/// </summary>
[GeneratedCodeCallable]
public static class CobolTiming
{
    /// <summary>The implementor-defined maximum meaningful interval (§2023:14.9.9.4 GR1, "the implementor shall
    /// specify the maximum meaningful value"): a value above it suspends for the maximum. One day is a generous,
    /// non-blocking-forever cap.</summary>
    public const long MaxSeconds = 86_400;

    /// <summary>The implementor's value of m (§2023:14.9.9.4 GR1: the suspension is stored in "a temporary data item whose
    /// picture is 9(n)V9(m)"): three fraction digits, a suspension in whole milliseconds. "Any value of m that is greater than 2 is
    /// processor-dependent" (Annex A.3 item 8); the conformance statement claims it (DOC-A.3-8, DOC-A.1-39).</summary>
    public const int FractionDigits = 3;

    /// <summary><see cref="MaxSeconds"/> in the unit an interval is held in.</summary>
    private const long MaxMilliseconds = MaxSeconds * 1000;

    // One suspension rule, one overload per carrier. The interval is the value of an
    // arithmetic expression, and the emitter hands it over on the carrier it evaluated on: the scaled Int128, the
    // unsigned-wide UInt128, the SDIDI CobolDec or binary64. Each overload takes the sign
    // (GR1 a-c) and the milliseconds (GR1's implicit COMPUTE without ROUNDED, m = 3) from the value in its own
    // domain, exactly, and narrows through the carrier's saturating reader (CobolNum.PositionOf). A value
    // past the long range therefore stays "greater than the maximum meaningful value" and is replaced by it, where
    // an emitter-side (long) cast, or the low-order-digits landing a store may take (CobolDec.ToUnscaled), would wrap a
    // huge interval into a short or a zero suspension. The value is evaluated once.

    /// <summary>
    /// CONTINUE AFTER n SECONDS (ISO §2023:14.9.9.4 GR1) for a BINARY64 interval: suspend execution for
    /// <paramref name="seconds"/> seconds, then continue with the next statement. The implementor value of m (the
    /// fractional digit count of the temporary 9(n)V9(m) item) is <see cref="FractionDigits"/>: the interval is whole
    /// milliseconds, a finer fraction truncated toward zero (the implicit COMPUTE without ROUNDED). GR1a (a value below zero is forced to 0; GR1b) when
    /// <paramref name="checkLessThanZero"/> (EC-CONTINUE-LESS-THAN-ZERO checking was enabled at the statement), the
    /// nonfatal EC-CONTINUE-LESS-THAN-ZERO is set to exist and reported to the site by the return value, which runs
    /// the §2023:14.6.13.1.4 USE-declarative selection. A value above <see cref="MaxSeconds"/> suspends
    /// for the maximum. A non-finite interval takes the rule of its kind: -Infinity is a value
    /// below zero, +Infinity a value above the maximum, and a NaN, which is no number, a zero interval.
    /// </summary>
    /// <param name="seconds">The number of seconds; a negative one counts as zero.</param>
    /// <param name="kind">The floating-point format the value comes from, which decides the decimal it stands for.</param>
    /// <param name="checkLessThanZero">Whether checking for EC-CONTINUE-LESS-THAN-ZERO is on at the statement.</param>
    [GeneratedCodeCallable]
    public static bool ContinueAfter(double seconds, FloatKind kind, bool checkLessThanZero)
    {
        // No EC-DATA-NOT-FINITE screen here. §2023:14.6.13.2 GR3 raises
        // EC-DATA-NOT-FINITE for a STANDARD floating-point sending operand only, and that raise is made where such an
        // operand is READ (CobolFloat.Sending, wrapped by the emitter), so a NaN or an infinity that reaches this
        // method came from a NON-standard usage (FLOAT-LONG, COMP-2) or from a standard one with its checking off:
        // the standard names no condition for it, and every value takes the rule GR1 gives a value of its kind
        // (determination: an infinity is a number in ISO/IEC 60559, a NaN is not):
        //   -Infinity  a value less than zero → GR1 a-c (the sign test below, the saturating reader gives long.MinValue);
        //   +Infinity  a number greater than the maximum meaningful value → the maximum (MaxSeconds), like 1E30;
        //   NaN        no number, so no seconds: the interval is 0 (the disposition CobolFloat.ToScaled
        //              gives a NaN landing in a fixed-point receiver), which is a zero interval, no suspension and
        //              no condition (`seconds < 0.0` is false for a NaN).
        // GR1a/GR1b operate on arithmetic-expression-1's evaluated value (the sign test precedes the
        // truncation), so a negative interval in (-0.001, 0) must still set the exception.
        return Continue(IntervalMilliseconds(seconds, kind), checkLessThanZero);
    }

    /// <summary>The scaled-<see cref="Int128"/> interval (a fixed-point item or expression: <paramref name="unscaled"/>
    /// × 10^-<paramref name="scale"/>). The sign is the unscaled value's, exactly, so a value in (-0.001, 0) still
    /// raises GR1b while truncating to 0, and a binary64 image that would round across a millisecond boundary
    /// is never consulted.</summary>
    /// <param name="unscaled">The number of seconds, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of <paramref name="unscaled"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="checkLessThanZero">Whether checking for EC-CONTINUE-LESS-THAN-ZERO is on at the statement.</param>
    [GeneratedCodeCallable]
    public static bool ContinueAfter(Int128 unscaled, int scale, bool checkLessThanZero) => Continue(IntervalMilliseconds(unscaled, scale), checkLessThanZero);

    /// <summary>The unsigned-wide interval (a 16-byte unsigned COMP-5 item's full [0, 2^128) range):
    /// never negative, and every value past the <see cref="long"/> range is above the maximum.</summary>
    /// <param name="unscaled">The number of seconds, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of <paramref name="unscaled"/>; below zero for the positions of a
    /// trailing P.</param>
    /// <param name="checkLessThanZero">Whether checking for EC-CONTINUE-LESS-THAN-ZERO is on at the statement.</param>
    [GeneratedCodeCallable]
    public static bool ContinueAfter(UInt128 unscaled, int scale, bool checkLessThanZero) => Continue(IntervalMilliseconds(unscaled, scale), checkLessThanZero);

    /// <summary>The standard-decimal interval (§2023:8.8.1.5 SDIDI: an expression the arithmetic planner lifted to
    /// <see cref="CobolDec"/>). The sign is the significand's and the milliseconds are the saturating truncation
    /// <see cref="CobolNum.PositionOf(CobolDec)"/> reads, so 10^40 suspends for the maximum and not for the zero its
    /// 38 low-order digits make.</summary>
    /// <param name="seconds">The number of seconds; a negative one counts as zero.</param>
    /// <param name="checkLessThanZero">Whether checking for EC-CONTINUE-LESS-THAN-ZERO is on at the statement.</param>
    [GeneratedCodeCallable]
    public static bool ContinueAfter(CobolDec seconds, bool checkLessThanZero) => Continue(IntervalMilliseconds(seconds), checkLessThanZero);

    // The interval rule, split from the suspension so its other reader shares it. The CONTINUE AFTER
    // arithmetic-expression-1 SECONDS phrase of a RECEIVE evaluates its interval by this rule and not by a second copy: GR1's sign test, its truncation to whole milliseconds
    // and its replacement of a value above the maximum meaningful value. An interval is -1 for a value below zero (GR1 a-c), else 0 to MaxMilliseconds. The
    // non-finite dispositions of ContinueAfter(double, FloatKind, bool) are the rule's too.

    /// <summary>The interval of a BINARY64 value, in milliseconds: the value cut after three fraction digits, as a COMPUTE stores it in an item of
    /// three (<see cref="CobolFloat.ToScaledIntermediate"/>), so a FLOAT-LONG item given 2.9 is 2900. The value is compared with the maximum before it is landed, so no magnitude leaves the carrier.</summary>
    /// <param name="seconds">The number of seconds.</param>
    /// <param name="kind">The floating-point format the value comes from, which decides the decimal it stands for.</param>
    [GeneratedCodeCallable]
    public static long IntervalMilliseconds(double seconds, FloatKind kind)
    {
        if (double.IsNaN(seconds)) return 0;                        // no number, so no interval
        if (seconds < 0.0) return IntervalOf(true, 0);
        if (seconds >= MaxSeconds) return MaxMilliseconds;
        return IntervalOf(false, CobolNum.Position(CobolFloat.ToScaledIntermediate(seconds, kind, FractionDigits, CobolRounding.Truncation)));
    }

    // A value of `scale` fraction digits is, at three fewer, its thousandfold: the three fixed-point carriers read their milliseconds as the whole part of
    // that reading, so no product is formed and none can leave the carrier.

    /// <summary>The interval of a scaled <see cref="Int128"/> value, in milliseconds.</summary>
    /// <param name="unscaled">The number of seconds, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of <paramref name="unscaled"/>; below zero for the positions of a
    /// trailing P.</param>
    [GeneratedCodeCallable]
    public static long IntervalMilliseconds(Int128 unscaled, int scale) => IntervalOf(unscaled < 0, CobolNum.PositionOf(unscaled, scale - FractionDigits));

    /// <summary>The interval of an unsigned-wide value, in milliseconds, never below zero.</summary>
    /// <param name="unscaled">The number of seconds, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of <paramref name="unscaled"/>; below zero for the positions of a
    /// trailing P.</param>
    [GeneratedCodeCallable]
    public static long IntervalMilliseconds(UInt128 unscaled, int scale) => IntervalOf(false, CobolNum.PositionOf(unscaled, scale - FractionDigits));

    /// <summary>The interval of a standard-decimal value, in milliseconds.</summary>
    /// <param name="seconds">The number of seconds.</param>
    [GeneratedCodeCallable]
    public static long IntervalMilliseconds(CobolDec seconds) =>
        IntervalOf(seconds.Sig < 0, CobolNum.PositionOf(new CobolDec(seconds.Sig, seconds.Exp + FractionDigits)));

    private static long IntervalOf(bool negative, long milliseconds) =>
        negative ? -1 : System.Math.Clamp(milliseconds, 0, MaxMilliseconds);

    /// <summary>GR1 a-c and the suspension, once: a value below zero (interval -1) is set to 0 and raises the nonfatal
    /// EC-CONTINUE-LESS-THAN-ZERO when its checking is enabled (the return value reports it to the site); any
    /// other value suspends for its milliseconds, never above <see cref="MaxSeconds"/>.</summary>
    private static bool Continue(long interval, bool checkLessThanZero)
    {
        if (interval < 0)
        {
            if (checkLessThanZero) { RunUnit.Current.Exceptions.Set("EC-CONTINUE-LESS-THAN-ZERO", fatal: false); return true; }
            return false;                                           // GR1a - value set to 0 → no suspension
        }
        if (interval == 0) return false;                            // GR1 - no suspension for a zero interval
        int ms = (int)interval;                                     // at most MaxMilliseconds, inside an int
        RunUnit.Current.Files.ReleaseWaitingRecords();
        if (SuspensionObserver.Value is { } observe) { observe(ms); return false; }
        System.Threading.Thread.Sleep(ms);
        return false;
    }

    /// <summary>Test seam: when set, a suspension is reported (its length in milliseconds) instead
    /// of performed, so a test asserts whether and how long the run unit would suspend without timing a real sleep
    /// with a stopwatch, a wall-clock ceiling a loaded CI runner can breach. An <see cref="System.Threading.AsyncLocal{T}"/>,
    /// so only the calling test's own flow observes.</summary>
    internal static readonly System.Threading.AsyncLocal<System.Action<int>?> SuspensionObserver = new();
}
