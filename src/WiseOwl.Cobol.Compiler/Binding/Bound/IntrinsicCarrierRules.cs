// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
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
/// <para>⛔ <b>KEYED ON THE FUNCTION, NEVER ON A BACKEND'S SPELLING OF IT</b> (DESIGN-backend-abstraction.md §1.2 bullet 2). Every key is an <see cref="IntrinsicFunction"/>. The
/// runtime body a backend calls for the function is that backend's spelling of the identity (the lowering names
/// each through a <c>nameof</c>-anchored <c>IntrinsicBody</c> constant in its arms: <c>ModScaled</c>, <c>NumvalCDec</c>; the catalog row names none),
/// so a second backend asks these rules of the same function and spells its own call.</para>
/// </summary>
internal static class IntrinsicCarrierRules
{
    /// <summary>One argument of a call on the exact WIDE form, as the work bound reads it: its scale, its digit bound
    /// (<see cref="NumericLanes.DigitBound"/>) and whether it is a <c>table(ALL)</c> argument (an unknown count of elements).</summary>
    internal readonly record struct WideArgument(int Scale, int Digits, bool TableAll);

    /// <summary>How a function's work on the wide form grows over its widest aligned argument (<see cref="WideWork"/>).</summary>
    internal enum WideWorkRule
    {
        /// <summary>The widest aligned argument's digits: the value is no wider (ABS, SIGN, FRACTION-PART, MOD, REM, MAX, MIN, ORD-MAX, ORD-MIN).</summary>
        Widest,
        /// <summary>INTEGER-PART: the digits left of the point, with a negative scale's zeros multiplied in.</summary>
        Integral,
        /// <summary>INTEGER: the digits left of the point, plus the one digit a floor of a NEGATIVE fraction carries (-9.5 is -10); a value
        /// with no fraction digits (a scale of 0 or below) is its own floor and carries none.</summary>
        Floor,
        /// <summary>RANGE: one digit more for the difference.</summary>
        Difference,
        /// <summary>MEDIAN, MIDRANGE: two digits more for the exact halving one place further.</summary>
        Halved,
        /// <summary>SUM, MEAN: a digit per tenfold argument count, and nine more for a table(ALL) argument.</summary>
        Sum,
    }

    /// <summary>⛔ EVERY FUNCTION WITH A WIDE ROW IN THE BACKEND'S CARRIER-BODY TABLE, AND THE RULE ITS WORK BOUND FOLLOWS;
    /// <c>FunctionCarrierLawTests</c> holds the keys to the rows with a wide body.</summary>
    internal static readonly FrozenDictionary<IntrinsicFunction, WideWorkRule> WideWorkRules = new Dictionary<IntrinsicFunction, WideWorkRule>
    {
        [IntrinsicFunction.Abs] = WideWorkRule.Widest, [IntrinsicFunction.Sign] = WideWorkRule.Widest, [IntrinsicFunction.FractionPart] = WideWorkRule.Widest,
        [IntrinsicFunction.Mod] = WideWorkRule.Widest, [IntrinsicFunction.Rem] = WideWorkRule.Widest, [IntrinsicFunction.Max] = WideWorkRule.Widest, [IntrinsicFunction.Min] = WideWorkRule.Widest,
        [IntrinsicFunction.OrdMax] = WideWorkRule.Widest, [IntrinsicFunction.OrdMin] = WideWorkRule.Widest,
        [IntrinsicFunction.IntegerPart] = WideWorkRule.Integral, [IntrinsicFunction.Integer] = WideWorkRule.Floor, [IntrinsicFunction.Range] = WideWorkRule.Difference,
        [IntrinsicFunction.Median] = WideWorkRule.Halved, [IntrinsicFunction.Midrange] = WideWorkRule.Halved, [IntrinsicFunction.Sum] = WideWorkRule.Sum, [IntrinsicFunction.Mean] = WideWorkRule.Sum,
    }.ToFrozenDictionary();

    /// <summary>⛔ THE DIGITS A WIDE-FORM CALL'S WORK NEEDS, THE ONE BOUND <c>IntrinsicRenderer.RenderWide</c> TAKES THE CALL ON. Each argument is aligned up to the common scale (its digits plus the scale gap); the rule adds what the function adds. A call
    /// whose work passes <see cref="CobolWide.MaxDigits"/> is formed on the run-time-scaled exact form instead: the bound chooses between the
    /// two exact forms, as <see cref="NumericLanes.Product"/>'s does for a product, and never the
    /// family of the carrier (<see cref="OnWide"/>, <see cref="OnPastWide"/>).</summary>
    internal static int WideWork(IntrinsicFunction function, IReadOnlyList<WideArgument> args)
    {
        int scale = args.Max(a => a.Scale);
        int widest = args.Max(a => a.Digits + (scale - a.Scale));
        int one = args[0].Scale;
        int integral = widest + Math.Max(0, -one);
        return WideWorkRules[function] switch
        {
            WideWorkRule.Widest => widest,
            WideWorkRule.Integral => integral,
            WideWorkRule.Floor => one > 0 ? Math.Max(1, widest - one + 1) : integral,
            WideWorkRule.Difference => widest + 1,
            WideWorkRule.Halved => widest + 2,
            WideWorkRule.Sum => args.Max(a => a.Digits + (scale - a.Scale) + (a.TableAll ? 9 : 0))
                + args.Count.ToString(System.Globalization.CultureInfo.InvariantCulture).Length,
            var rule => throw new UnreachableException($"FUNCTION {IntrinsicFunctionNames.NameOf(function)}: no work rule {rule}"),
        };
    }

