// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>The receiver facts an expression's lanes depend on (numeric design D16 and D2): a floating-point receiver takes every
/// operation onto binary64, the receiver's scale sets a nested quotient's working scale, and a floating-point numeric-edited receiver
/// makes every quotient a final one. <see cref="KeepsSignificance"/> is an argument a floating-point receiver takes the function's value
/// of (<see cref="NumericLanes.ArgumentKeepsSignificance"/>): a quotient in it that may not terminate is final.
/// <see cref="Argument"/> is an expression with no receiver: an intrinsic function's argument at an integer position as the type 6
/// classifier reads it.</summary>
internal readonly record struct LaneContext(ArithmeticMode Arithmetic, bool FloatReceiver, int ReceiverScale, bool FloatEdited,
    bool KeepsSignificance = false)
{
    public static LaneContext Argument(ArithmeticMode arithmetic) => new(arithmetic, false, 0, false);

    /// <summary>⛔ THE CONTEXT OF A FUNCTION'S ARGUMENT AT <paramref name="integerPosition"/> RENDERED IN THIS ONE, the bound twin of
    /// <c>NumericRenderer.ArgumentReceiver</c>: no floating-point receiver facts, the same scale, and
    /// significance by the one rule <see cref="NumericLanes.ArgumentKeepsSignificance"/> over this context's floating-point receiver (a
    /// binary64 one or an edited one) or its own significance.</summary>
    public LaneContext ArgumentContext(bool integerPosition) => this with
    {
        FloatReceiver = false, FloatEdited = false,
        KeepsSignificance = NumericLanes.ArgumentKeepsSignificance(FloatReceiver || FloatEdited || KeepsSignificance, integerPosition),
    };

    /// <summary>Is a quotient by <paramref name="divisor"/> in this context the final one (<see cref="NumericLanes.QuotientIsFinal"/>)?</summary>
    public bool FinalQuotient(BoundExpr divisor) =>
        NumericLanes.QuotientIsFinal(FloatEdited, KeepsSignificance, NumericLanes.TerminatesWithinGuardDigits(divisor));

    public bool DecimalEngine => ArithmeticModes.IsDecimalEngine(Arithmetic);
}

/// <summary>⛔ THE CARRIER AN INTRINSIC FUNCTION'S ARGUMENT INTAKE READS A VALUE ON: the question the bind-time
/// prediction of a function's returned value (<see cref="FunctionValueLane"/>) asks of each argument, and the delivery of a statement's
/// value to a floating-point receiver (<see cref="FunctionValueLane.DeliversByNearest"/>) asks of that value. Its <see cref="Lane"/> is one
/// of <see cref="NumericLane.Scaled"/>, <see cref="NumericLane.Sdidi"/>, <see cref="NumericLane.Binary64"/> and
/// <see cref="NumericLane.Approximation"/>, the lane law (<see cref="NumericLanes.Combine"/>, <see cref="NumericLanes.Power"/>) evaluated
/// over the operands' intake carriers and LOWERED as the intake (<c>IntrinsicRenderer.RawArg</c>) lowers a run-time-scaled exact value to
/// its SDIDI image. It tracks no digits, so an operation over two operands on the Int128 lane is read as exact however wide its result:
/// the renderer's wide arm (<c>RenderWide</c>) precedes its SDIDI-argument arm for a function that has one, and past the wide form's 77 digits (<see cref="IntrinsicCarrierRules.WideWork"/>) that arm forms the value on the run-time-scaled
/// exact form, still exact. <see cref="Integral"/> is the scale-0 fact the exact power and a §2023:15.3 type-6 position ask, and
/// <see cref="Aligned"/> the digit bound a cross-aligning function reads (<see cref="IntrinsicCarrierRules.AlignmentMayLeaveCarrier"/>).
/// <para><c>Significance</c>: an SDIDI value into which a final quotient of an argument that keeps significance went
/// (<see cref="NumericLanes.QuotientIsFinal"/>): an approximation, never the exact value a floating-point literal or NUMVAL's parse is.</para>
/// <para><c>Approximation</c>: an SDIDI value that is an approximation of an exact value, the one fact the delivery to a floating-point
/// receiver asks: one with <c>Significance</c>, an SDIDI quotient whose divisor may not terminate (<c>NUMVAL (X) / 3</c>), and every
/// operation and function value into which one went.</para></summary>
internal readonly record struct IntakeCarrier(NumericLane Lane, bool Integral = false, IntrinsicCarrierRules.AlignedOperand? Aligned = null,
    bool Significance = false, bool Approximation = false)
{
    /// <summary>Is the value a binary64 (a float item's content or an engine's approximation)?</summary>
    public bool IsBinary64 => NumericLanes.IsBinary64(Lane);

    /// <summary>A value on the Int128 lane, an integer by value or not, with the digit bound the renderer states for it, if any.</summary>
    public static IntakeCarrier Exact(bool integral, IntrinsicCarrierRules.AlignedOperand? aligned = null) =>
        new(NumericLane.Scaled, integral, aligned);
}

