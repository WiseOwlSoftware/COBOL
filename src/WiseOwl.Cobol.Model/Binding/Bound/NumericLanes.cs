// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>The carrier an arithmetic value is held on while an expression is evaluated, as the
/// code generator's <c>NumericRenderer</c> holds it (<c>NumX</c>'s flags) and the type 6 classifier predicts it. The lane decides
/// the precision of every operation: <see cref="Scaled"/>, <see cref="Wide"/> and <see cref="Exact"/> keep every digit (the native
/// Int128 lane, its 256-bit wide form at a compile-time scale, and the run-time-scaled exact form), <see cref="Sdidi"/> rounds each result to the SDIDI's 34 significant digits (§2023:8.8.1.5.2;
/// under native arithmetic DOC-A.1-82's published lane determination), and <see cref="Binary64"/> is IEEE binary64.
/// <see cref="Approximation"/> is a binary64 an engine produced (a function's returned value, a non-integer power): beside
/// operands that are not floating-point items it enters the SDIDI.</summary>
internal enum NumericLane { Scaled, Wide, Exact, Sdidi, Binary64, Approximation }

/// <summary>The one rule of which lane an operation takes (the screen and the code generator ask one
/// question). <c>NumericRenderer.CombineCore</c> dispatches on <see cref="Combine"/>'s answer, and the type 6 classifier
/// (<c>TypeSixClassifier.Intermediate</c>) bounds an intermediate's exactness by the precision of the same answer; the bind-time
/// carrier prediction <c>FunctionValueLane</c> folds through it too. <c>NumericLaneDriftTests</c> renders every operand kind beside
/// every other through the renderer and holds the rendered carrier to this rule's answer.</summary>
internal static partial class NumericLanes
{
    /// <summary>The lane of one binary operation (+, -, *, /) over operands on <paramref name="left"/> and <paramref name="right"/>,
    /// with a floating-point receiver (<paramref name="floatReceiver"/>) or none, under a decimal-engine arithmetic
    /// (<paramref name="decimalEngine"/>: STANDARD or STANDARD-DECIMAL, every operation on the SDIDI, §2023:8.8.1.5) or native.
    /// Native, in <c>CombineCore</c>'s order: an engine approximation beside no float item or float receiver is lifted to the SDIDI;
    /// a binary64 operand or a float receiver takes the operation onto binary64; otherwise a wide or exact operand keeps it
    /// exact; otherwise an SDIDI operand takes it onto the SDIDI; otherwise it is the
    /// Int128 lane.</summary>
    internal static NumericLane Combine(NumericLane left, NumericLane right, bool floatReceiver, bool decimalEngine)
    {
        if (decimalEngine) return NumericLane.Sdidi;
        bool floatItem = floatReceiver || left == NumericLane.Binary64 || right == NumericLane.Binary64;
        if (!floatItem)
        {
            left = Lifted(left);
            right = Lifted(right);
        }
        if (floatReceiver || IsBinary64(left) || IsBinary64(right)) return NumericLane.Binary64;
        if (left is NumericLane.Exact or NumericLane.Wide || right is NumericLane.Exact or NumericLane.Wide) return NumericLane.Exact;
        if (left == NumericLane.Sdidi || right == NumericLane.Sdidi) return NumericLane.Sdidi;
        return NumericLane.Scaled;
    }

    /// <summary>The lane an Int128 operand has beside <paramref name="partner"/>: the wide form when its digit bound <paramref name="digits"/>
    /// (<see cref="DigitBound(ExactFacts)"/>, zero for none stated) is past the SDIDI's 34 and the partner is an SDIDI or an approximation, because the SDIDI
    /// would round it. <see cref="Combine"/> then keeps the operation exact, so no digit of the operand is lost to a function's value beside it
    /// (DOC-A.1-82).</summary>
    internal static NumericLane Beside(NumericLane partner, NumericLane lane, int digits) =>
        lane == NumericLane.Scaled && Lifted(partner) == NumericLane.Sdidi && (digits > 0 ? digits : PicInfo.CarrierDigitBound) > ArithmeticModes.SdidiDigits
            ? NumericLane.Wide : lane;

