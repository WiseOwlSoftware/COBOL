// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Tables;

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>How a SET-family amount landed: the answer to §2023:14.9.39.4's single recurring question, "does
/// arithmetic-expression-n evaluate to an integer", plus the one extra answer a typed carrier has to be able to
/// give. It names no exception condition: the condition is the FORMAT's, never the amount's.</summary>
public enum SetAmountLanding
{
    /// <summary>The amount evaluates to an integer and that integer is in <c>whole</c>.</summary>
    Integer,

    /// <summary>The amount does not evaluate to an integer: a fraction survived, or the value is a NaN or an
    /// infinity, neither of which is an integer. This is the antecedent of GR2 a) 1. a, GR3, GR19 and GR29;
    /// each format names its own exception condition for it.</summary>
    NotAnInteger,

    /// <summary>The amount is an integer but is too large in magnitude for the widest integer carrier
    /// (<see cref="System.Int128"/>), so no exact integer value can be handed back. This is NOT GR19's /
    /// GR3's case: the amount evaluates to an integer and those rules' antecedents are FALSE. It is the
    /// format's RANGE rule, §2023:14.9.39.4 GR20 for a data pointer, GR2 a) 1. b / GR4 a) for an index, GR30 for a
    /// capacity, because no receiver in this implementation has a range that wide.</summary>
    BeyondCarrier,
}

/// <summary>
/// The one place the SET-family integrality rule is written (ISO §2023:14.9.39.4 GR2a.1 a · GR3 · GR19 · GR29).
///
/// <para><b>Why this type exists.</b> §2023:14.9.39.4 states the same test four times, once per amount-taking format,
/// with the same three consequents (the condition is set to exist · the SET is unsuccessful · the receiving
/// operand is unchanged) and only the exception-condition NAME differing. One test serves the three INDEX formats
/// (<see cref="CobolIndex"/>) and the data-pointer format (GR19, <see cref="CobolPtr"/>): a per-format copy with a
/// magnitude guard folded into it would make <c>SET P UP BY</c> an integral
/// 1.0E19 set EC-SIZE-ADDRESS, a condition whose antecedent is false, and abort the run unit on legal COBOL.
/// The test is therefore shared: the integrality decision lives here and is
/// carrier-neutral, and each format maps the outcome to its own condition next to its own range rule.</para>
///
/// <para><b>It raises nothing.</b> A raise needs the format's exception-condition name, and naming one here
/// would put the format's rule back inside the shared test: the very shape this type exists to avoid. Both entry points
/// are pure functions of their argument.</para>
///
/// <para><b>Outside SET.</b> §2023:14.9.41.4 GR14 asks the same integrality question of a START statement's WITH LENGTH
/// arithmetic-expression-1 ("does not evaluate to a positive nonzero integer …"), so <c>IO.StartKeyLength</c> lands
/// through here too and maps <see cref="SetAmountLanding.NotAnInteger"/> onto START's own '23' leg.
/// </para>
/// </summary>
public static class SetAmount
{
    /// <summary>The first <see cref="double"/> magnitude <see cref="Int128"/> cannot hold: 2^127
    /// (<c>Int128.MaxValue</c> is 2^127 − 1 and the nearest double to it is 2^127, while
    /// <c>Int128.MinValue</c> is exactly −2^127 and converts). A conversion outside this interval is undefined
    /// in C#, so the boundary is tested on the double before any cast: the same rule as the shared test.</summary>
    private static readonly double TwoPow127 = Math.ScaleB(1.0, 127);