    /// <summary>⛔ CAN THE VALUE OF A CALL OVER <see cref="Int128"/>-LANE ARGUMENTS PASS THAT CARRIER, BY THEIR DIGIT BOUNDS? The functions whose value is
    /// wider than its arguments: SUM, RANGE, MEDIAN and MIDRANGE add or subtract them, INTEGER and INTEGER-PART multiply in the zeros of a negative
    /// scale, and ABS negates (the carrier holds -2^127 and not 2^127). Such a call is evaluated on the wide form, as a sum whose bound does not prove
    /// the lane is (<see cref="NumericLanes.Additive"/>); every other function's value is one its argument's carrier holds.</summary>
    internal static bool ValueMayPassTheLane(IntrinsicFunction function, IReadOnlyList<WideArgument> args) =>
        function is IntrinsicFunction.Abs or IntrinsicFunction.Integer or IntrinsicFunction.IntegerPart or IntrinsicFunction.Sum or IntrinsicFunction.Range or IntrinsicFunction.Median or IntrinsicFunction.Midrange
        && WideWork(function, args) > PicInfo.ScaledCarrierDigits
        && (function is not (IntrinsicFunction.Integer or IntrinsicFunction.IntegerPart) || args[0].Scale < 0);

    /// <summary>
    /// ⛔ THE FIRST HALF OF THE ALWAYS-SDIDI SET, AND THE ONLY HALF WITH A STRUCTURAL DEFINITION: the functions whose
    /// Int128 arm in <c>IntrinsicRenderer.RenderScaled</c> CROSS-ALIGNS their arguments to one common scale before
    /// evaluating.
    /// </summary>
    /// <remarks>
    /// <para>Under a standard mode §2023:15.4.1 r1 makes each of these equal its equivalent arithmetic expression
    /// (§2023:15.61.4 MEDIAN, §2023:15.62.4 MIDRANGE, §2023:15.64.4 MOD, §2023:15.76.4 RANGE, §2023:15.77.4 REM, §2023:15.88.4 SUM; MEAN, §2023:15.60.4, is
    /// the SDIDI quotient in EVERY mode, so it belongs to <see cref="SdidiQuotientFunctions"/> and not to this set), and each argument converts to the SDIDI INDIVIDUALLY (§2023:8.8.1.5.2 GR1) — so no common scale is
    /// ever formed. The NATIVE arms instead align first, on the Int128 carrier, and alignment MULTIPLIES: a
    /// 31-digit integer beside a scale-18 item needs 49 digits, so <c>NumericRenderer.Align</c>'s per-argument
    /// escape raises EC-SIZE-OVERFLOW where the SDIDI holds the answer exactly. That makes "does this arm
    /// cross-align?" the exact test for "must this arm be on the Dec lane under a standard mode".</para>
    /// <para>⛔ A set built one arm at a time leaves arms unswept (the summing family for MEAN's <c>MEAN(10³⁰, 2.0)</c>, MOD and REM
    /// are the SAME clause and the SAME mechanism), and an unswept arm is a wrong answer.</para>
    /// <para>MAX / MIN / ORD-MAX / ORD-MIN are deliberately ABSENT: <c>IntrinsicRenderer.RawArgPairs</c> aligns each argument
    /// to its OWN scale (an identity rescale), because §2023:15.59.4 / §2023:15.63.4 / §2023:15.71.4 / §2023:15.72.4 return the
    /// CONTENT or the ORDINAL of an argument — pure selection, no cross-argument arithmetic, no common scale to
    /// escape.</para>
    /// </remarks>
    internal static readonly FrozenSet<IntrinsicFunction> CrossAligningFunctions = new[]
    {
        IntrinsicFunction.Mod, IntrinsicFunction.Rem,                                               // §2023:15.64.4 / §2023:15.77.4 — Align(a, s), Align(b, s)
        IntrinsicFunction.Sum, IntrinsicFunction.Range,                                             // §2023:15.88.4 / §2023:15.76.4 — AlignedArgs
        IntrinsicFunction.Median, IntrinsicFunction.Midrange,                                       // §2023:15.61.4 / §2023:15.62.4 — AlignedArgs
    }.ToFrozenSet();

