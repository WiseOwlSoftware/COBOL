// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;

using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>A numeric argument on the carrier a body takes: one entry, <c>num.AsNum(operand, receiver)</c>, and the intakes over it.</summary>
/// <remarks>
/// <para>⛔ AN INTAKE DECLARES WHAT IT DOES TO THE ARGUMENT'S VALUE as <c>INTAKE(class)</c> in its doc comment: every member of the function renderers that
/// calls <c>num.AsNum(</c> declares one. The classes are exhaustive and mean exactly this:</para>
/// <list type="bullet">
///   <item>EXACT: the operand on its own carrier at its own scale; nothing is rescaled or converted.</item>
///   <item>LIFTED: lifted to the SDIDI; the VALUE is preserved (a float converts in per §2023:8.8.1.5.1).</item>
///   <item>ALIGNED: rescaled UP to the argument list's common maximum scale; no digit lost, headroom spent.</item>
///   <item>LANDED: landed into the exact Int128 lane at the RECEIVER's working scale, which TRUNCATES past it.</item>
///   <item>INTEGRAL: rescaled to scale 0 with truncation (the §2023:15.3 integer positions).</item>
///   <item>APPROXIMATED: converted to binary64; exactness past 2^53 is surrendered.</item>
///   <item>PREDICATE: rendered only to ask a question; the text is discarded, so no value semantics apply.</item>
/// </list>
/// </remarks>
internal sealed class FunctionNumericArguments(EmitContext ctx, NumericRenderer num, FunctionArgumentLists lists)
{
    /// <remarks>INTAKE(LANDED) — an SDIDI operand (and, under a standard mode, a float) is LANDED into the exact <c>Int128</c> lane at the receiver's working scale, truncating past it — the one intake that can change the argument's VALUE, which is why no function whose definition FIXES its value may consume its argument through it.</remarks>
    internal NumX Arg(BoundIntrinsicCall ic, int i) => Landed(RawArg(ic, i));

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
    /// failed to compile, because those arms consume <c>Arg(...).Expr</c> (or <see cref="FunctionIntegerIntake.AsInt"/>) directly. Every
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
    /// Dec/float-bearing exact-family call routes to <see cref="DecimalFunctionRenderer.RenderDec"/> BEFORE any landing, so this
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

    /// <summary>⛔ THE CONTEXT ARGUMENT <paramref name="i"/> IS RENDERED IN:
    /// <see cref="NumericRenderer.ArgumentReceiver"/> at the argument's position, a §2023:15.3 type 6 (integer) position or not. Every
    /// position renders without the receiver's floating-point facts; under a floating-point receiver a numeric position also keeps
    /// significance (<c>NumericLanes.ArgumentKeepsSignificance</c>).</summary>
    private ReceiverContext ReceiverFor(BoundIntrinsicCall ic, int i) =>
        num.ArgumentReceiver(ic.CarrierFacts.IsIntegerPosition(i));