/// <summary>⛔ THE LANE OF ONE BOUND NODE: the set of carriers the code generator may hold its value on
/// (one, wherever the node's facts decide it; several where a fact only the generator knows decides it: a function value's scale and
/// digit bound), and, where it is one exact-lane carrier the facts decide, its scale, its digit bound as the generator states it
/// (<c>NumX.Digits</c>, 0 = none stated) and its fraction precision (<c>NumX.Precision</c>). <see cref="Intake"/> is the same value as an
/// intrinsic function's argument intake reads it, with its approximation marks (one walk of the numeric leaves, one
/// carrier vocabulary).</summary>
internal readonly record struct NodeLane(IReadOnlySet<NumericLane> Lanes, bool Known, int Scale, int Digits, int? Precision)
{
    public static NodeLane Of(NumericLane lane, int scale = 0, int digits = 0, int? precision = null) =>
        new(new HashSet<NumericLane> { lane }, true, scale, digits, precision);

    public static NodeLane Any(params NumericLane[] lanes) => new(new HashSet<NumericLane>(lanes), false, 0, 0, null);

    /// <summary>The carrier the intrinsic intake reads the value on (<see cref="IntakeCarrier"/>); every arm of the walk states it.</summary>
    public IntakeCarrier Intake { get; init; }

    public NumericLane Single => Lanes.Single();

    /// <summary><c>NumX.FractionPrecision</c> of an exact-lane value: its precision, else its scale.</summary>
    public int FractionPrecision => Precision ?? Scale;

    /// <summary>Is the value an integer BY VALUE on the Int128 lane (<see cref="NumericLanes.IsIntegerByValue"/>), for certain?</summary>
    public bool IntegerByValue => Known && NumericLanes.IsIntegerByValue(Single, Scale);
}

internal static partial class NumericLanes
{
    private static readonly ConditionalWeakTable<BoundExpr, Dictionary<LaneContext, NodeLane>> Memo = new();

    /// <summary>⛔ THE LANE OF A NUMERIC NODE, ONE PURE FUNCTION OF THE BOUND NODE (the coordinator's ruling):
    /// the code generator asserts every rendered operation's carrier lies in it (<c>NumericRenderer.AssertLane</c>, an internal compiler
    /// error otherwise), the type 6 classifier bounds each intermediate's exactness by every lane in it, and the bind-time prediction of a
    /// function's value reads its arguments' <see cref="NodeLane.Intake"/>. Computed once per node and context. It states
    /// the generator's rules (<c>NumericRenderer.CombineCore</c>, <c>CombineAdditive</c>, <c>Multiply</c>, <c>Divide</c>, <c>Power</c>,
    /// <c>FieldNum</c>, <c>LiteralNum</c>) for a node that is not the final transfer of a statement.</summary>
    internal static NodeLane LaneOf(BoundExpr e, LaneContext ctx)
    {
        var byContext = Memo.GetOrCreateValue(e);
        lock (byContext)
        {
            if (byContext.TryGetValue(ctx, out var known)) return known;
        }
        var lane = e.Accept(new LaneWalk(ctx));
        lock (byContext) byContext[ctx] = lane;
        return lane;
    }

