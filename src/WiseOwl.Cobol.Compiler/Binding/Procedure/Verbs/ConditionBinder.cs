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

/// <summary>
/// The boolean-expression / boolean-operator binder (Phase-4 track (a) increment 2; ISO §2023:8.8.2 the operators
/// B-AND/B-OR/B-XOR/B-NOT, §2023:14.9.8 Format-2 boolean COMPUTE, §2023:8.8.4.2.2 the boolean relation, §2023:8.8.4.3 the
/// simple boolean condition). A boolean expression binds into the <see cref="BoundBoolExpr"/> value channel
/// (a '0'/'1' string world, D-B1) — never the numeric or DISPLAY operand channels. Operand SHAPES are validated
/// here (the COBOL1511 constraint band); the {is2002()}?-gated grammar tiers enforce the §2023:8.8.2 formation
/// rules structurally, and the operators are unreachable below 2002 (so no binder-side introduction gate — the
/// XOR precedent: the grammar predicate + the parse-layer hint ARE the gate).
/// P7 Step 10o: the WHOLE condition/relation/boolean channel as ONE collaborator over
/// <see cref="BinderContext"/> — the .Boolean partial + the core channel (AbbrevCarry / BindCondition family
/// / BindComparison / BindSoleOperandCondition / <see cref="CheckedRelational"/> [THE one BoundRelational
/// checkpoint] / ConditionOf / SoleDataRef / SoleNumLiteral) merged, because the two halves are
/// bidirectionally coupled (BindPrimary→BindPrimaryBoolean; the boolean alt→CheckedRelational/
/// ComparisonOperandOf). AbbrevCarry is hoisted out of the god class WITH its source-order threading intact.
/// RECORDED deviations from the plan text: (a) the collaborator host edges did NOT flip here — the host keeps
/// forwarders and everything flips at once at 10t (less churn, identical behavior); (b) the 1511/relational
/// SR bodies stay INSIDE this binder (no longer god-class inline — the pure StatementValidation lift is
/// deferred to the 10t sweep). The boolean-operator token set is <see cref="BooleanOperatorTokens"/>, read by this
/// binder's <c>HasBoolOp</c>, the parser's look-ahead predicates and the introduction gate alike (kb/Work PB1412 —
/// the VersionConformancePass duplicate this remark once called deliberate is gone).</summary>
internal sealed class ConditionBinder(BinderContext ctx, StatementBinder host)
{
    private BooleanExpressionBinder? _boolean;
    /// <summary>The boolean expression, the boolean relation and the simple boolean condition (ISO §2023:8.8.2, §2023:8.8.4.2.2, §2023:8.8.4.3).</summary>
    internal BooleanExpressionBinder Boolean => _boolean ??= new BooleanExpressionBinder(ctx, host, this);

    private AbbreviatedConditionBinder? _abbreviated;
    /// <summary>The abbreviated combined relation condition and the partial expressions of EVALUATE (ISO §2023:8.8.4.10).</summary>
    internal AbbreviatedConditionBinder Abbreviated => _abbreviated ??= new AbbreviatedConditionBinder(ctx, this);

    private ClassConditionBinder? _class;
    /// <summary>The class condition, its operand screen and a user-defined class-name (ISO §2023:8.8.4.3).</summary>
    internal ClassConditionBinder Class => _class ??= new ClassConditionBinder(ctx, this);

    private RelationConditionBinder? _relation;
    /// <summary>The relation condition and THE one BoundRelational checkpoint (ISO §2023:8.8.4.2).</summary>
    internal RelationConditionBinder Relation => _relation ??= new RelationConditionBinder(ctx, host, this);


    /// <summary>The sole <c>functionCall</c> primary of an arithmetic expression (no operators, signs or
    /// parentheses around it), or null — the function-identifier twin of <see cref="SoleDataRef"/>, over the ONE
    /// <see cref="SolePrimary"/> descent.
    /// <para>⛔ IT ALREADY EXISTED, AND THAT IS THE POINT (kb/Work PB172). PB68 wrote it for the BOOLEAN operand
    /// path — "a function-identifier IS an identifier referencing a temporary data item whose category is the
    /// function's type" — which is the identical §2023:15.2 argument the RELATION path needed. The comparand binder
    /// simply never called it, so a sole function comparand went down the expression spine into
    /// <c>BindPrimary</c>'s arithmetic screen. The missing thing was never the helper; it was the fourth member
    /// of <see cref="ComparisonOperandOf"/>'s short-circuit family.</para></summary>
    public static Core.FunctionCallContext? SoleFunctionCall(Core.ArithmeticExpressionContext expr) =>
        SolePrimary(expr)?.functionCall();

    public BoundCondition BindCondition(IParseTree node) => BindCondition(node, new AbbrevCarry());

    internal BoundCondition BindCondition(IParseTree node, AbbrevCarry carry) => node switch
    {
        Core.ConditionContext c => BindCondition(c.GetChild(0), carry),
        // The condition tiers (§2023:8.8.4.9; NOT > AND > XOR > OR, §2023:8.8.4.11.3), in their LEADING spelling (the first
        // simple condition, never abbreviated) and their SUCCEEDING spelling (every connective's operand, whose
        // leftmost element may be §2023:8.8.4.12's abbreviated relation — kb/Work PB1390). Both fold with the ONE
        // sequence binder, which threads the abbreviation carry through the whole sequence in source order.
        Core.LogicalOrExpressionContext orExpr => BindFlatSequence(orExpr, "||", carry),
        Core.LogicalXorExpressionContext xorExpr => BindFlatSequence(xorExpr, "^", carry),
        Core.LogicalAndExpressionContext andExpr => BindFlatSequence(andExpr, "&&", carry),
        Core.SucceedingXorExpressionContext sXor => BindFlatSequence(sXor, "^", carry),
        Core.SucceedingAndExpressionContext sAnd => BindFlatSequence(sAnd, "&&", carry),
        Core.SucceedingConditionContext sc => BindCondition(sc.GetChild(0), carry),
        // §2023:14.9.13.3 SR5's spine — the SAME three logical tiers with only the leading element elided, so they
        // fold with the SAME sequence binder and inherit its short-circuit / user-function cardinality rules.
        Core.PartialExpressionContext pOr => BindFlatSequence(pOr, "||", carry),
        Core.PartialXorExpressionContext pXor => BindFlatSequence(pXor, "^", carry),
        Core.PartialAndExpressionContext pAnd => BindFlatSequence(pAnd, "&&", carry),
        Core.PartialComparisonContext pc => Abbreviated.BindPartialComparison(pc, carry),
        Core.UnaryLogicalExpressionContext u => u.NOT() is not null
            ? new BoundNot(BindCondition(u.primaryCondition(), carry)) : BindCondition(u.primaryCondition(), carry),
        Core.AbbreviatedRelationContext ar => Abbreviated.BindAbbreviatedRelation(ar, carry),
        Core.NegatedAbbreviatedRelationContext nar => Abbreviated.BindNegatedAbbreviatedRelation(nar, carry),
        Core.PrimaryConditionContext p => BindPrimary(p, carry),
        _ => Refused("unsupported condition form"),
    };

    /// <summary>Bind a left-to-right logical sequence (an OR / XOR / AND chain, leading or succeeding), threading
    /// the abbreviation <paramref name="carry"/> through every operand in SOURCE ORDER so a later abbreviated relation
    /// sees the subject / operator an earlier one established. A lone operand returns its own condition (no wrapper).
    /// A user-function reference in a NON-FIRST operand of an AND/OR chain is CONDITIONALLY evaluated
    /// (§2023:8.8.4.13 GR1 — evaluation stops when the hierarchical level's truth value is determined; r2 — functions
    /// are evaluated "if and when the conditions containing them are evaluated"), so that operand's activations
    /// attach to the operand itself (<c>OperandEvaluationWindow.AttachPerEvaluation</c>) and run only when C#'s matching
    /// short-circuit reaches it. The FIRST operand always evaluates — its activations stay statement-hoisted
    /// (exact) unless an ENCLOSING repeated window drains them. XOR is exempt: both operands are always
    /// required (§2023:8.8.4.9), so a hoist is exact for every XOR operand.</summary>
    private BoundCondition BindFlatSequence(IParseTree ctx, string op, AbbrevCarry carry)
    {
        var parts = new List<BoundCondition>();
        for (int i = 0; i < ctx.ChildCount; i++)
        {
            var ch = ctx.GetChild(i);
            // The AND / OR connective tokens, and the one xorOperator node (XOR / EXCLUSIVE-OR — kb/Work PB1390).
            if (ch is ITerminalNode or Core.XorOperatorContext) continue;
            var udfMark = host.Window.Mark;
            parts.Add(BindCondition(ch, carry));
            if (parts.Count > 1 && op != "^")
                parts[^1] = host.Window.AttachPerEvaluation(parts[^1], udfMark);
        }
        return parts.Count == 1 ? parts[0] : new BoundLogical(op, parts);
    }

