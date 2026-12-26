// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The state procedure binding keeps that is no fact at all,
/// in the three shapes the data pipeline has no word for. It is not part of <see cref="DataBindState"/>:
/// a value slice is frozen when its phase ends and a fact set only grows, and each of these changes and changes back
/// while one phase, ProcedureBound, walks the statements in order.
/// <list type="bullet">
/// <item>A scoped override (<see cref="Scoped{T}"/>): for example <see cref="Options"/>, the unit's OPTIONS model, which a method's
/// own OPTIONS paragraph overrides for that method's sentences (ISO §2023:11.9.4 GR1); also <see cref="ShowsValues"/>,
/// <see cref="NativeArithmeticOperation"/> and <see cref="StatementReach"/>.</item>
/// <item>An ordered drain queue (<see cref="DrainQueue{T}"/>): <see cref="PendingPreOps"/>, <see cref="PropertyOps"/> and
/// <see cref="ReceiverIdentifications"/>, statement-scoped. A statement marks the queue when it starts binding and takes only the
/// entries registered after its mark, so a reference in an IF condition belongs to the IF, not to an arm that binds
/// later.</item>
/// <item>A scope cursor (<see cref="Cursor{T}"/>): <see cref="OperandEvaluations"/>, entered at zero per statement;
/// <see cref="ActiveMethodScope"/>, entered per procedure-table entry; <see cref="TemporaryOwner"/>; and
/// <see cref="ActiveClauseSubject"/>, entered per data description entry whose clause binds.</item>
/// </list>
/// Each unit's <see cref="DataBinder"/> holds one, because the statement walk, the reference resolver and the binder's
/// own name lookup all reach it through the unit's binder (a class's methods bind through their half's binder).
/// </summary>
internal sealed class ProcedureBindState
{
    private int _identifiedOperands;

    /// <summary>The next ordinal of the unit's <see cref="StatementLocalRole.IdentifiedOperand"/> locals (<c>OperandIdentification</c>).</summary>
    public int NextIdentifiedOperand() => _identifiedOperands++;

    private int _heldValues;

    /// <summary>The next ordinal of the unit's held values (<c>BoundHeldValue</c>, <c>SendingValueTemp.Hold</c>).</summary>
    public int NextHeldValue() => _heldValues++;

    /// <summary>True while the operands of a statement that shows a function's value (DISPLAY) or the arguments of a function that measures one
    /// (LENGTH, BYTE-LENGTH) bind: a value held there is read as text (<c>BoundHeldValue.AsText</c>).</summary>
    public Scoped<bool> ShowsValues { get; } = new();

    /// <summary>The OPTIONS model the statement now binding is governed by: the unit's own (<see cref="ConfigurationSlice.Options"/>,
    /// the root the reader passes to <see cref="Scoped{T}.Over"/>), or, while a method's sentences bind, the method's own
    /// OPTIONS model pushed over it
    /// (<c>ProcedureDivisionBinder.BindMethodRoster</c>; §2023:11.9.4 GR1). Read per statement: the default rounding
    /// (<c>LiteralOperandBinder</c>) and the arithmetic mode (<c>IntrinsicBinder</c>, <c>SetBinder</c>).</summary>
    public Scoped<OptionsModel> Options { get; } = new();

    /// <summary>Whether the statement or operation now binding is evaluated by native arithmetic under ARITHMETIC IS STANDARD:
    /// pushed by <c>StatementBinder.BindStatement</c> around each statement of a source element whose
    /// arithmetic is STANDARD, and inside it by <c>BinderContext.InOperationArithmetic</c> around each operation of its own,
    /// and read only through <see cref="InForce"/>.</summary>
    public Scoped<bool> NativeArithmeticOperation { get; } = new();

    /// <summary>What checking can be enabled for at the statement being bound (<c>TurnState.ReachAt</c>), over the unit's own answer for a clause, which is
    /// the group's (<c>UnitChecking.Reach</c>). Pushed by <c>StatementBinder.BindStatement</c> in a group that can enable something.</summary>
    public Scoped<CheckingReach> StatementReach { get; } = new();