    /// <summary>The lane of an intrinsic function's ARGUMENT (an operand of the call), in the context the renderer gives it
    /// (<see cref="LaneContext.ArgumentContext"/>).</summary>
    internal static NodeLane LaneOf(BoundOperand o, LaneContext ctx) => o.Accept(new LaneWalk(ctx));

    /// <summary>⛔ THE ONE WALK OF THE NUMERIC LEAVES: a visitor over the same two interfaces <c>NumericRenderer</c>
    /// implements, so a bound node added tomorrow is a COMPILE error here as it is there. Each arm states the node's lanes and its intake
    /// carrier; <c>FunctionValueLaneDriftTests.EveryLaneWalkArm_DecidesTheApproximationMark</c> holds every arm to deciding the intake's
    /// approximation mark.</summary>
    private sealed class LaneWalk(LaneContext ctx) : IBoundExprVisitor<NodeLane>, IBoundOperandVisitor<NodeLane>
    {
        // ── Expressions ─────────────────────────────────────────────────────────────────────────────────────
        public NodeLane Visit(BoundNumLiteral n) => LiteralLane(n.Text, n.Carrier is not null, n.FunctionValue, ctx);
        public NodeLane Visit(BoundNumRef n) => PlaceLane(n.Place, tableAllOperand: false, ctx);
        public NodeLane Visit(BoundIndexRef n) => Counter;
        public NodeLane Visit(BoundLinageCounterRef n) => Counter;
        public NodeLane Visit(BoundReportCounterRef n) => Counter;
        public NodeLane Visit(BoundVaryingCounterRef n) => Counter;
        public NodeLane Visit(BoundOdoExtent n) => Counter;
        public NodeLane Visit(BoundPositionRead n) => Counter;
        public NodeLane Visit(BoundBinary n) => BinaryLane(n, ctx);
        public NodeLane Visit(BoundNegate n) => NegateLane(LaneOf(n.Operand, ctx), ctx);
        public NodeLane Visit(BoundPower n) => PowerLane(n, ctx);
        public NodeLane Visit(BoundIntrinsicCall n) => CallLane(n, ctx);
        public NodeLane Visit(BoundExprError n) => Whole;
        public NodeLane Visit(BoundUdfEvaluatedExpr n) => Whole;
        public NodeLane Visit(BoundHeldValue n) => HeldLane(n, ctx);

        // ── Operands (an intrinsic function's arguments) ────────────────────────────────────────────────────
        public NodeLane Visit(BoundNumericLiteral n) => LiteralLane(n.Text, n.Carrier is not null, n.FunctionValue, ctx);
        public NodeLane Visit(BoundFieldOperand n) => PlaceLane(n.Place, tableAllOperand: n.Place is TableAllPlace, ctx);
        public NodeLane Visit(BoundComputedOperand n) => LaneOf(n.Expr, ctx);
        public NodeLane Visit(BoundFigurative n) => Whole;
        public NodeLane Visit(BoundStringLiteral n) => Whole;   // an unsigned integer (Table 16)
        public NodeLane Visit(BoundOperandError n) => Whole;
        public NodeLane Visit(BoundAddressOperand n) => Whole;
        public NodeLane Visit(BoundCurrentRecord n) => Whole;
        public NodeLane Visit(BoundPredefinedNull n) => Whole;
        public NodeLane Visit(BoundAllLiteral n) => Whole;
        public NodeLane Visit(BoundBoolOperand n) => Whole;
    }

    /// <summary><c>NumericRenderer.Hold</c>: a held value is on the lane its expression was evaluated on, in the context the hold gives it and never the
    /// reader's. The intake's marks answer the reader: where an argument keeps significance (a floating-point receiver), a quotient that may not
    /// terminate is the approximation it is unheld, so the receiver takes it by round-to-nearest either way.</summary>
    private static NodeLane HeldLane(BoundHeldValue held, LaneContext ctx)
    {
        var hold = new LaneContext(held.NativeArithmeticOperation is true ? ArithmeticMode.Native : ctx.Arithmetic, false, held.WorkingScale, false);
        var lane = LaneOf(held.Source, hold);
        return ctx.KeepsSignificance ? lane with { Intake = LaneOf(held.Source, hold with { KeepsSignificance = true }).Intake } : lane;
    }

