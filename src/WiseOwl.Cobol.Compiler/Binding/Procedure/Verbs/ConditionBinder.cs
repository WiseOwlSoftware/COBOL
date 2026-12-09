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
    /// <summary>Bind a <c>booleanExpression</c> (ISO §2023:8.8.2) to a bound boolean tree via the ONE shared
    /// <see cref="BooleanExpressionResolver"/> (the same mechanism the compile-time expression evaluator uses).
    /// Precedence and grouping are resolved there — B-NOT &gt; B-AND &gt; B-XOR &gt; B-OR (rule 7b), left-to-right at
    /// equal precedence (rule 7c), and the context-inherited SHIFT precedence a context-free grammar cannot express
    /// (a shift takes the precedence of the operator before it, B-AND if none). So the mixed shift-with-binary form
    /// is ACCEPTED and grouped per the standard rather than refused. The combine operations build the bound nodes:
    /// a leaf operand via <see cref="BindBoolOperandValue"/>; B-NOT with the ALL-fold (§2023:8.3.3.6.4 — ALL is
    /// positionless, so flip the pattern); a binary op via <see cref="MakeBoolBinary"/> (rule 4 — not both operands
    /// ALL); and a shift via <see cref="BindBoolShiftSuffix"/> (rule 5).</summary>
    internal BoundBoolExpr BindBoolExpr(Core.BooleanExpressionContext ctx) =>
        BooleanExpressionResolver.Resolve<BoundBoolExpr>(
            ctx,
            leaf: BindBoolOperandValue,
            // The fold CLEARS IsAllLiteral: `B-NOT ALL B"1"` no longer "consists solely of the ALL literal"
            // and is not itself the first operand rule 5 names (kb/Work PB157).
            not: inner => inner is BoundBoolAll all ? new BoundBoolAll(FlipBits(all.Bits)) : new BoundBoolNot(inner),
            binary: MakeBoolBinary,
            shift: BindBoolShiftSuffix);

    /// <summary>Apply one boolean shift suffix (<c>(B-SHIFT-L|R|LC|RC) integer</c>) to <paramref name="operand"/>
    /// (ISO §2023:8.8.2 GR8, COBOL-2023). Rule 5 has two halves: the first operand shall not be the figurative ALL
    /// literal (COBOL1511, the boolean-constraint band), and "The second operand shall be an integer operand"
    /// (COBOL2513, kb/Work PB1413) — asked through the ONE integer classifier (<see cref="IntrinsicResultType.IsIntegerOperand(BoundExpr)"/>:
    /// §2023:5.5 SR2's integer literal, integer data item, or integer-type function; a numeric function is refused even
    /// when its value is integral, §2023:8.4.3.2.3 SR11). The count's SHAPE — Table 4's single identifier or literal —
    /// is <see cref="ArithmeticFormationRules.ShiftCountNotSoleOperand"/>'s, reported by ExpressionFormationPass
    /// (COBOL1719); a malformed count is not asked the integer question too, so it draws one diagnostic. The 2023
    /// introduction is gated in the VersionConformancePass parse arm, so there is no binder-side edition gate here.</summary>
    private BoundBoolExpr BindBoolShiftSuffix(BoundBoolExpr operand, Core.BooleanShiftSuffixContext suf)
    {
        var kind = suf.B_SHIFT_LC() is not null ? BoolShiftKind.LeftCircular
                 : suf.B_SHIFT_RC() is not null ? BoolShiftKind.RightCircular
                 : suf.B_SHIFT_L() is not null ? BoolShiftKind.Left
                 : BoolShiftKind.Right;
        if (operand is BoundBoolAll { IsAllLiteral: true })   // NOT figurative ZERO — a disjoint §2023:8.8.2 operand (kb/Work PB157)
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "the first operand of a boolean shift operation shall not be the "
                + "figurative constant ALL literal (ISO §2023:8.8.2 SR5)");
        var count = host.Expr.BindExpr(suf.arithmeticExpression());
        if (count is not BoundExprError && ArithmeticFormationRules.ShiftCountNotSoleOperand(suf) is null
            && !IntrinsicResultType.IsIntegerOperand(count))
            ctx.Edition.Error(DiagnosticCatalog.BooleanShiftCountNotInteger, $"the second operand of a boolean shift operation shall be an integer "
                + $"operand (ISO §2023:8.8.2 SR5) — '{WrittenSource.Of(suf.arithmeticExpression())}' is not: an integer operand "
                + "is an integer literal (no decimal point, §2023:8.3.3.3.2), an integer data item, or an integer-type "
                + "function (ISO §2023:5.5 2); a numeric function is not one even when its value is integral, "
                + "§2023:8.4.3.2.3 SR11)");
        return new BoundBoolShift(operand, kind, count);
    }

    /// <summary>Rule 4 (§2023:8.8.2 :9364): both operands of a binary boolean op shall not both be ALL "literal".</summary>
    private BoundBoolExpr MakeBoolBinary(BoundBoolExpr left, char op, BoundBoolExpr right)
    {
        if (left is BoundBoolAll { IsAllLiteral: true } && right is BoundBoolAll { IsAllLiteral: true })
            // Rule 4 restricts the Format-6 ALL literal, not figurative ZERO — `ZERO B-AND ALL B"1"` has ONE
            // ALL-literal operand and is legal (kb/Work PB157).
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "both operands of a boolean operator shall not be ALL literals "
                + "(ISO §2023:8.8.2 rule 4)");
        return new BoundBoolBinary(left, op, right);
    }

    /// <summary>Resolve a boolean-expression leaf operand (ISO §2023:8.8.2 operand list): a boolean literal, the
    /// figurative ZERO / <c>ALL B"…"</c>, or a category-boolean data item. Anything else — a non-boolean item,
    /// a plain string, an arithmetic expression, another figurative — is COBOL1511.</summary>
    private BoundBoolExpr BindBoolOperandValue(Core.ValueOperandContext vo)
    {
        var nn = vo.nonNumericLiteral();
        // A boolean concatenation expression (B"01" & B"10", ISO §2023:8.8.3) folds to its equivalent single
        // boolean literal at compile time (§2023:8.8.3.3 GR3) — the §2023:8.8.2 operand list admits a boolean literal,
        // and the folded result IS one. A non-boolean concat is not a boolean operand (1511, below).
        if (nn?.concatenationExpression() is { } ce && ConcatFolder.ClassOf(ce, ctx.Data.LiteralEnv) is PicCategory.Boolean)
            return new BoundBoolLiteral(ConcatFolder.Fold(ce, ctx.Edition, ctx.Data.LiteralEnv).Value);
        if (QuotedLiteral.In(nn) is { Class: LiteralClass.Boolean } bl)
            // BooleanLiteral2002 (the B"…" literal introduction) is the literal token's format gate, position-blind
            // (LiteralScreen.GateFormat, kb/Work PB5416).
            return new BoundBoolLiteral(bl.Value);
        // The predefined NULL is no boolean operand and a boolean expression is no §2023:8.4.3.10.3 SR1 context: the ONE
        // SR1 refusal (COBOL2576), through the literal mapping that owns it (kb/Work PB1427).
        if (nn?.predefinedNull() is not null && host.Expr.NonNumericLiteralOperand(nn) is BoundOperandError nullErr)
            return BoundBoolError.Carry(nullErr.Feature, nullErr.IsUnbuilt);
        if (nn?.figurativeConstant() is { } fig)
        {
            if (fig.zeroWord() is not null) return new BoundBoolAll("0");   // figurative ZERO — boolean zeros by context (§2023:8.3.3.6.4 GR4)
            // ALL literal-1 of class boolean (a concatenated or constant-name literal-1 folds through the ONE Format 6
            // reader, classed by §2023:8.8.3.3 GR1 — kb/Work PB71, PB1627). The routing predicate IsBooleanValueOperand
            // asked the SAME fold diagnostic-free, so the route and the reported class cannot disagree.
            if (ConcatFolder.FoldAllLiteral(fig, ctx.Data.LiteralEnv, ctx.Edition) is { Category: PicCategory.Boolean } literal1)
                return new BoundBoolAll(literal1.Value, IsAllLiteral: true);   // the ONE Format-6 construction site (kb/Work PB157)
            // kb/Work PB1029 — this refusal carried no diagnostic (`COMPUTE B = B B-AND SPACE` compiled clean and
            // aborted the run unit); it is the §2023:8.8.2 operand list's figurative half, reported as its siblings are.
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"'{ConcatFolder.Spelling(fig)}' is not a valid boolean operand — the only figurative "
                + "constants a boolean expression admits are ZERO (ZEROS, ZEROES) and ALL literal where the literal is a "
                + "boolean literal (ISO §2023:8.8.2)");
            return BoundBoolError.Refused(ctx.Edition, $"figurative constant '{ConcatFolder.Spelling(fig)}' in a boolean expression "
                + "(ISO §2023:8.8.2)");
        }
        // A sole data reference or sole function reference — through the enclosing parentheses, as the routing
        // predicate IsBooleanValueOperand reads it (§2023:8.8.2; kb/Work PB1464).
        if (BindSoleBooleanOperand(vo.arithmeticExpression()) is { } sole) return sole;
        ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"'{WrittenSource.Of(vo)}' is not a valid boolean operand — a boolean "
            + "expression admits boolean items, boolean literals, and the figurative ZERO / ALL B\"…\" only "
            + "(ISO §2023:8.8.2)");
        return BoundBoolError.Refused(ctx.Edition, $"boolean operand '{WrittenSource.Of(vo)}'");
    }

    /// <summary>The ONE binding of a boolean operand that is a SOLE identifier — a data reference to a
    /// category-boolean item, a boolean constant-name, or a function-identifier whose result is class boolean —
    /// through the parentheses that enclose the whole of it ("a boolean expression enclosed in parentheses" is a
    /// boolean expression, ISO §2023:8.8.2; <see cref="SoleOperand.Unparenthesized"/>), or null when the expression is
    /// neither (a literal, a figurative and an operator-bearing expression are the caller's). Its two callers are
    /// <see cref="BindBoolOperandValue"/>, the leaf of every boolean expression, and COMPUTE's Format 1 to Format 2
    /// reroute (<c>ArithmeticBinder.BindCompute</c>), whose sole right-hand operand parses as an arithmetic
    /// expression and must be classified and bound exactly as the same words are inside a boolean expression
    /// (kb/Work PB3565: the reroute read only an unparenthesized data reference, so a sole boolean function, a
    /// parenthesised boolean item and a boolean constant-name were each refused with COBOL1511 on legal
    /// source). <see cref="IsSoleBooleanOperand"/> is the diagnostic-free routing predicate over the same three
    /// arms.</summary>
    internal BoundBoolExpr? BindSoleBooleanOperand(Core.ArithmeticExpressionContext? whole)
    {
        if (SoleOperand.Unparenthesized(whole) is not { } expr) return null;
        if (SoleDataRef(expr) is { } dref)
        {
            // A constant-name is NOT a data item: "the effect of specifying constant-name-1 … is as if literal-1 … were
            // written where constant-name-1 is written" (§2023:13.10.4 GR1), and it "may be used anywhere that a format
            // specifies a literal of the class and category of constant-name-1" (§2023:13.10.3 SR2). A boolean constant IS
            // the boolean literal of §2023:8.8.2's operand list; any other alias (a numeric or string constant, a
            // symbolic-character) is a literal §2023:8.8.2 does not list, named for what it is below (kb/Work PB3191).
            var alias = host.Expr.LiteralAliasOf(dref);
            if (alias?.Constant is { Category: PicCategory.Boolean } boolConstant) return new BoundBoolLiteral(boolConstant.Text);
            if (alias is null)
            {
                // The resolver's own answer when it built no place (kb/Work PB1030) — never the 1511 default below,
                // which told a user whose name was undefined (already COBOL1639) that it was "not a boolean operand".
                if (host.Expr.ResolveSending(dref) is var r && r.Place is not { } p) return r.BoolError(ctx.Edition);
                // THE ONE category reader (D20/PB79): a ref-mod view's category (GR6), else the item's own picture or a
                // bit group's as-if PICTURE 1(m) — a bit group IS a boolean operand (§2023:13.18.29.4 GR1a).
                var cat = p is RefModPlace rm ? rm.Category : p.Item.OperandPic?.Category;
                if (cat is PicCategory.Boolean) return new BoundBoolRef(p);
            }
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"operand '{WrittenSource.Of(dref)}' in a boolean expression is "
                + (alias is null ? "not a boolean data item" : $"{alias.Described}, not a boolean literal")
                + " (ISO §2023:8.8.2 — boolean operands only)");
            return BoundBoolError.Refused(ctx.Edition, alias is null ? $"non-boolean operand '{WrittenSource.Of(dref)}'"
                : $"non-boolean literal alias '{WrittenSource.Of(dref)}'");
        }
        // A sole FUNCTION reference whose result is class boolean — §2023:8.8.2's "an identifier referencing a boolean
        // data item": a function-identifier IS an identifier (§2023:8.4.3.1.2) referencing a temporary data item
        // (§2023:8.4.3.2.4 GR1) whose category is the function's type (§2023:15.13.1 BOOLEAN-OF-INTEGER; kb/Work PB68 — it
        // fell to the 1511 default below, "not a valid boolean operand", on legal source).
        if (SoleFunctionCall(expr) is { } fc)
        {
            var bound = host.Intrinsic.BindIntrinsic(fc);
            if (bound is BoundIntrinsicCall { ResultCategory: PicCategory.Boolean } bic) return new BoundBoolCall(bic);
            // A USER-DEFINED function is the same identifier: §2023:8.4.3.2.4 GR1 gives its temporary the description,
            // class and category of the RETURNING item, so a boolean RETURNING item is a boolean data item here
            // exactly as a declared one is (kb/Work PB1419 — the refusal that kept this channel from half-wiring).
            if (bound is BoundNumRef { Place: var resultTemp } && resultTemp.Item.OperandPic?.Category is PicCategory.Boolean)
                return new BoundBoolRef(resultTemp);
            if (bound is BoundExprError err) return BoundBoolError.Carry(err.Feature, err.IsUnbuilt);   // already loud
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"operand '{WrittenSource.Of(fc)}' in a boolean expression is not a "
                + "boolean function — its result is not class boolean (ISO §2023:8.8.2 — boolean operands only)");
            return BoundBoolError.Refused(ctx.Edition, $"non-boolean function operand '{WrittenSource.Of(fc)}'");
        }
        return null;
    }

    /// <summary>True when a <c>comparisonOperand</c> / <c>valueOperand</c> is a BOOLEAN-valued operand — a
    /// boolean expression (B-op tier) OR a sole category-boolean item / boolean literal — so the relation
    /// binder routes it through the boolean channel. (A bare category-boolean item parses as a valueOperand,
    /// not booleanExpression, so this inspects both.)</summary>
    /// <para>⚠ Also read by EVALUATE's Table-15 screen, which DECLINES to classify a boolean operand: §2023:14.9.13.3
    /// SR6 reclassifies one by the SUBJECT and by whether it "results in one boolean character", and guessing
    /// wrong there rejects legal source (fix-queue PB47 — it did, and the gate caught it).</para>
    public bool IsBooleanValueOperand(Core.ValueOperandContext vo)
    {
        var nn = vo.nonNumericLiteral();
        if (QuotedLiteral.In(nn) is { Class: LiteralClass.Boolean }) return true;
        if (nn?.figurativeConstant() is { } fig
            && ConcatFolder.FoldAllLiteral(fig, ctx.Data.LiteralEnv, report: null) is { Category: PicCategory.Boolean }) return true;   // ALL B"…" (kb/Work PB71, PB1627)
        // A concatenation expression whose class is boolean (§2023:8.8.3.3 GR1) routes through the boolean channel
        // like the equivalent single B"…" literal it folds to (GR3). ClassOf is diagnostic-free — the fold
        // (and its SR diagnostics) happens exactly once, on the bind path this predicate selects.
        if (nn?.concatenationExpression() is { } ce) return ConcatFolder.ClassOf(ce, ctx.Data.LiteralEnv) is PicCategory.Boolean;
        return IsSoleBooleanOperand(vo.arithmeticExpression());
    }

    /// <summary>The routing predicate of <see cref="BindSoleBooleanOperand"/>, diagnostic-free and over the same
    /// three arms: a boolean constant-name, a data reference to a category-boolean item, a function-identifier whose
    /// result is boolean — each through the parentheses that enclose the whole of the expression.</summary>
    internal bool IsSoleBooleanOperand(Core.ArithmeticExpressionContext? whole)
    {
        // Through the enclosing parentheses: "a boolean expression enclosed in parentheses" is a boolean expression
        // (§2023:8.8.2) — `(BW)` is the boolean item BW (kb/Work PB1464; ConditionOperandExpression).
        // A BOOLEAN constant-name is the boolean literal it substitutes (§2023:13.10.4 GR1; kb/Work PB3191): asked BEFORE
        // the probe, as the operand binder (ExpressionBinder.FieldOperand) asks its alias before the resolution.
        // The alias question is the ONE literal-alias resolution (LiteralAliasResolutionDriftTests): it records at most
        // the §2023:8.3.2.2 use the bind of the same word records again, so asking it here stays diagnostic-free.
        if (SoleOperand.Unparenthesized(whole) is not { } sole) return false;
        if (SoleDataRef(sole) is { } kref && host.Expr.LiteralAliasOf(kref) is { } kalias)
            return kalias.Constant is { Category: PicCategory.Boolean };
        if (SoleDataRef(sole) is { } dref
            && ctx.Refs.Probe(dref) is { } p)   // Probe — a predicate is diagnostic-free (R30)
            // ProbeResult.OperandCategory IS the one category reader for a probed reference (kb/Work PB157 +
            // PB221): §2023:8.4.3.3.4 GR6 for a ref-modified reference, else DataItem.OperandPic, so a bit group
            // routes boolean like the bind path at line ~106 already does. kb/Work PB173 REMOVED the
            // `is not { IsGroup: true }` exclusion that kept a bit-group ref-mod on the general channel: that
            // channel compared the PACKED byte image at bit offsets (a silent wrong answer, e.g.
            // `IF G(1:3) = B"110"` read the three characters of a one-character image), and the slice is now a
            // BitImagePlace in boolean positions, so GR6's unique item really does keep usage bit / boolean.
            return p.OperandCategory is PicCategory.Boolean;
        // A sole FUNCTION-keyword reference whose result is boolean, through the enclosing parentheses like the arms
        // above (§2023:8.8.2: "a boolean expression enclosed in parentheses" — kb/Work PB1928).
        return SoleFunctionCall(sole) is { } sfc && IsBooleanFunction(sfc);
    }

    /// <summary>True when a function-identifier's result is boolean, asked diagnostic-free in the bind path's own
    /// dispatch order (<c>IntrinsicBinder.BindFunctionResult</c>, §2023:12.3.8.4 GR12: a REPOSITORY-declared user function
    /// or the containing function first): a USER-DEFINED function whose RETURNING item is category boolean (§2023:8.4.3.2.4
    /// GR1: the temporary's category IS the RETURNING item's; kb/Work PB1419), else a catalogued BOOLEAN-typed
    /// intrinsic (§2023:15.2 type 2, today BOOLEAN-OF-INTEGER; kb/Work PB68).
    /// <para>⛔ THE NAME IS THE ONE <see cref="FunctionWord"/> READING OF THE TOKEN (kb/Work PB1928, PB1372). This used to
    /// re-resolve the WRITTEN text through <c>CobolWords.Resolve</c>, which reads a word the <c>&gt;&gt;COBOL-WORDS</c>
    /// directive removed as null, so a boolean user function named by an UNDEFINE'd word bound as a function but was
    /// not routed as a boolean operand (`IF FUNCTION SUM(3)` refused as "a function reference" while the relation form
    /// compiled); and the intrinsic arm looked the written text up in the catalog, which a SUBSTITUTE'd name misses.
    /// <c>IntrinsicBinder.SignatureOf(FunctionCallContext)</c> and <see cref="FunctionWord.Canonical"/> are the
    /// bind path's own readings.</para></summary>
    private bool IsBooleanFunction(Core.FunctionCallContext sfc) =>
        host.Intrinsic.SignatureOf(sfc)?.Returning is { } returning
            ? returning.OperandPic?.Category is PicCategory.Boolean
            : sfc.functionName() is { } fn && FunctionWord.OfToken(fn.Start, ctx.CobolWords).Canonical is { } canonical
              && IntrinsicCatalog.TryGet(canonical, out var sig) && sig.Type == IntrinsicType.Boolean;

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

    // ⚠ THREE LENGTH QUESTIONS RIDE THIS NODE SHAPE, AND THEY ARE THREE DIFFERENT RULES — do not fold them.
    // §2023:14.9.8.4 GR3's COMPUTE store width counts ITEMS only and is a RUN-TIME quantity, so it is not answered
    // here at all: BooleanRenderer.RenderAtItemWidth carries it beside the value (kb/Work PB589 deleted the
    // bind-time Gr3Width, which counted a run-time-length slice at its inner item's FULL length).
    // BoolResultLength is §2023:8.8.2 rules 9/10's RESULT length, which counts a literal's own positions (§2023:14.9.13.3
    // SR6's "results in one boolean character" turns on it). BoolExprAllLengthOne is §2023:8.8.4.3.3 SR1's "shall
    // reference only boolean items of length 1", a property of EVERY referenced item rather than of the result.
    // The two static ones read an operand's length through ONE reader, StaticBoolRefLength.

    /// <summary>The static width of a boolean-result function reference — BOOLEAN-OF-INTEGER's argument-2 (§2023:15.13.4
    /// r1 "a boolean item of length argument-2") when it is a numeric literal; null when the length is a runtime
    /// value (the §2023:8.8.4.3.3 SR1 length-1 test and the §2023:14.9.13.3 SR6 test then fail OPEN — no false rejection).</summary>
    private static int? StaticBoolCallWidth(BoundBoolCall c) =>
        c.Call.Sig.Name == "BOOLEAN-OF-INTEGER" && c.Call.Args.Count == 2
        && c.Call.Args[1] is BoundNumericLiteral { Text: { } t }
        // THE ONE integer-literal reader (kb/Work PB1579): an int.TryParse read an 11-digit length as "runtime" and
        // the length-1 tests failed open; saturated, it is a static width that is not 1.
        && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(t, out int w) ? w : null;

    /// <summary>The COMPILE-TIME length of a boolean item operand, or null when it is a run-time quantity. A
    /// reference-modified operand is the §2023:8.4.3.3.4 GR5 unique data item of the SLICE's positions
    /// (<see cref="RefModPlace.StaticLength"/>) — never its inner item's full length, which is what the deleted
    /// <c>RefModLen</c> substituted for an unknown slice (kb/Work PB589: `IF B(1:N)` over a PIC 1(8) item was
    /// rejected by SR1 as an 8-position operand). OperandPic — a bit group's as-if 1(m) (kb/Work PB157).</summary>
    private static int? StaticBoolRefLength(BoundBoolRef r) =>
        r.Place is RefModPlace rm ? rm.StaticLength(rm.StaticInnerPositions) : r.Place.Item.OperandPic?.Length;

    private static string FlipBits(string bits)
    {
        var arr = bits.ToCharArray();
        for (int i = 0; i < arr.Length; i++) arr[i] = arr[i] == '1' ? '0' : '1';
        return new string(arr);
    }

    /// <summary>Bind a SIMPLE boolean condition (ISO §2023:8.8.4.3): a bare boolean expression used as a condition,
    /// true iff its value is boolean 1 (GR1). SR1 (:9810) — every referenced boolean item AND literal shall be
    /// of length 1; a wider operand is COBOL1511. Called from the sole-operand comparison path.</summary>
    private BoundCondition BindSimpleBooleanCondition(BoundBoolExpr expr)
    {
        if (!BoolExprAllLengthOne(expr))
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "a simple boolean condition shall reference only boolean items "
                + "and literals of length 1 (ISO §2023:8.8.4.3.3 SR1)");
        return new BoundBooleanCondition(expr);
    }

    /// <summary>SR1 check: every ITEM and LITERAL in the boolean expression has length 1 (§2023:8.8.4.3.3 SR1). ALL
    /// figuratives are positionless (they materialize to length 1 against a length-1 sibling) — they pass.</summary>
    private static bool BoolExprAllLengthOne(BoundBoolExpr e) => e switch
    {
        BoundBoolLiteral l => l.Bits.Length == 1,
        // A run-time-length slice fails OPEN, exactly as a run-time-length function result does below: SR1 is a
        // syntax rule and its length is unknowable at compile time (kb/Work PB589).
        BoundBoolRef r => StaticBoolRefLength(r) is { } len ? len == 1 : r.Place is RefModPlace,
        BoundBoolBinary b => BoolExprAllLengthOne(b.Left) && BoolExprAllLengthOne(b.Right),
        BoundBoolNot n => BoolExprAllLengthOne(n.Operand),
        BoundBoolShift s => BoolExprAllLengthOne(s.Operand),   // shift preserves length (rule 9)
        BoundBoolCall c => (StaticBoolCallWidth(c) ?? 1) == 1,   // a runtime-length result fails open (kb/Work PB68)
        BoundBoolAll => true,   // positionless — materializes to the sibling's length
        _ => true,              // error nodes already reported
    };

    /// <summary>Bind the boolExprAhead()-gated <c>primaryCondition</c> boolean alternative (ISO §2023:8.8.4.2.2
    /// relation / §2023:8.8.4.3 simple condition): <c>booleanExpression (comparisonOperator booleanExpression)?</c>.
    /// Only an expression that ACTUALLY contains a B-operator uses the boolean channel — the predicate
    /// guarantees at least one B-op somewhere, but an INDIVIDUAL relation operand may still be B-op-free (e.g.
    /// the RHS literal in `(a B-AND b) = c`), so each side unwraps to a normal operand when it has no B-op.</summary>
    private BoundCondition BindPrimaryBoolean(Core.BooleanExpressionContext[] be, Core.ComparisonOperatorContext? opCtx, AbbrevCarry carry)
    {
        carry.Reset();
        // The COBOL-2002 boolean-operator introduction gate (BooleanOperators2002) fires on RECOGNITION in the
        // VersionConformancePass parse-arm (VisitPrimaryCondition, be.Any(HasBoolOp) at the same altitude); Step
        // 14h.4b. A B-op-free relation operand rides its own channel here regardless.
        if (opCtx is not null && be.Length >= 2)
        {
            BoundOperand left = BindBoolOrValueOperand(be[0]);
            string op = BoundOperatorOf(RelationalOperators.Of(opCtx));
            BoundOperand right = BindBoolOrValueOperand(be[1]);
            // A relation of boolean expressions is a boolean relation (§2023:8.8.4.2.2 Format 2): no abbreviation follows
            // it (§2023:8.8.4.12.3 SR1; kb/Work PB1391). The carry holds no subject — the relation is not one an
            // abbreviation may insert from — and says why, so the refusal names the rule.
            carry.BooleanRelation = true;
            // ⛔ The Format 2 rules themselves (equality only; a boolean operand against a boolean operand or ZERO) are the ONE
            // relation checkpoint's, StatementValidation.CheckRelationalOperands (COBOL5995), which WrittenRelational reaches:
            // written here too they drew a second diagnostic for one fault (kb/Work PB6330).
            return WrittenRelational(left, op, right);
        }
        // A bare boolean expression ⇒ a simple boolean condition (§2023:8.8.4.3).
        if (HasBoolOp(be[0])) return BindSimpleBooleanCondition(BindBoolExpr(be[0]));
        // Defensive: a B-op-free bare operand (the predicate should have excluded it) unwraps to the normal
        // sole-operand resolution.
        var vo = UnwrapBareBool(be[0]);
        return BindSoleOperandCondition(vo, () => vo is not null ? ComparisonOperandOf(vo) : BoundOperandError.Refused(ctx.Edition, "operand"), carry);
    }

    /// <summary>Bind a boolean-expression RELATION operand: a real boolean expression (contains a B-op) →
    /// <see cref="BoundBoolOperand"/>; a B-op-free operand → its normal comparison-operand binding (so a plain
    /// boolean-item / literal / numeric operand rides its existing channel).</summary>
    private BoundOperand BindBoolOrValueOperand(Core.BooleanExpressionContext ctx) =>
        HasBoolOp(ctx) ? new BoundBoolOperand(BindBoolExpr(ctx)) : ComparisonOperandOf(UnwrapBareBool(ctx));

    /// <summary>True when a bound relation operand is of CLASS boolean. §2023:8.8.4.2.1 calls a relation "involving operands of
    /// class boolean" a boolean relation condition, so this is the question that seeds <see cref="AbbrevCarry.BooleanRelation"/>.
    /// Asked of THE ONE category reader (<see cref="IntrinsicResultType.OperandCategory"/>, total over boolean expressions,
    /// boolean literals, boolean items and their reference-modified views, bit groups (§2023:13.18.29.4 GR1a) and boolean-result
    /// functions), never re-derived here (kb/Work PB6330). Figurative ZERO answers no category there, which is right: it is boolean
    /// only BY CONTEXT (§2023:8.3.3.6.4 GR4: <c>N = ZERO</c> over a numeric item is a general relation, <c>B = ZERO</c> a boolean
    /// one), so it does not make a relation boolean by itself.</summary>
    private static bool IsBooleanClassOperand(BoundOperand o) => IntrinsicResultType.OperandCategory(o) is PicCategory.Boolean;

    /// <summary>True when a boolean-expression subtree contains any boolean-operator token — the discriminator
    /// between a genuine boolean expression and a bare operand parsed through the booleanExpression rule. The
    /// token set is <see cref="BooleanOperatorTokens"/>, the ONE list the parser's look-ahead predicates and the
    /// introduction gate read too: it named only B-AND / B-OR / B-XOR / B-NOT, so a SHIFT-only expression
    /// (<c>IF A B-SHIFT-L 1 = B"1000"</c>) was taken for a bare operand and refused (kb/Work PB1412).</summary>
    private static bool HasBoolOp(Antlr4.Runtime.Tree.IParseTree t) => BooleanOperatorTokens.ContainsOperator(t);

    /// <summary>One activation argument's operand after <see cref="ReduceArgument"/>: at most one of the shapes is the
    /// operand's meaning, and the consumer reads them in its own order.</summary>
    /// <param name="Literal">The <c>literal</c> alternative as written.</param>
    /// <param name="NonNumericLiteral">The nonnumeric literal the operand consists of: the written one, or the one an
    /// operator-free boolean node held.</param>
    /// <param name="SoleNumericLiteral">The text of the numeric literal (sign included) the arithmetic operand consists
    /// of, else null. <see cref="Arith"/> still carries the node, so a consumer that binds it as an expression keeps
    /// it.</param>
    /// <param name="Reference">The identifier the operand consists of: the written <c>dataReference</c>, or the sole one
    /// of the arithmetic operand.</param>
    /// <param name="Bool">A genuine boolean expression (one that carries a boolean operator), else null.</param>
    /// <param name="Arith">The arithmetic operand, the one an operator-free boolean node held bare included. Its sole shapes
    /// (a function-identifier, an OO identifier, a keyword-omitted function) are GR8's identifiers.</param>
    /// <param name="Grouped">The CONTENT of the grouping parentheses an operator-free boolean node held an arithmetic
    /// operand in, else null. The argument is "an arithmetic expression enclosed in parentheses" (§2023:8.8.1.1), so it does
    /// not consist merely of a single identifier or literal: no sole shape is read of it, and every lane binds it as the
    /// computed operand it is (<see cref="CompoundOperand"/>), never as the literal or identifier it encloses. The
    /// boolean node holds no context for the parenthesized expression itself, which is why it is a field of its own and
    /// <see cref="Arith"/> is then null (kb/Work PB3760 review R1-1).</param>
    internal readonly record struct ArgumentOperand(
        Core.LiteralContext? Literal, Core.NonNumericLiteralContext? NonNumericLiteral, string? SoleNumericLiteral,
        Core.DataReferenceContext? Reference, Core.BooleanExpressionContext? Bool, Core.ArithmeticExpressionContext? Arith,
        Core.ArithmeticExpressionContext? Grouped);

    /// <summary>⛔ THE ONE PARSE-TREE REDUCTION OF AN ACTIVATION ARGUMENT, ISO §2023:14.9.4.4 GR8 (CALL) and §2023:14.9.23.4 GR4
    /// (INVOKE), the same sentence: "An argument that consists merely of a single identifier or literal is regarded as
    /// an identifier or literal rather than an arithmetic or boolean expression". Every CALL spelling (BY CONTENT, BY
    /// VALUE, keyword-less) and every INVOKE argument asks it (kb/Work PB613, PB3101).
    /// <para>The parse node an operand lands in is not its meaning. <c>arithmeticExpression</c> subsumes a
    /// <c>dataReference</c> and every numeric literal, and the <c>{boolExprAhead()}?</c>-gated
    /// <c>booleanExpression</c> subsumes both, its leaf being <c>valueOperand</c> (<c>arithmeticExpression |
    /// nonNumericLiteral</c>). The predicate's scan runs to the statement's period, so in <c>USING BY CONTENT "AB"
    /// BY CONTENT B1 B-AND B2</c> the first argument reaches the boolean node on the second one's operator. A boolean
    /// node with no boolean operator therefore reduces to its bare <c>valueOperand</c> (its <see cref="SoleFactor"/>),
    /// BOTH legs: the CALL copy once recovered only the arithmetic leg, and "AB" then bound as nothing (PB238).</para>
    /// <para>It used to be written twice, <c>CallBinder.Gr8Classify</c> and an inline block in
    /// <c>OoBinder.OoBindInvocationArg</c>, and only the INVOKE copy folded a sole numeric literal. Pure: it reads
    /// parse contexts, resolves nothing and reports nothing. It has NO bound-tree twin, and must not regain one (kb/Work
    /// PB3760): the expression binder drops grouping parentheses, so a literal "recovered" from a bound expression took
    /// <c>(3)</c> for the literal 3. Each lane binds the <see cref="ArgumentOperand.SoleNumericLiteral"/> this answers as the
    /// literal operand (<c>-1.5E-3</c>, which the expression binder takes as a negation, included).</para>
    /// <para>⛔ THE REDUCTION NEVER CROSSES A GROUPING PARENTHESIS. A condition may unwrap one (§2023:8.8.4.2.1: parentheses
    /// around a simple condition change nothing, which is <see cref="UnwrapBareBool"/>'s job); an argument may not, because
    /// GR8's test is what the argument CONSISTS of. <c>(3)</c> and <c>(N)</c> held in the boolean node's
    /// <c>( booleanExpression )</c> factor are the arithmetic expression <see cref="ArgumentOperand.Grouped"/> names, as they
    /// are when no later B-operator steers them there; unwrapped, <c>(3)</c> was the literal 3 into a plain-group formal and
    /// <c>(N)</c> crossed BY REFERENCE, so the callee's store reached N (kb/Work PB3760 review R1-1). A parenthesized
    /// NONNUMERIC operand stays the boolean expression it is written as: <c>(B"1")</c> is "a boolean expression enclosed in
    /// parentheses" (§2023:8.8.2), never literal-2.</para></summary>
    internal static ArgumentOperand ReduceArgument(Core.LiteralContext? literal, Core.DataReferenceContext? reference,
        Core.BooleanExpressionContext? boolExpr, Core.ArithmeticExpressionContext? arith)
    {
        var nonNumeric = literal?.nonNumericLiteral();
        Core.ArithmeticExpressionContext? grouped = null;
        if (boolExpr is not null && SoleFactor(boolExpr) is { } factor)
        {
            if (factor.valueOperand() is { } bare)
            {
                boolExpr = null;
                arith = bare.arithmeticExpression();
                nonNumeric = bare.nonNumericLiteral();
            }
            else if (factor.booleanExpression() is { } inner && UnwrapBareBool(inner)?.arithmeticExpression() is { } content)
            {
                boolExpr = null;
                grouped = content;
            }
        }
        string? soleNumeric = arith is not null ? SoleNumLiteral(arith) : null;
        return new(literal, nonNumeric, soleNumeric, reference ?? SoleDataReference(arith), boolExpr, arith, grouped);
    }

    /// <summary>The reduction of the ONE <c>expressionArgument</c> operand brace (kb/Work PB6437) — CALL's keyword-less and BY
    /// CONTENT operand, the INVOKE statement's, and the inline method invocation's argument — read off the rule that writes
    /// it once. Null (an argument written with another phrase) reduces to no operand. Its address-identifier arm is not an
    /// operand shape: the caller reads it first.</summary>
    internal static ArgumentOperand ReduceArgument(Core.ExpressionArgumentContext? argument) =>
        ReduceArgument(argument?.literal(), null, argument?.booleanExpression(), argument?.arithmeticExpression());

    /// <summary>The single leaf <c>valueOperand</c> of a B-op-FREE boolean expression (walking single-child
    /// tiers and paren groups), for re-binding as a normal operand; null if the shape is not a bare operand.</summary>
    /// <remarks>THE discriminator for every <c>{boolExprAhead()}?</c>-gated alternative, not just this one:
    /// the predicate's scan is condition-shaped and may fire on a B-operator that belongs elsewhere in the
    /// statement, so a parse tree reaching a boolean alternative is not proof of a boolean expression. A
    /// non-null result means "this operand carries NO boolean operator and is a bare operand" — reduce it and
    /// bind it through the ordinary channel. An activation argument is reduced by <see cref="ReduceArgument"/>
    /// instead, which stops at the grouping parentheses this walks through (fix-queue PB46, kb/Work PB613, PB3760).</remarks>
    internal static Core.ValueOperandContext? UnwrapBareBool(Core.BooleanExpressionContext ctx) =>
        SoleFactor(ctx) switch
        {
            { } f when f.valueOperand() is { } vo => vo,
            { } f when f.booleanExpression() is { } inner => UnwrapBareBool(inner),   // ( … ) group
            _ => null,   // a B-NOT factor carries a B-op
        };

    /// <summary>The ONE <c>booleanFactor</c> of a boolean expression with no binary or shift operator, else null — the
    /// node <see cref="UnwrapBareBool"/> walks through and <see cref="ReduceArgument"/> stops at.</summary>
    private static Core.BooleanFactorContext? SoleFactor(Core.BooleanExpressionContext ctx)
    {
        var xor = ctx.booleanXorTerm();
        if (xor.Length != 1) return null;
        var and = xor[0].booleanAndTerm();
        if (and.Length != 1) return null;
        var shift = and[0].booleanShiftTerm();
        // A bare operand has a single shift term with NO shift suffix (a shift op means it is a real expression).
        if (shift.Length != 1 || shift[0].booleanShiftSuffix().Length != 0) return null;
        return shift[0].booleanFactor();
    }

    /// <summary>The carried subject + relational operator for ABBREVIATED COMBINED RELATION CONDITIONS (ISO §2023:8.8.4.12).
    /// In a paren-free sequence of relations joined by AND/OR/XOR, a succeeding relation may omit the subject (operator
    /// stated, e.g. the <c>&lt; C</c> in <c>A &gt; B OR &lt; C</c>) or the subject AND operator (a bare operand, e.g.
    /// <c>A = B AND C</c> ≡ <c>A = C</c>). GR1 inserts the last STATED subject and the last STATED operator.
    /// <see cref="Subject"/> is set only by a fully-stated relation; <see cref="Op"/> by a full OR an abbreviated
    /// relation. A complete non-relational simple condition (class / sign / condition-name / parenthesized) terminates
    /// the insertion. Threaded left-to-right (source order) as a mutable holder.</summary>
    private sealed class AbbrevCarry
    {
        public BoundOperand? Subject;
        /// <summary>The operand <see cref="Subject"/> was bound from, as written: the stated relation's left operand, or the
        /// EVALUATE selection subject a relational partial-expression splices in (null for a boolean-expression subject, or an
        /// address-identifier, which is no value operand). Recorded against every object the subject is inserted before
        /// (<see cref="RecordInsertedSubject"/>), so a post-bind reader of a written relation reads the subject this binder
        /// inserted and never carries the abbreviation a second time (kb/Work PB6679).</summary>
        public Core.ValueOperandContext? SubjectNode;
        public string? Op;
        /// <summary>ISO §2023:14.9.13.3 SR8 — the EVALUATE SELECTION SUBJECT that the leftmost, elided portion of a
        /// partial-expression is spliced from ("condition-2 is the conditional expression that results from
        /// preceding partial-expression-1 by the selection subject"). Null in every ordinary condition context,
        /// and consumed — set back to null — by the ONE leading <c>partialComparison</c> that reads it, because
        /// SR5 elides the LEFTMOST portion only: everything after it is an ordinary §2023:8.8.4.12 tail already
        /// served by <see cref="Subject"/>. Deliberately NOT cleared by <see cref="Reset"/>, which models the
        /// abbreviation terminating mid-sequence — a thing that cannot have happened before the leading
        /// portion is bound.</summary>
        public PartialSubjectOperand? PartialSubject;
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

    public BoundCondition BindCondition(IParseTree node) => BindCondition(node, new AbbrevCarry());

    /// <summary>⛔ ISO §2023:14.9.13.3 SR8 — THE partial-expression rewrite, and the only place it happens: "If a
    /// selection object is specified by partial-expression-1, that selection object is treated as though it were
    /// specified as condition-2, where condition-2 is the conditional expression that results from preceding
    /// partial-expression-1 by the selection subject." §2023:14.9.13.4 GR4a.2 then evaluates that expression and
    /// makes its truth value the result of the pair's analysis, and SR8's second sentence ("the corresponding
    /// selection subject is treated as though it were specified by the word TRUE") is what makes the pair's term
    /// the condition ITSELF rather than a comparison against the subject — so the caller returns this unchanged.
    /// <para>⛔ THE REWRITE IS THE WHOLE IMPLEMENTATION (kb/Work PB398). SR5 (the definition), SR7 d) (the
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
    /// class shape (kb/Work PB843).</remarks>
    public BoundCondition BindPartialExpression(ParserRuleContext pe, PartialSubjectOperand subject) =>
        BindCondition(pe, new AbbrevCarry { PartialSubject = subject });

    /// <summary>The selection subject SR8 splices into a partial-expression, as the ONE value §2023:14.9.13.4 GR3
    /// assigned it "at the beginning of the execution of the EVALUATE statement" — never re-bound from its parse
    /// node (kb/Work PB912's sibling). The rewrite used to take the NODE and bind it again inside every
    /// partial-expression object, so a subject was evaluated once more PER WHEN on top of the statement's own
    /// evaluation: measured, <c>EVALUATE FUNCTION CNT(1) WHEN &gt; 5 … WHEN = 1 …</c> over a user function
    /// returning its activation count activated it FIVE times and selected WHEN OTHER, a branch no single subject
    /// value selects — and the residue stage meant to refuse that shape never fired, because each object's own
    /// per-evaluation attachment had already drained the activations it counted.
    /// <para><paramref name="Value"/> is the subject's assigned value (its intermediate result item when the
    /// statement reads it more than once) and serves the relation and sign shapes. <paramref name="Content"/>
    /// serves the CLASS shape, which tests CHARACTER CONTENT (§2023:8.8.4.4): a data item is read in place, because
    /// its numeric intermediate would normalize the very content <c>IS NUMERIC</c> exists to find invalid; a
    /// computed subject is read from its one materialization. <paramref name="Node"/> remains only for the
    /// syntactic facts a bound operand no longer carries (§2023:8.8.4.7 Format 2's "bare standard floating-point
    /// data-name") and for the SR1 diagnostic path of a sign test on a non-numeric subject.</para></summary>
    public readonly record struct PartialSubjectOperand(Core.ValueOperandContext? Node, BoundOperand Value, BoundOperand Content);

    /// <summary>⛔ A partial-expression's OWN OPERANDS, bound with no selection subject — the half of the object that
    /// stays the program's own when Table 15 (§2023:14.9.13.3 SR10) has refused its PAIR, and that a surplus object of an
    /// SR2 breach never had a pair for (kb/Work PB4446). SR8's rewrite needs the subject, and a refused pair has
    /// none to splice, so the relation checkpoint (SR7 a) and the shapes that read the subject's content stay
    /// out; what this reports is each operand's reference and expression faults (§2023:8.4.2.1, §2023:8.4.2.3.3 SR2,
    /// §2023:8.8.1.1 …) and the faults of the written CONDITION (§2023:8.8.4.2.1, §2023:8.8.4.12), which violate the general
    /// formats and syntax rules whatever the pair is (ISO §2023:4.2.2). It walks the same spine
    /// <see cref="BindCondition(IParseTree, AbbrevCarry)"/> does, so a tier the grammar adds is reached through its
    /// parent: a relational operator's object, an abbreviated relation's object in a succeeding position, and every
    /// complete condition a connective joins (bound as written, in a fresh abbreviation scope). A class or sign
    /// shape without its identifier has no operand.
    /// <para>⛔ THE INSERTION OF §2023:8.8.4.12.4 GR1 IS TRACKED THROUGH THE WALK (<see cref="StandaloneInsertion"/>, kb/Work
    /// PB4627): the leading relational shape starts it, a stated relation restarts it, and a complete simple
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
                    ins.BooleanRelation = IsBooleanClassOperand(ComparisonOperand(leading.comparisonOperand()));
                    ins.Active = true;
                }
                else ins.End();
                return;
            case Core.AbbreviatedRelationContext ar:
                if (ins.BooleanRelation)
                    _ = RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(ar), () => ComparisonOperand(ar.comparisonOperand()));
                else
                {
                    if (!ins.Active) ReportAbbreviatedRelationWithoutSubject(ar);
                    _ = ComparisonOperand(ar.comparisonOperand());
                }
                return;
            case Core.UnaryLogicalExpressionContext u:
                BindPartialOperandsStandalone(u.primaryCondition(), ins);
                return;
            case Core.PrimaryConditionContext p when p.booleanLiteral() is not null:
                ReportTruthWordAsCondition(p.booleanLiteral());   // a truth word is no condition, and has no operand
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
                _ = BindCondition(p, scope);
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
    /// <c>WHEN &gt; 1 AND UNDEFX</c> (kb/Work PB4606) — judged as <see cref="BindComparison"/> and
    /// <see cref="BindSoleOperandCondition"/> judge it, minus what needs the subject. It is classified first, by the
    /// ONE bare-operand analysis, because a level-88 condition-name, a switch-status condition-name and a boolean
    /// operand are complete simple conditions that end the insertion (§2023:8.8.4.12.4 GR1) and that the analysis has
    /// already bound, and a bare class-name is the identifier-less class condition of the leading position or, anywhere
    /// else, no condition. Only a plain VALUE (or an address-identifier) is an operand, and what it is turns on
    /// <see cref="BareObjectRoleOf(bool, bool)"/>, the ONE decision the bound condition asks too: after a BOOLEAN relation it is an
    /// abbreviation §2023:8.8.4.12.3 SR1 refuses (COBOL2723); WHILE THE INSERTION LASTS it is the object of the carried relation
    /// (§2023:8.8.4.12.4 GR1), where its reference faults (§2023:8.4.2.1, §2023:8.4.2.3.3 SR2 and SR5, §2023:8.8.1.1) are reported; after a
    /// complete simple condition it is no object and no condition either, and is refused as every written condition's bare
    /// operand is (COBOL2318, §2023:8.8.4.2.1; kb/Work PB4627). A boolean operand is a §2023:8.8.4.3 simple boolean condition and
    /// draws SR1's length-1 screen (<see cref="AsCondition"/>, kb/Work PB4707). The relation itself is not built: it needs
    /// the subject.</summary>
    private void BindBareOperandStandalone(Core.ComparisonOperandContext operand, StandaloneInsertion ins)
    {
        var role = BareObjectRoleOf(ins.BooleanRelation, ins.Active);
        if (operand.addressIdentifier() is { } address)
        {
            switch (role)
            {
                case BareObjectRole.AbbreviationAfterBooleanRelation:
                    _ = RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(address), () => ComparisonOperand(operand));
                    break;
                case BareObjectRole.ObjectOfRelation:
                    _ = ComparisonOperand(operand);
                    break;
                default:
                    ReportAddressIdentifierAsCondition(address);
                    ins.End();
                    break;
            }
            return;
        }
        var vo = operand.valueOperand();
        var analysis = AnalyzeBareOperand(vo);
        switch (analysis.Form)
        {
            case BareOperandForm.ClassName when ins.ClassWordMayLead:
                ins.End();   // the leading class condition without its identifier (§2023:14.9.13.3 SR5), a complete simple condition
                return;
            // A class-name is no operand, but as the object of a carried relation it is read as one, as
            // BindSoleOperandCondition reads it: the operand binder refuses the word (COBOL1639).
            case BareOperandForm.Value or BareOperandForm.ClassName:
                switch (role)
                {
                    case BareObjectRole.AbbreviationAfterBooleanRelation:
                        _ = RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(vo!), () => ComparisonOperandOf(vo));
                        break;
                    case BareObjectRole.ObjectOfRelation:
                        _ = ComparisonOperandOf(vo);
                        break;
                    default:
                        _ = RefuseNonCondition(vo);
                        break;
                }
                return;
            default:
                // A condition-name or a switch-status condition-name (bound by the analysis) or a boolean operand: a
                // complete simple condition, which ends the insertion. A boolean operand is a §2023:8.8.4.3 simple boolean
                // condition ONLY through the wrapper, which is where SR1's length-1 screen is written
                // (BindSimpleBooleanCondition), and AnalyzeBareOperand binds it unwrapped (kb/Work PB4707).
                _ = AsCondition(analysis);
                ins.End();
                return;
        }
    }

    /// <summary>What a bare operand (a value, a class-name or an address-identifier) that is NOT itself a complete simple
    /// condition is, given the abbreviation state in front of it — the ONE decision, asked by <see cref="BindSoleOperandCondition"/>,
    /// <see cref="BindComparison"/>'s address-identifier arm and <see cref="BindBareOperandStandalone"/> alike, so the
    /// order of the questions cannot differ between the bound condition and the standalone walk (kb/Work PB4707).</summary>
    private enum BareObjectRole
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
    private static BareObjectRole BareObjectRoleOf(bool booleanRelation, bool inserting) =>
        booleanRelation ? BareObjectRole.AbbreviationAfterBooleanRelation
        : inserting ? BareObjectRole.ObjectOfRelation
        : BareObjectRole.NotACondition;

    /// <summary><see cref="BareObjectRoleOf(bool, bool)"/> over the bound condition's carry: an insertion is in flight when
    /// both the subject and the operator are carried.</summary>
    private static BareObjectRole BareObjectRoleOf(AbbrevCarry carry) =>
        BareObjectRoleOf(carry.BooleanRelation, carry is { Subject: not null, Op: not null });

    private BoundCondition BindCondition(IParseTree node, AbbrevCarry carry) => node switch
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
        Core.PartialComparisonContext pc => BindPartialComparison(pc, carry),
        Core.UnaryLogicalExpressionContext u => u.NOT() is not null
            ? new BoundNot(BindCondition(u.primaryCondition(), carry)) : BindCondition(u.primaryCondition(), carry),
        Core.AbbreviatedRelationContext ar => BindAbbreviatedRelation(ar, carry),
        Core.NegatedAbbreviatedRelationContext nar => BindNegatedAbbreviatedRelation(nar, carry),
        Core.PrimaryConditionContext p => BindPrimary(p, carry),
        _ => Refused("unsupported condition form"),
    };

    /// <summary>The LEFTMOST, elided portion of a partial-expression (ISO §2023:14.9.13.3 SR5): the selection subject
    /// is supplied as the operand the written form omits, and the result is the ordinary condition that rule's
    /// three shapes name — a relation, a class condition, or a sign condition. Each shape is bound by the SAME
    /// body the fully-written form uses (<see cref="BindClassConditionOn"/> / <see cref="BindSignConditionOn"/> /
    /// <see cref="BindAbbreviatedRelation"/>), so no rule attached to any of them — §2023:8.8.4.4.3's boolean-operand
    /// guard, §2023:8.8.4.7.3 SR1's operand closure, the LOCALE-alphabet refusal, the §2023:8.8.4.2 relation band — has a
    /// second copy that could drift from the written one.</summary>
    private BoundCondition BindPartialComparison(Core.PartialComparisonContext pc, AbbrevCarry carry)
    {
        var subject = carry.PartialSubject;
        carry.PartialSubject = null;   // SR5 elides the LEFTMOST portion only
        bool not = pc.NOT() is not null;
        if (subject is not { } subj) return Refused("partial-expression with no selection subject");
        if (pc.classConditionName() is { } cls) return BindClassConditionOn(cls, not, () => subj.Content, carry);
        if (pc.POSITIVE() is not null || pc.NEGATIVE() is not null || pc.ZERO() is not null)
        {
            char kind = pc.POSITIVE() is not null ? 'P' : pc.NEGATIVE() is not null ? 'N' : 'Z';
            // A data-item subject is screened by the ONE operand screen the written sign condition asks, and a computed
            // numeric value is the sign test's operand as it stands (SignOperandOf); anything else is refused by the
            // ONE sign body's §2023:8.8.4.7.3 SR1 diagnostic, over the written node (a failing compile — no second
            // activation can run).
            if (SignOperandOf(subj.Value, subj.Node) is not { } signExpr)
            {
                // A boolean-expression selection subject (kb/Work PB1412) has no operand node: it is a boolean
                // value, never the numeric operand §2023:8.8.4.7.3 SR1 admits, so the sign shape is refused by name.
                if (subj.Node is null)
                {
                    carry.Reset();
                    ctx.Edition.Error(DiagnosticCatalog.OperandIsNotACondition,
                        "the selection subject is a boolean expression, and a sign condition's operand shall be \"any "
                        + "single numeric data item described with a usage other than a standard floating-point usage, "
                        + "or any form of arithmetic expression\" (ISO §2023:8.8.4.7.3 SR1; §2023:14.9.13.3 SR8 splices the "
                        + "subject into the partial-expression)");
                    return Refused("sign condition over a boolean-expression selection subject");
                }
                return BindSignConditionOn(kind, not, subj.Node, carry);
            }
            carry.Reset();
            return new BoundSignCondition(signExpr, kind, not, IsFormat2FloatSign(subj.Node));
        }
        // The relational shape. SR8's splice and §2023:8.8.4.12.4 GR1's subject insertion are the SAME operation, so
        // the subject is seeded as the carried subject and the ordinary abbreviated-relation arm does the rest —
        // which is also what carries it on to a following `AND < 10`.
        carry.Subject = subj.Value;
        carry.SubjectNode = subj.Node;
        var spliced = BindAbbreviatedRelation(pc.abbreviatedRelation(), carry, out var statedObject);
        // The spliced relation IS relation-condition-1 (SR8: the subject precedes the partial-expression), so it is
        // the NEXT abbreviation that §2023:8.8.4.12.3 SR1 refuses after a boolean one — set after this one is bound, and
        // asked of the subject OR the object as BindComparison asks it of a written relation (§2023:8.8.4.2.1).
        carry.BooleanRelation = IsBooleanClassOperand(subj.Value) || statedObject is { } o && IsBooleanClassOperand(o);
        return spliced;
    }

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

    private BoundCondition BindPrimary(Core.PrimaryConditionContext p, AbbrevCarry carry)
    {
        // COBOL-2002 boolean forms (the boolExprAhead()-gated primaryCondition alt) — a boolean relation
        // (§2023:8.8.4.2.2) or a simple boolean condition (§2023:8.8.4.3).
        if (p.booleanExpression() is { Length: > 0 } be) return BindPrimaryBoolean(be, p.comparisonOperator(), carry);
        if (p.comparisonExpression() is { } cmp) return BindComparison(cmp, carry);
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
    private string ReportTruthWordAsCondition(Core.BooleanLiteralContext literal)
    {
        var truthWord = literal.GetText().ToUpperInvariant();
        ReportNotACondition(truthWord, $"the word {truthWord}, which is written only as an EVALUATE selection subject or "
            + "selection object (ISO §2023:14.9.13.3 SR7b)");
        return truthWord;
    }

    /// <summary>An abbreviated relation with the subject omitted (<c>comparisonOperator comparisonOperand</c>): the
    /// carried subject is inserted and the newly-stated operator becomes the carried operator (ISO §2023:8.8.4.12.4 GR1).
    /// With no carried subject — GR1's insertion "terminates once a complete simple condition is encountered", and a
    /// parenthesized group opens a fresh scope — the relation has nothing to insert: COBOL2552 (kb/Work PB1390;
    /// it used to be refused unreported, which the COBOL2319 internal-error net caught).</summary>
    private BoundCondition BindAbbreviatedRelation(Core.AbbreviatedRelationContext ar, AbbrevCarry carry) =>
        BindAbbreviatedRelation(ar, carry, negateOperator: false, out _);

    /// <summary>NOT before the relational operator of an abbreviated relation whose next word is not GREATER, &gt;, LESS,
    /// &lt;, EQUAL or = (the grammar's <c>negatedAbbreviatedRelation</c>; kb/Work PB5123). At 85 the NOT is the logical
    /// operator, "and, therefore, the implied insertion of subject or relational operator results in a negated relation
    /// condition" (§1985:VI.6.3.3 GRL2.2): the stated operator is the one carried on. From 2002 the one shape still
    /// written, NOT before an IS-led simple relational operator, reads the NOT as "part of the simple relational
    /// operator" (§2002:8.8.4.2.4.3 GR2b), so <c>A &gt; B AND NOT IS &gt; C OR D</c> is
    /// <c>((A &gt; B) AND (A NOT &gt; C)) OR (A NOT &gt; D)</c> and NOT &gt; is carried (review R1-1). The shape is
    /// <see cref="NegatedAbbreviationForms.Of"/>'s, the one the edition gate asks; under --permissive a shape gated out
    /// keeps the meaning of the last edition that had it.</summary>
    private BoundCondition BindNegatedAbbreviatedRelation(Core.NegatedAbbreviatedRelationContext nar, AbbrevCarry carry) =>
        ctx.Edition.Edition.Has(2002) && NegatedAbbreviationForms.Of(nar) == NegatedAbbreviationForm.IsLedSimpleOperator
            ? BindAbbreviatedRelation(nar.abbreviatedRelation(), carry, negateOperator: true, out _)
            : new BoundNot(BindAbbreviatedRelation(nar.abbreviatedRelation(), carry));

    /// <param name="statedObject">The relation's own object as bound, or null when the relation was refused before it was
    /// bound as a relation: the leading partial-expression asks it (<see cref="BindPartialComparison"/>), because the relation
    /// it splices is a boolean relation when its subject OR its object is of class boolean (§2023:8.8.4.2.1).</param>
    private BoundCondition BindAbbreviatedRelation(Core.AbbreviatedRelationContext ar, AbbrevCarry carry, out BoundOperand? statedObject) =>
        BindAbbreviatedRelation(ar, carry, negateOperator: false, out statedObject);

    /// <param name="negateOperator">A NOT that is part of the relational operator precedes the written one
    /// (§2002:8.8.4.2.4.3 GR2b; <see cref="BindNegatedAbbreviatedRelation"/>): the negated operator is the stated one,
    /// so it is the one carried on.</param>
    private BoundCondition BindAbbreviatedRelation(Core.AbbreviatedRelationContext ar, AbbrevCarry carry, bool negateOperator, out BoundOperand? statedObject)
    {
        statedObject = null;
        if (carry.BooleanRelation)
            return RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(ar), () => ComparisonOperand(ar.comparisonOperand()));
        if (carry.Subject is not { } subject)
        {
            _ = ComparisonOperand(ar.comparisonOperand());   // its object's own faults are not hidden by the missing subject
            ReportAbbreviatedRelationWithoutSubject(ar);
            return Refused("abbreviated relation with no preceding relation subject");
        }
        RelationalOperator written = RelationalOperators.Of(ar.comparisonOperator());
        string op = BoundOperatorOf(negateOperator ? written.Negated() : written);
        carry.Op = op;
        statedObject = ComparisonOperand(ar.comparisonOperand());
        RecordInsertedSubject(ar.comparisonOperand().valueOperand(), carry);
        return WrittenRelational(subject, op, statedObject);
    }

    /// <summary>Record, for the post-bind reader (<see cref="ResolvedOperands.InsertedSubjectOf"/>; kb/Work PB6679), the written
    /// subject §2023:8.8.4.12.4 GR1 inserts before the object <paramref name="obj"/> of a relation whose subject is omitted (an
    /// EVALUATE relational partial-expression's spliced subject, §2023:14.9.13.3 SR8, is the same insertion).</summary>
    private void RecordInsertedSubject(Core.ValueOperandContext? obj, AbbrevCarry carry)
    {
        if (obj is not null && carry.SubjectNode is { } subject && ctx.Refs.Site is not null)
            ctx.Data.State.ResolvedOperands.RecordInsertedSubject(obj, subject);
    }

    /// <summary>The ONE report of an abbreviated relation with no subject to insert (COBOL2552, kb/Work PB1390):
    /// <see cref="BindAbbreviatedRelation"/>'s, and the standalone walk of a refused or surplus EVALUATE object's
    /// (kb/Work PB4627).</summary>
    private void ReportAbbreviatedRelationWithoutSubject(Core.AbbreviatedRelationContext ar) =>
        ctx.Edition.Error(DiagnosticCatalog.AbbreviatedRelationWithoutSubject,
            $"'{WrittenSource.Of(ar)}' omits the subject of its relation, but no subject precedes it to insert: the "
            + "insertion of an omitted subject terminates at a complete simple condition that is not a relation, and "
            + "does not cross a parenthesis ("
            + ctx.Edition.Edition.CiteRule("§1985:VI.6.3.3", "§2023:8.8.4.12.1; §2023:8.8.4.12.4 GR1") + ")");

    /// <summary>⛔ ISO §2023:8.8.4.12.3 SR1 — a succeeding relation that omits its subject (or its subject and operator)
    /// after a BOOLEAN relation condition (<see cref="AbbrevCarry.BooleanRelation"/>). Both consumers of the carry —
    /// <see cref="BindAbbreviatedRelation"/> and the bare object of <see cref="BindSoleOperandCondition"/> — ask it
    /// here, so the rule is reported once, in one wording (kb/Work PB1391). The abbreviation's object is still a reference
    /// the program wrote, so <paramref name="bindObject"/> binds it first and its own faults (§2023:8.4.2.1, §2023:8.4.2.3.3 SR2 …)
    /// are indicated beside the refusal rather than hidden behind it (kb/Work PB4446, PB4707).</summary>
    private BoundCondition RefuseAbbreviationAfterBooleanRelation(string written, System.Func<BoundOperand> bindObject)
    {
        _ = bindObject();
        ctx.Edition.Error(DiagnosticCatalog.AbbreviatedRelationAfterBooleanRelation,
            $"'{written}' abbreviates a relation after a boolean relation condition, and the first relation condition of "
            + "an abbreviated combined relation condition shall not be a boolean relation condition (ISO §2023:8.8.4.12.3 SR1; "
            + "a relation involving operands of class boolean is a boolean relation, §2023:8.8.4.2.1)");
        return Refused($"abbreviated relation '{written}' after a boolean relation");
    }

    /// <summary>⛔ THE ONE ISO §2023:8.8.4.4.3 OPERAND SCREEN for a class condition — SR1, which names EVERY
    /// alternative, and then the rules that name THIS alternative, read off
    /// <see cref="ClassConditionModel"/>'s table in its own order (category rules before usage rules, so an
    /// operand breaking both is reported against the rule that speaks about its category). The FIRST broken
    /// rule is reported and the screen stops: one condition, one diagnostic.
    /// <para>⛔ IT USED TO BE THE BOOLEAN-CATEGORY SCREEN ONLY (kb/Work PB571). After the strong-group arm it
    /// read <c>if (pic is not { Category: PicCategory.Boolean }) return;</c> — so SR1's class list was never
    /// asked of ANY operand, and <c>IF IX IS NUMERIC</c> over a USAGE INDEX item compiled clean and printed
    /// TRUE. An index data item's storage profile carries category NUMERIC (the occurrence number is a number),
    /// which is exactly why the class question may not be answered from the storage category:
    /// §2023:13.18.60.4 GR10, "The class and category of an index data item are index". SR3 and SR5 had no arm at
    /// all, and SR4's arm tested one of the three categories the rule names.</para></summary>
    public void CheckClassConditionOperand(BoundOperand op, char kind)
    {
        // §2023:8.8.4.4.3 SR1 (data-model D17): a strongly-typed group item may not appear in a class condition — it has
        // its own unique class and category (the type-name), not one of the general classes a class condition tests.
        // This arm keeps the COBOL1533 strong-typing family's own code; SR1's other two arms are COBOL2200.
        if (op is BoundFieldOperand fg && StrongTypeModel.IsStrongGroup(fg.Place.Item))
        {
            ctx.Edition.Error(DiagnosticCatalog.StrongClassCondition, "a strongly-typed group item may not appear in a class condition — "
                + "it has its own unique class and category (ISO §2023:8.8.4.4.3 SR1)");
            return;
        }
        // §2023:8.8.4.4.2 prints identifier-1: an operand written as an arithmetic expression — an operator, a sign or
        // enclosing parentheses: `(N) IS NUMERIC`, `(FUNCTION ABS(N)) IS NUMERIC`, `(LINAGE-COUNTER) IS NUMERIC`
        // (kb/Work PB1935 binds each as the expression it is) — would answer from its decoded value instead of the
        // item's characters. ⛔ ASKED OF THE BINDER'S STATEMENT, NEVER THE TREE'S SHAPE (kb/Work PB4763, PB4712): the
        // expression binder drops grouping parentheses, so the tree of `(FUNCTION ABS(N))` is the function-identifier's
        // own. A function-identifier (also one folded at bind time, BoundNumericLiteral { FunctionValue: true }) and a counter register written SOLE are identifiers whose value is computed
        // (§2023:8.5.2.12 items 3-7; kb/Work PB1401) and stay admitted. A literal or figurative constant is no identifier either
        // (review R1-2: `IF 5 IS NUMERIC` compiled and aborted at run time), and a boolean operand enclosed in parentheses is
        // an expression too (§2023:8.8.2; EnclosedBooleanOperand).
        if (op is { ExpressionAsWritten: true } or BoundStringLiteral or BoundNumericLiteral { FunctionValue: false } or BoundFigurative or BoundAllLiteral)
        {
            ctx.Edition.Error(DiagnosticCatalog.ClassConditionSubjectNotIdentifier,
                "a class condition's subject " + ctx.Edition.Edition.Cite(
                    "must be identifier-1, not an expression or a literal (§1985:VI.6.3.1.2)",
                    "shall be identifier-1, not an expression or a literal (ISO §2023:8.8.4.4.2)"));
            return;
        }
        if (ClassConditionModel.Sr1Refusal(op) is { } why)
        {
            ctx.Edition.Error(DiagnosticCatalog.ClassConditionOperandClass,
                "a class condition's identifier-1 " + ctx.Edition.Edition.Cite(
                    $"must reference a data item whose usage is explicitly or implicitly DISPLAY, and shall not reference {why} (§1985:VI.6.3.1.2)",
                    $"shall not reference {why} (ISO §2023:8.8.4.4.3 SR1)"));
            return;
        }
        if (ClassConditionModel.For(kind) is not { } alt) return;
        // The operand's CATEGORY through THE ONE operand-category reader, and its USAGE off its item's OperandPic.
        // Both are the OPERAND's, never a raw Pic: a GROUP-USAGE BIT operand IS category boolean with as-if usage
        // bit (§2023:13.18.29.4 GR1a/b — raw Pic let `IF BIT-GROUP IS NUMERIC/ALPHABETIC` compile while the elementary
        // twin was rejected, kb/Work PB157's sweep), and a reference-modified slice has its ITEM's usage but the
        // category §2023:8.4.3.3.4 GR6 gives it — a numeric item's slice alphanumeric (national when the usage is national) — so
        // `IF NUM (1:2) IS ALPHABETIC` is not an SR4 violation and `IF NUM (1:2) IS NEAREST-TO-ZERO` IS an SR6
        // one (kb/Work PB823, whose renderer half reads the same reader).
        // ⛔ EVERY OPERAND SHAPE IS CLASSIFIED, NOT ONLY A DATA-ITEM REFERENCE (kb/Work PB1401). §2023:8.5.2.12 items
        // 3–7 make LINAGE-COUNTER, LINE-COUNTER, PAGE-COUNTER and every numeric / integer function a category-numeric
        // data item, and they bind as COMPUTED operands; the screen used to hand them a null category, so SR4–SR6
        // failed open over them and `IF FUNCTION UPPER-CASE(A) IS NEAREST-TO-ZERO` reached a renderer that has no
        // numeric description to test. The one reader already answers them (numeric for a register, the §2023:15.2
        // type for a function), and the renderer asks the same reader, so the two halves cannot disagree.
        PicCategory? category = IntrinsicResultType.OperandCategory(op);
        Usage? usage = op switch
        {
            BoundFieldOperand { Place: RefModPlace rm } => rm.Inner.Item.OperandPic?.Usage,
            BoundFieldOperand f => f.Place.Item.OperandPic?.Usage,
            // §2023:15.2 items 1–3: an alphanumeric function has "an implicit usage display", a boolean function "an
            // implicit usage bit", a national function "an implicit usage national"; items 4–5 give a numeric or
            // integer function none, and SR3's function sentence covers it by type below. The §2023:15.2 usage by type is
            // the ONE IntrinsicSig.ImplicitUsageOf (kb/Work PB3665), asked here as STRING SR1 and INSPECT SR2 ask it.
            BoundComputedOperand { Expr: BoundIntrinsicCall ic } => IntrinsicSig.ImplicitUsageOf(ic.ResultCategory),
            _ => null,
        };
        // A function the binder FOLDED (FUNCTION LENGTH (X5), a constant function) is still a function-identifier: the rule asks
        // the operand as written, and a folded one is BoundNumericLiteral { FunctionValue: true } (kb/Work PB5476, PB1398), a
        // numeric function by its type (§2023:15.2), so §1985:VI.6.3.1.2 GR5 refuses it as it refuses FUNCTION NUMVAL ("1").
        // The third lowering, FUNCTION LENGTH of a variable-length group, is BoundComputedOperand { FunctionValue: true, Expr: BoundBinary }
        // (IntrinsicBinder.VariableLengthGroupSum): the binder's FunctionValue statement is read, never the tree shape (kb/Work PB3678).
        bool function = op is BoundComputedOperand { Expr: BoundIntrinsicCall } or BoundComputedOperand { FunctionValue: true } or BoundNumericLiteral { FunctionValue: true };
        // The edition's rule set: §1985:VI.6.3.1.2 at COBOL-85, §2023:8.8.4.4.3 (worded so from the 2002 text) after.
        var rules = alt.RulesAt(ctx.Edition.DialectLevel);
        // §1985:VI.6.3.1.2's NUMERIC bar reads two more facts of the operand's own DESCRIPTION (kb/Work PB5122): an item
        // described as alphabetic, and a group holding an elementary item described with an operational sign.
        // ⛔ ALPHABETIC IS A CATEGORY OF THE OPERAND AS REFERENCED (kb/Work PB5881), read off the ONE operand classifier
        // (MoveTable16.SenderPosition: Table16Operand.Of(Place) for a data item), whose alphabetic rider keeps a
        // reference-modified alphabetic item alphabetic: the slice has "the same class and category as that defined for the
        // data item referenced by data-name-1" (§1985:IV.4.3.8.4.4 GR5; only numeric, numeric edited and alphanumeric
        // edited become alphanumeric), so `AB (1:2) NUMERIC` is refused as `AB NUMERIC` is. Read off the base item's
        // description (MoveTable16.OperandItem, null for a slice) it escaped COBOL6917.
        // A slice is never a GROUP (§1985:IV.4.3.8.4.4 GR5: "an elementary data item"), so the signed-group fact reads the one
        // operand-item reader, null for a slice. ⛔ A DESCRIPTION IS AN ATTRIBUTES QUESTION, never the identity half: a
        // no-THROUGH level-66 alias of a signed group has that group's attributes (§1985:VI.5.11.4 GR2) and a THROUGH alias is
        // a group item of its own (GR1), and asked of Place.DenotedItem both escaped COBOL6917 (kb/Work PB5120 review R1-1).
        // The group is walked only when the rule is asked.
        var described = MoveTable16.OperandItem(op);
        bool signedGroup = described is not null && ItemCategory.IsGroupItem(described)
            && Array.IndexOf(rules, ClassOperandRule.NumericNotAlphabeticOrSignedGroup1985) >= 0
            && DataItem.SubordinatesOf(described).Any(i => i.Pic is { Signed: true });
        var facts = new ClassOperandFacts(category, usage, function, MoveTable16.SenderPosition(op).IsAlphabetic, signedGroup);
        foreach (var rule in rules)
            if (ClassConditionModel.Violates(rule, facts))
            {
                var (code, clause, text) = ClassConditionModel.Wording(rule);
                ctx.Edition.Error(code, $"the {alt.Spelling} class condition over '{OperandName(op)}': {text} ({clause})");
                return;
            }
    }

    /// <summary>The operand's COBOL spelling for a class-condition diagnostic, or a neutral phrase for an
    /// operand that is not a data-item reference (a function result — §2023:8.8.4.4.3 SR3's second sentence).</summary>
    private static string OperandName(BoundOperand op) =>
        op is BoundFieldOperand f ? f.Place.Item.CobolName ?? "identifier-1" : "identifier-1";

    /// <summary>⛔ THE ONE class-condition body (ISO §2023:8.8.4.4), over an operand the CALLER names. TWO callers
    /// ask the same question about different spellings of the same condition: <see cref="BindComparison"/> for
    /// the written form <c>identifier-1 IS [NOT] class</c>, <see cref="BindPartialComparison"/> for
    /// §2023:14.9.13.3 SR5's "class condition without the identifier" (the EVALUATE selection subject's own class test
    /// reaches it through the latter). Extracted rather than copied because FIVE rules live in
    /// it — the §2023:8.8.4.4.3 operand screen, the SR2 LOCALE-alphabet refusal, the §2023:12.3.7 user-class membership
    /// and the §2023:8.8.4.4.4 GR3a coded-set class — and a second copy is five chances for the spellings to
    /// diverge. It WAS copied: <c>EvaluateBinder.SubjectAsCondition</c> carried its own kind decode over its
    /// own grammar rule, so the EVALUATE subject had no BOOLEAN, no class-name and no alphabet-name arm and
    /// offered an ALPHANUMERIC one the general format does not print (kb/Work PB590).
    /// <para><paramref name="operand"/> is a thunk so the operand is bound only on the arms that reach it: the
    /// LOCALE refusal reports a rule about the CLASS-NAME and must not also drag the operand's own diagnostics
    /// into the same statement.</para></summary>
    private BoundCondition BindClassConditionOn(Core.ClassConditionNameContext cls, bool not,
        System.Func<BoundOperand> operand, AbbrevCarry carry)
    {
        carry.Reset();   // a class condition is a complete simple condition — terminates the abbreviation
        // The §2023:8.8.4.4.2 alternatives this compiler offers, tagged by ClassConditionModel's own kind constants —
        // the table that also carries each alternative's §2023:8.8.4.4.3 operand rules, so a new alternative cannot
        // arrive here without arriving there.
        char? kind = cls.NUMERIC() is not null ? ClassConditionModel.Numeric
            : cls.ALPHABETIC() is not null ? ClassConditionModel.Alphabetic
            : cls.ALPHABETIC_UPPER() is not null ? ClassConditionModel.AlphabeticUpper
            : cls.ALPHABETIC_LOWER() is not null ? ClassConditionModel.AlphabeticLower
            : cls.BOOLEAN() is not null ? ClassConditionModel.Boolean
            // The seven COBOL-2014 numeric-content alternatives (§2023:8.8.4.4.4 GR3 g)–m); kb/Work PB225). Keywords
            // at 2014+ only — below that the spelling is a SPECIAL-NAMES class-name (the edition check below).
            : cls.FARTHEST_FROM_ZERO() is not null ? ClassConditionModel.FarthestFromZero
            : cls.FLOAT_INFINITY() is not null ? ClassConditionModel.FloatInfinity
            : cls.FLOAT_NOT_A_NUMBER() is not null ? ClassConditionModel.FloatNotANumber
            : cls.FLOAT_NOT_A_NUMBER_QUIET() is not null ? ClassConditionModel.FloatNotANumberQuiet
            : cls.FLOAT_NOT_A_NUMBER_SIGNALING() is not null ? ClassConditionModel.FloatNotANumberSignaling
            : cls.IN_ARITHMETIC_RANGE() is not null ? ClassConditionModel.InArithmeticRange
            : cls.NEAREST_TO_ZERO() is not null ? ClassConditionModel.NearestToZero
            : null;
        // ⛔ A KEYWORD ALTERNATIVE IS ITS KEYWORD ONLY WHERE §2023:8.9 RESERVES THE WORD (kb/Work PB655). BOOLEAN (2002)
        // and the seven 2014 words used to be unreachable here below their edition because the reservation gate
        // was a cobolWord PREDICATE and cobolWord comes first; the gate is token-level now, so a DECLARED class of
        // that spelling arrives as an IDENTIFIER, and a keyword token that still reaches this rule at an edition
        // where §2023:8.9 leaves the word free is an UNDECLARED class-name-1 / alphabet-name-1 reference — §2023:8.8.4.4.2
        // offers no other reading there. It falls to the name arms below and draws their §2023:8.4.2.1 COBOL1639
        // (`IF X IS BOOLEAN` at 85 used to compile clean for a moment on this branch — measured).
        string? userWord = cls.cobolWord()?.GetText();
        if (kind is not null && CobolNames.UpperFold(cls.Start.Text) is var kw
            && !Editions.ReservedWordSet.Default.RejectsAt(kw, ctx.Edition.Edition.Year))
        {
            kind = null;
            userWord = cls.Start.Text;
        }
        if (kind is { } k)
        {
            var opnd = operand();
            CheckClassConditionOperand(opnd, k);
            return new BoundClassCondition(opnd, k, not);
        }
        // Every other alternative is a user-defined word — the class condition's alphabet-name-1 / class-name-1.
        return BindUserWordClassCondition(cls, not, operand);
    }

    /// <summary>§2023:14.9.13.3 SR5's "class condition without the identifier" written as a BARE user-defined word
    /// (<c>EVALUATE WS-X WHEN MY-CLASS</c>) — the spelling the grammar cannot tell from identifier-2, because
    /// <c>evaluateWhenItem</c>'s <c>valueOperand</c> and <c>partialComparison</c>'s <c>classConditionName</c> both match
    /// one word. <see cref="AnalyzeBareOperand"/> has already resolved the word to a class-name or alphabet-name
    /// (<see cref="BareOperandForm.ClassName"/>); SR8 then splices the selection subject in, exactly as for the
    /// <c>IS</c>-led spelling, and the ONE user-word class body binds it (kb/Work PB843).</summary>
    public BoundCondition BindPartialClassName(Core.CobolWordContext word, PartialSubjectOperand subject) =>
        BindUserWordClassCondition(word, not: false, () => subject.Content);

    /// <summary>The §2023:8.8.4.4.2 alternatives that are USER-DEFINED WORDS — alphabet-name-1 and class-name-1 — over
    /// an operand the caller names. One body for the written <c>classConditionName</c> spelling and the bare EVALUATE
    /// object (kb/Work PB843), so the LOCALE refusal, the operand screens and the undeclared-name diagnostic
    /// cannot drift between them. <paramref name="written"/> is the word as written, one token: the class-name or alphabet-name
    /// it identifies through the symbol table is a §2023:8.3.2.2 use in that source element (kb/Work PB3153).</summary>
    private BoundCondition BindUserWordClassCondition(Antlr4.Runtime.ParserRuleContext written, bool not,
        System.Func<BoundOperand> operand)
    {
        string word = written.GetText();
        string wordWritten = WrittenSource.Of(written);
        // §2023:8.8.4.4.3 SR2 — "Alphabet-name-1 shall not reference an alphabet associated with a locale": a LOCALE
        // alphabet is a collating sequence, not a coded character set (Table 6), so it names no character set a
        // class condition could test membership of (kb/Work PB64 T5; the same rule family as §2023:12.3.7.3 SR16g/SR17d
        // — SpecialNamesBinder.IsLocaleAlphabet is the one predicate, over BOTH classes of alphabet).
        if (ctx.Data.SpecialNames.IsLocaleAlphabet(word))
        {
            ctx.Edition.Error(DiagnosticCatalog.LocaleAlphabetNotACharacterSet, $"class condition '{wordWritten}': "
                + "alphabet-name-1 shall not reference an alphabet associated with a locale (ISO §2023:8.8.4.4.3 SR2) — "
                + "an ALPHABET … IS LOCALE defines a collating sequence, not a coded character set (§2023:12.3.7.4 GR7 Table 6)");
            return Refused($"class condition '{wordWritten}'");
        }
        // A SPECIAL-NAMES user-defined class (§2023:12.3.7): membership over the expanded character set.
        if (ctx.Symbols.Identify(written, NameClasses.ClassName, report: true)?.Symbol is { } userClass)
        {
            var opnd = operand();
            CheckClassConditionOperand(opnd, ClassConditionModel.ClassName);   // SR3 + SR4 name class-name-1
            return new BoundUserClassCondition(opnd, userClass.Members, not);
        }
        // An ALPHABET-NAME class (§2023:8.8.4.4.4 GR3 a — kb/Work PB109): membership of the CODED CHARACTER SET the
        // alphabet identifies (the LOCALE refusal above already took Table 6's blank row). It used to fall to the
        // loud staged BoundConditionError.
        if ((ctx.Symbols.Identify(written, NameClasses.Alphabet, report: true)?.Symbol
                ?? ctx.Symbols.Identify(written, NameClasses.NationalAlphabet, report: true)?.Symbol)?.CodedSet is { } set)
        {
            // ISO/IEC 1989:2002 Annex F.2 item 16: "The content of a data item can be tested against the coded
            // character set named as alphabet-name" — a COBOL-2002 introduction (class-condition-alphabet-name-2002;
            // kb/Work PB4305). The gate stands at the alphabet-name's own word, not at the enclosing IF / WHEN
            // statement (kb/Work PB4485).
            using (ctx.Edition.At(written))
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.ClassConditionAlphabetName2002,
                    $"the class condition testing the alphabet-name '{wordWritten}'");
            var opnd = operand();
            // ⛔ ITS OWN KIND, NOT THE CLASS-NAME'S. SR3 names alphabet-name-1 beside class-name-1, but SR4 —
            // "ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, or class-name-1 shall not be specified if the
            // category … is boolean, numeric, or numeric-edited" — does NOT, so sharing the class-name kind
            // would reject `IF NUM-ITEM IS SOME-ALPHABET`, which the standard admits.
            CheckClassConditionOperand(opnd, ClassConditionModel.AlphabetName);
            string setKind = set.Phrase switch
            {
                "STANDARD-1" or "STANDARD-2" => "Ascii",
                "UCS-4" or "UTF-8" => "ScalarValues",
                _ => "AllNative",   // NATIVE / UTF-16 / a literal phrase — GR7 k4's total set
            };
            return new BoundCodedSetClassCondition(opnd, setKind, not);
        }
        // ⛔ A NAME THAT DECLARES NOTHING IS A BIND ERROR, NOT A RUN-TIME ONE. §2023:8.8.4.4.2 offers exactly two
        // user-defined words here — alphabet-name-1 and class-name-1 — and both arms above have refused this
        // spelling, so it identifies no resource: ISO §2023:8.4.2.1, "In order to use a resource, a statement shall
        // contain a reference that uniquely identifies that resource". That is COBOL1639's OWN rule, and
        // this is one more site of it rather than a new code.
        // ⛔ IT USED TO FALL TO BoundConditionError, which is the SILENT-COMPILE / LOUD-RUNTIME staging:
        // `IF X IS NOSUCHCLASS` compiled with zero diagnostics and aborted with
        // NotImplementedCobolFeatureException "class condition 'NOSUCHCLASS'". Measured on this worktree
        // before the change, at 2023 and (for the COBOL-85 spelling of BOOLEAN, which is an ordinary user word
        // below 2002) at 85.
        ctx.Edition.Error(DiagnosticCatalog.UndefinedReference, $"class condition '{wordWritten}': the word names "
            + "neither an alphabet-name nor a class-name declared in the SPECIAL-NAMES paragraph — the class "
            + $"condition's only user-defined-word alternatives (ISO §2023:8.8.4.4.2; {ctx.Edition.Edition.QuotedDash()})");
        return Refused($"class condition '{wordWritten}'");
    }

    /// <summary>⛔ THE ONE sign-condition body (ISO §2023:8.8.4.7), over an operand node the CALLER names — the written
    /// form's own <c>comparisonOperand</c>, or (§2023:14.9.13.3 SR5's "sign condition without the identifier, or a sign
    /// condition without the arithmetic expression") the EVALUATE selection subject. Both of SR5's phrasings name
    /// the SAME elided position — §2023:8.8.4.7.2's format offers identifier-1 or arithmetic-expression-1 there — so
    /// they are one alternative here, not two.</summary>
    private BoundCondition BindSignConditionOn(char kind, bool not, Core.ValueOperandContext? operand, AbbrevCarry carry)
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

    private BoundCondition BindComparison(Core.ComparisonExpressionContext cmp, AbbrevCarry carry)
    {
        var operands = cmp.comparisonOperand();
        bool not = cmp.NOT() is not null;

        if (cmp.classConditionName() is { } cls)
            return BindClassConditionOn(cls, not, () => ComparisonOperand(operands[0]), carry);

        if (cmp.OMITTED() is not null)
        {
            carry.Reset();
            // §2023:8.8.4.8 (kb/Work PB133 wave C; the method arm kb/Work PB757): "data-name-1 IS [NOT] OMITTED" —
            // SR1: data-name-1 shall be a formal parameter defined in the source element in which this condition
            // is specified. Inside a METHOD that element is the method (§2023:14.9.23.4 GR9 — the condition "shall
            // be true in the invoked method"), so its own formals are the ones searched, never the containing
            // unit's; elsewhere the program/function formals are. Either way the test renders the formal's ONE
            // presence fact (OmittedProbe): spelled, trailing and GR1c-transitive omission all arrive there.
            string fname = operands.Length >= 1 ? WrittenSource.Of(operands[0]).Trim() : "";
            OmittedProbe? formal = operands.Length >= 1 ? ctx.Symbols.FormalSpelled(operands[0], ctx.CurrentMethodScope?.Formals) : null;
            if (formal is null)
            {
                ctx.Edition.Error(DiagnosticCatalog.OmittedConditionOperand,
                    $"omitted-argument condition '{fname} IS OMITTED': data-name-1 shall be a formal parameter "
                    + "defined in the source element in which this condition is specified (ISO §2023:8.8.4.8.3 SR1)");
                return Refused($"omitted-argument condition '{fname}'");
            }
            return new BoundOmittedCondition(formal, not);
        }

        if (cmp.POSITIVE() is not null || cmp.NEGATIVE() is not null || cmp.ZERO() is not null)
        {
            // An address-identifier is class pointer (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1), never the "single
            // numeric data item … or any form of arithmetic expression" §2023:8.8.4.7.3 SR1 admits (kb/Work PB1021).
            if (operands[0].addressIdentifier() is { } signAddr)
            {
                carry.Reset();
                ctx.Edition.Error(DiagnosticCatalog.OperandIsNotACondition,
                    $"'{WrittenSource.Of(signAddr)}' is an address-identifier — a data item of class pointer "
                    + "(ISO §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1) — and a sign condition's operand shall be \"any single "
                    + "numeric data item described with a usage other than a standard floating-point usage, or any "
                    + "form of arithmetic expression\" (ISO §2023:8.8.4.7.3 SR1)");
                return Refused($"sign condition over '{WrittenSource.Of(signAddr)}'");
            }
            var written = BindSignConditionOn(cmp.POSITIVE() is not null ? 'P' : cmp.NEGATIVE() is not null ? 'N' : 'Z',
                not, operands[0].valueOperand(), carry);
            // §1985:VI.6.3.1.5 — asked of the sign condition as WRITTEN (an EVALUATE subject spliced into one is the EVALUATE's).
            if (written is BoundSignCondition sign) ctx.Validation.CheckSignConditionHasVariable(sign.Expr);
            return written;
        }


        if (cmp.comparisonOperator() is { } opCtx && operands.Length >= 2)
        {
            // A fully-stated relation establishes the subject + operator for any following abbreviated relation in the
            // sequence (ISO §2023:8.8.4.12.4 GR1 — "the last preceding stated subject … and the last stated operator").
            BoundOperand subject = ComparisonOperand(operands[0]);
            string op = BoundOperatorOf(RelationalOperators.Of(opCtx));
            carry.Subject = subject;
            carry.SubjectNode = operands[0].valueOperand();
            carry.Op = op;
            BoundOperand right = ComparisonOperand(operands[1]);
            // §2023:8.8.4.12.3 SR1 is decided HERE, on the relation's operand class, where the carry is seeded (PB1391).
            carry.BooleanRelation = IsBooleanClassOperand(subject) || IsBooleanClassOperand(right);
            // ⛔ THE OBJECT-REFERENCE (§2023:8.8.4.2.2 Format 3 / §2023:8.8.4.2.3 SR5) AND DATA-POINTER (§2023:8.8.4.2.16) BANDS USED TO BE
            // WRITTEN HERE, in the relation arm, ABOVE the checkpoint (kb/Work PB399). They are now in
            // StatementValidation.CheckRelationalOperands, beside the class-boolean and strongly-typed-group
            // rules of the same §2023:8.8.4.2 band, because a rule about what may be COMPARED belongs to the ONE
            // BoundRelational construction site and not to one of its callers: §2023:14.9.13.3 SR7a makes an EVALUATE
            // pair's objects "valid operands for comparison … in accordance with 8.8.4.2", and
            // written here the bands screened `IF P >= Q` and said nothing about `EVALUATE P WHEN Q THRU R` or
            // `EVALUATE P WHEN X` — the second of which reached the BACKEND and failed as a raw C# CS1503.
            // SEARCH WHEN, PERFORM UNTIL and the abbreviated-relation path had the same hole. The class-boolean band
            // (COBOL5995) is the checkpoint's too, for a boolean-expression relation as for this one (kb/Work PB6330).
            return WrittenRelational(subject, op, right);
        }

        // A bare single operand — resolve as a sole-operand condition (88 / switch / simple-boolean / abbreviated).
        if (operands.Length == 1)
        {
            // A bare address-identifier is the OBJECT of an abbreviated relation (§2023:8.8.4.12) when a subject and
            // operator are carried, an abbreviation §2023:8.8.4.12.3 SR1 refuses after a boolean relation, and otherwise no
            // condition at all (§2023:8.8.4.2.1) — kb/Work PB1021, PB4707.
            if (operands[0].addressIdentifier() is { } bareAddr)
            {
                switch (BareObjectRoleOf(carry))
                {
                    case BareObjectRole.AbbreviationAfterBooleanRelation:
                        return RefuseAbbreviationAfterBooleanRelation(WrittenSource.Of(bareAddr), () => ComparisonOperand(operands[0]));
                    case BareObjectRole.NotACondition:
                        carry.Reset();
                        ReportAddressIdentifierAsCondition(bareAddr);
                        return Refused($"condition '{WrittenSource.Of(bareAddr)}'");
                }
            }
            return BindSoleOperandCondition(operands[0].valueOperand(), () => ComparisonOperand(operands[0]), carry);
        }

        return Refused($"condition '{WrittenSource.Of(cmp)}'");
    }

    /// <summary>The ONE report of a bare address-identifier written where a condition is (COBOL2318, kb/Work PB1021):
    /// <see cref="BindComparison"/>'s, and the standalone walk of a refused or surplus EVALUATE object's
    /// (kb/Work PB4627).</summary>
    private void ReportAddressIdentifierAsCondition(Core.AddressIdentifierContext address) =>
        ReportNotACondition(WrittenSource.Of(address), "an address-identifier — a data item of class "
            + "pointer (ISO §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1)");

    /// <summary>A bare single operand is either a level-88 condition-name (a complete simple condition —
    /// terminates the abbreviation), a switch-status condition-name (§2023:8.8.4.6), a SIMPLE BOOLEAN CONDITION over
    /// a length-1 boolean item/literal (§2023:8.8.4.3), or — within an abbreviated sequence — a relation with BOTH
    /// subject and operator omitted (§2023:8.8.4.12; the trailing C in `A = B AND C` ≡ `A = C`). A condition-name
    /// takes precedence. Shared by the generic path and the boolean-alt unwrap (a B-op-free bare operand).</summary>
    private BoundCondition BindSoleOperandCondition(Core.ValueOperandContext? vo, System.Func<BoundOperand> bindOperand, AbbrevCarry carry)
    {
        // §2023:14.9.13.3 SR5/SR8 — under a partial-expression rewrite the LEFTMOST leaf may be the bare class-name /
        // alphabet-name of "a class condition without the identifier" (LeadingBareClassWord); the selection
        // subject is spliced in as its identifier, exactly as partialComparison's `IS? NOT? classConditionName` does.
        if (carry.PartialSubject is { } ps && BareClassWord(vo) is { } classWord)
        {
            carry.PartialSubject = null;
            carry.Reset();
            return BindUserWordClassCondition(classWord, not: false, () => ps.Content);
        }
        if (BareOperandAsCondition(vo) is { } sole)
        {
            carry.Reset();
            return sole;
        }
        // A bare object after a boolean relation would be an abbreviation (§2023:8.8.4.12.1 SR2), which SR1 forbids.
        return BareObjectRoleOf(carry) switch
        {
            BareObjectRole.AbbreviationAfterBooleanRelation =>
                RefuseAbbreviationAfterBooleanRelation(vo is null ? "operand" : WrittenSource.Of(vo), bindOperand),
            BareObjectRole.ObjectOfRelation => BindObjectOfRelation(vo, bindOperand, carry),
            _ => RefuseNonCondition(vo),
        };
    }

    /// <summary>A bare operand written as the object of a relation whose subject AND operator are omitted (§2023:8.8.4.12.4 GR1:
    /// <c>A = B AND C</c> is <c>A = C</c>): the carried subject and operator, and the written subject recorded against the object
    /// (<see cref="RecordInsertedSubject"/>).</summary>
    private BoundCondition BindObjectOfRelation(Core.ValueOperandContext? vo, System.Func<BoundOperand> bindOperand, AbbrevCarry carry)
    {
        var bound = WrittenRelational(carry.Subject!, carry.Op!, bindOperand());
        RecordInsertedSubject(vo, carry);
        return bound;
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
    private BoundConditionError RefuseNonCondition(Core.ValueOperandContext? vo)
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
        if (vo is not null && IsBooleanValueOperand(vo)) return BooleanAnalysis(BindBoolOperandValue(vo));
        return default;   // BareOperandForm.Value
    }

    /// <summary>The <see cref="BareOperandForm.Boolean"/> analysis of an already-bound boolean expression, carrying
    /// its §2023:8.8.2 rules 9/10 result length — the ONE construction, shared by a bare boolean operand
    /// (<see cref="AnalyzeBareOperand"/>) and an operator-bearing boolean expression
    /// (<see cref="AnalyzeBooleanExpression"/>), so §2023:14.9.13.3 SR6's "results in one boolean character" is asked of
    /// both through the same number.</summary>
    private static BareOperandAnalysis BooleanAnalysis(BoundBoolExpr b) =>
        new(BareOperandForm.Boolean, null, b, BoolResultLength(b));

    /// <summary>⛔ THE ONE ANALYSIS OF A <c>booleanExpression</c> WRITTEN AS A SELECTION OPERAND (kb/Work PB1412) —
    /// the EVALUATE subject <c>boolean-expression-1</c> and object <c>boolean-expression-2</c> of ISO §2023:14.9.13.2.
    /// An expression that carries a boolean operator is a <see cref="BareOperandForm.Boolean"/> operand whose bound
    /// tree and result length are held for Table 15 and §2023:14.9.13.3 SR6, exactly as a bare boolean item's are; the
    /// grammar's <c>{boolExprAhead()}?</c> gate can also take an OPERATOR-FREE one (<c>(B"1")</c>), which reduces to
    /// its bare operand and is analysed as that operand — the relation channel's own reading
    /// (<see cref="BindBoolOrValueOperand"/>).</summary>
    public BareOperandAnalysis AnalyzeBooleanExpression(Core.BooleanExpressionContext be) =>
        OperatorBearing(be) is not null ? BooleanAnalysis(BindBoolExpr(be)) : AnalyzeBareOperand(BareOperandOf(be));

    /// <summary>The boolean expression when it carries a boolean operator — a GENUINE boolean expression — else null
    /// (a bare operand parsed through the <c>booleanExpression</c> rule). The ONE discriminator
    /// <see cref="BindBoolOrValueOperand"/> and EVALUATE's selection operands both ask.</summary>
    internal static Core.BooleanExpressionContext? OperatorBearing(Core.BooleanExpressionContext? be) =>
        be is not null && HasBoolOp(be) ? be : null;

    /// <summary>The bare operand a boolean-expression node reduces to when it carries NO boolean operator, else null
    /// — <see cref="OperatorBearing"/>'s complement, over <see cref="UnwrapBareBool"/>.</summary>
    internal static Core.ValueOperandContext? BareOperandOf(Core.BooleanExpressionContext? be) =>
        be is not null && !HasBoolOp(be) ? UnwrapBareBool(be) : null;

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
        BareOperandForm.Boolean => BindSimpleBooleanCondition(a.Boolean!),
        _ => null,
    };

    /// <summary>ISO §2023:8.8.2 rules 9 and 10 — the number of boolean positions the RESULT of a boolean expression
    /// occupies: r10 "a boolean value whose length shall be the number of boolean positions of the larger item
    /// referenced in that operation", r9 the shift's "the number of boolean positions of the first item
    /// referenced". <see langword="null"/> when the length is POSITIONLESS (figurative ZERO / <c>ALL B"…"</c>,
    /// which materialize to the sibling's length — §2023:8.3.3.6.4 GR4) or is not statically known (a boolean
    /// function whose length argument is a run-time value).
    /// <para>This is the length §2023:14.9.13.3 SR6 turns on ("a boolean expression that results in one boolean
    /// character"). It is a SIBLING of <see cref="Gr3Width"/>, not the same function: GR3's COMPUTE store width
    /// counts ITEMS only and gives a literal 0, while a boolean literal's own length is exactly what SR6 needs
    /// (<c>EVALUATE TRUE WHEN B"1"</c> vs <c>WHEN B"01"</c> differ on it, and the difference is a Table-15
    /// verdict).</para></summary>
    internal static int? BoolResultLength(BoundBoolExpr e) => e switch
    {
        BoundBoolLiteral l => l.Bits.Length,
        BoundBoolRef r => StaticBoolRefLength(r),              // null for a run-time-length slice (kb/Work PB589)
        BoundBoolNot n => BoolResultLength(n.Operand),
        BoundBoolShift s => BoolResultLength(s.Operand),      // r9 — the FIRST item's positions
        BoundBoolBinary b => LargerOf(BoolResultLength(b.Left), BoolResultLength(b.Right)),   // r10
        BoundBoolCall c => StaticBoolCallWidth(c),
        BoundBoolAll => null,                                  // positionless (§2023:8.3.3.6.4 GR4)
        _ => null,                                             // error nodes already reported
    };

    /// <summary>r10's "the larger item referenced" with a positionless operand contributing nothing.</summary>
    private static int? LargerOf(int? a, int? b) => a is null ? b : b is null ? a : System.Math.Max(a.Value, b.Value);

    /// <summary>A relation CONDITION as the program wrote it — IF, PERFORM UNTIL, SEARCH WHEN, a boolean relation, an
    /// abbreviated relation's inserted subject, an EVALUATE partial-expression's spliced subject (§2023:14.9.13.3 SR8). Asks
    /// the one rule that is about a written condition and not about a compared pair — ISO §2023:8.8.4.2.1's "at least one
    /// reference to an operand that is not a literal" (<see cref="StatementValidation.CheckRelationHasNonLiteralOperand"/>,
    /// kb/Work PB1470), of the operands as WRITTEN (an EVALUATE subject's intermediate reads through to the operand it
    /// holds) — then builds the node through <see cref="CheckedRelational"/>. EVALUATE's subject/object pairs and
    /// ranges reach <see cref="CheckedRelational"/> directly: §2023:14.9.13.3 SR10's Table 15 governs them.</summary>
    private BoundCondition WrittenRelational(BoundOperand left, string op, BoundOperand right)
    {
        ctx.Validation.CheckRelationHasNonLiteralOperand(Written(left), Written(right));
        return CheckedRelational(left, op, right);
    }

    /// <summary>The ONE <see cref="BoundRelational"/> construction checkpoint — the §2023:8.8.4.2.2 boolean
    /// relation rules ride every site (IF / EVALUATE pairing + ranges / PERFORM UNTIL / SEARCH): a boolean
    /// operand compares only with another boolean operand (§2023:8.8.4.2.3 SR2/SR3, Format 1, exclude class boolean from
    /// the general relation — a class mix is COBOL5995) and only for [in]equality (Format 2 — an ordering operator
    /// on boolean operands is COBOL5995; an EVALUATE THRU range over a boolean subject trips the same check,
    /// §2023:14.9.13.3 SR4). Figurative ZERO is boolean zeros by context (§2023:8.3.3.6.4 GR4); every other figurative
    /// against a boolean operand is non-boolean.</summary>
    public BoundCondition CheckedRelational(BoundOperand left, string op, BoundOperand right)
    {
        // The edition-invariant §2023:8.8.4.2.2 / §2023:8.8.4.2.3 SR band (class-boolean comparability + the
        // strongly-typed-group rules) is the ONE StatementValidation home (10t/3 — the 10o deviation-(b)
        // pure-lift discharged); the node is always built (a PURE emission check, no verdict).
        ctx.Validation.CheckRelationalOperands(Written(left), op, Written(right));
        // ⛔ WHICH COMPARISON THE PAIR IS, asked of the ONE classifier the screens above also ask (kb/Work PB1469):
        // two same-type strongly-typed groups compare ELEMENT BY ELEMENT (ISO §2023:8.8.4.2.12), which is lowered here
        // to the relations between their elementary items — never the whole-group image a Flat pair compares.
        if (RelationPair.Classify(left, right) is RelationPairShape.StrongElementOrder
            && left is BoundFieldOperand { Place: var lp } && right is BoundFieldOperand { Place: var rp })
        {
            if (_strongGroups.Lower(lp, rp, op, out string? unbuilt) is { } elementOrder) return elementOrder;
            ctx.Edition.Error(DiagnosticCatalog.StrongGroupComparisonMember, $"the comparison of the strongly-typed "
                + $"groups '{lp.Item.CobolName}' and '{rp.Item.CobolName}' reaches {unbuilt}, which this "
                + "implementation cannot yet compare element by element (ISO §2023:8.8.4.2.12)");
            return Refused($"strongly-typed group comparison over {unbuilt}");
        }
        return new BoundRelational(left, op, right);
    }

    /// <summary>The OTHER comparison node's construction, through the SAME checkpoint (kb/Work PB1468). An EVALUATE
    /// THROUGH range lowers to <see cref="BoundRangeMembership"/> instead of the inclusive
    /// <see cref="CheckedRelational"/> pair when it carries an IN alphabet-name or EC-RANGE-INVALID checking — but it
    /// is still §2023:14.9.13.4 GR4a 5.'s "selection-subject &gt;= left-part AND selection-subject &lt;= right-part", so
    /// every §2023:8.8.4.2 operand rule is owed to both of those relations. Built anywhere else, the node skipped the
    /// checkpoint: `EVALUATE NB WHEN "0001" THRU "0020" IN AL` (NB COMP) and `EVALUATE I1 WHEN "1" THRU "5" IN AL`
    /// (I1 an index-name) compiled clean while the identical ranges without the phrase were refused.</summary>
    public BoundCondition CheckedRangeMembership(BoundOperand subject, BoundOperand lo, BoundOperand hi, bool checkInvalid,
        RangeCollationId? collation)
    {
        ctx.Validation.CheckRelationalOperands(Written(subject), ">=", lo);
        ctx.Validation.CheckRelationalOperands(Written(subject), "<=", hi);
        return new BoundRangeMembership(subject, lo, hi, CheckInvalid: checkInvalid, Collation: collation);
    }

    /// <summary>The operand each implementor's intermediate result item stands for (§2023:14.9.13.4 GR3's EVALUATE subject
    /// value — <c>EvaluateSubjectBinder.BindSubjectValue</c>), keyed by the intermediate operand INSTANCE the statement's
    /// pairs all share. ⛔ THE §2023:8.8.4.2 OPERAND RULES ARE ABOUT THE OPERAND THE PROGRAMMER WROTE, the principle
    /// <c>SendingValueTemp.Materialize</c> states for its own store: re-running them against the intermediate judges a
    /// description the implementor chose. An index-name subject's intermediate is a numeric item, so without this
    /// `EVALUATE I1 WHEN I2 WHEN IDA` — two §2023:8.8.4.2.13 pairs — was refused as numeric-against-index (kb/Work
    /// PB1468). The EMITTED node keeps the intermediate; only the checkpoint reads through.</summary>
    private readonly Dictionary<BoundOperand, BoundOperand> _writtenOperand = new(ReferenceEqualityComparer.Instance);

    /// <summary>Record that <paramref name="intermediate"/> holds the value of the written <paramref name="written"/>.</summary>
    public void RecordIntermediate(BoundOperand intermediate, BoundOperand written) => _writtenOperand[intermediate] = written;

    /// <summary>The operand as written: <paramref name="o"/> itself unless it is a recorded intermediate.</summary>
    private BoundOperand Written(BoundOperand o) => _writtenOperand.TryGetValue(o, out var w) ? w : o;

    /// <summary>The §2023:8.8.4.2.12 element-order lowering (kb/Work PB1469) — per unit, stateless beyond the context.</summary>
    private readonly StrongGroupComparison _strongGroups = new(ctx);

    /// <summary>The numeric expression an already-bound selection-subject VALUE supplies as a sign-condition
    /// operand (§2023:8.8.4.7.3 SR1 — "any single numeric data item … or any form of arithmetic expression"), or null
    /// when the value has no such operand (the caller then takes the SR1 diagnostic path). ⛔ A DATA ITEM IS JUDGED BY
    /// THE ONE OPERAND SCREEN the written <c>IF X IS POSITIVE</c> asks (<see cref="ExpressionBinder.ScreenPlaceOperand"/>),
    /// over the operand AS WRITTEN (<see cref="Written"/> — an intermediate result item is the implementor's device,
    /// kb/Work PB1468), never by the item's declared category alone: a reference-modified numeric subject is class
    /// alphanumeric (§2023:8.4.3.3.4 GR6) and an index data item is no arithmetic operand (§2023:13.18.60.3 SR10), and
    /// the category test accepted both (kb/Work PB6329).</summary>
    private BoundExpr? SignOperandOf(BoundOperand value, Core.ValueOperandContext? node)
    {
        // An INDEX-NAME subject (§2023:13.18.38.3 SR7): the written IF IX IS POSITIVE refuses it as an arithmetic
        // operand, so the splice does too, through the same screen (kb/Work PB6329, review R1-1). The subject is the
        // written operand itself on the single-use path, or the operand an intermediate stands for (Written) when
        // §2023:14.9.13.4 GR3 materialized one (two or more uses, or one use in a later arm).
        var writtenValue = value is BoundFieldOperand fv ? Written(fv) : value;
        if (writtenValue is BoundComputedOperand { Expr: BoundIndexRef ix } && SoleDataReference(node?.arithmeticExpression()) is { } ixRef)
        {
            using var __ = ctx.Edition.At(node);
            var screenedIx = host.Expr.ScreenIndexNameSignOperand(ix, ixRef);
            return value is BoundFieldOperand ixField ? new BoundNumRef(ixField.Place) : screenedIx;
        }
        if (value is not BoundFieldOperand field) return SignOperandOfComputed(value);
        if (Written(field) is not BoundFieldOperand written)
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
    private bool IsFormat2FloatSign(Core.ValueOperandContext? operand) =>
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

    /// <summary>Bind a comparison operand: a non-numeric literal, a sole data reference, or a numeric expression.</summary>
    /// <para>⛔ AN ADDRESS-IDENTIFIER IS A RELATION OPERAND (kb/Work PB1021): §2023:8.8.4.2.2 Format 3 prints
    /// identifier-3 / identifier-4, §2023:8.4.3.1.2 identifier FORMAT 9 is an identifier, and §2023:8.4.3.11.4 GR1 /
    /// §2023:8.4.3.13.4 GR1 make it "a unique data item of class pointer" — so it binds through the ONE
    /// address-identifier binder into a <see cref="BoundAddressOperand"/>, and the §2023:8.8.4.2.3 SR5 band
    /// (<c>StatementValidation.CheckRelationalOperands</c>) screens its class and category like any pointer
    /// operand. A refused operand has been reported by that binder.</para>
    private BoundOperand ComparisonOperand(Core.ComparisonOperandContext operand) =>
        operand.addressIdentifier() is { } ai
            ? host.Ptr.AddressIdentifierOperand(ai, "a relation condition")
            : ComparisonOperandOf(operand.valueOperand());

    /// <summary>⛔ A BOOLEAN OPERAND ENCLOSED IN PARENTHESES, as a relation or EVALUATE operand (kb/Work PB1464):
    /// §2023:8.8.2 lists "a boolean expression enclosed in parentheses" as a boolean expression, so <c>(BW)</c> — or a
    /// parenthesized boolean function — IS the boolean operand it encloses, in the boolean relation of §2023:8.8.4.2.2
    /// Format 2. It used to be read as the arithmetic expression the grammar's parenthesized primary spells, and
    /// `IF (BW) = BZ` drew COBOL0844 "not a numeric operand". An enclosed NON-boolean
    /// operand stays an arithmetic expression (§2023:8.8.1.1), and null says so. The ONE reading both operand binders
    /// ask (ComparisonOperandOf and EVALUATE's BindValueOperand answer one question, kb/Work PB224).</summary>
    internal BoundOperand? EnclosedBooleanOperand(Core.ValueOperandContext? vo)
    {
        if (vo?.arithmeticExpression() is not { } whole || ConditionOperandExpression(vo) is not { } enclosed
            || ReferenceEquals(whole, enclosed) || !IsBooleanValueOperand(vo))
            return null;
        // ExpressionAsWritten: the enclosed item's own operand carries no trace of the parentheses (kb/Work PB4763).
        return SoleDataRef(enclosed) is { } enclosedRef ? host.Expr.FieldOperand(enclosedRef) with { ExpressionAsWritten = true }
            : new BoundBoolOperand(BindBoolOperandValue(vo)) { ExpressionAsWritten = true };
    }

    /// <summary>Bind a <c>valueOperand</c> as a comparison operand: the ONE body of <see cref="ComparisonOperand"/>,
    /// the boolean-alt unwrap path, and EVALUATE's subject and object operands (<c>EvaluateOperands.BindValueOperand</c>,
    /// whose pair §2023:14.9.13.4 GR4a.6 "is considered to be a conditional expression" of the form
    /// <c>selection-subject = selection-object</c>). The EVALUATE binder used to keep an
    /// arm-for-arm copy of this dispatch (kb/Work PB224 aligned its order by hand); kb/Work PB1935 found both copies
    /// mapping a parenthesized operand to the item it encloses, and the copy is now this call. <paramref name="role"/>
    /// names the operand in the refusal of a shape no arm reads.</summary>
    internal BoundOperand ComparisonOperandOf(Core.ValueOperandContext? vo, string role = "comparison operand")
    {
        // §2023:8.8.3.3 GR3: a concatenation expression folds to (and compares as) the equivalent single literal.
        // Through the ONE literal mapping. ⛔ THIS was the copy that lacked the hexadecimal arm, so
        // `IF A = X"6162"` — conforming source, since §2023:8.8.4.2.1 bars only a relation whose operands are BOTH
        // literals (the "§8.8.4.1.1" this used to cite is a phantom clause — kb/Work PB182; the rule is the
        // clause's UNNUMBERED closing sentence, so the citation is bare — never "r13", which is "Two compatible
        // variable-length groups" and which cite.py's rule_path nonetheless prints, kb/Work PB222) and
        // §2023:8.3.3.2 Format 2 makes X"…" an alphanumeric literal — fell past every arm here and staged loud as
        // "comparison operand" at run time, while the SAME literal worked in a MOVE (DA3).
        // §2023:8.4.3.10.3 SR1: a relation condition is a context NULL may occupy — the checkpoint's §2023:8.8.4.2.3 SR5
        // band then decides it against the other operand (pointer / object / message-tag only, COBOL0869).
        if (host.Expr.NullAdmittingOperand(vo?.nonNumericLiteral()) is { } litOp) return litOp;
        if (EnclosedBooleanOperand(vo) is { } enclosedBoolean) return enclosedBoolean;
        if (vo?.arithmeticExpression() is { } expr)
            return SoleDataRef(expr) is { } dref ? host.Expr.FieldOperand(dref)
                // ⛔ THE SOLE-FUNCTION SHORT-CIRCUIT (kb/Work PB172), the fourth member of the family above and
                // the one whose absence made the §2023:8.8.1.1 intrinsic screen unwidenable. §2023:15.2 gives a function
                // "the class and category" of its result and says it "may be used anywhere a sending data item
                // of that class and category may be specified", so a SOLE alphanumeric function is a legal
                // §2023:8.8.4.2.1 relation operand — `IF FUNCTION LOWER-CASE(X) = Y`, six NIST IF-suite programs.
                // Reaching it through the expression spine instead handed it to BindPrimary's arithmetic screen,
                // which is why PB155's widening had to be reverted. A PARENTHESIZED form is deliberately NOT
                // short-circuited: `(FUNCTION LOWER-CASE(X))` is "an arithmetic expression enclosed in
                // parentheses" (§2023:8.8.1.1) and the single-child descent gives that for free.
                : SoleFunctionCall(expr) is { } sfc
                    ? IntrinsicBinder.OperandOf(host.Intrinsic.BindIntrinsic(sfc), functionValue: true)
                // Its §2023:8.4.3.1.2 Format-4 twin (kb/Work PB1142): a SOLE inline method invocation "references a
                // temporary data item with the same class, category, and content as the temp-identifier" (ISO
                // §2023:8.4.3.4.4 GR1), so an alphanumeric-returning one is a legal relation operand exactly as a sole
                // alphanumeric function is. The expression spine's §2023:8.8.1.1 screen now reads an invocation's class
                // too, so the sole form must be short-circuited here for the same reason PB172 gave the function.
                // An object-view and SELF ride the same reduction (kb/Work PB1425): §2023:8.8.4.2.15, "An operand of class
                // object may be compared with another operand of class object" — `IF O = SELF`, `IF U AS C = D`.
                : SoleOoIdentifier(expr) is { } soi ? host.Oo.OoIdentifierOperand(soi)
                // A sole numeric LITERAL stays a literal operand — against an alphanumeric/group operand it
                // participates as its WRITTEN character form, leading zeros intact (ISO §2023:8.8.4.2.1), which a
                // computed wrapper would lose.
                : SoleNumLiteral(expr) is { } lit ? host.Expr.NumericLiteralOperand(lit)
                : CompoundOperand(expr);
        return BoundOperandError.Refused(ctx.Edition, role);
    }

    /// <summary>⛔ A COMPOUND RELATION OR EVALUATE OPERAND IS AN ARITHMETIC EXPRESSION, NEVER THE ITEM OR LITERAL IT
    /// ENCLOSES (kb/Work PB1935). Every sole shape — a data reference, a function-identifier, an OO identifier, a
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
    /// §2023:8.8.1.1 operand screen, so no index-name or index data item is inside it (kb/Work PB2018).</summary>
    internal BoundOperand CompoundOperand(Core.ArithmeticExpressionContext expr) =>
        host.Expr.BindExpr(expr) switch
        {
            BoundExprError err => BoundOperandError.Carry(err.Feature, err.IsUnbuilt),
            var e => new BoundComputedOperand(e) { ExpressionAsWritten = true },
        };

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


    // ── Helpers ─────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The spelling a relation takes in the bound tree: the comparison <see cref="BoundRelational.Op"/> and
    /// <see cref="BoundKeyedStart.Op"/> carry (the tolerated L9 leak of DESIGN-backend-abstraction §1.3: a C# operator on
    /// the bound tree). The relation itself is decided once, by <see cref="RelationalOperators.Of"/> (kb/Work PB6334);
    /// this is the one place the binder spells it.</summary>
    public static string BoundOperatorOf(RelationalOperator op) => op switch
    {
        RelationalOperator.Equal => "==",
        RelationalOperator.NotEqual => "!=",
        RelationalOperator.Less => "<",
        RelationalOperator.LessOrEqual => "<=",
        RelationalOperator.Greater => ">",
        RelationalOperator.GreaterOrEqual => ">=",
        _ => throw new ArgumentOutOfRangeException(nameof(op), op, "not a relational operator"),
    };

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
