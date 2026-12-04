// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>
/// ⛔ <b>WHICH CARRIER A NUMERIC FUNCTION'S RETURNED VALUE ARRIVES ON, ASKED AT BIND TIME</b> (kb/Work PB3268) — the
/// question the intermediate result item of ISO §2023:14.9.25.4 GR1 has to answer before the code generator has rendered
/// anything: is the value a <b>binary64</b> (a COMP-2 intermediate keeps it whole and each receiver's own float
/// landing quantizes it once, at its own scale), or an exact value (a fixed-point intermediate described by the
/// receivers)? §2023:15.4.1: "When native arithmetic is in effect, the characteristics and representation of the returned
/// value are defined by the implementor", and the implementor's determination is made by
/// <c>IntrinsicRenderer.RenderNum</c>'s dispatch — three carriers (the exact scaled <c>Int128</c>, the SDIDI, binary64)
/// chosen from the function and from the carriers of its ARGUMENTS.
/// <para><b>The function-level rule is restated here once</b> (<see cref="ReturnsBinary64"/>), in the renderer's own
/// order: a function with a native SDIDI body (<see cref="IntrinsicCarrierRules.NativeSdidiBodies"/>) takes an SDIDI-carried argument — a
/// floating-point literal (owner decision D-B), a floating-point numeric-edited sender, an integer power — onto the
/// SDIDI lane, ahead of the float lane; a mixed selection list (MAX / MIN / ORD-MAX / ORD-MIN / MEDIAN over a float
/// beside a fixed-point item) rides the SDIDI too; the §2023:15.4.1 floating-math family (<see cref="IntrinsicSig.Float"/>)
/// and any numeric-argument function given a binary64 argument then take the binary64 lane; everything else is exact.
/// A decimal-engine arithmetic mode has no binary64 lane at all (§2023:15.4.1: the returned value is "contained in a
/// temporary standard data item in the intermediate form defined for the arithmetic mode in effect").</para>
/// <para><b>The argument-level facts are read from the BOUND TREE</b> by the one lane walk (<see cref="NumericLanes.LaneOf(BoundOperand, LaneContext)"/>):
/// each argument's <see cref="NodeLane.Intake"/>, the carrier the renderer's intake reads it on, with its approximation marks (kb/Work
/// PB6308: one walk and one carrier vocabulary, <see cref="NumericLane"/>, where a second visitor and its own carrier enum stood). This
/// class computes the function-level answer the walk's call arm records (<see cref="Of(BoundIntrinsicCall, LaneContext)"/>), and its
/// predicates read that recorded answer.
/// A function whose value is the exact parse of its argument (NUMVAL, NUMVAL-C, NUMVAL-F; <see cref="IntrinsicCarrierRules.ReturnsExactParse"/>) is SDIDI-carried in every mode, as is MEAN, the SDIDI quotient of its equivalent expression, for a list with no binary64 operand
/// (<see cref="IntrinsicCarrierRules.ReturnsSdidiQuotient"/>, kb/Work PB3860); and a nested
/// cross-aligning call (SUM, RANGE, MEDIAN, MIDRANGE) is SDIDI-carried when <see cref="IntrinsicCarrierRules.AlignmentMayLeaveCarrier"/>
/// says its aligned arguments may leave the <c>Int128</c> carrier (the digit bounds of the field and literal arguments
/// are read here as the renderer reads them; an argument whose bound only the renderer's arithmetic knows is unproven
/// here, where the renderer states it as unbounded (kb/Work PB4792) and may move the call off the <c>Int128</c> carrier:
/// that difference moves a value between the two NON-binary64 carriers, which this question does not distinguish).
/// What it cannot see is a run-time fact (a wide exact intermediate that overflows to the SDIDI, a
/// data-dependent width): those only move a value between the two NON-binary64 carriers, which this question does not
/// distinguish.
/// This class keeps no function list of its own: the native SDIDI bodies and the selection set are <see cref="IntrinsicCarrierRules"/>'s, asked by name as the renderer asks them (kb/Work PB6311).
/// <c>FunctionValueLaneDriftTests</c> pins those bodies against the backend's carrier-body table (kb/Work PB6267), and the
/// <c>pb3268_function_value_lane_matrix</c> golden holds the whole prediction against the renderer's actual answer
/// (a multi-receiver MOVE stores what the single-receiver MOVE stores) over a function × argument-shape matrix.</para>
/// </summary>
internal static class FunctionValueLane
{
    /// <summary>True when <paramref name="call"/>'s returned value is a binary64 wherever no fixed-point scale governs the
    /// render — the lane <c>IntrinsicRenderer.RenderNum</c> reaches through <c>RenderFloat</c> under NATIVE arithmetic.
    /// Always false under a decimal-engine mode. An INTEGER function (§2023:15.2 GR5) is answered as any other is, because
    /// the renderer has no integer early-out (a binary64 argument takes INTEGER onto <c>FloorReal</c>); the intermediate
    /// of a TOP-LEVEL integer function asks it too, before its scale-0 item (<c>SendingValueTemp.IntermediatePic</c>,
    /// review R1-1).</summary>
    internal static bool ReturnsBinary64(BoundIntrinsicCall call, ArithmeticMode mode) =>
        !ArithmeticModes.IsDecimalEngine(mode) && IntakeOf(call, LaneContext.Argument(mode)).IsBinary64;