    /// <summary>The lane of one addition or subtraction of an ADD or SUBTRACT statement under native arithmetic
    /// (<c>NumericRenderer.SumCore</c>), which is not <see cref="Combine"/>, the operation of an arithmetic expression: §2023:14.9.2.4 GR4 and
    /// §2023:14.9.44.4 GR4 require "enough places … so as not to lose any significant digits" unless an operand has a usage they list.
    /// <see cref="NumericLane.Binary64"/> here is an item of a listed floating-point usage, and <paramref name="listedFloatReceiver"/> says that
    /// every resultant is floating-point and none of a standard floating-point usage; the sum is then binary64. Two scaled or wide
    /// operands keep the form the digit law gives them (<see cref="Additive"/>), and every other pair, a standard floating-point item's or a
    /// function's value among them, is the run-time-scaled exact value.</summary>
    internal static NumericLane Sum(NumericLane left, NumericLane right, bool listedFloatReceiver)
    {
        if (listedFloatReceiver || left == NumericLane.Binary64 || right == NumericLane.Binary64) return NumericLane.Binary64;
        return left is NumericLane.Scaled or NumericLane.Wide && right is NumericLane.Scaled or NumericLane.Wide
            ? NumericLane.Scaled : NumericLane.Exact;
    }

    /// <summary>The lane of a power (<c>NumericRenderer.Power</c> dispatches on it and the bound lane walk's <c>PowerLane</c> reads it): the SDIDI under a decimal engine (§2023:8.8.1.5.4); natively an exponent that is an integer BY VALUE
    /// (<see cref="IsIntegerByValue"/>) over a base that is no binary64 is the exact power, whose compile-time
    /// form for a literal exponent is <see cref="LiteralPower"/>'s; every other power is the engine's binary64, a float item's content
    /// when an operand is one. <paramref name="exponentIsIntegerByValue"/> is <see cref="IsIntegerByValue"/>'s answer for the exponent's
    /// carrier.</summary>
    internal static NumericLane Power(NumericLane @base, NumericLane exponent, bool exponentIsIntegerByValue, bool decimalEngine)
    {
        if (decimalEngine) return NumericLane.Sdidi;
        if (!IsBinary64(@base) && exponent == NumericLane.Scaled && exponentIsIntegerByValue) return NumericLane.Exact;
        return @base == NumericLane.Binary64 || exponent == NumericLane.Binary64 ? NumericLane.Binary64 : NumericLane.Approximation;
    }

    /// <summary>Does an argument keep significance? The rule is "exactness where exact, significance where
    /// not": an argument at a §2023:15.3 type 10 (numeric) position of a function whose value a floating-point receiver takes (COMP-1,
    /// COMP-2, every float usage, and a floating-point numeric-edited item: <c>ReceiverContext.IsFloatingPoint</c>), or nested in one. Its
    /// operations stay exact (the fixed family's lanes: an all-fixed-point argument is never taken onto binary64 by the receiver), and a
    /// quotient that may not terminate is the final quotient on the SDIDI (<see cref="QuotientIsFinal"/>): 34 significant digits at every
    /// magnitude, where a fixed working scale (the receiver has none to give) would cut <c>1 / T</c> at 3E24 to 3.333333E-25 and
    /// <c>1 / C / C</c> to 0. An argument at a type 6 (integer) position does not: its value is an integer the type 6 classifier proved
    /// exact under the nested quotient (<c>LaneContext.Argument</c>), which an SDIDI quotient past 34 digits would round.</summary>
    internal static bool ArgumentKeepsSignificance(bool floatingPointReceiver, bool integerPosition) =>
        floatingPointReceiver && !integerPosition;

