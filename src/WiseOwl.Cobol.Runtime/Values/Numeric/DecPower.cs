// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using static WiseOwl.Cobol.Runtime.CobolDec;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// Exponentiation on the standard-decimal intermediate data item (ISO §2023:8.8.1.5.4), and the logarithm and exponential
/// series its equivalent arithmetic expression is developed with: the development behind <see cref="CobolDec.Pow"/> and
/// <see cref="CobolDec.PowStandard"/>. Every step is one of <see cref="CobolDec"/>'s own operations, so each is rounded and
/// range-checked there.
/// </summary>
internal static class DecPower
{
    internal static CobolDec PowDeveloped(CobolDec b, CobolDec e, CobolRounding mode, bool standardIntermediate)
    {
        if (b.IsNaN || e.IsNaN) return e.IsZero || (b.Sig > 0 && IsUnitMagnitude(b)) ? One : NaN;   // x ** 0 and 1 ** x are 1 for a NaN x too (ISO/IEC 60559)
        bool eInt = TryIntegerValue(e, out long eBoundProbe, out bool eNegative, out bool eEven);
        // §2023:8.8.1.2 GR6a (with §2023:8.8.1.5.4 GR4's 0 ** 0) and GR6c: the one rule-6 screen every carrier's power asks.
        CobolPower.ScreenRule6(b, e, eInt);
        if (b.Sig == 0)
            return eInt ? ZeroPower(b, eBoundProbe) : Zero(0);   // a non-integer power is a transcendental, never formed here
        if (e.Sig == 0) return One;                              // §2023:8.8.1.5.4 GR1: b ** 0 = 1 (b ≠ 0)
        // ⛔ §2023:8.8.1.5.4 GR3 IS THE OUTER CONSTRUCTION, IT IS WRITTEN HERE ONCE, AND NOTHING BELOW EVER SEES A
        // NEGATIVE EXPONENT. r3 is not implementor latitude — r2's latitude is scoped "When
        // the value of operand-2 is greater than zero" — it is an equivalence: "When operand-2 is less than
        // zero, the result shall be equivalent to the evaluation of the arithmetic expression
        // (1 / (operand-1 ** FUNCTION ABS (operand-2)))" (cite.py-verified, both halves). Under §2023:8.8.1.5.2's
        // per-operation 34-digit rounding that expression is a DIVISION whose divisor is this same
        // development at |operand-2|, and it is NOT the same value as exp(−|p| × ln b): the reciprocal form
        // carries one extra correctly-rounded division and no negated exp argument. r3 is spelled the same
        // way in ALL four arms — the within-bound integer one, PowCore's −½ short-circuit, the general
        // non-integer arm and the past-loop-bound integer escape: carrying the SIGN INSIDE the exponent
        // would diverge from r3 in 79% of sampled cases (2 ** -0.25 would give …2332146 where …2332141 is owed). The
        // divergence sits in the 34th significant digit, which no ≤31-digit PICTURE receiver shows — but a
        // relation between two SDIDI intermediates compares them EXACTLY (`IF 2 ** -0.25 = 1 / (2 ** 0.25)`
        // displayed NE), and an exact cancellation lifts it into plain view
        // (`(2 ** -0.25 − 1 / (2 ** 0.25)) * 10 ** 33` displayed 0.5 where 0 is owed).
        // ⚠ r3 is an IDENTITY requirement, not an accuracy one: at 2 ** -0.25 the reciprocal form is 8 ulp
        // from the true value where the old direct form was 3 — honouring r3 costs accuracy and the standard
        // asks for it anyway, which is exactly why the fix is the literal expression and not a tolerance.
        var magnitude = PowMagnitude(b, Magnitude(e), eInt, eBoundProbe, eEven, mode, standardIntermediate);
        return eNegative ? Div(One, magnitude, mode) : magnitude;
    }