    /// <summary>An occurrence number, a counter, a position or an extent: an integer the run time holds in 8 bytes at most
    /// (<see cref="PicInfo.LongDigitBound"/>), never an approximation.</summary>
    private static NodeLane Counter => NodeLane.Of(NumericLane.Scaled, 0, PicInfo.LongDigitBound) with { Intake = IntakeCarrier.Exact(true) };

    /// <summary>A value that is an integer on the Int128 lane with no stated bound, never an approximation: an error node's stand-in, and an
    /// operand that decodes as an unsigned integer.</summary>
    private static NodeLane Whole => NodeLane.Of(NumericLane.Scaled) with { Intake = IntakeCarrier.Exact(true) };

    /// <summary><c>NumericRenderer.Visit(BoundNumLiteral)</c> / <c>LiteralNum</c> / <c>EmitText.UnscaledLit</c>: a numeric literal of either
    /// notation is its exact scaled value, whose digit bound the ONE decomposition and the ONE bound reader the renderer's operand
    /// uses state (<see cref="NumericLiteral.TryUnscaledParts"/>, <see cref="NumericLiteral.UnscaledDigitBound"/>: leading zeros carry no
    /// magnitude). One the binder gave a binary carrier (<paramref name="floatCarrier"/>) is that binary64 value, as a floating-point item is, or, as a
    /// function's value (<paramref name="functionValue"/>) under standard-decimal arithmetic, the SDIDI it is contained in. A floating-point literal whose
    /// exponent places it past the Int128 lane (<see cref="LiteralLeavesScaledLane"/>) is the run-time-scaled exact value, or the SDIDI its
    /// operation converts it into under a decimal engine; the intake lowers it to the SDIDI. The intake reads the literal as written, whatever
    /// the receiver, and never as an approximation.</summary>
    private static NodeLane LiteralLane(string text, bool floatCarrier, bool functionValue, LaneContext ctx)
    {
        if (floatCarrier)
        {
            var held = functionValue && ctx.DecimalEngine && ctx.Arithmetic is not ArithmeticMode.Standard ? NumericLane.Sdidi : NumericLane.Binary64;
            return NodeLane.Of(held) with { Intake = new IntakeCarrier(held) };
        }
        bool integral = NumericLiteral.TryGetIntegerValue(text, out _);
        if (!NumericLiteral.TryUnscaledParts(text, out string digits, out int scale))
            return NodeLane.Of(NumericLane.Binary64) with { Intake = IntakeCarrier.Exact(integral) };
        if (LiteralLeavesScaledLane(text, scale))
            return NodeLane.Of(ctx.DecimalEngine ? NumericLane.Sdidi : NumericLane.Exact, precision: Math.Max(0, scale))
                with { Intake = new IntakeCarrier(NumericLane.Sdidi) };
        int bound = NumericLiteral.UnscaledDigitBound(digits);
        return NodeLane.Of(NumericLane.Scaled, scale, bound)
            with { Intake = IntakeCarrier.Exact(integral, new IntrinsicCarrierRules.AlignedOperand(bound, scale, false)) };
    }

