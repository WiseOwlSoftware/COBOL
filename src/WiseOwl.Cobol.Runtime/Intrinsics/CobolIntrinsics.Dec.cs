// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The STANDARD-DECIMAL intrinsic bodies — every §2023:15.4.1 r1 function evaluated ON <see cref="CobolDec"/>,
/// the SDIDI (§2023:8.8.1.5.2), with per-operation intermediate rounding, landing at the receiver ONCE.
/// </summary>
/// <remarks>
/// <para>⛔ EVERY BODY THAT EVALUATES AN EXPRESSION TAKES ITS ARITHMETIC AS A <see cref="DecArithmetic"/> (kb/Work PB5575): the SDIDI's
/// 34 digits under STANDARD-DECIMAL, or the 32-digit standard intermediate data item of ARITHMETIC IS STANDARD, each operation's
/// result truncated (§2002:8.8.1.3.2), so one body is each function's value in both models. MOD and REM take the exact integer
/// remainder only on the SDIDI: the 2002 expression's 32-digit quotient is the value there.</para>
/// <para>⛔ THE DEFECT THIS PARTIAL REMOVES (kb/Work PB56): under a standard arithmetic mode, a Dec or float
/// operand used to LAND to unscaled Int128 at ws = max(receiver scale, 6) with truncation BEFORE the exact
/// body saw it, so <c>FUNCTION SIGN(A − 0)</c> of a 1e-9 operand returned 0 where §2023:15.81.4 RV1a and
/// §2023:15.4.1 r1 ("the returned value shall equal the value of the equivalent arithmetic expression") require
/// +1. Any fixed working scale is the same defect at a smaller epsilon, so the fix is structural: the EAE
/// evaluates here on the SDIDI carrier and no argument is ever quantized. The dispatch is
/// <c>IntrinsicRenderer.RenderNum</c>'s standard-mode arm; an all-fixed-point argument list stays on the
/// exact Int128 family (documented equivalence — <c>NUMERIC_DESIGN.md</c> D3).</para>
/// <para>The four financial/statistical functions (ANNUITY / PRESENT-VALUE / VARIANCE / STANDARD-DEVIATION)
/// were staged LOUD (COBOL0899) "until CobolDec evaluations land" — these are those evaluations, so the
/// stage is removed in the same change set. Their EAEs are Add/Sub/Mul/Div/Pow chains, all existing
/// <see cref="CobolDec"/> operations; STANDARD-DEVIATION's square root is a prose approximation
/// (§2023:15.4.1 last ¶ — no EAE), computed in binary64 and converted in per §2023:8.8.1.5.1, exactly like the
/// SQRT/trig/log family's own standard-mode results.</para>
/// <para>Tie and selection rules are the exact family's: MAX/MIN return the LEFTMOST extreme argument
/// (§2023:15.59.4 RV2 / §2023:15.63.4 RV2), ORD-MAX/ORD-MIN the first extreme ordinal (§2023:15.71.4 RV2 / §2023:15.72.4 RV2),
/// via strict <see cref="CobolDec.Compare"/> — value comparison needs no scale alignment on this carrier.
/// MOD's zero divisor funnels through the ONE §2023:15.64.3 AR2 raise site (<see cref="ModZeroDivisor"/>) and REM's
/// through the ONE §2023:15.77.3 AR2 site (<see cref="RemZeroDivisor"/>), the PB32 one-raise-site-per-rule discipline —
/// the two rules are worded identically, so each body must name its OWN (kb/Work PB304;
/// <c>IntrinsicCarrierAgreementDriftTests.EveryModRemBody_RaisesItsOwnFunctionsZeroDivisorRule</c>).</para>
/// <para>⛔ UNDER NATIVE ARITHMETIC THE MOD, REM, SELECTION, STATISTICAL AND VARIANCE-FAMILY BODIES HERE ARE NOT REACHED (kb/Work
/// PB4111, PB4568; ANNUITY's and the unary bodies are): there the
/// standard leaves the method of evaluation to the implementor (§2023:8.8.1.3), and the native SDIDI lane takes its arguments as their
/// EXACT values and rounds the function's value once (<c>CobolIntrinsics.ExactValue.cs</c>, the <c>…Exact</c> bodies). The
/// per-argument 34-digit lift and per-operation rounding below are §2023:8.8.1.5.2's and §2023:15.4.1 1)'s, the STANDARD-DECIMAL value.</para>
/// </remarks>
public static partial class CobolIntrinsics
{
    /// <summary>§2023:15.81 SIGN over the SDIDI — the sign of the significand IS the sign of the value.</summary>
    [GeneratedCodeCallable]
    public static long SignDec(CobolDec a) => a.Sig == 0 ? 0 : a.Sig < 0 ? -1 : 1;

