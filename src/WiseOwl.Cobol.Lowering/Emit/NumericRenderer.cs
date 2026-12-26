// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// Renders a bound numeric expression / operand to a scale-tracked native-integer C# expression (<see cref="NumX"/>).
/// COBOL fixed-point arithmetic operates on the algebraic value regardless of representation (ISO §2023:8.8.1): operands
/// are unscaled longs carrying their scale, the renderer aligns scales for ±, adds them for ×, and computes a
/// quotient at the RECEIVER's working scale (<see cref="ReceiverContext.Scale"/> — P7 Step 3: the receiver
/// travels by parameter into every public entry, never mutable context state) for ÷. The receiver's store
/// (truncation / capacity) is applied later by <c>FixedPointStore.Store</c>.
/// </summary>
internal sealed partial class NumericRenderer(EmitContext ctx, EcState ecState) : IBoundExprVisitor<NumX>, IBoundOperandVisitor<NumX>
{
    /// <summary>The kernels over the builder every numeric node is made by (nodes are builder-independent: a builder only allocates identities and stamps the family).</summary>
    private static NumNodes K => NumNodes.Shared;

    /// <summary>The family scope every node of the numeric expressions is made in.</summary>
    private static EmitBuilder.FamilyScope Numeric() => K.B.Family(EmitFamily.NumericExpressions);

    /// <summary>⛔ THE CHECKED-KERNEL DECISION IS PER CONDITION NAME: the size error conditions this
    /// render TAKES. A render under an ON SIZE ERROR phrase (<c>_rcv.Checks</c>, threaded by ArithmeticEmitter) takes
    /// <see cref="SizeChecks.All"/>; a RECEIVER-LESS render (a condition, an argument, a subscript, …) takes the names
    /// the statement it sits in enables (<see cref="EcState.EnabledChecks"/>); an arithmetic statement's own renders take
    /// the names it enables. §2023:14.6.13.1.1: a condition is raised "if checking for an exception condition is enabled",
    /// its NOTE 3 "An exception condition is set to exist only if checking for that condition is enabled" — so a kernel
    /// that raises EC-SIZE-OVERFLOW is chosen only where EC-SIZE-OVERFLOW is taken, and every other name takes the
    /// not-enabled disposition, the unchecked kernel's value (§2023:14.6.13.1.3 GR8; docs/CONFORMANCE.md DOC-A.1-70). The
    /// family is more than one question: checking enabled for EC-SIZE-TRUNCATION alone must not raise EC-SIZE-OVERFLOW from
    /// <c>IF WS-D * WS-D &gt; 0</c> and end the run unit.</summary>
    private SizeChecks Taken => TakenFor(_rcv);

    /// <summary><see cref="Taken"/> for an explicit receiver context — the final transfer of an exact wide value
    /// (<see cref="Settle"/>) is checked by the receiver it lands in, which a per-receiver settle names itself.</summary>
    private SizeChecks TakenFor(in ReceiverContext rcv) =>
        rcv.Checks | (rcv.Receiverless ? ecState.EnabledChecks : SizeChecks.None);

    /// <summary>Does the render take the CHECKED LANDING — the form that refuses a value its receiver cannot hold
    /// (EC-SIZE-TRUNCATION, §2023:14.7.5 no-phrase rule 4) instead of storing its low-order digits? (<see cref="Taken"/>
    /// has <see cref="SizeChecks.Truncation"/>.)</summary>
    internal bool CheckedLanding => LandingTaken(_rcv);

    private bool LandingTaken(in ReceiverContext rcv) => (TakenFor(rcv) & SizeChecks.Truncation) != 0;

    /// <summary>The C# source of the <see cref="SizeChecks"/> a binary64 operator is given, or null when the render takes
    /// neither range condition and the operator stays the bare IEEE one. In the report compose's CHECKED twin it is the
    /// PRESENTING statement's enablement, read at run time (<see cref="EcState.ComposeSizeChecking"/>).</summary>
    private EmitExpr? RangeChecks => RangeChecksOf(SizeChecks.Range);

    /// <summary><see cref="RangeChecks"/> restricted to the conditions <paramref name="raised"/> a kernel can raise: the
    /// scaled <see cref="Int128"/> carrier's sum raises EC-SIZE-OVERFLOW alone, so a render that takes only
    /// EC-SIZE-UNDERFLOW leaves it the bare operator.</summary>
    private EmitExpr? RangeChecksOf(SizeChecks raised)
    {
        using var scope = Numeric();
        if (_rcv.Receiverless && ecState.ComposeSizeChecking.Over(false)) return K.RuntimeChecks();
        var taken = Taken & raised;
        return taken == SizeChecks.None ? null : K.Checks(taken);
    }

    /// <summary>The unit context the renderer builds for, for the function renderers that read a place tree through it.</summary>
    internal EmitContext Context => ctx;

    /// <summary>How the run time is told where a function's arguments are read.</summary>
    internal ArgumentConditions Arguments => new(ctx, ecState);

    /// <summary>The intrinsic-function render dispatch (ISO §15; IntrinsicRenderer.cs) — created lazily because
    /// the two renderers are mutually recursive (an intrinsic renders its numeric arguments through THIS).</summary>
    internal IntrinsicRenderer Intrinsics => _intrinsics ??= new IntrinsicRenderer(ctx, this);
    private IntrinsicRenderer? _intrinsics;

    /// <summary>The EMITTING unit's own DECIMAL-POINT IS COMMA mode (§2023:12.3.7.4 GR14 a; a contained program inherits it,
    /// §2023:12.3.4 GR1) — for what the unit ITSELF evaluates and spells, never for an item's PICTURE (that is
    /// <c>PicInfo.DecimalPointIsComma</c>, and <c>DecimalPointModeDriftTests</c> holds the line): the
    /// literal-form text image of a numeric function's returned value.</summary>
    internal bool UnitDecimalPointIsComma => ctx.Data.Configuration.DecimalPointIsComma;

    // Render/AsNum dispatch through the generated exhaustive visitors (PHASE-07 Step 6d): every BoundExpr / BoundOperand
    // leaf has a Visit below, so a new leaf is a COMPILE error here — the former loud `_ =>` defaults are gone.

    // ── The receiver context (P7 Step 3). Every PUBLIC entry REQUIRES the caller's ReceiverContext and
    // stores it here; the private Visit recursion reads the field. The generated single-arg visitors cannot
    // thread a parameter (Accept<T> has no TArg), and one render tree serves exactly ONE receiver — the context
    // is constant across the recursion — so a freshly-assigned-at-every-entry field is equivalent to a
    // parameter: the H1 hazard (a render inheriting the PREVIOUS statement's receiver) is impossible because no
    // entry exists that does not take the context. (DESIGN-codegen-backend §2.5, updated for the landed
    // generated visitor.) ──
    private ReceiverContext _rcv = ReceiverContext.None;

    /// <summary>The §2023:14.6.13.2 EXEMPT-CONTEXT of the sending reads in the sub-tree being rendered
    /// (<see cref="SendingRef"/> — the clause's exemption table as a value). The two sending-read
    /// chokepoints in <see cref="ReadOf"/> ask it per rule: a float read emits the raw
    /// <c>(double)(Read(p))</c> instead of <c>CobolFloat.Sending(…)</c> when the context is exempt from rule 3
    /// (class/sign condition, same-usage MOVE, VALIDATE), and a FIXED-POINT windowed read emits the raw
    /// <c>ParseImage</c> instead of <c>ParseImageSending</c> when it is exempt from rule 2 (class condition,
    /// VALIDATE — a sign condition and a same-usage MOVE are NOT exempt there).
    /// <para>Re-entrant save/restore (like <see cref="_rcv"/>): propagates through the direct <c>.Accept</c>
    /// recursion of the exempt operand, and resets to <see cref="SendingRef.Normal"/> at a fresh
    /// <see cref="Render"/>/<see cref="AsNum"/> entry (an intrinsic argument read is a non-exempt reference —
    /// the narrow reading of the exemptions).</para></summary>
    private SendingRef _sending = SendingRef.Normal;

    /// <summary>True while rendering a division node whose quotient is transferred DIRECTLY to a single resultant
    /// identifier — the "final transfer" of §2023:14.7.7 GR3 NOTE 1. Set by the emit sites that own that transfer
    /// (a single-receiver COMPUTE RHS, a DIVIDE top-level division); an outermost division computes at the
    /// receiver's scale + ROUNDED mode in one exact step. A division NESTED inside a larger expression is NOT the
    /// final transfer (ROUNDED applies only to that final transfer, §2023:14.7 NOTE 1; PROHIBITED tests only the
    /// resultant identifier, §2023:14.7.4.3 GR7), so it always computes at the D2 guard scale with TRUNCATION — never
    /// inheriting the receiver's mode. Re-entrant save/restore like <see cref="_rcv"/>; <see cref="Visit(BoundBinary)"/>
    /// clears it for a node's children (they are never the final transfer) and restores it for the node's own
    /// combine. The OLD <c>ds == _rcv.Scale</c> heuristic in <see cref="Divide"/> was a wrong proxy for this — it
    /// let a nested integer-operand division inherit PROHIBITED (spurious size error) and let a multi-receiver root
    /// division miss PROHIBITED (CA5).</summary>
    private bool _outermost = false;

    /// <summary>The receiver of the render currently in progress — read by the mutually-recursive
    /// <see cref="IntrinsicRenderer"/> (an intrinsic's working scale/mode derive from the SAME receiver).</summary>
    internal ReceiverContext Receiver => _rcv;

    /// <summary>⛔ THE CONTEXT AN INTRINSIC FUNCTION ARGUMENT IS EVALUATED IN, AT EVERY POSITION (every <c>num.AsNum</c> of an argument in the function renderers passes it):
    /// the statement's receiver
    /// with none of its floating-point facts, at its scale. An argument is an arithmetic expression of its own, evaluated "individually"
    /// (§2023:8.4.3.2.4 GR2), whose value is the function's input and never the resultant's, so its evaluation technique is decided by
    /// its own operands (an argument that renders as floating-point takes binary64 by DOC-A.1-92b) and never by the receiver's usage. A
    /// COMP-2 resultant took the argument of <c>COMPUTE F = FUNCTION MOD ((Y * 100 - X * 10.25) * 4, 1000)</c> onto binary64 and stored
    /// 672 for 41 (an integer position), and <c>FUNCTION REM</c>'s numeric argument-1 the same; the
    /// receiver then takes the function's value by the ordinary rules (<see cref="ReceiverContext.FloatLanding"/>; by the value's lane,
    /// <c>FunctionValueLane.DeliversByNearest</c>: an exact value lands in a binary64 receiver by its mode, truncation without ROUNDED, as
    /// <c>COMPUTE F2 = R</c> does, and an SDIDI approximation by round-to-nearest-even, so <c>COMPUTE F2 = FUNCTION ABS (A / 3)</c> stores
    /// 2.3333333333333335). The receiver's SCALE is kept: a nested
    /// quotient's working scale reads it (<c>CobolNum.NestedQuotientScale</c>), so <c>COMPUTE RR = FUNCTION ABS (A / 3)</c> into
    /// PIC 9V9(17) keeps all 17 places (<c>pb5891_argument_receiver_scale</c>). Under a FLOATING-POINT receiver, which has no
    /// fraction scale to give, an argument at a numeric position keeps significance instead (<see cref="ReceiverContext.KeepsSignificance"/>,
    /// <see cref="NumericLanes.ArgumentKeepsSignificance"/>): a quotient that may not terminate is the SDIDI's final quotient, 34
    /// significant digits at every magnitude (<see cref="NumericLanes.QuotientIsFinal"/>). <see cref="AssertLane"/> checks an argument's
    /// nodes in THIS context; the type 6 classifier reads <see cref="LaneContext.Argument"/> (scale 0) for the integer positions, which
    /// never keep significance. A larger receiver scale only widens a quotient's working scale, so a node the classifier sees on the
    /// Int128 lane may be wide here and an SDIDI operation beside it exact here, never the reverse: the renderer's lane is never less
    /// exact than the classifier's (<c>NumericLaneDriftTests.AnArgumentsLane_AtAReceiverScale_IsNeverLessExactThanAtScaleZero</c>).</summary>
    internal ReceiverContext ArgumentReceiver(bool integerPosition) => _rcv with
    {
        Real = false, FloatEdited = false, Single = false, FloatSignificandDigits = 0, FloatInSet = false,
        KeepsSignificance = NumericLanes.ArgumentKeepsSignificance(_rcv.ArgumentsKeepSignificance, integerPosition),
    };

    /// <summary>Whether the value now being rendered IS the value transferred to a single resultant identifier —
    /// <see cref="_outermost"/>, read by the mutually-recursive <see cref="IntrinsicRenderer"/>:
    /// a float returned value's quantization is the final transfer's rounding exactly when this is true, and
    /// <see cref="ReceiverContext.FloatLanding"/> is the one place that decides what follows from it).</summary>
    internal bool Outermost => _outermost;

    /// <summary>Render a bound numeric expression as a scaled long, computed FOR <paramref name="rcv"/>.
    /// Save/restore makes every public entry RE-ENTRANT (P7 Step 12): the instance string channel renders an
    /// intrinsic's numeric arguments under <see cref="ReceiverContext.None"/> MID-render, and the outer render
    /// must resume under its own receiver — the H1 staleness class stays closed by construction.</summary>
    public NumX Render(BoundExpr e, in ReceiverContext rcv, SendingRef sending = SendingRef.Normal, bool outermost = false,
                       bool keepWide = false)
    {
        using var arithmetic = ctx.InOperationArithmetic(e);   // an operation of its own renders by its own arithmetic
        using var scope = Numeric();
        var saved = _rcv;
        var savedEx = _sending;
        var savedOut = _outermost;
        using var unit = OpenUnit();
        _rcv = rcv;
        _sending = sending;
        _outermost = outermost;
        try
        {
            NumX x = e.Accept(this);
            if (outermost) x = Delivered(x, e, rcv);
            return unit.Evaluated(keepWide ? x : Settle(x, rcv, outermost));
        }
        finally { _rcv = saved; _sending = savedEx; _outermost = savedOut; }
    }

    /// <summary>⛔ THE VALUE OF <paramref name="e"/>, rendered in the context in force, as the binary64 or binary32 resultant <paramref name="resultant"/> takes it: a value that is an
    /// approximation of an exact one by round-to-nearest (<see cref="FunctionValueLane.DeliversByNearest"/>), every other as it is, for the resultant's own rounding.</summary>
    private NumX Delivered(NumX x, BoundExpr e, in ReceiverContext resultant) =>
        resultant.LandsAsBinary64 && x.Carrier is not Binary64Carrier && FunctionValueLane.DeliversByNearest(e, CurrentLaneContext) ? new NumX(RealOf(x), new Binary64Carrier()) : x;

    /// <summary>One initial evaluation's value <paramref name="x"/> of <paramref name="e"/>, rendered for the SET <paramref name="set"/> of resultants, as the final transfer to
    /// <paramref name="resultant"/>: what <see cref="Render"/> delivers where that resultant is the only one.</summary>
    public NumX SettleOfSet(NumX x, BoundExpr e, in ReceiverContext set, in ReceiverContext resultant)
    {
        using var arithmetic = ctx.InOperationArithmetic(e);
        var saved = _rcv;
        _rcv = set;
        try { return Settle(Delivered(x, e, resultant), resultant, outermost: true); }
        finally { _rcv = saved; }
    }

    /// <summary>⛔ SETTLE AN EXACT INTERMEDIATE (<see cref="WideCarrier"/>, and the run-time-scaled
    /// <see cref="ExactCarrier"/>) — THE ONE PLACE it leaves the renderer. Every public entry (<see cref="Render"/>, <see cref="AsNum"/>, <see cref="SumInto(Place, string, NumX, in ReceiverContext)"/>,
    /// <see cref="Combine"/>) calls it on its result, so no consumer ever dispatches on a carrier it does not know:
    /// <list type="bullet">
    ///   <item><b>The final transfer to ONE fixed-point resultant</b> (<paramref name="outermost"/>, a receiver that is
    ///         neither receiver-less nor floating-point) — the exact value is rounded ONCE, at that resultant's scale and
    ///         with its mode (<c>CobolWide.ToUnscaled</c>, the kernel <c>CobolDec.MulAtScale</c> shares): §2023:14.7.7 GR3 NOTE 1 gives
    ///         ROUNDED to the final transfer only, and the receiver's own rounding must see every digit.</item>
    ///   <item><b>The final transfer to a FLOAT receiver</b> (<paramref name="outermost"/>, <see cref="ReceiverContext.LandsAsBinary64"/>)
    ///         - the exact value is rounded ONCE into the binary64 or binary32 item by the receiver's mode, from ALL
    ///         its digits (<c>FloatResultant.FromExact</c>): by the resultant's store, or here for an argument crossing
    ///         (<see cref="ReceiverContext.UnderflowIsSizeError"/>). A float item's content selected by MAX keeps its 41-digit expansion to
    ///         the item, where the SDIDI's 34 digits (truncated) sat one binary64 below it.</item>
    ///   <item><b>The final transfer to a FLOATING-POINT NUMERIC-EDITED receiver</b> - its significand holds up to 36 digits
    ///         (§2023:13.18.40.3 SR15), past the SDIDI's 34, so the edit takes the exact value whole and rounds it once
    ///         (<c>FloatEdit.FormatFloatStoreExact</c>).</item>
    ///   <item><b>Anything else</b> (a receiver-less render, an intermediate with no transfer) - it is
    ///         lowered to the SDIDI by ROUND-TO-ODD (<see cref="LowerWide"/>), exactly the intermediate a nested product
    ///         was before the wide form existed, so whatever consumes it next rounds it in any mode as the exact value.</item>
    /// </list>
    /// A consumer that CAN use the exact form (a several-receiver COMPUTE's one initial evaluation and its root operation's operands,
    /// the operands of MULTIPLY / DIVIDE ... GIVING and of the in-place statements, a DIVIDE ... REMAINDER's senders and back-multiply,
    /// a relation, an intrinsic function's argument, the temporary DISPLAY shows, a MOVE's store) passes <c>keepWide</c> and settles
    /// it itself — at the receiver's final transfer, or by the former that owns it.</summary>
    public NumX Settle(NumX x, in ReceiverContext rcv, bool outermost)
    {
        using var scope = Numeric();
        if (outermost && rcv.LowOrderBits > 0 && x.Carrier is Binary64Carrier real && !StandardDecimal)
            return new NumX(K.FloatToScaledBits(x.Node, real.Approximate, rcv.Scale, rcv.Rounding, rcv.LowOrderBits), rcv.Scale);
        return x.Carrier is not (WideCarrier or ExactCarrier) ? SidiAtTransfer(x, rcv, outermost)
            : outermost && rcv.RoundsAtItsScale ? TransferWide(x, rcv.Scale, rcv.Rounding, LandingTaken(rcv), rcv.UnsignedWide, rcv.LowOrderBits)
            : outermost && rcv.LandsAsBinary64
                ? rcv.UnderflowIsSizeError is { } underflow
                    ? new NumX(K.ExactToBinary64(ExactOperandNode(x), rcv.Rounding, rcv.Single, LandingTaken(rcv), underflow), new Binary64Carrier())
                    : ExactWhole(x)   // the resultant's store makes the transfer
            : outermost && rcv is { Receiverless: false, FloatEdited: true } ? ExactWhole(x)   // the edit rounds the significand from every digit
            : LowerWide(x);
    }

    /// <summary>An exact intermediate (<see cref="WideCarrier"/> or <see cref="ExactCarrier"/>) on the run-time-scaled exact carrier with every digit, for a
    /// floating-point resultant's own transfer; every other value passes through.</summary>
    internal static NumX ExactWhole(NumX x) => x.Carrier is WideCarrier or ExactCarrier ? new NumX(ExactOperandNode(x), new ExactCarrier()) : x;

    /// <summary>⛔ THE TRANSFER OF AN ARITHMETIC EXPRESSION OF A STANDARD MODE. An expression of ONE operand is an operand of an arithmetic
    /// expression too (§2002:8.8.1.3.1, item 1's NOTE: "an arithmetic expression that contains only one operand and no operator. For example, IF (A = 1) and
    /// COMPUTE A = B"), so a fixed-point value the intermediate may not hold exactly (<see cref="StandardConversionRounds"/>) is converted into it before the
    /// transfer (§2023:8.8.1.5.2 GR1), as <see cref="DecOperandNode"/> converts it beside an operator.
    /// <para>§2002:8.8.1.3.1.3 situation 3 — a standard intermediate data item "being moved to a resultant-identifier for which the
    /// ROUNDED phrase has not been specified" is rounded to 31 digits first (<see cref="SidiRoundedNode"/>); with ROUNDED the receiver
    /// rounds the whole 32-digit item itself (§2002:14.6.3). Whether the phrase is written is <see cref="ReceiverContext.Rounded"/>,
    /// never the mode: ROUNDED MODE IS TRUNCATION is a written phrase whose mode is no phrase's (§2014:8.8.1.3.1.3.1 situation 3: "for
    /// which the ROUNDED phrase has not been specified"). The receiver's form plays no part: a floating-point numeric-edited one keeps
    /// fewer digits than the 31, and 1.9999…95 of 32 digits is 2 there too. A binary floating-point one makes the statement's arithmetic
    /// native (§2002:8.8.1.3), so its value is no standard intermediate data item.</para></summary>
    private NumX SidiAtTransfer(NumX x, in ReceiverContext rcv, bool outermost)
    {
        if (!outermost || rcv.Receiverless) return x;
        if (StandardConversionRounds(x.Carrier)) x = new NumX(DecOperandNode(x), new SdidiCarrier());
        return rcv.Rounded ? x : SidiMovedUnrounded(x);
    }

    /// <summary>⛔ MAY THE CONVERSION OF THIS OPERAND INTO THE STANDARD MODE'S INTERMEDIATE CHANGE ITS VALUE? A fixed-point value (a data item, a literal, a
    /// function's value) whose digit bound is past what the intermediate keeps, or not known: the SDIDI's 34 digits (§2023:8.8.1.5.2 GR1), or the 31 a
    /// standard intermediate data item is compared and moved with (§2002:8.8.1.3.1.3). An expression of one operand (<see cref="SidiAtTransfer"/>) and a
    /// relation (<c>ConditionRenderer.NumericRelationalNode</c>) convert it; a value within the bound is the same either way and stays on its own
    /// lane. False under native arithmetic.</summary>
    internal bool StandardConversionRounds(NumCarrier x) =>
        StandardDecimal && x is ScaledCarrier or UnsignedWideCarrier
        && !(x.Digits >= 1 && x.Digits <= (StandardIntermediate ? CobolDec.SidiDigits - 1 : SdidiDigits));

    /// <summary>The value of a standard intermediate data item as it is moved to a resultant without the ROUNDED phrase (<see cref="SidiAtTransfer"/>), for a
    /// transfer whose own emitter owns the landing: the REPORT SECTION's implicit COMPUTE (§2002:13.16.51.3 GR2).</summary>
    internal NumX SidiMovedUnrounded(NumX x) => x.Carrier is SdidiCarrier ? x with { Node = SidiRoundedNode(x) } : x;

