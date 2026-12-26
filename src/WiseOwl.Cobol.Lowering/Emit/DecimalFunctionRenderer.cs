// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>A call whose value is formed exactly past the scaled carrier: on the SDIDI, the exact wide form or the run-time-scaled exact form
/// (<see cref="NumericRecipe"/>'s bodies of those carriers), and the content a selection returns.</summary>
internal sealed class DecimalFunctionRenderer(EmitContext ctx, NumericRenderer num, FunctionArgumentLists lists, FunctionNumericArguments numbers,
    FunctionTextArguments texts, FunctionSettings settings)
{
    /// <summary>E, PI, EXP and EXP10 under a standard arithmetic mode (<see cref="OnStandardExpression"/>).</summary>
    internal NumX RenderStandardExpression(BoundIntrinsicCall ic) =>
        new((FunctionRecipes.Numeric(ic).StandardExpression ?? throw FunctionRecipes.NoBody(ic, "standard-mode expression"))(this, ic), new SdidiCarrier());

    /// <summary>EXP under a standard mode (§2023:15.34.4 RV1): the power of FUNCTION E, which ARITHMETIC IS STANDARD holds as a standard intermediate data
    /// item.</summary>
    internal EmitExpr PowerOfE(BoundIntrinsicCall ic) =>
        Power(num.StandardIntermediate ? K.DecToSidi(K.DecE(), num.IntermediateModeNode) : K.DecE(), ic);

    /// <summary>EXP10 under a standard mode (§2023:15.35.4 RV1).</summary>
    internal EmitExpr PowerOfTen(BoundIntrinsicCall ic) => Power(K.DecFrom(Int(10), 0), ic);

    private EmitExpr Power(EmitExpr @base, BoundIntrinsicCall ic) =>
        K.DecPow(@base, numbers.DecArg(ic, 0), num.IntermediateModeNode, num.StandardIntermediate);

    /// <summary>The value on the function's SDIDI body for the arithmetic mode (<see cref="OnSdidi"/>), which lands at the receiver ONCE: under a
    /// standard mode the equivalent expression evaluated on the SDIDI (§2023:15.4.1 RV1), under native arithmetic the exact arguments' value.</summary>
    internal NumX RenderDec(BoundIntrinsicCall ic, bool standard) =>
        Sdidi(ic, (standard ? FunctionRecipes.Numeric(ic).StandardSdidi : FunctionRecipes.Numeric(ic).NativeSdidi) ?? throw FunctionRecipes.NoBody(ic, standard ? "standard-mode SDIDI" : "native SDIDI"),
            NumericProfiles.Required(ic.Sig.Id).SdidiResultFor(standard));

    /// <summary>The value of <paramref name="body"/> (<see cref="NumericRecipe.NativeSdidi"/>, <see cref="NumericRecipe.StandardSdidi"/>)
    /// over <paramref name="ic"/>'s arguments, on the carrier <paramref name="result"/> names.</summary>
    /// <remarks>
    /// <para>The NUMVAL family: the ONE positional scan's (sign, unscaled, frac[, exp]) lifted to the SDIDI exactly at the parsed scale —
    /// no working scale, no receiver. ⛔ NUMVAL and NUMVAL-C reach this body in EVERY arithmetic mode (§2023:15.67.4 RV1 /
    /// §2023:15.68.4 RV1 fix the value with no mode qualification, and §2023:15.4.1's "unless otherwise specified in the function
    /// definition" is what makes that binding under native too), so the digit cap is 31 or 34 by the MODE and is passed explicitly
    /// whenever it is not the family's default — exactly as the TEST- twins receive it, so the scan's r1b sub-note-4 verdict and the value
    /// agree on the same number. NUMVAL-F is the third member: its §2023:15.69.4 RV2 grants native arithmetic an
    /// approximation, and the implementor's determination is r3's exact value, so it cannot depend on the receiver that lands it or on the
    /// channel that reads it. NUMVAL-C's LOCALE form is needed in every mode or --arithmetic standard is silently wrong (indexing the absent
    /// ic.Args[1]: no argument-2 is injected under LOCALE), and at COBOL-85 argument-2's content is not screened
    /// (BoundIntrinsicCall.CurrencyContentUnrestricted).</para>
    /// <para>COMBINED-DATETIME (§2023:15.17.4 RV1's EAE <c>argument-1 + (argument-2 / 100000)</c>): the one §2023:15.4.1 r1
    /// function whose argument-1 stays on the landing intake. Argument-2 carries no fraction-digit limit (§2023:15.17.3 AR2 → §2023:15.5.5's
    /// magnitude-only "standard numeric time form"), so a landing at max(receiver scale, 6) would truncate it and the function would stop equalling
    /// its own EAE; argument-1 keeps the NARROW intake because §2023:15.5.2 genuinely bounds the integer date form.</para>
    /// <para>⛔ UNDER NATIVE ARITHMETIC THE ARGUMENTS ENTER AS THEIR EXACT VALUES (DOC-A.1-123). The native bodies
    /// are reached when an argument is SDIDI-carried (a NUMVAL value, an approximation), an argument expression the exact wide lane could
    /// not take (beside an SDIDI or binary64, or past 77 digits), a 39-digit container, or a list whose alignment may leave the carrier.
    /// There §2023:8.8.1.3 leaves the method to the implementor and §2023:15.4.1 the value ("an implementor-defined approximation of the value
    /// of that expression"), and CLAUDE.md rule 1 sends that latitude to GnuCOBOL, which evaluates from the exact arguments: each body forms
    /// the value from CobolExact intakes and rounds it ONCE (CobolIntrinsics.ExactValue.cs). The SDIDI bodies took each wide argument as its
    /// 34-digit image and rounded every step: ORD-MAX (P - 1, P, NUMVAL ("2")) of a 39-digit P answered 1 although IF P - 1 &lt; P is true,
    /// MOD (P, 2 ** 10) answered 0 for 999, and VARIANCE (P, P - 1) 10^10 for 0.25. Under a standard mode the SDIDI evaluation IS the
    /// value (§2023:8.8.1.5.2 GR1 rounds each operand, §2023:15.4.1 1) equates the expression), so those keep the Dec bodies.</para>
    /// <para>⛔ A SELECTION RETURNS THE SELECTED ARGUMENT'S CONTENT, WHOLE: §2023:15.59.4 RV1 "the content of the argument-1
    /// having the greatest value", §2023:15.63.4 RV1, §2023:15.61.1. The selected value is an EXACT value (ExactCarrier), not an SDIDI content:
    /// a float item's expansion (DP = 2.5E+40 is 25000000000000000155002161260194579873792) keeps all 41 digits to its receiver, where the
    /// SDIDI's 34 stored 00000 for 73792.</para>
    /// <para>⛔ A MEDIAN DECIDES ITS PARITY, ITS MIDDLE PAIR AND THEIR KINDS AT RUN TIME. An odd count selects
    /// (§2023:15.61.4 RV1, the exact lane keeps the selected argument's own kind); an even count is the mean of the two middle values
    /// (§2023:15.61.4 RV2), a new value that is the binary64 mean when a MIDDLE value is binary64 (DOC-A.1-92b), as the float lane forms it
    /// for a count the binder knows (IntrinsicCarrierRules.ReturnsMeanOfMiddlePair), and the exact mean when both are fixed-point. Which
    /// values are the middle pair is a run-time fact, and so is the kind of a nested selection's returned content (MAX (F M2) returns F's or
    /// M2's), so the body reads each middle's binary64-ness off its exact value (CobolExact.TryBinary64), never off the written operands.</para>
    /// <para>⛔ VARIANCE, STANDARD-DEVIATION, PRESENT-VALUE AND ANNUITY DECIDE THEIR KIND AT RUN TIME TOO (DOC-A.1-92b): an
    /// argument that is a nested selection may have returned a float item's content, so the body reads the arguments' binary64-ness off
    /// their exact values (CobolExact.TryBinary64) and returns the binary64 of <c>VARIANCE (F M)</c> as the SUM family does, else
    /// the exact value rounded once. The value is a run-time-scaled exact one that its consumer reads as the SDIDI image it lowers to.</para>
    /// </remarks>
    private NumX Sdidi(BoundIntrinsicCall ic, SdidiBody body, SdidiResult result)
    {
        EmitExpr mode = num.IntermediateModeNode, arithmetic = num.DecArithmeticNode;
#pragma warning disable CS8524 // every member is named
        EmitExpr call = body.Intake switch
        {
            SdidiIntake.Numval => BodyN(body.Body, [texts.Str(ic.Args[0])], settings.CommaFlag, settings.DigitCapFlag, settings.NumvalSpacesFlag),
            SdidiIntake.NumvalC when ic.LocaleWritten => BodyN(body.LocaleBody!.Value, [texts.Str(ic.Args[0]), settings.LocaleTagArg(ic)], FunctionSettings.AnycaseFlag(ic), settings.DigitCapFlag),
            SdidiIntake.NumvalC => BodyN(body.Body, [texts.Str(ic.Args[0]), texts.Str(ic.Args[1])], settings.CommaFlag, FunctionSettings.AnycaseFlag(ic), settings.DigitCapFlag, settings.AnycaseClassification(ic),
                Flag("contentUnrestricted", ic.CurrencyContentUnrestricted)),
            SdidiIntake.NumvalF => BodyN(body.Body, [mode, texts.Str(ic.Args[0])], settings.CommaFlag, settings.DigitCapFlag, settings.ExponentRulesFlags),
            SdidiIntake.CombinedDatetime => DateN(body.Body, [arithmetic, numbers.IntArg(ic, 0), numbers.DecArg(ic, 1)], settings.LeapSecondFlag),
            SdidiIntake.Dec => Body(body.Body, numbers.DecArg(ic, 0)),
            SdidiIntake.ArithmeticDec => Body(body.Body, arithmetic, numbers.DecArg(ic, 0)),
            SdidiIntake.ArithmeticInt => Body(body.Body, arithmetic, numbers.IntArgWideSaturating(ic, 0)),
            SdidiIntake.Int => Body(body.Body, numbers.IntArgWideSaturating(ic, 0)),
            SdidiIntake.Text => Body(body.Body, texts.Str(ic.Args[0])),
            SdidiIntake.ArithmeticText => Body(body.Body, arithmetic, texts.Str(ic.Args[0])),
            SdidiIntake.ArithmeticDecPair => Body(body.Body, arithmetic, numbers.DecArg(ic, 0), numbers.DecArg(ic, 1)),
            SdidiIntake.DecList => Body(body.Body, numbers.DecArgList(ic)),
            SdidiIntake.ArithmeticDecList => Body(body.Body, [arithmetic, .. numbers.DecArgList(ic)]),
            SdidiIntake.ArithmeticDecLeadTail => lists.LeadThenTail(ic, body.Body, [arithmetic], DecType, numbers.DecOf),
            SdidiIntake.ExactPair => Body(body.Body, numbers.ExactValueArg(ic, 0), numbers.ExactValueArg(ic, 1)),
            SdidiIntake.ExactList => Body(body.Body, numbers.ExactValueArgList(ic)),
            SdidiIntake.ModeExactList => Body(body.Body, [mode, .. numbers.ExactValueArgList(ic)]),
            SdidiIntake.ModeExactLeadTail => lists.LeadThenTail(ic, body.Body, [mode], ExactType, a => numbers.ExactValueOf(ic, a)),
            SdidiIntake.ModeExactThenDec => Body(body.Body, mode, numbers.ExactValueArg(ic, 0), numbers.DecArg(ic, 1)),
        };
        return result switch
        {
            SdidiResult.Sdidi => new NumX(call, new SdidiCarrier()),
            SdidiResult.Whole => new NumX(call, new ExactCarrier()),
            SdidiResult.Scalar => new NumX(call, 0),
        };
#pragma warning restore CS8524
    }

    /// <summary>⛔ A NATIVE CROSS-ALIGNING LIST THAT LEAVES THE Int128 CARRIER IS EVALUATED ON THE EXACT FAMILY'S WHOLE VALUE (also for a list whose arguments all have a bound): the arguments enter as their exact values and the sum,
    /// difference or halved sum is returned unrounded, for the receiver to round once (§2023:14.7.4.3). The SDIDI bodies round the value to
    /// 34 digits first, so SUM (FUNCTION INTEGER (A) F) of 10000 and .9999999999999999999999999999999 would store 10001.00000 where the
    /// Int128 body, the arithmetic expression and SUM (A F) give 10000.99999, and SUM (A B) ROUNDED of a 26-digit A and .004999999
    /// would store .01 where A + B stores .00 (§2023:15.4.1 leaves the approximation to the implementor; CLAUDE.md rule 1 sends it to
    /// GnuCOBOL, whose decimal temporary is exact). Null for a function this family does not cover.</summary>
    internal NumX RenderWholeAligned(BoundIntrinsicCall ic) =>
        Exact(FunctionRecipes.Numeric(ic).WholeAligned ?? throw FunctionRecipes.NoBody(ic, "whole-value"), numbers.ExactValueArgList(ic), null);

    /// <summary>
    /// ⛔ THE UNARY EXACT FAMILY ON THE RUN-TIME-SCALED EXACT VALUE: ABS, SIGN, INTEGER,
    /// INTEGER-PART and FRACTION-PART of an argument expression in which a wide value met an SDIDI operand (<c>ExactCarrier</c>) return
    /// their value on the same carrier (<c>NumericFunctions.AbsExact</c> and its siblings), which <c>NumericRenderer</c> settles at its
    /// public entry like a nested product; SIGN's −1/0/+1 is an integer. Their value is the argument's own digits, and the expression
    /// around the call keeps its other operands exact (<c>NumericRenderer.CombineCore</c>), so a body over the argument's 34-digit
    /// image made <c>FUNCTION INTEGER (P + FUNCTION NUMVAL ("0")) - P</c> of a 39-digit P the image's residue (99001 for 0). Every other function
    /// with such an argument has another body: a type-6 position took its integer already (<see cref="FunctionNumericArguments.RawWideArg"/>), and the
    /// selection, MOD/REM and statistics bodies take it exact on the SDIDI lane (<see cref="RenderDec"/>'s native arms over
    /// <see cref="FunctionNumericArguments.ExactValueArg"/>).
    /// </summary>
    internal NumX RenderExactUnary(BoundIntrinsicCall ic, NumX x)
    {
        RuntimeBody body = FunctionRecipes.Numeric(ic).ExactUnary ?? throw FunctionRecipes.NoBody(ic, "run-time-scaled exact");
#pragma warning disable CS8524 // every member is named
        return NumericProfiles.Required(ic.Sig.Id).Shape switch
        {
            ValueShape.Magnitude => Exact(body, [x.Node], x.Precision),
            ValueShape.Sign => new NumX(Body(body, x.Node), 0),
            ValueShape.Floor or ValueShape.Truncation => Exact(body, [x.Node], 0),
            ValueShape.Fraction => Exact(body, [num.IntermediateModeNode, x.Node], null),
            ValueShape.Modulus or ValueShape.Remainder or ValueShape.Selection or ValueShape.Ordinal or ValueShape.Middle or ValueShape.Midrange
                or ValueShape.Sum or ValueShape.Difference or ValueShape.Mean or ValueShape.Parse or ValueShape.Other => throw FunctionRecipes.NoBody(ic, "run-time-scaled exact"),
        };
#pragma warning restore CS8524
    }

    private static NumX Exact(RuntimeBody body, EmitExpr[] args, int? precision) =>
        new(Body(body, args), new ExactCarrier(precision));

    /// <summary>
    /// ⛔ THE EXACT FAMILY ON THE EXACT WIDE INTERMEDIATE (docs/CONFORMANCE.md DOC-A.1-123): under native arithmetic,
    /// a call with an argument expression past the <see cref="Int128"/> carrier (<c>WideCarrier</c>, kept by <see cref="FunctionNumericArguments.RawWideArg"/>)
    /// is evaluated on <c>CobolWide</c> (<c>CobolIntrinsics.Wide.cs</c>) and returns a <c>WideCarrier</c> where its value can be
    /// as wide as an argument, which <c>NumericRenderer</c> settles at its public entry like a nested product: rounded once into a
    /// fixed-point resultant, compared exactly by a relation, kept by a function above it, and lowered to the SDIDI otherwise.
    /// </summary>
    /// <remarks>
    /// <para>WHY. §2023:8.8.1.3 makes the method of evaluating "all integer and numeric functions" under native arithmetic the
    /// implementor's, and §2023:15.4.1 the returned value's characteristics; for that latitude CLAUDE.md rule 1 makes GnuCOBOL the
    /// answer, and its argument temporary is arbitrary-precision. The argument does not reach the function as its 34-digit
    /// round-to-odd image: that would make <c>ABS (BIG * BIG * K3)</c> show <c>…100000</c> for <c>…000999</c>, and MOD of it by 1000 0 for 999.</para>
    /// <para>WHEN (<see cref="FunctionCarrierLaw"/>, <see cref="OnWide"/>). Some argument is wide, or the value may pass the carrier of arguments that are not
    /// (<see cref="IntrinsicCarrierRules.ValueMayPassTheLane"/>), and none is an SDIDI, a binary64 or a run-time-scaled exact value (<c>ExactCarrier</c>, an
    /// expression in which a wide value met an SDIDI operand, whose scale no aligned body can know; a call with one
    /// returns its value on the SDIDI, and
    /// takes the wide argument there EXACTLY: <see cref="RenderDec"/>'s native arms over <see cref="FunctionNumericArguments.ExactValueArgList"/>,
    /// so ORD-MAX (P - 1, P, NUMVAL ("2")) is 2 and MOD (P, 2 ** 10) 999), and the arguments' digit bounds prove the WORK fits the wide
    /// form's 77 digits: each argument aligned to the common scale (its digits plus the scale gap), plus what the function adds to
    /// it (a digit per tenfold argument count for SUM, nine more for a table(ALL) argument, one for RANGE's difference and
    /// INTEGER's floor of a value with a fraction, two for MEDIAN's and MIDRANGE's exact halving one place further: <see cref="IntrinsicCarrierRules.WideWork"/>,
    /// the one bound). A call past that bound is formed exactly on the run-time-scaled exact form (<see cref="RenderPastWide"/>):
    /// the bound chooses between the two exact forms and never the carrier, so the bind-time prediction (<see cref="FunctionValueLane"/>) reads
    /// the call as exact without it.</para>
    /// <para>WHAT. Every exact-family arm of <see cref="RenderScaled"/> that takes a numeric argument has a body here:
    /// ABS, SIGN, INTEGER, INTEGER-PART and FRACTION-PART at the argument's
    /// own scale; MOD and REM over their type-6 integers; MAX, MIN, ORD-MAX, ORD-MIN, SUM, RANGE, MEDIAN and MIDRANGE over the
    /// arguments aligned to the common scale, exactly as the <c>…Scaled</c> bodies take them. A selection needs no
    /// receiver-headroom arm: its value reaches the receiver whole, rounded once by the settlement.</para>
    /// <para>INTAKE(ALIGNED) — each argument through <see cref="FunctionNumericArguments.RawWideArg"/> (a table(ALL) element directly: an element is a data
    /// item, never wide), aligned UP to the common scale on the wide form, which is exact: nothing is truncated or rounded.</para>
    /// </remarks>
    internal NumX RenderWide(BoundIntrinsicCall ic, int work)
    {
        RuntimeBody body = FunctionRecipes.Numeric(ic).Wide ?? throw FunctionRecipes.NoBody(ic, "wide");
        var xs = Enumerable.Range(0, ic.Args.Count).Select(i => numbers.ArgCarrier(ic, i, lowered: false)).ToList();
        int s = xs.Max(x => x.Scale);
        int one = xs[0].Scale;
        EmitExpr Aligned(int i) => NumericRenderer.WideAlignedNode(numbers.RawWideArg(ic, i), s);
        // A written argument is the one RawWideArg kept; an element of a table(ALL) argument is a data item, never wide.
        EmitExpr Element(BoundOperand a)
        {
            for (int i = 0; i < ic.Args.Count; i++)
                if (ReferenceEquals(ic.Args[i], a)) return Aligned(i);
            return NumericRenderer.WideAlignedNode(num.AsNum(a, numbers.NumericArgument), s);
        }
        EmitExpr[] List() => lists.ArgArray(ic, 0, WideType, Element) is { } array ? [array] : [.. xs.Select((_, i) => Aligned(i))];

#pragma warning disable CS8524 // every member is named
        return NumericProfiles.Required(ic.Sig.Id).Shape switch
        {
            ValueShape.Magnitude => Wide(body, [Aligned(0)], one, work),
            ValueShape.Sign => new NumX(Body(body, Aligned(0)), 0),
            // A negative scale (trailing P positions) is an integer already: its zeros are multiplied in (the work bound states them).
            ValueShape.Floor or ValueShape.Truncation => Wide(body, [Aligned(0), Int(one)], 0, work),
            ValueShape.Fraction => Wide(body, [Aligned(0), Int(one)], one, work),
            ValueShape.Modulus or ValueShape.Remainder => Wide(body, [Aligned(0), Aligned(1)], s, work),
            ValueShape.Selection or ValueShape.Sum or ValueShape.Difference => Wide(body, List(), s, work),
            ValueShape.Ordinal => new NumX(Body(body, List()), 0),
            // The one value that is not wide: the exact sum divided ONCE on the SDIDI, the value every other lane forms, returned as the
            // SDIDI the receiver then rounds once.
            ValueShape.Mean => new NumX(Body(body, [num.IntermediateModeNode, Int(s), .. List()]), new SdidiCarrier()),
            ValueShape.Middle or ValueShape.Midrange => Wide(body, List(), s + 1, work),
            ValueShape.Parse or ValueShape.Other => throw FunctionRecipes.NoBody(ic, "wide"),
        };
#pragma warning restore CS8524

        static NumX Wide(RuntimeBody body, EmitExpr[] args, int scale, int digits) =>
            new(Body(body, args), new WideCarrier(scale, Digits: digits));
    }

    /// <summary>⛔ A WIDE-FORM CALL WHOSE WORK PASSES THE WIDE FORM'S 77 DIGITS: its value formed EXACTLY from
    /// its exact arguments on the run-time-scaled exact form (<c>CobolExact</c>, which tries the value on the wide form and leaves it only
    /// where the value does), as an arithmetic expression past 77 digits is (<see cref="NumericLanes.Product"/>): SUM, RANGE, MEDIAN and
    /// MIDRANGE through their whole-value bodies (<see cref="RenderWholeAligned"/>, nothing rounded); MAX, MIN, ORD-MAX and ORD-MIN through
    /// their native exact-value selections (the selected content whole, an ordinal); MEAN through its native body, the exact sum divided once,
    /// the value its wide shape returns too; a unary function through its body over the run-time-scaled argument
    /// (<see cref="RenderExactUnary"/>; a negative scale multiplies its zeros in, so INTEGER of a 77-digit value at scale -3 needs 80);
    /// MOD and REM through their native exact-value bodies (<c>ModWhole</c>, <c>RemWhole</c>: the remainder of the exact type-6 integers returned
    /// unrounded for the receiver to round once, since a 34-digit image cuts a remainder as wide as the divisor; an integer intake
    /// at a negative scale states its zeros the same way).</summary>
    internal NumX RenderPastWide(BoundIntrinsicCall ic) =>
#pragma warning disable CS8524 // every member is named
        NumericProfiles.Required(ic.Sig.Id).Shape switch
        {
            ValueShape.Sum or ValueShape.Difference or ValueShape.Middle or ValueShape.Midrange => RenderWholeAligned(ic),
            ValueShape.Selection or ValueShape.Ordinal or ValueShape.Mean or ValueShape.Modulus or ValueShape.Remainder => RenderDec(ic, standard: false),
            ValueShape.Magnitude or ValueShape.Sign or ValueShape.Floor or ValueShape.Truncation or ValueShape.Fraction =>
                RenderExactUnary(ic, RunTimeScaled(numbers.RawWideArg(ic, 0))),
            ValueShape.Parse or ValueShape.Other => throw FunctionRecipes.NoBody(ic, "wide"),
        };
#pragma warning restore CS8524

    /// <summary>An exact argument on the run-time-scaled exact form (<c>CobolExact</c>), at its own precision.</summary>
    private static NumX RunTimeScaled(NumX x) => new(NumericRenderer.ExactOperandNode(x), new ExactCarrier(x.FractionPrecision));

    /// <summary>⛔ THE CONTENT A SELECTION RETURNS, ITS SIGN OVER A ZERO INCLUDED: MAX, MIN and an odd MEDIAN return "the content of the
    /// argument-1" they select (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.61.1), and a MOVE places the sign of that content in its
    /// receiver (§2023:14.9.25.4 GR6d.2.a). The scaled lanes return a value, which has one zero, so a call some argument of which
    /// can be a negative zero (<see cref="SendersSignStore.ReturnsNegativeZeroContent"/>) selects among exact values that keep the
    /// sign (<c>CobolExact.FromContent</c>) and returns the selected one whole; every other argument enters as it does the exact lane
    /// (<see cref="FunctionNumericArguments.ExactValueOf"/>), a nested selection by this same rule. Null when no argument needs it: a list of floating-point
    /// items returns the binary64 it selects, sign bit and all, on its own lane. MEDIAN of a number of arguments the compiler does not know
    /// keeps its own lane under a standard mode, whose even mean is that arithmetic's.</summary>
    internal NumX? SelectedContent(BoundIntrinsicCall ic)
    {
        if (!SelectsFixedNegativeZero(ic) || ic.Sig.Name is "MEDIAN" && ic.Args.Count % 2 == 0 && num.StandardDecimal) return null;
        using var own = Own();
        using var arithmetic = ctx.InOperationArithmetic(ic);
        EmitExpr[] list = lists.ArgArray(ic, 0, ExactType, a => ContentOf(ic, a)) is { } array ? [array] : [.. ic.Args.Select(a => ContentOf(ic, a))];
        return new NumX(ic.Sig.Name switch
        {
            "MAX" => Body(IntrinsicBody.MaxExact, list),
            "MIN" => Body(IntrinsicBody.MinExact, list),
            _ => Body(IntrinsicBody.MedianExact, [num.IntermediateModeNode, .. list]),
        }, new ExactCarrier());
    }

    private static bool SelectsFixedNegativeZero(BoundIntrinsicCall ic) =>
        SendersSignStore.ReturnsNegativeZeroContent(ic) && ic.Args.Any(a => a switch
        {
            BoundFieldOperand f => SendersSignStore.HoldsNegativeZero(f.Place.Item),
            BoundComputedOperand { Expr: BoundIntrinsicCall nested } => SelectsFixedNegativeZero(nested),
            _ => SendersSignStore.CanSendNegativeZero(a),
        });

    /// <remarks>INTAKE(EXACT) — an argument of <see cref="SelectedContent"/>, its sign over a zero kept.</remarks>
    private EmitExpr ContentOf(BoundIntrinsicCall ic, BoundOperand a) => a switch
    {
        BoundNumericLiteral literal when SendersSignStore.IsNegativeZero(literal.Text) => B.Call(RuntimeRefs.CobolExact.NegativeZero, null, Int(0)),
        BoundFieldOperand { Place: not TableAllPlace and { DenotedItem: not null } place } when SendersSignStore.HoldsNegativeZero(place.Item) =>
            B.Call(RuntimeRefs.CobolExact.FromContent, null, ctx.RequiredTree(nameof(DecimalFunctionRenderer)).Places.Read(place), Int(place.Item.Pic!.Scale),
                ctx.RequiredTree(nameof(DecimalFunctionRenderer)).Places.Profile(place.Item)),
        BoundComputedOperand { IsNumericFunctionValue: true, Expr: BoundIntrinsicCall nested } when SelectedContent(nested) is { } content => content.Node,
        _ => numbers.ExactValueOf(ic, a),
    };
}