    /// <summary><c>NumericRenderer.FieldNum</c> / <c>ReadOf</c> / <c>WindowedNode</c>: a floating-point ITEM is a binary64 (the
    /// approximation it was, for a frozen float-family value), a floating-point numeric-EDITED sender de-edits onto the SDIDI
    /// or the Int128 lane, and every other numeric item is an exact scaled value (a reference-modified result and a group decode as an
    /// unsigned integer). <paramref name="tableAllOperand"/> is the <c>table(ALL)</c> argument of a cross-aligning call, whose element count
    /// is unknown.</summary>
    private static NodeLane PlaceLane(Place p, bool tableAllOperand, LaneContext ctx)
    {
        // ⛔ THE LANES READ NO STORAGE DECISION (StoreAsImage is laid out after binding): a numeric item's read states its description's
        // scale and digit bound whether storage holds it as a field or an image (NumericRenderer.WindowedNode states them too); an edited
        // item is de-edited onto the SDIDI or the Int128 lane by how it is stored, so both are allowed. The intake reads the decision
        // (ItemIntake).
        if (p is TableAllPlace all) return PlaceLane(all.Element, tableAllOperand, ctx);
        if (p is RefModPlace) return Whole;
        var lane = p.Item.Pic switch
        {
            null => NodeLane.Of(NumericLane.Scaled),
            { IsFloat: true } => NodeLane.Of(NumericLane.Binary64),
            { Category: PicCategory.NumericEdited, IsFloatEdited: true } => NodeLane.Any(NumericLane.Sdidi, NumericLane.Scaled),
            { Category: PicCategory.NumericEdited } or { LocaleEdit: not null } => NodeLane.Any(NumericLane.Scaled),
            { Category: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } => NodeLane.Of(NumericLane.Scaled),
            { } pic => NodeLane.Of(NumericLane.Scaled, pic.Scale, pic.UnscaledDigitBound),
        };
        return lane with { Intake = p.DenotedItem is null ? IntakeCarrier.Exact(true) : ItemIntake(p.Item, tableAllOperand) };
    }

    /// <summary>The intake carrier of a data item read as a value, never an approximation of an exact one: the renderer states the digit
    /// bound of an exact numeric item it reads as a value (a windowed or image-decoded read states none) at the picture's scale, and an
    /// item is an integer BY VALUE when its scale is 0 or below (a P-scaled item is one).</summary>
    private static IntakeCarrier ItemIntake(DataItem item, bool tableAllOperand)
    {
        if (item.Pic is not { } pic) return IntakeCarrier.Exact(true);
        if (pic.IsFloat) return new IntakeCarrier(NumericLane.Binary64);
        if (!item.StoreAsImage && pic is { Category: PicCategory.NumericEdited, IsFloatEdited: true }) return new IntakeCarrier(NumericLane.Sdidi);
        IntrinsicCarrierRules.AlignedOperand? bound = !item.StoreAsImage && pic.Category is PicCategory.Numeric
            ? new IntrinsicCarrierRules.AlignedOperand(pic.UnscaledDigitBound, pic.Scale, tableAllOperand)
            : null;
        return IntakeCarrier.Exact(IsIntegerByValue(NumericLane.Scaled, pic.ReceiverScale()), bound);
    }

    /// <summary>A function value: the carrier the bind-time prediction gives it (<see cref="FunctionValueLane.Of"/>, from the call's catalog
    /// facts and the intake carriers of its arguments), its scale and digit bound the code generator's alone. An exact value may be on the
    /// Int128 lane or its wide and run-time-scaled forms.
    /// <para>⛔ The prediction reads the arguments in the context the renderer gives them (<see cref="LaneContext.ArgumentContext"/>), and is the one decider of the call's family: <c>IntrinsicRenderer.RenderNum</c> takes the float lane exactly
    /// when <see cref="FunctionValueLane.IsBinary64"/> says so.</para></summary>
    private static NodeLane CallLane(BoundIntrinsicCall call, LaneContext ctx)
    {
        var intake = FunctionValueLane.Of(call, ctx);
        var lane = ctx.DecimalEngine
            ? NodeLane.Any(NumericLane.Scaled, NumericLane.Wide, NumericLane.Exact, NumericLane.Sdidi)
            : intake.Lane switch
            {
                NumericLane.Scaled => NodeLane.Any(NumericLane.Scaled, NumericLane.Wide, NumericLane.Exact),
                NumericLane.Sdidi => NodeLane.Any(NumericLane.Sdidi, NumericLane.Exact, NumericLane.Wide, NumericLane.Scaled),
                var single => NodeLane.Of(single),
            };
        return lane with { Intake = intake };
    }