    /// <summary><c>operand-1 ** |operand-2|</c> — §2023:8.8.1.5.4 GR1/r2's whole development and never r3's
    /// reciprocal, which is its caller's and is written exactly once.
    /// <para><paramref name="eBoundProbe"/> is the exponent's integer magnitude CLAMPED to
    /// <see cref="long.MaxValue"/>. It is a LOOP-BOUND PROBE and never a value: past the bound the exponent
    /// is <paramref name="eAbs"/>, the operand itself.</para></summary>
    private static CobolDec PowMagnitude(CobolDec b, CobolDec eAbs, bool eInt, long eBoundProbe, bool eEven,
        CobolRounding mode, bool standardIntermediate)
    {
        if (b.IsInfinite || eAbs.IsInfinite) return PowOfInfinity(b, eAbs, negative: b.Sig < 0 && !eEven);
        // r2e (non-integer exponent, positive base): the implementor's equivalent arithmetic expression, whose
        // operands "shall be in SDIDI form" and whose every add/sub/mul/div "shall be performed in accordance
        // with the corresponding rules in ISO/IEC 60559:2020" (§2023:8.8.1.5.4 GR2e — cite.py-verified).
        if (!eInt) return PowCore(b, eAbs, mode);
        // |e| is loop-bounded; past the bound the escape is MAGNITUDE-AWARE (the old
        // escape's guard comment claimed |n·log10|b|| ≥ |n|/34, false within 10⁻³³ of 1, so a near-unit
        // base raised a spurious size error; and it named OVERFLOW for BOTH out-of-range directions).
        const long LoopBound = 500_000;
        if (eBoundProbe > LoopBound)
        {
            // |b| = 1 resolves by the EXACT parity of the exponent's integer value (carried out of
            // TryIntegerValue on the Int128 — the old code took the parity of the CLAMPED long, and
            // long.MaxValue is odd, so (−1) ** 10²⁰ answered −1; §2023:8.8.1.5.4 GR2).
            if (IsUnitMagnitude(b)) return b.Sig > 0 || eEven ? One : new CobolDec(-1, 0);
            // Past the loop bound the r2e equivalent expression takes over — the SAME SDIDI development the
            // non-integer arm uses (one r2e site, not two different
            // approximations). A negative base keeps its exact parity sign.
            // ⛔ THE EXPONENT OPERAND, NEVER THE CLAMPED PROBE. Rebuilding the
            // exponent as `new CobolDec(±eBoundProbe, 0)` would silently replace EVERY exponent past the long range by
            // 9223372036854775807 and answer a different expression than the one
            // written: `(1 + 10⁻³³) ** 1.0E+20` would answer 1.0000000000000 where 1.0000000000001 is owed, and
            // `0.9999999999999999 ** 1.0E+25` would answer a silent 0 where the value is below the decimal128
            // range (§2023:8.8.1.5.2 GR2 owes EC-SIZE-UNDERFLOW). There is nothing to reconstruct — an SDIDI
            // carries |operand-2| exactly, so eAbs IS the exponent.
            // ⚠ AND THE DISPOSITION IS NOT "|b| ≷ 1 ⇒ out of range". The closest SDIDI value to one is
            // 1 ± 10⁻³³, and (1 + 10⁻³³) ** 10²⁰ = 1.0000000000001 — comfortably in range. Screening a
            // clamped exponent by the base's side of 1 would raise the same SPURIOUS size error.
            var far = PowCore(Magnitude(b), eAbs, mode);
            return b.Sig < 0 && !eEven ? new CobolDec(-far.Sig, far.Exp) : far;
        }
        CobolDec acc = One, sq = b;
        long m = eBoundProbe;
        bool first = true;
        while (m > 0)
        {
            if ((m & 1) != 0) { acc = first ? sq : MulStep(acc, sq, mode, standardIntermediate); first = false; }
            m >>= 1;
            if (m > 0) sq = MulStep(sq, sq, mode, standardIntermediate);
        }
        return acc;
    }

    /// <summary><c>operand-1 ** |operand-2|</c> where either is infinite. An infinite base raised to an integer is the product of its
    /// factors (§2023:8.8.1.5.4 GR2 a to d): infinite, and negative for a negative base and an odd exponent (<paramref name="negative"/>; an
    /// infinite exponent counts as even). For any other pair r2e leaves the value to the implementor: it is the limit, as ISO/IEC 60559's
    /// own power gives it, infinite past a magnitude of 1, zero below it and 1 at it.</summary>
    private static CobolDec PowOfInfinity(CobolDec b, CobolDec eAbs, bool negative) =>
        b.IsInfinite ? Signed(b, negative) : Compare(Magnitude(b), One) switch { > 0 => eAbs, 0 => One, _ => Zero(0) };

