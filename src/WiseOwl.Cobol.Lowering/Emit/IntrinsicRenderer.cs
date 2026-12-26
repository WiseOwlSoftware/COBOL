// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Runtime.CompilerServices;

using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// Renders a <see cref="BoundIntrinsicCall"/> (ISO §15; INTRINSICS_DESIGN spine 1), dispatching on the
/// catalog row — the SINGLE render channel (P7 Step 12: the former parallel static evaluator is deleted;
/// DESIGN-codegen-backend §2.5). Three §2023:15.2-type shapes (deep-dive D1):
/// <list type="bullet">
///   <item><b>floating-math</b> (<see cref="NativeFamily.Binary64"/>, §2023:15.4.1 native-arithmetic license) — compute in double; a
///         FIXED-POINT receiver then quantizes through the ONE <c>NumericResults.FromDouble</c> at the landing
///         <see cref="ReceiverContext.FloatLanding"/> chooses (the resultant identifier's scale + the statement's
///         ROUNDED mode when this value IS the transfer — so the arithmetic channel and the MOVE channel land one
///         returned value identically, §2023:15.4.1; otherwise the ≥9 float floor CAPPED at the
///         receiver's Int128 headroom, with TRUNCATION, so a saturation can never store silently), while a
///         FLOAT receiver and a
///         RECEIVER-LESS context both keep the binary64 value: §2023:15.4.1 leaves the returned value's
///         representation to the implementor, and with no receiver there is no scale to quantize TO
///         (P7.3 <c>ReceiverContext.None</c> — IF conditions / EVALUATE subjects / DISPLAY operands);</item>
///   <item><b>exact numeric / integer</b> — unscaled Int128 values at a known scale, aligned with the same
///         <see cref="NumericRenderer.Align"/> machinery the arithmetic verbs use (§2023:8.8.1);</item>
///   <item><b>alphanumeric</b> — the INSTANCE string channel (<see cref="RenderString"/>, reached from
///         <c>OperandCharacters.AsString</c>): argument shapes render through the
///         ONE <see cref="NumericRenderer"/> under the default receiver (<see cref="ReceiverContext.None"/> —
///         a string-channel call has no numeric receiver), so compound arithmetic, division, float items, and
///         numeric-edited de-edits all render — the former static channel's H3 loud channels are gone.</item>
/// </list>
/// Every runtime member is a <c>RuntimeRefs</c> reference. A <see cref="IntrinsicBind.Deferred"/> row (catalogued
/// later-edition function with no runtime yet) renders a loud not-implemented guard naming the function —
/// never a wrong value.
/// </summary>
internal sealed partial class IntrinsicRenderer(EmitContext ctx, NumericRenderer num)
{
    /// <summary>The per-unit expression renderer, surfaced for the nested argument visitor (a primary-ctor
    /// capture is not reachable through an instance reference).</summary>
    private NumericRenderer Num => num;

    // ── The numeric channel (COMPUTE / arithmetic / numeric comparisons / MOVE-to-numeric) ──────────────────

    /// <summary>Render a numeric-result intrinsic as a scaled value.</summary>
    public NumX RenderNum(BoundIntrinsicCall ic)
    {
        using var own = Own();
        using var arithmetic = ctx.InOperationArithmetic(ic);   // an operation of its own renders by its own arithmetic
        var sig = ic.Sig;
        if (sig.Bind == IntrinsicBind.Deferred)
            return new NumX(K.Loud(NumNodes.Long, $"FUNCTION {sig.Name} (catalogued, not yet implemented)"), 0);
        // ⛔ LENGTH / BYTE-LENGTH OF A NUMERIC OR INTEGER FUNCTION MEASURE ITS RETURNED-VALUE TEMPORARY, BEFORE ANY CARRIER ROUTING.
        // §2023:8.4.3.2.4 GR1: a function-identifier references a temporary data item (§2023:15.4); §2023:15.14.4 RV1 measures it in bytes (ByteLength) and
        // §2023:15.50.4 RV2 / r3 in national or alphanumeric character positions (Length). It is the item DISPLAY shows (FunctionValueField, DOC-A.1-92), so its length is read from that field
        // and never from a width of ours; the argument's value only fills the field, so a binary64 argument (SQRT) is no reason to
        // leave this arm for the float lane below. The binder sends every such argument here (LengthBinder.FunctionResultLength).
        if (sig.Id is IntrinsicFunction.Length or IntrinsicFunction.ByteLength && FunctionDeviceText.IsNumericFunctionResult(ic.Args[0]))
            return new NumX(new FunctionDeviceText(num).Length(ic.Args[0], bytes: sig.Id is IntrinsicFunction.ByteLength), 0);
        // A string-class function result in a NUMERIC context reaches here only under --permissive (the binder's
        // §2023:8.8.1.1 screen rejects it under strict conformance): the DA6 leniency, the same
        // digit-character decode an alphanumeric DATA ITEM gets there (NumericText.FromAlphanumeric over the
        // function's string image, an unsigned integer). A loud RUNTIME value on legal-shaped
        // source would be an unhandled exception at the wrong stage.
        if (ic.ResultCategory is PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean)
            // sending: false — the §2023:8.8.1.1 screen already rejected this shape under STRICT conformance, so
            // this arm IS the DA6 permissive leniency and not a MOVE; §2023:14.9.25.4 GR6d 1's condition has no
            // scope over an arithmetic operand.
            return new NumX(K.FromAlphanumeric(RenderStringNode(ic), sending: false), 0);

        return CarrierOf(ic) switch
        {
            OnScaled => RenderScaled(ic),
            OnWide { WorkDigits: var work } => RenderWide(ic, work),
            OnPastWide => RenderPastWide(ic),
            OnWholeAligned => RenderWholeAligned(ic),
            OnExactUnary => RenderExactUnary(ic, RawWideArg(ic, 0)),
            OnSdidi { Standard: var standard } => RenderDec(ic, standard),
            OnStandardExpression => RenderStandardExpression(ic),
            OnBinary64 { Approximation: var approximation } => RenderFloat(ic, Numeric(ic).Binary64 ?? throw NoBody(ic, "binary64"), approximation),
        };
    }

    /// <summary>⛔ THE CARRIER THE CALL'S VALUE IS FORMED ON: <see cref="FunctionCarrierLaw.Decide"/> of the operands as they render. The bound
    /// tree alone says whether the call is a binary64 (the lane walk gave its consumer that answer), so a binary64 call renders no operand to
    /// ask, and neither does one the function and the arithmetic mode decide.</summary>
    private CarrierChoice CarrierOf(BoundIntrinsicCall ic)
    {
        var function = CarrierProfile.Of(ic);
        var lane = num.CurrentLaneContext;
        if (FunctionCarrierLaw.DecidedByFunction(function, lane.Arithmetic) is { } fixedByFunction) return fixedByFunction;
        var bound = FunctionValueLane.Arguments(ic, lane);
        if (FunctionCarrierLaw.Decide(function, bound, lane.Arithmetic, ReceiverFacts.Unknown, lane.ChecksIntermediateRange) is OnBinary64 binary64) return binary64;
        return FunctionCarrierLaw.Decide(function, [.. bound.Select((a, i) => Rendered(ic, i, a))], lane.Arithmetic, num.Receiver.CarrierFacts,
            lane.ChecksIntermediateRange);
    }

    /// <summary>The argument <paramref name="bound"/> describes, with what its rendered operand adds: the lane that holds it, its scale and
    /// digit bound on an exact one (none stated is <see cref="IntrinsicCarrierRules.AlignedOperand.Unbounded"/>, a run-time-scaled value has
    /// neither), whether a standard mode's lift rounds it, and whether the unsigned carrier holds it.</summary>
    /// <remarks>INTAKE(PREDICATE) — reads the RAW operand's facts only; its text is the memoized intake's.</remarks>
    private ArgumentCarrier Rendered(BoundIntrinsicCall ic, int i, ArgumentCarrier bound)
    {
        var shape = ArgShape(ic, i, lowered: false);
        var held = NumericRenderer.LaneOf(shape);
        return bound with
        {
            Held = held,
            Stated = held switch
            {
                NumericLane.Exact => new IntrinsicCarrierRules.AlignedOperand(0, 0, false, RunTimeScaled: true),
                // An unsigned-wide value with no digit bound of its own (FUNCTION INTEGER (U)) is bounded by its container.
                NumericLane.Scaled or NumericLane.Wide =>
                    new IntrinsicCarrierRules.AlignedOperand(shape is { U: true, Digits: 0 } ? PicInfo.CarrierDigitBound : shape.Digits, shape.Scale, ic.Args[i] is BoundFieldOperand { Place: TableAllPlace }),
                _ => null,
            },
            LiftRounds = num.LiftRounds(shape),
            Unsigned = shape.U,
        };
    }

    /// <summary>The recipe of a call whose value is formed on a numeric carrier.</summary>
    private static NumericRecipe Numeric(BoundIntrinsicCall ic) => Recipes[ic.Sig.Id] as NumericRecipe ?? throw NoBody(ic, "numeric");

    /// <summary>E, PI, EXP and EXP10 under a standard arithmetic mode (<see cref="OnStandardExpression"/>).</summary>
    private NumX RenderStandardExpression(BoundIntrinsicCall ic) =>
        new((Numeric(ic).StandardExpression ?? throw NoBody(ic, "standard-mode expression"))(this, ic), 0, Dec: true);

    /// <summary>The value on the scaled Int128 carrier.</summary>
    private NumX RenderScaled(BoundIntrinsicCall ic) => Recipes[ic.Sig.Id] is NumericRecipe { Scaled: { } body }
        ? body(this, ic)
        : new NumX(K.Loud(NumNodes.Long, $"FUNCTION {ic.Sig.Name} (no numeric render recipe)"), 0);

    /// <summary>The binary64 CALL this family computes in — the argument run only, with no container or receiver
    /// decision in it (those belong to <see cref="RenderFloat"/> and
    /// <see cref="RenderFloatNative"/> respectively, and mixing them is what let an arm order go wrong).</summary>
    private EmitExpr FloatBody(BoundIntrinsicCall ic, Binary64Body body)
    {
        RuntimeBody method = body.Body;
        switch (body.Intake)
        {
            // RANDOM (§2023:15.75.3): the no-argument form continues the current sequence; the seeded form restarts it.
            // ⛔ THE SEED TAKES ITS EXACT INTEGER, OR THE WIDE INTAKE, because the argument is TOTAL (see IntArgWide):
            // §2023:15.75.3 AR2 constrains the SIGN alone and §2023:15.75.4 RV3 makes the distinct-sequence subset a FLOOR
            // ("from 0 through at least 32767"), not a domain, so §2023:15.3 has no incorrect value to raise on.
            case Binary64Intake.Seed:
                return ic.Args.Count == 0 ? Body(method)
                    : ExactInteger(RawWideArg(ic, 0)) is { } seed ? Body(method, Body(IntrinsicBody.RandomSeed, seed)) : Body(method, IntArgWide(ic, 0));
            // COMBINED-DATETIME's binary64 carrier takes the compilation group's LEAP-SECOND state, exactly as its
            // two exact-carrier twins do: §2023:15.17.3 AR2's bound is §2023:7.3.17.4 GR4/GR5's, so a screen
            // that could not see the directive would admit 86 400.5 on one carrier and refuse it on another.
            case Binary64Intake.CombinedDatetime:
                return BodyN(method, [Dbl(ic, 0), Dbl(ic, 1)], LeapSecondFlag);
            // PRESENT-VALUE (§2023:15.74.2 `argument-1 { argument-2 } …`): the rate leads, the amounts are the params tail. With a floating
            // argument the lead is the DISCOUNT BASE 1 + rate, formed on the rate's exact carrier after the ONE screen (see PresentValueBase).
            // Over an all-exact list the rate leads unscreened, exactly as on RenderDec's arm: the exact body decides §2023:15.74.3 AR2 on the
            // exact rate itself (PresentValueExact), so a leading table(ALL) stays one CobolExact[] enumeration.
            case Binary64Intake.PresentValue:
                return AnyRealArgument(ic)
                    ? LeadThenTail(ic, method, [], NumNodes.Dbl, DblOf, lead: a => PresentValueBase(ic, a))
                    : LeadThenTail(ic, method, [Mode], ExactType, a => ExactValueOf(ic, a));
            // A variadic body whose equivalent expression CANCELS across its list takes an all-exact list as its EXACT values: the expression
            // formed exactly and divided once in the native intermediate rounding mode, narrowed once.
            case Binary64Intake.ExactList when !AnyRealArgument(ic):
                return Body(method, [Mode, .. ExactValueArgList(ic)]);
            // An ill-conditioned body handed an argument expression past the Int128 carrier takes the EXACT WIDE value, not its
            // 34-digit image (see WideLeadArg).
            case Binary64Intake.WideLead when WideLeadArg(ic) is { } wide:
                return Body(body.WideBody!.Value, wide);
            case Binary64Intake.Doubles or Binary64Intake.SdidiLead or Binary64Intake.WideLead or Binary64Intake.ExactList:
                // A table(ALL) argument enumerates at run time (ISO §2023:15.3) — the list becomes ONE array.
                return Body(method, ArgArray(ic, 0, NumNodes.Dbl, DblOf) is { } array ? [array]
                    : [.. Enumerable.Range(0, ic.Args.Count).Select(i => i == 0 ? LeadArg(ic, body.Intake) : Dbl(ic, i))]);
            default:
                throw new UnreachableException($"FUNCTION {ic.Sig.Name}: no argument list for the binary64 intake {body.Intake}");
        }
    }

    /// <summary>Argument-1 of the default binary64-family arm: an operand the body's <see cref="Binary64Intake"/>
    /// takes exactly stays (or is lifted exactly into) a <c>CobolDec</c>, or stays the <c>CobolExact</c> it is when only the run time
    /// knows its form (a value MAX selected among fixed-point and floating-point arguments, whose content a 34-digit image does not
    /// hold: <c>NumericArguments.OfExact</c>), screened by the row's domain screen when it has a domain; every other operand is
    /// <see cref="DomainArg"/>'s screened binary64.</summary>
    /// <remarks>INTAKE(EXACT) — a whole-range body's operand on an exact carrier, unnarrowed; any
    /// other operand falls through to <see cref="DomainArg"/>, whose contract is APPROXIMATED.</remarks>
    private EmitExpr LeadArg(BoundIntrinsicCall ic, Binary64Intake intake)
    {
        NumX x = RawArg(ic, 0);
        if (intake is Binary64Intake.WideLead && RawWideArg(ic, 0) is { Exact: true } selected)
            return ic.Sig.Domain is IntrinsicDomain.None ? selected.Node : DomainExactAdmitted(ic, selected);
        bool exact = intake is Binary64Intake.SdidiLead or Binary64Intake.WideLead
            && (x.Dec || intake is Binary64Intake.WideLead && !x.Real);
        return exact ? ExactArg(ic, x) : DomainArg(ic, x);
    }

    /// <summary>Argument-1 on an EXACT carrier as a <c>CobolDec</c> expression — an SDIDI as it is, a scaled or
    /// unsigned-wide operand lifted exactly (<c>CobolDec.From</c> holds any Int128 at any scale) — and, when the
    /// row has a §15.x.3 value domain, through the ONE screen's admitted form
    /// (a <c>CobolDec?</c>, null = rejected). A float operand has no
    /// exact carrier beyond its binary64 and never reaches here.</summary>
    /// <remarks>INTAKE(EXACT) — the carrier unnarrowed; the body narrows only what it computes from it.</remarks>
    private EmitExpr ExactArg(BoundIntrinsicCall ic, NumX x)
    {
        NumX dec = x.Dec ? x : new NumX(num.DecOperandNode(x), 0, Dec: true);
        return ic.Sig.Domain is IntrinsicDomain.None ? dec.Node : DomainDecAdmitted(ic, dec);
    }

    /// <summary>⛔ Argument-1 of a <see cref="Binary64Intake.WideLead"/> body as the EXACT WIDE value: the argument
    /// expression's <see cref="CobolWide"/> and its scale — through the row's ONE domain screen
    /// (a <c>CobolWide?</c>, null = rejected) when it has a §15.x.3 value domain —
    /// for the <c>…Wide</c> body the recipe names (<see cref="Binary64Body.WideBody"/>); <c>null</c> when the argument is not wide
    /// (a call over data items and literals is answered without rendering its argument a further time).</summary>
    /// <remarks>INTAKE(EXACT) — the operand's exact wide form, unnarrowed; the body narrows only what it computes from it.</remarks>
    private EmitExpr[]? WideLeadArg(BoundIntrinsicCall ic)
    {
        if (ic.Args.Count != 1 || ic.Args[0] is not BoundComputedOperand) return null;
        NumX x = RawWideArg(ic, 0);
        if (!x.Wide) return null;
        EmitExpr value = ic.Sig.Domain is IntrinsicDomain.None ? x.Node : DomainWideAdmitted(ic, x);
        return [value, Int(x.Scale)];
    }

    /// <summary>PRESENT-VALUE's leading value: the discount base <c>1 + argument-1</c>
    /// (<c>FinancialFunctions.PresentValueBase</c>), from the rate's exact carrier after the ONE §2023:15.74.3 AR2 screen
    /// (<see cref="ExactArg"/>), or from a float rate's own binary64 after <see cref="DomainArg"/>.</summary>
    /// <remarks>⛔ The base, not the rate: <c>1 + rate</c> cancels at the domain's bound, so a body
    /// forming it from the NARROWED rate turned the legal −0.99999999999999999999 into a base of 0 and answered ∞.
    /// INTAKE(EXACT) for an exact carrier; INTAKE(APPROXIMATED) for a float one, whose binary64 IS the argument.</remarks>
    private EmitExpr PresentValueBase(BoundIntrinsicCall ic, BoundOperand a)
    {
        NumX x = num.AsNum(a, NumericArgument);
        return Body(IntrinsicBody.PresentValueBase, x.Real ? DomainArg(ic, x) : ExactArg(ic, x));
    }