    /// <summary>§2023:15.7 ABS — |argument|, exponent untouched.</summary>
    [GeneratedCodeCallable]
    public static CobolDec AbsDec(CobolDec a) => a.Sig < 0 ? new CobolDec(-a.Sig, a.Exp) : a;

    /// <summary>§2023:15.44 INTEGER — the greatest integer not greater than the argument (floor).</summary>
    /// <remarks>⛔ ON THE DECIMAL, NEVER THROUGH AN Int128 LANDING (kb/Work PB2630): <c>ToUnscaled</c> is the UNCHECKED
    /// final-transfer arm, which keeps only the low-order digits of a magnitude of 10^38 or more - INTEGER(10 ** 40)
    /// answered 0 where §2023:15.44.4 RV1 requires 10^40, which the SDIDI holds exactly. The ONE rule is
    /// <see cref="CobolDec.FloorToInteger"/>.</remarks>
    [GeneratedCodeCallable]
    public static CobolDec FloorDec(CobolDec a) => a.FloorToInteger();

    /// <summary>§2023:15.49 INTEGER-PART — truncation toward zero (<see cref="CobolDec.TruncateToInteger"/>; the same
    /// no-landing rule as <see cref="FloorDec"/>), by its equivalent arithmetic expression under ARITHMETIC IS STANDARD
    /// (<see cref="DecArithmetic.IntegerPart"/>, kb/Work PB6069), so FRACTION-PART and REM inherit it.</summary>
    [GeneratedCodeCallable]
    public static CobolDec TruncDec(DecArithmetic ar, CobolDec a) => ar.IntegerPart(a);

    /// <summary>§2023:15.42 FRACTION-PART — argument − INTEGER-PART(argument), exact (aligned subtraction).</summary>
    [GeneratedCodeCallable]
    public static CobolDec FractionPartDec(DecArithmetic ar, CobolDec a) => ar.Sub(a, TruncDec(ar, a));

    /// <summary>§2023:15.64 MOD — argument-1 − argument-2 × INTEGER(argument-1 / argument-2) (§2023:15.64.4 RV1's EAE).
    /// A zero divisor violates §2023:15.64.3 AR2 → the one raise site shared with the exact carrier.</summary>
    [GeneratedCodeCallable]
    public static CobolDec ModDec(DecArithmetic ar, CobolDec a, CobolDec b)
    {
        if (b.Sig == 0) return CobolDec.From(ModZeroDivisor(), 0);
        // Two EXACT integers within the Int128 carrier take the exact remainder (kb/Work PB69): a native integer
        // power of up to 38 digits arrives here as an exact SDIDI (CobolDec.From keeps the significand), and the
        // SDIDI equivalent-arithmetic-expression rounds its 34-digit products — the exact remainder IS the value
        // §2023:15.64.1 defines ("argument-1 modulo argument-2"), and for every operand pair a program can write it is
        // the §2023:15.64.4 EAE's value as well.
        // Not under ARITHMETIC IS STANDARD: there the expression's 32-digit quotient is the value (§2002:15.52.3 RV1), and
        // MOD (-99999999999999999999999999999997, 3) is -1 where the exact remainder is 2 (kb/Work PB5575).
        if (!ar.StandardIntermediate && ExactIntegers(a, b, out Int128 ia, out Int128 ib)) return CobolDec.From(ModScaled(ia, ib), 0);
        // The expression's FUNCTION INTEGER rounds its argument to 31 digits at 2014 (DecArithmetic.Integer, kb/Work PB6069).
        return ar.Sub(a, ar.Mul(b, ar.Integer(ar.Div(a, b))));
    }

    /// <summary>§2023:15.77 REM — argument-1 − argument-2 × INTEGER-PART(argument-1 / argument-2).
    /// A zero divisor violates §2023:15.77.3 AR2 — REM's OWN rule, identically worded to MOD's §2023:15.64.3 AR2 — → the one
    /// REM raise site shared with the exact and binary64 carriers (this body called MOD's, kb/Work PB304).</summary>
    [GeneratedCodeCallable]
    public static CobolDec RemDec(DecArithmetic ar, CobolDec a, CobolDec b)
    {
        if (b.Sig == 0) return CobolDec.From(RemZeroDivisor(), 0);
        if (!ar.StandardIntermediate && ExactIntegers(a, b, out Int128 ia, out Int128 ib))
            return CobolDec.From(RemScaled(ia, ib), 0);   // kb/Work PB69; not the 32-digit model's value, as MOD's
        return ar.Sub(a, ar.Mul(b, TruncDec(ar, ar.Div(a, b))));
    }