    /// <summary>The functions whose native Int128 value stands at its arguments' COMMON scale, the ones
    /// <see cref="AlignmentMayLeaveCarrier"/> answers for: the <see cref="CrossAligningFunctions"/>, which align every argument, and MAX and
    /// MIN, which compare each argument at its own scale and deliver the ONE selected at the common scale. A 31-digit integer selected
    /// beside an item of 8 fraction digits needs 39 digits there, so its content (§2023:15.59.4 RV1, §2023:15.63.4 RV1) is
    /// delivered at its own scale by the exact lane.</summary>
    internal static bool ValueStandsAtTheCommonScale(IntrinsicFunction function) =>
        CrossAligningFunctions.Contains(function) || function is IntrinsicFunction.Max or IntrinsicFunction.Min;

    /// <summary>
    /// ⛔ THE FUNCTIONS WHOSE STANDARD INTERMEDIATE ARGUMENT KEEPS ALL 32 DIGITS UNDER ARITHMETIC IS STANDARD. Every other
    /// numeric argument that is a standard intermediate data item is "rounded to 31 digits" when it "is the argument of a function and
    /// there is no equivalent arithmetic expression defined for the rules of the function, unless otherwise specified in the rules for
    /// a function or unless situation 1, above, applies" (§2002:8.8.1.3.1.3 situation 2; §2014:8.8.1.3.1.3.1 the same). Asked by
    /// <c>IntrinsicRenderer</c>'s argument intake through <see cref="RoundsStandardArgument"/>.
    /// </summary>
    /// <remarks>
    /// <para>Three kinds of member: a function whose 2002 or 2014 returned-value rules give an equivalent arithmetic expression (its
    /// argument is an operand of that expression, which situation 2 does not reach); SQRT, whose rules say "When standard arithmetic is
    /// specified, argument-1 is not rounded" (§2002:15.68.3 RV1, 2014 the same); and the functions that COMPARE their arguments,
    /// situation 1's exception: "except when the comparison is among the arguments of an intrinsic function, in which case it shall
    /// not be rounded and all 32 digits shall be used" (MAX, MIN, ORD-MAX, ORD-MIN). INTEGER is the one edition edge: 2002 says its
    /// argument "is not rounded" (§2002:15.34.3 RV1) and 2014 does not (<c>DialectBehavior.IntegerArgumentRoundedUnderStandardArithmetic</c>).
    /// <c>StandardArgumentRoundingDriftTests</c> derives the equivalent-expression members from both editions' text, so a function
    /// whose definition gains or loses one cannot leave this set unchanged.</para>
    /// </remarks>
    internal static readonly FrozenSet<IntrinsicFunction> StandardArgumentKeepsAllDigits = new[]
    {
        // An equivalent arithmetic expression in the 2002 or the 2014 returned-value rules.
        IntrinsicFunction.Abs, IntrinsicFunction.Annuity, IntrinsicFunction.CombinedDatetime, IntrinsicFunction.DateToYyyymmdd, IntrinsicFunction.DayToYyyyddd, IntrinsicFunction.E, IntrinsicFunction.Exp, IntrinsicFunction.Exp10, IntrinsicFunction.Factorial,
        IntrinsicFunction.FractionPart, IntrinsicFunction.IntegerPart, IntrinsicFunction.Mean, IntrinsicFunction.Median, IntrinsicFunction.Midrange, IntrinsicFunction.Mod, IntrinsicFunction.Pi, IntrinsicFunction.PresentValue, IntrinsicFunction.Range, IntrinsicFunction.Rem,
        IntrinsicFunction.SecondsFromFormattedTime, IntrinsicFunction.Sign, IntrinsicFunction.StandardDeviation, IntrinsicFunction.Sum, IntrinsicFunction.Variance, IntrinsicFunction.YearToYyyy,
        // "argument-1 is not rounded".
        IntrinsicFunction.Sqrt,
        // A comparison among the arguments.
        IntrinsicFunction.Max, IntrinsicFunction.Min, IntrinsicFunction.OrdMax, IntrinsicFunction.OrdMin,
    }.ToFrozenSet();

    /// <summary>Is a standard intermediate data item that is an argument of <paramref name="function"/> rounded to 31 digits under
    /// ARITHMETIC IS STANDARD at <paramref name="editionYear"/> (§2002:8.8.1.3.1.3 situation 2; <see cref="StandardArgumentKeepsAllDigits"/>)?</summary>
    internal static bool RoundsStandardArgument(IntrinsicFunction function, int editionYear) =>
        function == IntrinsicFunction.Integer
            ? DialectBehaviors.IsActive(DialectBehavior.IntegerArgumentRoundedUnderStandardArithmetic, editionYear)
            : !StandardArgumentKeepsAllDigits.Contains(function);

