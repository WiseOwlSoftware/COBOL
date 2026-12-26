// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The RECEIVER a numeric render is computed FOR (P7 Step 3; DESIGN-codegen-backend §2.5): the receiving item's
/// scale (the division/power working scale, ISO §2023:8.8.1/§2023:14.7.4), its INTEGER-DIGIT CAPACITY (the float
/// landing headroom — see <see cref="WorkingScale"/>), whether it is a floating-point receiver (the
/// whole RHS then evaluates in IEEE binary64 — D16), its ROUNDED mode, and which size error conditions the statement
/// TAKES (<see cref="SizeChecks"/>: a sum that may leave the carrier is range-checked when it takes EC-SIZE-OVERFLOW;
/// ISO §2023:14.7.5, §2023:14.6.13.1.1). Passed BY PARAMETER into every public numeric-render entry — replacing the
/// four mutable <c>EmitContext.Target*</c>/<c>InSizeErrorContext</c> fields whose manual set/reset discipline
/// was the H1 staleness hazard (a receiver-less render inheriting the PREVIOUS statement's receiver). A site with
/// no receiver in scope passes <see cref="None"/> (scale 0, no capacity, fixed-point, truncation, unchecked).
/// </summary>
/// <param name="IntegerDigits">
/// The receiver's INTEGER digit positions — its §2023:13.18.40.3 SR14 <c>DigitPositions</c> less its scale, never
/// negative. <b>0 means "no integer-digit constraint"</b>, which is true both of a receiver-less context
/// (<see cref="None"/>) and of an all-fraction receiver such as <c>PIC V9(9)</c>; the two want the same working
/// scale, so one encoding serves both. Over-counting is SAFE and under-counting is not (see
/// <see cref="WorkingScale"/>), which is why the count is taken from <c>DigitPositions</c> — the measure
/// that includes Z/*/floating-sign/P positions — rather than from the '9' count.
/// </param>
/// <param name="Receiverless">
/// True for <see cref="None"/> alone: NO fixed-point receiver governs this render (a relation operand, a sign
/// condition, a DISPLAY/STRING text operand, a MOVE source — whose landing its own emitter owns). It is a
/// SEPARATE flag from <c>IntegerDigits == 0</c> deliberately: an all-fraction receiver such as <c>PIC V9(9)</c>
/// also has no integer digits, but it does have a scale that defines a quantization, and only a genuinely
/// receiver-less render may keep the float family's value in binary64
/// (<c>Binary64FunctionRenderer.RenderFloat</c> / <c>NumericRenderer.Power</c>).
/// </param>
/// <param name="FloatEdited">
/// True when the resultant identifier is a FLOATING-POINT numeric-edited item (data-model design D21). Such a receiver has NO fixed fraction scale for the ROUNDED transfer — the result normalizes
/// into the mask and the store rounds its significand to the mask's digits by the receiver's mode
/// (<c>FloatEdit.TryFormatFloat</c> / <c>FormatFloatStore</c>) — so <see cref="Scale"/> carries the
/// mask's significand scale only as a working-scale hint (<c>PicInfo.ReceiverScale</c>) and is NOT the
/// scale a final transfer rounds at. <see cref="FloatLanding"/> is the one reader.
/// </param>
/// <param name="FloatSignificandDigits">
/// For a <see cref="FloatEdited"/> receiver, the digit positions of its mask's significand (<c>FloatEdit.FloatMask.SigDigits</c>,
/// §2023:13.18.40.3 SR15), 0 otherwise. A final-transfer quotient reduced to 34 digits by round-to-odd serves the receiver's
/// one rounding only while the receiver is at least two digits coarser, so <c>NumericRenderer.FinalTransferSignificandDigits</c> hands this width to
/// the quotient (<c>CobolDec.DivFinal</c>, <c>CobolExact.DivToOdd</c>), which keeps the significand plus two digits past 32.
/// </param>
/// <param name="Single">
/// True when the resultant identifier is a BINARY32 item (COMP-1, FLOAT-SHORT): the final transfer of an exact value rounds ONCE into it
/// (<c>FloatResultant.FromExact</c>), never through a binary64 first. A SET of resultants carries no single answer and
/// leaves it false; each receiver's own final transfer is rendered by <see cref="Of"/>.
/// </param>
/// <param name="KeepsSignificance">
/// True for an intrinsic function's argument whose function value a floating-point receiver takes
/// (<c>NumericLanes.ArgumentKeepsSignificance</c>), and for the sending operand of a MOVE to a floating-point receiver
/// (<see cref="SendingTo"/>), whose arguments are such ones: a quotient in it that may not terminate is the final quotient on the
/// SDIDI (<c>NumericLanes.QuotientIsFinal</c>), so the argument keeps 34 significant digits at every magnitude. The argument context
/// itself is never floating-point (<c>NumericRenderer.ArgumentReceiver</c>).
/// </param>
/// <param name="Rounded">
/// True when the resultant's ROUNDED phrase is WRITTEN (<c>Receiver.Rounded</c>): under ARITHMETIC IS STANDARD a standard
/// intermediate data item moved to a resultant "for which the ROUNDED phrase has not been specified" is rounded to 31 digits first
/// (§2014:8.8.1.3.1.3.1 situation 3), and <see cref="Rounding"/> cannot say so, since ROUNDED MODE IS TRUNCATION has the mode of no
/// phrase (<c>NumericRenderer.SidiAtTransfer</c>).
/// </param>
/// <param name="UnderflowIsSizeError">
/// Who makes the final transfer of an exact value into a floating-point resultant. Null for an arithmetic statement's resultant: its store
/// does (<c>NumericStoreEmitter.FloatStore</c>, which must tell an underflow from any other failure), so <c>NumericRenderer.Settle</c>
/// leaves the value exact. Else the render does, for an argument crossing, which has no such store, and this is whether a nonzero value the
/// resultant would hold as zero is the size error condition there (<c>FloatUnderflow.IsSizeError</c>).
/// </param>
/// <param name="StandardFloat">
/// True for a <see cref="Real"/> resultant of a standard floating-point usage (FLOAT-BINARY-32, FLOAT-BINARY-64), and for a set of
/// floating-point resultants with such a one in it. §2023:14.9.2.4 GR4's exemption does not name these usages, so the resultant does not take
/// an ADD or SUBTRACT statement's sum onto binary64 as a FLOAT-SHORT, FLOAT-LONG or FLOAT-EXTENDED one does
/// (<c>NumericRenderer.SumCore</c>). An arithmetic expression does not ask it (D16).
/// </param>
/// <param name="UnsignedWide">
/// True when the resultant identifier is an unsigned 16-byte binary item (<c>PicInfo.IsUnsignedWideBinary</c>), whose values reach 2^128 - 1
/// (DOC-A.1-208): the final transfer of an exact value, a product or a quotient lands in it as a magnitude (<c>CobolExact.ToUnscaledMagnitude</c>),
/// because an <c>Int128</c> holds none of the values from 2^127 up.
/// </param>
/// <param name="FloatInSet">
/// True for a SET of resultants (<see cref="OfSet"/>) with a binary64 or binary32 item beside a receiver of another kind. The expression is
/// evaluated once for all of them on the fixed family's lanes, and a function's value in it goes to the floating-point one too, so the
/// function's arguments keep significance (<see cref="ArgumentsKeepSignificance"/>); a quotient of the expression itself keeps the set's
/// working scale (DOC-A.1-123).
/// </param>
/// <param name="LowOrderBits">
/// The container's bits when the final transfer of a value past the <c>Int128</c> carrier keeps the value's low-order BITS: a native binary resultant
/// (<c>PicInfo.NativeBinaryBits</c>) whose landing is unchecked (DOC-A.1-70). 0 when it keeps low-order digits, is checked, or refuses the value (ROUNDED
/// MODE IS PROHIBITED). The low-order 38 digits the other landings hand a store do not determine the bits of an 8-byte or a 16-byte container.
/// </param>
internal readonly record struct ReceiverContext(
    int Scale, bool Real, CobolRounding Rounding, SizeChecks Checks, int IntegerDigits = 0,
    bool Receiverless = false, bool FloatEdited = false, bool Single = false, int FloatSignificandDigits = 0,
    bool KeepsSignificance = false, bool Rounded = false, bool? UnderflowIsSizeError = null, bool StandardFloat = false,
    bool UnsignedWide = false, int LowOrderBits = 0, bool FloatInSet = false)
{
    /// <summary>⛔ THE ONE PREDICATE "THIS RESULTANT IS FLOATING-POINT": a binary64 or binary32 item (every FLOAT usage, COMP-1, COMP-2:
    /// <see cref="Real"/>) or a floating-point numeric-edited item (<see cref="FloatEdited"/>). <see cref="RoundsAtItsScale"/> is its
    /// complement among receivers, and an intrinsic function's argument asks it (<c>NumericRenderer.ArgumentReceiver</c>).</summary>
    public bool IsFloatingPoint => Real || FloatEdited;

    /// <summary>Does a floating-point receiver take the value rendered in this context, alone or among others, so that a function's argument at a
    /// numeric position keeps significance (<c>NumericLanes.ArgumentKeepsSignificance</c>)?</summary>
    public bool ArgumentsKeepSignificance => IsFloatingPoint || KeepsSignificance || FloatInSet;

    /// <summary>⛔ THE CONTEXT OF THE SENDING OPERAND OF A MOVE TO A RECEIVER DESCRIBED BY <paramref name="pic"/>. <see cref="Receiverless"/>
    /// STAYS TRUE: the MOVE's own store lands the value, and the float family keeps its binary64 sending value. The context carries the SCALE and
    /// the integer digits of the receiver, by <see cref="Of"/>'s rule (a numeric-edited receiver's scale is its mask's; <c>DigitPositions</c>, never
    /// the '9' count), so an exact-family function is evaluated at the precision the receiver can store: §2023:15.68.4 RV1 has no channel
    /// qualification, and <c>MOVE FUNCTION NUMVAL-C ("$0.123456789") TO</c> a PIC S9(4)V9(9) stores what the COMPUTE stores. A FLOATING-POINT
    /// receiver has no scale to give, and the sender keeps significance instead, as the COMPUTE's function arguments do; the call itself is not
    /// taken onto binary64.</summary>
    public static ReceiverContext SendingTo(PicInfo? pic)
    {
        if (pic is null) return None;
        // The ONE receiver-scale rule (PicInfo.ReceiverScale): pic.Scale alone is 0 for a format-2 LOCALE item, which would truncate a fractional sender.
        int scale = pic.ReceiverScale();
        return None with { Scale = scale, IntegerDigits = Math.Max(0, pic.DigitPositions - scale), KeepsSignificance = pic.IsFloatingPointReceiver };
    }

    /// <summary>The receiver-less context: scale 0, no capacity, not floating, TRUNCATION, no size-error checking.</summary>
    public static readonly ReceiverContext None =
        new(0, false, CobolRounding.Truncation, SizeChecks.None, 0, Receiverless: true);

    /// <summary>⛔ THE ONE RULE FOR "THE CONTEXT OF A RESULTANT DESCRIBED BY <paramref name="pic"/>" — its scale
    /// (<c>PicInfo.ReceiverScale</c>), its floating-point-ness, its INTEGER digit positions (measured from
    /// <c>DigitPositions</c>, never from the '9' count: over-counting is safe, under-counting is not — see
    /// <see cref="IntegerDigits"/>) and its floating-point-edited-ness. A null PICTURE (an index, an object) is
    /// <see cref="None"/>'s scale 0 / no capacity, still bearing a receiver.
    /// <para>It is what an ARITHMETIC statement builds for each resultant identifier (<c>ArithmeticEmitter.RcvFor</c>)
    /// and what a CALL or INVOKE argument expression builds for its FORMAL PARAMETER: §2023:14.2.3 GR9/GR10 make the
    /// crossing "a COMPUTE statement without the ROUNDED phrase" into a record of the formal's description,
    /// so the expression is evaluated FOR that description — a quotient to the formal's own
    /// fraction digits, a floating-point formal in binary64 — and never at the receiver-less working scale, which
    /// silently dropped the digits the formal could hold. Two lanes, one rule: before this factory the arithmetic
    /// statement and the argument crossing each derived the context, and the crossing derived none.</para></summary>
    public static ReceiverContext Of(PicInfo? pic, CobolRounding rounding, bool rounded, SizeChecks checks, bool? underflowIsSizeError)
    {
        int scale = pic?.ReceiverScale() ?? 0;
        return new ReceiverContext(scale, pic is { IsFloat: true }, rounding, checks,
            pic is null ? 0 : Math.Max(0, pic.DigitPositions - scale), FloatEdited: pic is { IsFloatEdited: true },
            Single: pic is { IsFloat: true, IsSingle: true },
            FloatSignificandDigits: pic?.FloatSignificandDigits() ?? 0, Rounded: rounded,
            UnderflowIsSizeError: underflowIsSizeError, StandardFloat: IsStandardFloat(pic),
            UnsignedWide: pic is { IsUnsignedWideBinary: true },
            LowOrderBits: (checks & SizeChecks.Truncation) != 0 || rounding == CobolRounding.Prohibited ? 0 : pic?.NativeBinaryBits ?? 0);
    }

    /// <summary>⛔ THE ONE RULE FOR "THE CONTEXT OF A SET OF RESULTANTS": the context a statement with
    /// SEVERAL resultant identifiers renders its once-evaluated operands (or its one initial evaluation) FOR. One
    /// rendered value has to land in every receiver, so the set takes the WIDEST receiver scale (no receiver-visible
    /// digit is lost), the widest INTEGER part (the most constraining float-quantization headroom), is
    /// floating-point only when EVERY receiver is (D16), and is <see cref="FloatEdited"/> when ANY receiver is — a
    /// floating-point numeric-edited resultant has no fraction scale to carry a quotient AT, so a nested quotient
    /// rendered for the set must not be cut to the widest FIXED receiver's scale plus guard digits (the digits that
    /// receiver's normalized significand needs are far below them). It is <see cref="Truncation"/>-moded: the set has
    /// no single ROUNDED mode — each receiver's own final transfer is rendered by <see cref="Of"/> (
    /// before it five emit sites each spelled this out again and none carried the floating-point edited flag).</summary>
    public static ReceiverContext OfSet(IReadOnlyList<PicInfo?> pics, SizeChecks checks)
    {
        var (scale, integerDigits) = PicInfo.WidestReceiving(pics);
        bool allFloat = true, anyFloat = false, anyFloatEdited = false, anyStandardFloat = false;
        foreach (var pic in pics)
        {
            allFloat &= pic is { IsFloat: true };
            anyFloat |= pic is { IsFloat: true };
            anyFloatEdited |= pic is { IsFloatEdited: true };
            anyStandardFloat |= IsStandardFloat(pic);
        }
        return new ReceiverContext(scale, allFloat, CobolRounding.Truncation, checks, integerDigits,
            FloatEdited: anyFloatEdited, StandardFloat: allFloat && anyStandardFloat, FloatInSet: anyFloat && !allFloat);
    }

    private static bool IsStandardFloat(PicInfo? pic) => pic is { IsFloat: true } && UsageFamilies.IsStandardFloat(pic.Usage);

    /// <summary>
    /// The floor <c>NumericRenderer.Landed</c> uses when it lands an SDIDI intermediate into the exact
    /// <c>Int128</c> lane for a VALUE-SEMANTICS consumer that supplies no scale of its own (an intrinsic argument,
    /// a SET pointer UP/DOWN BY amount, an ALLOCATE character count): 6 fraction digits. (Not a CALL argument: one
    /// no formal can see crosses at its SDIDI's own exponent, <c>CobolArgAdapt.SdidiValue</c>.) It is the ONLY consumer of the constant.
    /// <para>⛔ IT IS NOT A NUMVAL RULE, AND CALLING IT ONE WOULD HOLD A WRONG ANSWER OPEN. Named
    /// <c>NumvalScaleFloor</c>, it would read as though §2023:15.67/§2023:15.68/§2023:15.69 prescribed a 6-digit working scale. They
    /// prescribe no working scale at all: §2023:15.67.4 RV1 / §2023:15.68.4 RV1 fix the returned value as "the numeric value
    /// represented by argument-1" with no arithmetic-mode qualification, so NUMVAL and NUMVAL-C render on the
    /// SDIDI carrier in every mode and never consult this constant, and neither does NUMVAL-F, whose §2023:15.69.4 RV2
    /// approximation licence is resolved to r3's exact value. What remains is an IMPLEMENTOR
    /// choice for the one landing with no receiver to derive a scale from — the <see cref="WorkingScale"/> CAP
    /// above it is a correctness requirement, this floor is not.</para>
    /// </summary>
    public const int SdidiLandingScaleFloor = 6;

    /// <summary>
    /// The WORKING SCALE an SDIDI intermediate lands at in the exact <c>Int128</c> lane for this receiver (the ONE place
    /// that rule is written down, feedback_one_rule_one_place): the receiver's scale, never below
    /// <paramref name="floor"/>, CAPPED so that the scaled value still fits the carrier: <c>ws ≤ 38 − IntegerDigits</c>.
    /// <para>
    /// ⛔ <b>THE CAP IS A CORRECTNESS REQUIREMENT, NOT A TUNING KNOB.</b> A landing puts the
    /// value at this working scale and SATURATES at <c>Int128.MaxValue</c>; the store then rescales ws→receiver
    /// scale, which DIVIDES the saturation sentinel back down and so destroys the very evidence the receiver's
    /// digit-capacity check exists to see. With a flat <c>ws = max(Scale, 9)</c> a <c>PIC 9(31)</c> receiver
    /// needed 31+9 = 40 digits where Int128 supplies 38, so <c>COMPUTE R = FUNCTION EXP(70)</c> stored
    /// 0170141183460469231731687303715 — wrong by a factor of ~15 — and reported NO SIZE ERROR.
    /// </para>
    /// <para>
    /// The cap makes BOTH outcomes correct, and the second one is why it is sufficient rather than merely better:
    /// <list type="number">
    ///   <item>a value that FITS the receiver never saturates — |v| &lt; 10^IntegerDigits and
    ///         ws ≤ 38 − IntegerDigits give |v|×10^ws &lt; 10³⁸ &lt; Int128.MaxValue;</item>
    ///   <item>a value that does NOT fit always trips the receiver's capacity check — the sentinel descales to
    ///         1.7014×10^(38−ws) ≥ 1.7014×10^IntegerDigits, which exceeds the receiver's maximum
    ///         10^IntegerDigits − 1 for every ws ≤ 38 − IntegerDigits. So the saturation cannot be
    ///         SILENT: it is guaranteed to raise the size error condition (§2023:14.7.5 case 5).</item>
    /// </list>
    /// That is the same discipline <c>CobolFloat.ToScaled</c> already relies on — a landing past the carrier is a size error exactly when
    /// the landing scale keeps the sentinel above the receiver's capacity, and unsafe when a later rescale shrinks
    /// it back into range. UNDER-counting <see cref="IntegerDigits"/> would break invariant 2; over-counting only
    /// costs fraction digits, which is why the count is deliberately generous.
    /// </para>
    /// <para>
    /// The cap only BINDS for receivers with more than 38 − <paramref name="floor"/> integer digits (below that the
    /// floor wins), so it is behaviour-neutral for every ordinary picture. It can never fall below the
    /// receiver's own scale for a legal picture: §2023:13.18.40.3 SR14 caps digit positions at 31, so
    /// 38 − IntegerDigits ≥ 38 − 31 = 7 ≥ Scale whenever IntegerDigits + Scale ≤ 31.
    /// </para>
    /// <para>⛔ A FLOOR IS A CHOICE AND MUST NEVER BE READ AS A FUNCTION'S RULE: a NUMVAL floor
    /// is not §2023:15.67's — the family has no working scale at all — and such a name
    /// would make a truncating native lane look spec-derived. Every floor passed here is an implementor choice
    /// under §2023:8.8.1.2 / §2023:15.4.1; the cap is the only part the standard forces. (The float family has no floor of its
    /// own: its value lands at the receiver's own scale, <see cref="FloatLanding"/>.)</para>
    /// </summary>
    public int WorkingScale(int floor)
    {
        int want = Math.Max(Scale, floor);
        return Math.Max(0, Math.Min(want, Headroom));
    }

    /// <summary>The fraction digits the receiver's integer digits leave on the Int128 carrier.</summary>
    private int Headroom => PicInfo.ScaledCarrierDigits - Math.Clamp(IntegerDigits, 0, PicInfo.ScaledCarrierDigits);

    /// <summary>The receiver as <see cref="FunctionCarrierLaw"/> reads it: the headroom that caps <see cref="WorkingScale"/>, for a receiver
    /// that takes a value at its own scale.</summary>
    public ReceiverFacts CarrierFacts => new(RoundsAtItsScale ? Headroom : null);

    /// <summary>
    /// ⛔ THE ONE PLACE a NATIVE-arithmetic float value's LANDING is decided — WHETHER it is quantized into the
    /// fixed-point <c>Int128</c> lane at all, and when it is, at which SCALE and with which ROUNDING MODE. The §2023:15.4.1 float-intrinsic family
    /// (<c>Binary64FunctionRenderer.RenderFloatNative</c>) and native <c>**</c> (<c>NumericRenderer.Power</c>) are its
    /// two consumers, and they must agree because one returned value must not land two ways.
    /// <para>
    /// <paramref name="finalTransfer"/> is the caller's <c>NumericRenderer.Outermost</c> — TRUE exactly when the
    /// value IS the value transferred to a single resultant identifier. There are exactly TWO answers, quantize at a
    /// fixed-point resultant or keep the binary64, and the second covers the last two shapes:
    /// <list type="bullet">
    ///   <item><b>The final transfer into a fixed-point resultant</b> quantizes AT that identifier's scale with
    ///     the statement's own ROUNDED mode. §2023:14.7.4.1: "If, after decimal point alignment, the number of places
    ///     in the fractional part of the result of an arithmetic operation is greater than the number of places
    ///     provided for the fraction of the resultant identifier, truncation is relative to the size provided for
    ///     the resultant identifier" (cite.py-verified) — the decision is made ONCE, at the receiver's scale, so
    ///     the store's rescale is the identity and no second rounding can contradict it.</item>
    ///   <item><b>A FLOATING-POINT numeric-edited resultant</b> (<see cref="FloatEdited"/>) is no final transfer
    ///     for this purpose: it has no fixed fraction scale to round at. The result normalizes into the mask and
    ///     the STORE rounds its significand to the mask's digits by the receiver's mode (data-model
    ///     D21), so the value keeps its binary64 like every shape below. ⛔ It does not land at the
    ///     capped ≥ 9 working scale with TRUNCATION first, which would lose exactly the small magnitudes a
    ///     floating mask exists to keep: <c>COMPUTE FE ROUNDED = FUNCTION SQRT(1.5241383936E-24)</c>
    ///     into <c>PIC +9.999E+99</c> would display +0.000E+00 where the same value through <c>+ 0</c> displays
    ///     +1.235E-12.</item>
    ///   <item><b>EVERYTHING ELSE KEEPS THE BINARY64 AND QUANTIZES NOT AT ALL</b> — a NESTED intermediate, a
    ///     float receiver, a receiver-less render. There is no transfer here, so there is no scale to quantize
    ///     TO; the ONE quantization happens at the receiver store, on the whole expression's value.</item>
    /// </list>
    /// </para>
    /// <para>
    /// ⛔ WHY THE NESTED ARM QUANTIZES NOTHING, AND WHY A GUARD-DIGIT WORKING SCALE IS NOT THE ANSWER:
    /// a nested intermediate landed at the ≥ 9 float working
    /// scale with TRUNCATION truncates the returned value one digit too early and lets every operation
    /// above it propagate the loss: with <c>R PIC 9V9(9)</c>, <c>COMPUTE R = FUNCTION SQRT(3) * 2</c> would give
    /// 3.464101614 where a <c>COMP-2</c> item holding the IDENTICAL binary64 gives the correct 3.464101615, and
    /// <c>COMPUTE R = FUNCTION SQRT(10) ** 2</c> would give 9.999999998 against the COMP-2 arm's 10.000000000.
    /// §2023:15.4.1 forbids the split outright — "the returned value is the same for all instances of a given function
    /// within a single execution of the runtime element so long as the value and order of the arguments, the
    /// collating sequence, and the locale are unchanged" — and the RELATION channel, which never quantized,
    /// agrees with the COMP-2 item, so a quantizing arithmetic channel would be the one arm out of step.
    /// </para>
    /// <para>
    /// The obvious repair — give the nested arm guard digits, as <c>NumericRenderer.Divide</c>'s nested arm
    /// does — is WRONG, and measurably so: a landing does not know how many multiplications sit above it, so a
    /// guarded scale ACCUMULATES. At <c>CobolNum.NestedQuotientGuardDigits</c>'s 14 a nested float operand would land at scale 23,
    /// and <c>FUNCTION SQRT(10) * FUNCTION SQRT(10)</c> would multiply two scale-23 operands into a scale-46
    /// product — past the <see cref="PicInfo.ScaledCarrierDigits"/> carrier, where the unchecked no-phrase store WRAPS.
    /// <c>Divide</c> can afford a guard only because it adds the guard to its operands' PRECISION, never to an
    /// intermediate's scale, and falls to the SDIDI when its digit bound passes the carrier (a
    /// guard added to the dividend's scale would compound with depth exactly this way); a float landing has
    /// no such bound. Keeping the binary64 removes the question instead of tuning it: the value IS
    /// then the same object a <c>COMP-2</c> item holds, <c>CombineCore</c>'s <c>Real</c> lane evaluates the whole
    /// expression in IEEE binary64 (numeric design D16, on §2023:8.8.1.3's "implementor-defined method of evaluating
    /// an arithmetic expression, an arithmetic statement, the SUM clause, and all integer and numeric
    /// functions"), and §2023:15.4.1's identity holds BY CONSTRUCTION across the arithmetic, relation, text and MOVE
    /// channels rather than by arithmetic luck.
    /// </para>
    /// <para>
    /// ⛔ NO LANDING CLAMPS TO A FUNCTION'S CODOMAIN. A §15.x.4 bound is
    /// a rule on the RETURNED value, which every arm here leaves untouched; the final-transfer arm then rounds it
    /// once at the resultant identifier per §2023:14.7.4.3, and the value it lands may lie past the bound (ACOS(-1)
    /// ROUNDED into <c>9V9999</c> is 3.1416, beyond π) or fail to fit (a size error, §2023:14.7.5), exactly as the same
    /// value does when it arrives through a nested expression or a <c>COMP-2</c> item.
    /// </para>
    /// <para>
    /// ⛔ THE FINAL-TRANSFER ARM QUANTIZES WITH THE STATEMENT'S MODE, NEVER A FIXED ONE. A quantizer that hard-codes
    /// <see cref="CobolRounding.NearestAwayFromZero"/> at the working scale in BOTH
    /// positions would, with <c>S PIC 9V9(9)</c>, give 1.732050807 for <c>MOVE FUNCTION SQRT(3) TO S</c>
    /// (§2023:14.6.8.2 GR4 — "the data is aligned by decimal point and is transferred to the receiving digits with
    /// zero fill or truncation on either end") while <c>COMPUTE S = FUNCTION SQRT(3)</c> gives 1.732050808, and
    /// <c>SQRT(0.9999999999)</c> into <c>PIC 9V9</c> would split across a whole tenth (0.9 against 1.0). The same
    /// hard-coding would make the ROUNDED phrase a NO-OP on this family, where §2023:14.7.4.3 GR2 says "If the ROUNDED
    /// phrase is not specified, execution is as if ROUNDED MODE IS TRUNCATION had been specified".
    /// </para>
    /// <para>
    /// ⚠ <c>NUMVAL-F</c> DOES NOT CONSULT THIS DECISION, AND THAT IS NOT DRIFT. Its value is not a
    /// binary64: §2023:15.69.4 RV2 grants native arithmetic "an approximation" and the implementor's determination is r3's
    /// exact value in every mode and channel (<c>ValueShape.Parse</c>), so a fixed-point
    /// receiver rounds it ONCE at its own scale and a floating-point receiver converts it once, through the SDIDI landing.
    /// </para>
    /// </summary>
    public FloatLandingDecision FloatLanding(bool finalTransfer) =>
        finalTransfer && RoundsAtItsScale ? FloatLandingDecision.At(Scale, Rounding) : FloatLandingDecision.Binary64;

    /// <summary>⛔ THE ONE PREDICATE "A FINAL TRANSFER INTO THIS RESULTANT ROUNDS AT <see cref="Scale"/> WITH
    /// <see cref="Rounding"/>": a receiver that is neither receiver-less, nor floating-point, nor a FLOATING-POINT
    /// numeric-edited item (whose <see cref="Scale"/> is only the mask's working-scale hint: the value normalizes into
    /// the mask, data-model D21). The exact-product transfer (<c>NumericRenderer.Settle</c>, the
    /// <c>MulAtScale</c> arm of <c>Multiply</c>), the outermost quotient (<c>Divide</c>), the MAX/MIN selection
    /// (<c>IntrinsicRenderer</c>) and <see cref="FloatLanding"/> ask it; a floating-point edited receiver would otherwise see
    /// <c>COMPUTE FE = A * A</c> (A = 10^20) carried at its hint scale and wrapped to 0, and <c>1 / 3000000</c> truncated
    /// to 3.3E-07 (golden conformance:cases/_unassigned/pb1900_float_edited_resultant_scale).</summary>
    public bool RoundsAtItsScale => !Receiverless && !IsFloatingPoint;

    /// <summary>⛔ THE ONE PREDICATE "A FINAL TRANSFER INTO THIS RESULTANT LANDS IN A BINARY64 (OR BINARY32) ITEM": the
    /// float receiver that is neither receiver-less nor floating-point EDITED (whose store rounds a significand to the mask,
    /// <see cref="FloatEdited"/>). The exact value a final transfer settles into it lands from its own digits
    /// (<c>FloatResultant.FromExact</c>), not from the 34-digit image the SDIDI would give it.</summary>
    public bool LandsAsBinary64 => !Receiverless && Real && !FloatEdited;
}

