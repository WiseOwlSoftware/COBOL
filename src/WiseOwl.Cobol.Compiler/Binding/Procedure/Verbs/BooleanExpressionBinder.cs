// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Symbols;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Common;
using WiseOwl.Cobol.Binding.Bound;
using WiseOwl.Cobol.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Generated;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Binding.Procedure;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// The boolean-expression / boolean-operator binder (ISO §2023:8.8.2 the operators B-AND/B-OR/B-XOR/B-NOT, §2023:14.9.8
/// Format-2 boolean COMPUTE, §2023:8.8.4.2.2 the boolean relation, §2023:8.8.4.3 the simple boolean condition). A boolean
/// expression binds into the <see cref="BoundBoolExpr"/> value channel (a '0'/'1' string world, D-B1), never the numeric
/// or DISPLAY operand channels; operand SHAPES are validated here (the COBOL1511 constraint band). One of the four parts
/// <see cref="ConditionBinder"/> composes (DESIGN-architecture-review §8.3, kb/Work PB2313); a relation it binds goes
/// through the relation part's one <see cref="RelationConditionBinder.CheckedRelational"/> checkpoint.
/// </summary>
internal sealed class BooleanExpressionBinder(BinderContext ctx, StatementBinder host, ConditionBinder cond)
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
    internal BoundBoolExpr BindBoolOperandValue(Core.ValueOperandContext vo)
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
        if (ConditionBinder.SoleDataRef(expr) is { } dref)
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
        if (ConditionBinder.SoleFunctionCall(expr) is { } fc)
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
        // (§2023:8.8.2) — `(BW)` is the boolean item BW (kb/Work PB1464; ConditionBinder.ConditionOperandExpression).
        // A BOOLEAN constant-name is the boolean literal it substitutes (§2023:13.10.4 GR1; kb/Work PB3191): asked BEFORE
        // the probe, as the operand binder (ExpressionBinder.FieldOperand) asks its alias before the resolution.
        // The alias question is the ONE literal-alias resolution (LiteralAliasResolutionDriftTests): it records at most
        // the §2023:8.3.2.2 use the bind of the same word records again, so asking it here stays diagnostic-free.
        if (SoleOperand.Unparenthesized(whole) is not { } sole) return false;
        if (ConditionBinder.SoleDataRef(sole) is { } kref && host.Expr.LiteralAliasOf(kref) is { } kalias)
            return kalias.Constant is { Category: PicCategory.Boolean };
        if (ConditionBinder.SoleDataRef(sole) is { } dref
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
        return ConditionBinder.SoleFunctionCall(sole) is { } sfc && IsBooleanFunction(sfc);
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
        && WiseOwl.Cobol.Validation.IntegerOperandRules.TryHostValue(t, out int w) ? w : null;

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
    internal BoundCondition BindSimpleBooleanCondition(BoundBoolExpr expr)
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
    internal BoundCondition BindPrimaryBoolean(Core.BooleanExpressionContext[] be, Core.ComparisonOperatorContext? opCtx, AbbrevCarry carry)
    {
        carry.Reset();
        // The COBOL-2002 boolean-operator introduction gate (BooleanOperators2002) fires on RECOGNITION in the
        // VersionConformancePass parse-arm (VisitPrimaryCondition, be.Any(HasBoolOp) at the same altitude); Step
        // 14h.4b. A B-op-free relation operand rides its own channel here regardless.
        if (opCtx is not null && be.Length >= 2)
        {
            BoundOperand left = BindBoolOrValueOperand(be[0]);
            string op = RelationConditionBinder.MapOperator(opCtx.GetText());
            BoundOperand right = BindBoolOrValueOperand(be[1]);
            // A relation of boolean expressions is a boolean relation (§2023:8.8.4.2.2 Format 2): no abbreviation follows
            // it (§2023:8.8.4.12.3 SR1; kb/Work PB1391). The carry holds no subject — the relation is not one an
            // abbreviation may insert from — and says why, so the refusal names the rule.
            carry.BooleanRelation = true;
            // A boolean relation (§2023:8.8.4.2.2 Format 2): equality-only, both operands boolean-valued.
            if (left is BoundBoolOperand || right is BoundBoolOperand)
            {
                if (op is not ("==" or "!="))
                    ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "a boolean relation admits only [NOT] EQUAL / '=' / '<>' "
                        + "(ISO §2023:8.8.4.2.2 Format 2 — no ordering is defined for boolean values)");
                else if (!BoolValued(left) || !BoolValued(right))
                    ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "both operands of a boolean relation shall be "
                        + "boolean-valued (ISO §2023:8.8.4.2.2)");
            }
            return cond.Relation.WrittenRelational(left, op, right);
        }
        // A bare boolean expression ⇒ a simple boolean condition (§2023:8.8.4.3).
        if (HasBoolOp(be[0])) return BindSimpleBooleanCondition(BindBoolExpr(be[0]));
        // Defensive: a B-op-free bare operand (the predicate should have excluded it) unwraps to the normal
        // sole-operand resolution.
        var vo = UnwrapBareBool(be[0]);
        return cond.BindSoleOperandCondition(vo, () => vo is not null ? cond.Relation.ComparisonOperandOf(vo) : BoundOperandError.Refused(ctx.Edition, "operand"), carry);
    }

    /// <summary>Bind a boolean-expression RELATION operand: a real boolean expression (contains a B-op) →
    /// <see cref="BoundBoolOperand"/>; a B-op-free operand → its normal comparison-operand binding (so a plain
    /// boolean-item / literal / numeric operand rides its existing channel).</summary>
    private BoundOperand BindBoolOrValueOperand(Core.BooleanExpressionContext ctx) =>
        HasBoolOp(ctx) ? new BoundBoolOperand(BindBoolExpr(ctx)) : cond.Relation.ComparisonOperandOf(UnwrapBareBool(ctx));

    /// <summary>True when a bound relation operand is of CLASS boolean — <see cref="BoolValued"/> without figurative
    /// ZERO, which is boolean only BY CONTEXT (§2023:8.3.3.6.4 GR4: <c>N = ZERO</c> over a numeric item is a general
    /// relation, <c>B = ZERO</c> a boolean one). §2023:8.8.4.2.1 calls a relation "involving operands of class boolean" a
    /// boolean relation condition, so this is the question that seeds <see cref="AbbrevCarry.BooleanRelation"/>.</summary>
    internal static bool IsBooleanClassOperand(BoundOperand o) => BoolValued(o) && o is not BoundFigurative;

    /// <summary>True when a bound relation operand is BOOLEAN-VALUED (a boolean expression, a category-boolean
    /// item incl. ref-mod, a boolean literal, or figurative ZERO — boolean by context, §2023:8.3.3.6.4 GR4).</summary>
    private static bool BoolValued(BoundOperand o) => o switch
    {
        BoundBoolOperand => true,
        BoundStringLiteral { Category: PicCategory.Boolean } => true,
        BoundFigurative { Kind: 'Z' } => true,
        // OperandPic / rm.Category — THE ONE category reader (kb/Work PB157): a GROUP-USAGE BIT item is
        // boolean-valued in a relation too (§2023:13.18.29.4 GR1a/b). kb/Work PB173 REMOVED the
        // `is not { IsGroup: true }` exclusion (the twin of the one in the bind-path predicate above): the
        // "both sides byte-image, consistent" justification described the CHANNEL, not the ANSWER — the
        // general channel sliced the PACKED image at bit offsets and compared the wrong characters. With the
        // slice in boolean positions (BitImagePlace, §2023:8.4.3.3.4 GR5a) the boolean channel is simply correct.
        BoundFieldOperand { Place: RefModPlace rm } => rm.Category is PicCategory.Boolean,
        BoundFieldOperand f => f.Place.Item.OperandPic?.Category is PicCategory.Boolean,
        _ => false,
    };

    /// <summary>True when a boolean-expression subtree contains any boolean-operator token — the discriminator
    /// between a genuine boolean expression and a bare operand parsed through the booleanExpression rule. The
    /// token set is <see cref="BooleanOperatorTokens"/>, the ONE list the parser's look-ahead predicates and the
    /// introduction gate read too: it named only B-AND / B-OR / B-XOR / B-NOT, so a SHIFT-only expression
    /// (<c>IF A B-SHIFT-L 1 = B"1000"</c>) was taken for a bare operand and refused (kb/Work PB1412).</summary>
    internal static bool HasBoolOp(Antlr4.Runtime.Tree.IParseTree t) => BooleanOperatorTokens.ContainsOperator(t);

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
        string? soleNumeric = arith is not null ? ConditionBinder.SoleNumLiteral(arith) : null;
        return new(literal, nonNumeric, soleNumeric, reference ?? ConditionBinder.SoleDataReference(arith), boolExpr, arith, grouped);
    }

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

    /// <summary>⛔ A BOOLEAN OPERAND ENCLOSED IN PARENTHESES, as a relation or EVALUATE operand (kb/Work PB1464):
    /// §2023:8.8.2 lists "a boolean expression enclosed in parentheses" as a boolean expression, so <c>(BW)</c> — or a
    /// parenthesized boolean function — IS the boolean operand it encloses, in the boolean relation of §2023:8.8.4.2.2
    /// Format 2. It used to be read as the arithmetic expression the grammar's parenthesized primary spells, and
    /// `IF (BW) = BZ` drew COBOL0844 "not a numeric operand". An enclosed NON-boolean
    /// operand stays an arithmetic expression (§2023:8.8.1.1), and null says so. The ONE reading both operand binders
    /// ask (RelationConditionBinder.ComparisonOperandOf and EVALUATE's BindValueOperand answer one question, kb/Work PB224).</summary>
    internal BoundOperand? EnclosedBooleanOperand(Core.ValueOperandContext? vo)
    {
        if (vo?.arithmeticExpression() is not { } whole || ConditionBinder.ConditionOperandExpression(vo) is not { } enclosed
            || ReferenceEquals(whole, enclosed) || !IsBooleanValueOperand(vo))
            return null;
        // ExpressionAsWritten: the enclosed item's own operand carries no trace of the parentheses (kb/Work PB4763).
        return ConditionBinder.SoleDataRef(enclosed) is { } enclosedRef ? host.Expr.FieldOperand(enclosedRef) with { ExpressionAsWritten = true }
            : new BoundBoolOperand(BindBoolOperandValue(vo)) { ExpressionAsWritten = true };
    }
}
