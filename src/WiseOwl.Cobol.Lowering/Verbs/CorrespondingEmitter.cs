// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The MOVE/ADD/SUBTRACT CORRESPONDING emitter (a collaborator over the per-unit
/// <see cref="EmitContext"/>).</summary>
internal sealed class CorrespondingEmitter(EmitContext ctx, NumericRenderer num, MoveEmitter move, ArithmeticEmitter arith, SizeErrorScope scope, EcState ecState, IStatementSink statements)
{
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>
    /// MOVE/ADD/SUBTRACT CORRESPONDING (ISO §2023:14.7.6): render the bind-time-expanded pairs as the per-pair implied
    /// statements, in declaration order. MOVE pairs are ordinary MOVEs (MOVE GR11 §2023:14.9.25.4, "the same as if
    /// the user had referred to each pair … in separate MOVE statements"), reusing the one MOVE emission path.
    /// ADD/SUBTRACT pairs run inside one statement-level ON SIZE ERROR region (§2023:14.7.6): the shared
    /// <see cref="SizeErrorScope.EmitArith"/> flag latches across the per-pair guarded stores, an erring pair's receiver stays
    /// unchanged while the remaining pairs still execute (§2023:14.7.5), whether the pair erred while its sum was evaluated
    /// or while it was stored, because each pair sits in its own guard, the ON imperative dispatches once after all
    /// pairs complete, and the NOT branch is suppressed when any pair erred, never a per-pair phrase. With no phrase
    /// under EC-SIZE checking, the latched name is assigned per failing pair, so the condition raised after the loop is
    /// the last erring pair's (§2023:14.7.6).
    /// </summary>
    public ImmutableArray<EmitStmt> Emit(BoundCorresponding c)
    {
        if (c.Verb is CorrVerb.Move)
        {
            var hoists = EmitHoists(c.Hoists);
            ImmutableArray<EmitStmt> EmitMovePairs()
            {
                var pairs = ImmutableArray.CreateBuilder<EmitStmt>();
                foreach (var p in c.Pairs)
                {
                    // §1985:VI.6.19.4 GR1/GR2: a COBOL-85 pair identifies the groups afresh, immediately before its move.
                    foreach (var step in c.PairIdentification) pairs.AddRange(statements.EmitStatement(step).Statements);
                    pairs.AddRange(move.Emit(p.Move!));   // Bound with the pair; never null for CorrVerb.Move
                }
                return pairs.ToImmutable();
            }
            return [.. hoists, .. Deferred(EmitMovePairs)];
        }
        // ADD GR3 (§2023:14.9.2.4): target ← target + source. SUBTRACT GR3 (§2023:14.9.44.4): "data items in identifier-4
        // are subtracted from and stored in corresponding items in identifier-5", target ← target − source (GR5's
        // reduction to separate `SUBTRACT a FROM b` statements settles the operand order over the inverted-looking
        // standard-arithmetic print at GR3).
        string op = c.Verb is CorrVerb.Add ? "+" : "-";
        return scope.EmitArith(c.SizeError, ise =>
        {
            var hoists = EmitHoists(c.Hoists);
            var pairs = Deferred(() =>
            {
                // Each pair is one implied statement (§2023:14.9.2.4 GR5 / §2023:14.9.44.4 GR5: "separate ADD statements"),
                // stored through the in-place store an explicit ADD uses, inside its own size-error guard, so a raise
                // in one pair's evaluation leaves the later pairs to run. One rounded-phrase mode for
                // every pair (§2023:14.7.4).
                var stores = ImmutableArray.CreateBuilder<EmitStmt>();
                foreach (var p in c.Pairs)
                {
                    using var arithmetic = p.NativeArithmeticOperation is { } native ? ctx.NativeArithmeticOperation.Push(native) : (Scoped<bool>.RestoreScope?)null;
                    stores.AddRange(arith.StoreInPlace(new Receiver(p.Target, c.Rounding, c.Rounded), op, num.SumOperand(p.Source), ise));
                }
                return stores.ToImmutable();
            });
            return [.. hoists, .. pairs];
        });
    }