    /// <summary>Zero raised to the positive INTEGER power <paramref name="n"/> (§2023:8.8.1.2 GR6a has excluded every other): the
    /// power is the product of <paramref name="n"/> factors (§2023:8.8.1.5.4 GR2 on the SDIDI; native, GnuCOBOL's scale × n,
    /// <c>CobolExact.Pow</c>), so its zero is held at <paramref name="n"/> times the base's exponent, as a
    /// product of nonzero factors is (<see cref="Mul"/>, <see cref="Zero"/>).</summary>
    internal static CobolDec ZeroPower(CobolDec b, Int128 n) =>
        Zero(b.Exp * (long)Int128.Clamp(n, 0, int.MaxValue));

    /// <summary>One multiplication of an integer power's development. Under ARITHMETIC IS STANDARD each multiplication of the
    /// equivalent expression is an operation whose result is a standard intermediate data item, TRUNCATED to 32 digits
    /// (§2002:8.8.1.3.6 GR2c/r2d name <c>(operand-1 * operand-1) * operand-1</c>, each multiplication per §2002:8.8.1.3.4), so
    /// <c>B ** 3</c> and <c>(B * B) * B</c> are the same value.</summary>
    private static CobolDec MulStep(CobolDec a, CobolDec b, CobolRounding mode, bool standardIntermediate)
    {
        var product = Mul(a, b, mode);
        return standardIntermediate ? product.ToSidi(mode) : product;
    }

    /// <summary>The value's decimal ORDER — the count of digits left of the point, i.e. the unique k with
    /// 10^(k−1) ≤ |v| &lt; 10^k for v ≠ 0.</summary>
    private static int Order(CobolDec v) => DecUnscaled.DigitCount(DecUnscaled.UAbs(v.Sig)) + v.Exp;

    // ── §2023:8.8.1.5.4 GR2e — THE equivalent arithmetic expression, developed in SDIDI form ────────────────────────
    // ⛔ ONE DEVELOPMENT, TWO CALLERS. Before this there were
    // two r2e sites and they were two DIFFERENT approximations — `FromApproximation(Math.Pow(…))` for a non-integer
    // exponent and a `PowByLogs` binary64 log decomposition for the past-loop-bound integer escape — so the same
    // mathematical value could arrive by two roads with two answers. Both now enter here.
    //
    // WHAT r2e ACTUALLY CONSTRAINS, AND WHAT IT DOES NOT. It leaves the equivalent expression to the implementor
    // but binds the DEVELOPMENT: every operand in SDIDI form, every operation a 60559 decimal operation
    // (§2023:8.8.1.5.3 → formatOf-addition/-subtraction/-multiplication/-division). Nothing below leaves that lane —
    // no binary64 bridge, no Math.Pow, no Math.Log10 (CobolDecPowDevelopmentTests holds that true by scanning
    // this file). What r2e does NOT promise is 34 CORRECT digits: an SDIDI operation rounds to 34 digits
    // (§2023:8.8.1.5.2), so a development of N such operations carries the accumulated rounding of all of them.
    //
    // THE ACCURACY DETERMINATION, published in CONFORMANCE.md §7 and MEASURED, not estimated (
    // the numbers below come from an independent 34-digit emulation of this file checked against 120-digit
    // truth, and this comment, CONFORMANCE.md §7 and the GR-8.8.1.5.4-2 inventory note state the
    // SAME determination in the same terms). An r2e-conforming SDIDI development delivering:
    //   · ≈33 correct significant digits for a moderate exponent (33.00–33.58 measured over the six
    //     CobolDecPowDevelopmentTests rows; 30.87 was the floor over a 400-case randomized in-range sweep);
    //   · degrading as ≈ 33 − log₁₀|operand-2 × ln operand-1| once that product grows past 1 — an exp
    //     development turns ABSOLUTE error in its argument into RELATIVE error in the result, so this driver
    //     IS inherent to the equivalent expression rather than to this coding of it (measured: 32.15 digits at
    //     |p·ln b| = 7.1, 31.12 at 69, 30.11 at 693, 28.78 at 13 863).
    // ⛔ THERE WAS A SECOND DRIVER AND IT WAS NOT INHERENT — IT WAS THIS CODING. A base near 1
    // lost the whole of b−1 into the LOGARITHM's three-square-root reduction: 26.6 correct digits at
    // 1.00001 ** 1000000, 18.5 at a 31-digit near-unit base, and 3.0 at (1+10⁻³³) ** 10³⁰, where the reduction
    // returned ln b = 0 exactly and the answer was a flat 1. Both this comment and CONFORMANCE.md §7 called
    // the degradation "inherent to the equivalent expression"; for that driver it was false. <see
    // cref="LnReduced"/>'s near-unit arm removes it — the same three cases now measure 32.4, 29.1 and 33.2.
    //
    // THE EXPRESSION.  operand-1 ** operand-2  ≡  exp(|operand-2| × ln(operand-1)),  operand-1 > 0, with
    // |operand-2| = ½ short-circuited to FUNCTION SQRT (see the r2e-½ arm above): SQRT is the one §15 function
    // whose standard-decimal value the standard fixes EXACTLY (§2023:15.84.4 RV2 — "the exact square root … rounded to
    // 34 digits"), so choosing it as the equivalent expression at ½ makes `b ** 0.5` and `FUNCTION SQRT(b)`
    // equal BY CONSTRUCTION rather than by luck — and r3's one reciprocal in <see cref="Pow"/> then gives
    // 1/(b ** ½) at −½ without a second short-circuit to keep in step.