    /// <summary>⛔ THE TRANSFER OF AN EXACT WIDE VALUE INTO ONE FIXED-POINT RECEIVER: the value moved to the
    /// receiver's <paramref name="toScale"/> and rounded ONCE with <paramref name="mode"/> (<c>CobolWide.ToUnscaled</c>), with the
    /// statement's disposition past the carrier (<paramref name="checkedTransfer"/>: the size error; unchecked, the low-order digits a
    /// store can use, as a MOVE keeps them). The final transfer of <see cref="Settle"/> and a MOVE's store of a function
    /// whose value is wide (<c>MoveEmitter</c>) are the same transfer; every other value passes through. An unsigned 16-byte binary receiver
    /// (<paramref name="unsignedWide"/>, <see cref="ReceiverContext.UnsignedWide"/>) takes the value's magnitude on the unsigned carrier.</summary>
    internal static NumX TransferWide(NumX x, int toScale, CobolRounding mode, bool checkedTransfer, bool unsignedWide, int lowOrderBits)
    {
        using var scope = Numeric();
        // A native binary receiver of an unchecked transfer keeps the low-order bits of its container (ReceiverContext.LowOrderBits).
        if (x.Carrier is WideCarrier or ExactCarrier && !unsignedWide && lowOrderBits > 0)
            return new NumX(K.ExactToUnscaledBits(ExactOperandNode(x), toScale, mode, lowOrderBits), toScale);
        return unsignedWide && (x.Carrier is WideCarrier or ExactCarrier) ? new NumX(K.ExactToUnscaledMagnitude(ExactOperandNode(x), toScale, mode, checkedTransfer), new UnsignedWideCarrier(toScale))
            : x.Carrier is WideCarrier ? new NumX(K.WideToUnscaled(x.Node, x.Scale, toScale, mode, checkedTransfer), toScale)
            : x.Carrier is ExactCarrier ? new NumX(K.ExactToUnscaled(x.Node, toScale, mode, checkedTransfer), toScale)
            : x;
    }

    /// <summary>An exact intermediate (<see cref="WideCarrier"/> or <see cref="ExactCarrier"/>) as the SDIDI (round-to-odd, 34
    /// digits) with the precision its operands carry (a run-time one in the <c>CobolDecWithPrecision</c> spelling a nested
    /// quotient reads); every other value passes through.</summary>
    internal static NumX LowerWide(NumX x)
    {
        using var scope = Numeric();
        return x.Carrier is WideCarrier ? new NumX(K.WideToDec(x.Node, x.Scale), new SdidiCarrier(x.FractionPrecision))
            : x.Carrier is ExactCarrier ? new NumX(K.ExactImage(x.Node), new SdidiCarrier(x.Precision), x.Precision is null ? K.ExactImageWithPrecision(x.Node) : null)
            : x;
    }

    /// <summary>The wide-lane spelling of an exact operand: a wide value as itself, an <c>Int128</c>-lane value lifted, an
    /// unsigned-wide one lifted by its own name (the full <c>UInt128</c> container, no Widen funnel: the wide form holds it).</summary>
    internal static EmitExpr WideOperand(NumX x)
    {
        using var scope = Numeric();
        return x.Carrier switch
        {
            WideCarrier => x.Node,
            UnsignedWideCarrier => K.WideFromUnsigned(x.Node),
            ScaledCarrier => K.WideFrom(x.Node),
            ExactCarrier or SdidiCarrier or Binary64Carrier => throw new InvalidOperationException($"a value on the {x.Carrier.Lane} lane has no compile-time scale, so no wide form"),
        };
    }

    /// <summary>The wide-lane spelling of an exact operand aligned UP to <paramref name="scale"/> (a sum's common scale).</summary>
    internal static EmitExpr WideAlignedNode(NumX x, int scale)
    {
        using var scope = Numeric();
        return K.WideUp(WideOperand(x), scale - x.Scale);
    }

    /// <summary>⛔ AN OPERAND'S EXACT VALUE, WHATEVER CARRIES IT (<c>CobolExact</c>): the intake of the native
    /// SDIDI lane's <c>…Exact</c> intrinsic bodies. A scaled, unsigned-wide or exact wide value enters with every digit; an SDIDI
    /// value at its own exponent; a float ITEM's binary64 through its exact expansion (<c>CobolExact.FromBinary64</c>:
    /// 2.5E+40 is its 41 digits), an engine's approximation by its shortest round-trip decimal remembering the binary64
    /// (<c>CobolExact.FromApproximation</c>, D16).</summary>
    /// <remarks>INTAKE(EXACT) — the operand's value unrounded on every exact carrier, with the fraction digits its operands carry
    /// (a run-time one through its <c>CobolDecWithPrecision</c> spelling); a float item's value is its exact expansion; a
    /// run-time-scaled exact value (<see cref="ExactCarrier"/>) is itself.</remarks>
    internal static EmitExpr ExactOperandNode(NumX x)
    {
        using var scope = Numeric();
        return x.Carrier switch
        {
            ExactCarrier => x.Node,
            WideCarrier => K.ExactFromWide(x.Node, x.Scale, x.FractionPrecision),
            UnsignedWideCarrier => K.ExactFromUnsigned(x.Node, x.Scale),
            Binary64Carrier { Approximate: false } => K.ExactFromBinary64(x.Node),   // a float ITEM's content, every digit
            Binary64Carrier => K.ExactFromApproximation(x.Node),                     // an engine's approximation: its shortest decimal, remembering the binary64
            SdidiCarrier => x.WithPrecision is { } withPrecision ? K.ExactFromDecWithPrecision(withPrecision) : K.ExactFromDec(x.Node, x.Precision),
            ScaledCarrier => K.ExactFrom(x.Node, x.Scale, x.FractionPrecision),
        };
    }

    /// <summary>The exact comparison (−1/0/+1 as a C# expression) of two operands of which at least one is an exact
    /// intermediate (<see cref="WideCarrier"/>, <see cref="ExactCarrier"/>), or <c>null</c> when the pair has no exact form to
    /// compare on (a binary64 beside it, or no exact intermediate at all: the caller then lowers both and compares as it
    /// always did). A relation (§2023:8.8.4.2.4 — "a comparison is made with respect to the algebraic value of the operands") has
    /// a defined answer for every legal pair, which only the exact form gives for two values that differ below the SDIDI's
    /// 34th digit. A wide value beside a scaled one compares on the wide form (<c>CobolWide.Compare</c>: lifting an
    /// <c>Int128</c> is exact and the comparison never aligns past the 256-bit range); beside an SDIDI, an unsigned 16-byte
    /// container or a run-time-scaled exact value it compares the two EXACT values (<c>CobolExact.Compare</c>):
    /// the round-to-odd image of a 39-digit P is one unit of its 34th digit above P's truncation, so it EQUALS a
    /// 34-digit literal that P is below, and <c>IF P &lt; FUNCTION NUMVAL ("2") + P</c> compared two equal images.</summary>
    public EmitExpr? CompareWideNode(NumX l, NumX r)
    {
        if (!(l.Carrier is WideCarrier || r.Carrier is WideCarrier || l.Carrier is ExactCarrier || r.Carrier is ExactCarrier) || l.Carrier is Binary64Carrier || r.Carrier is Binary64Carrier) return null;
        static bool OnTheWideForm(NumX x) => x.Carrier is not (SdidiCarrier or UnsignedWideCarrier or ExactCarrier);   // the scaled Int128 lane or the wide form
        using var scope = Numeric();
        return OnTheWideForm(l) && OnTheWideForm(r)
            ? K.WideCompare(WideOperand(l), l.Scale, WideOperand(r), r.Scale)
            : K.ExactCompare(ExactOperandNode(l), ExactOperandNode(r));
    }

    /// <summary>The order of a binary64 operand and one whose exact value the range of binary64 may not hold (an SDIDI-carried or a run-time-scaled
    /// value; the scaled and the wide lanes stay below 10 ** 308), as the binary64 a relation compares with zero
    /// (<c>CobolExact.OrderBinary64</c>); null for every other pair, which compares as two binary64 values.</summary>
    public EmitExpr? OrderBesideBinary64(NumX l, NumX r)
    {
        using var scope = Numeric();
        return l.Carrier is Binary64Carrier && (r.Carrier is SdidiCarrier or ExactCarrier) ? K.OrderBinary64(l.Node, ExactOperandNode(r))
            : r.Carrier is Binary64Carrier && (l.Carrier is SdidiCarrier or ExactCarrier) ? K.OrderWithBinary64(ExactOperandNode(l), r.Node)
            : null;
    }

    /// <summary>Render a bound expression that the FORMAT admits only as an OPERAND — PERFORM VARYING's FROM / BY
    /// (ISO §2023:14.9.28.2: identifier, index-name or literal; the binder types them BoundExpr for convenience). A bare
    /// floating-point literal keeps its EXACT value (`FROM 1.0E+3` must not set a 20-decimal item to
    /// 999.999…9161, the binary64 1E+23 product) — which is what <see cref="LiteralNum"/> gives it in EVERY
    /// position, so this is plain <see cref="Render"/> under <see cref="ReceiverContext.None"/>.
    /// <para>⛔ THE OPERAND-vs-EXPRESSION SPLIT IS GONE (owner decision D-B). It existed only
    /// because a literal rendered differently in the two positions; one rendering means one path, and the named
    /// method survives solely to document WHY the format admits no expression here.</para></summary>
    public NumX RenderOperandLike(BoundExpr e) => Render(e, ReceiverContext.None);

    /// <summary>Render a bound operand as a scaled native-integer value, computed FOR <paramref name="rcv"/>
    /// (re-entrant — see <see cref="Render"/>). <paramref name="sending"/> names the §2023:14.6.13.2 exempt context,
    /// which suppresses whichever rule's checked read that context exempts.</summary>
    public NumX AsNum(BoundOperand op, in ReceiverContext rcv, SendingRef sending = SendingRef.Normal, bool outermost = false,
                      bool keepWide = false)
    {
        using var arithmetic = op is BoundComputedOperand computed ? ctx.InOperationArithmetic(computed.Expr) : null;
        using var scope = Numeric();
        var saved = _rcv;
        var savedEx = _sending;
        var savedOut = _outermost;
        using var unit = OpenUnit();
        _rcv = rcv;
        _sending = sending;
        _outermost = outermost;
        try
        {
            NumX x = op.Accept(this);
            return unit.Evaluated(keepWide ? x : Settle(x, rcv, outermost));
        }
        finally { _rcv = saved; _sending = savedEx; _outermost = savedOut; }
    }

    // ── IBoundExprVisitor<NumX> ──────────────────────────────────────────────────────────────────────────────
    /// <summary>A construct the numeric renderer gives no number: <c>NotImplemented.Value&lt;long&gt;(feature)</c>, which fails loud when it is reached (§1.4).</summary>
    private static NumX LoudNum(string feature)
    {
        using var scope = Numeric();
        return new NumX(K.Loud(NumNodes.Long, feature), 0);
    }

    public NumX Visit(BoundNumLiteral n) =>
        n.Carrier is { } carrier ? CarrierLiteral(n.Text, carrier, n.FunctionValue) : LiteralNum(n.Text);

    /// <summary>⛔ A LITERAL THAT DENOTES A BINARY FLOAT CARRIER VALUE (<see cref="BoundNumLiteral.Carrier"/>) IS THAT VALUE IN EVERY POSITION: a binary64 the renderer
    /// treats as it treats a floating-point item's content (<see cref="FieldNum"/>). §2023:15.43.4 RV2 and §2023:15.58.4 RV2 return the value "that may be represented in
    /// argument-1", so an item that holds it equals it and a MOVE transfers all its digits. The text is the value's shortest image and rounds to it; the bits are
    /// materialized through the ONE opaque from-bits call.
    /// <para>Under standard-decimal arithmetic a function's returned value "is contained in a temporary standard data item in the intermediate form" (§2014:15.4.1,
    /// §2023:15.4.1), in every use of it, so <paramref name="functionValue"/> converts it by the one rule that converts the item (<see cref="DecOperandNode"/>;
    /// D-ALGEBRAIC-EXTREME-VALUE). Under ARITHMETIC IS STANDARD the function's argument has a floating-point usage, which makes its evaluation native
    /// (§2002:8.8.1.3). The value a SET CONTENT stores is no function's: "exactly … regardless of the mode of arithmetic" (§2023:15.43.1).</para></summary>
    private NumX CarrierLiteral(string text, BinaryFloatCarrier carrier, bool functionValue)
    {
        const System.Globalization.NumberStyles Float = System.Globalization.NumberStyles.Float;
        using var scope = Numeric();
        var value = carrier == BinaryFloatCarrier.Binary32
            ? new NumX(K.AsDouble(K.FloatFromBits(BitConverter.SingleToUInt32Bits(float.Parse(text, Float)), single: true)), new Binary64Carrier())
            : new NumX(K.FloatFromBits(BitConverter.DoubleToUInt64Bits(double.Parse(text, Float)), single: false), new Binary64Carrier());
        return functionValue && StandardDecimalOperands ? new NumX(DecOperandNode(value), new SdidiCarrier()) : value;
    }

    /// <summary>⛔ THE ONE numeric-literal → <see cref="NumX"/> rendering, for EVERY position, EITHER notation and EVERY arithmetic mode: the
    /// literal's exact value, its unscaled digits at a scale known at compile time (<see cref="EmitText.UnscaledLit"/>). A FLOATING-POINT literal's
    /// value is "the algebraic product of the value of its significand and the quantity derived by raising ten to the power of the exponent"
    /// (§2023:8.3.3.3.3 GR5; §2014:8.3.1.2.2.2, item 5), so <c>1.5E+3</c> is the operand <c>1500</c> is, and its notation changes nothing: not the
    /// value, not the lane, not the rounding of an intermediate.
    /// <para>WHY EXACT, AND NOT THE SDIDI UNDER NATIVE ARITHMETIC. A significand holds up to 36 digits (§2023:8.3.3.3.3 SR2) and the SDIDI 34. No rule
    /// rounds the value of a literal that is moved, and §2023:14.9.2.4 GR4 (its SUBTRACT twin §2023:14.9.44.4 GR4) requires of a native ADD whose
    /// operands have no native binary or floating-point usage that "enough places shall be carried so as not to lose any significant digits
    /// during execution": a literal is not "described with usage" anything, and §2023:14.7.7 SR2 lists a floating-point literal as its own bullet
    /// where it means one. As an SDIDI operand 1.99999999999999999999999999999999999E+0 would be 2, and an SDIDI sum would make
    /// 100000000000000 + 0.9999999999999999999999999999999999E+0 100000000000001.</para>
    /// <para>WHERE A STANDARD MODE ROUNDS IT. "Any operand of an arithmetic expression that is not already in SDIDI form is converted into this
    /// form. If the operand value cannot be expressed exactly in an SDIDI, the value is rounded" (§2023:8.8.1.5.2 GR1; §2014:8.8.1.5.1, item 1), and
    /// under ARITHMETIC IS STANDARD the operand is converted into the 32-digit standard intermediate data item (§2014:8.8.1.3.1, item 1). That
    /// conversion belongs to the OPERATION (<see cref="DecOperandNode"/>), to a relation and to an expression of one operand
    /// (<see cref="SidiAtTransfer"/>), as it does for every fixed-point operand.</para>
    /// <para>A literal whose exponent places it past the Int128 lane (<see cref="NumericLanes.LiteralLeavesScaledLane"/>) is the run-time-scaled exact
    /// value (<see cref="ExactCarrier"/>), its fraction digits as written the precision a nested quotient reads; a decimal engine converts it here, unless
    /// it is a MOVE's sending operand (<paramref name="moved"/>), which is no operand of an arithmetic expression and is transferred with every digit
    /// (§2023:14.6.8.2 GR4; §2014:14.6.8.1 GR4).</para></summary>
    private NumX LiteralNum(string text, bool moved = false)
    {
        var literal = EmitText.UnscaledLit(text);
        if (literal.Carrier is Binary64Carrier || !NumericLanes.LiteralLeavesScaledLane(text, literal.Scale)) return literal;
        int precision = Math.Max(0, literal.Scale);
        if (!StandardDecimal || moved) return new NumX(K.ExactFrom(literal.Node, literal.Scale, precision), new ExactCarrier(precision));
        var converted = K.DecLiftRounded(literal.Node, literal.Scale, IntermediateModeNode);
        return new NumX(StandardIntermediate ? K.DecToSidi(converted, IntermediateModeNode) : converted, new SdidiCarrier(precision));
    }
    public NumX Visit(BoundNumRef n) => FieldNum(n.Place);
        public NumX Visit(BoundIndexRef n)
    {
        using var scope = Numeric();
        return new(K.B.Load(ctx.RequiredTree("an index read").Places.IndexCellPlace(n.IndexField)), new ScaledCarrier(0, Digits: PicInfo.LongDigitBound));   // an index IS its 1-based occurrence number (§2023:3.5)
    }
    // The LINAGE-COUNTER register (ISO §2023:8.4.3.14.4 GR1): an unsigned INTEGER read from the file connector —
    // runtime-sourced (only the I-O control system modifies it, §2023:13.18.34.4 GR7b), scale 0.
        public NumX Visit(BoundLinageCounterRef n)
    {
        using var scope = Numeric();
        return new(K.LinageCounter(UseTierEmitter.FileKey(K.B, n.File, ctx.RequiredTree("a LINAGE-COUNTER read").Self)), new ScaledCarrier(0, Digits: PicInfo.LongDigitBound));
    }
    // LINE-COUNTER / PAGE-COUNTER (ISO §2023:8.4.3.15.4 GR1): unsigned integers read from the report's engine instance,
    // scale 0. This ONE case serves both the relation-condition and MOVE-source paths (both route through the
    // renderer). The member name comes from RuntimeRefs, which the RECEIVING side (ReportPageCounterPlace, §2023:8.4.3.15.3
    // SR1) also reads — one spelling for the two directions.
        public NumX Visit(BoundReportCounterRef n)
    {
        using var scope = Numeric();
        var tree = ctx.RequiredTree("a LINE-COUNTER or PAGE-COUNTER read");
        return new(K.B.Call(n.IsPage ? RuntimeRefs.CobolReport.get_PageCounter : RuntimeRefs.CobolReport.get_LineCounter, tree.Places.ReportEngine(n.Report.CsIndex, n.Depth)), new ScaledCarrier(0, Digits: PicInfo.LongDigitBound));
    }

    // A SUM counter read (ISO §2023:13.18.54.4 GR4 — the counter is its printable entry's source item): an unscaled
    // integer at the counter's PICTURE-derived scale (GR1), engine-sourced.
    // A report VARYING counter read (ISO §2023:13.18.64.4 GR3/GR4): the compose-local Int128 counter the report section declared
    // (ReportVaryingEmitter.VaryingCounters), scale 0. A read where no declaration stands is a counter out of its §2023:13.18.64.3 SR2 scope, which bind refused.
        public NumX Visit(BoundVaryingCounterRef n)
    {
        using var scope = Numeric();
        var tree = ctx.RequiredTree("a report VARYING counter read");
        if (!tree.Places.TryLocal(n.Counter, out var local))
            throw new InvalidOperationException($"the report VARYING counter {LocalNames.Of(n.Counter)} is read where no occurrence of its entry declared it (§2023:13.18.64.3 SR2)");
        return new(K.B.Load(K.B.LocalAt(local)), new ScaledCarrier(0, Digits: PicInfo.LongDigitBound));
    }
    // An OCCURS DEPENDING table's current extent (ISO §2023:13.18.38.4 GR8; the §2023:15.50.4 RV4b / §2023:15.14.4 RV2b channel):
    // CobolTable.OdoExtent over data-name-1's current count — scale 0, EC-BOUND-ODO inside.
    // A position's value (BoundPositionRead): the position's one rendering, a long, scale 0.
        public NumX Visit(BoundPositionRead n)
    {
        using var scope = Numeric();
        return new(ctx.RequiredTree("a position read").Places.LongPositionOf(n.Value), new ScaledCarrier(0, Digits: PicInfo.LongDigitBound));
    }
    public NumX Visit(BoundOdoExtent n)
    {
        using var scope = Numeric();
        // The widths are in the group's own position unit; a bit-bearing group's are BIT positions, and
        // the extent then rounds up to whole characters — the rounding the group's image channel takes,
        // the identity when the positions ARE characters or are the answer.
        var tree = ctx.RequiredTree("an OCCURS DEPENDING extent");
        EmitExpr count = OnPlaces(tree, places => places.CountRead(n.Depending));
        EmitExpr extent = n.PositionsPerCharacter == 1
            ? K.OdoExtentTrimmed(count, n.MinOccurs, n.MaxOccurs, n.FixedWidth, n.ElemWidth, n.TrailingWidth)
            : K.OdoExtentChars(count, n.MinOccurs, n.MaxOccurs, n.FixedWidth, n.ElemWidth, n.TrailingWidth, n.PositionsPerCharacter);
        // A BASED entry not associated with actual data whose data-name-1 is inside it answers GR8b's maximum (§2023:15.50.4
        // RV4a / §2023:15.14.4 RV2a; the binder sets BasedAddress only then); the null test comes FIRST, before data-name-1 is read.
        long maximum = (RecordLayout.Plus(n.FixedWidth, RecordLayout.Product(n.MaxOccurs, n.ElemWidth)) - n.TrailingWidth + n.PositionsPerCharacter - 1) / n.PositionsPerCharacter;
        return new(n.BasedAddress is { } addr
            ? K.B.Conditional(OnPlaces(tree, places => places.PointerIsNull(addr)), K.L(maximum), K.B.Convert(extent, NumNodes.Long, ConversionKind.NumericWiden))
            : extent, new ScaledCarrier(0, Digits: PicInfo.LongDigitBound));
    }
    public NumX Visit(BoundBinary n)
    {
        // A binary node's CHILDREN are never the final transfer (a sub-expression operand), so they render with
        // _outermost cleared; the node's OWN combine (which may be the final-transfer division) sees the value
        // that reached this node. §2023:14.7.7 GR3 NOTE 1 — ROUNDED/PROHIBITED bind to the final transfer only.
        bool outer = _outermost;
        _outermost = false;
        var l = n.Left.Accept(this);
        var r = n.Right.Accept(this);
        _outermost = outer;
        bool savedTerminates = _divisorTerminates;
        _divisorTerminates = n.Op != '/' || NumericLanes.TerminatesWithinGuardDigits(n.Right);
        try
        {
            return AssertLane(n, CombineCore(l, n.Op.ToString(), r), outer,
                $"; its operands are rendered on {l.Carrier.Lane} (scale {l.Scale}, digits {l.Digits}) and {r.Carrier.Lane} (scale {r.Scale}, digits {r.Digits})");
        }
        finally { _divisorTerminates = savedTerminates; }
    }
    // ⛔ EVERY recursion clears _outermost, not only BoundBinary's (GR-8.8.1.2-1): a division
    // under a unary minus, an exponent base, or a computed-operand wrapper is NOT the final transfer, so it
    // must compute at the D2 guard scale with truncation — the receiver's ROUNDED mode binds to the final
    // transfer only (§2023:14.7.4.3 GR3–GR10; §2023:8.8.1.2 GR1 "treated as a single operand"). The leak reinstated the
    // exact pre-CA5 defect for `(1 / 3) ** 0` under PROHIBITED, and made `(A / B) ** 2` differ from
    // `1 * (A / B) ** 2` — multiplying by one changed the value.
    public NumX Visit(BoundNegate n)
    {
        bool outer = _outermost;
        _outermost = false;
        var v = n.Operand.Accept(this);
        _outermost = outer;
        // Under a standard mode an unsigned-wide operand is an SDIDI operand like any other (§2023:8.8.1.5.2 GR1):
        // lifted by DecOperand's rounding twin, not narrowed through the native Widen funnel Negate applies.
        // So is any value whose bound is the carrier's own, which the conversion may round and the carrier cannot negate (-2^127).
        return AssertLane(n, Negate(StandardDecimal && v.Carrier.Lane == NumericLane.Scaled && (v.Carrier is UnsignedWideCarrier || NumericLanes.Negation(v.Carrier.Facts).Lane == NumericLane.Wide)
            ? new NumX(DecOperandNode(v), new SdidiCarrier()) : v), outer);
    }
    public NumX Visit(BoundPower n)
    {
        bool outer = _outermost;
        _outermost = false;
        var b = IntegerValuedLiteral(n.Base) ?? n.Base.Accept(this);
        var e = IntegerValuedLiteral(n.Exp) ?? n.Exp.Accept(this);
        _outermost = outer;
        return AssertLane(n, Power(b, e, IntegerLiteralValue(n.Exp), n.NegativeBaseRealRoots), outer);
    }