    /// <summary>
    /// ⛔ THE FUNCTIONS WHOSE RETURNED VALUE IS THE SDIDI QUOTIENT OF THEIR EQUIVALENT ARITHMETIC EXPRESSION IN EVERY ARITHMETIC
    /// MODE, CHANNEL AND RECEIVER (under native arithmetic for an argument list with no binary64 operand). Asked by
    /// <see cref="FunctionCarrierLaw"/>.
    /// </summary>
    /// <remarks>
    /// <para>MEAN's equivalent arithmetic expression ends in a division, <c>((argument-11 + … + argument-1n) / n)</c>
    /// (§2023:15.60.4 RV1), and a quotient is the one operation whose digits are not finite: under a standard mode §2023:15.4.1 r1 makes
    /// the value that expression's SDIDI value, and under native arithmetic §2023:15.4.1 makes it "an implementor-defined
    /// approximation of the value of that expression". The native arm chose that approximation from the RECEIVER - the
    /// quotient was cut at max(receiver scale, sum scale + 1, 6) places and the receiver's own ROUNDED phrase then rounded
    /// the cut - so one reference held two values: <c>MEAN(1E-8 and nineteen zeros)</c> is 5E-10 and
    /// <c>COMPUTE R ROUNDED MODE AWAY-FROM-ZERO</c> into <c>PIC S9V99</c> stored 0.00 where the one rounding of 5E-10 is 0.01.
    /// The implementor's determination (owner's determination: "always be consistent with ourself
    /// barring an explicit requirement differently") is the standard-mode value in every mode, so no receiver can change it.</para>
    /// <para>A function belongs here only when its equivalent expression DIVIDES by a count or a value that makes the quotient
    /// inexact: MEDIAN and MIDRANGE halve, and the halving is exact at the common argument scale plus one
    /// (<see cref="CrossAligningFunctions"/>), so they have no receiver-dependent digit to remove. A binary64 operand keeps the
    /// float lane, whose one value IS the double (<c>FloatLanding</c>).</para>
    /// </remarks>
    internal static readonly FrozenSet<IntrinsicFunction> SdidiQuotientFunctions = new[] { IntrinsicFunction.Mean }.ToFrozenSet();

    /// <summary>Is the value of the function <paramref name="function"/> the SDIDI quotient of its equivalent
    /// arithmetic expression whatever receives it (<see cref="SdidiQuotientFunctions"/>)?</summary>
    internal static bool ReturnsSdidiQuotient(IntrinsicFunction function) => SdidiQuotientFunctions.Contains(function);

    /// <summary>
    /// ⛔ THE FUNCTIONS WHOSE RETURNED VALUE IS THE EXACT PARSE OF THEIR STRING ARGUMENT IN EVERY ARITHMETIC MODE AND IN
    /// EVERY CHANNEL, so no working scale and no receiver shape may touch it. Asked by
    /// <see cref="FunctionCarrierLaw.DecidedByFunction"/>, before the arithmetic mode.
    /// </summary>
    /// <remarks>
    /// <para>⛔ THE SET IS THREE: TWO BY DEFINITION AND ONE BY THE IMPLEMENTOR'S DETERMINATION. NUMVAL §2023:15.67.4 RV1 and
    /// NUMVAL-C §2023:15.68.4 RV1 are specifications "otherwise" in §2023:15.4.1's closing conditional ("implementor-defined unless
    /// otherwise specified in the function definition"): "The returned value is the numeric value represented by
    /// argument-1", with no arithmetic-mode qualification, so the latitude is withdrawn. NUMVAL-F is the opposite
    /// case: §2023:15.69.4 RV2 makes the native and standard-binary value "an approximation of the numeric value represented
    /// by argument-1" and r3 gives standard-decimal arithmetic the value itself, so the approximation is the
    /// implementor's to choose. WiseOwl COBOL chooses the one approximation that is also r3's value, the EXACT parse
    /// (owner's determination: "We should always be consistent with ourself barring an explicit requirement
    /// differently"). Every other approximation made the value depend on the receiver: a binary64 for a DISPLAY, a
    /// working-scale truncation for a fixed-point receiver that then rounded the truncation again.</para>
    /// <para>The sweep that derived the first two members screened clause 15 for a "Returned value rules" clause that
    /// mentions NEITHER an arithmetic mode, NOR "implementor", NOR "approximation", NOR an equivalent arithmetic
    /// expression. Over clause 15 that yields 38 functions, and every one but NUMVAL and NUMVAL-C returns an INTEGER, a
    /// STRING, or a selected argument's own content, shapes no fraction-digit working scale can damage. E (§2023:15.27.3) and
    /// PI (§2023:15.73.3) return, under native arithmetic, "an implementor-defined approximation of the arithmetic expression" and SQRT (§2023:15.84.4) the absolute value of an approximation, all of values with no finite decimal
    /// spelling, which is why they keep the float lane; NUMVAL-F is the one approximating function whose exact value is
    /// a decimal its argument already spells. <c>IntrinsicRenderer.RenderDec</c> renders the SDIDI bodies (the carrier-body
    /// table's), so this predicate only decides WHEN that lane is taken, never what it does.</para>
    /// </remarks>
    internal static bool ReturnsExactParse(IntrinsicFunction function) => ExactParseFunctions.Contains(function);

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
    /// ⛔ DOES A SELECTION LIST (<see cref="SelectionFunctions"/>: MAX, MIN, ORD-MAX, ORD-MIN, an odd MEDIAN) NEED THE EXACT LANE TO DELIVER THE SELECTED ARGUMENT FROM ITS OWN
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
    /// (<c>CobolIntrinsics.MedianExact</c>) forms the binary64 mean when a MIDDLE value is binary64 and the
    /// exact mean when both are fixed-point (a binary64 elsewhere in the list is not an operand of the mean).
    /// </summary>
    internal static bool SelectionNeedsExactLane(bool anyBinary64, bool allBinary64, bool anyFloatItem, bool anyApproximation,
        bool meanOfMiddlePair) =>
        anyBinary64 && (!allBinary64 || (!meanOfMiddlePair && anyFloatItem && anyApproximation));