    /// <summary>The multiplicative identity (the §2023:8.8.1.5.4 GR1/r3 constant 1).</summary>
    private static readonly CobolDec One = new(1, 0);

    /// <summary>½, the exponent at which the r2e equivalent expression is <c>FUNCTION SQRT(operand-1)</c>.</summary>
    private static readonly CobolDec Half = new(5, -1);

    /// <summary>Ten.</summary>
    private static readonly CobolDec Ten = new(10, 0);

    /// <summary>Two — the <c>2 + δ</c> of the near-unit logarithm reduction.</summary>
    private static readonly CobolDec Two = new(2, 0);

    /// <summary>¼ — the near-unit logarithm band, chosen by measurement (see <see cref="LnReduced"/>).</summary>
    private static readonly CobolDec Quarter = new(25, -2);

    /// <summary>The r2e development: <c>exp(p × ln b)</c> for <c>b &gt; 0</c> and <c>p &gt; 0</c>, every step an
    /// SDIDI operation. p is a MAGNITUDE — §2023:8.8.1.5.4 GR3's reciprocal belongs to <see cref="Pow"/> and is
    /// written there once, so this arm never sees a negative exponent and needs no −½ twin: ½ routes to
    /// <see cref="Sqrt"/>, and r3 makes −½ that root's reciprocal by construction.</summary>
    private static CobolDec PowCore(CobolDec b, CobolDec p, CobolRounding mode)
    {
        if (Compare(p, Half) == 0) return Sqrt(b, mode);
        if (IsUnitMagnitude(b) && b.Sig > 0) return One;                                  // 1 ** anything = 1
        // ln 10 is the reduction constant of BOTH halves of the development — the ln decomposition's and the
        // exp one's — and its value depends only on the rounding mode, so it is developed ONCE PER MODE
        // (see <see cref="Ln10"/>), not once per exponentiation.
        var ln10 = Ln10(mode);
        var lnB = Ln(b, ln10, mode);
        // ⛔ THE PRODUCT p × ln b CAN ITSELF LEAVE THE DECIMAL128 RANGE, AND ITS OWN CLAMP WOULD THEN NAME THE
        // WRONG CONDITION. Mul lands through Round34Wide → Clamp, which raises
        // EC-SIZE-OVERFLOW for any |p × ln b| past 9.999…E+6144 — whichever direction the RESULT is out of
        // range in; and when ln b < 0 the result is out of range DOWNWARD, which §2023:8.8.1.5.2 GR2 gives its own
        // name. It became reachable the moment the escape started carrying the exponent OPERAND rather than a
        // clamped long: `1.0E-6176 ** 1.0E+6144` has |p × ln b| ≈ 1.4E+6148.
        // Decide by ORDER, before the product exists. 10^(Order(v)−1) ≤ |v| < 10^Order(v), so
        // Order(p) + Order(ln b) > 6 ⇒ |p × ln b| ≥ 10⁵ ⇒ |q| = |p × ln b| ÷ ln 10 > 43 000 — past BOTH of
        // Exponential's range screens, so the result is certainly out of range; and p > 0 makes the DIRECTION
        // the sign of ln b alone. Below that threshold the product cannot overflow and Exponential's own
        // screens (which see the exact q) own the verdict, so this adds no second range authority.
        if (lnB.Sig != 0 && Order(p) + Order(lnB) > 6)
            throw lnB.Sig > 0
                ? CobolSizeError.Overflow("standard-decimal exponentiation exceeds the decimal128 range "
                    + "(ISO §2023:8.8.1.5.2 GR2)")
                : CobolSizeError.Underflow("standard-decimal exponentiation is below the decimal128 range "
                    + "(ISO §2023:8.8.1.5.2 GR2)");
        return Exponential(Mul(p, lnB, mode), ln10, mode);
    }