    /// <summary>A numeric LITERAL whose algebraic VALUE is an integer the native carrier can hold, as a scale-0
    /// operand — whatever notation it was written in. <c>null</c> for anything else.
    /// <para>⛔ THE EXACT-INTEGER <c>**</c> ARM IS KEYED ON THE VALUE, NEVER ON THE SPELLING.
    /// <see cref="Power"/>'s exact arm asked <c>e.Scale == 0 &amp;&amp; !e.Dec &amp;&amp; !e.Real</c>, all three of
    /// which are properties of how the operand was WRITTEN (it now asks <see cref="NumericLanes.IsIntegerByValue"/>, an Int128-lane
    /// carrier at scale 0 or below, so a P-scaled exponent item is an integer too): <c>10 ** 30</c> took the exact Int128 power and
    /// <c>10 ** 30.0</c> (scale 1) and <c>10 ** 3.0E+1</c> (a Dec since D-B, a Real before it) both dropped to the
    /// §2023:8.8.1.2 binary64 approximation — the same expression, three notations, and the answers differed from the
    /// 17th significant digit up. §2023:8.3.3.3.3 GR5 makes a floating-point literal's value "the algebraic product
    /// of the value of its significand and the quantity derived by raising ten to the power of the exponent" and
    /// nothing more (cite.py-verified), and §2023:8.3.3.3.2's fixed-point form is likewise a value — so trailing zeros
    /// past the point are notation, not precision, and 30, 30.0 and 3.0E+1 are ONE operand.</para>
    /// <para>Not applied under a standard arithmetic mode: there every operand is an SDIDI by §2023:8.8.1.5.2 GR1 and
    /// this arm does not exist. Not applied past <see cref="Int128"/>: the exact arm's carrier cannot hold it, and
    /// the Dec lane it would otherwise reach is the right home.</para></summary>
    private NumX? IntegerValuedLiteral(BoundExpr x) =>
        !StandardDecimal && IntegerLiteralValue(x) is { } v
            ? new NumX(K.IntLiteral(v.ToString(), out _), 0)
            : null;

    /// <summary>The integer VALUE of a numeric literal operand (<see cref="IntegerValuedLiteral"/>'s test), or
    /// <c>null</c> when it is not a literal, is not an integer, or does not fit <see cref="Int128"/>. Read from the
    /// BOUND TREE, never from a rendered expression text — an operand does not render as its bare digits (a first
    /// cut of the exponent test did <c>long.TryParse(e.Expr)</c> and silently stopped matching). A
    /// <c>BoundNegate</c> wrapper is deliberately NOT unwrapped: the exponent <c>-2</c> is an expression, not a
    /// literal, and the exponent arms read its sign at run time.</summary>
    private static Int128? IntegerLiteralValue(BoundExpr x)
    {
        // `BoundNumLiteral` is the ONE literal shape an arithmetic expression's operands take — the operand-level
        // `BoundNumericLiteral` never reaches a `BoundPower`.
        // (The value test is NumericLiteral.TryGetIntegerValue — the bind-time lane prediction FunctionValueLane asks the
        // same question of the same literal.)
        return x is BoundNumLiteral l && WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryGetIntegerValue(l.Text, out Int128 value)
            ? value
            : null;
    }

    /// <summary>A FUNCTION call (ISO §15). In an arithmetic statement with a SIZE ERROR phrase its evaluation is item identification, which the phrase does not cover
    /// (§2023:14.7.5 p2): it is evaluated ahead of the statement, as an operand: its landing in a resultant is the statement's own arithmetic, so it is not evaluated as the
    /// final transfer (<see cref="Outermost"/>). Its value past its carrier is a size error whichever names the line enables (<c>SizeErrorScope.Identified</c> disposes of it).</summary>
    public NumX Visit(BoundIntrinsicCall n)
    {
        if (ecState.SizeScope is not { Identification: { } phase } shape) return FunctionOperand(n);
        var saved = _rcv;
        bool outer = _outermost;
        _unit?.IdentifyWritten(phase.Hold);   // what is written before the function is evaluated before it
        using var arguments = OutsideUnit();
        return phase.Hold(n, _rcv, () =>
        {
            ecState.SizeScope = null;
            _rcv = _rcv with { Checks = SizeChecks.All };
            _outermost = false;
            try { return ValueOf(n); }
            finally { ecState.SizeScope = shape; _rcv = saved; _outermost = outer; }
        });
    }

    private NumX ValueOf(BoundIntrinsicCall n)
    {
        using var arithmetic = ctx.InOperationArithmetic(n);   // the returned value's SIDI is its own operation's (§2002:15.3.1)
        var value = Intrinsics.RenderNum(n);
        // a function of a string class reads its arguments where its characters are formed (IntrinsicRenderer.RenderStringNode)
        return FunctionValue(Bounded(n.ResultCategory is PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean ? value : Arguments.Evaluated(n, value)));
    }

    /// <summary>A function's scaled value whose body returns an <c>int</c> or a <c>long</c> (LENGTH, ORD, a position, a date) states that carrier's digit bound, so an
    /// operation over it is decided on it (<see cref="NumericLanes.DigitBound"/>).</summary>
    private static NumX Bounded(NumX x) =>
        x is { Carrier: ScaledCarrier { Digits: 0 } }
        && (x.Node.Type is PrimitiveType { Kind: Primitive.Int64 or Primitive.Int32 })
            ? x with { Carrier = new ScaledCarrier(x.Scale, PicInfo.LongDigitBound, x.Precision) } : x;

    /// <summary>A numeric or integer function's returned value as its consumer reads it: under ARITHMETIC IS STANDARD "the
    /// returned value for numeric and integer functions is contained in a temporary standard intermediate data item"
    /// (§2002:15.3.1), so a decimal value is that item, 32 digits (<c>CobolDec.ToSidi</c>): FUNCTION PI is
    /// 3.1415926535897932384626433832795, the value of its equivalent arithmetic expression (§2002:15.60.2 RV1), and an
    /// implementor-defined value (SIN, LOG) is its 34-digit approximation truncated to 32. A fixed-point value is an operand
    /// the operation reading it lifts (<see cref="SidiOperand"/>).</summary>
    private NumX FunctionValue(NumX x) =>
        StandardIntermediate && x.Carrier is SdidiCarrier ? x with { Node = K.DecToSidi(x.Node, IntermediateModeNode), WithPrecision = null } : x;
    public NumX Visit(BoundExprError n) => LoudNum(n.Feature);

    /// <summary>A per-evaluation operand window (ISO §2023:14.9.28.4 GR12) reaching a rendering site
    /// that does NOT own its window. ⛔ LOUD, NEVER SILENTLY WRONG (§1.4): the node exists to make its function
    /// activations run once per SETTING or AUGMENTING operation, and the ONLY way to do that is to emit them as
    /// statements at that operation — which is what <c>ControlFlowEmitter.RenderPerEvaluation</c>, the node's one
    /// consumer, does. Rendering the inner expression here instead would silently drop the activations and read
    /// an uninitialized result temporary; a site that legitimately wants this window must call the consumer.
    /// </summary>
    public NumX Visit(BoundUdfEvaluatedExpr n) => LoudNum("a PERFORM VARYING per-evaluation operand window rendered outside its setting/augmenting operation "
        + "(ISO §2023:14.9.28.4 GR12) — the activations must be emitted at the operation");

    // ── IBoundOperandVisitor<NumX> ───────────────────────────────────────────────────────────────────────────
    public NumX Visit(BoundNumericLiteral n) =>   // the SAME rendering as the expression arm (D-B)
        n.Carrier is { } carrier ? CarrierLiteral(n.Text, carrier, n.FunctionValue) : LiteralNum(n.Text, moved: _sending == SendingRef.MoveToNumeric);
    public NumX Visit(BoundFieldOperand n) => FieldNum(n.Place);
    public NumX Visit(BoundComputedOperand n)
    {
        // An operand-wrapped expression is a nested operand, never the final transfer (see the
        // BoundNegate note above).
        bool outer = _outermost;
        _outermost = false;
        using var arithmetic = ctx.InOperationArithmetic(n.Expr);
        var v = n.Expr.Accept(this);
        _outermost = outer;
        return v;
    }
    public NumX Visit(BoundFigurative n) => n.Kind == 'Z'
        ? EmitText.UnscaledLit("0")   // ZERO in a numeric context
        : LoudNum($"figurative '{n.Kind}' in a numeric context");
    // An alphanumeric literal in a numeric context is an UNSIGNED integer (§2023:14.9.25.3 Table 16 — the
    // alphanumeric→numeric move; NC105A's MOVE "12345" TO MOVE1), decoded exactly like an alphanumeric field. A
    // NATIONAL literal decodes the same way (§2023:14.9.25.4 GR6d.3 — national→numeric as an unsigned integer under the
    // Latin-1 identity); class BOOLEAN is not a numeric operand (§2023:8.8.1) — loud.
        public NumX Visit(BoundStringLiteral n)
    {
        using var scope = Numeric();
        return n.Category == PicCategory.Boolean
            ? LoudNum("boolean literal in a numeric context (ISO §2023:8.8.1 — class boolean is not a numeric operand)")
            : AlnumNum(K.S(n.Value), _sending);
    }
    public NumX Visit(BoundOperandError n) => LoudNum(n.Feature);
    // An address-identifier is class pointer: the binder admits it only as a relation operand, which
    // ConditionRenderer's pointer arms render, and an INVOKE argument, which InvokeArgumentEmitter renders — never a
    // character or numeric value. Reaching this is a binder hole, so it is LOUD, never a guessed value.
    public NumX Visit(BoundAddressOperand n) => LoudNum("address-identifier as a numeric operand");
    // THE CURRENT RECORD in a NUMERIC context: an alphanumeric operand decoded as an unsigned
    // integer, exactly as the alphanumeric field arm below decodes one (§2023:14.9.25.3 Table 16). ⛔ REACHABLE, not a
    // backstop: a FORMAT 3 `RECORD CONTAINS m TO n` file (whose §2023:14.9.30.4 GR4b) move carries no group-move
    // designation) with an ELEMENTARY 01 and `READ F INTO a-numeric-item` classifies MoveKind.Convert and lands
    // here — a loud arm would abort legal source at run time.
        public NumX Visit(BoundCurrentRecord n)
    {
        using var scope = Numeric();
        return AlnumNum(new OperandCharacters(this).CurrentRecord(n), _sending);
    }
    // BoundAllLiteral (ALL "x" in a numeric context) and BoundBoolOperand (a class-boolean operand) are not numeric
    // operands — the former loud `_ =>` default handled them; now explicit (byte-identical loud value; §2023:8.8.1).
    public NumX Visit(BoundPredefinedNull n) =>
        throw new InvalidOperationException("the predefined NULL reached a numeric rendering: only a §2023:8.4.3.10.3 SR1 context "
        + "binds it (LiteralOperandBinder.NullAdmittingOperand), and every such context renders it itself (kb/Work PB1427)");
    public NumX Visit(BoundAllLiteral n) => LoudNum($"bound operand '{nameof(BoundAllLiteral)}'");
    public NumX Visit(BoundBoolOperand n) => LoudNum($"bound operand '{nameof(BoundBoolOperand)}'");

    /// <summary>The scaled value of a data item place (its unscaled <c>long</c> value + its scale). A float item is
    /// truncated to <c>long</c> for now (mixed float/fixed arithmetic is a later slice). A non-numeric place (a group
    /// or an alphanumeric item used in a numeric context) fails loud rather than crashing the compiler (§1.4).
    /// Every branch is <see cref="ReadOf"/>'s, the one dispatch a predicate's <see cref="ReadCarrier"/> asks too.</summary>
    public NumX FieldNum(Place p)
    {
        using var scope = Numeric();
        var read = ReadOf(p, _sending, deEdits: true);
        return new NumX(ItemOperand(read.Value), read.Carrier);
    }

    /// <summary>⛔ THE FACTS OF <see cref="FieldNum"/>'S READ OF <paramref name="p"/>, WITHOUT ITS VALUE: the question a predicate asks of a table(ALL) argument
    /// (<c>FunctionNumericArguments.ArgCarrier</c>), whose element is read only inside the enumeration that binds its index vector, answered from the element item's description by
    /// the same dispatch that builds the read (<see cref="ReadOf"/>).</summary>
    internal NumCarrier ReadCarrier(Place p) => ReadOf(p, _sending, deEdits: true).Carrier;

    /// <summary>A numeric read: its facts and the builder of its value, from <see cref="ReadOf"/>.</summary>
    private readonly record struct NumericRead(NumCarrier Carrier, Func<EmitExpr> Value);

    /// <summary>⛔ THE ONE DISPATCH OF A PLACE'S NUMERIC READ (<see cref="FieldNum"/>, <see cref="ReadCarrier"/>): each arm states the read's facts
    /// beside the builder of its value, so the facts a predicate reads and the value the read builds cannot disagree. <paramref name="deEdits"/> admits the numeric-edited
    /// and LOCALE de-edit arms, the instance entry's (they need the SPECIAL-NAMES emission config); the context-free read reaching one is loud (§1.4).</summary>
    private NumericRead ReadOf(Place p, SendingRef sending, bool deEdits)
    {
        if (p is TableAllPlace all) return ReadOf(all.Element, sending, deEdits);
        if (deEdits && p.DescribedItem is { StoreAsImage: false } && p.Item.Pic is { } edited)
        {
            // A FLOATING-POINT numeric-edited sender de-edits to its EXACT value — a CobolDec on the Dec lane (D21:
            // a significand with its own power of ten; never a double); EC-DATA-INCOMPATIBLE for impossible content.
            if (edited is { Category: PicCategory.NumericEdited, IsFloatEdited: true, EditMask: not null })
                return new(new SdidiCarrier(), () =>
                {
                    using (K.B.Family(EmitFamily.EditedData)) return NumValue.DeEditedFloat(ctx, K.B, PlaceValue(p), p.Item);
                });
            // A format-2 (LOCALE) sender DE-EDITS through CobolLocaleEdit under the locale current NOW
            // (§2023:13.18.40.5 GR11; §2023:14.6.13.2 GR4 — impossible content is EC-DATA-INCOMPATIBLE); the scale is the
            // PICTURE's. The second of the two dispatch sites PicInfo.LocaleEdit's doc names.
            // A numeric-edited sender DE-EDITS to its numeric value at the mask's scale (ISO §2023:14.9.25.4 GR5 — the
            // COBOL-85 de-editing move; the runtime walks the image against the mask's digit positions).
            if (edited.LocaleEdit is not null || edited is { Category: PicCategory.NumericEdited, EditMask: not null })
                return new(new ScaledCarrier(NumValue.DeEditedScale(edited)), () =>
                {
                    using (K.B.Family(EmitFamily.EditedData)) return NumValue.DeEdited(ctx, K.B, PlaceValue(p), p.Item);
                });
        }
        // A reference-modified result is ALPHANUMERIC (ISO §2023:8.4.3.3.4 GR6) — in a numeric context it decodes as an
        // unsigned integer exactly like an alphanumeric field (§2023:14.9.25.3 Table 16).
        if (p is RefModPlace) return new(new ScaledCarrier(0), () => AlnumNum(PlaceValue(p), sending).Node);
        var pic = p.Item.Pic;
        // A GROUP operand in a remaining numeric context (an arithmetic operand, a subscript…) decodes its alphanumeric IMAGE as an
        // UNSIGNED integer (§2023:8.5.2.1: an alphanumeric group has class and category alphanumeric; the deterministic digit decode
        // §2023:14.6.13.2 permits for incompatible content), through the ONE group value reader (a variable-length group's CURRENT-extent image,
        // §2023:13.18.38.4 GR8; a NATIONAL group's character positions, §2023:13.18.29.4 GR2b). A MOVE never reaches it (a group sender makes a GROUP move,
        // §2023:14.9.25.4 GR4); strict conformance rejects a group arithmetic operand (§2023:8.8.1.1, COBOL0844), so the reach is --permissive.
        if (pic is null) return new(new ScaledCarrier(0), () => AlnumNum(OnPlaces(CurrentTree(), places => PlaceFacts.IsVarGroupOperand(p)
            ? places.CurrentImage(p, transfer: true, NumericGroupUse) : places.SendingGroupValue(p, NumericGroupUse, transfer: true)), sending).Node);
        // ⛔ EVERY WINDOWED (StoreAsImage) numeric leaf decodes through THE ONE windowed reader, WindowedNode — float, unsigned-wide and the signed
        // Int128 lane alike. It precedes the native float arm: with the order reversed, a Tier-B float view rendered the float read of a string window.
        // An operand of standard-decimal arithmetic is read from its own carrier: which NaN it is decides an exception (CobolFloat.SignalInvalid).
        bool ownCarrier = pic.IsSingle && StandardDecimalOperands;
        if (p.Item.StoreAsImage)
            return new(WindowedCarrier(p.Item, pic), () => ownCarrier
                ? K.FloatWidenContent(WindowedNode(PlaceValue(p), p.Item, pic, sending, WindowedRead.Content).Node)
                : WindowedNode(PlaceValue(p), p.Item, pic, sending, WindowedRead.Arithmetic).Node);
        // A float leaf (COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED, D16) enters the arithmetic pipeline as a native IEEE double — NOT truncated to (long) at scale 0.
        // The sending read is wrapped in CobolFloat.Sending (EC-DATA-NOT-FINITE for NaN/±Inf under checking, §2023:14.6.13.2 item 3) UNLESS this is an exempt
        // context (sign condition / same-usage MOVE). A frozen function value reads as itself (Approximate).
        if (pic.IsFloat)
            return new(FloatItemCarrier, () =>
            {
                using (K.B.Family(EmitFamily.FloatingData))
                {
                    var real = ownCarrier ? K.FloatWidenContent(PlaceValue(p)) : K.AsDouble(PlaceValue(p));
                    return sending.FloatChecked(pic) ? K.FloatSending(real) : real;
                }
            });
        // An alphanumeric or national operand in a numeric context is an UNSIGNED integer (ISO §2023:14.9.25.4 GR6, GR6d3 — national digit characters are
        // the Latin-1 digits under D-N4); class BOOLEAN is not a numeric operand (§2023:8.8.1; Table 16 Boolean→Numeric = No) — loud.
        if (pic.Category is PicCategory.Alphanumeric or PicCategory.National) return new(new ScaledCarrier(0), () => AlnumNum(PlaceValue(p), sending).Node);
        if (pic.Category == PicCategory.Boolean)
            return new(new ScaledCarrier(0), () => LoudNum($"boolean operand '{p.Item.CobolName}' in a numeric context (ISO §2023:8.8.1 — class boolean is not a numeric operand)").Node);
        // The numeric-edited de-edit lives on the INSTANCE entry (FieldNum); a static caller reaching one is a staged-out shape — loud (§1.4).
        if (pic.Category == PicCategory.NumericEdited)
            return new(new ScaledCarrier(0), () => LoudNum($"numeric-edited operand '{p.Item.CobolName}' in a context-free numeric read").Node);
        // A 16-byte UNSIGNED BinaryCapacity item (UInt128 carrier — kb/Work R10): the read enters on the unsigned-wide lane. Value paths (store/display/relation)
        // keep the full [0, 2^128) range; arithmetic funnels through CobolNum.Widen (loud beyond the Int128 intermediate), never a silent wrap.
        if (pic.IsUnsignedWideBinary)
            return new(new UnsignedWideCarrier(pic.Scale, Digits: pic.UnscaledDigitBound), () =>
            {
                using (K.B.Family(EmitFamily.BinaryPackedData)) return PlaceValue(p);
            });
        // An 8-byte UNSIGNED BinaryCapacity item (ulong carrier): every ulong value fits the Int128 engine — the read is lifted at THIS one site so
        // downstream arithmetic never mixes ulong with long, which C# rejects as ambiguous.
        if (pic.IsUnsignedLongBinary)
            return new(new ScaledCarrier(pic.Scale, Digits: pic.UnscaledDigitBound), () =>
            {
                using (K.B.Family(EmitFamily.BinaryPackedData)) return K.W(PlaceValue(p));
            });
        // Every exact item read states how many digits its unscaled value can have (PicInfo.UnscaledDigitBound), so the carrier decisions
        // downstream (a product, an aligned list) are made from a fact and not from hope.
        return new(new ScaledCarrier(pic.Scale, Digits: pic.UnscaledDigitBound), () => PlaceValue(p));
    }

    /// <summary>A report counter's STORAGE image (CONVERT's ANY source, §2023:15.19.3 AR7): the bytes of its implicit description, the 32-bit
    /// unsigned binary item <see cref="PicInfo.ReportCounterItem"/>, through the profile the report's counter item declares
    /// (<c>ReportModel.PageCounterRegister</c>, which the receiving place also reads) — the storage codec's one answer for any item of
    /// that description.</summary>
    public EmitExpr CounterStorageImage(BoundReportCounterRef n)
    {
        using var scope = Numeric();
        return NumValue.ImageOfNarrowed(K.B, Visit(n).Node, UnitProfile(n.Report.PageCounterRegister));
    }

    /// <summary>The operation a group's value is read for when it stands in a numeric position, named in the island's failure.</summary>
    private const string NumericGroupUse = "numeric use of group item";

    /// <summary>The tree of the unit being emitted, whose places every read builds.</summary>
    private TreeEmission CurrentTree() => ctx.RequiredTree("a numeric read");

    /// <summary>A node <paramref name="build"/> makes over <paramref name="tree"/>'s places, in the place-access family that owns them.</summary>
    private static EmitExpr OnPlaces(TreeEmission tree, Func<PlaceTree, EmitExpr> build)
    {
        using var scope = tree.Builder.Family(EmitFamily.PlaceAccess);
        return build(tree.Places);
    }

    /// <summary>The value at <paramref name="p"/>: the place tree's read (<see cref="PlaceTree.Read"/>), of the type the place stores (an item's carrier, a windowed or edited item's image,
    /// a slice's characters).</summary>
    internal EmitExpr PlaceValue(Place p) => OnPlaces(CurrentTree(), places => places.Read(p));

    /// <summary>A floating-point item's value: binary64.</summary>
    private static readonly NumCarrier FloatItemCarrier = new Binary64Carrier();

    /// <summary>⛔ A WINDOWED READ STATES THE ITEM'S DIGIT BOUND, AS A FIELD READ DOES: the value decoded from the image is the item's value, so its bound is the
    /// description's (PicInfo.UnscaledDigitBound), whether storage holds it as a field or as an image. The bound is kept here, since dropping it would make a product's lane
    /// depend on a storage decision the expression's lane (NumericLanes.LaneOf, read before storage is laid out) cannot see. A floating-point window is binary64.</summary>
    private static NumCarrier WindowedCarrier(DataItem item, PicInfo pic) => pic.IsFloat ? FloatItemCarrier
        : NumCarrier.OfScaled(pic.Scale, unsignedWide: pic.IsUnsignedWideBinary, pic.Category is PicCategory.Numeric ? pic.UnscaledDigitBound : 0);

