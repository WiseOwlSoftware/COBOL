// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;


/// <summary>The carried subject + relational operator for abbreviated combined relation conditions (ISO §2023:8.8.4.12).
/// In a paren-free sequence of relations joined by AND/OR/XOR, a succeeding relation may omit the subject (operator
/// stated, e.g. the <c>&lt; C</c> in <c>A &gt; B OR &lt; C</c>) or the subject and operator (a bare operand, e.g.
/// <c>A = B AND C</c> ≡ <c>A = C</c>). GR1 inserts the last stated subject and the last stated operator.
/// <see cref="Subject"/> is set only by a fully-stated relation; <see cref="Op"/> by a full or an abbreviated
/// relation. A complete non-relational simple condition (class / sign / condition-name / parenthesized) terminates
/// the insertion. Threaded left-to-right (source order) as a mutable holder.</summary>
internal sealed class AbbrevCarry
{
    /// <summary>The last stated subject as its own relation reads it, or null when no insertion is in flight
    /// (<see cref="StateSubject"/> sets it; <see cref="InsertedSubject"/> answers the operand a later relation reads).</summary>
    public BoundOperand? Subject { get; private set; }
    /// <summary>Binds the stated subject again, for a subject whose evaluation activates something; null when a second read of
    /// <see cref="Subject"/> is the same evaluation, or when the subject has one value for the whole statement (an EVALUATE
    /// selection subject, §2023:14.9.13.4 GR3).</summary>
    private System.Func<BoundOperand>? _evaluateAgain;
    /// <summary>The operand <see cref="Subject"/> was bound from, as written: the stated relation's left operand, or the
    /// EVALUATE selection subject a relational partial-expression splices in (null for a boolean-expression subject, or an
    /// address-identifier, which is no value operand). Recorded against every object the subject is inserted before
    /// (<see cref="ResolvedOperands.RecordInsertedSubject"/>), so a post-bind reader of a written relation reads the subject this binder
    /// inserted and never carries the abbreviation a second time.</summary>
    public Core.ValueOperandContext? SubjectNode { get; private set; }
    public RelationalOperator? Op;
    /// <summary>ISO §2023:14.9.13.3 SR8: the EVALUATE selection subject that the leftmost, elided portion of a
    /// partial-expression is spliced from ("condition-2 is the conditional expression that results from
    /// preceding partial-expression-1 by the selection subject"). Null in every ordinary condition context,
    /// and consumed (set back to null) by the one leading <c>partialComparison</c> that reads it, because
    /// SR5 elides the leftmost portion only: everything after it is an ordinary §2023:8.8.4.12 tail already
    /// served by <see cref="Subject"/>. Deliberately not cleared by <see cref="Reset"/>, which models the
    /// abbreviation terminating mid-sequence: a thing that cannot have happened before the leading
    /// portion is bound.</summary>
    public AbbreviatedConditionBinder.PartialSubjectOperand? PartialSubject;
    /// <summary>ISO §2023:8.8.4.12.3 SR1, "Relation-condition-1 shall not be a boolean relation condition": the
    /// relation the sequence's abbreviations would inherit from (the last stated relation, §2023:8.8.4.12.4 GR1) involves
    /// operands of class boolean (§2023:8.8.4.2.1, "A relation condition involving operands of class boolean is a
    /// boolean relation condition"), so no succeeding relation may be abbreviated after it. It is a property of
    /// the relation's category, set where the carry is seeded, never a by-product of which parse path bound the
    /// relation (<c>B1 = B2 OR &lt;&gt; B3</c> rides the ordinary comparison arm and would be silently
    /// expanded). Cleared, like the subject and the operator, when a complete non-relational simple condition
    /// ends the insertion.</summary>
    public bool BooleanRelation;
    /// <summary>The operands of the condition that a rule of the statement's own format refused before the condition binds, each with
    /// its report made or its cause reported at an entry (<c>SearchAllFormat2Rules.Check</c>, whose Format 2 admits less than
    /// §2023:8.8.4 does). Such an operand is not bound: a second report of it would cite the rule of another format. Empty for every condition
    /// whose operands §2023:8.8.4 alone governs, and not cleared by <see cref="Reset"/>.</summary>
    public IReadOnlySet<Antlr4.Runtime.ParserRuleContext> RefusedOperands { get; init; } = System.Collections.Frozen.FrozenSet<Antlr4.Runtime.ParserRuleContext>.Empty;
    public void Reset() { StateSubject(null, null, null); Op = null; BooleanRelation = false; }

    /// <summary>Record the subject a relation states. <paramref name="evaluateAgain"/> is given when binding it registered
    /// operand-evaluation steps (<see cref="_evaluateAgain"/>).</summary>
    public void StateSubject(BoundOperand? subject, Core.ValueOperandContext? node, System.Func<BoundOperand>? evaluateAgain)
    {
        Subject = subject;
        SubjectNode = node;
        _evaluateAgain = evaluateAgain;
    }

    /// <summary>The operand a relation that omits its subject compares: the effect is "as if the last preceding stated subject
    /// were inserted in place of the omitted subject" (ISO §2023:8.8.4.12.4 GR1), and a function has its value established "if and
    /// when the conditions containing them are evaluated" (§2023:8.8.4.13 GR2), so a subject that activates a function is
    /// evaluated anew by each relation it is inserted into. Reading the stated relation's own result would also read a value
    /// nothing established where that relation was not evaluated: the F of <c>A = 1 AND F(X) = 2 OR 3</c> when A is not 1.
    /// Call it before the object is bound: the subject is evaluated first.</summary>
    public BoundOperand InsertedSubject() => _evaluateAgain is { } bind ? bind() : Subject!;
}