    internal BoundCondition BindPrimary(Core.PrimaryConditionContext p, AbbrevCarry carry)
    {
        // COBOL-2002 boolean forms (the boolExprAhead()-gated primaryCondition alt) — a boolean relation
        // (§2023:8.8.4.2.2) or a simple boolean condition (§2023:8.8.4.3).
        if (p.booleanExpression() is { Length: > 0 } be) return Boolean.BindPrimaryBoolean(be, p.comparisonOperator(), carry);
        if (p.comparisonExpression() is { } cmp) return Relation.BindComparison(cmp, carry);
        if (p.condition() is { } inner)
        {
            // A parenthesized condition is a complete simple condition: a FRESH abbreviation scope inside, and the
            // insertion terminates for the enclosing sequence (ISO §2023:8.8.4.12.4 GR1).
            var bound = BindCondition(inner, new AbbrevCarry());
            carry.Reset();
            return bound;
        }
        // The one alternative left is `booleanLiteral`: the WORDS TRUE and FALSE. They are no condition —
        // §2023:8.8.4.2.1's list of the simple conditions has no member that is a bare truth word — and they are
        // written only as an EVALUATE selection subject or selection object (§2023:14.9.13.3 SR7b; GR3 f), GR4 a) 4.).
        // EVALUATE decides its own TRUE/FALSE pairs by Table 15 and never binds one as a condition
        // (WhenPhraseBinder.BindWhenItem), so a word that reaches here is in an IF, a PERFORM UNTIL, a SEARCH WHEN or
        // an operand of NOT / AND / OR / XOR, where the standard has no meaning for it (kb/Work PB1668).
        return Refused($"condition '{ReportTruthWordAsCondition(p.booleanLiteral())}'");
    }

    /// <summary>The ONE report of a truth word written where a condition is (COBOL2318): BindPrimary's refusal, and
    /// the standalone walk of a refused or surplus EVALUATE object, which has no pair to hide it behind
    /// (kb/Work PB4627). Returns the word, upper-cased.</summary>
    internal string ReportTruthWordAsCondition(Core.BooleanLiteralContext literal)
    {
        var truthWord = literal.GetText().ToUpperInvariant();
        ReportNotACondition(truthWord, $"the word {truthWord}, which is written only as an EVALUATE selection subject or "
            + "selection object (ISO §2023:14.9.13.3 SR7b)");
        return truthWord;
    }

    /// <summary>⛔ THE ONE sign-condition body (ISO §2023:8.8.4.7), over an operand node the CALLER names — the written
    /// form's own <c>comparisonOperand</c>, or (§2023:14.9.13.3 SR5's "sign condition without the identifier, or a sign
    /// condition without the arithmetic expression") the EVALUATE selection subject. Both of SR5's phrasings name
    /// the SAME elided position — §2023:8.8.4.7.2's format offers identifier-1 or arithmetic-expression-1 there — so
    /// they are one alternative here, not two.</summary>
    internal BoundCondition BindSignConditionOn(char kind, bool not, Core.ValueOperandContext? operand, AbbrevCarry carry)
    {
        carry.Reset();
        // ISO §2023:8.8.4.7.3 SR1 closes the operand to "any single numeric data item described with a usage other
        // than a standard floating-point usage, or any form of arithmetic expression" — named here so a
        // non-numeric operand is sent to the rule it broke, not to §2023:8.8.1.1 alone (kb/Work PB171).
        if (operand is null) return Refused("sign condition with no operand");
        return new BoundSignCondition(
            host.Expr.BindOperandExpr(operand,
                ctx.Edition.Edition.Cite(
                    "§1985:VI.6.3.1.5 admits only an arithmetic expression as a sign-condition operand",
                    "ISO §2023:8.8.4.7.3 SR1 admits only a single numeric data item or an arithmetic expression as a "
                    + "sign-condition operand",
                    y2002: "ISO §2002:8.8.4.1.6 admits only an arithmetic expression as a sign-condition operand",
                    y2014: "ISO §2014:8.8.4.1.6.2 SR1 admits only a single numeric data item or an arithmetic expression as a "
                    + "sign-condition operand")),
            kind, not, IsFormat2FloatSign(operand));
    }

    /// <summary>The ONE report of a bare address-identifier written where a condition is (COBOL2318, kb/Work PB1021):
    /// <see cref="BindComparison"/>'s, and the standalone walk of a refused or surplus EVALUATE object's
    /// (kb/Work PB4627).</summary>
    internal void ReportAddressIdentifierAsCondition(Core.AddressIdentifierContext address) =>
        ReportNotACondition(WrittenSource.Of(address), "an address-identifier — a data item of class "
            + "pointer (ISO §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1)");

    /// <summary>A bare single operand is either a level-88 condition-name (a complete simple condition —
    /// terminates the abbreviation), a switch-status condition-name (§2023:8.8.4.6), a SIMPLE BOOLEAN CONDITION over
    /// a length-1 boolean item/literal (§2023:8.8.4.3), or — within an abbreviated sequence — a relation with BOTH
    /// subject and operator omitted (§2023:8.8.4.12; the trailing C in `A = B AND C` ≡ `A = C`). A condition-name
    /// takes precedence. Shared by the generic path and the boolean-alt unwrap (a B-op-free bare operand).</summary>
    internal BoundCondition BindSoleOperandCondition(Core.ValueOperandContext? vo, System.Func<BoundOperand> bindOperand, AbbrevCarry carry)
    {
        // §2023:14.9.13.3 SR5/SR8 — under a partial-expression rewrite the LEFTMOST leaf may be the bare class-name /
        // alphabet-name of "a class condition without the identifier" (LeadingBareClassWord); the selection
        // subject is spliced in as its identifier, exactly as partialComparison's `IS? NOT? classConditionName` does.
        if (carry.PartialSubject is { } ps && BareClassWord(vo) is { } classWord)
        {
            carry.PartialSubject = null;
            carry.Reset();
            return Class.BindUserWordClassCondition(classWord, not: false, () => ps.Content);
        }
        if (BareOperandAsCondition(vo) is { } sole)
        {
            carry.Reset();
            return sole;
        }
        // A bare object after a boolean relation would be an abbreviation (§2023:8.8.4.12.1 SR2), which SR1 forbids.
        return AbbreviatedConditionBinder.BareObjectRoleOf(carry) switch
        {
            AbbreviatedConditionBinder.BareObjectRole.AbbreviationAfterBooleanRelation =>
                Abbreviated.RefuseAbbreviationAfterBooleanRelation(vo is null ? "operand" : WrittenSource.Of(vo), bindOperand),
            AbbreviatedConditionBinder.BareObjectRole.ObjectOfRelation => Abbreviated.BindObjectOfRelation(vo, bindOperand, carry),
            _ => RefuseNonCondition(vo),
        };
    }