    /// <summary>The context of an operand the intake reads without its index: an element of a table(ALL) argument or an argument of a
    /// variadic numeric list, and the leading rate of PRESENT-VALUE and a binary64-family argument-1, each at a §2023:15.3 type 10
    /// (numeric) position.</summary>
    internal ReceiverContext NumericArgument => num.ArgumentReceiver(integerPosition: false);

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
    /// <para>⛔ AN ARITHMETIC EXPRESSION PAST THE Int128 CARRIER (a nested product of 39 to 77 digits, <c>WideCarrier</c>) IS
    /// LOWERED HERE, and only here, for the consumers that have no wide form: <see cref="RawWideArg"/> keeps it exact and this
    /// settles it into the SDIDI by round-to-odd, as <c>NumericRenderer.Settle</c> does for every receiver-less operand.
    /// The exact family never reads it lowered: <see cref="DecimalFunctionRenderer.RenderWide"/> evaluates such a call on the wide form
    /// first, so <c>ABS (BIG * BIG * K3)</c> of 18-, 18- and 3-digit items is the exact 39-digit product, as
    /// GnuCOBOL's arbitrary-precision argument temporary is. The bounded integer positions still take the image, and rightly:
    /// a value past 34 significant digits is outside the function's domain on either form. MEAN divides the exact wide sum ONCE
    /// (<see cref="DecimalFunctionRenderer.RenderWide"/>'s <c>MeanScaled</c> arm, <c>StatisticalFunctions.MeanWide</c>), and the binary64 family's
    /// ill-conditioned bodies take the exact wide value (<see cref="Binary64FunctionRenderer.WideLeadArg"/>, <see cref="Binary64Intake.WideLead"/>): SIN of a
    /// 39-digit product reduces that product, not an image some 999 radians away. The consumers that still read the image, each
    /// for the reason its value cannot depend on the lost digits: EXP, EXP10 and SQRT (condition numbers of at most 709, 709 and ½,
    /// against an image error of 10^−34 relative), the bounded integer positions, COMBINED-DATETIME's argument-2, and every
    /// STANDARD-DECIMAL body (§2023:8.8.1.5.2 GR1 rounds the operand there). Under native arithmetic the SDIDI lane itself takes the exact
    /// value (<see cref="ExactValueArg"/>): VARIANCE, STANDARD-DEVIATION and PRESENT-VALUE, and the exact
    /// family beside an SDIDI or binary64 argument, form their value from <c>CobolExact</c> arguments and round it once.</para>
    /// </remarks>
    internal NumX RawArg(BoundIntrinsicCall ic, int i) => NumericRenderer.LowerWide(RawWideArg(ic, i));

    /// <summary>
    /// ⛔ AN ARGUMENT AS ITS POSITION TAKES IT, KEEPING THE EXACT WIDE FORM — <see cref="RawArg"/>'s intake before
    /// the lowering: the operand rendered with <c>keepWide</c>, so an arithmetic expression past the <see cref="Int128"/> carrier
    /// arrives as the exact 256-bit intermediate (<c>WideCarrier</c>) the arithmetic statements and the relation already keep.
    /// </summary>
    /// <remarks>
    /// <para>INTAKE(EXACT) — the operand on its OWN carrier at its OWN scale, the exact wide form included, nothing rescaled,
    /// converted or truncated — EXCEPT at a §2023:15.3 type-6 position, where it is INTEGRAL by the one intake of every carrier: an
    /// SDIDI operand becomes its integer on the SDIDI, a wide one its integer on the wide form
    /// (<c>NumericArguments.IntegerArgWide</c>, so MOD (BIG * BIG * K3, 1000) sees every digit of its dividend and the
    /// integrality test reads the exact fraction), a run-time-scaled exact one (<c>ExactCarrier</c>) its integer on
    /// its own carrier (<c>NumericArguments.IntegerArgExact</c>), a binary64 its integer on that same exact form, a fractional
    /// fixed-point operand lands at scale 0 through the type-6 intake. Under ARITHMETIC IS STANDARD a standard intermediate data item argument of a function with no
    /// equivalent arithmetic expression is first rounded to 31 digits, the rule's own value of the argument (<see cref="StandardArgument"/>,
    /// §2002:8.8.1.3.1.3 situation 2).</para>
    /// <para>⛔ AN EXACT VALUE IT RETURNS IS OWED A SETTLEMENT: its readers are
    /// <see cref="RawArg"/>, which lowers it, <see cref="DecimalFunctionRenderer.RenderWide"/>, whose result is a <c>WideCarrier</c> that
    /// <c>NumericRenderer</c> settles at its public entry like any nested product (and which declines an <c>ExactCarrier</c>), and
    /// <see cref="ExactValueArg"/>, which takes it as the <c>CobolExact</c> it is.</para>
    /// </remarks>
    internal NumX RawWideArg(BoundIntrinsicCall ic, int i)
    {
        // ⛔ ONE INTAKE PER ARGUMENT, HOWEVER MANY READERS ASK. The facts the carrier law reads (Rendered), RenderWide
        // and the chosen arm each read the call's arguments, and a
        // nested call was rendered whole by each, so the work multiplied per level of nesting (an ABS chain of depth d rendered
        // its leaf 3*4^(d-1) times). The intake is a function of the argument node, its position and the context it is rendered
        // in (ReceiverFor), and rendering has no effect but its text (a table(ALL) binding draws a fresh lambda-parameter name, and
        // a repeated text keeps its own), so the first render is the answer for every later reader.
        if (ic.Args[i] is BoundFieldOperand { Place: TableAllPlace })
            throw new InvalidOperationException($"FUNCTION {ic.Sig.Name}: argument {i + 1} is a table(ALL) argument, whose elements are read inside the enumeration that binds "
                + "their index vector (AllArgsExpr) and whose facts are its element's (ArgCarrier)");
        var key = new IntakeKey(ic, i, ReceiverFor(ic, i));
        if (!_intakes.TryGetValue(key, out NumX taken)) _intakes.Add(key, taken = Take());
        return taken;

        NumX Take()
        {
            NumX x = num.AsNum(ic.Args[i], ReceiverFor(ic, i), keepWide: true);
            x = StandardArgument(ic, x);
            if (!ic.Sig.IsIntegerPosition(i)) return x;
            if (x.Carrier is Binary64Carrier) _floatsAtIntegerPositions[key] = x;
            return FunctionIntegerIntake.AtIntegerPosition(x, FunctionIntegerIntake.UndecidedIntegerSite(ic, i));
        }
    }

