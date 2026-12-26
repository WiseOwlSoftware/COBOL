// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

/// <summary>
/// ⛔ THE OPERAND-EVALUATION WINDOW: the one protocol by which an operand that must run code before
/// its statement (a user-function activation, an inline method invocation, a §2023:15.4 function-bearing subscript's
/// temporary store, an object-property GET) is sequenced: <see cref="Mark"/> both statement-scoped pending lists on
/// entry, then drain only the suffix registered since, either HOISTED in front of the statement (<see cref="Hoist"/>,
/// evaluated exactly once per execution) or ATTACHED to a condition or operand the statement evaluates repeatedly or
/// conditionally (<see cref="AttachPerEvaluation(BoundCondition, PendingMark)"/>, §2023:8.8.4.13 GR2). Every drained
/// step is stamped as an operand evaluation of the statement now binding (<see cref="OperandSteps"/>).
/// <para>Four producers feed the lists (<see cref="UdfBinder"/>, the inline-invocation and property arms of
/// <see cref="PropertyAccessBinder"/>, <see cref="OperandOrder"/>'s subscript temps) and the statement funnel plus the condition,
/// PERFORM, EVALUATE, SEARCH and report binders consume it, so it is owned by none of them: owned by <c>UdfBinder</c> it would read as the function binder's private mechanism,
/// and a property in <c>PERFORM UNTIL P OF S &gt; 3</c> would be fetched once for the whole loop.</para>
/// </summary>
internal sealed class OperandEvaluationWindow(BinderContext ctx, StatementBindContext host)
{
    /// <summary>THIS statement's not-yet-hoisted PRE-ops (statement-scoped: BindStatement marks the count on entry
    /// and drains only its own suffix — the property-op discipline).
    /// <para>⛔ IT IS THE SHARED <see cref="ProcedureBindState.PendingPreOps"/>, NOT A LIST OWNED HERE. A D18
    /// function-bearing subscript registers its §2023:15.4 temp store on the same list while a function's arguments
    /// bind and only ONE list in registration order sequences the store before the activation
    /// that consumes it. Every member below is therefore written against <see cref="BoundStatement"/>, not
    /// <see cref="BoundCallProgram"/>.</para></summary>
    private DrainQueue<BoundStatement> Pending => ctx.Data.Procedure.PendingPreOps;

    /// <summary>The mark of BOTH statement-scoped pending lists at one instant — the pre-op list
    /// (<see cref="ProcedureBindState.PendingPreOps"/>: function activations, inline method invocations, function-bearing
    /// subscript temps) and the object-property op list (<see cref="ProcedureBindState.PropertyOps"/>).</summary>
    internal readonly record struct PendingMark(int PreOps, int PropertyOps);

    /// <summary>The pending-list mark for the host chokepoints (the suffix-drain protocol). ⛔ IT MARKS BOTH LISTS:
    /// a per-evaluation window drains everything that activates while it binds — a function, an
    /// inline invocation AND an object-property GET — so none of the three can be hoisted out of a condition that
    /// is evaluated repeatedly or conditionally. Marking only the pre-op list would fetch a property
    /// reference in <c>PERFORM UNTIL P OF S &gt; 3</c> ONCE for the whole loop.</summary>
    internal PendingMark Mark => new(Pending.Mark(), ctx.Data.Procedure.PropertyOps.Mark());

    /// <summary>⛔ THE ONE DRAIN OF THE PENDING PRE-OP SUFFIX, and the only place the list is mutated on the way
    /// out. Takes everything registered past <paramref name="mark"/> and REMOVES it, so exactly one carrier ends
    /// up owning each activation — the statement hoist, the per-evaluation condition wrapper, or the
    /// per-evaluation operand wrapper. Null when nothing was registered, which is what lets every caller return
    /// its subject UNCHANGED and keeps the generated source byte-identical on the function-free path.
    /// <para>It is one method because the three callers differ ONLY in the node they wrap the drained suffix in;
    /// three copies of the take-and-remove pair is the shape where one of them eventually forgets the remove and
    /// double-activates.</para>
    /// <para>⛔ IT IS ALSO WHERE AN OPERAND-EVALUATION STEP IS STAMPED. Everything it drains
    /// was WRITTEN INSIDE the statement now binding, so every step is marked
    /// <see cref="BoundStatement.OperandEvaluation"/> — an activation (§2023:14.9.33.4 GR2a.2): the applicable statement
    /// is "the statement in which the inline invocation or function invocation was specified") and a §2023:15.4
    /// subscript temporary store alike (GR2 a) 1.: "the one in which the exception condition was raised"; an unmarked
    /// store's size-error landing would write a <c>goto</c> inside a short-circuited operand's lambda,
    /// CS0159, and fall back INTO the statement when hoisted). An <see cref="IProfiledStatement"/> is also given THAT statement's
    /// §2023:7.3.25 checking profile (§2023:14.9.18.4 GR1b) — "if checking for that exception condition is enabled in the
    /// activating runtime element"). The profile cannot wait for <c>EcNameSetBinder.EcWrap</c>'s stamp: a per-evaluation
    /// window's activations live inside a CONDITION or an OPERAND, which that statement-shaped walk never enters,
    /// so without it they would carry an empty profile and every condition they propagated would be discarded.</para></summary>
    private List<BoundStatement>? DrainPending(int mark, List<BoundStatement>? leading = null)
    {
        var taken = leading ?? [];
        if (Pending.AnyAfter(mark)) taken.AddRange(Pending.DrainFrom(mark));
        return taken.Count == 0 ? null : OperandSteps(taken);
    }