    /// <summary><c>NumericRenderer.Visit(BoundNegate)</c> / <c>Negate</c>: the digit law's form (<see cref="Negation"/>; an unsigned-wide value under a decimal
    /// engine enters the SDIDI), and so is the intake carrier, marks and all.</summary>
    private static NodeLane NegateLane(NodeLane o, LaneContext ctx) =>
        !o.Lanes.Contains(NumericLane.Scaled) ? o
        : ctx.DecimalEngine ? new(new HashSet<NumericLane>(o.Lanes) { NumericLane.Sdidi }, false, 0, 0, null) { Intake = o.Intake }
        : o.Known ? Lane(Negation(Facts(o))) with { Intake = o.Intake }
        : new(new HashSet<NumericLane>(o.Lanes) { NumericLane.Wide }, false, 0, 0, null) { Intake = o.Intake };

    /// <summary>A binary operation: its lanes (<see cref="BinaryLane(NodeLane, char, NodeLane, LaneContext, bool)"/>) and its intake carrier
    /// (<see cref="BinaryIntake"/>), over the operands' lanes in this context.</summary>
    private static NodeLane BinaryLane(BoundBinary b, LaneContext ctx)
    {
        NodeLane l = LaneOf(b.Left, ctx), r = LaneOf(b.Right, ctx);
        bool finalQuotient = b.Op == '/' && ctx.FinalQuotient(b.Right);
        return BinaryLane(l, b.Op, r, ctx, finalQuotient) with { Intake = BinaryIntake(l.Intake, b.Op, r.Intake, b.Right, finalQuotient) };
    }

    /// <summary><c>NumericRenderer.CombineCore</c> under NATIVE arithmetic as the intake reads its result, by the ONE lane rule
    /// (<see cref="Combine"/>) over the operands' intake carriers: a binary64 that is the engine's own
    /// approximation is lifted to the SDIDI beside operands that are not float ITEMS; an SDIDI operand takes the operation onto the SDIDI
    /// unless a binary64 is also present (D16: the float lane keeps precedence); otherwise the operation is exact, an integer when both
    /// operands are and it is no quotient. A quotient the context makes final (<see cref="QuotientIsFinal"/>) is the SDIDI's, an
    /// approximation that keeps significance; an SDIDI quotient whose divisor may not terminate is an approximation of its own; and the
    /// result carries the marks of its operands (<see cref="Marked"/>).</summary>
    private static IntakeCarrier BinaryIntake(IntakeCarrier left, char op, IntakeCarrier right, BoundExpr divisor, bool finalQuotient)
    {
        var combined = Combine(left.Lane, right.Lane, floatReceiver: false, decimalEngine: false) switch
        {
            NumericLane.Sdidi => new IntakeCarrier(NumericLane.Sdidi, Integral: left.Integral && right.Integral && op != '/'),
            NumericLane.Binary64 or NumericLane.Approximation => new IntakeCarrier(NumericLane.Binary64),
            _ => IntakeCarrier.Exact(left.Integral && right.Integral && op != '/'),
        };
        if (op == '/' && combined.Lane == NumericLane.Scaled && finalQuotient)
            return new IntakeCarrier(NumericLane.Sdidi, Significance: true, Approximation: true);
        var marked = Marked(combined, left, right);
        return marked.Lane == NumericLane.Sdidi && op == '/' && !TerminatesWithinGuardDigits(divisor)
            ? marked with { Approximation = true }
            : marked;
    }

    /// <summary>⛔ THE MARKS OF A VALUE COMPUTED FROM <paramref name="inputs"/>: an SDIDI result is an
    /// approximation (and keeps significance) when any input is one, through every node kind (a binary operation, a negation, a power;
    /// a function, in <see cref="FunctionValueLane.Of"/>), so the delivery to a floating-point receiver
    /// (<see cref="FunctionValueLane.DeliversByNearest"/>) sees it however it was reached: <c>ABS ((A / 3 * 3) ** 2)</c> lost the mark at
    /// the power and landed 48.99999999999999 by truncation.</summary>
    private static IntakeCarrier Marked(IntakeCarrier result, params IntakeCarrier[] inputs) =>
        result.Lane != NumericLane.Sdidi ? result
        : result with
        {
            Significance = result.Significance || inputs.Any(i => i.Significance),
            Approximation = result.Approximation || inputs.Any(i => i.Approximation),
        };