    /// <summary>The memo of <see cref="RawWideArg"/>: one intake per argument node, position and context.</summary>
    private readonly Dictionary<IntakeKey, NumX> _intakes = [];

    /// <summary>The binary64 operands <see cref="RawWideArg"/> took as an integer, as they were before it (<see cref="IntegerLanding"/>).</summary>
    private readonly Dictionary<IntakeKey, NumX> _floatsAtIntegerPositions = [];

    /// <summary>An argument an arm lands as one integer: a binary64 operand lands ONCE, from its own carrier, so that a value no integer holds
    /// is refused once and reaches the function as one its rules refuse.</summary>
    internal EmitExpr IntegerLanding(BoundIntrinsicCall ic, int i, bool wide)
    {
        NumX taken = RawArg(ic, i);
        return _floatsAtIntegerPositions.TryGetValue(new IntakeKey(ic, i, ReceiverFor(ic, i)), out NumX operand)
            ? FunctionIntegerIntake.IntegerIntake(operand, wide, FunctionIntegerIntake.UndecidedIntegerSite(ic, i)) : FunctionIntegerIntake.IntegerIntake(taken, wide);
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

    /// <summary>A written argument as its function receives it under ARITHMETIC IS STANDARD: a standard intermediate data item (an
    /// arithmetic expression's result, <c>SdidiCarrier</c>) that "is the argument of a function and there is no equivalent arithmetic
    /// expression defined for the rules of the function" is rounded to 31 digits (§2002:8.8.1.3.1.3 situation 2),
    /// unless the function is one whose argument keeps all 32 (<see cref="IntrinsicCarrierRules.RoundsStandardArgument"/>). So
    /// FUNCTION INTEGER-OF-DATE (20000100 + 1 / K * K), K = 3 - the 32-digit 20000100.999999999999999999999999 - receives the date 20000101. Every
    /// other mode and argument is unchanged (<see cref="NumericRenderer.SidiRoundedNode"/>). An element of a table(ALL) argument is a data
    /// item, never a standard intermediate data item, so this written-argument intake is the whole of the rule.</summary>
    internal NumX StandardArgument(BoundIntrinsicCall ic, NumX x) =>
        num.StandardIntermediate && x.Carrier is SdidiCarrier && IntrinsicCarrierRules.RoundsStandardArgument(ic.Sig.Id, ctx.Data.DialectLevel)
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
    /// <see cref="FunctionIntegerIntake.AsIntWide"/>, a binary64 or an SDIDI one integrality-tested (DOC-A.1-124) and clamped past the
    /// carrier. The SDIDI needs the clamp as much as binary64 does: its integer reaches far past <c>Int128</c>, and
    /// <c>TEST-DATE-YYYYMMDD(10 ** 40)</c> under STANDARD-DECIMAL was a fatal EC-SIZE-OVERFLOW through the wide landing,
    /// where §2023:15.90.4 RV1a answers 1.</para>
    /// </remarks>
    internal EmitExpr IntArgWideSaturating(BoundIntrinsicCall ic, int i, long refused = FunctionIntegerIntake.RefusedBySign)
    {
        NumX x = num.AsNum(ic.Args[i], ReceiverFor(ic, i));
        var site = FunctionIntegerIntake.UndecidedIntegerSite(ic, i);
        return x.Carrier is Binary64Carrier ? Plain(IntrinsicBody.IntegerArgSaturatingReal, site is { } r ? FunctionIntegerIntake.Checked(IntrinsicBody.CheckedIntegerArgumentReal, x.Node, null, r) : x.Node, Lng(refused))
            : x.Carrier is SdidiCarrier ? Plain(IntrinsicBody.IntegerArgSaturatingDec, site is { } d ? FunctionIntegerIntake.Checked(IntrinsicBody.CheckedIntegerArgumentDec, x.Node, null, d) : x.Node, Lng(refused))
            : FunctionIntegerIntake.IntegerIntake(x, wide: true, site, refused);
    }

    /// <summary>Every argument as its position takes it (<see cref="RawArg"/>), in order, for a call with no table(ALL) argument.</summary>
    private IEnumerable<NumX> Operands(BoundIntrinsicCall ic) => Enumerable.Range(0, ic.Args.Count).Select(i => RawArg(ic, i));

    /// <summary>⛔ THE FACTS OF AN ARGUMENT AS ITS POSITION TAKES IT, what a lane predicate asks: a written argument's are its intake's (<see cref="RawWideArg"/>, or with
    /// <paramref name="lowered"/> <see cref="RawArg"/>'s); a table(ALL) argument's are its element's read, from the element item's description
    /// (<see cref="NumericRenderer.ReadCarrier"/>), since the element is read only inside the enumeration that binds its index vector (<see cref="FunctionArgumentLists.AllArgsExpr"/>). An element is
    /// a data item, never wide or exact, so the lowering leaves its facts as they are; at a §2023:15.3 type-6 integer position its intake would change them, a shape the
    /// enumeration does not build, which is refused by name.</summary>
    internal NumCarrier ArgCarrier(BoundIntrinsicCall ic, int i, bool lowered)
    {
        if (ic.Args[i] is not BoundFieldOperand { Place: TableAllPlace all }) return (lowered ? RawArg(ic, i) : RawWideArg(ic, i)).Carrier;
        var element = num.ReadCarrier(all);
        if (ic.Sig.IsIntegerPosition(i) && (element is Binary64Carrier or SdidiCarrier || element.Scale != 0))
            throw new InvalidOperationException($"FUNCTION {ic.Sig.Name}: the table(ALL) argument {i + 1} at an integer position has elements of scale {element.Scale}, "
                + "which the enumeration takes without the type-6 intake");
        return element;
    }

    /// <summary>Every argument's facts as its position takes it (<see cref="ArgCarrier"/>, lowered), in order — what a lane predicate asks.</summary>
    private IEnumerable<NumCarrier> OperandCarriers(BoundIntrinsicCall ic) => Enumerable.Range(0, ic.Args.Count).Select(i => ArgCarrier(ic, i, lowered: true));

    /// <summary>An argument lifted to a <c>CobolDec</c> expression from its RAW carrier: a Dec operand passes
    /// through, a float converts per §2023:8.8.1.5.1, a fixed-point operand lifts through <see cref="NumericRenderer.DecOperand"/>
    /// (exactly within the SDIDI's 34 digits, rounded once past them — §2023:8.8.1.5.2 GR1) — never quantized to a working scale.</summary>
    /// <remarks>INTAKE(LIFTED) — lifted to the SDIDI from the RAW carrier — exact for a fixed-point operand within 34 digits and rounded once past them (§2023:8.8.1.5.2 GR1), §2023:8.8.1.5.1 for a float; the value is preserved up to the SDIDI's own precision, the carrier is not.</remarks>
    internal EmitExpr DecArg(BoundIntrinsicCall ic, int i) => num.DecOperandNode(RawArg(ic, i));

    /// <remarks>INTAKE(LIFTED) — the variadic form of <see cref="DecArg"/> — same contract, per element.</remarks>
    internal EmitExpr[] DecArgList(BoundIntrinsicCall ic) =>
        lists.ArgArray(ic, 0, DecType, DecOf) is { } array ? [array] : [.. Enumerable.Range(0, ic.Args.Count).Select(i => DecArg(ic, i))];

    /// <summary>One operand lifted to a <c>CobolDec</c> from its RAW carrier — the per-operand form of <see cref="DecArg"/>
    /// (a table(ALL) element renders here inside its enumeration lambda).</summary>
    /// <remarks>INTAKE(LIFTED) — the per-operand form of <see cref="DecArg"/> — same contract.</remarks>
    internal EmitExpr DecOf(BoundOperand a) => num.DecOperandNode(num.AsNum(a, NumericArgument));

    /// <summary>⛔ AN ARGUMENT AS ITS EXACT VALUE (<c>CobolExact</c>): the position intake keeping the wide form
    /// (<see cref="RawWideArg"/>, so a §2023:15.3 type-6 position is still its integer), then <see cref="NumericRenderer.ExactOperand"/> —
    /// never <see cref="DecArg"/>'s 34-digit image of a wide argument. The intake of the native SDIDI lane's <c>…Exact</c> bodies.</summary>
    /// <remarks>INTAKE(EXACT) — the operand on its own carrier with every digit; a binary64 as its one SDIDI conversion.</remarks>
    internal EmitExpr ExactValueArg(BoundIntrinsicCall ic, int i) => NumericRenderer.ExactOperandNode(RawWideArg(ic, i));

    /// <remarks>INTAKE(EXACT) — the variadic form of <see cref="ExactValueArg"/> — same contract, per element (a table(ALL) element
    /// is a data item, never wide).</remarks>
    internal EmitExpr[] ExactValueArgList(BoundIntrinsicCall ic) =>
        lists.ArgArray(ic, 0, ExactType, a => ExactValueOf(ic, a)) is { } array ? [array]
            : [.. Enumerable.Range(0, ic.Args.Count).Select(i => ExactValueArg(ic, i))];

    /// <summary>One operand as its exact value: a written argument through <see cref="ExactValueArg"/> (its own position's intake),
    /// an element of a table(ALL) argument directly.</summary>
    /// <remarks>INTAKE(EXACT) — the per-operand form of <see cref="ExactValueArg"/> — same contract.</remarks>
    internal EmitExpr ExactValueOf(BoundIntrinsicCall ic, BoundOperand a)
    {
        for (int i = 0; i < ic.Args.Count; i++)
            if (ReferenceEquals(ic.Args[i], a)) return ExactValueArg(ic, i);
        return NumericRenderer.ExactOperandNode(num.AsNum(a, NumericArgument));
    }

    /// <summary>One operand as a C# double from its RAW carrier — the per-operand form of <see cref="Dbl"/>.</summary>
    /// <remarks>INTAKE(APPROXIMATED) — binary64 from the RAW carrier — exactness past 2^53 is surrendered. §2023:15.4.1's native latitude permits that for an equivalent-arithmetic-expression function; a standard mode and a value-fixing definition do not.</remarks>
    internal EmitExpr DblOf(BoundOperand a) => num.RealOperand(num.AsNum(a, NumericArgument));

    /// <summary>Does any argument render as FLOATING (binary64) rather than as a scaled integer? (PB2.)</summary>
    /// <remarks><para>Asked of the ARGUMENTS, not the receiver: a float argument into a fixed-point receiver still has
    /// to be computed in binary64 and only then quantized, which is exactly what <see cref="Binary64FunctionRenderer.RenderFloat"/>'s
    /// <c>FromDouble</c> tail does.</para>
    /// <para>⛔ ASKED OF THE <b>LANDED</b> OPERAND, NOT THE RAW ONE. Under a standard
    /// arithmetic mode <see cref="Landed"/> converts a float in per §2023:8.8.1.5.1, so it is not floating and
    /// this dispatch must not route the call to the binary64 body. Reading the RAW operand here would defeat
    /// the landing, with the landing silently doing nothing — the two must ask
    /// the same question of the same value.</para>
    /// <para>INTAKE(PREDICATE) — renders only to ASK a question — of the LANDED operand, deliberately (see the remark above).</para></remarks>
    internal bool AnyRealArgument(BoundIntrinsicCall ic) =>
        OperandCarriers(ic).Any(StaysReal);

    /// <summary>Whether an argument on the carrier <paramref name="x"/> is binary64 after <see cref="Landed"/>: a binary64 value the landing does not convert into the SDIDI
    /// (<see cref="NumericRenderer.ConvertsIntoSdidi"/>).</summary>
    private bool StaysReal(NumCarrier x) => x is Binary64Carrier && !num.ConvertsIntoSdidi(x);

    /// <summary>A numeric argument as a C# double (the float family's §2023:15.4.1 carrier). ⛔ Converts the RAW
    /// operand: routing through the <see cref="Landed"/> unscaled truncation first turned a
    /// sub-working-scale Dec operand to ZERO before the double conversion — SQRT(4e-18) probed as 0 where the
    /// approximation of 2e-9 is required — and <see cref="NumericRenderer.Real"/> carries its own exact arm
    /// for every carrier (a Dec operand converts via <c>ToDouble</c>, a float passes through).</summary>
    /// <remarks>INTAKE(APPROXIMATED) — binary64 from the RAW carrier — the indexed form of <see cref="DblOf"/>.</remarks>
    internal EmitExpr Dbl(BoundIntrinsicCall ic, int i) => num.RealOperand(RawArg(ic, i));

    /// <summary>An integer-kind argument as a C# <c>long</c> (truncated to scale 0 when the operand carries a
    /// fraction — integer arguments "shall be integers", §2023:15.3; a fractional value is the program's EC latitude).</summary>
    /// <remarks>INTAKE(INTEGRAL) — rescaled to scale 0 with TRUNCATION — the §2023:15.3 integer positions, where the argument is required to be an integer already.
    /// ⛔ FOR A <b>PARTIAL</b> FUNCTION ONLY — see <see cref="FunctionIntegerIntake.AsInt"/>, and use
    /// <see cref="IntArgWide"/> when the argument is total.</remarks>
    internal EmitExpr IntArg(BoundIntrinsicCall ic, int i) => IntegerLanding(ic, i, wide: false);   // an integer lands at scale 0 directly — never through a working scale that eats headroom   // an integer lands at scale 0 directly — never through a working scale that eats headroom

    /// <summary>The WIDE twin of <see cref="IntArg"/> on the NUMERIC channel — the intake for a §15 integer
    /// argument that is <b>TOTAL</b>. <see cref="FunctionIntegerIntake.AsIntWide"/> states the rule and names the drift test that
    /// holds the renderer's intake to the runtime body's declared carrier.</summary>
    /// <remarks>INTAKE(INTEGRAL) — the §2023:15.3 type-6 argument class, on the Int128 carrier — the same scale-0 truncation <see cref="IntArg"/> applies, on a carrier wide enough for a TOTAL argument.</remarks>
    internal EmitExpr IntArgWide(BoundIntrinsicCall ic, int i) => IntegerLanding(ic, i, wide: true);

    /// <summary>The variadic arguments aligned to their common scale (ISO §2023:8.8.1 — alignment makes unscaled
    /// comparison/arithmetic equal value comparison/arithmetic), as a C# argument list + that scale.</summary>
    /// <remarks>INTAKE(ALIGNED) — every argument rescaled UP to the argument list's common maximum scale on the <c>Int128</c> carrier — no digit is lost, but the list's headroom is.</remarks>
    internal (EmitExpr[] ArgList, int Scale) AlignedArgs(BoundIntrinsicCall ic)
    {
        int s = OperandCarriers(ic).Select(x => x.Scale).DefaultIfEmpty(0).Max();
        EmitExpr[] list = lists.ArgArray(ic, 0, NumNodes.Wide128, a => NumericRenderer.AlignNode(num.AsNum(a, NumericArgument), s)) is { } array ? [array]
            : [.. Operands(ic).Select(x => K.W(NumericRenderer.AlignNode(x, s)))];
        return (list, s);
    }

    /// <summary>The variadic arguments UNALIGNED — parallel value/scale arrays for the selection family.
    /// Each argument renders at its OWN scale (<c>Align(x, x.Scale)</c> is the identity for
    /// an exact operand and the standard carrier conversion for Real/Dec/U), so no widening ever happens on
    /// intake; the common scale is reported for the result's compile-time <see cref="NumX"/>.</summary>
    /// <remarks>INTAKE(EXACT) — each argument at its OWN scale with that scale carried beside it — the selection family's intake, where no common alignment may be imposed.</remarks>
    internal (EmitExpr Vals, EmitExpr Scales, int Scale) RawArgPairs(BoundIntrinsicCall ic)
    {
        int s = OperandCarriers(ic).Select(x => x.Scale).DefaultIfEmpty(0).Max();
        EmitExpr vals = lists.ArgArray(ic, 0, NumNodes.Wide128, a => { var x = num.AsNum(a, NumericArgument); return NumericRenderer.AlignNode(x, x.Scale); })
                        ?? B.SpanInit(NumNodes.Wide128, [.. Operands(ic).Select(x => K.W(NumericRenderer.AlignNode(x, x.Scale)))]);
        EmitExpr scales = lists.ArgArray(ic, 0, NumNodes.Int, a => Int(num.AsNum(a, NumericArgument).Scale)) ?? IntSpan(Operands(ic).Select(x => x.Scale));
        return (vals, scales, s);
    }

    /// <summary>The UTC offset in minutes of FORMATTED-TIME (argument-3) and FORMATTED-DATETIME (argument-4). An
    /// omitted offset IS 0: §2023:15.41.3 AR6 / §2023:15.40.3 AR7 evaluate the function "as though 0 were specified", so the
    /// runtime gets one value on one path whether the program wrote it or not (a separate "has
    /// offset" flag skipped the UTC adjustment for the omitted form only, and the two forms disagreed on the leap
    /// second).</summary>
    internal EmitExpr OffsetMinutesArg(BoundIntrinsicCall ic, int index) =>
        ic.Args.Count > index ? ArgInt(ic.Args[index]) : Lng(0);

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
    internal static (EmitExpr Expr, int Scale) SecondsArg(NumX x)
    {
        x = NumericRenderer.DeU(x);
        // ⛔ BOTH LANDINGS ROUND TOWARD NEGATIVE INFINITY AND NEVER RAISE: the consumers screen the
        // landed value against §2023:7.3.17.4's [0, 86 400) / [0, 86 401), and a landing that truncated a tiny negative to
        // zero (or raised a size error for a huge one) answered that screen before it could. DateTimeFunctions.SecondsOfReal
        // / SecondsOfDec preserve membership in the form; the fixed-point arm below is exact at its own scale.
        if (x.Carrier is Binary64Carrier) return (N.StaticUnfolded(nameof(DateTimeFunctions), nameof(DateTimeFunctions.SecondsOfReal), x.Node), 9);
        if (x.Carrier is SdidiCarrier) return (N.StaticUnfolded(nameof(DateTimeFunctions), nameof(DateTimeFunctions.SecondsOfDec), x.Node), 18);
        return (x.Node, x.Scale);
    }

    /// <summary>A numeric-kind argument inside the STRING channel, rendered by the ONE
    /// <see cref="NumericRenderer"/> under <see cref="ReceiverContext.None"/> — a string-channel render has no
    /// numeric receiver, exactly the Step-3 default-receiver convention (DESIGN-codegen-backend §2.5). The
    /// renderer's public entries save/restore the ambient receiver, so this re-entrant call cannot go stale.</summary>
    /// <remarks>INTAKE(EXACT) — the STRING channel's numeric intake, under <see cref="ReceiverContext.None"/> — a text context has no numeric receiver to derive a landing from.</remarks>
    internal NumX ArgNum(BoundOperand op) => num.AsNum(op, ReceiverContext.None);

    /// <summary>An integer-kind argument inside the STRING channel (CHAR / BASE-CONVERT / the formatted
    /// date-time offsets) — the same (long) truncation the numeric channel's <see cref="IntArg"/> applies.</summary>
    /// <remarks>INTAKE(INTEGRAL) — the STRING channel's integer intake — the same scale-0 truncation <see cref="IntArg"/> applies.</remarks>
    internal EmitExpr ArgInt(BoundOperand op) => FunctionIntegerIntake.AsInt(ArgNum(op));

    /// <summary>The scales beside a selection body's values.</summary>
    private static EmitExpr IntSpan(IEnumerable<int> values) => B.SpanInit(NumNodes.Int, [.. values.Select(Int)]);
}
