// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.CodeGen.Roslyn;
using WiseOwl.Cobol.Compiler.CodeGen.Verbs;

namespace WiseOwl.Cobol.Compiler.CodeGen.Emit;

/// <summary>
/// Renders a bound numeric expression / operand to a scale-tracked native-integer C# expression (<see cref="NumX"/>).
/// COBOL fixed-point arithmetic operates on the algebraic value regardless of representation (ISO §2023:8.8.1): operands
/// are unscaled longs carrying their scale, the renderer aligns scales for ±, adds them for ×, and computes a
/// quotient at the RECEIVER's working scale (<see cref="ReceiverContext.Scale"/> — P7 Step 3: the receiver
/// travels by parameter into every public entry, never mutable context state) for ÷. The receiver's store
/// (truncation / capacity) is applied later by <c>CobolNum.Store</c>.
/// </summary>
internal sealed class NumericRenderer(EmitContext ctx, EcState ecState) : IBoundExprVisitor<NumX>, IBoundOperandVisitor<NumX>
{
    /// <summary>⛔ THE CHECKED-KERNEL DECISION IS PER CONDITION NAME (kb/Work PB91, PB4092): the size error conditions this
    /// render TAKES. A render under an ON SIZE ERROR phrase (<c>_rcv.Checks</c>, threaded by ArithmeticEmitter) takes
    /// <see cref="SizeChecks.All"/>; a RECEIVER-LESS render (a condition, an argument, a subscript, …) takes the names
    /// the statement it sits in enables (<see cref="EcState.EnabledChecks"/>); an arithmetic statement's own renders take
    /// the names it enables. §2023:14.6.13.1.1: a condition is raised "if checking for an exception condition is enabled",
    /// its NOTE 3 "An exception condition is set to exist only if checking for that condition is enabled" — so a kernel
    /// that raises EC-SIZE-OVERFLOW is chosen only where EC-SIZE-OVERFLOW is taken, and every other name takes the
    /// not-enabled disposition, the unchecked kernel's value (§2023:14.6.13.1.3 GR8; docs/CONFORMANCE.md DOC-A.1-70). The
    /// family was one question before PB4092: checking enabled for EC-SIZE-TRUNCATION alone raised EC-SIZE-OVERFLOW from
    /// <c>IF WS-D * WS-D &gt; 0</c> and ended the run unit.</summary>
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
    private string? RangeChecks => RangeChecksOf(SizeChecks.Range);

    /// <summary><see cref="RangeChecks"/> restricted to the conditions <paramref name="raised"/> a kernel can raise: the
    /// scaled <see cref="Int128"/> carrier's sum raises EC-SIZE-OVERFLOW alone, so a render that takes only
    /// EC-SIZE-UNDERFLOW leaves it the bare operator.</summary>
    private string? RangeChecksOf(SizeChecks raised)
    {
        if (_rcv.Receiverless && ecState.ComposeSizeChecking) return RuntimeApi.SizeChecksEnabled;
        var taken = Taken & raised;
        return taken == SizeChecks.None ? null : RuntimeApi.SizeChecksText(taken);
    }

    /// <summary>The intrinsic-function render dispatch (ISO §15; IntrinsicRenderer.cs) — created lazily because
    /// the two renderers are mutually recursive (an intrinsic renders its numeric arguments through THIS).</summary>
    internal IntrinsicRenderer Intrinsics => _intrinsics ??= new IntrinsicRenderer(ctx, this);
    private IntrinsicRenderer? _intrinsics;

    /// <summary>The declared PROGRAM COLLATING SEQUENCE tables (§2023:12.3.7) — exposed so a bare figurative in a value
    /// context materializes the runtime-collating extreme (§2023:8.3.3.6.4 GR6/GR7), not the native pin. Null when no
    /// non-native sequence is declared, in which case <c>FigurativeConstants.Fill</c> returns the native pin
    /// (the byte-stable common case). The MOVE and relation paths already thread the same tables.</summary>
    internal AlphabetDef? Collating => ctx.Data.Configuration.Collating;
    internal NationalAlphabetDef? NationalCollating => ctx.Data.Configuration.NationalCollating;

    /// <summary>The EMITTING unit's own DECIMAL-POINT IS COMMA mode (§2023:12.3.7.4 GR14 a; a contained program inherits it,
    /// §2023:12.3.4 GR1) — for what the unit ITSELF evaluates and spells, never for an item's PICTURE (that is
    /// <c>PicInfo.DecimalPointIsComma</c>, kb/Work PB2554, and <c>DecimalPointModeDriftTests</c> holds the line): the
    /// literal-form text image of a numeric function's returned value (kb/Work PB2507).</summary>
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
    /// (<see cref="SendingRef"/> — the clause's exemption table as a value, kb/Work PB230). The two sending-read
    /// chokepoints in <see cref="FieldNumCore"/> ask it per rule: a float read emits the raw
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

    /// <summary>⛔ THE CONTEXT AN INTRINSIC FUNCTION ARGUMENT IS EVALUATED IN, AT EVERY POSITION (kb/Work PB5891 reviews R3-1, R5-1;
    /// kb/Work PB5893; every <c>num.AsNum</c> of an argument in <c>IntrinsicRenderer</c> passes it, which
    /// <c>IntrinsicArgumentIntakeContractDriftTests.EveryArgument_RendersInTheArgumentReceiver</c> holds): the statement's receiver
    /// with none of its floating-point facts, at its scale. An argument is an arithmetic expression of its own, evaluated "individually"
    /// (§2023:8.4.3.2.4 GR2), whose value is the function's input and never the resultant's, so its evaluation technique is decided by
    /// its own operands (an argument that renders as floating-point takes binary64 by DOC-A.1-92b) and never by the receiver's usage. A
    /// COMP-2 resultant took the argument of <c>COMPUTE F = FUNCTION MOD ((Y * 100 - X * 10.25) * 4, 1000)</c> onto binary64 and stored
    /// 672 for 41 (an integer position, review R3-1), and <c>FUNCTION REM</c>'s numeric argument-1 the same (kb/Work PB5893); the
    /// receiver then takes the function's value by the ordinary rules (<see cref="ReceiverContext.FloatLanding"/>; by the value's lane,
    /// <c>FunctionValueLane.DeliversByNearest</c>: an exact value lands in a binary64 receiver by its mode, truncation without ROUNDED, as
    /// <c>COMPUTE F2 = R</c> does, and an SDIDI approximation by round-to-nearest-even, so <c>COMPUTE F2 = FUNCTION ABS (A / 3)</c> stores
    /// 2.3333333333333335, kb/Work PB5893 review R4-1). The receiver's SCALE is kept: a nested
    /// quotient's working scale reads it (<c>CobolNum.NestedQuotientScale</c>), so <c>COMPUTE RR = FUNCTION ABS (A / 3)</c> into
    /// PIC 9V9(17) keeps all 17 places (review R5-1; <c>pb5891_argument_receiver_scale</c>). Under a FLOATING-POINT receiver, which has no
    /// fraction scale to give, an argument at a numeric position keeps significance instead (<see cref="ReceiverContext.KeepsSignificance"/>,
    /// <see cref="NumericLanes.ArgumentKeepsSignificance"/>): a quotient that may not terminate is the SDIDI's final quotient, 34
    /// significant digits at every magnitude (<see cref="NumericLanes.QuotientIsFinal"/>). <see cref="AssertLane"/> checks an argument's
    /// nodes in THIS context; the type 6 classifier reads <see cref="LaneContext.Argument"/> (scale 0) for the integer positions, which
    /// never keep significance. A larger receiver scale only widens a quotient's working scale, so a node the classifier sees on the
    /// Int128 lane may be wide here and an SDIDI operation beside it exact here, never the reverse: the renderer's lane is never less
    /// exact than the classifier's (<c>NumericLaneDriftTests.AnArgumentsLane_AtAReceiverScale_IsNeverLessExactThanAtScaleZero</c>).</summary>
    internal ReceiverContext ArgumentReceiver(bool integerPosition) => _rcv with
    {
        Real = false, FloatEdited = false, Single = false, FloatSignificandDigits = 0,
        KeepsSignificance = NumericLanes.ArgumentKeepsSignificance(_rcv.IsFloatingPoint || _rcv.KeepsSignificance, integerPosition),
    };

