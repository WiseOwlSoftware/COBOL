// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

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
///   <item><b>alphanumeric</b> — the INSTANCE string channel (<see cref="RenderStringNode"/>, reached from
///         <c>OperandCharacters.AsString</c>): argument shapes render through the
///         ONE <see cref="NumericRenderer"/> under the default receiver (<see cref="ReceiverContext.None"/> —
///         a string-channel call has no numeric receiver), so compound arithmetic, division, float items, and
///         numeric-edited de-edits all render — the former static channel's H3 loud channels are gone.</item>
/// </list>
/// Every runtime member is a <c>RuntimeRefs</c> reference. A <see cref="IntrinsicBind.Deferred"/> row (catalogued
/// later-edition function with no runtime yet) renders a loud not-implemented guard naming the function —
/// never a wrong value.
/// <para>It dispatches and renders no function itself: the recipe of the function (<see cref="FunctionRecipes"/>) and the carrier
/// <see cref="FunctionCarrierLaw"/> chose name the renderer, <see cref="ScaledFunctionRenderer"/>, <see cref="DecimalFunctionRenderer"/>,
/// <see cref="Binary64FunctionRenderer"/> or <see cref="TextFunctionRenderer"/>, which takes its arguments through <see cref="FunctionNumericArguments"/>,
/// <see cref="FunctionTextArguments"/> and <see cref="FunctionArgumentLists"/> and the program's settings from <see cref="FunctionSettings"/>.</para>
/// </summary>
internal sealed class IntrinsicRenderer
{
    private readonly EmitContext _ctx;
    private readonly NumericRenderer _num;
    private readonly Binary64FunctionRenderer _binary64;
    private readonly TextFunctionRenderer _characters;
    private readonly FunctionNumericArguments _numbers;

    internal IntrinsicRenderer(EmitContext ctx, NumericRenderer num)
    {
        _ctx = ctx;
        _num = num;
        Lists = new FunctionArgumentLists(ctx);
        _numbers = new FunctionNumericArguments(ctx, num, Lists);
        var texts = new FunctionTextArguments(ctx, num, Lists);
        var settings = new FunctionSettings(ctx);
        Scaled = new ScaledFunctionRenderer(ctx, num, _numbers, texts, settings);
        Decimals = new DecimalFunctionRenderer(ctx, num, Lists, _numbers, texts, settings);
        _binary64 = new Binary64FunctionRenderer(ctx, num, Lists, _numbers, settings);
        _characters = new TextFunctionRenderer(ctx, num, Lists, _numbers, texts, settings);
    }

    /// <summary>The argument lists of a call, which DISPLAY's device form of a function's value takes too (<see cref="FunctionDeviceText"/>).</summary>
    internal FunctionArgumentLists Lists { get; }

    /// <summary>The bodies on the scaled carrier, whose TEST functions a screen field's editor asks.</summary>
    internal ScaledFunctionRenderer Scaled { get; }

    /// <summary>The exact renderer, which answers a MOVE of the content a selection returns.</summary>
    internal DecimalFunctionRenderer Decimals { get; }

