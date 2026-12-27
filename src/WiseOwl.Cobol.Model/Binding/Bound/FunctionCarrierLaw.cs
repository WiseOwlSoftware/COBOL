// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>The carriers a function has a body on (<see cref="NumericProfile.Columns"/>): the contract between the law, which returns only
/// a declared column, and the lowering, which has a body for each.</summary>
[Flags]
internal enum CarrierColumns
{
    None = 0,
    /// <summary>The Int128 body (<c>NumericRecipe.Scaled</c>).</summary>
    Scaled = 1,
    /// <summary>The body over the exact wide form.</summary>
    Wide = 2,
    /// <summary>The whole value of a list whose common-scale image leaves the Int128 carrier.</summary>
    WholeAligned = 4,
    /// <summary>The body over one run-time-scaled exact argument.</summary>
    ExactUnary = 8,
    /// <summary>The SDIDI body under native arithmetic.</summary>
    NativeSdidi = 16,
    /// <summary>The SDIDI body under a standard arithmetic mode.</summary>
    StandardSdidi = 32,
    /// <summary>The equivalent expression a standard mode evaluates in place of a body (E, PI, EXP, EXP10).</summary>
    StandardExpression = 64,
    /// <summary>The binary64 body, which takes every argument as its binary64, so only a function whose every argument position is numeric
    /// (§2023:15.3 types 6 and 10) has one. LENGTH and BYTE-LENGTH measure an argument of any class and have none: their value is an integer
    /// whatever carries the argument (§2023:15.50.4 RV3, §2023:15.14.4 RV1).</summary>
    Binary64 = 128,
}

/// <summary>What the law reads of the function called: its <see cref="NumericProfile"/>, the catalog facts of the call and the two facts of its
/// arguments that are no carrier.</summary>
/// <param name="Facts">The catalog facts of the call.</param>
/// <param name="ComparesStrings">A selection whose arguments are compared as strings, which has no SDIDI, wide or whole-value body.</param>
/// <param name="MeanOfMiddlePair">A MEDIAN of an even count (<see cref="IntrinsicCarrierRules.ReturnsMeanOfMiddlePair"/>).</param>
/// <param name="CountIsRunTime">The count of the arguments is a run-time fact (<see cref="IntrinsicCarrierRules.CountIsRunTime"/>).</param>
internal readonly record struct CarrierProfile(IntrinsicCarrierFacts Facts, bool ComparesStrings, bool MeanOfMiddlePair, bool CountIsRunTime = false)
{
    public static CarrierProfile Of(BoundIntrinsicCall call) =>
        new(call.CarrierFacts, call.ComparesStrings, IntrinsicCarrierRules.ReturnsMeanOfMiddlePair(call.CarrierFacts.Id, call.Args), IntrinsicCarrierRules.CountIsRunTime(call.Args));

    public IntrinsicFunction Id => Facts.Id;

    /// <summary>The function's row.</summary>
    public NumericProfile Function => NumericProfiles.Required(Facts.Id);

    public ValueShape Shape => Function.Shape;

    /// <summary>Is the function of the §2023:15.4.1 floating-math family?</summary>
    public bool IsOfTheBinary64Family => Function.Family == NativeFamily.Binary64;

    public bool Has(CarrierColumns column) => (Columns & column) == column;

    /// <summary>The columns of the function that serve the call.</summary>
    public CarrierColumns Columns => ComparesStrings
        ? Function.Columns & ~(CarrierColumns.Wide | CarrierColumns.WholeAligned | CarrierColumns.NativeSdidi | CarrierColumns.StandardSdidi)
        : Function.Columns;

    /// <summary>A pure selection compared as numbers (<see cref="ValueShapes.Selects"/>).</summary>
    public bool Selects => !ComparesStrings && Shape.Selects();

    /// <summary>MAX or MIN of numbers: the selections whose Int128 body delivers the value at a scale bound by the receiver.</summary>
    public bool LandsTheSelection => !ComparesStrings && Shape is ValueShape.Selection;
}