    /// <summary>Is this quotient the final quotient (the SDIDI's 34 significant digits by round-to-odd, <c>NumericRenderer.ExactFinalQuotient</c>
    /// and <c>DecBinary</c>) rather than the nested one (truncated at <c>CobolNum.NestedQuotientScale</c>)? The one rule <c>LaneOf</c> and
    /// the renderer's <c>NestedQuotient</c> both read. A floating-point numeric-edited receiver makes every quotient of its expression final
    /// (it has no fraction scale to cut one at). In an argument that keeps significance
    /// (<see cref="ArgumentKeepsSignificance"/>) a quotient is final unless its divisor is a literal it is certain to divide exactly within
    /// the nested quotient's guard digits (<see cref="TerminatesWithinGuardDigits"/>), which keeps it exact:
    /// <c>REM ((Y * 100 - X * 10.25) * 4 / 4, 1000)</c> is 10.25, where a 35-digit SDIDI quotient would round it.</summary>
    internal static bool QuotientIsFinal(bool floatEditedReceiver, bool keepsSignificance, bool divisorTerminates) =>
        floatEditedReceiver || (keepsSignificance && !divisorTerminates);

    /// <summary>Does this literal's exponent place it past the Int128 lane? A numeric literal of either notation is its unscaled digits at a
    /// scale (<see cref="NumericLiteral.TryUnscaledParts"/>), so <c>1.5E+3</c> is held as <c>1500</c> is and a significand of 36 digits
    /// (§2023:8.3.3.3.3 SR2) keeps every one. Written out in fixed-point notation, a floating-point literal may take more digit positions than the
    /// lane's 38: its scale is past them, or negative (an integer the carrier cannot hold written out). Every kernel of the lane rescales by a power
    /// of ten within them, so such a literal is the run-time-scaled exact value (<see cref="NumericLane.Exact"/>). <c>NumericRenderer.LiteralNum</c>,
    /// <c>NumericMove</c> and the bound lane walk ask it here; a fixed-point literal never leaves the lane.</summary>
    internal static bool LiteralLeavesScaledLane(string text, int scale) =>
        scale is < 0 or > PicInfo.ScaledCarrierDigits && NumericLiteral.IsFloatingPointForm(text);

    /// <summary>Is <paramref name="divisor"/> a literal whose reciprocal terminates within the nested quotient's guard digits
    /// (<see cref="CobolNum.NestedQuotientGuardDigits"/>): its unscaled digits are 2^a 5^b with a and b at most the guard? A quotient by it
    /// is then exact at the nested working scale (which keeps the operands' fraction digits beside the guard).</summary>
    internal static bool TerminatesWithinGuardDigits(BoundExpr divisor)
    {
        if (divisor is not BoundNumLiteral l
            || !NumericLiteral.TryUnscaledParts(l.Text, out string digits, out _)
            || !System.Numerics.BigInteger.TryParse(digits.TrimStart('-', '+'), out var m) || m.IsZero) return false;
        int twos = 0, fives = 0;
        while (m.IsEven) { m /= 2; twos++; }
        while (m % 5 == 0) { m /= 5; fives++; }
        return m.IsOne && twos <= CobolNum.NestedQuotientGuardDigits && fives <= CobolNum.NestedQuotientGuardDigits;
    }

    /// <summary>The one question "is this carrier an integer by its value" (a value rule, not a spelling rule): an Int128-lane value whose scale is 0 or negative holds an integer (a P-scaled item, PIC 99P, is its unscaled digits
    /// times a power of ten). The renderer's exact power asks it of its exponent, the bind-time carrier prediction states a leaf's
    /// integrality by it, and the type 6 classifier passes it to <see cref="Power"/>, so the three cannot disagree on which power is
    /// exact. Asking for scale 0 exactly would send <c>3 ** U</c> over <c>U PIC 99P VALUE 40</c> to the binary64
    /// approximation, which stores 12157665459056929000 for 12157665459056928801.</summary>
    internal static bool IsIntegerByValue(NumericLane lane, int carrierScale) => lane == NumericLane.Scaled && carrierScale <= 0;

    /// <summary>Is the lane binary64 (a float item's content or an engine's approximation)?</summary>
    internal static bool IsBinary64(NumericLane lane) => lane is NumericLane.Binary64 or NumericLane.Approximation;