    /// <summary>⛔ THE ONE RENDERING OF AN ALPHANUMERIC OR NATIONAL OPERAND READ IN A NUMERIC CONTEXT (ISO
    /// §2023:14.9.25.4 GR6d 3 — such an operand "is treated as if it were an unsigned integer of category numeric",
    /// over its rightmost 31 character positions; §2023:14.9.25.3 Table 16 makes the move valid). Five distinct
    /// operand shapes reach it — an alphanumeric/national LITERAL, a FIELD, a reference-modified result
    /// (§2023:8.4.3.3.4 GR6), a GROUP item's image (§2023:8.5.2.1) and the current RECORD area — and every one of them is
    /// the SAME rule, so they render through one call rather than five copies of the same interpolation.
    /// <para>The <paramref name="sending"/> context decides the CHECKED form (GR6 d) 1's EC-DATA-INCOMPATIBLE)
    /// through <see cref="SendingRefRules.AlphanumericChecked"/> — writing that question once here
    /// is what keeps the next operand shape automatic. Both halves matter: the size
    /// rule (a 40-character sender would wrap the Int128 carrier) and the raise.</para></summary>
    private static NumX AlnumNum(EmitExpr image, SendingRef sending)
    {
        using var scope = Numeric();
        return new(K.FromAlphanumeric(image, sending.AlphanumericChecked()), 0);
    }

    /// <summary>⛔ A FLOAT ITEM'S CONTENT ON ITS OWN CARRIER — <c>float</c> for binary32, <c>double</c> for
    /// binary64 — for a COPY of that content, never for arithmetic. The arithmetic read
    /// (<see cref="ReadOf"/>'s float arms) widens to binary64 because D16 evaluates there, and an ISO/IEC
    /// 60559 widening QUIETS a signaling NaN; a transfer §2023:14.9.25.4 GR6c makes "without change" must not take
    /// it. A windowed (image-stored) item decodes through the one windowed reader, <see cref="WindowedNode"/>, as a
    /// <see cref="WindowedRead.Content"/> read (the binary32 carrier lane, <c>NumericImage.ParseImageSingle</c>). The
    /// §2023:14.6.13.2 GR3 read check is decided by the ONE reader of that rule's exemption list,
    /// <see cref="SendingRefRules.FloatChecked"/>, exactly as on the arithmetic read.</summary>
    internal static EmitExpr FloatCarrier(PlaceTree places, Place p, SendingRef sending)
    {
        using var scope = Numeric();
        var pic = p.Item.Pic!;
        if (p.Item.StoreAsImage) return WindowedNode(places.Read(p), p.Item, pic, sending, WindowedRead.Content, places.Profile(p.Item)).Node;
        var read = places.Read(p);
        return sending.FloatChecked(pic) ? K.FloatSending(read) : read;
    }

    /// <summary>⛔ THE ONE WINDOWED NUMERIC READER — the value of a numeric leaf stored as its CHARACTER IMAGE
    /// (<see cref="DataItem.StoreAsImage"/>: whole-group-aliased / Tier-B), decoded from <paramref name="image"/>
    /// through the leaf's own profile. Three lanes, chosen by the PICTURE, and every reader that needs a windowed
    /// leaf's VALUE — the numeric renderer's own place arm, the table SORT's key comparer, a float item's
    /// content copy (<see cref="FloatCarrier"/>) and the operand text of a non-zoned windowed leaf
    /// — reaches them HERE, so a new lane lands once:
    /// <list type="bullet">
    /// <item>FLOAT — the window holds the item's IEEE interchange bytes and decodes through the distinctly-named
    ///   float lane, wrapped in CobolFloat.Sending (EC-DATA-NOT-FINITE, §2023:14.6.13.2 GR3) unless exempt, onto the carrier
    ///   <paramref name="read"/> names (<see cref="WindowedRead"/>).</item>
    /// <item>UNSIGNED 16-BYTE BINARY (<see cref="PicInfo.IsUnsignedWideBinary"/>) — ParseImageU128 reinterprets
    ///   bit-identically into the UInt128 lane, which keeps the item's full [0, 2^128) container range (kb/Work
    ///   R10); decoded SIGNED, a value at or above 2^127 turns negative — the scout's silent wrong answer, and a
    ///   wrong ORDER in a SORT. There is deliberately no 8-byte twin: ParseImage already returns an unsigned item's
    ///   full width as a non-negative Int128 and every ulong fits Int128, so only the 16-byte range needs it.</item>
    /// <item>EVERY OTHER FORM — the signed Int128 lane, THE FIXED-POINT SENDING-READ CHOKEPOINT: only
    ///   a WINDOWED leaf can hold content that fails its own numeric class condition (a native-carrier leaf can
    ///   only hold digits, which is exactly why ConditionRenderer folds `IS NUMERIC` on one to the constant true),
    ///   so this is where ISO §2023:14.6.13.2 GR2's EC-DATA-INCOMPATIBLE can arise: under checking
    ///   ParseImageSending raises for content that "would evaluate to false in a numeric class condition"; with
    ///   checking off, or in an exempt context, the decode stays the tolerant deterministic one the standard's
    ///   "undefined" permits.</item>
    /// </list>
    /// <paramref name="profile"/> is the item's numeric profile as the caller's tree references it (<see cref="PlaceTree.Profile"/>), or null for the unit's tree's own reference
    /// (<see cref="UnitProfile"/>).</summary>
    internal static NumX WindowedNode(EmitExpr image, DataItem item, PicInfo pic, SendingRef sending, WindowedRead read, EmitExpr? profile = null)
    {
        using var scope = Numeric();
        profile ??= UnitProfile(item);
        if (pic.IsFloat)
            using (K.B.Family(EmitFamily.FloatingData))
            {
                var decoded = K.ParseImageFloat(image, profile, binary32Carrier: read.OwnFloatCarrier(pic));
                return new NumX(sending.FloatChecked(pic) ? K.FloatSending(decoded) : decoded, WindowedCarrier(item, pic));
            }
        // The decode is the tree's one (NumValue.Decoded); the facts are WindowedCarrier's.
        using (K.B.Family(EmitFamily.BinaryPackedData))
            return new NumX(NumValue.Decoded(K.B, image, item, profile, sending).Unscaled, WindowedCarrier(item, pic));
    }


    /// <summary>Combine two scaled values with a COBOL operator, tracking the result scale (ISO §2023:8.8.1). EVERY
    /// operation runs in <see cref="Int128"/> — the carrier (DESIGN §18 #4 / numeric design D1): a product
    /// of two 18-digit operands is 36 digits and an aligned sum 19+, both past the long range MID-computation even
    /// when the final receiver fits. The leading <c>(Int128)</c> cast forces wide arithmetic whatever the leaf
    /// types; storage stays narrow (the store path truncates/rounds once, at the receiver).</summary>
    public NumX Combine(NumX a, string op, NumX b, in ReceiverContext rcv, bool outermost = false, bool keepWide = false)
    {
        // Saves/restores the ambient receiver, as Sum does (its remark says why).
        using var scope = Numeric();
        var saved = _rcv; bool savedOut = _outermost;
        _rcv = rcv;
        _outermost = outermost;
        try
        {
            NumX x = Operator(CombineCore(a, op, b));
            return keepWide ? x : Settle(x, rcv, outermost);
        }
        finally { _rcv = saved; _outermost = savedOut; }
    }

    private NumX CombineCore(NumX a, string op, NumX b)
    {
        // ⛔ AN APPROXIMATION THE ENGINE RETURNED IS NOT A FLOAT OPERAND. D16 evaluates an
        // expression in binary64 when an operand is a floating-point DATA ITEM, a float literal carrier or a float
        // RECEIVER, on the implementor's latitude (§2023:8.8.1.3). The sum of an ADD or SUBTRACT statement has a rule of its own
        // and is not formed here (SumCore). §2023:14.7.7 SR2 lists the floating-point usages, a floating-point literal and an
        // intrinsic function as separate bullets. A function's returned value is described with no usage at all — §2023:15.4.1 leaves "the
        // characteristics and representation of the returned value" to the implementor — and a non-integer native
        // power is an engine-computed approximation too (§2023:8.8.1.3: under native arithmetic the method of
        // evaluation is the implementor's). Beside operands that are NOT floats nothing licenses carrying them in
        // binary64, and doing so loses a digit: `COMPUTE R = 13.2 + FUNCTION SQRT(16)` into PIC 99V9 stored 17.1
        // (13.199999999999999 + 4.0 truncated) where SQRT(16) alone is exactly 4 and the sum is 17.2. So the
        // approximation enters the arithmetic through its shortest-round-trip decimal (CobolDec.FromApproximation:
        // an engine-produced approximation carries at most 17 meaningful digits, and the shortest decimal is the same
        // VALUE the binary64 carries; a float DATA ITEM is a different case, lifted by its exact value) and the operation runs on the
        // decimal lane; a float ITEM, a float literal carrier or a float receiver keeps the whole expression in
        // binary64 exactly as it always does (the approximation then stays a double beside it). GnuCOBOL, the precedent where
        // the ISO text is silent, evaluates every intrinsic result as a decimal.
        // Every producer of an Approximate Real is the binary64 function family's native landing and Power's non-integer arm.
        // ⛔ THE LANE IS NumericLanes.Combine's ANSWER, AND THE ARMS BELOW DISPATCH ON IT ALONE: the one rule the type 6 classifier bounds an
        // intermediate's exactness by, so the screen and this dispatch cannot disagree on where an operation is evaluated, and no arm asks the
        // operands a second time which of them owns the operation (NumericLaneDriftTests holds every operand pairing to it).
        var lane = NumericLanes.Combine(a.Carrier.Lane, b.Carrier.Lane, _rcv.Real, StandardDecimal);
        // STANDARD / STANDARD-DECIMAL arithmetic (§2023:8.8.1.5): every operation of an arithmetic expression
        // evaluates in SDIDI form (decimal128 semantics), rounded per-op to 34 significant digits with the
        // INTERMEDIATE ROUNDING mode (§2023:11.9.11) and range-checked at the decimal128 bounds (§2023:8.8.1.5.2 GR2);
        // the receiver's ROUNDED applies only at the final transfer (§2023:14.7 NOTE 1). This branch runs BEFORE
        // the D16 float branch: under a standard mode a FLOATING-POINT operand converts into SDIDI form via
        // the §2023:8.8.1.5.1 implementor-defined conversion (CobolDec.FromBinary64 — the exact value of the IEEE value
        // rounded once to 34 digits under INTERMEDIATE ROUNDING; see DecOperand) and the operation itself is the
        // SDIDI one. A float item that is the WHOLE expression (`COMPUTE R = F`) converts through the same function,
        // at the store (NumericStoreEmitter.StoreArith).
        // ⛔ AND A NATIVE OPERATION WITH AN SDIDI-CARRIED OPERAND EVALUATES ON THE SDIDI TOO. The
        // Dec producers under NATIVE arithmetic are a floating-point numeric-EDITED sender, lifted onto the Dec lane by FieldNum in
        // every mode, and a function's or a power's SDIDI value (an approximation's shortest decimal, NUMVAL's parse, a quotient). A LITERAL IS
        // NOT ONE: LiteralNum holds it exactly in either notation, so `A * B + 0.0E+0` is `A * B + 0.0` and INTERMEDIATE ROUNDING
        // reaches neither (CONFORMANCE.md A.1 items 82 and 123).
        // The branch tests the CARRIER: a Dec has no compile-time
        // scale, and landing it into Int128 at the operation's static scale truncated `2 ** -2 + 1` to 1 (the
        // additive arm) and did not compile at all for `*` and `/` (a raw Dec into an Int128 slot — CS1503). The
        // SDIDI carries the power and the approximation alike, so the operation
        // computes there and the result lands ONCE at the receiver (TryStore(CobolDec), checked). The float lane
        // keeps precedence when a float operand or a float receiver is present (native float arithmetic is IEEE,
        // D16).
        // MOD and REM with such an operand form the remainder of the exact values (IntrinsicBody.ModWhole, RemWhole).
        // ⛔ EXCEPT A NESTED QUOTIENT, WHICH HAS ONE RULE ON EVERY NATIVE LANE (CONFORMANCE.md DOC-A.1-123): the quotient truncated at the working scale (Divide). An SDIDI-carried operand is
        // not only a function's or an approximation's: a product the compiler cannot bound within 77 digits (two intrinsic
        // values, an intrinsic beside a wide item) is formed there too (Multiply), and its quotient taken here at 34
        // digits under the INTERMEDIATE ROUNDING mode made `FUNCTION INTEGER (X) * FUNCTION INTEGER (Y) / 7 * 7` 2.000000
        // where `X * Y / 7 * 7` is 1.999999. A literal's notation does not change that rule either: `2.0E0 / 7 * 7` is
        // the same 1.999999.
        if (StandardDecimal) return DecBinary(op, a, b);
        if (lane != NumericLane.Binary64)
        {
            a = LiftApproximation(a, native: true);
            b = LiftApproximation(b, native: true);
        }
        switch (lane)
        {
            // D16 (NATIVE arithmetic): any expression with ≥1 float operand evaluates ENTIRELY in IEEE binary64 (a
            // single-precision operand widens exactly) — native COBOL float arithmetic is IEEE binary, never decimal
            // (§2023:8.8.1.3 implementor-defined; STANDARD-BINARY is obsolete, 2023 §2023:8.8.1.4.1 NOTE). +,-,*,/ are native
            // double ops, and an exact value is read as binary64 itself (RealOf), an infinity included (MAX (I W) + 1).
            case NumericLane.Binary64:
                return CombineReal(DeU(a), op, DeU(b));
            // ⛔ AN EXACT WIDE INTERMEDIATE BESIDE AN SDIDI-CARRIED OPERAND KEEPS EVERY DIGIT (DOC-A.1-123). A nested
            // product past the Int128 carrier is exact on the wide form, and the sums, differences and products above it stay exact
            // — but the wide form's scale is the compiler's and an SDIDI value's (a power,
            // a function's SDIDI value) is a run-time fact, so the pair on the SDIDI lane below would lower the wide value to its
            // 34-digit round-to-odd image: `(P + FUNCTION NUMVAL ("2")) - P` of a 39-digit P would store 0. Native
            // evaluation is the implementor's (§2023:8.8.1.3) and CLAUDE.md rule 1 sends the latitude to GnuCOBOL, whose cob_decimal sum,
            // difference and product are exact. So the operation forms the run-time-scaled exact value (ExactCarrier, CobolExact):
            // exact on the wide form, the SDIDI only past its 77 digits; every +, - and * over it stays there, and it settles like a
            // nested product (Settle: rounded once at the resultant, compared exactly, lowered by round-to-odd otherwise). A NESTED
            // quotient over one is the truncated quotient at the working scale, the one rule of every native lane (Divide), on the
            // same carrier; a final-transfer quotient is the exact quotient of the exact values rounded once to 34 digits by round-to-odd
            // (ExactFinalQuotient). A scaled Int128 operand beside an SDIDI one keeps the SDIDI lane: its digit bound is within the lane's
            // exact 38-digit operand and the 34-digit result is DOC-A.1-82's published lane determination.
            case NumericLane.Exact when a.Carrier is ExactCarrier || b.Carrier is ExactCarrier || a.Carrier is SdidiCarrier || b.Carrier is SdidiCarrier:
                return op != "/" ? ExactBinary(op, a, b)
                    : NestedQuotient ? ExactQuotient(a, b) : ExactFinalQuotient(a, b, ctx.CurrentOptions.IntermediateRounding);
            // ⛔ THE SDIDI LANE DOES NOT TAKE THE UNSIGNED-WIDE FUNNEL. An operand of an SDIDI operation is lifted by §2023:8.8.1.5.2
            // r1 — "If the operand value cannot be expressed exactly in an SDIDI, the value is rounded according to the rules
            // in 11.9.11" — and a 16-byte unsigned container value in [2^127, 2^128) is 39 digits, rounded to the SDIDI's 34
            // (DecOperand → CobolDec.FromUnsigned, as a relation's operand already was). Narrowing it here first
            // made `COMPUTE Q = W + 0` over W = 2^128 - 1 a size error although the sum, and the receiver, hold it; and the
            // result lands through FixedPointStore.TryStore(CobolDec)'s unsigned arm (CobolDec.ToUnscaledMagnitude).
            case NumericLane.Sdidi:
                return op == "/" && NestedQuotient ? Divide(a, b) : DecBinary(op, a, b);
            // The Int128 lane, or the exact form its digit bounds need (a wide operand's included). The unsigned-wide funnel: on the NATIVE
            // lanes an ARITHMETIC operand enters the engine's documented Int128 intermediate through CobolNum.Widen — a value beyond it raises
            // the size-error condition (ON SIZE ERROR catches it; without the phrase it is loud), never a silent two's-complement wrap. The
            // VALUE paths (store/display/relation) never come through here and keep the full [0, 2^128) range.
            default:
                return CombineNative(DeU(a), op, DeU(b));
        }
    }

    /// <summary>The receiver facts the lane of an expression rendered now depends on (<see cref="LaneContext"/>).</summary>
    internal LaneContext CurrentLaneContext =>
        new(ctx.CurrentOptions.Arithmetic, _rcv.Real, _rcv.Scale, _rcv.FloatEdited, _rcv.KeepsSignificance,
            ChecksIntermediateRange, _rcv.FloatInSet);

    /// <summary>⛔ THE RENDERED CARRIER AGREES WITH THE NODE'S LANE, OR THE COMPILATION STOPS: the lane of
    /// every numeric node is <see cref="NumericLanes.LaneOf"/>, the one function the type 6 classifier also reads, and a node the
    /// renderer carries on a lane outside it is an internal compiler error in every build, so the whole conformance corpus is the drift
    /// test of the two. Where the node's facts decide one Int128 or wide carrier, its scale and digit bound must agree as well (the
    /// later lane decisions read them). A node that is a statement's final transfer (<c>_outermost</c>) lands at the receiver and is
    /// not a lane of the expression.</summary>
    private NumX AssertLane(BoundExpr node, NumX x, bool outermost, string operands = "")
    {
        Operator(x);
        if (outermost) return x;
        var expected = NumericLanes.LaneOf(node, CurrentLaneContext);
        var got = x.Carrier.Lane;
        bool agrees = expected.Lanes.Contains(got)
            && (!expected.Known || got is not (NumericLane.Scaled or NumericLane.Wide) || (x.Scale == expected.Scale && x.Digits == expected.Digits));
        return agrees ? x : throw new InvalidOperationException(
            $"INTERNAL COMPILER ERROR (kb/Work PB5891 R3-1): a {node.GetType().Name} ({(node is BoundBinary b ? $"operator {b.Op}" : "its operation")}) is rendered on the {got} lane (scale {x.Scale}, "
            + $"digits {x.Digits}), but its lane is {string.Join(" or ", expected.Lanes.Order())}"
            + (expected.Known ? $" (scale {expected.Scale}, digits {expected.Digits})" : "") + operands
            + " — NumericLanes.LaneOf and the renderer disagree");
    }

    /// <summary>One operation on the SDIDI lane at the program's INTERMEDIATE ROUNDING mode — the operands lifted by
    /// <see cref="DecOperand"/> (a fixed-point value exactly, a float by its exact value rounded once, an exact wide
    /// intermediate by round-to-odd). The ONE spelling of the four operators for every caller that takes an operation
    /// there: the standard-decimal engine, an SDIDI-carried native operand and an exact wide operand whose
    /// operation has no wide form. Under native arithmetic the result carries the operation's precision
    /// rule (the larger for a sum, difference or quotient, the sum for a product) as the exact lanes do, so a nested
    /// quotient above it takes the same working scale whichever lane carried its dividend: at compile
    /// time when both operands' precisions are known, else in the <see cref="NumX.WithPrecision"/> spelling that carries
    /// it at run time (an operand of run-time precision is never given 0).</summary>
    private NumX DecBinary(string op, NumX a, NumX b)
    {
        if (op is not ("+" or "-" or "*" or "/")) return a;
        var left = DecOperandNode(a); var right = DecOperandNode(b);
        // ⛔ A NATIVE FINAL-TRANSFER QUOTIENT IS ROUNDED ONCE, AT THE RECEIVER (DOC-A.1-123): round-to-odd at 34 digits.
        // Only the STANDARD-DECIMAL lane rounds the quotient itself, its quotient being an SDIDI value (§2023:8.8.1.5); a nested
        // native quotient never comes here (Divide).
        // A FLOATING-POINT EDITED receiver whose significand holds 33 to 36 digits (§2023:13.18.40.3 SR15) is not two digits coarser than
        // the 34, so the final transfer's quotient keeps its significand plus two (CobolDec.DivFinal): the receiver's
        // one rounding sees the exact quotient's, as a narrower receiver's does.
        var value = op == "/" && !StandardDecimal
            ? K.DecDivFinal(left, right, IntermediateModeNode, FinalTransferSignificandDigits)
            : K.DecDyadic(op[0], left, right, IntermediateModeNode);
        // Under STANDARD-DECIMAL no nested quotient reads a precision; a quotient here is a final transfer's (Divide owns
        // every nested one), so nothing above it reads its precision either.
        // §2002:8.8.1.3.2/.4/.5 — each result is the exact result truncated to 32 digits, in the SIDI's range (StandardIntermediate).
        if (StandardIntermediate) value = K.DecToSidi(value, IntermediateModeNode);
        if (StandardDecimal || op == "/") return new NumX(value, new SdidiCarrier());
        return OperationPrecision(op, a, b) is { } precision
            ? new NumX(value, new SdidiCarrier(precision))
            : new NumX(value, new SdidiCarrier(), K.DecWithPrecisionOperation(op[0],
                WithPrecisionOperand(a, left), WithPrecisionOperand(b, right), IntermediateModeNode));
    }

    /// <summary>One native sum, difference or product on the run-time-scaled EXACT carrier (<see cref="ExactCarrier"/>):
    /// the operands as their exact values (<see cref="ExactOperand"/>), the operation exact on the wide form and the
    /// SDIDI only past it, at the program's INTERMEDIATE ROUNDING mode (<c>CobolExact.Add</c>). The result carries the operation's
    /// precision rule (the larger for a sum or difference, the sum for a product) at compile time when both operands' are known,
    /// and in the value itself otherwise, so a nested quotient above it takes the same working scale as on every other lane.</summary>
    private NumX ExactBinary(string op, NumX a, NumX b) =>
        new(K.ExactOperation(op[0], ExactOperandNode(a), ExactOperandNode(b)), new ExactCarrier(OperationPrecision(op, a, b)));

    /// <summary>A NESTED native quotient on the run-time-scaled exact carrier: truncated at the working
    /// scale <c>CobolNum.NestedQuotientScale</c> derives at run time from the receiver's scale and the precision the values carry
    /// (<c>CobolExact.DivTruncated</c>), exactly the value <see cref="Divide"/> forms on the other lanes; the larger precision.</summary>
    private NumX ExactQuotient(NumX a, NumX b) =>
        new(K.ExactDivTruncated(ExactOperandNode(a), ExactOperandNode(b), _rcv.Scale), new ExactCarrier(OperationPrecision("/", a, b)));

    /// <summary>⛔ THE PRECISION RULE OF AN OPERATION WHOSE CARRIER HAS NO COMPILE-TIME SCALE (the SDIDI and the run-time-scaled exact form): the sum of the
    /// operands' for a product, the larger for a sum, difference or quotient; <c>null</c> when only the run time knows an operand's.</summary>
    private static int? OperationPrecision(string op, NumX a, NumX b) =>
        KnownPrecision(a) is { } pa && KnownPrecision(b) is { } pb ? op == "*" ? pa + pb : Math.Max(pa, pb) : null;

