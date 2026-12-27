// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>
/// <b>The carrier of a NUMERIC function's returned value, asked before it is rendered</b>: the call arm of the lane walk
/// (<see cref="NumericLanes.LaneOf(BoundExpr, LaneContext)"/>). It reads each argument from the bound tree, in the context the renderer gives
/// it, and asks <see cref="FunctionCarrierLaw"/>, which decides; the renderer asks the same law of the operands it rendered. The §2023:14.9.25.4
/// GR1 intermediate result item of a MOVE and the delivery of a value to a floating-point receiver are described from the answer.
/// <para><c>FunctionCarrierLawTests</c> checks that the carrier the law gives the renderer's operands lies among the lanes predicted here from
/// the bound tree.</para>
/// </summary>
internal static class FunctionValueLane
{
    /// <summary>How a value is delivered to a BINARY64 or BINARY32 receiver: a value on
    /// the 34-digit SDIDI lane that is an approximation (a quotient that kept significance or an SDIDI quotient that may not terminate went
    /// into it: <see cref="IntakeCarrier.Approximation"/>) is already an approximation, so it converts to binary64 by
    /// round-to-nearest-even, as every binary64 operation's result does, and the receiver takes that binary64 by its mode (exactly, into a
    /// binary64 item). Truncating it would compound the error: <c>FUNCTION SUM (A / 3, A / 3, A / 3)</c> would store 6.999999999999999 where
    /// the exact value is 7. Every other value keeps the receiver's mode on every digit: an exact fixed-family value
    /// (<c>COMPUTE F2 = R</c>) and an SDIDI value that is exact (NUMVAL's parse, for one).
    /// Native arithmetic only (a decimal engine's SDIDI is the arithmetic's own intermediate,
    /// the standard-decimal intermediate data item of §2023:8.8.1.5.2, which the receiver's ROUNDED mode rounds). <c>NumericRenderer.Render</c> asks it of a statement's final transfer, in the context it renders in.</summary>
    internal static bool DeliversByNearest(BoundExpr value, LaneContext ctx) =>
        !ctx.DecimalEngine && NumericLanes.LaneOf(value, ctx).Intake is { Lane: NumericLane.Sdidi, Approximation: true };

    /// <summary>The call's arguments as the bound tree describes them, in the context the renderer gives them
    /// (<see cref="LaneContext.ArgumentContext"/>): under a floating-point receiver a quotient that may not terminate, at a numeric position,
    /// is the SDIDI's final quotient (a carrier marked <see cref="IntakeCarrier.Significance"/>).</summary>
    internal static IReadOnlyList<ArgumentCarrier> Arguments(BoundIntrinsicCall call, LaneContext ctx) =>
        [.. Read(call, ctx).Select(a => ArgumentCarrier.Of(a.Intake))];

    /// <summary>The lanes a call's value may be on, and the carrier an intrinsic function above it reads the value on. The exact value of
    /// a list whose alignment leaves the Int128 carrier is read as the SDIDI, as the intake lowers it.</summary>
    internal static NodeLane Of(BoundIntrinsicCall call, LaneContext ctx)
    {
        var facts = call.CarrierFacts;
        // A function of a non-numeric result (reachable in a numeric context only under --permissive) is decoded as an exact value.
        if (call.ResultCategory is not PicCategory.Numeric)
            return (ctx.DecimalEngine ? NodeLane.Any(NumericLane.Scaled, NumericLane.Wide, NumericLane.Exact, NumericLane.Sdidi)
                : NodeLane.Any(NumericLane.Scaled, NumericLane.Wide, NumericLane.Exact)) with { Intake = IntakeCarrier.Exact(facts.IntegerResult) };
        var read = Read(call, ctx);
        var function = CarrierProfile.Of(call);
        List<ArgumentCarrier> arguments = [.. read.Select(a => ArgumentCarrier.Of(a.Intake))];
        var choice = FunctionCarrierLaw.Decide(function, arguments, ctx.Arithmetic, ReceiverFacts.Unknown, ctx.ChecksIntermediateRange);
        return FunctionCarrierLaw.Widen(function, arguments, [.. read.Select(a => a.Lanes)], ctx.Arithmetic, choice, ctx.ChecksIntermediateRange)
            with { Intake = FunctionCarrierLaw.ValueLane(function, choice) switch
            {
                // A value wide by its digits is read as exact, as an operation of that width is.
                NumericLane.Scaled or NumericLane.Wide => IntakeCarrier.Exact(facts.IntegerResult),
                var binary64 when NumericLanes.IsBinary64(binary64) => new IntakeCarrier(binary64, Kind: ((OnBinary64)choice).Kind),
                // The value of a function that may leave the carrier is an integer whatever carries it, so a power by it is the exact one;
                // the value is an approximation when an argument that is one went into it.
                _ => new IntakeCarrier(NumericLane.Sdidi, Integral: facts.ValueMayLeaveCarrier && facts.IntegerResult,
                    Significance: read.Any(a => a.Intake.Significance), Approximation: read.Any(a => a.Intake.Approximation),
                    Kind: FunctionCarrierLaw.ExactKindOf(arguments)),
            } };
    }

    /// <summary>Each argument's lanes, its intake carrier as its position takes it: at a §2023:15.3 type-6 (integer) position a binary64 or
    /// fractional fixed-point operand is already its INTEGER on an exact carrier (<c>IntrinsicRenderer.RawArg</c>), so it moves no call onto
    /// the float lane; an SDIDI operand stays on the SDIDI (as its integer). A binary64's integer is on the run-time-scaled exact form, which holds
    /// every digit of it, so that is a lane of the argument, and the law's widening sees it: COMBINED-DATETIME over it is on the SDIDI.</summary>
    private static List<NodeLane> Read(BoundIntrinsicCall call, LaneContext ctx) =>
        [.. call.Args.Select((a, i) =>
        {
            bool integer = call.CarrierFacts.IsIntegerPosition(i);
            var lane = NumericLanes.LaneOf(a, ctx.ArgumentContext(integer));
            var intake = lane.Intake;
            if (integer && lane.Lanes.Any(NumericLanes.IsBinary64))
                lane = NodeLane.Any([.. lane.Lanes.Select(held => NumericLanes.IsBinary64(held) ? NumericLane.Exact : held)]) with { Intake = intake };
            return integer && intake.Lane != NumericLane.Sdidi && !(intake.Lane == NumericLane.Scaled && intake.Integral)
                ? lane with { Intake = IntakeCarrier.Exact(true) } : lane;
        })];
}
