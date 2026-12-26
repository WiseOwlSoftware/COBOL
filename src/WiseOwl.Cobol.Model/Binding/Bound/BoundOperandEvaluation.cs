// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>⛔ THE STATEMENT AN OPERAND ACTIVATION BELONGS TO — the lowest-level statement whose
/// operands carry a function reference, an inline method invocation or an object-property accessor, wherever in
/// that statement the activation sits: hoisted before it (a <see cref="BoundSequence"/> step), or evaluated
/// per-evaluation inside one of its conditions or operands (<see cref="BoundUdfEvaluated"/> /
/// <see cref="BoundUdfEvaluatedExpr"/>).
/// <para>It is the landing of the transfer ISO §2023:14.9.33.4 GR2 a) 2. and 3. prescribe for a condition that such an
/// activation propagates (§2023:14.9.18.4 GR1b): "for an inline invocation or a function invocation, it is the
/// statement in which the inline invocation or function invocation was specified", and "the lowest level
/// statement, not the containing statement". The activation's pickup cannot express that transfer itself — an
/// expression-position activation runs inside a C# expression, where no <c>goto</c> can leave, and a hoisted one
/// runs BEFORE the statement, where falling through re-enters it — so it throws
/// <c>RaiseResumeSignal</c> and this node catches it: RESUME AT procedure-name transfers (GR3); RESUME AT NEXT
/// STATEMENT continues after <paramref name="Inner"/>.</para>
/// <para>The same landing serves every OTHER operand-evaluation step (<see cref="BoundStatement.OperandEvaluation"/>): a D18 function-bearing subscript's §2023:15.4 temporary store raises EC-SIZE-ZERO-DIVIDE in the
/// statement it was written in (§2023:14.9.33.4 GR2a.1), inside a short-circuited operand's lambda as readily as
/// hoisted before the statement, and NOTE 1 places the RESUME AT NEXT STATEMENT "after the END-IF".</para>
/// <para>Created by <c>StatementBinder.BindStatement</c> exactly when the statement drained an operand-evaluation
/// step, so a statement without one binds byte-identically.</para></summary>
public sealed record BoundActivationSite(BoundStatement Inner) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => [Inner];

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Inner = map(Inner) };

    /// <summary>True when executing the statement evaluates activations written in a clause (<c>EcCheckingProfile.OfEvaluatingStatement</c>): the statement then hands them
    /// <see cref="CheckingProfile"/> at run time.</summary>
    public bool EvaluatesClauses { get; init; }

    /// <summary>True when one of the steps evaluates an argument of a function or a method (<see cref="BoundStatement.ArgumentEvaluation"/>), so that a condition can end
    /// the statement although no procedure of the unit takes it.</summary>
    public bool EvaluatesArguments { get; init; }

    /// <summary>The checking state of the statement (<see cref="IProfiledStatement.CheckingProfile"/>).</summary>
    public WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile CheckingProfile { get; init; } = WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile.None;
}

/// <summary>The steps of ONE receiving operand that run when its statement reaches it, bound to that moment: <paramref name="Open"/> runs immediately before the receiver is accessed, <paramref name="Close"/> immediately after
/// it is stored — and not at all when that store raised a size error. Two kinds of receiver carry such steps
/// (<paramref name="Receiver"/>):
/// <list type="bullet">
///   <item>an OBJECT PROPERTY: Open is identifier-3's evaluation, <paramref name="Fetch"/> the §2023:8.4.3.9.4 GR1 GET (when the
///     statement also READS the property), Close is the GR2 SET (<c>PropertyAccessBinder.OoWrapPropertyOps</c>). GR3 gives the GET to the "sending
///     operations" of a property used both ways, so Fetch runs after Open for an operation that reads the property and not for one that only
///     stores it: the setting operation of a PERFORM VARYING level, whose augmenting operation reads it (§2023:14.9.28.4 GR12, GR13);</item>
///   <item>a data item whose IDENTIFICATION evaluates something — a subscript or reference modifier lowered to a §2023:15.4
///     temporary, a function activation in one: Open is that evaluation, and there is no Close
///     (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>). The statements that identify a receiver as it is stored —
///     §2023:14.9.25.4 GR1 (MOVE), §2023:14.7.7 GR4b (the arithmetic statements), §2023:14.9.39.4 GR2, GR8, GR12, GR14, GR16 and GR20 (SET), the INTO phrase of READ and RETURN
///     (§2023:14.9.30.4 GR4b, §2023:14.9.34.4 GR5b, §1985:XI.4.3.4 GR6b) — would otherwise identify it before the statement
///     ran, at the hoist every other operand's evaluation rides.</item>
/// </list></summary>
public sealed record ReceiverBracket(ReceiverBracketKey Receiver, IReadOnlyList<BoundStatement> Open, IReadOnlyList<BoundStatement> Fetch, IReadOnlyList<BoundStatement> Close);

