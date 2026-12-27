// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;

using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>A call whose value is formed in binary64 (<see cref="NumericRecipe.Binary64"/>, §2023:15.4.1): its argument run, the argument-domain screen
/// (§2023:15.3 AR14) and the landing of the result.</summary>
internal sealed class Binary64FunctionRenderer(EmitContext ctx, NumericRenderer num, FunctionArgumentLists lists, FunctionNumericArguments numbers, FunctionSettings settings)
{
    /// <summary>The §2023:15.4.1 floating-math family: arguments as doubles (through the one scaled→double
    /// conversion), the result landed by <see cref="RenderFloatNative"/> through the one FromDouble at the landing
    /// <see cref="ReceiverContext.FloatLanding"/> chooses (a final transfer into a fixed-point resultant: its scale and
    /// mode; any other shape: the binary64 stays), or converted into an SDIDI under a standard mode.</summary>
    internal NumX RenderFloat(BoundIntrinsicCall ic, Binary64Body body, bool approximation)
    {
        EmitExpr call = FloatBody(ic, body);
        // SIGN's binary64 twin returns the integer -1, 0 or +1 (§2023:15.81.4); it joins the binary64 lane by C#'s implicit long-to-double widening.
        if (call.Type is PrimitiveType { Kind: Primitive.Int64 }) call = B.Convert(call, NumNodes.Dbl, ConversionKind.NumericWiden);
        // Whether the binary64 is an engine approximation (the floating-math family, or a function of approximations only) is asked once, by the
        // rule the bind-time prediction asks too. A value derived from a float item's content (ABS, MAX, FRACTION-PART, SUM ... of it) is of the
        // kind its arguments give it (KindOf), and lands as an expression over them does (§2023:15.59.4 RV1 "the content of the argument", §2023:15.4.1).
        // The arithmetic mode is tested before the receiver shape. §2023:15.4.1: "When standard-decimal arithmetic or standard-binary
        // arithmetic is in effect, the returned value for numeric and integer functions is contained in a temporary standard data
        // item in the intermediate form defined for the arithmetic mode in effect", unconditional on whether the
        // function has an equivalent arithmetic expression and on the shape of whatever consumes the value, and
        // §2023:8.8.1.5.1 makes the mode "a method of evaluating an arithmetic expression, an arithmetic statement, the
        // SUM clause, and certain integer and numeric functions as specified in 15.4.1": the function itself, not
        // only its use as an operand. The last-paragraph exemption ("When a numeric or integer function does not have an
        // equivalent arithmetic expression, its returned value is implementor-defined unless otherwise specified in
        // the function definition") exempts the value (the binary64 approximation this family computes), never the
        // container. NumericRenderer.CombineCore, NumericRenderer.Power and NumericRenderer.Landed keep the same order:
        // the mode branch runs before the float branch. Reading the receiver first would make the SDIDI arm unreachable
        // for every receiver-less or float-receiver reference and let the raw binary64 escape, so that one function
        // with one argument could return two values in one run (for example through MOVE and through COMPUTE, or
        // through DISPLAY's binary64 E-notation and the SDIDI's own item-92 text, CobolDec.ToFunctionText), which
        // §2023:15.4.1 forbids ("the returned value is the same for all instances of a given function within a
        // single execution of the runtime element so long as the value and order of the arguments, the collating
        // sequence, and the locale are unchanged").
        // The functions this arm reaches are the prose family with no §2023:15.4.1 r1 equivalent arithmetic expression
        // and no RenderDec body (ACOS, ASIN, ATAN, COS, SIN, TAN, LOG, LOG10, RANDOM): everything else with
        // NativeFamily.Binary64 has another carrier under a standard mode (FunctionCarrierLaw.DecidedByFunction).
        //
        // Under a standard mode the result converts in, it does not quantize. The prose
        // family's returned value is an implementor-defined binary64 approximation in every mode (§2023:15.4.1 last ¶),
        // but under STANDARD-DECIMAL that approximation is contained in an SDIDI (§2023:15.4.1), CobolDec.FromApproximation,
        // its shortest round-trip decimal (an approximation is not a float data item, whose §2023:8.8.1.5.1 conversion is
        // the exact CobolDec.FromBinary64), and lands at the receiver once, instead of truncating to unscaled at a receiver-derived
        // working scale first (which would quantize the double twice). A domain row's RealResult stays inside the conversion:
        // it is the NaN → EC-ARGUMENT-FUNCTION raise site, so the screen fires identically in every mode and every receiver
        // shape (DomainScreenedResult).
        //
        // The order is structural, not positional. The native arms live in RenderFloatNative,
        // which is not given the mode and cannot test it, so an arm added there cannot pre-empt the container rule.
        // num.StandardDecimal is read here and nowhere below (StandardModeReturnedValueContainerDriftTests checks the property
        // over every function of NativeFamily.Binary64, so a new float function is covered automatically).
        // The standard-mode lift is the one operand lift (NumericRenderer.DecOperandNode): an approximation enters by its shortest
        // round-trip decimal, a value derived from a float item by §2023:8.8.1.5.1's conversion of the item (CobolDec.FromBinary64).
        EmitExpr result = DomainScreenedResult(ic, call);
        return num.StandardDecimal
            ? new NumX(num.DecOperandNode(new NumX(result, new Binary64Carrier(approximation ? FloatKind.Approximation : FloatKind.Long))), new SdidiCarrier())
            : RenderFloatNative(result, new Binary64Carrier(approximation ? FloatKind.Approximation : KindOf(ic)));
    }