    /// <summary>True when <paramref name="call"/>'s binary64 returned value is an engine APPROXIMATION
    /// (<see cref="IntrinsicCarrierRules.Binary64ResultIsApproximation"/>, kb/Work PB4622) and not a float ITEM's content: the
    /// temporary that holds it says so (<see cref="DataItem.HoldsApproximation"/>), so every read of it lands it as the
    /// renderer's <c>NumX.Approximate</c> value lands.</summary>
    internal static bool ReturnsApproximation(BoundIntrinsicCall call, ArithmeticMode mode) =>
        !ArithmeticModes.IsDecimalEngine(mode) && IntakeOf(call, LaneContext.Argument(mode)).Lane is NumericLane.Approximation;

    /// <summary>⛔ IS THE FUNCTION'S VALUE A BINARY64 IN THIS CONTEXT (kb/Work PB5893 review R3-1, the coordinator's ruling)? The ONE decider of
    /// the call's lane family: <c>IntrinsicRenderer.RenderNum</c> takes the float lane exactly when this says so, and <see cref="NumericLanes.LaneOf"/>
    /// reads the same prediction, so the two cannot disagree. DOC-A.1-92b is stated here: a binary64 argument at a numeric position makes
    /// the function binary64, also when another argument is on the SDIDI only because a floating-point receiver's argument keeps
    /// significance (<c>FUNCTION SUM (FG, A / 3)</c> under a COMP-2 resultant is the binary64 sum, 8.5 times 3 / 3, as on main).</summary>
    internal static bool IsBinary64(BoundIntrinsicCall call, LaneContext ctx) => !ctx.DecimalEngine && IntakeOf(call, ctx).IsBinary64;

    /// <summary>⛔ HOW A VALUE IS DELIVERED TO A BINARY64 OR BINARY32 RECEIVER (kb/Work PB5893 review R4-1, the coordinator's ruling): a value on
    /// the 34-digit SDIDI lane that is an approximation (a quotient that kept significance or an SDIDI quotient that may not terminate went
    /// into it: <see cref="IntakeCarrier.Approximation"/>) is ALREADY an approximation, so it converts to binary64 by
    /// round-to-nearest-even, as every binary64 operation's result does, and the receiver takes that binary64 by its mode (exactly, into a
    /// binary64 item). Truncating it compounded the error: <c>FUNCTION SUM (A / 3, A / 3, A / 3)</c> stored 6.999999999999999 where the
    /// exact value and main store 7. Every other value keeps the receiver's mode on every digit: an exact fixed-family value
    /// (<c>COMPUTE F2 = R</c>, kb/Work PB4730) and an SDIDI value that IS exact (a floating-point literal, NUMVAL's parse, whose truncation
    /// landing kb/Work PB1196 and PB3839 determine). Native arithmetic only (a decimal engine's SDIDI is the arithmetic's own intermediate,
    /// the standard-decimal intermediate data item of §2023:8.8.1.5.2, which the receiver's ROUNDED mode rounds). <c>NumericRenderer.Render</c> asks it of a statement's final transfer, in the context it renders in.</summary>
    internal static bool DeliversByNearest(BoundExpr value, LaneContext ctx) =>
        !ctx.DecimalEngine && NumericLanes.LaneOf(value, ctx).Intake is { Lane: NumericLane.Sdidi, Approximation: true };