    /// <summary>Argument-1 of a binary64-family call, SCREENED against the row's §15.x.3 value domain on its exact
    /// carrier before it becomes the body's double; a row with
    /// no domain takes the plain <see cref="DblOf"/>. ⛔ The screen is the ONLY place such a rule is decided: the
    /// runtime bodies carry no second test on the double (a legal argument rounded onto a bound would trip it).</summary>
    /// <remarks>INTAKE(APPROXIMATED) — binary64 from the RAW carrier, after an EXACT domain test on that carrier.</remarks>
    private EmitExpr DomainArg(BoundIntrinsicCall ic, NumX x) =>
        ic.Sig.Domain is IntrinsicDomain.None ? NumericRenderer.RealOf(x) : DomainScreen(ic, x);

    /// <summary>The row's domain rule as the run-time screen's message cites it: the compilation's edition's, through the one
    /// citation path of an intrinsic argument rule (<see cref="IntrinsicSig.DomainRuleAt"/>), so a
    /// COBOL-85 run is never sent to a 2023 clause.</summary>
    private string DomainRuleCited(BoundIntrinsicCall ic) => ic.Sig.DomainRuleAt(EditionInfo.Of(ctx.Data.DialectLevel));

    /// <summary>The §2023:15.4.1 floating-math family: arguments as doubles (through the one scaled→double
    /// conversion), the result landed by <see cref="RenderFloatNative"/> through the ONE FromDouble at the landing
    /// <see cref="ReceiverContext.FloatLanding"/> chooses (a final transfer into a fixed-point resultant: its scale and
    /// mode; any other shape: the binary64 stays), or converted into an SDIDI under a standard mode.</summary>
    private NumX RenderFloat(BoundIntrinsicCall ic, Binary64Body body, bool approximation)
    {
        EmitExpr call = FloatBody(ic, body);
        // SIGN's binary64 twin returns the integer -1, 0 or +1 (§2023:15.81.4); it joins the binary64 lane by C#'s implicit long-to-double widening.
        if (call.Type is PrimitiveType { Kind: Primitive.Int64 }) call = B.Convert(call, NumNodes.Dbl, ConversionKind.NumericWiden);
        // ⛔ THE KIND OF THE BINARY64 IS ASKED ONCE, BY THE RULE THE BIND-TIME PREDICTION ASKS TOO: an engine
        // APPROXIMATION (the floating-math family, or a function of approximations only) lands by its shortest round-trip decimal;
        // a value derived from a float ITEM's content (ABS, MAX, FRACTION-PART, SUM ... of it) lands by its exact binary value, as
        // the item itself does (§2023:15.59.4 RV1 "the content of the argument", §2023:15.4.1).
        // ⛔ THE ARITHMETIC MODE IS TESTED BEFORE THE RECEIVER SHAPE, AND THE COMMENT BELOW SAYS WHY EACH ARM IS
        // WHERE IT IS. §2023:15.4.1: "When standard-decimal arithmetic or standard-binary arithmetic is
        // in effect, the returned value for numeric and integer functions is contained in a temporary standard data
        // item in the intermediate form defined for the arithmetic mode in effect" — UNCONDITIONAL on whether the
        // function has an equivalent arithmetic expression AND on the shape of whatever consumes the value, and
        // §2023:8.8.1.5.1 makes the mode "a method of evaluating an arithmetic expression, an arithmetic statement, the
        // SUM clause, AND CERTAIN INTEGER AND NUMERIC FUNCTIONS as specified in 15.4.1" — the function itself, not
        // only its use as an operand. The last-¶ exemption ("When a numeric or integer function does not have an
        // equivalent arithmetic expression, its returned value is implementor-defined unless otherwise specified in
        // the function definition") exempts the VALUE — the binary64 approximation this family computes — never the
        // CONTAINER. This is the ordering NUMERIC_DESIGN.md D3 states for the whole engine ("the mode
        // branch runs BEFORE the D16 float branch") and that NumericRenderer.CombineCore, NumericRenderer.Power and
        // NumericRenderer.Landed already keep; this renderer was the one place that read the receiver first, so
        // under ARITHMETIC IS STANDARD-DECIMAL the SDIDI arm was UNREACHABLE for every receiver-less or
        // float-receiver reference and the raw binary64 escaped. Measured before the fix, with
        // A = 1.570796326794896619231321691639: `MOVE FUNCTION TAN(A)` landed 16331239353195368.96 (the binary64
        // ×10^scale artifact of CobolFloat.ToScaledUnchecked) while `COMPUTE R = FUNCTION TAN(A)` landed
        // 16331239353195370.00 — the SAME function, the SAME argument, TWO returned values in one run, which
        // §2023:15.4.1 forbids outright ("the returned value is the same for all instances of a given function within a
        // single execution of the runtime element so long as the value and order of the arguments, the collating
        // sequence, and the locale are unchanged"). The text channel diverged the same way: `DISPLAY FUNCTION
        // SIN(0.00000000000000000001)` printed `1E-20`, CobolFloat.Display's binary64 E-notation, where the
        // SDIDI's own item-92 text (CobolDec.ToFunctionText) is `0.00000000000000000001`.
        // The residue this reaches is exactly the prose family with no §2023:15.4.1 r1 equivalent arithmetic expression
        // and no RenderDec body — ACOS, ASIN, ATAN, COS, SIN, TAN, LOG, LOG10, RANDOM: everything else with
        // NativeFamily.Binary64 has another carrier under a standard mode (FunctionCarrierLaw.DecidedByFunction).
        //
        // ⛔ UNDER A STANDARD MODE THE RESULT CONVERTS IN, IT DOES NOT QUANTIZE. The prose
        // family's returned value is an implementor-defined binary64 approximation in every mode (§2023:15.4.1 last ¶),
        // but under STANDARD-DECIMAL that approximation is CONTAINED IN an SDIDI (§2023:15.4.1) — CobolDec.FromApproximation,
        // its shortest round-trip decimal (an approximation is not a float data item, whose §2023:8.8.1.5.1 conversion is
        // the exact CobolDec.FromBinary64) — and lands at the receiver ONCE, instead of truncating to unscaled at a receiver-derived
        // working scale first (the triage rows RV-15.8.4-1 / RV-15.10.4-1 / RV-15.11.4-1 / RV-15.35.4-1 measured
        // the double quantization). A domain row's RealResult stays inside the conversion: it is the NaN → EC-ARGUMENT-FUNCTION
        // raise site, so the screen fires identically in every mode and every receiver shape (DomainScreenedResult).
        //
        // ⛔ AND THE ORDER IS STRUCTURAL, NOT POSITIONAL. The native arms live in <see cref="RenderFloatNative"/>,
        // which is not given the mode and cannot test it, so an arm added there CANNOT pre-empt the container rule
        // — the defect this shape closes was exactly an arm sitting one line too high. `num.StandardDecimal` is
        // read HERE and nowhere below (StandardModeReturnedValueContainerDriftTests proves the property over every
        // function of NativeFamily.Binary64, so a new float function inherits it without anyone remembering to).
        // The standard-mode lift is the ONE operand lift (NumericRenderer.DecOperand): an approximation enters by its shortest
        // round-trip decimal, a value derived from a float ITEM by §2023:8.8.1.5.1's conversion of the item (CobolDec.FromBinary64).
        EmitExpr result = DomainScreenedResult(ic, call);
        return num.StandardDecimal
            ? new NumX(num.DecOperandNode(new NumX(result, 0, Real: true, Approximate: approximation)), 0, Dec: true)
            : RenderFloatNative(result, approximation);
    }

    /// <summary>⛔ THE ONE PLACE A BINARY64 RESULT IS READ FOR A DOMAIN VIOLATION, AND ONLY A DOMAIN ROW'S. A
    /// row with a §15.x.3 value domain (<see cref="IntrinsicSig.Domain"/>: ACOS, ASIN, SQRT, LOG, LOG10, ANNUITY, PRESENT-VALUE)
    /// returns NaN exactly when its screen rejected argument-1 (§2023:15.3 AR14; a NaN argument satisfies no bound the rule
    /// states, so it is rejected too), and <c>NumericResults.RealResult</c> turns that NaN into the §2023:15.3 default. Any
    /// other row's NaN is a NaN ARGUMENT carried through (FUNCTION MAX (X Y), FUNCTION EXP (X), X a NaN FLOAT-LONG item; a body with no value for one
    /// asks <c>NumericResults.NoReturnedValue</c> itself):
    /// §2023:14.6.13.2 GR3 makes its reference EC-DATA-NOT-FINITE, raised at the argument (<c>CobolFloat.Sending</c>), and
    /// with that checking off the value transfers unchanged (DOC-A.1-70), so its result is the body's own. Reading every
    /// NaN as a domain breach raised EC-ARGUMENT-FUNCTION for those and replaced the NaN by 0.</summary>
    private static EmitExpr DomainScreenedResult(BoundIntrinsicCall ic, EmitExpr call) =>
        ic.Sig.Domain is IntrinsicDomain.None ? call : Body(IntrinsicBody.RealResult, call);

    /// <summary>The §2023:15.4.1 float family under NATIVE arithmetic — the receiver-shape arms, and ONLY those.
    /// <para>⛔ It is a separate method so the arithmetic mode is settled before any of this runs: the container
    /// question belongs to <see cref="RenderFloat"/>, this one answers the D16 quantization question. Deliberately
    /// mode-blind.</para></summary>
    private NumX RenderFloatNative(EmitExpr result, bool approximation)
    {
        // ⛔ WHETHER THIS VALUE LANDS AT ALL, AND AT WHAT SCALE AND MODE, IS ONE DECISION TAKEN ONCE ON
        // ReceiverContext (ReceiverContext.FloatLanding carries the derivation):
        // the FINAL TRANSFER into a fixed-point resultant lands at THAT identifier's scale with the statement's
        // ROUNDED mode (§2023:14.7.4.1 — "truncation is relative to the size provided for the resultant identifier";
        // §2023:14.7.4.3 GR2 — no ROUNDED phrase IS ROUNDED MODE IS TRUNCATION), which is exactly the landing
        // `MOVE FUNCTION SQRT(3) TO S` performs (§2023:14.6.8.2 GR4), so §2023:15.4.1's one-returned-value identity
        // holds across the two channels. EVERY OTHER SHAPE — a nested intermediate, a float receiver, a
        // receiver-less render — keeps the binary64, because there is no transfer here to quantize FOR.
        var landing = num.Receiver.FloatLanding(num.Outermost);
        // A float RECEIVER keeps the transcendental result in the binary64 pipeline (full precision — SQRT(2) into a
        // COMP-2 is 1.4142135623730951, not the scale-9 1.414213562); a fixed receiver quantizes through FromDouble
        // at the landing chosen just above. (D16 review finding.)
        //
        // ⛔ AND SO DOES A NESTED OPERAND — THE THIRD SHAPE, AND THE ONE THAT WAS MISSING.
        // A returned value feeding a larger expression is not transferred anywhere yet, so quantizing it at a
        // ≥9 working scale merely truncates it one digit too early and every operation above it propagates the
        // loss: `COMPUTE R = FUNCTION SQRT(3) * 2` into PIC 9V9(9) gave 3.464101614 where a COMP-2 item holding
        // the IDENTICAL binary64 gave 3.464101615, and `FUNCTION SQRT(10) ** 2` gave 9.999999998 against that
        // arm's 10.000000000. §2023:15.4.1 forbids the split — "the returned value is the same for all instances of a
        // given function within a single execution of the runtime element so long as the value and order of the
        // arguments, the collating sequence, and the locale are unchanged" — and the receiver-less RELATION
        // channel, which has always kept the binary64, already agreed with the COMP-2 item. Keeping it here makes
        // the four channels one value by CONSTRUCTION, and lets CombineCore's Real lane evaluate the expression
        // entirely in IEEE binary64 as numeric design D16 says it does. (Guard digits are NOT the alternative:
        // a landing cannot know how many multiplications sit above it, and two guarded scale-23 operands
        // multiply into a scale-46 product the Int128 carrier wraps — ReceiverContext.FloatLanding derives it.)
        //
        // ⛔ AND SO DOES A RECEIVER-LESS CONTEXT, UNDER NATIVE ARITHMETIC (the half no
        // working-scale choice can reach — the standard-mode arm above now owns the other modes, which is the
        // scope this citation always had).
        // §2023:15.4.1: "When native arithmetic is in effect, the characteristics and representation of the returned
        // value are defined by the implementor" — WiseOwl COBOL's determination is that the §2023:15.4.1 float family's
        // returned value IS a binary64, and the quantization exists ONLY to land it in a fixed-point receiver,
        // whose scale is what defines the quantization. With no receiver there is no scale to quantize TO, and the
        // arbitrary ws = 9 stand-in was not merely a different rendering — it was WRONG, because FromDouble
        // saturates: `IF FUNCTION EXP10(30) = FUNCTION EXP10(31)` evaluated TRUE (both sides saturating to the
        // same Int128.MaxValue) and `DISPLAY FUNCTION EXP10(31)` printed 170141183460469231731687303715.884105727.
        // Every consumer of a receiver-less numeric already has a Real arm and is MORE correct on it: a relation
        // compares natively (§2023:8.8.4.2.4 — "comparison proceeds by the rules of native arithmetic", the same arm a
        // COMP-2 operand takes), the text channel renders through the one CobolFloat.Display a float ITEM uses
        // (§2023:14.9.11.4 GR1), and a MOVE source lands through CobolFloat.ToScaledUnchecked AT THE RECEIVER'S SCALE — which is
        // the form that cannot hide a size error: the checked landing RAISES past the carrier and
        // the unchecked one keeps the low-order digits, so no saturation sentinel is ever stored as a value.
        // This is what makes FUNCTION SQRT(2) and a COMP-2 item holding that value the SAME value everywhere,
        // as a numeric intrinsic's value must be.
        // ⛔ EVERY ARM TAKES THE ONE SCREENED RESULT. FromDouble was once where an out-of-domain NaN became the §2023:15.3
        // EC-ARGUMENT-FUNCTION default (or the raise, under checking); leaving the value in binary64 skipped it, so
        // `COMPUTE R = FUNCTION ACOS(2)` gave the default 0 while `IF FUNCTION ACOS(2) = 0` propagated a raw NaN
        // and compared FALSE (found by the Phase-B §2023:15.55 refuter). The screen is now RenderFloat's
        // DomainScreenedResult, around the call before any arm, so a function's returned value does not depend on the
        // SHAPE of its receiver (§2023:15.4), and FromDouble lands a NaN as the value it is.
        // ⛔ THE BINARY64 THAT STAYS IS AN APPROXIMATION THE ENGINE PRODUCED, NOT A FLOAT ITEM'S CONTENT.
        // It is the SAME value a COMP-2 item holding it would carry, so every receiver-less channel (a
        // relation, the text channel, a MOVE source) still reads one binary64; but as an OPERAND it is flagged
        // Approximate, and NumericRenderer.CombineCore — the one place the lane is chosen — lifts it to the SDIDI
        // (its shortest-round-trip decimal) beside fixed-point operands, so `13.2 + FUNCTION SQRT(16)` is 17.2 and not
        // the 17.1 a truncating store of 13.199999999999999 + 4.0 gives.
        var value = new NumX(result, 0, Real: true, Approximate: approximation);
        if (!landing.Quantize)
            return value;
        // ⛔ ONE LANDING FOR EVERY FUNCTION OF THE FAMILY, WITH NO CODOMAIN CLAMP (a §15.x.4 clamp would be wrong).
        // A §15.x.4 bound (ACOS's [0, π], ASIN's and ATAN's ±π/2, RANDOM's [0, 1)) is a rule on the RETURNED
        // value, which the binary64 already satisfies; the value the resultant identifier receives is the returned
        // value ROUNDED per §2023:14.7.4.3 and checked per §2023:14.7.5 (§2023:14.9.8.4 GR2), so ROUNDED may legitimately land past
        // the bound (ACOS(-1) ROUNDED into 9V9999 is 3.1416) and a rounded value the receiver cannot hold is a size
        // error (RANDOM ROUNDED into V9(4)). A clamp would cut those back to 3.1415 and 0.9999 for a bare reference only:
        // `FUNCTION ACOS(-1) + 0` lands 3.1416, the nested arm above, and so does standard-decimal.
        // The quantizer's landing form past the carrier is the STATEMENT's: saturate under ON SIZE
        // ERROR / EC-SIZE checking (the capacity check raises), the low-order digits for the no-phrase store.
        // ⛔ THE VALUE IT LANDS IS THE APPROXIMATION'S, THE SAME ONE THE OPERAND LIFT AND THE RECEIVER-LESS LANDINGS READ:
        // FromDouble takes the binary64's shortest round-trip decimal (CobolDec.FromApproximation),
        // as the `Approximate: true` NumX of the keep-the-binary64 arm above does when a store or an alignment lands it
        // (NumericRenderer.StoreNode / EditedLandingNode / AlignNode read NumX.Approximate). Landing the binary EXPANSION stored
        // 0.000000 for `COMPUTE R = FUNCTION EXP10(-6)` and 0.000001 for `COMPUTE R = 0 + FUNCTION EXP10(-6)`.
        // ⛔ A VALUE DERIVED FROM A FLOAT ITEM LANDS BY THE ITEM'S EXACT BINARY VALUE, through the landing `COMPUTE R = F`
        // and `MOVE F` take: ABS (DN) of -2.5E+40 stores 73792 in its low five digits, not the 00000 of its 17-digit shortest decimal.
        if (!value.Approximate)
            return new NumX(K.FloatToScaled(value.Node, value.Approximate, landing.Scale, landing.Mode, num.CheckedLanding), landing.Scale);
        return new NumX(Body(IntrinsicBody.FromDouble, result, Int(landing.Scale), K.Mode(landing.Mode), num.CheckedFlagNode), landing.Scale);
    }

