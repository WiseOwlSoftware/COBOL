// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>
/// ⛔ <b>THE INTRINSIC CARRIER RULES TWO LAYERS ASK</b>: which carrier a numeric function's
/// value is computed on is decided by <see cref="FunctionCarrierLaw"/>, which <c>IntrinsicRenderer.RenderNum</c> (compiler.codegen) and the
/// bind-time lane walk (<see cref="FunctionValueLane"/>, which describes the §2023:14.9.25.4 GR1 intermediate result item) both ask.
/// The facts it reads are pure functions of a function's identity and of operand digit bounds, so they live in the
/// layer both may reach (DESIGN-architecture-review.md §8.1: compiler.codegen reaches compiler.bound, compiler.binding
/// reaches compiler.bound, and neither reaches the other) — written once, never restated by either side.
/// <para>Which facts a function has is its <see cref="NumericProfile"/> row, one per <see cref="IntrinsicFunction"/>; the rules here take the
/// <see cref="ValueShape"/> of that row. The runtime body a back end calls is the back end's (DESIGN-backend-abstraction.md §1.2 bullet 2): a
/// second one asks these rules of the same function and spells its own call.</para>
/// </summary>
internal static class IntrinsicCarrierRules
{
    /// <summary>One argument of a call on the exact WIDE form, as the work bound reads it: its scale, its digit bound
    /// (<see cref="NumericLanes.DigitBound"/>) and whether it is a <c>table(ALL)</c> argument (an unknown count of elements).</summary>
    internal readonly record struct WideArgument(int Scale, int Digits, bool TableAll);

    /// <summary>⛔ THE DIGITS A WIDE-FORM CALL'S WORK NEEDS, THE ONE BOUND <c>IntrinsicRenderer.RenderWide</c> TAKES THE CALL ON. Each argument is aligned up to the common scale (its digits plus the scale gap); the rule adds what the function adds. A call
    /// whose work passes <see cref="CobolWide.MaxDigits"/> is formed on the run-time-scaled exact form instead: the bound chooses between the
    /// two exact forms, as <see cref="NumericLanes.Product"/>'s does for a product, and never the
    /// family of the carrier (<see cref="OnWide"/>, <see cref="OnPastWide"/>).</summary>
    internal static int WideWork(ValueShape shape, IReadOnlyList<WideArgument> args)
    {
        int scale = args.Max(a => a.Scale);
        int widest = args.Max(a => a.Digits + (scale - a.Scale));
        int one = args[0].Scale;
        int integral = widest + Math.Max(0, -one);
#pragma warning disable CS8524 // every member is named
        return shape switch
        {
            // The value is no wider than the widest aligned argument.
            ValueShape.Magnitude or ValueShape.Sign or ValueShape.Fraction or ValueShape.Modulus or ValueShape.Remainder or ValueShape.Selection
                or ValueShape.Ordinal => widest,
            // The digits left of the point, with a negative scale's zeros multiplied in.
            ValueShape.Truncation => integral,
            // The digits left of the point, plus the one digit a floor of a NEGATIVE fraction carries (-9.5 is -10); a value with no fraction digits (a
            // scale of 0 or below) is its own floor and carries none.
            ValueShape.Floor => one > 0 ? Math.Max(1, widest - one + 1) : integral,
            ValueShape.Difference => widest + 1,
            // The exact halving takes one place further.
            ValueShape.Middle or ValueShape.Midrange => widest + 2,
            // A digit per tenfold argument count, and nine more for a table(ALL) argument.
            ValueShape.Sum or ValueShape.Mean => args.Max(a => a.Digits + (scale - a.Scale) + (a.TableAll ? 9 : 0))
                + args.Count.ToString(System.Globalization.CultureInfo.InvariantCulture).Length,
            ValueShape.Parse or ValueShape.Other => throw new UnreachableException($"a function of the shape {shape} has no body on the wide form"),
        };
#pragma warning restore CS8524
    }