/// <summary>One argument as the law reads it.</summary>
/// <param name="Lane">The lane the bound tree proves: a value on <see cref="NumericLane.Scaled"/> here is an exact value, whatever exact
/// form the renderer gives it, and one that is on the SDIDI only because a floating-point receiver's argument keeps significance is
/// exact too (DOC-A.1-92b: a binary64 beside it decides the call). The binder and the renderer hold the same answer, so the question it
/// decides, whether the call is a binary64, has one answer in both. A binary64 value is one here and in <paramref name="Held"/>.</param>
/// <param name="Held">The lane the value is held on as far as the asker knows: the renderer's is that of the operand it rendered, before the
/// lowering of a wide or run-time-scaled value to its SDIDI image; the binder's is the intake carrier.</param>
/// <param name="Stated">The scale and digit bound of a value on an exact lane, null where the asker knows none (at bind time, a nested
/// value; everywhere, an SDIDI or binary64 one).</param>
/// <param name="LiftRounds">Converting the argument into the SDIDI under a standard mode rounds it (§2023:8.8.1.5.2 GR1).</param>
/// <param name="Unsigned">The renderer holds the value on the unsigned 16-byte carrier, for which the Int128 bodies have forms of their own.</param>
/// <param name="Kind">What a binary64 value is (<see cref="IntakeCarrier.Kind"/>), proved by the bound tree as <paramref name="Lane"/> is.</param>
internal readonly record struct ArgumentCarrier(NumericLane Lane, NumericLane Held, IntrinsicCarrierRules.AlignedOperand? Stated = null,
    bool LiftRounds = false, bool Unsigned = false, FloatKind Kind = FloatKind.Approximation)
{
    /// <summary>The argument as the bound tree describes it.</summary>
    public static ArgumentCarrier Of(IntakeCarrier intake) =>
        new(intake.Significance ? NumericLane.Scaled : intake.Lane, intake.Lane, intake.Aligned, Kind: intake.Kind);

    /// <summary>What an alignment to the list's common scale on the Int128 carrier reads: nothing of a wide value, which is past it.</summary>
    public IntrinsicCarrierRules.AlignedOperand? Aligned => Held == NumericLane.Wide ? null : Stated;
}

/// <summary>What the law reads of the receiver: the fraction digits its integer digits leave on the Int128 carrier
/// (<c>ReceiverContext.ScaleHeadroom</c>), or null when it takes no value at a scale of its own or is not known (at bind time).</summary>
internal readonly record struct ReceiverFacts(int? ScaleHeadroom)
{
    public static readonly ReceiverFacts Unknown = new(null);

    /// <summary>Would landing a value of <paramref name="scale"/> fraction digits at the receiver cut some of them?</summary>
    public bool Cuts(int scale) => ScaleHeadroom is { } headroom && headroom < scale;
}

/// <summary>The carrier a call's value is formed on (<see cref="FunctionCarrierLaw.Decide"/>). Closed: the renderer switches on it, so a
/// carrier added here fails the build where it has no arm.</summary>
internal closed record CarrierChoice;

/// <summary>The Int128 body, at a compile-time scale.</summary>
internal sealed record OnScaled : CarrierChoice;

/// <summary>The body over the exact wide form, whose work needs <paramref name="WorkDigits"/> digits.</summary>
internal sealed record OnWide(int WorkDigits) : CarrierChoice;

/// <summary>A wide argument list whose work passes the wide form's digits: the value formed on the run-time-scaled exact form.</summary>
internal sealed record OnPastWide : CarrierChoice;

/// <summary>The whole value of a native list whose common-scale image leaves the Int128 carrier.</summary>
internal sealed record OnWholeAligned : CarrierChoice;

/// <summary>The body over one run-time-scaled exact argument.</summary>
internal sealed record OnExactUnary : CarrierChoice;

/// <summary>The SDIDI body, of a standard arithmetic mode or of native arithmetic.</summary>
internal sealed record OnSdidi(bool Standard) : CarrierChoice;

/// <summary>The equivalent expression of E, PI, EXP or EXP10 evaluated on the SDIDI under a standard mode.</summary>
internal sealed record OnStandardExpression : CarrierChoice;

/// <summary>The binary64 body, whose value is of <paramref name="Kind"/>: an engine's approximation, or what a value derived from the float items
/// among the arguments is (<see cref="IntrinsicCarrierRules.Binary64ResultIsApproximation"/>).</summary>
internal sealed record OnBinary64(FloatKind Kind) : CarrierChoice;