    // ── ln 10, once per mode ─────────────────────────────────────────────────────────────────────────────────
    // A pure function of the INTERMEDIATE ROUNDING mode (§2023:11.9.11 offers exactly four), developed by the same
    // series as every other logarithm — there is nothing here to transcribe wrongly and nothing to re-derive
    // when the development changes. It is developed ONCE, not on every exponentiation: re-developing it would cost three BigInteger square
    // roots and ~20 series terms per call, and PowCore calls it once for the ln half and once for the exp half
    // of the same expression, so a single `**` would pay for six roots where three are owed.
    // One holder class per mode: the type initializer runs on first use, once, thread-safely, and no delegate exists
    // for the [CorrectlyRounded] walk to reject (kb/Work PB6898 decision 5: a delegate is a finding, and a
    // Lazy field would put one in this type's own initializer).
    private static class Ln10NearestHolder { internal static readonly CobolDec Value = LnReduced(Ten, CobolRounding.NearestAwayFromZero); }

    private static class Ln10NearestEvenHolder { internal static readonly CobolDec Value = LnReduced(Ten, CobolRounding.NearestEven); }

    private static class Ln10TruncationHolder { internal static readonly CobolDec Value = LnReduced(Ten, CobolRounding.Truncation); }

    /// <summary>ln 10 under <paramref name="mode"/>. a holder class per mode, initialized on first use, because the PROHIBITED entry must
    /// THROW rather than hold a value, so no eager table can exist.</summary>
    private static CobolDec Ln10(CobolRounding mode) => mode switch
    {
        CobolRounding.NearestAwayFromZero => Ln10NearestHolder.Value,      // the §2023:11.9.11 r3a default
        CobolRounding.NearestEven => Ln10NearestEvenHolder.Value,
        CobolRounding.Truncation => Ln10TruncationHolder.Value,
        // ⛔ PROHIBITED IS NEVER CACHED, AND MUST NOT BE. ln 10 has no exact SDIDI form, so §2023:11.9.11.2 GR3d
        // requires this development to RAISE EC-SIZE-TRUNCATION every time it is asked for — the raise IS the
        // observable, and a cached value would answer where the rule requires an exception.
        // Any other CobolRounding value cannot be an INTERMEDIATE ROUNDING setting (§2023:11.9.11 names four); it
        // develops uncached rather than borrowing a cache entry whose mode it is not.
        _ => LnReduced(Ten, mode),
    };

    /// <summary>The natural logarithm of <paramref name="v"/> (&gt; 0) in SDIDI form.
    /// <para>ARGUMENT REDUCTION. v = m × 10^k with m ∈ [1, 10) read straight off the significand (exact — a
    /// decimal carrier's decimal exponent needs no arithmetic), then m halved into [√⅒, √10) when it exceeds
    /// √10, so ln v = k·ln 10 + ln m with |ln m| ≤ ½·ln 10. <see cref="LnReduced"/> then takes ln m by one of
    /// two argument reductions — three exact square roots (<see cref="Sqrt"/>) to u = m^(1/8) ∈ [0.87, 1.16)
    /// away from 1, and ln(1+δ) over δ = m−1 directly inside |m−1| ≤ ¼, where the roots would cancel the
    /// difference away; the band and its measured digits are documented there.</para>
    /// <para>THE SERIES. 2·atanh(z) = 2·(z + z³/3 + z⁵/5 + …), one <see cref="AtanhSeries"/> for both
    /// reductions — the odd-only form, so each term costs |z|² and the tail is cut when a term cannot
    /// change the accumulator's 34th digit. Every VALUE-producing operation is <see cref="Add"/>/
    /// <see cref="Sub"/>/<see cref="Mul"/>/<see cref="Div"/> under the CALLER's INTERMEDIATE ROUNDING mode
    /// (§2023:11.9.11), which is what makes INTERMEDIATE ROUNDING IS PROHIBITED report this development as inexact —
    /// §2023:11.9.11.2 GR3 d, and the same thing <see cref="Sqrt"/> already did for an inexact root.</para>
    /// <para>ln 10 is not a magic constant: it is <see cref="LnReduced"/>(10) — the same series over the same
    /// reduction — so there is nothing here to transcribe wrongly and nothing to re-derive when the development
    /// changes. It is developed once per rounding mode, not once per call (<see cref="Ln10"/>).</para></summary>
    private static CobolDec Ln(CobolDec v, CobolDec ln10, CobolRounding mode)
    {
        Int128 s = Int128.Abs(v.Sig);
        int dc = DecUnscaled.DigitCount((UInt128)s);
        var m = new CobolDec(s, -(dc - 1));            // m ∈ [1, 10) — exact, no arithmetic
        int k = v.Exp + dc - 1;                        // v = m × 10^k
        // m ≥ √10 ⇔ m² ≥ 10 — asked of the SQUARE so the band test needs no square root of its own (m ≤ 34
        // digits, so m² is one Mul; √10 is irrational and can never sit exactly on the boundary).
        // ⛔ TRUNCATION, NOT THE CALLER'S MODE, AND DELIBERATELY. This Mul is a THRESHOLD TEST, not a step in the
        // development of the returned value, so §2023:11.9.11's intermediate rounding does not govern it — and under
        // INTERMEDIATE ROUNDING IS PROHIBITED taking the caller's mode would raise EC-SIZE-TRUNCATION for
        // choosing a branch, which is not an intermediate value the rule can be talking about.
        if (Compare(Mul(m, m, CobolRounding.Truncation), Ten) >= 0)
        {
            m = new CobolDec(m.Sig, m.Exp - 1);        // m/10 ∈ [√⅒, 1) — exact
            k++;
        }
        var lnM = LnReduced(m, mode);
        return k == 0 ? lnM : Add(Mul(new CobolDec(k, 0), ln10, mode), lnM, mode);
    }