    /// <summary>Land an amount that arrived as an exact scaled fixed-point value: <paramref name="scaled"/> is
    /// the value times 10^<paramref name="scale"/>, so the divisibility test is the integrality test and no
    /// fraction has been lost on the way in.
    /// <para>A negative <paramref name="scale"/> is a trailing-P amount (<c>PIC 9PP</c> stores 1 for the value
    /// 100), and its value is <paramref name="scaled"/> × 10^−<paramref name="scale"/>: "the symbol 'P' specifies
    /// the location of an assumed decimal point when that point is not within the number that appears in the data
    /// item" (ISO §2023:13.18.40.4 GR14). Handing back the stored digits would move <c>SET IX UP BY</c> such an item by 1,
    /// not 100, and feed the same wrong count to SET pointer UP BY, SET capacity and START … WITH LENGTH.
    /// That widening is the one way an exact amount can be an integer too large for the
    /// <see cref="Int128"/> carrier, so it is the one way this lane answers
    /// <see cref="SetAmountLanding.BeyondCarrier"/>: decided before the multiply by the shared
    /// <see cref="CobolNum.WideningFits"/>, so the product can never wrap.</para></summary>
    /// <param name="scaled">The amount, unscaled: the digits without the decimal point.</param>
    /// <param name="scale">The number of fraction digits of the amount; below zero for the positions of a trailing
    /// P.</param>
    /// <param name="whole">The amount as an integer; 0 when it is none, or is too large.</param>
    public static SetAmountLanding Land(Int128 scaled, int scale, out Int128 whole)
    {
        if (scale < 0)
        {
            whole = Int128.Zero;
            if (scaled == 0) return SetAmountLanding.Integer;   // 0 at every scale, even one past Pow10's table
            if (!CobolNum.WideningFits(scaled, -scale)) return SetAmountLanding.BeyondCarrier;
            whole = scaled * Pow10.AsWide(-scale);
            return SetAmountLanding.Integer;
        }
        if (scale == 0) { whole = scaled; return SetAmountLanding.Integer; }
        Int128 pow = Pow10.AsWide(scale);
        if (scaled % pow != 0) { whole = Int128.Zero; return SetAmountLanding.NotAnInteger; }
        whole = scaled / pow;
        return SetAmountLanding.Integer;
    }

    /// <summary>The standard-decimal lane: an amount that arrived as an SDIDI value (<see cref="CobolDec"/>, value =
    /// Sig × 10^Exp, every arithmetic expression under a standard arithmetic mode). The integrality test
    /// runs on the SDIDI's own exponent, so a fraction 1E-20 below an integer is still seen
    /// (§2002:14.8.35.3 GR16: "If arithmetic-expression-3 does not evaluate to an integer, the EC-SIZE-ADDRESS exception");
    /// landing it first at a fixed working scale would truncate that fraction away and overflow the carrier on
    /// <c>10 ** 40</c>, whose value is an integer past <see cref="Int128"/> and therefore the format's RANGE rule
    /// (<see cref="SetAmountLanding.BeyondCarrier"/>), never a size error.</summary>
    /// <param name="amount">The amount the SET statement evaluated.</param>
    /// <param name="whole">The amount as an integer; 0 when it is none, or is too large.</param>
    public static SetAmountLanding Land(CobolDec amount, out Int128 whole)
    {
        whole = Int128.Zero;
        if (amount.Sig == 0) return SetAmountLanding.Integer;
        if (amount.Exp >= 0)
        {
            if (!CobolNum.WideningFits(amount.Sig, amount.Exp)) return SetAmountLanding.BeyondCarrier;
            whole = amount.Exp == 0 ? amount.Sig : amount.Sig * Pow10.AsWide(amount.Exp);
            return SetAmountLanding.Integer;
        }
        // 10^39 exceeds every Int128 significand, so a nonzero Sig is never divisible by it.
        if (-amount.Exp > 38) return SetAmountLanding.NotAnInteger;
        Int128 pow = Pow10.AsWide(-amount.Exp);
        if (amount.Sig % pow != 0) return SetAmountLanding.NotAnInteger;
        whole = amount.Sig / pow;
        return SetAmountLanding.Integer;
    }

    /// <summary>The native-float lane: the integrality test runs on the <c>double</c> itself. An emitter-side
    /// <c>(long)(double)</c> narrowing truncates the fraction the test is looking for and wraps the magnitude
    /// the range rule rejects, so the double travels intact to here.</summary>
    /// <param name="amount">The amount the SET statement evaluated.</param>
    /// <param name="whole">The amount as an integer; 0 when it is none, or is too large.</param>
    public static SetAmountLanding Land(double amount, out Int128 whole)
    {
        whole = Int128.Zero;
        // A NaN and an infinity do not evaluate to an integer, so they take the integrality leg: the outcome
        // the four rules state ("unsuccessful … the receiving operand is unchanged"), never a conversion.
        if (!double.IsFinite(amount) || amount != Math.Truncate(amount)) return SetAmountLanding.NotAnInteger;
        if (amount < -TwoPow127 || amount >= TwoPow127) return SetAmountLanding.BeyondCarrier;
        whole = (Int128)amount;
        return SetAmountLanding.Integer;
    }

    // No local power-of-ten loop: `Pow10` (Values/Numeric/Pow10.cs) is the one power-of-ten source for the
    // runtime.
}
