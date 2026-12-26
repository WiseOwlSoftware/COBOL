// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.StatementRules;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The relation condition (ISO §2023:8.8.4.2): the comparison operands, the relational operator's spelling, and THE one
/// <see cref="BoundRelational"/> checkpoint (<see cref="CheckedRelational"/>, <see cref="CheckedRangeMembership"/>) every
/// comparison any binder builds passes through, with the strong-group screen and the written-operand map its diagnostics
/// read. One of the four parts <see cref="ConditionBinder"/> composes (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class RelationConditionBinder(BinderContext ctx, StatementBindContext host, ConditionBinder cond)
{
    private readonly RelationConditionRules _rules = new(ctx.Edition);

    /// <summary>What a sign condition's operand shall be (§2014:8.8.4.1.6.2 SR1, §2023:8.8.4.7.3 SR1; the 2002 clause prints the format alone).</summary>
    private const string SignOperandWords = "a sign condition's operand shall be \"any single numeric data item described with a usage "
        + "other than a standard floating-point usage, or any form of arithmetic expression\"";

    /// <summary>The data reference <paramref name="operand"/> consists of, or null.</summary>
    private static Core.DataReferenceContext? SoleDataReference(Antlr4.Runtime.ParserRuleContext operand)
    {
        var node = operand;
        while (node is not Core.DataReferenceContext && node.ChildCount == 1 && node.GetChild(0) is Antlr4.Runtime.ParserRuleContext child)
            node = child;
        return node as Core.DataReferenceContext;
    }

    internal BoundCondition BindComparison(Core.ComparisonExpressionContext cmp, AbbrevCarry carry)
    {
        var operands = cmp.comparisonOperand();
        bool not = cmp.NOT() is not null;

        if (cmp.classConditionName() is { } cls)
            return cond.Class.BindClassConditionOn(cls, not,
                () => cond.Class.SubjectWrittenAsExpression(operands[0].valueOperand()) ?? ComparisonOperand(operands[0]), carry);

        if (cmp.OMITTED() is not null)
        {
            carry.Reset();
            // §2023:8.8.4.8 "data-name-1 IS [NOT] OMITTED" —
            // SR1: data-name-1 shall be a formal parameter defined in the source element in which this condition
            // is specified. Inside a METHOD that element is the method (§2023:14.9.23.4 GR9 — the condition "shall
            // be true in the invoked method"), so its own formals are the ones searched, never the containing
            // unit's; elsewhere the program/function formals are. Either way the test renders the formal's ONE
            // presence fact (OmittedProbe): spelled, trailing and GR1c-transitive omission all arrive there.
            string fname = operands.Length >= 1 ? WrittenSource.Of(operands[0]).Trim() : "";
            DataItem? named = null;
            OmittedProbe? formal = operands.Length >= 1 ? ctx.Symbols.FormalSpelled(operands[0], ctx.CurrentMethodScope?.Formals, out named) : null;
            if (formal is null)
            {
                ctx.Edition.Error(DiagnosticCatalog.OmittedConditionOperand,
                    $"omitted-argument condition '{fname} IS OMITTED': data-name-1 shall be a formal parameter "
                    + "defined in the source element in which this condition is specified (ISO " + ctx.Edition.Edition.CiteFrom2002("§2002:8.8.4.1.7.2 SR1", "§2023:8.8.4.8.3 SR1", y2014: "§2014:8.8.4.1.7.2 SR1") + ")");
                return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"omitted-argument condition '{fname}'");
            }
            // The condition names the formal without reading it, so no identification records the reference.
            if (named is not null && SoleDataReference(operands[0]) is { } written) ctx.Data.State.ResolvedOperands.RecordItem(written, named);
            return new BoundOmittedCondition(formal, not);
        }

        if (cmp.POSITIVE() is not null || cmp.NEGATIVE() is not null || cmp.ZERO() is not null)
        {
            // An address-identifier is class pointer (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1), never the "single
            // numeric data item … or any form of arithmetic expression" §2023:8.8.4.7.3 SR1 admits.
            if (operands[0].addressIdentifier() is { } signAddr)
            {
                carry.Reset();
                ctx.Edition.Error(DiagnosticCatalog.OperandIsNotACondition,
                    $"'{WrittenSource.Of(signAddr)}' is an address-identifier — a data item of class pointer "
                    + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.11.3 GR1 / §2002:8.4.2.12.3 GR1",
                        "§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1", y2014: "§2014:8.4.2.11.3 GR1 / §2014:8.4.2.13.3 GR1")}) — and "
                    + ctx.Edition.Edition.CiteFrom2002(
                        "a sign condition is written on an arithmetic expression (ISO §2002:8.8.4.1.6.1)",
                        SignOperandWords + " (ISO §2023:8.8.4.7.3 SR1)", y2014: SignOperandWords + " (ISO §2014:8.8.4.1.6.2 SR1)"));
                return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"sign condition over '{WrittenSource.Of(signAddr)}'");
            }
            var written = cond.BindSignConditionOn(cmp.POSITIVE() is not null ? 'P' : cmp.NEGATIVE() is not null ? 'N' : 'Z',
                not, operands[0].valueOperand(), carry);
            // §1985:VI.6.3.1.5 — asked of the sign condition as WRITTEN (an EVALUATE subject spliced into one is the EVALUATE's).
            if (written is BoundSignCondition sign) _rules.CheckSignConditionHasVariable(sign.Expr);
            return written;
        }


        if (cmp.comparisonOperator() is { } opCtx && operands.Length >= 2)
        {
            // A fully-stated relation establishes the subject + operator for any following abbreviated relation in the
            // sequence (ISO §2023:8.8.4.12.4 GR1 — "the last preceding stated subject … and the last stated operator").
            var order = host.OperandOrder.Operands();   // §2023:14.6.4 GR7: the relation's operands are evaluated left to right
            var beforeSubject = host.Window.Mark;
            BoundOperand subject = order.Operand(() => ComparisonOperand(operands[0]));
            RelationalOperator op = RelationalOperators.Of(opCtx);
            carry.StateSubject(subject, operands[0].valueOperand(),
                host.Window.Mark != beforeSubject && subject is not BoundOperandError ? () => ComparisonOperand(operands[0]) : null);
            carry.Op = op;
            BoundOperand right = order.Operand(() => ComparisonOperand(operands[1]));
            // §2023:8.8.4.12.3 SR1 is decided HERE, on the relation's operand class, where the carry is seeded.
            carry.BooleanRelation = BooleanExpressionBinder.IsBooleanClassOperand(subject) || BooleanExpressionBinder.IsBooleanClassOperand(right);
            // ⛔ THE OBJECT-REFERENCE (§2023:8.8.4.2.2 Format 3 / §2023:8.8.4.2.3 SR5) AND DATA-POINTER (§2023:8.8.4.2.16) BANDS ARE NOT
            // WRITTEN HERE, in the relation arm, above the checkpoint. They are in
            // RelationConditionRules.CheckRelationalOperands, beside the class-boolean and strongly-typed-group
            // rules of the same §2023:8.8.4.2 band, because a rule about what may be COMPARED belongs to the ONE
            // BoundRelational construction site and not to one of its callers: §2023:14.9.13.3 SR7a makes an EVALUATE
            // pair's objects "valid operands for comparison … in accordance with 8.8.4.2", and
            // written here the bands would screen `IF P >= Q` and say nothing about `EVALUATE P WHEN Q THRU R` or
            // `EVALUATE P WHEN X` — the second of which would reach the BACKEND and fail as a raw C# CS1503.
            // SEARCH WHEN, PERFORM UNTIL and the abbreviated-relation path are screened by the same checkpoint. The class-boolean band
            // (COBOL5995) is the checkpoint's too, for a boolean-expression relation as for this one.
            return WrittenRelational(HeldBefore(order, subject), op, right);
        }

        // A bare single operand — resolve as a sole-operand condition (88 / switch / simple-boolean / abbreviated).
        if (operands.Length == 1)
        {
            // A bare address-identifier is the OBJECT of an abbreviated relation (§2023:8.8.4.12) when a subject and
            // operator are carried, an abbreviation §2023:8.8.4.12.3 SR1 refuses after a boolean relation, and otherwise no
            // condition at all (§2023:8.8.4.2.1).
            if (operands[0].addressIdentifier() is { } bareAddr)
            {
                switch (AbbreviatedConditionBinder.BareObjectRoleOf(carry))
                {
                    case AbbreviatedConditionBinder.BareObjectRole.AbbreviationAfterBooleanRelation:
                        return cond.Abbreviated.RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(bareAddr), () => ComparisonOperand(operands[0]));
                    case AbbreviatedConditionBinder.BareObjectRole.NotACondition:
                        carry.Reset();
                        cond.ReportAddressIdentifierAsCondition(bareAddr);
                        return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"condition '{WrittenSource.Of(bareAddr)}'");
                }
            }
            return cond.BindSoleOperandCondition(operands[0].valueOperand(), () => ComparisonOperand(operands[0]), carry);
        }

        return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"condition '{WrittenSource.Of(cmp)}'");
    }

    /// <summary>A relation CONDITION as the program wrote it — IF, PERFORM UNTIL, SEARCH WHEN, a boolean relation, an
    /// abbreviated relation's inserted subject, an EVALUATE partial-expression's spliced subject (§2023:14.9.13.3 SR8). Asks
    /// the one rule that is about a written condition and not about a compared pair — ISO §2023:8.8.4.2.1's "at least one
    /// reference to an operand that is not a literal" (<see cref="RelationConditionRules.CheckRelationHasNonLiteralOperand"/>), of the operands as WRITTEN (an EVALUATE subject's intermediate reads through to the operand it
    /// holds) — then builds the node through <see cref="CheckedRelational"/>. EVALUATE's subject/object pairs and
    /// ranges reach <see cref="CheckedRelational"/> directly: §2023:14.9.13.3 SR10's Table 15 governs them.</summary>
    internal BoundCondition WrittenRelational(BoundOperand left, RelationalOperator op, BoundOperand right)
    {
        _rules.CheckRelationHasNonLiteralOperand(Written(left), Written(right));
        return CheckedRelational(left, op, right);
    }

    /// <summary>The ONE <see cref="BoundRelational"/> construction checkpoint — the §2023:8.8.4.2.2 boolean
    /// relation rules ride every site (IF / EVALUATE pairing + ranges / PERFORM UNTIL / SEARCH): a boolean
    /// operand compares only with another boolean operand (§2023:8.8.4.2.3 SR2/SR3, Format 1, exclude class boolean from
    /// the general relation — a class mix is COBOL5995) and only for [in]equality (Format 2 — an ordering operator
    /// on boolean operands is COBOL5995; an EVALUATE THRU range over a boolean subject trips the same check,
    /// §2023:14.9.13.3 SR4). Figurative ZERO is boolean zeros by context (§2023:8.3.3.6.4 GR4); every other figurative
    /// against a boolean operand is non-boolean.</summary>
    public BoundCondition CheckedRelational(BoundOperand left, RelationalOperator op, BoundOperand right)
    {
        (left, right) = (BesideBoolean(left, right), BesideBoolean(right, left));
        // The edition-invariant §2023:8.8.4.2.2 / §2023:8.8.4.2.3 SR band (class-boolean comparability + the
        // strongly-typed-group rules) is RelationConditionRules'; the node is always built (a PURE emission check, no verdict).
        _rules.CheckRelationalOperands(Written(left), op, Written(right));
        // ⛔ WHICH COMPARISON THE PAIR IS, asked of the ONE classifier the screens above also ask:
        // two same-type strongly-typed groups compare ELEMENT BY ELEMENT (ISO §2023:8.8.4.2.12), which is lowered here
        // to the relations between their elementary items — never the whole-group image a Flat pair compares.
        if (RelationPair.Classify(left, right, ctx.Edition.Edition) is RelationPairShape.StrongElementOrder
            && left is BoundFieldOperand { Place: var lp } && right is BoundFieldOperand { Place: var rp })
        {
            if (_strongGroups.Lower(lp, rp, op, out string? unbuilt) is { } elementOrder) return elementOrder;
            // A member the walk does not reach is one the data division's rules already refused (a REDEFINES in a strong type, §2023:13.18.44.3 SR14):
            // that is the program's one mistake, and the relation adds none.
            if (!ctx.Edition.HasErrors)
                ctx.Edition.Error(DiagnosticCatalog.StrongGroupComparisonMember, $"the comparison of the strongly-typed "
                    + $"groups '{lp.Item.DisplayName}' and '{rp.Item.DisplayName}' reaches {unbuilt}, which this "
                    + "implementation cannot yet compare element by element "
                    + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.8.4.1.1.9", "§2023:8.8.4.2.12", y2014: "§2014:8.8.4.1.1.9")})");
            return BoundFailure.Refused<BoundConditionError>(ctx.Edition, $"strongly-typed group comparison over {unbuilt}");
        }
        return new BoundRelational(left, op, right);
    }

    /// <summary><paramref name="operand"/> as the operand of a relation with <paramref name="other"/>: the figurative ZERO in
    /// parentheses is an arithmetic expression (§2023:8.8.1.1) and a boolean expression (§2023:8.8.2), and against a boolean
    /// operand it is the second, the boolean zeros of §2023:8.3.3.6.4 GR4, exactly as a bare ZERO is.</summary>
    private BoundOperand BesideBoolean(BoundOperand operand, BoundOperand other) =>
        Written(operand) is BoundComputedOperand { ExpressionAsWritten: true, Expr: BoundNumLiteral { FigurativeZero: true } }
            && OperandClass.OperandCategory(Written(other)) is PicCategory.Boolean
            ? new BoundFigurative('Z') { ExpressionAsWritten = true } : operand;

    /// <summary>The first operand of a relation whose operands <paramref name="order"/> took, held where the second one's activation would
    /// overtake it (<see cref="OperandOrder.Sequence"/>). The §2023:8.8.4.2 operand rules read through the held item to the operand
    /// written (<see cref="Written"/>).</summary>
    internal BoundOperand HeldBefore(OperandOrder.Sequence order, BoundOperand first)
    {
        var held = order.Of(first);
        if (!ReferenceEquals(held, first)) RecordIntermediate(held, Written(first));
        return held;
    }

    /// <summary>The OTHER comparison node's construction, through the SAME checkpoint. An EVALUATE
    /// THROUGH range lowers to <see cref="BoundRangeMembership"/> instead of the inclusive
    /// <see cref="CheckedRelational"/> pair when it carries an IN alphabet-name or EC-RANGE-INVALID checking — but it
    /// is still §2023:14.9.13.4 GR4a 5.'s "selection-subject &gt;= left-part AND selection-subject &lt;= right-part", so
    /// every §2023:8.8.4.2 operand rule is owed to both of those relations. Built anywhere else, the node skipped the
    /// checkpoint: `EVALUATE NB WHEN "0001" THRU "0020" IN AL` (NB COMP) and `EVALUATE I1 WHEN "1" THRU "5" IN AL`
    /// (I1 an index-name) compiled clean while the identical ranges without the phrase were refused.</summary>
    public BoundCondition CheckedRangeMembership(BoundOperand subject, BoundOperand lo, BoundOperand hi, bool checkInvalid,
        RangeCollationId? collation, IReadOnlyList<BoundStatement>? highSteps = null)
    {
        _rules.CheckRelationalOperands(Written(subject), RelationalOperator.GreaterOrEqual, lo);
        _rules.CheckRelationalOperands(Written(subject), RelationalOperator.LessOrEqual, hi);
        return new BoundRangeMembership(subject, lo, hi, CheckInvalid: checkInvalid, Collation: collation, HighSteps: highSteps);
    }

    /// <summary>The operand each implementor's intermediate result item stands for (§2023:14.9.13.4 GR3's EVALUATE subject
    /// value — <c>EvaluateSubjectBinder.BindSubjectValue</c>), keyed by the intermediate operand INSTANCE the statement's
    /// pairs all share. ⛔ THE §2023:8.8.4.2 OPERAND RULES ARE ABOUT THE OPERAND THE PROGRAMMER WROTE, the principle
    /// <c>SendingValueTemp.Materialize</c> states for its own store: re-running them against the intermediate judges a
    /// description the implementor chose. An index-name subject's intermediate is a numeric item, so without this
    /// `EVALUATE I1 WHEN I2 WHEN IDA` — two §2023:8.8.4.2.13 pairs — would be refused as numeric-against-index. The EMITTED node keeps the intermediate; only the checkpoint reads through.</summary>
    private readonly Dictionary<BoundOperand, BoundOperand> _writtenOperand = new(ReferenceEqualityComparer.Instance);

    /// <summary>Record that <paramref name="intermediate"/> holds the value of the written <paramref name="written"/>.</summary>
    public void RecordIntermediate(BoundOperand intermediate, BoundOperand written) => _writtenOperand[intermediate] = written;

    /// <summary>The operand as written: <paramref name="o"/> itself unless it is a recorded intermediate.</summary>
    internal BoundOperand Written(BoundOperand o) => _writtenOperand.TryGetValue(o, out var w) ? w : o;

    /// <summary>The §2023:8.8.4.2.12 element-order lowering — per unit, stateless beyond the context.</summary>
    private readonly StrongGroupComparison _strongGroups = new(ctx);

    /// <summary>Bind a comparison operand: a non-numeric literal, a sole data reference, or a numeric expression.</summary>
    /// <para>⛔ AN ADDRESS-IDENTIFIER IS A RELATION OPERAND: §2023:8.8.4.2.2 Format 3 prints
    /// identifier-3 / identifier-4, §2023:8.4.3.1.2 identifier FORMAT 9 is an identifier, and §2023:8.4.3.11.4 GR1 /
    /// §2023:8.4.3.13.4 GR1 make it "a unique data item of class pointer" — so it binds through the ONE
    /// address-identifier binder into a <see cref="BoundAddressOperand"/>, and the §2023:8.8.4.2.3 SR5 band
    /// (<c>RelationConditionRules.CheckRelationalOperands</c>) screens its class and category like any pointer
    /// operand. A refused operand has been reported by that binder.</para>
    internal BoundOperand ComparisonOperand(Core.ComparisonOperandContext operand) =>
        operand.addressIdentifier() is { } ai
            ? host.AddressId.AddressIdentifierOperand(ai, "a relation condition")
            : ComparisonOperandOf(operand.valueOperand());

    /// <summary>Bind a <c>valueOperand</c> as a comparison operand: the ONE body of <see cref="ComparisonOperand"/>,
    /// the boolean-alt unwrap path, and EVALUATE's subject and object operands (<c>EvaluateOperands.BindValueOperand</c>,
    /// whose pair §2023:14.9.13.4 GR4a.6 "is considered to be a conditional expression" of the form
    /// <c>selection-subject = selection-object</c>). The EVALUATE binder calls this one
    /// dispatch rather than keeping an arm-for-arm copy, so a parenthesized operand maps to the item it encloses in both. <paramref name="role"/>
    /// names the operand in the refusal of a shape no arm reads.</summary>
    internal BoundOperand ComparisonOperandOf(Core.ValueOperandContext? vo, string role = "comparison operand")
    {
        using var _ = ctx.Edition.At(vo);   // every refusal below is about this operand
        var operand = BindComparisonOperand(vo, role).PlacedAt(vo);
        // The literal the operand stands for, for the post-bind reader of what a relation tests for (FLAG-14 e and f). A folded
        // function-identifier's value is no literal the source wrote or named.
        if (vo is not null && operand is BoundStringLiteral or BoundAllLiteral or BoundNumericLiteral { FunctionValue: false })
            ctx.Data.State.ResolvedOperands.RecordLiteral(vo, operand);
        return operand;
    }

    private BoundOperand BindComparisonOperand(Core.ValueOperandContext? vo, string role)
    {
        // §2023:8.8.3.3 GR3: a concatenation expression folds to (and compares as) the equivalent single literal.
        // Through the ONE literal mapping, which has the hexadecimal arm: `IF A = X"6162"` — conforming source, since §2023:8.8.4.2.1 bars only a relation whose operands are BOTH
        // literals (the rule is the
        // clause's UNNUMBERED closing sentence, so the citation is bare — never "r13", which is "Two compatible
        // variable-length groups" and which cite.py's rule_path nonetheless prints) and
        // §2023:8.3.3.2 Format 2 makes X"…" an alphanumeric literal — would fall past every arm here and stage loud as
        // "comparison operand" at run time, while the SAME literal works in a MOVE (DA3).
        // §2023:8.4.3.10.3 SR1: a relation condition is a context NULL may occupy — the checkpoint's §2023:8.8.4.2.3 SR5
        // band then decides it against the other operand (pointer / object / message-tag only, COBOL0869).
        if (host.Literal.NullAdmittingOperand(vo?.nonNumericLiteral()) is { } litOp) return litOp;
        if (cond.Boolean.EnclosedBooleanOperand(vo) is { } enclosedBoolean) return enclosedBoolean;
        if (vo?.arithmeticExpression() is { } expr)
            return SoleOperand.FormOf(expr) switch
            {
                SoleOperandForm.DataReference d => host.Operand.FieldOperand(d.Reference),
                // ⛔ THE SOLE-FUNCTION SHORT-CIRCUIT, the fourth member of the family above and
                // the one whose absence made the §2023:8.8.1.1 intrinsic screen unwidenable. §2023:15.2 gives a function
                // "the class and category" of its result and says it "may be used anywhere a sending data item
                // of that class and category may be specified", so a SOLE alphanumeric function is a legal
                // §2023:8.8.4.2.1 relation operand — `IF FUNCTION LOWER-CASE(X) = Y`, six NIST IF-suite programs.
                // Reaching it through the expression spine instead would hand it to ConditionBinder.BindPrimary's arithmetic screen.
                // A PARENTHESIZED form is deliberately NOT
                // short-circuited: `(FUNCTION LOWER-CASE(X))` is "an arithmetic expression enclosed in
                // parentheses" (§2023:8.8.1.1) and the single-child descent gives that for free.
                SoleOperandForm.Function f => IntrinsicBinder.OperandOf(host.Intrinsic.BindIntrinsic(f.Call), functionValue: true),
                // Its §2023:8.4.3.1.2 Format-4 twin: a SOLE inline method invocation "references a
                // temporary data item with the same class, category, and content as the temp-identifier" (ISO
                // §2023:8.4.3.4.4 GR1), so an alphanumeric-returning one is a legal relation operand exactly as a sole
                // alphanumeric function is. The expression spine's §2023:8.8.1.1 screen reads an invocation's class
                // too, so the sole form must be short-circuited here for the same reason as the function.
                // An object-view and SELF ride the same reduction: §2023:8.8.4.2.15, "An operand of class
                // object may be compared with another operand of class object" — `IF O = SELF`, `IF U AS C = D`.
                SoleOperandForm.OoIdentifier o => host.OoIdentifier.OoIdentifierOperand(o.Identifier),
                SoleOperandForm.PredefinedObject p => host.OoIdentifier.OoIdentifierOperand(p.Identifier),
                // A sole numeric LITERAL stays a literal operand — against an alphanumeric/group operand it
                // participates as its WRITTEN character form, leading zeros intact (ISO §2023:8.8.4.2.1), which a
                // computed wrapper would lose.
                SoleOperandForm.NumericLiteral n => host.Literal.NumericLiteralOperand(n.Text),
                SoleOperandForm.Compound => CompoundOperand(expr),
            };
        return BoundFailure.Refused<BoundOperandError>(ctx.Edition, role);
    }

    /// <summary>⛔ A COMPOUND RELATION OR EVALUATE OPERAND IS AN ARITHMETIC EXPRESSION, NEVER THE ITEM OR LITERAL IT
    /// ENCLOSES. Every sole shape — a data reference, a function-identifier, an OO identifier, a
    /// numeric literal — has its own arm above; what reaches here carries an operator, a unary sign or enclosing
    /// parentheses, so it is an arithmetic expression (§2023:8.8.1.1, "an arithmetic expression enclosed in
    /// parentheses"), and §2023:8.8.1.2 GR1 makes a parenthesized value "a single operand", not the data item. The bound
    /// expression drops the grouping parentheses, so <c>(C)</c> binds to the same <see cref="BoundNumRef"/> as
    /// <c>C</c> and <c>(3)</c> to the same <see cref="BoundNumLiteral"/> as <c>3</c>; the former mapping here
    /// (<see cref="IntrinsicBinder.OperandOf"/>) then handed back a field or literal operand, and the §2023:8.8.4.2.5
    /// screen admitted <c>A = (C)</c>, <c>A = B OR (C)</c> and <c>A = (3)</c> over an alphanumeric A as if the bare
    /// item or literal had been written ("The numeric integer operand shall be an integer literal or an integer
    /// numeric data item of usage display or national"), while it refused <c>A = (C + 0)</c>. Wrapping every shape
    /// as the computed operand it is makes the screen see an arithmetic expression for all of them; against a
    /// numeric operand the comparison is numeric either way, so no conforming value changes. The bind keeps the
    /// §2023:8.8.1.1 operand screen, so no index-name or index data item is inside it.</summary>
    internal BoundOperand CompoundOperand(Core.ArithmeticExpressionContext expr) =>
        host.Expr.BindExpr(expr) switch
        {
            BoundExprError err => BoundFailure.Carry<BoundOperandError>(err.Feature, err.IsUnbuilt),
            var e => new BoundComputedOperand(e) { ExpressionAsWritten = true }.PlacedAt(expr),
        };
}