    /// <summary>The significant digits an operation on <paramref name="lane"/> keeps, or null when it keeps every digit;
    /// <paramref name="decimalCap"/> is the decimal engine's (<c>ArithmeticModes.IntermediateSignificantDigits</c>: 32 for STANDARD,
    /// 34 for STANDARD-DECIMAL), null under native arithmetic, whose SDIDI lane keeps the SDIDI's 34.</summary>
    internal static int? SignificantDigits(NumericLane lane, int? decimalCap) => lane switch
    {
        NumericLane.Scaled or NumericLane.Wide or NumericLane.Exact => decimalCap,
        NumericLane.Sdidi => decimalCap ?? ArithmeticModes.SdidiDigits,
        NumericLane.Binary64 or NumericLane.Approximation => null,
        _ => throw new InvalidOperationException($"no precision for the lane {lane}"),
    };

    private static NumericLane Lifted(NumericLane lane) => lane == NumericLane.Approximation ? NumericLane.Sdidi : lane;

    // ── The exact-lane digit law ────────────────────────────────────────────────────────────────────────
    // Which exact carrier an operation over two exact operands takes (the Int128 lane, its 256-bit wide form, or the run-time-scaled
    // exact form), and the scale, digit bound and precision of the result, written once. The bound lane walk (LaneOf) reads it over the
    // facts of bound nodes; the code generator (NumericRenderer.CombineAdditive, Multiply, Divide, Power) reads it over the facts of the
    // operands it rendered and only spells the answer in C#. One law serves both: the code generator does not write it a second time, so no copy can drift from it (NumericRenderer.AssertLane checks the agreement).

    /// <summary>The digit bound of an exact operand's unscaled value: its own (<see cref="ExactFacts.Digits"/>), or, when it states none,
    /// the bound of the 16-byte <see cref="Int128"/> carrier that holds it (<see cref="PicInfo.CarrierDigitBound"/>).</summary>
    internal static int DigitBound(ExactFacts x) => x.Digits > 0 ? x.Digits : PicInfo.CarrierDigitBound;

    /// <summary>The digit bound of the unscaled quotient of two exact operands truncated at <paramref name="scale"/> fraction digits: the
    /// dividend's integer digits, plus the divisor's fraction digits (|divisor| is at least one unit of its last place), plus
    /// <paramref name="scale"/>. The nested quotient (<see cref="NestedQuotient"/>) and DIVIDE ... REMAINDER's native subsidiary quotient
    /// (<c>DivideRemainderEmitter.NativeSubsidiaryQuotient</c>) both state it.</summary>
    internal static int QuotientDigitBound(ExactFacts dividend, ExactFacts divisor, int scale) =>
        Math.Max(0, DigitBound(dividend) - dividend.Scale + divisor.Scale) + scale;

    /// <summary>The <see cref="ExactFacts.Precision"/> an exact operation on <paramref name="a"/> and <paramref name="b"/> carries: null
    /// (its scale is its precision) while neither operand carries guard digits, else <paramref name="value"/>, the operation's rule over
    /// the operands' <see cref="ExactFacts.FractionPrecision"/>.</summary>
    private static int? Carried(ExactFacts a, ExactFacts b, int value) => a.Precision is null && b.Precision is null ? null : value;