    /// <summary>Is the value of the call of <paramref name="function"/> over <paramref name="arguments"/> the arithmetic MEAN of the two middle arguments and not a selected argument
    ///? True for MEDIAN over an even count of arguments (§2023:15.61.4 RV2). A table(ALL) argument stands for as many
    /// arguments as its ranges hold (<see cref="TableAllPlace.StaticCount"/>, the product of a fixed OCCURS's counts), so a list of
    /// fixed tables has a bind-time count and a bind-time parity. A table(ALL) over an OCCURS DEPENDING or dynamic-capacity range has a
    /// RUN-TIME count (<see cref="MedianParityIsRunTime"/>): the parity is not a bind-time fact, so this answers false and the list is
    /// not routed to the float lane here; the exact lane decides the parity at run time (<c>CobolIntrinsics.MedianExact</c>). A mean is a NEW value that no argument's own kind describes, so the kind-preserving exact lane of
    /// <see cref="SelectionNeedsExactLane"/> has nothing to preserve for it.</summary>
    internal static bool ReturnsMeanOfMiddlePair(IntrinsicFunction function, IReadOnlyList<BoundOperand> arguments)
    {
        if (function != IntrinsicFunction.Median || MedianParityIsRunTime(function, arguments)) return false;
        long count = 0;
        foreach (var a in arguments)
            count += a is BoundFieldOperand { Place: TableAllPlace all } ? all.StaticCount!.Value : 1;
        return count % 2 == 0;
    }

    /// <summary>Is the count of arguments of a MEDIAN a RUN-TIME fact? True when an argument is a table(ALL) with no
    /// bind-time element count (<see cref="TableAllPlace.StaticCount"/> null: an OCCURS DEPENDING or dynamic-capacity range), whose
    /// number of elements is "as if each table element associated with that subscript position were specified" (§2023:15.3 AR14) at the
    /// time of the call. Whether the value is a selection (§2023:15.61.4 RV1) or the mean of the middle pair (§2023:15.61.4 RV2) is then decided
    /// at run time, by the body, and not by the lane the binder or renderer picks.</summary>
    internal static bool MedianParityIsRunTime(IntrinsicFunction function, IReadOnlyList<BoundOperand> arguments) =>
        function == IntrinsicFunction.Median
        && arguments.Any(a => a is BoundFieldOperand { Place: TableAllPlace { StaticCount: null } });

    /// <summary>The functions <see cref="ReturnsExactParse"/> answers true for.</summary>
    internal static readonly FrozenSet<IntrinsicFunction> ExactParseFunctions = new[] { IntrinsicFunction.Numval, IntrinsicFunction.NumvalC, IntrinsicFunction.NumvalF }.ToFrozenSet();

    /// <summary>The functions <c>IntrinsicRenderer.RenderDec</c> has a body for under NATIVE
    /// arithmetic — the functions that, handed an SDIDI-carried argument, compute on the SDIDI instead of in binary64.
    /// <c>FunctionCarrierLawTests</c> holds the set to the rows of the backend's carrier-body table (<c>IntrinsicCarrierBodies</c>) whose native SDIDI column is filled, so a body added there without a line here fails the gate. (SQRT
    /// has a standard-mode SDIDI body only: a native call keeps its lane. A MAX, MIN, ORD-MAX or ORD-MIN whose arguments are
    /// compared as strings, <see cref="BoundIntrinsicCall.ComparesStrings"/>, has none.)</summary>
    internal static readonly FrozenSet<IntrinsicFunction> NativeSdidiBodies = new[]
    {
        IntrinsicFunction.Numval, IntrinsicFunction.NumvalC, IntrinsicFunction.NumvalF, IntrinsicFunction.CombinedDatetime, IntrinsicFunction.Sign, IntrinsicFunction.Abs, IntrinsicFunction.Integer, IntrinsicFunction.IntegerPart, IntrinsicFunction.FractionPart,
        IntrinsicFunction.Mod, IntrinsicFunction.Rem, IntrinsicFunction.Max, IntrinsicFunction.Min, IntrinsicFunction.OrdMax, IntrinsicFunction.OrdMin, IntrinsicFunction.Sum, IntrinsicFunction.Range, IntrinsicFunction.Mean,
        IntrinsicFunction.Median, IntrinsicFunction.Midrange, IntrinsicFunction.Variance, IntrinsicFunction.StandardDeviation, IntrinsicFunction.Annuity, IntrinsicFunction.PresentValue,
        IntrinsicFunction.Factorial, IntrinsicFunction.IntegerOfBoolean,
    }.ToFrozenSet();