    /// <summary>The kind of a value derived from the content of float items (<see cref="FloatKind"/>): standard when an argument is, as any operation over a standard
    /// floating-point operand; a FLOAT-SHORT item's content, or that content with another sign, for ABS, MAX, MIN or a MEDIAN that returns one
    /// argument, of FLOAT-SHORT arguments only; otherwise a value formed in binary64.</summary>
    private FloatKind KindOf(BoundIntrinsicCall ic)
    {
        var function = CarrierProfile.Of(ic);
        var kinds = Enumerable.Range(0, ic.Args.Count).Select(i => numbers.ArgCarrier(ic, i, lowered: true) is Binary64Carrier real ? real.Kind : FloatKind.Approximation).ToList();
        if (kinds.Contains(FloatKind.Standard)) return FloatKind.Standard;
        bool returnsAnArgument = function.Shape is ValueShape.Magnitude or ValueShape.Selection
            || (function.Selects && !function.MeanOfMiddlePair && !ic.Args.Any(a => a is BoundFieldOperand { Place: TableAllPlace }));
        return returnsAnArgument && kinds.All(k => k == FloatKind.Short) ? FloatKind.Short : FloatKind.Long;
    }

    /// <summary>The binary64 call this family computes in: the argument run only, with no container or receiver
    /// decision in it (those belong to <see cref="RenderFloat"/> and
    /// <see cref="RenderFloatNative"/> respectively).</summary>
    private EmitExpr FloatBody(BoundIntrinsicCall ic, Binary64Body body)
    {
        RuntimeBody method = body.Body;
        switch (body.Intake)
        {
            // RANDOM (§2023:15.75.3): the no-argument form continues the current sequence; the seeded form restarts it.
            // The seed takes its exact integer, or the wide intake, because the argument is TOTAL (see IntArgWide):
            // §2023:15.75.3 AR2 constrains the SIGN alone and §2023:15.75.4 RV3 makes the distinct-sequence subset a floor
            // ("from 0 through at least 32767"), not a domain, so §2023:15.3 has no incorrect value to raise on.
            case Binary64Intake.Seed:
                return ic.Args.Count == 0 ? Body(method)
                    : FunctionIntegerIntake.ExactInteger(numbers.RawWideArg(ic, 0)) is { } seed ? Body(method, Body(IntrinsicBody.RandomSeed, seed)) : Body(method, numbers.IntArgWide(ic, 0));
            // COMBINED-DATETIME's binary64 carrier takes the compilation group's LEAP-SECOND state, exactly as its
            // two exact-carrier twins do: §2023:15.17.3 AR2's bound is §2023:7.3.17.4 GR4/GR5's, so a screen
            // that could not see the directive would admit 86 400.5 on one carrier and refuse it on another.
            case Binary64Intake.CombinedDatetime:
                return BodyN(method, [numbers.Dbl(ic, 0), numbers.Dbl(ic, 1)], settings.LeapSecondFlag);
            // PRESENT-VALUE (§2023:15.74.2 `argument-1 { argument-2 } …`): the rate leads, the amounts are the params tail. With a floating
            // argument the lead is the discount base 1 + rate, formed on the rate's exact carrier after the one screen (see PresentValueBase).
            // Over an all-exact list the rate leads unscreened, exactly as on RenderDec's arm: the exact body decides §2023:15.74.3 AR2 on the
            // exact rate itself (PresentValueExact), so a leading table(ALL) stays one CobolExact[] enumeration.
            case Binary64Intake.PresentValue:
                return numbers.AnyRealArgument(ic)
                    ? lists.LeadThenTail(ic, method, [], NumNodes.Dbl, numbers.DblOf, lead: a => PresentValueBase(ic, a))
                    : lists.LeadThenTail(ic, method, [num.IntermediateModeNode], ExactType, a => numbers.ExactValueOf(ic, a));
            // A variadic body whose equivalent expression cancels across its list takes an all-exact list as its exact values: the expression
            // formed exactly and divided once in the native intermediate rounding mode, narrowed once.
            case Binary64Intake.ExactList when !numbers.AnyRealArgument(ic):
                return Body(method, [num.IntermediateModeNode, .. numbers.ExactValueArgList(ic)]);
            // ANNUITY's rate as its exact value and its period count as an SDIDI integer; a floating rate or count takes the binary64 body.
            case Binary64Intake.ExactThenDec when !numbers.AnyRealArgument(ic):
                return Body(method, num.IntermediateModeNode, numbers.ExactValueArg(ic, 0), numbers.DecArg(ic, 1));
            // A body of one exact argument handed an argument expression past the Int128 carrier takes the exact wide value, not its
            // 34-digit image (see WideLeadArg).
            case Binary64Intake.WideLead when WideLeadArg(ic) is { } wide:
                return Body(body.WideBody!.Value, wide);
            case Binary64Intake.Doubles or Binary64Intake.WideLead or Binary64Intake.ExactList or Binary64Intake.ExactThenDec:
                // A table(ALL) argument enumerates at run time (ISO §2023:15.3): the list becomes one array.
                return Body(method, lists.ArgArray(ic, 0, NumNodes.Dbl, numbers.DblOf) is { } array ? [array]
                    : [.. Enumerable.Range(0, ic.Args.Count).Select(i => i == 0 ? LeadArg(ic, body.Intake) : numbers.Dbl(ic, i))]);
            default:
                throw new UnreachableException($"FUNCTION {ic.Sig.Name}: no argument list for the binary64 intake {body.Intake}");
        }
    }