/// <summary>Which receiving operand a <see cref="ReceiverBracket"/> belongs to — the question the emitter asks of each store
/// (<see cref="Names"/>).</summary>
public closed record ReceiverBracketKey
{
    /// <summary>Is <paramref name="receiver"/>, the place a store is about to write, the operand this key names?</summary>
    public abstract bool Names(Place receiver);

    /// <summary>How the receiver names itself in the emitter's internal-error message.</summary>
    public abstract string Face { get; }
}

/// <summary>An object property's receiver: <paramref name="Temp"/> is the property's compiler temporary, the item the
/// statement's receiver <see cref="Place"/> denotes (whatever reference modification is written on it).</summary>
public sealed record PropertyReceiverKey(DataItem Temp) : ReceiverBracketKey
{
    /// <inheritdoc/>
    public override bool Names(Place receiver) => ReferenceEquals(Temp, receiver.Item);

    /// <inheritdoc/>
    public override string Face => $"the object-property receiver '{Temp.DisplayName}'";
}

/// <summary>A written receiving data reference: <paramref name="Reference"/> is the place the receiving chokepoint resolved,
/// compared by identity, because two references to one item (<c>MOVE X TO T (I), T (FUNCTION F (I))</c>) are identified
/// apart.</summary>
public sealed record WrittenReceiverKey(Place Reference) : ReceiverBracketKey
{
    /// <inheritdoc/>
    public override bool Names(Place receiver) => ReferenceEquals(Reference, receiver);

    /// <inheritdoc/>
    public override string Face => $"the receiver '{Reference.Item.DisplayName}'";
}

/// <summary>⛔ A STATEMENT WHOSE RECEIVING OBJECT PROPERTIES ARE ACCESSED ONE RECEIVER AT A TIME.
/// ISO §2023:14.7.7 GR4b stores the intermediate result "in or combined with and then stored in each single resulting
/// data item in the left-to-right order" and says "Item identification for the receiving data items is done as each
/// data item is accessed"; §2023:14.9.25.4 GR1 identifies each MOVE receiver "immediately before the data is moved to the
/// respective data item". A property receiver is that data item's stand-in (§2023:8.4.3.9.4 GR1–GR3), so its GET belongs
/// just before ITS access and its SET just after ITS store — not around the whole statement, where
/// <c>ADD 1 TO I, BAL OF AR(I)</c> fetched AR(1) and stored AR(2), and <c>ADD 1 TO BAL OF D, BAL OF D</c> fetched
/// the second receiver before the first had stored.
/// <para>The per-receiver steps ride <paramref name="Brackets"/>, not the arithmetic or MOVE node, because they are
/// ACTIVATIONS: <c>EcBinder</c> stamps and queries them through this node exactly as through a
/// <see cref="BoundSequence"/> step, and the emitters that loop over a statement's receivers
/// (<c>ReceiverBracketEmitter.Receive</c>) place them. Created by <c>PropertyAccessBinder.OoWrapPropertyOps</c> for the
/// properties a binder CLAIMED as receivers of such a statement (<c>ProcedureBindState.ClaimInterleavedReceiver</c>), and by
/// <c>StatementBinder.BindStatement</c> for the data-item receivers whose identification the statement performs at their
/// store (<c>ReceivingOperandBinder.ResolveReceivingAtStore</c>); the
/// emitter fails loudly when a claimed bracket is never placed, so a receiver loop that forgets <c>Receive</c> cannot
/// silently drop a GET or a SET.</para></summary>
public sealed record BoundReceiverBrackets(BoundStatement Inner, IReadOnlyList<ReceiverBracket> Brackets) : BoundStatement, IBoundStatementLayer
{
    /// <summary>The steps of the brackets, in source order of the receivers, then the statement: a step evaluates an operand of the statement, as a hoisted step does before it.</summary>
    public IEnumerable<BoundStatement> Layered() => Brackets.SelectMany(b => b.Open.Concat(b.Fetch).Concat(b.Close)).Append(Inner);

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with
    {
        Inner = map(Inner),
        Brackets = [.. Brackets.Select(b => b with { Open = [.. b.Open.Select(map)], Fetch = [.. b.Fetch.Select(map)], Close = [.. b.Close.Select(map)] })],
    };
}