    // ── Argument rendering (the ONE NumericRenderer for every numeric-kind argument) ────────────────────────
    //
    // ⛔ THERE IS ONE ENTRY — `num.AsNum(operand, receiver)` — AND SEVERAL INTAKES OVER IT, WITH DIFFERENT VALUE
    // SEMANTICS. Every intake below therefore DECLARES its contract as `INTAKE(<class>)` in its doc comment:
    // every member that calls `num.AsNum(` declares one.
    // The classes are exhaustive and mean exactly this — what the intake does to the argument's VALUE:
    //
    //   EXACT        the operand on its own carrier at its own scale; nothing is rescaled or converted.
    //   LIFTED       lifted to the SDIDI; the VALUE is preserved (a float converts in per §2023:8.8.1.5.1).
    //   ALIGNED      rescaled UP to the argument list's common maximum scale; no digit lost, headroom spent.
    //   LANDED       landed into the exact Int128 lane at the RECEIVER's working scale — TRUNCATES past it.
    //   INTEGRAL     rescaled to scale 0 with truncation (the §2023:15.3 integer positions).
    //   APPROXIMATED converted to binary64; exactness past 2^53 is surrendered.
    //   PREDICATE    rendered only to ask a question; the text is discarded, so no value semantics apply.
    //
    // ⛔ THE VOCABULARY EXISTS BECAUSE A ROW ABOUT "WHAT HAPPENS TO AN ARGUMENT" WAS VERIFIED FROM ONE OF THEM
    // (row RV-15.4.1-p5). The adjudication rested on "Arg/RawArg/DecArg is the ONE argument intake
    // for the numeric channel", and the file carried several with different semantics — so a claim true of
    // `RawArg` (it renders an argument without redefining its value) was recorded against `Arg`, which is the one
    // intake that CAN redefine it. Reading a class name off the member is now the whole check.

    /// <remarks>INTAKE(LANDED) — an SDIDI operand (and, under a standard mode, a float) is LANDED into the exact <c>Int128</c> lane at the receiver's working scale, truncating past it — the one intake that can change the argument's VALUE, which is why no function whose definition FIXES its value may consume its argument through it.</remarks>
    private NumX Arg(BoundIntrinsicCall ic, int i) => Landed(RawArg(ic, i));

    /// <summary>
    /// ⛔ THE ONE SDIDI → EXACT-CARRIER LANDING FOR AN INTRINSIC ARGUMENT.
    /// </summary>
    /// <remarks>
    /// <para><see cref="NumX"/> has THREE carriers — exact scaled <see cref="Int128"/>, the <c>CobolDec</c> SDIDI,
    /// and binary64 — and this renderer's arms were written for two. Under <c>ARITHMETIC IS STANDARD-DECIMAL</c>
    /// every arithmetic expression renders as a <c>Dec</c> carrier (<c>NumericRenderer.CombineCore</c> /
    /// <c>Power</c>), so a §2023:15.3 type-10 arithmetic-expression argument — legal at 2014 and 2023 — was handed raw
    /// to a body expecting <c>Int128</c> and the user saw a Roslyn <c>CS1503</c> on conforming COBOL.</para>
    /// <para>⛔ IT IS LANDED HERE, AT <see cref="Arg"/>, AND NOT IN EACH ARM. Placing the arm in
    /// <c>NumericRenderer.Align</c> alone fixed only the variadic family that happens to route through it —
    /// measured: MAX / MIN / MOD / MEDIAN recovered while ABS, SIGN, INTEGER, FRACTION-PART and FACTORIAL still
    /// failed to compile, because those arms consume <c>Arg(...).Expr</c> (or <see cref="AsInt"/>) directly. Every
    /// numeric argument in this renderer originates HERE, so one landing covers all of them and the NEXT arm
    /// added is covered without anyone remembering to (feedback_change_the_dispatch_not_the_callers). Landing
    /// early also gives the SDIDI a compile-time <c>Scale</c>, so it participates in
    /// <see cref="AlignedArgs"/>'s common-scale maximum instead of contributing the placeholder 0 and dragging
    /// the whole argument list down to integer alignment.</para>
    /// <para>⚠ THE SCALE IS A CHOICE, AND IT IS AN IMPLEMENTOR'S CHOICE — NO CLAUSE PRESCRIBES IT. An SDIDI carries
    /// its exponent at RUN time, so there is no compile-time scale to preserve; the value lands through the same
    /// <c>WorkingScale(floor)</c> discipline the float family uses — the receiver's scale, never below
    /// <see cref="ReceiverContext.SdidiLandingScaleFloor"/>, capped at the receiver's <c>Int128</c> headroom by the
    /// receiver-bound argument. ⛔ THAT FLOOR IS NOT A NUMVAL RULE AND MUST NOT BE DESCRIBED AS ONE:
    /// §2023:15.67 prescribes no working scale
    /// at all — the family's value is fixed by §2023:15.67.4 RV1 and renders on the SDIDI carrier in every mode.
    /// ⛔ THE §2023:15.4.1 r1 FAMILY DOES NOT PASS THROUGH HERE: under a standard mode a
    /// Dec/float-bearing exact-family call routes to <see cref="RenderDec"/> BEFORE any landing, so this
    /// truncation serves only the residual non-EAE consumers (the integer-argument intake via
    /// <c>AsInt</c>, and the arms with no Dec body) — where scale-0/format semantics make the landing the
    /// defined behavior rather than an approximation.</para>
    /// ⛔ <b>AND A FLOAT OPERAND LANDS THE SAME WAY UNDER A STANDARD ARITHMETIC MODE.</b> This is
    /// where the ARITHMETIC MODE beats the float branch, which is the ordering `NUMERIC_DESIGN.md` D3
    /// states in words ("the mode branch runs BEFORE the D16 float branch") and which
    /// <c>NumericRenderer.CombineCore</c>, <c>NumericRenderer.Power</c> and <c>ConditionRenderer</c> all obey —
    /// <c>RenderNum</c> must obey it too: otherwise a single COMP-1/COMP-2 argument demotes the whole
    /// list to binary64 even under <c>ARITHMETIC IS STANDARD-DECIMAL</c>, where §2023:15.4.1 r1 is unconditional (the
    /// returned value <i>shall equal</i> the equivalent arithmetic expression) and §2023:8.8.1.5.2 GR1 converts every
    /// fixed-point operand into an SDIDI EXACTLY. MEASURED with the float branch ahead of the mode branch, with three 18-digit items and a COMP-2
    /// pair: <c>FUNCTION MEDIAN(H1 H2 H3 F1 F1)</c> returned 100000000000000004.76 where the SDIDI-exact answer
    /// is 100000000000000001, and <c>FUNCTION MAX(H1 H2 H3 F1)</c> returned the same 100000000000000004.76
    /// against 100000000000000003 — the three distinct 18-digit operands all collapse to ONE binary64 (the ulp
    /// at 1e17 is 16) and compare EQUAL, so the §2023:8.8.4.2.4 comparison the clause mandates never happens. The same
    /// operands without the float are exact in the same program.
    /// <para>The float converts through <see cref="NumericRenderer.DecOperand"/> — the compiler's own §2023:8.8.1.5.1
    /// conversion, the one <c>CombineCore</c> and <c>Power</c> already use — and then lands by the identical
    /// route a <c>Dec</c> operand takes. So there is ONE landing here, not a second mechanism beside the first,
    /// and the exact Int128 family evaluates the EAE as §2023:15.4.1 r1 requires.</para>
    /// <para>The landing of an argument already rendered in the argument context (<c>NumericRenderer.ArgumentReceiver</c>): it reads
    /// only the receiver's scale and integer-digit headroom (<see cref="ReceiverContext.WorkingScale"/>), which the argument context
    /// shares with the statement's receiver, and never a lane fact, so it reads the statement's receiver.</para>
    /// </remarks>
    private NumX Landed(NumX x) => num.Landed(x, num.Receiver);   // the ONE landing (NumericRenderer.Landed)

    // ── The STANDARD-DECIMAL body dispatch ──────────────────────────────────────────────────

    /// <summary>⛔ THE CONTEXT ARGUMENT <paramref name="i"/> IS RENDERED IN:
    /// <see cref="NumericRenderer.ArgumentReceiver"/> at the argument's position, a §2023:15.3 type 6 (integer) position or not. Every
    /// position renders without the receiver's floating-point facts; under a floating-point receiver a numeric position also keeps
    /// significance (<c>NumericLanes.ArgumentKeepsSignificance</c>).</summary>
    private ReceiverContext ReceiverFor(BoundIntrinsicCall ic, int i) =>
        num.ArgumentReceiver(ic.CarrierFacts.IsIntegerPosition(i));

    /// <summary>The context of an operand the intake reads without its index: an element of a table(ALL) argument or an argument of a
    /// variadic numeric list, and the leading rate of PRESENT-VALUE and a binary64-family argument-1, each at a §2023:15.3 type 10
    /// (numeric) position.</summary>
    private ReceiverContext NumericArgument => num.ArgumentReceiver(integerPosition: false);

    /// <summary>
    /// ⛔ AN ARGUMENT AS ITS POSITION TAKES IT, WITHOUT THE UNSCALED LANDING — the one indexed entry every numeric-channel
    /// intake and lane predicate reads (<see cref="Arg"/>, <see cref="Dbl"/>, <see cref="DecArg"/>, <see cref="IntArg"/>,
    /// <see cref="Operands"/>). At a §2023:15.3 type-6 position it is the operand's INTEGER.
    /// </summary>
    /// <remarks>
    /// <para>§2023:15.3 type 6: "An arithmetic expression that will always result in an integer value or an integer data item
    /// shall be specified." Strict conformance refuses a data item or literal that is not one (COBOL1627) and fails open on an arithmetic expression it cannot prove non-integral, so an expression (<c>A9 * 7</c>,
    /// <c>A ** 3</c>) brings a fractional or SDIDI-carried value to such a position in every mode, and
    /// <c>--permissive</c> also a floating-point item or a fixed-point item with fraction digits — and
    /// docs/CONFORMANCE.md DOC-A.1-124 fixes what it then means: an integer when its value has no nonzero fraction
    /// digit, otherwise EC-ARGUMENT-FUNCTION with checking on and the TRUNCATED integer with it off. That is a
    /// property of the POSITION, so it is taken here, ONCE, before any arm or lane predicate sees the operand, on every
    /// carrier, keeping the operand's VALUE or saying it cannot. An SDIDI operand STAYS on the SDIDI
    /// (<c>NumericArguments.IntegerArgUnboundedDec</c>): it holds 34 significant digits at ANY exponent, so its integer
    /// reaches far past <c>Int128</c> — MOD(10 ** 40, 3) and MOD(A ** 3, B) of a 15-digit A
    /// are integers the SDIDI body evaluates, and landing them on <c>Int128</c> would be EC-SIZE-OVERFLOW. A fixed-point operand's integer fits the <c>Int128</c> carrier its
    /// unscaled value already rides, and a binary64 one is the integer of its exact expansion on the run-time-scaled exact form
    /// (<c>NumericArguments.IntegerArgExact</c>), however large. A bounded body narrows the integer again through
    /// <see cref="IntArg"/> and keeps its own range raise.</para>
    /// <para>⛔ IT NEVER SATURATES. Clamping a binary64 past the carrier to
    /// <see cref="Int128.MaxValue"/> answers for a DIFFERENT integer, so every function whose value depends on its
    /// argument's value would answer silently wrong — MOD(1.0E39, 7) = 1 where the integer 10³⁹'s binary64 value answers
    /// 5, ANNUITY(0, 1.0E39) = 1 / 1.7e38. The clamp is right only where the function's answer is CONSTANT past a
    /// bound, and that is the arm's knowledge, not the position's: such an arm takes <see cref="IntArgWideSaturating"/>
    /// instead.</para>
    /// <para>⛔ THE ARMS DO NOT EACH DECIDE: three that did decided wrong, as shown by
    /// <c>IntrinsicIntegerPositionPermissiveDriftTests</c> over every verified type-6 position: MOD's scaled arm would align
    /// 7.5 and answer MOD(7.5, 3) = 1.5 where the integer 7 answers 1; a float at COMBINED-DATETIME's argument-1
    /// would move the call to the binary64 lane, whose body adds 143951.5 as it stands; ANNUITY's binary64 body would take 3.5
    /// periods. A function's value must not depend on how its argument was stored. And because an integer has no
    /// binary64-ness, a float at a type-6 position does not move a
    /// call to the binary64 lane at all: <see cref="AnyRealArgument"/> reads this, so the lane is entered only through a
    /// type-10 (numeric) position, where §2023:15.4.1's licence is an approximation of the equivalent arithmetic expression's
    /// own binary64 operand.</para>
    /// <para>INTAKE(EXACT) — the operand on its OWN carrier at its OWN scale, nothing rescaled, converted or truncated —
    /// EXCEPT at a §2023:15.3 type-6 position, where it is INTEGRAL: an SDIDI operand becomes its integer on the SDIDI, a
    /// float its integer on the exact form, and a fractional fixed-point operand lands at scale 0 through the type-6 intake (a
    /// scale-0 fixed-point integer passes as it stands).</para>
    /// <para>⛔ AN ARITHMETIC EXPRESSION PAST THE Int128 CARRIER (a nested product of 39 to 77 digits, <c>NumX.Wide</c>) IS
    /// LOWERED HERE, and only here, for the consumers that have no wide form: <see cref="RawWideArg"/> keeps it exact and this
    /// settles it into the SDIDI by round-to-odd, as <c>NumericRenderer.Settle</c> does for every receiver-less operand.
    /// The exact family never reads it lowered: <see cref="RenderWide"/> evaluates such a call on the wide form
    /// first, so <c>ABS (BIG * BIG * K3)</c> of 18-, 18- and 3-digit items is the exact 39-digit product, as
    /// GnuCOBOL's arbitrary-precision argument temporary is. The bounded integer positions still take the image, and rightly:
    /// a value past 34 significant digits is outside the function's domain on either form. MEAN divides the exact wide sum ONCE
    /// (<see cref="RenderWide"/>'s <c>MeanScaled</c> arm, <c>StatisticalFunctions.MeanWide</c>), and the binary64 family's
    /// ill-conditioned bodies take the exact wide value (<see cref="WideLeadArg"/>, <see cref="Binary64Intake.WideLead"/>): SIN of a
    /// 39-digit product reduces that product, not an image some 999 radians away. The consumers that still read the image, each
    /// for the reason its value cannot depend on the lost digits: EXP, EXP10 and SQRT (condition numbers of at most 709, 709 and ½,
    /// against an image error of 10^−34 relative), the bounded integer positions, COMBINED-DATETIME's argument-2, and every
    /// STANDARD-DECIMAL body (§2023:8.8.1.5.2 GR1 rounds the operand there). Under native arithmetic the SDIDI lane itself takes the exact
    /// value (<see cref="ExactValueArg"/>): VARIANCE, STANDARD-DEVIATION and PRESENT-VALUE, and the exact
    /// family beside an SDIDI or binary64 argument, form their value from <c>CobolExact</c> arguments and round it once.</para>
    /// </remarks>
    private NumX RawArg(BoundIntrinsicCall ic, int i) => NumericRenderer.LowerWide(RawWideArg(ic, i));

