// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ANNUITY and PRESENT-VALUE (ISO §2023:15.9, §2023:15.74): the functions of an interest rate. The bodies of one function stand together, one per
/// carrier, named as <see cref="NumericFunctions"/> names them; the domain of a rate and of a count of periods is raised at one site for every carrier.
/// </summary>
[GeneratedCodeCallable]
public static class FinancialFunctions
{
    // ── ANNUITY (ISO §2023:15.9) ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The ONE §2023:15.9.3 AR2/r3 raise site (both carriers funnel here — the one-site-per-rule
    /// discipline): a negative rate or a non-positive period count is an incorrect argument VALUE, so
    /// EC-ARGUMENT-FUNCTION per §2023:15.3 (documented default 0). Without these guards,
    /// ANNUITY(-0.5 3) would return +0.0714 silently (the same file's Log/Log10 carry theirs).</summary>
    internal static long AnnuityDomain(double rate, double periods) =>
        rate < 0
            ? Exceptions.ExceptionState.ArgumentError($"ANNUITY argument-1 {rate} is not greater than or equal to zero ({Exceptions.ExceptionState.EditionRule("§1989:A.2.6.3 AR2", "§2023:15.9.3 AR2")})")
            : Exceptions.ExceptionState.ArgumentError($"ANNUITY argument-2 {periods} is not a positive integer ({Exceptions.ExceptionState.EditionRule("§1989:A.2.6.3 AR3", "§2023:15.9.3 AR3")})");

    /// <summary>ANNUITY (§2023:15.9.4): rate 0 ⇒ <c>1 / periods</c> (rule 1); else
    /// <c>rate / (1 − (1 + rate)^(−periods))</c> (rule 2). Domain: §2023:15.9.3 AR2 (rate ≥ 0) and r3
    /// (periods a positive integer — integrality is the §2023:15.3 type-6 position intake's, <c>IntrinsicRenderer.RawArg</c>;
    /// positivity is checked here; the magnitude is unconstrained, so a count past <c>long</c> reaches this body as a
    /// binary64 and the SDIDI twin <see cref="AnnuityDec"/> takes it as the SDIDI integer itself).</summary>
    /// <remarks>⛔ THE DENOMINATOR IS −expm1(−periods · ln(1 + rate)), NEVER 1 − Math.Pow(1 + rate, −periods).
    /// The two are the same number, but the second forms 1 + rate in binary64 FIRST, which is
    /// exactly 1.0 for every rate below 2^−53: ANNUITY(1E−17, 12) divided by 0 and stored 0 where the value is
    /// 1/12 + 13/24·rate. <see cref="NumericFunctions.LogOnePlus"/> and <see cref="ExpMinusOne"/> carry the rate at its own relative
    /// precision, so the result is the ordinary §2023:15.4.1 approximation for every legal rate.</remarks>
    [GeneratedCodeCallable]
    public static double Annuity(double rate, double periods) =>
        periods <= 0 || !double.IsFinite(periods) ? AnnuityDomain(rate, periods)          // r2 (rate ≥ 0) is the screen's
        : rate == 0 ? 1d / periods : rate / -ExpMinusOne(-periods * NumericFunctions.LogOnePlus(rate));

    /// <summary>§2023:15.9 ANNUITY of exact arguments: the value of the expression, formed in the decimal intermediate
    /// (<see cref="AnnuityExact"/>, which screens the domain), rounded once to the family's binary64. <c>ANNUITY (0.1 1)</c> is
    /// 0.1 / (1 − 1 / 1.1) = 1.1 and a truncating store of it into <c>9.9</c> shows 1.1, where the binary64 of each step gave the value below.</summary>
    [GeneratedCodeCallable]
    public static double Annuity(CobolRounding mode, CobolExact rate, CobolDec periods) =>
        NumericResults.NarrowResult(AnnuityExact(mode, rate, periods), "ANNUITY");

    /// <summary>e^y − 1 for a y that carries binary64's RELATIVE precision (Kahan's formulation: u = e^y rounds, and
    /// (u − 1)·y / ln u cancels that rounding) — the <see cref="NumericFunctions.LogOnePlus"/> twin.</summary>
    private static double ExpMinusOne(double y)
    {
        double u = Math.Exp(y);
        if (u == 1) return y;
        double um1 = u - 1;
        return um1 == -1 || double.IsPositiveInfinity(u) ? um1 : um1 * y / Math.Log(u);
    }