    /// <summary>The OPTIONS model in force for the statement now binding over the unit's <paramref name="root"/>: the pushed
    /// method model, with native arithmetic in force for the statement or operation now binding when it is native
    /// (<see cref="OptionsModel.InForce"/>, §2002:8.8.1.3).</summary>
    public OptionsModel InForce(OptionsModel root) => Options.Over(root).InForce(NativeArithmeticOperation.Over(false));

    /// <summary>The one statement-scoped pending pre-op queue: every activation that must run before the carrying
    /// statement, in registration order. Its clients register here:
    /// <list type="bullet">
    ///   <item>a user-defined function activation (<c>UdfBinder</c>, ISO §2023:8.4.3.2.4 GR1, the caller-side
    ///         <c>BoundCallProgram</c> into the result temp), and an inline method invocation (§2023:8.4.3.4.4 GR1);</item>
    ///   <item>a function-bearing subscript or reference-modifier segment's §2023:15.4 temporary store
    ///         (<c>StatementSite.BindPositionTemporary</c>);</item>
    ///   <item>a function argument's held value and its object-property GETs, placed at the argument's position by
    ///         <c>OperandOrder</c> (§2023:8.4.3.2.4 GR2).</item>
    /// </list>
    /// <para>One queue, not two, is a correctness requirement: the two kinds interleave. A
    /// function subscript inside a user-function argument, <c>FUNCTION F(W-E(FUNCTION INTEGER(3)))</c>, registers the
    /// subscript temp while F's arguments bind and F's activation after, so only a single queue in registration order
    /// puts the store before the activation that consumes it.</para>
    /// <para>Both kinds are unconditional pre-ops with identical hoist rules, because §2023:8.4.3.2.3 SR1 makes a
    /// function-identifier a non-receiving operand, so unlike <see cref="PropertyOps"/> there is no store-polarity
    /// classification and there are no post-ops. <c>OperandEvaluationWindow.Mark</c> is the mark of the mark-on-entry /
    /// drain-own-suffix protocol at the <c>BindStatement</c> chokepoint, and it covers both queues.</para></summary>
    public DrainQueue<Bound.BoundStatement> PendingPreOps { get; } = new();

    /// <summary>The unit's un-drained object-property reference ops (§2023:8.4.3.9): statement-scoped like
    /// <see cref="PendingPreOps"/>, and drained by <c>PropertyAccessBinder.OoWrapPropertyOps</c> into the GET before and the SET after
    /// the statement that names the property.</summary>
    public DrainQueue<OoPendingPropertyOp> PropertyOps { get; } = new();

    /// <summary>The identifications of the receiving data references the statement now binding identifies as it stores each one:
    /// what a receiver's subscripts and reference modifiers registered on <see cref="PendingPreOps"/> while it
    /// resolved, taken off that queue by <c>ReceivingOperandBinder.ResolveReceivingAtStore</c> so it is not hoisted before the
    /// statement, each keyed on the receiver's place. Statement-scoped like the two queues above, and drained by
    /// <c>StatementBinder.BindStatement</c> into the statement's <see cref="Bound.BoundReceiverBrackets"/>, which the emitter
    /// opens at that receiver's store.</summary>
    public DrainQueue<Bound.ReceiverBracket> ReceiverIdentifications { get; } = new();

    /// <summary>How many operand-evaluation steps (<see cref="Bound.BoundStatement.OperandEvaluation"/>, a function
    /// reference, an inline method invocation, an object-property accessor, a §2023:15.4 function-bearing subscript's temporary
    /// store) the statement now binding has drained so far, the test
    /// <c>StatementBinder.BindStatement</c> uses to wrap that statement in its <c>BoundActivationSite</c>. Entered at zero
    /// around each statement, so a nested statement's activations count toward the nested statement only (§2023:14.9.33.4 GR2
    /// a) 3.: "the lowest level statement, not the containing statement").</summary>
    public Cursor<OperandEvaluationCount> OperandEvaluations { get; } = new(default);

    /// <summary>The name scope of the method whose statements are currently being bound: entered per procedure-table entry
    /// by <c>BinderContext.EnterMethodScope</c>; null while binding program-, object- or factory-level code. A data-name
    /// lookup made while it is entered answers from the method first (§2023:11.7.4 GR5); the storage-claim resolution
    /// (<c>PtrBindBasedAndAddressablesPass.ResolveStorageClaimHead</c>) enters it for the one method whose names it resolves.</summary>
    public Cursor<OoMethodDataScope?> ActiveMethodScope { get; } = new(null);

