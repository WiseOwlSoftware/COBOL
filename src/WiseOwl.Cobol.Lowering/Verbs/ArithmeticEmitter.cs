// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ARITHMETIC FAMILY AS EMIT-TREE NODES (ADD, SUBTRACT, MULTIPLY, DIVIDE, COMPUTE, boolean COMPUTE and a position value; kb/Work PB6872;
/// DESIGN-emit-tree.md section 4). Every statement is built through <see cref="EmitBuilder"/> over <see cref="NumericRenderer"/>'s nodes: the receivers' stores
/// (<see cref="NumericStoreEmitter"/>) and the two-phase ON SIZE ERROR shape (<see cref="SizeErrorScope"/>); DIVIDE ... REMAINDER is <see cref="DivideRemainderEmitter"/>'s,
/// which asks this emitter's <see cref="FinalQuotient"/> and <see cref="Snapshot"/>. Every member returns the statements it builds, in the order they execute (DESIGN-emit-tree.md section 4, "How a lowering
/// hands back its statements"), and a member that also answers a value gives it through an <c>out</c> parameter (<see cref="Snapshot"/>); the statements another emitter
/// returns into a statement (a receiver's object-property accessors, the EC-SIZE handling, the imperative statements of a phrase) are lowered outside the two-phase shape
/// being built (<see cref="SizeErrorScope.Isolated"/>) and placed where they stand.
/// </summary>
internal sealed class ArithmeticEmitter(EmitContext ctx, NumericRenderer num, NumericStoreEmitter store, SizeErrorScope scope, ReceiverBracketEmitter brackets)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>The unit's builder, which the store and every other emitter of the unit build with.</summary>
    private EmitBuilder B => ctx.NodeBuilder;

    /// <summary>A public entry's statements: <paramref name="build"/>'s, built in the arithmetic family's scope.</summary>
    private ImmutableArray<EmitStmt> Entry(Func<ImmutableArray<EmitStmt>> build)
    {
        using var family = B.Family(EmitFamily.Arithmetic);
        return build();
    }

    /// <summary>The fill of a reference-modified boolean receiver by a figurative bit pattern, the one figurative slice fill MOVE also uses (<see cref="PlaceTree.WriteFill"/>).</summary>
    private ImmutableArray<EmitStmt> FillSlice(RefModPlace slice, string bits) => [ctx.RequiredTree("ArithmeticEmitter").Places.WriteFill(slice, Str(bits))];

    // ── the locals and small nodes ────────────────────────────────────────────────────────────────────────────────────────────

    private Local NewLocal(string name, EmitType type) => B.NewLocal(name, type);
    private EmitExpr Load(Local local) => B.Load(B.LocalAt(local));
    private EmitExpr Int(int value) => B.Constant(new PrimitiveType(Primitive.Int32), value);
    private EmitExpr Str(string? value) => B.Constant(Text, value);
    private EmitExpr Flag(bool value) => B.Constant(Bool, value);

    // ── the statements ────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The in-place sum (ADD TO, SUBTRACT FROM): each receiver ← receiver <paramref name="op"/> Σoperands, with every digit of both
    /// (<see cref="NumericRenderer.Sum"/>, <see cref="NumericRenderer.SumInto(Place, string, NumX, in ReceiverContext)"/>).</summary>
    public ImmutableArray<EmitStmt> EmitSumInPlace(IReadOnlyList<Receiver> targets, string op, IReadOnlyList<BoundExpr> operands, SizeErrorPhrase? sizeErr) =>
        EmitInPlace(targets, op, rcv => num.Sum(operands, rcv, BinaryResultants(targets)), sizeErr);

    /// <summary>MULTIPLY BY without GIVING: each receiver ← receiver × <paramref name="operand"/>.
    /// ⛔ KEPT EXACT: a FUNCTION operand of an exact wide value (`MULTIPLY FUNCTION ABS (A * A * A) BY R`) reaches the
    /// receiver's Combine as itself, which settles it once at the final transfer, as MULTIPLY ... GIVING and COMPUTE do.</summary>
    public ImmutableArray<EmitStmt> EmitMultiplyInPlace(IReadOnlyList<Receiver> targets, BoundExpr operand, SizeErrorPhrase? sizeErr) =>
        EmitInPlace(targets, "*", rcv => num.Render(operand, rcv, keepWide: true), sizeErr);

    /// <summary>Whether every resultant is a binary floating-point item (<c>NumericRenderer.SumOperand</c>).</summary>
    private static bool BinaryResultants(IReadOnlyList<Receiver> targets) => targets.All(t => t.Place.Item.Pic is { IsFloat: true });

    /// <summary>In-place arithmetic: each receiver ← receiver op <paramref name="initial"/>, rounded by the receiver's ROUNDED mode
    /// (ISO §2023:14.7.4), under the statement's ON SIZE ERROR phrase if any.</summary>
    private ImmutableArray<EmitStmt> EmitInPlace(IReadOnlyList<Receiver> targets, string op, Func<ReceiverContext, NumX> initial, SizeErrorPhrase? sizeErr)
        => scope.EmitArith(sizeErr, ise =>
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            // The operand sum is the ONE initial evaluation (ISO §2023:14.7.7 GR4 + NOTE 3): with several receivers it
            // must be materialized, or a receiver that aliases an operand (ADD A TO B A C) would poison the
            // receivers stored after it when the inlined expression re-reads the field — and with one receiver that
            // identifies at run time it is materialized too, so the operands are evaluated before the receiver is
            // read or identified (MaterializesInitialEvaluation). The evaluation itself is
            // receiver-INDEPENDENT (GR4 -- the initial evaluation precedes any receiver's involvement): None.
            NumX value = initial(ReceiverContext.None with { Checks = scope.TakenBy(ise) });
            if (MaterializesInitialEvaluation(targets)) run.Add(Snapshot(value, out value));
            // Each receiver's FieldNum read is ALSO a sending reference (A = A + value; §2023:14.6.13.2 NOTE 2), so a
            // non-finite float receiver is caught by its CobolFloat.Sending wrap. With MULTIPLE float receivers under
            // EC-DATA-NOT-FINITE checking a later receiver's non-finite read raises AFTER earlier receivers already stored,
            // which is observable only under USE-F3 + RESUME NEXT STATEMENT, where a fatal-EC-interrupted statement leaves
            // undefined results anyway (§2023:14.6.13.1.3).
            foreach (var r in targets) run.AddRange(StoreInPlaceCore(r, op, value, ise));
            return run.ToImmutable();
        });

    /// <summary>ONE in-place resultant — <c>receiver ← receiver op value</c> — computed and stored inside its own
    /// size-error guard (<see cref="GuardedStore"/>). The ONE shape of the in-place store, asked by
    /// <see cref="EmitInPlace"/> per receiver and by <see cref="CorrespondingEmitter.Emit"/> per corresponding pair.
    /// <para>The combine IS the final transfer to the receiver: outermost, so a MULTIPLY BY product past the carrier rounds
    /// once at the receiver's scale with its mode (<see cref="NumericRenderer.Combine"/>); a sum is <see cref="NumericRenderer.SumInto(Place, string, NumX, in ReceiverContext)"/>'s.</para>
    /// <para>⛔ A CORRESPONDING PAIR IS A SEPARATE STATEMENT, SO IT GETS THE SEPARATE STATEMENT'S STORE.
    /// ISO §2023:14.9.2.4 GR5 (and §2023:14.9.44.4 GR5 for SUBTRACT): "The results are the same as if the user had referred to each
    /// pair of corresponding identifiers in separate ADD statements", and §2023:14.7.6 runs the SIZE ERROR imperative "after
    /// all of the implied statements are completed". The CORRESPONDING emitter therefore guards each pair
    /// separately, so a raise while one pair's sum is EVALUATED (a binary64 sum past the range, EC-SIZE-OVERFLOW) cannot
    /// abandon a later pair.</para></summary>
    public ImmutableArray<EmitStmt> StoreInPlace(Receiver r, string op, NumX value, bool inSizeError) => Entry(() => StoreInPlaceCore(r, op, value, inSizeError));

    private ImmutableArray<EmitStmt> StoreInPlaceCore(Receiver r, string op, NumX value, bool inSizeError)
        => scope.GuardedStore(inSizeError, r.Place, r.Rounding, at =>
            store.StoreNodes(at, op == "*"
                ? num.Combine(num.FieldNum(at), op, value, RcvFor(r, inSizeError), outermost: true)
                : num.SumInto(at, op, value, RcvFor(r, inSizeError)), r.Rounding));

    /// <summary>ADD and SUBTRACT GIVING: the sum <paramref name="value"/> gives for the receiver set (and whether that set is binary
    /// floating-point alone, <see cref="BinaryResultants"/>) is computed once and stored into each receiver, rounded by that
    /// receiver's own ROUNDED mode (ISO §2023:14.7.5 rule 4 — one value, stored left-to-right into each resultant).</summary>
    public ImmutableArray<EmitStmt> EmitGiving(IReadOnlyList<Receiver> targets, Func<ReceiverContext, bool, NumX> value, SizeErrorPhrase? sizeErr)
        => scope.EmitArith(sizeErr, ise =>
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            // The RHS is computed FOR the receiver SET -- the widest receiver scale, Real only when EVERY
            // receiver is float -- the §2023:14.7.7 GR4 one-initial-evaluation shape. The float-quantization headroom is the
            // MOST CONSTRAINING receiver's — the widest integer part — since one rendered value has to land in all of them.
            var rcv = SetRcv(targets, ise);
            NumX v = value(rcv, BinaryResultants(targets));
            // ONE initial evaluation (§2023:14.7.7 GR4 + NOTE 3): materialized with several receivers so a receiver
            // aliasing a sender cannot change the value the remaining receivers store.
            if (MaterializesInitialEvaluation(targets)) run.Add(Snapshot(v, out v));
            // Each store is that receiver's FINAL TRANSFER, settled for it as COMPUTE's several-receiver form settles: under
            // standard arithmetic a standard intermediate data item "being moved to a resultant-identifier for which the ROUNDED
            // phrase has not been specified" is rounded to 31 digits first (§2002:8.8.1.3.1.3 situation 3).
            foreach (var r in targets)
                run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at => store.StoreNodes(at, num.Settle(v, RcvFor(r, ise), outermost: true), r.Rounding)));
            return run.ToImmutable();
        });

    /// <summary><c>MULTIPLY a BY b GIVING r…</c> (ISO §2023:14.9.26): the product is each receiver's FINAL TRANSFER, so — like the
    /// quotient of <see cref="EmitDivide"/> — it renders PER RECEIVER at that receiver's scale and ROUNDED mode
    /// (<see cref="NumericRenderer.Multiply"/>'s outermost arm), from operands that are identified and evaluated ONCE
    /// (§2023:14.7.7 GR4 + NOTE 3), materialized with several receivers so a receiver that aliases an operand cannot poison
    /// the products stored after it.</summary>
    public ImmutableArray<EmitStmt> EmitMultiplyGiving(IReadOnlyList<Receiver> targets, BoundExpr a, BoundExpr b, SizeErrorPhrase? sizeErr)
        => scope.EmitArith(sizeErr, ise =>
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            // Operand sub-expressions render for the receiver SET (the widest scale, Real only when EVERY receiver is float), as EmitDivide's operands do.
            var opRcv = targets.Count == 1 ? RcvFor(targets[0], ise) : SetRcv(targets, ise);
            NumX ax, bx;
            using (var unit = num.OpenUnit())
            {
                (ax, bx) = (num.Render(a, opRcv, keepWide: true), num.Render(b, opRcv, keepWide: true));   // every digit into the product
                run.AddRange(unit.Steps(ref ax, ref bx));
            }
            if (MaterializesInitialEvaluation(targets)) { run.Add(Snapshot(ax, out ax)); run.Add(Snapshot(bx, out bx)); }
            run.AddRange(SizeErrorOfInitialEvaluation(targets, ax, '*', bx, ise));
            foreach (var r in targets)
                run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                    store.StoreNodes(at, num.Combine(ax, "*", bx, RcvFor(r, ise), outermost: true), r.Rounding)));
            return run.ToImmutable();
        });

    /// <summary>DIVIDE INTO (<paramref name="dividend"/> null: each receiver is one) and the GIVING forms, whose operands are evaluated in the order written:
    /// <paramref name="divisorFirst"/> is the INTO form's.</summary>
    public ImmutableArray<EmitStmt> EmitDivide(IReadOnlyList<Receiver> targets, BoundExpr? dividend, BoundExpr divisor, bool divisorFirst, SizeErrorPhrase? sizeErr)
        => scope.EmitArith(sizeErr, ise =>
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            // The SENDERS are identified/evaluated ONCE (ISO §2023:14.9.12.4 GR5 → §2023:14.7.7 GR4 + NOTE 3): with several
            // receivers both operands are materialized, so a receiver that aliases the dividend or the divisor
            // (DIVIDE b INTO a GIVING x a y) cannot poison the quotients stored after it. The DIVISION itself still renders per
            // receiver, at that receiver's scale + ROUNDED mode — equal to rounding the spec's intermediate to each resultant.
            var opRcv = SetRcv(targets, ise);
            // ⛔ BOTH OPERANDS KEEP EVERY DIGIT: a FUNCTION operand whose value is an exact wide intermediate
            // (`FUNCTION ABS (A * A * A)`) reaches FinalQuotient as itself, so the quotient divides the EXACT values.
            NumX divisorX;
            NumX? dividendX = null;
            if (dividend is null)
            {
                divisorX = num.Render(divisor, opRcv, keepWide: true);
                if (MaterializesInitialEvaluation(targets)) run.Add(Snapshot(divisorX, out divisorX));
            }
            else
            {
                run.AddRange(DivideOperands(dividend, divisor, divisorFirst, opRcv, out var dividendRead, out divisorX));
                if (MaterializesInitialEvaluation(targets))
                {
                    run.Add(Snapshot(dividendRead, out dividendRead));
                    run.Add(Snapshot(divisorX, out divisorX));
                }
                dividendX = dividendRead;
            }
            if (dividendX is { } formed) run.AddRange(SizeErrorOfInitialEvaluation(targets, formed, '/', divisorX, ise));   // without GIVING each dividend is a receiver, identified before its quotient (§2023:14.9.12.4 GR4b)
            foreach (var r in targets)
            {
                // The DIVIDE top-level quotient IS the final transfer to r — outermost, so it rounds at r's scale + ROUNDED mode
                // (§2023:14.9.12.4 / §2023:14.7.4). Each receiver's quotient can raise its OWN size error (a PROHIBITED-inexact at r's
                // scale), guarded per receiver so the raise does not abandon the receivers to its right. INTO-no-GIVING divides the
                // target, read through the receiver as its store identifies it.
                run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                    store.StoreNodes(at, FinalQuotient(dividendX ?? num.FieldNum(at), divisorX, RcvFor(r, ise)), r.Rounding)));
            }
            return run.ToImmutable();
        });

    /// <summary>The operands of a DIVIDE that names both, rendered in the order written. The statements that read them evaluate the dividend and then the divisor; the
    /// answer is the steps that evaluate an operand before that, where a program can tell (<see cref="OperandUnit"/>).</summary>
    internal ImmutableArray<EmitStmt> DivideOperands(BoundExpr dividend, BoundExpr divisor, bool divisorFirst, in ReceiverContext rcv, out NumX dividendX, out NumX divisorX)
    {
        using var unit = num.OpenUnit();
        if (divisorFirst)
        {
            divisorX = num.Render(divisor, rcv, keepWide: true);
            dividendX = num.Render(dividend, rcv, keepWide: true);
        }
        else
        {
            dividendX = num.Render(dividend, rcv, keepWide: true);
            divisorX = num.Render(divisor, rcv, keepWide: true);
        }
        return unit.Steps(ref dividendX, ref divisorX);
    }

    /// <summary>⛔ THE ONE FORMER OF A DIVIDE QUOTIENT AS THE FINAL TRANSFER INTO A RESULTANT (ISO §2023:14.9.12.4 1) and 5) b) /
    /// 6) b): "The quotient is then formed as specified in General rule 1 and stored in identifier-3 as specified in 14.7.7")
    /// - <c>DIVIDE ... GIVING</c> and <c>DIVIDE ... GIVING ... REMAINDER</c> store the SAME quotient, because both ask this
    /// method, so adding the REMAINDER phrase cannot change what identifier-3 holds. The subsidiary quotient of GR6 c) is derived
    /// FROM this quotient and never the other way round (<c>DivideRemainderEmitter.CarriedSubsidiaryQuotient</c>).</summary>
    internal NumX FinalQuotient(NumX dividend, NumX divisor, ReceiverContext into) =>
        num.Combine(dividend, "/", divisor, into, outermost: true);

    /// <summary>COMPUTE Format 2 — boolean-compute (ISO §2023:14.9.8): render the boolean RHS ONCE at the §2023:14.9.8.4
    /// GR3 width (the largest boolean ITEM referenced, carried at run time — <see cref="BooleanRenderer.NodeAtItemWidth"/>; a held value, which no COMPUTE stores, keeps its §2023:8.8.2 length;
    /// an all-literal expression keeps its own length and the per-receiver store fits it), then store into each
    /// elementary boolean receiver with the §2023:14.6.8.6 left-align / zero-fill / truncate discipline (the string
    /// store, pad '0'; JUSTIFIED honored). A multi-receiver COMPUTE materializes the value once (the
    /// §2023:14.7.7-shaped once-evaluation).</summary>
    public ImmutableArray<EmitStmt> EmitComputeBoolean(BoundComputeBoolean cb) => Entry(() =>
    {
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        EmitExpr value = cb.Holds ? BooleanRenderer.Node(cb.Rhs, num) : BooleanRenderer.NodeAtItemWidth(cb.Rhs, num);
        // One evaluation for multiple receivers (a boolean expr can read an item a prior receiver aliases), ahead of what identifies any receiver
        // (§2023:14.7.7 GR4a before GR4b).
        if (cb.Targets.Count > 1 || cb.Targets.Any(brackets.HasBrackets))
        {
            var once = NewLocal(ctx.Names.Next(NameStems.BothOperandsImage), Text);
            run.Add(B.LocalDecl(once, value));
            value = Load(once);
        }
        // From 2014 the value is STORED and a positionless one fills the receiver (below); §2002:14.8.7.3 GR3 MOVES it, so at
        // 2002 the one-position value of a lone ZERO (§2002:8.3.1.2.5.3 GR2c) is zero-filled like any other.
        bool replicate = DialectBehaviors.IsActive(DialectBehavior.BooleanComputeReplicatesPositionlessValue, ctx.Data.DialectLevel);
        foreach (var t in cb.Targets)
        {
            // OperandPic: a GROUP-USAGE BIT receiver's store width is its as-if PICTURE 1(m) length (§2023:13.18.29.4 GR1b).
            int width = t is RefModPlace ? -1 : t.Item.OperandPic?.Length ?? 0;
            // A SOLE positionless RHS — figurative ZERO, or a B-NOT fold of one — REPLICATES its pattern over every position of the
            // receiver, the whole item and a reference-modified slice alike (§2023:8.3.3.6.4 "the string of characters is repeated
            // character by character until the size of the resultant string is greater than or equal to the number of character
            // positions in the associated data item"); a slice's length is a run-time value, so its repetition is the runtime's,
            // through the one figurative slice fill MOVE also uses.
            if (replicate && cb.Rhs is BoundBoolAll fill && t is RefModPlace slice)
            {
                run.AddRange(brackets.Receive(t, null, () => FillSlice(slice, fill.Bits)));
                continue;
            }
            EmitExpr store = replicate && cb.Rhs is BoundBoolAll all && width > 0 ? Str(ReplicateBits(all.Bits, width))
                : width < 0 ? value   // a ref-mod boolean receiver — the slice write fits via SpliceInto (pad '0')
                : B.Call(RuntimeRefs.CobolBool.Store, null, value, Int(width), Flag(t.Item.Justified));
            run.AddRange(brackets.Receive(t, null, () => [ctx.RequiredTree("ArithmeticEmitter").Places.Write(t, store)]));   // GR4b: identified as it is accessed
        }
        return run.ToImmutable();
    });

    /// <summary>COMPUTE: the RHS is rendered per receiver (so a quotient is computed at that receiver's scale + mode)
    /// then stored, rounded by the receiver's ROUNDED mode, under the ON SIZE ERROR phrase if any.</summary>
    public ImmutableArray<EmitStmt> EmitCompute(BoundCompute c)
        => scope.EmitArith(c.SizeError, ise =>
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            if (c.Targets.Count > 1)
            {
                // ONE initial evaluation (§2023:14.7.7 GR4 + NOTE 3): the RHS renders ONCE — at the widest receiver
                // scale so no receiver-visible digit is lost — is materialized, and every receiver stores from the
                // temp with its own ROUNDED mode. Real only when EVERY target is float.
                var rcv = SetRcv(c.Targets, ise);
                // A PRODUCT or QUOTIENT at the root of the RHS is each receiver's FINAL TRANSFER, so it renders per
                // receiver like MULTIPLY GIVING's and DIVIDE GIVING's, from operands that are still evaluated ONCE: a root quotient
                // rendered ONCE for the set was truncated at the widest fixed receiver's scale plus guard digits.
                if (c.Rhs is BoundBinary { Op: '*' or '/' } root)
                {
                    string rootOp = root.Op.ToString();
                    // ⛔ THE ROOT'S OPERANDS KEEP EVERY DIGIT: an exact wide operand (a nested product past the Int128 carrier) is
                    // snapshotted AS ITSELF (keepWide) and the root operation's own arm takes it exact.
                    NumX ax, bx;
                    using (var unit = num.OpenUnit())
                    {
                        (ax, bx) = (num.Render(root.Left, rcv, keepWide: true), num.Render(root.Right, rcv, keepWide: true));
                        run.AddRange(unit.Steps(ref ax, ref bx));
                    }
                    run.Add(Snapshot(ax, out ax));
                    run.Add(Snapshot(bx, out bx));
                    run.AddRange(SizeErrorOfInitialEvaluation(c.Targets, ax, root.Op, bx, ise));
                    foreach (var r in c.Targets)
                        run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                            store.StoreNodes(at, num.Combine(ax, rootOp, bx, RcvFor(r, ise), outermost: true), r.Rounding)));
                    return run.ToImmutable();
                }
                // An exact WIDE value is snapshotted AS ITSELF and settled per receiver, at that receiver's scale and with its mode.
                run.Add(Snapshot(num.Render(c.Rhs, rcv, keepWide: true), out var v));
                foreach (var r in c.Targets)
                    run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                        store.StoreNodes(at, num.SettleOfSet(v, c.Rhs, rcv, RcvFor(r, ise)), r.Rounding)));
                return run.ToImmutable();
            }
            foreach (var r in c.Targets)
            {
                // Single receiver: the RHS's top-level division (if any) IS the final transfer to r — render it outermost so an outermost
                // quotient rounds at r's scale + mode and a nested quotient does not inherit r's mode (§2023:14.7.7 GR3 NOTE 1). A receiver
                // that identifies at run time takes the value materialized first (§2023:14.7.7 GR4; MaterializesInitialEvaluation), and
                // that value is this receiver's final transfer too, so a PROHIBITED-inexact one raises while it is formed, before the
                // store: the rule-7 keep spans both (KeepsOnProhibitedInexact).
                if (MaterializesInitialEvaluation(c.Targets))
                    run.AddRange(scope.KeepsOnProhibitedInexact(ise, r.Rounding, () =>
                    {
                        var snapshot = Snapshot(num.Render(c.Rhs, RcvFor(r, ise), outermost: true), out var v);
                        return [snapshot, .. scope.ReceiverStore(ise, r.Place, at => store.StoreNodes(at, v, r.Rounding))];
                    }));
                else
                    run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                        store.StoreNodes(at, num.Render(c.Rhs, RcvFor(r, ise), outermost: true), r.Rounding)));
            }
            return run.ToImmutable();
        });

    /// <summary>A subscript / reference-modifier bound's pre-operation: the expression renders
    /// RECEIVER-LESS — no resultant scale truncates it, a nested quotient keeps its guard digits — and its value
    /// reaches the position intake on its own carrier (<see cref="NumericRenderer.IntakeCarrier"/>), which raises
    /// EC-BOUND-SUBSCRIPT / EC-BOUND-REF-MOD for a non-integer (§2023:8.4.2.3.4 GR1b, §2023:8.4.3.3.4 GR5)c)) and yields the
    /// saturated integer position the integer temporary stores. It rides <see cref="EmitArith"/> with no phrase, so
    /// the expression's own size-error conditions (a zero divisor) keep the arithmetic statements' discipline — all but
    /// COBOL-85's, which is the rule of an ARITHMETIC STATEMENT (§1985:VI.6.4.2 p3) and which a position expression is not.</summary>
    public ImmutableArray<EmitStmt> EmitPositionValue(BoundPositionValue p)
        => scope.EmitArith(null, ise =>
        {
            var value = NumericRenderer.IntakeCarrier(
                num.Render(p.Value, ReceiverContext.None with { Checks = scope.TakenBy(ise) }));
            var use = p.RefMod ? RuntimeRefs.Types.PositionUse_RefMod : RuntimeRefs.Types.PositionUse_Subscript;
            var read = value.Carrier switch
            {
                NumXCarrier.Binary64 => B.Call(RuntimeRefs.CobolPosition_1.ValueReal.On(use), null, value.Node),
                NumXCarrier.Sdidi => B.Call(RuntimeRefs.CobolPosition_1.ValueDec.On(use), null, value.Node),
                _ => B.Call(RuntimeRefs.CobolPosition_1.Value.On(use), null, NumValue.Widened(B, value.Node) ?? value.Node, Int(value.Scale)),
            };
            return scope.GuardedStore(ise, p.Temp, CobolRounding.Truncation, at => store.StoreNodes(at, new NumX(read, 0), CobolRounding.Truncation));
        }, arithmeticStatement: false);

    // ── shared services ───────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The <see cref="ReceiverContext"/> a statement with several resultants renders its once-evaluated
    /// operands FOR — <see cref="ReceiverContext.OfSet"/>, the one rule. Each receiver's own final
    /// transfer is <see cref="RcvFor"/>.</summary>
    private ReceiverContext SetRcv(IReadOnlyList<Receiver> targets, bool inSizeError) =>
        ReceiverContext.OfSet(targets.Select(t => t.Place.Item.Pic).ToList(), scope.TakenBy(inSizeError));

    /// <summary>The <see cref="ReceiverContext"/> for receiver <paramref name="r"/> (the pure factory replacing the mutable <c>SetTarget</c> context writes).</summary>
    /// <remarks>⛔ <c>FloatEdited</c> is carried because <see cref="NumericStoreEmitter.ScaleOf"/> gives a FLOATING-POINT
    /// numeric-edited receiver its mask's SIGNIFICAND scale — a working-scale hint, not a scale the ROUNDED
    /// transfer rounds at (that resultant normalizes into the mask instead, D21).</remarks>
    public ReceiverContext RcvFor(Receiver r, bool inSizeError) =>
        ReceiverContext.Of(r.Place.Item.Pic, r.Rounding, r.Rounded, scope.TakenBy(inSizeError), underflowIsSizeError: null);

    /// <summary>The size error of a product or quotient of the initial evaluation, met where that evaluation ends, before the first receiver is identified. The operation itself is
    /// formed at each receiver's scale, so without this its zero divisor, or its result past the range of a floating-point intermediate, would be met after that receiver's
    /// identification. Nothing where no program can tell.</summary>
    private ImmutableArray<EmitStmt> SizeErrorOfInitialEvaluation(IReadOnlyList<Receiver> targets, NumX left, char op, NumX right, bool inSizeError)
    {
        if (!scope.IdentificationIsObservable(targets)) return [];
        if (left.Real || right.Real || left.Dec || right.Dec)
            return [Snapshot(num.Combine(left, op.ToString(), right, SetRcv(targets, inSizeError), keepWide: true), out _)];
        // a product of the fixed-point carriers is exact
        if (op != '/') return [];
        var test = right switch
        {
            { Wide: true } => RuntimeRefs.CobolSizeError.RequireDivisor_CobolWide,
            { Exact: true } => RuntimeRefs.CobolSizeError.RequireDivisor_CobolExact,
            { U: true } => RuntimeRefs.CobolSizeError.RequireDivisor_UInt128,
            _ => RuntimeRefs.CobolSizeError.RequireDivisor_Int128,
        };
        return [B.Do(B.Call(test, null, NumValue.Widened(B, right.Node) ?? right.Node))];
    }

    /// <summary>⛔ IS THE INITIAL EVALUATION MATERIALIZED BEFORE THE FIRST RECEIVER IS STORED? ISO §2023:14.7.7 GR4 orders an
    /// arithmetic statement: a) "The initial evaluation of the statement is done and the result of this operation is placed
    /// in an intermediate data item", then b) "Item identification for the receiving data items is done as each data item is
    /// accessed unless it was already done in step a". Two things make the order observable, and either one materializes:
    /// more than one receiver (NOTE 3 — a receiver that shares storage with a sender must not change the value the receivers
    /// after it store), and a receiver that identifies at run time
    /// (<see cref="ItemIdentification.IdentifiesAtRunTime(Place)"/>): a store evaluates the receiver's address first, so
    /// <c>COMPUTE N(I) = FUNCTION NUMVAL(X(1:L))</c> range-tested I before the reference modifier, selecting
    /// EC-BOUND-SUBSCRIPT where §2023:14.9.49.4 GR11 selects the first condition in the order of evaluation.</summary>
    private static bool MaterializesInitialEvaluation(IReadOnlyList<Receiver> targets) =>
        targets.Count > 1 || ItemIdentification.IdentifiesAtRunTime(targets[0].Place);

    /// <summary>Materialize a rendered sender/initial-evaluation into a local (ISO §2023:14.7.7 GR4 + NOTE 3 —
    /// ONE initial evaluation; results independent of sender/receiver storage overlap). Inlining the expression
    /// into each receiver's store would re-read its fields after earlier receivers stored. The answer is the local's declaration; <paramref name="snapshot"/> is its read.</summary>
    internal EmitStmt Snapshot(NumX v, out NumX snapshot)
    {
        var name = ctx.Names.Next(NameStems.IntermediateEntry);
        EmitExpr init = NumValue.Held(B, v);
        var local = NewLocal(name, init.Type);
        var declaration = B.LocalDecl(local, init);
        snapshot = v with { Node = Load(local), WithPrecision = null };   // the snapshot is stored, never re-evaluated through another spelling
        return declaration;
    }

    /// <summary>A positionless boolean pattern repeated to <paramref name="width"/> positions and truncated
    /// on the right (ISO §2023:8.3.3.6.4 GR2 — "repeated as necessary"); compile-time, the pattern is a bound
    /// constant.</summary>
    private static string ReplicateBits(string bits, int width)
    {
        var sb = new System.Text.StringBuilder(width);
        while (sb.Length < width) sb.Append(bits);
        return sb.ToString(0, width);
    }
}