    /// <summary>⛔ A BARE OPERAND THAT IS NONE OF THE CONDITIONS IS A COMPILE-TIME ERROR (kb/Work PB982). ISO
    /// §2023:8.8.4.2.1: "The simple conditions are the relation, boolean, class, condition-name, switch-status, sign,
    /// and omitted-argument conditions", and a complex condition is built only from them (§2023:8.8.4.1 — "There are
    /// two categories of conditions associated with conditional expressions: simple conditions and complex
    /// conditions"). By the time this runs the operand has been refused as a condition-name, a switch-status
    /// condition-name and a simple boolean condition (<see cref="AnalyzeBareOperand"/>), and no abbreviated
    /// relation is in progress to make it an object (§2023:8.8.4.12) — so `IF WS-X` over a PIC X item, a bare
    /// class-name outside an EVALUATE selection object, a switch's mnemonic-name, a literal, a figurative or an
    /// arithmetic expression is simply not a conditional expression. It used to return a diagnostic-less
    /// <see cref="BoundConditionError"/>: the program compiled clean and aborted the run unit with
    /// NotImplementedCobolFeatureException when the condition was reached. The message names what the operand
    /// IS, because "not a condition" alone does not tell a programmer which condition they meant to write.</summary>
    internal BoundConditionError RefuseNonCondition(Core.ValueOperandContext? vo)
    {
        string text = vo is null ? "operand" : WrittenSource.Of(vo);
        var dref = ConditionOperandExpression(vo) is { } expr ? SoleDataRef(expr) : null;   // `(X)` names X (kb/Work PB1464)
        string? what = null;
        // A constant-name is the literal it substitutes (§2023:13.10.4 GR1), and a symbolic-character a figurative constant
        // (§2023:12.3.7.4 GR11a): neither is a data item, and neither is a condition — a boolean constant never gets
        // here, it is the §2023:8.8.4.3 simple boolean condition AnalyzeBareOperand routed it as (kb/Work PB3191).
        // ⛔ A COUNTER REGISTER IS NO CONDITION (kb/Work PB4947): LINAGE-COUNTER, LINE-COUNTER and PAGE-COUNTER reference "a
        // temporary unsigned integer data item of class and category numeric" (§2023:8.4.3.14.4 GR1; §2023:8.4.3.15.4 GR1), which
        // §2023:8.8.4.2.1's list of the simple conditions does not contain. It resolves to no data item (the register is not in
        // the symbol table), so it used to fall to the undefined-word arm below and compile with only COBOL1756, aborting the
        // run unit, where the numeric data item `IF W` is refused. The register arm comes FIRST: its cobolWord() is the
        // QUALIFIER (`LINAGE-COUNTER OF F` gives F), which the alias, class-name and mnemonic tests below must not read.
        if (dref is { } reg && reg.Register() != SpecialRegister.None)
            what = $"the special register {WrittenSource.Of(reg)}, an unsigned integer data item of class and category numeric";
        else if (dref is { } ad && ad.dataReferenceSuffix().Length == 0 && host.Expr.LiteralAliasOf(ad) is { } alias)
            what = $"{alias.Described}, which is none of the conditions";
        else if (BareClassWord(vo)?.GetText() is { } classWord)
            what = ctx.Data.SpecialNames.IsAlphabetName(classWord)
                ? $"alphabet-name '{classWord}'"
                  // COBOL-85's class condition names a class-name only (§1985:VI.6.3.1.2), so at 85 an alphabet-name forms no class
                  // condition at all and the prefix says so; the later editions' class condition does take an alphabet-name (kb/Work PB6761).
                  + ctx.Edition.Edition.Cite(", which is no class-name, and the class condition is written identifier IS [NOT] class-name (§1985:VI.6.3.1.2)",
                      ", which forms a class condition only after the identifier it tests — \"identifier-1 IS [NOT] alphabet-name-1\" (ISO §2023:8.8.4.4.2)",
                      y2002: ", which forms a class condition only after the identifier it tests — \"identifier-1 IS [NOT] alphabet-name-1\" (ISO §2002:8.8.4.1.3)",
                      y2014: ", which forms a class condition only after the identifier it tests — \"identifier-1 IS [NOT] alphabet-name-1\" (ISO §2014:8.8.4.1.3)")
                : $"class-name '{classWord}', which forms a class condition only after the identifier it tests — "
                  // COBOL-85's class condition format writes "identifier IS [NOT] ... class-name" (§1985:VI.6.3.1.2, a brace figure).
                  + ctx.Edition.Edition.Cite("the class condition is written identifier IS [NOT] class-name (§1985:VI.6.3.1.2)",
                      "\"identifier-1 IS [NOT] class-name-1\" (ISO §2023:8.8.4.4.2)",
                      y2002: "\"identifier-1 IS [NOT] class-name-1\" (ISO §2002:8.8.4.1.3)",
                      y2014: "\"identifier-1 IS [NOT] class-name-1\" (ISO §2014:8.8.4.1.3)");
        else if (dref is { } d && d.dataReferenceSuffix().Length == 0 && ReferenceResolver.WrittenWordOf(d) is { } word
                 && ctx.Mnemonics.TryPeek(d.cobolWord(), out var mnemonicRow) && mnemonicRow.Kind == SystemNameKind.Switch)
            what = $"the mnemonic-name '{word}' of a switch; a switch-status condition is written with a condition-name "
                + "the SPECIAL-NAMES paragraph associates with the switch's ON or OFF status "
                + ctx.Edition.Edition.Cite("(§1985:VI.6.3.1.4: the format of the switch-status condition is condition-name-1)",
                    "(ISO §2023:8.8.4.6.1; the §2023:8.8.4.6.2 format is condition-name-1)",
                    y2002: "(ISO §2002:8.8.4.1.5; its format is condition-name-1)",
                    y2014: "(ISO §2014:8.8.4.1.5; its format is condition-name-1)");
        else if (dref is { } dd && ctx.Refs.Probe(dd) is { } probe)
            what = $"data item '{probe.Item.CobolName ?? text}'"
                + (probe.OperandCategory is null ? ""
                    : $" of category {(probe.Item.OperandPic is { } pic ? ItemCategory.CategoryName(pic) : ItemCategory.CategoryName(probe.OperandCategory.Value))}");
        else if (dref is { } undefined)
        {
            // A word that names nothing is the resolver's own diagnostic (COBOL1639), not a second one here —
            // and a shape it DEFERS is announced, not refused (kb/Work PB1030).
            return Unresolved(host.Expr.ResolveSending(undefined), $"condition '{text}'");
        }
        ReportNotACondition(text, what ?? "a literal, a figurative constant, a function reference or an arithmetic expression");
        return Refused($"condition '{text}'");
    }

    /// <summary>⛔ THE ONE WORDING OF "THIS OPERAND IS WRITTEN WHERE A CONDITION IS REQUIRED" (COBOL2318). Every
    /// arm that finds a bare operand, an address-identifier or a truth word in a condition position names what it
    /// IS and the rule it breaks through here, so the §2023:8.8.4.2.1 list of the simple conditions is written once.</summary>
    private void ReportNotACondition(string text, string what) =>
        ctx.Edition.Error(DiagnosticCatalog.OperandIsNotACondition,
            $"'{text}' is used as a condition, but it is {what}: a conditional expression is "
            + ctx.Edition.Edition.Cite(
                "a relation, class, condition-name, switch-status or sign condition, or a combination of them (§1985:VI.6.3.1)",
                "a relation, boolean, class, condition-name, switch-status, sign or omitted-argument condition, or a combination of them "
                + "(ISO §2023:8.8.4.2.1; §2023:8.8.4.1)"));

    /// <summary>⛔ THE ONE CONSTRUCTION SITE OF <see cref="BoundConditionError"/> (kb/Work PB982). An error node in a
    /// condition position is lowered by the emitter to a run-time <c>NotImplemented</c> throw, so a refusal that
    /// forgot its diagnostic compiled clean and aborted the run unit — the silent-compile / loud-run channel PB982
    /// found open at <see cref="BindSoleOperandCondition"/>. Every refusal now comes through here, and when the
    /// compilation has recorded NO failing diagnostic yet this reports COBOL2319: an internal-error diagnostic
    /// naming the refused form, so no condition error node can ever reach a successful compile. The invariant is
    /// exactly "a program that compiles contains no condition error node", which is why the test is the sink's
    /// <see cref="EditionContext.HasErrors"/> rather than a per-site flag. <c>ConditionErrorConstructionDriftTests</c>
    /// holds every other <c>Refused(</c> out of the compiler.</summary>
    internal BoundConditionError Refused(string feature)
    {
        ctx.Edition.NoteRefusal(DiagnosticCatalog.UnreportedConditionRefusal, $"the condition form {feature}");
        return ConditionErrorNode(feature);
    }

