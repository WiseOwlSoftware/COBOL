// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>
/// ⛔ A BOUND NODE THAT HOLDS OPERANDS ITS SOURCE STATEMENT NEVER WROTE (X3.23-1985 USE FOR DEBUGGING general rule 5: a debugging section
/// runs for a statement that "explicitly references identifier-1"; docs/CONTROL_FLOW_DESIGN.md D20). The binder lowers a written
/// statement into a richer one — it expands MOVE CORRESPONDING into its pairs, it makes the RELATIVE KEY item the key of a START that
/// wrote no KEY phrase, it sends the record area through the implicit move of READ INTO, it reads a condition-name's conditional
/// variable — and each of those operands is in the tree because the statement MEANS it, not because the program SAID it.
/// <para><see cref="BoundReferences"/> reads every operand a node stores and leaves out exactly the ones a node names here, by
/// identity (the node, place or operand object itself), so the answer is the written statement's however the lowering grows.</para>
/// </summary>
public interface IBoundImplicitOperands
{
    /// <summary>The operand objects (a place, an operand node, a pair list) the node holds but its statement did not write.</summary>
    IEnumerable<object> ImplicitOperands { get; }
}

/// <summary>
/// A statement leaf that UNCONDITIONALLY transfers control out of the statement sequence it stands in (GO TO, EXIT PARAGRAPH, EXIT SECTION,
/// EXIT PERFORM, NEXT SENTENCE, STOP RUN, GOBACK, EXIT METHOD): the emitter's <c>Visit</c> for it returns <c>true</c>. A debugging section a
/// statement enclosing it owes AFTER that statement (X3.23-1985 USE FOR DEBUGGING general rules 5 d and 6 c) runs before the transfer
/// (<c>DebugTriggerEmitter.LandBeforeTransfer</c>), because no code after the transfer is reached.
/// <para>A transfer that depends on a run-time fact (GO TO DEPENDING ON, EXIT PROGRAM) is no such leaf: its emitter lands the same sections on the
/// arm that jumps, so the arm that falls through reaches the ordinary after-statement fires.</para>
/// </summary>
public interface IBoundTransfersControl;

/// <summary>⛔ A LAYER OF ONE WRITTEN STATEMENT: a node that is no statement of its own but holds the statement it stands for, with what a bind-time desugar or a check put round it (a
/// hoisted operand evaluation, a receiver's accessors, the scope of enabled checking, an operand's activation landing, a debugging section), or the implicit statements one written
/// statement is made of. A walk that asks something of the written statement goes through every layer by this interface and names a layer only for a policy of its own, so a new layer is
/// covered by declaring it. A statement written inside another (an IF's branch, a PERFORM's body) is no layer.</summary>
public interface IBoundStatementLayer
{
    /// <summary>The statements the layer holds, in the order they are executed.</summary>
    IEnumerable<BoundStatement> Layered();

    /// <summary>The layer with <paramref name="map"/> applied to each statement it holds.</summary>
    BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map);
}

/// <summary>A statement whose conditional phrases (EVALUATE's WHEN matches, SEARCH's WHEN conditions) are each evaluated only when control
/// reaches them. An operand written in a phrase that was not evaluated does not make the statement reference it (X3.23-1985 USE FOR
/// DEBUGGING general rules 5 and 6: "If identifier-1 is specified in a phrase that is not executed or evaluated, the associated debugging
/// section is not executed"), so the planner treats each phrase as a moment of its own and the emitter records which were evaluated.</summary>
public interface IBoundEvaluatedPhrases
{
    /// <summary>The operand node of each phrase (a condition), by phrase index, in the order the statement evaluates them.</summary>
    IReadOnlyList<object> PhraseOperands { get; }
}

/// <summary>A READ or RETURN statement, which delivers a record and then, only when it did, moves it to the INTO receiver. The INTO phrase
/// is conditionally executed (X3.23-1985 USE FOR DEBUGGING general rules 5 and 6: "If identifier-1 is specified in a phrase that is not
/// executed or evaluated, the associated debugging section is not executed"), so the planner treats it as a moment of its own.</summary>
public interface IBoundIntoPhrase
{
    /// <summary>The implicit move of the record area into the INTO receiver, or null when the statement wrote no INTO phrase.</summary>
    BoundMove? IntoMove { get; }
}
