// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The arithmetic family as emit-tree nodes (ADD, SUBTRACT, MULTIPLY, DIVIDE, COMPUTE, boolean COMPUTE and a position value).
/// Every statement is built through <see cref="EmitBuilder"/> over <see cref="NumericRenderer"/>'s nodes: the receivers' stores
/// (<see cref="NumericStoreEmitter"/>) and the two-phase ON SIZE ERROR shape (<see cref="SizeErrorScope"/>); DIVIDE ... REMAINDER is <see cref="DivideRemainderEmitter"/>'s,
/// which asks this emitter's <see cref="FinalQuotient"/> and <see cref="Snapshot"/>. Every member returns the statements it builds, in the order they execute,
/// and a member that also answers a value gives it through an <c>out</c> parameter (<see cref="Snapshot"/>); the statements another emitter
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

    // ── the locals and small nodes ────────────────────────────────────────────────────────────────────────────────────────────

    private Local NewLocal(string name, EmitType type) => B.NewLocal(name, type);
    private EmitExpr Load(Local local) => B.Load(B.LocalAt(local));
    private EmitExpr Int(int value) => B.Constant(new PrimitiveType(Primitive.Int32), value);
    private EmitExpr Flag(bool value) => B.Constant(Bool, value);

    // ── the statements ────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The in-place sum (ADD TO, SUBTRACT FROM): each receiver ← receiver <paramref name="op"/> Σoperands, with every digit of both
    /// (<see cref="NumericRenderer.Sum"/>, <see cref="NumericRenderer.SumInto(Place, string, NumX, in ReceiverContext)"/>).</summary>
    public ImmutableArray<EmitStmt> EmitSumInPlace(IReadOnlyList<Receiver> targets, string op, IReadOnlyList<BoundExpr> operands, SizeErrorPhrase? sizeErr) =>
        EmitInPlace(targets, op, (ise, run) => InitialSum(targets, operands, NumericRenderer.Total, _ => ReceiverContext.None with { Checks = scope.TakenBy(ise) }, run), sizeErr);

    /// <summary>MULTIPLY BY without GIVING: each receiver ← receiver × <paramref name="operand"/>.
    /// Kept exact: a FUNCTION operand of an exact wide value (`MULTIPLY FUNCTION ABS (A * A * A) BY R`) reaches the
    /// receiver's Combine as itself, which settles it once at the final transfer, as MULTIPLY ... GIVING and COMPUTE do.</summary>
    public ImmutableArray<EmitStmt> EmitMultiplyInPlace(IReadOnlyList<Receiver> targets, BoundExpr operand, SizeErrorPhrase? sizeErr) =>
        EmitInPlace(targets, "*", (ise, run) =>
        {
            NumX value = num.Render(operand, ReceiverContext.None with { Checks = scope.TakenBy(ise) }, keepWide: true);
            if (MaterializesInitialEvaluation(targets)) run.Add(Snapshot(value, out value));
            return _ => value;
        }, sizeErr);

    /// <summary>The initial evaluation of an ADD or SUBTRACT statement: <paramref name="form"/> of <paramref name="operands"/>, formed for the family of the resultants
    /// (<see cref="SumResultants"/>) and, for a floating-point one, by whether its usage is a standard one (<see cref="NumericLanes.Sum"/>). The answer
    /// gives each resultant its value. The operands are evaluated once. Where the resultants are of several families the sum is formed for each of them, before the first resultant is
    /// stored (§2023:14.7.7 GR4), so what one resultant takes does not depend on the others.</summary>
    /// <param name="targets">The resultants, in the order written.</param>
    /// <param name="operands">The operands the statement adds, in the order written.</param>
    /// <param name="form">Forms the sum of the operands, or what the statement makes of it.</param>
    /// <param name="contextOf">The context the sum is formed in for a set of resultants.</param>
    /// <param name="run">Takes the steps that evaluate the operands and hold the values.</param>
    private Func<Receiver, NumX> InitialSum(IReadOnlyList<Receiver> targets, IReadOnlyList<BoundExpr> operands, NumericRenderer.SumForm form,
        Func<IReadOnlyList<Receiver>, ReceiverContext> contextOf, ImmutableArray<EmitStmt>.Builder run)
    {
        // An operand that is a function of an operation has a value for each context the resultants give it (DependsOnResultant); every other has one.
        bool byContext = operands.Any(o => num.DependsOnResultant(o, scaleOnly: false));
        (SumResultants Resultants, bool StandardFloat, ReceiverContext Context) KindOf(Receiver r) =>
            (FamilyOf(r).Resultants, FamilyOf(r).StandardFloat, byContext ? contextOf([r]) : default);
        var families = targets.GroupBy(KindOf).Select(g => (Kind: g.Key, Targets: g.ToList())).ToList();
        if (families.Count == 1)
        {
            NumX value = num.Sum(operands, form, contextOf(targets), families[0].Kind.Resultants);
            // The operand sum is the one initial evaluation (ISO §2023:14.7.7 GR4 + NOTE 3): with several receivers it
            // must be materialized, or a receiver that aliases an operand (ADD A TO B A C) would poison the
            // receivers stored after it when the inlined expression re-reads the field, and with one receiver that
            // identifies at run time it is materialized too, so the operands are evaluated before the receiver is
            // read or identified (MaterializesInitialEvaluation).
            if (MaterializesInitialEvaluation(targets)) run.Add(Snapshot(value, out value));
            return _ => value;
        }
        using var once = num.EvaluateOperandsOnce();
        NumX[] sums = [.. families.Select(f => num.Sum(operands, form, contextOf(f.Targets), f.Kind.Resultants))];
        run.AddRange(once.Steps(sums));
        for (int i = 0; i < sums.Length; i++)
        {
            run.Add(Snapshot(sums[i], out var sum));
            sums[i] = sum;
        }
        var formed = families.Select((f, i) => (f.Kind, Sum: sums[i])).ToDictionary(f => f.Kind, f => f.Sum);
        return r => formed[KindOf(r)];
    }

    /// <summary>The family of a resultant, and whether its usage is a standard floating-point one.</summary>
    private static (SumResultants Resultants, bool StandardFloat) FamilyOf(Receiver r) => r.Place.Item.Pic switch
    {
        { IsFloat: true } pic => (SumResultants.BinaryFloat, pic.FloatContentKind == FloatKind.Standard),
        { IsFloatEdited: true } => (SumResultants.FloatEdited, false),
        _ => (SumResultants.FixedPoint, false),
    };

    /// <summary>In-place arithmetic: each receiver ← receiver op the value <paramref name="initial"/> gives it, rounded by the receiver's ROUNDED mode
    /// (ISO §2023:14.7.4), under the statement's ON SIZE ERROR phrase if any. The initial evaluation itself is
    /// independent of the receivers (§2023:14.7.7 GR4: it precedes any receiver's involvement): <see cref="ReceiverContext.None"/>.</summary>
    private ImmutableArray<EmitStmt> EmitInPlace(IReadOnlyList<Receiver> targets, string op,
        Func<bool, ImmutableArray<EmitStmt>.Builder, Func<Receiver, NumX>> initial, SizeErrorPhrase? sizeErr)
        => scope.EmitArith(sizeErr, ise =>
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            var valueFor = initial(ise, run);
            // Each receiver's FieldNum read is also a sending reference (A = A + value; §2023:14.6.13.2 NOTE 2), so a
            // non-finite float receiver is caught by its CobolFloat.Sending wrap. With several float receivers under
            // EC-DATA-NOT-FINITE checking a later receiver's non-finite read raises after earlier receivers already stored,
            // which is observable only under USE-F3 + RESUME NEXT STATEMENT, where a fatal-EC-interrupted statement leaves
            // undefined results anyway (§2023:14.6.13.1.3).
            foreach (var r in targets) run.AddRange(StoreInPlaceCore(r, op, valueFor(r), ise));
            return run.ToImmutable();
        });

    /// <summary>One in-place resultant (<c>receiver ← receiver op value</c>) computed and stored inside its own
    /// size-error guard (<see cref="SizeErrorScope.GuardedStore"/>). The one shape of the in-place store, asked by
    /// <see cref="EmitInPlace"/> per receiver and by <see cref="CorrespondingEmitter.Emit"/> per corresponding pair.
    /// <para>The combine is the final transfer to the receiver: outermost, so a MULTIPLY BY product past the carrier rounds
    /// once at the receiver's scale with its mode (<see cref="NumericRenderer.Combine"/>); a sum is <see cref="NumericRenderer.SumInto(Place, string, NumX, in ReceiverContext)"/>'s.</para>
    /// <para>A CORRESPONDING pair is a separate statement, so it gets the separate statement's store.
    /// ISO §2023:14.9.2.4 GR5 (and §2023:14.9.44.4 GR5 for SUBTRACT): "The results are the same as if the user had referred to each
    /// pair of corresponding identifiers in separate ADD statements", and §2023:14.7.6 runs the SIZE ERROR imperative "after
    /// all of the implied statements are completed". The CORRESPONDING emitter therefore guards each pair
    /// separately, so a raise while one pair's sum is evaluated (a binary64 sum past the range, EC-SIZE-OVERFLOW) cannot
    /// abandon a later pair.</para></summary>
    public ImmutableArray<EmitStmt> StoreInPlace(Receiver r, string op, NumX value, bool inSizeError) => Entry(() => StoreInPlaceCore(r, op, value, inSizeError));

    private ImmutableArray<EmitStmt> StoreInPlaceCore(Receiver r, string op, NumX value, bool inSizeError)
        => scope.GuardedStore(inSizeError, r.Place, r.Rounding, at =>
            store.StoreNodes(at, op == "*"
                ? num.Combine(num.FieldNum(at), op, value, RcvFor(r, inSizeError), outermost: true)
                : num.SumInto(at, op, value, RcvFor(r, inSizeError)), r.Rounding));

    /// <summary>ADD and SUBTRACT GIVING: <paramref name="form"/> of <paramref name="operands"/> is computed once for the receiver set (<see cref="InitialSum"/>) and stored
    /// into each receiver, rounded by that receiver's own ROUNDED mode (ISO §2023:14.7.5 rule 4, one value, stored left-to-right into each resultant).</summary>
    public ImmutableArray<EmitStmt> EmitSumGiving(IReadOnlyList<Receiver> targets, IReadOnlyList<BoundExpr> operands, NumericRenderer.SumForm form, SizeErrorPhrase? sizeErr)
        => scope.EmitArith(sizeErr, ise =>
        {
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            // The RHS is computed for the whole receiver set (the widest receiver scale, Real only when every
            // receiver is float), the §2023:14.7.7 GR4 one-initial-evaluation shape. The float-quantization headroom is the
            // most CONSTRAINING receiver's (the widest integer part) since one rendered value has to land in all of them.
            var valueFor = InitialSum(targets, operands, form, set => SetRcv(set, ise), run);
            // Each store is that receiver's final transfer, settled for it as COMPUTE's several-receiver form settles: under
            // standard arithmetic a standard intermediate data item "being moved to a resultant-identifier for which the ROUNDED
            // phrase has not been specified" is rounded to 31 digits first (§2002:8.8.1.3.1.3 situation 3).
            foreach (var r in targets)
                run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at => store.StoreNodes(at, num.Settle(valueFor(r), RcvFor(r, ise), outermost: true), r.Rounding)));
            return run.ToImmutable();
        });

    /// <summary><c>MULTIPLY a BY b GIVING r…</c> (ISO §2023:14.9.26): the product is each receiver's final transfer, so (like the
    /// quotient of <see cref="EmitDivide"/>) it renders per receiver at that receiver's scale and ROUNDED mode
    /// (<see cref="NumericRenderer.Multiply"/>'s outermost arm), from operands that are identified and evaluated once
    /// (§2023:14.7.7 GR4 + NOTE 3), materialized with several receivers so a receiver that aliases an operand cannot poison
    /// the products stored after it.</summary>
    public ImmutableArray<EmitStmt> EmitMultiplyGiving(IReadOnlyList<Receiver> targets, BoundExpr a, BoundExpr b, SizeErrorPhrase? sizeErr)
        => scope.EmitArith(sizeErr, ise =>
        {
            if (targets.Count > 1) return EmitFinalOperation(targets, a, '*', b, rightFirst: false, ise);
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            var r = targets[0];
            run.AddRange(OperandsInOrder(a, b, rightFirst: false, RcvFor(r, ise), out var ax, out var bx));   // every digit into the product
            if (MaterializesInitialEvaluation(targets)) { run.Add(Snapshot(ax, out ax)); run.Add(Snapshot(bx, out bx)); }
            run.AddRange(SizeErrorOfInitialEvaluation(targets, ax, '*', bx, ise));
            run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                store.StoreNodes(at, num.Combine(ax, "*", bx, RcvFor(r, ise), outermost: true), r.Rounding)));
            return run.ToImmutable();
        });

    /// <summary>DIVIDE INTO (<paramref name="dividend"/> null: each receiver is one) and the GIVING forms, whose operands are evaluated in the order written:
    /// <paramref name="divisorFirst"/> is the INTO form's.</summary>
    public ImmutableArray<EmitStmt> EmitDivide(IReadOnlyList<Receiver> targets, BoundExpr? dividend, BoundExpr divisor, bool divisorFirst, SizeErrorPhrase? sizeErr)
        => scope.EmitArith(sizeErr, ise =>
        {
            if (dividend is not null && targets.Count > 1) return EmitFinalOperation(targets, dividend, '/', divisor, divisorFirst, ise);
            var run = ImmutableArray.CreateBuilder<EmitStmt>();
            // The senders are identified/evaluated once (ISO §2023:14.9.12.4 GR5 → §2023:14.7.7 GR4 + NOTE 3): with several
            // receivers both operands are materialized, so a receiver that aliases the dividend or the divisor
            // (DIVIDE b INTO a GIVING x a y) cannot poison the quotients stored after it. The DIVISION itself still renders per
            // receiver, at that receiver's scale + ROUNDED mode: equal to rounding the spec's intermediate to each resultant.
            var opRcv = SetRcv(targets, ise);
            // Both operands keep every digit: a FUNCTION operand whose value is an exact wide intermediate
            // (`FUNCTION ABS (A * A * A)`) reaches FinalQuotient as itself, so the quotient divides the exact values.
            NumX divisorX;
            NumX? dividendX = null;
            if (dividend is null)
            {
                divisorX = num.Render(divisor, opRcv, keepWide: true);
                if (MaterializesInitialEvaluation(targets)) run.Add(Snapshot(divisorX, out divisorX));
            }
            else
            {
                run.AddRange(OperandsInOrder(dividend, divisor, divisorFirst, opRcv, out var dividendRead, out divisorX));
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
                // The DIVIDE top-level quotient is the final transfer to r: outermost, so it rounds at r's scale + ROUNDED mode
                // (§2023:14.9.12.4 / §2023:14.7.4). Each receiver's quotient can raise its own size error (a PROHIBITED-inexact at r's
                // scale), guarded per receiver so the raise does not abandon the receivers to its right. INTO-no-GIVING divides the
                // target, read through the receiver as its store identifies it.
                run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                    store.StoreNodes(at, FinalQuotient(dividendX ?? num.FieldNum(at), divisorX, RcvFor(r, ise)), r.Rounding)));
            }
            return run.ToImmutable();
        });

    /// <summary>A product or a quotient stored in several resultants: MULTIPLY and DIVIDE with GIVING, and a COMPUTE whose expression is one. The operation is each resultant's
    /// final transfer, rendered at that resultant's scale and ROUNDED mode from operands that are identified and evaluated once and materialized (§2023:14.7.7 GR4 + NOTE 3).
    /// The operands keep every digit: an exact wide one (a nested product past the Int128 carrier) is held as itself and the operation's own arm takes it exact.</summary>
    /// <param name="targets">The resultants, in the order written.</param>
    /// <param name="left">The multiplicand or the dividend.</param>
    /// <param name="op"><c>*</c> or <c>/</c>.</param>
    /// <param name="right">The multiplier or the divisor.</param>
    /// <param name="rightFirst">The right operand is the one written first (DIVIDE INTO).</param>
    /// <param name="ise">Whether the statement handles a size error, by its ON SIZE ERROR phrase or by checking.</param>
    private ImmutableArray<EmitStmt> EmitFinalOperation(IReadOnlyList<Receiver> targets, BoundExpr left, char op, BoundExpr right, bool rightFirst, bool ise)
    {
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        Func<Receiver, (NumX Left, NumX Right)> operandsOf;
        if (FormedByKind(targets, rightFirst ? [right, left] : [left, right], ise, run) is { } formed)
        {
            operandsOf = r => formed(r).Values is var v && rightFirst ? (v[1], v[0]) : (v[0], v[1]);
            foreach (var kind in targets.GroupBy(r => formed(r).Set))
                run.AddRange(SizeErrorOfInitialEvaluation([.. kind], operandsOf(kind.First()).Left, op, operandsOf(kind.First()).Right, ise));
        }
        else
        {
            run.AddRange(OperandsInOrder(left, right, rightFirst, SetRcv(targets, ise), out var x, out var y));
            run.Add(Snapshot(x, out x));
            run.Add(Snapshot(y, out y));
            run.AddRange(SizeErrorOfInitialEvaluation(targets, x, op, y, ise));
            var operands = (x, y);
            operandsOf = _ => operands;
        }
        foreach (var r in targets)
        {
            var (x, y) = operandsOf(r);
            run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                store.StoreNodes(at, num.Combine(x, op.ToString(), y, RcvFor(r, ise), outermost: true), r.Rounding)));
        }
        return run.ToImmutable();
    }

    /// <summary>The <paramref name="parts"/> of a statement's initial evaluation, given in the order written, formed for each kind of its resultants: fixed-point,
    /// floating-point edited and binary floating-point (<see cref="FamilyOf"/>), and fixed-point ones of different scales where a quotient reads the scale. Null
    /// where the resultants are of one kind or no part depends on it (<see cref="NumericRenderer.DependsOnResultant"/>). The operands are evaluated once,
    /// and every part of every kind is formed from them and held before the first resultant is stored (§2023:14.7.7 GR4). The value of the expression is the one
    /// "stored … into each data item referenced by identifier-1" (§2023:14.9.8.4 GR2), and native arithmetic forms it by a technique that the resultant chooses
    /// (docs/conformance DOC-A.1-123): each takes what it takes where it stands alone, so no resultant changes another's.</summary>
    private Func<Receiver, (ReceiverContext Set, NumX[] Values)>? FormedByKind(IReadOnlyList<Receiver> targets, BoundExpr[] parts, bool ise, ImmutableArray<EmitStmt>.Builder run)
    {
        bool byKind = parts.Any(p => num.DependsOnResultant(p, scaleOnly: false));
        bool byScale = parts.Any(p => num.DependsOnResultant(p, scaleOnly: true));
        if (!byKind) return null;
        (SumResultants, int) KindOf(Receiver r) =>
            (FamilyOf(r).Resultants, byScale && FamilyOf(r).Resultants == SumResultants.FixedPoint ? RcvFor(r, ise).Scale : 0);
        var kinds = targets.GroupBy(KindOf).ToList();
        if (kinds.Count == 1) return null;
        using var once = num.EvaluateOperandsOnce();
        var sets = kinds.ConvertAll(k => SetRcv([.. k], ise));
        NumX[] values = [.. sets.SelectMany(set => parts.Select(p => num.Render(p, set, keepWide: true)))];
        run.AddRange(once.Steps(values));
        for (int i = 0; i < values.Length; i++)
        {
            run.Add(Snapshot(values[i], out var held));
            values[i] = held;
        }
        var formed = kinds.Select((k, i) => (k.Key, Value: (sets[i], values.AsSpan(i * parts.Length, parts.Length).ToArray()))).ToDictionary(k => k.Key, k => k.Value);
        return r => formed[KindOf(r)];
    }

    /// <summary>The two operands of a statement's product or quotient, rendered in the order written (<paramref name="rightFirst"/>: the right one is written first, as DIVIDE
    /// INTO's divisor is). The statements that read them evaluate the left and then the right; the answer is the steps that evaluate an operand before that, where a program can
    /// tell (<see cref="OperandUnit"/>).</summary>
    internal ImmutableArray<EmitStmt> OperandsInOrder(BoundExpr left, BoundExpr right, bool rightFirst, in ReceiverContext rcv, out NumX leftX, out NumX rightX)
    {
        using var unit = num.OpenUnit();
        if (rightFirst)
        {
            rightX = num.Render(right, rcv, keepWide: true);
            leftX = num.Render(left, rcv, keepWide: true);
        }
        else
        {
            leftX = num.Render(left, rcv, keepWide: true);
            rightX = num.Render(right, rcv, keepWide: true);
        }
        return unit.Steps(ref leftX, ref rightX);
    }

    /// <summary>The one former of a DIVIDE quotient as the final transfer into a resultant (ISO §2023:14.9.12.4 1) and 5) b) /
    /// 6) b): "The quotient is then formed as specified in General rule 1 and stored in identifier-3 as specified in 14.7.7")
    /// - <c>DIVIDE ... GIVING</c> and <c>DIVIDE ... GIVING ... REMAINDER</c> store the same quotient, because both ask this
    /// method, so adding the REMAINDER phrase cannot change what identifier-3 holds. The subsidiary quotient of GR6 c) is derived
    /// from this quotient and never the other way round (<c>DivideRemainderEmitter.CarriedSubsidiaryQuotient</c>).</summary>
    internal NumX FinalQuotient(NumX dividend, NumX divisor, ReceiverContext into) =>
        num.Combine(dividend, "/", divisor, into, outermost: true);

    /// <summary>COMPUTE Format 2: boolean-compute (ISO §2023:14.9.8): render the boolean RHS once at the length
    /// §2023:8.8.2 GR9 and GR10 give it, which is the one §2023:14.9.8.4 GR3 states (<see cref="BooleanRenderer.Node"/>), then store into each
    /// elementary boolean receiver with the §2023:14.6.8.6 left-align / zero-fill / truncate discipline (the string
    /// store, pad '0'; JUSTIFIED honored). A multi-receiver COMPUTE materializes the value once (the
    /// §2023:14.7.7-shaped once-evaluation).</summary>
    public ImmutableArray<EmitStmt> EmitComputeBoolean(BoundComputeBoolean cb) => Entry(() =>
    {
        var run = ImmutableArray.CreateBuilder<EmitStmt>();
        EmitExpr value = BooleanRenderer.Node(cb.Rhs, num);
        // One evaluation for multiple receivers (a boolean expr can read an item a prior receiver aliases), ahead of what identifies any receiver
        // (§2023:14.7.7 GR4a before GR4b).
        if (cb.Targets.Count > 1 || cb.Targets.Any(brackets.HasBrackets))
        {
            var once = NewLocal(ctx.Names.Next(NameStems.BothOperandsImage), Text);
            run.Add(B.LocalDecl(once, value));
            value = Load(once);
        }
        foreach (var t in cb.Targets)
        {
            // OperandPic: a GROUP-USAGE BIT receiver's store width is its as-if PICTURE 1(m) length (§2023:13.18.29.4 GR1b).
            int width = t is RefModPlace ? -1 : t.Item.OperandPic?.Length ?? 0;
            EmitExpr store = width < 0 ? value   // a ref-mod boolean receiver: the slice write fits via SpliceInto (pad '0')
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
                // One initial evaluation (§2023:14.7.7 GR4 + NOTE 3), materialized: every receiver stores from the temp with its own ROUNDED mode. Its
                // operands are evaluated once. An expression whose value depends on the kind of the receiver is formed for each kind there is (FormedByKind).
                // A product or quotient at the root of the RHS is each receiver's final transfer, so it renders per
                // receiver like MULTIPLY GIVING's and DIVIDE GIVING's, from operands that are still evaluated once: a root quotient
                // rendered once for the set would be truncated at the widest fixed receiver's scale plus guard digits.
                if (c.Rhs is BoundBinary { Op: '*' or '/' } root)
                    return EmitFinalOperation(c.Targets, root.Left, root.Op, root.Right, rightFirst: false, ise);
                if (FormedByKind(c.Targets, [c.Rhs], ise, run) is { } formed)
                {
                    foreach (var r in c.Targets)
                        run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                            store.StoreNodes(at, num.SettleOfSet(formed(r).Values[0], c.Rhs, formed(r).Set, RcvFor(r, ise)), r.Rounding)));
                    return run.ToImmutable();
                }
                var rcv = SetRcv(c.Targets, ise);
                // An exact wide value is snapshotted as itself and settled per receiver, at that receiver's scale and with its mode.
                run.Add(Snapshot(num.Render(c.Rhs, rcv, keepWide: true), out var v));
                foreach (var r in c.Targets)
                    run.AddRange(scope.GuardedStore(ise, r.Place, r.Rounding, at =>
                        store.StoreNodes(at, num.SettleOfSet(v, c.Rhs, rcv, RcvFor(r, ise)), r.Rounding)));
                return run.ToImmutable();
            }
            foreach (var r in c.Targets)
            {
                // Single receiver: the RHS's top-level division (if any) is the final transfer to r, render it outermost so an outermost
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
    /// receiver-less (no resultant scale truncates it, a nested quotient keeps its guard digits) and its value
    /// reaches the position intake on its own carrier (<see cref="NumericRenderer.IntakeCarrier"/>), which raises
    /// EC-BOUND-SUBSCRIPT / EC-BOUND-REF-MOD for a non-integer (§2023:8.4.2.3.4 GR1b, §2023:8.4.3.3.4 GR5)c)) and yields the
    /// saturated integer position the integer temporary stores. It is built through <see cref="SizeErrorScope.EmitArith"/> with no
    /// phrase, so the expression's own size-error conditions (a zero divisor) are handled as in the arithmetic statements,
    /// except for COBOL-85's rule, which is stated of an arithmetic statement (§1985:VI.6.4.2 p3), and a position expression is not one.</summary>
    public ImmutableArray<EmitStmt> EmitPositionValue(BoundPositionValue p)
        => scope.EmitArith(null, ise =>
        {
            var value = NumericRenderer.IntakeCarrier(
                num.Render(p.Value, ReceiverContext.None with { Checks = scope.TakenBy(ise) }));
            var use = p.RefMod ? RuntimeRefs.Types.PositionUse_RefMod : RuntimeRefs.Types.PositionUse_Subscript;
            var read = value.Carrier switch
            {
                Binary64Carrier => B.Call(RuntimeRefs.CobolPosition_1.ValueReal.On(use), null, value.Node),
                SdidiCarrier => B.Call(RuntimeRefs.CobolPosition_1.ValueDec.On(use), null, value.Node),
                _ => B.Call(RuntimeRefs.CobolPosition_1.Value.On(use), null, NumValue.Widened(B, value.Node) ?? value.Node, Int(value.Scale)),
            };
            return scope.GuardedStore(ise, p.Temp, CobolRounding.Truncation, at => store.StoreNodes(at, new NumX(read, 0), CobolRounding.Truncation));
        }, arithmeticStatement: false);

    // ── shared services ───────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The <see cref="ReceiverContext"/> a statement with several resultants renders its once-evaluated
    /// operands for: <see cref="ReceiverContext.OfSet"/>, the one rule. Each receiver's own final
    /// transfer is <see cref="RcvFor"/>.</summary>
    private ReceiverContext SetRcv(IReadOnlyList<Receiver> targets, bool inSizeError) =>
        ReceiverContext.OfSet(targets.Select(t => t.Place.Item.Pic).ToList(), scope.TakenBy(inSizeError));

    /// <summary>The <see cref="ReceiverContext"/> for receiver <paramref name="r"/>, built without mutating any shared state.</summary>
    /// <remarks><c>FloatEdited</c> is carried because <see cref="NumericStoreEmitter.ScaleOf"/> gives a floating-point
    /// numeric-edited receiver its mask's significand scale: a working-scale hint, not a scale the ROUNDED
    /// transfer rounds at (that resultant normalizes into the mask instead).</remarks>
    public ReceiverContext RcvFor(Receiver r, bool inSizeError) =>
        ReceiverContext.Of(r.Place.Item.Pic, r.Rounding, r.Rounded, scope.TakenBy(inSizeError), underflowIsSizeError: null);

    /// <summary>The size error of a product or quotient of the initial evaluation, met where that evaluation ends, before the first receiver is identified. The operation itself is
    /// formed at each receiver's scale, so without this its zero divisor, or its result past the range of a floating-point intermediate, would be met after that receiver's
    /// identification. Nothing where no program can tell.</summary>
    private ImmutableArray<EmitStmt> SizeErrorOfInitialEvaluation(IReadOnlyList<Receiver> targets, NumX left, char op, NumX right, bool inSizeError)
    {
        if (!scope.IdentificationIsObservable(targets)) return [];
        if (left.Carrier is Binary64Carrier or SdidiCarrier || right.Carrier is Binary64Carrier or SdidiCarrier)
            return [Snapshot(num.Combine(left, op.ToString(), right, SetRcv(targets, inSizeError), keepWide: true), out _)];
        // a product of the fixed-point carriers is exact
        if (op != '/') return [];
        var test = right.Carrier switch
        {
            WideCarrier => RuntimeRefs.CobolSizeError.RequireDivisor_CobolWide,
            ExactCarrier => RuntimeRefs.CobolSizeError.RequireDivisor_CobolExact,
            UnsignedWideCarrier => RuntimeRefs.CobolSizeError.RequireDivisor_UInt128,
            ScaledCarrier => RuntimeRefs.CobolSizeError.RequireDivisor_Int128,
            Binary64Carrier or SdidiCarrier => throw new InvalidOperationException("the divisor of a carried quotient is tested where the quotient is formed"),
        };
        return [B.Do(B.Call(test, null, NumValue.Widened(B, right.Node) ?? right.Node))];
    }

    /// <summary>Is the initial evaluation materialized before the first receiver is stored? ISO §2023:14.7.7 GR4 orders an
    /// arithmetic statement: a) "The initial evaluation of the statement is done and the result of this operation is placed
    /// in an intermediate data item", then b) "Item identification for the receiving data items is done as each data item is
    /// accessed unless it was already done in step a". Two things make the order observable, and either one materializes:
    /// more than one receiver (NOTE 3, a receiver that shares storage with a sender must not change the value the receivers
    /// after it store), and a receiver that identifies at run time
    /// (<see cref="ItemIdentification.IdentifiesAtRunTime(Place)"/>): a store evaluates the receiver's address first, so
    /// without materializing, <c>COMPUTE N(I) = FUNCTION NUMVAL(X(1:L))</c> would range-test I before the reference modifier and select
    /// EC-BOUND-SUBSCRIPT, where §2023:14.9.49.4 GR11 selects the first condition in the order of evaluation.</summary>
    private static bool MaterializesInitialEvaluation(IReadOnlyList<Receiver> targets) =>
        targets.Count > 1 || ItemIdentification.IdentifiesAtRunTime(targets[0].Place);

    /// <summary>Materialize a rendered sender/initial-evaluation into a local (ISO §2023:14.7.7 GR4 + NOTE 3,
    /// one initial evaluation; results independent of sender/receiver storage overlap). Inlining the expression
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
}