    /// <summary>The fraction digits an operand's operands carry when the compiler knows them; <c>null</c> for an SDIDI or exact value
    /// whose precision only the run time knows.</summary>
    private static int? KnownPrecision(NumX x) => x.Precision ?? (x.Carrier is SdidiCarrier or ExactCarrier ? null : x.Scale);

    /// <summary>The <c>CobolDecWithPrecision</c> spelling of an SDIDI operation's operand whose plain SDIDI spelling is
    /// <paramref name="dec"/> its own <see cref="NumX.WithPrecision"/> when an
    /// operation below it built one; the value with the fraction digits it is held at when it is a run-time-precision leaf
    /// (a NUMVAL value's written places, a power's or a function's result's; <c>CobolDec.FractionDigits</c>); else the value
    /// with the precision the compiler knows.</summary>
    private static EmitExpr WithPrecisionOperand(NumX x, EmitExpr dec) =>
        x.WithPrecision is { } withPrecision ? withPrecision
        : x.RuntimePrecision
            ? K.DecOwnPrecision(dec)
            : K.DecWithKnownPrecision(dec, x.FractionPrecision);

    /// <summary>An engine-produced binary64 approximation as the SDIDI of its shortest round-trip decimal
    /// (<c>CobolDec.FromApproximation</c>, which <see cref="DecOperandExact"/> applies to the same operand — the VALUE is
    /// unchanged); every other operand passes through.</summary>
    private static NumX LiftApproximation(NumX x, bool native) =>
        x is { Carrier: Binary64Carrier { Approximate: true } } ? new NumX(K.DecFromApproximation(x.Node, native), new SdidiCarrier()) : x;

    /// <summary>The binary64 lane of <see cref="CombineCore"/> — the floating arm of the native dispatch whose other
    /// arm is <see cref="CombineNative"/>, and it owes the SAME size-error rules (the
    /// two-arm shape). Where checking is enabled (<see cref="Checked"/>) each operation is the checked runtime twin
    /// of the scaled carrier's: a zero divisor is EC-SIZE-ZERO-DIVIDE (§2023:14.7.5 case 2, as <c>CobolNum.Divide</c>), and
    /// a result outside binary64 is EC-SIZE-OVERFLOW / -UNDERFLOW (case 5, as <see cref="InCheckedRange"/>).
    /// Unchecked, the sum, difference and product are the bare IEEE operators, exactly as the scaled lane's unchecked
    /// operators wrap; the QUOTIENT is <c>CobolFloat.Div</c>, because a zero divisor is case 2 whether or not checking
    /// is enabled — the same rule <c>CobolNum.Divide</c> and <c>CobolDec.Div</c> keep (the bare
    /// <c>/</c> stored +Infinity and ran on, where CONFORMANCE.md DOC-A.1-70 terminates).</summary>
    private NumX CombineReal(NumX a, string op, NumX b)
    {
        // A product and a quotient ask the operands' own values, a sum and a difference their nearest binary64 (CobolFloat.Multiply, OperandChecked).
        if (op[0] is '*' or '/' && (MayLeaveBinary64(a) || MayLeaveBinary64(b)))
            return new NumX(K.FloatOfExact(op[0], FactorOf(a), FactorOf(b), RangeChecks ?? K.Checks(SizeChecks.None)), new Binary64Carrier());
        var x = RealOperand(a); var y = RealOperand(b);
        return new NumX(K.FloatBinary(op[0], x, y, RangeChecks), new Binary64Carrier());

        static EmitExpr FactorOf(NumX x) => MayLeaveBinary64(x) ? ExactOperandNode(x) : RealOf(x);
    }

    // Plain STANDARD arithmetic (2002; obsolete 2014, removed 2023 — Annex E.2 item 21) uses the standard
    // intermediate data item, which for these operands IS the standard DECIMAL form — STANDARD routes to the
    // same CobolDec engine as STANDARD-DECIMAL (DataBinder.BindDeclarations documents the bind-side rationale).
    // ⛔ The SET lives in ONE place — ArithmeticModes.IsDecimalEngine: two other sites had written
    // it out again and both had dropped ARITHMETIC IS STANDARD from it.
    internal bool StandardDecimal => ArithmeticModes.IsDecimalEngine(ctx.CurrentOptions.Arithmetic);

    /// <summary>⛔ ARITHMETIC IS STANDARD — the 2002 mode, obsolete 2014, removed 2023 — is NOT the SDIDI's model that
    /// <see cref="StandardDecimal"/> names, though it runs the same <c>CobolDec</c> carrier: its intermediate is
    /// the STANDARD INTERMEDIATE DATA ITEM, "a precision of 32 decimal digits" in the range 10^-999 to 10^1000 - 10^968
    /// (§2002:8.8.1.3.1.1; §2014:8.8.1.3.1.1), every operation's result the exact result TRUNCATED to 32 digits
    /// (§2002:8.8.1.3.2, §2002:8.8.1.3.4, §2002:8.8.1.3.5), and ROUNDED to 31 digits only where §2002:8.8.1.3.1.3 says (a
    /// comparison, a function argument with no equivalent expression, a move to a resultant without ROUNDED). The decimal
    /// engine's operations run at TRUNCATION and each result is cut by <c>CobolDec.ToSidi</c> (<see cref="DecBinary"/>);
    /// <see cref="SidiRoundedNode"/> is the 31-digit rounding.</summary>
    internal bool StandardIntermediate => ctx.CurrentOptions.Arithmetic == ArithmeticMode.Standard;

    /// <summary>Is the decimal engine in force for a mode whose operands are decimal128's, with its exception conditions
    /// (§2014:8.8.1.5.1, §2023:8.8.1.5.2)? Not under ARITHMETIC IS STANDARD, whose intermediate is no ISO/IEC 60559 item.</summary>
    private bool StandardDecimalOperands => StandardDecimal && !StandardIntermediate;

    /// <summary>The mode the decimal engine's own operations run at: the program's INTERMEDIATE ROUNDING, except under standard
    /// arithmetic, whose operation results are TRUNCATED (§2002:8.8.1.3.2) — PROHIBITED excepted, which stays PROHIBITED so an
    /// inexact result is the size error §2014:8.8.1.3.1.3.3 names.</summary>
    internal EmitExpr IntermediateModeNode => K.Mode(ArithmeticModes.IntermediateRoundingOf(ctx.CurrentOptions));