    /// <summary>The condition node for a reference the resolver built no place for, chosen FROM its closed answer
    /// (kb/Work PB1030): a DEFERRED shape is already on the unbuilt ledger and is announced by the statement funnel
    /// (COBOL1756) — it is not a refusal of the source; a REPORTED one is <see cref="Refused"/>.</summary>
    internal BoundConditionError Unresolved(RefResolution answer, string feature) =>
        answer.Outcome == RefOutcome.Deferred ? ConditionErrorNode(answer.Feature) : Refused(feature);

    /// <summary>The ONE construction of <see cref="BoundConditionError"/> — reached only from <see cref="Refused"/>
    /// and <see cref="Unresolved"/> (<c>ConditionErrorConstructionDriftTests</c>).</summary>
    private static BoundConditionError ConditionErrorNode(string feature)
    {
        return new BoundConditionError(feature);
    }

    /// <summary>⛔ THE ONE ANALYSIS OF A BARE OPERAND — which of the three shapes it is, resolved ONCE
    /// (kb/Work PB400). A caller that must first CLASSIFY the operand and only then BIND it — EVALUATE's
    /// Table-15 screen, whose §2023:14.9.13.3 SR6 decides a boolean operand's kind from the OTHER side of the pair —
    /// would otherwise resolve the same symbol twice, doubling <see cref="ConditionOf"/>'s §2023:8.4.2.2 ambiguity
    /// diagnostic and binding the boolean operand as a simple boolean condition (with its §2023:8.8.4.3.3 SR1
    /// length-1 screen) before knowing whether it IS one.
    /// <para>⛔ AND IT IS A SYMBOL-TABLE QUESTION, WHICH IS WHY IT CANNOT LIVE IN THE GRAMMAR. A bare word is
    /// equally a condition-name and an <c>arithmeticExpression</c>, so it always arrives through the
    /// <c>valueOperand</c> arm; only the resolved symbol says which it is.</para></summary>
    public BareOperandAnalysis AnalyzeBareOperand(Core.ValueOperandContext? vo)
    {
        // ⛔ PARENTHESES AROUND A SIMPLE CONDITION CHANGE NOTHING (§2023:8.8.4.2.1; kb/Work PB1464). The grammar takes
        // `(X1)` as a parenthesized arithmetic operand (primaryCondition tries comparisonExpression first, and
        // reordering it is what the DEVLOG-621 regression forbids), so the seam that classifies the operand looks
        // THROUGH its enclosing parentheses: `(X1)`, `NOT (S1-OFF)` and `(BW)` are the level-88, the switch-status
        // condition-name and the boolean item they enclose.
        var inner = ConditionOperandExpression(vo);
        if (inner is { } expr && SoleDataRef(expr) is { } dref && ConditionOf(dref) is { } cond)
            // The reference's subscripts identify the CONDITIONAL VARIABLE's occurrence (§2023:8.4.2.3 Format 2).
            // Capture EC-RANGE-INVALID checking (§2023:14.7.8 GR2 — an inverted alphanumeric/national VALUE THRU range).
            return BareOperandAnalysis.OfCondition(BareOperandForm.ConditionName,
                ctx.Refs.ResolveForItem(dref, cond.Parent) is var parentAnswer && parentAnswer.Place is { } parent
                    ? new BoundCondition88(parent, cond,
                        ctx.EcState.Turn.Enabled("EC-RANGE-INVALID", null, dref.Start.Line))
                    : Unresolved(parentAnswer, $"condition-name '{cond.Name}' (unresolvable conditional variable)"));
        // A switch-status condition-name — asked AFTER level-88 because a level-88 of the spelling in a nearer element is
        // the §2023:8.4.6.1 own item that a CONTAINER's switch name yields to; a switch declared in the SAME element as a
        // level-88 of the spelling never gets here, ConditionOf having refused the pair as non-unique (§2023:8.4.2.2.1;
        // kb/Work PB3347). BEFORE the abbreviated-carry fallback.
        if (inner is { } swx && SoleDataRef(swx) is { } swr && host.Alter.SwitchCondOf(swr) is { } swCond)
            return BareOperandAnalysis.OfCondition(BareOperandForm.SwitchStatus, swCond);
        // ⛔ §2023:13.16.3 SR23's NEGATIVE side (kb/Work PB567): a declared level-88 written under qualifiers its
        // conditional variable is not subordinate to — and that no DATA-name under those qualifiers answers
        // either — is a condition-name reference that identifies nothing. It is classified as the CONDITION-NAME
        // it was written as (so EVALUATE's Table-15 screen does not re-read it as an identifier and report a
        // pairing error about the wrong thing) and reported ONCE, through the one wording.
        // A data item of a NEARER source element that hides the level-88 is NOT this arm's reference (ISO §2023:8.4.6.2.1 GR3a):
        // a bare operand admits a data item, so the reference is the data item's and the value arm reports whatever is
        // wrong with it, such as a subscript on a scalar (§2023:8.4.2.3.3 SR2, COBOL2096; kb/Work PB4433). A constant-name,
        // index-name, CAPACITY register or file-name of a NEARER source element is the referenced item the same way
        // (kb/Work PB4432 review R1-1), and the value arm refuses it as the operand it is.
        if (inner is { } mqx && SoleDataRef(mqx) is { } mqr && ctx.Refs.Probe(mqr) is null
            && !NamesHidingDataItem(mqr) && HidingClassPhrase(mqr) is null && ReportMisqualifiedCondition(mqr))
            return BareOperandAnalysis.OfCondition(BareOperandForm.ConditionName,
                Refused($"condition-name '{WrittenSource.Of(mqr)}'"));
        // A class-name-1 / alphabet-name-1 (§2023:8.8.4.4.2) written bare — a word, never qualified, subscripted or
        // reference-modified (neither name is a data-name, so neither takes a qualifier or a subscript). §2023:8.3.2.2
        // makes the name classes disjoint ("a given user-defined word may be used as only one type of user-defined
        // word"), so the resolved SYMBOL decides it; the Probe keeps a word that ALSO resolves as a data item (an
        // already non-conforming program) on the value reading it always had (kb/Work PB843).
        if (BareClassWord(vo) is { } classWord) return BareOperandAnalysis.OfClassName(classWord);
        // A BOOLEAN operand (§2023:8.8.2). Whether it is a §2023:8.8.4.3 simple boolean CONDITION is the CALLER's
        // question in EVALUATE (SR6) and settled here everywhere else, so the expression is carried bound but
        // unwrapped, with its §2023:8.8.2 rules 9/10 result length.
        if (vo is not null && Boolean.IsBooleanValueOperand(vo)) return BooleanAnalysis(Boolean.BindBoolOperandValue(vo));
        return default;   // BareOperandForm.Value
    }

    /// <summary>The <see cref="BareOperandForm.Boolean"/> analysis of an already-bound boolean expression, carrying
    /// its §2023:8.8.2 rules 9/10 result length — the ONE construction, shared by a bare boolean operand
    /// (<see cref="AnalyzeBareOperand"/>) and an operator-bearing boolean expression
    /// (<see cref="AnalyzeBooleanExpression"/>), so §2023:14.9.13.3 SR6's "results in one boolean character" is asked of
    /// both through the same number.</summary>
    private static BareOperandAnalysis BooleanAnalysis(BoundBoolExpr b) =>
        new(BareOperandForm.Boolean, null, b, BooleanExpressionBinder.BoolResultLength(b));

    /// <summary>⛔ THE ONE ANALYSIS OF A <c>booleanExpression</c> WRITTEN AS A SELECTION OPERAND (kb/Work PB1412) —
    /// the EVALUATE subject <c>boolean-expression-1</c> and object <c>boolean-expression-2</c> of ISO §2023:14.9.13.2.
    /// An expression that carries a boolean operator is a <see cref="BareOperandForm.Boolean"/> operand whose bound
    /// tree and result length are held for Table 15 and §2023:14.9.13.3 SR6, exactly as a bare boolean item's are; the
    /// grammar's <c>{boolExprAhead()}?</c> gate can also take an OPERATOR-FREE one (<c>(B"1")</c>), which reduces to
    /// its bare operand and is analysed as that operand — the relation channel's own reading
    /// (<see cref="BindBoolOrValueOperand"/>).</summary>
    public BareOperandAnalysis AnalyzeBooleanExpression(Core.BooleanExpressionContext be) =>
        OperatorBearing(be) is not null ? BooleanAnalysis(Boolean.BindBoolExpr(be)) : AnalyzeBareOperand(BareOperandOf(be));