    /// <summary>Argument-1 of the default binary64-family arm: an operand the body's <see cref="Binary64Intake"/>
    /// takes exactly stays (or is lifted exactly into) a <c>CobolDec</c>, or stays the <c>CobolExact</c> it is when only the run time
    /// knows its form (a value MAX selected among fixed-point and floating-point arguments, whose content a 34-digit image does not
    /// hold: <c>NumericArguments.OfExact</c>), screened by the row's domain screen when it has a domain; every other operand is
    /// <see cref="DomainArg"/>'s screened binary64.</summary>
    /// <remarks>INTAKE(exact), a whole-range body's operand on an exact carrier, unnarrowed; any
    /// other operand falls through to <see cref="DomainArg"/>, whose contract is APPROXIMATED.</remarks>
    private EmitExpr LeadArg(BoundIntrinsicCall ic, Binary64Intake intake)
    {
        NumX x = numbers.RawArg(ic, 0);
        if (intake is Binary64Intake.WideLead && numbers.RawWideArg(ic, 0) is { Carrier: ExactCarrier } selected)
            return ic.Sig.Domain is IntrinsicDomain.None ? selected.Node : DomainExactAdmitted(ic, selected);
        return intake is Binary64Intake.WideLead && x.Carrier is not Binary64Carrier ? ExactArg(ic, x) : DomainArg(ic, x);
    }

