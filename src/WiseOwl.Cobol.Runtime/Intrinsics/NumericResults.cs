// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Intrinsics;

/// <summary>
/// The returned VALUE of a numeric FUNCTION, one rule for every carrier (ISO §2023:15.4): whether the function has a value at all, whether the
/// value is in the range of the intermediate it is formed in, the exact carrier's checked steps, and the landing of a binary64 value on a
/// fixed-point receiver.
/// </summary>
/// <remarks>
/// <para>The one check of a returned VALUE (<see cref="NoReturnedValue"/>): an argument that no argument rule refuses, for which the function's returned-value rule gives
/// no value. §2023:15.3 AR14: "If the evaluation of an argument results in an incorrect value for that argument or for the returned value
/// according to the rules specified in the function definition" the EC-ARGUMENT-FUNCTION exception condition is set to exist.</para>
/// <para>Only an infinity or a NaN is such an argument here; every finite argument of these functions has a value:</para>
/// <list type="bullet">
/// <item>SIN and COS of an infinity: the value approximates a sine or a cosine and lies in −1 to +1 (§2023:15.82.4 RV1, §2023:15.20.4 RV1),
/// and there is none; TAN of an infinity the same (§2023:15.89.4 RV1). ATAN of an infinity has its limit, half of pi.</item>
/// <item>INTEGER of an infinity: no integer is "the greatest integer less than or equal to the value of argument-1" (§2023:15.44.4 RV1).
/// INTEGER-PART, FRACTION-PART and REM name FUNCTION INTEGER in their equivalent expressions (§2023:15.49.4, §2023:15.42.4,
/// §2023:15.77.4), REM of the quotient of its arguments.</item>
/// <item>All of these, ATAN, ABS and SIGN of a NaN: it has no sine and no greatest integer below it, and none of the cases by which ABS and
/// SIGN choose their expression (zero, positive, negative) holds for it (§2023:15.7.4 RV1, §2023:15.81.4 RV1).</item>
/// </list>
/// <para>A function whose rule does give a value returns it: SQRT, LOG, LOG10, EXP and EXP10 of an infinity, and an equivalent expression
/// that is an operation over an infinity or a NaN (SUM, MEAN, RANGE, EXP ...).</para>
/// <para>The words on the returned value are COBOL-2023's. The earlier texts set the condition for "an incorrect value for that argument"
/// alone (§2014:15.3 AR13, §2002:15.2 AR13), and no argument rule is broken here, so below 2023 the function returns the infinity or the
/// NaN its operations give (<c>ArgumentExceptions.ReturnedValueError</c>). From 2023 the unchecked result is the 0
/// of every other argument in error (docs/conformance DOC-A.1-90).</para>
/// </remarks>
[GeneratedCodeCallable]
public static class NumericResults
{
    // ── The value of a function ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Does the edition refuse a reference whose returned-value rule gives no value? The condition is then set to exist (it is fatal
    /// when checked), and the caller returns 0.</summary>
    /// <param name="none">Has the function no value for its argument?</param>
    /// <param name="function">The function the program names.</param>
    /// <param name="rule">Its returned-value rule.</param>
    internal static bool NoReturnedValue(bool none, string function, string rule) =>
        none && RunUnit.Current.Exceptions.Arguments.ReturnedValueError($"FUNCTION {function} has no value for its argument, an infinity or a NaN (ISO {rule})");

    /// <summary>The binary64 result, or 0 where it is no number and <paramref name="rule"/> asks for one.</summary>
    internal static double Returned(double result, string function, string rule) =>
        NoReturnedValue(!double.IsFinite(result), function, rule) ? 0 : result;

    /// <inheritdoc cref="Returned(double, string, string)"/>
    internal static CobolExact Returned(CobolExact result, string function, string rule) =>
        NoReturnedValue(result.IsNaN, function, rule) ? CobolExact.From(0, 0) : result;

