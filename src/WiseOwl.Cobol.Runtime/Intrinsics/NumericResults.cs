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
    /// The EC-ARGUMENT-FUNCTION screen for a float-family result that is not quantized: the receiver-less and
    /// float-receiver arms of <c>IntrinsicRenderer.RenderFloat</c>, which keep the value in binary64.
    /// <para>
    /// This is the raise site for those arms and for the quantized ones: the renderer applies it to a domain row's result
    /// before any landing (<c>IntrinsicRenderer.DomainScreenedResult</c>), and <see cref="FromDouble"/> screens nothing.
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
    /// <para>±∞ is not screened here, and <see cref="FromDouble"/> does not screen it either: it is not a domain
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

    /// <summary>
    /// The one quantization of a binary64 returned value into a fixed-point resultant (every floating-point intrinsic
    /// result that lands there funnels through here). <paramref name="scale"/> and <paramref name="mode"/> are the landing the
    /// emitter chose, together, at <c>ReceiverContext.FloatLanding</c>: the resultant identifier's scale and the
    /// statement's ROUNDED mode for a final transfer. A nested intermediate, a floating-point receiver and a reference
    /// with no receiver keep the binary64 and do not come here.
    /// <para>It does not round nearest-away-from-zero unconditionally, though rounding would be the
    /// better approximation (truncation turns a double artifact such as 2.9999999999999996 into 2.999999999).
    /// §2023:15.4.1's last paragraph does leave the returned value to the implementor; the
    /// rounding of the transfer into a resultant identifier is not left to the implementor: §2023:14.7.4.1 puts it
    /// "relative to the size provided for the resultant identifier" and §2023:14.7.4.3 GR2 makes a no-phrase store
    /// TRUNCATION. Preferring the better approximation here would mean `MOVE FUNCTION LOG10(1000) TO R` and
    /// `COMPUTE R = FUNCTION LOG10(1000)` disagree about one returned value, which §2023:15.4.1's identity sentence
    /// forbids; when the two readings collide, the identity outranks the approximation, and a program that wants
    /// the rounded landing writes ROUNDED, which on this family has an effect.</para>
    /// <para>A NaN lands as zero (DOC-A.1-70). ±∞ has no decimal: the checked form raises the size error and the unchecked
    /// form lands zero. An argument-domain violation is screened before this, by <see cref="RealResult"/> or at the
    /// FUNCTION body (the domain-edge −∞ of LOG(0)/LOG10(0), §2023:15.55.3/§2023:15.56.3).</para>
    /// <para>
    /// <b><paramref name="scale"/> is not free: it must be the receiver's own scale (<c>ReceiverContext.FloatLanding</c>).</b>
    /// Landing at the receiver's scale keeps a value that fits the receiver inside the
    /// <see cref="Int128"/> carrier, so the checked landing's raise past the carrier is exactly "does
    /// not fit any receiver". That is a property of the caller, not of this function: it cannot be checked here,
    /// because an unscaled value carries no receiver.
    /// </para>
    /// </summary>
    /// <remarks>
    /// Returns <see cref="Int128"/>, not <see cref="long"/>, for correctness: the scaled domain of this compiler is
    /// Int128 (every <c>…Scaled</c> body takes one), and a long would hold only about 9.2 × 10⁹ at scale 9, an ordinary
    /// COBOL magnitude (a PICTURE may describe 31 digits, so <c>PIC 9(31)</c> holds 10³⁰).
    /// <list type="number">
    ///   <item><b>With a receiver</b>, <c>ReceiverContext.FloatLanding</c> quantizes at the receiver's own scale, so
    ///         a value that does not fit raises the size error at the landing under ON SIZE ERROR
    ///         (§2023:14.7.5 case 5: a native intermediate out of its implementor-defined range).</item>
    ///   <item><b>With no receiver</b> the render never reaches this function. §2023:15.4.1 leaves "the
    ///         characteristics and representation of the returned value" to the implementor under native
    ///         arithmetic, and WiseOwl COBOL's determination is that the float family's value is a binary64; the
    ///         quantization exists only to land it in a fixed-point receiver, whose scale defines it. A relation
    ///         then compares natively (§2023:8.8.4.2.4) and the text channel renders through
    ///         <c>CobolFloat.Display</c>.</item>
    /// </list>
    /// <para><c>FloatQuantizeHeadroomDriftTests</c> checks the headroom of the Int128 working-scale landing of an SDIDI
    /// intermediate (<c>ReceiverContext.WorkingScale</c>) over every legal picture shape.</para>
    /// <para>The landing rounds once and nothing cuts it afterwards, whatever the function's codomain.
    /// A §15.x.4 returned-value rule bounds the returned value, the §2023:15.4
    /// "temporary elementary data item" (§2023:15.8.4 RV1: ACOS's "is greater than or equal to zero and less than or equal
    /// to π"; §2023:15.75.4 RV1: RANDOM's "is greater than or equal to zero and less than one"), and the binary64 this
    /// family returns is always inside it. What the resultant identifier receives is a different value, governed by
    /// §2023:14.9.8.4 GR2 ("stored, in conformance with the specifications in 14.6.8, Alignment and transfer of data into
    /// data items, 14.7.4, ROUNDED phrase, and 14.7.5, SIZE ERROR phrase and size error condition"): ROUNDED rounds the
    /// returned value to the nearest value the receiver can represent (§2023:14.7.4.3 GR4), which for ACOS(-1) at four places
    /// is 3.1416 > π, and a rounded value the receiver cannot hold is a size error (§2023:14.7.5 3)), never a value cut back
    /// inside the codomain. A codomain clamp here would return 3.1415 for <c>COMPUTE R ROUNDED = FUNCTION ACOS(-1)</c>
    /// while <c>FUNCTION ACOS(-1) + 0</c> stores 3.1416, and would turn RANDOM's size error into a silent 0.9999.</para>
    /// </remarks>
    /// <param name="checkedLanding">The landing's form (the same two-form rule as
    /// <c>CobolFloat.ToScaled</c> / <c>ToScaledUnchecked</c> and <c>CobolDec.ToUnscaledChecked</c> / <c>ToUnscaled</c>):
    /// <c>true</c> under ON SIZE ERROR / EC-SIZE checking, where a value past the carrier raises the size error
    /// (<see cref="CobolSizeError.BeyondCarrier"/>, EC-SIZE-TRUNCATION; saturating and leaving
    /// the receiver's capacity check to notice does not work for a receiver as wide as the carrier); <c>false</c> for the no-phrase store (§2023:14.6.13.1.3 GR8, the receiver takes the
    /// low-order digits of the result, the documented disposition), where a saturated sentinel would have no check to expose it and
    /// its low digits would be stored as the answer. An unchecked ±∞ lands as zero (no digits), exactly as the MOVE
    /// landing does. The §2023:14.7.4.3 GR7 PROHIBITED raise does not depend on it.</param>
    /// <param name="d">The value the function returned.</param>
    /// <param name="scale">The number of fraction digits of the resultant item; below zero for the positions of a trailing
    /// P.</param>
    /// <param name="mode">The statement's rounding decision, and it has no default on purpose.
    /// This quantizer is the arithmetic channel's float to fixed landing; <c>CobolFloat.ToScaledUnchecked</c> is the
    /// MOVE channel's, and it takes the receiver's mode too. A mode fixed here would land one returned value two ways in
    /// one receiver (<c>MOVE FUNCTION SQRT(3) TO S</c> and <c>COMPUTE S = FUNCTION SQRT(3)</c> into <c>PIC 9V9(9)</c>),
    /// which §2023:15.4.1 forbids ("the returned value is the
    /// same for all instances of a given function within a single execution of the runtime element so long as the
    /// value and order of the arguments, the collating sequence, and the locale are unchanged"), and would make the
    /// ROUNDED phrase a no-op on the whole family. <c>ReceiverContext.FloatLanding</c> is the one
    /// emitter-side rule that chooses it: the resultant identifier's own mode for a final transfer
    /// (§2023:14.7.4.3 GR2, "If the ROUNDED phrase is not specified, execution is as if ROUNDED MODE IS TRUNCATION
    /// had been specified"). A new call site must decide, not inherit.</param>
    [GeneratedCodeCallable]
    public static Int128 FromDouble(double d, int scale, CobolRounding mode, bool checkedLanding = false)
    {
        // No NaN screen here. A NaN reaching this landing is a value: a NaN argument the body carried
        // through (§2023:14.6.13.2 GR3 raised EC-DATA-NOT-FINITE at the argument's reference, or checking for it is off), and a
        // non-finite binary64 in a fixed-point landing stores zero (DOC-A.1-70), the CobolFloat.ToScaled* disposition below.
        // An argument-domain violation never arrives as a NaN: the renderer lands a domain row's result through RealResult
        // first, which turns the screen's NaN into the §2023:15.3 default (IntrinsicRenderer.DomainScreenedResult). Reading
        // every NaN as EC-ARGUMENT-FUNCTION here would raise that condition for `COMPUTE N = FUNCTION ABS (X)`, X a NaN float item.
        //
        // The value is the approximation's, and its landing is the one every other channel takes. The
        // binary64 this family returns is an engine-produced approximation, not a float item's content, so it lands by its
        // shortest round-trip decimal (FloatKind.Approximation: CobolDec.FromApproximation, then the decimal
        // lane's one rounding and past-the-carrier disposition), the value the operand lift beside an operator
        // (NumericRenderer.LiftApproximation) and a MOVE or numeric-edited landing of the same returned value read.
        // Landing the binary expansion here would store 0.000000 for `COMPUTE R = FUNCTION EXP10(-6)` (9.99999999999999955E-7
        // truncated at six places) where `COMPUTE R = 0 + FUNCTION EXP10(-6)` stores 0.000001, one returned value
        // (§2023:15.4, "a returned value in a temporary elementary data item") landing two ways.
        //
        // The form of the landing is still the STATEMENT's: checked raises past the carrier (never a saturated
        // sentinel), unchecked keeps the low-order digits. An infinity has no decimal and keeps the binary64
        // disposition (unchecked zero, checked the EC-SIZE-TRUNCATION raise).
        //
        // ROUNDING MODE IS PROHIBITED is answered by the landing's own rounding decision (§2023:14.7.4.3 GR7: "If the
        // PROHIBITED phrase is specified, and the arithmetic value cannot be represented exactly in the resultant
        // identifier, the EC-SIZE-TRUNCATION exception condition is set to exist, the size error condition exists, and
        // the content of the resultant identifier is unchanged"): a final transfer lands at the
        // resultant identifier's scale, so the store's rescale is the identity and only this rounding sees the
        // discarded fraction (the unchecked form must not land the value truncated).
        return checkedLanding
            ? CobolFloat.ToScaled(d, FloatKind.Approximation, scale, mode)
            : CobolFloat.ToScaledUnchecked(d, FloatKind.Approximation, scale, mode);
    }

    // ── The range of the returned value ────────────────────────────────────────────────────────
    // A result past binary64 is the size error condition, never ±Infinity or a flushed zero. Under native
    // arithmetic "the characteristics and representation of the returned value are defined by the implementor"
    // (§2023:15.4.1), and WiseOwl COBOL's determination is that this family's returned value is a binary64 (docs/conformance
    // DOC-A.1-92), so binary64's range is the range of the native intermediate the value is formed in. §2023:14.7.5
    // case 5 makes a value outside that range the size error condition when "the implementor defines that the
    // range of values allowed for the intermediate data item is to be checked", which WiseOwl COBOL defines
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
    /// allowed range". §2023:8.8.1.3 makes native arithmetic implementor-defined, WiseOwl COBOL defines the intermediate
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