    /// <summary>One binary operation over operands that may each be on several lanes: the union of the single-lane answers.</summary>
    private static NodeLane BinaryLane(NodeLane l, char op, NodeLane r, LaneContext ctx, bool finalQuotient)
    {
        if (ctx.DecimalEngine) return NodeLane.Of(NumericLane.Sdidi);
        if (l.Known && r.Known) return Binary(l, op, r, ctx, finalQuotient);
        var lanes = new HashSet<NumericLane>();
        foreach (var a in l.Lanes)
            foreach (var b in r.Lanes)
                lanes.UnionWith(Binary(Unknown(a, l), op, Unknown(b, r), ctx, finalQuotient).Lanes);
        return new(lanes, false, 0, 0, null);
    }

    private static NodeLane Unknown(NumericLane lane, NodeLane of) => of.Known ? of : new(new HashSet<NumericLane> { lane }, false, 0, 0, null);

    /// <summary><c>NumericRenderer.CombineCore</c> over two operands on one lane each.</summary>
    private static NodeLane Binary(NodeLane l, char op, NodeLane r, LaneContext ctx, bool finalQuotient)
    {
        var (a, b) = (l.Lanes.Single(), r.Lanes.Single());
        var lane = Combine(a, b, ctx.FloatReceiver, decimalEngine: false);
        bool known = l.Known && r.Known;
        switch (lane)
        {
            case NumericLane.Binary64:
                return NodeLane.Of(NumericLane.Binary64);
            case NumericLane.Sdidi:
                return NodeLane.Of(NumericLane.Sdidi);
            case NumericLane.Exact when a is NumericLane.Exact || b is NumericLane.Exact || Lifted(a) is NumericLane.Sdidi
                || Lifted(b) is NumericLane.Sdidi:
                // ExactBinary / ExactQuotient; a final quotient (a floating-point edited receiver) is the SDIDI.
                return op == '/' && finalQuotient ? NodeLane.Of(NumericLane.Sdidi) : NodeLane.Of(NumericLane.Exact);
        }
        // CombineNative: the Int128 lane and its wide form, decided by the digit bounds (the ONE exact-lane digit law).
        if (!known) return NodeLane.Any(NumericLane.Scaled, NumericLane.Wide, NumericLane.Exact);
        return op switch
        {
            '+' or '-' => Lane(Additive(Facts(l), Facts(r))),
            '*' => Lane(Product(Facts(l), Facts(r))),
            '/' => finalQuotient ? NodeLane.Of(NumericLane.Sdidi) : Lane(NestedQuotient(Facts(l), Facts(r), ctx.ReceiverScale)),
            _ => l,
        };
    }

    /// <summary>The digit law's facts of a node on one known exact lane (the Int128 lane or the wide form).</summary>
    private static ExactFacts Facts(NodeLane x) => new(x.Single, x.Scale, x.Digits, x.Precision);

    /// <summary>The node lane of the digit law's answer.</summary>
    private static NodeLane Lane(ExactFacts x) => NodeLane.Of(x.Lane, x.Scale, x.Digits, x.Precision);

    /// <summary>A power: its lanes (<see cref="PowerLanes"/>) and its intake carrier, the ONE power rule (<see cref="Power"/>) over the
    /// intake carriers of its base and exponent, LOWERED as the intake lowers it (the exact power, past or within the Int128 window, is the
    /// SDIDI operand the renderer's SDIDI-argument arm takes), with the marks of both (<see cref="Marked"/>).</summary>
    private static NodeLane PowerLane(BoundPower pw, LaneContext ctx)
    {
        IntakeCarrier b = LaneOf(pw.Base, ctx).Intake, e = LaneOf(pw.Exp, ctx).Intake;
        // An exact exponent known to be an integer (FUNCTION FACTORIAL (N)) is the exact power whatever carries it (CobolExact.PowReal).
        var power = Power(b.Lane, e is { Lane: NumericLane.Sdidi, Integral: true } ? NumericLane.Scaled : e.Lane, e.Integral, decimalEngine: false) switch
        {
            NumericLane.Exact => new IntakeCarrier(NumericLane.Sdidi),
            var lane => new IntakeCarrier(lane),
        };
        return PowerLanes(pw, ctx) with { Intake = Marked(power, b, e) };
    }

