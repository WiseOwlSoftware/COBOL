// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Symbols;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;


/// <summary>The carried subject + relational operator for ABBREVIATED COMBINED RELATION CONDITIONS (ISO §2023:8.8.4.12).
/// In a paren-free sequence of relations joined by AND/OR/XOR, a succeeding relation may omit the subject (operator
/// stated, e.g. the <c>&lt; C</c> in <c>A &gt; B OR &lt; C</c>) or the subject AND operator (a bare operand, e.g.
/// <c>A = B AND C</c> ≡ <c>A = C</c>). GR1 inserts the last STATED subject and the last STATED operator.
/// <see cref="Subject"/> is set only by a fully-stated relation; <see cref="Op"/> by a full OR an abbreviated
/// relation. A complete non-relational simple condition (class / sign / condition-name / parenthesized) terminates
/// the insertion. Threaded left-to-right (source order) as a mutable holder.</summary>
internal sealed class AbbrevCarry
{
    public BoundOperand? Subject;
    /// <summary>The operand <see cref="Subject"/> was bound from, as written: the stated relation's left operand, or the
    /// EVALUATE selection subject a relational partial-expression splices in (null for a boolean-expression subject, or an
    /// address-identifier, which is no value operand). Recorded against every object the subject is inserted before
    /// (<see cref="RecordInsertedSubject"/>), so a post-bind reader of a written relation reads the subject this binder
    /// inserted and never carries the abbreviation a second time (kb/Work PB6679).</summary>
    public Core.ValueOperandContext? SubjectNode;
    public RelationalOperator? Op;
    /// <summary>ISO §2023:14.9.13.3 SR8 — the EVALUATE SELECTION SUBJECT that the leftmost, elided portion of a
    /// partial-expression is spliced from ("condition-2 is the conditional expression that results from
    /// preceding partial-expression-1 by the selection subject"). Null in every ordinary condition context,
    /// and consumed — set back to null — by the ONE leading <c>partialComparison</c> that reads it, because
    /// SR5 elides the LEFTMOST portion only: everything after it is an ordinary §2023:8.8.4.12 tail already
    /// served by <see cref="Subject"/>. Deliberately NOT cleared by <see cref="Reset"/>, which models the
    /// abbreviation terminating mid-sequence — a thing that cannot have happened before the leading
    /// portion is bound.</summary>
    public AbbreviatedConditionBinder.PartialSubjectOperand? PartialSubject;
    /// <summary>⛔ ISO §2023:8.8.4.12.3 SR1 — "Relation-condition-1 shall not be a boolean relation condition": the
    /// relation the sequence's abbreviations would inherit from (the last STATED relation, §2023:8.8.4.12.4 GR1) involves
    /// operands of class boolean (§2023:8.8.4.2.1 — "A relation condition involving operands of class boolean is a
    /// boolean relation condition"), so no succeeding relation may be abbreviated after it. It is a property of
    /// the relation's CATEGORY, set where the carry is seeded — never a by-product of which parse path bound the
    /// relation (kb/Work PB1391: <c>B1 = B2 OR &lt;&gt; B3</c> rides the ordinary comparison arm and was silently
    /// expanded). Cleared, like the subject and the operator, when a complete non-relational simple condition
    /// ends the insertion.</summary>
    public bool BooleanRelation;
    public void Reset() { Subject = null; SubjectNode = null; Op = null; BooleanRelation = false; }
}