    /// <summary>⛔ THE ONE DRAIN OF THE OBJECT-PROPERTY SUFFIX (<see cref="ProcedureBindState.PropertyOps"/>): the
    /// references registered past <paramref name="propertyMark"/>, removed, for <see cref="PropertyAccessBinder"/> to translate into their
    /// accessor steps — the statement's own GET-before / SET-after wrap (<c>PropertyAccessBinder.OoWrapPropertyOps</c>) or a
    /// per-evaluation window's GETs (<c>PropertyAccessBinder.OoDrainPropertyGets</c>). A reference withdrawn because the binder refused it
    /// (<see cref="ProcedureBindState.WithdrawReceiver"/>) is removed and not answered. Null when nothing was registered.</summary>
    internal List<OoPendingPropertyOp>? TakePropertyOps(int propertyMark)
    {
        var ops = ctx.Data.Procedure.PropertyOps;
        return ops.AnyAfter(propertyMark) ? ops.DrainFrom(propertyMark).FindAll(static op => !op.Withdrawn) : null;
    }

    /// <summary>Take the pre-op suffix registered past <paramref name="mark"/> as OPERAND-EVALUATION steps the caller keeps
    /// apart from the statement hoist (<see cref="DrainPending"/>; null when nothing was registered): a per-pair MOVE
    /// CORRESPONDING's identification, re-run before each pair. The object-property list is not drained:
    /// its suffix stays for the statement's own property wrap, which classifies each reference by polarity.</summary>
    internal List<BoundStatement>? TakeOperandSteps(PendingMark mark) => DrainPending(mark.PreOps);

    /// <summary>Forget everything registered past <paramref name="mark"/> on both lists: the operand was bound only to ask a question of it
    /// (the method search of an INVOKE), and the binding that stands registers its own steps.</summary>
    internal void Discard(PendingMark mark)
    {
        if (Pending.AnyAfter(mark.PreOps)) _ = Pending.DrainFrom(mark.PreOps);
        _ = TakePropertyOps(mark.PropertyOps);
    }

    /// <summary>Bind with <paramref name="bind"/> and take what it registered on the pre-op list as its own OPERAND-EVALUATION
    /// steps (<see cref="TakeOperandSteps"/>), the receiver's identification bracket that runs at its store
    /// (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>). A bind that answers null (reported) takes nothing,
    /// and what it registered stays on the list as for any refused operand.</summary>
    internal (T? Value, List<BoundStatement>? Steps) Capture<T>(Func<T?> bind) where T : class
    {
        var mark = Mark;
        return bind() is { } value ? (value, TakeOperandSteps(mark)) : (null, null);
    }

    /// <summary>⛔ THE ONE PLACEMENT OF A HELD VALUE ON THE PENDING LIST (<see cref="SendingValueTemp"/>): run <paramref name="register"/>, then move every pre-op it registered (the
    /// identity copy, and the occurs-depending control-value copy before it when there is one), in their own order, to <paramref name="at"/>, the position the held operand's
    /// evaluation owns, ahead of the pre-ops a LATER operand of the statement registered (§2023:14.6.4's left-to-right order). A later function argument (<c>OperandOrder</c>,
    /// §2023:8.4.3.2.4 GR2) and a MOVE's receiving operand (§2023:14.9.25.4 GR1) are the two such later operands. <see langword="null"/>, or a position at the end, leaves the steps
    /// where they were registered; a hold that answers <see langword="null"/> moves nothing. A step is moved here, not drained: nothing is stamped.</summary>
    internal T? RegisterAt<T>(int? at, Func<T?> register) where T : class
    {
        int mark = Pending.Mark();
        var held = register();
        if (held is not null && at is { } position && position < mark)
            Pending.InsertAt(position, Pending.DrainFrom(mark));
        return held;
    }