/// <summary>
/// <b>Which carrier an intrinsic function's value arrives on, written once</b>, as a pure function of the function, its arguments'
/// carriers, the arithmetic mode and the receiver. §2023:15.4.1 leaves the choice to the implementor under native arithmetic ("the
/// characteristics and representation of the returned value are defined by the implementor") and fixes it under a standard mode ("contained
/// in a temporary standard data item in the intermediate form defined for the arithmetic mode in effect").
/// </summary>
/// <remarks>
/// Two callers ask it. The lane walk (<see cref="NumericLanes.LaneOf(BoundExpr, LaneContext)"/>, through <see cref="FunctionValueLane"/>)
/// asks with the arguments the bound tree describes and takes the lanes the answer may turn out on (<see cref="Widen"/>);
/// <c>IntrinsicRenderer.RenderNum</c> asks with the operands it rendered and switches on the answer. Whether a call is a binary64 is decided
/// from <see cref="ArgumentCarrier.Lane"/> and <see cref="ArgumentCarrier.Kind"/>, which both hold, so they agree on it; inside the exact family the renderer knows digit bounds
/// the bound tree does not, and its answer lies in the widened one. <c>FunctionCarrierLawTests</c> proves both over every function and every
/// combination of argument carriers.
/// </remarks>
internal static class FunctionCarrierLaw
{
    /// <summary>The carrier the call's value is formed on.</summary>
    /// <param name="function">What the law reads of the function itself.</param>
    /// <param name="arguments">The carriers of the arguments, in the order written; empty for a function without
    /// any.</param>
    /// <param name="arithmetic">The arithmetic mode in effect for the source element (§2023:11.9.5.2).</param>
    /// <param name="receiver">What is known of the receiving item, <see cref="ReceiverFacts.Unknown"/> at bind time.</param>
    /// <param name="checksIntermediateRange">The statement checks the range of its native intermediate (DOC-A.1-179), so a value past the
    /// Int128 carrier is the size error condition there and not a value to be held.</param>
    internal static CarrierChoice Decide(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments, ArithmeticMode arithmetic,
        ReceiverFacts receiver, bool checksIntermediateRange) =>
        DecidedByFunction(function, arithmetic)
        ?? (ArithmeticModes.IsDecimalEngine(arithmetic) ? Standard(function, arguments, receiver) : Native(function, arguments, receiver, checksIntermediateRange));

    /// <summary>The choices the function and the arithmetic mode fix whatever the arguments are, so the renderer reads none of them; null
    /// where an argument decides.</summary>
    internal static CarrierChoice? DecidedByFunction(CarrierProfile function, ArithmeticMode arithmetic)
    {
        bool standard = ArithmeticModes.IsDecimalEngine(arithmetic);
        // NUMVAL, NUMVAL-C and NUMVAL-F return the exact parse of their argument in every mode and channel. The SDIDI holds every
        // conforming argument; a compile-time scale could not (31 integer digits leave the Int128 carrier 7 fraction digits).
        if (function.Shape is ValueShape.Parse) return new OnSdidi(standard);
        if (!standard) return null;
        // E and PI are fixed constants, EXP and EXP10 the powers of their equivalent expressions (§2023:15.4.1 RV1), evaluated as the
        // expression written out is.
        if (function.Has(CarrierColumns.StandardExpression)) return new OnStandardExpression();
        // A function with no SDIDI body: its binary64 approximation converted into the intermediate, or an exact value that needs none.
        if (!function.Has(CarrierColumns.StandardSdidi)) return function.IsOfTheBinary64Family ? new OnBinary64(FloatKind.Approximation) : new OnScaled();
        // Under ARITHMETIC IS STANDARD every SDIDI body is the value: the standard intermediate data item cuts each operation to 32 digits
        // (§2002:8.8.1.3.2), which the exact family does not. Under STANDARD-DECIMAL these are the functions that align their arguments,
        // those whose value a rule fixes, and MEAN's quotient.
        return arithmetic == ArithmeticMode.Standard || function.Shape.StandardValueIsTheSdidiBodys() ? new OnSdidi(Standard: true) : null;
    }