    /// <summary>The boolean expression when it carries a boolean operator — a GENUINE boolean expression — else null
    /// (a bare operand parsed through the <c>booleanExpression</c> rule). The ONE discriminator
    /// <see cref="BindBoolOrValueOperand"/> and EVALUATE's selection operands both ask.</summary>
    internal static Core.BooleanExpressionContext? OperatorBearing(Core.BooleanExpressionContext? be) =>
        be is not null && BooleanExpressionBinder.HasBoolOp(be) ? be : null;

    /// <summary>The bare operand a boolean-expression node reduces to when it carries NO boolean operator, else null
    /// — <see cref="OperatorBearing"/>'s complement, over <see cref="UnwrapBareBool"/>.</summary>
    internal static Core.ValueOperandContext? BareOperandOf(Core.BooleanExpressionContext? be) =>
        be is not null && !BooleanExpressionBinder.HasBoolOp(be) ? BooleanExpressionBinder.UnwrapBareBool(be) : null;

    /// <summary>The expression a bare operand denotes AS A CONDITION OPERAND: its arithmetic expression with the
    /// parentheses that enclose the whole of it removed, because §2023:8.8.4.2.1 says parentheses around a simple
    /// condition change nothing (kb/Work PB1464). The ONE read of that fact for the bare-operand classifier, the
    /// boolean-operand predicate and the not-a-condition report. A class-name stays parenthesis-opaque
    /// (<see cref="BareClassWord"/>): "(MY-CLASS)" is no class condition, which needs its identifier.</summary>
    public static Core.ArithmeticExpressionContext? ConditionOperandExpression(Core.ValueOperandContext? vo) =>
        SoleOperand.Unparenthesized(vo?.arithmeticExpression());

    /// <summary>The class-name-1 / alphabet-name-1 (ISO §2023:8.8.4.4.2) a bare operand names, or null — the ONE symbol
    /// test behind <see cref="BareOperandForm.ClassName"/>. A word only: neither name is a data-name, so neither
    /// takes a qualifier, a subscript or a reference modifier. A class-name a CONTAINING element declares yields to
    /// the referring element's own data item or constant-name of that spelling (§2023:8.4.6.1; kb/Work PB3153): an
    /// EVALUATE object <c>WHEN KW</c> with <c>01 KW CONSTANT AS "AB"</c> is a literal comparison object. PURE
    /// (dictionary lookups and the diagnostic-free <see cref="ReferenceResolver.DescribesOwnItem"/>), so a
    /// classifier may ask it before anything is bound.</summary>
    public Core.CobolWordContext? BareClassWord(Core.ValueOperandContext? vo) =>
        vo?.arithmeticExpression() is { } expr && SoleDataRef(expr) is { } dref && dref.dataReferenceSuffix().Length == 0
            && ReferenceResolver.WrittenWordOf(dref) is { } word && ctx.Data.SpecialNames.IsClassConditionWord(word) && !ctx.Refs.DescribesOwnItem(dref)
            ? dref.cobolWord() : null;   // WrittenWordOf: a counter register's cobolWord() is its QUALIFIER (kb/Work PB4154, PB4947)

    /// <summary>§2023:14.9.13.3 SR5 over a selection object the grammar parsed as a whole <c>condition</c>: the
    /// class-name / alphabet-name its LEFTMOST simple condition is written as, bare, or null. <c>WHEN MY-CLASS AND
    /// WS-F = "Y"</c> is a partial-expression — its leftmost portion is "a class condition without the
    /// identifier" — but the bare word is also a complete comparison operand, so the grammar's <c>condition</c>
    /// alternative claims the object before <c>partialExpression</c> is tried. The descent follows exactly the
    /// leftmost path SR5 names: through the logical tiers and a leading <c>NOT</c> (§2023:8.8.4.4.2's own
    /// <c>[ NOT ]</c>), never into a parenthesis (a parenthesised leftmost portion is not a class condition).</summary>
    public Core.CobolWordContext? LeadingBareClassWord(Core.ConditionContext cond)
    {
        IParseTree n = cond;
        while (true)
        {
            switch (n)
            {
                case Core.ConditionContext or Core.LogicalOrExpressionContext or Core.LogicalXorExpressionContext
                    or Core.LogicalAndExpressionContext:
                    n = n.GetChild(0);
                    continue;
                case Core.UnaryLogicalExpressionContext u:
                    n = u.primaryCondition();
                    continue;
                case Core.PrimaryConditionContext p when p.comparisonExpression() is { } cmp:
                    n = cmp;
                    continue;
                case Core.ComparisonExpressionContext cmp when cmp.ChildCount == 1:
                    return BareClassWord(cmp.comparisonOperand(0).valueOperand());
                default:
                    return null;
            }
        }
    }

    /// <summary>The three shapes in which a BARE operand IS itself a complete condition — a level-88
    /// condition-name (§2023:8.8.4.2.7 GR2), a switch-status condition-name (§2023:8.8.4.6), or a simple boolean condition over
    /// a length-1 boolean item/literal (§2023:8.8.4.3) — or <c>null</c> when the operand is a plain VALUE. The
    /// resolution is <see cref="AnalyzeBareOperand"/>'s; this is the arm that WRAPS a boolean expression as the
    /// §2023:8.8.4.3 condition, which is where that clause's SR1 length screen belongs.</summary>
    public BoundCondition? BareOperandAsCondition(Core.ValueOperandContext? vo) =>
        AsCondition(AnalyzeBareOperand(vo));

    /// <inheritdoc cref="BareOperandAsCondition"/>
    public BoundCondition? AsCondition(in BareOperandAnalysis a) => a.Form switch
    {
        BareOperandForm.ConditionName or BareOperandForm.SwitchStatus => a.Condition,
        BareOperandForm.Boolean => Boolean.BindSimpleBooleanCondition(a.Boolean!),
        _ => null,
    };

    /// <summary>The numeric expression an already-bound selection-subject VALUE supplies as a sign-condition
    /// operand (§2023:8.8.4.7.3 SR1 — "any single numeric data item … or any form of arithmetic expression"), or null
    /// when the value has no such operand (the caller then takes the SR1 diagnostic path). ⛔ A DATA ITEM IS JUDGED BY
    /// THE ONE OPERAND SCREEN the written <c>IF X IS POSITIVE</c> asks (<see cref="ExpressionBinder.ScreenPlaceOperand"/>),
    /// over the operand AS WRITTEN (<see cref="Written"/> — an intermediate result item is the implementor's device,
    /// kb/Work PB1468), never by the item's declared category alone: a reference-modified numeric subject is class
    /// alphanumeric (§2023:8.4.3.3.4 GR6) and an index data item is no arithmetic operand (§2023:13.18.60.3 SR10), and
    /// the category test accepted both (kb/Work PB6329).</summary>
    internal BoundExpr? SignOperandOf(BoundOperand value, Core.ValueOperandContext? node)
    {
        // An INDEX-NAME subject (§2023:13.18.38.3 SR7): the written IF IX IS POSITIVE refuses it as an arithmetic
        // operand, so the splice does too, through the same screen (kb/Work PB6329, review R1-1). The subject is the
        // written operand itself on the single-use path, or the operand an intermediate stands for (RelationConditionBinder.Written) when
        // §2023:14.9.13.4 GR3 materialized one (two or more uses, or one use in a later arm).
        var writtenValue = value is BoundFieldOperand fv ? Relation.Written(fv) : value;
        if (writtenValue is BoundComputedOperand { Expr: BoundIndexRef ix } && SoleDataReference(node?.arithmeticExpression()) is { } ixRef)
        {
            using var __ = ctx.Edition.At(node);
            var screenedIx = host.Expr.ScreenIndexNameSignOperand(ix, ixRef);
            return value is BoundFieldOperand ixField ? new BoundNumRef(ixField.Place) : screenedIx;
        }
        if (value is not BoundFieldOperand field) return SignOperandOfComputed(value);
        if (Relation.Written(field) is not BoundFieldOperand written)
            // The intermediate of a computed or boolean subject: the written expression's own operands were screened
            // when it was bound, and only a numeric intermediate is a sign operand (a boolean one has none).
            return field.Place.Item.OperandPic?.Category is PicCategory.Numeric ? new BoundNumRef(field.Place) : null;
        using var _ = ctx.Edition.At(node);
        var screened = host.Expr.ScreenPlaceOperand(written.Place);
        return screened is BoundNumRef ? new BoundNumRef(field.Place) : screened;
    }