    /// <summary>
    /// ⛔ AN ARGUMENT AS ITS POSITION TAKES IT, KEEPING THE EXACT WIDE FORM — <see cref="RawArg"/>'s intake before
    /// the lowering: the operand rendered with <c>keepWide</c>, so an arithmetic expression past the <see cref="Int128"/> carrier
    /// arrives as the exact 256-bit intermediate (<c>NumX.Wide</c>) the arithmetic statements and the relation already keep.
    /// </summary>
    /// <remarks>
    /// <para>INTAKE(EXACT) — the operand on its OWN carrier at its OWN scale, the exact wide form included, nothing rescaled,
    /// converted or truncated — EXCEPT at a §2023:15.3 type-6 position, where it is INTEGRAL by the one intake of every carrier: an
    /// SDIDI operand becomes its integer on the SDIDI, a wide one its integer on the wide form
    /// (<c>NumericArguments.IntegerArgWide</c>, so MOD (BIG * BIG * K3, 1000) sees every digit of its dividend and the
    /// integrality test reads the exact fraction), a run-time-scaled exact one (<c>NumX.Exact</c>) its integer on
    /// its own carrier (<c>NumericArguments.IntegerArgExact</c>), a binary64 its integer on that same exact form, a fractional
    /// fixed-point operand lands at scale 0 through the type-6 intake. Under ARITHMETIC IS STANDARD a standard intermediate data item argument of a function with no
    /// equivalent arithmetic expression is first rounded to 31 digits, the rule's own value of the argument (<see cref="StandardArgument"/>,
    /// §2002:8.8.1.3.1.3 situation 2).</para>
    /// <para>⛔ AN EXACT VALUE IT RETURNS IS OWED A SETTLEMENT: its readers are
    /// <see cref="RawArg"/>, which lowers it, <see cref="RenderWide"/>, whose result is a <c>NumX.Wide</c> that
    /// <c>NumericRenderer</c> settles at its public entry like any nested product (and which declines a <c>NumX.Exact</c>), and
    /// <see cref="ExactValueArg"/>, which takes it as the <c>CobolExact</c> it is.</para>
    /// </remarks>
    private NumX RawWideArg(BoundIntrinsicCall ic, int i)
    {
        // ⛔ ONE INTAKE PER ARGUMENT, HOWEVER MANY READERS ASK. The facts the carrier law reads (Rendered), RenderWide
        // and the chosen arm each read the call's arguments, and a
        // nested call was rendered whole by each, so the work multiplied per level of nesting (an ABS chain of depth d rendered
        // its leaf 3*4^(d-1) times). The intake is a function of the argument node, its position and the context it is rendered
        // in (ReceiverFor), and rendering has no effect but its text (a table(ALL) binding draws a fresh lambda-parameter name, and
        // a repeated text keeps its own), so the first render is the answer for every later reader.
        if (ic.Args[i] is BoundFieldOperand { Place: TableAllPlace })
            throw new InvalidOperationException($"FUNCTION {ic.Sig.Name}: argument {i + 1} is a table(ALL) argument, whose elements are read inside the enumeration that binds "
                + "their index vector (AllArgsExpr) and whose facts are its element's (ArgShape)");
        var key = new IntakeKey(ic, i, ReceiverFor(ic, i));
        if (!_intakes.TryGetValue(key, out NumX taken)) _intakes.Add(key, taken = Take());
        return taken;

        NumX Take()
        {
            NumX x = num.AsNum(ic.Args[i], ReceiverFor(ic, i), keepWide: true);
            x = StandardArgument(ic, x);
            if (!ic.Sig.IsIntegerPosition(i)) return x;
            if (x.Real) _floatsAtIntegerPositions[key] = x;
            return AtIntegerPosition(x, UndecidedIntegerSite(ic, i));
        }
    }

    /// <summary>A value as a §2023:15.3 type-6 position takes it, its integer on its own carrier (<see cref="RawWideArg"/>'s rule);
    /// <paramref name="site"/> adds the run-time integrality check where the value is undecided at compile time.</summary>
    /// <remarks>A binary64 is the integer its content is, every digit of it (<c>CobolExact.FromBinary64</c>), on the exact form: 1.0E+39 is an
    /// integer (§2023:15.64.3 AR1) past the Int128 carrier, and a function whose value depends on it (MOD, ANNUITY, RANDOM,
    /// BOOLEAN-OF-INTEGER) has a value for it. An arm that lands an integer of its own takes the operand itself (<see cref="IntegerLanding"/>).</remarks>
    private static NumX AtIntegerPosition(NumX x, (string Function, int Argument)? site)
    {
        if (!(x.Real || x.Dec || x.Exact || x.Scale != 0)) return x;
        if (x.Real)
        {
            NumX tested = site is { } f ? x with { Node = Checked(IntrinsicBody.CheckedIntegerArgumentReal, x.Node, null, f) } : x;
            return new NumX(Plain(IntrinsicBody.IntegerArgExact, NumericRenderer.ExactOperandNode(tested with { Approximate = false })), 0, Exact: true, Precision: 0);
        }
        if (x.Wide)
        {
            EmitExpr wide = site is { } w ? Checked(IntrinsicBody.CheckedIntegerArgumentWide, x.Node, x.Scale, w) : x.Node;
            return new NumX(Plain(IntrinsicBody.IntegerArgWide, wide, Int(x.Scale)), 0, Wide: true,
                Digits: x.Scale > 0 ? Math.Max(1, x.Digits - x.Scale) : x.Digits - x.Scale);
        }
        if (x.Exact)
            return new NumX(Plain(IntrinsicBody.IntegerArgExact, site is { } e ? Checked(IntrinsicBody.CheckedIntegerArgumentExact, x.Node, null, e) : x.Node), 0,
                Exact: true, Precision: 0);
        return x.Dec
            ? x with { Node = Plain(IntrinsicBody.IntegerArgUnboundedDec, site is { } d ? Checked(IntrinsicBody.CheckedIntegerArgumentDec, x.Node, null, d) : x.Node), WithPrecision = null }
            : new NumX(IntegerIntake(x, wide: true, site), 0);
    }

    /// <summary>⛔ THE INTAKE OF A TOTAL INTEGER ARGUMENT WHOSE VALUE THE <c>Int128</c> CARRIER MAY NOT HOLD: <paramref name="x"/>, an integer
    /// already (<see cref="AtIntegerPosition"/>), as its exact value (<c>CobolExact</c>), or null when it is on the Int128 lane, which the
    /// function's ordinary body takes (<see cref="AsIntWide"/>).</summary>
    private static EmitExpr? ExactInteger(NumX x) =>
        x.Wide || x.Exact || x.Dec || x.U ? NumericRenderer.ExactOperandNode(x) : null;

    /// <summary>The memo of <see cref="RawWideArg"/>: one intake per argument node, position and context.</summary>
    private readonly Dictionary<IntakeKey, NumX> _intakes = [];

    /// <summary>The binary64 operands <see cref="RawWideArg"/> took as an integer, as they were before it (<see cref="IntegerLanding"/>).</summary>
    private readonly Dictionary<IntakeKey, NumX> _floatsAtIntegerPositions = [];

    /// <summary>An argument an arm lands as one integer: a binary64 operand lands ONCE, from its own carrier, so that a value no integer holds
    /// is refused once and reaches the function as one its rules refuse.</summary>
    private EmitExpr IntegerLanding(BoundIntrinsicCall ic, int i, bool wide)
    {
        NumX taken = RawArg(ic, i);
        return _floatsAtIntegerPositions.TryGetValue(new IntakeKey(ic, i, ReceiverFor(ic, i)), out NumX operand)
            ? IntegerIntake(operand, wide, UndecidedIntegerSite(ic, i)) : IntegerIntake(taken, wide);
    }

    /// <summary>An intake's identity: the call NODE (by reference — two equal-looking calls of two statements are two intakes), the
    /// argument's position and the context it is rendered in.</summary>
    private readonly struct IntakeKey(BoundIntrinsicCall call, int index, ReceiverContext context) : IEquatable<IntakeKey>
    {
        public BoundIntrinsicCall Call { get; } = call;
        public int Index { get; } = index;
        public ReceiverContext Context { get; } = context;
        public bool Equals(IntakeKey other) => ReferenceEquals(Call, other.Call) && Index == other.Index && Context.Equals(other.Context);
        public override bool Equals(object? obj) => obj is IntakeKey k && Equals(k);
        public override int GetHashCode() => HashCode.Combine(RuntimeHelpers.GetHashCode(Call), Index, Context);
    }

    /// <summary>⛔ THE SITE OF THE RUN-TIME INTEGER CHECK (kb/Work PB5889): non-null exactly when the argument at the integer position
    /// <paramref name="i"/> is one the compile-time screen neither proved nor refuted (<see cref="TypeSixClassifier.NeedsRunTimeIntegerCheck"/>),
    /// so the value is tested where it is evaluated and a failure names the function and the argument. The failure takes the one
    /// path of every broken argument rule: a COBOL-85 element terminates the run unit (the 1985 text has no
    /// exception conditions; §1993:p.B-46 lets the run terminate), a later one raises EC-ARGUMENT-FUNCTION (§2023:15.3 AR14).</summary>
    

    /// <summary>A written argument as its function receives it under ARITHMETIC IS STANDARD: a standard intermediate data item (an
    /// arithmetic expression's result, <c>NumX.Dec</c>) that "is the argument of a function and there is no equivalent arithmetic
    /// expression defined for the rules of the function" is rounded to 31 digits (§2002:8.8.1.3.1.3 situation 2),
    /// unless the function is one whose argument keeps all 32 (<see cref="IntrinsicCarrierRules.RoundsStandardArgument"/>). So
    /// FUNCTION INTEGER-OF-DATE (20000100 + 1 / K * K), K = 3 - the 32-digit 20000100.999999999999999999999999 - receives the date 20000101. Every
    /// other mode and argument is unchanged (<see cref="NumericRenderer.SidiRoundedNode"/>). An element of a table(ALL) argument is a data
    /// item, never a standard intermediate data item, so this written-argument intake is the whole of the rule.</summary>
    private NumX StandardArgument(BoundIntrinsicCall ic, NumX x) =>
        num.StandardIntermediate && x.Dec && IntrinsicCarrierRules.RoundsStandardArgument(ic.Sig.Id, ctx.Data.DialectLevel)
            ? x with { Node = num.SidiRoundedNode(x), WithPrecision = null }
            : x;

    /// <summary>
    /// ⛔ THE WIDE INTEGER INTAKE FOR AN ARGUMENT WHOSE FUNCTION ANSWERS THE SAME PAST A BOUND — the one place a binary64
    /// operand past the <c>Int128</c> carrier is CLAMPED to the carrier's extreme of its sign
    /// (<c>NumericArguments.IntegerArgSaturatingReal</c>) instead of raising.
    /// </summary>
    /// <remarks>
    /// <para>The clamp substitutes one integer for another, so it is correct exactly where the returned value cannot tell
    /// them apart. Members, each with its runtime witness in
    /// <c>IntrinsicCarrierAgreementDriftTests.TheTotalArguments_AnswerPastLong_AndRaiseNothingUnderChecking</c>:
    /// TEST-DATE-YYYYMMDD / TEST-DAY-YYYYDDD argument-1 (§2023:15.90.4 RV1a / §2023:15.91.4 RV1a — a CATCH-ALL verdict for every
    /// integer outside the window, however far), FIND-STRING argument-3 (§2023:15.37.4 RV2/r3 — ignoring at least as many
    /// matches as exist answers 0, and a negative count ignores none), and FACTORIAL (§2023:15.36.3 AR1 admits every integer that is
    /// not negative, and past the last factorial the carrier holds each one is the same size error). None of them refuses a value for its size, so a raise there would be
    /// manufactured (§2023:15.3 has no incorrect argument to key on). A function whose value DEPENDS on the integer — MOD,
    /// RANDOM's seed, ANNUITY's periods, BOOLEAN-OF-INTEGER's bit configuration — never takes it.</para>
    /// <para>INTAKE(INTEGRAL) — the operand as an integer on the <c>Int128</c> carrier: a fixed-point carrier through
    /// <see cref="AsIntWide"/>, a binary64 or an SDIDI one integrality-tested (DOC-A.1-124) and clamped past the
    /// carrier. The SDIDI needs the clamp as much as binary64 does: its integer reaches far past <c>Int128</c>, and
    /// <c>TEST-DATE-YYYYMMDD(10 ** 40)</c> under STANDARD-DECIMAL was a fatal EC-SIZE-OVERFLOW through the wide landing,
    /// where §2023:15.90.4 RV1a answers 1.</para>
    /// </remarks>
    private EmitExpr IntArgWideSaturating(BoundIntrinsicCall ic, int i, long refused = RefusedBySign)
    {
        NumX x = num.AsNum(ic.Args[i], ReceiverFor(ic, i));
        var site = UndecidedIntegerSite(ic, i);
        return x.Real ? Plain(IntrinsicBody.IntegerArgSaturatingReal, site is { } r ? Checked(IntrinsicBody.CheckedIntegerArgumentReal, x.Node, null, r) : x.Node, Lng(refused))
            : x.Dec ? Plain(IntrinsicBody.IntegerArgSaturatingDec, site is { } d ? Checked(IntrinsicBody.CheckedIntegerArgumentDec, x.Node, null, d) : x.Node, Lng(refused))
            : IntegerIntake(x, wide: true, site, refused);
    }

    /// <summary>Every argument as its position takes it (<see cref="RawArg"/>), in order, for a call with no table(ALL) argument.</summary>
    private IEnumerable<NumX> Operands(BoundIntrinsicCall ic) => Enumerable.Range(0, ic.Args.Count).Select(i => RawArg(ic, i));

    /// <summary>⛔ THE FACTS OF AN ARGUMENT AS ITS POSITION TAKES IT, what a lane predicate asks: a written argument's are its intake's (<see cref="RawWideArg"/>, or with
    /// <paramref name="lowered"/> <see cref="RawArg"/>'s); a table(ALL) argument's are its element's read, from the element item's description
    /// (<see cref="NumericRenderer.ReadShape"/>), since the element is read only inside the enumeration that binds its index vector (<see cref="AllArgsExpr"/>). An element is
    /// a data item, never wide or exact, so the lowering leaves its facts as they are; at a §2023:15.3 type-6 integer position its intake would change them, a shape the
    /// enumeration does not build, which is refused by name.</summary>
    private NumShape ArgShape(BoundIntrinsicCall ic, int i, bool lowered)
    {
        if (ic.Args[i] is not BoundFieldOperand { Place: TableAllPlace all }) return (lowered ? RawArg(ic, i) : RawWideArg(ic, i)).Shape;
        var element = num.ReadShape(all);
        if (ic.Sig.IsIntegerPosition(i) && (element.Real || element.Dec || element.Scale != 0))
            throw new InvalidOperationException($"FUNCTION {ic.Sig.Name}: the table(ALL) argument {i + 1} at an integer position has elements of scale {element.Scale}, "
                + "which the enumeration takes without the type-6 intake");
        return element;
    }

    /// <summary>Every argument's facts as its position takes it (<see cref="ArgShape"/>, lowered), in order — what a lane predicate asks.</summary>
    private IEnumerable<NumShape> OperandShapes(BoundIntrinsicCall ic) => Enumerable.Range(0, ic.Args.Count).Select(i => ArgShape(ic, i, lowered: true));

    /// <summary>An argument lifted to a <c>CobolDec</c> expression from its RAW carrier: a Dec operand passes
    /// through, a float converts per §2023:8.8.1.5.1, a fixed-point operand lifts through <see cref="NumericRenderer.DecOperand"/>
    /// (exactly within the SDIDI's 34 digits, rounded once past them — §2023:8.8.1.5.2 GR1) — never quantized to a working scale.</summary>
    /// <remarks>INTAKE(LIFTED) — lifted to the SDIDI from the RAW carrier — exact for a fixed-point operand within 34 digits and rounded once past them (§2023:8.8.1.5.2 GR1), §2023:8.8.1.5.1 for a float; the value is preserved up to the SDIDI's own precision, the carrier is not.</remarks>
    private EmitExpr DecArg(BoundIntrinsicCall ic, int i) => num.DecOperandNode(RawArg(ic, i));

    /// <remarks>INTAKE(LIFTED) — the variadic form of <see cref="DecArg"/> — same contract, per element.</remarks>
    private EmitExpr[] DecArgList(BoundIntrinsicCall ic) =>
        ArgArray(ic, 0, DecType, DecOf) is { } array ? [array] : [.. Enumerable.Range(0, ic.Args.Count).Select(i => DecArg(ic, i))];

    /// <summary>One operand lifted to a <c>CobolDec</c> from its RAW carrier — the per-operand form of <see cref="DecArg"/>
    /// (a table(ALL) element renders here inside its enumeration lambda).</summary>
    /// <remarks>INTAKE(LIFTED) — the per-operand form of <see cref="DecArg"/> — same contract.</remarks>
    private EmitExpr DecOf(BoundOperand a) => num.DecOperandNode(num.AsNum(a, NumericArgument));

    /// <summary>⛔ AN ARGUMENT AS ITS EXACT VALUE (<c>CobolExact</c>): the position intake keeping the wide form
    /// (<see cref="RawWideArg"/>, so a §2023:15.3 type-6 position is still its integer), then <see cref="NumericRenderer.ExactOperand"/> —
    /// never <see cref="DecArg"/>'s 34-digit image of a wide argument. The intake of the native SDIDI lane's <c>…Exact</c> bodies.</summary>
    /// <remarks>INTAKE(EXACT) — the operand on its own carrier with every digit; a binary64 as its one SDIDI conversion.</remarks>
    private EmitExpr ExactValueArg(BoundIntrinsicCall ic, int i) => NumericRenderer.ExactOperandNode(RawWideArg(ic, i));

    /// <remarks>INTAKE(EXACT) — the variadic form of <see cref="ExactValueArg"/> — same contract, per element (a table(ALL) element
    /// is a data item, never wide).</remarks>
    private EmitExpr[] ExactValueArgList(BoundIntrinsicCall ic) =>
        ArgArray(ic, 0, ExactType, a => ExactValueOf(ic, a)) is { } array ? [array]
            : [.. Enumerable.Range(0, ic.Args.Count).Select(i => ExactValueArg(ic, i))];

    /// <summary>One operand as its exact value: a written argument through <see cref="ExactValueArg"/> (its own position's intake),
    /// an element of a table(ALL) argument directly.</summary>
    /// <remarks>INTAKE(EXACT) — the per-operand form of <see cref="ExactValueArg"/> — same contract.</remarks>
    private EmitExpr ExactValueOf(BoundIntrinsicCall ic, BoundOperand a)
    {
        for (int i = 0; i < ic.Args.Count; i++)
            if (ReferenceEquals(ic.Args[i], a)) return ExactValueArg(ic, i);
        return NumericRenderer.ExactOperandNode(num.AsNum(a, NumericArgument));
    }