    /// <summary>Move the GETs of the object properties a FUNCTION ARGUMENT named since <paramref name="before"/> onto the pre-op
    /// list, at the argument's position (<see cref="OperandOrder.Record"/>): §2023:8.4.3.9.4 GR1's GET precedes
    /// the activation that consumes the argument's temp and follows every argument to its left (§2023:8.4.3.2.4 GR2).</summary>
    internal void PlacePropertyGetsAtArgument(PendingMark before) =>
        Pending.AddRange(host.PropertyAccess.OoDrainPropertyGets(before.PropertyOps));

    /// <summary>⛔ THE ARGUMENT LIST OF A FUNCTION OR OF AN INLINE METHOD INVOCATION IS BOUND: every step registered since <paramref name="mark"/> evaluates one of its arguments, or
    /// the object a method is invoked on (<see cref="BoundStatement.ArgumentEvaluation"/>). Called before the activation itself is registered, so the activation is marked only when
    /// it is in its turn part of an argument. An intrinsic function is a function-identifier too, and registers no step of its own.</summary>
    internal void MarkArgumentSteps(int mark)
    {
        Pending.Change(mark, Pending.Mark() - mark, AsArgument);
    }

    /// <summary><see cref="MarkArgumentSteps"/> of the <paramref name="count"/> steps from <paramref name="position"/> on, which hold the values of a function's arguments. Holding a value
    /// activates nothing, so the one condition such a step can raise is EC-DATA-CONVERSION of the content it reads; where the group cannot enable it nothing is marked.</summary>
    internal void MarkHeldArguments(int position, int count)
    {
        if (ctx.Data.DataConversionChecking) Pending.Change(position, count, AsArgument);
    }

    private static BoundStatement AsArgument(BoundStatement step) => step with { ArgumentEvaluation = true };

    /// <summary>Whether evaluating the operands written under <paramref name="written"/> may run code of the program's: a user-defined
    /// function's activation, with or without the word FUNCTION, an inline method invocation or an object property's method. A routing
    /// question, asked before the operand is bound: it binds nothing and reports nothing.</summary>
    internal bool MayActivate(Antlr4.Runtime.Tree.IParseTree written)
    {
        if (written switch
        {
            Core.InlineMethodInvocationContext => true,
            Core.FunctionCallContext call => host.Intrinsic.SignatureOf(call) is not null,
            Core.DataReferenceContext reference => ctx.Refs.ObjectProperties.IsObjectPropertyReference(reference)
                || (host.Intrinsic.IsKeywordOmittedFunction(reference) && host.Intrinsic.SignatureOf(reference.cobolWord().Start) is not null),
            _ => false,
        }) return true;
        for (int i = 0; i < written.ChildCount; i++) if (MayActivate(written.GetChild(i))) return true;
        return false;
    }

    /// <summary>Stamp <paramref name="taken"/> as OPERAND-EVALUATION steps of the statement now binding (see
    /// <see cref="DrainPending"/>): each step is marked, an activation is given the statement's checking profile, and
    /// the statement's operand-evaluation count grows. The ONE place a step is stamped — also for steps a binder
    /// COPIES rather than drains (a SEARCH's prelude that fixes an enclosing occurrence).</summary>
    internal List<BoundStatement> OperandSteps(List<BoundStatement> taken)
    {
        EcCheckingProfile? profile = null;
        for (int i = 0; i < taken.Count; i++)
        {
            // An identification point (BoundIdentify) is no operand EVALUATION in §2023:14.9.33.4 GR2a's sense: it activates nothing and raises
            // no condition outside the statement's own checking scope, where the emitter always ran it as the statement's first operation.
            // Stamping it would give the statement an activation landing it never had.
            if (taken[i] is BoundIdentify) continue;
            var step = taken[i] with { OperandEvaluation = true };
            if (step is IProfiledStatement a)
            {
                profile ??= host.Statements.StatementLine is { } line ? ctx.EcState.Turn.ProfileAt(line) : EcCheckingProfile.OfEvaluatingStatement;
                step = a.WithCheckingProfile(profile);
            }
            taken[i] = step;
            ctx.Data.Procedure.OperandEvaluations.Advance(ctx.Data.Procedure.OperandEvaluations.Current.Plus(step));
        }
        return taken;
    }

