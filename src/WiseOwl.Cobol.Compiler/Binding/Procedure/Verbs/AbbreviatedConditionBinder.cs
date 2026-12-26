// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The abbreviated combined relation condition (ISO §2023:8.8.4.12) and the partial expressions an EVALUATE selection
/// object completes: the implied subject and relational operator travel in source order on one <see cref="AbbrevCarry"/>,
/// which the dispatch in <see cref="ConditionBinder"/> threads through every condition it binds. One of the four parts
/// <see cref="ConditionBinder"/> composes (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class AbbreviatedConditionBinder(BinderContext ctx, StatementBindContext host, ConditionBinder cond)
{

    /// <summary>⛔ ISO §2023:14.9.13.3 SR8 — THE partial-expression rewrite, and the only place it happens: "If a
    /// selection object is specified by partial-expression-1, that selection object is treated as though it were
    /// specified as condition-2, where condition-2 is the conditional expression that results from preceding
    /// partial-expression-1 by the selection subject." §2023:14.9.13.4 GR4a.2 then evaluates that expression and
    /// makes its truth value the result of the pair's analysis, and SR8's second sentence ("the corresponding
    /// selection subject is treated as though it were specified by the word TRUE") is what makes the pair's term
    /// the condition ITSELF rather than a comparison against the subject — so the caller returns this unchanged.
    /// <para>⛔ THE REWRITE IS THE WHOLE IMPLEMENTATION. SR5 (the definition), SR7 d) (the
    /// well-formedness test — "were it preceded by the corresponding selection subject, a conditional expression
    /// would result") and GR4 a) 2. (the semantics) are not three checks: splice the subject in and either an
    /// ordinary condition results or the ordinary condition binder refuses it, with the ordinary diagnostic. The
    /// splice IS §2023:8.8.4.12's subject insertion — the leading relational operator's missing operand is carried in
    /// exactly the field a later abbreviated relation reads — which is why <c>WHEN &gt; 5 AND &lt; 10</c> works
    /// with no code of its own: SR7 d) licenses it and §2023:8.8.4.12.4 GR1 already knew how.</para></summary>
    /// <param name="pe">The partial-expression parse node.</param>
    /// <param name="subject">The corresponding selection subject (§2023:14.9.13.3 SR7 — "the selection subject having
    /// the same ordinal position"), ALREADY BOUND by the caller — see <see cref="PartialSubjectOperand"/>.</param>
    /// <remarks><paramref name="pe"/> is a <c>partialExpression</c>, or a <c>condition</c> whose leftmost leaf is a
    /// bare class-name (<see cref="LeadingBareClassWord"/>) — the same rewrite over the other parse of SR5's
    /// class shape.</remarks>
    public BoundCondition BindPartialExpression(ParserRuleContext pe, PartialSubjectOperand subject) =>
        cond.BindCondition(pe, new AbbrevCarry { PartialSubject = subject });

    /// <summary>The selection subject SR8 splices into a partial-expression, as the ONE value §2023:14.9.13.4 GR3
    /// assigned it "at the beginning of the execution of the EVALUATE statement" — never re-bound from its parse
    /// node. Binding the NODE again inside every
    /// partial-expression object would evaluate the subject once more PER WHEN on top of the statement's own
    /// evaluation: <c>EVALUATE FUNCTION CNT(1) WHEN &gt; 5 … WHEN = 1 …</c> over a user function
    /// returning its activation count would activate it once per object and could select WHEN OTHER, a branch no single subject
    /// value selects.
    /// <para><paramref name="Value"/> is the subject's assigned value (its intermediate result item when the
    /// statement reads it more than once) and serves the three shapes alike. The CLASS shape tests CHARACTER CONTENT
    /// (§2023:8.8.4.4), which that item holds as the subject held it at the beginning of the statement
    /// (<c>SendingValueTemp.HoldSubject</c>). ⛔ NEVER THE SUBJECT IN PLACE: a function an earlier object activates can change
    /// it, and the class condition and the relations of one statement would answer for two contents. <paramref name="Node"/> remains only for the
    /// syntactic facts a bound operand does not carry (§2023:8.8.4.7 Format 2's "bare standard floating-point
    /// data-name") and for the SR1 diagnostic path of a sign test on a non-numeric subject.</para></summary>
    public readonly record struct PartialSubjectOperand(Core.ValueOperandContext? Node, BoundOperand Value);

    /// <summary>⛔ A partial-expression's OWN OPERANDS, bound with no selection subject — the half of the object that
    /// stays the program's own when Table 15 (§2023:14.9.13.3 SR10) has refused its PAIR, and that a surplus object of an
    /// SR2 breach never had a pair for. SR8's rewrite needs the subject, and a refused pair has
    /// none to splice, so the relation checkpoint (SR7 a) and the shapes that read the subject's content stay
    /// out; what this reports is each operand's reference and expression faults (§2023:8.4.2.1, §2023:8.4.2.3.3 SR2,
    /// §2023:8.8.1.1 …) and the faults of the written CONDITION (§2023:8.8.4.2.1, §2023:8.8.4.12), which violate the general
    /// formats and syntax rules whatever the pair is (ISO §2023:4.2.2). It walks the same spine
    /// <see cref="BindCondition(IParseTree, AbbrevCarry)"/> does, so a tier the grammar adds is reached through its
    /// parent: a relational operator's object, an abbreviated relation's object in a succeeding position, and every
    /// complete condition a connective joins (bound as written, in a fresh abbreviation scope). A class or sign
    /// shape without its identifier has no operand.
    /// <para>⛔ THE INSERTION OF §2023:8.8.4.12.4 GR1 IS TRACKED THROUGH THE WALK (<see cref="StandaloneInsertion"/>): the leading relational shape starts it, a stated relation restarts it, and a complete simple
    /// condition that is not a relation ends it, so a succeeding abbreviated relation or bare operand is judged as
    /// <see cref="BindCondition(IParseTree, AbbrevCarry)"/> judges it: an object of the carried relation while the
    /// insertion lasts, COBOL2552 / COBOL2723 / COBOL2318 once it has ended.</para></summary>
    /// <param name="pe">A <c>partialExpression</c>, or a <c>condition</c> whose leftmost leaf is a bare class-name
    /// (<see cref="LeadingBareClassWord"/>).</param>
    public void BindPartialOperandsStandalone(ParserRuleContext pe) =>
        BindPartialOperandsStandalone(pe, new StandaloneInsertion { ClassWordMayLead = pe is Core.ConditionContext });

    /// <summary>The state of §2023:8.8.4.12.4 GR1's insertion along <see cref="BindPartialOperandsStandalone"/>'s walk — the
    /// part of <see cref="AbbrevCarry"/> a walk that builds no relation can keep. There is no subject OPERAND to carry
    /// (a refused pair has none), so what is tracked is whether one WOULD be carried: <see cref="Active"/> is
    /// <c>AbbrevCarry.Subject is not null</c>, <see cref="BooleanRelation"/> is its §2023:8.8.4.12.3 SR1 flag.</summary>
    private sealed class StandaloneInsertion
    {
        /// <summary>A subject (and relational operator) is inserted into a succeeding abbreviated relation.</summary>
        public bool Active;
        /// <summary>The relation the insertion inherits from is a boolean relation (§2023:8.8.4.12.3 SR1).</summary>
        public bool BooleanRelation;
        /// <summary>The walk has not met its first simple condition yet and the object is a <c>condition</c> whose
        /// leftmost leaf may be the bare class-name of §2023:14.9.13.3 SR5's "class condition without the identifier".</summary>
        public bool ClassWordMayLead;
        public void End() { Active = false; BooleanRelation = false; }
    }

    private void BindPartialOperandsStandalone(ParserRuleContext pe, StandaloneInsertion ins)
    {
        switch (pe)
        {
            case Core.PartialComparisonContext pc:
                // The LEADING shape (§2023:14.9.13.3 SR5): a relational one starts the insertion (SR8: the spliced
                // relation IS relation-condition-1), a class or sign one is a complete simple condition.
                if (pc.abbreviatedRelation() is { } leading)
                {
                    // The subject is the refused selection subject's, unknown here; the object alone can make it boolean.
                    ins.BooleanRelation = BooleanExpressionBinder.IsBooleanClassOperand(cond.Relation.ComparisonOperand(leading.comparisonOperand()));
                    ins.Active = true;
                }
                else ins.End();
                return;
            case Core.AbbreviatedRelationContext ar:
                if (ins.BooleanRelation)
                    _ = RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(ar), () => cond.Relation.ComparisonOperand(ar.comparisonOperand()));
                else
                {
                    if (!ins.Active) ReportAbbreviatedRelationWithoutSubject(ar);
                    _ = cond.Relation.ComparisonOperand(ar.comparisonOperand());
                }
                return;
            case Core.UnaryLogicalExpressionContext u:
                BindPartialOperandsStandalone(u.primaryCondition(), ins);
                return;
            case Core.PrimaryConditionContext p when p.booleanLiteral() is not null:
                cond.ReportTruthWordAsCondition(p.booleanLiteral());   // a truth word is no condition, and has no operand
                ins.ClassWordMayLead = false;
                return;
            case Core.PrimaryConditionContext p when p.comparisonExpression() is { ChildCount: 1 } bare:
                BindBareOperandStandalone(bare.comparisonOperand(0), ins);
                ins.ClassWordMayLead = false;
                return;
            case Core.PrimaryConditionContext p:
                // A complete simple condition written in full: bound as written, in a fresh scope. A stated relation
                // leaves its subject carried (GR1), every other shape and a parenthesized group ends the insertion.
                var scope = new AbbrevCarry();
                _ = cond.BindCondition(p, scope);
                ins.Active = scope.Subject is not null;
                ins.BooleanRelation = scope.BooleanRelation;
                ins.ClassWordMayLead = false;
                return;
            default:
                // The spine's tiers (leading and succeeding) and the condition root: each child is one element.
                for (int i = 0; i < pe.ChildCount; i++)
                    if (pe.GetChild(i) is ParserRuleContext child and not Core.XorOperatorContext)
                        BindPartialOperandsStandalone(child, ins);
                return;
        }
    }

    /// <summary>A BARE operand of <see cref="BindPartialOperandsStandalone(ParserRuleContext)"/>'s walk — <c>UNDEFX</c> in
    /// <c>WHEN &gt; 1 AND UNDEFX</c> — judged as <see cref="BindComparison"/> and
    /// <see cref="BindSoleOperandCondition"/> judge it, minus what needs the subject. It is classified first, by the
    /// ONE bare-operand analysis, because a level-88 condition-name, a switch-status condition-name and a boolean
    /// operand are complete simple conditions that end the insertion (§2023:8.8.4.12.4 GR1) and that the analysis has
    /// already bound, and a bare class-name is the identifier-less class condition of the leading position or, anywhere
    /// else, no condition. Only a plain VALUE (or an address-identifier) is an operand, and what it is turns on
    /// <see cref="BareObjectRoleOf(bool, bool)"/>, the ONE decision the bound condition asks too: after a BOOLEAN relation it is an
    /// abbreviation §2023:8.8.4.12.3 SR1 refuses (COBOL2723); WHILE THE INSERTION LASTS it is the object of the carried relation
    /// (§2023:8.8.4.12.4 GR1), where its reference faults (§2023:8.4.2.1, §2023:8.4.2.3.3 SR2 and SR5, §2023:8.8.1.1) are reported; after a
    /// complete simple condition it is no object and no condition either, and is refused as every written condition's bare
    /// operand is (COBOL2318, §2023:8.8.4.2.1). A boolean operand is a §2023:8.8.4.3 simple boolean condition and
    /// draws SR1's length-1 screen (<see cref="AsCondition"/>). The relation itself is not built: it needs
    /// the subject.</summary>
    private void BindBareOperandStandalone(Core.ComparisonOperandContext operand, StandaloneInsertion ins)
    {
        using var atOperand = ctx.Edition.At(operand);
        var role = BareObjectRoleOf(ins.BooleanRelation, ins.Active);
        if (operand.addressIdentifier() is { } address)
        {
            switch (role)
            {
                case BareObjectRole.AbbreviationAfterBooleanRelation:
                    _ = RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(address), () => cond.Relation.ComparisonOperand(operand));
                    break;
                case BareObjectRole.ObjectOfRelation:
                    _ = cond.Relation.ComparisonOperand(operand);
                    break;
                default:
                    cond.ReportAddressIdentifierAsCondition(address);
                    ins.End();
                    break;
            }
            return;
        }
        var vo = operand.valueOperand();
        var analysis = cond.AnalyzeBareOperand(vo);
        switch (analysis.Form)
        {
            case BareOperandForm.ClassName when ins.ClassWordMayLead:
                ins.End();   // the leading class condition without its identifier (§2023:14.9.13.3 SR5), a complete simple condition
                return;
            // A class-name is no operand, but as the object of a carried relation it is read as one, as
            // ConditionBinder.BindSoleOperandCondition reads it: the operand binder refuses the word (COBOL1639).
            case BareOperandForm.Value or BareOperandForm.ClassName:
                switch (role)
                {
                    case BareObjectRole.AbbreviationAfterBooleanRelation:
                        _ = RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(vo!), () => cond.Relation.ComparisonOperandOf(vo));
                        break;
                    case BareObjectRole.ObjectOfRelation:
                        _ = cond.Relation.ComparisonOperandOf(vo);
                        break;
                    default:
                        _ = cond.RefuseNonCondition(vo);
                        break;
                }
                return;
            default:
                // A condition-name or a switch-status condition-name (bound by the analysis) or a boolean operand: a
                // complete simple condition, which ends the insertion. A boolean operand is a §2023:8.8.4.3 simple boolean
                // condition ONLY through the wrapper, which is where SR1's length-1 screen is written
                // (BooleanExpressionBinder.BindSimpleBooleanCondition), and ConditionBinder.AnalyzeBareOperand binds it unwrapped.
                _ = cond.AsCondition(analysis);
                ins.End();
                return;
        }
    }

    /// <summary>What a bare operand (a value, a class-name or an address-identifier) that is NOT itself a complete simple
    /// condition is, given the abbreviation state in front of it — the ONE decision, asked by <see cref="BindSoleOperandCondition"/>,
    /// <see cref="BindComparison"/>'s address-identifier arm and <see cref="BindBareOperandStandalone"/> alike, so the
    /// order of the questions cannot differ between the bound condition and the standalone walk.</summary>
    internal enum BareObjectRole
    {
        /// <summary>The relation the insertion would inherit from is a boolean relation, and the operand is an abbreviated
        /// relation after it: refused by §2023:8.8.4.12.3 SR1 (COBOL2723). A stated boolean relation outranks the insertion.</summary>
        AbbreviationAfterBooleanRelation,
        /// <summary>A subject and operator are inserted (§2023:8.8.4.12.4 GR1): the operand is the object of the carried relation.</summary>
        ObjectOfRelation,
        /// <summary>No insertion is in flight: the operand is no condition (COBOL2318, §2023:8.8.4.2.1).</summary>
        NotACondition,
    }

    /// <summary>The decision of <see cref="BareObjectRole"/>: the boolean relation is asked BEFORE the insertion, because
    /// <see cref="BindPrimaryBoolean"/> records a boolean-expression relation with <see cref="AbbrevCarry.BooleanRelation"/> true
    /// and NO subject, so a question about the insertion alone would call the operand after it no condition at all.</summary>
    internal static BareObjectRole BareObjectRoleOf(bool booleanRelation, bool inserting) =>
        booleanRelation ? BareObjectRole.AbbreviationAfterBooleanRelation
        : inserting ? BareObjectRole.ObjectOfRelation
        : BareObjectRole.NotACondition;

    /// <summary><see cref="BareObjectRoleOf(bool, bool)"/> over the bound condition's carry: an insertion is in flight when
    /// both the subject and the operator are carried.</summary>
    internal static BareObjectRole BareObjectRoleOf(AbbrevCarry carry) =>
        BareObjectRoleOf(carry.BooleanRelation, carry is { Subject: not null, Op: not null });

    /// <summary>The LEFTMOST, elided portion of a partial-expression (ISO §2023:14.9.13.3 SR5): the selection subject
    /// is supplied as the operand the written form omits, and the result is the ordinary condition that rule's
    /// three shapes name — a relation, a class condition, or a sign condition. Each shape is bound by the SAME
    /// body the fully-written form uses (<see cref="BindClassConditionOn"/> / <see cref="BindSignConditionOn"/> /
    /// <see cref="BindAbbreviatedRelation"/>), so no rule attached to any of them — §2023:8.8.4.4.3's boolean-operand
    /// guard, §2023:8.8.4.7.3 SR1's operand closure, the LOCALE-alphabet refusal, the §2023:8.8.4.2 relation band — has a
    /// second copy that could drift from the written one.</summary>
    internal BoundCondition BindPartialComparison(Core.PartialComparisonContext pc, AbbrevCarry carry)
    {
        var subject = carry.PartialSubject;
        carry.PartialSubject = null;   // SR5 elides the LEFTMOST portion only
        bool not = pc.NOT() is not null;
        if (subject is not { } subj) return BoundFailure.Refused<BoundConditionError>(ctx.Edition, "partial-expression with no selection subject");
        if (pc.classConditionName() is { } cls) return cond.Class.BindClassConditionOn(cls, not, () => subj.Value, carry);
        if (pc.POSITIVE() is not null || pc.NEGATIVE() is not null || pc.ZERO() is not null)
        {
            char kind = pc.POSITIVE() is not null ? 'P' : pc.NEGATIVE() is not null ? 'N' : 'Z';
            // A data-item subject is screened by the ONE operand screen the written sign condition asks, and a computed
            // numeric value is the sign test's operand as it stands (ConditionBinder.SignOperandOf); anything else is refused by the
            // ONE sign body's §2023:8.8.4.7.3 SR1 diagnostic, over the written node (a failing compile — no second
            // activation can run).
            if (cond.SignOperandOf(subj.Value, subj.Node) is not { } signExpr)
            {
                // A boolean-expression selection subject has no operand node: it is a boolean
                // value, never the numeric operand §2023:8.8.4.7.3 SR1 admits, so the sign shape is refused by name.
                if (subj.Node is null)
                {
                    carry.Reset();
                    var edition = ctx.Edition.Edition;
                    const string any = "\"any single numeric data item described with a usage other than a standard "
                        + "floating-point usage, or any form of arithmetic expression\"";
                    ctx.Edition.Error(DiagnosticCatalog.OperandIsNotACondition,
                        "the selection subject is a boolean expression, and "
                        // COBOL-2002's sign condition has no syntax rule for its operand: its general format prints
                        // arithmetic-expression-1.
                        + edition.CiteFrom2002(
                            "the sign condition determines \"whether or not the algebraic value of an arithmetic expression\" "
                            + "is less than, greater than, or equal to zero (ISO §2002:8.8.4.1.6; §2002:14.8.12.2 SR8",
                            $"a sign condition's operand shall be {any} (ISO §2023:8.8.4.7.3 SR1; §2023:14.9.13.3 SR8",
                            y2014: $"a sign condition's operand shall be {any} (ISO §2014:8.8.4.1.6.2 SR1; §2014:14.9.12.2 SR8")
                        + " splices the subject into the partial-expression)");
                    return BoundFailure.Refused<BoundConditionError>(ctx.Edition, "sign condition over a boolean-expression selection subject");
                }
                return cond.BindSignConditionOn(kind, not, subj.Node, carry);
            }
            carry.Reset();
            return new BoundSignCondition(signExpr, kind, not, cond.IsFormat2FloatSign(subj.Node));
        }
        // The relational shape. SR8's splice and §2023:8.8.4.12.4 GR1's subject insertion are the SAME operation, so
        // the subject is seeded as the carried subject and the ordinary abbreviated-relation arm does the rest —
        // which is also what carries it on to a following `AND < 10`.
        carry.StateSubject(subj.Value, subj.Node, evaluateAgain: null);   // one value for the whole statement (§2023:14.9.13.4 GR3)
        var spliced = BindAbbreviatedRelation(pc.abbreviatedRelation(), carry, out var statedObject);
        // The spliced relation IS relation-condition-1 (SR8: the subject precedes the partial-expression), so it is
        // the NEXT abbreviation that §2023:8.8.4.12.3 SR1 refuses after a boolean one — set after this one is bound, and
        // asked of the subject OR the object as RelationConditionBinder.BindComparison asks it of a written relation (§2023:8.8.4.2.1).
        carry.BooleanRelation = BooleanExpressionBinder.IsBooleanClassOperand(subj.Value) || statedObject is { } o && BooleanExpressionBinder.IsBooleanClassOperand(o);
        return spliced;
    }

    /// <summary>An abbreviated relation with the subject omitted (<c>comparisonOperator comparisonOperand</c>): the
    /// carried subject is inserted and the newly-stated operator becomes the carried operator (ISO §2023:8.8.4.12.4 GR1).
    /// With no carried subject — GR1's insertion "terminates once a complete simple condition is encountered", and a
    /// parenthesized group opens a fresh scope — the relation has nothing to insert: COBOL2552.</summary>
    internal BoundCondition BindAbbreviatedRelation(Core.AbbreviatedRelationContext ar, AbbrevCarry carry) =>
        BindAbbreviatedRelation(ar, carry, negateOperator: false, out _);

    /// <summary>NOT before the relational operator of an abbreviated relation whose next word is not GREATER, &gt;, LESS,
    /// &lt;, EQUAL or = (the grammar's <c>negatedAbbreviatedRelation</c>). At 85 the NOT is the logical
    /// operator, "and, therefore, the implied insertion of subject or relational operator results in a negated relation
    /// condition" (§1985:VI.6.3.3 GRL2.2): the stated operator is the one carried on. From 2002 the one shape still
    /// written, NOT before an IS-led simple relational operator, reads the NOT as "part of the simple relational
    /// operator" (§2002:8.8.4.2.4.3 GR2b), so <c>A &gt; B AND NOT IS &gt; C OR D</c> is
    /// <c>((A &gt; B) AND (A NOT &gt; C)) OR (A NOT &gt; D)</c> and NOT &gt; is carried. The shape is
    /// <see cref="NegatedAbbreviationForms.Of"/>'s, the one the edition gate asks; under --permissive a shape gated out
    /// keeps the meaning of the last edition that had it.</summary>
    internal BoundCondition BindNegatedAbbreviatedRelation(Core.NegatedAbbreviatedRelationContext nar, AbbrevCarry carry) =>
        DialectBehaviors.IsActive(DialectBehavior.NotBeforeIsLedOperatorJoinsIt, ctx.Edition.DialectLevel)
            && NegatedAbbreviationForms.Of(nar) == NegatedAbbreviationForm.IsLedSimpleOperator
            ? BindAbbreviatedRelation(nar.abbreviatedRelation(), carry, negateOperator: true, out _)
            : new BoundNot(BindAbbreviatedRelation(nar.abbreviatedRelation(), carry));

    /// <param name="statedObject">The relation's own object as bound, or null when the relation was refused before it was
    /// bound as a relation: the leading partial-expression asks it (<see cref="BindPartialComparison"/>), because the relation
    /// it splices is a boolean relation when its subject OR its object is of class boolean (§2023:8.8.4.2.1).</param>
    internal BoundCondition BindAbbreviatedRelation(Core.AbbreviatedRelationContext ar, AbbrevCarry carry, out BoundOperand? statedObject) =>
        BindAbbreviatedRelation(ar, carry, negateOperator: false, out statedObject);

    /// <param name="negateOperator">A NOT that is part of the relational operator precedes the written one
    /// (§2002:8.8.4.2.4.3 GR2b; <see cref="BindNegatedAbbreviatedRelation"/>): the negated operator is the stated one,
    /// so it is the one carried on.</param>
    internal BoundCondition BindAbbreviatedRelation(Core.AbbreviatedRelationContext ar, AbbrevCarry carry, bool negateOperator, out BoundOperand? statedObject)
    {
        using var atRelation = ctx.Edition.At(ar);
        statedObject = null;
        if (carry.BooleanRelation)
            return RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(ar), () => cond.Relation.ComparisonOperand(ar.comparisonOperand()));
        if (carry.Subject is null)
        {
            _ = cond.Relation.ComparisonOperand(ar.comparisonOperand());   // its object's own faults are not hidden by the missing subject
            ReportAbbreviatedRelationWithoutSubject(ar);
            return BoundFailure.Refused<BoundConditionError>(ctx.Edition, "abbreviated relation with no preceding relation subject");
        }
        RelationalOperator written = RelationalOperators.Of(ar.comparisonOperator());
        RelationalOperator op = negateOperator ? written.Negated() : written;
        carry.Op = op;
        // The inserted subject is this relation's first operand, evaluated anew and before its object (§2023:14.6.4 GR7).
        var order = host.OperandOrder.Operands();
        var subject = order.Operand(carry.InsertedSubject);
        statedObject = order.Operand(() => cond.Relation.ComparisonOperand(ar.comparisonOperand()));
        RecordInsertedSubject(ar.comparisonOperand().valueOperand(), carry);
        return cond.Relation.WrittenRelational(cond.Relation.HeldBefore(order, subject), op, statedObject);
    }

    /// <summary>Record, for the post-bind reader (<see cref="ResolvedOperands.InsertedSubjectOf"/>), the written
    /// subject §2023:8.8.4.12.4 GR1 inserts before the object <paramref name="obj"/> of a relation whose subject is omitted (an
    /// EVALUATE relational partial-expression's spliced subject, §2023:14.9.13.3 SR8, is the same insertion).</summary>
    private void RecordInsertedSubject(Core.ValueOperandContext? obj, AbbrevCarry carry)
    {
        if (obj is not null && carry.SubjectNode is { } subject && ctx.Refs.Site is not null)
            ctx.Data.State.ResolvedOperands.RecordInsertedSubject(obj, subject);
    }

    /// <summary>The ONE report of an abbreviated relation with no subject to insert (COBOL2552),
    /// shared by <see cref="BindAbbreviatedRelation"/> and the standalone walk of a refused or surplus EVALUATE object.</summary>
    private void ReportAbbreviatedRelationWithoutSubject(Core.AbbreviatedRelationContext ar) =>
        ctx.Edition.Error(DiagnosticCatalog.AbbreviatedRelationWithoutSubject,
            $"'{WrittenSource.Of(ar)}' omits the subject of its relation, but no subject precedes it to insert: the "
            + "insertion of an omitted subject terminates at a complete simple condition that is not a relation, and "
            + "does not cross a parenthesis ("
            + ctx.Edition.Edition.CiteRule("§1985:VI.6.3.3", "§2023:8.8.4.12.1; §2023:8.8.4.12.4 GR1",
                y2002: "§2002:8.8.4.2.4; §2002:8.8.4.2.4.3 GR1", y2014: "§2014:8.8.4.2.4; §2014:8.8.4.2.4.3 GR1") + ")");

    /// <summary>⛔ ISO §2023:8.8.4.12.3 SR1 — a succeeding relation that omits its subject (or its subject and operator)
    /// after a BOOLEAN relation condition (<see cref="AbbrevCarry.BooleanRelation"/>). Both consumers of the carry —
    /// <see cref="BindAbbreviatedRelation"/> and the bare object of <see cref="BindSoleOperandCondition"/> — ask it
    /// here, so the rule is reported once, in one wording. The abbreviation's object is still a reference
    /// the program wrote, so <paramref name="bindObject"/> binds it first and its own faults (§2023:8.4.2.1, §2023:8.4.2.3.3 SR2 …)
    /// are indicated beside the refusal rather than hidden behind it.</summary>
    internal BoundCondition RefuseAbbreviationAfterBooleanRelation(string written, System.Func<BoundOperand> bindObject)
    {
        _ = bindObject();
        ctx.Edition.Error(DiagnosticCatalog.AbbreviatedRelationAfterBooleanRelation,
            $"'{written}' abbreviates a relation after a boolean relation condition, and the first relation condition of "
            + $"an abbreviated combined relation condition shall not be a boolean relation condition ({ctx.Edition.Edition.CiteRule("§2023:8.8.4.12.3 SR1", "§2023:8.8.4.12.3 SR1", y2002: "§2002:8.8.4.2.4.2 SR1", y2014: "§2014:8.8.4.2.4.2 SR1")}; "
            + $"a relation involving operands of class boolean is a boolean relation, {ctx.Edition.Edition.CiteFrom2002("§2002:8.8.4.1.1", "§2023:8.8.4.2.1", y2014: "§2014:8.8.4.1.1")})");
        return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"abbreviated relation '{written}' after a boolean relation");
    }

    /// <summary>A bare operand written as the object of a relation whose subject AND operator are omitted (§2023:8.8.4.12.4 GR1:
    /// <c>A = B AND C</c> is <c>A = C</c>): the carried subject and operator, and the written subject recorded against the object
    /// (<see cref="RecordInsertedSubject"/>).</summary>
    internal BoundCondition BindObjectOfRelation(Core.ValueOperandContext? vo, System.Func<BoundOperand> bindOperand, AbbrevCarry carry)
    {
        var order = host.OperandOrder.Operands();   // as BindAbbreviatedRelation's
        var subject = order.Operand(carry.InsertedSubject);
        var right = order.Operand(bindOperand);
        var bound = cond.Relation.WrittenRelational(cond.Relation.HeldBefore(order, subject), carry.Op!.Value, right);
        RecordInsertedSubject(vo, carry);
        return bound;
    }
}