    /// <summary>The function-level answer the lane walk recorded for <paramref name="call"/> in this context (<see cref="NodeLane.Intake"/>
    /// of the call node, computed once by <see cref="Of(BoundIntrinsicCall, LaneContext)"/>).</summary>
    private static IntakeCarrier IntakeOf(BoundIntrinsicCall call, LaneContext ctx) => NumericLanes.LaneOf(call, ctx).Intake;

    /// <summary>⛔ THE CARRIER THE NATIVE RENDERER RETURNS A NUMERIC FUNCTION'S VALUE ON, as far as the kind is concerned, with its arguments
    /// read in the context the renderer gives them (<see cref="LaneContext.ArgumentContext"/>, kb/Work PB5893 reviews R2-1, R3-1) through the
    /// one lane walk (<see cref="NumericLanes.LaneOf(BoundOperand, LaneContext)"/>). The walk's call arm asks it and records the answer on
    /// the node's lane (kb/Work PB6308); every other reader asks the walk.</summary>
    internal static IntakeCarrier Of(BoundIntrinsicCall call, LaneContext ctx)
    {
        var sig = call.CarrierFacts;
        // Each argument as the renderer's argument context holds it: under a floating-point receiver a quotient that may not terminate,
        // at a numeric position, is the SDIDI's final quotient (a carrier marked Significance).
        var read = call.Args.Select((a, i) =>
            AtPosition(sig, i, NumericLanes.LaneOf(a, ctx.ArgumentContext(sig.IsIntegerPosition(i))).Intake)).ToList();
        var lane = Of(call, [.. read.Select(a => a.Significance ? IntakeCarrier.Exact(false) : a)]);
        // DOC-A.1-92b first: a binary64 argument decides, whatever an argument that keeps significance holds.
        if (NumericLanes.IsBinary64(lane)) return new IntakeCarrier(lane);
        // A wide-form call whose work passes the wide form's digits is declined by RenderWide and takes its SDIDI body (kb/Work PB6749).
        if (lane == NumericLane.Scaled && HasNativeSdidiBody(call) && DeclinesWide(call, ctx)) lane = OnSdidiBody(sig.Name);
        // Else an argument on the SDIDI takes a function with an SDIDI body there (RenderNum's `AnyDecRaw` arm), as any SDIDI argument does,
        // and the value is an approximation when an argument that kept significance went into it.
        bool significance = read.Any(a => a.Significance);
        if (significance && HasNativeSdidiBody(call) && lane == NumericLane.Scaled) lane = OnSdidiBody(sig.Name);
        bool approximation = read.Any(a => a.Approximation) && lane == NumericLane.Sdidi;
        return lane == NumericLane.Scaled ? IntakeCarrier.Exact(IsInteger(call))
            : new IntakeCarrier(lane, Significance: significance && lane == NumericLane.Sdidi, Approximation: approximation);
    }