    /// <summary>
    /// Run the implied statements inside the §2023:14.7.6 EC-DATA-INCOMPATIBLE deferral region: "For any statement
    /// with the CORRESPONDING phrase, if any of the implied statements would set the EC-DATA-INCOMPATIBLE
    /// exception condition to exist, the EC-DATA-INCOMPATIBLE exception condition is set to exist AFTER ALL OF
    /// THE IMPLIED STATEMENTS ARE COMPLETED."
    /// <para>Without the region a pair-1 raise would abandon pairs 2..n (exactly what that sentence forbids)
    /// because EC-DATA-INCOMPATIBLE is fatal (Table 13) and the per-pair sending reads raise inline. The runtime
    /// latches the first detail instead; the region is left in a <c>finally</c> so an unrelated fatal still exits
    /// it, and the deferred raise is emitted after the try so it can never displace an exception already in
    /// flight. The shape is §2023:14.7.6's SIZE ERROR paragraph's: one latching flag, one dispatch after all pairs.</para>
    /// <para>Emitted only when EC-DATA-INCOMPATIBLE checking is enabled for this statement, with checking off
    /// no pair can raise, so the region would be pure overhead and the pairs are emitted without it.</para>
    /// <para>The region is emit-tree nodes (<see cref="DeferralRegion"/>): the implied statements <paramref name="emitPairs"/> returns are the
    /// <c>try</c>'s body (ADD and SUBTRACT CORRESPONDING's pairs are the arithmetic family's).</para>
    /// </summary>
    private ImmutableArray<EmitStmt> Deferred(Func<ImmutableArray<EmitStmt>> emitPairs)
    {
        if (!ecState.Checks("EC-DATA-INCOMPATIBLE")) return emitPairs();
        string pending = PendingName(ctx.Names.Ordinal(NameSequence.Exception));
        var tree = ctx.RequiredTree("CorrespondingEmitter");
        return DeferralRegion(tree.Builder, pending, emitPairs());
    }

    /// <summary>The §2023:14.7.6 GR6 deferral region as MOVE statement nodes (a CORRESPONDING statement is the Move family's, <c>EmitFamilies</c>): a
    /// <c>string</c> local named <paramref name="pendingName"/> that latches the first deferred detail, <c>ExceptionEngine.DataIncompatibleDeferBegin</c>, the implied statements
    /// <paramref name="pairs"/> in a <c>try</c> whose <c>finally</c> leaves the region (<c>DataIncompatibleDeferEnd</c>), and one raise after it when a detail was latched
    /// (<c>RaiseIfEnabled</c>, behind the <c>brtrue</c> null test the text's <c>is not null</c> compiles to).</summary>
    private static ImmutableArray<EmitStmt> DeferralRegion(EmitBuilder b, string pendingName, ImmutableArray<EmitStmt> pairs)
    {
        using var family = b.Family(EmitFamily.Move);
        var pending = b.NewLocal(pendingName, Text);
        return
        [
            b.LocalDecl(pending, b.Constant(Text, null)),
            b.Do(b.Call(RuntimeRefs.ExceptionEngine.DataIncompatibleDeferBegin, RunUnitNodes.Exceptions(b))),
            b.Try(b.Block(pairs), [], b.Block(b.Do(b.Store(b.LocalAt(pending), b.Call(RuntimeRefs.ExceptionEngine.DataIncompatibleDeferEnd, RunUnitNodes.Exceptions(b)))))),
            b.If(b.IsNull(b.Load(b.LocalAt(pending)), negated: true),
                b.Block(b.Do(CheckingScopeEmitter.RaiseIfEnabled(b, CheckedCondition.DataIncompatible, b.Load(b.LocalAt(pending)))))),
        ];
    }

    /// <summary>The name of the local that latches a CORRESPONDING statement's deferred EC-DATA-INCOMPATIBLE detail, from the unit's exception-check number.</summary>
    private static string PendingName(int id) => NameStems.CorrespondingIncompatible.At(id);

    /// <summary>Anchor each group operand once before the first pair (none for a 1985 MOVE, whose binder hoists nothing: §1985:VI.6.19.4 GR1) (§2023:14.7.6, all item identification, including
    /// the group operands' subscripts, is done at the start of the statement, not per implied statement): a
    /// <c>ref var</c> local aliases a member-path group (evaluating the ref-returning table-subscript accessor
    /// (<c>At</c>) exactly once, so the alias is a true lvalue the pair stores write through). A REDEFINES view group and a group in a
    /// dynamic-capacity table are identified by the statement's <c>BoundIdentify</c> step and need no alias. Each local is an emit-tree node (<see cref="GroupMove.Anchor"/>),
    /// declared to the unit's <c>PlaceTree</c> so the pairs rooted at it build as nodes too.</summary>
    private ImmutableArray<EmitStmt> EmitHoists(IReadOnlyList<CorrespondingHoist> hoists) => [.. hoists.Select(h => GroupMove.Anchor(ctx, h))];
}