    /// <summary>⛔ THE CONTENT A SELECTION RETURNS, ITS SIGN OVER A ZERO INCLUDED: MAX, MIN and an odd MEDIAN return "the content of the
    /// argument-1" they select (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.61.1), and a MOVE places the sign of that content in its
    /// receiver (§2023:14.9.25.4 GR6d.2.a). The scaled lanes return a value, which has one zero, so a call some argument of which
    /// can be a negative zero (<see cref="SendersSignStore.ReturnsNegativeZeroContent"/>) selects among exact values that keep the
    /// sign (<c>CobolExact.FromContent</c>) and returns the selected one whole; every other argument enters as it does the exact lane
    /// (<see cref="ExactValueOf"/>), a nested selection by this same rule. Null when no argument needs it: a list of floating-point
    /// items returns the binary64 it selects, sign bit and all, on its own lane. MEDIAN of a number of arguments the compiler does not know
    /// keeps its own lane under a standard mode, whose even mean is that arithmetic's.</summary>
    internal NumX? SelectedContent(BoundIntrinsicCall ic)
    {
        if (!SelectsFixedNegativeZero(ic) || ic.Sig.Name is "MEDIAN" && ic.Args.Count % 2 == 0 && num.StandardDecimal) return null;
        using var own = Own();
        using var arithmetic = ctx.InOperationArithmetic(ic);
        EmitExpr[] list = ArgArray(ic, 0, ExactType, a => ContentOf(ic, a)) is { } array ? [array] : [.. ic.Args.Select(a => ContentOf(ic, a))];
        return new NumX(ic.Sig.Name switch
        {
            "MAX" => Body(IntrinsicBody.MaxExact, list),
            "MIN" => Body(IntrinsicBody.MinExact, list),
            _ => Body(IntrinsicBody.MedianExact, [Mode, .. list]),
        }, 0, Exact: true);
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
            B.Call(RuntimeRefs.CobolExact.FromContent, null, ctx.RequiredTree("IntrinsicRenderer").Places.Read(place), Int(place.Item.Pic!.Scale),
                ctx.RequiredTree("IntrinsicRenderer").Places.Profile(place.Item)),
        BoundComputedOperand { IsNumericFunctionValue: true, Expr: BoundIntrinsicCall nested } when SelectedContent(nested) is { } content => content.Node,
        _ => ExactValueOf(ic, a),
    };

    /// <summary>One operand as a C# double from its RAW carrier — the per-operand form of <see cref="Dbl"/>.</summary>
    /// <remarks>INTAKE(APPROXIMATED) — binary64 from the RAW carrier — exactness past 2^53 is surrendered. §2023:15.4.1's native latitude permits that for an equivalent-arithmetic-expression function; a standard mode and a value-fixing definition do not.</remarks>
    private EmitExpr DblOf(BoundOperand a) => num.RealOperand(num.AsNum(a, NumericArgument));

    // ── table(ALL) arguments — the enumeration seam (ISO §2023:15.3) ─────────────────────────────

    /// <summary>The raw storage of an argument under a one-way transfer (CONVERT's ANY source, §2023:15.19.3 AR7; BYTE-LENGTH's argument): <see cref="PlaceTree.StorageImage"/>.</summary>
    private EmitExpr StorageOf(Place p) => ctx.RequiredTree("IntrinsicRenderer").Places.StorageImage(p, transfer: true);

    /// <summary>The C# expression enumerating a table(ALL) argument's elements as a <c>T[]</c>:
    /// <c>IntrinsicArguments.AllArgs</c> over the place's ranges — each a lambda over the index vector, so a nested
    /// dynamic-capacity table's capacity reads the OUTER occurrence's — with the element rendered by
    /// <paramref name="element"/> from the element operand (its subscripts are the index variable's slots).</summary>
    /// <param name="lead">When given, renders the FIRST enumerated element instead (<c>IntrinsicArguments.AllArgs</c>'s
    /// lead lambda) — the table(ALL) is the leading argument and its first element is argument-1.</param>
    private EmitExpr AllArgsExpr(TableAllPlace all, EmitType csType, Func<BoundOperand, EmitExpr> element,
        Func<BoundOperand, EmitExpr>? lead = null)
    {
        var e = new BoundFieldOperand(all.Element);
        var tree = ctx.RequiredTree("IntrinsicRenderer");
        return TableAllArgs(tree.Builder, tree.Places, csType, all, () => element(e), lead is null ? null : () => lead(e));
    }

    /// <summary>The argument list from position <paramref name="from"/> on as ONE <c>T[]</c> expression when a
    /// table(ALL) argument is among them (else null — the caller keeps its comma-list form, byte-identical to
    /// before): runs of written operands become array literals, each ALL an <see cref="AllArgsExpr"/>, joined
    /// in source order by <c>IntrinsicArguments.ArgConcat</c> — the ONE array a <c>params ReadOnlySpan&lt;T&gt;</c> body takes.</summary>
    /// <param name="lead">When given, renders the list's FIRST argument (the operand at <paramref name="from"/>, or
    /// the first element that operand's table(ALL) enumerates) — a leading argument with its own intake.</param>
    internal EmitExpr? ArgArray(BoundIntrinsicCall ic, int from, EmitType csType, Func<BoundOperand, EmitExpr> render,
        Func<BoundOperand, EmitExpr>? lead = null)
    {
        if (!ic.Args.Skip(from).Any(a => a is BoundFieldOperand { Place: TableAllPlace })) return null;
        var arrayType = new ArrayType(csType);
        var parts = new List<EmitExpr>();
        var run = new List<EmitExpr>();
        void Flush() { if (run.Count > 0) { parts.Add(ArrayOfItems(csType, run.Select(item => Returned(B, item, csType)))); run.Clear(); } }
        Func<BoundOperand, EmitExpr>? firstLead = lead;   // consumed by the first argument only
        foreach (var a in ic.Args.Skip(from))
        {
            if (a is BoundFieldOperand { Place: TableAllPlace all }) { Flush(); parts.Add(AllArgsExpr(all, csType, render, firstLead)); }
            else run.Add((firstLead ?? render)(a));
            firstLead = null;
        }
        Flush();
        return parts.Count == 1 ? parts[0]
            : B.Call(new MethodInstance(RuntimeRefs.IntrinsicArguments.ArgConcat, [csType]), null, B.ArrayInit(arrayType, [.. parts]));
    }

    /// <summary>A body with a LEADING positional argument and a <c>params</c> tail (PRESENT-VALUE's rate, then the
    /// amounts): the tail may enumerate; a table(ALL) in the LEADING position itself is legal too (§2023:15.3 puts no
    /// position on the ALL — "as if each table element … were specified"), so then the flat list is bound once
    /// and split at run time.</summary>
    /// <param name="lead">The LEADING argument's own intake (PRESENT-VALUE's screened discount base), in place of
    /// <paramref name="render"/>. ⛔ Also when that argument is itself a table(ALL): the lead then
    /// renders the enumeration's FIRST element — argument-1 (ISO §2023:15.3 AR14's left-to-right order) — from the
    /// element operand, inside the walk (<c>IntrinsicArguments.AllArgs</c>'s lead lambda), before it joins the list.
    /// Screening the list's <c>[0]</c> instead read a binary64 image: a legal rate −0.99999999999999999999 had
    /// already become −1.0 there and was refused under §2023:15.74.3 r2.</param>
    private EmitExpr LeadThenTail(BoundIntrinsicCall ic, RuntimeBody method, EmitExpr[] prefix, EmitType csType, Func<BoundOperand, EmitExpr> render, EmitExpr[]? mid = null, Func<BoundOperand, EmitExpr>? lead = null)
    {
        if (ic.Args[0] is BoundFieldOperand { Place: TableAllPlace })
        {
            // IntrinsicArguments.With(list, xs => body(prefix…, xs[0], mid…, xs.AsSpan(1))): the list is evaluated once, its first element the leading argument
            var list = ArgArray(ic, 0, csType, render, lead)!;
            var arrayType = new ArrayType(csType);
            // a fresh name for each binding: one may stand in another's list, and a nested binding's parameter must not hide the outer one
            var parameter = B.Stamp(new ParameterDecl(ctx.RequiredTree("IntrinsicRenderer").Names.Next(NameStems.TableAllArguments), arrayType, Nullability.Oblivious, null));
            EmitExpr Xs() => B.Load(B.ParamAt(0, parameter.Name, arrayType));
            var rest = B.Call(new MethodInstance(RuntimeRefs.MemoryExtensions.AsSpan_TArray_Int32, [csType]), null, Xs(), Int(1));
            var body = Body(method, [.. prefix, B.Load(B.ElementAt(Xs(), Int(0))), .. mid ?? [], rest]);
            var lambda = B.Lambda(null, [parameter], B.Block(B.Return(body)), new GenericInstance(RuntimeRefs.Types.Func_2, [arrayType, body.Type]), isStatic: false);
            return B.Call(new MethodInstance(RuntimeRefs.IntrinsicArguments.With, [arrayType, body.Type]), null, list, lambda);
        }
        EmitExpr[] tail = ArgArray(ic, 1, csType, render) is { } array ? [array] : [.. ic.Args.Skip(1).Select(render)];
        return Body(method, [.. prefix, (lead ?? render)(ic.Args[0]), .. (mid ?? []), .. tail]);
    }


    /// <summary>⛔ A NATIVE CROSS-ALIGNING LIST THAT LEAVES THE Int128 CARRIER IS EVALUATED ON THE EXACT FAMILY'S WHOLE VALUE (also for a list whose arguments all have a bound): the arguments enter as their exact values and the sum,
    /// difference or halved sum is returned unrounded, for the receiver to round once (§2023:14.7.4.3). The SDIDI bodies round the value to
    /// 34 digits first, so SUM (FUNCTION INTEGER (A) F) of 10000 and .9999999999999999999999999999999 would store 10001.00000 where the
    /// Int128 body, the arithmetic expression and SUM (A F) give 10000.99999, and SUM (A B) ROUNDED of a 26-digit A and .004999999
    /// would store .01 where A + B stores .00 (§2023:15.4.1 leaves the approximation to the implementor; CLAUDE.md rule 1 sends it to
    /// GnuCOBOL, whose decimal temporary is exact). Null for a function this family does not cover.</summary>
    private NumX RenderWholeAligned(BoundIntrinsicCall ic) =>
        Exact(Numeric(ic).WholeAligned ?? throw NoBody(ic, "whole-value"), ExactValueArgList(ic), null);

    /// <summary>The value on the function's SDIDI body for the arithmetic mode (<see cref="OnSdidi"/>), which lands at the receiver ONCE: under a
    /// standard mode the equivalent expression evaluated on the SDIDI (§2023:15.4.1 RV1), under native arithmetic the exact arguments' value.</summary>
    private NumX RenderDec(BoundIntrinsicCall ic, bool standard) =>
        Sdidi(ic, (standard ? Numeric(ic).StandardSdidi : Numeric(ic).NativeSdidi) ?? throw NoBody(ic, standard ? "standard-mode SDIDI" : "native SDIDI"),
            NumericProfiles.Required(ic.Sig.Id).SdidiResultFor(standard));

    /// <summary>The law chose a column the function's recipe has no body in, which <see cref="FunctionRecipe.Checked"/> refuses when the table is
    /// built.</summary>
    private static UnreachableException NoBody(BoundIntrinsicCall ic, string column) =>
        new($"FUNCTION {ic.Sig.Name}: the carrier law chose its {column} body, and its recipe has none");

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
    /// the value from CobolExact intakes and rounds it ONCE (the …Exact bodies). The SDIDI bodies took each wide argument as its
    /// 34-digit image and rounded every step: ORD-MAX (P - 1, P, NUMVAL ("2")) of a 39-digit P answered 1 although IF P - 1 &lt; P is true,
    /// MOD (P, 2 ** 10) answered 0 for 999, and VARIANCE (P, P - 1) 10^10 for 0.25. Under a standard mode the SDIDI evaluation IS the
    /// value (§2023:8.8.1.5.2 GR1 rounds each operand, §2023:15.4.1 1) equates the expression), so those keep the Dec bodies.</para>
    /// <para>⛔ A SELECTION RETURNS THE SELECTED ARGUMENT'S CONTENT, WHOLE: §2023:15.59.4 RV1 "the content of the argument-1
    /// having the greatest value", §2023:15.63.4 RV1, §2023:15.61.1. The selected value is an EXACT value (NumX.Exact), not an SDIDI content:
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
        EmitExpr mode = Mode, arithmetic = DecArithmetic;
#pragma warning disable CS8524 // every member is named
        EmitExpr call = body.Intake switch
        {
            SdidiIntake.Numval => BodyN(body.Body, [Str(ic.Args[0])], CommaFlag, DigitCapFlag, NumvalSpacesFlag),
            SdidiIntake.NumvalC when ic.LocaleWritten => BodyN(body.LocaleBody!.Value, [Str(ic.Args[0]), LocaleTagArg(ic)], AnycaseFlag(ic), DigitCapFlag),
            SdidiIntake.NumvalC => BodyN(body.Body, [Str(ic.Args[0]), Str(ic.Args[1])], CommaFlag, AnycaseFlag(ic), DigitCapFlag, AnycaseClassification(ic),
                Flag("contentUnrestricted", ic.CurrencyContentUnrestricted)),
            SdidiIntake.NumvalF => BodyN(body.Body, [mode, Str(ic.Args[0])], CommaFlag, DigitCapFlag, ExponentRulesFlags),
            SdidiIntake.CombinedDatetime => DateN(body.Body, [arithmetic, IntArg(ic, 0), DecArg(ic, 1)], LeapSecondFlag),
            SdidiIntake.Dec => Body(body.Body, DecArg(ic, 0)),
            SdidiIntake.ArithmeticDec => Body(body.Body, arithmetic, DecArg(ic, 0)),
            SdidiIntake.ArithmeticInt => Body(body.Body, arithmetic, IntArgWideSaturating(ic, 0)),
            SdidiIntake.Int => Body(body.Body, IntArgWideSaturating(ic, 0)),
            SdidiIntake.Text => Body(body.Body, Str(ic.Args[0])),
            SdidiIntake.ArithmeticText => Body(body.Body, arithmetic, Str(ic.Args[0])),
            SdidiIntake.ArithmeticDecPair => Body(body.Body, arithmetic, DecArg(ic, 0), DecArg(ic, 1)),
            SdidiIntake.DecList => Body(body.Body, DecArgList(ic)),
            SdidiIntake.ArithmeticDecList => Body(body.Body, [arithmetic, .. DecArgList(ic)]),
            SdidiIntake.ArithmeticDecLeadTail => LeadThenTail(ic, body.Body, [arithmetic], DecType, DecOf),
            SdidiIntake.ExactPair => Body(body.Body, ExactValueArg(ic, 0), ExactValueArg(ic, 1)),
            SdidiIntake.ExactList => Body(body.Body, ExactValueArgList(ic)),
            SdidiIntake.ModeExactList => Body(body.Body, [mode, .. ExactValueArgList(ic)]),
            SdidiIntake.ModeExactLeadTail => LeadThenTail(ic, body.Body, [mode], ExactType, a => ExactValueOf(ic, a)),
            SdidiIntake.ModeExactThenDec => Body(body.Body, mode, ExactValueArg(ic, 0), DecArg(ic, 1)),
        };
        return result switch
        {
            SdidiResult.Sdidi => new NumX(call, 0, Dec: true),
            SdidiResult.Whole => new NumX(call, 0, Exact: true),
            SdidiResult.Scalar => new NumX(call, 0),
        };
#pragma warning restore CS8524
    }

    /// <summary>
    /// ⛔ THE UNARY EXACT FAMILY ON THE RUN-TIME-SCALED EXACT VALUE: ABS, SIGN, INTEGER,
    /// INTEGER-PART and FRACTION-PART of an argument expression in which a wide value met an SDIDI operand (<c>NumX.Exact</c>) return
    /// their value on the same carrier (<c>NumericFunctions.AbsExact</c> and its siblings), which <c>NumericRenderer</c> settles at its
    /// public entry like a nested product; SIGN's −1/0/+1 is an integer. Their value is the argument's own digits, and the expression
    /// around the call keeps its other operands exact (<c>NumericRenderer.CombineCore</c>), so a body over the argument's 34-digit
    /// image made <c>FUNCTION INTEGER (P + FUNCTION NUMVAL ("0")) - P</c> of a 39-digit P the image's residue (99001 for 0). Every other function
    /// with such an argument has another body: a type-6 position took its integer already (<see cref="RawWideArg"/>), and the
    /// selection, MOD/REM and statistics bodies take it exact on the SDIDI lane (<see cref="RenderDec"/>'s native arms over
    /// <see cref="ExactValueArg"/>).
    /// </summary>
    private NumX RenderExactUnary(BoundIntrinsicCall ic, NumX x)
    {
        RuntimeBody body = Numeric(ic).ExactUnary ?? throw NoBody(ic, "run-time-scaled exact");
#pragma warning disable CS8524 // every member is named
        return NumericProfiles.Required(ic.Sig.Id).Shape switch
        {
            ValueShape.Magnitude => Exact(body, [x.Node], x.Precision),
            ValueShape.Sign => new NumX(Body(body, x.Node), 0),
            ValueShape.Floor or ValueShape.Truncation => Exact(body, [x.Node], 0),
            ValueShape.Fraction => Exact(body, [Mode, x.Node], null),
            ValueShape.Modulus or ValueShape.Remainder or ValueShape.Selection or ValueShape.Ordinal or ValueShape.Middle or ValueShape.Midrange
                or ValueShape.Sum or ValueShape.Difference or ValueShape.Mean or ValueShape.Parse or ValueShape.Other => throw NoBody(ic, "run-time-scaled exact"),
        };
#pragma warning restore CS8524
    }

    private static NumX Exact(RuntimeBody body, EmitExpr[] args, int? precision) =>
        new(Body(body, args), 0, Exact: true, Precision: precision);

    /// <summary>
    /// ⛔ THE EXACT FAMILY ON THE EXACT WIDE INTERMEDIATE (docs/CONFORMANCE.md DOC-A.1-123): under native arithmetic,
    /// a call with an argument expression past the <see cref="Int128"/> carrier (<c>NumX.Wide</c>, kept by <see cref="RawWideArg"/>)
    /// is evaluated on <c>CobolWide</c> (the …Wide bodies) and returns a <c>NumX.Wide</c> where its value can be
    /// as wide as an argument, which <c>NumericRenderer</c> settles at its public entry like a nested product: rounded once into a
    /// fixed-point resultant, compared exactly by a relation, kept by a function above it, and lowered to the SDIDI otherwise.
    /// </summary>
    /// <remarks>
    /// <para>WHY. §2023:8.8.1.3 makes the method of evaluating "all integer and numeric functions" under native arithmetic the
    /// implementor's, and §2023:15.4.1 the returned value's characteristics; for that latitude CLAUDE.md rule 1 makes GnuCOBOL the
    /// answer, and its argument temporary is arbitrary-precision. The argument does not reach the function as its 34-digit
    /// round-to-odd image: that would make <c>ABS (BIG * BIG * K3)</c> show <c>…100000</c> for <c>…000999</c>, and MOD of it by 1000 0 for 999.</para>
    /// <para>WHEN (<see cref="FunctionCarrierLaw"/>, <see cref="OnWide"/>). Some argument is wide, or the value may pass the carrier of arguments that are not
    /// (<see cref="IntrinsicCarrierRules.ValueMayPassTheLane"/>), and none is an SDIDI, a binary64 or a run-time-scaled exact value (<c>NumX.Exact</c>, an
    /// expression in which a wide value met an SDIDI operand, whose scale no aligned body can know; a call with one
    /// returns its value on the SDIDI, and
    /// takes the wide argument there EXACTLY: <see cref="RenderDec"/>'s native arms over <see cref="ExactValueArgList"/>,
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
    /// <para>INTAKE(ALIGNED) — each argument through <see cref="RawWideArg"/> (a table(ALL) element directly: an element is a data
    /// item, never wide), aligned UP to the common scale on the wide form, which is exact: nothing is truncated or rounded.</para>
    /// </remarks>
    private NumX RenderWide(BoundIntrinsicCall ic, int work)
    {
        RuntimeBody body = Numeric(ic).Wide ?? throw NoBody(ic, "wide");
        var xs = Enumerable.Range(0, ic.Args.Count).Select(i => ArgShape(ic, i, lowered: false)).ToList();
        int s = xs.Max(x => x.Scale);
        int one = xs[0].Scale;
        EmitExpr Aligned(int i) => NumericRenderer.WideAlignedNode(RawWideArg(ic, i), s);
        // A written argument is the one RawWideArg kept; an element of a table(ALL) argument is a data item, never wide.
        EmitExpr Element(BoundOperand a)
        {
            for (int i = 0; i < ic.Args.Count; i++)
                if (ReferenceEquals(ic.Args[i], a)) return Aligned(i);
            return NumericRenderer.WideAlignedNode(num.AsNum(a, NumericArgument), s);
        }
        EmitExpr[] List() => ArgArray(ic, 0, WideType, Element) is { } array ? [array] : [.. xs.Select((_, i) => Aligned(i))];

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
            ValueShape.Mean => new NumX(Body(body, [Mode, Int(s), .. List()]), 0, Dec: true),
            ValueShape.Middle or ValueShape.Midrange => Wide(body, List(), s + 1, work),
            ValueShape.Parse or ValueShape.Other => throw NoBody(ic, "wide"),
        };