    /// <summary>ln of a value already in the reduction band, by the atanh series over one of TWO argument
    /// reductions. Also serves ln 10 itself (10 needs no band reduction: three roots take it to 1.334).
    /// <para>⛔ THE NEAR-UNIT ARM IS NOT AN OPTIMIZATION — IT IS THE ACCURACY. The three-root
    /// reduction shifts the whole of m−1 into the ROUNDING of u: for m = 1 + δ the three 34-digit-rounded
    /// roots put an absolute error of ~1.5×10⁻³⁴ into u while u−1 is only ≈ δ/8, so <c>Sub(u, One)</c> keeps a
    /// relative error of ~10⁻³³/δ and ln m loses log₁₀(1/δ) digits — measured 17.05 correct digits at the worst
    /// point of |m−1| ≤ ¼, and EXACTLY ZERO at m = 1 + 10⁻³³ (the closest SDIDI value to one), where the first
    /// root rounds straight back to 1. Taking the same series over δ instead — ln(1+δ) = 2·atanh(δ/(2+δ)) —
    /// has no cancellation to lose: <c>Sub(m, One)</c> is EXACT for m in this band (both operands within a
    /// factor of two, so the difference is representable), and the measured floor over the same band is 32.74
    /// correct digits. It is also CHEAPER — no square root at all, and ≤20 series terms against the
    /// reduction's three BigInteger roots plus ~10 — so the band is chosen where the direct arm is both more
    /// accurate and less work, and the reduction keeps everything else (at |m−1| > ¼ the series over δ would
    /// need up to ~58 terms, and there u−1 is large enough that the reduction loses nothing).</para></summary>
    private static CobolDec LnReduced(CobolDec m, CobolRounding mode)
    {
        if (Compare(m, One) == 0) return new CobolDec(0, 0);
        var delta = Sub(m, One, mode);                                 // EXACT in the band
        if (Compare(Magnitude(delta), Quarter) <= 0) return LnNearUnit(delta, mode);
        var u = Sqrt(Sqrt(Sqrt(m, mode), mode), mode);                 // u = m^(1/8)
        var z = Div(Sub(u, One, mode), Add(u, One, mode), mode);       // z = (u−1)/(u+1)
        return Mul(new CobolDec(16, 0), AtanhSeries(z, mode), mode);   // 8 · (2·atanh z)
    }

    /// <summary>ln(1 + δ) for |δ| ≤ ¼: 2·atanh(z), z = δ/(2+δ) — the same series, reached without cancelling m against 1.</summary>
    private static CobolDec LnNearUnit(CobolDec delta, CobolRounding mode) =>
        Mul(Two, AtanhSeries(Div(delta, Add(Two, delta, mode), mode), mode), mode);