    /// <summary>⛔ CAN THE VALUE OF A CALL OVER <see cref="Int128"/>-LANE ARGUMENTS PASS THAT CARRIER, BY THEIR DIGIT BOUNDS? The functions whose value is
    /// wider than its arguments: SUM, RANGE, MEDIAN and MIDRANGE add or subtract them, INTEGER and INTEGER-PART multiply in the zeros of a negative
    /// scale, and ABS negates (the carrier holds -2^127 and not 2^127). Such a call is evaluated on the wide form, as a sum whose bound does not prove
    /// the lane is (<see cref="NumericLanes.Additive"/>); every other function's value is one its argument's carrier holds.</summary>
    internal static bool ValueMayPassTheLane(ValueShape shape, IReadOnlyList<WideArgument> args)
    {
#pragma warning disable CS8524 // every member is named
        bool grows = shape switch
        {
            ValueShape.Magnitude or ValueShape.Sum or ValueShape.Difference or ValueShape.Middle or ValueShape.Midrange => true,
            ValueShape.Floor or ValueShape.Truncation => args[0].Scale < 0,
            ValueShape.Sign or ValueShape.Fraction or ValueShape.Modulus or ValueShape.Remainder or ValueShape.Selection or ValueShape.Ordinal
                or ValueShape.Mean or ValueShape.Parse or ValueShape.Other => false,
        };
#pragma warning restore CS8524
        return grows && WideWork(shape, args) > PicInfo.ScaledCarrierDigits;
    }

    /// <summary>Is a standard intermediate data item that is an argument of <paramref name="function"/> rounded to 31 digits under
    /// ARITHMETIC IS STANDARD at <paramref name="editionYear"/> (§2002:8.8.1.3.1.3 situation 2; <see cref="StandardArgument"/>)? A function that
    /// returns no number has no equivalent arithmetic expression. Asked by <c>IntrinsicRenderer</c>'s argument intake.</summary>
    internal static bool RoundsStandardArgument(IntrinsicFunction function, int editionYear) =>
#pragma warning disable CS8524 // every member is named
        (NumericProfiles.Of(function)?.StandardArgument ?? StandardArgument.Rounded) switch
        {
            StandardArgument.Rounded => true,
            StandardArgument.KeepsAllDigits => false,
            StandardArgument.ByEdition => DialectBehaviors.IsActive(DialectBehavior.IntegerArgumentRoundedUnderStandardArithmetic, editionYear),
        };
#pragma warning restore CS8524

    /// <summary>
    /// ⛔ IS A FUNCTION'S BINARY64 RETURNED VALUE AN ENGINE APPROXIMATION, OR A FLOAT ITEM'S CONTENT? Asked
    /// by <see cref="FunctionCarrierLaw"/>, whose answer (<see cref="OnBinary64.Approximation"/>) the binder and the renderer both read. It is an APPROXIMATION exactly when the function is in the §2023:15.4.1 floating-math family
    /// (<paramref name="floatFamily"/>: SIN, SQRT, EXP, LOG, ...: no finite decimal spells its value, the implementor's
    /// approximation is the whole of §2023:15.4.1's native latitude), or when no binary64 argument is a float ITEM's content
    /// (<paramref name="anyFloatItemArgument"/>: every binary64 argument is itself an approximation, so the value of a
    /// value-preserving function of it is one too: ABS (FUNCTION EXP10 (-6)) stays 0.000001). Otherwise the value is
    /// derived from a float ITEM's exact binary64 by the function's own definition: MAX, MIN and an odd MEDIAN return "the
    /// content of the argument" (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.61.1), INTEGER the greatest integer not above it (§2023:15.44.4
    /// 1)), and ABS, INTEGER-PART, FRACTION-PART, SIGN, REM, SUM, MEAN, RANGE and MIDRANGE have an equivalent arithmetic
    /// expression (§2023:15.4.1) that a float item's binary64 evaluates exactly or as the written-out expression itself does
    /// (D16). It lands by its exact binary value, as <c>COMPUTE R = F</c> and <c>MOVE F</c> land the item.
    /// </summary>
    internal static bool Binary64ResultIsApproximation(bool floatFamily, bool anyFloatItemArgument) =>
        floatFamily || !anyFloatItemArgument;