    /// <summary>Whether the value now being rendered IS the value transferred to a single resultant identifier —
    /// <see cref="_outermost"/>, read by the mutually-recursive <see cref="IntrinsicRenderer"/> (kb/Work PB647:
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
        var saved = _rcv;
        var savedEx = _sending;
        var savedOut = _outermost;
        _rcv = rcv;
        _sending = sending;
        _outermost = outermost;
        try
        {
            NumX x = e.Accept(this);
            if (outermost && rcv.LandsAsBinary64 && !x.Real
                && FunctionValueLane.DeliversByNearest(e, CurrentLaneContext))
                x = new NumX(Real(x), 0, Real: true);
            return keepWide ? x : Settle(x, rcv, outermost);
        }
        finally { _rcv = saved; _sending = savedEx; _outermost = savedOut; }
    }

    /// <summary>⛔ SETTLE AN EXACT INTERMEDIATE (<see cref="NumX.Wide"/>, kb/Work PB1900, and the run-time-scaled
    /// <see cref="NumX.Exact"/>, kb/Work PB4575) — THE ONE PLACE it leaves the renderer. Every public entry (<see cref="Render"/>, <see cref="AsNum"/>, <see cref="Fold"/>,
    /// <see cref="Combine"/>) calls it on its result, so no consumer ever dispatches on a carrier it does not know:
    /// <list type="bullet">
    ///   <item><b>The final transfer to ONE fixed-point resultant</b> (<paramref name="outermost"/>, a receiver that is
    ///         neither receiver-less nor floating-point) — the exact value is rounded ONCE, at that resultant's scale and
    ///         with its mode (<c>CobolWide.ToUnscaled</c>, the kernel <c>CobolDec.MulAtScale</c> shares): §2023:14.7.7 GR3 NOTE 1 gives
    ///         ROUNDED to the final transfer only, and the receiver's own rounding must see every digit.</item>
    ///   <item><b>The final transfer to a FLOAT receiver</b> (<paramref name="outermost"/>, <see cref="ReceiverContext.LandsAsBinary64"/>,
    ///         kb/Work PB4730) - the exact value is rounded ONCE into the binary64 or binary32 item by the receiver's mode, from ALL
    ///         its digits (<c>FloatResultant.FromExact</c>): a float item's content selected by MAX keeps its 41-digit expansion to
    ///         the item, where the SDIDI's 34 digits (truncated) sat one binary64 below it.</item>
    ///   <item><b>Anything else</b> (a receiver-less render, a float-edited receiver, an intermediate with no transfer) - it is
    ///         lowered to the SDIDI by ROUND-TO-ODD (<see cref="LowerWide"/>), exactly the intermediate a nested product
    ///         was before the wide form existed, so whatever consumes it next rounds it in any mode as the exact value.</item>
    /// </list>
    /// A consumer that CAN use the exact form (a several-receiver COMPUTE's one initial evaluation and its root operation's operands,
    /// the operands of MULTIPLY / DIVIDE ... GIVING and of the in-place statements, a DIVIDE ... REMAINDER's senders and back-multiply,
    /// a relation, an intrinsic function's argument, the temporary DISPLAY shows, a MOVE's store) passes <c>keepWide</c> and settles
    /// it itself — at the receiver's final transfer, or by the former that owns it; <c>ExactWideSettlementDriftTests</c> pins each
    /// one to its settlement (kb/Work PB4599).</summary>
    public NumX Settle(NumX x, in ReceiverContext rcv, bool outermost) =>
        !x.Wide && !x.Exact ? SidiAtTransfer(x, rcv, outermost)
        : outermost && rcv.RoundsAtItsScale ? TransferWide(x, rcv.Scale, rcv.Rounding, LandingTaken(rcv))
        : outermost && rcv.LandsAsBinary64
            ? new NumX(RuntimeApi.ExactToBinary64(ExactOperand(x), rcv.Rounding, rcv.Single, LandingTaken(rcv)), 0, Real: true)
        : LowerWide(x);

    /// <summary>§2002:8.8.1.3.1.3 situation 3 — a standard intermediate data item "being moved to a resultant-identifier for which the
    /// ROUNDED phrase has not been specified" is rounded to 31 digits first (<see cref="SidiRounded"/>); with ROUNDED the receiver
    /// rounds the whole 32-digit item itself (§2002:14.6.3). Whether the phrase is written is <see cref="ReceiverContext.Rounded"/>,
    /// never the mode: ROUNDED MODE IS TRUNCATION is a written phrase whose mode is no phrase's (§2014:8.8.1.3.1.3.1 situation 3: "for
    /// which the ROUNDED phrase has not been specified"; kb/Work PB5575).</summary>
    private NumX SidiAtTransfer(NumX x, in ReceiverContext rcv, bool outermost) =>
        outermost && x.Dec && rcv.RoundsAtItsScale && !rcv.Rounded
            ? x with { Expr = SidiRounded(x, x.Expr) }
            : x;

    /// <summary>⛔ THE TRANSFER OF AN EXACT WIDE VALUE INTO ONE FIXED-POINT RECEIVER (kb/Work PB1900, PB3953): the value moved to the
    /// receiver's <paramref name="toScale"/> and rounded ONCE with <paramref name="mode"/> (<c>CobolWide.ToUnscaled</c>), with the
    /// statement's disposition past the carrier (<paramref name="checkedTransfer"/>: the size error; unchecked, the low-order digits a
    /// store can use, as a MOVE keeps them, kb/Work PB77). The final transfer of <see cref="Settle"/> and a MOVE's store of a function
    /// whose value is wide (<c>MoveEmitter</c>) are the same transfer; every other value passes through.</summary>
    internal static NumX TransferWide(NumX x, int toScale, CobolRounding mode, bool checkedTransfer) =>
        x.Wide ? new NumX(RuntimeApi.WideToUnscaled(x.Expr, x.Scale, toScale, mode, checkedTransfer), toScale)
        : x.Exact ? new NumX(RuntimeApi.ExactToUnscaled(x.Expr, toScale, mode, checkedTransfer), toScale)
        : x;

    /// <summary>An exact intermediate (<see cref="NumX.Wide"/> or <see cref="NumX.Exact"/>) as the SDIDI (round-to-odd, 34
    /// digits) with the precision its operands carry (a run-time one in the <c>CobolDecWithPrecision</c> spelling a nested
    /// quotient reads, kb/Work PB3538 R3-1); every other value passes through.</summary>
    internal static NumX LowerWide(NumX x) =>
        x.Wide ? new NumX(RuntimeApi.WideToDec(x.Expr, x.Scale), 0, Dec: true, Precision: x.FractionPrecision)
        : x.Exact ? new NumX(RuntimeApi.ExactImage(x.Expr), 0, Dec: true, Precision: x.Precision,
            WithPrecision: x.Precision is null ? RuntimeApi.ExactImageWithPrecision(x.Expr) : null)
        : x;

    /// <summary>The wide-lane spelling of an exact operand: a wide value as itself, an <c>Int128</c>-lane value lifted, an
    /// unsigned-wide one lifted by its own name (the full <c>UInt128</c> container, no Widen funnel: the wide form holds it).</summary>
    private static string WideOperand(NumX x) =>
        x.Wide ? x.Expr : x.U ? RuntimeApi.WideFromUnsigned(x.Expr) : RuntimeApi.WideFrom(x.Expr);

    /// <summary>The wide-lane spelling of an exact operand aligned UP to <paramref name="scale"/> (a sum's common scale).</summary>
    internal static string WideAligned(NumX x, int scale) => RuntimeApi.WideUp(WideOperand(x), scale - x.Scale);

    /// <summary>⛔ AN OPERAND'S EXACT VALUE, WHATEVER CARRIES IT (<c>CobolExact</c>, kb/Work PB4111, PB4568): the intake of the native
    /// SDIDI lane's <c>…Exact</c> intrinsic bodies. A scaled, unsigned-wide or exact wide value enters with every digit; an SDIDI
    /// value at its own exponent; a float ITEM's binary64 through its exact expansion (<c>CobolExact.FromBinary64</c>, kb/Work PB4730:
    /// 2.5E+40 is its 41 digits), an engine's approximation by its shortest round-trip decimal remembering the binary64
    /// (<c>CobolExact.FromApproximation</c>, D16).</summary>
    /// <remarks>INTAKE(EXACT) — the operand's value unrounded on every exact carrier, with the fraction digits its operands carry
    /// (a run-time one through its <c>CobolDecWithPrecision</c> spelling); a float item's value is its exact expansion; a
    /// run-time-scaled exact value (<see cref="NumX.Exact"/>) is itself.</remarks>
    internal string ExactOperand(NumX x) =>
        x.Exact ? x.Expr
        : x.Wide ? RuntimeApi.ExactFromWide(x.Expr, x.Scale, x.FractionPrecision)
        : x.U ? RuntimeApi.ExactFromUnsigned(x.Expr, x.Scale)
        : x is { Real: true, Approximate: false } ? RuntimeApi.ExactFromBinary64(x.Expr)   // a float ITEM's content, every digit (PB4730)
        : x.Real ? RuntimeApi.ExactFromApproximation(x.Expr)                              // an engine's approximation: its shortest decimal, remembering the binary64
        : x.Dec ? x.WithPrecision is { } withPrecision
            ? RuntimeApi.ExactFromDecWithPrecision(withPrecision)
            : RuntimeApi.ExactFromDec(x.Expr, x.Precision)
        : RuntimeApi.ExactFrom(x.Expr, x.Scale, x.FractionPrecision);

    /// <summary>The exact comparison (−1/0/+1 as a C# expression) of two operands of which at least one is an exact
    /// intermediate (<see cref="NumX.Wide"/>, <see cref="NumX.Exact"/>), or <c>null</c> when the pair has no exact form to
    /// compare on (a binary64 beside it, or no exact intermediate at all: the caller then lowers both and compares as it
    /// always did). A relation (§2023:8.8.4.2.4 — "a comparison is made with respect to the algebraic value of the operands") has
    /// a defined answer for every legal pair, which only the exact form gives for two values that differ below the SDIDI's
    /// 34th digit. A wide value beside a scaled one compares on the wide form (<c>CobolWide.Compare</c>: lifting an
    /// <c>Int128</c> is exact and the comparison never aligns past the 256-bit range); beside an SDIDI, an unsigned 16-byte
    /// container or a run-time-scaled exact value it compares the two EXACT values (<c>CobolExact.Compare</c>, kb/Work
    /// PB4575): the round-to-odd image of a 39-digit P is one unit of its 34th digit above P's truncation, so it EQUALS a
    /// 34-digit literal that P is below, and <c>IF P &lt; 2.0E0 + P</c> compared two equal images.</summary>
    public string? CompareWide(NumX l, NumX r)
    {
        if (!(l.Wide || r.Wide || l.Exact || r.Exact) || l.Real || r.Real) return null;
        static bool OnTheWideForm(NumX x) => !x.Dec && !x.U && !x.Exact;   // the scaled Int128 lane or the wide form
        return OnTheWideForm(l) && OnTheWideForm(r)
            ? RuntimeApi.WideCompare(WideOperand(l), l.Scale, WideOperand(r), r.Scale)
            : RuntimeApi.ExactCompare(ExactOperand(l), ExactOperand(r));
    }

    /// <summary>Render a bound expression that the FORMAT admits only as an OPERAND — PERFORM VARYING's FROM / BY
    /// (ISO §2023:14.9.28.2: identifier, index-name or literal; the binder types them BoundExpr for convenience). A bare
    /// floating-point literal keeps its EXACT value (kb/Work PB99: `FROM 1.0E+3` set a 20-decimal item to
    /// 999.999…9161, the binary64 1E+23 product) — which is now what <see cref="LiteralNum"/> gives it in EVERY
    /// position, so this is plain <see cref="Render"/> under <see cref="ReceiverContext.None"/>.
    /// <para>⛔ THE OPERAND-vs-EXPRESSION SPLIT IS GONE (owner decision D-B, kb/Work PB156/PB195). It existed only
    /// because a literal rendered differently in the two positions; one rendering means one path, and the named
    /// method survives solely to document WHY the format admits no expression here.</para></summary>
    public NumX RenderOperandLike(BoundExpr e) => Render(e, ReceiverContext.None);

    /// <summary>Render a bound operand as a scaled native-integer value, computed FOR <paramref name="rcv"/>
    /// (re-entrant — see <see cref="Render"/>). <paramref name="sending"/> names the §2023:14.6.13.2 exempt context,
    /// which suppresses whichever rule's checked read that context exempts.</summary>
    public NumX AsNum(BoundOperand op, in ReceiverContext rcv, SendingRef sending = SendingRef.Normal, bool outermost = false,
                      bool keepWide = false)
    {
        var saved = _rcv;
        var savedEx = _sending;
        var savedOut = _outermost;
        _rcv = rcv;
        _sending = sending;
        _outermost = outermost;
        try
        {
            NumX x = op.Accept(this);
            return keepWide ? x : Settle(x, rcv, outermost);
        }
        finally { _rcv = saved; _sending = savedEx; _outermost = savedOut; }
    }

    // ── IBoundExprVisitor<NumX> ──────────────────────────────────────────────────────────────────────────────
    public NumX Visit(BoundNumLiteral n) =>
        n.Carrier is { } carrier && _rcv.Real && !StandardDecimal ? CarrierLiteral(n.Text, carrier) : LiteralNum(n.Text);

    /// <summary>A literal that DENOTES a binary float carrier value (<see cref="BoundNumLiteral.Carrier"/> — kb/Work
    /// PB1196), rendered as that exact value on the binary64 lane where the expression evaluates there: under native
    /// arithmetic into an all-floating-point resultant set (<see cref="ReceiverContext.Real"/>, D16). The text rounds
    /// to the carrier value (it is that value's image), and the bits are materialized through the ONE opaque
    /// from-bits call. Elsewhere — a relation, a fixed-point resultant, a standard mode — the literal keeps its
    /// decimal lane, so an exact decimal comparison against the extreme is unchanged.</summary>
    private static NumX CarrierLiteral(string text, BinaryFloatCarrier carrier)
    {
        var inv = System.Globalization.CultureInfo.InvariantCulture;
        const System.Globalization.NumberStyles Float = System.Globalization.NumberStyles.Float;
        return carrier == BinaryFloatCarrier.Binary32
            ? new NumX($"(double){RuntimeApi.FloatFromBits(BitConverter.SingleToUInt32Bits(float.Parse(text, Float, inv)), single: true)}", 0, Real: true)
            : new NumX(RuntimeApi.FloatFromBits(BitConverter.DoubleToUInt64Bits(double.Parse(text, Float, inv)), single: false), 0, Real: true);
    }

    /// <summary>⛔ THE ONE numeric-literal → <see cref="NumX"/> rendering, for EVERY position and EVERY arithmetic
    /// mode (owner decision D-B, 2026-08-30; kb/Work PB156 + PB195). A FLOATING-POINT literal is its EXACT
    /// ISO §2023:8.3.3.3.3 rule-5 value — "the algebraic product of the value of its significand and the quantity derived
    /// by raising ten to the power of the exponent" — carried on the Dec (SDIDI) lane; a fixed-point literal is the
    /// scaled-integer rendering of <see cref="EmitText.UnscaledLit"/>, unchanged.
    /// <para>WHY THE NATIVE ARM IS EXACT TOO. §2023:14.9.2.4 GR4 (and its §2023:14.9.44.4 GR4 SUBTRACT twin) says: "When
    /// native arithmetic is in effect and none of the operands is described with usage binary-char, binary-short,
    /// binary-long, binary-double, float-short, float-long, or float-extended, enough places shall be carried so as
    /// not to lose any significant digits during execution." A LITERAL is not "described with usage" anything, and
    /// §2023:14.7.7 SR2 proves the drafters spell a float literal out as its OWN bullet when they mean to include it —
    /// GR4 does not. So `ADD 1.0E+0 TO W` over a PIC 9(20) holding 12345678901234567890 owed …891 and a binary64
    /// operand delivered …168. Numeric design D16's §2023:8.8.1.3 latitude is therefore NARROWED to what it always
    /// described: an expression touching a float ITEM or a float RECEIVER still evaluates in IEEE binary64 (the
    /// <c>Real</c> lane keeps precedence in <see cref="CombineCore"/> — untouched by D-B).</para>
    /// <para>⛔ THE INVARIANT THIS BUYS, STATED EXACTLY (it was written as "a literal's NOTATION never changes the
    /// arithmetic — only its VALUE does", and that sentence is FALSE — kb/Work PB274): the VALUE a literal
    /// contributes is its exact §2023:8.3.3.3.3 rule-5 value, in every position and every arithmetic mode, and no
    /// operand ever arrives rounded to binary64. `ADD 1.0E+0` computes what `ADD 1.0` computes and
    /// `2 ** 0.5E+0` what `2 ** 0.5` computes, because those are the same VALUES.</para>
    /// <para>What the notation still selects, under NATIVE arithmetic, is the INTERMEDIATE LANE, and that is a
    /// published §2023:8.8.1.3 determination rather than an invariant (CONFORMANCE.md A.1 item 82): a float literal
    /// operand routes the statement onto the decimal128 lane (34 significant digits) where a fixed-point literal
    /// keeps the Int128 one (~38), so `A * B + 0.0E+0` and `A * B + 0.0` differ for 18-digit A and B — and
    /// INTERMEDIATE ROUNDING (§2023:11.9.11) reaches the first and not the second. See <see cref="CombineCore"/>.</para>
    /// <para>Residual, documented (CONFORMANCE.md §7 / A.1 item 82): §2023:8.3.3.3.3 SR2 admits a 36-digit
    /// significand and the SDIDI carrier holds 34, so a 35th/36th significand digit rounds at
    /// <c>CobolDec.FromParsed</c>.</para>
    /// <para>Every consumer of the Dec lane already exists — the PB84 landing/store funnel; <see cref="Real"/>
    /// converts it where a binary64 body wants a double; <see cref="DecOperand"/> where an SDIDI body does.</para>
    /// <para>⛔ ITS PRECISION IS ITS WRITTEN SCALE, KNOWN AT COMPILE TIME (kb/Work PB3538 review findings R3-1 and R4-1):
    /// <c>CobolDec.FractionDigits</c> of the literal's (significand, exponent) pair as written — the significand's places
    /// less the exponent — the same rule a run-time SDIDI value's precision follows, so `2.50E0` carries the 2 places `2.50`
    /// and a <c>PIC 9V99</c> item do and `1.0E-15` the 16 of `0.0000000000000010`, and a nested quotient over it keeps
    /// them (`IF 1.0E-15 / 2 > 0` was NOT GREATER at a working scale of 14; `2.50E0 / 3 * 1000000000000000` was truncated
    /// one place sooner than `2.50 / 3 * 1000000000000000` while the trailing zero was dropped).</para></summary>
    private NumX LiteralNum(string text) =>
        WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsFloatingPointForm(text)
            && WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParseExact(text, out var sig, out int exp10)
        ? new NumX(RuntimeApi.DecFromParsedLiteral(sig, exp10, IntermediateMode), 0, Dec: true,
            Precision: RuntimeApi.DecFractionDigitsOf(sig, exp10))
        : EmitText.UnscaledLit(text);
    public NumX Visit(BoundNumRef n) => FieldNum(n.Place);
    public NumX Visit(BoundIndexRef n) => new(n.IndexField, 0);   // an index IS its 1-based occurrence number (§2023:3.5)
    // The LINAGE-COUNTER register (ISO §2023:8.4.3.14.4 GR1): an unsigned INTEGER read from the file connector —
    // runtime-sourced (only the I-O control system modifies it, §2023:13.18.34.4 GR7b), scale 0.
    public NumX Visit(BoundLinageCounterRef n) => new(RuntimeApi.FileLinageCounter(EmitText.FileKeyExpr(n.File)), 0);
    // LINE-COUNTER / PAGE-COUNTER (ISO §2023:8.4.3.15.4 GR1): unsigned integers read from the report's engine instance,
    // scale 0. This ONE case serves both the relation-condition and MOVE-source paths (both route through the
    // renderer). The member name comes from RuntimeApi, which the RECEIVING side (ReportPageCounterPlace, §2023:8.4.3.15.3
    // SR1) also reads — one spelling for the two directions (kb/Work PB429).
    public NumX Visit(BoundReportCounterRef n) =>
        new(RuntimeApi.ReportCounterRead(n.Report.CsIndex, n.Depth, n.IsPage), 0);

    /// <summary>A report counter's STORAGE image (CONVERT's ANY source, §2023:15.19.3 AR7): the bytes of its implicit description, the 32-bit
    /// unsigned binary item <see cref="PicInfo.ReportCounterItem"/>, through the profile the report's counter item declares
    /// (<c>ReportModel.PageCounterRegister</c>, which the receiving place also reads) — the storage codec's one answer for any item of
    /// that description (kb/Work PB4766 review R1-2).</summary>
    public string CounterStorageImage(BoundReportCounterRef n) =>
        RuntimeApi.NumFormatImage(Visit(n).Expr, n.Report.PageCounterRegister.ProfileName);
    // A SUM counter read (ISO §2023:13.18.54.4 GR4 — the counter is its printable entry's source item): an unscaled
    // integer at the counter's PICTURE-derived scale (GR1), engine-sourced.
    // A report VARYING counter read (ISO §2023:13.18.64.4 GR3/GR4): the compose-local integer counter, scale 0.
    public NumX Visit(BoundReportVaryingRef n) => new(LocalNames.Of(n.Counter), 0);
    // An OCCURS DEPENDING table's current extent (ISO §2023:13.18.38.4 GR8; the §2023:15.50.4 RV4b / §2023:15.14.4 RV2b channel,
    // kb/Work PB61): CobolTable.OdoExtent over data-name-1's current count — scale 0, EC-BOUND-ODO inside.
    public NumX Visit(BoundOdoExtent n)
    {
        // The widths are in the group's own position unit; a bit-bearing group's are BIT positions (kb/Work PB2964), and
        // the extent then rounds up to whole characters — the rounding the group's image channel takes
        // (RuntimeApi.TableOdoExtentChars), the identity when the positions ARE characters or are the answer.
        string extent = n.PositionsPerCharacter == 1
            ? RuntimeApi.TableOdoExtentTrimmed(PlaceRenderer.CountRead(n.Depending), n.MinOccurs, n.MaxOccurs, n.FixedWidth, n.ElemWidth, n.TrailingWidth)
            : RuntimeApi.TableOdoExtentChars(PlaceRenderer.CountRead(n.Depending), n.MinOccurs, n.MaxOccurs,
                n.FixedWidth, n.ElemWidth, n.TrailingWidth, n.PositionsPerCharacter);
        // A BASED entry not associated with actual data answers GR8b's maximum (§2023:15.50.4 RV4a / §2023:15.14.4 RV2a —
        // kb/Work PB80); the null test comes FIRST, before data-name-1 (possibly inside the entry) is read.
        long maximum = (RecordLayout.Plus(n.FixedWidth, RecordLayout.Product(n.MaxOccurs, n.ElemWidth)) - n.TrailingWidth + n.PositionsPerCharacter - 1) / n.PositionsPerCharacter;
        return new(n.BasedAddress is { } addr
            ? $"({RuntimeApi.PtrIsNull(addr)} ? (long){maximum} : {extent})"
            : extent, 0);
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
                $"; its operands are rendered on {LaneOf(l)} (scale {l.Scale}, digits {l.Digits}) and {LaneOf(r)} (scale {r.Scale}, digits {r.Digits})");
        }
        finally { _divisorTerminates = savedTerminates; }
    }
    // ⛔ EVERY recursion clears _outermost, not only BoundBinary's (kb/Work PB129 — GR-8.8.1.2-1): a division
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
        // Under a standard mode an unsigned-wide operand is an SDIDI operand like any other (§2023:8.8.1.5.2 GR1, kb/Work PB2966):
        // lifted by DecOperand's rounding twin, not narrowed through the native Widen funnel Negate applies.
        return AssertLane(n, Negate(StandardDecimal && v.U ? new NumX(DecOperand(v), 0, Dec: true) : v), outer);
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
    /// <para>⛔ THE EXACT-INTEGER <c>**</c> ARM IS KEYED ON THE VALUE, NEVER ON THE SPELLING (kb/Work PB272).
    /// <see cref="Power"/>'s exact arm asked <c>e.Scale == 0 &amp;&amp; !e.Dec &amp;&amp; !e.Real</c>, all three of
    /// which are properties of how the operand was WRITTEN (it now asks <see cref="NumericLanes.IsIntegerByValue"/>, an Int128-lane
    /// carrier at scale 0 or below, so a P-scaled exponent item is an integer too, kb/Work PB5891 review R2-2): <c>10 ** 30</c> took the exact Int128 power and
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
            ? new NumX(EmitText.IntLiteral(v.ToString(System.Globalization.CultureInfo.InvariantCulture)), 0)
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
        // same question of the same literal, kb/Work PB3268.)
        return x is BoundNumLiteral l && WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryGetIntegerValue(l.Text, out Int128 value)
            ? value
            : null;
    }

    public NumX Visit(BoundIntrinsicCall n) => FunctionValue(Intrinsics.RenderNum(n));   // FUNCTION call (ISO §15)

    /// <summary>A numeric or integer function's returned value as its consumer reads it: under ARITHMETIC IS STANDARD "the
    /// returned value for numeric and integer functions is contained in a temporary standard intermediate data item"
    /// (§2002:15.3.1), so a decimal value is that item, 32 digits (<c>CobolDec.ToSidi</c>; kb/Work PB5575): FUNCTION PI is
    /// 3.1415926535897932384626433832795, the value of its equivalent arithmetic expression (§2002:15.60.2 RV1), and an
    /// implementor-defined value (SIN, LOG) is its 34-digit approximation truncated to 32. A fixed-point value is an operand
    /// the operation reading it lifts (<see cref="SidiOperand"/>).</summary>
    private NumX FunctionValue(NumX x) =>
        StandardIntermediate && x.Dec ? x with { Expr = RuntimeApi.DecToSidi(x.Expr, IntermediateMode), WithPrecision = null } : x;
    public NumX Visit(BoundExprError n) => new(EmitText.LoudValue("long", n.Feature), 0);

    /// <summary>A per-evaluation operand window (ISO §2023:14.9.28.4 GR12; kb/Work PB437) reaching a rendering site
    /// that does NOT own its window. ⛔ LOUD, NEVER SILENTLY WRONG (§1.4): the node exists to make its function
    /// activations run once per SETTING or AUGMENTING operation, and the ONLY way to do that is to emit them as
    /// statements at that operation — which is what <c>ControlFlowEmitter.RenderPerEvaluation</c>, the node's one
    /// consumer, does. Rendering the inner expression here instead would silently drop the activations and read
    /// an uninitialized result temporary; a site that legitimately wants this window must call the consumer.
    /// </summary>
    public NumX Visit(BoundUdfEvaluatedExpr n) => new(EmitText.LoudValue("long",
        "a PERFORM VARYING per-evaluation operand window rendered outside its setting/augmenting operation "
        + "(ISO §2023:14.9.28.4 GR12) — the activations must be emitted at the operation"), 0);

    // ── IBoundOperandVisitor<NumX> ───────────────────────────────────────────────────────────────────────────
    public NumX Visit(BoundNumericLiteral n) => LiteralNum(n.Text);   // the SAME rendering as the expression arm (D-B)
    public NumX Visit(BoundFieldOperand n) => FieldNum(n.Place);
    public NumX Visit(BoundComputedOperand n)
    {
        // An operand-wrapped expression is a nested operand, never the final transfer (PB129 — see the
        // BoundNegate note above).
        bool outer = _outermost;
        _outermost = false;
        var v = n.Expr.Accept(this);
        _outermost = outer;
        return v;
    }
    public NumX Visit(BoundFigurative n) => n.Kind == 'Z'
        ? EmitText.UnscaledLit("0")   // ZERO in a numeric context
        : new NumX(EmitText.LoudValue("long", $"figurative '{n.Kind}' in a numeric context"), 0);
    // An alphanumeric literal in a numeric context is an UNSIGNED integer (§2023:14.9.25.3 Table 16 — the
    // alphanumeric→numeric move; NC105A's MOVE "12345" TO MOVE1), decoded exactly like an alphanumeric field. A
    // NATIONAL literal decodes the same way (§2023:14.9.25.4 GR6d.3 — national→numeric as an unsigned integer under the
    // Latin-1 identity); class BOOLEAN is not a numeric operand (§2023:8.8.1) — loud.
    public NumX Visit(BoundStringLiteral n) => n.Category == PicCategory.Boolean
        ? new NumX(EmitText.LoudValue("long", "boolean literal in a numeric context (ISO §2023:8.8.1 — class boolean is not a numeric operand)"), 0)
        : AlnumNum(EmitText.CsLiteral(n.Value), _sending);
    public NumX Visit(BoundOperandError n) => new(EmitText.LoudValue("long", n.Feature), 0);
    // An address-identifier (kb/Work PB1021) is class pointer: the binder admits it only as a relation operand, which
    // ConditionRenderer's pointer arms render, and an INVOKE argument, which OoEmitter renders — never a
    // character or numeric value. Reaching this is a binder hole, so it is LOUD, never a guessed value.
    public NumX Visit(BoundAddressOperand n) => new(EmitText.LoudValue("long", "address-identifier as a numeric operand"), 0);
    // THE CURRENT RECORD in a NUMERIC context (kb/Work PB339): an alphanumeric operand decoded as an unsigned
    // integer, exactly as the alphanumeric field arm below decodes one (§2023:14.9.25.3 Table 16). ⛔ REACHABLE, not a
    // backstop: a FORMAT 3 `RECORD CONTAINS m TO n` file (whose §2023:14.9.30.4 GR4b) move carries no group-move
    // designation) with an ELEMENTARY 01 and `READ F INTO a-numeric-item` classifies MoveKind.Convert and lands
    // here — a loud arm would abort legal source at run time.
    public NumX Visit(BoundCurrentRecord n) => AlnumNum(RecordAreaImage.CurrentRecord(n), _sending);
    // BoundAllLiteral (ALL "x" in a numeric context) and BoundBoolOperand (a class-boolean operand) are not numeric
    // operands — the former loud `_ =>` default handled them; now explicit (byte-identical loud value; §2023:8.8.1).
    public NumX Visit(BoundPredefinedNull n) =>
        throw new InvalidOperationException("the predefined NULL reached a numeric rendering: only a §2023:8.4.3.10.3 SR1 context "
        + "binds it (ExpressionBinder.NullAdmittingOperand), and every such context renders it itself (kb/Work PB1427)");
    public NumX Visit(BoundAllLiteral n) => new(EmitText.LoudValue("long", $"bound operand '{nameof(BoundAllLiteral)}'"), 0);
    public NumX Visit(BoundBoolOperand n) => new(EmitText.LoudValue("long", $"bound operand '{nameof(BoundBoolOperand)}'"), 0);

    /// <summary>The scaled value of a data item place (its unscaled <c>long</c> value + its scale). A float item is
    /// truncated to <c>long</c> for now (mixed float/fixed arithmetic is a later slice). A non-numeric place (a group
    /// or an alphanumeric item used in a numeric context) fails loud rather than crashing the compiler (§1.4).
    /// The instance entry adds ONLY the numeric-edited de-edit (it needs the SPECIAL-NAMES emission config);
    /// every other branch lives in the context-free <see cref="FieldNumCore"/> so the static string-channel
    /// intrinsic renderer reads fields through the SAME single implementation (singular-pattern rule).</summary>
    public NumX FieldNum(Place p) =>
        // A table(ALL) intrinsic argument (ISO §2023:15.3; kb/Work PB62) renders as its ELEMENT — the index variable's
        // slot in the subscript — which is what its enumeration lambda wraps; the list is never a single value.
        p is TableAllPlace all ? FieldNum(all.Element) :
        p.DescribedItem is { StoreAsImage: false }
            // A FLOATING-POINT numeric-edited sender de-edits to its EXACT value — a CobolDec on the Dec lane (D21/PB66:
            // a significand with its own power of ten; never a double); EC-DATA-INCOMPATIBLE for impossible content.
            && p.Item.Pic is { Category: PicCategory.NumericEdited, IsFloatEdited: true, EditMask: { } fem }
        ? new NumX(RuntimeApi.EditDeEdit(floatEdited: true, PlaceRenderer.Read(p), EmitText.CsLiteral(fem), ctx.EditCfg(p.Item.Pic), p.Item.BlankWhenZero), 0, Dec: true)
        : p.DescribedItem is { StoreAsImage: false }
            // A format-2 (LOCALE) sender DE-EDITS through CobolLocaleEdit under the locale current NOW
            // (§2023:13.18.40.5 GR11; §2023:14.6.13.2 GR4 — impossible content is EC-DATA-INCOMPATIBLE); the scale is the
            // PICTURE's (PB64 T6). The second of the two dispatch sites PicInfo.LocaleEdit's doc names.
            && p.Item.Pic is { LocaleEdit: not null } lpic
        ? new NumX(RuntimeApi.LocaleDeEdit(lpic, PlaceRenderer.Read(p), p.Item.BlankWhenZero), lpic.Scale)
        : p.DescribedItem is { StoreAsImage: false }
            // A numeric-edited sender DE-EDITS to its numeric value at the mask's scale (ISO §2023:14.9.25.4 GR5 — the
            // COBOL-85 de-editing move; the runtime walks the image against the mask's digit positions).
            && p.Item.Pic is { Category: PicCategory.NumericEdited, EditMask: { } dem }
        ? new NumX(RuntimeApi.EditDeEdit(floatEdited: false, PlaceRenderer.Read(p), EmitText.CsLiteral(dem), ctx.EditCfg(p.Item.Pic), p.Item.BlankWhenZero),
            p.Item.Pic.ReceiverScale())
        : FieldNumCore(p, _sending);

    /// <summary>⛔ THE ONE RENDERING OF AN ALPHANUMERIC OR NATIONAL OPERAND READ IN A NUMERIC CONTEXT (ISO
    /// §2023:14.9.25.4 GR6d 3 — such an operand "is treated as if it were an unsigned integer of category numeric",
    /// over its rightmost 31 character positions; §2023:14.9.25.3 Table 16 makes the move valid). Five distinct
    /// operand shapes reach it — an alphanumeric/national LITERAL, a FIELD, a reference-modified result
    /// (§2023:8.4.3.3.4 GR6), a GROUP item's image (§2023:8.5.2.1) and the current RECORD area — and every one of them is
    /// the SAME rule, so they render through one call rather than five copies of the same interpolation.
    /// <para>The <paramref name="sending"/> context decides the CHECKED form (GR6 d) 1's EC-DATA-INCOMPATIBLE,
    /// kb/Work PB844) through <see cref="SendingRefRules.AlphanumericChecked"/> — writing that question once here
    /// is what keeps the next operand shape automatic. Both halves were absent before kb/Work PB426: the size
    /// rule (a 40-character sender wrapped the Int128 carrier) and the raise.</para></summary>
    private static NumX AlnumNum(string imageExpr, SendingRef sending) =>
        new(RuntimeApi.NumFromAlphanumeric(imageExpr, sending.AlphanumericChecked()), 0);

    /// <summary>⛔ THE ONE WINDOWED NUMERIC READER — the value of a numeric leaf stored as its CHARACTER IMAGE
    /// (<see cref="DataItem.StoreAsImage"/>: whole-group-aliased / Tier-B), decoded from <paramref name="image"/>
    /// through the leaf's own profile. Three lanes, chosen by the PICTURE, and every reader that needs a windowed
    /// leaf's VALUE — the numeric renderer's own place arm, the table SORT's key comparer (kb/Work PB186), a float item's
    /// content copy (<see cref="FloatCarrierRead"/>) and the operand text of a non-zoned windowed leaf
    /// (<c>OperandText.NonTextBytes</c>, kb/Work PB6287) — reaches them HERE, so a new lane lands once:
    /// <list type="bullet">
    /// <item>FLOAT — the window holds the item's IEEE interchange bytes and decodes through the distinctly-named
    ///   float lane, wrapped in CobolFloat.Sending (EC-DATA-NOT-FINITE, §2023:14.6.13.2 GR3) unless exempt, onto the carrier
    ///   <paramref name="read"/> names (<see cref="WindowedRead"/>).</item>
    /// <item>UNSIGNED 16-BYTE BINARY (<see cref="PicInfo.IsUnsignedWideBinary"/>) — ParseImageU128 reinterprets
    ///   bit-identically into the UInt128 lane, which keeps the item's full [0, 2^128) container range (kb/Work
    ///   R10); decoded SIGNED, a value at or above 2^127 turns negative — the scout's silent wrong answer, and a
    ///   wrong ORDER in a SORT. There is deliberately no 8-byte twin: ParseImage already returns an unsigned item's
    ///   full width as a non-negative Int128 and every ulong fits Int128, so only the 16-byte range needs it.</item>
    /// <item>EVERY OTHER FORM — the signed Int128 lane, THE FIXED-POINT SENDING-READ CHOKEPOINT (kb/Work PB230): only
    ///   a WINDOWED leaf can hold content that fails its own numeric class condition (a native-carrier leaf can
    ///   only hold digits, which is exactly why ConditionRenderer folds `IS NUMERIC` on one to the constant true),
    ///   so this is where ISO §2023:14.6.13.2 GR2's EC-DATA-INCOMPATIBLE can arise: under checking
    ///   ParseImageSending raises for content that "would evaluate to false in a numeric class condition"; with
    ///   checking off, or in an exempt context, the decode stays the tolerant deterministic one the standard's
    ///   "undefined" permits.</item>
    /// </list></summary>
    internal static NumX WindowedNum(string image, DataItem item, PicInfo pic, SendingRef sending, WindowedRead read) => pic switch
    {
        { IsFloat: true } => new NumX(
            sending.FloatChecked(pic)
                ? RuntimeApi.FloatSending(RuntimeApi.NumParseImageFloat(image, item.ProfileName, binary32Carrier: read.OwnFloatCarrier(pic)))
                : RuntimeApi.NumParseImageFloat(image, item.ProfileName, binary32Carrier: read.OwnFloatCarrier(pic)),
            0, Real: true, Approximate: item.HoldsApproximation),
        // ⛔ A WINDOWED READ STATES THE ITEM'S DIGIT BOUND, AS A FIELD READ DOES (kb/Work PB5891 review R3-1): the value decoded from the
        // image is the item's value, so its bound is the description's (PicInfo.UnscaledDigitBound), whether storage holds it as a field
        // or as an image. The bound used to be dropped here, so a product's lane depended on a storage decision the expression's lane
        // (NumericLanes.LaneOf, read before storage is laid out) cannot see.
        { IsUnsignedWideBinary: true } =>
            new NumX(RuntimeApi.NumParseImageU128(image, item.ProfileName, sending.FixedPointChecked()), pic.Scale, U: true,
                Digits: pic.Category is PicCategory.Numeric ? pic.UnscaledDigitBound : 0),
        _ => new NumX(RuntimeApi.NumParseImage(image, item.ProfileName, sending.FixedPointChecked()), pic.Scale,
            Digits: pic.Category is PicCategory.Numeric ? pic.UnscaledDigitBound : 0),
    };

    /// <summary>The context-free numeric read of a place (every branch of <see cref="FieldNum"/> except the
    /// numeric-edited de-edit, which stays loud here — it requires the instance emission config).
    /// <paramref name="sending"/> names the §2023:14.6.13.2 exempt context of this reference
    /// (<see cref="SendingRef"/>): rule 3's checked float read (<see cref="WiseOwl.Cobol.Runtime.CobolFloat.Sending(double)"/>)
    /// and rule 2's checked FIXED-POINT windowed read (<see cref="WiseOwl.Cobol.Runtime.CobolNum.ParseImageSending"/>)
    /// each consult their OWN exemption list off it, which is why this is not a bool — a sign condition and a
    /// same-usage MOVE are exempt from rule 3 and NOT from rule 2 (kb/Work PB230). The static string-channel
    /// intrinsic-arg reuse keeps <see cref="SendingRef.Normal"/> (a non-exempt reference).</summary>
    internal static NumX FieldNumCore(Place p, SendingRef sending = SendingRef.Normal) => p is TableAllPlace all ? FieldNumCore(all.Element, sending) : p is RefModPlace
        // A reference-modified result is ALPHANUMERIC (ISO §2023:8.4.3.3.4 GR6) — in a numeric context it decodes as an
        // unsigned integer exactly like an alphanumeric field (§2023:14.9.25.3 Table 16).
        ? AlnumNum(PlaceRenderer.Read(p), sending)
        : p.Item.Pic switch
    {
        // A GROUP operand in a remaining numeric context (an arithmetic operand, a subscript…) decodes its
        // alphanumeric IMAGE as an UNSIGNED integer (an alphanumeric group item "has class and category
        // alphanumeric", §2023:8.5.2.1 — NOT the phantom §8.8.4.1.1, kb/Work PB182; the
        // deterministic digit decode §2023:14.6.13.2 permits for incompatible content). NOTE: a MOVE never reaches
        // this branch — a group SENDER makes the move a GROUP move (§2023:14.9.25.4 GR4: no conversion; classified
        // at EmitMove → EmitGroupToElementaryMove), never a numeric decode of the image (the pre-fix NC105A
        // MOVE MOVE43 TO MOVE3 mis-derivation). A mixed-usage (COMP-leaf) group is an ORDINARY image-capable
        // group now — its leaves' pinned bytes ARE the image (the Step D arm-1 dissolution).
        // ⛔ IsImageCapable, and correct ONLY because strict conformance now REJECTS a group arithmetic operand
        // (DA6 — §2023:8.8.1.1, COBOL0844 in ExpressionBinder). Reaching here therefore means --permissive was
        // requested, and the leniency must be CONSISTENT: before, a group of PIC X leaves computed while a group of
        // PIC 9 leaves threw at run time, so the operand whose digits were unambiguous failed and the merely-textual
        // one succeeded. Migrating this arm while strict still ACCEPTED the construct would have extended acceptance
        // of illegal source instead of fixing anything — the two changes are correct only together. A
        // group with a pointer/object-class leaf decodes its one-way TRANSFER image - an object reference its eight-space
        // placeholder (no digit), a POINTER its address-token image (NULL: eight X"00", no digit; a non-NULL token's bytes
        // may be digit characters and then are decoded as such) - exactly as DISPLAY shows it, because a decode never reads the characters back
        // (kb/Work PB164 + R40 — an INDEX-leaf group images now; kb/Work PB3424 — the pointer leaf, a fixed or a
        // variable-length group alike, no longer aborts at run time).
        // ⛔ THROUGH THE ONE SENDING READER, never a self-spelled `.AsImage()` (kb/Work PB178, the sibling of
        // StorageImage.Of's defect and found in the same sweep). This site used to inline
        // `p is RedefViewPlace ? Read(p) : Read(p).AsImage()`, which had TWO independent holes:
        //   (a) NO OdoGroupPlace unwrap — `Read(OdoGroupPlace o) => Read(o.Inner)`, so an ODO wrapper over a
        //       Tier-B / BASED string-canonical window (what `ReferenceResolver`'s
        //       `WrapIfOdoGroup(new RedefViewPlace(...))` builds for a BASED record carrying an ODO table)
        //       rendered `<string window>.AsImage()` → backend CS1061. MEASURED, not deduced: strict
        //       conformance rejects a group arithmetic operand (COBOL0844 below), so the reach is
        //       `--permissive`, which is a SUPPORTED mode — `COMPUTE X = <BASED ODO group> + 1 --permissive`
        //       was the probe.
        //   (b) the MAXIMUM image where §2023:13.18.38.4 GR8 wants the CURRENT-count part. A numeric decode of a
        //       group's image is a SENDING reference of that group, and GR8a/GR8b both give a sending operand
        //       the current extent — which its sibling `OperandText.FieldAsString` already got right. A
        //       wrong ANSWER, independent of (a)'s crash.
        // The capability guard now lives in the ONE reader too (it stages the same Tier-C loud), so the
        // former `when p.Item.IsImageCapable` arm and its hand-written twin below collapse into this one.
        // ⛔ …and through the ONE GROUP VALUE reader, never the image reader alone (kb/Work PB944's sibling
        // sweep): a NATIONAL group is Table 16's National row (§2023:13.18.29.4 GR2b) and §2023:14.9.25.4 GR6d 3 decodes
        // its CHARACTER positions, not the UTF-16BE bytes its image carries.
        // A VARIABLE-LENGTH group decodes its CURRENT-extent image - the one DISPLAY shows (CONFORMANCE.md A.1 item 57),
        // through the reader every character consumer asks (kb/Work PB3424). Reached only under --permissive (ISO 8.8.1.1
        // bars a group arithmetic operand; a numeric-argument function coerces a group the same way).
        null when PlaceRenderer.VarGroupOperandImage(p, "numeric use of group item") is { } varImage => AlnumNum(varImage, sending),
        null => AlnumNum(PlaceRenderer.SendingGroupValue(p, "numeric use of group item", transfer: true), sending),
        // ⛔ EVERY WINDOWED (StoreAsImage) numeric leaf decodes through THE ONE windowed reader, WindowedNum above —
        // float, unsigned-wide and the signed Int128 lane alike (kb/Work PB186: the table SORT comparer used to spell
        // its own signed-only copy). It precedes the native float arm: with the order reversed, a Tier-B float view
        // rendered `(double)(<string window>)` (the Step D arm-1 dissolution — the design scout's pre-loaded CS0030).
        { } pic when p.Item.StoreAsImage => WindowedNum(PlaceRenderer.Read(p), p.Item, pic, sending, WindowedRead.Arithmetic),
        // A float leaf (COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED, D16) enters the arithmetic pipeline as a native
        // IEEE double — NOT truncated to (long) at scale 0 (the pre-D16 stub that silently dropped the fraction). The
        // sending read is wrapped in CobolFloat.Sending (raises EC-DATA-NOT-FINITE for NaN/±Inf under checking, §2023:14.6.13.2
        // item 3) UNLESS this is an exempt context (sign condition / same-usage MOVE — SendingRef.FloatChecked()
        // false = raw read; note rule 2's arm in WindowedNum reads its OWN, shorter exemption list off the same value).
        { IsFloat: true } => new NumX(
            sending.FloatChecked(p.Item.Pic!) ? RuntimeApi.FloatSending($"(double)({PlaceRenderer.Read(p)})") : $"(double)({PlaceRenderer.Read(p)})",
            0, Real: true, Approximate: p.Item.HoldsApproximation),   // a frozen function value reads as itself (PB1606)
        // (A COPY of a float item's content — not an arithmetic read — is FloatCarrierRead below: this arm and
        // WindowedNum's float lane widen to binary64 because arithmetic evaluates there (D16), and a widening
        // quiets a signaling NaN.)
        // An alphanumeric operand in a numeric context is an UNSIGNED integer (ISO §2023:14.9.25.4 GR6) — never the raw
        // string read (which would emit uncompilable C#, the bind-success ⇒ compilable invariant). A NATIONAL
        // operand decodes identically (GR6d3 — its digit characters are the Latin-1 digits under D-N4);
        // class BOOLEAN is not a numeric operand (§2023:8.8.1; Table 16 Boolean→Numeric = No) — loud.
        { Category: PicCategory.Alphanumeric or PicCategory.National } => AlnumNum(PlaceRenderer.Read(p), sending),
        { Category: PicCategory.Boolean } =>
            new NumX(EmitText.LoudValue("long", $"boolean operand '{p.Item.CobolName}' in a numeric context (ISO §2023:8.8.1 — class boolean is not a numeric operand)"), 0),
        // The numeric-edited de-edit lives on the INSTANCE entry (it needs the SPECIAL-NAMES config); a static
        // caller (the string-channel intrinsic renderer) reaching one is a staged-out shape — loud (§1.4).
        { Category: PicCategory.NumericEdited } =>
            new NumX(EmitText.LoudValue("long", $"numeric-edited operand '{p.Item.CobolName}' in a context-free numeric read"), 0),
        // A 16-byte UNSIGNED BinaryCapacity item (UInt128 carrier — kb/Work R10): the read enters the renderer
        // on the unsigned-wide lane. Value paths (store/display/relation) keep the full [0, 2^128) range via the
        // runtime's UInt128 overloads; arithmetic funnels through CobolNum.Widen (loud beyond the Int128
        // intermediate), never a silent wrap.
        { IsUnsignedWideBinary: true } pic => new NumX(PlaceRenderer.Read(p), pic.Scale, U: true, Digits: pic.UnscaledDigitBound),
        // An 8-byte UNSIGNED BinaryCapacity item (ulong carrier): every ulong value fits the Int128 engine — the
        // read is lifted at THIS one site so downstream text (comparisons against long literals, raw-expr
        // alignment) never mixes ulong with long, which C# rejects as ambiguous.
        { IsUnsignedLongBinary: true } pic => new NumX($"(Int128)({PlaceRenderer.Read(p)})", pic.Scale, Digits: pic.UnscaledDigitBound),
        // Every exact item read states how many digits its unscaled value can have (PicInfo.UnscaledDigitBound), so
        // the carrier decisions downstream (a product, an aligned list) are made from a fact and not from hope.
        { } pic => new NumX(PlaceRenderer.Read(p), pic.Scale, Digits: pic.UnscaledDigitBound),
    };

    /// <summary>Left-fold a list of bound expressions with <c>+</c> (the addends of an ADD / minuends of a SUBTRACT).
    /// <para>⛔ SAVES AND RESTORES the ambient receiver, exactly as <see cref="Render"/> and <see cref="AsNum"/> do.
    /// It did not, and that was a real defect rather than a tidiness point: <c>_rcv</c> is a per-unit MUTABLE field,
    /// so an ADD left its receiver LATCHED on the renderer and the next receiver-less render — a numeric FUNCTION in
    /// a DISPLAY or a text MOVE — silently inherited it. `DISPLAY FUNCTION SQRT(2)` printed `1.414213562`, then
    /// `1.414213562373` after an unrelated `ADD 1 TO R`, because the intrinsic's landing derives from the receiver
    /// (<c>ReceiverContext.FloatLanding</c>; then a working scale of <c>max(Receiver.Scale, 9)</c>). A public entry that mutates ambient state must restore it or the
    /// next caller reads someone else's context.</para></summary>
    public NumX Fold(IReadOnlyList<BoundExpr> xs, in ReceiverContext rcv, bool keepWide = false)
    {
        var saved = _rcv; bool savedOut = _outermost;
        _rcv = rcv;
        _outermost = false;   // an ADD/SUBTRACT operand is never a final-transfer division (its result feeds the fold)
        try
        {
            if (xs.Count == 0) return new NumX("0L", 0);
            NumX acc = xs[0].Accept(this);
            for (int i = 1; i < xs.Count; i++) acc = CombineCore(acc, "+", xs[i].Accept(this));
            return keepWide ? acc : Settle(acc, rcv, outermost: false);
        }
        finally { _rcv = saved; _outermost = savedOut; }
    }

    /// <summary>Combine two scaled values with a COBOL operator, tracking the result scale (ISO §2023:8.8.1). EVERY
    /// operation runs in <see cref="Int128"/> — the carrier (DESIGN §18 #4 / numeric design D1): a product
    /// of two 18-digit operands is 36 digits and an aligned sum 19+, both past the long range MID-computation even
    /// when the final receiver fits. The leading <c>(Int128)</c> cast forces wide arithmetic whatever the leaf
    /// types; storage stays narrow (the store path truncates/rounds once, at the receiver).</summary>
    public NumX Combine(NumX a, string op, NumX b, in ReceiverContext rcv, bool outermost = false, bool keepWide = false)
    {
        // Saves/restores the ambient receiver for the same reason Fold does — see its remark.
        var saved = _rcv; bool savedOut = _outermost;
        _rcv = rcv;
        _outermost = outermost;
        try
        {
            NumX x = CombineCore(a, op, b);
            return keepWide ? x : Settle(x, rcv, outermost);
        }
        finally { _rcv = saved; _outermost = savedOut; }
    }

    private NumX CombineCore(NumX a, string op, NumX b)
    {
        // ⛔ AN APPROXIMATION THE ENGINE RETURNED IS NOT A FLOAT OPERAND (kb/Work PB1641). D16 evaluates an
        // expression in binary64 when an operand is a floating-point DATA ITEM, a float literal carrier or a float
        // RECEIVER — the operands §2023:14.9.2.4 GR4 and §2023:14.9.44.4 GR4 (ADD and SUBTRACT; the other statements' native
        // rule is the implementor's, §2023:8.8.1.3) except from "enough places shall be carried so as not to lose
        // significant digits": those with usage binary-char, binary-short, binary-long, binary-double, float-short,
        // float-long or float-extended (§2023:14.7.7 SR2 lists them, a floating-point literal and an intrinsic function as
        // separate bullets). A function's returned value is described with no usage at all — §2023:15.4.1 leaves "the
        // characteristics and representation of the returned value" to the implementor — and a non-integer native
        // power is an engine-computed approximation too (§2023:8.8.1.3: under native arithmetic the method of
        // evaluation is the implementor's). Beside operands that are NOT floats nothing licenses carrying them in
        // binary64, and doing so loses a digit: `COMPUTE R = 13.2 + FUNCTION SQRT(16)` into PIC 99V9 stored 17.1
        // (13.199999999999999 + 4.0 truncated) where SQRT(16) alone is exactly 4 and the sum is 17.2. So the
        // approximation enters the arithmetic through its shortest-round-trip decimal (CobolDec.FromApproximation:
        // an engine-produced approximation carries at most 17 meaningful digits, and the shortest decimal is the same
        // VALUE the binary64 carries; a float DATA ITEM is a different case, lifted by its exact value, kb/Work
        // PB1606) and the operation runs on the
        // decimal lane; a float ITEM, a float literal carrier or a float receiver keeps the whole expression in
        // binary64 exactly as before (the approximation then stays a double beside it). GnuCOBOL, the precedent where
        // the ISO text is silent, evaluates every intrinsic result as a decimal.
        // Every producer of an Approximate Real is IntrinsicRenderer.RenderFloatNative and Power's non-integer arm;
        // FloatItemLane is the ONE statement of "does a float operand own this lane".
        // ⛔ THE LANE IS NumericLanes.Combine's ANSWER (kb/Work PB5891 review R1-3): the one rule the type 6 classifier bounds an
        // intermediate's exactness by, so the screen and this dispatch cannot disagree on where an operation is evaluated. The arms
        // below are the lane's forms (NumericLaneDriftTests holds every operand pairing to it).
        var lane = NumericLanes.Combine(LaneOf(a), LaneOf(b), _rcv.Real, StandardDecimal);
        if (!StandardDecimal && !FloatItemLane(a, b))
        {
            a = LiftApproximation(a);
            b = LiftApproximation(b);
        }
        // STANDARD / STANDARD-DECIMAL arithmetic (§2023:8.8.1.5): every operation of an arithmetic expression
        // evaluates in SDIDI form (decimal128 semantics), rounded per-op to 34 significant digits with the
        // INTERMEDIATE ROUNDING mode (§2023:11.9.11) and range-checked at the decimal128 bounds (§2023:8.8.1.5.2 GR2);
        // the receiver's ROUNDED applies only at the final transfer (§2023:14.7 NOTE 1). This branch runs BEFORE
        // the D16 float branch: under a standard mode a FLOATING-POINT operand converts into SDIDI form via
        // the §2023:8.8.1.5.1 implementor-defined conversion (CobolDec.FromBinary64 — the exact value of the IEEE value
        // rounded once to 34 digits under INTERMEDIATE ROUNDING; see DecOperand) and the operation itself is the
        // SDIDI one. A float item that is the WHOLE expression (`COMPUTE R = F`) converts through the same function,
        // at the store (ArithmeticEmitter.StoreArith).
        // ⛔ AND A NATIVE OPERATION WITH AN SDIDI-CARRIED OPERAND EVALUATES ON THE SDIDI TOO (kb/Work PB69). The
        // Dec producers under NATIVE arithmetic are THREE, not one (kb/Work PB273 — this sentence named only the
        // first for two waves, and D-B made the third the common case):
        //   · a power with an exact base (CobolExact.Pow for every base shape — exact while it fits the wide form, exact on the
        //     arbitrary-precision form past it and reduced once where lowered, the reciprocal for a negative exponent);
        //   · a floating-point numeric-EDITED sender, lifted onto the Dec lane by FieldNum in every mode;
        //   · a FLOATING-POINT LITERAL operand (LiteralNum — since PB99 for an operand, and since owner decision
        //     D-B for every position), which is now much the most common of the three.
        // The reason is the same for all three and is why the branch tests the CARRIER: a Dec has no compile-time
        // scale, and landing it into Int128 at the operation's static scale truncated `2 ** -2 + 1` to 1 (the
        // additive arm) and did not compile at all for `*` and `/` (a raw Dec into an Int128 slot — CS1503). The
        // SDIDI carries the exact power, the approximation and the literal's exact value alike, so the operation
        // computes there and the result lands ONCE at the receiver (TryStore(CobolDec), checked). The float lane
        // keeps precedence when a float operand or a float receiver is present (native float arithmetic is IEEE,
        // D16).
        // ⚠ COST, AND IT IS A PUBLISHED DETERMINATION (§2023:8.8.1.3 leaves "the method of evaluating an arithmetic
        // statement" to the implementor; CONFORMANCE.md A.1 item 82): this lane carries 34 significant digits
        // where CombineNative's Int128 carries ~38, so an expression whose exact intermediate needs 35–38 digits
        // rounds here and not there. That is observable — `A * B + 0.0E+0` differs from `A * B + 0.0` for
        // 18-digit A and B — so it is NOT covered by "a literal's notation never changes the arithmetic"; the
        // literal's VALUE is exact either way, and the LANE is the determination. It also means INTERMEDIATE
        // ROUNDING (§2023:11.9.11) reaches a native statement carrying a float literal, PROHIBITED included — also when its dividend is an
        // exact wide value: the exact arm below screens that quotient (ExactFinalQuotient takes the mode, kb/Work PB4599).
        // MOD/REM keep exact integers exact through their own integer fast path.
        // ⛔ EXCEPT A NESTED QUOTIENT, WHICH HAS ONE RULE ON EVERY NATIVE LANE (kb/Work PB3538 review finding R2-1;
        // CONFORMANCE.md DOC-A.1-123): the quotient truncated at the working scale (Divide). An SDIDI-carried operand is
        // not only a float literal or a power: a product the compiler cannot bound within 77 digits (two intrinsic
        // values, an intrinsic beside a wide item) is formed there too (Multiply), and its quotient taken here at 34
        // digits under the INTERMEDIATE ROUNDING mode made `FUNCTION INTEGER (X) * FUNCTION INTEGER (Y) / 7 * 7` 2.000000
        // where `X * Y / 7 * 7` is 1.999999. A literal's notation does not change that rule either: `2.0E0 / 7 * 7` is
        // the same 1.999999.
        if (lane == NumericLane.Sdidi && StandardDecimal) return DecBinary(op, a, b);
        // ⛔ AN EXACT WIDE INTERMEDIATE BESIDE AN SDIDI-CARRIED OPERAND KEEPS EVERY DIGIT (kb/Work PB4575; DOC-A.1-123). A nested
        // product past the Int128 carrier is exact on the wide form, and the sums, differences and products above it stay exact
        // (kb/Work PB1900) — but the wide form's scale is the compiler's and an SDIDI value's (a floating-point literal, a power,
        // a function's SDIDI value) is a run-time fact, so the pair took the SDIDI lane below, which lowered the wide value to its
        // 34-digit round-to-odd image: `(P + 2.0E0) - P` of a 39-digit P stored 0 and `IF P - 1 < 2.0E0 + P` was false. Native
        // evaluation is the implementor's (§2023:8.8.1.3) and CLAUDE.md rule 1 sends the latitude to GnuCOBOL, whose cob_decimal sum,
        // difference and product are exact. So the operation forms the run-time-scaled exact value (NumX.Exact, CobolExact):
        // exact on the wide form, the SDIDI only past its 77 digits; every +, - and * over it stays there, and it settles like a
        // nested product (Settle: rounded once at the resultant, compared exactly, lowered by round-to-odd otherwise). A NESTED
        // quotient over one is the truncated quotient at the working scale, the one rule of every native lane (Divide), on the
        // same carrier; a final-transfer quotient is the exact quotient of the exact values rounded once to 34 digits by round-to-odd
        // (ExactFinalQuotient, kb/Work PB4599), and a binary64 operation takes the value's image. A scaled Int128 operand beside an SDIDI one keeps the SDIDI lane: its digit bound is within the lane's
        // exact 38-digit operand and the 34-digit result is DOC-A.1-82's published lane determination (kb/Work PB274).
        if (lane == NumericLane.Exact && (a.Exact || b.Exact || a.Dec || b.Dec))
        {
            if (op is "+" or "-" or "*") return ExactBinary(op, a, b);
            if (op == "/") return NestedQuotient ? ExactQuotient(a, b) : ExactFinalQuotient(a, b, ctx.CurrentOptions.IntermediateRounding);
        }
        if (a.Exact) a = LowerWide(a);
        if (b.Exact) b = LowerWide(b);
        if (lane != NumericLane.Binary64 && (a.Dec || b.Dec))
            return op == "/" && NestedQuotient
                ? Divide(a, b)
                : DecBinary(op, a, b);   // an UNSIGNED-WIDE operand enters here as it is: DecOperand rounds it (PB2966, below)
        // The unsigned-wide funnel (kb/Work R10): on the NATIVE lanes an ARITHMETIC operand enters the engine's documented
        // Int128 intermediate through CobolNum.Widen — a value beyond it raises the size-error condition (ON SIZE ERROR
        // catches it; without the phrase it is loud), never a silent two's-complement wrap. The VALUE paths
        // (store/display/relation) never come through here and keep the full [0, 2^128) range.
        // ⛔ THE SDIDI LANE DOES NOT TAKE THIS FUNNEL (kb/Work PB2966). An operand of an SDIDI operation is lifted by §2023:8.8.1.5.2
        // r1 — "If the operand value cannot be expressed exactly in an SDIDI, the value is rounded according to the rules
        // in 11.9.11" — and a 16-byte unsigned container value in [2^127, 2^128) is 39 digits, rounded to the SDIDI's 34
        // (DecOperand → CobolDec.FromUnsigned, as a relation's operand already was, kb/Work PB2918). Narrowing it here first
        // made `COMPUTE Q = W + 0` over W = 2^128 - 1 a size error although the sum, and the receiver, hold it; and the
        // result lands through CobolNum.TryStore(CobolDec)'s unsigned arm (CobolDec.ToUnscaledMagnitude).
        a = DeU(a);
        b = DeU(b);
        // D16 (NATIVE arithmetic): any expression with ≥1 float operand evaluates ENTIRELY in IEEE binary64 (a
        // single-precision operand widens exactly) — native COBOL float arithmetic is IEEE binary, never decimal
        // (§2023:8.8.1.3 implementor-defined; STANDARD-BINARY is obsolete, 2023 §2023:8.8.1.4.1 NOTE). +,-,*,/ are native
        // double ops.
        if (lane == NumericLane.Binary64) return CombineReal(a, op, b);
        return CombineNative(a, op, b);
    }

    /// <summary>⛔ THE LANE A RENDERED VALUE IS HELD ON (kb/Work PB5891 review R1-3), the input of <see cref="NumericLanes.Combine"/>:
    /// an engine's binary64 approximation, a float item's binary64, the SDIDI, a wide or run-time-scaled exact value, or the Int128
    /// lane (an unsigned-wide operand enters it through <see cref="DeU"/>).</summary>
    internal static NumericLane LaneOf(NumX x) =>
        x.Real ? (x.Approximate ? NumericLane.Approximation : NumericLane.Binary64)
        : x.Dec ? NumericLane.Sdidi
        : x.Wide ? NumericLane.Wide
        : x.Exact ? NumericLane.Exact
        : NumericLane.Scaled;

    /// <summary>The receiver facts the lane of an expression rendered now depends on (<see cref="LaneContext"/>).</summary>
    internal LaneContext CurrentLaneContext =>
        new(ctx.CurrentOptions.Arithmetic, _rcv.Real, _rcv.Scale, _rcv.FloatEdited, _rcv.KeepsSignificance);

    /// <summary>⛔ THE RENDERED CARRIER AGREES WITH THE NODE'S LANE, OR THE COMPILATION STOPS (kb/Work PB5891 review R3-1): the lane of
    /// every numeric node is <see cref="NumericLanes.LaneOf"/>, the one function the type 6 classifier also reads, and a node the
    /// renderer carries on a lane outside it is an internal compiler error in every build, so the whole conformance corpus is the drift
    /// test of the two. Where the node's facts decide one Int128 or wide carrier, its scale and digit bound must agree as well (the
    /// later lane decisions read them). A node that is a statement's final transfer (<c>_outermost</c>) lands at the receiver and is
    /// not a lane of the expression.</summary>
    private NumX AssertLane(BoundExpr node, NumX x, bool outermost, string operands = "")
    {
        if (outermost) return x;
        var expected = NumericLanes.LaneOf(node, CurrentLaneContext);
        var got = LaneOf(x);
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
    /// there: the standard-decimal engine, an SDIDI-carried native operand (kb/Work PB69) and an exact wide operand whose
    /// operation has no wide form (kb/Work PB1900). Under native arithmetic the result carries the operation's precision
    /// rule (the larger for a sum, difference or quotient, the sum for a product) as the exact lanes do, so a nested
    /// quotient above it takes the same working scale whichever lane carried its dividend (kb/Work PB3538): at compile
    /// time when both operands' precisions are known, else in the <see cref="NumX.WithPrecision"/> spelling that carries
    /// it at run time (review finding R3-1: an operand of run-time precision is never given 0).</summary>
    private NumX DecBinary(string op, NumX a, NumX b)
    {
        if (op is not ("+" or "-" or "*" or "/")) return a;
        string left = DecOperand(a), right = DecOperand(b);
        // ⛔ A NATIVE FINAL-TRANSFER QUOTIENT IS ROUNDED ONCE, AT THE RECEIVER (kb/Work PB4641; DOC-A.1-123): round-to-odd at 34 digits.
        // Only the STANDARD-DECIMAL lane rounds the quotient itself, its quotient being an SDIDI value (§2023:8.8.1.5); a nested
        // native quotient never comes here (Divide).
        // A FLOATING-POINT EDITED receiver whose significand holds 33 to 36 digits (§2023:13.18.40.3 SR15) is not two digits coarser than
        // the 34, so the final transfer's quotient keeps its significand plus two (CobolDec.DivFinal, kb/Work PB4975): the receiver's
        // one rounding sees the exact quotient's, as a narrower receiver's does.
        string value = op == "/" && !StandardDecimal
            ? RuntimeApi.DecDivFinal(left, right, IntermediateMode, FinalTransferSignificandDigits)
            : RuntimeApi.DecDyadic(op, left, right, IntermediateMode);
        // Under STANDARD-DECIMAL no nested quotient reads a precision; a quotient here is a final transfer's (Divide owns
        // every nested one), so nothing above it reads its precision either.
        // §2002:8.8.1.3.2/.4/.5 — each result is the exact result truncated to 32 digits, in the SIDI's range (StandardIntermediate).
        if (StandardIntermediate) value = RuntimeApi.DecToSidi(value, IntermediateMode);
        if (StandardDecimal || op == "/") return new NumX(value, 0, Dec: true);
        if (a.RuntimePrecision || b.RuntimePrecision)
            return new NumX(value, 0, Dec: true, WithPrecision: RuntimeApi.DecWithPrecisionOperation(op[0],
                WithPrecisionOperand(a, left), WithPrecisionOperand(b, right), IntermediateMode));
        int precision = op == "*" ? a.FractionPrecision + b.FractionPrecision : Math.Max(a.FractionPrecision, b.FractionPrecision);
        return new NumX(value, 0, Dec: true, Precision: precision);
    }

    /// <summary>One native sum, difference or product on the run-time-scaled EXACT carrier (<see cref="NumX.Exact"/>, kb/Work
    /// PB4575): the operands as their exact values (<see cref="ExactOperand"/>), the operation exact on the wide form and the
    /// SDIDI only past it, at the program's INTERMEDIATE ROUNDING mode (<c>CobolExact.Add</c>). The result carries the operation's
    /// precision rule (the larger for a sum or difference, the sum for a product) at compile time when both operands' are known,
    /// and in the value itself otherwise, so a nested quotient above it takes the same working scale as on every other lane.</summary>
    private NumX ExactBinary(string op, NumX a, NumX b) =>
        new(RuntimeApi.ExactOperation(op[0], ExactOperand(a), ExactOperand(b)), 0, Exact: true,
            Precision: KnownPrecision(a) is { } pa && KnownPrecision(b) is { } pb ? (op == "*" ? pa + pb : Math.Max(pa, pb)) : null);

    /// <summary>A NESTED native quotient on the run-time-scaled exact carrier (kb/Work PB3538, PB4575): truncated at the working
    /// scale <c>CobolNum.NestedQuotientScale</c> derives at run time from the receiver's scale and the precision the values carry
    /// (<c>CobolExact.DivTruncated</c>), exactly the value <see cref="Divide"/> forms on the other lanes; the larger precision.</summary>
    private NumX ExactQuotient(NumX a, NumX b) =>
        new(RuntimeApi.ExactDivTruncated(ExactOperand(a), ExactOperand(b), _rcv.Scale), 0, Exact: true,
            Precision: KnownPrecision(a) is { } pa && KnownPrecision(b) is { } pb ? Math.Max(pa, pb) : null);

    /// <summary>The fraction digits an operand's operands carry when the compiler knows them; <c>null</c> for an SDIDI or exact value
    /// whose precision only the run time knows.</summary>
    private static int? KnownPrecision(NumX x) => x.Precision ?? (x.Dec || x.Exact ? null : x.Scale);

    /// <summary>The <c>CobolDecWithPrecision</c> spelling of an SDIDI operation's operand whose plain SDIDI spelling is
    /// <paramref name="dec"/> (kb/Work PB3538 review finding R3-1): its own <see cref="NumX.WithPrecision"/> when an
    /// operation below it built one; the value with the fraction digits it is held at when it is a run-time-precision leaf
    /// (a NUMVAL value's written places, a power's or a function's result's; <c>CobolDec.FractionDigits</c>); else the value
    /// with the precision the compiler knows.</summary>
    private static string WithPrecisionOperand(NumX x, string dec) =>
        x.WithPrecision ?? (x.RuntimePrecision
            ? RuntimeApi.DecOwnPrecision(dec)
            : RuntimeApi.DecWithKnownPrecision(dec, x.FractionPrecision));

    /// <summary>Does a FLOAT operand own this operation's lane — a floating-point data item or carrier literal
    /// (<c>Real</c> and not <see cref="NumX.Approximate"/>) or a floating-point receiver (kb/Work PB1641)? When none
    /// does, an <see cref="NumX.Approximate"/> operand is a returned value beside non-float operands and
    /// <see cref="LiftApproximation"/> takes it to the SDIDI.</summary>
    private bool FloatItemLane(NumX a, NumX b) =>
        _rcv.Real || (a.Real && !a.Approximate) || (b.Real && !b.Approximate);

    /// <summary>An engine-produced binary64 approximation as the SDIDI of its shortest round-trip decimal
    /// (<c>CobolDec.FromApproximation</c>, which <see cref="DecOperandExact"/> applies to the same operand — the VALUE is
    /// unchanged); every other operand passes through.</summary>
    private static NumX LiftApproximation(NumX x) =>
        x is { Real: true, Approximate: true } ? new NumX(RuntimeApi.DecFromApproximation(x.Expr), 0, Dec: true) : x;

    /// <summary>The binary64 lane of <see cref="CombineCore"/> — the floating arm of the native dispatch whose other
    /// arm is <see cref="CombineNative"/>, and it owes the SAME size-error rules (kb/Work PB1147, PB1581; the
    /// two-arm shape). Where checking is enabled (<see cref="Checked"/>) each operation is the checked runtime twin
    /// of the scaled carrier's: a zero divisor is EC-SIZE-ZERO-DIVIDE (§2023:14.7.5 case 2, as <c>CobolNum.Divide</c>), and
    /// a result outside binary64 is EC-SIZE-OVERFLOW / -UNDERFLOW (case 5, as <c>AddChecked</c>/<c>SubChecked</c>).
    /// Unchecked, the sum, difference and product are the bare IEEE operators, exactly as the scaled lane's unchecked
    /// operators wrap; the QUOTIENT is <c>CobolFloat.Div</c>, because a zero divisor is case 2 whether or not checking
    /// is enabled — the same rule <c>CobolNum.Divide</c> and <c>CobolDec.Div</c> keep (kb/Work PB1605; the bare
    /// <c>/</c> stored +Infinity and ran on, where CONFORMANCE.md DOC-A.1-70 terminates).</summary>
    private NumX CombineReal(NumX a, string op, NumX b)
    {
        string x = Real(a), y = Real(b);
        return new NumX(RuntimeApi.FloatBinary(op, x, y, RangeChecks), 0, Real: true);
    }

    // Plain STANDARD arithmetic (2002; obsolete 2014, removed 2023 — Annex E.2 item 21) uses the standard
    // intermediate data item, which for these operands IS the standard DECIMAL form — STANDARD routes to the
    // same CobolDec engine as STANDARD-DECIMAL (DataBinder.BindDeclarations documents the bind-side rationale).
    // ⛔ The SET lives in ONE place — ArithmeticModes.IsDecimalEngine (kb/Work PB194): two other sites had written
    // it out again and both had dropped ARITHMETIC IS STANDARD from it.
    internal bool StandardDecimal => ArithmeticModes.IsDecimalEngine(ctx.CurrentOptions.Arithmetic);

    /// <summary>⛔ ARITHMETIC IS STANDARD — the 2002 mode, obsolete 2014, removed 2023 — is NOT the SDIDI's model that
    /// <see cref="StandardDecimal"/> names, though it runs the same <c>CobolDec</c> carrier (kb/Work PB5575): its intermediate is
    /// the STANDARD INTERMEDIATE DATA ITEM, "a precision of 32 decimal digits" in the range 10^-999 to 10^1000 - 10^968
    /// (§2002:8.8.1.3.1.1; §2014:8.8.1.3.1.1), every operation's result the exact result TRUNCATED to 32 digits
    /// (§2002:8.8.1.3.2, §2002:8.8.1.3.4, §2002:8.8.1.3.5), and ROUNDED to 31 digits only where §2002:8.8.1.3.1.3 says (a
    /// comparison, a function argument with no equivalent expression, a move to a resultant without ROUNDED). The decimal
    /// engine's operations run at TRUNCATION and each result is cut by <c>CobolDec.ToSidi</c> (<see cref="DecBinary"/>);
    /// <see cref="SidiRounded"/> is the 31-digit rounding.</summary>
    internal bool StandardIntermediate => ctx.CurrentOptions.Arithmetic == ArithmeticMode.Standard;

    /// <summary>The mode the decimal engine's own operations run at: the program's INTERMEDIATE ROUNDING, except under standard
    /// arithmetic, whose operation results are TRUNCATED (§2002:8.8.1.3.2) — PROHIBITED excepted, which stays PROHIBITED so an
    /// inexact result is the size error §2014:8.8.1.3.1.3.3 names.</summary>
    internal string IntermediateMode => StandardIntermediate && ctx.CurrentOptions.IntermediateRounding != CobolRounding.Prohibited
        ? $"CobolRounding.{CobolRounding.Truncation}"
        : $"CobolRounding.{ctx.CurrentOptions.IntermediateRounding}";

    /// <summary>The arithmetic an intrinsic function's decimal body evaluates its equivalent arithmetic expression in: the standard
    /// intermediate data item under ARITHMETIC IS STANDARD (§2002:8.8.1.3; the returned value "shall equal the value of the
    /// equivalent arithmetic expression", §2002:15.3.1), else the SDIDI, each operation at <see cref="IntermediateMode"/>. The 2014
    /// rounding of an INTEGER argument inside those expressions (MOD's, INTEGER-PART's) is the one
    /// <see cref="IntrinsicCarrierRules.RoundsStandardArgument"/> gives a written INTEGER argument (kb/Work PB6069).</summary>
    internal string DecArithmetic => RuntimeApi.DecArithmeticOf(IntermediateMode, StandardIntermediate,
        StandardIntermediate && IntrinsicCarrierRules.RoundsStandardArgument("INTEGER", ctx.Data.DialectLevel) ? SidiRoundingMode : null);

    /// <summary>The rounding a standard intermediate data item takes where §2002:8.8.1.3.1.3 rounds it to 31 digits — "as described
    /// for the ROUNDED phrase", so NEAREST-AWAY-FROM-ZERO — or, in 2014, the INTERMEDIATE ROUNDING mode in effect
    /// (§2014:8.8.1.3.1.3.1 to .4; the TRUNCATION one, §2014:8.8.1.3.1.3.4, rounds "as described for the ROUNDED phrase" too).</summary>
    private string SidiRoundingMode => ctx.CurrentOptions.IntermediateRounding == CobolRounding.Truncation
        ? $"CobolRounding.{CobolRounding.NearestAwayFromZero}"
        : $"CobolRounding.{ctx.CurrentOptions.IntermediateRounding}";

    /// <summary>The decimal text <paramref name="x"/> has where standard arithmetic ROUNDS a standard intermediate data item to
    /// 31 digits (§2002:8.8.1.3.1.3): <paramref name="dec"/> itself for any other mode, and for an operand that is no arithmetic
    /// result (a data item or literal of at most 31 digits is already within it).</summary>
    internal string SidiRounded(NumX x, string dec) => StandardIntermediate && x.Dec ? RuntimeApi.DecToSidiRounded(dec, SidiRoundingMode) : dec;

    /// <summary>Render an operand in SDIDI form: an already-decimal intermediate passes through; a fixed-point
    /// value within <see cref="ExactLiftDigits"/> lifts EXACTLY via <c>CobolDec.From</c>, and one that may hold more (a 16-byte binary
    /// container, an operand of unknown bound) ROUNDS via <c>CobolDec.FromParsed</c> / <c>FromUnsigned</c> under the
    /// INTERMEDIATE ROUNDING mode (§2023:8.8.1.5.2 GR1; kb/Work PB2918); a FLOAT
    /// (Real) operand converts via <c>CobolDec.FromBinary64</c> — the §2023:8.8.1.5.1 implementor-defined float→SDIDI
    /// conversion: the binary64's exact value rounded once to 34 digits under the INTERMEDIATE ROUNDING mode
    /// (§2023:8.8.1.5.2 GR1; kb/Work PB1606), except an engine-produced approximation (<see cref="NumX.Approximate"/>), which
    /// is its shortest round-trip decimal (<c>CobolDec.FromApproximation</c>).</summary>
    // ⛔ THE LIFT OF AN OPERAND THAT MAY OUTGROW THE LANE IS THE ROUNDING ONE, IN EVERY MODE (kb/Work PB2918).
    // §2023:8.8.1.5.2 GR1: "If the operand value cannot be expressed exactly in an SDIDI, the value is rounded according to
    // the rules in 11.9.11" — and a 16-byte binary container (a COMP-5 of 19 or more digits; BINARY-DOUBLE is 8 bytes and lifts exactly) owns 39 digits, so its
    // NumX.Digits bound is past the SDIDI's 34 (and an operand of unknown bound, Digits 0, may be anything). The exact
    // `CobolDec.From` put such a significand INTO the intermediate unrounded, past the 34-digit invariant every
    // CobolDec operation assumes, and the next operation took Int128.MinValue's magnitude and raised a size error for
    // `COMPUTE R = S + 1` whose value R holds. The lane is the SDIDI's under STANDARD-DECIMAL and under a NATIVE
    // statement that carries a Dec operand (CombineCore: a float literal, an integer power); both round, at the lift,
    // an operand the lane cannot carry exactly — past 34 digits under STANDARD-DECIMAL, past the native lane's 38-digit
    // exact scratch otherwise (ExactLiftDigits; CONFORMANCE.md DOC-A.1-123). The ROUND-TO-ODD consumers (the
    // exact product and quotient, DecOperandExact) keep the exact lift ON PURPOSE: they reduce the exact value ONCE,
    // and an operand pre-rounded to 34 digits would be rounded twice.
    // An UNSIGNED-WIDE operand takes the same rule through its own twin (CobolDec.FromUnsigned): its range [0, 2^128)
    // is past the Int128 the arithmetic funnel (DeU / Widen, DOC-A.1-179 (2)) admits, but this method is also the
    // lift of a RELATION's operand and of a function argument, which compare and convert the VALUE.
    // ⛔ ONE PREDICATE DECIDES, FOR EVERY CARRIER (kb/Work PB3018). The unsigned-wide arm used to rewrite the question
    // ("an unsigned-wide operand rounds") ahead of LiftRounds, which was then made to agree by a `x.U ||` of its own: two
    // statements of one rule. The carrier now picks only the TWIN that rounds (FromUnsigned / FromParsed); WHETHER the
    // lift rounds is LiftRounds' answer from the operand's digit bound, so an unsigned operand whose bound is provably
    // within ExactLiftDigits would lift exactly like a signed one. None does today, by the container's own bound: a
    // 16-byte unsigned container owns [0, 2^128), 39 digits (PicInfo.UnscaledDigitBound), and a signed one owns 39 as
    // well - which is why a 36-digit value in `PIC 9(31) COMP-5` and in `PIC S9(31) COMP-5` both round to 34 digits on
    // the native Dec lane (the pb3018 golden pins the pair), where a DISPLAY item's exact bound (at most 31) never
    // rounds. DOC-A.1-82 carries the determination.
    public string DecOperand(NumX x) =>
        !LiftRounds(x) ? SidiOperand(x, DecOperandExact(x))
        : SidiOperand(x, x.U ? RuntimeApi.DecLiftRoundedUnsigned(x.Expr, x.Scale, IntermediateMode)
        : RuntimeApi.DecLiftRounded(x.Expr, x.Scale, IntermediateMode));

    /// <summary>An operand "not already contained in a standard intermediate data item" is "converted into" one
    /// (§2002:8.8.1.3.1 r1): a fixed-point operand of more than 32 digits, or of a bound the compiler cannot prove, is cut to its 32
    /// digits. An operand already a decimal intermediate (an operation's result), a float (native arithmetic's, §2014:8.8.1.3) and
    /// one of at most 32 digits pass as they are.</summary>
    private string SidiOperand(NumX x, string dec) =>
        StandardIntermediate && !x.Dec && !x.Real && !(x.Digits >= 1 && x.Digits <= RuntimeApi.DecSidiDigits)
            ? RuntimeApi.DecToSidi(dec, IntermediateMode) : dec;

    /// <summary>Does lifting <paramref name="x"/> into the SDIDI ROUND it (§2023:8.8.1.5.2 GR1)? The ONE answer to that
    /// question: <see cref="DecOperand"/> acts on it and the intrinsic renderer asks it of a function's argument
    /// (<c>IntrinsicRenderer.ArgumentRoundsAtLift</c>, kb/Work PB2965), so a function whose equivalent arithmetic
    /// expression lifts its argument is routed to the SDIDI exactly when the lift would change the value. A Dec, a
    /// float and a wide intermediate are already SDIDI-bound (the float's conversion is §2023:8.8.1.5.1's, not a rounding
    /// of an exact value); a fixed-point operand, signed or UNSIGNED-WIDE alike, whose digit bound is past
    /// <see cref="ExactLiftDigits"/> or unknown (Digits 0, nothing provable) rounds.</summary>
    internal bool LiftRounds(NumX x) =>
        !x.Dec && !x.Real && !x.Wide && !x.Exact && !(x.Digits >= 1 && x.Digits <= ExactLiftDigits);

    /// <summary>The widest digit bound <see cref="DecOperand"/> lifts EXACTLY. Under STANDARD-DECIMAL it is the SDIDI's
    /// own 34 (§2023:8.8.1.5.2 GR1 rounds every wider operand). Under NATIVE arithmetic the Dec lane (DOC-A.1-82) carries an
    /// exact operand of up to 38 digits — <c>CobolDec.AddSigned</c>'s wide scratch, kb/Work PB1510 — and reduces it ONCE
    /// at the result, and a native relation compares such a value exactly (DOC-A.1-179 (3)); pre-rounding a 35- to
    /// 38-digit product to 34 there rounded it twice and turned `A18 * B18 + 0.0E+0 = A18 * B18` true (pb156's LANE
    /// leg). Only a bound past that scratch — a 16-byte container's 39th digit, or an unknown bound — rounds at the lift
    /// in a native statement (kb/Work PB2918).</summary>
    private int ExactLiftDigits => StandardDecimal ? SdidiDigits : NativeDecExactDigits;

    /// <summary>The native Dec lane's exact operand width: <c>CobolDec.AddSigned</c>'s 38-digit wide scratch.</summary>
    private const int NativeDecExactDigits = 38;

    /// <summary>An operand in SDIDI form with a fixed-point value lifted EXACTLY, whatever its width — the form the
    /// round-to-odd product and quotient consume (see <see cref="DecOperand"/>).</summary>
    private string DecOperandExact(NumX x) => DeU(x) switch
    {
        { Dec: true } d => d.Expr,
        { Real: true, Approximate: true } r => RuntimeApi.DecFromApproximation(r.Expr),
        { Real: true } r => RuntimeApi.DecFromBinary64(r.Expr, IntermediateMode),   // a float ITEM: its exact value, rounded once (PB1606)
        { Wide: true } w => RuntimeApi.WideToDec(w.Expr, w.Scale),   // the lowering: round-to-odd, 34 digits (kb/Work PB1900)
        { Exact: true } e => RuntimeApi.ExactImage(e.Expr),          // the same lowering of a run-time-scaled one (kb/Work PB4575)
        var v => RuntimeApi.DecFrom(v.Expr, $"{v.Scale}"),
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

    /// <summary>⛔ MULTIPLICATION ON THE EXACT CARRIER, DECIDED FROM THE OPERANDS' DIGIT BOUNDS (kb/Work PB1143).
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
    ///         (kb/Work PB1143's review finding N1: <c>E * F</c> of two 20-digit operands into <c>PIC S9(31) COMP-5</c>
    ///         stored …5370000 for …5361999). A product past the Int128 carrier at that scale is the size error
    ///         condition, never a rounding.</item>
    ///   <item><b>Both bounds known and N+M &gt; 38, NESTED in a larger expression or in a receiver-less one</b> — it is not
    ///         the final transfer, so it keeps EVERY digit: the exact 256-bit product as a <see cref="NumX.Wide"/> value
    ///         (<c>CobolWide.Mul</c>), whenever the bounds prove it fits <c>CobolWide.MaxDigits</c> (77) digits — kb/Work PB1900.
    ///         The implementor's intermediate (§2023:8.8.1.3: "Native arithmetic is an implementor-defined method of evaluating an
    ///         arithmetic expression") follows GnuCOBOL, whose <c>cob_decimal_mul</c> / <c>cob_decimal_add</c> are exact: `A * B - C * D`
    ///         over PIC 9(21) operands is exactly 1, where the 34-digit SDIDI this arm used to form rounded each 41-digit product
    ///         and the cancellation kept only the rounding error (stored 10000000). The sums, differences and negations above it
    ///         stay exact on the same form (<see cref="CombineAdditive"/>, <see cref="Negate"/>), and the value is SETTLED once, at
    ///         the public entry (<see cref="Settle"/>): into the receiver's scale and mode at the final transfer — §2023:14.7.7 GR3
    ///         NOTE 1, ROUNDED sees every digit, for a 16-byte COMP-5 receiver as for a PICTURE-limited one — else into the SDIDI.
    ///         A product whose BOUND passes 77 digits (two intrinsic values, 39 + 39) takes the run-time-scaled exact carrier
    ///         (<see cref="ExactBinary"/>, kb/Work PB4592, PB4729): <c>CobolExact.Mul</c> tries the VALUE on the 256-bit form and leaves it
    ///         only when the value does, onto the arbitrary-precision form, so the product is exact at any size and reduced to the SDIDI's
    ///         34 digits by ROUND-TO-ODD only where a consumer lowers it (a receiver of at most 32 digit positions — every PICTURE-limited
    ///         one, §2023:13.18.40.3 SR14 caps them at 31 — rounds that value, in every mode, exactly as it would round the exact product),
    ///         carrying the product's <see cref="NumX.FractionPrecision"/> as the exact lanes do.
    ///         A NESTED quotient above it is the truncated quotient at the working scale on every lane (<see cref="Divide"/>); a final
    ///         transfer's is the EXACT quotient of the exact operands reduced to the SDIDI's 34 digits by round-to-odd
    ///         (<see cref="ExactFinalQuotient"/>, kb/Work PB4599): GnuCOBOL's own divide is inexact below its working digits
    ///         (<c>shift_decimal</c> then a truncating <c>mpz_tdiv_q</c>), so the precedence does not demand more than 34 of them.</item>
    ///   <item><b>A bound unknown</b> (an intrinsic's value, a windowed view, a counter) — ⛔ IS STILL A BOUND: the
    ///         operand is an <see cref="Int128"/>, so its unscaled value has at most <see cref="PicInfo.CarrierDigitBound"/>
    ///         (39) digits, the bound a 16-byte container already carries, and the product takes the arms above with it
    ///         (kb/Work PB3538). It used to take a checked <c>Int128</c> multiply at the summed scale, which raised the
    ///         size error condition when the UNSCALED product left the carrier — so a product of three
    ///         <c>FUNCTION MEAN</c> values at scale 18 (5.36, scale 54) ended the run unit with EC-SIZE-OVERFLOW: the
    ///         scale, not the value, left the range. §2023:14.7.5 case 5 licenses a size error only for a VALUE outside
    ///         the documented range (CONFORMANCE.md DOC-A.1-123 / DOC-A.1-179), which the exact forms above raise at
    ///         their landing.</item>
    /// </list></summary>
    private NumX Multiply(NumX a, NumX b)
    {
        int digits = DigitBound(a) + DigitBound(b);
        if (a.Wide || b.Wide || digits > ReceiverContext.IntermediateDigits)
        {
            // The final transfer to ONE fixed-point resultant: exact, rounded once at ITS scale with ITS mode. A
            // receiver-less or floating-point context has no such transfer (the bound alone cannot tell the value's
            // magnitude), and a nested product is not it either.
            if (_outermost && _rcv.RoundsAtItsScale && !a.Wide && !b.Wide)
                return new NumX(RuntimeApi.DecMulAtScale(a.Expr, a.Scale, b.Expr, b.Scale, _rcv.Scale, _rcv.Rounding, CheckedLanding), _rcv.Scale);
            // ⛔ A NESTED PRODUCT KEEPS EVERY DIGIT (kb/Work PB1900): the exact wide form, whenever the operands' digit
            // bounds prove the exact product fits it. Rounding it to 34 digits here — as the SDIDI below does — left
            // `A * B - C * D` over PIC 9(21) operands only the rounding error of two nearly equal 41-digit products.
            if (digits <= RuntimeApi.WideMaxDigits)
                return new NumX(RuntimeApi.WideMul(WideOperand(a), WideOperand(b)), a.Scale + b.Scale, Digits: digits, Wide: true,
                    Precision: Carried(a, b, a.FractionPrecision + b.FractionPrecision));
            // ⛔ A BOUND PAST 77 DIGITS IS NOT A VALUE PAST 77 DIGITS (kb/Work PB4729). The bound is a property of the operands'
            // PICTUREs, and a product of two 39-digit bounds is 78 of them although the values of A * A * A * A with A = 10^19 + 1 fit
            // 77: the old arm lowered both operands to their round-to-odd images and `A*A*A*A + 1 - A*A*A*A` stored 0 for 1.
            // The run-time-scaled exact carrier tries the VALUE on the 256-bit form and leaves it only when the value does
            // (CobolExact.Mul), so there is ONE fallback point, CobolExact, for a bound that cannot prove the form.
            return ExactBinary("*", a, b);
        }
        return new NumX($"((Int128)({a.Expr}) * ({b.Expr}))", a.Scale + b.Scale, Digits: digits,
            Precision: Carried(a, b, a.FractionPrecision + b.FractionPrecision));
    }

    /// <summary>The digit bound of an exact operand's UNSCALED value: its own (<see cref="NumX.Digits"/>), or, when it has
    /// none, the <see cref="Int128"/> carrier's that holds it (kb/Work PB3538). A wide operand always carries its own.</summary>
    internal static int DigitBound(NumX x) => x.Digits > 0 ? x.Digits : PicInfo.CarrierDigitBound;

    /// <summary>The digit bound of the unscaled quotient of two exact operands truncated at <paramref name="scale"/> fraction
    /// digits: the dividend's integer digits, plus the divisor's fraction digits (|divisor| is at least one unit of its last
    /// place), plus <paramref name="scale"/>. The nested quotient's arm (<see cref="Combine"/>'s division) and DIVIDE ...
    /// REMAINDER's native subsidiary quotient (<c>ArithmeticEmitter.NativeSubsidiaryQuotient</c>) both state it.</summary>
    internal static int QuotientDigitBound(NumX dividend, NumX divisor, int scale) =>
        Math.Max(0, DigitBound(dividend) - dividend.Scale + divisor.Scale) + scale;

    /// <summary>The <see cref="NumX.Precision"/> an exact operation on <paramref name="a"/> and <paramref name="b"/> carries:
    /// <c>null</c> (its scale IS its precision) while neither operand carries guard digits, else <paramref name="value"/>, the
    /// operation's rule over the operands' <see cref="NumX.FractionPrecision"/> (kb/Work PB3538).</summary>
    private static int? Carried(NumX a, NumX b, int value) => a.Precision is null && b.Precision is null ? null : value;

    /// <summary>Division quotient (ISO §2023:8.8.1 / §2023:14.7.4). ⛔ FIVE ARMS, AND A NESTED QUOTIENT HAS ONE PRECISION
    /// WHATEVER THE EXPRESSION'S DEPTH (kb/Work PB3538; numeric design D2). Every nested arm truncates at the ONE working
    /// scale, <c>w = </c><see cref="CobolNum.NestedQuotientScale"/><c>(receiver scale, operands' precision)</c> — the
    /// receiver's scale or the fraction digits the operands carry, whichever is larger, plus
    /// <see cref="CobolNum.NestedQuotientGuardDigits"/> — the compiler applying it where it knows the precision and the
    /// runtime where only the run time knows it (an SDIDI operand of <see cref="NumX.RuntimePrecision"/>, whose precision
    /// is the places it is held at, review findings R3-1 and R4-1).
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
    ///         bound is <c>(DigitBound(a) - a.Scale + b.Scale) + w</c> (the dividend's integer digits, plus the divisor's
    ///         fraction digits, since |b| is at least one unit of its last place), which also bounds the dividend's
    ///         radix alignment, so this arm's quotient provably fits: its only size error is the zero divisor (§2023:14.7.5
    ///         case 2, checked or not, kb/Work PB1605). The truncating quotient follows GnuCOBOL (CLAUDE.md rule 1),
    ///         whose <c>cob_decimal_div</c> truncates (<c>mpz_tdiv_q</c>) and whose products and sums above it are exact,
    ///         as they are here: `2 / 7 * 7` into <c>PIC S9(9)V9(6)</c> is 1.999999.</item>
    ///   <item><b>A nested quotient whose bound passes the carrier but fits 77 digits</b> — a dividend of unknown bound
    ///         (an intrinsic's value: the carrier's 39 digits), an exact wide operand, an operand of large scale: the SAME
    ///         truncated quotient at <c>w</c> on the exact wide form (<c>CobolWide.DivTruncated</c>). The lane is a
    ///         representation, never a rule: the SDIDI's round-to-odd here made `FUNCTION INTEGER(X) / 7 * 7` 2.000000
    ///         beside `X / 7 * 7`'s 1.999999 (kb/Work PB3538 review finding R1-1).</item>
    ///   <item><b>Every other nested quotient</b> — one whose bound passes 77 digits (an intrinsic's value times a wide
    ///         item), or one with an SDIDI-carried operand (a product of two intrinsic values the bounds cannot fit in 77
    ///         digits, a float literal, a power; <see cref="CombineCore"/> routes it here): the SAME truncated quotient at
    ///         <c>w</c> on the SDIDI, held to its 34 significant digits by ROUND-TO-ODD (<c>CobolDec.DivTruncatedToOdd</c>),
    ///         so a quotient of at most 34 digits is exact and equal to the other lanes' (kb/Work PB3538 review finding
    ///         R2-1: the SDIDI's own quotients made `FUNCTION INTEGER(X) * FUNCTION INTEGER(Y) / 7 * 7` 2.000000).</item>
    ///   <item><b>Every other quotient</b> — a final transfer over an exact wide operand (or over an exact run-time-scaled
    ///         one, <see cref="CombineCore"/>), a floating-point edited resultant: the EXACT quotient of the operands' exact
    ///         values (<see cref="ExactFinalQuotient"/>, kb/Work PB4599 — never of a dividend lowered to its 34-digit image).
    ///         Into a fixed-point resultant it is rounded ONCE at the receiver's scale and mode from the true remainder and landed as
    ///         any exact value lands (<c>CobolExact.QuotientAtScale</c>, kb/Work PB4701); elsewhere it is reduced to its 34
    ///         significant digits by ROUND-TO-ODD (<c>CobolExact.DivToOdd</c>), so the one rounding at the final transfer into a
    ///         receiver of at most 32 digit positions equals rounding the exact quotient. Its size error is the one
    ///         §2023:14.7.5 case 5 licenses: the VALUE outside the documented range at its landing (CONFORMANCE.md
    ///         DOC-A.1-123 / DOC-A.1-179).</item>
    /// </list>
    /// Earlier forms of the nested arm, kept because each was a measured defect: a quotient at the receiver's scale and
    /// mode rounded before the receiver saw the operations above it (CA5); a quotient at the hint scale of a
    /// floating-point edited resultant lost every digit of `1 / 3E24` (kb/Work PB2638, PB2694); and a guard clamped
    /// against the dividend's alignment headroom (an exponent of at most 20) still compounded the scale with depth
    /// (PB3538).</summary>
    private NumX Divide(NumX a, NumX b)
    {
        // The scaled Int128 lane or the exact wide form; an SDIDI-carried operand reaches Divide only as a nested
        // quotient (CombineCore), and a float never does.
        bool exact = !a.Dec && !b.Dec;
        if (exact && !a.Wide && !b.Wide && _outermost && _rcv.RoundsAtItsScale)
            return new NumX(DivideAt(a, b, _rcv.Scale, _rcv.Rounding), _rcv.Scale);
        if (NestedQuotient)
        {
            // ⛔ AN OPERAND WHOSE PRECISION ONLY THE RUN TIME KNOWS (kb/Work PB3538 review finding R3-1): a NUMVAL value, a
            // power or a function's result — or an operation over one — has the fraction digits its value is HELD at
            // (CobolDec.FractionDigits: a NUMVAL value's written places, review finding R4-1), never the placeholder 0 of a
            // Dec's scale. Given 0, `IF 1.0E-15 / 2 > 0` (before the literal carried its own) and
            // `IF FUNCTION NUMVAL ("0.000000000000001") / 2 > 0` truncated the quotient at 14 places and were NOT
            // GREATER. The same rule, CobolNum.NestedQuotientScale, then runs at run time over the carried precision, and
            // the quotient carries that precision, not its working scale, to the operations above it.
            if (a.RuntimePrecision || b.RuntimePrecision)
            {
                string pair = RuntimeApi.DecWithPrecisionDivTruncatedToOdd(WithPrecisionOperand(a, DecQuotientOperand(a)),
                    WithPrecisionOperand(b, DecQuotientOperand(b)), _rcv.Scale);
                return new NumX(RuntimeApi.DecWithPrecisionValue(pair), 0, Dec: true, WithPrecision: pair);
            }
            int precision = Math.Max(a.FractionPrecision, b.FractionPrecision);
            int w = RuntimeApi.NumNestedQuotientScale(_rcv.Scale, precision);
            if (exact)
            {
                int digits = QuotientDigitBound(a, b, w);
                if (!a.Wide && !b.Wide && digits <= ReceiverContext.IntermediateDigits)
                    return new NumX(DivideAt(a, b, w, CobolRounding.Truncation), w, Digits: digits, Precision: precision);
                // ⛔ THE SAME VALUE ON THE WIDE FORM (kb/Work PB3538 review finding R1-1): a bound past the Int128 lane — a
                // dividend of unknown bound (an intrinsic's value: the carrier's 39 digits), a wide product — changes the
                // REPRESENTATION, never the rule. The SDIDI's round-to-odd here made `FUNCTION INTEGER(X) / 7 * 7` 2.000000
                // where `X / 7 * 7` is 1.999999. A divisor scaled up to the dividend's scale must fit the form as well.
                int divisorDigits = DigitBound(b) + Math.Max(0, a.Scale - b.Scale - w);
                if (digits <= RuntimeApi.WideMaxDigits && divisorDigits <= RuntimeApi.WideMaxDigits)
                    return new NumX(RuntimeApi.WideDivTruncated(WideOperand(a), a.Scale, WideOperand(b), b.Scale, w), w,
                        Digits: digits, Wide: true, Precision: precision);
            }
            // ⛔ A BOUND PAST 77 DIGITS IS NOT A VALUE PAST 77 DIGITS (kb/Work PB4729): exact operands whose digit bound passes the wide
            // form take the run-time-scaled exact carrier, which tries the VALUE on the form and leaves it only when the value does
            // (CobolExact.DivTruncated): the same truncated quotient at w, exact at any size the third form holds.
            if (exact) return ExactQuotient(a, b);
            // ⛔ AND THE SAME VALUE ON THE SDIDI (kb/Work PB3538 review finding R2-1): beside an
            // SDIDI-carried operand, the quotient is still the one truncated at w, held to 34 digits by round-to-odd —
            // never the SDIDI's own quotient of the exact value, whose 34th digit the product above it rounded back up:
            // `FUNCTION INTEGER(X) * Y20 / 7 * 7` stored 2.000000 where `X * Y20 / 7 * 7` stores 1.999999.
            return new NumX(RuntimeApi.DecDivTruncatedToOdd(DecQuotientOperand(a), DecQuotientOperand(b), w), 0, Dec: true,
                Precision: precision);
        }
        return ExactFinalQuotient(a, b, CobolRounding.Truncation);
    }

    /// <summary>⛔ A FINAL-TRANSFER NATIVE QUOTIENT OF EXACT OPERANDS (kb/Work PB4599; DOC-A.1-123): the exact quotient of the two
    /// operands' EXACT values (<see cref="ExactOperand"/>: a wide product with every digit, never its 34-digit image) reduced to
    /// the SDIDI's 34 digits ONCE by ROUND-TO-ODD (<c>CobolExact.DivToOdd</c>), so the receiver's one rounding equals rounding the
    /// exact quotient. Lowering the dividend first made `COMPUTE R = A * A * A / (A * A)` of A = 999999999999999 store
    /// 999999999999998, where GnuCOBOL's <c>cob_decimal_div</c> shifts the EXACT dividend and its truncating <c>mpz_tdiv_q</c>
    /// answers 999999999999999 (CLAUDE.md rule 1 for §2023:8.8.1.3's latitude). Operands past 77 digits are divided exactly too: the
    /// third form of <c>CobolExact</c> holds them (kb/Work PB4592, DOC-A.1-123's determination of 2026-11-04).
    /// <para><paramref name="intermediate"/> is the INTERMEDIATE ROUNDING mode of the statements that carry an SDIDI operand beside the
    /// exact one (<see cref="CombineCore"/>): PROHIBITED screens their quotient as every SDIDI intermediate is (ISO §2023:11.9.11.2 GR3d, the
    /// lane determination of DOC-A.1-82 — before PB4599 that arm was <see cref="DecBinary"/>, which screened it), and the plain quotient
    /// of <see cref="Divide"/> passes TRUNCATION: it has no SDIDI intermediate.</para></summary>
    private NumX ExactFinalQuotient(NumX a, NumX b, CobolRounding intermediate)
    {
        // ⛔ THE FINAL TRANSFER INTO A FIXED-POINT RESULTANT LANDS FROM THE EXACT QUOTIENT (kb/Work PB4701): rounded once at the
        // resultant's scale in its mode from the true remainder and landed as any exact value lands (CobolExact.QuotientAtScale). The
        // 34-digit round-to-odd image below equals that for every quotient the receiver can hold, but a quotient it cannot (a size
        // error, no phrase, checking off) kept the image's low-order digits (REMD stored 000003000100000000 for 000003000000000000,
        // GnuCOBOL's cob_decimal_div then cob_decimal_get_field). A statement that carries an SDIDI intermediate under
        // INTERMEDIATE ROUNDING IS PROHIBITED screens the 34-digit quotient (below), so it keeps that lane.
        if (_outermost && _rcv.RoundsAtItsScale && intermediate != CobolRounding.Prohibited)
            return new NumX(RuntimeApi.ExactQuotientAtScale(ExactOperand(a), ExactOperand(b), _rcv.Scale, _rcv.Rounding, CheckedLanding), _rcv.Scale);
        return new(RuntimeApi.ExactDivToOdd(ExactOperand(a), ExactOperand(b), RuntimeApi.RoundingText(intermediate), FinalTransferSignificandDigits), 0, Dec: true);
    }

    /// <summary>The significand digits of a FLOATING-POINT EDITED receiver (§2023:13.18.40.3 SR15) when the quotient being rendered is
    /// its final transfer, else 0: the width the 34-digit round-to-odd quotient must widen to for the receiver's one rounding to equal
    /// rounding the exact quotient (<c>CobolDec.DivFinal</c>, <c>CobolExact.DivToOdd</c>, kb/Work PB4975). A nested quotient is read by the
    /// next SDIDI operation, which holds 34 digits, and never widens.</summary>
    private int FinalTransferSignificandDigits => _outermost ? _rcv.FloatSignificandDigits : 0;

    /// <summary>⛔ THE SUBSIDIARY QUOTIENT OF A NATIVE <c>DIVIDE ... REMAINDER</c> OVER EXACT OPERANDS (ISO §2023:14.9.12.4 GR6c), kb/Work
    /// PB4640): the quotient of the two operands' EXACT values truncated at identifier-3's <paramref name="scale"/> with every integer
    /// digit (<c>CobolExact.SubsidiaryQuotient</c>), an exact value (<see cref="NumX.Exact"/>) that the back-multiply and the
    /// subtraction of GR7 keep exact. It is NOT the final transfer's quotient (<see cref="ExactFinalQuotient"/>) truncated: that
    /// quotient is held to the SDIDI's 34 digits, and a quotient of 42 digits lost its low-order eight.</summary>
    internal NumX ExactSubsidiaryQuotient(NumX dividend, NumX divisor, int scale) =>
        new(RuntimeApi.ExactSubsidiaryQuotient(ExactOperand(dividend), ExactOperand(divisor), scale), 0, Exact: true, Precision: scale);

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
    /// before the quotient left <see cref="DecBinary"/> (<see cref="DecOperand"/>, kb/Work PB2966).</summary>
    private string DecQuotientOperand(NumX x) => x.U ? DecOperand(x) : DecOperandExact(x);

    /// <summary>The scaled kernel's quotient of <paramref name="a"/> by <paramref name="b"/> at <paramref name="scale"/> in
    /// <paramref name="mode"/> (<see cref="RuntimeApi.NumDivide"/>): it raises a zero divisor (ISO §2023:14.7.5 case 2, checked or
    /// not, kb/Work PB1605) and a PROHIBITED-inexact quotient (§2023:14.7.4.3 GR7, checked or not, kb/Work PB3990).</summary>
    private static string DivideAt(NumX a, NumX b, int scale, CobolRounding mode) =>
        RuntimeApi.NumDivide(a.Expr, $"{a.Scale}", b.Expr, $"{b.Scale}", $"{scale}", mode);

    private NumX CombineAdditive(NumX a, string op, NumX b)
    {
        int s = Math.Max(a.Scale, b.Scale);
        int? precision = Carried(a, b, Math.Max(a.FractionPrecision, b.FractionPrecision));
        // The result's digit bound (NumX.Digits): both operands aligned to s, plus one carry digit — known only when
        // both bounds are, and "unknown" (0) once it passes the carrier's own 38.
        int digits = a.Digits > 0 && b.Digits > 0
            ? Math.Max(a.Digits + (s - a.Scale), b.Digits + (s - b.Scale)) + 1 : 0;
        // ⛔ A SUM OR DIFFERENCE WITH AN EXACT WIDE OPERAND STAYS EXACT (kb/Work PB1900) while its digit bound fits the
        // wide form — the cancellation of two nested products is the case the form exists for. An operand of unknown bound
        // (an intrinsic's value) is bounded by its Int128 carrier (DigitBound), exactly as in Multiply and Divide: taking
        // the SDIDI for it made `FUNCTION INTEGER (BIG) - BIG / T * T` keep a round-to-odd tail that `BIG - BIG / T * T`
        // does not (kb/Work PB3538 review finding R1-1's sweep). A bound past the form lowers both operands to the SDIDI,
        // whose round-to-odd addition keeps the inexact marker.
        if (a.Wide || b.Wide)
        {
            int wideDigits = Math.Max(DigitBound(a) + (s - a.Scale), DigitBound(b) + (s - b.Scale)) + 1;
            return wideDigits <= RuntimeApi.WideMaxDigits
                ? new NumX(RuntimeApi.WideAdditive(WideAligned(a, s), op == "-", WideAligned(b, s)), s, Digits: wideDigits, Wide: true,
                    Precision: precision)
                : ExactBinary(op, a, b);   // a BOUND past the form is not a VALUE past it: CobolExact tries the value (kb/Work PB4729)
        }
        // ⛔ A SUM OR DIFFERENCE WHOSE KNOWN BOUND PASSES THE CARRIER IS EXACT TOO (kb/Work PB4729, review R1-7). Both bounds are known and
        // their alignment to the common scale leaves the 38 digits of the Int128 lane (D PIC 9(19) beside F PIC 9V9(30): 49 digits),
        // so the bare operator would ALIGN a value past the lane and end the run unit with EC-SIZE-OVERFLOW (CobolNum.Rescale) for a
        // sum the declared pictures hold and GnuCOBOL's cob_decimal_add (exact, CLAUDE.md rule 1 for §2023:8.8.1.3) gives: COMPUTE R = D + F
        // of 1000000000000000001 and 1.01 is 1000000000000000002. The run-time-scaled exact carrier tries the VALUE on the 256-bit form
        // and leaves it only when the value does (CobolExact.Add), the carrier every sibling arm above hands such a pair.
        // ONLY WHEN THE ALIGNMENT, NOT THE OPERANDS, LEAVES THE LANE (kb/Work PB4752): the operands' own bounds (DigitBound: an operand
        // with no bound of its own, an intrinsic's value, is bounded by its 16-byte carrier's 39 digits) plus the scale gap each is SHIFTED
        // by pass the 38 digits. That is a property of the shift, so an operand of unknown bound or a 16-byte container beside a fraction
        // takes the exact additive as a known-bound one does (COMPUTE R = FUNCTION INTEGER (D) + F of 1000000000000000001 and 1.01). A sum
        // with NO shift whose operand is itself a container leaves the lane at its top, and that size error is the documented one
        // (DOC-A.1-179 (1), golden pb91_native_overflow_outside_arithmetic: HIGHEST-ALGEBRAIC + 1).
        bool shifted = a.Scale != s || b.Scale != s;
        int alignedBound = Math.Max(DigitBound(a) + (s - a.Scale), DigitBound(b) + (s - b.Scale));
        bool alignmentLeavesLane = shifted && alignedBound > ReceiverContext.IntermediateDigits;
        bool knownSumLeavesLane = digits > ReceiverContext.IntermediateDigits && a.Digits <= ReceiverContext.IntermediateDigits
            && b.Digits <= ReceiverContext.IntermediateDigits;
        if ((alignmentLeavesLane || knownSumLeavesLane) && !_rcv.Real)
            return ExactBinary(op, a, b);
        if (digits > ReceiverContext.IntermediateDigits) digits = 0;
        // Under an ON SIZE ERROR phrase the sum/difference is overflow-checked at the Int128 ENGINE boundary
        // (AddChecked/SubChecked → OverflowException → the size error condition, §2023:14.7.5 case 5). Reachable: HIGHEST-ALGEBRAIC of PIC S9(19) COMP-5 is Int128.MaxValue itself
        // (kb/Work R10), where an unchecked `+ 1` wraps to the container's far end and stores with no error.
        // Without the phrase it stays the bare unchecked operator, like every other engine op.
        if (RangeChecksOf(SizeChecks.Overflow) is { } taken)
            return new NumX(RuntimeApi.NumAddOrSubChecked(op, Align(a, s), Align(b, s), taken), s, Digits: digits,
                Precision: precision);
        return new NumX($"((Int128)({Align(a, s)}) {op} ({Align(b, s)}))", s, Digits: digits, Precision: precision);
    }

    /// <summary>A NATIVE carrier's value decoded from its item's STORAGE image — the ONE crossing decode, a COPY of
    /// the content and never an arithmetic read, so a binary32 item takes the binary32 lane (kb/Work PB961). Every
    /// boundary that meets a native side and an image-carried side of the same numeric description asks it: the
    /// INVOKE copy-out and RETURNING into native storage (kb/Work PB970), the universal (object) crossing's box over
    /// an image-carried side, the numeric-image place's write arm (kb/Work PB187) and an overlapping MOVE's in-place
    /// store into a native receiver (MoveEmitter.EmitInPlaceStore, kb/Work PB1910). It is the inverse of
    /// <see cref="ImageOfCarrier"/>; the fixed-point half is <c>CobolNum.StoreImage</c>, the write half of
    /// <c>FormatImage</c>.</summary>
    internal static string CarrierOfImage(string image, DataItem item) =>
        item.Pic!.IsFloat
            ? $"({item.Pic.ClrType}){RuntimeApi.NumParseImageFloat(image, item.ProfileName, binary32Carrier: item.Pic.IsSingle)}"
            : RuntimeApi.NumStoreImage(image, item.ProfileName, $"default({item.Pic.ClrType})");

    /// <summary>The item's STORAGE image encoded from a native carrier value — the inverse of
    /// <see cref="CarrierOfImage"/> (the float lane on its own encoder, keyed on the ITEM's width, kb/Work PB961).</summary>
    internal static string ImageOfCarrier(string value, DataItem item) =>
        item.Pic!.IsFloat
            ? RuntimeApi.NumFormatImageFloat(value, item.ProfileName, item.Pic.IsSingle)
            : RuntimeApi.NumFormatImage(value, item.ProfileName);

    /// <summary>⛔ A FLOAT ITEM'S CONTENT ON ITS OWN CARRIER — <c>float</c> for binary32, <c>double</c> for
    /// binary64 — for a COPY of that content, never for arithmetic (kb/Work PB961). The arithmetic read
    /// (<see cref="FieldNumCore"/>'s float arms) widens to binary64 because D16 evaluates there, and an ISO/IEC
    /// 60559 widening QUIETS a signaling NaN; a transfer §2023:14.9.25.4 GR6c makes "without change" must not take
    /// it. A windowed (image-stored) item decodes through the one windowed reader, <see cref="WindowedNum"/>, as a
    /// <see cref="WindowedRead.Content"/> read (the binary32 carrier lane, <c>CobolNum.ParseImageSingle</c>; kb/Work PB6287). The
    /// §2023:14.6.13.2 GR3 read check is decided by the ONE reader of that rule's exemption list,
    /// <see cref="SendingRefRules.FloatChecked"/>, exactly as on the arithmetic read.</summary>
    internal static string FloatCarrierRead(Place p, SendingRef sending) => p.Item.StoreAsImage
        ? WindowedNum(PlaceRenderer.Read(p), p.Item, p.Item.Pic!, sending, WindowedRead.Content).Expr
        : sending.FloatChecked(p.Item.Pic!) ? RuntimeApi.FloatSending(PlaceRenderer.Read(p)) : PlaceRenderer.Read(p);

    /// <summary>Rescale a value's unscaled long up to <paramref name="toScale"/> (widening only here → exact).
    /// <para>⛔ TOTAL OVER THE CARRIER KINDS, and it has to be: a <c>Real</c> (binary64) operand reaches the
    /// receiver-less sites — a subscript, a SET amount, a PERFORM VARYING FROM/BY, a report VARYING, a RETRY
    /// count — and without this arm the double expression was handed straight to a caller expecting a scaled
    /// integral, so legal source produced uncompilable C# (the PB2 shape). It was already reachable through a
    /// COMP-2 operand; PB13 widened it by keeping a receiver-less FLOAT-FAMILY result in binary64 too, so the
    /// arm is landed at the ONE choke point rather than at each of the forty-odd call sites
    /// (feedback_change_the_dispatch_not_the_callers). A float lands through the same
    /// <c>CobolFloat.ToScaledIntermediate</c> — the INTERMEDIATE landing (kb/Work PB2967, PB3019: a STORE takes the checked
    /// one, which raises past the carrier too) lands AT the requested scale and RAISES EC-SIZE-OVERFLOW (§2023:14.7.5 5)) for a
    /// magnitude the carrier cannot hold, as the Dec arm below does: no sentinel for a later range test, comparison or
    /// selection to mistake for a value. TRUNCATION matches this helper's existing contract (alignment
    /// is not a ROUNDED transfer; §2023:14.7.7 GR3 NOTE 1 gives ROUNDED only to the final transfer).</para></summary>
    /// <para>⛔ AND THE <c>Dec</c> ARM IS THE ONE IT WAS MISSING (fix-queue PB32/PB14). The paragraph above
    /// declares this helper TOTAL over the carrier kinds; <see cref="NumX"/> has THREE — exact scaled
    /// <see cref="Int128"/>, the <c>CobolDec</c> SDIDI, and binary64 — and only two were written down. Under
    /// <c>ARITHMETIC IS STANDARD-DECIMAL</c> every arithmetic expression becomes a <c>Dec</c> carrier
    /// (<see cref="CombineCore"/>, <see cref="Power"/>), so a §2023:15.3 type-10 arithmetic-expression argument — legal
    /// at 2014 and 2023 — reached <c>MaxScaled(params Int128[])</c> as a raw <c>CobolDec</c>, which has no
    /// conversion operator, and the user saw a raw Roslyn error on conforming COBOL:
    /// <c>COMPUTE R = FUNCTION MAX(A + B, B)</c> ⇒ <c>error CS1503: cannot convert from
    /// 'WiseOwl.Cobol.Runtime.CobolDec' to 'System.Int128'</c>. That is the PB2 shape on the Dec axis, and it is why
    /// this arm is placed BEFORE the <c>toScale == x.Scale</c> test rather than after: a <c>Dec</c> operand
    /// carries <c>Scale 0</c> by convention, so a scale-0 alignment would otherwise pass the <c>CobolDec</c>
    /// expression through untouched and reproduce the same failure.
    /// <para>⚠ THE LANDING IS EXACT ONLY TO <paramref name="toScale"/>. An SDIDI carries its exponent at RUN
    /// time, so there is no compile-time scale to preserve and the value lands at the argument list's common
    /// scale; a quotient with more fraction digits than that is truncated before the function sees it. That is a
    /// strictly smaller wrong than "does not compile" and it is not the end state — the §2023:15.4.1 r1 answer is a
    /// Dec-carrier body, ledgered as PB38.</para></para></summary>
    /// <param name="mode">The rounding of the narrowing. TRUNCATION is this helper's contract and every
    /// value-semantics caller takes it (alignment is not a ROUNDED transfer; §2023:14.7.7 GR3 NOTE 1 gives ROUNDED only to
    /// the final transfer). The ONE caller that passes otherwise is the report SUM accumulation, where the
    /// alignment IS the final transfer: §2023:13.18.54.4 GR3 adds each addend into the counter "consistent with the
    /// general rules of the ADD statement … or, in the case of an arithmetic expression, the COMPUTE statement",
    /// and GR4 gives that computation the clause's ROUNDED phrase (kb/Work PB852).</param>
    public static string Align(NumX x, int toScale, CobolRounding mode = CobolRounding.Truncation) =>
        // CHECKED: an intermediate consumer has no capacity check downstream, so a value past the carrier RAISES here —
        // never the low-order digits a STORE may take (kb/Work PB77) and never a saturated sentinel a comparison or a
        // selection would take for a value (kb/Work PB3019); the Dec arm below raises the same condition.
        x.Real ? RuntimeApi.FloatToScaledIntermediate(x.Expr, x.Approximate, $"{toScale}", mode)
        // A Dec that the Int128 carrier cannot hold at this scale is a SIZE ERROR condition (EC-SIZE-OVERFLOW —
        // §2023:14.7.5 case 5, A.1 item 179 "checked"; kb/Work PB69), never the low-order-digits landing a STORE may
        // use: an intermediate consumer has no capacity check downstream to catch a truncated value.
        : x.Dec ? RuntimeApi.DecToUnscaledIntermediate(x.Expr, $"{toScale}", mode)
        // Unsigned-wide (kb/Work R10): the receiver-less integral sites this helper feeds (a subscript, a SET
        // amount, PERFORM VARYING, RETRY, exit status) are Int128-lane consumers — the Widen funnel applies
        // (loud beyond the intermediate; a 39-digit subscript is not a computable position).
        : x.U ? Align(DeU(x), toScale, mode)
        : toScale == x.Scale ? x.Expr
        // ⛔ ESCAPE-CHECKED (fix-queue PB65): Align's consumers are VALUE-semantics sites — intrinsic argument
        // alignment, comparisons, subscript/status intake — where a silent Int128 wrap on widening handed MIN a
        // negative result over two positive arguments. RescaleEscape raises the size-error condition at the D1
        // escape boundary instead; the arithmetic store path keeps its documented wrap (item 179) and does not
        // come through here.
        : RuntimeApi.NumRescaleEscape(x.Expr, $"{x.Scale}", $"{toScale}", mode);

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
    /// here rather than becoming the low-order digits a STORE may take (kb/Work PB77/PB69/PB65/PB3019).</para>
    /// <para>NOTE — ALLOCATE's NATIVE-FLOAT lane does NOT come through here, and that is not an oversight:
    /// <c>CobolPtr.AllocateReal</c> (and its SDIDI twin <c>AllocateDec</c>, kb/Work PB5619) fuses GR1's ceiling with GR2's ≤ 0 ⇒ NULL and with the
    /// storage-not-available outcomes that only the ALLOCATE statement defines, so a NaN or an over-wide request
    /// answers "not available" instead of raising (kb/Work PB151). Routing it through a checked emitter-side
    /// landing would trade that defined outcome for a size-error condition. The ROUNDING RULE is still written
    /// once — here — and AllocateReal's ceiling is that rule realised inside the statement's own outcome
    /// machinery; the drift test knows about the exemption by name.</para></summary>
    public static string AlignRoundedUp(NumX x) =>
        x.Real ? RuntimeApi.FloatToScaledIntermediate(x.Expr, x.Approximate, "0", CobolRounding.TowardGreater)
        : x.Dec ? RuntimeApi.DecToUnscaledIntermediate(x.Expr, "0", CobolRounding.TowardGreater)
        : x.U ? AlignRoundedUp(DeU(x))
        : x.Scale == 0 ? x.Expr
        : RuntimeApi.NumRescaleEscape(x.Expr, $"{x.Scale}", "0", CobolRounding.TowardGreater);

    /// <summary>Render a STOP RUN / GOBACK termination-status phrase to a C# <c>long</c> exit-status expression
    /// (ISO §2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10): the status VALUE truncated to an integer at scale 0 when present
    /// (SR3 — an integer is passed to the OS), else the implementor error/normal indication ERROR ⇒ 1 / NORMAL ⇒ 0
    /// (§2023:14.9.42.4 GR2/GR3; docs/CONFORMANCE.md DOC-A.1-193). The value renders receiver-less (scale 0) exactly as a
    /// boolean-shift count or an intrinsic integer argument does.
    /// <para>⛔ THE VALUE IS AN OPERAND, NOT AN EXPRESSION (kb/Work PB169) — §2023:14.9.42.2 writes the slot
    /// <c>{identifier-1 | literal-1}</c>. The NUMERIC arm is byte-identical to the former
    /// <c>Render(BoundExpr)</c> text by construction: <c>Visit(BoundNumericLiteral)</c> and
    /// <c>Visit(BoundNumLiteral)</c> both reduce to <c>EmitText.UnscaledLit</c> for an integer literal (SR3
    /// admits no other), and <c>Visit(BoundFieldOperand)</c> and <c>Visit(BoundNumRef)</c> are the same
    /// <c>FieldNum(Place)</c> call.</para></summary>
    public string ExitStatus(TerminationStatus st) =>
        st.Value is { } v ? RuntimeApi.HostInt64(Align(StatusNum(v), 0)) : st.Error ? "1L" : "0L";

    /// <summary>The GR5 numeric interpretation of a status operand. A NUMERIC operand (an integer literal-1, a
    /// numeric identifier-1) renders through the ordinary numeric channel; a NON-NUMERIC literal-1 of ANY form
    /// is interpreted through its CHARACTERS — docs/CONFORMANCE.md item 192's published determination, "its
    /// digit characters decode as an unsigned integer, a non-digit position contributing no digit"
    /// (<c>CobolNum.FromAlphanumeric</c>), the same decode <see cref="FieldNumCore"/> gives an alphanumeric or
    /// national identifier-1.
    /// <para>⛔ ONE ARM FOR EVERY NON-NUMERIC LITERAL SHAPE, THROUGH THE ONE CHARACTER-IMAGE READER (kb/Work
    /// PB216). The first cut read only <see cref="AsNum"/>, whose figurative / ALL-literal / boolean arms are
    /// LOUD — correctly so, because they answer the §2023:8.8.1.1 ARITHMETIC question, and the status slot is not an
    /// arithmetic position. The consequence was that <c>STOP RUN WITH ERROR STATUS SPACE</c>,
    /// <c>… STATUS ALL "5"</c>, <c>… STATUS B"01"</c> and <c>… STATUS B"1" &amp; B"0"</c> — all conforming
    /// (§2023:8.3.3.6.3 SR1 admits a figurative wherever 'literal' appears, and §2023:14.9.42.3 SR3's conditional "if
    /// literal-1 is numeric" is the proof the slot is not restricted to a numeric literal) — compiled clean and
    /// died with <c>NotImplementedCobolFeatureException</c>. <see cref="OperandText.AsString"/> is THE ONE
    /// operand→character-image reader and already carries §2023:8.3.3.6.4 GR3 b (a non-ALL figurative is ONE
    /// character — GR3's NOTE 2 names the STOP statement by name) and GR3 c (an <c>ALL literal-1</c> is
    /// literal-1 once), PCS-aware for HIGH-/LOW-VALUE. Routing the whole literal family through it is what makes
    /// the NEXT literal form automatic; <c>NumericRendererStatusOperandTests</c> holds that true.</para></summary>
    private NumX StatusNum(BoundOperand v) =>
        v is BoundStringLiteral or BoundFigurative or BoundAllLiteral
            // sending: false — the STOP status slot is not a MOVE into a numeric receiver; its numeric
            // interpretation is CONFORMANCE.md item 192's own determination, and §2023:14.9.25.4 GR6d 1's
            // condition has no scope over it.
            ? new NumX(RuntimeApi.NumFromAlphanumeric(OperandText.AsString(v, this), sending: false), 0)
            : AsNum(v, ReceiverContext.None);

    /// <summary>Exponentiation (ISO §2023:8.8.1.2). ⛔ TWO ARMS, DECIDED BY THE OPERANDS' CARRIERS: an INTEGER EXPONENT over an
    /// integer, scaled or SDIDI base (<c>CobolExact.Pow</c>: the exact wide lane, then the arbitrary-precision form, kb/Work PB2617,
    /// PB4569, PB4587) is EXACT — binary64 is never the method for a power that has an exact decimal value — and the rest
    /// is the arm below. A native-arithmetic exponentiation whose result has no exact
    /// representation is an IMPLEMENTOR-DEFINED approximation, computed in double and quantized through the ONE
    /// <c>CobolIntrinsics.FromDouble</c> at the landing <see cref="ReceiverContext.FloatLanding"/> chooses — the
    /// resultant identifier's scale + the statement's ROUNDED mode when the power IS the transfer into a fixed-point
    /// resultant, and NO quantization at all (the binary64 stays, as a <c>COMP-2</c> item's content does) when it is a
    /// nested intermediate, a float receiver or a receiver-less render (kb/Work PB647: this arm carried the float
    /// family's hard-coded NEAREST-AWAY-FROM-ZERO and its defect with it, so <c>COMPUTE A = 3 ** 0.5</c> rounded where
    /// a no-phrase store must truncate; kb/Work PB653 removed the nested arm's working scale). The previous
    /// scale-0 <c>(long)</c> truncation lost every fractional power result and turned the double artifact in
    /// <c>SQRT(10) ** 2</c> = 9.999999988 into 9 (IF136A F-SQRT-25).</summary>
    private NumX Power(NumX b, NumX e, Int128? literalExponent, bool negativeBaseRealRoots)
    {
        NumX exactBase = b, exactExponent = e;   // before the lowering below drops an exact operand's float-item mark (PB4923)
        // An exact exponent (NumX.Wide, NumX.Exact) has no power form: it enters on the SDIDI (kb/Work PB1900).
        e = LowerWide(e);
        // ⛔ AN EXACT BASE RAISED TO AN INTEGER EXPONENT KEEPS EVERY DIGIT (kb/Work PB4575 review finding R1-1): the power of an
        // exact wide intermediate, or of a run-time-scaled exact value, is formed on its own exact form by the PB2617 arm below. It
        // used to enter on the SDIDI as its 34-digit round-to-odd image, which was harmless only while the operation around the
        // power lowered its other operand to the same image: once a wide value beside an SDIDI operand kept every digit (CombineCore's
        // exact arm, the exact relation), `(P) ** 1 - P` of a 39-digit P stored the image's residue (99001 for 0) and
        // `IF P ** 1 = P` was false. Any other base or exponent (a binary64, a non-integer exponent, a standard mode) is lowered.
        if (StandardDecimal || !(b.Wide || b.Exact) || !IsIntegerByValue(DeU(e))) b = LowerWide(b);
        // STANDARD / STANDARD-DECIMAL: exponentiation follows §2023:8.8.1.5.4 — an integer exponent evaluates by
        // repeated SDIDI multiplication (r2a–r2d exactly; r2e's implementor-defined form for larger integers,
        // every step per §2023:8.8.1.5.3), r3's reciprocal for a negative exponent, and the EC-SIZE-EXPONENTIATION
        // legs of §2023:8.8.1.2 GR6 / §2023:8.8.1.5.4 GR4; a float operand converts in per §2023:8.8.1.5.1 (DecOperand). The ONE
        // runtime implementation is CobolDec.Pow. An UNSIGNED-WIDE operand is lifted by DecOperand's rounding twin and
        // does not take the Widen funnel below (kb/Work PB2966, as CombineCore's SDIDI lane).
        if (StandardDecimal)
        {
            string power = RuntimeApi.DecPow(DecOperand(b), DecOperand(e), IntermediateMode, StandardIntermediate);
            // §2002:8.8.1.3.6: standard arithmetic's exponentiation result is a standard intermediate data item, too.
            return new NumX(StandardIntermediate ? RuntimeApi.DecToSidi(power, IntermediateMode) : power, 0, Dec: true);
        }
        // NATIVE: exponentiation is arithmetic — the unsigned-wide Widen funnel applies (kb/Work R10).
        b = DeU(b);
        e = DeU(e);
        // ⛔ AN INTEGER EXPONENT OVER A FIXED-POINT OR EXACT BASE IS EXACT, AND THE RECEIVER PLAYS NO ROLE AT ALL (kb/Work PB18,
        // PB32, PB65, PB69, PB2617, PB4575, PB4569). §2023:8.8.1.3 leaves native evaluation to the implementor and the precedence follows
        // GnuCOBOL (CLAUDE.md rule 1), whose cob_decimal_pow raises a decimal to an integer exponent by an exact mpz_pow_ui with
        // scale × n; binary64 is the approximation of a NON-integer exponent only. The test is the exponent's CARRIER, an integer BY
        // VALUE (NumericLanes.IsIntegerByValue: the Int128 lane at scale 0 or below, so a P-scaled exponent item is one, kb/Work PB5891
        // review R2-2), and the arm is NumericLanes.Power's answer (review R2-1), the one the type 6 classifier reads. This arm used to leave the INTEGER base to a binary64 fallback past the Int128
        // carrier (the owner's decision of 2026-08-03, NUMERIC_DESIGN D19 (a)), so `2 ** 130` kept 16 digits where `B65 * B65` kept
        // all 40 for the same value, and MOD, REM, INTEGER, SUM, a relation and a cancelling subtraction inherited the wrong operand
        // silently; the owner superseded it on 2026-11-04 ("Yes, exact"): ONE exact power for every base shape, so a function's value
        // never depends on the SHAPE of its receiver or operand (§2023:15.4; PB32's `A ** 2` under DISPLAY and under COMPUTE).
        //   · A literal exponent n ≥ 1 has the compile-time result scale (base scale × n) and digit bound (base digits × n), so while
        //     that bound fits the exact wide lane the power IS a NumX.Wide (settled once at the public entry, like a nested
        //     product): `A ** 2` is `A * A` by construction, rounded once at the receiver. An INTEGER base is scale 0 for ANY
        //     exponent, so its result scale is known without the exponent's value.
        //   · Every other integer exponent (a data item, a negative or zero literal, a bound past the wide lane though the VALUE may
        //     fit, as `2 ** 130`) cannot land at a compile-time scale: §2023:8.8.1.2's reciprocal for a negative exponent is not an
        //     integer (`2 ** -2` at scale 0 would be 0, not 0.25) and a data item's sign is a run-time fact. The carrier that owns
        //     its scale AT RUN TIME takes it. An integer or exact base is CobolExact.Pow (exact on the wide form while the VALUE
        //     fits 77 digits; past it the arbitrary-precision form, kb/Work PB4587), and so is a scaled / SDIDI base: the same
        //     exact power at run time, reduced once to 34 digits by round-to-odd where lowered, the §2023:8.8.1.5.4 GR3 reciprocal for a
        //     negative exponent and the §2023:8.8.1.2 rule-6 screen, written once.
        // The power's precision (the base's times a non-negative exponent, a reciprocal's own places) is carried by the value.
        if (NumericLanes.Power(LaneOf(b), LaneOf(e), IsIntegerByValue(e), literalOne: false, decimalEngine: false)
            is NumericLane.Exact or NumericLane.Scaled)
        {
            // A P-scaled exponent enters at scale 0: its value, its unscaled digits times the power of ten (an exact widening).
            e = new NumX(Align(e, 0), 0);
            if (literalExponent is { } n && n >= 1 && b.Digits > 0 && !b.Dec && !b.Exact
                && (long)b.Digits * (long)n <= RuntimeApi.WideMaxDigits)
                return n == 1
                    ? b
                    : new NumX(RuntimeApi.WidePow(WideOperand(b), (int)n), b.Scale * (int)n, Digits: b.Digits * (int)n, Wide: true,
                        Precision: b.Precision is null ? null : b.FractionPrecision * (int)n);
            return new NumX(RuntimeApi.ExactPow(ExactOperand(b), e.Expr), 0, Exact: true);
        }
        // ⛔ A NON-INTEGER POWER OVER AN EXACT OPERAND IS THE BINARY64 OF ITS OPERANDS' KIND, DECIDED AT RUN TIME (kb/Work PB4923, review
        // finding R1-1; docs/CONFORMANCE.md DOC-A.1-92b). An exact operand is a nested selection's value (`M ** FUNCTION MAX (F M2)`), which
        // MAX may have returned as F's content: a float item owns the operation it takes part in (CombineCore's lane note), as `M ** F`
        // does, and that is a run-time fact (CobolExact.TryBinary64). The lowering above would have dropped the mark, so the operands
        // enter as they were and CobolExact.PowReal forms the result in its kind.
        if (exactBase.Exact || exactExponent.Exact)
            return new NumX(RuntimeApi.ExactPowReal(ExactOperand(DeU(exactBase)), ExactOperand(DeU(exactExponent)), RangeChecks,
                negativeBaseRealRoots), 0, Exact: true);
        // D16 (NATIVE): a float base/exponent OR a float receiver keeps the result FLOATING (native double) — skip
        // the FromDouble quantize-back that a pure fixed-point power needs, so a float ** stays in the float pipeline.
        // A receiver-less exponentiation keeps the binary64 result for the same reason the float-intrinsic family
        // does (PB13): §2023:8.8.1.2 already makes this an implementor-defined approximation computed in double, and
        // with no receiver there is no scale to quantize TO — the ws = 9 stand-in saturated, so `IF 10 ** 30 =
        // 10 ** 31` evaluated TRUE. A fixed-point receiver still quantizes, at the capacity-capped working scale.
        // ⛔ BOTH ARMS NOW SCREEN §2023:8.8.1.2 RULE 6 (PB28) — `CobolPower.Binary64`, not a bare `System.Math.Pow`. The rule
        // is a GENERAL rule of arithmetic-expression evaluation and binds native `**` exactly as it binds the
        // SDIDI one, which `CobolDec.Pow` above has always honoured while every native arm ignored it.
        // ⛔ THE SAME QUANTIZER, SO THE SAME LANDING DECISION (PB13's sibling — feedback_scan_all_similar). A flat
        // max(Scale, 9) here silently saturated `COMPUTE R = 10 ** 30` into a PIC 9(31) exactly as it did for the
        // float-intrinsic family, and the hard-coded NEAREST-AWAY-FROM-ZERO mode made `COMPUTE A = 3 ** 0.5` round
        // where §2023:14.7.4.3 GR2 makes a no-phrase store TRUNCATE, exactly as it did there (kb/Work PB647).
        // ReceiverContext.FloatLanding is the one rule both consume, and it answers the WHETHER as well as the
        // scale and the mode: the resultant identifier's scale + the statement's mode for a final transfer into a
        // fixed-point resultant, NO QUANTIZATION AT ALL for a nested intermediate / a float receiver / a
        // receiver-less render. ⛔ THE RECEIVER-SHAPE HALF USED TO BE SPELLED HERE TOO (kb/Work PB653): this
        // method wrote `_rcv.Real || _rcv.Receiverless` out for itself, IntrinsicRenderer.RenderFloatNative wrote
        // the same pair out for itself, and NEITHER copy learned that a nested operand must keep its binary64 —
        // so `COMPUTE R = FUNCTION SQRT(10) ** 2` landed 9.999999998 where a COMP-2 base gave 10.000000000.
        // The decision now carries `Quantize` and this arm reads it (feedback_two_arm_dispatch, sixth sighting).
        var landing = _rcv.FloatLanding(_outermost);
        // Under size-error checking the binary64 power is range-checked like every other checked native operation
        // (§2023:14.7.5 case 5 — kb/Work PB1581); unchecked it stays the bare approximation. ⛔ AT COBOL-85 THE EXPONENT ENTERS EXACT
        // (kb/Work PB5186): §1985:VI.6.2.3 GR5c refuses a negative base only when no real number is the result, which the exponent's
        // exact value decides and its binary64 cannot (0.2 is not 1/5), so the runtime's COBOL-85 overload takes the exact operand.
        string exponent = negativeBaseRealRoots ? ExactOperand(e) : Real(e);
        string pow = RuntimeApi.Binary64Pow(Real(b), exponent, RangeChecks);
        // The binary64 power is an APPROXIMATION the engine produced (§2023:8.8.1.3) unless an operand is itself a float
        // ITEM's content, which then owns the result (kb/Work PB1641 — see CombineCore's lane note).
        if (b.Real || e.Real || !landing.Quantize)
            return new NumX(pow, 0, Real: true, Approximate: !((b.Real && !b.Approximate) || (e.Real && !e.Approximate)));
        return new NumX(RuntimeApi.Intrinsic("FromDouble",
            $"{pow}, {landing.Scale}, {RuntimeApi.RoundingText(landing.Mode)}{CheckedFlag}"), landing.Scale);
    }

    /// <summary>An operand that is an INTEGER BY ITS VALUE on the scaled <see cref="Int128"/> lane (no SDIDI, binary64 or exact
    /// intermediate, whose scale is the run time's): <see cref="NumericLanes.IsIntegerByValue"/> over its lane and scale, the one
    /// question <see cref="Power"/>'s exact arms and the type 6 classifier ask (kb/Work PB5891 review R2-1, R2-2).</summary>
    private static bool IsIntegerByValue(NumX x) => NumericLanes.IsIntegerByValue(LaneOf(x), x.Scale);

    private static NumX Negate(NumX x) =>
        x.Real ? new NumX($"(-({Real(x)}))", 0, Real: true, Approximate: x.Approximate)
        // A Dec operand is evaluated ONCE (CobolDec.Negate; `new CobolDec(-(x).Sig, (x).Exp)` evaluated it twice), and a
        // run-time precision rides along in its own spelling (kb/Work PB3538 review finding R3-1).
        : x.Dec ? new NumX(RuntimeApi.DecNegate(x.Expr), 0, Dec: true, Precision: x.Precision,
            WithPrecision: x.WithPrecision is null ? null : RuntimeApi.DecWithPrecisionNegate(x.WithPrecision))
        : x.Wide ? new NumX(RuntimeApi.WideNegate(x.Expr), x.Scale, Digits: x.Digits, Wide: true, Precision: x.Precision)
        : x.Exact ? new NumX(RuntimeApi.ExactNegate(x.Expr), 0, Exact: true, Precision: x.Precision)
        : x.U ? new NumX($"(-{DeU(x).Expr})", x.Scale, Digits: x.Digits)   // negation is arithmetic — the Widen funnel applies
        : new($"(-{x.Expr})", x.Scale, Digits: x.Digits, Precision: x.Precision);

    /// <summary>The unsigned-wide → Int128-lane funnel (kb/Work R10): a <c>U</c> operand narrows through
    /// <c>CobolNum.Widen</c> (loud beyond the documented Int128 intermediate, CONFORMANCE.md DOC-A.1-123); every
    /// other operand passes through unchanged. The ONE chokepoint every arithmetic path shares (internal: the
    /// CALL BY CONTENT computed-argument site funnels through the same rule).</summary>
    internal static NumX DeU(NumX x) => x.U ? new NumX(RuntimeApi.NumWiden(x.Expr), x.Scale, Digits: x.Digits) : x;

    /// <summary>A value's intake carrier KIND — the exact scaled <c>Int128</c>, the SDIDI or binary64 — after the
    /// unsigned-wide lane has funnelled through <see cref="DeU"/>: the ONE mapping both value-on-its-own-carrier
    /// intakes key on, the §2023:15.3 type-6 integer argument (<c>IntrinsicRenderer.IntegerIntake</c>) and the
    /// subscript / reference-modifier position (<c>ArithmeticEmitter.EmitPositionValue</c>, kb/Work PB1890), so a new
    /// carrier is one arm here rather than a missed arm in one of them.</summary>
    internal static (RuntimeApi.IntegerArgCarrier Carrier, NumX Value) IntakeCarrier(NumX a)
    {
        a = DeU(a);
        return a.Carrier switch
        {
            NumXCarrier.Binary64 => (RuntimeApi.IntegerArgCarrier.Real, a),
            NumXCarrier.Sdidi => (RuntimeApi.IntegerArgCarrier.Dec, a),
            NumXCarrier.Scaled => (RuntimeApi.IntegerArgCarrier.Scaled, a),
            _ => throw new InvalidOperationException($"unsigned-wide operand survived the Widen funnel ({a.Carrier})"),
        };
    }

    /// <summary>
    /// Land a rendered intermediate into the exact <c>Int128</c> lane at the receiver's working scale — the ONE
    /// landing every value-semantics consumer of a <c>(Expr, Scale)</c> pair shares: an intrinsic argument, a SET
    /// pointer UP/DOWN BY amount, an ALLOCATE character count (a CALL argument no longer: its SDIDI value crosses at
    /// its own exponent, <see cref="SdidiOf"/>, kb/Work PB3677). A
    /// native intermediate is already there; an SDIDI (<c>Dec</c>) intermediate — every arithmetic expression under
    /// a standard mode, and under NATIVE arithmetic an integer power (kb/Work PB69) — lands CHECKED at
    /// <c>rcv.WorkingScale(SdidiLandingScaleFloor)</c> (EC-SIZE-OVERFLOW past the carrier — §2023:14.7.5 case 5, A.1 item 179
    /// "checked" — never the modular low-order digits a STORE may use, because a value-semantics consumer has no
    /// capacity check downstream); a float under a STANDARD mode is converted in first (§2023:8.8.1.5.1 — the mode
    /// beats the float branch, NUMERIC_DESIGN.md D3) and lands the same way. A float under NATIVE
    /// arithmetic stays binary64 — the consumer's own float arm applies (every consumer has one: the intrinsic
    /// argument intake, <c>SetEmitter.LandAmount</c>, <c>PtrEmitter</c>, <c>CallEmitter</c>'s BY VALUE arm; kb/Work
    /// PB3829 deleted the <c>FixedLane</c> that once truncated a float sender at a working scale for the ones that
    /// lacked it).
    /// <para>⛔ kb/Work PB84: after PB69 made <c>A ** 2</c> an SDIDI intermediate under native arithmetic, every
    /// consumer that read <c>x.Expr</c> as a native carrier — <c>(long)(x.Expr)</c> in the pointer and CALL BY
    /// VALUE emitters, the sign condition's <c>x.Expr &gt; 0</c> (NIST NC250A), the INVOKE BY CONTENT store —
    /// became a Roslyn error on conforming COBOL. The same consumers were ALREADY wrong for every STANDARD-DECIMAL
    /// expression; the SDIDI arm was written once here and the consumers now funnel through it, so the next carrier
    /// (or the next consumer) has one place to be right in.</para>
    /// </summary>
    public NumX Landed(NumX x, ReceiverContext rcv)
    {
        if (SdidiOf(x) is not { } dec) return x;
        int ws = rcv.WorkingScale(ReceiverContext.SdidiLandingScaleFloor);
        return new NumX(RuntimeApi.DecToUnscaledIntermediate(dec, ws.ToString(), CobolRounding.Truncation), ws);
    }

    /// <summary>⛔ THE LANDING OF A SET-FAMILY AMOUNT (kb/Work PB5619): the value on the carrier the integrality and range rules
    /// need, never narrowed first. The same funnels as <see cref="Landed"/> (the unsigned-wide read, a float under a standard
    /// mode converted in), but an SDIDI value STAYS an SDIDI (<see cref="NumXCarrier.Sdidi"/>): <see cref="Landed"/> lowers it
    /// to <c>Int128</c> at a fixed working scale, which truncates a fraction the rule asks about (§2002:14.8.35.3 GR16:
    /// "If arithmetic-expression-3 does not evaluate to an integer, the EC-SIZE-ADDRESS exception") and overflows on an
    /// integer the range rule rejects (GR17). The consumers dispatch on <see cref="NumX.Carrier"/> and call the runtime's
    /// <c>SetAmount.Land</c> overload for it: <c>SetEmitter.LandAmount</c>, <c>PtrEmitter.EmitSetPointerUpDown</c>,
    /// <c>KeyedIoEmitter</c>'s START WITH LENGTH.</summary>
    public NumX LandedAmount(NumX x)
    {
        x = DeU(x);
        return SdidiOf(x) is { } dec ? new NumX(dec, 0, Dec: true) : x;
    }

    /// <summary>⛔ THE ONE QUESTION "IS THIS RENDERED INTERMEDIATE AN SDIDI VALUE?" that <see cref="Landed"/> and a consumer
    /// which keeps the value's OWN exponent (the Format-1 CALL argument, <c>CallEmitter</c>'s expression arm, kb/Work PB3677)
    /// both ask: the C# expression of a <c>CobolDec</c> when <paramref name="x"/> IS an SDIDI value, or - under a STANDARD mode,
    /// where the mode beats the float branch (NUMERIC_DESIGN.md D3) - the float converted in by §2023:8.8.1.5.1
    /// (<see cref="DecOperand"/>); null when it is a native scaled value or a binary64 the consumer takes as it is.</summary>
    public string? SdidiOf(NumX x) =>
        x.Real && StandardDecimal ? DecOperand(x)
        : x.Dec ? x.Expr
        : null;

    /// <summary>The value/scale/profile argument run that stores a rendered intermediate into a fixed-point
    /// receiver's <c>NumProfile</c> — the ONE place the carriers are told apart at a store (kb/Work PB84: the
    /// arithmetic store, the numeric MOVE and the INVOKE BY CONTENT expression each spelled it, and the third had
    /// no <c>Dec</c> arm): an SDIDI intermediate takes the <c>CobolNum.Store(CobolDec, profile)</c> overload (the
    /// §2023:14.7 final transfer — whose <c>Store</c>/<c>TryStore</c> pair already tells the two landings apart, PB74); a
    /// float lands at the receiver scale through <c>ToScaled</c> (CHECKED — <paramref name="checkedLanding"/>, an
    /// ON SIZE ERROR / EC-SIZE store) or <c>ToScaledUnchecked</c> (a MOVE, the no-phrase store, INVOKE BY CONTENT —
    /// the low-order digits past the carrier, kb/Work PB77) with the receiver's ROUNDED mode (D16) and then stores as
    /// a native at that scale (rescale identity ⇒ no double rounding); a native passes its own scale (an exact-family
    /// intrinsic chose ITS landing form at the render — <c>IntrinsicRenderer.CheckedFlag</c>).
    /// <para>⛔ THE FLOAT'S KIND DECIDES ITS VALUE (kb/Work PB4516): <see cref="NumX.Approximate"/> - an engine-produced
    /// approximation (a function's returned value, a non-integer power) - lands by its shortest round-trip decimal, as
    /// <see cref="LiftApproximation"/> reads it beside an operator, and a floating-point DATA ITEM by its exact binary
    /// value. <c>RuntimeApi.FloatToScaled</c> takes the kind as a required argument, so a landing cannot be written
    /// without choosing.</para></summary>
    public static string StoreArgs(NumX value, int recvScale, CobolRounding mode, string profile, bool checkedLanding) =>
        value.Dec ? $"{value.Expr}, {profile}"
        : value.Real ? $"{RuntimeApi.FloatToScaled(value.Expr, value.Approximate, $"{recvScale}", mode, checkedLanding)}, {recvScale}, {profile}"
        : $"{value.Expr}, {value.Scale}, {profile}";

    /// <summary>The unscaled <c>Int128</c> a rendered intermediate lands as at a numeric-EDITED receiver's fraction
    /// scale (<paramref name="scale"/> — the mask's, or a format-2 LOCALE picture's: <c>PicInfo.ReceiverScale</c>)
    /// for an ARITHMETIC statement's final transfer, which the edit then formats: the edited receiver's sibling of
    /// <see cref="StoreArgs"/>, and the ONE place its carriers are told apart (kb/Work PB2163 — the masked and the
    /// LOCALE arms of <c>ArithmeticEmitter.StoreArith</c> each spelled this switch). The receiver's ROUNDED
    /// <paramref name="mode"/> applies here, at the receiver's scale, because the formatter only truncates.
    /// <paramref name="checkedLanding"/> is the statement's landing form (an ON SIZE ERROR / EC-SIZE store): a float
    /// lands through <c>ToScaled</c> or <c>ToScaledUnchecked</c> (the low-order digits past the carrier, kb/Work
    /// PB77 — the Real arm used to ignore the form); an SDIDI through <c>ToUnscaledChecked</c> or <c>ToUnscaled</c>
    /// (kb/Work PB74 — the unchecked form hands the formatter the low-order digits of an out-of-carrier value, which
    /// the mask then "fits"); a native at another scale through <c>RescaleChecked</c> or <c>RescaleStoreCap</c>
    /// (kb/Work PB639 — a widening past the carrier used to wrap before the capacity rule ran); an unsigned-wide
    /// value (a 16-byte unsigned COMP-5 item, kb/Work R10) through <c>RescaleCheckedU</c> or <c>RescaleStoreCapU</c>
    /// at EVERY scale, its own included, because the edit takes an <c>Int128</c> — it fell to the native arm and
    /// handed the <c>UInt128</c> over unconverted, CS1503 on accepted source, until this switch was made total over
    /// <see cref="NumXCarrier"/>. A MOVE into an edited receiver lands its non-native carriers here too, unchecked.</summary>
    public static string EditedLanding(NumX value, int scale, CobolRounding mode, bool checkedLanding) => value.Carrier switch
    {
        NumXCarrier.Binary64 => RuntimeApi.FloatToScaled(value.Expr, value.Approximate, $"{scale}", mode, checkedLanding),
        NumXCarrier.Sdidi => checkedLanding ? RuntimeApi.DecToUnscaledChecked(value.Expr, $"{scale}", mode)
                                            : RuntimeApi.DecToUnscaled(value.Expr, $"{scale}", mode),
        NumXCarrier.UnsignedWide => RuntimeApi.NumRescaleStoreU(value.Expr, $"{value.Scale}", $"{scale}", mode, checkedLanding),
        NumXCarrier.Scaled => value.Scale == scale ? value.Expr
            : RuntimeApi.NumRescaleStore(value.Expr, $"{value.Scale}", $"{scale}", mode, checkedLanding),
        var c => throw new InvalidOperationException($"no edited landing for the {c} carrier"),
    };

    /// <summary>The EXPRESSION-POSITION store of a rendered intermediate into a fixed-point receiver —
    /// <see cref="StoreArgs"/> through <c>CobolNum.Store</c> (<c>StoreU</c> on the unsigned-wide lane, by name)
    /// with <paramref name="mode"/> (MOVE truncation by default, §2023:14.6.8.2). Returns the receiver's stored
    /// unscaled integer expression.
    /// <para><paramref name="raiseOnSizeError"/> selects the RAISING kernel (<c>CobolNum.StoreOrRaise</c>) for
    /// the one caller shape that has neither an ON SIZE ERROR phrase nor an arithmetic statement to latch a
    /// flag in, yet whose statement HAS EC-SIZE checking enabled: the §2023:14.2.3 GR9/GR10 argument crossing of an
    /// INVOKE, where "if the formal parameter is numeric" the transfer IS "a COMPUTE statement without the
    /// ROUNDED phrase" and §2023:14.7.5's no-phrase rule 4 therefore sets EC-SIZE-TRUNCATION to exist (kb/Work
    /// PB640). A MOVE never passes it: §2023:14.6.8.2 GR4's alignment truncates by rule, and the MOVE statement is
    /// not in §2023:14.7.5's list of statements the size error condition may occur as a result of.</para></summary>
    public static string StoreExpr(NumX value, int recvScale, string profile,
        CobolRounding mode = CobolRounding.Truncation, bool raiseOnSizeError = false)
    {
        // The float lane's own landing is checked TOO when the store raises: past the Int128 carrier
        // ToScaledUnchecked hands back the low-order digits (kb/Work PB77), which the capacity test would then
        // accept — §2023:14.7.5 case 3 is a fact about the algebraic result (the same argument CobolArgAdapt's
        // checked float landing makes).
        string args = StoreArgs(value, recvScale, mode, profile, checkedLanding: raiseOnSizeError);
        return raiseOnSizeError
            ? RuntimeApi.NumStoreOrRaise(args, mode, value.U)
            : RuntimeApi.NumStoreRounded(args, mode, value.U);
    }

    /// <summary>The trailing <c>checkedLanding: true</c> argument for a runtime quantizer / exact-family parse rendered
    /// under ON SIZE ERROR / EC-SIZE checking (kb/Work PB77): the value's landing past the Int128 carrier is then the
    /// SATURATING one (the receiver's capacity check raises, PB13); a MOVE sender or a no-phrase store — the default —
    /// takes the low-order digits. ONE spelling for the float family's <c>FromDouble</c>, native <c>**</c>, and the
    /// NUMVAL family (<c>IntrinsicRenderer</c> reads it through <c>ReceiverContext.Checks</c>). The landing is EC-SIZE-TRUNCATION's
    /// (<c>CobolFloat.BeyondCarrier</c>), so it is checked only where that condition is taken (kb/Work PB4092) — in the report
    /// compose's CHECKED twin, where the presenting statement's own enablement decides at run time.</summary>
    internal string CheckedFlag =>
        _rcv.Receiverless && ecState.ComposeSizeChecking ? $", checkedLanding: {RuntimeApi.SizeTruncationChecking}"
        : CheckedLanding ? ", checkedLanding: true" : "";

    // Internal (not private): the intrinsic renderer converts float-family arguments to double through THIS
    // one scaled-value→double conversion (ISO §2023:15.4.1 native-arithmetic family; singular-pattern rule).
    // ⛔ A scaled operand routes through the runtime's CORRECTLY-ROUNDED CobolFloat.ScaledToDouble (kb/Work
    // PB115): the former `(double)(x) / <10^scale literal>` built its divisor by repeated multiplication —
    // exact only through 1e22 — so at scale ≥ 23 a LEGAL ASIN(|x| ≤ 1) argument (§2023:15.10.3 AR2) arrived one ulp
    // above 1.0 and evaluated NaN; and even a correct literal divisor rounds twice (the Int128 cast, then the
    // divide), which a boundary-sitting argument cannot afford.
    /// <summary>A NON-float sender's algebraic value converted to binary32 in ONE rounding (kb/Work PB1110):
    /// <c>CobolFloat.ScaledToSingle</c>, never <see cref="Real"/>'s binary64 narrowed by a cast. A scaled or
    /// standard-decimal operand only — a float intermediate is already a binary64 the caller narrows once.</summary>
    internal static string ScaledSingle(NumX x) =>
        x.U ? ScaledSingle(DeU(x))                       // the unsigned-wide funnel: ScaledToSingle takes an Int128 (kb/Work PB6266 sweep)
        : x.Dec ? $"({x.Expr}).ToSingle()"
        : x.Wide ? $"({RuntimeApi.WideToDec(x.Expr, x.Scale)}).ToSingle()"
        : x.Exact ? $"({RuntimeApi.ExactImage(x.Expr)}).ToSingle()"
        : RuntimeApi.ScaledToSingle(x.Expr, x.Scale);

    internal static string Real(NumX x) =>
        x.Real ? x.Expr                                   // already a double-typed float intermediate (D16)
        : x.Dec ? $"({x.Expr}).ToDouble()"
        : x.Wide ? RuntimeApi.WideToDouble(x.Expr, x.Scale)
        : x.Exact ? RuntimeApi.ExactToDouble(x.Expr)
        : x.Scale == 0 ? $"(double)({x.Expr})"
        // ScaledToDouble takes an Int128, so a SCALED unsigned-wide operand enters it through the one funnel (kb/Work PB6266 sweep:
        // SQRT, ATAN and ANNUITY over a PIC 9(18)V99 COMP-5 argument were a CS1503). At scale 0 the cast above reads the UInt128 as it is.
        : RuntimeApi.ScaledToDouble(x.U ? DeU(x).Expr : x.Expr, x.Scale);
}