    /// <summary>⛔ <c>1 − (1 + <paramref name="rate"/>) ** (−<paramref name="periods"/>)</c> FOR A POSITIVE RATE AND COUNT, AT THE RATE'S OWN RELATIVE
    /// PRECISION: ANNUITY's divisor (§2023:15.9.4 RV1b) where the function's value approximates its expression (native arithmetic, §2023:15.4.1).
    /// <para>From a rate of 1E-4 up, 1 + rate keeps thirty digits of the rate and the divisor is the expression as it is written. Below, it is
    /// 1 − e^(−y) with y = periods · ln(1 + rate) and 1 + rate is not formed: in 34 digits it is exactly 1 for every rate below 5E-34, and the
    /// divisor would be 0 whatever the count. Past y = 100 the power is below the 34th digit of 1 and the divisor is 1, asked of the
    /// magnitudes' orders before the product, and before the power, can leave the decimal128 range.</para></summary>
    internal static CobolDec AnnuityDivisor(CobolDec rate, CobolDec periods, CobolRounding mode)
    {
        // Below 1E-40 the first term of either series is its whole 34-digit value, and the square the series takes may be below the range.
        var negligible = new CobolDec(1, -40);
        CobolDec ln = Compare(rate, negligible) < 0 ? rate : Compare(rate, Quarter) <= 0 ? LnNearUnit(rate, mode) : Ln(Add(One, rate, mode), Ln10(mode), mode);
        if (Order(periods) + Order(ln) > 6) return One;
        CobolDec y = Mul(periods, ln, mode);
        if (Compare(y, new CobolDec(100, 0)) > 0) return One;
        if (Compare(y, negligible) < 0) return y;
        if (Compare(rate, new CobolDec(1, -4)) >= 0) return Sub(One, Pow(Add(One, rate, mode), Negate(periods), mode), mode);
        if (Compare(y, One) > 0) return Sub(One, Exponential(Negate(y), Ln10(mode), mode), mode);
        // 1 − e^(−y) = y − y²/2! + y³/3! − …, whose first term carries the whole of a small y.
        CobolDec term = y, sum = y;
        for (int i = 2; i < 200; i++)
        {
            term = Div(Mul(term, Negate(y), mode), new CobolDec(i, 0), mode);
            var next = Add(sum, term, mode);
            if (Compare(next, sum) == 0) break;                        // the term cannot move the 34th digit
            sum = next;
        }
        return sum;
    }

    /// <summary>atanh(z) = z + z³/3 + z⁵/5 + … — the odd-only form, so each term costs |z|² and the tail is
    /// cut when a term cannot move the accumulator's 34th digit. ONE series, both reductions.</summary>
    private static CobolDec AtanhSeries(CobolDec z, CobolRounding mode)
    {
        var z2 = Mul(z, z, mode);
        CobolDec term = z, sum = z;
        for (int n = 3; n < 200; n += 2)
        {
            term = Mul(term, z2, mode);
            if (term.Sig == 0) break;
            var next = Add(sum, Div(term, new CobolDec(n, 0), mode), mode);
            if (Compare(next, sum) == 0) { sum = next; break; }        // the term cannot move the 34th digit
            sum = next;
        }
        return sum;
    }

    /// <summary>e^<paramref name="x"/> in SDIDI form.
    /// <para>ARGUMENT REDUCTION. n = the nearest integer to x / ln 10, r = x − n·ln 10 with |r| ≤ ½·ln 10 ≈
    /// 1.1513; then e^x = 10^n · e^r, and multiplying by 10^n is EXACT on a decimal carrier — it is an exponent
    /// field adjustment, so the whole decimal128 exponent range is reached without a single rounding. The
    /// §2023:8.8.1.5.2 GR2 range verdict stays <see cref="Clamp"/>'s (one place); n is screened first only so the
    /// exponent arithmetic cannot itself overflow.</para>
    /// <para>THE SERIES. e^r = Σ rⁿ/n!, accumulated as term ← term·r/n — one multiplication and one division per
    /// term, ~35 terms at the band edge, cut when a term cannot move the accumulator's 34th digit. No
    /// squaring step, so no error amplification beyond the terms' own roundings.</para></summary>
    private static CobolDec Exponential(CobolDec x, CobolDec ln10, CobolRounding mode)
    {
        if (x.Sig == 0) return One;
        var q = Div(x, ln10, mode);
        // n = nearest integer to q. Beyond the decimal128 exponent range the result cannot exist; say so with
        // r2's OWN names before the exponent arithmetic below could wrap.
        if (Compare(q, new CobolDec(MaxAdjustedExp + 2, 0)) > 0)
            throw CobolSizeError.Overflow("standard-decimal intermediate exceeds the decimal128 range "
                + "(ISO §2023:8.8.1.5.2 GR2)");
        if (Compare(q, new CobolDec(MinExp - 36, 0)) < 0)
            throw CobolSizeError.Underflow("standard-decimal intermediate is below the decimal128 range "
                + "(ISO §2023:8.8.1.5.2 GR2)");
        int n = (int)ToRoundedIntegerValue(q);
        var r = Sub(x, Mul(new CobolDec(n, 0), ln10, mode), mode);
        CobolDec term = One, sum = One;
        for (int i = 1; i < 200; i++)
        {
            term = Div(Mul(term, r, mode), new CobolDec(i, 0), mode);
            if (term.Sig == 0) break;
            var next = Add(sum, term, mode);
            if (Compare(next, sum) == 0) { sum = next; break; }
            sum = next;
        }
        return Clamp(sum.Sig, sum.Exp + n, mode);      // × 10^n — exact on a decimal carrier
    }

