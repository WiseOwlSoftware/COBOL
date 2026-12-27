// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Intrinsics;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The bodies on the scaled Int128 carrier (<see cref="NumericRecipe.Scaled"/>), each function's with its arguments taken its own
/// way.</summary>
/// <remarks>The five unary exact arms (ABS, SIGN, INTEGER, INTEGER-PART, FRACTION-PART) take an unsigned-wide argument on its own lane:
/// <see cref="FunctionNumericArguments.Arg"/> passes it unlanded, and a U-named runtime twin (named, never overloaded: an int literal converts to both Int128
/// and UInt128) gives the result without narrowing; ABS of an unsigned operand is the operand itself.</remarks>
internal sealed class ScaledFunctionRenderer(EmitContext ctx, NumericRenderer num, FunctionNumericArguments numbers, FunctionTextArguments texts,
    FunctionSettings settings)
{
    /// <summary>The numeric arguments, which the recipe table's bodies take.</summary>
    internal FunctionNumericArguments Numbers => numbers;

    /// <summary>The character arguments, which the recipe table's bodies take.</summary>
    internal FunctionTextArguments Texts => texts;

    /// <summary>The program's settings, which the recipe table's bodies pass on.</summary>
    internal FunctionSettings Settings => settings;

    /// <summary>The value on the scaled Int128 carrier.</summary>
    internal NumX RenderScaled(BoundIntrinsicCall ic) => FunctionRecipes.Recipe(ic.Sig.Id) is NumericRecipe { Scaled: { } body }
        ? body(this, ic)
        : new NumX(K.Loud(NumNodes.Long, $"FUNCTION {ic.Sig.Name} (no numeric render recipe)"), 0);

    /// <summary>SIGN (§2023:15.81): the sign, whatever the argument's scale.</summary>
    internal NumX SignScaled(BoundIntrinsicCall ic)
    {
        NumX a = numbers.Arg(ic, 0);
        return new NumX(Body(a.Carrier is UnsignedWideCarrier ? IntrinsicBody.SignOfU : IntrinsicBody.SignOf, a.Node), 0);
    }

    /// <summary>INTEGER (§2023:15.44), a floor, and INTEGER-PART (§2023:15.49), a truncation, to scale 0.</summary>
    internal NumX IntegralScaled(BoundIntrinsicCall ic, RuntimeBody body)
    {
        NumX a = numbers.Arg(ic, 0);
        NumX whole = a.Carrier is UnsignedWideCarrier
            ? new NumX(Body(IntrinsicBody.IntegerPartU, a.Node, Int(a.Scale)), new UnsignedWideCarrier(0))
            : new NumX(Body(body, a.Node, Int(a.Scale)), 0);
        // The returned VALUE is contained in the intermediate, the argument is not: INTEGER has no equivalent arithmetic expression
        // (§2023:15.44.4 RV1), so its argument is taken whole, and under a standard mode the greatest integer it gives is held in the mode's
        // intermediate (§2023:15.4.1), which rounds one of more digits than it holds. (INTEGER-PART of such an argument is RenderDec's.)
        return num.StandardDecimal && num.LiftRounds(a.Carrier) ? new NumX(num.DecOperandNode(whole), new SdidiCarrier()) : whole;
    }

    /// <summary>ABS (§2023:15.7), at the argument's own scale.</summary>
    internal NumX AbsScaled(BoundIntrinsicCall ic)
    {
        NumX a = numbers.Arg(ic, 0);
        // |U| is U itself (an unsigned operand is never negative): no call, the operand passes on its own lane.
        return a.Carrier is UnsignedWideCarrier ? a : new NumX(Body(IntrinsicBody.AbsScaled, a.Node), a.Scale);
    }

    /// <summary>FRACTION-PART (§2023:15.42), at the argument's own scale.</summary>
    internal NumX FractionPartScaled(BoundIntrinsicCall ic)
    {
        NumX a = numbers.Arg(ic, 0);
        return new NumX(Body(a.Carrier is UnsignedWideCarrier ? IntrinsicBody.FractionPartU : IntrinsicBody.FractionPart, a.Node, Int(a.Scale)), a.Scale);
    }

    /// <summary>MOD (§2023:15.64), the floored modulus, and REM (§2023:15.77), the truncated remainder, at the common scale.</summary>
    internal NumX PairScaled(BoundIntrinsicCall ic, RuntimeBody body)
    {
        NumX a = numbers.Arg(ic, 0), b = numbers.Arg(ic, 1);
        int s = Math.Max(a.Scale, b.Scale);
        return new NumX(Body(body, NumericRenderer.AlignNode(a, s), NumericRenderer.AlignNode(b, s)), s);
    }

    /// <summary>MAX and MIN of numbers.</summary>
    /// <remarks>
    /// MAX/MIN are pure selection (§2023:15.59.4/§2023:15.63.4: the returned value is the CONTENT of an argument),
    /// no alignment at all: the §2023:8.8.4.2 comparison is CobolNum.Compare's exact
    /// non-widening compare over each argument at its own scale, and only the one selected value
    /// rescales (escape-checked) to the common scale. Aligning every argument first would wrap silently at 39 aligned
    /// digits, so that MIN of two positive arguments could return a negative value, the content of no argument.
    /// </remarks>
    internal NumX SelectionScaled(BoundIntrinsicCall ic, RuntimeBody body)
    {
        var (vals, scales, s) = numbers.RawArgPairs(ic);
        // The selected VALUE reaches a receiver with every digit it has. The result scale
        // is the common argument scale s, widened to the receiver's own scale and capped at the receiver's
        // Int128 headroom (ReceiverContext.WorkingScale), never the receiver's scale alone: landing the
        // selected value at a coarser receiver scale would truncate it there first and the receiver's ROUNDED
        // phrase would then round the truncation, so that MAX(0.12345 0.1) into PIC 9V99 ROUNDED MODE
        // AWAY-FROM-ZERO would store 0.12 where §2023:14.7.4.3 GR3 owes the one rounding of 0.12345, 0.13: the same
        // reference giving a different value to a different receiver, which §2023:15.59.4 RV1 ("the content of the
        // argument-1 having the greatest value") does not allow. The receiver-bound result keeps the
        // store-cap (§2023:14.9.25.4 GR6 high-order truncation semantics, the receiver's own capacity finishing
        // the job). A selection whose common scale s exceeds the receiver's headroom never reaches this arm:
        // the carrier law routes it to the exact values, so the cap below never cuts a digit of
        // the selected value (the cap would truncate it before the receiver's ROUNDED phrase), and neither does a
        // list whose common scale may take the selected value past the Int128 carrier. A
        // receiverless/float context keeps the common scale, where a capped value inside a comparison would silently
        // compare the wrong number (a receiver-blind scale is wrong in both directions). A floating-point edited receiver is the
        // float context too: its Scale is only the mask's hint (ReceiverContext.RoundsAtItsScale).
        bool store = num.Receiver.RoundsAtItsScale;
        int to = store ? num.Receiver.WorkingScale(s) : s;
        return new NumX(Body(body, Int(to), Flg(store), vals, scales), to);
    }

    /// <summary>ORD-MAX and ORD-MIN (§2023:15.71, §2023:15.72): the 1-based ordinal, the first of equals. Arguments compared as strings are
    /// compared under the program collating sequence.</summary>
    internal NumX OrdinalScaled(BoundIntrinsicCall ic, RuntimeBody body, RuntimeBody ofStrings)
    {
        if (ic.ComparesStrings) return new NumX(Body(ofStrings, [.. settings.Collate(ic), .. texts.StrArgList(ic)]), 0);
        // Pure selection with no result rescale: every legal argument list has its defined ordinal
        // (an aligned comparison would wrap at 39 aligned digits and pick the wrong argument).
        var (vals, scales, _) = numbers.RawArgPairs(ic);
        return new NumX(Body(body, vals, scales), 0);
    }

    /// <summary>SUM (§2023:15.88) and RANGE (§2023:15.76) at the common scale; MEDIAN and MIDRANGE (§2023:15.61, §2023:15.62) one place further
    /// (<paramref name="halved"/>), where the halving is exact (×10/2).</summary>
    /// <remarks>They ADD, so the arguments are aligned, escape-CHECKED both at the per-argument alignment (<c>Align</c> emits
    /// <c>RescaleEscape</c>) AND across the accumulation itself (<c>NumericResults.SizeEscape</c>): every step past the Int128 intermediate is the
    /// size-error condition, never a wrap. They are taken here under NATIVE arithmetic only: under a standard mode a function that
    /// cross-aligns is on the SDIDI (<see cref="ValueShapes.StandardValueIsTheSdidiBodys"/>), where §2023:15.4.1 r1 admits no approximation at all.</remarks>
    internal NumX AlignedScaled(BoundIntrinsicCall ic, RuntimeBody body, bool halved = false)
    {
        var (argList, s) = numbers.AlignedArgs(ic);
        return new NumX(Body(body, argList), halved ? s + 1 : s);
    }

    /// <summary>TEST-NUMVAL (§2023:15.93): 0, the position of the first error, or LENGTH + 1. The digit cap of the TEST functions depends on the
    /// arithmetic mode (§2023:15.93.4 RV1b notes 2 and 4, §2023:15.94, §2023:15.95; <see cref="FunctionSettings.DigitCapFlag"/>).</summary>
    internal NumX TestNumval(BoundIntrinsicCall ic) =>
        new(BodyN(IntrinsicBody.TestNumval, [texts.Str(ic.Args[0])], settings.CommaFlag, settings.DigitCapFlag, settings.NumvalSpacesFlag), 0);

    /// <summary>TEST-NUMVAL-C. The LOCALE form mirrors NUMVAL-C's (§2023:15.94.3 AR1 imports §2023:15.68.3 whole).</summary>
    internal NumX TestNumvalC(BoundIntrinsicCall ic) => ic.LocaleWritten
        ? new NumX(BodyN(IntrinsicBody.TestNumvalCLocale, [texts.Str(ic.Args[0]), settings.LocaleTagArg(ic)], FunctionSettings.AnycaseFlag(ic), settings.DigitCapFlag), 0)
        : new NumX(BodyN(IntrinsicBody.TestNumvalC, [texts.Str(ic.Args[0]), texts.Str(ic.Args[1])], settings.CommaFlag, FunctionSettings.AnycaseFlag(ic), settings.DigitCapFlag, settings.AnycaseClassification(ic),
            Flag("contentUnrestricted", ic.CurrencyContentUnrestricted)), 0);

    /// <summary>The argument rule of the NUMVAL or NUMVAL-C reference <paramref name="numval"/>, asked as TEST-NUMVAL or TEST-NUMVAL-C answers it for the same
    /// arguments under the same edition, arithmetic and SPECIAL-NAMES clauses: 0 when the argument is acceptable (§2023:15.93.4 RV1, §2023:15.94.4 RV1). A screen item's
    /// consistency is this rule (§2023:14.9.1.4 GR20), and no site states it a second time.</summary>
    internal NumX ArgumentTestOf(BoundIntrinsicCall numval)
    {
        using var own = Own();
        return numval.Sig.Id switch
        {
            IntrinsicFunction.Numval => TestNumval(numval),
            IntrinsicFunction.NumvalC => TestNumvalC(numval),
            _ => throw new InvalidOperationException($"FUNCTION {numval.Sig.Name} is neither NUMVAL nor NUMVAL-C, so no TEST function states its argument rule"),
        };
    }

    internal NumX TestNumvalF(BoundIntrinsicCall ic) =>
        new(BodyN(IntrinsicBody.TestNumvalF, [texts.Str(ic.Args[0])], settings.CommaFlag, settings.DigitCapFlag, settings.ExponentRulesFlags, settings.CapacityExponentFlag), 0);

    /// <summary>FIND-STRING (§2023:15.37): the 1-based position of argument-2 in argument-1.</summary>
    /// <remarks>Argument-3 takes the wide intake: §2023:15.37.3 AR3 places no value constraint and §2023:15.37.4 RV2/r3 answer for every integer:
    /// ignore that many matches, else 0. Past every match the answer is 0 however large the count, so a binary64 past the carrier is
    /// clamped.</remarks>
    internal NumX FindString(BoundIntrinsicCall ic) =>
        new(BodyN(IntrinsicBody.FindString, [texts.StrBeside(ic, ic.Args[0]), texts.StrBeside(ic, ic.Args[1]), Flg(ic.FindLast),
            ic.Args.Count > 2 ? numbers.IntArgWideSaturating(ic, 2, refused: long.MaxValue) : K.W(Int(0)), Flg(ic.Anycase)], settings.AnycaseClassification(ic)), 0);

    /// <summary>LENGTH and BYTE-LENGTH over a variable-length group's current-extent image (§2023:15.50.4 RV7, §2023:15.14.4 RV6): the same string
    /// DISPLAY shows (A.1 item 57), whose storage characters are bytes; null for another argument.</summary>
    private NumX? LengthOfCurrentImage(BoundIntrinsicCall ic) => ic.OverCurrentImage && ic.Args[0] is BoundFieldOperand { Place: { } group }
        ? new NumX(Body(IntrinsicBody.ByteLength, ctx.RequiredTree(nameof(ScaledFunctionRenderer)).Places.CurrentImage(group, transfer: true, $"FUNCTION {ic.Sig.Name} of")), 0)
        : null;

    /// <summary>The length argument-1's description gives, after the tests of its subscripts; null when the length is read from the item.</summary>
    private NumX? DescribedLength(BoundIntrinsicCall ic) => ic.DescribedLength is { } length && ic.Args[0] is BoundFieldOperand { Place: { } item }
        ? new NumX(ctx.RequiredTree(nameof(ScaledFunctionRenderer)).Places.AfterBoundsTests(item, length), 0)
        : null;

    /// <summary>LENGTH of an argument whose length the run time knows (§2023:15.50).</summary>
    internal NumX Length(BoundIntrinsicCall ic)
    {
        if (DescribedLength(ic) is { } described) return described;
        if (LengthOfCurrentImage(ic) is { } image) return image;
        // (A group with a runtime length, an OCCURS DEPENDING table, dynamic-length items or
        // dynamic-capacity tables beneath it, never arrives here: the binder's VariableLengthGroupSum
        // builds the §2023:15.50.4 RV4b/r7 expression, whose ODO part is a BoundOdoExtent.)
        // r6, a national DYNAMIC LENGTH item's CURRENT length in bytes (the storage image); every other
        // runtime shape (a ref-mod view, an ANY LENGTH / dynamic-length alphanumeric item, a nested
        // string-function result) is the character-position count over the string image.
        if (ic.LengthInBytes && ic.Args[0] is BoundFieldOperand { Place: { } lp })
            return new NumX(Body(IntrinsicBody.ByteLength, texts.StorageOf(lp)), 0);
        return new NumX(Body(IntrinsicBody.Length, texts.Str(ic.Args[0])), 0);
    }

    /// <summary>BYTE-LENGTH of an argument whose length the run time knows (§2023:15.14).</summary>
    internal NumX ByteLength(BoundIntrinsicCall ic)
    {
        if (DescribedLength(ic) is { } described) return described;
        if (LengthOfCurrentImage(ic) is { } image) return image;
        if (ic.Args[0] is BoundFieldOperand { Place: { } bp })
            return new NumX(Body(IntrinsicBody.ByteLength, texts.StorageOf(bp)), 0);
        // A nested function result is not storage the renderer can slice; its string image is the value's
        // characters, and the BYTES those occupy follow its §2023:15.2 category: a national
        // result is 2 bytes per position (D-N1), a boolean result (implicit usage bit, §2023:15.2 GR2) packs 8
        // positions per byte and rounds up (§2023:15.14.4 RV4), an alphanumeric one is 1 byte per position.
        return new NumX(Body(
            OperandClass.OperandCategory(ic.Args[0]) switch
            {
                PicCategory.National => IntrinsicBody.ByteLengthNational,
                PicCategory.Boolean => IntrinsicBody.ByteLengthBoolean,
                _ => IntrinsicBody.ByteLength,
            }, texts.Str(ic.Args[0])), 0);
    }

    /// <summary>TEST-DATE-YYYYMMDD and TEST-DAY-YYYYDDD (§2023:15.90, §2023:15.91): the verdict chain year, month, day, at scale 0.</summary>
    /// <remarks>
    /// The wide intake (<see cref="FunctionNumericArguments.IntArgWideSaturating"/>), because the two functions are total:
    /// §2023:15.90.3 AR1 / §2023:15.91.3 AR1 constrain nothing but integer-ness and r1a is a catch-all, which is also
    /// why a binary64 past the Int128 carrier may be clamped here: the verdict past the window never varies.
    /// </remarks>
    internal NumX TestDate(BoundIntrinsicCall ic, RuntimeBody body) => new(DateB(body, numbers.IntArgWideSaturating(ic, 0)), 0);

    /// <summary>The date conversions (§2023:15.22, §2023:15.24, §2023:15.46, §2023:15.47).</summary>
    /// <remarks>
    /// Date/time conversions (§2023:15.22/24/46/47; integer date form §2023:15.5.2). These four keep the narrow
    /// §2023:15.3 landing: §2023:15.5.2 bounds the integer date form (1601-01-01 onward), so an argument the body
    /// cannot represent really is an incorrect value and EC-ARGUMENT-FUNCTION is the standard's answer,
    /// the exact opposite of the TEST- validators above.
    /// The 1989 module's form has no upper bound on the year (BoundIntrinsicCall.IntegerDateFormUnbounded).
    /// </remarks>
    internal NumX DateConversion(BoundIntrinsicCall ic, RuntimeBody body) =>
        new(DateN(body, [numbers.IntArg(ic, 0)], Flag("unbounded", ic.IntegerDateFormUnbounded)), 0);

    /// <summary>The windowed years (§2023:15.23, §2023:15.25, §2023:15.100): integer results.</summary>
    /// <remarks>
    /// The Y2K windowing trio (§2023:15.23/§2023:15.25/§2023:15.100), integer results; the optional trailing
    /// argument-2 (a SIGNED offset) / argument-3 are the runtime's to supply when omitted, one overload per count of
    /// arguments (50 / the execution-time year), so only the present arguments render.
    /// </remarks>
    internal NumX WindowedYear(BoundIntrinsicCall ic, RuntimeBody body) =>
        new(DateB(body, [.. Enumerable.Range(0, ic.Args.Count).Select(i => numbers.IntArg(ic, i))]), 0);

    /// <summary>COMBINED-DATETIME (§2023:15.17): argument-1 + argument-2 / 100000.</summary>
    internal NumX CombinedDatetime(BoundIntrinsicCall ic)
    {
        // Argument-2 is taken exactly, never landed. §2023:15.17.3 AR2 requires only
        // "standard numeric time form", which §2023:15.5.5 defines by magnitude (no fraction-digit limit)
        // so a receiver-derived working scale has nothing to round to. A Dec/float argument-2 never reaches here at all: it
        // is claimed by RenderDec's own arm, which is what lets this arm consume the operand at its own scale. A
        // standard mode never does either: there the value is the §2023:15.17.4 RV1 expression evaluated in the intermediate
        // (§2023:15.4.1 RV1), whose addition rounds a date beside more than 27 fraction digits (ValueShape.Other).
        // The unsigned-wide lane enters the Int128 runtime parameter through the one funnel: a 16-byte unsigned
        // COMP-5 argument-2 is a `UnsignedWideCarrier` (UInt128), which converts to no Int128 parameter, and
        // §2023:15.17.3 AR2 admits such an argument (it constrains the value, never the USAGE). SecondsArg takes FORMATTED-TIME's seconds the same way.
        NumX t = NumericRenderer.DeU(numbers.RawArg(ic, 1));
        // A trailing-P argument (negative scale) is whole seconds first (the runtime's WholeSecondsAtScale), so
        // the exact result is read at max(scale, 0) + 5. The seven integer digits of the last integer date (§2023:15.5.2) stand
        // beside those fraction digits: past the carrier's 38 the exact value is formed at its own run-time scale instead
        // (seconds PIC V9(31) beside a date is 43 digits).
        EmitExpr[] args = [numbers.IntArg(ic, 0), t.Node, Int(t.Scale)];
        const int integerDateDigits = 7;
        int scale = Math.Max(0, t.Scale) + 5;
        return scale + integerDateDigits <= PicInfo.ScaledCarrierDigits
            ? new NumX(DateN(DateBody.CombinedDatetime, args, settings.LeapSecondFlag), scale)
            : new NumX(DateN(DateBody.CombinedDatetimeWhole, args, settings.LeapSecondFlag), new ExactCarrier());
    }

    /// <summary>SECONDS-FROM-FORMATTED-TIME (§2023:15.79), at the format's fractional-second count.</summary>
    internal NumX SecondsFromFormattedTime(BoundIntrinsicCall ic)
    {
        if (ic.Args[0] is not BoundStringLiteral fmt)
            return new NumX(K.Loud(NumNodes.Long, "FUNCTION SECONDS-FROM-FORMATTED-TIME requires a literal time format (§2023:15.79.3 AR1)"), 0);
        int fsc = DateTimeFunctions.FormatFractionDigits(fmt.Value);       // compile-time: the one format analyzer
        return new NumX(DateN(DateBody.SecondsFromFormattedTime, [texts.Str(ic.Args[0]), texts.Str(ic.Args[1]), Int(fsc)], settings.LeapSecondFlag), fsc);
    }
}