    /// <summary>STANDARD-DECIMAL, a unary function or a selection: the Int128 body is digit-identical to the SDIDI evaluation while every
    /// argument is on the Int128 carrier and enters the SDIDI exactly; otherwise the SDIDI body is the value.</summary>
    private static CarrierChoice Standard(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments, ReceiverFacts receiver)
    {
        return arguments.Any(a => a.Held != NumericLane.Scaled) || (function.Shape.ConvertsTheArgument() && arguments.Any(a => a.LiftRounds))
            || LandingLosesTheSelection(function, arguments, receiver)
            ? new OnSdidi(Standard: true) : new OnScaled();
    }

    private static CarrierChoice Native(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments, ReceiverFacts receiver,
        bool checksIntermediateRange)
    {
        if (IsBinary64(function, arguments))
            return new OnBinary64(KindOf(function, arguments));
        bool sdidiBody = function.Has(CarrierColumns.NativeSdidi);

        // An exact argument past the Int128 carrier stays exact, on the wide form or the run-time-scaled one: its SDIDI image has 34 digits.
        if (function.Has(CarrierColumns.ExactUnary) && arguments is [{ Held: NumericLane.Exact }]) return new OnExactUnary();
        if (function.Has(CarrierColumns.Wide) && arguments.Any(a => a.Held == NumericLane.Wide)
            && arguments.All(a => a.Held is NumericLane.Wide or NumericLane.Scaled))
            return OnWideForm(function, arguments);

        // A list whose common-scale image may leave the Int128 carrier is evaluated whole, and rounded once by the receiver
        // (§2023:14.7.4.3). Ahead of the SDIDI arm: a run-time-scaled argument is exact, and the SDIDI's 34 digits would round it.
        if (function.Has(CarrierColumns.WholeAligned) && AlignmentMayLeaveCarrier(function, arguments)) return new OnWholeAligned();

        // No argument is wide and the value may be: the magnitude of the least 16-byte binary value, a sum of values bounded only by their
        // carrier. The Int128 body raises the size error condition there, which is right where its checking is enabled (DOC-A.1-179) and would end
        // the run unit where it is not. An argument on the unsigned carrier keeps that body: ABS of it is the argument itself.
        // INTEGER and INTEGER-PART add and negate nothing: past the carrier their value is their argument at a negative scale written out, a value
        // the statement already has, so no checking makes it a size error (DOC-A.1-179).
        if ((!checksIntermediateRange || function.Shape is ValueShape.Floor or ValueShape.Truncation) && arguments.Count > 0 && arguments.All(a => a is { Held: NumericLane.Scaled, Stated: not null, Unsigned: false })
            && IntrinsicCarrierRules.ValueMayPassTheLane(function.Shape, [.. arguments.Select(Wide)]))
            return OnWideForm(function, arguments);
        if (!sdidiBody) return new OnScaled();
        // An argument on the SDIDI, or an exact one no body above takes, enters the native SDIDI body as its exact value.
        if (arguments.Any(a => a.Lane == NumericLane.Sdidi || a.Held is NumericLane.Sdidi or NumericLane.Wide or NumericLane.Exact)) return new OnSdidi(Standard: false);
        // INTEGER-OF-BOOLEAN and FACTORIAL outgrow their arguments (§2023:15.45.4 RV1, §2023:15.36.4 RV1), and MEAN's quotient is the
        // standard-mode value in every mode, so that no receiver can change it.
        if (function.Facts.ValueMayLeaveCarrier || function.Shape is ValueShape.Mean) return new OnSdidi(Standard: false);
        // A selection returns "the content of the argument-1" selected (§2023:15.59.4 RV1), so it is made on the exact values where no one
        // carrier delivers every argument's: a list of mixed kinds, a 39-digit item, a common scale the receiver's headroom would cut.
        if (function.Selects && (SelectionNeedsExactLane(function, arguments) || LandingLosesTheSelection(function, arguments, receiver)
            || IntrinsicCarrierRules.SelectionMayLeaveCarrier([.. arguments.Select(a => a.Aligned)])))
            return new OnSdidi(Standard: false);
        return new OnScaled();
    }

