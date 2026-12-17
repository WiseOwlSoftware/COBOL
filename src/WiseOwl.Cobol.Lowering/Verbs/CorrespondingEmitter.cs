// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The MOVE/ADD/SUBTRACT CORRESPONDING emitter (P7 Step 9c — a real collaborator over the per-unit
/// <see cref="EmitContext"/>, extracted from the CSharpEmitter partial of the same name).</summary>
internal sealed class CorrespondingEmitter(EmitContext ctx, NumericRenderer num, MoveEmitter move, ArithmeticEmitter arith, EcEmitter ec, IStatementSink statements)
{
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>
    /// MOVE/ADD/SUBTRACT CORRESPONDING (ISO §2023:14.7.6): render the bind-time-expanded pairs as the per-pair implied
    /// statements, in D1 declaration order. MOVE pairs are ordinary MOVEs (MOVE GR11 §2023:14.9.25.4 — "the same as if
    /// the user had referred to each pair … in separate MOVE statements"), reusing the one MOVE emission path.
    /// ADD/SUBTRACT pairs run inside ONE statement-level ON SIZE ERROR region (§2023:14.7.6): the shared
    /// <c>EmitArith</c> flag latches across the per-pair guarded stores, an erring pair's receiver stays
    /// UNCHANGED while the remaining pairs still execute (§2023:14.7.5) — whether the pair erred while its sum was evaluated
    /// or while it was stored, because each pair sits in its own guard — the ON imperative dispatches ONCE after all
    /// pairs complete, and the NOT branch is suppressed when any pair erred — never a per-pair phrase. With no phrase
    /// under EC-SIZE checking, the latched name is assigned per failing pair, so the condition raised after the loop is
    /// the LAST erring pair's (§2023:14.7.6).
    /// </summary>
    public void Emit(BoundCorresponding c)
    {
        if (c.Verb is CorrVerb.Move)
        {
            EmitHoists(c.Hoists);
            void EmitMovePairs()
            {
                foreach (var p in c.Pairs)
                {
                    // §1985:VI.6.19.4 GR1/GR2: a COBOL-85 pair identifies the groups afresh, immediately before its move.
                    foreach (var step in c.PairIdentification) statements.EmitStatement(step);
                    move.Emit(p.Move!);   // BOUND with the pair; never null for CorrVerb.Move
                }
            }
            Deferred(EmitMovePairs);
            return;
        }
        // ADD GR3 (§2023:14.9.2.4): target ← target + source. SUBTRACT GR3 (§2023:14.9.44.4): "data items in identifier-4
        // are subtracted from and stored in corresponding items in identifier-5" — target ← target − source (GR5's
        // reduction to separate `SUBTRACT a FROM b` statements settles the operand order over the inverted-looking
        // standard-arithmetic print at GR3).
        string op = c.Verb is CorrVerb.Add ? "+" : "-";
        arith.EmitArith(c.SizeError, ise =>
        {
            EmitHoists(c.Hoists);
            Deferred(() =>
            {
                // Each pair is ONE implied statement (§2023:14.9.2.4 GR5 / §2023:14.9.44.4 GR5: "separate ADD statements"),
                // stored through the in-place store an explicit ADD uses, inside its own size-error guard, so a raise
                // in one pair's evaluation leaves the later pairs to run. ONE rounded-phrase mode for
                // every pair (§2023:14.7.4).
                foreach (var p in c.Pairs)
                    arith.StoreInPlace(new Receiver(p.Target, c.Rounding, c.Rounded), op, num.FieldNum(p.Source), ise);
            });
        });
    }

    /// <summary>
    /// Run the implied statements inside the §2023:14.7.6 EC-DATA-INCOMPATIBLE DEFERRAL region: "For any statement
    /// with the CORRESPONDING phrase, if any of the implied statements would set the EC-DATA-INCOMPATIBLE
    /// exception condition to exist, the EC-DATA-INCOMPATIBLE exception condition is set to exist AFTER ALL OF
    /// THE IMPLIED STATEMENTS ARE COMPLETED."
    /// <para>Without the region a pair-1 raise would abandon pairs 2..n — exactly what that sentence forbids —
    /// because EC-DATA-INCOMPATIBLE is fatal (Table 13) and the per-pair sending reads raise inline. The runtime
    /// LATCHES the first detail instead; the region is left in a <c>finally</c> so an unrelated fatal still exits
    /// it, and the deferred raise is emitted AFTER the try so it can never displace an exception already in
    /// flight. The shape is §2023:14.7.6's SIZE ERROR paragraph's: one latching flag, one dispatch after all pairs.</para>
    /// <para>Emitted only when EC-DATA-INCOMPATIBLE checking is enabled for this statement — with checking off
    /// no pair can raise, so the region would be pure overhead and the output stays byte-identical.</para>
    /// <para>⛔ THE REGION IS EMIT-TREE NODES (kb/Work PB6894; <see cref="DeferralRegion"/>) wherever the unit lowers a tree: the implied statements are recorded as a run
    /// (<see cref="CodeWriter.OpenStatements"/>) and are the <c>try</c>'s body, their nodes when every one is a node and otherwise the one hatch of their text
    /// (<see cref="CodeWriter.StatementRun.CloseAsNodes"/>), until each pair's shape converts (kb/Work PB6894's lines; ADD and SUBTRACT CORRESPONDING's pairs are the
    /// arithmetic family's text). The text below is the region of a unit that lowers no tree.</para>
    /// </summary>
    private void Deferred(Action emitPairs)
    {
        if (!ec.Enabled("EC-DATA-INCOMPATIBLE")) { emitPairs(); return; }
        var w = ctx.Writer;
        string pending = PendingName(ctx.Names.NextEc());
        if (ctx.Tree is { } tree)
        {
            foreach (var statement in DeferralRegion(tree.Builder, pending, StatementDoor.Capture(w, tree.Builder, emitPairs))) w.Node(statement);
            return;
        }
        DeferredText(pending, emitPairs);
    }

