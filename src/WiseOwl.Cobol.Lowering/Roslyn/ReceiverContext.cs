// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The receiver a numeric render is computed for: the receiving item's
/// scale (the division/power working scale, ISO §2023:8.8.1/§2023:14.7.4), its integer-digit capacity (the float
/// landing headroom, see <see cref="WorkingScale"/>), whether it is a floating-point receiver (the
/// whole right-hand side then evaluates in IEEE binary64), its ROUNDED mode, and which size error conditions the statement
/// takes (<see cref="SizeChecks"/>: a sum that may leave the carrier is range-checked when it takes EC-SIZE-OVERFLOW;
/// ISO §2023:14.7.5, §2023:14.6.13.1.1). It is passed as a parameter to every public numeric-render entry, so that no render
/// can inherit the receiver of an earlier statement. A site with
/// no receiver in scope passes <see cref="None"/> (scale 0, no capacity, fixed-point, truncation, unchecked).
/// </summary>
/// <param name="Scale">The receiver's fraction digits, the scale the final transfer rounds at; for a
/// <paramref name="FloatEdited"/> receiver a hint only, and 0 with none.</param>
/// <param name="Real">Whether the receiver is a floating-point item, or a set of receivers all are.</param>
/// <param name="Rounding">The mode of the receiver's ROUNDED phrase, truncation without one.</param>
/// <param name="Checks">The size error conditions the statement takes, by its own phrase or by enabled checking.</param>
/// <param name="IntegerDigits">
/// The receiver's integer digit positions: its §2023:13.18.40.3 SR14 <c>DigitPositions</c> less its scale, never
/// negative. <b>0 means "no integer-digit constraint"</b>, which is true both of a receiver-less context
/// (<see cref="None"/>) and of an all-fraction receiver such as <c>PIC V9(9)</c>; the two want the same working
/// scale, so one encoding serves both. Over-counting is safe and under-counting is not (see
/// <see cref="WorkingScale"/>), which is why the count is taken from <c>DigitPositions</c> (the measure
/// that includes Z/*/floating-sign/P positions) rather than from the '9' count.
/// </param>
/// <param name="Receiverless">
/// True for <see cref="None"/> alone: no fixed-point receiver governs this render (a relation operand, a sign
/// condition, a DISPLAY/STRING text operand, a MOVE source, whose landing its own emitter owns). It is a
/// separate flag from <c>IntegerDigits == 0</c> deliberately: an all-fraction receiver such as <c>PIC V9(9)</c>
/// also has no integer digits, but it does have a scale that defines a quantization, and only a genuinely
/// receiver-less render may keep the float family's value in binary64
/// (<c>Binary64FunctionRenderer.RenderFloat</c> / <c>NumericRenderer.Power</c>).
/// </param>
/// <param name="FloatEdited">
/// True when the resultant identifier is a floating-point numeric-edited item. Such a receiver has no fixed fraction scale for the ROUNDED transfer, the result normalizes
/// into the mask and the store rounds its significand to the mask's digits by the receiver's mode
/// (<c>FloatEdit.TryFormatFloat</c> / <c>FormatFloatStore</c>), so <see cref="Scale"/> carries the
/// mask's significand scale only as a working-scale hint (<c>PicInfo.ReceiverScale</c>) and is not the
/// scale a final transfer rounds at (<see cref="RoundsAtItsScale"/>).
/// </param>
/// <param name="FloatSignificandDigits">
/// For a <see cref="FloatEdited"/> receiver, the digit positions of its mask's significand (<c>FloatEdit.FloatMask.SigDigits</c>,
/// §2023:13.18.40.3 SR15), 0 otherwise. A final-transfer quotient reduced to 34 digits by round-to-odd serves the receiver's
/// one rounding only while the receiver is at least two digits coarser, so <c>NumericRenderer.FinalTransferSignificandDigits</c> hands this width to
/// the quotient (<c>CobolDec.DivFinal</c>, <c>CobolExact.DivToOdd</c>), which keeps the significand plus two digits past 32.
/// </param>
/// <param name="Single">
/// True when the resultant identifier is a BINARY32 item (COMP-1, FLOAT-SHORT): the final transfer of an exact value rounds once into it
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
/// True when the resultant's ROUNDED phrase is written (<c>Receiver.Rounded</c>): under ARITHMETIC IS STANDARD a standard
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
/// (<c>NumericRenderer.SumCore</c>). An arithmetic expression does not ask it.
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
/// The container's bits when the final transfer of a value past the <c>Int128</c> carrier keeps the value's low-order bits: a native binary resultant
/// (<c>PicInfo.NativeBinaryBits</c>) whose landing is unchecked (DOC-A.1-70). 0 when it keeps low-order digits, is checked, or refuses the value (ROUNDED
/// MODE IS PROHIBITED). The low-order 38 digits the other landings hand a store do not determine the bits of an 8-byte or a 16-byte container.
/// </param>
internal readonly record struct ReceiverContext(
    int Scale, bool Real, CobolRounding Rounding, SizeChecks Checks, int IntegerDigits = 0,
    bool Receiverless = false, bool FloatEdited = false, bool Single = false, int FloatSignificandDigits = 0,
    bool KeepsSignificance = false, bool Rounded = false, bool? UnderflowIsSizeError = null, bool StandardFloat = false,
    bool UnsignedWide = false, int LowOrderBits = 0, bool FloatInSet = false)
{
    /// <summary>The one predicate "this resultant is floating-point": a binary64 or binary32 item (every float usage, COMP-1, COMP-2:
    /// <see cref="Real"/>) or a floating-point numeric-edited item (<see cref="FloatEdited"/>). <see cref="RoundsAtItsScale"/> is its
    /// complement among receivers, and an intrinsic function's argument asks it (<c>NumericRenderer.ArgumentReceiver</c>).</summary>
    public bool IsFloatingPoint => Real || FloatEdited;

    /// <summary>Does a floating-point receiver take the value rendered in this context, alone or among others, so that a function's argument at a
    /// numeric position keeps significance (<c>NumericLanes.ArgumentKeepsSignificance</c>)?</summary>
    public bool ArgumentsKeepSignificance => IsFloatingPoint || KeepsSignificance || FloatInSet;

    /// <summary>The context of the sending operand of a MOVE to a receiver described by <paramref name="pic"/>. <see cref="Receiverless"/>
    /// stays true: the MOVE's own store lands the value, and the float family keeps its binary64 sending value. The context carries the scale and
    /// the integer digits of the receiver, by <see cref="Of"/>'s rule (a numeric-edited receiver's scale is its mask's; <c>DigitPositions</c>, never
    /// the '9' count), so an exact-family function is evaluated at the precision the receiver can store: §2023:15.68.4 RV1 has no channel
    /// qualification, and <c>MOVE FUNCTION NUMVAL-C ("$0.123456789") TO</c> a PIC S9(4)V9(9) stores what the COMPUTE stores. A floating-point
    /// receiver has no scale to give, and the sender keeps significance instead, as the COMPUTE's function arguments do; the call itself is not
    /// taken onto binary64.</summary>
    public static ReceiverContext SendingTo(PicInfo? pic)
    {
        if (pic is null) return None;
        // The one receiver-scale rule (PicInfo.ReceiverScale): pic.Scale alone is 0 for a format-2 LOCALE item, which would truncate a fractional sender.
        int scale = pic.ReceiverScale();
        return None with { Scale = scale, IntegerDigits = Math.Max(0, pic.DigitPositions - scale), KeepsSignificance = pic.IsFloatingPointReceiver };
    }

    /// <summary>The receiver-less context: scale 0, no capacity, not floating, TRUNCATION, no size-error checking.</summary>
    public static readonly ReceiverContext None =
        new(0, false, CobolRounding.Truncation, SizeChecks.None, 0, Receiverless: true);

    /// <summary>The context of the COMPUTE into a numeric formal parameter that the activating element cannot see (§2023:14.2.3 GR9 and GR10 at an activation located at
    /// run time): the value stays whole, and the activation boundary makes the one transfer. A quotient inside it is formed for the largest scale a fixed-point item has, as in every value
    /// that is evaluated once and read later (docs/conformance DOC-A.1-123).</summary>
    public static ReceiverContext Unseen(SizeChecks checks) =>
        None with { Scale = PicInfo.ScaledCarrierDigits, Checks = checks };

    /// <summary>The context of the same COMPUTE for a floating-point formal among them: an expression is formed in binary64, an exact value stays whole for the one transfer, and
    /// the activation boundary makes it, with its condition.</summary>
    public static readonly ReceiverContext UnseenFloat = new(0, true, CobolRounding.Truncation, SizeChecks.None);

    /// <summary>The one rule for "the context of a resultant described by <paramref name="pic"/>": its scale
    /// (<c>PicInfo.ReceiverScale</c>), its floating-point-ness, its integer digit positions (measured from
    /// <c>DigitPositions</c>, never from the '9' count: over-counting is safe, under-counting is not, see
    /// <see cref="IntegerDigits"/>) and its floating-point-edited-ness. A null PICTURE (an index, an object) is
    /// <see cref="None"/>'s scale 0 / no capacity, still bearing a receiver.
    /// <para>It is what an arithmetic statement builds for each resultant identifier (<c>ArithmeticEmitter.RcvFor</c>)
    /// and what a CALL or INVOKE argument expression builds for its formal parameter: §2023:14.2.3 GR9/GR10 make the
    /// crossing "a COMPUTE statement without the ROUNDED phrase" into a record of the formal's description,
    /// so the expression is evaluated for that description (a quotient to the formal's own
    /// fraction digits, a floating-point formal in binary64) and never at the receiver-less working scale, which
    /// would drop digits the formal can hold.</para></summary>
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

    /// <summary>The one rule for "the context of a set of resultants": the context a statement with
    /// several resultant identifiers renders its once-evaluated operands (or its one initial evaluation) for. One
    /// rendered value has to land in every receiver, so the set takes the widest receiver scale (no receiver-visible
    /// digit is lost), the widest integer part (the most constraining float-quantization headroom), is
    /// floating-point only when every receiver is, and is <see cref="FloatEdited"/> when any receiver is: a
    /// floating-point numeric-edited resultant has no fraction scale to carry a quotient at, so a nested quotient
    /// rendered for the set must not be cut to the widest fixed-point receiver's scale plus guard digits (the digits that
    /// receiver's normalized significand needs are far below them). Its rounding mode is truncation: the set has
    /// no single ROUNDED mode, and each receiver's own final transfer is rendered by <see cref="Of"/>.</summary>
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
    /// whose formal is not seen crosses with every digit, <see cref="Unseen"/>.)
    /// <para>It is not a NUMVAL rule: §2023:15.67/§2023:15.68/§2023:15.69
    /// prescribe no working scale at all. §2023:15.67.4 RV1 / §2023:15.68.4 RV1 fix the returned value as "the numeric value
    /// represented by argument-1" with no arithmetic-mode qualification, so NUMVAL and NUMVAL-C render on the
    /// SDIDI carrier in every mode and never consult this constant, and neither does NUMVAL-F, whose §2023:15.69.4 RV2
    /// approximation licence is resolved to r3's exact value. What remains is an implementor
    /// choice for the one landing with no receiver to derive a scale from: the <see cref="WorkingScale"/> cap
    /// above it is a correctness requirement, this floor is not.</para>
    /// </summary>
    public const int SdidiLandingScaleFloor = 6;

    /// <summary>
    /// The working scale an SDIDI intermediate lands at in the exact <c>Int128</c> lane for this receiver (the one place
    /// that rule is written down): the receiver's scale, never below
    /// <paramref name="floor"/>, capped so that the scaled value still fits the carrier: <c>ws ≤ 38 − IntegerDigits</c>.
    /// <para>
    /// <b>The cap is a correctness requirement, not a tuning knob.</b> A landing puts the
    /// value at this working scale and saturates at <c>Int128.MaxValue</c>; the store then rescales ws→receiver
    /// scale, which divides the saturation sentinel back down and so destroys the very evidence the receiver's
    /// digit-capacity check exists to see. With an uncapped <c>ws = max(Scale, 9)</c> a <c>PIC 9(31)</c> receiver
    /// would need 31+9 = 40 digits where Int128 supplies 38, so <c>COMPUTE R = FUNCTION EXP(70)</c> would store
    /// 0170141183460469231731687303715 (wrong by a factor of ~15) and report no size error.
    /// </para>
    /// <para>
    /// The cap makes both outcomes correct, and the second one is why it is sufficient rather than merely better:
    /// <list type="number">
    ///   <item>a value that fits the receiver never saturates: |v| &lt; 10^IntegerDigits and
    ///         ws ≤ 38 − IntegerDigits give |v|×10^ws &lt; 10³⁸ &lt; Int128.MaxValue;</item>
    ///   <item>a value that does not fit always trips the receiver's capacity check, the sentinel descales to
    ///         1.7014×10^(38−ws) ≥ 1.7014×10^IntegerDigits, which exceeds the receiver's maximum
    ///         10^IntegerDigits − 1 for every ws ≤ 38 − IntegerDigits. So the saturation cannot be
    ///         silent: it is guaranteed to raise the size error condition (§2023:14.7.5 case 5).</item>
    /// </list>
    /// That is the same discipline <c>CobolFloat.ToScaled</c> already relies on, a landing past the carrier is a size error exactly when
    /// the landing scale keeps the sentinel above the receiver's capacity, and unsafe when a later rescale shrinks
    /// it back into range. UNDER-counting <see cref="IntegerDigits"/> would break invariant 2; over-counting only
    /// costs fraction digits, which is why the count is deliberately generous.
    /// </para>
    /// <para>
    /// The cap only binds for receivers with more than 38 − <paramref name="floor"/> integer digits (below that the
    /// floor wins), so it changes nothing for any ordinary picture. It can never fall below the
    /// receiver's own scale for a legal picture: §2023:13.18.40.3 SR14 caps digit positions at 31, so
    /// IntegerDigits + Scale ≤ 31 and 38 − IntegerDigits ≥ Scale + 7.
    /// </para>
    /// <para>A floor is a choice and must never be read as a function's rule. Every floor passed here is an implementor choice
    /// under §2023:8.8.1.2 / §2023:15.4.1; the cap is the only part the standard forces.</para>
    /// </summary>
    public int WorkingScale(int floor)
    {
        int want = Math.Max(Scale, floor);
        return Math.Max(0, Math.Min(want, Headroom));
    }

    /// <summary>The fraction digits the receiver's integer digits leave on the Int128 carrier.</summary>
    private int Headroom => PicInfo.ScaledCarrierDigits - Math.Clamp(IntegerDigits, 0, PicInfo.ScaledCarrierDigits);

    /// <summary>The one predicate "a final transfer into this resultant rounds at <see cref="Scale"/> with
    /// <see cref="Rounding"/>": a receiver that is neither receiver-less, nor floating-point, nor a floating-point
    /// numeric-edited item (whose <see cref="Scale"/> is only the mask's working-scale hint: the value normalizes into
    /// the mask). The exact-product transfer (<c>NumericRenderer.Settle</c>, the
    /// <c>MulAtScale</c> arm of <c>Multiply</c>), and the outermost quotient (<c>Divide</c>) ask it; a floating-point edited receiver would otherwise see
    /// <c>COMPUTE FE = A * A</c> (A = 10^20) carried at its hint scale and wrapped to 0, and <c>1 / 3000000</c> truncated
    /// to 3.3E-07.</summary>
    public bool RoundsAtItsScale => !Receiverless && !IsFloatingPoint;

    /// <summary>The one predicate "a final transfer into this resultant lands in a binary64 (or binary32) item": the
    /// float receiver that is neither receiver-less nor floating-point edited (whose store rounds a significand to the mask,
    /// <see cref="FloatEdited"/>). The exact value a final transfer settles into it lands from its own digits
    /// (<c>FloatResultant.FromExact</c>), not from the 34-digit image the SDIDI would give it.</summary>
    public bool LandsAsBinary64 => !Receiverless && Real && !FloatEdited;
}