    /// <summary>Argument-1 on an exact carrier as a <c>CobolDec</c> expression, an SDIDI as it is, a scaled or
    /// unsigned-wide operand lifted exactly (<c>CobolDec.From</c> holds any Int128 at any scale), and, when the
    /// row has a §15.x.3 value domain, through the one screen's admitted form
    /// (a <c>CobolDec?</c>, null = rejected). A float operand has no
    /// exact carrier beyond its binary64 and never reaches here.</summary>
    /// <remarks>INTAKE(exact): the carrier unnarrowed; the body narrows only what it computes from it.</remarks>
    private EmitExpr ExactArg(BoundIntrinsicCall ic, NumX x)
    {
        NumX dec = x.Carrier is SdidiCarrier ? x : new NumX(num.DecOperandNode(x), new SdidiCarrier());
        return ic.Sig.Domain is IntrinsicDomain.None ? dec.Node : DomainDecAdmitted(ic, dec);
    }

    /// <summary>Argument-1 of a <see cref="Binary64Intake.WideLead"/> body as the exact wide value: the argument
    /// expression's <see cref="CobolWide"/> and its scale, through the row's one domain screen
    /// (a <c>CobolWide?</c>, null = rejected) when it has a §15.x.3 value domain,
    /// for the <c>…Wide</c> body the recipe names (<see cref="Binary64Body.WideBody"/>); <c>null</c> when the argument is not wide
    /// (a call over data items and literals is answered without rendering its argument a further time).</summary>
    /// <remarks>INTAKE(exact), the operand's exact wide form, unnarrowed; the body narrows only what it computes from it.</remarks>
    internal EmitExpr[]? WideLeadArg(BoundIntrinsicCall ic)
    {
        if (ic.Args.Count != 1 || ic.Args[0] is not BoundComputedOperand) return null;
        NumX x = numbers.RawWideArg(ic, 0);
        if (x.Carrier is not WideCarrier) return null;
        EmitExpr value = ic.Sig.Domain is IntrinsicDomain.None ? x.Node : DomainWideAdmitted(ic, x);
        return [value, Int(x.Scale)];
    }

    /// <summary>PRESENT-VALUE's leading value: the discount base <c>1 + argument-1</c>
    /// (<c>FinancialFunctions.PresentValueBase</c>), from the rate's exact carrier after the one §2023:15.74.3 AR2 screen
    /// (<see cref="ExactArg"/>), or from a float rate's own binary64 after <see cref="DomainArg"/>.</summary>
    /// <remarks>The base, not the rate: <c>1 + rate</c> cancels at the domain's bound, so a body
    /// forming it from a narrowed rate would turn the legal −0.99999999999999999999 into a base of 0 and answer ∞.
    /// INTAKE(exact) for an exact carrier; INTAKE(APPROXIMATED) for a float one, whose binary64 is the argument.</remarks>
    private EmitExpr PresentValueBase(BoundIntrinsicCall ic, BoundOperand a)
    {
        NumX x = num.AsNum(a, numbers.NumericArgument);
        return Body(IntrinsicBody.PresentValueBase, x.Carrier is Binary64Carrier ? DomainArg(ic, x) : ExactArg(ic, x));
    }

    /// <summary>Argument-1 of a binary64-family call, screened against the row's §15.x.3 value domain on its exact
    /// carrier before it becomes the body's double; a row with
    /// no domain takes the plain <see cref="FunctionNumericArguments.DblOf"/>. The screen is the only place such a rule is decided: the
    /// runtime bodies carry no second test on the double (a legal argument rounded onto a bound would trip it).</summary>
    /// <remarks>INTAKE(APPROXIMATED), binary64 from the raw carrier, after an exact domain test on that carrier.</remarks>
    private EmitExpr DomainArg(BoundIntrinsicCall ic, NumX x) =>
        ic.Sig.Domain is IntrinsicDomain.None ? NumericRenderer.RealOf(x) : DomainScreen(ic, x);