    /// <summary>The nearest integer to an SDIDI value whose magnitude is known to fit <see cref="long"/> (the
    /// <see cref="Exponential"/> reduction's n, screened against the decimal128 exponent range by its caller).</summary>
    private static long ToRoundedIntegerValue(CobolDec v)
    {
        var half = v.Sig < 0 ? new CobolDec(-5, -1) : Half;
        // Truncation for the same reason the band test above uses it: choosing the reduction's integer n is not
        // a step in the development of the returned value (n is recovered EXACTLY afterwards, as 10^n).
        var t = Add(v, half, CobolRounding.Truncation);          // round-half-up via truncate(v ± ½)
        if (t.Exp >= 0)
        {
            Int128 r = t.Sig;
            for (int i = 0; i < t.Exp; i++) r *= 10;
            return (long)r;
        }
        var (qi, _, _) = DecUnscaled.DivRemPow10(t.Sig, -t.Exp);
        return (long)qi;
    }

    /// <summary>Whether the value is an INTEGER (a trailing-zero significand normalizes into the exponent
    /// first), with its magnitude in <paramref name="boundProbe"/>, its sign in <paramref name="negative"/>
    /// and its exact parity in <paramref name="even"/>.
    /// <para>⛔ <paramref name="boundProbe"/> IS A LOOP-BOUND PROBE, NEVER A VALUE. A magnitude past the long
    /// range CLAMPS to <see cref="long.MaxValue"/>, which answers "past the caller's 500 000 loop bound" and
    /// nothing else. The loop bound does not "reject it before the MAGNITUDE is used": it only ROUTES it, and an
    /// escape that raised the base to the clamped magnitude would treat it as though it were
    /// the written exponent. The escape carries the exponent OPERAND; the only consumer of
    /// this number is the `&gt; LoopBound` comparison and the square-and-multiply loop below it, where by
    /// construction it has not clamped.</para>
    /// <para>The SIGN and the exact PARITY ride their own flags, computed on the Int128 value — never
    /// re-derived from the clamped long, whose fixed parity (long.MaxValue is odd) gave (−1) ** 10²⁰ the wrong
    /// sign.</para></summary>
    private static bool TryIntegerValue(CobolDec v, out long boundProbe, out bool negative, out bool even)
    {
        var (sig, exp) = DecUnscaled.StripTrailingZeros(v.Sig, v.Exp, 0);   // normalize trailing zeros into the exponent
        negative = sig < 0;
        if (exp < 0) { boundProbe = 0; even = false; return false; }
        // |sig × 10^exp| is even iff any power of ten multiplies in (exp ≥ 1) or the significand is even.
        even = exp >= 1 || Int128.Abs(sig) % 2 == 0;
        // The magnitude sig × 10^exp, clamped where it leaves the long range (see the bound-probe note above).
        Int128 wide = Int128.Abs(sig);
        for (int i = 0; i < exp && wide <= long.MaxValue; i++) wide *= 10;
        boundProbe = wide > long.MaxValue ? long.MaxValue : (long)wide;
        return true;
    }

    /// <summary>Whether |value| = 1 (the Pow large-exponent parity shortcut).</summary>
    private static bool IsUnitMagnitude(CobolDec v)
    {
        var (sig, exp) = DecUnscaled.StripTrailingZeros(Int128.Abs(v.Sig), v.Exp, 0);
        return sig == 1 && exp == 0;
    }
}