#pragma warning restore CS8524

        static NumX Wide(RuntimeBody body, EmitExpr[] args, int scale, int digits) =>
            new(Body(body, args), scale, Digits: digits, Wide: true);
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
    private NumX RenderPastWide(BoundIntrinsicCall ic) =>
#pragma warning disable CS8524 // every member is named
        NumericProfiles.Required(ic.Sig.Id).Shape switch
        {
            ValueShape.Sum or ValueShape.Difference or ValueShape.Middle or ValueShape.Midrange => RenderWholeAligned(ic),
            ValueShape.Selection or ValueShape.Ordinal or ValueShape.Mean or ValueShape.Modulus or ValueShape.Remainder => RenderDec(ic, standard: false),
            ValueShape.Magnitude or ValueShape.Sign or ValueShape.Floor or ValueShape.Truncation or ValueShape.Fraction =>
                RenderExactUnary(ic, RunTimeScaled(RawWideArg(ic, 0))),
            ValueShape.Parse or ValueShape.Other => throw NoBody(ic, "wide"),
        };
#pragma warning restore CS8524

    /// <summary>An exact argument on the run-time-scaled exact form (<c>CobolExact</c>), at its own precision.</summary>
    private static NumX RunTimeScaled(NumX x) => new(NumericRenderer.ExactOperandNode(x), 0, Exact: true, Precision: x.FractionPrecision);

    /// <summary>Does any argument render as FLOATING (binary64) rather than as a scaled integer? (PB2.)</summary>
    /// <remarks><para>Asked of the ARGUMENTS, not the receiver: a float argument into a fixed-point receiver still has
    /// to be computed in binary64 and only then quantized, which is exactly what <see cref="RenderFloat"/>'s
    /// <c>FromDouble</c> tail does.</para>
    /// <para>⛔ ASKED OF THE <b>LANDED</b> OPERAND, NOT THE RAW ONE. Under a standard
    /// arithmetic mode <see cref="Landed"/> converts a float in per §2023:8.8.1.5.1, so it is not floating and
    /// this dispatch must not route the call to the binary64 body. Reading the RAW operand here would defeat
    /// the landing, with the landing silently doing nothing — the two must ask
    /// the same question of the same value.</para>
    /// <para>INTAKE(PREDICATE) — renders only to ASK a question — of the LANDED operand, deliberately (see the remark above).</para></remarks>
    private bool AnyRealArgument(BoundIntrinsicCall ic) =>
        OperandShapes(ic).Any(StaysReal);

    /// <summary>Whether an argument of shape <paramref name="x"/> is binary64 after <see cref="Landed"/>: a binary64 value the landing does not convert into the SDIDI
    /// (<see cref="NumericRenderer.ConvertsIntoSdidi"/>).</summary>
    private bool StaysReal(NumShape x) => x.Real && !num.ConvertsIntoSdidi(x);

    /// <summary>A numeric argument as a C# double (the float family's §2023:15.4.1 carrier). ⛔ Converts the RAW
    /// operand: routing through the <see cref="Landed"/> unscaled truncation first turned a
    /// sub-working-scale Dec operand to ZERO before the double conversion — SQRT(4e-18) probed as 0 where the
    /// approximation of 2e-9 is required — and <see cref="NumericRenderer.Real"/> carries its own exact arm
    /// for every carrier (a Dec operand converts via <c>ToDouble</c>, a float passes through).</summary>
    /// <remarks>INTAKE(APPROXIMATED) — binary64 from the RAW carrier — the indexed form of <see cref="DblOf"/>.</remarks>
    private EmitExpr Dbl(BoundIntrinsicCall ic, int i) => num.RealOperand(RawArg(ic, i));

    /// <summary>An integer-kind argument as a C# <c>long</c> (truncated to scale 0 when the operand carries a
    /// fraction — integer arguments "shall be integers", §2023:15.3; a fractional value is the program's EC latitude).</summary>
    /// <remarks>INTAKE(INTEGRAL) — rescaled to scale 0 with TRUNCATION — the §2023:15.3 integer positions, where the argument is required to be an integer already.
    /// ⛔ FOR A <b>PARTIAL</b> FUNCTION ONLY — see <see cref="AsInt"/>, and use
    /// <see cref="IntArgWide"/> when the argument is total.</remarks>
    private EmitExpr IntArg(BoundIntrinsicCall ic, int i) => IntegerLanding(ic, i, wide: false);   // an integer lands at scale 0 directly — never through a working scale that eats headroom   // an integer lands at scale 0 directly — never through a working scale that eats headroom

    /// <summary>The WIDE twin of <see cref="IntArg"/> on the NUMERIC channel — the intake for a §15 integer
    /// argument that is <b>TOTAL</b>. <see cref="AsIntWide"/> states the rule and names the drift test that
    /// holds the renderer's intake to the runtime body's declared carrier.</summary>
    /// <remarks>INTAKE(INTEGRAL) — the §2023:15.3 type-6 argument class, on the Int128 carrier — the same scale-0 truncation <see cref="IntArg"/> applies, on a carrier wide enough for a TOTAL argument.</remarks>
    private EmitExpr IntArgWide(BoundIntrinsicCall ic, int i) => IntegerLanding(ic, i, wide: true);

    /// <summary>
    /// ⛔ THE ONE NARROWING, AND IT RAISES RATHER THAN WRAPS. This emitted a bare
    /// <c>(long)(…)</c> over an <c>Int128</c>-typed expression, and <c>RoslynBackend</c> sets no
    /// <c>checkOverflow</c> — so the cast wrapped MODULO 2⁶⁴, silently, and BEFORE the function's own range
    /// guard could see the value. <c>FUNCTION INTEGER-OF-DAY(P * 100 + 62)</c> with
    /// <c>P PIC 9(18) VALUE 184467440737115466</c> is 2⁶⁴ + 1995046, so §2023:15.5.2's correct 1601..9999 / 1..366
    /// check received 1995046 and returned a plausible 143951 — from an argument nineteen orders of magnitude
    /// away, with no EC-ARGUMENT-FUNCTION even under enabled checking.
    /// <para>Both entries (<see cref="IntArg"/> for the numeric channel, <see cref="ArgInt"/> for the string one)
    /// funnel here, so ONE change covers seven renderer arms over eleven functions — which is the point: a value
    /// the receiving body cannot represent is an incorrect argument (§2023:15.3), and the place to say so is where
    /// the narrowing happens, not eleven times downstream.</para>
    /// <para>⛔ IT IS THE LANDING FOR A <b>PARTIAL</b> FUNCTION AND ONLY FOR ONE. Routing
    /// EVERY integer arm into it would include arms whose function is TOTAL — §2023:15.90/§2023:15.91's date validators and
    /// FIND-STRING's argument-3 — and for those the raise is manufactured: their argument rules constrain
    /// nothing but integer-ness, so §2023:15.3 has no "incorrect value … according to the rules specified in the
    /// function definition" to key on. A total argument takes <see cref="AsIntWide"/>, which states the rule
    /// and names the drift test that keeps the two in step.</para>
    /// <para>The <c>Real</c> arm takes the double-typed twin by NAME rather than by overload: an integer literal
    /// converts implicitly to both <c>Int128</c> and <c>double</c>, and an overload pair would turn
    /// <c>FUNCTION FACTORIAL(5)</c> into a CS0121 ambiguity — the collision that broke six corpus programs when
    /// the <c>…Real</c> bodies were first written.</para></summary>
    private static EmitExpr AsInt(NumX a) => IntegerIntake(a, wide: false);

    /// <summary>
    /// ⛔ THE ONE §2023:15.3 TYPE-6 INTAKE, TOTAL OVER EVERY CARRIER A <see cref="NumX"/> CAN BE, and the bounded
    /// (<see cref="AsInt"/>) and total (<see cref="AsIntWide"/>) arms are this method's two widths — they were two
    /// hand-copied four-arm dispatches, and the copies had drifted: the wide one had an unsigned-wide arm the
    /// narrow one lacked (<c>USAGE COMP-5</c> over a 19+-digit unsigned PICTURE at INTEGER-OF-DATE / CHAR /
    /// BASE-CONVERT reached Roslyn as a CS1503) and ignored the scale of such an operand; neither
    /// asked the integrality question, which the integer intake asks on
    /// the exact value on every carrier.
    /// <list type="bullet">
    ///   <item>the unsigned-wide lane funnels through <see cref="NumericRenderer.DeU"/> FIRST — the R10 Widen
    ///         funnel, loud past the Int128 intermediate — and then rides the ordinary scaled arm, scale included;</item>
    ///   <item>the Dec arm is BEFORE the scale test (ledger F44): a Dec NumX carries Scale 0 BY
    ///         CONVENTION, so the scale test would pass the CobolDec expression through raw
    ///         and hand Roslyn the CS1503 this arm exists to close; the float arm is the binary64 carrier.</item>
    /// </list>
    /// <c>IntrinsicCarrierAgreementDriftTests.EveryIntegerIntake_IsTotalOverTheNumXCarriers</c> derives the carrier
    /// list from <see cref="NumX"/>'s own flags and proves both widths accept every one.</summary>
    

    /// <summary>The variadic arguments aligned to their common scale (ISO §2023:8.8.1 — alignment makes unscaled
    /// comparison/arithmetic equal value comparison/arithmetic), as a C# argument list + that scale.</summary>
    /// <remarks>INTAKE(ALIGNED) — every argument rescaled UP to the argument list's common maximum scale on the <c>Int128</c> carrier — no digit is lost, but the list's headroom is.</remarks>
    private (EmitExpr[] ArgList, int Scale) AlignedArgs(BoundIntrinsicCall ic)
    {
        int s = OperandShapes(ic).Select(x => x.Scale).DefaultIfEmpty(0).Max();
        EmitExpr[] list = ArgArray(ic, 0, NumNodes.Wide128, a => NumericRenderer.AlignNode(num.AsNum(a, NumericArgument), s)) is { } array ? [array]
            : [.. Operands(ic).Select(x => K.W(NumericRenderer.AlignNode(x, s)))];
        return (list, s);
    }

    /// <summary>The variadic arguments UNALIGNED — parallel value/scale arrays for the selection family.
    /// Each argument renders at its OWN scale (<c>Align(x, x.Scale)</c> is the identity for
    /// an exact operand and the standard carrier conversion for Real/Dec/U), so no widening ever happens on
    /// intake; the common scale is reported for the result's compile-time <see cref="NumX"/>.</summary>
    /// <remarks>INTAKE(EXACT) — each argument at its OWN scale with that scale carried beside it — the selection family's intake, where no common alignment may be imposed.</remarks>
    private (EmitExpr Vals, EmitExpr Scales, int Scale) RawArgPairs(BoundIntrinsicCall ic)
    {
        int s = OperandShapes(ic).Select(x => x.Scale).DefaultIfEmpty(0).Max();
        EmitExpr vals = ArgArray(ic, 0, NumNodes.Wide128, a => { var x = num.AsNum(a, NumericArgument); return NumericRenderer.AlignNode(x, x.Scale); })
                        ?? B.SpanInit(NumNodes.Wide128, [.. Operands(ic).Select(x => K.W(NumericRenderer.AlignNode(x, x.Scale)))]);
        EmitExpr scales = ArgArray(ic, 0, NumNodes.Int, a => Int(num.AsNum(a, NumericArgument).Scale)) ?? IntSpan(Operands(ic).Select(x => x.Scale));
        return (vals, scales, s);
    }

    /// <summary>The variadic string-argument list. <paramref name="admitNumeric"/> defaults FALSE and is passed
    /// true by exactly one caller (CONCAT — §2023:15.18.3 AR1 lists class numeric): four arms with three different
    /// §15.x.3 argument rules share this helper, so the admission is a parameter, never a global flip
    /// (§2023:15.26.3 AR1 / §2023:15.66.3 AR1 exclude class numeric outright).</summary>
    private EmitExpr[] StrArgList(BoundIntrinsicCall ic, bool admitNumeric = false) =>
        ArgArray(ic, 0, NumNodes.Str, a => StrBeside(ic, a, admitNumeric)) is { } array ? [array]   // a table(ALL) enumerates
        : [.. ic.Args.Select(a => StrBeside(ic, a, admitNumeric))];

    /// <summary>One argument of a list whose rules make it uniform in class. A figurative constant takes its characters from the context: "When a figurative
    /// constant is used in a context requiring national characters, the figurative constant represents a national character value" (§2023:8.3.3.6.4 GR1), so
    /// beside a national argument HIGH-VALUE and LOW-VALUE are the national collating sequence's (GR6, GR7).</summary>
    private EmitExpr StrBeside(BoundIntrinsicCall ic, BoundOperand a, bool admitNumeric = false) =>
        a is BoundFigurative && IntrinsicResultType.HasNationalArgument(ic.Args) ? new OperandCharacters(Num).AsString(a, category: PicCategory.National)
        : admitNumeric ? StrNum(a) : Str(a);

    

    /// <summary>The ANYCASE named argument (§2023:15.68.3 AR4f / §2023:15.37.4 RV4 — the ONE <see cref="BoundIntrinsicCall.Anycase"/>
    /// flag), rendered only when present so the default-free call stays byte-stable.</summary>
    

    /// <summary>⛔ THE CLASSIFICATION AN ANYCASE FOLD READS (§2023:15.57.4 RV3). ANYCASE is DEFINED as "the rules
    /// for the LOWER-CASE function without the LOCALE argument" (§2023:15.37.4 RV4, §2023:15.87.4 RV5, §2023:15.68.3 AR4f), and that
    /// function maps case through the module's CHARACTER CLASSIFICATION when it has one - so the matchers receive the
    /// same selector the UPPER-CASE / LOWER-CASE arms do (<see cref="ObjectComputerEmit.ClassificationExpr"/>, keyed on
    /// argument-1's class), only when the module HAS a classification and an ANYCASE comparison is in play, which keeps
    /// every other emission byte-stable.</summary>
    

    /// <summary>The §2023:15.93.4/§2023:15.94.4 RV1b digit-cap named argument, DERIVED FROM THE MODE
    /// (<see cref="ArithmeticModes.NumvalDigitCap"/> — the one table, keyed on the mode the standard keys its
    /// three sub-notes on). Omitted when the cap is the runtime's own default, so the generated call stays
    /// byte-stable for every native compilation.
    ///
    /// <para>This was a two-state ternary on <c>num.StandardDecimal</c>, which gave STANDARD-BINARY the NATIVE
    /// cap through its else-branch. Unreachable today — the mode is declined at bind — but a lane that answers
    /// a question it was never asked is the half of a double defence that rots first.</para></summary>
    

    /// <summary>TEST-NUMVAL-F's magnitude leg named argument (§2014:15.88.3 RV1 NOTE 6), from the one table
    /// <see cref="ArithmeticModes.NumvalFCapacityExponent"/>; omitted where the mode and edition state no such leg.</summary>
    

    /// <summary>The landing form past the Int128 carrier for a quantizer / exact-family parse — the
    /// ONE <c>NumericRenderer.CheckedFlag</c>, read from the receiver context this render runs under.</summary>
    

    /// <summary>The trailing weights argument for a PCS-flagged CHAR/ORD/CHAR-NATIONAL (hazard H5: the binder
    /// set <see cref="BoundIntrinsicCall.Collate"/>/<see cref="BoundIntrinsicCall.CollateNat"/> ONLY when the
    /// matching non-identity PCS exists — exactly when the program class emitted its <c>__COLLATE</c> /
    /// <c>__COLLATE_NAT</c> table; the two never coexist on one call — CHAR/alphanumeric-ORD read the
    /// alphanumeric sequence, CHAR-NATIONAL/national-ORD the national one, §2023:15.15.4/§2023:15.16.4/§2023:15.70.4).</summary>
    

    /// <summary>The LEADING weights argument for a PCS-flagged MAX/MIN/ORD-MAX/ORD-MIN string form — collate goes
    /// FIRST (a <c>params</c> list can take no trailing param), selecting the <c>MaxString(ushort[]|NationalCollation,
    /// params ReadOnlySpan&lt;string&gt;)</c> overload. The mirror of <see cref="Collate"/>'s trailing form for the single-arg CHAR/ORD.</summary>
    private EmitExpr[] CollatePrefix(BoundIntrinsicCall ic) => Collate(ic);

    // ── The STRING channel (instance — reached through OperandCharacters.AsString) ─────

    /// <summary>
    /// Reference-modify the function RESULT when the reference carried one (ISO §2023:8.4.3.3.3 SR2, fix-queue PB8),
    /// through the SAME <c>CobolString.RefMod</c> — and therefore the same §2023:8.4.3.3.4 item-5c bounds check and
    /// EC-BOUND-REF-MOD raise — that a reference-modified data item uses. No second slicer exists.
    /// <para>⛔ THIS IS THE ONLY EMIT SITE THAT HAS TO HONOUR IT, and that is provable rather than surveyed: SR2
    /// admits a ref-mod only on an alphanumeric, boolean or national function, and every such result renders
    /// through this one method (reached from <c>OperandCharacters.AsString</c> and from the nested-argument visitor).
    /// A numeric-result call cannot carry one — the binder rejects it with COBOL1629 — so the numeric and
    /// folded channels need no arm. Wrapping HERE rather than at each caller is what keeps that true.</para>
    /// </summary>
    public EmitExpr RenderStringNode(BoundIntrinsicCall ic)
    {
        using var own = Own();
        using var arithmetic = ctx.InOperationArithmetic(ic);
        EmitExpr value = num.Arguments.Evaluated(ic, RenderStringValue(ic));
        return ic.RefMod is { } rm ? RefModOf(value, rm) : value;
    }

    /// <summary>A reference-modified function result's slice (§2023:8.4.3.3.4 GR5, read-only by §2023:8.4.3.2.3 SR1): the place tree's own slice over the value.</summary>
    private EmitExpr RefModOf(EmitExpr value, RefModSpec rm) =>
        ctx.RequiredTree("a reference-modified function result").Places.RefModOfValue(value, rm);

    /// <summary>Render an alphanumeric-result intrinsic as a C# string expression. An INSTANCE channel (P7
    /// Step 12 — the context-free static twin is deleted): numeric-kind arguments render through the ONE
    /// <see cref="NumericRenderer"/> under <see cref="ReceiverContext.None"/> (a string-channel call has no
    /// numeric receiver), so division, float items, nested numeric intrinsics, and numeric-edited de-edits
    /// all render where the static channel stayed loud (H3 closed).</summary>
    private EmitExpr RenderStringValue(BoundIntrinsicCall ic)
    {
        var sig = ic.Sig;
        if (sig.Bind == IntrinsicBind.Deferred)
            return K.Loud(NumNodes.Str, $"FUNCTION {sig.Name} (catalogued, not yet implemented)");
        return Recipes[sig.Id] switch
        {
            CharacterRecipe character => character.Value(this, ic),
            NumericRecipe { OfCharacters: { } ofCharacters } when ic.ComparesStrings => ofCharacters(this, ic),
            NumericRecipe or FoldedRecipe => K.Loud(NumNodes.Str, $"FUNCTION {sig.Name} in a string context"),
        };
    }

    /// <summary>UPPER-CASE / LOWER-CASE (§2023:15.97 / §2023:15.57), length-preserving: with a LOCALE phrase, the named locale's LC_CTYPE
    /// (r2); else, when this module has a CHARACTER CLASSIFICATION, the classification's LC_CTYPE for the
    /// operand's class (r3 — __CLASSIFY, resolved at activation); else the implementor's correspondence (r4 —
    /// the invariant map the function always used).</summary>
    private EmitExpr CaseMapped(BoundIntrinsicCall ic, string ofLocale, RuntimeBody invariant) =>
        ic.Locale.Tag is { } tag ? LocaleB(ofLocale, Str(ic.Args[0]), Txt(tag))
        : ctx.Data.Configuration.Classification is not null ? LocaleB(ofLocale, Str(ic.Args[0]), Classification(ic.Args[0]))
        : Body(invariant, Str(ic.Args[0]));

    /// <summary>TRIM (§2023:15.96): delete leading, trailing or both of the characters of argument-2 (default: space).</summary>
    private EmitExpr Trim(BoundIntrinsicCall ic)
    {
        if (ic is { TrimMode: not 0, Args: [BoundFieldOperand { Place: TableAllPlace lead }, ..] })   // the keyword stands after the enumeration in argument-1's place
            return Body(IntrinsicBody.TrimEnumerated, [AllArgsExpr(lead, NumNodes.Str, Str), Int(ic.TrimMode),
                .. ArgArray(ic, 1, NumNodes.Str, Str) is { } tail ? [tail] : ic.Args.Skip(1).Select(Str)]);
        return ic.Args.Any(a => a is BoundFieldOperand { Place: TableAllPlace })   // a table(ALL) argument-2 list enumerates
            ? LeadThenTail(ic, IntrinsicBody.Trim, [], NumNodes.Str, Str, mid: [Int(ic.TrimMode)])
            : Body(IntrinsicBody.Trim, [Str(ic.Args[0]), Int(ic.TrimMode), .. ic.Args.Skip(1).Select(Str)]);
    }

    /// <summary>STANDARD-COMPARE (§2023:15.85) — the cultural-ordering comparison over the derived CLDR/UCA engine.</summary>
    /// <remarks>The ordering TABLE travels as its bind-time-resolved name (literal-9, or the default table of the edition in
    /// force, §2023:15.85.3 AR5); the ordering LEVEL travels as 0 when argument-4 is omitted, which §2023:15.85.4 RV1
    /// defines as "the highest level defined in the ordering table". Both are complete on the bound node,
    /// so the backend never consults the SPECIAL-NAMES model.</remarks>
    private EmitExpr StandardCompare(BoundIntrinsicCall ic) =>
        Body(IntrinsicBody.StandardCompare, Str(ic.Args[0]), Str(ic.Args[1]), N.SOrNull(ic.OrderingTable),
            ic.Args.Count > 2 ? B.New(RuntimeRefs.Nullable_1.New.On(NumNodes.Long), ArgInt(ic.Args[2])) : B.Default(NullableOf(NumNodes.Long)));   // null = argument-4 unspecified (§2023:15.85.4 RV1); a specified 0 is §2023:15.85.3 AR6's violation

    /// <summary>The compilation's timestamp, WHEN-COMPILED's value.</summary>
    private string WhenCompiledStamp => ctx.WhenCompiledStamp;

    /// <summary>The length of EXCEPTION-STATEMENT's value at the edition in force.</summary>
    private int ExceptionStatementLength => EcFunctions.StatementLength(ctx.Data.DialectLevel);

    /// <summary>FORMATTED-TIME (§2023:15.41): seconds as (unscaled, scale) via <see cref="SecondsArg"/> — NOT the
    /// truncating ArgInt, so the fractional seconds survive — plus the optional offset-minutes (a3).</summary>
    private EmitExpr RenderFormattedTime(BoundIntrinsicCall ic)
    {
        var (secExpr, secScale) = SecondsArg(ArgNum(ic.Args[1]));
        return DateN(DateBody.FormattedTime, [Str(ic.Args[0]), secExpr, Int(secScale), OffsetMinutesArg(ic, 2)], LeapSecondFlag);
    }

    /// <summary>The bound <see cref="BoundIntrinsicCall.Locale"/> as the runtime's <c>localeTag</c> argument: the named
    /// locale's L1-normalized tag literal, the category's tag of the locale the statement held before the arguments were evaluated
    /// (<see cref="BoundIntrinsicCall.HeldLocale"/>), or <c>null</c> for the current-locale form.</summary>
    private EmitExpr LocaleTagArg(BoundIntrinsicCall ic) => ic.HeldLocale is { } held
        ? LocaleB(LocaleBody.HeldTag, ctx.RequiredTree("a held locale").Places.Read(held),
            B.Constant(RuntimeRefs.Types.LocaleCategory, (int)(ic.CurrentLocaleCategory
                ?? throw new InvalidOperationException($"FUNCTION {ic.Sig.Name} holds a locale and reads no category of it"))))
        : N.SOrNull(ic.Locale.Tag);

    /// <summary>LOCALE-TIME-FROM-SECONDS (§2023:15.54): the seconds argument through the ONE <see cref="SecondsArg"/> pair
    /// (fraction-preserving — the nanosecond note of Annex D.31.4.5), the locale tag, the LEAP-SECOND flag.</summary>
    private EmitExpr RenderLocaleTimeFromSeconds(BoundIntrinsicCall ic)
    {
        var (secExpr, secScale) = SecondsArg(ArgNum(ic.Args[0]));
        return LocaleN(LocaleBody.TimeFromSeconds, [secExpr, Int(secScale), LocaleTagArg(ic)], LeapSecondFlag);
    }

    /// <summary>FORMATTED-DATETIME (§2023:15.40): integer date a2 + seconds a3 (via <see cref="SecondsArg"/>) + the
    /// optional offset-minutes a4.</summary>
    private EmitExpr RenderFormattedDatetime(BoundIntrinsicCall ic)
    {
        var (secExpr, secScale) = SecondsArg(ArgNum(ic.Args[2]));
        return DateN(DateBody.FormattedDatetime, [Str(ic.Args[0]), ArgInt(ic.Args[1]), secExpr, Int(secScale), OffsetMinutesArg(ic, 3)], LeapSecondFlag);
    }

    /// <summary>The UTC offset in minutes of FORMATTED-TIME (argument-3) and FORMATTED-DATETIME (argument-4). An
    /// omitted offset IS 0: §2023:15.41.3 AR6 / §2023:15.40.3 AR7 evaluate the function "as though 0 were specified", so the
    /// runtime gets one value on one path whether the program wrote it or not (a separate "has
    /// offset" flag skipped the UTC adjustment for the omitted form only, and the two forms disagreed on the leap
    /// second).</summary>
    private EmitExpr OffsetMinutesArg(BoundIntrinsicCall ic, int index) =>
        ic.Args.Count > index ? ArgInt(ic.Args[index]) : Lng(0);

    /// <summary>The <c>&gt;&gt;LEAP-SECOND ON</c> argument every §2023:15.3 date/time function that reads a seconds subfield or
    /// a standard numeric time form takes (ISO §2023:7.3.17 / §2023:15.3.3.3): the compilation group's ONE
    /// directive fact (<c>DataBinder.LeapSecond</c>), passed as a trailing named argument only when ON, so every
    /// OFF emission is byte-identical to before (the CommaFlag discipline).</summary>
    

    /// <summary>The SECONDS argument of the formatted time family as an (unscaled, scale) pair, TOTAL over the
    /// four value carriers (kb/Work R24 — ledger F44/F46/F57; §2023:15.41.4 RV1 / §2023:15.40.4 make the returned value a
    /// representation of the VALUE "contained in" the argument, fraction included):
    /// <list type="bullet">
    ///   <item>a FIXED-POINT operand passes through at its own scale with NO narrowing cast — the former
    ///         <c>(long)(expr)</c> silently WRAPPED a wide picture's unscaled form (a 9(5)V9(15) item holding
    ///         the in-range 45296.5 fabricated 02:20:03), and the runtime now takes <see cref="Int128"/>;</item>
    ///   <item>a FLOAT operand lands through <c>DateTimeFunctions.SecondsOfReal</c> at scale 9 — the
    ///         FORMATTED-CURRENT-DATE nanosecond convention, and every reliable binary64 fraction digit under a
    ///         5-integer-digit bound — where the former cast truncated to WHOLE seconds;</item>
    ///   <item>an SDIDI operand (a legal §2023:15.3 type-10 expression under a standard mode) lands exactly at scale
    ///         18, the documented §2023:15.3.3.2 maximum fraction width (CONFORMANCE.md item 202) — it would otherwise reach
    ///         the cast as a raw CS1503;</item>
    ///   <item>an unsigned-wide operand narrows through the R10 Widen funnel (a valid time always fits).</item>
    /// </list></summary>
    private static (EmitExpr Expr, int Scale) SecondsArg(NumX x)
    {
        x = NumericRenderer.DeU(x);
        // ⛔ BOTH LANDINGS ROUND TOWARD NEGATIVE INFINITY AND NEVER RAISE: the consumers screen the
        // landed value against §2023:7.3.17.4's [0, 86 400) / [0, 86 401), and a landing that truncated a tiny negative to
        // zero (or raised a size error for a huge one) answered that screen before it could. DateTimeFunctions.SecondsOfReal
        // / SecondsOfDec preserve membership in the form; the fixed-point arm below is exact at its own scale.
        if (x.Real) return (N.StaticUnfolded(nameof(DateTimeFunctions), nameof(DateTimeFunctions.SecondsOfReal), x.Node), 9);
        if (x.Dec) return (N.StaticUnfolded(nameof(DateTimeFunctions), nameof(DateTimeFunctions.SecondsOfDec), x.Node), 18);
        return (x.Node, x.Scale);
    }

    /// <summary>SUBSTITUTE (§2023:15.87): the source (Args[0]) plus parallel from/to/mode arrays over the pair operands
    /// (Args[1..] taken two at a time; one <see cref="BoundIntrinsicCall.SubstituteModes"/> entry per pair). With a table(ALL)
    /// argument (<see cref="BoundIntrinsicCall.SubstituteFlat"/>) every argument is a part of the one list the runtime splits.</summary>
    private EmitExpr RenderSubstitute(BoundIntrinsicCall ic)
    {
        var stringArray = new ArrayType(NumNodes.Str);
        if (ic.SubstituteFlat)
        {
            var parts = ic.Args.Select(a => a is BoundFieldOperand { Place: TableAllPlace all }
                ? AllArgsExpr(all, NumNodes.Str, Str)
                : ArrayOfItems(NumNodes.Str, [StrBeside(ic, a)]));
            return BodyN(IntrinsicBody.SubstituteFlat, [ArrayOfItems(stringArray, parts),
                ArrayOfItems(NumNodes.Int, (ic.SubstituteModes ?? []).Select(Int))], AnycaseClassification(ic));
        }
        var froms = new List<EmitExpr>();
        var tos = new List<EmitExpr>();
        for (int i = 1; i + 1 < ic.Args.Count; i += 2)
        {
            froms.Add(StrBeside(ic, ic.Args[i]));
            tos.Add(StrBeside(ic, ic.Args[i + 1]));
        }
        return BodyN(IntrinsicBody.Substitute, [StrBeside(ic, ic.Args[0]), ArrayOfItems(NumNodes.Str, froms), ArrayOfItems(NumNodes.Str, tos),
            ArrayOfItems(NumNodes.Int, (ic.SubstituteModes ?? []).Select(Int))], AnycaseClassification(ic));
    }

    // ── String-channel argument rendering (P7 Step 12 — the ONE NumericRenderer under the default receiver) ──

    /// <summary>A numeric-kind argument inside the STRING channel, rendered by the ONE
    /// <see cref="NumericRenderer"/> under <see cref="ReceiverContext.None"/> — a string-channel render has no
    /// numeric receiver, exactly the Step-3 default-receiver convention (DESIGN-codegen-backend §2.5). The
    /// renderer's public entries save/restore the ambient receiver, so this re-entrant call cannot go stale.</summary>
    /// <remarks>INTAKE(EXACT) — the STRING channel's numeric intake, under <see cref="ReceiverContext.None"/> — a text context has no numeric receiver to derive a landing from.</remarks>
    private NumX ArgNum(BoundOperand op) => num.AsNum(op, ReceiverContext.None);

    /// <summary>An integer-kind argument inside the STRING channel (CHAR / BASE-CONVERT / the formatted
    /// date-time offsets) — the same (long) truncation the numeric channel's <see cref="IntArg"/> applies.</summary>
    /// <remarks>INTAKE(INTEGRAL) — the STRING channel's integer intake — the same scale-0 truncation <see cref="IntArg"/> applies.</remarks>
    private EmitExpr ArgInt(BoundOperand op) => AsInt(ArgNum(op));

    /// <summary>BOOLEAN-OF-INTEGER (§2023:15.13.4 RV1): the bits of argument-1, an integer of any size (§2023:15.13.3 AR1), on the
    /// Int128 lane where it is on it and as its exact value elsewhere.</summary>
    /// <remarks>INTAKE(INTEGRAL) — the STRING channel's integer on its own carrier (<see cref="AtIntegerPosition"/>).</remarks>
    private EmitExpr BooleanOfInteger(BoundIntrinsicCall ic)
    {
        NumX operand = StandardArgument(ic, num.AsNum(ic.Args[0], ReceiverContext.None, keepWide: true));
        NumX value = AtIntegerPosition(operand, site: null);
        return ExactInteger(value) is { } exact
            ? Body(IntrinsicBody.BooleanOfIntegerExact, exact, ArgInt(ic.Args[1]))
            : Body(IntrinsicBody.BooleanOfInteger, AsIntWide(value), ArgInt(ic.Args[1]));
    }

    /// <summary>
    /// ⛔ THE INTAKE FOR A <b>TOTAL</b> §15 INTEGER ARGUMENT — no narrowing, therefore no raise point.
    /// </summary>
    /// <remarks>
    /// <para>THE RULE, and it is a property of the ARGUMENT, never of the arm that happens to render it: a §15
    /// integer argument whose function definition places <b>no constraint on its VALUE</b> is total — the
    /// returned-value rule answers for every integer — so §2023:15.3's closing paragraph has nothing to fire on
    /// ("the evaluation of an argument results in an incorrect value for that argument or for the returned
    /// value <i>according to the rules specified in the function definition</i>"), and putting
    /// <see cref="AsInt"/>'s §2023:15.3 landing in front of it manufactures an exception condition the standard
    /// does not define. Members today:</para>
    /// <list type="bullet">
    /// <item>BOOLEAN-OF-INTEGER argument-1 — §2023:15.13.3 AR1 constrains the SIGN only; §2023:15.13.4 RV1's bit
    /// configuration is mathematical, so 2⁶³ and up are legal (RV-15.13.4-1 D1).</item>
    /// <item>TEST-DATE-YYYYMMDD / TEST-DAY-YYYYDDD argument-1 — §2023:15.90.3 AR1 / §2023:15.91.3 AR1 say only "shall be
    /// an integer" and r1a is a CATCH-ALL (RV-15.90.4-1 / RV-15.91.4-1).</item>
    /// <item>FIND-STRING argument-3 — §2023:15.37.3 AR3 places no value constraint; §2023:15.37.4 RV2/r3 answer for every
    /// integer.</item>
    /// <item>RANDOM argument-1 — §2023:15.75.3 AR2 constrains the SIGN only ("it shall be zero or a positive
    /// integer") and §2023:15.75.4 RV3 makes the distinct-sequence subset a FLOOR ("shall include the values from 0
    /// through at least 32767"), not a domain, so a wider seed is legal and its sequence is defined
    /// (the narrow intake aborted the run unit on a 19-digit seed).</item>
    /// <item>ANNUITY argument-2 — §2023:15.9.3 AR3 constrains the SIGN only ("a positive integer"). It is
    /// TOTAL too, but its value rides the SDIDI, whose integer reaches past <c>Int128</c>, so the SDIDI arm does NOT
    /// take this intake: it keeps the position's unbounded SDIDI integer (<see cref="DecArg"/> over
    /// <see cref="RawArg"/>), and the binary64 arm takes it as a binary64 (<see cref="Dbl"/>).</item>
    /// </list>
    /// <para>⚠ The runtime body's declared parameter carrier IS the totality claim — <c>Int128</c> for a total
    /// argument, <c>long</c> for one the argument rules bound — so an arm here and its body agree on it.</para>
    /// <para>Every legal fixed-point value rides Int128 exactly, so a scale-0 operand passes through RAW; the
    /// carrier arms mirror <see cref="AsInt"/> exactly (Dec BEFORE the scale test — a Dec NumX carries Scale 0
    /// by convention; the unsigned-wide lane narrows through the R10
    /// <c>CobolNum.Widen</c> funnel, loud past the intermediate).</para>
    /// </remarks>
    private static EmitExpr AsIntWide(NumX a) => IntegerIntake(a, wide: true);

    /// <summary>A string-kind argument (the §2023:15.3 alphanumeric-argument shapes): literals, field display
    /// images, and nested alphanumeric intrinsics. A numeric-category operand in a string-argument position
    /// stays loud — §15's string functions take alphanumeric/national/boolean arguments (the named channel).
    /// ⛔ THE DEFAULT IS NON-ADMITTING AND MUST STAY SO: NUMVAL/NUMVAL-F carry open rows (AR-15.67.3-1 /
    /// AR-15.69.3-1) DEMANDING a compile-time rejection of a numeric literal — widening this default would
    /// turn their wrong-stage defect into a silently-wrong one.</summary>
    private EmitExpr Str(BoundOperand op) => op.Accept(_strArg ??= new StrArgVisitor(this, admitNumeric: false));
    private StrArgVisitor? _strArg;

    /// <summary>CONVERT's ANY-source argument: the STORAGE of argument-1, one character per byte (§2023:15.19.3 AR7: any usage, contents need not be
    /// valid for it, so never the display image). It is the representation a group MOVE preserves, asked of the one codec
    /// (<see cref="StorageImage.GroupMoveSender"/>): an item's bytes, a national literal or function's UTF-16BE pairs, a boolean function's packed
    /// bits (§2023:15.2 GR2, GR3), a boolean literal's characters (docs/CONFORMANCE.md D-B3), a numeric literal or function's digits (D-B4), a
    /// figurative's one character. Three operands are no MOVE sender and have their own arm: a class-boolean item in grouping parentheses, "a
    /// boolean expression enclosed in parentheses" (§2023:8.8.2), whose parentheses leave the item's own bits or characters as they are; a counter
    /// register, whose storage is its description's; and an arithmetic expression, a numeric value like a function's.</summary>
    private EmitExpr StorageArg(BoundOperand op) => op switch
    {
        BoundBoolOperand { Expr: BoundBoolRef { Place: var p } } => StorageOf(p),
        BoundComputedOperand c when OperandCharacters.IsCounterRegister(c) => StorageImage.OfCounterRegister(c, Num),
        BoundComputedOperand { Expr: not BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric } } c => B.Call(RuntimeRefs.NumericText.GroupDigits, null,
            new OperandCharacters(Num).AsString(c.EnclosedOperand ?? c, deSign: true)),
        _ => StorageImage.GroupMoveSender(ctx.RequiredTree("IntrinsicRenderer"), new OperandCharacters(Num), op, "FUNCTION CONVERT of"),
    };

    /// <summary>The NUMERIC-ADMITTING string-argument entry (RV-15.12.4-1, RV-15.18.4-1, RV-15.19.4-1) —
    /// for EXACTLY the functions whose §15.x.3 argument rules admit a numeric literal: BASECONVERT argument-1
    /// (§2023:15.12.3 AR1 — "a usage display or national data item or literal, and, if the base … is less than 11,
    /// … an unsigned integer data item or literal"), CONCAT (§2023:15.18.3 AR1 — class numeric is in its list) and CONVERT's
    /// character source formats (§2023:15.19.3 names no class, and §2023:15.3 Table 21 lists Num1 for CONVERT).
    /// The literal renders through the ONE <c>OperandCharacters.AsString</c> image (raw source text — correct for
    /// §2023:15.18.4 RV1; r3's value conditions are NOT the renderer's to enforce and stay recorded on the
    /// ArgumentRule.Unscreened rows). Never a blanket route — the drift test pins the caller set.</summary>
    private EmitExpr StrNum(BoundOperand op) => op.Accept(_strArgNum ??= new StrArgVisitor(this, admitNumeric: true));
    private StrArgVisitor? _strArgNum;

    /// <summary>The string-argument dispatch — an exhaustive generated-visitor implementation (a new
    /// <see cref="BoundOperand"/> leaf is a compile error), INSTANCE-bound so the nested-intrinsic arm
    /// re-enters the instance <see cref="RenderString"/>. ONE class, two cached flagged instances: <paramref name="admitNumeric"/>'s ONLY difference is the
    /// <see cref="BoundNumericLiteral"/> arm — a second visitor CLASS would silently join the drift test's
    /// end-of-file body slice.</summary>
    private sealed class StrArgVisitor(IntrinsicRenderer owner, bool admitNumeric) : IBoundOperandVisitor<EmitExpr>
    {
        private static EmitExpr Loud(BoundOperand n) => K.Loud(NumNodes.Str, $"intrinsic string argument '{n.GetType().Name}'");
        public EmitExpr Visit(BoundStringLiteral n) => Txt(n.Value);
        // An intrinsic function READS its argument's characters and never reads them back, so a strongly-typed group
        // holding a pointer/object leaf (§2023:15.3 type 2: "treated as though they were of class and category
        // alphanumeric") takes the one-way transfer image, not the two-way Tier-C refusal.
        public EmitExpr Visit(BoundFieldOperand n) => owner.FieldString(n);
        // THE CURRENT RECORD is built only for a READ/RETURN INTO implicit MOVE, so no intrinsic
        // argument list can hold one today — but its image is alphanumeric and already written down once, so this
        // DELEGATES rather than going loud (the same delegation the field arm above makes; a loud arm here would
        // be a wrong-stage failure, as for figuratives).
        public EmitExpr Visit(BoundCurrentRecord n) => new OperandCharacters(owner.Num).AsString(n);
        public EmitExpr Visit(BoundComputedOperand n) =>
            n.Expr is BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } nested
                ? owner.RenderStringNode(nested)   // string-class results incl. national (§2023:15.66) + boolean (§2023:15.13 — the '0'/'1' substrate)
            // ⛔ THE --permissive COERCION OF A PARENTHESIZED ITEM OR LITERAL AT A CHARACTER POSITION: the
            // binder makes `(X9)` an arithmetic expression, so strict mode refuses it at a string function (COBOL0844 / COBOL1627) and
            // --permissive warns and coerces — the coercion offered every other operand that holds characters is its own image, and the
            // enclosed item or literal is that operand. The two
            // numeric-admitting positions (CONCAT, BASECONVERT argument-1) are no coercion site: their "data item or literal" rule
            // refuses the expression's SHAPE in every mode (IntrinsicArgumentRules.IsCoercible), so this arm never serves them.
            : n.EnclosedOperand is { } enclosed
                ? enclosed.Accept(this)
            // ⛔ A NUMERIC FUNCTION'S RETURNED VALUE AT A NUMERIC-ADMITTING POSITION. CONCAT §2023:15.18.3 AR1
            // lists class numeric and BASECONVERT §2023:15.12.3 AR1 a numeric argument-1 below base 11, and §2023:8.4.3.2.3 SR12
            // exempts "the integer form of the ABS function" from the bar on integer functions at an unsigned-integer
            // position — so `FUNCTION CONCAT(FUNCTION ABS(3) "A")` is LEGAL and must not compile clean and abort at run
            // time on this arm (the wrong-stage family). Its text is the ONE numeric-function image,
            // OperandCharacters.AsString's (DOC-A.1-92: the significant digits, no padding), exactly what a numeric LITERAL
            // argument renders beside it. The binder bars every other numeric/integer function here (SR11/SR12), so a
            // non-admitting position still reaches Loud only through a --permissive coercion.
            : admitNumeric && n.Expr is BoundIntrinsicCall { ResultCategory: PicCategory.Numeric }
                ? new OperandCharacters(owner.Num).AsString(n)
            // ⛔ A COUNTER REGISTER AS A CHARACTER ARGUMENT. LINAGE-COUNTER, LINE-COUNTER and PAGE-COUNTER each a
            // "temporary unsigned integer data item" of class and category numeric (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1), a DATA ITEM
            // like the numeric field the field arm above images without asking which position it is at, so CONCAT (§2023:15.18.3 AR1) and
            // BASECONVERT argument-1 (§2023:15.12.3 AR1) admit it bare and it compiled clean and died on the loud arm below (the
            // wrong-stage family). Its image is the unsigned integer item's, the ONE form OperandCharacters.AsString gives a register in a
            // string context (its digits zero-filled to the register's implicit digit count, AlgebraicRanges.CounterRegisterDigits).
            // The usage screens see the register through OperandUsage.StaticUsageOf (its description's usage), so CONCAT
            // r2/r3 and BASECONVERT r1 refuse LINE-/PAGE-COUNTER (binary) as they refuse a declared BINARY item, and only
            // LINAGE-COUNTER (a DISPLAY item) reaches this arm; it renders.
            : OperandCharacters.IsCounterRegister(n)
                ? new OperandCharacters(owner.Num).AsString(n)
            // ⛔ THE --permissive COERCION OF A COMPOUND ARITHMETIC EXPRESSION AT A CHARACTER POSITION: `TRIM (I2 + 1)`
            // is refused in every strict mode (an arithmetic expression is class numeric where TRIM requires a character class,
            // COBOL1627), and --permissive demotes the refusal to a warning and coerces. An expression holds no characters, so its
            // image is its VALUE's text, the one form a numeric function's returned value has at a character position
            // (OperandCharacters.AsString, DOC-A.1-92): TRIM (I2 + 1) of I2 = 2 is "3". Reaching the loud arm below would die at run
            // time with NotImplementedCobolFeatureException on legal-shaped, warned source (the wrong-stage family). A parenthesized
            // item or literal is the enclosed operand's own image (above); the positions that read characters keep the error
            // (IntrinsicArgumentRules.IsCoercible), so this arm never serves them.
            : n.Expr is BoundBinary or BoundNegate or BoundPower or BoundHeldValue
                ? new OperandCharacters(owner.Num).AsString(n)
                : Loud(n);
        public EmitExpr Visit(BoundOperandError n) => K.Loud(NumNodes.Str, n.Feature);
        // An address-identifier is class pointer: the binder admits it only as a relation operand, which
        // ConditionRenderer's pointer arms render, and an INVOKE argument, which OoEmitter renders — never a
        // character or numeric value. A class-screened intrinsic position refuses it even under --permissive, whose
        // coercion is offered only for an operand that holds characters (IntrinsicArgumentRules.IsClassCoercible;
        // UPPER-CASE (ADDRESS OF X) is refused). Reaching this is a binder hole, so it is LOUD, never a guessed value.
        public EmitExpr Visit(BoundAddressOperand n) => K.Loud(NumNodes.Str, "address-identifier as a character argument");
        // Admitted PER-FUNCTION: the raw source-text image via the ONE OperandCharacters channel where the
        // function's §15.x.3 rule admits a numeric literal (see StrNum); Loud everywhere else — see Str's ⛔.
        public EmitExpr Visit(BoundNumericLiteral n) => admitNumeric ? new OperandCharacters(owner.Num).AsString(n) : Loud(n);
        // ⛔ A FIGURATIVE CONSTANT IS A LEGAL INTRINSIC ARGUMENT, AND ITS IMAGE IS ALREADY WRITTEN DOWN ONCE.
        // §2023:8.3.3.6.3 SR1 admits a figurative constant "whenever 'literal' appears in a format",
        // and §2023:8.4.3.2.3 SR8 makes a literal a valid argument-1 — so `FUNCTION LOWER-CASE(SPACE)` is legal source.
        // Rendering EmitText.LoudValue here would compile CLEAN and abort at RUN TIME with
        // "intrinsic string argument 'BoundFigurative'": the wrong-stage family, on legal input.
        // The image is §2023:8.3.3.6.4 GR3's, for the case where "the length of the string is NOT specified in the
        // rules for the context" — which is exactly a bare function argument: (b) a figurative other than
        // ALL literal-1 is ONE character, (c) otherwise the length of literal-1. OperandCharacters.AsString
        // implements precisely that, PCS-aware (its BoundFigurative interception is collating-context sensitive,
        // which a local copy here could not be, since this visitor cannot reach the renderer's collating state).
        // So these delegate rather than re-deriving it — the same delegation the BoundFieldOperand arm above
        // already makes.
        public EmitExpr Visit(BoundFigurative n) => new OperandCharacters(owner.Num).AsString(n);
        public EmitExpr Visit(BoundAllLiteral n) => new OperandCharacters(owner.Num).AsString(n);
        public EmitExpr Visit(BoundPredefinedNull n) => new OperandCharacters(owner.Num).AsString(n);   // throws — never an intrinsic argument
        // A boolean EXPRESSION argument (§2023:8.4.3.2.3 SR8): its '0'/'1' image through the ONE boolean
        // renderer — INTEGER-OF-BOOLEAN(BIT-A B-AND BIT-B) reads the combined bit string.
        public EmitExpr Visit(BoundBoolOperand n) => BooleanRenderer.Node(n.Expr, owner.Num);
    }
}