    /// <summary><c>NumericRenderer.Visit(BoundPower)</c> / <c>Power</c> (a node that is not the final transfer).</summary>
    private static NodeLane PowerLanes(BoundPower pw, LaneContext ctx)
    {
        if (ctx.DecimalEngine) return NodeLane.Of(NumericLane.Sdidi);
        // An integer-valued literal base or exponent is read as a scale-0 Int128 operand with no stated bound (IntegerValuedLiteral).
        var b = NumericLiteral.TryGetIntegerValue((pw.Base as BoundNumLiteral)?.Text ?? "", out _) ? NodeLane.Of(NumericLane.Scaled)
            : LaneOf(pw.Base, ctx);
        bool literalExponent = pw.Exp is BoundNumLiteral el && NumericLiteral.TryGetIntegerValue(el.Text, out _);
        var e = literalExponent ? NodeLane.Of(NumericLane.Scaled) : LaneOf(pw.Exp, ctx);
        Int128? n = pw.Exp is BoundNumLiteral nl && NumericLiteral.TryGetIntegerValue(nl.Text, out Int128 v) ? v : null;
        var lanes = new HashSet<NumericLane>();
        foreach (var bl in b.Lanes)
            foreach (var elane in e.Lanes)
            foreach (bool integerScale in e.Known ? [e.Scale <= 0] : new[] { true, false })
            {
                // The exponent enters lowered (a wide or run-time exact value has no power form: it is the SDIDI); it is an integer by
                // value when it stays on the Int128 lane at scale 0 or below (IsIntegerByValue), which only a known scale decides.
                var lowered = elane is NumericLane.Wide or NumericLane.Exact ? NumericLane.Sdidi : elane;
                bool integer = IsIntegerByValue(lowered, integerScale ? 0 : 1);
                var baseLane = bl;
                if (!(baseLane is NumericLane.Wide or NumericLane.Exact) || !integer)
                    baseLane = baseLane is NumericLane.Wide or NumericLane.Exact ? NumericLane.Sdidi : baseLane;
                // The power's lane is the ONE rule's (NumericLanes.Power), as the renderer dispatches on it.
                var lane = Power(baseLane, lowered, integer, decimalEngine: false);
                if (lane == NumericLane.Exact)
                {
                    // The literal arm: a positive literal exponent over an Int128-lane or wide base with a stated bound is wide (the base
                    // itself for 1); every other integer power is the run-time exact power.
                    if (n is { } k && b.Known && LiteralPower(new ExactFacts(baseLane, b.Scale, b.Digits, b.Precision), k) is { } literal)
                        lanes.Add(literal.Lane);
                    else if (n is { } k1 && k1 >= 1 && !b.Known && baseLane is NumericLane.Scaled or NumericLane.Wide)
                        lanes.UnionWith([baseLane, NumericLane.Wide, NumericLane.Exact]);
                    else lanes.Add(NumericLane.Exact);
                    continue;
                }
                // A non-integer power over a run-time exact operand is formed in that carrier; any other is the engine's binary64.
                lanes.Add(bl == NumericLane.Exact || elane == NumericLane.Exact ? NumericLane.Exact : lane);
            }
        if (lanes.Count == 1 && lanes.Single() == NumericLane.Wide && n is { } m && b.Known && m > 1
            && LiteralPower(Facts(b), m) is { } power)
            return Lane(power);
        if (lanes.Count == 1 && n == 1 && b.Known && lanes.Single() == b.Single) return b;
        return lanes.Count == 1 && lanes.Single() is not (NumericLane.Scaled or NumericLane.Wide)
            ? NodeLane.Of(lanes.Single())
            : new(lanes, false, 0, 0, null);
    }
}