    /// <summary>
    /// ⛔ DOES A SELECTION LIST (<see cref="ValueShapes.Selects"/>: MAX, MIN, ORD-MAX, ORD-MIN, an odd MEDIAN) NEED THE EXACT LANE TO DELIVER THE SELECTED ARGUMENT FROM ITS OWN
    /// CARRIER? Asked by <see cref="FunctionCarrierLaw"/>.
    /// §2023:15.59.4 RV1, §2023:15.63.4 RV1 and §2023:15.61.1 return "the content of the argument" selected, so the value is the selected argument's own:
    /// <list type="bullet">
    ///   <item>a list that mixes a binary64 with a fixed-point item (<paramref name="allBinary64"/> false), as a mixed list requires;</item>
    ///   <item>a list whose binary64 arguments are of TWO KINDS (<paramref name="anyFloatItem"/> and <paramref name="anyApproximation"/>):
    ///         a float ITEM's content lands by its exact binary value, an engine's APPROXIMATION by its shortest decimal (D16), and
    ///         which argument is selected is a run-time fact, so the double the float lane would return cannot say which landing it is
    ///         owed (<c>MAX (ZF FUNCTION EXP10 (-6))</c> into <c>PIC 9V9(6)</c> stored 0.000000, the exact binary expansion of the
    ///         approximation, where its decimal is 0.000001). On the exact lane each argument enters as its own kind
    ///         (<c>CobolExact.FromBinary64</c>, <c>CobolExact.FromApproximation</c>) and the selected one lands as that kind.</item>
    /// </list>
    /// A list of one kind of binary64 stays on the float lane: its content IS the double. So does an even-count MEDIAN of two kinds
    /// (<paramref name="meanOfMiddlePair"/>): the mean of the two middle values is a NEW value, evaluated as its
    /// equivalent expression is (§2023:15.4.1) in binary64 beside a float item, where the exact lane landed it one binary64 low. A MIXED
    /// even list keeps the exact lane because WHICH values are the middle pair is a run-time fact: its body
    /// (<c>StatisticalFunctions.MedianExact</c>) forms the binary64 mean when a MIDDLE value is binary64 and the
    /// exact mean when both are fixed-point (a binary64 elsewhere in the list is not an operand of the mean).
    /// </summary>
    internal static bool SelectionNeedsExactLane(bool anyBinary64, bool allBinary64, bool anyFloatItem, bool anyApproximation,
        bool meanOfMiddlePair) =>
        anyBinary64 && (!allBinary64 || (!meanOfMiddlePair && anyFloatItem && anyApproximation));

    /// <summary>Is the value of the call of <paramref name="function"/> over <paramref name="arguments"/> the arithmetic MEAN of the two middle arguments and not a selected argument
    ///? True for MEDIAN over an even count of arguments (§2023:15.61.4 RV2). A table(ALL) argument stands for as many
    /// arguments as its ranges hold (<see cref="TableAllPlace.StaticCount"/>, the product of a fixed OCCURS's counts), so a list of
    /// fixed tables has a bind-time count and a bind-time parity. A table(ALL) over an OCCURS DEPENDING or dynamic-capacity range has a
    /// RUN-TIME count (<see cref="CountIsRunTime"/>): the parity is not a bind-time fact, so this answers false and the list is
    /// not routed to the float lane here; the exact lane decides the parity at run time (<c>StatisticalFunctions.MedianExact</c>). A mean is a NEW value that no argument's own kind describes, so the kind-preserving exact lane of
    /// <see cref="SelectionNeedsExactLane"/> has nothing to preserve for it.</summary>
    internal static bool ReturnsMeanOfMiddlePair(IntrinsicFunction function, IReadOnlyList<BoundOperand> arguments)
    {
        if (NumericProfiles.Of(function)?.Shape is not ValueShape.Middle || CountIsRunTime(arguments)) return false;
        long count = 0;
        foreach (var a in arguments)
            count += a is BoundFieldOperand { Place: TableAllPlace all } ? all.StaticCount!.Value : 1;
        return count % 2 == 0;
    }

    /// <summary>Is the count of a list's arguments a RUN-TIME fact? It is when an argument is a table(ALL) with no
    /// bind-time element count (<see cref="TableAllPlace.StaticCount"/> null: an OCCURS DEPENDING or dynamic-capacity range), whose
    /// number of elements is "as if each table element associated with that subscript position were specified" (§2023:15.3 AR14) at the
    /// time of the call. Whether a MEDIAN is then a selection (§2023:15.61.4 RV1) or the mean of the middle pair (§2023:15.61.4 RV2) is decided
    /// at run time, by the body, and not by the lane the binder or renderer picks.</summary>
    private static bool CountIsRunTime(IReadOnlyList<BoundOperand> arguments) =>
        arguments.Any(a => a is BoundFieldOperand { Place: TableAllPlace { StaticCount: null } });

    /// <summary>An exact scaled operand: its unscaled digits (<c>NumX.Digits</c>, 0 when it has no bound of its own: an
    /// intrinsic's value, a windowed or image-decoded read), its scale and whether it is a table(ALL) argument, which stands for an
    /// unknown number of elements. <paramref name="RunTimeScaled"/> marks a whole-value operand (<c>NumX.Exact</c>: a nested call's
    /// exact value) whose scale only the run time knows, so the alignment is taken to shift it.</summary>
    internal readonly record struct AlignedOperand(int Digits, int Scale, bool TableAll, bool RunTimeScaled = false)
    {
        /// <summary>Is the operand's digit bound unknown (<c>NumX.Digits</c> 0)? It is then bounded by its 16-byte carrier's
        /// <see cref="PicInfo.CarrierDigitBound"/> digits, as <see cref="NumericLanes.DigitBound"/> bounds it.</summary>
        internal bool Unbounded => Digits == 0;
    }