    /// <summary>The arithmetic a decimal intrinsic body evaluates its equivalent arithmetic expression in, as a node: <c>DecArithmetic.Sdidi(mode)</c>, the 34-digit SDIDI (§2023:8.8.1.5.2), or under ARITHMETIC IS STANDARD
    /// <c>DecArithmetic.Standard(mode, rounding)</c>, the 32-digit standard intermediate data item (§2002:8.8.1.3), each operation at <see cref="IntermediateModeNode"/>; <c>rounding</c> is the mode
    /// a function argument with no equivalent expression is rounded in where the dialect rounds it (<c>IntrinsicCarrierRules.RoundsStandardArgument</c>), else no rounding.</summary>
    internal EmitExpr DecArithmeticNode
    {
        get
        {
            using var scope = Numeric();
            if (!StandardIntermediate) return K.B.Call(RuntimeRefs.DecArithmetic.Sdidi, null, IntermediateModeNode);
            var roundingType = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.CobolRounding]);
            EmitExpr rounding = IntrinsicCarrierRules.RoundsStandardArgument(IntrinsicFunction.Integer, ctx.Data.DialectLevel)
                ? K.B.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.CobolRounding), K.Mode(SidiRoundingOf))
                : K.B.Default(roundingType);
            return K.B.Call(RuntimeRefs.DecArithmetic.Standard, null, IntermediateModeNode, rounding);
        }
    }

    /// <summary>The rounding a standard intermediate data item takes where §2002:8.8.1.3.1.3 rounds it to 31 digits — "as described
    /// for the ROUNDED phrase", so NEAREST-AWAY-FROM-ZERO — or, in 2014, the INTERMEDIATE ROUNDING mode in effect
    /// (§2014:8.8.1.3.1.3.1 to .4). TRUNCATION, written or implied, keeps the 2002 sentence (§2014:8.8.1.3.1.3.4) and so the 2002 rounding: it
    /// is the operations that TRUNCATION truncates. The DEFAULT ROUNDED clause has no part in it: it applies "to any explicit ROUNDED
    /// phrase that does not include an explicit MODE phrase" (§2014:11.9.5.2 GR1), and none is written where an intermediate is compared, passed or
    /// moved without one. Determination D-STANDARD-INTERMEDIATE-ROUNDING (docs/conformance/3).</summary>
    private CobolRounding SidiRoundingOf => ctx.CurrentOptions.IntermediateRounding == CobolRounding.Truncation
        ? CobolRounding.NearestAwayFromZero
        : ctx.CurrentOptions.IntermediateRounding;

    /// <summary>The decimal text <paramref name="x"/> has where standard arithmetic ROUNDS a standard intermediate data item to
    /// 31 digits (§2002:8.8.1.3.1.3): <paramref name="dec"/> itself for any other mode, and for an operand that is no arithmetic
    /// result (a data item or literal of at most 31 digits is already within it).</summary>
        internal EmitExpr SidiRoundedNode(NumX x)
    {
        using var scope = Numeric();
        return StandardIntermediate && x.Carrier is SdidiCarrier ? K.DecToSidiRounded(x.Node, K.Mode(SidiRoundingOf)) : x.Node;
    }

    /// <summary>Render an operand in SDIDI form: an already-decimal intermediate passes through; a fixed-point
    /// value within <see cref="ExactLiftDigits"/> lifts EXACTLY via <c>CobolDec.From</c>, and one that may hold more (a 16-byte binary
    /// container, an operand of unknown bound) ROUNDS via <c>CobolDec.FromParsed</c> / <c>FromUnsigned</c> under the
    /// INTERMEDIATE ROUNDING mode (§2023:8.8.1.5.2 GR1); a FLOAT
    /// (Real) operand converts via <c>CobolDec.FromBinary64</c> — the §2023:8.8.1.5.1 implementor-defined float→SDIDI
    /// conversion: the binary64's exact value rounded once to 34 digits under the INTERMEDIATE ROUNDING mode
    /// (§2023:8.8.1.5.2 GR1), except an engine-produced approximation (<see cref="Binary64Carrier.Approximate"/>), which
    /// is its shortest round-trip decimal (<c>CobolDec.FromApproximation</c>).</summary>
    // ⛔ THE LIFT OF AN OPERAND THAT MAY OUTGROW THE LANE IS THE ROUNDING ONE, IN EVERY MODE.
    // §2023:8.8.1.5.2 GR1: "If the operand value cannot be expressed exactly in an SDIDI, the value is rounded according to
    // the rules in 11.9.11" — and a 16-byte binary container (a COMP-5 of 19 or more digits; BINARY-DOUBLE is 8 bytes and lifts exactly) owns 39 digits, so its
    // NumX.Digits bound is past the SDIDI's 34 (and an operand of unknown bound, Digits 0, may be anything). The exact
    // `CobolDec.From` put such a significand INTO the intermediate unrounded, past the 34-digit invariant every
    // CobolDec operation assumes, and the next operation took Int128.MinValue's magnitude and raised a size error for
    // `COMPUTE R = S + 1` whose value R holds. The lane is the SDIDI's under STANDARD-DECIMAL and under a NATIVE
    // statement that carries a Dec operand (CombineCore: a NUMVAL value, an approximation); both round, at the lift,
    // an operand the lane cannot carry exactly — past 34 digits under STANDARD-DECIMAL, past the native lane's 38-digit
    // exact scratch otherwise (ExactLiftDigits; CONFORMANCE.md DOC-A.1-123). The ROUND-TO-ODD consumers (the
    // exact product and quotient, DecOperandExact) keep the exact lift ON PURPOSE: they reduce the exact value ONCE,
    // and an operand pre-rounded to 34 digits would be rounded twice.
    // An UNSIGNED-WIDE operand takes the same rule through its own twin (CobolDec.FromUnsigned): its range [0, 2^128)
    // is past the Int128 the arithmetic funnel (DeU / Widen, DOC-A.1-179 (2)) admits, but this method is also the
    // lift of a RELATION's operand and of a function argument, which compare and convert the VALUE.
    // ⛔ ONE PREDICATE DECIDES, FOR EVERY CARRIER. An unsigned-wide arm must not rewrite the question
    // ("an unsigned-wide operand rounds") ahead of LiftRounds, with a `x.U ||` of its own: that is two
    // statements of one rule. The carrier picks only the TWIN that rounds (FromUnsigned / FromParsed); WHETHER the
    // lift rounds is LiftRounds' answer from the operand's digit bound, so an unsigned operand whose bound is provably
    // within ExactLiftDigits would lift exactly like a signed one. None does today, by the container's own bound: a
    // 16-byte unsigned container owns [0, 2^128), 39 digits (PicInfo.UnscaledDigitBound), and a signed one owns 39 as
    // well - which is why a 36-digit value in `PIC 9(31) COMP-5` and in `PIC S9(31) COMP-5` both round to 34 digits on
    // the native Dec lane (the pb3018 golden pins the pair), where a DISPLAY item's exact bound (at most 31) never
    // rounds. DOC-A.1-82 carries the determination.
    public EmitExpr DecOperandNode(NumX x)
    {
        using var scope = Numeric();
        return !LiftRounds(x.Carrier) ? SidiOperand(x, DecOperandExact(x))
            : SidiOperand(x, x.Carrier is UnsignedWideCarrier ? K.DecLiftRoundedUnsigned(x.Node, x.Scale, IntermediateModeNode)
            : K.DecLiftRounded(x.Node, x.Scale, IntermediateModeNode));
    }

    /// <summary>An operand "not already contained in a standard intermediate data item" is "converted into" one
    /// (§2002:8.8.1.3.1 GR1): a fixed-point operand of more than 32 digits, or of a bound the compiler cannot prove, is cut to its 32
    /// digits, and so is the value of a floating-point item, whose infinity is "too large … to be contained in a standard intermediate data item"
    /// (§2014:8.8.1.3.1 GR2, EC-SIZE-OVERFLOW): that item holds no infinity. (Only a standard floating-point usage comes here: an operation
    /// over a float-short, float-long or float-extended item is native, §2014:8.8.1.3.) An operand already a decimal intermediate (an
    /// operation's result), a function's approximation (<see cref="FunctionValue"/> makes it the item) and an operand of at most 32 digits
    /// pass as they are.</summary>
    private EmitExpr SidiOperand(NumX x, EmitExpr dec) =>
        StandardIntermediate && x.Carrier is not (SdidiCarrier or Binary64Carrier { Approximate: true }) && !(x.Digits >= 1 && x.Digits <= CobolDec.SidiDigits)
            ? K.DecToSidi(dec, IntermediateModeNode) : dec;

    /// <summary>Does lifting <paramref name="x"/> into the SDIDI ROUND it (§2023:8.8.1.5.2 GR1)? The ONE answer to that
    /// question: <see cref="DecOperand"/> acts on it and the intrinsic renderer asks it of a function's argument
    /// (<see cref="ArgumentCarrier.LiftRounds"/>), so a function whose equivalent arithmetic
    /// expression lifts its argument is routed to the SDIDI exactly when the lift would change the value. A Dec, a
    /// float and a wide intermediate are already SDIDI-bound (the float's conversion is §2023:8.8.1.5.1's, not a rounding
    /// of an exact value); a fixed-point operand, signed or UNSIGNED-WIDE alike, whose digit bound is past
    /// <see cref="ExactLiftDigits"/> or unknown (Digits 0, nothing provable) rounds.</summary>
    internal bool LiftRounds(NumCarrier x) =>
        x is ScaledCarrier or UnsignedWideCarrier && !(x.Digits >= 1 && x.Digits <= ExactLiftDigits);

    /// <summary>The widest digit bound <see cref="DecOperand"/> lifts EXACTLY. Under STANDARD-DECIMAL it is the SDIDI's
    /// own 34 (§2023:8.8.1.5.2 GR1 rounds every wider operand). Under NATIVE arithmetic the Dec lane (DOC-A.1-82) carries an
    /// exact operand of up to 38 digits — <c>CobolDec.AddSigned</c>'s wide scratch — and reduces it ONCE
    /// at the result, and a native relation compares such a value exactly (DOC-A.1-179 (3)); pre-rounding a 35- to
    /// 38-digit product to 34 there rounded it twice and made `A18 * B18 + FUNCTION NUMVAL ("0") = A18 * B18` true. Only a bound past that scratch — a 16-byte container's 39th digit, or an unknown bound — rounds at the lift
    /// in a native statement.</summary>
    private int ExactLiftDigits => StandardDecimal ? SdidiDigits : NativeDecExactDigits;

    /// <summary>The native Dec lane's exact operand width: <c>CobolDec.AddSigned</c>'s 38-digit wide scratch.</summary>
    private const int NativeDecExactDigits = 38;

    /// <summary>An operand in SDIDI form with a fixed-point value lifted EXACTLY, whatever its width — the form the
    /// round-to-odd product and quotient consume (see <see cref="DecOperand"/>).</summary>
    private EmitExpr DecOperandExact(NumX x) => x.Carrier switch
    {
        SdidiCarrier => x.Node,
        Binary64Carrier { Approximate: true } => K.DecFromApproximation(x.Node, native: !StandardDecimalOperands),
        // a float ITEM: its exact value, rounded once; under STANDARD-DECIMAL a signaling NaN is the invalid operation (§2023:8.8.1.5.1)
        Binary64Carrier => K.DecFromBinary64(StandardDecimalOperands ? K.FloatSignalInvalid(x.Node) : x.Node, IntermediateModeNode, native: !StandardDecimalOperands),
        WideCarrier => K.WideToDec(x.Node, x.Scale),   // the lowering: round-to-odd, 34 digits
        ExactCarrier => K.ExactImage(x.Node),          // the same lowering of a run-time-scaled one
        UnsignedWideCarrier => DecOperandExact(DeU(x)),
        ScaledCarrier => K.DecFrom(x.Node, x.Scale),
    };

    /// <summary>The SDIDI's precision (decimal128, ISO §2023:8.8.1.5.2 NOTE 2): an exact operand whose
    /// <see cref="NumX.Digits"/> bound is within it lifts with no rounding. Its one spelling is <see cref="ArithmeticModes.SdidiDigits"/>.</summary>
    private const int SdidiDigits = ArithmeticModes.SdidiDigits;

    private NumX CombineNative(NumX a, string op, NumX b) => op switch
    {
        "+" or "-" => CombineAdditive(a, op, b),
        "*" => Multiply(a, b),
        "/" => Divide(a, b),
        _ => a,
    };

    /// <summary>⛔ MULTIPLICATION ON THE EXACT CARRIER, DECIDED FROM THE OPERANDS' DIGIT BOUNDS.
    /// Scales add, so the product of an N-digit and an M-digit UNSCALED value is below 10^(N+M) — and that, not the
    /// operands' values, is what leaves the <see cref="Int128"/> carrier: <c>PIC 9V9(30)</c> times <c>PIC 9V9(30)</c>
    /// is the product 3.375 of 1.5 and 2.25, and the product of their 31-digit unscaled values is 61 digits. The
    /// emitter multiplied them unchecked, so a legal statement (§2023:14.7.7 SR2a limits the COMPOSITE of operands to 31
    /// digits, not the unscaled product) wrapped modulo 2^128 and stored a wrong product with no condition —
    /// §2023:14.9.26.4 GR1/GR2: "The product of the multiplier and the multiplicand is stored".
    /// <list type="bullet">
    ///   <item><b>Both bounds known and N+M ≤ 38</b> — the product provably fits: a bare multiply, with no
    ///         overflow check even under a size-error phrase (it cannot overflow).</item>
    ///   <item><b>Both bounds known and N+M &gt; 38, and this product IS the final transfer to a resultant</b>
    ///         (<see cref="_outermost"/> — a single-receiver COMPUTE, MULTIPLY BY, MULTIPLY GIVING, and EACH receiver of a
    ///         several-receiver MULTIPLY GIVING or product-rooted COMPUTE, which render per receiver like DIVIDE from
    ///         operands evaluated once) — the exact 256-bit product is rounded ONCE to the resultant's scale with the
    ///         resultant's own mode
    ///         (<c>CobolDec.MulAtScale</c>, the multiplicative twin of the outermost division). It does not matter how
    ///         wide the resultant is: a 16-byte COMP-5 item owns a 38-digit container (DOC-A.1-208, kb/Work R10), where an
    ///         SDIDI product keeps 34 and the receiver's ROUNDED phrase — PROHIBITED included — would never see the tail
    ///         (<c>E * F</c> of two 20-digit operands into <c>PIC S9(31) COMP-5</c>
    ///         would store …5370000 for …5361999). A product past the Int128 carrier at that scale is the size error
    ///         condition, never a rounding.</item>
    ///   <item><b>Both bounds known and N+M &gt; 38, NESTED in a larger expression or in a receiver-less one</b> — it is not
    ///         the final transfer, so it keeps EVERY digit: the exact 256-bit product as a <see cref="WideCarrier"/> value
    ///         (<c>CobolWide.Mul</c>), whenever the bounds prove it fits <c>CobolWide.MaxDigits</c> (77) digits.
    ///         The implementor's intermediate (§2023:8.8.1.3: "Native arithmetic is an implementor-defined method of evaluating an
    ///         arithmetic expression") follows GnuCOBOL, whose <c>cob_decimal_mul</c> / <c>cob_decimal_add</c> are exact: `A * B - C * D`
    ///         over PIC 9(21) operands is exactly 1, where a 34-digit SDIDI would round each 41-digit product
    ///         and the cancellation would keep only the rounding error (stored 10000000). The sums, differences and negations above it
    ///         stay exact on the same form (<see cref="CombineAdditive"/>, <see cref="Negate"/>), and the value is SETTLED once, at
    ///         the public entry (<see cref="Settle"/>): into the receiver's scale and mode at the final transfer — §2023:14.7.7 GR3
    ///         NOTE 1, ROUNDED sees every digit, for a 16-byte COMP-5 receiver as for a PICTURE-limited one — else into the SDIDI.
    ///         A product whose BOUND passes 77 digits (two intrinsic values, 39 + 39) takes the run-time-scaled exact carrier
    ///         (<see cref="ExactBinary"/>): <c>CobolExact.Mul</c> tries the VALUE on the 256-bit form and leaves it
    ///         only when the value does, onto the arbitrary-precision form, so the product is exact at any size and reduced to the SDIDI's
    ///         34 digits by ROUND-TO-ODD only where a consumer lowers it (a receiver of at most 32 digit positions — every PICTURE-limited
    ///         one, §2023:13.18.40.3 SR14 caps them at 31 — rounds that value, in every mode, exactly as it would round the exact product),
    ///         carrying the product's <see cref="NumX.FractionPrecision"/> as the exact lanes do.
    ///         A NESTED quotient above it is the truncated quotient at the working scale on every lane (<see cref="Divide"/>); a final
    ///         transfer's is the EXACT quotient of the exact operands reduced to the SDIDI's 34 digits by round-to-odd
    ///         (<see cref="ExactFinalQuotient"/>): GnuCOBOL's own divide is inexact below its working digits
    ///         (<c>shift_decimal</c> then a truncating <c>mpz_tdiv_q</c>), so the precedence does not demand more than 34 of them.</item>
    ///   <item><b>A bound unknown</b> (an intrinsic's value, a windowed view, a counter) — ⛔ IS STILL A BOUND: the
    ///         operand is an <see cref="Int128"/>, so its unscaled value has at most <see cref="PicInfo.CarrierDigitBound"/>
    ///         (39) digits, the bound a 16-byte container already carries, and the product takes the arms above with it.
    ///         It does not take a checked <c>Int128</c> multiply at the summed scale, which would raise the
    ///         size error condition when the UNSCALED product left the carrier — so a product of three
    ///         <c>FUNCTION MEAN</c> values at scale 18 (5.36, scale 54) would end the run unit with EC-SIZE-OVERFLOW: the
    ///         scale, not the value, left the range. §2023:14.7.5 case 5 licenses a size error only for a VALUE outside
    ///         the documented range (CONFORMANCE.md DOC-A.1-123 / DOC-A.1-179), which the exact forms above raise at
    ///         their landing.</item>
    /// </list></summary>
    private NumX Multiply(NumX a, NumX b)
    {
        // The carrier, scale, digit bound and precision are the ONE exact-lane digit law's (NumericLanes.Product); this
        // spells its answer.
        var product = NumericLanes.Product(a.Carrier.Facts, b.Carrier.Facts);
        if (product.Lane != NumericLane.Scaled)
        {
            // The final transfer to ONE fixed-point resultant: exact, rounded once at ITS scale with ITS mode. A
            // receiver-less or floating-point context has no such transfer (the bound alone cannot tell the value's
            // magnitude), and a nested product is not it either.
            // An unsigned 16-byte resultant takes the exact product below, and so does a native binary one that keeps low-order bits: their
            // own landings are Settle's (ReceiverContext.UnsignedWide, LowOrderBits).
            if (_outermost && _rcv.RoundsAtItsScale && !_rcv.UnsignedWide && _rcv.LowOrderBits == 0 && a.Carrier is not WideCarrier && b.Carrier is not WideCarrier)
                return new NumX(K.DecMulAtScale(a.Node, a.Scale, b.Node, b.Scale, _rcv.Scale, _rcv.Rounding, CheckedLanding), _rcv.Scale);
            // ⛔ A NESTED PRODUCT KEEPS EVERY DIGIT: the exact wide form, whenever the operands' digit
            // bounds prove the exact product fits it. Rounding it to 34 digits here — as the SDIDI below does — left
            // `A * B - C * D` over PIC 9(21) operands only the rounding error of two nearly equal 41-digit products.
            if (product.Lane == NumericLane.Wide)
                return new NumX(K.WideMul(WideOperand(a), WideOperand(b)), new WideCarrier(product.Scale, Digits: product.Digits, Precision: product.Precision));
            // ⛔ A BOUND PAST 77 DIGITS IS NOT A VALUE PAST 77 DIGITS. The bound is a property of the operands'
            // PICTUREs, and a product of two 39-digit bounds is 78 of them although the values of A * A * A * A with A = 10^19 + 1 fit
            // 77: the old arm lowered both operands to their round-to-odd images and `A*A*A*A + 1 - A*A*A*A` stored 0 for 1.
            // The run-time-scaled exact carrier tries the VALUE on the 256-bit form and leaves it only when the value does
            // (CobolExact.Mul), so there is ONE fallback point, CobolExact, for a bound that cannot prove the form.
            return ExactBinary("*", a, b);
        }
        return new NumX(K.Mul(a.Node, b.Node), new ScaledCarrier(product.Scale, Digits: product.Digits, Precision: product.Precision));
    }

    /// <summary>Division quotient (ISO §2023:8.8.1 / §2023:14.7.4). ⛔ FIVE ARMS, AND A NESTED QUOTIENT HAS ONE PRECISION
    /// WHATEVER THE EXPRESSION'S DEPTH (numeric design D2). Every nested arm truncates at the ONE working
    /// scale, <c>w = </c><see cref="CobolNum.NestedQuotientScale"/><c>(receiver scale, operands' precision)</c> — the
    /// receiver's scale or the fraction digits the operands carry, whichever is larger, plus
    /// <see cref="CobolNum.NestedQuotientGuardDigits"/> — the compiler applying it where it knows the precision and the
    /// runtime where only the run time knows it (an SDIDI operand of <see cref="NumX.RuntimePrecision"/>, whose precision
    /// is the places it is held at).
    /// <list type="bullet">
    ///   <item><b>The final transfer</b> (<see cref="_outermost"/> into a resultant that rounds at its own scale — the
    ///         quotient IS the value transferred to the single resultant identifier): computed DIRECTLY at the receiver
    ///         scale and rounded with the receiver's mode in ONE exact step (<c>CobolNum.Divide</c> → <c>RoundDiv</c> uses
    ///         the true integer remainder, so no guard digits are needed; ROUNDED and PROHIBITED apply here, §2023:14.7.7
    ///         rule 3 NOTE 1 / §2023:14.7.4.3 GR7).</item>
    ///   <item><b>A nested quotient whose digit bound fits the scaled carrier</b>: computed with TRUNCATION (never the
    ///         receiver's mode — rounding happens once, at the receiver store, §2023:14.7.7 GR3 NOTE 1) at the working scale
    ///         <c>w = max(receiver scale, operands' precision) + 14</c>. The operands' PRECISION is their
    ///         <see cref="NumX.FractionPrecision"/>, not their scale: a quotient operand's scale holds the guard digits
    ///         its own division added, and deriving <c>w</c> from it made the scale COMPOUND with depth — 14, 28, 42 —
    ///         until `COMPUTE R = A / B / B / B / B` (0.5) and `(A / B) * (A / B) * (A / B)` (64) left the Int128 carrier
    ///         and ended the run unit with EC-SIZE-OVERFLOW, a size error on values of 1 and 64. The quotient's digit
    ///         bound is <c>NumericLanes.QuotientDigitBound</c>, <c>(DigitBound(a) - a.Scale + b.Scale) + w</c> (the dividend's integer digits, plus the divisor's
    ///         fraction digits, since |b| is at least one unit of its last place), which also bounds the dividend's
    ///         radix alignment, so this arm's quotient provably fits: its only size error is the zero divisor (§2023:14.7.5
    ///         case 2, checked or not). The truncating quotient follows GnuCOBOL (CLAUDE.md rule 1),
    ///         whose <c>cob_decimal_div</c> truncates (<c>mpz_tdiv_q</c>) and whose products and sums above it are exact,
    ///         as they are here: `2 / 7 * 7` into <c>PIC S9(9)V9(6)</c> is 1.999999.</item>
    ///   <item><b>A nested quotient whose bound passes the carrier but fits 77 digits</b> — a dividend of unknown bound
    ///         (an intrinsic's value: the carrier's 39 digits), an exact wide operand, an operand of large scale: the SAME
    ///         truncated quotient at <c>w</c> on the exact wide form (<c>CobolWide.DivTruncated</c>). The lane is a
    ///         representation, never a rule: the SDIDI's round-to-odd here would make `FUNCTION INTEGER(X) / 7 * 7` 2.000000
    ///         beside `X / 7 * 7`'s 1.999999.</item>
    ///   <item><b>Every other nested quotient</b> — one whose bound passes 77 digits (an intrinsic's value times a wide
    ///         item), or one with an SDIDI-carried operand (a product of two intrinsic values the bounds cannot fit in 77
    ///         digits, a NUMVAL value, an approximation; <see cref="CombineCore"/> routes it here): the SAME truncated quotient at
    ///         <c>w</c> on the SDIDI, held to its 34 significant digits by ROUND-TO-ODD (<c>CobolDec.DivTruncatedToOdd</c>),
    ///         so a quotient of at most 34 digits is exact and equal to the other lanes' (the SDIDI's own quotients would make
    ///         `FUNCTION INTEGER(X) * FUNCTION INTEGER(Y) / 7 * 7` 2.000000).</item>
    ///   <item><b>Every other quotient</b> — a final transfer over an exact wide operand (or over an exact run-time-scaled
    ///         one, <see cref="CombineCore"/>), a floating-point edited resultant: the EXACT quotient of the operands' exact
    ///         values (<see cref="ExactFinalQuotient"/> — never of a dividend lowered to its 34-digit image).
    ///         Into a fixed-point resultant it is rounded ONCE at the receiver's scale and mode from the true remainder and landed as
    ///         any exact value lands (<c>CobolExact.QuotientAtScale</c>); elsewhere it is reduced to its 34
    ///         significant digits by ROUND-TO-ODD (<c>CobolExact.DivToOdd</c>), so the one rounding at the final transfer into a
    ///         receiver of at most 32 digit positions equals rounding the exact quotient. Its size error is the one
    ///         §2023:14.7.5 case 5 licenses: the VALUE outside the documented range at its landing (CONFORMANCE.md
    ///         DOC-A.1-123 / DOC-A.1-179).</item>
    /// </list>
    /// Earlier forms of the nested arm, kept because each was a measured defect: a quotient at the receiver's scale and
    /// mode rounded before the receiver saw the operations above it (CA5); a quotient at the hint scale of a
    /// floating-point edited resultant lost every digit of `1 / 3E24`; and a guard clamped
    /// against the dividend's alignment headroom (an exponent of at most 20) still compounded the scale with depth
    ///.</summary>
    private NumX Divide(NumX a, NumX b)
    {
        // The scaled Int128 lane or the exact wide form; an SDIDI-carried operand reaches Divide only as a nested
        // quotient (CombineCore), and a float never does.
        bool exact = a.Carrier is not SdidiCarrier && b.Carrier is not SdidiCarrier;
        if (exact && _outermost && _rcv.RoundsAtItsScale && _rcv.UnsignedWide) return ExactFinalQuotient(a, b, CobolRounding.Truncation);
        if (exact && a.Carrier is not WideCarrier && b.Carrier is not WideCarrier && _outermost && _rcv.RoundsAtItsScale)
            return new NumX(DivideAt(a, b, _rcv.Scale, _rcv.Rounding), _rcv.Scale);
        if (NestedQuotient)
        {
            // ⛔ AN OPERAND WHOSE PRECISION ONLY THE RUN TIME KNOWS a NUMVAL value, a
            // power or a function's result — or an operation over one — has the fraction digits its value is HELD at
            // (CobolDec.FractionDigits: a NUMVAL value's written places), never the placeholder 0 of a
            // Dec's scale. Given 0, `IF 1.0E-15 / 2 > 0` (if the literal carried no precision) and
            // `IF FUNCTION NUMVAL ("0.000000000000001") / 2 > 0` would truncate the quotient at 14 places and be NOT
            // GREATER. The same rule, CobolNum.NestedQuotientScale, then runs at run time over the carried precision, and
            // the quotient carries that precision, not its working scale, to the operations above it.
            if (a.RuntimePrecision || b.RuntimePrecision)
            {
                var pair = K.DecWithPrecisionDivTruncatedToOdd(WithPrecisionOperand(a, DecQuotientOperand(a)),
                    WithPrecisionOperand(b, DecQuotientOperand(b)), _rcv.Scale);
                return new NumX(K.DecWithPrecisionValue(pair), new SdidiCarrier(), pair);
            }
            int precision = Math.Max(a.FractionPrecision, b.FractionPrecision);
            int w = CobolNum.NestedQuotientScale(_rcv.Scale, precision);
            if (exact)
            {
                // The carrier, scale, digit bound and precision are the ONE exact-lane digit law's (NumericLanes.NestedQuotient);
                // this spells its answer.
                var quotient = NumericLanes.NestedQuotient(a.Carrier.Facts, b.Carrier.Facts, _rcv.Scale);
                if (quotient.Lane == NumericLane.Scaled)
                    return new NumX(DivideAt(a, b, quotient.Scale, CobolRounding.Truncation), new ScaledCarrier(quotient.Scale, Digits: quotient.Digits, Precision: quotient.Precision));
                // ⛔ THE SAME VALUE ON THE WIDE FORM: a bound past the Int128 lane — a
                // dividend of unknown bound (an intrinsic's value: the carrier's 39 digits), a wide product — changes the
                // REPRESENTATION, never the rule. The SDIDI's round-to-odd here would make `FUNCTION INTEGER(X) / 7 * 7` 2.000000
                // where `X / 7 * 7` is 1.999999. A divisor scaled up to the dividend's scale must fit the form as well.
                if (quotient.Lane == NumericLane.Wide)
                    return new NumX(K.WideDivTruncated(WideOperand(a), a.Scale, WideOperand(b), b.Scale, quotient.Scale), new WideCarrier(quotient.Scale, Digits: quotient.Digits, Precision: quotient.Precision));
            }
            // ⛔ A BOUND PAST 77 DIGITS IS NOT A VALUE PAST 77 DIGITS: exact operands whose digit bound passes the wide
            // form take the run-time-scaled exact carrier, which tries the VALUE on the form and leaves it only when the value does
            // (CobolExact.DivTruncated): the same truncated quotient at w, exact at any size the third form holds.
            if (exact) return ExactQuotient(a, b);
            // ⛔ AND THE SAME VALUE ON THE SDIDI: beside an
            // SDIDI-carried operand, the quotient is still the one truncated at w, held to 34 digits by round-to-odd —
            // never the SDIDI's own quotient of the exact value, whose 34th digit the product above it rounded back up:
            // `FUNCTION INTEGER(X) * Y20 / 7 * 7` must store 1.999999, as `X * Y20 / 7 * 7` does, not 2.000000.
            return new NumX(K.DecDivTruncatedToOdd(DecQuotientOperand(a), DecQuotientOperand(b), w), new SdidiCarrier(precision));
        }
        return ExactFinalQuotient(a, b, CobolRounding.Truncation);
    }

    /// <summary>⛔ A FINAL-TRANSFER NATIVE QUOTIENT OF EXACT OPERANDS (DOC-A.1-123): the exact quotient of the two
    /// operands' EXACT values (<see cref="ExactOperand"/>: a wide product with every digit, never its 34-digit image) reduced to
    /// the SDIDI's 34 digits ONCE by ROUND-TO-ODD (<c>CobolExact.DivToOdd</c>), so the receiver's one rounding equals rounding the
    /// exact quotient. Lowering the dividend first would make `COMPUTE R = A * A * A / (A * A)` of A = 999999999999999 store
    /// 999999999999998, where GnuCOBOL's <c>cob_decimal_div</c> shifts the EXACT dividend and its truncating <c>mpz_tdiv_q</c>
    /// answers 999999999999999 (CLAUDE.md rule 1 for §2023:8.8.1.3's latitude). Operands past 77 digits are divided exactly too: the
    /// third form of <c>CobolExact</c> holds them (DOC-A.1-123's determination).
    /// <para><paramref name="intermediate"/> is the INTERMEDIATE ROUNDING mode of the statements that carry an SDIDI operand beside the
    /// exact one (<see cref="CombineCore"/>): PROHIBITED screens their quotient as every SDIDI intermediate is (ISO §2023:11.9.11.2 GR3d, the
    /// lane determination of DOC-A.1-82 - <see cref="DecBinary"/> screens it), and the plain quotient
    /// of <see cref="Divide"/> passes TRUNCATION: it has no SDIDI intermediate.</para></summary>
    private NumX ExactFinalQuotient(NumX a, NumX b, CobolRounding intermediate)
    {
        // ⛔ THE FINAL TRANSFER INTO A FIXED-POINT RESULTANT LANDS FROM THE EXACT QUOTIENT: rounded once at the
        // resultant's scale in its mode from the true remainder and landed as any exact value lands (CobolExact.QuotientAtScale). The
        // 34-digit round-to-odd image below equals that for every quotient the receiver can hold, but a quotient it cannot (a size
        // error, no phrase, checking off) kept the image's low-order digits (REMD stored 000003000100000000 for 000003000000000000,
        // GnuCOBOL's cob_decimal_div then cob_decimal_get_field). A statement that carries an SDIDI intermediate under
        // INTERMEDIATE ROUNDING IS PROHIBITED screens the 34-digit quotient (below), so it keeps that lane.
        if (_outermost && _rcv.RoundsAtItsScale && intermediate != CobolRounding.Prohibited)
            return _rcv.UnsignedWide
                ? new NumX(K.ExactQuotientMagnitudeAtScale(ExactOperandNode(a), ExactOperandNode(b), _rcv.Scale, _rcv.Rounding, CheckedLanding), new UnsignedWideCarrier(_rcv.Scale))
                : _rcv.LowOrderBits > 0 ? new NumX(K.ExactQuotientBitsAtScale(ExactOperandNode(a), ExactOperandNode(b), _rcv.Scale, _rcv.Rounding, _rcv.LowOrderBits), _rcv.Scale)
                : new NumX(K.ExactQuotientAtScale(ExactOperandNode(a), ExactOperandNode(b), _rcv.Scale, _rcv.Rounding, CheckedLanding), _rcv.Scale);
        return new(K.ExactDivToOdd(ExactOperandNode(a), ExactOperandNode(b), K.Mode(intermediate), FinalTransferSignificandDigits), new SdidiCarrier());
    }

    /// <summary>The significand digits of a FLOATING-POINT EDITED receiver (§2023:13.18.40.3 SR15) when the quotient being rendered is
    /// its final transfer, else 0: the width the 34-digit round-to-odd quotient must widen to for the receiver's one rounding to equal
    /// rounding the exact quotient (<c>CobolDec.DivFinal</c>, <c>CobolExact.DivToOdd</c>). A nested quotient is read by the
    /// next SDIDI operation, which holds 34 digits, and never widens.</summary>
    private int FinalTransferSignificandDigits => _outermost ? _rcv.FloatSignificandDigits : 0;

    /// <summary>⛔ THE SUBSIDIARY QUOTIENT OF A NATIVE <c>DIVIDE ... REMAINDER</c> OVER EXACT OPERANDS (ISO §2023:14.9.12.4 GR6c): the quotient of the two operands' EXACT values truncated at identifier-3's <paramref name="scale"/> with every integer
    /// digit (<c>CobolExact.SubsidiaryQuotient</c>), an exact value (<see cref="ExactCarrier"/>) that the back-multiply and the
    /// subtraction of GR7 keep exact. It is NOT the final transfer's quotient (<see cref="ExactFinalQuotient"/>) truncated: that
    /// quotient is held to the SDIDI's 34 digits, and a quotient of 42 digits lost its low-order eight.</summary>
        internal NumX ExactSubsidiaryQuotient(NumX dividend, NumX divisor, int scale)
    {
        using var scope = Numeric();
        return 
            new(K.ExactSubsidiaryQuotient(ExactOperandNode(dividend), ExactOperandNode(divisor), scale), new ExactCarrier(scale));
    }

    /// <summary>Is the quotient being rendered NESTED — neither the final transfer to a resultant that rounds at its own
    /// scale nor a floating-point edited resultant's — so that it is the truncated quotient at the working scale on
    /// every lane (<see cref="Divide"/>; CONFORMANCE.md DOC-A.1-123)?</summary>
    private bool NestedQuotient =>
        !NumericLanes.QuotientIsFinal(_rcv.FloatEdited, _rcv.KeepsSignificance, _divisorTerminates) && !(_outermost && _rcv.RoundsAtItsScale);

    /// <summary>Does the divisor of the binary node being combined terminate within the guard digits
    /// (<see cref="NumericLanes.TerminatesWithinGuardDigits"/>)? Set by <see cref="Visit(BoundBinary)"/> for its own combine and read by
    /// <see cref="NestedQuotient"/> through <see cref="NumericLanes.QuotientIsFinal"/>, as <c>LaneOf</c> reads the bound divisor; true
    /// elsewhere (a statement's own combine, where only a floating-point edited receiver makes a quotient final).</summary>
    private bool _divisorTerminates = true;

    /// <summary>The SDIDI spelling of a nested quotient's operand (<c>CobolDec.DivTruncatedToOdd</c>, a round-to-odd
    /// consumer): exact (<see cref="DecOperandExact"/>), except an UNSIGNED-WIDE value beside an SDIDI-carried operand,
    /// whose [2^127, 2^128) range no SDIDI significand holds, which takes the SDIDI lane's rounding lift as it did
    /// before the quotient left <see cref="DecBinary"/> (<see cref="DecOperand"/>).</summary>
    private EmitExpr DecQuotientOperand(NumX x) => x.Carrier is UnsignedWideCarrier ? DecOperandNode(x) : DecOperandExact(x);

    /// <summary>The scaled kernel's quotient of <paramref name="a"/> by <paramref name="b"/> at <paramref name="scale"/> in
    /// <paramref name="mode"/>: it raises a zero divisor (ISO §2023:14.7.5 case 2, checked or
    /// not) and a PROHIBITED-inexact quotient (§2023:14.7.4.3 GR7, checked or not).</summary>
    private static EmitExpr DivideAt(NumX a, NumX b, int scale, CobolRounding mode) => K.Divide(a.Node, a.Scale, b.Node, b.Scale, scale, mode);

    private NumX CombineAdditive(NumX a, string op, NumX b)
    {
        // ⛔ THE CARRIER, SCALE, DIGIT BOUND AND PRECISION ARE THE ONE EXACT-LANE DIGIT LAW'S (NumericLanes.Additive); this
        // spells its answer. A sum or difference with an exact WIDE operand stays exact on the wide form while its digit bound fits it:
        // the cancellation of two nested products is the case the form exists for, and an operand of unknown bound (an
        // intrinsic's value) is bounded by its Int128 carrier, exactly as in Multiply and Divide.
        // A sum whose ALIGNMENT, not its operands, leaves the 38 digits of the Int128 lane (D PIC 9(19) beside F PIC 9V9(30): 49 digits)
        // takes the run-time-scaled exact carrier, which tries the VALUE on the 256-bit form and leaves it only
        // when the value does (CobolExact.Add): the bare operator would ALIGN a value past the lane and end the run unit with
        // EC-SIZE-OVERFLOW (CobolNum.Rescale) for a sum the declared pictures hold and GnuCOBOL's cob_decimal_add (exact, CLAUDE.md rule 1
        // for §2023:8.8.1.3) gives: COMPUTE R = D + F of 1000000000000000001 and 1.01 is 1000000000000000002, and COMPUTE R = FUNCTION
        // INTEGER (D) + F the same. A sum with NO shift whose operand is itself a container leaves the lane at its top: it is formed on
        // the wide form, and is the size error condition where its checking is enabled (InCheckedRange).
        var sum = NumericLanes.Additive(a.Carrier.Facts, b.Carrier.Facts);
        int s = sum.Scale;
        if (sum.Lane == NumericLane.Wide)
            return new NumX(InCheckedRange(K.WideAdditive(WideAlignedNode(a, s), op == "-", WideAlignedNode(b, s)), a.Carrier is WideCarrier || b.Carrier is WideCarrier), new WideCarrier(s, Digits: sum.Digits, Precision: sum.Precision));
        if (sum.Lane == NumericLane.Exact) return ExactBinary(op, a, b);
        return new NumX(op == "+" ? K.Add(AlignNode(a, s), AlignNode(b, s)) : K.Sub(AlignNode(a, s), AlignNode(b, s)), new ScaledCarrier(s, Digits: sum.Digits, Precision: sum.Precision));
    }

    /// <summary>⛔ THE RANGE OF THE NATIVE INTERMEDIATE, WHERE EC-SIZE-OVERFLOW IS CHECKED (§2023:14.7.5 case 5; DOC-A.1-179): a sum, a difference or a
    /// negation of values the <see cref="Int128"/> carrier holds, formed on the wide form because its bound does not prove that the carrier holds the
    /// result (HIGHEST-ALGEBRAIC of <c>PIC S9(19) COMP-5</c> plus 1), raises the size error condition where the result leaves the carrier. Unchecked it is the
    /// exact value. An operand that is wide itself (<paramref name="fromWide"/>: a nested product) has no such range: a product is exact either way.</summary>
    private EmitExpr InCheckedRange(EmitExpr wide, bool fromWide) =>
        !fromWide && RangeChecksOf(SizeChecks.Overflow) is { } taken ? K.WideInIntermediateRange(wide, taken) : wide;

    /// <summary>Whether the operation being rendered checks the range of its native intermediate (<see cref="InCheckedRange"/>).</summary>
    internal bool ChecksIntermediateRange => RangeChecksOf(SizeChecks.Overflow) is not null;

    /// <summary>Rescale a value's unscaled long up to <paramref name="toScale"/> (widening only here → exact).
    /// <para>⛔ TOTAL OVER THE CARRIER KINDS, and it has to be: a <c>Real</c> (binary64) operand reaches the
    /// receiver-less sites — a subscript, a SET amount, a PERFORM VARYING FROM/BY, a report VARYING, a RETRY
    /// count — and without this arm the double expression was handed straight to a caller expecting a scaled
    /// integral, so legal source would produce uncompilable C#. A COMP-2 operand reaches it, and so does a
    /// receiver-less FLOAT-FAMILY result kept in binary64, so the
    /// arm is landed at the ONE choke point rather than at each of the forty-odd call sites. A float lands through the same
    /// <c>CobolFloat.ToScaledIntermediate</c> — the INTERMEDIATE landing (a STORE takes the checked
    /// one, which raises past the carrier too) lands AT the requested scale and RAISES EC-SIZE-OVERFLOW (§2023:14.7.5 5)) for a
    /// magnitude the carrier cannot hold, as the Dec arm below does: no sentinel for a later range test, comparison or
    /// selection to mistake for a value. TRUNCATION matches this helper's existing contract (alignment
    /// is not a ROUNDED transfer; §2023:14.7.7 GR3 NOTE 1 gives ROUNDED only to the final transfer).</para></summary>
    /// <para>⛔ AND THE <c>Dec</c> ARM IS REQUIRED. The paragraph above
    /// declares this helper TOTAL over the carrier kinds; <see cref="NumX"/> has THREE — exact scaled
    /// <see cref="Int128"/>, the <c>CobolDec</c> SDIDI, and binary64. Under
    /// <c>ARITHMETIC IS STANDARD-DECIMAL</c> every arithmetic expression becomes a <c>Dec</c> carrier
    /// (<see cref="CombineCore"/>, <see cref="Power"/>), so a §2023:15.3 type-10 arithmetic-expression argument — legal
    /// at 2014 and 2023 — would reach <c>MaxScaled(params Int128[])</c> as a raw <c>CobolDec</c>, which has no
    /// conversion operator, and the user would see a raw Roslyn error on conforming COBOL:
    /// <c>COMPUTE R = FUNCTION MAX(A + B, B)</c> ⇒ <c>error CS1503: cannot convert from
    /// 'WiseOwl.Cobol.Runtime.CobolDec' to 'System.Int128'</c>. That is the failure on the Dec axis, and it is why
    /// this arm is placed BEFORE the <c>toScale == x.Scale</c> test rather than after: a <c>Dec</c> operand
    /// carries <c>Scale 0</c> by convention, so a scale-0 alignment would otherwise pass the <c>CobolDec</c>
    /// expression through untouched and reproduce the failure.
    /// <para>⚠ THE LANDING IS EXACT ONLY TO <paramref name="toScale"/>. An SDIDI carries its exponent at RUN
    /// time, so there is no compile-time scale to preserve and the value lands at the argument list's common
    /// scale; a quotient with more fraction digits than that is truncated before the function sees it. That is a
    /// strictly smaller wrong than "does not compile" and it is not the end state — the §2023:15.4.1 r1 answer is a
    /// Dec-carrier body.</para></para></summary>
    /// <param name="mode">The rounding of the narrowing. TRUNCATION is this helper's contract and every
    /// value-semantics caller takes it (alignment is not a ROUNDED transfer; §2023:14.7.7 GR3 NOTE 1 gives ROUNDED only to
    /// the final transfer). The ONE caller that passes otherwise is the report SUM accumulation, where the
    /// alignment IS the final transfer: §2023:13.18.54.4 GR3 adds each addend into the counter "consistent with the
    /// general rules of the ADD statement … or, in the case of an arithmetic expression, the COMPUTE statement",
    /// and GR4 gives that computation the clause's ROUNDED phrase.</param>
    public static EmitExpr AlignNode(NumX x, int toScale, CobolRounding mode = CobolRounding.Truncation)
    {
        using var scope = Numeric();
        return x.Carrier switch
        {
            Binary64Carrier real => K.FloatToScaledIntermediate(x.Node, real.Approximate, toScale, mode),
            SdidiCarrier => K.DecToUnscaled(x.Node, toScale, mode, intermediate: true),
            UnsignedWideCarrier => AlignNode(DeU(x), toScale, mode),
            ScaledCarrier => toScale == x.Scale ? x.Node : K.RescaleEscape(x.Node, x.Scale, toScale, mode),
            WideCarrier or ExactCarrier => throw x.Carrier.Unsettled(),
        };
    }

    /// <summary>Land an arithmetic-expression at scale 0 ROUNDED UP — the sibling of <see cref="Align"/> for the
    /// clauses that say "rounded up to the next whole number" rather than taking the value-semantics truncation.
    /// <para>⛔ THIS IS THE ONE PLACE THAT RULE IS WRITTEN, and its population is CLOSED, not sampled: a grep for
    /// "rounded up" over the whole standard returns exactly TWO normative sites — §2023:14.7.9.3 GR1 (the RETRY
    /// phrase's arithmetic-expression-1, an n-TIMES count) and §2023:14.9.3.4 GR1 (ALLOCATE's arithmetic-expression-1,
    /// a byte count). Both call here. Every other <c>Align(…, 0)</c> consumer was checked against its own clause
    /// and none of them says "rounded up" (EVALUATE / GO TO DEPENDING selectors, PERFORM VARYING and PERFORM n
    /// TIMES, relative RRN / START WITH LENGTH / key fields, SET amounts, boolean shift counts, report-writer
    /// counts, WRITE ADVANCING lines, and STOP RUN's exit status, whose §2023:14.9.42.3 SR3 explicitly wants the integer
    /// truncation). A new site governed by a round-up clause belongs here, never in a second local ceiling —
    /// <c>NumericRoundUpSiteTests</c> is the drift test that keeps that true.</para>
    /// <para>The mode is <see cref="CobolRounding.TowardGreater"/>, which IS "rounded up to the next whole
    /// number" — round toward positive infinity — on every lane (<c>CobolFloat</c> uses <c>Math.Ceiling</c>,
    /// <c>CobolNum</c>/<c>CobolDec</c> add one only when the value is positive). It is deliberately NOT
    /// <c>AwayFromZero</c>, which agrees with it on positives but rounds −1.5 to −2 where the rule requires −1.
    /// Both clauses guard their own negatives — §2023:14.9.3.4 GR2 shunts ≤ 0 to NULL and §2023:14.7.9.3 GR4a shunts a
    /// negative or zero expression to the unsuccessful path before the rounded value is used — so the choice is
    /// behaviour-neutral at both of today's sites and simply correct at the next one.</para>
    /// <para>The lane structure mirrors <see cref="Align"/> exactly, including its checked landings: an
    /// intermediate consumer has no capacity check downstream, so a value past the carrier RAISES EC-SIZE-OVERFLOW
    /// here rather than becoming the low-order digits a STORE may take.</para>
    /// <para>NOTE — ALLOCATE's NATIVE-FLOAT lane does NOT come through here, and that is not an oversight:
    /// <c>CobolPtr.AllocateReal</c> (and its SDIDI twin <c>AllocateDec</c>) fuses GR1's ceiling with GR2's ≤ 0 ⇒ NULL and with the
    /// storage-not-available outcomes that only the ALLOCATE statement defines, so a NaN or an over-wide request
    /// answers "not available" instead of raising. Routing it through a checked emitter-side
    /// landing would trade that defined outcome for a size-error condition. The ROUNDING RULE is still written
    /// once — here — and AllocateReal's ceiling is that rule realised inside the statement's own outcome
    /// machinery; the drift test knows about the exemption by name.</para></summary>
    public static EmitExpr AlignRoundedUpNode(NumX x)
    {
        using var scope = Numeric();
        return AlignNode(x, 0, CobolRounding.TowardGreater);
    }

    /// <summary>⛔ A COBOL INTEGER VALUE NARROWED TO A HOST <c>int</c> AS A NODE: the saturating <c>CobolNum.Position32</c> over the value's integer landing, never
    /// a C# cast, which wraps a value past the carrier. A GO TO DEPENDING selector is read this way (§2023:14.9.17.4 GR2: a value outside 1..n transfers nowhere).</summary>
    public static EmitExpr HostInt32Node(NumX x)
    {
        using var scope = Numeric();
        return K.HostInt32(AlignNode(x, 0));
    }

    /// <summary>⛔ THE CONTINUE AFTER SUSPENSION CALL, ONE ARM PER CARRIER (the node twin of the former text). §2023:14.9.9.4 GR1: the sign test (GR1a/GR1b: a value in (-0.001, 0) still sets the EC)
    /// and the truncation to whole milliseconds (m = 3, the implicit COMPUTE without ROUNDED) are taken by <c>CobolTiming.ContinueAfter</c> from the value in ITS OWN DOMAIN, which then clamps to the maximum meaningful
    /// value through the carrier's SATURATING position reader. The emitter narrows nothing: a <c>(long)</c> cast wrapped 2^64 seconds to 0, the SDIDI low-digit landing turned 10^40 into 0,
    /// an <c>(Int128)</c> cast of a UInt128 at or above 2^127 went negative, and a binary64 image rounds 0.999... up to 1.0. The switch is total over <see cref="NumCarrier"/>. An engine's approximation (<see cref="Binary64Carrier.Approximate"/>) is its
    /// shortest decimal here as it is where a COMPUTE stores it, so <c>FUNCTION EXP10 (-2)</c> is 10 milliseconds.</summary>
    public static EmitExpr ContinueAfterNode(NumX x, bool checkLessThanZero)
    {
        using var scope = Numeric();
        var b = K.B;
        var check = b.Constant(NumNodes.Bool, checkLessThanZero);
        x = LiftApproximation(x, native: false);   // an interval is a finite value
        return x.Carrier switch
        {
            Binary64Carrier => b.Call(RuntimeRefs.CobolTiming.ContinueAfter_Double_Boolean, null, x.Node, check),
            SdidiCarrier => b.Call(RuntimeRefs.CobolTiming.ContinueAfter_CobolDec_Boolean, null, x.Node, check),
            UnsignedWideCarrier => b.Call(RuntimeRefs.CobolTiming.ContinueAfter_UInt128_Int32_Boolean, null, x.Node, K.I(x.Scale), check),
            ScaledCarrier => b.Call(RuntimeRefs.CobolTiming.ContinueAfter_Int128_Int32_Boolean, null, K.W(x.Node), K.I(x.Scale), check),
            WideCarrier or ExactCarrier => throw x.Carrier.Unsettled(),
        };
    }

    /// <summary>The numeric profile of <paramref name="item"/> as the tree of the unit being emitted references it (<see cref="PlaceTree.Profile"/>), for a caller that has no
    /// <see cref="EmitContext"/>, stamped with the family the shared numeric builder has open.</summary>
    internal static EmitExpr UnitProfile(DataItem item)
    {
        var tree = TreeEmission.Current ?? throw new InvalidOperationException($"the profile of '{item.CobolName}' is named where no unit's tree is open");
        using (tree.Builder.Family(K.B.Current))
            return tree.Places.Profile(item);
    }

    /// <summary>A value on its INTAKE carrier — the exact scaled <c>Int128</c>, the SDIDI or binary64 — after the unsigned-wide lane has funnelled through <see cref="DeU"/>: the
    /// carrier the subscript / reference-modifier position (<c>ArithmeticEmitter.EmitPositionValue</c>) keys its <c>CobolPosition</c> read on, so a new carrier is one arm
    /// of that switch and an unsigned-wide value reaching it is a defect of the funnel.</summary>
    internal static NumX IntakeCarrier(NumX a)
    {
        a = DeU(a);
        return a.Carrier is Binary64Carrier or SdidiCarrier or ScaledCarrier
            ? a
            : throw new InvalidOperationException($"unsigned-wide operand survived the Widen funnel ({a.Carrier})");
    }

    /// <summary>⛔ THE INTERVAL OF A RECEIVE'S WAIT, ONE ARM PER CARRIER, THE SIBLING OF <see cref="ContinueAfterNode"/> (DESIGN-message-control.md §0 Q5): <c>CobolTiming.IntervalMilliseconds</c>
    /// takes CONTINUE AFTER's sign and whole milliseconds (§2023:14.9.9.4 GR1) from the value in its own domain, the rule CONTINUE AFTER suspends by, so a RECEIVE waits exactly as long as the CONTINUE
    /// statement would.</summary>
    public static EmitExpr IntervalNode(NumX x)
    {
        using var scope = Numeric();
        var b = K.B;
        x = LiftApproximation(x, native: false);   // an interval is a finite value
        return x.Carrier switch
        {
            Binary64Carrier => b.Call(RuntimeRefs.CobolTiming.IntervalMilliseconds_Double, null, x.Node),
            SdidiCarrier => b.Call(RuntimeRefs.CobolTiming.IntervalMilliseconds_CobolDec, null, x.Node),
            UnsignedWideCarrier => b.Call(RuntimeRefs.CobolTiming.IntervalMilliseconds_UInt128_Int32, null, x.Node, K.I(x.Scale)),
            ScaledCarrier => b.Call(RuntimeRefs.CobolTiming.IntervalMilliseconds_Int128_Int32, null, K.W(x.Node), K.I(x.Scale)),
            WideCarrier or ExactCarrier => throw x.Carrier.Unsettled(),
        };
    }

    /// <summary>The <see cref="HostInt32Node"/> twin for a host <c>long</c> (<c>CobolNum.Position</c>): a PERFORM's TIMES count (§2023:14.9.28.4 GR7).</summary>
    public static EmitExpr HostInt64Node(NumX x)
    {
        using var scope = Numeric();
        return K.HostInt64(AlignNode(x, 0));
    }

    /// <summary>Render a STOP RUN / GOBACK termination-status phrase to a C# <c>long</c> exit-status expression
    /// (ISO §2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10): the status VALUE truncated to an integer at scale 0 when present
    /// (SR3 — an integer is passed to the OS), else the implementor error/normal indication ERROR ⇒ 1 / NORMAL ⇒ 0
    /// (§2023:14.9.42.4 GR2/GR3; docs/CONFORMANCE.md DOC-A.1-193). The value renders receiver-less (scale 0) exactly as a
    /// boolean-shift count or an intrinsic integer argument does.
    /// <para>⛔ THE VALUE IS AN OPERAND, NOT AN EXPRESSION — §2023:14.9.42.2 writes the slot
    /// <c>{identifier-1 | literal-1}</c>. The NUMERIC arm is byte-identical to the former
    /// <c>Render(BoundExpr)</c> text by construction: <c>Visit(BoundNumericLiteral)</c> and
    /// <c>Visit(BoundNumLiteral)</c> both reduce to <c>EmitText.UnscaledLit</c> for an integer literal (SR3
    /// admits no other), and <c>Visit(BoundFieldOperand)</c> and <c>Visit(BoundNumRef)</c> are the same
    /// <c>FieldNum(Place)</c> call.</para></summary>
    public EmitExpr ExitStatusNode(TerminationStatus st)
    {
        using var scope = Numeric();
        return st.Value is { } v ? K.HostInt64(AlignNode(StatusNum(v), 0)) : st.Error ? K.L(1) : K.L(0);
    }

    /// <summary>The GR5 numeric interpretation of a status operand. A NUMERIC operand (an integer literal-1, a
    /// numeric identifier-1) renders through the ordinary numeric channel; a NON-NUMERIC literal-1 of ANY form, and a
    /// boolean identifier-1 (usage display or national, §2023:14.9.42.3 SR2), whose characters are '0' and '1' (kb/Work PB8137),
    /// is interpreted through its CHARACTERS — docs/CONFORMANCE.md item 192's published determination, "its
    /// digit characters decode as an unsigned integer, a non-digit position contributing no digit"
    /// (<c>NumericText.FromAlphanumeric</c>), the same decode <see cref="ReadOf"/> gives an alphanumeric or
    /// national identifier-1.
    /// <para>⛔ ONE ARM FOR EVERY NON-NUMERIC LITERAL SHAPE, THROUGH THE ONE CHARACTER-IMAGE READER.
    /// <see cref="AsNum"/> alone is not enough: its figurative / ALL-literal / boolean arms are
    /// LOUD — correctly so, because they answer the §2023:8.8.1.1 ARITHMETIC question, and the status slot is not an
    /// arithmetic position. Without it, <c>STOP RUN WITH ERROR STATUS SPACE</c>,
    /// <c>… STATUS ALL "5"</c>, <c>… STATUS B"01"</c> and <c>… STATUS B"1" &amp; B"0"</c> — all conforming
    /// (§2023:8.3.3.6.3 SR1 admits a figurative wherever 'literal' appears, and §2023:14.9.42.3 SR3's conditional "if
    /// literal-1 is numeric" is the proof the slot is not restricted to a numeric literal) — would compile clean and
    /// die with <c>NotImplementedCobolFeatureException</c>. <c>OperandCharacters.AsString</c> is THE ONE
    /// operand→character-image reader and already carries §2023:8.3.3.6.4 GR3 b (a non-ALL figurative is ONE
    /// character — GR3's NOTE 2 names the STOP statement by name) and GR3 c (an <c>ALL literal-1</c> is
    /// literal-1 once), PCS-aware for HIGH-/LOW-VALUE. Routing the whole literal family through it is what makes
    /// the NEXT literal form automatic; <c>NumericRendererStatusOperandTests</c> holds that true.</para></summary>
    private NumX StatusNum(BoundOperand v) =>
        v is BoundStringLiteral or BoundFigurative or BoundAllLiteral
            or BoundFieldOperand { Place.Item.Pic.Category: PicCategory.Boolean }
            // sending: false — the STOP status slot is not a MOVE into a numeric receiver; its numeric
            // interpretation is CONFORMANCE.md item 192's own determination, and §2023:14.9.25.4 GR6d 1's
            // condition has no scope over it.
            ? new NumX(K.FromAlphanumeric(new OperandCharacters(this).AsString(v), sending: false), 0)
            : AsNum(v, ReceiverContext.None);

    /// <summary>Exponentiation (ISO §2023:8.8.1.2). ⛔ TWO ARMS, DECIDED BY THE OPERANDS' CARRIERS: an INTEGER EXPONENT over an
    /// integer, scaled or SDIDI base (<c>CobolExact.Pow</c>: the exact wide lane, then the arbitrary-precision form)
    /// is EXACT — binary64 is never the method for a power that has an exact decimal value — and the rest
    /// is the arm below. A native-arithmetic exponentiation whose result has no exact
    /// representation is an IMPLEMENTOR-DEFINED approximation, computed in double and quantized through the ONE
    /// <c>NumericResults.FromDouble</c> at the landing <see cref="ReceiverContext.FloatLanding"/> chooses — the
    /// resultant identifier's scale + the statement's ROUNDED mode when the power IS the transfer into a fixed-point
    /// resultant, and NO quantization at all (the binary64 stays, as a <c>COMP-2</c> item's content does) when it is a
    /// nested intermediate, a float receiver or a receiver-less render (a hard-coded NEAREST-AWAY-FROM-ZERO would make <c>COMPUTE A = 3 ** 0.5</c> round where
    /// a no-phrase store must truncate). A scale-0 <c>(long)</c> truncation would lose every fractional power result and turn the
    /// double artifact in <c>SQRT(10) ** 2</c> = 9.999999988 into 9 (IF136A F-SQRT-25).</summary>
    private NumX Power(NumX b, NumX e, Int128? literalExponent, bool negativeBaseRealRoots)
    {
        NumX exactBase = b, exactExponent = e;   // before the lowering below drops an exact operand's float-item mark
        // An exact exponent (WideCarrier, ExactCarrier) has no power form: it enters on the SDIDI.
        e = LowerWide(e);
        // ⛔ AN EXACT BASE RAISED TO AN INTEGER EXPONENT KEEPS EVERY DIGIT: the power of an
        // exact wide intermediate, or of a run-time-scaled exact value, is formed on its own exact form by the arm below. It
        // must not enter on the SDIDI as its 34-digit round-to-odd image: a wide value beside an SDIDI operand keeps every digit
        // (CombineCore's exact arm, the exact relation), so `(P) ** 1 - P` of a 39-digit P would store the image's residue
        // (99001 for 0) and `IF P ** 1 = P` would be false. Any other base or exponent (a binary64, a non-integer exponent, a standard mode) is lowered.
        if (StandardDecimal || !(b.Carrier is WideCarrier or ExactCarrier) || !IsIntegerByValue(DeU(e))) b = LowerWide(b);
        // STANDARD / STANDARD-DECIMAL: exponentiation follows §2023:8.8.1.5.4 — an integer exponent evaluates by
        // repeated SDIDI multiplication (r2a–r2d exactly; r2e's implementor-defined form for larger integers,
        // every step per §2023:8.8.1.5.3), r3's reciprocal for a negative exponent, and the EC-SIZE-EXPONENTIATION
        // legs of §2023:8.8.1.2 GR6 / §2023:8.8.1.5.4 GR4; a float operand converts in per §2023:8.8.1.5.1 (DecOperand). The ONE
        // runtime implementation is CobolDec.Pow. An UNSIGNED-WIDE operand is lifted by DecOperand's rounding twin and
        // does not take the Widen funnel below (as CombineCore's SDIDI lane).
        if (StandardDecimal)
        {
            var power = K.DecPow(DecOperandNode(b), DecOperandNode(e), IntermediateModeNode, StandardIntermediate);
            // §2002:8.8.1.3.6: standard arithmetic's exponentiation result is a standard intermediate data item, too.
            return new NumX(StandardIntermediate ? K.DecToSidi(power, IntermediateModeNode) : power, new SdidiCarrier());
        }
        // NATIVE: exponentiation is arithmetic — the unsigned-wide Widen funnel applies (kb/Work R10).
        b = DeU(b);
        e = DeU(e);
        // ⛔ AN INTEGER EXPONENT OVER A FIXED-POINT OR EXACT BASE IS EXACT, AND THE RECEIVER PLAYS NO ROLE AT ALL.
        // §2023:8.8.1.3 leaves native evaluation to the implementor and the precedence follows
        // GnuCOBOL (CLAUDE.md rule 1), whose cob_decimal_pow raises a decimal to an integer exponent by an exact mpz_pow_ui with
        // scale × n; binary64 is the approximation of a NON-integer exponent only. The test is the exponent's CARRIER, an integer BY
        // VALUE (NumericLanes.IsIntegerByValue: the Int128 lane at scale 0 or below, so a P-scaled exponent item is one),
        // and the arm is NumericLanes.Power's answer, the one the type 6 classifier reads. The INTEGER base is not left to a binary64
        // fallback past the Int128 carrier: `2 ** 130` would keep 16 digits where `B65 * B65` keeps
        // all 40 for the same value, and MOD, REM, INTEGER, SUM, a relation and a cancelling subtraction would inherit the wrong operand
        // silently. ONE exact power for every base shape, so a function's value
        // never depends on the SHAPE of its receiver or operand (§2023:15.4; `A ** 2` under DISPLAY and under COMPUTE).
        //   · A literal exponent n ≥ 1 has the compile-time result scale (base scale × n) and digit bound (base digits × n), so while
        //     that bound fits the exact wide lane the power IS a WideCarrier (settled once at the public entry, like a nested
        //     product): `A ** 2` is `A * A` by construction, rounded once at the receiver. An INTEGER base is scale 0 for ANY
        //     exponent, so its result scale is known without the exponent's value.
        //   · Every other integer exponent (a data item, a negative or zero literal, a bound past the wide lane though the VALUE may
        //     fit, as `2 ** 130`) cannot land at a compile-time scale: §2023:8.8.1.2's reciprocal for a negative exponent is not an
        //     integer (`2 ** -2` at scale 0 would be 0, not 0.25) and a data item's sign is a run-time fact. The carrier that owns
        //     its scale AT RUN TIME takes it. An integer or exact base is CobolExact.Pow (exact on the wide form while the VALUE
        //     fits 77 digits; past it the arbitrary-precision form), and so is a scaled / SDIDI base: the same
        //     exact power at run time, reduced once to 34 digits by round-to-odd where lowered, the §2023:8.8.1.5.4 GR3 reciprocal for a
        //     negative exponent and the §2023:8.8.1.2 rule-6 screen, written once.
        // The power's precision (the base's times a non-negative exponent, a reciprocal's own places) is carried by the value.
        if (NumericLanes.Power(b.Carrier.Lane, e.Carrier.Lane, IsIntegerByValue(e), decimalEngine: false) == NumericLane.Exact)
        {
            // A P-scaled exponent enters at scale 0: its value, its unscaled digits times the power of ten (an exact widening).
            e = new NumX(AlignNode(e, 0), 0);
            // A literal exponent at a compile-time scale: the ONE exact-lane digit law's (NumericLanes.LiteralPower).
            if (literalExponent is { } n && NumericLanes.LiteralPower(b.Carrier.Facts, n) is { } literal)
                return n == 1
                    ? b
                    : new NumX(K.WidePow(WideOperand(b), (int)n), new WideCarrier(literal.Scale, Digits: literal.Digits, Precision: literal.Precision));
            return new NumX(K.ExactPow(ExactOperandNode(b), e.Node), new ExactCarrier());
        }
        // ⛔ A NON-INTEGER POWER OVER AN EXACT OPERAND IS THE BINARY64 OF ITS OPERANDS' KIND, DECIDED AT RUN TIME (docs/CONFORMANCE.md DOC-A.1-92b). An exact operand is a nested selection's value (`M ** FUNCTION MAX (F M2)`), which
        // MAX may have returned as F's content: a float item owns the operation it takes part in (CombineCore's lane note), as `M ** F`
        // does, and that is a run-time fact (CobolExact.TryBinary64). The lowering above would have dropped the mark, so the operands
        // enter as they were and CobolExact.PowReal forms the result in its kind.
        if (exactBase.Carrier is ExactCarrier || exactExponent.Carrier is ExactCarrier)
            return new NumX(K.ExactPowReal(ExactOperandNode(DeU(exactBase)), ExactOperandNode(DeU(exactExponent)), RangeChecks ?? K.Checks(SizeChecks.None),
                negativeBaseRealRoots), new ExactCarrier());
        // D16 (NATIVE): a float base/exponent OR a float receiver keeps the result FLOATING (native double) — skip
        // the FromDouble quantize-back that a pure fixed-point power needs, so a float ** stays in the float pipeline.
        // A receiver-less exponentiation keeps the binary64 result for the same reason the float-intrinsic family
        // does: §2023:8.8.1.2 already makes this an implementor-defined approximation computed in double, and
        // with no receiver there is no scale to quantize TO — the ws = 9 stand-in saturated, so `IF 10 ** 30 =
        // 10 ** 31` evaluated TRUE. A fixed-point receiver still quantizes, at the capacity-capped working scale.
        // ⛔ BOTH ARMS SCREEN §2023:8.8.1.2 RULE 6 — `CobolPower.Binary64`, not a bare `System.Math.Pow`. The rule
        // is a GENERAL rule of arithmetic-expression evaluation and binds native `**` exactly as it binds the
        // SDIDI one, which `CobolDec.Pow` above honours.
        // ⛔ THE SAME QUANTIZER, SO THE SAME LANDING DECISION (as for the float-intrinsic family). A flat
        // max(Scale, 9) here would silently saturate `COMPUTE R = 10 ** 30` into a PIC 9(31), and a hard-coded
        // NEAREST-AWAY-FROM-ZERO mode would make `COMPUTE A = 3 ** 0.5` round
        // where §2023:14.7.4.3 GR2 makes a no-phrase store TRUNCATE.
        // ReceiverContext.FloatLanding is the one rule both consume, and it answers the WHETHER as well as the
        // scale and the mode: the resultant identifier's scale + the statement's mode for a final transfer into a
        // fixed-point resultant, NO QUANTIZATION AT ALL for a nested intermediate / a float receiver / a
        // receiver-less render. ⛔ THE RECEIVER-SHAPE HALF IS NOT SPELLED HERE: this
        // method must not write `_rcv.Real || _rcv.Receiverless` out for itself, nor Binary64FunctionRenderer.RenderFloatNative the
        // same pair, since a copy would miss that a nested operand must keep its binary64 —
        // else `COMPUTE R = FUNCTION SQRT(10) ** 2` would land 9.999999998 where a COMP-2 base gives 10.000000000.
        // The decision carries `Quantize` and this arm reads it.
        var landing = _rcv.FloatLanding(_outermost);
        // Under size-error checking the binary64 power is range-checked like every other checked native operation
        // (§2023:14.7.5 case 5); unchecked it stays the bare approximation. ⛔ AT COBOL-85 THE EXPONENT ENTERS EXACT:
        // §1985:VI.6.2.3 GR5c refuses a negative base only when no real number is the result, which the exponent's
        // exact value decides and its binary64 cannot (0.2 is not 1/5), so the runtime's COBOL-85 overload takes the exact operand.
        // ⛔ TWO EXACT OPERANDS ENTER EXACT, AT EVERY EDITION: whether the power is a rational number, whose nearest binary64 it then is
        // (docs/conformance DOC-A.1-92b), is a question about their values that their binary64s cannot answer.
        var taken = RangeChecks ?? K.Checks(SizeChecks.None);
        var pow = b.Carrier is not Binary64Carrier && (negativeBaseRealRoots || e.Carrier is not Binary64Carrier)
                ? K.Binary64PowOfExacts(ExactOperandNode(b), ExactOperandNode(e), taken, negativeBaseRealRoots)
            : MayLeaveBinary64(b) ? K.Binary64PowOfExact(ExactOperandNode(b), RealOperand(e), taken)
            : K.Binary64Pow(RealOperand(b), negativeBaseRealRoots ? ExactOperandNode(e) : RealOperand(e), RangeChecks);
        // The binary64 power is an APPROXIMATION the engine produced (§2023:8.8.1.3) unless an operand is itself a float
        // ITEM's content, which then owns the result (see CombineCore's lane note).
        if (b.Carrier is Binary64Carrier || e.Carrier is Binary64Carrier || !landing.Quantize)
            return new NumX(pow, new Binary64Carrier(!(b.Carrier is Binary64Carrier { Approximate: false } || e.Carrier is Binary64Carrier { Approximate: false })));
        return new NumX(K.FromDouble(pow, landing.Scale, landing.Mode, CheckedFlagNode), landing.Scale);
    }

    /// <summary>An operand that is an INTEGER BY ITS VALUE on the scaled <see cref="Int128"/> lane (no SDIDI, binary64 or exact
    /// intermediate, whose scale is the run time's): <see cref="NumericLanes.IsIntegerByValue"/> over its lane and scale, the one
    /// question <see cref="Power"/>'s exact arms and the type 6 classifier ask.</summary>
    private static bool IsIntegerByValue(NumX x) => NumericLanes.IsIntegerByValue(x.Carrier.Lane, x.Scale);

    private NumX Negate(NumX x)
    {
        using var scope = Numeric();
        if (x.Carrier is UnsignedWideCarrier) x = DeU(x);   // negation is arithmetic — the Widen funnel applies
        if (x is { Carrier: not (Binary64Carrier or SdidiCarrier or ExactCarrier) } && NumericLanes.Negation(x.Carrier.Facts) is { Lane: NumericLane.Wide } wide)
            return new NumX(InCheckedRange(K.WideNegate(WideOperand(x)), x.Carrier is WideCarrier), new WideCarrier(x.Scale, Digits: wide.Digits, Precision: x.Precision));
        return x.Carrier switch
        {
            Binary64Carrier => x with { Node = K.FloatNegate(x.Node) },
            SdidiCarrier => x with { Node = K.DecNegate(x.Node), WithPrecision = x.WithPrecision is null ? null : K.DecWithPrecisionNegate(x.WithPrecision) },
            ExactCarrier => x with { Node = K.ExactNegate(x.Node) },
            ScaledCarrier => x with { Node = K.NegScaled(x.Node) },
            WideCarrier or UnsignedWideCarrier => throw new InvalidOperationException($"a negation of {x.Carrier} past the wide form and the Widen funnel"),
        };
    }

    /// <summary>The unsigned-wide → Int128-lane funnel (kb/Work R10): a <c>U</c> operand narrows through
    /// <c>CobolNum.Widen</c> (loud beyond the documented Int128 intermediate, CONFORMANCE.md DOC-A.1-123); every
    /// other operand passes through unchanged. The ONE chokepoint every arithmetic path shares (internal: the
    /// CALL BY CONTENT computed-argument site funnels through the same rule).</summary>
    internal static NumX DeU(NumX x)
    {
        if (x.Carrier is not UnsignedWideCarrier) return x;
        using var scope = Numeric();
        return new NumX(K.Widen(x.Node), new ScaledCarrier(x.Scale, Digits: x.Digits));
    }

    /// <summary>
    /// Land a rendered intermediate into the exact <c>Int128</c> lane at the receiver's working scale — the ONE
    /// landing every value-semantics consumer of a <c>(Expr, Scale)</c> pair shares: an intrinsic argument, a SET
    /// pointer UP/DOWN BY amount, an ALLOCATE character count (not a CALL argument: its SDIDI value crosses at
    /// its own exponent, <see cref="SdidiOfNode"/>). A
    /// native intermediate is already there; an SDIDI (<c>Dec</c>) intermediate — every arithmetic expression under
    /// a standard mode, and under NATIVE arithmetic an integer power — lands CHECKED at
    /// <c>rcv.WorkingScale(SdidiLandingScaleFloor)</c> (EC-SIZE-OVERFLOW past the carrier — §2023:14.7.5 case 5, A.1 item 179
    /// "checked" — never the modular low-order digits a STORE may use, because a value-semantics consumer has no
    /// capacity check downstream); a float under a STANDARD mode is converted in first (§2023:8.8.1.5.1 — the mode
    /// beats the float branch, NUMERIC_DESIGN.md D3) and lands the same way. A float under NATIVE
    /// arithmetic stays binary64 — the consumer's own float arm applies (every consumer has one: the intrinsic
    /// argument intake, <c>SetNodes</c>' landing, <c>PtrEmitter</c>, <c>CallArgumentRenderer</c>'s BY VALUE arm; none uses a fixed lane that
    /// truncates a float sender at a working scale).
    /// <para>⛔ <c>A ** 2</c> is an SDIDI intermediate under native arithmetic, as is every STANDARD-DECIMAL expression, so every
    /// consumer that read <c>x.Expr</c> as a native carrier — <c>(long)(x.Expr)</c> in the pointer and CALL BY
    /// VALUE emitters, the sign condition's <c>x.Expr &gt; 0</c> (NIST NC250A), the INVOKE BY CONTENT store —
    /// would be a Roslyn error on conforming COBOL. The SDIDI arm is written once here and the consumers funnel through it,
    /// so the next carrier (or the next consumer) has one place to be right in.</para>
    /// </summary>
    public NumX Landed(NumX x, ReceiverContext rcv)
    {
        using var scope = Numeric();
        if (SdidiOfNode(x) is not { } dec) return x;
        int ws = rcv.WorkingScale(ReceiverContext.SdidiLandingScaleFloor);
        return new NumX(K.DecToUnscaled(dec, ws, CobolRounding.Truncation, intermediate: true), ws);
    }

    /// <summary>⛔ THE LANDING OF A SET-FAMILY AMOUNT: the value on the carrier the integrality and range rules
    /// need, never narrowed first. The same funnels as <see cref="Landed"/> (the unsigned-wide read, a float under a standard
    /// mode converted in), but an SDIDI value STAYS an SDIDI (<see cref="SdidiCarrier"/>): <see cref="Landed"/> lowers it
    /// to <c>Int128</c> at a fixed working scale, which truncates a fraction the rule asks about (§2002:14.8.35.3 GR16:
    /// "If arithmetic-expression-3 does not evaluate to an integer, the EC-SIZE-ADDRESS exception") and overflows on an
    /// integer the range rule rejects (GR17). The consumers dispatch on <see cref="NumX.Carrier"/> and call the runtime's
    /// <c>SetAmount.Land</c> overload for it: <c>SetNodes</c>' landing, <c>PtrEmitter.EmitSetPointerUpDown</c>,
    /// <c>KeyedIoEmitter</c>'s START WITH LENGTH.</summary>
    public NumX LandedAmount(NumX x)
    {
        using var scope = Numeric();
        x = DeU(x);
        return SdidiOfNode(x) is { } dec ? new NumX(dec, new SdidiCarrier()) : x;
    }

    /// <summary>⛔ THE ONE QUESTION "IS THIS RENDERED INTERMEDIATE AN SDIDI VALUE?" that <see cref="Landed"/> and a consumer
    /// which keeps the value's OWN exponent (the Format-1 CALL argument, <c>CallArgumentRenderer</c>'s expression arm)
    /// both ask: the C# expression of a <c>CobolDec</c> when <paramref name="x"/> IS an SDIDI value, or - under a STANDARD mode,
    /// where the mode beats the float branch (NUMERIC_DESIGN.md D3) - the float converted in by §2023:8.8.1.5.1
    /// (<see cref="DecOperand"/>); null when it is a native scaled value or a binary64 the consumer takes as it is.</summary>
    public EmitExpr? SdidiOfNode(NumX x) =>
        ConvertsIntoSdidi(x.Carrier) ? DecOperandNode(x)
        : x.Carrier is SdidiCarrier ? x.Node
        : null;

    /// <summary>Whether the landing converts a value on the carrier <paramref name="carrier"/> into the SDIDI (<see cref="SdidiOfNode"/>): a binary64 value under a STANDARD mode, where
    /// the mode beats the float branch (NUMERIC_DESIGN.md D3). A binary64 value that stays one through <see cref="Landed"/> is one this answers false for.</summary>
    internal bool ConvertsIntoSdidi(NumCarrier carrier) => carrier is Binary64Carrier && StandardDecimal;

    /// <summary>The EXPRESSION-POSITION store of a rendered intermediate into a fixed-point receiver —
    /// <see cref="StoreNode"/>'s arguments through <c>FixedPointStore.Store</c> (<c>StoreU</c> on the unsigned-wide lane, by name)
    /// with <paramref name="mode"/> (MOVE truncation by default, §2023:14.6.8.2). Returns the receiver's stored
    /// unscaled integer expression.
    /// <para><paramref name="raiseOnSizeError"/> selects the RAISING kernel (<c>FixedPointStore.StoreOrRaise</c>) for
    /// the one caller shape that has neither an ON SIZE ERROR phrase nor an arithmetic statement to latch a
    /// flag in, yet whose statement HAS EC-SIZE checking enabled: the §2023:14.2.3 GR9/GR10 argument crossing of an
    /// INVOKE, where "if the formal parameter is numeric" the transfer IS "a COMPUTE statement without the
    /// ROUNDED phrase" and §2023:14.7.5's no-phrase rule 4 therefore sets EC-SIZE-TRUNCATION to exist. A MOVE never passes it: §2023:14.6.8.2 GR4's alignment truncates by rule, and the MOVE statement is
    /// not in §2023:14.7.5's list of statements the size error condition may occur as a result of.</para></summary>
    public static EmitExpr StoreNode(NumX value, int recvScale, EmitExpr profile, CobolRounding mode = CobolRounding.Truncation, bool raiseOnSizeError = false)
    {
        using var scope = Numeric();
        return value.Carrier switch
        {
            SdidiCarrier => K.StoreDecimal(value.Node, profile, mode, raiseOnSizeError),
            Binary64Carrier real => K.StoreScaled(K.FloatToScaled(value.Node, real.Approximate, recvScale, mode, raiseOnSizeError), recvScale, profile, mode, raiseOnSizeError),
            UnsignedWideCarrier => K.StoreUnsigned(value.Node, value.Scale, profile, mode, raiseOnSizeError),
            ScaledCarrier => K.StoreScaled(value.Node, value.Scale, profile, mode, raiseOnSizeError),
            WideCarrier or ExactCarrier => throw value.Carrier.Unsettled(),
        };
    }

    /// <summary>The unscaled <c>Int128</c> a rendered intermediate lands as at a numeric-EDITED receiver's fraction
    /// scale (<paramref name="scale"/> — the mask's, or a format-2 LOCALE picture's: <c>PicInfo.ReceiverScale</c>)
    /// for an ARITHMETIC statement's final transfer, which the edit then formats: the edited receiver's sibling of
    /// <see cref="StoreNode"/>, and the ONE place its carriers are told apart (the masked and the
    /// LOCALE arms of <c>NumericStoreEmitter.StoreArith</c> each spelled this switch). The receiver's ROUNDED
    /// <paramref name="mode"/> applies here, at the receiver's scale, because the formatter only truncates.
    /// <paramref name="checkedLanding"/> is the statement's landing form (an ON SIZE ERROR / EC-SIZE store): a float
    /// lands through <c>ToScaled</c> or <c>ToScaledUnchecked</c> (the low-order digits past the carrier; the Real arm honours the form); an SDIDI through <c>ToUnscaledChecked</c> or <c>ToUnscaled</c>
    /// (the unchecked form hands the formatter the low-order digits of an out-of-carrier value, which
    /// the mask then "fits"); a native at another scale through <c>RescaleChecked</c> or <c>RescaleStoreCap</c>
    /// (a widening past the carrier must not wrap before the capacity rule runs); an unsigned-wide
    /// value (a 16-byte unsigned COMP-5 item, kb/Work R10) through <c>RescaleCheckedU</c> or <c>RescaleStoreCapU</c>
    /// at EVERY scale, its own included, because the edit takes an <c>Int128</c> — otherwise it falls to the native arm and
    /// hands the <c>UInt128</c> over unconverted, CS1503 on accepted source; this switch is total over
    /// <see cref="NumCarrier"/>. A MOVE into an edited receiver lands its non-native carriers here too, unchecked.</summary>
    public static EmitExpr EditedLandingNode(NumX value, int scale, CobolRounding mode, bool checkedLanding)
    {
        using var scope = K.B.Family(EmitFamily.EditedData);
        return value.Carrier switch
        {
            Binary64Carrier real => K.FloatToScaled(value.Node, real.Approximate, scale, mode, checkedLanding),
            SdidiCarrier => K.DecToUnscaled(value.Node, scale, mode, checkedTransfer: checkedLanding),
            UnsignedWideCarrier => K.RescaleStoreU(value.Node, value.Scale, scale, mode, checkedLanding),
            ScaledCarrier => value.Scale == scale ? value.Node : K.RescaleStore(value.Node, value.Scale, scale, mode, checkedLanding),
            WideCarrier or ExactCarrier => throw value.Carrier.Unsettled(),
        };
    }

    /// <summary>The trailing <c>checkedLanding: true</c> argument for a runtime quantizer / exact-family parse rendered
    /// under ON SIZE ERROR / EC-SIZE checking: the value's landing past the Int128 carrier is then the
    /// SATURATING one (the receiver's capacity check raises); a MOVE sender or a no-phrase store — the default —
    /// takes the low-order digits. ONE spelling for the float family's <c>FromDouble</c>, native <c>**</c>, and the
    /// NUMVAL family (the function renderers read it through <c>ReceiverContext.Checks</c>). The landing is EC-SIZE-TRUNCATION's
    /// (<c>CobolSizeError.BeyondCarrier</c>), so it is checked only where that condition is taken — in the report
    /// compose's CHECKED twin, where the presenting statement's own enablement decides at run time.</summary>
    internal EmitExpr CheckedFlagNode =>
        _rcv.Receiverless && ecState.ComposeSizeChecking.Over(false) ? K.RuntimeTruncationChecking() : K.Flag(CheckedLanding);

    /// <summary>A NON-float sender's algebraic value converted to binary32 in ONE rounding:
    /// <c>CobolFloat.ScaledToSingle</c>, never <see cref="RealOf"/>'s binary64 narrowed by a cast. A scaled or
    /// standard-decimal operand only — a float intermediate is already a binary64 the caller narrows once.</summary>
    internal static EmitExpr ScaledSingleNode(NumX x)
    {
        using var scope = Numeric();
        return x.Carrier switch
        {
            UnsignedWideCarrier => ScaledSingleNode(DeU(x)),                 // the unsigned-wide funnel: ScaledToSingle takes an Int128
            SdidiCarrier => K.DecToSingle(x.Node),
            WideCarrier => K.DecToSingle(K.WideToDec(x.Node, x.Scale)),
            ExactCarrier => K.DecToSingle(K.ExactImage(x.Node)),
            ScaledCarrier => K.ScaledToSingle(x.Node, x.Scale),
            Binary64Carrier => throw new InvalidOperationException("a binary64 value is narrowed to binary32 by its caller"),
        };
    }

    /// <summary>Does the operand's carrier reach past binary64's range: the SDIDI and an exact value?</summary>
    private static bool MayLeaveBinary64(NumX x) => x.Carrier is SdidiCarrier or ExactCarrier;

    /// <summary><see cref="RealOf"/> of an operand of a binary64 sum or difference, or of an argument of a binary64 function: where a range
    /// condition is taken (<see cref="RangeChecks"/>), an operand that may leave binary64's range enters through the checked conversion.</summary>
    internal EmitExpr RealOperand(NumX x)
    {
        using var scope = Numeric();
        return MayLeaveBinary64(x) && RangeChecks is { } taken ? K.RealOperandChecked(x.Node, x.Carrier is SdidiCarrier, taken) : RealOf(x);
    }

    // Internal (not private): the intrinsic renderer converts float-family arguments to double through THIS
    // one scaled-value→double conversion (ISO §2023:15.4.1 native-arithmetic family; singular-pattern rule).
    // ⛔ A scaled operand routes through the runtime's CORRECTLY-ROUNDED CobolFloat.ScaledToDouble (a
    // `(double)(x) / <10^scale literal>` would build its divisor by repeated multiplication —
    // exact only through 1e22 — so at scale ≥ 23 a LEGAL ASIN(|x| ≤ 1) argument (§2023:15.10.3 AR2) would arrive one ulp
    // above 1.0 and evaluate NaN; and even a correct literal divisor rounds twice (the Int128 cast, then the
    // divide), which a boundary-sitting argument cannot afford.
    internal static EmitExpr RealOf(NumX x)
    {
        using var scope = Numeric();
        return x.Carrier switch
        {
            Binary64Carrier => x.Node,                                   // already a double-typed float intermediate (D16)
            SdidiCarrier => K.DecToDouble(x.Node),
            WideCarrier => K.WideToDouble(x.Node, x.Scale),
            ExactCarrier => K.ExactToDouble(x.Node),
            ScaledCarrier { Scale: 0 } or UnsignedWideCarrier { Scale: 0 } => K.IntegerToDouble(x.Node),   // reads a UInt128 as it is
            ScaledCarrier => K.ScaledToDouble(x.Node, x.Scale),
            // ScaledToDouble takes an Int128, so a SCALED unsigned-wide operand enters it through the one funnel (SQRT, ATAN and ANNUITY
            // over a PIC 9(18)V99 COMP-5 argument would otherwise be a CS1503).
            UnsignedWideCarrier => K.ScaledToDouble(DeU(x).Node, x.Scale),
        };
    }
}