    /// <summary>Both SDIDIs are integers whose values fit the Int128 carrier — the exact-remainder precondition.</summary>
    private static bool ExactIntegers(CobolDec a, CobolDec b, out Int128 ia, out Int128 ib)
    {
        ia = ib = 0;
        return TryExactInteger(a, out ia) && TryExactInteger(b, out ib);
    }

    private static bool TryExactInteger(CobolDec d, out Int128 v)
    {
        v = 0;
        if (d.Exp < 0)
        {
            // A negative exponent may still be an integer value (…000 significand): reduce it.
            var (sig, exp) = DecUnscaled.StripTrailingZeros(d.Sig, d.Exp, 0);
            if (exp < 0) return false;
            d = new CobolDec(sig, exp);
        }
        if (d.Exp > 38) return false;
        Int128 pow = Pow10.AsWide(d.Exp);
        if (d.Sig != 0 && Int128.Abs(d.Sig) > Int128.MaxValue / pow) return false;
        v = d.Sig * pow;
        return true;
    }

    /// <summary>§2023:15.59 MAX — the leftmost argument with the greatest value (§2023:15.59.4 RV1/r2).</summary>
    [GeneratedCodeCallable]
    public static CobolDec MaxDec(params ReadOnlySpan<CobolDec> xs) => xs[ExtremeIndex(new DecOrder(xs), true, "MAX")];

    /// <summary>§2023:15.63 MIN — the leftmost argument with the least value (§2023:15.63.4 RV1/r2).</summary>
    [GeneratedCodeCallable]
    public static CobolDec MinDec(params ReadOnlySpan<CobolDec> xs) => xs[ExtremeIndex(new DecOrder(xs), false, "MIN")];

    /// <summary>§2023:15.71 ORD-MAX — the 1-based ordinal of the first greatest argument (§2023:15.71.4 RV1/r2).</summary>
    [GeneratedCodeCallable]
    public static long OrdMaxDec(params ReadOnlySpan<CobolDec> xs) => ExtremeIndex(new DecOrder(xs), true, "ORD-MAX") + 1;

    /// <summary>§2023:15.72 ORD-MIN — the 1-based ordinal of the first least argument (§2023:15.72.4 RV1/r2).</summary>
    [GeneratedCodeCallable]
    public static long OrdMinDec(params ReadOnlySpan<CobolDec> xs) => ExtremeIndex(new DecOrder(xs), false, "ORD-MIN") + 1;