    /// <summary>The functions with an SDIDI body under a standard arithmetic mode only: SQRT, whose native value is binary64's
    /// approximation and whose standard-mode value is the correctly rounded root (§2023:15.84.4 RV2).
    /// <c>FunctionCarrierLawTests</c> holds it to the carrier-body table.</summary>
    internal static readonly FrozenSet<IntrinsicFunction> StandardOnlySdidiBodies = new[] { IntrinsicFunction.Sqrt }.ToFrozenSet();

    /// <summary>The unary functions with a body over a run-time-scaled exact argument. <c>FunctionCarrierLawTests</c> holds the set to
    /// the carrier-body table's exact column.</summary>
    internal static readonly FrozenSet<IntrinsicFunction> ExactUnaryBodies = new[]
    {
        IntrinsicFunction.Abs, IntrinsicFunction.Sign, IntrinsicFunction.Integer, IntrinsicFunction.IntegerPart, IntrinsicFunction.FractionPart,
    }.ToFrozenSet();

    /// <summary>The functions a standard mode evaluates as a constant or as the power their equivalent expression writes: E
    /// (§2023:15.27.3 RV3), PI (§2023:15.73.3 RV3), EXP (§2023:15.34.4 RV1) and EXP10 (§2023:15.35.4 RV1).</summary>
    internal static readonly FrozenSet<IntrinsicFunction> StandardExpressionFunctions = new[] { IntrinsicFunction.E, IntrinsicFunction.Pi, IntrinsicFunction.Exp, IntrinsicFunction.Exp10 }.ToFrozenSet();

    /// <summary>The native SDIDI bodies whose value <c>IntrinsicRenderer.RenderDec</c> returns as an EXACT scale-0 value
    /// rather than on the SDIDI: SIGN reads an SDIDI argument and returns +1, 0 or -1 (§2023:15.81.1), and ORD-MAX / ORD-MIN
    /// compare on the SDIDI and return "the ordinal number that corresponds to the position of the argument-1 having the
    /// greatest [least] value" (§2023:15.71.4 RV1 / §2023:15.72.4 RV1). That value is an ordinary scaled integer, so a function above
    /// one reads it as an exact operand (an intake carrier on <see cref="NumericLane.Scaled"/>). <c>FunctionValueLaneDriftTests</c> holds this set to
    /// the carrier-body table's native SDIDI bodies returned as an exact scale-0 value.</summary>
    internal static readonly FrozenSet<IntrinsicFunction> NativeSdidiBodiesWithExactResult = new[]
    {
        IntrinsicFunction.Sign, IntrinsicFunction.OrdMax, IntrinsicFunction.OrdMin,
    }.ToFrozenSet();

    /// <summary>The native SDIDI bodies whose value <c>IntrinsicRenderer.RenderDec</c> returns as a run-time-scaled EXACT value
    /// (<c>NumX.Exact</c>) that its consumer reads as the SDIDI image it lowers to (<c>NumericRenderer.LowerWide</c>): SUM, RANGE, MEAN and
    /// MIDRANGE, which return an exact value so that a binary64 argument a nested selection handed them can make the value a binary64's
    /// content (<c>CobolIntrinsics.TryBinary64Body</c>), VARIANCE, STANDARD-DEVIATION, ANNUITY and PRESENT-VALUE, which do the same
    /// for the same reason, and MAX / MIN / MEDIAN, which return "the content of the argument"
    /// selected (§2023:15.59.4 RV1 / §2023:15.63.4 RV1 / §2023:15.61.1) as the exact value it is, whole, and MOD and REM, whose value is
    /// below the divisor's magnitude, which may pass 34 digits. They are predicted
    /// as the SDIDI (<see cref="NumericLane.Sdidi"/>) because that is how the function above one receives them: ANNUITY (MEDIAN (T (ALL)) 3)
    /// computes on the SDIDI and returns its exact value, and a prediction of <see cref="NumericLane.Scaled"/> sent the same call to a
    /// COMP-2 intermediate in a multi-receiver MOVE (§2023:15.4.1: "the returned value is the same for all instances of
    /// a given function"). <c>FunctionValueLaneDriftTests</c> holds this set to the carrier-body table's native SDIDI bodies returned whole.</summary>
    internal static readonly FrozenSet<IntrinsicFunction> NativeSdidiBodiesWithWholeResult = new[]
    {
        IntrinsicFunction.Sum, IntrinsicFunction.Range, IntrinsicFunction.Mean, IntrinsicFunction.Midrange, IntrinsicFunction.Max, IntrinsicFunction.Min, IntrinsicFunction.Median,
        IntrinsicFunction.Variance, IntrinsicFunction.StandardDeviation, IntrinsicFunction.Annuity, IntrinsicFunction.PresentValue, IntrinsicFunction.Mod, IntrinsicFunction.Rem,
        IntrinsicFunction.Factorial, IntrinsicFunction.IntegerOfBoolean,
    }.ToFrozenSet();