    /// <summary>The one place a binary64 result is read for a domain violation, and only a domain row's. A
    /// row with a §15.x.3 value domain (<see cref="IntrinsicSig.Domain"/>: ACOS, ASIN, SQRT, LOG, LOG10, ANNUITY, PRESENT-VALUE)
    /// returns NaN exactly when its screen rejected argument-1 (§2023:15.3 AR14; a NaN argument satisfies no bound the rule
    /// states, so it is rejected too), and <c>NumericResults.RealResult</c> turns that NaN into the §2023:15.3 default. Any
    /// other row's NaN is a NaN argument carried through (FUNCTION MAX (X Y), FUNCTION EXP (X), X a NaN FLOAT-LONG item; a body with no value for one
    /// asks <c>NumericResults.NoReturnedValue</c> itself):
    /// §2023:14.6.13.2 GR3 makes its reference EC-DATA-NOT-FINITE, raised at the argument (<c>CobolFloat.Sending</c>), and
    /// with that checking off the value transfers unchanged (DOC-A.1-70), so its result is the body's own. Such a NaN is
    /// therefore not read as a domain breach, which would raise EC-ARGUMENT-FUNCTION and replace it by 0.</summary>
    private static EmitExpr DomainScreenedResult(BoundIntrinsicCall ic, EmitExpr call) =>
        ic.Sig.Domain is IntrinsicDomain.None ? call : Body(IntrinsicBody.RealResult, call);