    /// <summary>Whose activation holds the compiler temporaries now being made (<c>CompilerTemps.Create</c>): the list of the method whose
    /// statements are being bound (<see cref="OoMethodBinding.Temporaries"/>), or of the clause operand whose evaluation the steps being bound
    /// are (<see cref="PositionEvaluated.Temporaries"/>), each a local of the code that runs them; null for a program or a function, whose
    /// class instance is its activation, so a field of it already belongs to one activation. It is not <see cref="ActiveMethodScope"/>:
    /// a clause of an object's item that a method's statement evaluates (VALIDATE) sees the object's names and runs in the method.</summary>
    public Cursor<List<DataItem>?> TemporaryOwner { get; } = new(null);

    /// <summary>The subject of the data description entry whose clause is currently being bound (<see cref="DataBinder.EnterEntryClauseOf"/>); null
    /// while a statement binds. A data-name lookup made while it is entered takes the names of the groups above the subject as implicit
    /// qualifiers (§2023:8.4.2.2.1 SR5; <c>SymbolTable.IdentifyDataName</c>).</summary>
    public Cursor<DataItem?> ActiveClauseSubject { get; } = new(null);

    /// <summary>The one claim a receiver-placing binder makes: each of <paramref name="receivers"/> is a
    /// receiving operand of a statement whose emitter places each receiver's accessors itself where the statement identifies
    /// and stores it (<c>ReceiverBracketEmitter.Identify / Receive / Settle</c>). When it is an object-property reference
    /// this marks the pending op, so <c>PropertyAccessBinder.OoWrapPropertyOps</c> brackets it per receiver; any other place (and a
    /// null, an absent phrase) is none of this method's business.
    /// The claim and the emitter's <c>Receive</c> are one contract: a claimed property whose bracket the emitter never
    /// places fails the compilation (<c>ReceiverBracketEmitter.Emit</c>).</summary>
    public void ClaimInterleavedReceiver(params IEnumerable<Place?> receivers)
    {
        foreach (var receiver in receivers)
            if (receiver is not null)
                foreach (var op in PropertyOps.Since(0))
                    if (ReferenceEquals(op.Temp, receiver.Item)) { op.Interleaved = true; break; }
    }

    /// <summary>The binder refused <paramref name="receiver"/>, reported why and binds the rest of the statement without it. An object-property
    /// reference then stands in no operand of the bound statement, so its polarity cannot be read there
    /// (<c>BoundStores.StoreKindOf</c> would answer a sending item, §2023:8.4.3.9.3 SR3, of an operand written to receive), and
    /// <c>OperandEvaluationWindow.TakePropertyOps</c> leaves it out.</summary>
    public void WithdrawReceiver(Place receiver)
    {
        foreach (var op in PropertyOps.Since(0))
            if (ReferenceEquals(op.Temp, receiver.Item)) { op.Withdrawn = true; break; }
    }
}

/// <summary>What a statement's operands evaluate (<see cref="ProcedureBindState.OperandEvaluations"/>).</summary>
/// <param name="Steps">How many operand-evaluation steps.</param>
/// <param name="OfClauses">Whether some are written in a clause of an item, file or report the statement refers to, and so carry no checking state of their own
/// (<see cref="Bound.BoundActivationSite.EvaluatesClauses"/>).</param>
/// <param name="OfArguments">Whether one of them evaluates an argument (<see cref="Bound.BoundActivationSite.EvaluatesArguments"/>).</param>
public readonly record struct OperandEvaluationCount(int Steps, bool OfClauses, bool OfArguments)
{
    /// <summary>The count with <paramref name="steps"/> more steps of the statement's own operands.</summary>
    public OperandEvaluationCount Plus(int steps) => this with { Steps = Steps + steps };

    /// <summary>The count with <paramref name="step"/> more.</summary>
    public OperandEvaluationCount Plus(Bound.BoundStatement step) => this with { Steps = Steps + 1, OfArguments = OfArguments || step.ArgumentEvaluation };

    /// <summary>The count with the steps of one clause more.</summary>
    public OperandEvaluationCount PlusClause() => this with { Steps = Steps + 1, OfClauses = true };
}