    /// <summary>The expression a computed selection-subject value supplies as a sign operand: its own, unless it is a
    /// function result of a non-numeric category.</summary>
    private static BoundExpr? SignOperandOfComputed(BoundOperand value) => value switch
    {
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric } } => null,
        BoundComputedOperand c => c.Expr,
        _ => null,
    };

    /// <summary>ISO §2023:8.8.4.7.3 SR2 — a sign condition is Format 2 (the IEEE sign-bit test, §2023:8.8.4.7.4 GR2) iff
    /// data-name-1 is a single data item of a standard floating-point usage that is NOT enclosed in parentheses.
    /// A parenthesized float (SR1 makes <c>(FL) IS POSITIVE</c> Format 1), a non-float item, or any compound /
    /// unary-signed expression stays Format 1 (the algebraic test). The paren distinction is invisible in the
    /// bound tree (<c>(FL)</c> and <c>FL</c> bind identically), so it is decided on the PARSE shape here.</summary>
    internal bool IsFormat2FloatSign(Core.ValueOperandContext? operand) =>
        SoleDataReference(operand?.arithmeticExpression()) is { } dref
        && ctx.Refs.Probe(dref) is { Item.Pic: { } pic }      // Probe — a routing predicate is diagnostic-free (R30)
        // ⛔ STANDARD float (§2023:3.166 / §2023:3.167), never PicInfo.IsFloat: FLOAT-SHORT / FLOAT-LONG / FLOAT-EXTENDED and
        // COMP-1 / COMP-2 are floating-point but NOT standard, so SR1 makes a bare one arithmetic-expression-1 and
        // GR1's ALGEBRAIC test answers (a FLOAT-LONG zero IS POSITIVE is false — kb/Work PB1471).
        && UsageFamilies.IsStandardFloat(pic.Usage);

    /// <summary>The operand's sole unparenthesized data reference, or null when the arithmetic expression carries
    /// any operator, a unary sign, or enclosing parentheses (the list patterns fail for ≥2 sub-terms, and
    /// <c>primaryExpression().dataReference()</c> is null for the unary-sign and <c>LPAREN … RPAREN</c> primaries —
    /// GROUPING-PAREN-ONLY: a <c>primaryExpression</c> parenthesis is always the arithmetic grouping one, never
    /// the §2023:8.4.3.2.3 SR6 argument-list twin, which belongs to <c>functionCall</c>)
    /// — the SR2 "single data item … not enclosed in parentheses" reduction, mirroring
    /// <see cref="IntrinsicBinder"/>.SoleDataReference. Subscript/ref-mod parens inside the dataReference are fine.
    /// <para>⚠ NULL-TOLERANT WRAPPER over the ONE <see cref="SolePrimary"/> descent. It used to be a second,
    /// independently-written implementation (tier-by-tier list patterns) that agreed with
    /// <see cref="SoleDataRef"/> by coincidence rather than by construction — one mechanism written twice, and a
    /// live drift hazard the moment the family grew a third member (kb/Work PB172).</para></summary>
    internal static Core.DataReferenceContext? SoleDataReference(Core.ArithmeticExpressionContext? arith) =>
        SolePrimary(arith)?.dataReference();

    /// <summary>The FOURTH member of the sole-operand family — an expression that is nothing but an INLINE
    /// METHOD INVOCATION (ISO §2023:8.4.3.1.2 Format 4; kb/Work PB428). Same reason as its three siblings: the
    /// construct is an IDENTIFIER, <c>arithmeticExpression</c> subsumes it, and a caller that reads the parse
    /// node instead of the meaning applies an expression rule to an identifier — which is precisely how an
    /// alphanumeric-returning invocation came to be refused as a method ARGUMENT (§2023:14.8.2.3.3 rule 2a's
    /// COMPUTE lane instead of rule 2d's MOVE lane). Over the ONE <see cref="SolePrimary"/> descent, never a
    /// second walk.
    /// <para>⛔ AND ITS TWO OO SIBLINGS RIDE WITH IT (kb/Work PB1425): an object-view (Format 5) and SELF / SUPER
    /// (Format 6) are identifiers the expression tier now carries too, and a sole one is an identifier of class
    /// object, never an arithmetic expression. Every consumer of the family reads all three through this one
    /// reduction and binds them through the ONE door, <c>OoBinder.OoBindOoIdentifier</c>; a consumer whose rule
    /// treats SELF by name (SET Format 5, the INVOKE argument) asks <see cref="SolePredefinedObject"/> first.</para></summary>
    internal static Antlr4.Runtime.ParserRuleContext? SoleOoIdentifier(Core.ArithmeticExpressionContext? arith) =>
        SolePrimary(arith) is { } p
            ? (Antlr4.Runtime.ParserRuleContext?)p.inlineMethodInvocation()
              ?? (Antlr4.Runtime.ParserRuleContext?)p.objectView() ?? p.selfAndSuper()
            : null;

    /// <summary>An expression that is nothing but SELF or [object-class-name-1 OF] SUPER (§2023:8.4.3.1.2 Format 6) — for
    /// the positions whose rules name SELF itself (§2023:14.9.39.3's SELF sender, §2023:14.8.2.3.3's SET-rule argument).</summary>
    internal static Core.SelfAndSuperContext? SolePredefinedObject(Core.ArithmeticExpressionContext? arith) =>
        SolePrimary(arith)?.selfAndSuper();

    /// <summary>Resolve a condition-name reference, honoring OF/IN qualifiers (ISO §2023:8.4.2.2 Format 2: a
    /// condition-name qualifies by its conditional variable and/or the variable's containing groups, innermost
    /// first) — duplicate 88 names across tables select by the qualifier chain.</summary>
    public Condition88? ConditionOf(Core.DataReferenceContext dref)
    {
        if (WrittenQualifiedName.Of(dref) is not { } written) return null;   // a register names no condition-name
        // §2023:11.7.4 GR5 — a method-local 88 shadows object data; the overlay-first precedence lives in the ONE
        // scope-aware SymbolTable (P7 Step 10a, the DEVLOG-773 pickup), no longer duplicated inline here.
        // §2023:8.4.2.2 Format 2 (kb/Work R33's sweep — the condition-name sibling of the data-name fix): the
        // reference must identify EXACTLY ONE level-88. The candidate set is SymbolTable.IdentifyConditionName,
        // the ONE resolution of a written condition-name (kb/Work PB3288): one namespace tier, narrowed by the
        // written qualifiers, then by §2023:8.4.6.2.1 GR3) after qualification (a condition-name of this source element hides
        // a container's global one, a nearer container's a farther one, kb/Work PB1047), and EMPTY for a lapsed
        // type-declaration condition-name alone (§2023:8.4.2.2.1 SR4 — it only COUNTS against a condition-name the
        // reference also reaches). A plural SURVIVOR set — unqualified with duplicate 88 names, or qualifiers matching
        // more than one — is genuine ambiguity, previously resolved silently to the first declaration. Strict: report
        // and bind the first anyway (the compile already fails; no caller fallback runs a different reading).
        // --permissive: the traditional first match, warned.
        var matches = ctx.Symbols.IdentifyConditionName(written, report: true);
        // The NEGATIVE side of §2023:13.16.3 SR23 (kb/Work PB567): no condition-name of this spelling is subordinate to
        // the written qualifiers, so this reference names no condition-name. It is not reported HERE because the
        // same word may still be a DATA-name those qualifiers do reach; the caller falls through to the data
        // resolution, whose one unidentified-reference report (NameResolution.ReportUnidentified) words the
        // declared-but-misqualified condition-name case — or a caller that admits only a condition-name asks
        // ReportMisqualifiedCondition.
        if (matches.Count == 0) return null;
        // A named CAPACITY register of a NEARER source element is the referenced item, not the level-88 (ISO §2023:8.4.6.2.1 GR3a);
        // kb/Work PB4432 review R1-1). The register has ONE lookup, which judges the written reference
        // (ReferenceResolver.CapacityRegisterFor, already weighed against a nearer condition-name), so it is asked here.
        if (CapacityRegisterHides(dref, matches)) return null;
        // ⛔ A CONDITION-NAME TAKES NO REFERENCE MODIFIER (kb/Work PB2468). §2023:8.4.4.2 prints condition-name-1,
        // qualified and subscripted (§2023:8.4.2.3.2 Format 2), and §2023:8.8.4.5.2 condition-name-1 alone; §2023:8.4.3.3.3 SR5 admits
        // reference modification only where "an identifier referencing a data item of class alphanumeric, boolean,
        // or national is permitted", and a condition-name is no data item. `IF CN(1:2)` and SEARCH ALL
        // `WHEN CN(IX)(1:2)` used to bind the level-88 and silently drop the (1:2). Every condition-name position
        // (IF / EVALUATE / PERFORM UNTIL / SEARCH WHEN, SET condition-name-1 TO TRUE/FALSE) resolves through here,
        // so this one screen covers them; the reference still names its level-88, so the caller binds on and the
        // compile fails here, once per source reference (the asker count is not the fact count, as below).
        if (RefModBinder.ReadOperandSuffixes(dref).RefMods > 0 && ctx.Refs.ReportOnce(dref, ReferenceReportRule.ConditionNameRefMod))
        {
            using var _ = ctx.Edition.At(dref);
            ctx.Edition.Error(DiagnosticCatalog.ConditionNameReferenceModified,
                $"the condition-name '{WrittenSource.Of(dref)}' is written with a reference modifier; a "
                + "condition-name reference is condition-name-1, qualified and subscripted, with no reference "
                + "modifier ("
                + ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.6", "§2023:8.4.4.2; §2023:8.8.4.5.2")
                + "), and "
                + ctx.Edition.Edition.CiteByChain("§2023:8.4.3.3.3 SR5")
                + " allows reference modification only on an identifier referencing a data item");
        }
        // ONE report per SOURCE reference (the ReferenceReports ledger, kb/Work PB70/PB443, PB3230): a
        // reference is now resolved here more than once — the SEARCH ALL Format-2 screen asks which level-88 a
        // WHEN operand names BEFORE the condition binds it (§2023:14.9.37.3 SR9/SR11 are about that very 88) — and the
        // ambiguity is one fact about one reference, not one per asker.
        // ⛔ A SWITCH CONDITION-NAME DECLARED IN THE 88'S OWN SOURCE ELEMENT IS ONE MORE CANDIDATE (kb/Work PB3347): it is
        // the same type of user-defined word as a level-88 (§2023:8.3.2.2.4) and takes no qualifier, so an unqualified
        // reference to a spelling both declare is non-unique (§2023:8.4.2.2.1 1, §2023:8.4.2.2.3 SR1) — the 88 used to win silently
        // ("NC211A regression guard"), so `IF S-ON` read the level-88 for an OFF switch. A qualified reference names the
        // 88 alone (SR5). "The same element" is a TIER (a container's switch beside a container's GLOBAL 88 is the same
        // pair, kb/Work PB3347 review R1-1), and an 88 of a NEARER element is the item the reference names (§2023:8.4.6.2.1 3 a,
        // §2023:8.4.6.1): both in the one predicate.
        bool switchCompetes = ctx.Data.SwitchConditionCompetes(dref, matches);
        // ⛔ AT COBOL-85 A DATA ITEM OF THE TIER IS ONE MORE CANDIDATE (kb/Work PB5972): condition-names, data-names and record-names
        // are one disjoint set (§1985:IV.4.2.2.1.1), so `IF X` over a level-88 X and a data item X is nonunique (SRL2.1); `X OF F`
        // that reaches the level-88 alone is not. Zero at every later edition, where the pair is refused at declaration (COBOL2692).
        int dataRivals = ctx.Symbols.DataItemsRivalingCondition(written, matches);
        int candidates = matches.Count + (switchCompetes ? 1 : 0) + dataRivals;
        if (candidates > 1 && ctx.Refs.ReportOnce(dref, ReferenceReportRule.ConditionName))
        {
            string others = (switchCompetes ? " and a SPECIAL-NAMES switch condition-name" : "")
                + (dataRivals == 0 ? "" : $" and {dataRivals} data item{(dataRivals == 1 ? "" : "s")} (§1985:IV.4.2.2.1.1: one disjoint set)");
            if (ctx.Edition.Permissive)
                ctx.Edition.Warning(DiagnosticCatalog.UndefinedReference,
                    $"the condition-name '{WrittenSource.Of(dref)}' matches {matches.Count} level-88 declarations{others} "
                    + $"({ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.1 SRL2.1", "§2023:8.4.2.2")} — qualification shall establish uniqueness); --permissive resolves to "
                    + "the first declaration");
            else
                ctx.Edition.Error(DiagnosticCatalog.UndefinedReference,
                    $"the condition-name '{WrittenSource.Of(dref)}' does not uniquely identify a level-88 — "
                    + $"{candidates} declarations match{(switchCompetes ? " (the level-88 and a SPECIAL-NAMES switch condition-name, which takes no qualifier, ISO §2023:8.8.4.6.2)" : "")}"
                    + (dataRivals == 0 ? "" : $" ({matches.Count} level-88 and {dataRivals} data item{(dataRivals == 1 ? "" : "s")}: condition-names, data-names and record-names are one disjoint set, §1985:IV.4.2.2.1.1)")
                    + $" ({ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.1 SRL2.1", "§2023:8.4.2.2 Format 2")} — qualification shall establish uniqueness). Qualify by the conditional "
                    + "variable or its containing groups");
        }
        // §2023:13.7.3 SR4e: a condition-name of a linkage item is referenceable exactly when its conditional variable
        // is — the same decision the data-name arm asks (NameResolution.ScreenLinkageReference), once per reference.
        if (ctx.Data.Linkage.UnreferenceableLinkageRecord(matches[0].Parent) is { } record && ctx.Refs.ReportOnce(dref, ReferenceReportRule.LinkageLeg))
            ctx.Refs.Names.ReportUnreferenceableLinkage(WrittenSource.Of(dref), record);
        // The level-88 a reference uniquely identifies, recorded for the post-bind reader (kb/Work PB6388); an ambiguous one,
        // reported above, identifies none.
        if (candidates == 1 && ctx.Refs.Site is not null) ctx.Data.State.ResolvedOperands.RecordCondition(dref, matches[0]);
        return matches[0];
    }

    /// <summary>For a position that admits ONLY a condition-name (SET Format 4's condition-name-1): when
    /// <paramref name="dref"/>'s word IS a declared level-88 condition-name but <see cref="ConditionOf"/> found
    /// none under the written qualifiers, report that through the ONE wording
    /// (<see cref="NameResolution.MisqualifiedConditionText"/>) and answer true; otherwise report nothing and
    /// answer false, leaving the caller's own not-a-condition-name verdict (kb/Work PB567). The word's level-88s
    /// may also be HIDDEN rather than misqualified (ISO §2023:8.4.6.2.1 GR3a): by a nearer data item or a nearer report
    /// entry, and the report then names THAT item.</summary>
    public bool ReportMisqualifiedCondition(Core.DataReferenceContext dref)
    {
        if (WrittenQualifiedName.Of(dref) is not { } written || !ctx.Symbols.DeclaresConditionName(written)) return false;
        if (!ctx.Refs.ReportOnce(dref, ReferenceReportRule.ConditionName)) return true;
        string name = written.Name;
        var qualifiers = written.QualifierWords;
        string text = WrittenSource.Of(dref);
        // A data item of a NEARER source element than the condition-name is the referenced item (ISO §2023:8.4.6.2.1 GR3a),
        // kb/Work PB4219 review R1-1: the condition lookup leaves the container's GLOBAL condition-name no survivor), so
        // the reference names that data item where this position admits only a condition-name.
        if (NamesHidingDataItem(dref))
            ctx.Edition.Error(DiagnosticCatalog.UndefinedReference, NameResolution.HiddenConditionText(text, name, new DeclarationFact(DeclarationKind.DataItem).ClassPhrase(ctx.Edition.Edition), ctx.Edition.Edition));
        // ... and so is a constant-name, index-name, CAPACITY register or file-name of a nearer one (kb/Work PB4432 review
        // R1-1): this position names THAT, not the container's level-88.
        else if (HidingClassPhrase(dref) is { } hider)
            ctx.Edition.Error(DiagnosticCatalog.UndefinedReference, NameResolution.HiddenConditionText(text, name, hider, ctx.Edition.Edition));
        // A report entry of a NEARER source element is the referenced item the same way (kb/Work PB4196), and the
        // report-item refusal names it.
        else if (!ctx.Data.ReportSection.ReportEntryReferenceRefused(default, $"'{text}'", name, qualifiers))
            ctx.Edition.Error(DiagnosticCatalog.UndefinedReference,
                NameResolution.MisqualifiedConditionText(text, name, qualifiers, ctx.Edition.Edition));
        return true;
    }

    /// <summary>True when the written word of <paramref name="dref"/> is a level-88 that a data item of a NEARER source
    /// element hides, so the reference names that data item (ISO §2023:8.4.6.2.1 GR3a; kb/Work PB4219 review R1-1). It is a
    /// fact about the reference; what to do with it is the POSITION's: a condition-only position refuses the data item
    /// (<see cref="ReportMisqualifiedCondition"/>), a bare operand position takes it as the data item it is.</summary>
    private bool NamesHidingDataItem(Core.DataReferenceContext dref) =>
        WrittenQualifiedName.Of(dref) is { } written && ctx.Symbols.ConditionNameHiddenByNearerDataItem(written);

    /// <summary>What hides the level-88 <paramref name="dref"/> names, when it is a declaration of another name class than
    /// a data item — a constant-name, index-name or file-name (<see cref="Declarations.ConditionNameHiddenByNearerNonDataName"/>)
    /// or a CAPACITY register (<see cref="CapacityRegisterHides"/>) of a NEARER source element (ISO §2023:8.4.6.2.1 GR3a); kb/Work
    /// PB4432 review R1-1) — as the noun phrase the refusal says, else null. The class twin of
    /// <see cref="NamesHidingDataItem"/>.</summary>
    private string? HidingClassPhrase(Core.DataReferenceContext dref)
    {
        if (WrittenQualifiedName.Of(dref) is not { } written) return null;
        if (ctx.Data.Symbols.Declared.ConditionNameHiddenByNearerNonDataName(written.Name, written.QualifierWords, ctx.ActiveScope) is { } hider)
            return hider.ClassPhrase(ctx.Edition.Edition);
        return CapacityRegisterHides(dref, ctx.Symbols.ConditionTier(written))
            ? new DeclarationFact(DeclarationKind.CapacityRegister).ClassPhrase(ctx.Edition.Edition)
            : null;
    }

    /// <summary>Does <paramref name="dref"/> name a CAPACITY register declared in a source element NEARER than the level-88s
    /// <paramref name="tier"/> (ISO §2023:8.4.6.2.1 GR3a; kb/Work PB4432 review R1-1)? A tie is not "nearer": the condition-name
    /// keeps the reference at one depth, as it always has. ⛔ Only a register the WRITTEN QUALIFIERS REACH hides
    /// (<c>CapacityRef.Reached</c> non-empty): <c>CapacityRegisterFor</c> also answers the nearest register with
    /// <c>CapacityRefFault.Qualifiers</c> so the qualifier fault can be stated about it, but a reference those qualifiers
    /// do not take to that register names only the level-88 (§2023:8.4.6.2.1 GR2): rule 1 applies qualification over the whole
    /// set before rule 3 ranks it; kb/Work PB4432 review R2-2).</summary>
    private bool CapacityRegisterHides(Core.DataReferenceContext dref, List<Condition88> tier) =>
        tier.Count != 0 && ctx.Refs.CapacityRegisterFor(dref, report: false) is { Reached.Count: > 0 } cap
        && ctx.Data.State.Forest.DeclaringDepth(cap.Table) < ctx.Data.State.Forest.DeclaringDepth(tier[0].Parent);

    public static Core.DataReferenceContext? SoleDataRef(Core.ArithmeticExpressionContext expr) =>
        SolePrimary(expr)?.dataReference();

    /// <summary>The raw text of an arithmetic expression that CONSISTS OF a sole numeric literal — sign
    /// included — else null. Figurative ZERO in an arithmetic context is that literal's <c>"0"</c>
    /// (§2023:8.3.3.6.4 GR1).
    /// <para>⛔ THIS MEMBER DOES NOT RIDE <see cref="SolePrimary"/>, AND THAT IS THE RULE, NOT AN EXCEPTION
    /// (kb/Work PB400). Its siblings answer §2023:8.8.4.7.3 SR2's "a single data item … not enclosed in
    /// parentheses", for which a leading sign makes the operand compound; this one answers "consists of a
    /// single literal", and §2023:8.3.3.3.2 SR2 puts an ADJACENT sign INSIDE the literal. Sharing the
    /// primary-only descent answered the second question with the first one's answer, so
    /// <c>EVALUATE -5 WHEN 6</c> classified as an arithmetic expression (Table 15 accepted a blank cell) and
    /// <c>EVALUATE WS-X WHEN -5</c> over a <c>PIC X</c> item bound the object as a COMPUTED expression instead
    /// of the literal §2023:8.8.4.2.1 makes participate as its written character form — a run-time fault on
    /// conforming source, in EVALUATE and in the plain relation alike. The contiguity test itself is
    /// <see cref="SoleOperand.NumericLiteral"/>, shared with the §2023:7.3.11.4 GR5 / §2023:13.10.3 SR1 arms.</para></summary>
    public static string? SoleNumLiteral(Core.ArithmeticExpressionContext expr) =>
        SoleOperand.NumericLiteral(expr)
        ?? (SolePrimary(expr)?.ZERO_ARITH() is not null ? "0" : null);

    /// <summary>⛔ THE ONE "is this expression a single unparenthesized primary" DESCENT — the shared body of
    /// <see cref="SoleDataRef"/>, <see cref="SoleNumLiteral"/>, <see cref="SoleFunctionCall"/> and
    /// <see cref="SoleDataReference"/>. Any operator, unary sign, or enclosing parenthesis gives the node more
    /// than one child and stops the descent, which IS the §2023:8.8.4.7.3 SR2 "single data item … not enclosed in
    /// parentheses" reduction and the §2023:8.8.1.1 sole-vs-compound boundary at once.
    /// <para>⚠ IT REPLACES FOUR COPIES OF ITSELF, not the two the cluster analysis predicted — the fourth,
    /// <see cref="SoleFunctionCall"/>, was found only because adding a fifth collided with it at compile time
    /// (kb/Work PB172). Three were this single-child descent written out again; the former
    /// <see cref="SoleDataReference"/> was an independently-written tier-by-tier list-pattern version that agreed
    /// with them by coincidence rather than by construction. A family of four near-duplicates around a boundary
    /// this load-bearing is a drift hazard, and the collision was luck: two of them were byte-identical bodies
    /// differing only in the accessor on the last line (feedback_one_mechanism_per_job).</para>
    /// <para>⛔ AND THE BODY NOW LIVES ONE LAYER DOWN, in <see cref="SoleOperand"/> (kb/Work PB224). Two more
    /// copies survived the PB172 collapse because they were out of reach of a compiler-side helper —
    /// <c>IntrinsicBinder.SoleDataReference(FunctionArgumentContext)</c> (same assembly, a list-pattern
    /// re-implementation) and <c>CompileTimeExpressionEvaluator.SoleDataRef</c> (a DIFFERENT assembly,
    /// <c>WiseOwl.Cobol.Frontend</c>). The descent reads PARSE TREES and nothing else, so the frontend is its
    /// correct home and both layers now read the same body.</para></summary>
    private static Core.PrimaryExpressionContext? SolePrimary(Core.ArithmeticExpressionContext? expr) =>
        SoleOperand.Primary(expr);
}