    /// <summary>The §2023:15.4.1 float family under native arithmetic: the receiver-shape arms, and only those.
    /// <para>It is a separate method so the arithmetic mode is settled before any of this runs: the container
    /// question belongs to <see cref="RenderFloat"/>, this one answers whether and how to quantize the binary64.
    /// Deliberately mode-blind.</para></summary>
    private NumX RenderFloatNative(EmitExpr result, Binary64Carrier carrier)
    {
        // Whether this VALUE lands at all, and at what scale and mode, is one decision taken once on
        // ReceiverContext (ReceiverContext.FloatLanding carries the derivation):
        // the final transfer into a fixed-point resultant lands at that identifier's scale with the statement's
        // ROUNDED mode (§2023:14.7.4.1, "truncation is relative to the size provided for the resultant identifier";
        // §2023:14.7.4.3 GR2, no ROUNDED phrase IS ROUNDED MODE IS TRUNCATION), which is exactly the landing
        // `MOVE FUNCTION SQRT(3) TO S` performs (§2023:14.6.8.2 GR4), so §2023:15.4.1's one-returned-value identity
        // holds across the two channels. Every other shape (a nested intermediate, a float receiver, a
        // receiver-less render) keeps the binary64, because there is no transfer here to quantize FOR.
        var landing = num.Receiver.FloatLanding(num.Outermost);
        // A float receiver keeps the transcendental result in the binary64 pipeline (full precision, SQRT(2) into a
        // COMP-2 is 1.4142135623730951, not the scale-9 1.414213562); a fixed receiver quantizes through FromDouble
        // at the landing chosen just above.
        //
        // A nested operand also keeps the binary64. A returned value feeding a larger expression is not transferred
        // anywhere yet, so quantizing it at a ≥9 working scale would truncate it one digit too early and every operation
        // above it would propagate the loss (`COMPUTE R = FUNCTION SQRT(3) * 2` would differ from the same computation
        // on a COMP-2 item holding the identical binary64). §2023:15.4.1 forbids the split, "the returned value is the
        // same for all instances of a given function within a single execution of the runtime element so long as the value
        // and order of the arguments, the collating sequence, and the locale are unchanged", and the receiver-less relation
        // channel keeps the binary64 as the COMP-2 item does. So CombineCore's Real lane evaluates the expression
        // entirely in IEEE binary64. (Guard digits are not the alternative: a landing cannot know how many
        // multiplications sit above it, and two guarded scale-23 operands multiply into a scale-46 product the Int128
        // carrier wraps; see ReceiverContext.FloatLanding.)
        //
        // A receiver-less context keeps the binary64 too, under native arithmetic (the standard modes are handled by
        // RenderFloat's SDIDI arm).
        // §2023:15.4.1: "When native arithmetic is in effect, the characteristics and representation of the returned
        // value are defined by the implementor", WiseOwl COBOL's determination is that the §2023:15.4.1 float family's
        // returned value is a binary64, and the quantization exists only to land it in a fixed-point receiver,
        // whose scale is what defines the quantization. With no receiver there is no scale to quantize to, and a
        // stand-in scale would be wrong: `IF FUNCTION EXP10(39) = FUNCTION EXP10(40)` would have no values to compare, because
        // FromDouble's carrier holds neither (the checked landing raises, the unchecked one keeps the low-order digits).
        // Every consumer of a receiver-less numeric has a Real arm and is more correct on it: a relation
        // compares natively (§2023:8.8.4.2.4, "comparison proceeds by the rules of native arithmetic", the same arm a
        // COMP-2 operand takes), the text channel renders through the one CobolFloat.Display a float item uses
        // (§2023:14.9.11.4 GR1), and a MOVE source lands through CobolFloat.ToScaledUnchecked at the receiver's scale, which is
        // the form that cannot hide a size error: the checked landing raises past the carrier and
        // the unchecked one keeps the low-order digits, so no saturation sentinel is ever stored as a value.
        // This is what makes FUNCTION SQRT(2) and a COMP-2 item holding that value the same value everywhere,
        // as a numeric intrinsic's value must be.
        // Every arm takes the one screened result: RenderFloat applies DomainScreenedResult around the call before any arm,
        // so an out-of-domain argument gives the §2023:15.3 EC-ARGUMENT-FUNCTION default (or the raise, under checking)
        // whether or not the value is then quantized. A function's returned value does not depend on the
        // shape of its receiver (§2023:15.4), and FromDouble lands a NaN as the value it is.
        // The binary64 of the floating-math family that stays is an approximation the engine produced, not a float item's content.
        // It is the same value a COMP-2 item holding it would carry, so every receiver-less channel (a
        // relation, the text channel, a MOVE source) still reads one binary64; but as an operand it is flagged
        // Approximate, and NumericRenderer.CombineCore (the one place the lane is chosen) lifts it to the SDIDI
        // (its shortest-round-trip decimal) beside fixed-point operands, so `13.2 + FUNCTION SQRT(16)` is 17.2 and not
        // the 17.1 a truncating store of 13.199999999999999 + 4.0 gives.
        var value = new NumX(result, carrier);
        if (!landing.Quantize)
            return value;
        // One landing for every function of the family, with no CODOMAIN clamp (a §15.x.4 clamp would be wrong).
        // A §15.x.4 bound (ACOS's [0, π], ASIN's and ATAN's ±π/2, RANDOM's [0, 1)) is a rule on the returned
        // value, which the binary64 already satisfies; the value the resultant identifier receives is the returned
        // value ROUNDED per §2023:14.7.4.3 and checked per §2023:14.7.5 (§2023:14.9.8.4 GR2), so ROUNDED may legitimately land past
        // the bound (ACOS(-1) ROUNDED into 9V9999 is 3.1416) and a rounded value the receiver cannot hold is a size
        // error (RANDOM ROUNDED into V9(4)). A clamp would cut those back to 3.1415 and 0.9999 for a bare reference only:
        // `FUNCTION ACOS(-1) + 0` lands 3.1416, the nested arm above, and so does standard-decimal.
        // The quantizer's landing form past the carrier is the STATEMENT's: the size error (EC-SIZE-TRUNCATION) under
        // ON SIZE ERROR / EC-SIZE checking; for the no-phrase store the low-order digits, and zero for an infinity.
        // The value it lands is the approximation's, the same one the operand lift and the receiver-less landings read:
        // FromDouble takes the binary64's shortest round-trip decimal (CobolDec.FromApproximation),
        // as the `Approximate: true` NumX of the keep-the-binary64 arm above does when a store or an alignment lands it
        // (NumericRenderer.StoreNode / EditedLandingNode / AlignNode read Binary64Carrier.Approximate). Landing the binary
        // expansion instead would store 0.000000 for `COMPUTE R = FUNCTION EXP10(-6)` where `COMPUTE R = 0 + FUNCTION EXP10(-6)`
        // stores 0.000001.
        // A value derived from a float item lands through the landing `COMPUTE R = F` and `MOVE F` take: ABS (DN) of -2.5E+40 stores 73792 in its
        // low five digits, not the 00000 of its 17-digit shortest decimal.
        if (!carrier.Approximate)
            return new NumX(K.FloatToScaled(value.Node, carrier.Kind, landing.Scale, landing.Mode, num.CheckedLanding), landing.Scale);
        return new NumX(Body(IntrinsicBody.FromDouble, result, Int(landing.Scale), K.Mode(landing.Mode), num.CheckedFlagNode), landing.Scale);
    }