    /// <summary>The pure selections, which a MIXED list takes onto the SDIDI under native arithmetic so the compared and
    /// selected argument keeps its own carrier: MAX / MIN return "the content of the argument-1 having the greatest
    /// [least] value" (§2023:15.59.4 RV1 / §2023:15.63.4 RV1), ORD-MAX / ORD-MIN "the ordinal number that corresponds to the position
    /// of the argument-1 having the greatest [least] value" (§2023:15.71.4 RV1 / §2023:15.72.4 RV1), and MEDIAN over an odd count the
    /// middle argument (§2023:15.61.1 "returns the content of the argument whose value is the middle value"; §2023:15.61.4 RV2 makes
    /// an even count the arithmetic mean of the two middle values, which is not a selection). Every comparison is made
    /// "according to the rules for simple conditions" (§2023:15.59.4 RV1 / §2023:15.63.4 RV1 / §2023:15.71.4 RV2 / §2023:15.72.4 RV2 / §2023:15.61.4 RV3).
    /// The one statement of the set <see cref="SelectionNeedsExactLane"/> is asked for (<see cref="CarrierProfile.Selects"/>).</summary>
    internal static readonly FrozenSet<IntrinsicFunction> SelectionFunctions = new[]
    {
        IntrinsicFunction.Max, IntrinsicFunction.Min, IntrinsicFunction.OrdMax, IntrinsicFunction.OrdMin, IntrinsicFunction.Median,
    }.ToFrozenSet();

    /// <summary>
    /// The second half of the always-SDIDI set <see cref="FunctionCarrierLaw.DecidedByFunction"/> routes by: functions whose standard-mode returned value a RULE fixes
    /// outright, so the argument carrier cannot matter. Unlike <see cref="CrossAligningFunctions"/> this half has
    /// no structural derivation — each member is here for its own cited reason and is listed one by one.
    /// The NUMVAL family is not listed: <see cref="ReturnsExactParse"/> (every mode, every
    /// channel) is the third member of the always-SDIDI union formed there.
    /// </summary>
    /// <remarks>
    /// <list type="bullet">
    ///   <item><c>Sqrt</c> — §2023:15.84.4 RV2 fixes the 34-digit correctly-rounded root; without this the early-out
    ///         returned null for a plain-operand call and SQRT fell to binary64. The arm's own
    ///         <c>when num.StandardDecimal</c> guard keeps a NATIVE call on the float lane.</item>
    ///   <item><c>Factorial</c> — §2023:15.36.4 RV1c on the SDIDI, each multiplication rounded as the mode rounds it, where a native
    ///         call's value is exact; same <c>when</c> guard, same reason.</item>
    ///   <item><c>Annuity</c> / <c>PresentValue</c> / <c>Variance</c> / <c>StandardDeviation</c> — the four
    ///         INEXACT-EAE functions: their equivalent arithmetic expressions DIVIDE, so even an all-fixed-point
    ///         argument list must evaluate in SDIDI form. This is what removed their COBOL0899 stage.</item>
    ///   <item><c>CombinedDatetime</c> — §2023:15.17.4 RV1's <c>argument-1 + (argument-2 / 100000)</c> puts up to 36 fraction digits
    ///         beside a 7-digit date (argument-2 has no fraction-digit limit, §2023:15.5.5), more than the intermediate holds, so its
    ///         addition rounds a fixed-point argument too.</item>
    /// </list>
    /// </remarks>
    internal static readonly FrozenSet<IntrinsicFunction> StandardValueFixedByRule = new[]
    {
        IntrinsicFunction.Sqrt, IntrinsicFunction.Factorial, IntrinsicFunction.IntegerOfBoolean,
        IntrinsicFunction.Annuity, IntrinsicFunction.PresentValue, IntrinsicFunction.Variance, IntrinsicFunction.StandardDeviation,
        IntrinsicFunction.CombinedDatetime,
    }.ToFrozenSet();