    /// <summary>⛔ MAY AN ARGUMENT OF A SELECTION (<see cref="ValueShapes.Selects"/>, ORD-MAX and ORD-MIN included, whose value stands at no scale of the list) BE PAST THE <see cref="Int128"/> CARRIER BY ITS OWN DESCRIPTION, a
    /// 16-byte item of 39 digits? The value selected is that argument's content (§2023:15.59.4 RV1), so the selection is made on the exact
    /// values. Asked by <see cref="FunctionCarrierLaw"/>, as <see cref="AlignmentMayLeaveCarrier"/> is.</summary>
    internal static bool SelectionMayLeaveCarrier(IReadOnlyList<AlignedOperand?> operands) =>
        operands.Any(x => x is { Digits: > PicInfo.ScaledCarrierDigits });

    /// <summary>Can aligning the arguments of a call whose value stands at their common scale
    /// (<see cref="CarrierColumns.WholeAligned"/>: a function that cross-aligns them, and MAX and MIN, which deliver the ONE
    /// selected at that scale) to that scale — and accumulating the aligned values —
    /// leave the <see cref="Int128"/> carrier? True only when EVERY argument is an exact scaled operand
    /// (<paramref name="operands"/>: <c>null</c> for an SDIDI or binary64 operand, which takes another lane and for which nothing is
    /// provable) and either one argument's aligned bound alone, or the sum of the magnitudes the function adds, each bounded by its
    /// aligned digits, exceeds <see cref="Int128.MaxValue"/>; or when one argument is past the carrier by its own description
    /// (<see cref="SelectionMayLeaveCarrier"/>); or when an argument has no bound of its own
    /// (<see cref="AlignedOperand.Unbounded"/>) and the alignment shifts any argument. Asked by <see cref="FunctionCarrierLaw"/>
    /// of the facts its caller has: the rendered operands' or the bound tree's.</summary>
    /// <remarks>
    /// <para>Which magnitudes are added is a property of the FUNCTION: SUM adds every argument (a table(ALL)
    /// argument, whose run-time count is unknown, is charged 9 more digits); RANGE subtracts two; MEDIAN and
    /// MIDRANGE add two and halve through ×10; MOD forms argument-2 × FUNCTION INTEGER (argument-1 / argument-2), which reaches
    /// the sum of the two magnitudes; REM, MAX and MIN add nothing, so they leave the carrier only by the alignment itself: a
    /// list whose arguments all have one scale is not shifted, and each argument is already in the carrier, unless it is a
    /// 16-byte binary item (39 digits), whose unsigned values reach 2^128 - 1.</para>
    /// <para>The aligned value's own digits are an UPPER bound by construction: an argument's unscaled digits plus
    /// the scale gap it is shifted by.</para></remarks>
    internal static bool AlignmentMayLeaveCarrier(ValueShape shape, IReadOnlyList<AlignedOperand?> operands)
    {
        if (operands.Count == 0 || operands.Any(x => x is null)) return false;
        var xs = operands.Select(x => x!.Value).ToList();
        int s = xs.Max(x => x.Scale);
        // An unsigned 16-byte argument is past the carrier at its own scale, whatever stands beside it: MOD (U, FUNCTION INTEGER (D)) with
        // U = 2 ** 128 - 1 is a value below D, as MOD (U, 7) is.
        if (SelectionMayLeaveCarrier(operands)) return true;
        // ⛔ AN ARGUMENT OF UNKNOWN BOUND LEAVES THE CARRIER WHEN THE ALIGNMENT SHIFTS ANY ARGUMENT (the function arm of
        // NumericRenderer.CombineAdditive). Such an argument (FUNCTION INTEGER (D), a windowed read) is bounded by its
        // 16-byte carrier's PicInfo.CarrierDigitBound = 39 digits, past the Int128's 38 whatever the shift is, and the native arm's
        // alignment ended the run unit (EC-SIZE-OVERFLOW) for a value its receiver holds: SUM (FUNCTION INTEGER (D) F) of
        // 1000000000000000001 and 1.01. With NO shift the alignment is the identity and only the sum can leave the carrier, the
        // documented size error (DOC-A.1-179 (1)); the native arm keeps that list, as it did.
        // Such a list is NOT taken by the SDIDI's 34-digit image (which would round a 36-digit sum the Int128 lane held whole): the renderer evaluates it on the exact family's whole value (StatisticalFunctions.SumWhole and siblings). The rule is the
        // exact additive's own (NumericLanes.AlignmentLeavesLane); a run-time-scaled operand is taken to shift.
        if (xs.Any(x => x.Unbounded))
            return NumericLanes.AlignmentLeavesLane(xs.Any(x => x.Scale != s || x.RunTimeScaled),
                xs.Max(x => NumericLanes.DigitBound(new ExactFacts(NumericLane.Scaled, x.Scale, x.Digits, null)) + (s - x.Scale)));
        bool addsNothing = shape is ValueShape.Remainder or ValueShape.Selection;
        if (addsNothing && xs.All(x => x.Scale == s && !x.RunTimeScaled && x.Digits <= PicInfo.ScaledCarrierDigits)) return false;
        // ⛔ THE BOUND IS ON THE VALUE, NOT ON THE WIDEST ARGUMENT PLUS A DIGIT COUNT. Argument i, aligned to the common
        // scale, is below 10^D_i (D_i its unscaled digits plus the scale gap — a table(ALL) argument stands for an
        // unknown number of elements, so it is charged nine more digits); the function's value is bounded by the sum of
        // the magnitudes it adds: every argument for SUM, the two largest for RANGE, and those two times ten
        // for MEDIAN and MIDRANGE (added, then halved through ×10). `9(29)` beside `V9(9)` is 38 + 9 digits of two
        // values whose sum is 1.0000000010e38 — the Int128 carrier holds it, and the old "widest + digits of n"
        // allowance sent it to the SDIDI, which keeps 34 digits.
        var bounds = xs.Select(x => Pow10Bound(x.Digits + (s - x.Scale) + (x.TableAll && !addsNothing ? 9 : 0))).ToList();
        // ⛔ AN ARGUMENT WHOSE ALIGNED BOUND IS PAST UInt128 MAY LEAVE THE CARRIER BY ITSELF, whatever the function adds: the
        // native arm aligns EVERY argument (AlignedArgs), so that one alignment already escapes. It is answered here, before
        // the largest terms are chosen, because an unbounded term is NOT the largest to an ordering: OrderByDescending puts
        // null LAST, so RANGE(BIG FR TH) with BIG a 31-digit item and FR scale 18 would take the two BOUNDED terms, prove a fit
        // and keep the native arm, which raises EC-SIZE-OVERFLOW for a value its receiver holds (a witness whose legs
        // each have two such arguments would not show it).
        if (bounds.Any(t => t is null)) return true;
        var terms = bounds.Select(t => t!.Value).OrderByDescending(t => t).ToList();
#pragma warning disable CS8524 // every member is named
        UInt128? bound = shape switch
        {
            ValueShape.Sum or ValueShape.Modulus => SumOf(terms),
            ValueShape.Difference => SumOf(terms.Take(2)),
            ValueShape.Remainder or ValueShape.Selection => terms[0],
            ValueShape.Middle or ValueShape.Midrange => SumOf(terms.Take(2)) is { } two && two <= UInt128.MaxValue / 10 ? two * 10 : null,
            ValueShape.Magnitude or ValueShape.Sign or ValueShape.Floor or ValueShape.Truncation or ValueShape.Fraction or ValueShape.Ordinal
                or ValueShape.Mean or ValueShape.Parse or ValueShape.Other => throw new UnreachableException(
                $"AlignmentMayLeaveCarrier was asked of a function of the shape {shape}, whose value does not stand at its arguments' common scale"),
        };
#pragma warning restore CS8524
        return bound is not { } b || b > (UInt128)Int128.MaxValue;

        // 10^digits − 1 — the largest magnitude of `digits` digits; null once it is past UInt128 (never fits).
        static UInt128? Pow10Bound(int digits)
        {
            if (digits is < 0 or > 38) return null;
            UInt128 p = 1;
            for (int i = 0; i < digits; i++) p *= 10;
            return p - 1;
        }
        // The sum of the terms; null once it is past UInt128 (never fits).
        static UInt128? SumOf(IEnumerable<UInt128> terms)
        {
            UInt128 total = 0;
            foreach (var v in terms)
            {
                if (total > UInt128.MaxValue - v) return null;
                total += v;
            }
            return total;
        }
    }
}