    /// <summary>The body over the wide form, or over the run-time-scaled one where the work passes its digits.</summary>
    private static CarrierChoice OnWideForm(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments)
    {
        int work = IntrinsicCarrierRules.WideWork(function.Shape, [.. arguments.Select(Wide)]);
        return work <= CobolWide.MaxDigits ? new OnWide(work) : new OnPastWide();
    }

    /// <summary>Is the call a BINARY64 under native arithmetic? The §2023:15.4.1 floating-math family is, and so is a function with
    /// a binary64 body when an argument is a binary64 (its equivalent expression is then a binary64 evaluation), unless an argument proven
    /// to be on the SDIDI takes the function's SDIDI body, the value outgrows its argument, or a selection must deliver arguments of several
    /// kinds. Read from <see cref="ArgumentCarrier.Lane"/> and <see cref="ArgumentCarrier.Kind"/> alone.</summary>
    private static bool IsBinary64(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments)
    {
        bool sdidiBody = function.Has(CarrierColumns.NativeSdidi);
        if (function.Facts.ValueMayLeaveCarrier) return false;
        if (sdidiBody && arguments.Any(a => a.Lane == NumericLane.Sdidi)) return false;
        if (sdidiBody && function.Selects && SelectionNeedsExactLane(function, arguments)) return false;
        return function.IsOfTheBinary64Family || (function.Has(CarrierColumns.Binary64) && arguments.Any(a => NumericLanes.IsBinary64(a.Lane)));
    }

    /// <summary>The kind of a value the binary64 body forms from <paramref name="arguments"/>: an approximation of the floating-math family or of
    /// approximations alone; standard when an argument is, as any operation over a standard floating-point operand; a FLOAT-SHORT item's content, or that
    /// content with another sign, for ABS or a selection of FLOAT-SHORT arguments only; otherwise a value formed in binary64.</summary>
    private static FloatKind KindOf(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments)
    {
        if (IntrinsicCarrierRules.Binary64ResultIsApproximation(function.IsOfTheBinary64Family, arguments.Any(a => a.Lane == NumericLane.Binary64))) return FloatKind.Approximation;
        if (arguments.Any(a => a.Kind == FloatKind.Standard)) return FloatKind.Standard;
        bool returnsAnArgument = function.Shape is ValueShape.Magnitude || (function.Selects && !function.MeanOfMiddlePair);
        return returnsAnArgument && arguments.All(a => a.Kind == FloatKind.Short) ? FloatKind.Short : FloatKind.Long;
    }

    /// <summary>The kind an exact value formed from <paramref name="arguments"/>, or selected among them, has in an operation
    /// (<see cref="FloatKinds.OfExact"/>).</summary>
    internal static FloatKind ExactKindOf(IReadOnlyList<ArgumentCarrier> arguments) =>
        arguments.Any(a => a.Kind == FloatKind.Standard) ? FloatKind.Standard : FloatKind.Approximation;

    private static bool SelectionNeedsExactLane(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments)
    {
        bool allBinary64 = arguments.All(a => NumericLanes.IsBinary64(a.Lane));
        // An ordinal is no argument's content, and a mean of the middle pair is a new value of one kind. Whether a MEDIAN of a run-time count is a
        // selection or that mean is itself a run-time fact, and a FLOAT-SHORT item's content is of another kind than the mean.
        bool severalKinds = allBinary64 && function.Shape is not ValueShape.Ordinal && !function.MeanOfMiddlePair
            && (arguments.Select(a => a.Kind).Distinct().Skip(1).Any()
                || (function.CountIsRunTime && function.Shape is ValueShape.Middle && arguments.Any(a => a.Kind == FloatKind.Short)));
        return IntrinsicCarrierRules.SelectionNeedsExactLane(arguments.Any(a => NumericLanes.IsBinary64(a.Lane)), allBinary64,
            arguments.Any(a => a.Lane == NumericLane.Binary64), arguments.Any(a => a.Lane == NumericLane.Approximation), severalKinds, function.MeanOfMiddlePair);
    }

    private static bool AlignmentMayLeaveCarrier(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments) =>
        IntrinsicCarrierRules.AlignmentMayLeaveCarrier(function.Shape, [.. arguments.Select(a => a.Aligned)]);