    /// <summary>A sum or difference of two exact operands (<c>NumericRenderer.CombineAdditive</c>). Its digit bound is both operands aligned to the common scale plus one carry digit. Beside a wide operand it stays on the wide form while that bound fits it, else the
    /// run-time-scaled exact form; otherwise it leaves the Int128 lane for the exact form when the alignment shifts an operand past 38
    /// digits (an operand of no bound of its own counted at its 39-digit carrier), or when two known bounds within the lane sum past
    /// it. A sum stays on the Int128 lane only where its bound proves the lane holds it, as a product does (<see cref="Product"/>): with no
    /// shift, an operand whose bound is the carrier's own (a 16-byte binary item, or no stated bound) makes the sum a 40-digit value of the
    /// wide form, so <c>X + 1</c> of the largest <c>PIC S9(31) COMP-5</c> value is one more than it and never the negative number the carrier wraps to
    /// (DOC-A.1-179).</summary>
    internal static ExactFacts Additive(ExactFacts a, ExactFacts b)
    {
        int s = Math.Max(a.Scale, b.Scale);
        int? precision = Carried(a, b, Math.Max(a.FractionPrecision, b.FractionPrecision));
        int knownDigits = a.Digits > 0 && b.Digits > 0 ? Math.Max(a.Digits + (s - a.Scale), b.Digits + (s - b.Scale)) + 1 : 0;
        if (a.Lane == NumericLane.Wide || b.Lane == NumericLane.Wide)
        {
            int wideDigits = Math.Max(DigitBound(a) + (s - a.Scale), DigitBound(b) + (s - b.Scale)) + 1;
            return wideDigits <= CobolWide.MaxDigits ? new(NumericLane.Wide, s, wideDigits, precision) : ExactFacts.RunTimeScaled;
        }
        bool alignmentLeavesLane = AlignmentLeavesLane(a.Scale != s || b.Scale != s,
            Math.Max(DigitBound(a) + (s - a.Scale), DigitBound(b) + (s - b.Scale)));
        bool knownSumLeavesLane = knownDigits > PicInfo.ScaledCarrierDigits && a.Digits <= PicInfo.ScaledCarrierDigits
            && b.Digits <= PicInfo.ScaledCarrierDigits;
        if (alignmentLeavesLane || knownSumLeavesLane) return ExactFacts.RunTimeScaled;
        int bound = Math.Max(DigitBound(a) + (s - a.Scale), DigitBound(b) + (s - b.Scale)) + 1;
        return new(bound <= PicInfo.ScaledCarrierDigits ? NumericLane.Scaled : NumericLane.Wide, s, bound, precision);
    }

    /// <summary>The negation of an exact operand (<c>NumericRenderer.Negate</c>): its own form, except that a value whose bound is the
    /// <see cref="Int128"/> carrier's own is negated on the wide form, because the carrier holds -2^127 and not 2^127.</summary>
    internal static ExactFacts Negation(ExactFacts x) =>
        x.Lane == NumericLane.Scaled && DigitBound(x) > PicInfo.ScaledCarrierDigits ? new(NumericLane.Wide, x.Scale, DigitBound(x), x.Precision) : x;

    /// <summary>Does aligning exact operands to their common scale leave the Int128 lane? Only when the
    /// alignment shifts an operand (<paramref name="shifted"/>; with no shift it is the identity) and the widest aligned operand
    /// (<paramref name="alignedBound"/>: an operand's <see cref="DigitBound"/> plus the scale gap it is shifted by) passes the lane's 38
    /// digits. An operand of no stated bound is counted at its 39-digit carrier, so any shift beside one leaves the lane. The one
    /// statement of the rule: <see cref="Additive"/> asks it of a sum's two operands, and
    /// <see cref="IntrinsicCarrierRules.AlignmentMayLeaveCarrier"/> of a cross-aligning function's list with an operand of unknown bound.</summary>
    internal static bool AlignmentLeavesLane(bool shifted, int alignedBound) => shifted && alignedBound > PicInfo.ScaledCarrierDigits;

    /// <summary>A product of two exact operands (<c>NumericRenderer.Multiply</c>): the sum of the operands'
    /// digit bounds at the sum of their scales, on the Int128 lane while that bound fits it and neither operand is wide, else on the
    /// wide form while it fits that, else on the run-time-scaled exact form (a bound past 77 digits is not a value past them).</summary>
    internal static ExactFacts Product(ExactFacts a, ExactFacts b)
    {
        int digits = DigitBound(a) + DigitBound(b);
        int? precision = Carried(a, b, a.FractionPrecision + b.FractionPrecision);
        if (a.Lane == NumericLane.Wide || b.Lane == NumericLane.Wide || digits > PicInfo.ScaledCarrierDigits)
            return digits <= CobolWide.MaxDigits ? new(NumericLane.Wide, a.Scale + b.Scale, digits, precision) : ExactFacts.RunTimeScaled;
        return new(NumericLane.Scaled, a.Scale + b.Scale, digits, precision);
    }