    /// <summary>
    /// The EC-ARGUMENT-FUNCTION screen of a float-family result.
    /// <para>
    /// This is the one raise site: the renderer applies it to a domain row's result
    /// before any landing (<c>IntrinsicRenderer.DomainScreenedResult</c>), and no landing screens anything.
    /// Without it <c>COMPUTE R = FUNCTION ACOS(2)</c> would land the NaN as 0 while the receiver-less
    /// <c>IF FUNCTION ACOS(2) = 0</c> would propagate a raw NaN and compare FALSE. Two things
    /// would be wrong with that: a function's returned value must not depend on the shape of its receiver (§2023:15.4 puts
    /// it in a temporary of the function's own characteristics), and with EC-ARGUMENT-FUNCTION checking enabled
    /// §2023:14.6.13.1 requires the condition to be raised, which cannot happen if nothing looks at the value. With
    /// checking disabled the result is the default 0 (§2023:15.3: "the implementor defines the result of the function
    /// reference").
    /// </para>
    /// <para>The domain
    /// violation itself is still caught at the FUNCTION body where the body can name its own rule (see
    /// <c>FUNCTION LOG</c>, §2023:15.55.3 AR2); this is the catch-all for the families whose out-of-domain result
    /// is simply NaN: ACOS/ASIN of |x|&gt;1 (§2023:15.8.3/§2023:15.10.3), SQRT of a negative (§2023:15.84.3).</para>
    /// <para>±∞ is not screened here, nor by a landing: it is not a domain
    /// error. A finite argument whose result leaves binary64 is checked by the body (<see cref="InBinary64Range"/>).</para>
    /// <para>Only a domain row's result passes here (<c>IntrinsicRenderer.DomainScreenedResult</c>). A NaN
    /// result means "argument outside the domain" only for a function whose catalog row carries a §15.x.3 value domain
    /// (ACOS, ASIN, SQRT, LOG, LOG10, ANNUITY, PRESENT-VALUE): its screen (<see cref="NumericArguments.DomainScaled"/> and its carrier twins)
    /// raises and returns NaN, and a NaN argument is outside every domain, since it satisfies no bound the rules state
    /// (§2023:15.3 AR14). Every other row's NaN result is a NaN argument carried through (MAX, EXP of a NaN float item; ABS and SIN of one below COBOL-2023, whose own check is <see cref="NoReturnedValue"/>),
    /// a value whose reference is §2023:14.6.13.2 GR3's EC-DATA-NOT-FINITE and which transfers unchanged with that checking
    /// off (DOC-A.1-70). Screening it here would name the wrong condition and replace the value by 0.</para>
    /// </summary>
    /// <param name="d">The value the function returned.</param>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double RealResult(double d) => double.IsNaN(d)
        ? RunUnit.Current.Exceptions.Arguments.ArgumentError("floating-point intrinsic argument out of domain (NaN result)")
        : d;

    // ── The range of the returned value ────────────────────────────────────────────────────────
    // A result past binary64 is the size error condition, never ±Infinity or a flushed zero. Under native
    // arithmetic "the characteristics and representation of the returned value are defined by the implementor"
    // (§2023:15.4.1), and Wise Owl COBOL's determination is that this family's returned value is a binary64 (docs/conformance
    // DOC-A.1-92), so binary64's range is the range of the native intermediate the value is formed in. §2023:14.7.5
    // case 5 makes a value outside that range the size error condition when "the implementor defines that the
    // range of values allowed for the intermediate data item is to be checked", which Wise Owl COBOL defines
    // (DOC-A.1-179), and the no-phrase rule 3 names the condition: "farther from zero or nearer to zero than is
    // allowed for the intermediate data item", EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW. An exact native value past
    // its published range answers the same way (CobolBig), and
    // the standard modes do past decimal128 (§2023:8.8.1.5.2 GR2, CobolDec). Without the check EXP(1000) would
    // print "Infinity" and EXP(−1000) would store 0 with NOT ON SIZE ERROR taken. "Nearer to zero than allowed" is a
    // nonzero value that rounds to zero: a subnormal is a binary64 value (IEC 60559 gradual underflow), not an
    // underflow. A non-finite argument is not an arithmetic operation leaving the range (a COMP-2 already holding
    // ±Infinity or NaN keeps its DOC-A.1-70 disposition) so only a finite argument's result is checked.
    // The check itself is CobolFloat.InBinary64Range: the same one the checked native binary64 operators use,
    // so FUNCTION EXP(1000) and `C * C` over COMP-2 answer one range question one way.

    /// <summary>A float-family returned value range-checked by the one binary64 intermediate check
    /// (<see cref="CobolFloat.InBinary64Range"/>), named for the function.</summary>
    internal static double InBinary64Range(double r, bool nonzero, string function) =>
        CobolFloat.InBinary64Range(r, nonzero, $"FUNCTION {function}", SizeChecks.Range);

    /// <summary>An exact returned value narrowed to the family's binary64, range-checked against its own value
    /// (<see cref="InBinary64Range"/>): the one narrowing of an SDIDI-evaluated body. A value the body evaluated in binary64
    /// (<see cref="CobolExact.TryBinary64"/>) is that binary64, already range-checked by its float body.</summary>
    internal static double NarrowResult(CobolExact v, string function) =>
        v.TryBinary64(out double binary64) ? binary64 : InBinary64Range(v.ToDouble(), v.Sign != 0, function);