    /// <summary>Would the Int128 body of MAX or MIN lose the selected value? It delivers it at the list's common scale, which may take it
    /// past the carrier or past the fraction digits the receiver's integer digits leave, cutting it before the receiver's one
    /// rounding.</summary>
    private static bool LandingLosesTheSelection(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments, ReceiverFacts receiver) =>
        function.LandsTheSelection
        && (AlignmentMayLeaveCarrier(function, arguments) || receiver.Cuts(arguments.Max(a => a.Stated?.Scale ?? 0)));

    private static IntrinsicCarrierRules.WideArgument Wide(ArgumentCarrier argument)
    {
        var stated = argument.Stated ?? new IntrinsicCarrierRules.AlignedOperand(0, 0, false);
        return new(stated.Scale, NumericLanes.DigitBound(new ExactFacts(argument.Held, stated.Scale, stated.Digits, null)), stated.TableAll);
    }

    /// <summary>The lane a native call's value is on when <paramref name="choice"/> forms it: what the chosen body returns.</summary>
    internal static NumericLane ValueLane(CarrierProfile function, CarrierChoice choice)
    {
        // SIGN's sign and an ordinal are scale-0 integers whatever carrier their arguments came on.
        bool scalar = function.Function.ReturnsScalar;
#pragma warning disable CS8524 // every member of SdidiResult is named
        return choice switch
        {
            OnBinary64 { Kind: FloatKind.Approximation } => NumericLane.Approximation,
            OnBinary64 => NumericLane.Binary64,
            OnScaled => NumericLane.Scaled,
            // MEAN divides the exact wide sum once, on the SDIDI.
            OnWide => scalar ? NumericLane.Scaled
                : function.Shape is ValueShape.Mean ? NumericLane.Sdidi : NumericLane.Wide,
            OnPastWide or OnWholeAligned or OnExactUnary => scalar ? NumericLane.Scaled : NumericLane.Exact,
            OnSdidi { Standard: var standard } => function.Function.SdidiResultFor(standard) switch
            {
                SdidiResult.Sdidi => NumericLane.Sdidi,
                SdidiResult.Whole => NumericLane.Exact,
                SdidiResult.Scalar => NumericLane.Scaled,
            },
            OnStandardExpression => NumericLane.Sdidi,
        };
#pragma warning restore CS8524
    }

    /// <summary>The lanes a consumer may meet the value on when the asker knows only what the bound tree proves
    /// (<paramref name="choice"/>). A binary64 is one, for certain. An exact value may be on any exact form, and on the SDIDI as well when the
    /// function would form it there over an argument the renderer may hold on another lane than its intake carrier says
    /// (<paramref name="argumentLanes"/>, each argument's own widened set): COMBINED-DATETIME over a SUM evaluated whole.</summary>
    internal static NodeLane Widen(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments,
        IReadOnlyList<IReadOnlySet<NumericLane>> argumentLanes, ArithmeticMode arithmetic, CarrierChoice choice,
        bool checksIntermediateRange)
    {
        if (ArithmeticModes.IsDecimalEngine(arithmetic)) return ExactOrSdidi;
        var lane = ValueLane(function, choice);
        if (NumericLanes.IsBinary64(lane)) return NodeLane.Of(lane);
        if (lane is not (NumericLane.Scaled or NumericLane.Wide)) return ExactOrSdidi;
        foreach (var held in new[] { NumericLane.Wide, NumericLane.Exact, NumericLane.Sdidi })
        {
            if (!argumentLanes.Any(lanes => lanes.Contains(held))) continue;
            var moved = arguments.Select((a, i) => argumentLanes[i].Contains(held) ? a with { Held = held } : a).ToList();
            if (ValueLane(function, Decide(function, moved, arithmetic, ReceiverFacts.Unknown, checksIntermediateRange)) == NumericLane.Sdidi) return ExactOrSdidi;
        }
        return NodeLane.Any(NumericLane.Scaled, NumericLane.Wide, NumericLane.Exact);
    }

    private static NodeLane ExactOrSdidi => NodeLane.Any(NumericLane.Scaled, NumericLane.Wide, NumericLane.Exact, NumericLane.Sdidi);
}