    /// <summary>Render a numeric-result intrinsic as a scaled value.</summary>
    public NumX RenderNum(BoundIntrinsicCall ic)
    {
        using var own = Own();
        using var arithmetic = _ctx.InOperationArithmetic(ic);   // an operation of its own renders by its own arithmetic
        var sig = ic.Sig;
        if (sig.Bind == IntrinsicBind.Deferred)
            return new NumX(K.Loud(NumNodes.Long, $"FUNCTION {sig.Name} (catalogued, not yet implemented)"), 0);
        // ⛔ LENGTH / BYTE-LENGTH OF A NUMERIC OR INTEGER FUNCTION MEASURE ITS RETURNED-VALUE TEMPORARY, BEFORE ANY CARRIER ROUTING.
        // §2023:8.4.3.2.4 GR1: a function-identifier references a temporary data item (§2023:15.4); §2023:15.14.4 RV1 measures it in bytes (ByteLength) and
        // §2023:15.50.4 RV2 / r3 in national or alphanumeric character positions (Length). It is the item DISPLAY shows (FunctionValueField, DOC-A.1-92), so its length is read from that field
        // and never from a width of ours; the argument's value only fills the field, so a binary64 argument (SQRT) is no reason to
        // leave this arm for the float lane below. The binder sends every such argument here (LengthBinder.FunctionResultLength).
        if (sig.Id is IntrinsicFunction.Length or IntrinsicFunction.ByteLength && FunctionDeviceText.IsNumericFunctionResult(ic.Args[0]))
            return new NumX(new FunctionDeviceText(_num).Length(ic.Args[0], bytes: sig.Id is IntrinsicFunction.ByteLength), 0);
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
            OnScaled => Scaled.RenderScaled(ic),
            OnWide { WorkDigits: var work } => Decimals.RenderWide(ic, work),
            OnPastWide => Decimals.RenderPastWide(ic),
            OnWholeAligned => Decimals.RenderWholeAligned(ic),
            OnExactUnary => Decimals.RenderExactUnary(ic, _numbers.RawWideArg(ic, 0)),
            OnSdidi { Standard: var standard } => Decimals.RenderDec(ic, standard),
            OnStandardExpression => Decimals.RenderStandardExpression(ic),
            OnBinary64 { Approximation: var approximation } => _binary64.RenderFloat(ic, FunctionRecipes.Numeric(ic).Binary64 ?? throw FunctionRecipes.NoBody(ic, "binary64"), approximation),
        };
    }

    /// <summary>⛔ THE CARRIER THE CALL'S VALUE IS FORMED ON: <see cref="FunctionCarrierLaw.Decide"/> of the operands as they render. The bound
    /// tree alone says whether the call is a binary64 (the lane walk gave its consumer that answer), so a binary64 call renders no operand to
    /// ask, and neither does one the function and the arithmetic mode decide.</summary>
    private CarrierChoice CarrierOf(BoundIntrinsicCall ic)
    {
        var function = CarrierProfile.Of(ic);
        var lane = _num.CurrentLaneContext;
        if (FunctionCarrierLaw.DecidedByFunction(function, lane.Arithmetic) is { } fixedByFunction) return fixedByFunction;
        var bound = FunctionValueLane.Arguments(ic, lane);
        if (FunctionCarrierLaw.Decide(function, bound, lane.Arithmetic, ReceiverFacts.Unknown, lane.ChecksIntermediateRange) is OnBinary64 formed) return formed;
        return FunctionCarrierLaw.Decide(function, [.. bound.Select((a, i) => Rendered(ic, i, a))], lane.Arithmetic, _num.Receiver.CarrierFacts,
            lane.ChecksIntermediateRange);
    }

    /// <summary>The argument <paramref name="bound"/> describes, with what its rendered operand adds: the lane that holds it, its scale and
    /// digit bound on an exact one (none stated is <see cref="IntrinsicCarrierRules.AlignedOperand.Unbounded"/>, a run-time-scaled value has
    /// neither), whether a standard mode's lift rounds it, and whether the unsigned carrier holds it.</summary>
    /// <remarks>INTAKE(PREDICATE) — reads the RAW operand's facts only; its text is the memoized intake's.</remarks>
    private ArgumentCarrier Rendered(BoundIntrinsicCall ic, int i, ArgumentCarrier bound)
    {
        var carrier = _numbers.ArgCarrier(ic, i, lowered: false);
        var held = carrier.Lane;
        return bound with
        {
            Held = held,
            Stated = held switch
            {
                NumericLane.Exact => new IntrinsicCarrierRules.AlignedOperand(0, 0, false, RunTimeScaled: true),
                // An unsigned-wide value with no digit bound of its own (FUNCTION INTEGER (U)) is bounded by its container.
                NumericLane.Scaled or NumericLane.Wide =>
                    new IntrinsicCarrierRules.AlignedOperand(carrier is UnsignedWideCarrier { Digits: 0 } ? PicInfo.CarrierDigitBound : carrier.Digits, carrier.Scale, ic.Args[i] is BoundFieldOperand { Place: TableAllPlace }),
                _ => null,
            },
            LiftRounds = _num.LiftRounds(carrier),
            Unsigned = carrier is UnsignedWideCarrier,
        };
    }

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
        using var arithmetic = _ctx.InOperationArithmetic(ic);
        EmitExpr value = _num.Arguments.Evaluated(ic, RenderStringValue(ic));
        return ic.RefMod is { } rm ? RefModOf(value, rm) : value;
    }

    /// <summary>A reference-modified function result's slice (§2023:8.4.3.3.4 GR5, read-only by §2023:8.4.3.2.3 SR1): the place tree's own slice over the value.</summary>
    private EmitExpr RefModOf(EmitExpr value, RefModSpec rm) =>
        _ctx.RequiredTree("a reference-modified function result").Places.RefModOfValue(value, rm);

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
        return FunctionRecipes.Recipe(sig.Id) switch
        {
            CharacterRecipe character => character.Value(_characters, ic),
            NumericRecipe { OfCharacters: { } ofCharacters } when ic.ComparesStrings => ofCharacters(_characters, ic),
            NumericRecipe or FoldedRecipe => K.Loud(NumNodes.Str, $"FUNCTION {sig.Name} in a string context"),
        };
    }
}