    /// <summary>A nested quotient of two exact operands (<c>NumericRenderer.Divide</c>): the
    /// quotient truncated at the one working scale <c>w = </c><see cref="CobolNum.NestedQuotientScale"/><c>(receiver scale, operands'
    /// precision)</c>, with <see cref="QuotientDigitBound"/>'s bound: on the Int128 lane while that fits it and neither operand is wide,
    /// else on the wide form while both it and the divisor scaled up to the dividend fit that, else on the run-time-scaled exact form.
    /// Its precision is the operands' (never <c>w</c>, which would compound with depth).</summary>
    internal static ExactFacts NestedQuotient(ExactFacts a, ExactFacts b, int receiverScale)
    {
        int precision = Math.Max(a.FractionPrecision, b.FractionPrecision);
        int w = CobolNum.NestedQuotientScale(receiverScale, precision);
        int digits = QuotientDigitBound(a, b, w);
        bool wide = a.Lane == NumericLane.Wide || b.Lane == NumericLane.Wide;
        if (!wide && digits <= PicInfo.ScaledCarrierDigits) return new(NumericLane.Scaled, w, digits, precision);
        int divisorDigits = DigitBound(b) + Math.Max(0, a.Scale - b.Scale - w);
        if (digits <= CobolWide.MaxDigits && divisorDigits <= CobolWide.MaxDigits) return new(NumericLane.Wide, w, digits, precision);
        return ExactFacts.RunTimeScaled;
    }

    /// <summary>An exact base raised to a literal integer exponent <paramref name="n"/> at a compile-time scale (<c>NumericRenderer.Power</c>): for n ≥ 1 over a base on the Int128 lane or the wide form whose digit bound is stated and whose power's
    /// bound (base digits × n) fits the wide form, the base itself for n = 1 and otherwise the value at scale base scale × n, digit
    /// bound base digits × n and precision base precision × n, on the lane <see cref="Product"/> gives the same product; null for every other power, which the run-time-scaled exact form takes.</summary>
    internal static ExactFacts? LiteralPower(ExactFacts @base, Int128 n)
    {
        if (n < 1 || @base.Digits <= 0 || @base.Lane is not (NumericLane.Scaled or NumericLane.Wide)
            || (long)@base.Digits * (long)n > CobolWide.MaxDigits) return null;
        if (n == 1) return @base;
        int k = (int)n;
        var lane = @base.Lane == NumericLane.Wide || @base.Digits * k > PicInfo.ScaledCarrierDigits ? NumericLane.Wide : NumericLane.Scaled;
        return new(lane, @base.Scale * k, @base.Digits * k, @base.Precision is null ? null : @base.FractionPrecision * k);
    }
}

/// <summary>The facts of an exact-lane value the digit law reads and answers: its carrier
/// (<see cref="NumericLane.Scaled"/>, <see cref="NumericLane.Wide"/>, or <see cref="NumericLane.Exact"/> for the run-time-scaled form,
/// whose scale and bound only the run time knows), its scale, its digit bound as stated (0 = none, <see cref="NumericLanes.DigitBound"/>
/// reads the carrier's), and its fraction precision (null = its scale; <c>NumX.Precision</c>).</summary>
internal readonly record struct ExactFacts(NumericLane Lane, int Scale, int Digits, int? Precision)
{
    /// <summary>The run-time-scaled exact form (<c>CobolExact</c>): no compile-time scale, bound or precision.</summary>
    public static ExactFacts RunTimeScaled => new(NumericLane.Exact, 0, 0, null);

    /// <summary>The fraction digits the value carries: its precision, else its scale (<c>NumX.FractionPrecision</c>).</summary>
    public int FractionPrecision => Precision ?? Scale;
}