    /// <summary>§2023:15.88 SUM — the §2023:15.88.4 RV1 addition chain, per-op intermediate rounding.</summary>
    [GeneratedCodeCallable]
    public static CobolDec SumDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        RequireArguments(xs.Length, "SUM");
        CobolDec s = xs[0];
        for (int i = 1; i < xs.Length; i++) s = ar.Add(s, xs[i]);
        return s;
    }

    /// <summary>§2023:15.76 RANGE — MAX − MIN (§2023:15.76.4 RV1), exact-aligned subtraction.</summary>
    [GeneratedCodeCallable]
    public static CobolDec RangeDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        RequireArguments(xs.Length, "RANGE");
        return ar.Sub(MaxDec(xs), MinDec(xs));
    }

    /// <summary>§2023:15.60 MEAN — Σ / n (§2023:15.60.4 RV1), the one division in SDIDI form.</summary>
    [GeneratedCodeCallable]
    public static CobolDec MeanDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        RequireArguments(xs.Length, "MEAN");
        return ar.Div(SumDec(ar, xs), CobolDec.From(xs.Length, 0));
    }

    /// <summary>§2023:15.62 MIDRANGE — (MAX + MIN) / 2 (§2023:15.62.4 RV1).</summary>
    [GeneratedCodeCallable]
    public static CobolDec MidrangeDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        RequireArguments(xs.Length, "MIDRANGE");
        return ar.Div(ar.Add(MaxDec(xs), MinDec(xs)), CobolDec.From(2, 0));
    }

    /// <summary>§2023:15.61 MEDIAN — the middle value in sorted order, or the mean of the two middles (§2023:15.61.4).</summary>
    [GeneratedCodeCallable]
    public static CobolDec MedianDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        RequireArguments(xs.Length, "MEDIAN");
        var sorted = xs.ToArray();
        Array.Sort(sorted, CobolDec.Compare);
        int n = sorted.Length;
        return (n & 1) == 1
            ? sorted[n / 2]
            : ar.Div(ar.Add(sorted[n / 2 - 1], sorted[n / 2]), CobolDec.From(2, 0));
    }

    /// <summary>§2023:15.98 VARIANCE under STANDARD-DECIMAL — Σ(xᵢ − mean)² / n (§2023:15.98.4 RV1's equivalent arithmetic expression over
    /// MEAN), each step on the SDIDI as §2023:15.4.1 1) requires; the native value is <see cref="VarianceExact"/>'s (kb/Work PB4111).
    /// ⚠ The clause number was §2023:15.97 here until kb/Work PB257: §2023:15.97 is UPPER-CASE — the derivation was right
    /// and the number was inherited without ever being re-derived, CLAUDE.md rule 1's own failure mode.</summary>
    [GeneratedCodeCallable]
    public static CobolDec VarianceDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        RequireArguments(xs.Length, "VARIANCE");            // §2023:15.3 — at least one argument (kb/Work PB257)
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

    /// <summary>SQRT under STANDARD-DECIMAL arithmetic (§2023:15.84.4 RV2 — the 34-digit correctly-rounded value;
    /// kb/Work PB116). §2023:15.84.3 AR2's "zero or positive" is the runtime's value screen here (the bind-time class
    /// screen cannot see values): a negative argument is EC-ARGUMENT-FUNCTION with the §2023:15.3 default 0.</summary>
    [GeneratedCodeCallable]
    public static CobolDec SqrtDec(DecArithmetic ar, CobolDec v)
    {
        if (v.Sig < 0)
            return CobolDec.From(Exceptions.ExceptionState.ArgumentError(
                $"SQRT argument-1 shall be zero or positive ({Exceptions.ExceptionState.EditionRule("§1989:A.2.40.3 AR2", "ISO §2023:15.84.3 rule 2")})"), 0);
        return ar.Sqrt(v);
    }

    /// <summary>FACTORIAL under a STANDARD arithmetic mode (§2023:15.36.4 RV1c; kb/Work PB125): the equivalent
    /// arithmetic expression n × (n−1) × … × 1 evaluated literally on the SDIDI carrier — each
    /// multiplication rounds per §2023:8.8.1.5.3, so FACTORIAL(34) is the exact 34! (every intermediate
    /// product's dropped digits are its trailing zeros) where the Int128 native lane's 33 cap returned
    /// the §2023:15.3 default 0 on a conforming argument. A result past decimal128's range raises
    /// EC-SIZE-OVERFLOW inside <see cref="CobolDec.Mul"/> (§2023:8.8.1.5.2 GR2) — the loop terminates by
    /// overflow near n ≈ 1755, never by iteration count. §2023:15.36.3 AR1's negative screen is the runtime's
    /// (values are runtime data): EC-ARGUMENT-FUNCTION with the §2023:15.3 default 0.</summary>
    [GeneratedCodeCallable]
    public static CobolDec FactorialDec(DecArithmetic ar, long n)
    {
        if (n < 0)
            return CobolDec.From(Exceptions.ExceptionState.ArgumentError(
                $"FACTORIAL argument {n} violates {Exceptions.ExceptionState.EditionRule("§1989:A.2.14.3 AR1", "§2023:15.36.3 rule 1")} (shall be an integer greater than or equal to zero)"), 0);
        CobolDec r = CobolDec.From(1, 0);
        for (long i = 2; i <= n; i++) r = ar.Mul(r, CobolDec.From(i, 0));
        return r;
    }

    /// <summary>§2023:15.86 STANDARD-DEVIATION under STANDARD-DECIMAL (the native value is <see cref="StdDevExact"/>'s, kb/Work
    /// PB4111) — §2023:15.86.4 RV1's equivalent arithmetic expression, which is literally
    /// <c>(FUNCTION SQRT (FUNCTION VARIANCE (argument-list)))</c>, so the two FUNCTION bodies are composed and
    /// §2023:15.84.4 RV2's own "absolute value … rounded to 34 digits" is inherited from the ONE SQRT body rather than
    /// re-decided. ⚠ The clause number was §2023:15.85 here until kb/Work PB257: §2023:15.85 is STANDARD-COMPARE.</summary>
    [GeneratedCodeCallable]
    public static CobolDec StdDevDec(DecArithmetic ar, params ReadOnlySpan<CobolDec> xs)
    {
        RequireArguments(xs.Length, "STANDARD-DEVIATION");
        return SqrtDec(ar, VarianceDec(ar, xs));
    }   // evaluated in SDIDI form end to end (kb/Work PB116 — it
        // detoured through Math.Sqrt in binary64, ~16 digits).

    /// <summary>§2023:15.9 ANNUITY — rate = 0 → 1/periods; else rate / (1 − (1 + rate)^(−periods)) (§2023:15.9.4 RV1a/r1b).
    /// Domain per §2023:15.9.3 AR2/r3, through the SAME raise site as the double carrier (one site per rule).
    /// <para>⛔ <paramref name="periods"/> IS A <see cref="CobolDec"/> HOLDING AN INTEGER — the SDIDI integer the §2023:15.3
    /// type-6 position intake already produced (<see cref="IntegerArgUnboundedDec"/>), never narrowed to a native
    /// carrier (kb/Work PB637). Argument-2 is a TOTAL integer argument: §2023:15.9.3 AR3 constrains it to "a positive
    /// integer" and nothing about its magnitude, so §2023:15.3 AR14 has no "incorrect value for that argument" to fire on
    /// and the value is the returned-value rule's: §2023:15.4.1 r1 makes the standard-decimal result EQUAL the equivalent
    /// arithmetic expression's. An SDIDI integer reaches past <c>long</c> AND past <see cref="Int128"/> (34
    /// significant digits at any exponent), so ANY native integer parameter re-narrows a count the expression
    /// evaluates: <c>ANNUITY(0, 10 ** 40)</c> was a fatal EC-SIZE-OVERFLOW through an <see cref="Int128"/> intake.
    /// At rate 0 the expression is 1/n, exact for every n (ANNUITY(0 10^20) = 1E-20, ANNUITY(0 10^40) = 1E-40).
    /// At a positive rate the expression's own <c>(1 + rate) ** n</c> leaves the decimal128 range once
    /// n·ln(1 + rate) passes about 14 000 — at n = 10^6 for a 5 % rate, and equally at n = 10^20 — and that is the
    /// EXPRESSION'S size condition (EC-SIZE-OVERFLOW, §2023:8.8.1.5.2 GR2, raised inside <see cref="CobolDec.Pow"/>), the
    /// same for every n past the edge. A small rate keeps a finite value for an enormous n (rate 1E-30, n 10^20).</para></summary>
    [GeneratedCodeCallable]
    public static CobolDec AnnuityDec(DecArithmetic ar, CobolDec rate, CobolDec periods)
    {
        if (rate.Sig < 0 || periods.Sig <= 0)
            return CobolDec.From(AnnuityDomain(rate.ToDouble(), periods.ToDouble()), 0);
        CobolDec one = CobolDec.From(1, 0);
        if (rate.Sig == 0) return ar.Div(one, periods);
        CobolDec pow = ar.Pow(ar.Add(one, rate), CobolDec.Negate(periods));
        return ar.Div(rate, ar.Sub(one, pow));
    }

    /// <summary>§2023:15.74 PRESENT-VALUE under STANDARD-DECIMAL — Σ argument-2ₖ / (1 + argument-1)^k, k = 1…n (§2023:15.74.4 RV1), each term
    /// on the SDIDI; the native value is <see cref="PresentValueExact"/>'s (kb/Work PB4111).
    /// Domain per §2023:15.74.3 AR2 (rate &gt; −1), through the same raise site as the double carrier.</summary>
    [GeneratedCodeCallable]
    public static CobolDec PresentValueDec(DecArithmetic ar, CobolDec rate, params ReadOnlySpan<CobolDec> amounts)
    {
        RequireArguments(amounts.Length, "PRESENT-VALUE");
        if (CobolDec.Compare(rate, CobolDec.From(-1, 0)) <= 0)
            return CobolDec.From(PresentValueDomain(rate.ToDouble()), 0);
        CobolDec baseFactor = ar.Add(CobolDec.From(1, 0), rate);
        CobolDec acc = CobolDec.From(0, 0);
        for (int k = 0; k < amounts.Length; k++)
            acc = ar.Add(acc, ar.Div(amounts[k], ar.Pow(baseFactor, CobolDec.From(k + 1, 0))));
        return acc;
    }
}