    // ── The exact carrier's checked steps ──────────────────────────────────────────────────────────────────────────────

    /// <summary>
    /// The exact carrier's escape boundary, written once, for the whole exact
    /// family.
    /// </summary>
    /// <remarks>
    /// MEDIAN and MIDRANGE return at scale common+1 so that their halving is exact (odd: ×10; even/midrange: ×5).
    /// That spends a decimal digit of <see cref="Int128"/> headroom that MAX / MIN / SUM / RANGE do not spend, so these
    /// two reach the carrier's limit at one fifth the magnitude their siblings survive. A wrapped value is never a
    /// conforming answer: §2023:15.4.1 asks at worst for "an implementor-defined approximation", and a wrapped one
    /// approximates nothing. <see cref="CobolSizeError"/> is the runtime's own carrier for that condition and lands on the
    /// statement's ON SIZE ERROR arm through the existing <c>ArithmeticEmitter</c> handler, leaving the receiver
    /// unchanged (§2023:14.7.5 rule 1 under the SIZE ERROR phrase).
    /// <para>The governing clause is <b>§2023:14.7.5 rule 5</b>: "if native arithmetic is in effect and the
    /// implementor defines that the range of values allowed for the intermediate data item is to be checked, when
    /// an arithmetic operation on the intermediate data item would cause the new value to be outside of the
    /// allowed range". §2023:8.8.1.3 makes native arithmetic implementor-defined, Wise Owl COBOL defines the intermediate
    /// as a scaled Int128 (DOC-A.1-123) and declares its range checked (DOC-A.1-179), and r5 then makes each step past it
    /// the size error condition exactly. §2023:8.8.1.2 GR7 is not the clause for it: it exempts arithmetic expressions
    /// from the composite-of-operands limit.</para>
    /// <para>Left-to-right accumulation is normative (§2023:8.8.1.2 GR3), so a partial sum that escapes the carrier
    /// is an r5 size error even when later terms would bring the total back inside: the modular cancellation the
    /// unchecked <c>s += x</c> would deliver for such a list is never the standard's answer, it is
    /// two's complement's.</para>
    /// <para>The policy covers every exact-carrier step of every exact function, not MEDIAN and MIDRANGE only, so the
    /// primitives are named for the operation they guard and every arithmetic step on the
    /// exact carrier goes through one of them or an inline <c>checked</c> block.
    /// <c>ExactCarrierBoundaryDriftTests</c> holds that closed by reflection over the whole entry-point set, so a
    /// new exact function is guarded or explicitly exempted before it can ship.</para>
    /// <para>This is per-site <c>checked</c> and not
    /// <c>&lt;CheckForOverflowUnderflow&gt;</c> on the project: the runtime's binary-field stores and truncation
    /// paths wrap modularly on purpose (§2023:13.18.40, §2023:14.9.25.4 GR6), and a project-wide switch would turn every one
    /// of those conforming wraps into an exception.</para>
    /// </remarks>
    internal static Int128 SizeEscape(string fn) => throw SizeEscapeError(fn);

    /// <summary>The §2023:14.7.5 rule 5 condition itself, for the bodies whose carrier is not <see cref="Int128"/>
    /// (the unsigned-wide <see cref="NumericFunctions.IntegerPartU"/>): the one message and EC name (see <see cref="SizeEscape"/>).</summary>
    internal static CobolSizeError SizeEscapeError(string fn) =>
        CobolSizeError.Overflow($"FUNCTION {fn}: an arithmetic operation took the intermediate outside the Int128 carrier's range "
            + "(ISO §2023:14.7.5 GR5)");

    /// <summary>The sum of two aligned unscaled operands at the exact carrier's boundary
    /// (see <see cref="SizeEscape"/>).</summary>
    internal static Int128 ExactAdd(Int128 a, Int128 b, string fn)
    {
        try { return checked(a + b); }
        catch (OverflowException) { return SizeEscape(fn); }
    }

    /// <summary>The difference of two aligned unscaled operands at the exact carrier's boundary
    /// (see <see cref="SizeEscape"/>).</summary>
    internal static Int128 ExactSub(Int128 a, Int128 b, string fn)
    {
        try { return checked(a - b); }
        catch (OverflowException) { return SizeEscape(fn); }
    }

    /// <summary>The product of two unscaled operands at the exact carrier's boundary: the ×10 / ×5 that makes
    /// MEDIAN's and MIDRANGE's halving exact (see <see cref="SizeEscape"/>).</summary>
    internal static Int128 ExactMul(Int128 a, Int128 b, string fn)
    {
        try { return checked(a * b); }
        catch (OverflowException) { return SizeEscape(fn); }
    }
}
