// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>What may stand as an operand of an arithmetic expression (ISO §2023:8.8.1.1), and the refusal of what may not: the class of an item
/// and of an identifier that references a temporary, an index-name outside the contexts of §2023:13.18.38.3 SR7, a nonnumeric literal.
/// <see cref="OperandContextRules"/> says which of the rules govern the position.</summary>
internal sealed class ArithmeticOperandScreen(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The §2023:13.18.38.3 SR7 screen for an INDEX-NAME reached as an expression operand (kb/Work R29 —
    /// the arithmetic sibling of R16's statement-slot screen). r7's closed context list admits an index-name
    /// in a subscript, PERFORM/SEARCH VARYING, SET, and a relation condition — those positions bind under
    /// <see cref="OperandContext.ArithmeticIndexWindow"/> or <see cref="OperandContext.ArithmeticIndexNameWindow"/>
    /// (the two rows differ only on §2023:13.18.60.3 SR10's index DATA item) and pass through. The
    /// report writer's VARYING is NOT r7's "VARYING phrase of a PERFORM statement" and takes this screen. A true arithmetic position
    /// (COMPUTE and the arithmetic verbs, RETRY, CONTINUE AFTER, a reference-modification bound per
    /// §2023:8.4.3.3.3 SR4 …) or a compound function-argument expression is NOT in the list and §2023:8.8.1.1 does not
    /// name index-names among arithmetic operands — the classic vendor extension (GnuCOBOL computes the
    /// occurrence number), so the disposition is the DA6/PB1 shape: strict = reject with the r7 citation,
    /// <c>--permissive</c> = the documented coercion (the occurrence number computes, with a warning).
    /// CallByValue keeps its own §2023:14.9.4.3 SR22 screen and is deliberately not intercepted here.
    /// <para>⚠ THE STOP RUN / GOBACK STATUS OPERAND IS NOT ONE OF THIS METHOD'S CALLERS, AND IS NOT
    /// "a true arithmetic position". §2023:14.9.42.2 writes
    /// the slot <c>{identifier-1 | literal-1}</c>, not <c>arithmetic-expression-1</c>, so §2023:8.8.1.1 does not govern
    /// it; <c>TerminationStatusBinder.BindTerminationStatus</c> binds it as the position's own operand and screens
    /// r7 there through R16's <see cref="OperandBinder.ScreenIndexNameOperand"/> — an IDENTIFIER-slot posture (unconditional
    /// Error, no coercion to offer), not this one. The slot is named here only to say it is not a caller.</para>
    /// <para>The lane split across r7's four sites is written down once, in
    /// <see cref="ReferenceResolver"/><c>.IndexNameInPositionError</c>: an ARITHMETIC position takes THIS
    /// method's two lanes, an IDENTIFIER slot takes R16's single one.</para></summary>
    internal BoundExpr IndexNameExpr(Core.DataReferenceContext dref, string ix, OperandContext context)
    {
        using var _ = ctx.Edition.At(dref);
        var written = WrittenSource.Of(dref);
        if (context.Rules().IndexNameScreen)
        {
            if (ctx.Edition.Permissive)
                ctx.Edition.Warning(DiagnosticCatalog.IndexNameContext,
                    $"the index-name '{written}' is used as an arithmetic operand; {ctx.Edition.Edition.AdmitsIndexNameOnly()} "
                    + "in a subscript, PERFORM/SEARCH VARYING, SET, or as an operand OF a "
                    + "relation condition, never inside an arithmetic expression"
                    + ctx.Edition.Edition.Cite("", " (§2023:8.8.4.2.13)", " (§2002:8.8.4.1.1.10)", " (§2014:8.8.4.1.1.10)") + " — accepted under "
                    + "--permissive, computing the occurrence number");
            else
            {
                ctx.Edition.Error(DiagnosticCatalog.IndexNameContext,
                    $"the index-name '{written}' is not an arithmetic operand ({EditionInfo.Designated(ctx.Edition.Edition.NotArithmetic())}; "
                    + $"{ctx.Edition.Edition.AdmitsIndexNameOnly()} in a subscript, PERFORM/SEARCH "
                    + "VARYING, SET, or as an operand OF a relation condition, never inside an arithmetic "
                    + "expression" + ctx.Edition.Edition.Cite("", ", §2023:8.8.4.2.13", ", §2002:8.8.4.1.1.10", ", §2014:8.8.4.1.1.10") + "). SET a data item to the index first "
                    + $"(SET data-item TO {written}) — or --permissive accepts it as the occurrence "
                    + "number");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"index-name '{written}' in an arithmetic expression");
            }
        }
        return new BoundIndexRef(ix);
    }

    /// <summary>The §2023:8.8.1.1 class screen for a resolved data reference used as an expression operand (DA6).
    /// <para>
    /// Decoding the digit characters of an alphanumeric shape is INCONSISTENT (a group of <c>PIC X</c> leaves
    /// computes, while a group of <c>PIC 9</c> leaves compiles and then THROWS at run time), so the operand whose
    /// digits are unambiguous would fail and the merely-textual one succeed. Owner decision: reject under strict
    /// conformance, keep the leniency DIALECT-GATED behind <c>--permissive</c> (the standing rule that every
    /// leniency is dialect-gated).
    /// </para>
    /// <para>
    /// Reuses <c>COBOL0844</c> rather than minting a code: 0844 already IS "not a numeric operand (ISO
    /// §2023:8.8.1.1)", raised by <see cref="NonNumericAliasExpr"/> for a non-numeric constant-name and for a
    /// national/boolean literal in this same position. A data item is the third shape of ONE rule, not a new rule.
    /// </para></summary>
    internal BoundExpr OperandRef(Place p, OperandContext context, ArithmeticStatementRule? statement = null)
    {
        using var _ = ctx.Edition.On(p);
        // BOTH arithmetic contexts: ArithmeticIndexWindow differs ONLY in the index-name
        // interception (handled before this point), exactly as the enum doc states — the eleven call
        // sites (SET, PERFORM/SEARCH VARYING, compound subscripts, compound relation/EVALUATE operands) use the
        // window context, and a guard that named only Arithmetic would let `SET IX TO <PIC X item>` silently digit-decode
        // under STRICT while `ADD` draws 0844. The arithmetic contexts are the rows of
        // <see cref="OperandContextRules.Rules"/> that declare NumericClassScreen, so they cannot drift apart
        // again (the index window is two rows).
        // ⛔ THE VERDICT IS THE ONE CLASSIFIER'S, not this method's: a private category
        // switch deciding admissibility would lack an index-data-item arm, so `COMPUTE N = IDX + 1` with `01 IDX
        // USAGE INDEX` would compile clean under STRICT and compute the occurrence number — while the receiving-side
        // twin ScreenResultant rejects it. NonNumericOperandKind only DESCRIBES a rejection the
        // §2023:8.5.2.1 Table-2 classifier has already made.
        var rules = context.Rules();
        // Where a statement may NAME an index data item (§2023:13.18.60.3 SR10) is asked at the statement funnel, of every
        // name the statement writes (ExplicitReferenceRules); this is the class question of the position alone.
        if (rules.NumericClassScreen && !ClassScreenAdmits(new BoundFieldOperand(p), context))
        {
            string what = NonNumericOperandKind(p, ctx.Edition.Edition);
            bool decodable = IntrinsicArgumentRules.IsDigitDecodable(new BoundFieldOperand(p));
            if (ctx.Edition.Permissive && decodable)
                ctx.Edition.Warning(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand ({OperandCitation(statement)}); accepted "
                    + "under --permissive, decoding its digit characters as an unsigned integer");
            else
            {
                ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand: {OperandRequirement(statement)}."
                    + PermissiveDecodingHint(decodable));
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{what} as a numeric operand ({OperandCitation(statement)})");
            }
        }
        return new BoundNumRef(p);
    }

    /// <summary>The §2023:8.8.1.1 operand screen over a RESOLVED place that is read as an arithmetic-expression operand
    /// without being re-bound from its reference — an EVALUATE selection subject spliced into a sign condition
    /// (§2023:14.9.13.3 SR8). It is the very body <see cref="ArithmeticExpressionBinder.RefExpr"/> runs after resolution, so a
    /// reference-modified subject (§2023:8.4.3.3.4 GR6, class alphanumeric), a group, an index data item or any other
    /// non-numeric place is refused here exactly as the written <c>IF X(1:2) IS POSITIVE</c> refuses it, and the verdict
    /// has no second copy. Returns the operand expression, or the refusal.</summary>
    internal BoundExpr ScreenPlaceOperand(Place p) => OperandRef(p, OperandContext.Arithmetic);

    /// <summary>The §2023:13.18.38.3 SR7 index-name screen for an INDEX-NAME selection subject spliced into a sign
    /// condition (§2023:14.9.13.3 SR8): the very body the written <c>IF IX IS POSITIVE</c> runs
    /// (<see cref="IndexNameExpr"/>, under <see cref="OperandContext.Arithmetic"/>), so the verdict has no second copy.</summary>
    internal BoundExpr ScreenIndexNameSignOperand(BoundIndexRef ix, Core.DataReferenceContext dref) =>
        IndexNameExpr(dref, ix.IndexField, OperandContext.Arithmetic);

    /// <summary>A human-readable description of WHY a place is not a numeric operand — the DESCRIPTION half only.
    /// <para>
    /// ⛔ IT DOES NOT DECIDE. A private re-statement of §2023:8.5.2.1 Table 2 would have to carry an arm for an index
    /// DATA item (<c>PicInfo.IndexItem</c> carries category NUMERIC for the storage model, so it would fall through the
    /// category arms), a pointer and an object reference, as the receiving-side twin <see cref="ArithmeticReceiverBinder.ScreenResultant"/>
    /// does; two arms of one rule must not be written twice. The verdict is <see cref="IntrinsicArgumentRules.IsArithmeticOperandClass"/>'s, over
    /// the ONE Table-2 classifier, and this method is called only AFTER that verdict is "reject". Its arms are
    /// therefore TOTAL: the trailing class-named arm catches every shape the specific ones do not.
    /// </para>
    /// <para>
    /// ⛔ <b>A NUMERIC-EDITED ITEM IS REJECTED (owner decision).</b> The arm is derived from what
    /// §2023:8.8.1.1 ADMITS, not from what de-editing CAN do ("a numeric-EDITED item de-edits to a defined numeric
    /// value" does not make it admissible). The
    /// standard decides it three ways, all validated with <c>cite.py --check</c>:
    /// <list type="bullet">
    ///   <item>§2023:8.8.1.1 admits "an identifier referencing a <b>numeric data item</b>", and §2023:8.5.2.13 says such an
    ///         item "is referred to as a <b>numeric-edited data item</b>" — a DISTINCT defined term. Table 2
    ///         (§2023:8.5.2.1) puts category numeric-edited in class ALPHANUMERIC (usage display) or NATIONAL, never
    ///         class numeric. It is neither the class nor the category §2023:8.8.1.1 names.</item>
    ///   <item>Every de-editing rule in the standard is a MOVE/editing rule — §2023:14.9.25.4 GR6d.1 ("de-editing
    ///         establishes the operand's numeric value"), the CURRENCY SIGN and LOCALE clauses. GR6d1 has to
    ///         GRANT de-editing for the MOVE, which it would not need to do if de-editing were generally
    ///         available to any numeric context.</item>
    ///   <item>§2023:15.3's integer type 6 offers "an arithmetic expression … or an <b>integer data item</b>" as its
    ///         only two alternatives; a numeric-edited item is neither.</item>
    /// </list>
    /// The sibling <c>IntrinsicArgumentRules</c> 'n' arm refutes this same reading (its negative
    /// fixture <c>pb1-numeric-arg-numeric-edited</c> pins it), so the two screens agree on §2023:8.8.1.1. ⚠ This changes ONLY what an ARITHMETIC operand may be — the
    /// 's' string family still admits a numeric-edited item, because Table 2 genuinely makes it class
    /// alphanumeric and a CLASS rule means what it says.
    /// </para></summary>
    private static string NonNumericOperandKind(Place p, EditionInfo edition) => p switch
    {
        // ⛔ NEITHER ARM SPELLS A CLASS OF ITS OWN. Both said "class alphanumeric" outright, which
        // told the user a GROUP-USAGE BIT group (class boolean, §2023:8.5.2.5 GR3)), a GROUP-USAGE NATIONAL group (class
        // national, §2023:8.5.2.10 GR3) and a reference-modified national item (§2023:8.4.3.3.4 GR6) were alphanumeric: one
        // rule written in two places. The class is ClassNameOf's, over the ONE §2023:8.5.2.1 classifier.
        RefModPlace =>
            $"a reference-modified operand of class {IntrinsicArgumentRules.ClassNameOf(p)} ("
            + edition.CiteRule("§1985:IV.4.3.8.4.4 GR2", "§2023:8.4.3.3.4 GR6", y2002: "§2002:8.4.2.3.3 GR6", y2014: "§2014:8.4.2.3.3 GR6") + ")",
        _ when p.Item.IsGroup =>
            $"group item '{p.Item.DisplayName}' of class {IntrinsicArgumentRules.ClassNameOf(p)} ("
            + edition.CiteRule("§1985:IV.4.3.3", "§2023:8.5.2.1", y2002: "§2002:8.5.2", y2014: "§2014:8.5.2") + ")",
        // The INDEX arm the old switch lacked: §2023:8.5.2.1 Table 2 puts an index data item in class
        // INDEX, and §2023:13.18.60.3 SR10's closed reference list — "a SEARCH or SET statement, a relation condition,
        // an intrinsic function argument" — has no arithmetic-operand entry. Named by the same words
        // ScreenResultant already used for the receiving side, so the two halves of one rule read alike.
        _ when p.Item.Pic is { Usage: Usage.Index } =>
            $"item '{p.Item.DisplayName}', an index data item ("
            + edition.Cite("", "class index, ISO §2023:8.5.2.1 Table 2; ",
                    y2002: "class index, ISO §2002:8.5.2 Table 3; ",
                    y2014: "class index, ISO §2014:8.5.2 Table 3; ")
            + edition.IndexDataItemRule() + ")",
        _ when p.Item.Pic is { Category: PicCategory.NumericEdited } =>
            $"item '{p.Item.DisplayName}' of category numeric-edited (a numeric-edited data item is not a NUMERIC "
            + edition.Cite("data item — §1985:IV.4.3.3, whose numeric edited category is of the alphanumeric class)",
                "data item — ISO §2023:8.5.2.13 + §2023:8.5.2.1 Table 2; de-editing is a MOVE rule, §2023:14.9.25.4 GR6d.1)",
                    y2002: "data item — ISO §2002:8.5.2.10 + §2002:8.5.2 Table 3; de-editing is a MOVE rule, §2002:14.8.24.3 GR4b)",
                    y2014: "data item — ISO §2014:8.5.2.11 + §2014:8.5.2 Table 3; de-editing is a MOVE rule, §2014:14.9.24.3 GR6d.1)"),
        // NO EditMask condition: an alphanumeric-edited/national-edited picture is modeled as
        // Category Alphanumeric/National WITH an EditMask (there is no *Edited enum member for them), and the
        // old `EditMask: null` pattern let `ADD <PIC XXBXX> TO N` slip past the screen and digit-decode under
        // STRICT — the --permissive leniency applied unconditionally. Edited or plain, class alphanumeric or
        // national is not class numeric (ISO §2023:8.5.2.1 Table 2 / §2023:8.8.1.1).
        _ when p.Item.Pic is { Category: PicCategory.Alphanumeric or PicCategory.National } pic =>
            $"item '{p.Item.DisplayName}' of category {ItemCategory.CategoryName(pic)}"
            + (pic.EditMask is not null ? edition.Cite(
                " (an edited item is not a NUMERIC data item — §1985:IV.4.3.3)",
                " (an edited item is not a NUMERIC data item — ISO §2023:8.5.2.1 Table 2; the de-editing grant is MOVE's alone, §2023:14.9.25.4 GR6d.1)",
                    y2002: " (an edited item is not a NUMERIC data item — ISO §2002:8.5.2 Table 3; the de-editing grant is MOVE's alone, §2002:14.8.24.3 GR4b)",
                    y2014: " (an edited item is not a NUMERIC data item — ISO §2014:8.5.2 Table 3; the de-editing grant is MOVE's alone, §2014:14.9.24.3 GR6d.1)") : ""),
        // ⛔ TOTAL BY CONSTRUCTION. The classifier has already said "not class numeric", so there is no
        // admissible shape left to fall through to — a pointer, a program-pointer, an object reference and an
        // elementary boolean item all land here and are NAMED rather than silently admitted (which is what the
        // former `_ => null` did for the first three).
        _ => $"item '{p.Item.DisplayName}' of class {IntrinsicArgumentRules.ClassNameOf(p)} ({EditionInfo.Designated(edition.ClassRule())})",
    };

    /// <summary>Reject a non-numeric literal alias in a numeric-expression position (ISO §2023:8.8.1.1 — arithmetic
    /// operands shall be numeric): a constant-name stands for its literal (§2023:13.10.3 SR2), and a symbolic-character is a
    /// figurative constant other than ZERO, the only one §2023:8.3.3.6.3 SR1a admits where a literal is restricted to
    /// numeric (it does not fall to name resolution to be reported "not defined"). Mirrors the written
    /// national/boolean-literal rejection above (COBOL0844).</summary>
    internal BoundExprError NonNumericAliasExpr(LiteralOperandBinder.LiteralAlias alias, ArithmeticStatementRule? statement = null)
    {
        if (statement is not null)
        {
            ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, (alias.Constant is { } named
                    ? $"constant-name '{alias.Word}' substitutes a literal of category {ItemCategory.CategoryName(named.Category)}"
                    : $"symbolic-character '{alias.Word}' is a figurative constant other than ZERO")
                + $" and is not a numeric operand: {statement.LiteralRequirement(ctx.Edition.Edition)}");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"'{alias.Word}' as a numeric operand");
        }
        ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, alias.Constant is { } k
            ? $"constant-name '{alias.Word}' substitutes a literal of category {ItemCategory.CategoryName(k.Category)} and is not a numeric operand "
                + $"(ISO {ctx.Edition.Edition.ArithmeticCitation()} / "
                + ctx.Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2") + ")"
            : $"symbolic-character '{alias.Word}' is a figurative constant other than ZERO and is not a numeric operand "
                + ctx.Edition.Edition.Cite(
                    "(§1985:VI.6.2.1 — the only figurative constant an arithmetic expression admits is ZERO (ZEROS, ZEROES))",
                    "(ISO §2023:8.8.1.1; §2023:12.3.7.4 GR11a; §2023:8.3.3.6.3 SR1a)",
                    y2002: "(ISO §2002:8.8.1; §2002:12.2.6.3 GR11a; §2002:8.3.1.2.5.2 SR1a)",
                    y2014: "(ISO §2014:8.8.1; §2014:12.3.6.3 GR11a; §2014:8.3.1.2.5.2 SR1a)"));
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"'{alias.Word}' in a numeric context");
    }

    /// <summary>⛔ THE ONE NUMERIC READING OF THE FIGURATIVE ZERO AS AN ARITHMETIC OPERAND (ISO §2023:8.8.1.1: "the
    /// figurative constant ZERO (ZEROS, ZEROES)"), for both forms the parse gives it: the figurative-constant node of a
    /// sole operand (<c>ADD ZERO TO X</c>, <c>COMPUTE X = ALL ZERO</c>, through <see cref="NonNumericInNumericContext"/>)
    /// and the <c>[ALL] ZERO_ARITH</c> primary that an operator or a parenthesis beside it makes (<c>1 + ALL ZERO</c>,
    /// through <see cref="ArithmeticExpressionBinder.BindPrimary"/>). The value is 0 either way (§2023:8.3.3.6.4 GR4). ALL is
    /// §2023:8.3.3.6.2 Format 1's optional word, and §2023:8.3.3.6.3 SR1a) ("If the literal is restricted to a numeric literal,
    /// the only figurative constant permitted is ZERO (ZEROS, ZEROES) without the ALL phrase") gives it an EDITION
    /// edge (VCR Table 7 row 7.28: redundant at 85, COBOL0902 from 2002), asked here through the ONE
    /// gate the VALUE clause asks, so the two forms cannot disagree.</summary>
    /// <param name="spelling">The operand as written, for the diagnostic (<c>ALL ZEROS</c>).</param>
    /// <param name="where">The position clause suffix (see <see cref="NonNumericInNumericContext"/>), or empty.</param>
    internal BoundNumLiteral ZeroOperand(bool writtenAll, string spelling, string where)
    {
        if (writtenAll)
            FigurativeAssociation.GateAllZeroAsArithmeticOperand(ctx.Edition.Edition, ctx.Edition.Sink, spelling, where);
        return new BoundNumLiteral("0") { FigurativeZero = true };
    }

    /// <summary>⛔ THE ONE <c>nonNumericLiteral</c> → NUMERIC-CONTEXT reading (ISO §2023:8.8.1.1), the numeric-side twin
    /// of <see cref="LiteralOperandBinder.NonNumericLiteralOperand"/>. Returns null when the node is absent (so the caller falls back to
    /// its numeric literal), the constant zero for figurative ZERO — the ONE figurative §2023:8.8.1.1 admits — and a
    /// diagnosed <see cref="BoundExprError"/> for every other alternative.
    /// <para>
    /// ⛔ WHY IT IS A SPLIT AND NOT A NEW DISPATCH. This body was reachable only through a
    /// <c>Core.LiteralContext</c>, and the grammar's <c>valueOperand : arithmeticExpression | nonNumericLiteral</c>
    /// puts a BARE <c>NonNumericLiteralContext</c> under <c>comparisonOperand</c> — no <c>literal</c> wrapper — so
    /// <see cref="ArithmeticExpressionBinder.BindOperandExprCore"/>'s walk had no arm for it, drained, and returned <c>BoundNumLiteral("0")</c>:
    /// <c>IF "ABC" IS POSITIVE</c> compiled clean and evaluated <c>0 &gt; 0</c>. Copying the dispatch into the walk
    /// would have made a SECOND hand-maintained list of the literal forms, which is DA3's defect exactly (three
    /// copies, one missing the hexadecimal arm). One body, two entries.
    /// </para></summary>
    /// <param name="positionRule">The clause that closes THIS position's operand list, appended to the diagnostic so
    /// the programmer is sent to the rule they broke rather than to §2023:8.8.1.1 alone (the COBOL1628 lesson) —
    /// e.g. the sign condition's §2023:8.8.4.7.3 SR1. Null in a plain arithmetic position, where §2023:8.8.1.1 IS the rule.</param>
    internal BoundExpr? NonNumericInNumericContext(Core.NonNumericLiteralContext? nn, string text, string? positionRule, ArithmeticStatementRule? statement = null)
    {
        if (nn is null) return null;
        using var _ = ctx.Edition.At(nn);   // the refusal of a non-numeric literal stands at the literal
        string where = positionRule is null ? "" : $" — {positionRule}";
        // The literal of an arithmetic statement's own format is refused by that statement's rule, whatever kind it is; ZERO,
        // NULL and a literal the edition does not have keep their own arms below.
        BoundExprError RefusedByStatement(ArithmeticStatementRule rule, string what)
        {
            ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand: {rule.LiteralRequirement(ctx.Edition.Edition)}" + where);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{what} as a numeric operand");
        }
        if (nn.concatenationExpression() is not null)
        {
            if (statement is not null) return RefusedByStatement(statement, "a concatenation expression");
            // A concatenation expression is of class alphanumeric, boolean, or national (ISO §2023:8.8.3.2 SR1) —
            // never numeric, so it is not an arithmetic operand (§2023:8.8.1.1): the same 0844 posture as a bare
            // national/boolean literal in a numeric context.
            ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, "a concatenation expression is not a numeric operand "
                + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.8.3.2 SR1", "§2023:8.8.3.2 SR1", y2014: "§2014:8.8.3.2 SR1")} "
                + "— class alphanumeric/boolean/national; "
                + $"{EditionInfo.Designated(ctx.Edition.Edition.ArithmeticCitation())} — arithmetic operands shall be numeric)" + where);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"concatenation expression '{text}' in a numeric context");
        }
        if (nn.figurativeConstant() is { } fig)
        {
            // ⛔ §2023:8.3.3.6.3 SR1a IS ENFORCED HERE, NOT MERELY QUOTED. SR1a: "If the literal is
            // restricted to a numeric literal, the only figurative constant permitted is ZERO (ZEROS, ZEROES)
            // WITHOUT the ALL phrase." This position IS SR1a's antecedent, derived and not assumed: §2023:8.8.1.1
            // enumerates what an arithmetic expression may be — "an identifier referencing a numeric data item,
            // a NUMERIC LITERAL, the figurative constant ZERO (ZEROS, ZEROES)" — so the literal admitted here is
            // restricted to a numeric literal, and the figurative it names is the bare word, never ALL ZERO.
            // ⚠ THE TEST IS `ALL() is null`, AND THE PREVIOUS COMMENT'S MECHANISM WAS FALSE. It claimed "the
            // grammar routes the bare word to ZERO() and every ALL form to allLiteral()"; `figurativeConstant`
            // has a DISTINCT `ALL ZERO` alternative (CobolExpressions.g4), so for `ALL ZEROS` both `ALL()` and
            // `ZERO()` are non-null and the old `fig.zeroWord() is not null` arm admitted it. Measured before the
            // fix: `IF ALL ZEROS IS POSITIVE` compiled clean and evaluated `0 > 0`, under a comment quoting the
            // very rule that bars it — a citation enforcing nothing is worse than no citation.
            // ZERO with or without ALL: the ALL half's edition edge is ZeroOperand's.
            if (fig.zeroWord() is not null)
                return ZeroOperand(writtenAll: fig.ALL() is not null, ConcatFolder.Spelling(fig), where);
            if (statement is not null) return RefusedByStatement(statement, $"figurative constant '{ConcatFolder.Spelling(fig)}'");
            // The bare BoundExprError here carried no diagnostic and rendered as a RUNTIME NotImplemented —
            // the wrong stage for a syntax-rule violation.
            ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"figurative constant '{ConcatFolder.Spelling(fig)}' is not a numeric "
                + ctx.Edition.Edition.Cite(
                    "operand (§1985:VI.6.2.1 — the only figurative constant an arithmetic expression admits is ZERO "
                    + "(ZEROS, ZEROES))",
                    "operand (ISO §2023:8.8.1.1 — the only figurative constant an arithmetic expression admits is ZERO "
                    + "(ZEROS, ZEROES); §2023:8.3.3.6.3 SR1a — where the literal is restricted to a numeric literal, ZERO "
                    + "is permitted WITHOUT the ALL phrase)",
                    y2002: "operand (ISO §2002:8.8.1 — the only figurative constant an arithmetic expression admits is ZERO "
                    + "(ZEROS, ZEROES); §2002:8.3.1.2.5.2 SR1a — where the literal is restricted to a numeric literal, ZERO "
                    + "is permitted WITHOUT the ALL phrase)",
                    y2014: "operand (ISO §2014:8.8.1 — the only figurative constant an arithmetic expression admits is ZERO "
                    + "(ZEROS, ZEROES); §2014:8.3.1.2.5.2 SR1a — where the literal is restricted to a numeric literal, ZERO "
                    + "is permitted WITHOUT the ALL phrase)") + where);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"figurative constant '{ConcatFolder.Spelling(fig)}' in a numeric context");
        }
        var quoted = QuotedLiteral.In(nn);
        if (quoted is { Class: LiteralClass.National or LiteralClass.Boolean } other)
        {
            // Below COBOL-2002 the literal is no literal of the edition: its format gate (LiteralScreen.GateFormat) is its one
            // report, and that refusal is carried into this value channel without a rule of its own; no rule about the
            // operand it would be is asked (a refused literal, kb/Work PB7430, PB7431).
            if (!LiteralScreen.EditionHasClass(other.Class, ctx.Edition.Edition))
                return BoundFailure.Carry<BoundExprError>($"literal '{text}' in a numeric context", unbuilt: false);
            if (statement is not null) return RefusedByStatement(statement, $"a {(other.Class is LiteralClass.National ? "national" : "boolean")} literal");
            ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"a {(other.Class is LiteralClass.National ? "national" : "boolean")} "
                + $"literal is not a numeric operand ({EditionInfo.Designated(ctx.Edition.Edition.ArithmeticCitation())} — arithmetic operands shall be numeric)" + where);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"literal '{text}' in a numeric context");
        }
        if (quoted is { Class: LiteralClass.Alphanumeric })
        {
            if (statement is not null) return RefusedByStatement(statement, "an alphanumeric literal");
            // this arm must not fall through to BoundNumLiteral carrying the QUOTED text, which the
            // emitter would render into the generated arithmetic — a raw Roslyn error at the wrong stage
            // (the arithmetic sibling of the VALUE-clause screen). Both formats of the alphanumeric literal —
            // quoted and hexadecimal — are of class and category alphanumeric (ISO §2023:8.3.3.2.1).
            ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, "an alphanumeric literal is not a numeric operand "
                + ctx.Edition.Edition.Cite(
                    "(§1985:VI.6.2.1 — an arithmetic expression is an identifier of a numeric elementary item, a numeric "
                    + "literal or the figurative constant ZERO; a nonnumeric literal is none of them)",
                    "(ISO §2023:8.8.1.1 — arithmetic operands shall be numeric; §2023:8.3.3.2.1 — both formats of the "
                    + "alphanumeric literal are of class and category alphanumeric)",
                    y2002: "(ISO §2002:8.8.1 — arithmetic operands shall be numeric; §2002:8.3.1.2.1 — both formats of the "
                    + "alphanumeric literal are of class and category alphanumeric)",
                    y2014: "(ISO §2014:8.8.1 — arithmetic operands shall be numeric; §2014:8.3.1.2.1 — both formats of the "
                    + "alphanumeric literal are of class and category alphanumeric)") + where);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"literal {text} in a numeric context");
        }
        // The predefined NULL in an arithmetic position: no §2023:8.4.3.10.3 SR1 context is one, so it is the ONE SR1
        // refusal (COBOL2576) rather than §2023:8.8.1.1's — NULL is not a literal whose class failed the screen.
        if (nn.predefinedNull() is { } pn)
        {
            host.Literal.RefusePredefinedNull(pn);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"NULL in a numeric context");
        }
        // ⛔ NO SILENT FALL-THROUGH. Every `nonNumericLiteral` alternative the grammar lists is covered above, so
        // reaching here means the RULE grew an alternative this screen has not read — which is exactly the
        // condition that must fail loud rather than be admitted as a number (DESIGN §1.4).
        ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"the literal '{text}' is not a numeric operand "
            + $"({EditionInfo.Designated(ctx.Edition.Edition.ArithmeticCitation())} — arithmetic operands shall be numeric)" + where);
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"literal '{text}' in a numeric context");
    }

    /// <summary>§2023:8.8.1.1's class screen over an ALREADY-BOUND non-data-name identifier — the half of
    /// <see cref="ArithmeticExpressionBinder.BindIdentifierOperand"/> the keyword-omitted function form (§2023:8.4.3.2.3 SR2: a repository
    /// function-name written without the word FUNCTION, which the grammar parses as a data reference) shares
    /// from <see cref="ArithmeticExpressionBinder.RefExpr"/>. Before, that third spelling of a function-identifier bypassed the screen in
    /// EVERY arithmetic position, COMPUTE included (`COMPUTE C =
    /// UPPER-CASE("12") + 1` is rejected under STRICT, not computed as 13).</summary>
    internal BoundExpr ScreenIdentifierOperand(BoundExpr bound, Antlr4.Runtime.ParserRuleContext id, OperandContext context,
        ArithmeticStatementRule? statement = null)
    {
        using var _ = ctx.Edition.At(id);
        if (!context.Rules().NumericClassScreen) return bound;
        var operand = IntrinsicBinder.OperandOf(bound, functionValue: true);
        if (ClassScreenAdmits(operand, context)) return bound;
        string cls =IntrinsicArgumentRules.ClassOf(operand) is { } c ? IntrinsicArgumentRules.Name(c) : "non-numeric";
        string article = cls[0] is 'a' or 'e' or 'i' or 'o' or 'u' ? "an" : "a";
        string what = bound is BoundIntrinsicCall sc
            ? $"FUNCTION {sc.Sig.Name} ({article} {cls} function, {ctx.Edition.Edition.CiteRule("§1985:IV.4.3.3", "§2023:15.2", y2002: "§2002:15.1", y2014: "§2014:15.2")})"
            : id switch
            {
                Core.InlineMethodInvocationContext =>
                    $"the inline method invocation '{WrittenSource.Of(id)}' ({article} {cls} result, ISO §2023:8.4.3.4.4 GR1)",
                Core.ObjectViewContext =>
                    $"the object-view '{WrittenSource.Of(id)}' (an object reference, ISO §2023:8.4.3.5.4 GR1)",
                Core.SelfAndSuperContext =>
                    $"'{WrittenSource.Of(id)}' (an object reference, ISO §2023:8.4.3.8.3 SR7)",
                _ => $"the function-identifier '{WrittenSource.Of(id)}' ({article} {cls} result, {ctx.Edition.Edition.CiteRule("§1985:IV.4.3.3", "§2023:15.2", y2002: "§2002:15.1", y2014: "§2014:15.2")})",
            };
        bool decodable = IntrinsicArgumentRules.IsDigitDecodable(operand);
        if (ctx.Edition.Permissive && decodable)
        {
            ctx.Edition.Warning(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand ({OperandCitation(statement)}); accepted "
                + "under --permissive, decoding its digit characters as an unsigned integer");
            return bound;
        }
        ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand: {OperandRequirement(statement)}."
            + PermissiveDecodingHint(decodable));
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{what} as a numeric operand ({OperandCitation(statement)})");
    }

    /// <summary>⛔ THE ONE VERDICT OF THE CLASS SCREEN, for both its doors (<see cref="OperandRef"/>, <see cref="ScreenIdentifierOperand"/>):
    /// the §2023:8.8.1.1 numeric class (<see cref="IntrinsicArgumentRules.IsArithmeticOperandClass"/>), and — where the position's fourth axis says its
    /// written shape is also a boolean expression (<see cref="OperandContextRules.Rules"/>) — class boolean (§2023:8.8.2), and in
    /// the window of an index-assignment SET class index (§2023:14.9.39).</summary>
    private static bool ClassScreenAdmits(BoundOperand operand, OperandContext context) =>
        IntrinsicArgumentRules.IsArithmeticOperandClass(operand)
        || context.Rules().BooleanOperandAdmitted && IntrinsicArgumentRules.ClassOf(operand) is CobolClass.Boolean
        || context.Rules().IndexOperandAdmitted && IntrinsicArgumentRules.ClassOf(operand) is CobolClass.Index;

    /// <summary>The closing sentence of a strict §2023:8.8.1.1 refusal: the <c>--permissive</c> digit-decoding extension is
    /// named only for an operand it can actually read (<see cref="IntrinsicArgumentRules.IsDigitDecodable"/>).</summary>
    private static string PermissiveDecodingHint(bool decodable) =>
        decodable ? " --permissive accepts it as a digit-decoding extension" : "";

    /// <summary>The citation of the rule that refuses a non-numeric identifier: the arithmetic statement's own, or §2023:8.8.1.1's.</summary>
    private string OperandCitation(ArithmeticStatementRule? statement) =>
        EditionInfo.Designated(statement?.Identifier.In(ctx.Edition.Edition) ?? ctx.Edition.Edition.ArithmeticCitation());

    /// <summary>What that rule requires, with its citation.</summary>
    private string OperandRequirement(ArithmeticStatementRule? statement) =>
        statement?.IdentifierRequirement(ctx.Edition.Edition)
            ?? $"{EditionInfo.Designated(ctx.Edition.Edition.ArithmeticCitation())} {ctx.Edition.Edition.Admits()} in an arithmetic expression";

    /// <summary>The refusal of a <c>receivingIdentifier</c> written in an arithmetic statement's SENDING role that
    /// is not a data reference — an object-view, SELF, SUPER or NULL (class object, or the predefined address), or an
    /// address-identifier (class pointer): none is "an identifier referencing a numeric data item".</summary>
    internal BoundExpr NotNumericIdentifier(Antlr4.Runtime.ParserRuleContext written, ArithmeticStatementRule? statement)
    {
        using var _ = ctx.Edition.At(written);   // the refusal stands at the operand
        string what = $"'{WrittenSource.Of(written)}'";
        ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand: {OperandRequirement(statement)}, "
            + "and it is an object reference, the predefined NULL or an address.");
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{what} as a numeric operand ({OperandCitation(statement)})");
    }
}