    /// <summary>⛔ DOES <c>IntrinsicRenderer.RenderWide</c> DECLINE THIS CALL FOR ITS WIDTH (kb/Work PB6749)? Its conditions, read off the
    /// arguments' lanes: no decimal engine, a computed argument, a function with a wide row, every argument on a known Int128 or wide lane
    /// and at least one wide (an SDIDI, binary64 or run-time-scaled argument is not the wide arm's), and the work
    /// (<see cref="IntrinsicCarrierRules.WideWork"/>, the bound the renderer takes the call on) past the wide form's
    /// <see cref="CobolWide.MaxDigits"/>. Such a call takes its SDIDI body, and the renderer asserts this answers true where it declines.</summary>
    internal static bool DeclinesWide(BoundIntrinsicCall call, LaneContext ctx)
    {
        var sig = call.CarrierFacts;
        if (ctx.DecimalEngine || call.ComparesStrings || !call.Args.Any(a => a is BoundComputedOperand)
            || !IntrinsicCarrierRules.WideWorkRules.ContainsKey(sig.Name)) return false;
        var args = new List<IntrinsicCarrierRules.WideArgument>(call.Args.Count);
        bool anyWide = false;
        for (int i = 0; i < call.Args.Count; i++)
        {
            var lane = NumericLanes.LaneOf(call.Args[i], ctx.ArgumentContext(sig.IsIntegerPosition(i)));
            if (!lane.Known || lane.Single is not (NumericLane.Scaled or NumericLane.Wide)) return false;
            // A fractional argument at a type-6 (integer) position enters at scale 0 as RawWideArg takes it: a wide one with the digits left of
            // the point, an Int128 one with no stated bound.
            var (scale, digits) = !sig.IsIntegerPosition(i) || lane.Scale == 0 ? (lane.Scale, lane.Digits)
                : lane.Single == NumericLane.Wide ? (0, lane.Scale > 0 ? Math.Max(1, lane.Digits - lane.Scale) : lane.Digits - lane.Scale)
                : (0, 0);
            anyWide |= lane.Single == NumericLane.Wide;
            args.Add(new(scale, NumericLanes.DigitBound(new ExactFacts(lane.Single, scale, digits, lane.Precision)),
                call.Args[i] is BoundFieldOperand { Place: TableAllPlace }));
        }
        return anyWide && IntrinsicCarrierRules.WideWork(sig.Name, args) > CobolWide.MaxDigits;
    }

    /// <summary>The carrier of a call over arguments already read (<paramref name="args"/>; an argument that keeps significance read as
    /// the exact value it is beside a binary64 one): <see cref="NumericLane.Scaled"/> (an exact value), <see cref="NumericLane.Sdidi"/>,
    /// <see cref="NumericLane.Binary64"/> (derived from a float item's content) or <see cref="NumericLane.Approximation"/>.</summary>
    private static NumericLane Of(BoundIntrinsicCall call, IReadOnlyList<IntakeCarrier> args)
    {
        var sig = call.CarrierFacts;
        // NUMVAL / NUMVAL-C / NUMVAL-F return the SDIDI in EVERY mode — RenderNum's first arm, ahead of the mode dispatch and of
        // whatever their arguments are (the value is the exact parse of the argument: by definition for NUMVAL and NUMVAL-C, by the PB3839 determination for NUMVAL-F).
        if (IntrinsicCarrierRules.ReturnsExactParse(sig.Name)) return NumericLane.Sdidi;
        // A function of a non-numeric result (reachable in a numeric context only under --permissive) is an exact value
        // (RenderNum's alphanumeric-decode arm). ⛔ AN INTEGER FUNCTION IS NOT EXEMPT (kb/Work PB3268, review R3-1):
        // RenderNum has no integer early-out, so INTEGER(1.5E0) computes FloorDec on the SDIDI, a SUM over wide integer
        // items takes the PB621 arm onto the SDIDI, and INTEGER of a COMP-2 item takes FloorReal. §2023:15.2 GR5 fixes the
        // value's TYPE ("an integer function has an operational sign and no digits to the right of the decimal point"),
        // never its carrier. The exemption that stood here predicted an exact value for a nested call the renderer hands
        // its caller on the SDIDI, so ANNUITY(INTEGER(1.5E0) 3) got a COMP-2 intermediate that rounded AnnuityDec's value
        // in a multi-receiver MOVE (§2023:15.4.1: "the returned value is the same for all instances of a given function").
        if (call.ResultCategory is not PicCategory.Numeric) return NumericLane.Scaled;
        bool anySdidi = args.Any(a => a.Lane == NumericLane.Sdidi);
        bool anyBinary64 = args.Any(a => a.IsBinary64);
        bool allBinary64 = args.Count > 0 && args.All(a => a.IsBinary64);
        bool sdidiBody = HasNativeSdidiBody(call);
        // The SDIDI lane precedes the float lane: an SDIDI-carried argument (a floating-point literal, ...) is computed
        // on the SDIDI by a function that has a body for it (RenderNum's `AnyDecRaw(ic) && RenderDec(ic)` arm).
        if (anySdidi && sdidiBody) return OnSdidiBody(sig.Name);
        // A cross-aligning arm (SUM / RANGE / MEDIAN / MIDRANGE) whose aligned arguments may leave the Int128 carrier
        // takes the SDIDI (RenderNum's PB621 arm) — ahead of the float lane, whatever the arithmetic around it.
        if (IntrinsicCarrierRules.CrossAligningFunctions.Contains(sig.Name)
            && IntrinsicCarrierRules.AlignmentMayLeaveCarrier(sig.Name, args.Select(a => a.Aligned).ToList()))
            return OnSdidiBody(sig.Name);
        // MEAN is the SDIDI quotient of its equivalent expression for every list with no binary64 operand (RenderNum's
        // PB3860 arm); a list with one keeps the float lane below, as there.
        if (IntrinsicCarrierRules.ReturnsSdidiQuotient(sig.Name) && !anyBinary64) return OnSdidiBody(sig.Name);
        // A mixed selection list rides the SDIDI too (RenderNum's selection arm).
        if (IntrinsicCarrierRules.SelectionFunctions.Contains(sig.Name) && sdidiBody
            && IntrinsicCarrierRules.SelectionNeedsExactLane(anyBinary64, allBinary64,
                args.Any(a => a.Lane == NumericLane.Binary64), args.Any(a => a.Lane == NumericLane.Approximation),
                IntrinsicCarrierRules.ReturnsMeanOfMiddlePair(sig.Name, call.Args)))
            return OnSdidiBody(sig.Name);
        if (sig.Float) return NumericLane.Approximation;
        // RenderNum's last dispatch: a binary64 argument at a numeric position moves the whole call onto the float lane. The value
        // is an engine APPROXIMATION only when none of those arguments is a float ITEM's content (kb/Work PB4622, the one
        // predicate RenderNum asks too): ABS / MAX / FRACTION-PART / SUM ... over a float item return a value derived from the
        // item's exact binary64, which lands as the item does.
        if (anyBinary64 && sig.ArgumentRunAllNumeric)
            return IntrinsicCarrierRules.Binary64ResultIsApproximation(false, args.Any(a => a.Lane == NumericLane.Binary64))
                ? NumericLane.Approximation
                : NumericLane.Binary64;
        return NumericLane.Scaled;
    }