    /// <summary>Drain one per-evaluation window's suffix of BOTH lists (<see cref="Mark"/>): the object-property
    /// GETs first — the statement-level order, where the property wrap is the OUTER sequence — then the pre-ops, in
    /// registration order. A property written in a FUNCTION ARGUMENT is not among those GETs: OperandOrder moved its
    /// GET onto the pre-op list at the argument's position, so it precedes the activation that
    /// consumes its temp and follows every argument to its left (§2023:8.4.3.2.4 GR2).
    /// Every property reference a window drains is a SENDING operand (a condition or an arithmetic expression
    /// has no receiving operand), so each one is a §2023:8.4.3.9.4 GR1 GET (<c>PropertyAccessBinder.OoDrainPropertyGets</c>).
    /// <para>Called directly — not through a wrapper node — by a window whose carrier is no condition and no expression:
    /// a report-section SOURCE identifier and CODE identifier (<c>ReportWriterBinder.PerEvaluation</c>).</para></summary>
    internal List<BoundStatement>? DrainPerEvaluation(PendingMark mark) =>
        DrainPending(mark.PreOps, host.PropertyAccess.OoDrainPropertyGets(mark.PropertyOps));

    /// <summary>Hoist THIS statement's pending function activations (registered while the statement bound)
    /// into the hoisted <see cref="BoundSequence"/>: every activation is a PRE-op — a function-identifier
    /// is never a receiving operand (§2023:8.4.3.2.3 SR1), so unlike property references there is no polarity
    /// classification and no post-ops. Runs INSIDE the property-op wrap at the BindStatement chokepoint; a
    /// property-reference ARGUMENT's GET is not in that wrap but on this list, at its argument's position
    /// (OperandOrder), so it precedes the activation that consumes its temp and follows the
    /// arguments to its left. The hoist is EXACT here: every conditionally- or repeatedly-evaluated window
    /// already drained its own suffix into a per-evaluation <see cref="BoundUdfEvaluated"/> wrapper BEFORE the
    /// statement completed
    /// binding, so what remains pending is evaluated exactly once per statement execution (a plain operand,
    /// a sole IF condition, a TIMES count — §2023:14.9.28.4 GR7, a first-level VARYING FROM — GR13a init, an
    /// EVALUATE subject occurrence).</summary>
    internal BoundStatement Hoist(BoundStatement core, int mark) =>
        DrainPending(mark) is { } taken ? new BoundSequence([.. taken, core]) : core;

    /// <summary>Attach the function activations registered while <paramref name="cond"/> bound (those past
    /// <paramref name="mark"/>) to the condition itself as a per-evaluation <see cref="BoundUdfEvaluated"/>
    /// wrapper — the §2023:8.4.3.2.4 GR1/GR6a "value is determined when the function is referenced at runtime" semantics for a
    /// window the statement evaluates conditionally or repeatedly (§2023:8.8.4.13 GR2). The drained suffix leaves
    /// the pending list, so the statement-level hoist never double-activates them. No pending growth returns
    /// the condition unchanged (zero cost for the UDF-free path).</summary>
    internal BoundCondition AttachPerEvaluation(BoundCondition cond, PendingMark mark) =>
        DrainPerEvaluation(mark) is { } taken ? new BoundUdfEvaluated(taken, cond) : cond;

    /// <summary>The EXPRESSION twin of <see cref="AttachPerEvaluation(BoundCondition, PendingMark)"/>: attach the activations registered
    /// while <paramref name="e"/> bound (those past <paramref name="mark"/>) to the OPERAND as a
    /// <see cref="BoundUdfEvaluatedExpr"/>, for a window the statement evaluates repeatedly — ISO §2023:14.9.28.4
    /// GR12's "item identification … is done each time the content … is used in a setting or augmenting
    /// operation" (§2023:8.4.3.2.4 GR1/GR6a). The drained suffix leaves the pending list, so the statement-level
    /// hoist never double-activates it; no pending growth returns the expression unchanged, so the UDF-free
    /// path costs nothing and the generated source is byte-identical.
    /// <para>⛔ IT IS A CARRIER, NOT A REFUSAL. These two operand positions do not reject the program (COBOL1509)
    /// while the adjacent first-level FROM and the UNTIL condition accept the same construct: a capability limit
    /// must not ship as a diagnostic. The carrier the condition uses serves the augment and
    /// re-initialization sites too.</para></summary>
    internal BoundExpr AttachPerEvaluation(BoundExpr e, PendingMark mark) =>
        DrainPerEvaluation(mark) is { } taken ? new BoundUdfEvaluatedExpr(taken, e) : e;
}