    /// <summary>The row's domain rule as the run-time screen's message cites it: the compilation's edition's, through the one
    /// citation path of an intrinsic argument rule (<see cref="IntrinsicSig.DomainRuleAt"/>), so a
    /// COBOL-85 run is never sent to a 2023 clause.</summary>
    private string DomainRuleCited(BoundIntrinsicCall ic) => ic.Sig.DomainRuleAt(EditionInfo.Of(ctx.Data.DialectLevel));

    /// <summary>The trailing arguments of a domain screen: the domain, the function name and the rule cited.</summary>
    private EmitExpr[] DomainTail(BoundIntrinsicCall ic) =>
    [
        B.Constant(RuntimeRefs.Types.NumericArguments_ArgumentDomain, (int)Enum.Parse<NumericArguments.ArgumentDomain>(ic.Sig.Domain.ToString())),
        Txt(ic.Sig.Name),
        Txt(DomainRuleCited(ic)),
    ];

    /// <summary>The screen over an operand on its own carrier, returning the binary64 the body computes on (<c>DomainScaled</c> / <c>DomainDec</c> / <c>DomainReal</c>).</summary>
    private EmitExpr DomainScreen(BoundIntrinsicCall ic, NumX x) =>
        x.Carrier switch
        {
            SdidiCarrier => Plain(IntrinsicBody.DomainDec, [x.Node, .. DomainTail(ic)]),
            Binary64Carrier or UnsignedWideCarrier => Plain(IntrinsicBody.DomainReal, [NumericRenderer.RealOf(x), .. DomainTail(ic)]),
            ScaledCarrier => Plain(IntrinsicBody.DomainScaled, [x.Node, Int(x.Scale), .. DomainTail(ic)]),
            WideCarrier or ExactCarrier => throw x.Carrier.Unsettled(),
        };

    /// <summary>The same screen over an SDIDI operand whose body takes the carrier unnarrowed (<c>DomainDecAdmitted</c>).</summary>
    private EmitExpr DomainDecAdmitted(BoundIntrinsicCall ic, NumX dec) =>
        dec.Carrier is SdidiCarrier ? Plain(IntrinsicBody.DomainDecAdmitted, [dec.Node, .. DomainTail(ic)]) : throw new InvalidOperationException("DomainArgAdmitted screens an SDIDI operand only");

    /// <summary>The same screen over an exact wide operand (<c>DomainWideAdmitted</c>).</summary>
    private EmitExpr DomainWideAdmitted(BoundIntrinsicCall ic, NumX x) => Plain(IntrinsicBody.DomainWideAdmitted, [x.Node, Int(x.Scale), .. DomainTail(ic)]);

    /// <summary>The same screen over an exact operand whose form only the run time knows (<c>DomainExactAdmitted</c>).</summary>
    private EmitExpr DomainExactAdmitted(BoundIntrinsicCall ic, NumX x) => Plain(IntrinsicBody.DomainExactAdmitted, [x.Node, .. DomainTail(ic)]);
}