/// <summary>
/// The answer <see cref="ReceiverContext.FloatLanding"/> gives: either the value STAYS a binary64
/// (<see cref="Binary64"/> — a nested intermediate, a float receiver, a receiver-less render) or it is
/// QUANTIZED into the fixed-point <c>Int128</c> lane at <see cref="Scale"/> with <see cref="Mode"/>.
/// <para>⛔ IT IS A DECISION AND NOT A SCALE, DELIBERATELY: exactly TWO answers, quantize at a
/// fixed-point resultant's scale and mode or keep the binary64 (there is no third, a clamp to a function's
/// codomain). A method returning a bare <c>(scale, mode)</c> pair leaves "do not quantize at all" nowhere to
/// live, so BOTH consumers would write the receiver-shape half of the rule out again for themselves —
/// <c>if (Receiver.Real || Receiver.Receiverless)</c> in <c>Binary64FunctionRenderer.RenderFloatNative</c> and
/// <c>if (b.Real || e.Real || _rcv.Real || _rcv.Receiverless)</c> in <c>NumericRenderer.Power</c> — and neither
/// of those two copies would learn about the nested case. <c>Quantize</c> is what makes the NEXT consumer inherit
/// the whole rule instead of half of it; <c>FloatLandingModeDriftTests</c> holds that true.</para>
/// </summary>
internal readonly record struct FloatLandingDecision(bool Quantize, int Scale, CobolRounding Mode)
{
    /// <summary>Keep the value in IEEE binary64 — there is no transfer here, so there is no scale to quantize to.</summary>
    public static readonly FloatLandingDecision Binary64 = new(false, 0, CobolRounding.Truncation);

    /// <summary>Quantize into the <c>Int128</c> lane at <paramref name="scale"/> with <paramref name="mode"/>.</summary>
    public static FloatLandingDecision At(int scale, CobolRounding mode) => new(true, scale, mode);
}
