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

/// <summary>How a store's <c>Int128</c> result reaches a receiver's carrier (<see cref="ArithmeticEmitter.NarrowingOf"/>): the explicit narrowing to <c>long</c>
/// (at most <see cref="ArithmeticEmitter.LongDigits"/> digits), none for a wide signed item, to <c>ulong</c> for an unsigned 8-byte binary item, and the
/// <c>unchecked</c> reinterpretation as <c>UInt128</c> for an unsigned 16-byte one.</summary>
internal enum StoreNarrowing { Long, Wide, UnsignedLong, UnsignedWide }

/// <summary>
/// ⛔ THE ARITHMETIC FAMILY AS EMIT-TREE NODES (ADD, SUBTRACT, MULTIPLY, DIVIDE with REMAINDER, COMPUTE, boolean COMPUTE and a position value; kb/Work PB6872;
/// DESIGN-emit-tree.md section 4). Every statement is built through <see cref="EmitBuilder"/> over <see cref="NumericRenderer"/>'s nodes: the receivers' stores
/// (<c>ArithmeticEmitter.Stores.cs</c>), the two-phase ON SIZE ERROR shape (<c>ArithmeticEmitter.SizeError.cs</c>) and DIVIDE's subsidiary quotient
/// (<c>ArithmeticEmitter.Remainder.cs</c>). The statements of a run are appended to <see cref="_run"/> in the order the text wrote its lines, and a statement's entry
/// hands the run to the writer as nodes (<see cref="Top"/>); the writers of the statements that are not converted yet (a receiver's object-property accessors, the EC-SIZE
/// handling, the imperative statements of a phrase) take their run through <see cref="Door"/>.
/// </summary>
internal sealed partial class ArithmeticEmitter(EmitContext ctx, NumericRenderer num, EcEmitter ec, ReceiverBracketEmitter brackets, DebugTriggerEmitter debug,
    IStatementSink statements)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);

    // ── the run being built ───────────────────────────────────────────────────────────────────────────────────────────────────

    private List<EmitStmt> _run = [];
    private bool _active;                                                // a statement's entry stands: its run is flushed by it
    private SizeScope? _scope;                                           // the two-phase shape the statement being built stands in
    private readonly HashSet<EmitStmt> _guarded = new(ReferenceEqualityComparer.Instance);   // the try nodes of a flagless statement's receivers

    private EmitBuilder? _own;

    /// <summary>The unit's builder; a unit with no emit tree (an object-oriented one) has this emitter's own, whose locals are numbered apart from every other thread's.</summary>
    private EmitBuilder B => ctx.Tree?.Builder ?? ctx.MethodBuilder ?? (_own ??= new EmitBuilder());
    private NumNodes K => new(B);

    private void Add(EmitStmt statement) => _run.Add(statement);
    private void Add(IEnumerable<EmitStmt> statements) => _run.AddRange(statements);

    /// <summary>The statements <paramref name="build"/> appends to a run of their own.</summary>
    private ImmutableArray<EmitStmt> Capture(Action build)
    {
        var saved = _run;
        _run = [];
        try
        {
            // What an emitter that is not converted yet writes through the unit's writer while the statement is built (the CORRESPONDING emitter's hoisted operands) stands before the
            // nodes of the run, inside whatever the run goes into (a statement's size-error try).
            if (ctx.Writer.IsCapturingText)
            {
                build();
                return [.. _run];
            }
            var written = StatementDoor.Capture(ctx.Writer, B, build);
            return [.. written, .. _run];
        }
        finally { _run = saved; }
    }

    /// <summary>A statement's entry: <paramref name="build"/>'s run, written to the unit as nodes, unless the entry is itself inside one (a statement the CORRESPONDING emitter
    /// builds out of this one's stores), whose run it joins.</summary>
    private void Top(Action build)
    {
        if (_active) { build(); return; }
        _active = true;
        try
        {
            using var family = B.Family(EmitFamily.Arithmetic);
            foreach (var statement in Capture(build)) ctx.Writer.Node(statement);
        }
        finally { _active = false; }
    }

    /// <summary>The fill of a reference-modified boolean receiver by a figurative bit pattern, the one figurative slice fill MOVE also uses (<see cref="PlaceTree.WriteFill"/>);
    /// the text store where the unit has no tree to build it in.</summary>
    private ImmutableArray<EmitStmt> FillSlice(RefModPlace slice, string bits)
    {
        if (ctx.Tree is { } tree && PlaceTree.TryBuild(() => tree.Places.WriteFill(slice, Str(bits)), out var fill)) return [fill];
        return Door(() => FillSliceText(slice, bits));
    }

    /// <summary>⛔ THE DOOR OF THE STATEMENTS THAT ARE NOT CONVERTED YET (<see cref="StatementDoor"/>): what <paramref name="write"/> writes through the unit's writer, as nodes
    /// where it wrote nodes only. The run being built and the shape the statement stands in are not the door's: a statement it writes is a statement of its own.</summary>
    private ImmutableArray<EmitStmt> Door(Action write)
    {
        var (active, scope, run) = (_active, _scope, _run);
        (_active, _scope, _run) = (false, null, []);
        try { return StatementDoor.Capture(ctx.Writer, B, write); }
        finally { (_active, _scope, _run) = (active, scope, run); }
    }

    /// <summary>The statements of an ON SIZE ERROR / NOT ON SIZE ERROR phrase, emitted as statements of their own: an arithmetic statement among them is not part of the run
    /// being built (<see cref="Top"/>), so it writes through the unit's writer where the phrase's statement door collects it.</summary>
    private sealed class PhraseStatements(ArithmeticEmitter owner, IStatementSink inner) : IStatementSink
    {
        public bool EmitStatement(BoundStatement s) => owner.Isolated(() => inner.EmitStatement(s));

        public bool EmitStatementList(IReadOnlyList<BoundStatement> stmts) => owner.Isolated(() => inner.EmitStatementList(stmts));

        public void EmitProcedureRange(PcRange range, string comment = "", Local? lastUsed = null) =>
            owner.Isolated(() => { inner.EmitProcedureRange(range, comment, lastUsed); return true; });
    }

    private T Isolated<T>(Func<T> write)
    {
        var (active, scope, run) = (_active, _scope, _run);
        (_active, _scope, _run) = (false, null, []);
        try { return write(); }
        finally { (_active, _scope, _run) = (active, scope, run); }
    }

    /// <summary><paramref name="build"/>'s run under the shape <paramref name="scope"/>.</summary>
    private ImmutableArray<EmitStmt> Under(SizeScope? scope, Action build)
    {
        var saved = _scope;
        _scope = scope;
        try { return Capture(build); }
        finally { _scope = saved; }
    }

    // ── the locals and small nodes ────────────────────────────────────────────────────────────────────────────────────────────

    private Local NewLocal(string name, EmitType type) => B.NewLocal(name, type);
    private EmitExpr Load(Local local) => B.Load(B.LocalAt(local));
    private EmitStmt Assign(Local local, EmitExpr value) => B.Do(B.Store(B.LocalAt(local), value));
    private EmitExpr Not(EmitExpr e) => B.Unary(UnaryOp.Not, e);
    private EmitExpr Mode(CobolRounding mode) => B.Constant(RuntimeRefs.Types.CobolRounding, (int)mode);
    private EmitExpr Int(int value) => B.Constant(new PrimitiveType(Primitive.Int32), value);
    private EmitExpr Str(string? value) => B.Constant(Text, value);
    private EmitExpr Flag(bool value) => B.Constant(Bool, value);

    // ── the statements ────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>In-place arithmetic (ADD TO / SUBTRACT FROM / MULTIPLY BY): each receiver ← receiver op Σoperands,
    /// rounded by the receiver's ROUNDED mode (ISO §2023:14.7.4), under the statement's ON SIZE ERROR phrase if any.</summary>
    public void EmitInPlace(IReadOnlyList<Receiver> targets, string op, IReadOnlyList<BoundExpr> operands, SizeErrorPhrase? sizeErr)
        => EmitArith(sizeErr, ise =>
        {
            // The operand sum is the ONE initial evaluation (ISO §2023:14.7.7 GR4 + NOTE 3): with several receivers it
            // must be materialized, or a receiver that aliases an operand (ADD A TO B A C) would poison the
            // receivers stored after it when the inlined expression re-reads the field — and with one receiver that
            // identifies at run time it is materialized too, so the operands are evaluated before the receiver is
            // read or identified (MaterializesInitialEvaluation). The fold itself is
            // receiver-INDEPENDENT (GR4 -- the initial evaluation precedes any receiver's involvement): None.
            // ⛔ KEPT EXACT: a FUNCTION operand of an exact wide value (`MULTIPLY FUNCTION ABS (A * A * A) BY R`) reaches the
            // receiver's Combine as itself, which settles it once at the final transfer, as MULTIPLY ... GIVING and COMPUTE do.
            NumX value = num.Fold(operands, ReceiverContext.None with { Checks = TakenBy(ise) }, keepWide: true);
            if (MaterializesInitialEvaluation(targets)) value = Snapshot(value);
            // Each receiver's FieldNum read is ALSO a sending reference (A = A + value; §2023:14.6.13.2 NOTE 2), so a
            // non-finite float receiver is caught by its CobolFloat.Sending wrap. With MULTIPLE float receivers under
            // EC-DATA-NOT-FINITE checking a later receiver's non-finite read raises AFTER earlier receivers already stored,
            // which is observable only under USE-F3 + RESUME NEXT STATEMENT, where a fatal-EC-interrupted statement leaves
            // undefined results anyway (§2023:14.6.13.1.3).
            foreach (var r in targets) StoreInPlaceCore(r, op, value, ise);
        });

    /// <summary>ONE in-place resultant — <c>receiver ← receiver op value</c> — computed and stored inside its own
    /// size-error guard (<see cref="GuardedStore"/>). The ONE shape of the in-place store, asked by
    /// <see cref="EmitInPlace"/> per receiver and by <see cref="CorrespondingEmitter.Emit"/> per corresponding pair.
    /// <para>The combine IS the final transfer to the receiver: outermost, so a MULTIPLY BY product past the carrier rounds
    /// once at the receiver's scale with its mode (<see cref="NumericRenderer.Combine"/>).</para>
    /// <para>⛔ A CORRESPONDING PAIR IS A SEPARATE STATEMENT, SO IT GETS THE SEPARATE STATEMENT'S STORE.
    /// ISO §2023:14.9.2.4 GR5 (and §2023:14.9.44.4 GR5 for SUBTRACT): "The results are the same as if the user had referred to each
    /// pair of corresponding identifiers in separate ADD statements", and §2023:14.7.6 runs the SIZE ERROR imperative "after
    /// all of the implied statements are completed". The CORRESPONDING emitter therefore guards each pair
    /// separately, so a raise while one pair's sum is EVALUATED (a binary64 sum past the range, EC-SIZE-OVERFLOW) cannot
    /// abandon a later pair.</para></summary>
    public void StoreInPlace(Receiver r, string op, NumX value, bool inSizeError) => Top(() => StoreInPlaceCore(r, op, value, inSizeError));

    private void StoreInPlaceCore(Receiver r, string op, NumX value, bool inSizeError)
        => GuardedStore(inSizeError, r.Place, r.Rounding, at =>
            StoreNodes(at, num.Combine(num.FieldNum(at), op, value, RcvFor(r, inSizeError), outermost: true), r.Rounding));

    /// <summary>GIVING arithmetic: the value is computed once and stored into each receiver, rounded by that
    /// receiver's own ROUNDED mode (ISO §2023:14.7.5 rule 4 — one value, stored left-to-right into each resultant).</summary>
    public void EmitGiving(IReadOnlyList<Receiver> targets, Func<ReceiverContext, NumX> value, SizeErrorPhrase? sizeErr)
        => EmitArith(sizeErr, ise =>
        {
            // The RHS is computed FOR the receiver SET -- the widest receiver scale, Real only when EVERY
            // receiver is float -- the §2023:14.7.7 GR4 one-initial-evaluation shape. The float-quantization headroom is the
            // MOST CONSTRAINING receiver's — the widest integer part — since one rendered value has to land in all of them.
            var rcv = SetRcv(targets, ise);
            NumX v = value(rcv);
            // ONE initial evaluation (§2023:14.7.7 GR4 + NOTE 3): materialized with several receivers so a receiver
            // aliasing a sender cannot change the value the remaining receivers store.
            if (MaterializesInitialEvaluation(targets)) v = Snapshot(v);
            // Each store is that receiver's FINAL TRANSFER, settled for it as COMPUTE's several-receiver form settles: under
            // standard arithmetic a standard intermediate data item "being moved to a resultant-identifier for which the ROUNDED
            // phrase has not been specified" is rounded to 31 digits first (§2002:8.8.1.3.1.3 situation 3).
            foreach (var r in targets)
                GuardedStore(ise, r.Place, r.Rounding, at => StoreNodes(at, num.Settle(v, RcvFor(r, ise), outermost: true), r.Rounding));
        });

    /// <summary><c>MULTIPLY a BY b GIVING r…</c> (ISO §2023:14.9.26): the product is each receiver's FINAL TRANSFER, so — like the
    /// quotient of <see cref="EmitDivide"/> — it renders PER RECEIVER at that receiver's scale and ROUNDED mode
    /// (<see cref="NumericRenderer.Multiply"/>'s outermost arm), from operands that are identified and evaluated ONCE
    /// (§2023:14.7.7 GR4 + NOTE 3), materialized with several receivers so a receiver that aliases an operand cannot poison
    /// the products stored after it.</summary>
    public void EmitMultiplyGiving(IReadOnlyList<Receiver> targets, BoundExpr a, BoundExpr b, SizeErrorPhrase? sizeErr)
        => EmitArith(sizeErr, ise =>
        {
            // Operand sub-expressions render for the receiver SET (the widest scale, Real only when EVERY receiver is float), as EmitDivide's operands do.
            var opRcv = targets.Count == 1 ? RcvFor(targets[0], ise) : SetRcv(targets, ise);
            NumX ax = num.Render(a, opRcv, keepWide: true), bx = num.Render(b, opRcv, keepWide: true);   // every digit into the product
            if (MaterializesInitialEvaluation(targets)) { ax = Snapshot(ax); bx = Snapshot(bx); }
            foreach (var r in targets)
                GuardedStore(ise, r.Place, r.Rounding, at =>
                    StoreNodes(at, num.Combine(ax, "*", bx, RcvFor(r, ise), outermost: true), r.Rounding));
        });

    public void EmitDivide(IReadOnlyList<Receiver> targets, BoundExpr? dividend, BoundExpr divisor, SizeErrorPhrase? sizeErr)
        => EmitArith(sizeErr, ise =>
        {
            // The SENDERS are identified/evaluated ONCE (ISO §2023:14.9.12.4 GR5 → §2023:14.7.7 GR4 + NOTE 3): with several
            // receivers both operands are materialized, so a receiver that aliases the dividend or the divisor
            // (DIVIDE b INTO a GIVING x a y) cannot poison the quotients stored after it. The DIVISION itself still renders per
            // receiver, at that receiver's scale + ROUNDED mode — equal to rounding the spec's intermediate to each resultant.
            var opRcv = SetRcv(targets, ise);
            // ⛔ BOTH OPERANDS KEEP EVERY DIGIT: a FUNCTION operand whose value is an exact wide intermediate
            // (`FUNCTION ABS (A * A * A)`) reaches FinalQuotient as itself, so the quotient divides the EXACT values.
            NumX divisorX = num.Render(divisor, opRcv, keepWide: true);
            NumX? dividendX = dividend is not null ? num.Render(dividend, opRcv, keepWide: true) : null;
            if (MaterializesInitialEvaluation(targets))
            {
                divisorX = Snapshot(divisorX);
                if (dividendX is { } dx) dividendX = Snapshot(dx);
            }
            foreach (var r in targets)
            {
                // The DIVIDE top-level quotient IS the final transfer to r — outermost, so it rounds at r's scale + ROUNDED mode
                // (§2023:14.9.12.4 / §2023:14.7.4). Each receiver's quotient can raise its OWN size error (a PROHIBITED-inexact at r's
                // scale), guarded per receiver so the raise does not abandon the receivers to its right. INTO-no-GIVING divides the
                // target, read through the receiver as its store identifies it.
                GuardedStore(ise, r.Place, r.Rounding, at =>
                    StoreNodes(at, FinalQuotient(dividendX ?? num.FieldNum(at), divisorX, RcvFor(r, ise)), r.Rounding));
            }
        });

    /// <summary>⛔ THE ONE FORMER OF A DIVIDE QUOTIENT AS THE FINAL TRANSFER INTO A RESULTANT (ISO §2023:14.9.12.4 1) and 5) b) /
    /// 6) b): "The quotient is then formed as specified in General rule 1 and stored in identifier-3 as specified in 14.7.7")
    /// - <c>DIVIDE ... GIVING</c> and <c>DIVIDE ... GIVING ... REMAINDER</c> store the SAME quotient, because both ask this
    /// method, so adding the REMAINDER phrase cannot change what identifier-3 holds. The subsidiary quotient of GR6 c) is derived
    /// FROM this quotient and never the other way round (<see cref="CarriedSubsidiaryQuotient"/>).</summary>
    private NumX FinalQuotient(NumX dividend, NumX divisor, ReceiverContext into) =>
        num.Combine(dividend, "/", divisor, into, outermost: true);

    /// <summary>COMPUTE Format 2 — boolean-compute (ISO §2023:14.9.8): render the boolean RHS ONCE at the §2023:14.9.8.4
    /// GR3 width (the largest boolean ITEM referenced, carried at run time — <see cref="BooleanRenderer.RenderAtItemWidth"/>;
    /// an all-literal expression keeps its own length and the per-receiver store fits it), then store into each
    /// elementary boolean receiver with the §2023:14.6.8.6 left-align / zero-fill / truncate discipline (the string
    /// store, pad '0'; JUSTIFIED honored). A multi-receiver COMPUTE materializes the value once (the
    /// §2023:14.7.7-shaped once-evaluation).</summary>
    public void EmitComputeBoolean(BoundComputeBoolean cb) => Top(() =>
    {
        EmitExpr value = NumericDoors.Text(BooleanRenderer.RenderAtItemWidth(cb.Rhs, num), Text);
        // One evaluation for multiple receivers (a boolean expr can read an item a prior receiver aliases).
        if (cb.Targets.Count > 1)
        {
            var once = NewLocal($"__be{ctx.Names.NextStoreTmp()}", Text);
            Add(B.LocalDecl(once, value));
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
                Add(FillSlice(slice, fill.Bits));
                continue;
            }
            EmitExpr store = replicate && cb.Rhs is BoundBoolAll all && width > 0 ? Str(ReplicateBits(all.Bits, width))
                : width < 0 ? value   // a ref-mod boolean receiver — the slice write fits via SpliceInto (pad '0')
                : B.Call(RuntimeRefs.CobolBool.Store, null, value, Int(width), Flag(t.Item.Justified));
            WritePlace(t, store);
        }
    });

    /// <summary>COMPUTE: the RHS is rendered per receiver (so a quotient is computed at that receiver's scale + mode)
    /// then stored, rounded by the receiver's ROUNDED mode, under the ON SIZE ERROR phrase if any.</summary>
    public void EmitCompute(BoundCompute c)
        => EmitArith(c.SizeError, ise =>
        {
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
                    NumX ax = Snapshot(num.Render(root.Left, rcv, keepWide: true)), bx = Snapshot(num.Render(root.Right, rcv, keepWide: true));
                    foreach (var r in c.Targets)
                        GuardedStore(ise, r.Place, r.Rounding, at =>
                            StoreNodes(at, num.Combine(ax, rootOp, bx, RcvFor(r, ise), outermost: true), r.Rounding));
                    return;
                }
                // An exact WIDE value is snapshotted AS ITSELF and settled per receiver, at that receiver's scale and with its mode.
                NumX v = Snapshot(num.Render(c.Rhs, rcv, keepWide: true));
                foreach (var r in c.Targets)
                    GuardedStore(ise, r.Place, r.Rounding, at =>
                        StoreNodes(at, num.Settle(v, RcvFor(r, ise), outermost: true), r.Rounding));
                return;
            }
            foreach (var r in c.Targets)
            {
                // Single receiver: the RHS's top-level division (if any) IS the final transfer to r — render it outermost so an outermost
                // quotient rounds at r's scale + mode and a nested quotient does not inherit r's mode (§2023:14.7.7 GR3 NOTE 1). A receiver
                // that identifies at run time takes the value materialized first (§2023:14.7.7 GR4; MaterializesInitialEvaluation), and
                // that value is this receiver's final transfer too, so a PROHIBITED-inexact one raises while it is formed, before the
                // store: the rule-7 keep spans both (KeepsOnProhibitedInexact).
                if (MaterializesInitialEvaluation(c.Targets))
                    KeepsOnProhibitedInexact(ise, r.Rounding, () =>
                    {
                        NumX v = Snapshot(num.Render(c.Rhs, RcvFor(r, ise), outermost: true));
                        ReceiverStore(ise, r.Place, at => StoreNodes(at, v, r.Rounding));
                    });
                else
                    GuardedStore(ise, r.Place, r.Rounding, at =>
                        StoreNodes(at, num.Render(c.Rhs, RcvFor(r, ise), outermost: true), r.Rounding));
            }
        });

    /// <summary>A subscript / reference-modifier bound's pre-operation: the expression renders
    /// RECEIVER-LESS — no resultant scale truncates it, a nested quotient keeps its guard digits — and its value
    /// reaches the position intake on its own carrier (<see cref="NumericRenderer.IntakeCarrier"/>), which raises
    /// EC-BOUND-SUBSCRIPT / EC-BOUND-REF-MOD for a non-integer (§2023:8.4.2.3.4 GR1b, §2023:8.4.3.3.4 GR5)c)) and yields the
    /// saturated integer position the integer temporary stores. It rides <see cref="EmitArith"/> with no phrase, so
    /// the expression's own size-error conditions (a zero divisor) keep the arithmetic statements' discipline — all but
    /// COBOL-85's, which is the rule of an ARITHMETIC STATEMENT (§1985:VI.6.4.2 p3) and which a position expression is not.</summary>
    public void EmitPositionValue(BoundPositionValue p)
        => EmitArith(null, arithmeticStatement: false, ise =>
        {
            var (carrier, value) = NumericRenderer.IntakeCarrier(
                num.Render(p.Value, ReceiverContext.None with { Checks = TakenBy(ise) }));
            var use = p.RefMod ? RuntimeRefs.Types.PositionUse_RefMod : RuntimeRefs.Types.PositionUse_Subscript;
            var read = carrier switch
            {
                RuntimeApi.IntegerArgCarrier.Real => B.Call(RuntimeRefs.CobolPosition_1.ValueReal.On(use), null, value.Node),
                RuntimeApi.IntegerArgCarrier.Dec => B.Call(RuntimeRefs.CobolPosition_1.ValueDec.On(use), null, value.Node),
                _ => B.Call(RuntimeRefs.CobolPosition_1.Value.On(use), null, NumValue.Widened(B, value.Node) ?? value.Node, Int(value.Scale)),
            };
            GuardedStore(ise, p.Temp, CobolRounding.Truncation, at => StoreNodes(at, new NumX(read, 0), CobolRounding.Truncation));
        });

    // ── shared services ───────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The <see cref="ReceiverContext"/> a statement with several resultants renders its once-evaluated
    /// operands FOR — <see cref="ReceiverContext.OfSet"/>, the one rule. Each receiver's own final
    /// transfer is <see cref="RcvFor"/>.</summary>
    private ReceiverContext SetRcv(IReadOnlyList<Receiver> targets, bool inSizeError) =>
        ReceiverContext.OfSet(targets.Select(t => t.Place.Item.Pic).ToList(), TakenBy(inSizeError));

    /// <summary>The size error conditions a render FOR the statement being emitted takes: the shape's while the statement's two-phase shape stands
    /// (<paramref name="inSizeError"/>), none in the unchecked fast path.</summary>
    private SizeChecks TakenBy(bool inSizeError) => inSizeError && _scope is { } scope ? scope.Checks : SizeChecks.None;

    /// <summary>The <see cref="ReceiverContext"/> for receiver <paramref name="r"/> (the pure factory replacing the mutable <c>SetTarget</c> context writes).</summary>
    /// <remarks>⛔ <c>FloatEdited</c> is carried because <see cref="ScaleOf"/> gives a FLOATING-POINT
    /// numeric-edited receiver its mask's SIGNIFICAND scale — a working-scale hint, not a scale the ROUNDED
    /// transfer rounds at (that resultant normalizes into the mask instead, D21).</remarks>
    public ReceiverContext RcvFor(Receiver r, bool inSizeError) =>
        ReceiverContext.Of(r.Place.Item.Pic, r.Rounding, r.Rounded, TakenBy(inSizeError));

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
    /// into each receiver's store would re-read its fields after earlier receivers stored.</summary>
    private NumX Snapshot(NumX v)
    {
        var name = $"__ie{ctx.Names.NextStoreTmp()}";
        // Total over the carriers: a float sender is a double, a scaled one an Int128 (the unsigned-wide one a UInt128).
        EmitExpr init = v.Wide || v.Exact || v.Dec || v.Real || v.U ? v.Node : NumValue.Widened(B, v.Node) ?? v.Node;
        var local = NewLocal(name, init.Type);
        Add(B.LocalDecl(local, init));
        return v with { Node = Load(local), WithPrecision = null };   // the snapshot is stored, never re-evaluated through another spelling
    }

    /// <summary>The receiver's working scale: a masked edited receiver's is its MASK's fraction scale (a `.`-pointed
    /// mask has PicInfo.Scale 0 — the point lives in the mask, not in V); a LOCALE-edited or numeric item's is its PIC
    /// scale. The edited landing of the store aligns at it.</summary>
    private static int ScaleOf(Place p) =>
        // The ONE receiver-scale rule (PicInfo.ReceiverScale, shared with MoveEmitter's SenderContext, so a LOCALE item does not fall to pic.Scale = 0).
        p.Item.Pic is { } pic ? pic.ReceiverScale() : 0;

    /// <summary>The most digits a fixed-point value held in a native <c>long</c> has: a store's narrowing (<see cref="NarrowingOf"/>) and a fill's
    /// <c>long</c> constant (<c>ElementaryMoveConverter.AllLiteralNumber</c>, <c>NumericMove</c>) read it.</summary>
    public const int LongDigits = 18;

    /// <summary>⛔ THE ONE rule for how the <c>Int128</c> a store returns reaches the receiver's carrier, read by <see cref="Narrow(EmitBuilder, EmitExpr, DataItem)"/> and by
    /// <c>NumericMove</c>'s nodes (kb/Work PB6872), so the two cannot narrow differently.</summary>
    public static StoreNarrowing NarrowingOf(PicInfo? pic) => pic switch
    {
        { IsUnsignedWideBinary: true } => StoreNarrowing.UnsignedWide,
        { IsUnsignedLongBinary: true } => StoreNarrowing.UnsignedLong,
        { Digits: > LongDigits } => StoreNarrowing.Wide,
        _ => StoreNarrowing.Long,
    };

    /// <summary>Wrap a wide (Int128) stored value for assignment into the receiver's CARRIER type: a ≤18-digit
    /// item stores as native <c>long</c> (the value is already truncated/rounded to the receiver's digits, so the
    /// cast is exact); an unsigned 8-byte BinaryCapacity item casts to its <c>ulong</c> carrier (the stored
    /// residue is in [0, 2^64) — exact); a 16-byte UNSIGNED BinaryCapacity item reinterprets the store's
    /// container BITS as <c>UInt128</c> (<c>CobolNum.WrapBinary</c>'s documented 16-byte contract — kb/Work R10);
    /// a signed 19+-digit item (the 2002+ wide tier) stores the Int128 directly. Keyed on the CARRIER, never the
    /// digit count — the digit-count key is exactly how the F75 fold/storage disagreement shipped.</summary>
    public static EmitExpr Narrow(EmitBuilder b, EmitExpr store, DataItem item) => NarrowingOf(item.Pic) switch
    {
        StoreNarrowing.UnsignedWide => b.Convert(store, new PrimitiveType(Primitive.UInt128), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt128),
        StoreNarrowing.UnsignedLong => b.Convert(store, new PrimitiveType(Primitive.UInt64), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt64),
        StoreNarrowing.Wide => store,
        _ => b.Convert(store, new PrimitiveType(Primitive.Int64), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_Int64),
    };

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