    /// <summary>⛔ A DOOR (kb/Work PB6906 decision 9, PB6939; <see cref="EmitFamilies.Doors"/>): the deferral region as text, for a unit that lowers no tree. It belongs to no
    /// family until such units lower one.</summary>
    private void DeferredText(string pending, Action emitPairs)
    {
        var w = ctx.Writer;
        w.Line($"string? {pending} = null;");
        w.Line($"{RuntimeApi.Access.ExceptionStateDataIncompatibleDeferBegin}();");
        using (w.Block("try")) emitPairs();
        w.Line($"finally {{ {pending} = {RuntimeApi.Access.ExceptionStateDataIncompatibleDeferEnd}(); }}");
        w.Line($"if ({pending} is not null) {RuntimeApi.Access.ExceptionStateDataIncompatibleError}({pending});");
    }

    /// <summary>⛔ THE §2023:14.7.6 GR6 DEFERRAL REGION AS MOVE STATEMENT NODES (kb/Work PB6894; a CORRESPONDING statement is the Move family's, <c>EmitFamilies</c>): a
    /// <c>string</c> local named <paramref name="pendingName"/> that latches the first deferred detail, <c>ExceptionState.DataIncompatibleDeferBegin</c>, the implied statements
    /// <paramref name="pairs"/> in a <c>try</c> whose <c>finally</c> leaves the region (<c>DataIncompatibleDeferEnd</c>), and one raise after it when a detail was latched
    /// (<c>DataIncompatibleError</c>, behind the <c>brtrue</c> null test the text's <c>is not null</c> compiles to).</summary>
    private static ImmutableArray<EmitStmt> DeferralRegion(EmitBuilder b, string pendingName, ImmutableArray<EmitStmt> pairs)
    {
        using var family = b.Family(EmitFamily.Move);
        var pending = b.NewLocal(pendingName, Text);
        return
        [
            b.LocalDecl(pending, b.Constant(Text, null)),
            b.Do(b.Call(RuntimeRefs.ExceptionState.DataIncompatibleDeferBegin, null)),
            b.Try(b.Block(pairs), [], b.Block(b.Do(b.Store(b.LocalAt(pending), b.Call(RuntimeRefs.ExceptionState.DataIncompatibleDeferEnd, null))))),
            b.If(b.IsNull(b.Load(b.LocalAt(pending)), negated: true),
                b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.DataIncompatibleError, null, b.Load(b.LocalAt(pending)))))),
        ];
    }

    /// <summary>The name of the local that latches a CORRESPONDING statement's deferred EC-DATA-INCOMPATIBLE detail, from the unit's exception-check number.</summary>
    private static string PendingName(int id) => $"__corrInc{id}";

    /// <summary>Anchor each group operand ONCE before the first pair (none for a 1985 MOVE, whose binder hoists nothing: §1985:VI.6.19.4 GR1) (§2023:14.7.6 — all item identification, including
    /// the group operands' subscripts, is done at the START of the statement, not per implied statement): a
    /// <c>ref var</c> local aliases a member-path group (evaluating the ref-returning table-subscript accessor
    /// (<c>At</c>) exactly once, so the alias is a true lvalue the pair stores write through); a
    /// <c>long</c> local pins a Tier-B REDEFINES view group's computed window offset. The <c>ref</c> local is an emit-tree node (<see cref="GroupMove.TryAnchor"/>,
    /// kb/Work PB6873), declared to the unit's <c>PlaceTree</c> so the pairs rooted at it build as nodes too; a view's offset and a group with no tree keep their text.</summary>
    private void EmitHoists(IReadOnlyList<CorrespondingHoist> hoists)
    {
        foreach (var h in hoists)
        {
            if (GroupMove.TryAnchor(ctx, h, out var anchor))
            {
                ctx.Writer.Node(anchor);
                continue;
            }
            HoistText(h);
        }
    }

    /// <summary>⛔ A DOOR (kb/Work PB6906 decision 9, PB6939; <see cref="EmitFamilies.Doors"/>): a hoist <see cref="GroupMove.TryAnchor"/> does not build (a view's offset, a
    /// group with no tree), as text. It belongs to no family until those places convert.</summary>
    private void HoistText(CorrespondingHoist h) =>
        ctx.Writer.Line(h switch
        {
            { RefGroup: { } g } => $"ref var {LocalNames.Of(h.Local)} = ref {PlaceRenderer.Read(g)};",
            { ViewOffset: { } offset } => $"long {LocalNames.Of(h.Local)} = (long)({PositionRenderer.Render(offset)});",
            _ => throw new System.InvalidOperationException(
                $"CorrespondingHoist '{LocalNames.Of(h.Local)}' sets neither RefGroup nor ViewOffset — exactly one is set by construction"),
        });
}