    /// <summary>
    /// ⛔ THE THIRD ROUTE TO THE SDIDI BODY, AND THE ONLY ONE DECIDED FROM THE ARGUMENT'S LIFT (a function
    /// classification the bound layer owns): the
    /// unary exact-family arms whose returned value has an EQUIVALENT ARITHMETIC EXPRESSION over their argument —
    /// ABS (§2023:15.7.4 RV1), SIGN (§2023:15.81.4 RV1), INTEGER-PART (§2023:15.49.4 RV1) and FRACTION-PART (§2023:15.42.4 RV1) — and so,
    /// under a standard arithmetic mode, equal that expression evaluated in the SDIDI (§2023:15.4.1 RV1).
    /// </summary>
    /// <remarks>
    /// <para>The expression's operand <c>argument-1</c> is converted into the SDIDI and "if the operand value cannot be
    /// expressed exactly in an SDIDI, the value is rounded according to the rules in 11.9.11" (§2023:8.8.1.5.2 GR1). The
    /// exact Int128 body is digit-identical to that evaluation ONLY while the lift is exact (D3's documented
    /// equivalence), so these arms keep their Int128 body for an argument whose digit bound is within the SDIDI's 34
    /// digits and take the SDIDI body when the lift would round (<see cref="ArgumentCarrier.LiftRounds"/>, which
    /// is <c>NumericRenderer.LiftRounds</c> — the SAME predicate the operand lift acts on): a 16-byte binary
    /// container holds 39 digits, and <c>FUNCTION ABS(S)</c> of S = -2^127 is the rounded
    /// 170141183460469231731687303715884100000, a value its receiver holds, where the Int128 body answered the
    /// size error of an |Int128.MinValue| the SDIDI never forms.</para>
    /// <para>⛔ INTEGER (<c>Floor</c>) IS DELIBERATELY ABSENT. §2023:15.44.4 RV1 gives it no equivalent arithmetic expression
    /// — "the greatest integer less than or equal to the value of argument-1" — so §2023:15.4.1 RV1 does not make its
    /// argument an operand of an arithmetic expression, and the value of a data item argument is the item's own
    /// (INTEGER-PART's EAE reaches INTEGER with an argument that is ALREADY an SDIDI, the ABS term); only the integer it returns is held in
    /// the intermediate (§2023:15.4.1; the renderer's INTEGER arm). MAX / MIN / ORD-MAX / ORD-MIN are absent too: they have no expression, and
    /// their argument is converted because their comparisons are (§2023:8.8.4.2.4), which <see cref="SelectionFunctions"/> says.
    /// <c>ExactCarrierBoundaryDriftTests</c> pins both facts.</para>
    /// </remarks>
    internal static readonly FrozenSet<IntrinsicFunction> EquivalentExpressionUnaryArms = new[]
    {
        IntrinsicFunction.Abs, IntrinsicFunction.Sign, IntrinsicFunction.IntegerPart, IntrinsicFunction.FractionPart,
    }.ToFrozenSet();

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

    /// <summary>⛔ MAY AN ARGUMENT OF A SELECTION (<see cref="SelectionFunctions"/>, ORD-MAX and ORD-MIN included, whose value stands at no scale of the list) BE PAST THE <see cref="Int128"/> CARRIER BY ITS OWN DESCRIPTION, a
    /// 16-byte item of 39 digits? The value selected is that argument's content (§2023:15.59.4 RV1), so the selection is made on the exact
    /// values. Asked by <see cref="FunctionCarrierLaw"/>, as <see cref="AlignmentMayLeaveCarrier"/> is.</summary>
    internal static bool SelectionMayLeaveCarrier(IReadOnlyList<AlignedOperand?> operands) =>
        operands.Any(x => x is { Digits: > PicInfo.ScaledCarrierDigits });

    /// <summary>Can aligning the arguments of a call whose value stands at their common scale
    /// (<see cref="ValueStandsAtTheCommonScale"/>) to that scale — and accumulating the aligned values —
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
    internal static bool AlignmentMayLeaveCarrier(IntrinsicFunction function, IReadOnlyList<AlignedOperand?> operands)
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
        // Such a list is NOT taken by the SDIDI's 34-digit image (which would round a 36-digit sum the Int128 lane held whole): the renderer evaluates it on the exact family's whole value (CobolIntrinsics.SumWhole and siblings). The rule is the
        // exact additive's own (NumericLanes.AlignmentLeavesLane); a run-time-scaled operand is taken to shift.
        if (xs.Any(x => x.Unbounded))
            return NumericLanes.AlignmentLeavesLane(xs.Any(x => x.Scale != s || x.RunTimeScaled),
                xs.Max(x => NumericLanes.DigitBound(new ExactFacts(NumericLane.Scaled, x.Scale, x.Digits, null)) + (s - x.Scale)));
        bool addsNothing = function is IntrinsicFunction.Rem or IntrinsicFunction.Max or IntrinsicFunction.Min;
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
        UInt128? bound = function switch
        {
            IntrinsicFunction.Sum => SumOf(terms),
            IntrinsicFunction.Range => SumOf(terms.Take(2)),
            IntrinsicFunction.Mod => SumOf(terms),
            IntrinsicFunction.Rem or IntrinsicFunction.Max or IntrinsicFunction.Min => terms[0],
            IntrinsicFunction.Median or IntrinsicFunction.Midrange => SumOf(terms.Take(2)) is { } two && two <= UInt128.MaxValue / 10 ? two * 10 : null,
            _ => throw new UnreachableException(
                $"AlignmentMayLeaveCarrier was asked of FUNCTION {IntrinsicFunctionNames.NameOf(function)}, whose value does not stand at its arguments' common scale"),
        };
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