    /// <summary>§2023:15.9 ANNUITY — rate = 0 → 1/periods; else rate / (1 − (1 + rate)^(−periods)) (§2023:15.9.4 RV1a/r1b).
    /// Domain per §2023:15.9.3 AR2/r3, through the SAME raise site as the double carrier (one site per rule).
    /// <para>⛔ <paramref name="periods"/> IS A <see cref="CobolDec"/> HOLDING AN INTEGER — the SDIDI integer the §2023:15.3
    /// type-6 position intake already produced (<see cref="NumericArguments.IntegerArgUnboundedDec"/>), never narrowed to a native
    /// carrier. Argument-2 is a TOTAL integer argument: §2023:15.9.3 AR3 constrains it to "a positive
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
        if (rate.Sig < 0 || rate.IsNaN || periods.Sig <= 0 || periods.IsNonFinite)
            return CobolDec.From(AnnuityDomain(rate.ToDouble(), periods.ToDouble()), 0);
        CobolDec one = CobolDec.From(1, 0);
        if (rate.IsZero) return ar.Div(one, periods);
        CobolDec pow = ar.Pow(ar.Add(one, rate), CobolDec.Negate(periods));
        return ar.Div(rate, ar.Sub(one, pow));
    }

    /// <summary>⛔ ANNUITY (§2023:15.9.4) WITH A RATE THAT MAY BE A NESTED SELECTION OF A FLOAT ITEM (docs/CONFORMANCE.md DOC-A.1-92b).
    /// Argument-1 is a number, so a nested <c>MAX (F M2)</c> returns F's binary64 content when F is the greatest, a run-time fact
    /// (<see cref="CobolExact.TryBinary64"/>): the value is then <c>ANNUITY (F n)</c>'s binary64 (<see cref="Annuity(double, double)"/>, the
    /// domain screen §2023:15.9.3 AR2/r3 through the same raise site as <see cref="AnnuityDec"/>), an approximation
    /// (<see cref="CobolExact.FromApproximation"/>: the floating-math family's value). Otherwise the 34-digit decimal evaluation, which takes
    /// <paramref name="periods"/> as the unbounded SDIDI integer the §2023:15.3 type-6 position intake left.
    /// <para>⛔ NATIVE ARITHMETIC APPROXIMATES THE EXPRESSION'S VALUE (§2023:15.4.1); standard-decimal arithmetic equals the expression as its
    /// intermediates evaluate it, which is <see cref="AnnuityDec"/>. The two part where an intermediate loses the value: 1 + 1.0E-38 is 1 in 34 digits,
    /// a zero divisor there, and 1.05 ** 1000000 is past decimal128, a size error there. The native divisor forms neither
    /// (<see cref="DecPower.AnnuityDivisor"/>).</para></summary>
    [GeneratedCodeCallable]
    public static CobolExact AnnuityExact(CobolRounding mode, CobolExact rate, CobolDec periods)
    {
        if (!rate.TryBinary64(out double binaryRate))
        {
            CobolDec r = rate.Image;
            return CobolExact.FromDec(r.Sig <= 0 || periods.Sig <= 0 || periods.IsNonFinite
                ? AnnuityDec(DecArithmetic.Sdidi(mode), r, periods)      // the domain raise, and rule 1a's 1 / periods
                : CobolDec.Div(r, DecPower.AnnuityDivisor(r, periods, mode), mode));
        }
        double n = periods.ToDouble();
        return binaryRate < 0 || periods.Sig <= 0 || periods.IsNonFinite
            ? CobolExact.From(AnnuityDomain(binaryRate, n), 0)
            : CobolExact.FromApproximation(Annuity(binaryRate, n));
    }

    // ── PRESENT-VALUE (ISO §2023:15.74) ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The ONE §2023:15.74.3 AR2 raise site (both carriers).</summary>
    internal static long PresentValueDomain(double rate) =>
        Exceptions.ExceptionState.ArgumentError($"PRESENT-VALUE argument-1 {rate} is not greater than -1 ({Exceptions.ExceptionState.EditionRule("§1989:A.2.34.3 AR2", "§2023:15.74.3 AR2")})");

    /// <summary>PRESENT-VALUE (§2023:15.74.4): <c>Σ amountᵢ / (1 + rate)^i</c>, i = 1..n, over the DISCOUNT BASE
    /// <c>1 + rate</c> — which the caller forms on the rate's exact carrier (<see cref="PresentValueBase(CobolDec?)"/>)
    /// or its binary64 (<see cref="PresentValueBase(double)"/>). Domain: §2023:15.74.3 AR2 (rate &gt; −1) — a rate at or
    /// below −1 zeroes or inverts the base and the sum is undefined.</summary>
    /// <remarks>⛔ THE BODY TAKES THE BASE, NOT THE RATE. <c>1 + rate</c> cancels exactly where a
    /// rate is legal and close to its bound: the binary64 of −0.99999999999999999999 is −1.0, so a body forming the
    /// base from a NARROWED rate divided by 0 and answered ±∞ (then EC-ARGUMENT-FUNCTION) for a rate §2023:15.74.3 AR2
    /// admits, where the base is 10^−20 and the value 100 · 10^20. Formed on the exact carrier and only then
    /// narrowed, the base keeps binary64's RELATIVE error, which is the §2023:15.4.1 native approximation.</remarks>
    [GeneratedCodeCallable]
    public static double PresentValue(double discountBase, params ReadOnlySpan<double> amounts)
    {
        IntrinsicArguments.RequireArguments(amounts.Length, "PRESENT-VALUE");
        // §2023:15.74.3 AR2 (rate > −1) is the argument-domain screen's (DomainScaled / DomainDecAdmitted):
        // a legal rate just above −1 converts to −1.0, and a test here would raise on it.
        double pv = 0;
        for (int i = 0; i < amounts.Length; i++) pv += amounts[i] / Math.Pow(discountBase, i + 1);
        // The binary64 sum's range (ListInRange); a zero-crossing sum is not known nonzero.
        return double.IsFinite(discountBase) ? StatisticalFunctions.ListInRange(pv, amounts, nonzero: false, "PRESENT-VALUE") : pv;
    }

    /// <summary>§2023:15.74 PRESENT-VALUE of an all-exact argument list: §2023:15.74.4's Σ amountᵢ / (1 + rate)^i on the exact values
    /// (<see cref="PresentValueExact"/>), then narrowed. §2023:15.74.3 AR2 is decided where every native evaluation of this function
    /// on exact arguments decides it — <see cref="PresentValueExact"/>'s exact test of the discount base, through the ONE
    /// <see cref="PresentValueDomain"/> raise site, whose §2023:15.3 default 0 comes back unchanged — so a leading
    /// table(ALL) rate needs no nullable element inside the enumerated <c>CobolExact[]</c>.</summary>
    [GeneratedCodeCallable]
    public static double PresentValue(CobolRounding mode, CobolExact rate, params ReadOnlySpan<CobolExact> amounts)
    {
        IntrinsicArguments.RequireArguments(amounts.Length, "PRESENT-VALUE");
        return NumericResults.NarrowResult(PresentValueExact(mode, rate, amounts), "PRESENT-VALUE");
    }

    /// <summary>PRESENT-VALUE's discount base <c>1 + argument-1</c> formed on the rate's EXACT carrier (an SDIDI, or
    /// a scaled operand lifted exactly by <c>CobolDec.From</c>) and only then narrowed.
    /// <c>null</c> = rejected by the ONE screen (<see cref="NumericArguments.DomainDecAdmitted"/>) — the carrier's NaN.</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double PresentValueBase(CobolDec? rate) =>
        rate is not { } r ? double.NaN : CobolDec.Add(NumericArguments.OneDec, r, CobolRounding.NearestEven).ToDouble();

    /// <summary>The discount base of a FLOATING rate: the operand IS its binary64, so <c>1 + rate</c> is its own
    /// value (exact by Sterbenz's lemma for every rate in [−1, −½], where the cancellation lives).</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double PresentValueBase(double rate) => 1 + rate;

    /// <summary>§2023:15.74 PRESENT-VALUE under STANDARD-DECIMAL — Σ argument-2ₖ / (1 + argument-1)^k, k = 1…n (§2023:15.74.4 RV1), each term
    /// on the SDIDI; the native value is <see cref="PresentValueExact"/>'s.
    /// Domain per §2023:15.74.3 AR2 (rate &gt; −1), through the same raise site as the double carrier.</summary>
    [GeneratedCodeCallable]
    public static CobolDec PresentValueDec(DecArithmetic ar, CobolDec rate, params ReadOnlySpan<CobolDec> amounts)
    {
        IntrinsicArguments.RequireArguments(amounts.Length, "PRESENT-VALUE");
        if (CobolDec.Compare(rate, CobolDec.From(-1, 0)) <= 0)
            return CobolDec.From(PresentValueDomain(rate.ToDouble()), 0);
        CobolDec baseFactor = ar.Add(CobolDec.From(1, 0), rate);
        CobolDec acc = CobolDec.From(0, 0);
        for (int k = 0; k < amounts.Length; k++)
            acc = ar.Add(acc, ar.Div(amounts[k], ar.Pow(baseFactor, CobolDec.From(k + 1, 0))));
        return acc;
    }

    /// <summary>⛔ PRESENT-VALUE (§2023:15.74.4 RV1) OF THE EXACT ARGUMENTS, DIVIDED ONCE: <c>Σ aₖ / (1 + rate)^k</c>, k = 1…n,
    /// with the discount base written as the reduced fraction <c>1 + rate = p / q</c> and the amounts aligned to their common scale t
    /// as integers Aₖ, is <c>Σ Aₖ·q^k·p^(n−k) / (10^t·p^n)</c>: one numerator (Horner, <c>Nₖ = Nₖ₋₁·p + Aₖ·q^k</c>) and one
    /// denominator on the wide form, rounded once. §2023:15.74.3 AR2 (rate &gt; −1, so p &gt; 0) is screened on the exact rate through the ONE
    /// raise site (<see cref="PresentValueDomain"/>). The 34-digit term quotients of <see cref="PresentValueDec"/> answered
    /// PRESENT-VALUE (0, P, 1 − P) = 0 for 1 and PRESENT-VALUE (3, 10^33 + 1, −4·10^33) = 0.3 for 0.25. A discount whose powers leave
    /// the wide form (many periods at a rate of many places) takes the same identity on the arbitrary-precision form (<see cref="PresentValueBig"/>).
    /// <para>⛔ A BINARY64 RATE OR AMOUNT (<see cref="StatisticalFunctions.TryBinary64Args"/>; docs/CONFORMANCE.md DOC-A.1-92b) takes the binary64 body
    /// <c>PRESENT-VALUE (F M)</c> takes, over the discount base <c>1 + rate</c> formed on the rate's own carrier and then narrowed:
    /// the base is this exact <c>1 + rate</c> or, for a binary64 rate, the binary64 sum.</para></summary>
    [GeneratedCodeCallable]
    public static CobolExact PresentValueExact(CobolRounding mode, CobolExact rate, params ReadOnlySpan<CobolExact> amounts)
    {
        IntrinsicArguments.RequireArguments(amounts.Length, "PRESENT-VALUE");
        CobolExact discount = CobolExact.Add(CobolExact.From(1, 0), rate);   // 1 + rate, exact
        if (discount.Sign <= 0) return CobolExact.From(PresentValueDomain(rate.Image.ToDouble()), 0);   // §2023:15.74.3 AR2
        if (StatisticalFunctions.TryBinary64Args([rate, .. amounts], out double[] doubles, out bool floatContent)) return StatisticalFunctions.Binary64Result(PresentValue(discount.AsBinary64(), doubles.AsSpan(1)), floatContent, floatFamily: true);
        return CobolExact.FromDec(TryPresentValue(rate, amounts, mode, out CobolDec value) ? value : PresentValueBig(discount, amounts, mode));
    }

    /// <summary>The identity of <see cref="PresentValueExact"/> where a step leaves the wide form (many periods at a rate of many
    /// places): <c>Σ aₖ·d^(n−k) / d^n</c> for the discount base d = 1 + rate, the numerator by Horner's rule
    /// (<c>Nₖ = Nₖ₋₁·d + aₖ</c>), formed by <see cref="CobolExact"/>'s operations (the arbitrary-precision form past the wide one)
    /// and divided once.</summary>
    private static CobolDec PresentValueBig(CobolExact discount, ReadOnlySpan<CobolExact> amounts, CobolRounding mode)
    {
        discount = discount.Working();
        CobolExact numerator = CobolExact.From(0, 0).Working();
        foreach (CobolExact amount in amounts) numerator = CobolExact.Add(CobolExact.Mul(numerator, discount), amount.Working());
        return CobolExact.Quotient(numerator, CobolExact.Pow(discount, amounts.Length), mode, jam: false);
    }

    private static bool TryPresentValue(CobolExact rate, ReadOnlySpan<CobolExact> amounts, CobolRounding mode, out CobolDec value)
    {
        value = default;
        int a = Math.Max(0, rate.Scale);
        if (a > CobolWide.MaxDigits - 1 || !rate.TryAt(a, out CobolWide r)) return false;
        CobolWide q = CobolWide.PowerOfTen(a);
        if (!CobolWide.TryAdd(q, r, out CobolWide p)) return false;
        CobolWide common = CobolWide.Gcd(p, q);
        p = CobolWide.DivRem(p, common, out _);
        q = CobolWide.DivRem(q, common, out _);
        if (!CobolExact.TryAlign(amounts, out CobolWide[] v, out int t)) return false;
        CobolWide numerator = default, qPower = CobolWide.From(1);
        foreach (CobolWide amount in v)
        {
            if (!CobolWide.TryMul(qPower, q, out qPower)
                || !CobolWide.TryMul(numerator, p, out CobolWide carried)
                || !CobolWide.TryMul(amount, qPower, out CobolWide term)
                || !CobolWide.TryAdd(carried, term, out numerator)) return false;
        }
        if (!CobolWide.TryPow(p, amounts.Length, out CobolWide denominator)) return false;
        value = numerator.QuotientDec(t, denominator, 0, mode, jam: false);
        return true;
    }
}