    /// <summary>The carrier of the value an SDIDI body returns (<c>RenderDec</c>'s arm for the function), as its consumer receives it: the
    /// SDIDI (also for <see cref="IntrinsicCarrierRules.NativeSdidiBodiesWithWholeResult"/>, which lower to it), or an exact scale-0 value for
    /// <see cref="IntrinsicCarrierRules.NativeSdidiBodiesWithExactResult"/>.</summary>
    private static NumericLane OnSdidiBody(string function) =>
        IntrinsicCarrierRules.NativeSdidiBodiesWithExactResult.Contains(function) ? NumericLane.Scaled : NumericLane.Sdidi;

    /// <summary>Does <c>IntrinsicRenderer.RenderDec</c> have a native SDIDI body for this call? Its function's, unless the call compares
    /// its arguments as strings (<see cref="BoundIntrinsicCall.ComparesStrings"/>), which has no numeric body at all.</summary>
    private static bool HasNativeSdidiBody(BoundIntrinsicCall call) =>
        !call.ComparesStrings && IntrinsicCarrierRules.NativeSdidiBodies.Contains(call.CarrierFacts.Name);

    /// <summary>The argument as the renderer's intake (<c>IntrinsicRenderer.RawArg</c>) hands it to the lane predicates: at a
    /// §2023:15.3 type-6 (integer) position a binary64 or fractional fixed-point operand is already its INTEGER on the exact
    /// carrier, so it moves no call onto the float lane; an SDIDI operand stays on the SDIDI (as its integer).</summary>
    private static IntakeCarrier AtPosition(IntrinsicCarrierFacts facts, int position, IntakeCarrier argument) =>
        argument.Lane != NumericLane.Sdidi && !(argument.Lane == NumericLane.Scaled && argument.Integral)
            && facts.IsIntegerPosition(position)
            ? IntakeCarrier.Exact(true)
            : argument;

    /// <summary>The call's RESOLVED type is Integer — the type the binder gave it (<see cref="BoundIntrinsicCall.ResultType"/>).</summary>
    private static bool IsInteger(BoundIntrinsicCall call) => call.CarrierFacts.IntegerResult;
}
