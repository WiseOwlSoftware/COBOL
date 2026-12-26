// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The boolean-expression / boolean-operator binder (ISO §2023:8.8.2 the operators B-AND/B-OR/B-XOR/B-NOT, §2023:14.9.8
/// Format-2 boolean COMPUTE, §2023:8.8.4.2.2 the boolean relation, §2023:8.8.4.3 the simple boolean condition). A boolean
/// expression binds into the <see cref="BoundBoolExpr"/> value channel (a '0'/'1' string world, D-B1), never the numeric
/// or DISPLAY operand channels; operand SHAPES are validated here (the COBOL1511 constraint band). One of the four parts
/// <see cref="ConditionBinder"/> composes (DESIGN-architecture-review §8.3); a relation it binds goes
/// through the relation part's one <see cref="RelationConditionBinder.CheckedRelational"/> checkpoint.
/// </summary>
internal sealed class BooleanExpressionBinder(BinderContext ctx, StatementBindContext host, ConditionBinder cond)
{
    /// <summary>Bind a <c>booleanExpression</c> (ISO §2023:8.8.2) to a bound boolean tree via the ONE shared
    /// <see cref="BooleanExpressionResolver"/> (the same mechanism the compile-time expression evaluator uses).
    /// Precedence and grouping are resolved there — B-NOT &gt; B-AND &gt; B-XOR &gt; B-OR (rule 7b), left-to-right at
    /// equal precedence (rule 7c), and the context-inherited SHIFT precedence a context-free grammar cannot express
    /// (a shift takes the precedence of the operator before it, B-AND if none). So the mixed shift-with-binary form
    /// is ACCEPTED and grouped per the standard rather than refused. The combine operations build the bound nodes:
    /// a leaf operand via <see cref="BindBoolOperandValue"/>; B-NOT of an operand at its own length (<see cref="AtOwnLength"/>);
    /// a binary op via <see cref="MakeBoolBinary"/> (rule 4 — not both operands ALL); and a shift via
    /// <see cref="BindBoolShiftSuffix"/> (rule 5).</summary>
    internal BoundBoolExpr BindBoolExpr(Core.BooleanExpressionContext ctx)
    {
        // The operands and the shift counts are evaluated left to right (§2023:14.6.4 GR7), whatever order the operations take them in: they are
        // bound first, as written, and the resolver combines them (OperandOrder.Sequence).
        var order = host.OperandOrder.Operands();
        var leaves = new Dictionary<Core.ValueOperandContext, BoundBoolExpr>();
        var counts = new Dictionary<Core.BooleanShiftSuffixContext, BoundExpr>();
        void Bind(Antlr4.Runtime.Tree.IParseTree node)
        {
            if (node is Core.ValueOperandContext leaf) leaves[leaf] = order.Boolean(() => BindBoolOperandValue(leaf).PlacedAt(leaf));
            else if (node is Core.BooleanShiftSuffixContext shift) counts[shift] = order.Expr(() => host.Expr.BindExpr(shift.arithmeticExpression()));
            else for (int i = 0; i < node.ChildCount; i++) Bind(node.GetChild(i));
        }
        Bind(ctx);
        return BooleanExpressionResolver.Resolve<BoundBoolExpr>(
            ctx,
            leaf: leaf => order.Of(leaves[leaf]),
            not: inner => new BoundBoolNot(AtOwnLength(inner)),
            binary: MakeBoolBinary,
            shift: (operand, suffix) => BindBoolShiftSuffix(operand, suffix, counts[suffix], order.Of(counts[suffix])));
    }

    /// <summary>⛔ A FIGURATIVE CONSTANT TAKES THE LENGTH OF ANOTHER OPERAND ONLY WHERE IT IS ASSOCIATED WITH ONE: "moved to it, compared with
    /// it, or paired with it in a binary operation" (§2023:8.3.3.6.4 GR2 NOTE 1). The operand of a unary or a shift operation is none of
    /// these, and neither is one of two figurative constants beside each other, and §2023:8.8.2 states no length for it: it takes
    /// the length of the result from the operand (GR9, GR10), each operation's when it is evaluated (NOTE 2). So the constant has the length of its own rule: one
    /// position for ZERO (GR3 b), those of literal-1 for ALL literal-1 (GR3 c); §2014:8.3.1.2.5.3 GR2 c and d and §2002:8.3.1.2.5.3 GR2 c
    /// and d are the same. It is then the boolean literal of those positions, and what the operation gives is an
    /// intermediate result like any other.</summary>
    private static BoundBoolExpr AtOwnLength(BoundBoolExpr operand) => operand is BoundBoolAll constant ? new BoundBoolLiteral(constant.Bits) : operand;

    /// <summary>Apply one boolean shift suffix (<c>(B-SHIFT-L|R|LC|RC) integer</c>) to <paramref name="operand"/>
    /// (ISO §2023:8.8.2 GR8, COBOL-2023). Rule 5 has two halves: the first operand shall not be the figurative ALL
    /// literal (COBOL1511, the boolean-constraint band), and "The second operand shall be an integer operand"
    /// (COBOL2513) — asked through the ONE integer classifier (<see cref="IntrinsicResultType.IsIntegerOperand(BoundExpr)"/>:
    /// §2023:5.5 SR2's integer literal, integer data item, or integer-type function; a numeric function is refused even
    /// when its value is integral, §2023:8.4.3.2.3 SR11). The count's SHAPE — Table 4's single identifier or literal —
    /// is <see cref="ArithmeticFormationRules.ShiftCountNotSoleOperand"/>'s, reported by ExpressionFormationPass
    /// (COBOL1719); a malformed count is not asked the integer question too, so it draws one diagnostic. The 2023
    /// introduction is gated in the VersionConformancePass parse arm, so there is no binder-side edition gate here.</summary>
    /// <param name="count">The second operand as written, which the rules are asked of.</param>
    /// <param name="heldCount">The second operand as the shift reads it (<see cref="OperandOrder.Sequence.Of{T}"/>).</param>
    private BoundBoolExpr BindBoolShiftSuffix(BoundBoolExpr operand, Core.BooleanShiftSuffixContext suf, BoundExpr count, BoundExpr heldCount)
    {
        using var _ = ctx.Edition.On(operand);
        var kind = suf.B_SHIFT_LC() is not null ? BoolShiftKind.LeftCircular
                 : suf.B_SHIFT_RC() is not null ? BoolShiftKind.RightCircular
                 : suf.B_SHIFT_L() is not null ? BoolShiftKind.Left
                 : BoolShiftKind.Right;
        if (operand is BoundBoolAll { IsAllLiteral: true })   // NOT figurative ZERO — a disjoint §2023:8.8.2 operand
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "the first operand of a boolean shift operation shall not be the "
                + "figurative constant ALL literal (ISO §2023:8.8.2 SR5)");
        using var second = ctx.Edition.At(suf.arithmeticExpression());
        if (count is not BoundExprError && ArithmeticFormationRules.ShiftCountNotSoleOperand(suf) is null
            && !IntrinsicResultType.IsIntegerOperand(count))
            ctx.Edition.Error(DiagnosticCatalog.BooleanShiftCountNotInteger, $"the second operand of a boolean shift operation shall be an integer "
                + $"operand (ISO §2023:8.8.2 SR5) — '{WrittenSource.Of(suf.arithmeticExpression())}' is not: an integer operand "
                + "is an integer literal (no decimal point, §2023:8.3.3.3.2), an integer data item, or an integer-type "
                + "function (ISO §2023:5.5 2); a numeric function is not one even when its value is integral, "
                + "§2023:8.4.3.2.3 SR11)");
        return new BoundBoolShift(AtOwnLength(operand), kind, heldCount);
    }

    /// <summary>Rule 4 (§2023:8.8.2 :9364): both operands of a binary boolean op shall not both be ALL "literal".</summary>
    private BoundBoolExpr MakeBoolBinary(BoundBoolExpr left, char op, BoundBoolExpr right)
    {
        using var _ = ctx.Edition.On(right);
        if (left is BoundBoolAll { IsAllLiteral: true } && right is BoundBoolAll { IsAllLiteral: true })
            // Rule 4 restricts the Format-6 ALL literal, not figurative ZERO — `ZERO B-AND ALL B"1"` has ONE
            // ALL-literal operand and is legal.
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "both operands of a boolean operator shall not be ALL literals "
                + "(ISO §2023:8.8.2 rule 4)");
        return left is BoundBoolAll && right is BoundBoolAll
            ? new BoundBoolBinary(AtOwnLength(left), op, AtOwnLength(right))   // ZERO beside ZERO or an ALL literal: no operand with a length
            : new BoundBoolBinary(left, op, right);
    }

    /// <summary>Resolve a boolean-expression leaf operand (ISO §2023:8.8.2 operand list): a boolean literal, the
    /// figurative ZERO / <c>ALL B"…"</c>, or a category-boolean data item. Anything else — a non-boolean item,
    /// a plain string, an arithmetic expression, another figurative — is COBOL1511.</summary>
    internal BoundBoolExpr BindBoolOperandValue(Core.ValueOperandContext vo)
    {
        using var _ = ctx.Edition.At(vo);   // every refusal below is about this operand
        var nn = vo.nonNumericLiteral();
        // A boolean concatenation expression (B"01" & B"10", ISO §2023:8.8.3) folds to its equivalent single
        // boolean literal at compile time (§2023:8.8.3.3 GR3) — the §2023:8.8.2 operand list admits a boolean literal,
        // and the folded result IS one. A non-boolean concat is not a boolean operand (1511, below).
        if (nn?.concatenationExpression() is { } ce && ConcatFolder.ClassOf(ce, ctx.Data.LiteralEnv) is PicCategory.Boolean)
            return new BoundBoolLiteral(ConcatFolder.Fold(ce, ctx.Edition, ctx.Data.LiteralEnv).Value);
        if (QuotedLiteral.In(nn) is { Class: LiteralClass.Boolean } bl)
            // BooleanLiteral2002 (the B"…" literal introduction) is the literal token's format gate, position-blind
            // (LiteralScreen.GateFormat).
            return new BoundBoolLiteral(bl.Value);
        // The predefined NULL is no boolean operand and a boolean expression is no §2023:8.4.3.10.3 SR1 context: the ONE
        // SR1 refusal (COBOL2576), through the literal mapping that owns it.
        if (nn?.predefinedNull() is not null && host.Literal.NonNumericLiteralOperand(nn) is BoundOperandError nullErr)
            return BoundFailure.Carry<BoundBoolError>(nullErr.Feature, nullErr.IsUnbuilt);
        if (nn?.figurativeConstant() is { } fig)
        {
            if (fig.zeroWord() is not null) return new BoundBoolAll("0");   // figurative ZERO — boolean zeros by context (§2023:8.3.3.6.4 GR4)
            // ALL literal-1 of class boolean (a concatenated or constant-name literal-1 folds through the ONE Format 6
            // reader, classed by §2023:8.8.3.3 GR1). The routing predicate IsBooleanValueOperand
            // asks the SAME fold diagnostic-free, so the route and the reported class cannot disagree.
            if (ConcatFolder.FoldAllLiteral(fig, ctx.Data.LiteralEnv, ctx.Edition) is { Category: PicCategory.Boolean } literal1)
                return new BoundBoolAll(literal1.Value, IsAllLiteral: true);   // the ONE Format-6 construction site
            // The refusal carries a diagnostic (`COMPUTE B = B B-AND SPACE` must not compile clean and abort the
            // run unit); it is the §2023:8.8.2 operand list's figurative half, reported as its siblings are.
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"'{ConcatFolder.Spelling(fig)}' is not a valid boolean operand — the only figurative "
                + "constants a boolean expression admits are ZERO (ZEROS, ZEROES) and ALL literal where the literal is a "
                + "boolean literal (ISO §2023:8.8.2)");
            return BoundFailure.Refused<BoundBoolError>(ctx.Edition, $"figurative constant '{ConcatFolder.Spelling(fig)}' in a boolean expression "
                + "(ISO §2023:8.8.2)");
        }
        // A sole data reference or sole function reference — through the enclosing parentheses, as the routing
        // predicate IsBooleanValueOperand reads it (§2023:8.8.2).
        if (BindSoleBooleanOperand(vo.arithmeticExpression()) is { } sole) return sole;
        ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"'{WrittenSource.Of(vo)}' is not a valid boolean operand — a boolean "
            + "expression admits boolean items, boolean literals, and the figurative ZERO / ALL B\"…\" only "
            + "(ISO §2023:8.8.2)");
        return BoundFailure.Refused<BoundBoolError>(ctx.Edition, $"boolean operand '{WrittenSource.Of(vo)}'");
    }

    /// <summary>The ONE binding of a boolean operand that is a SOLE identifier — a data reference to a
    /// category-boolean item, a boolean constant-name, or an identifier that references a temporary item of category boolean (a
    /// function-identifier in either spelling, an inline method invocation) — or the figurative ZERO in parentheses,
    /// through the parentheses that enclose the whole of it ("a boolean expression enclosed in parentheses" is a
    /// boolean expression, ISO §2023:8.8.2; <see cref="SoleOperand.Unparenthesized"/>), or null when the expression is
    /// neither (a literal, a figurative and an operator-bearing expression are the caller's). Its two callers are
    /// <see cref="BindBoolOperandValue"/>, the leaf of every boolean expression, and COMPUTE's Format 1 to Format 2
    /// reroute (<c>ArithmeticBinder.BindCompute</c>), whose sole right-hand operand parses as an arithmetic
    /// expression and must be classified and bound exactly as the same words are inside a boolean expression
    /// (the reroute reads a sole boolean function, a
    /// parenthesised boolean item and a boolean constant-name as well as an unparenthesized data reference, so none of
    /// them is refused with COBOL1511 on legal source). <see cref="IsSoleBooleanOperand"/> is the diagnostic-free routing predicate over the
    /// identifier arms; <c>(ZERO)</c> is boolean only where its context is (<see cref="SoleOperand.IsFigurativeZero"/>).</summary>
    internal BoundBoolExpr? BindSoleBooleanOperand(Core.ArithmeticExpressionContext? whole)
    {
        using var _ = ctx.Edition.At(whole);
        if (SoleOperand.IsFigurativeZero(whole)) return new BoundBoolAll("0");   // boolean zeros by context (§2023:8.3.3.6.4 GR4)
        if (SoleOperand.Unparenthesized(whole) is not { } expr) return null;
        if (SoleOperand.DataRef(expr) is { } dref && !(host.Literal.LiteralAliasOf(dref) is null && host.SendingId.NamesTemporary(dref)))
        {
            // A constant-name is NOT a data item: "the effect of specifying constant-name-1 … is as if literal-1 … were
            // written where constant-name-1 is written" (§2023:13.10.4 GR1), and it "may be used anywhere that a format
            // specifies a literal of the class and category of constant-name-1" (§2023:13.10.3 SR2). A boolean constant IS
            // the boolean literal of §2023:8.8.2's operand list; any other alias (a numeric or string constant, a
            // symbolic-character) is a literal §2023:8.8.2 does not list, named for what it is below.
            var alias = host.Literal.LiteralAliasOf(dref);
            if (alias?.Constant is { Category: PicCategory.Boolean } boolConstant) return new BoundBoolLiteral(boolConstant.Text);
            if (alias is null)
            {
                // The resolver's own answer when it built no place — never the 1511 default below,
                // which would tell a user whose name was undefined (already COBOL1639) that it was "not a boolean operand".
                if (host.Operand.ResolveSending(dref) is var r && r.Place is not { } p) return r.BoolError(ctx.Edition);
                // THE ONE category reader (D20): a ref-mod view's category (GR6), else the item's own picture or a
                // bit group's as-if PICTURE 1(m) — a bit group IS a boolean operand (§2023:13.18.29.4 GR1a).
                var cat = p is RefModPlace rm ? rm.Category : p.Item.OperandPic?.Category;
                if (cat is PicCategory.Boolean) return new BoundBoolRef(p);
            }
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"operand '{WrittenSource.Of(dref)}' in a boolean expression is "
                + (alias is null ? "not a boolean data item" : $"{alias.Described}, not a boolean literal")
                + " (ISO §2023:8.8.2 — boolean operands only)");
            return BoundFailure.Refused<BoundBoolError>(ctx.Edition, alias is null ? $"non-boolean operand '{WrittenSource.Of(dref)}'"
                : $"non-boolean literal alias '{WrittenSource.Of(dref)}'");
        }
        // A sole identifier that references a TEMPORARY item of category boolean — §2023:8.8.2's "an identifier referencing a boolean
        // data item": the item a function-identifier references has its function's type (§2023:15.13.1 BOOLEAN-OF-INTEGER) or, of a
        // user-defined function, the category of the RETURNING item (§2023:8.4.3.2.4 GR1), and the item an inline method invocation
        // references has the category of its method's (§2023:8.4.3.4.4 GR1).
        if (host.SendingId.Temporary(expr) is not { } temporary) return null;
        switch (temporary)
        {
            case BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Boolean } call }: return new BoundBoolCall(call);
            case BoundFieldOperand { Place: var item } when (item is RefModPlace slice ? slice.Category : item.Item.OperandPic?.Category) is PicCategory.Boolean:
                return new BoundBoolRef(item);
            case BoundOperandError err: return BoundFailure.Carry<BoundBoolError>(err.Feature, err.IsUnbuilt);   // already loud
        }
        ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"operand '{WrittenSource.Of(expr)}' in a boolean expression is not a "
            + "boolean data item — the function's, method's or object's item is not of category boolean (ISO §2023:8.8.2 — boolean operands only)");
        return BoundFailure.Refused<BoundBoolError>(ctx.Edition, $"non-boolean operand '{WrittenSource.Of(expr)}'");
    }

    /// <summary>True when a <c>comparisonOperand</c> / <c>valueOperand</c> is a BOOLEAN-valued operand — a
    /// boolean expression (B-op tier) OR a sole category-boolean item / boolean literal — so the relation
    /// binder routes it through the boolean channel. (A bare category-boolean item parses as a valueOperand,
    /// not booleanExpression, so this inspects both.)</summary>
    /// <para>⚠ Also read by EVALUATE's Table-15 screen, which DECLINES to classify a boolean operand: §2023:14.9.13.3
    /// SR6 reclassifies one by the SUBJECT and by whether it "results in one boolean character", and guessing
    /// wrong there rejects legal source.</para>
    public bool IsBooleanValueOperand(Core.ValueOperandContext vo)
    {
        var nn = vo.nonNumericLiteral();
        if (QuotedLiteral.In(nn) is { Class: LiteralClass.Boolean }) return true;
        if (nn?.figurativeConstant() is { } fig
            && ConcatFolder.FoldAllLiteral(fig, ctx.Data.LiteralEnv, report: null) is { Category: PicCategory.Boolean }) return true;   // ALL B"…"
        // A concatenation expression whose class is boolean (§2023:8.8.3.3 GR1) routes through the boolean channel
        // like the equivalent single B"…" literal it folds to (GR3). ClassOf is diagnostic-free — the fold
        // (and its SR diagnostics) happens exactly once, on the bind path this predicate selects.
        if (nn?.concatenationExpression() is { } ce) return ConcatFolder.ClassOf(ce, ctx.Data.LiteralEnv) is PicCategory.Boolean;
        return IsSoleBooleanOperand(vo.arithmeticExpression());
    }

    /// <summary>The routing predicate of <see cref="BindSoleBooleanOperand"/>, diagnostic-free and over the same
    /// arms: a boolean constant-name, a data reference to a category-boolean item, a function-identifier or an inline method invocation
    /// whose result is boolean — each through the parentheses that enclose the whole of the expression.</summary>
    internal bool IsSoleBooleanOperand(Core.ArithmeticExpressionContext? whole)
    {
        // Through the enclosing parentheses: "a boolean expression enclosed in parentheses" is a boolean expression
        // (§2023:8.8.2) — `(BW)` is the boolean item BW (ConditionBinder.ConditionOperandExpression).
        // A BOOLEAN constant-name is the boolean literal it substitutes (§2023:13.10.4 GR1): asked BEFORE
        // the probe, as the operand binder (OperandBinder.FieldOperand) asks its alias before the resolution.
        // The alias question is the ONE literal-alias resolution: it records at most
        // the §2023:8.3.2.2 use the bind of the same word records again, so asking it here stays diagnostic-free.
        if (SoleOperand.Unparenthesized(whole) is not { } sole) return false;
        return SoleOperand.FormOf(sole) switch
        {
            SoleOperandForm.DataReference d => IsBooleanReference(d.Reference),
            // A sole function-identifier or inline method invocation whose result is boolean, through the enclosing parentheses like
            // the reference (§2023:8.8.2: "a boolean expression enclosed in parentheses"). An object-view and SELF are of class object.
            SoleOperandForm.OoIdentifier { Identifier: Core.InlineMethodInvocationContext invocation } =>
                host.InvokedMethods.InvokedMethodsOf(invocation) is var methods && methods.Count == invocation.inlineInvocationSegment().Length
                && invocation.refModPart().Length == 0 && methods[^1].Binding?.Returning?.OperandPic?.Category is PicCategory.Boolean,
            SoleOperandForm.Function f => f.Call.functionName() is { } function && IsBooleanFunction(function.Start),
            SoleOperandForm.OoIdentifier or SoleOperandForm.PredefinedObject or SoleOperandForm.NumericLiteral or SoleOperandForm.Compound => false,
        };

        bool IsBooleanReference(Core.DataReferenceContext dref)
        {
            if (host.Literal.LiteralAliasOf(dref) is { } alias) return alias.Constant is { Category: PicCategory.Boolean };
            if (host.Intrinsic.IsKeywordOmittedFunction(dref)) return IsBooleanFunction(dref.cobolWord().Start);   // §2023:8.4.3.2.3 SR2
            // Probe — a predicate is diagnostic-free (R30)
            // ProbeResult.OperandCategory IS the one category reader for a probed reference: §2023:8.4.3.3.4 GR6 for a ref-modified reference, else DataItem.OperandPic, so a bit group
            // routes boolean like the bind path does. A bit-group ref-mod is not excluded to the general
            // channel: that channel compares the PACKED byte image at bit offsets (a silent wrong answer, e.g.
            // `IF G(1:3) = B"110"` would read the three characters of a one-character image), and the slice is a
            // BitImagePlace in boolean positions, so GR6's unique item keeps usage bit / boolean.
            return ctx.Refs.Probe(dref) is { } p && p.OperandCategory is PicCategory.Boolean;
        }
    }

    /// <summary>True when a function-identifier's result is boolean, asked diagnostic-free in the bind path's own
    /// dispatch order (<c>IntrinsicBinder.BindFunctionResult</c>, §2023:12.3.8.4 GR12: a REPOSITORY-declared user function
    /// or the containing function first): a USER-DEFINED function whose RETURNING item is category boolean (§2023:8.4.3.2.4
    /// GR1: the temporary's category IS the RETURNING item's), else a catalogued BOOLEAN-typed
    /// intrinsic (§2023:15.2 type 2, today BOOLEAN-OF-INTEGER).
    /// <para>⛔ THE NAME IS THE ONE <see cref="FunctionWord"/> READING OF THE TOKEN. Re-resolving the WRITTEN text
    /// through <c>CobolWords.Resolve</c> would read a word the <c>&gt;&gt;COBOL-WORDS</c>
    /// directive removed as null, so a boolean user function named by an UNDEFINE'd word would bind as a function but not
    /// be routed as a boolean operand (`IF FUNCTION SUM(3)` refused as "a function reference" while the relation form
    /// compiled); and looking the written text up in the catalog misses a SUBSTITUTE'd name.
    /// <c>IntrinsicBinder.SignatureOf(IToken)</c> and <see cref="FunctionWord.Canonical"/> are the
    /// bind path's own readings.</para></summary>
    private bool IsBooleanFunction(IToken written) =>
        host.Intrinsic.SignatureOf(written)?.Returning is { } returning
            ? returning.OperandPic?.Category is PicCategory.Boolean
            : FunctionWord.OfToken(written, ctx.CobolWords).Canonical is { } canonical
              && IntrinsicCatalog.TryGet(canonical, out var sig) && sig.Type == IntrinsicType.Boolean;

    // ⚠ TWO STATIC LENGTH QUESTIONS RIDE THIS NODE SHAPE, AND THEY ARE TWO DIFFERENT RULES — do not fold them. The length a value HAS is
    // that of the run-time string (BooleanRenderer.Node), in COMPUTE as elsewhere (§2023:14.9.8.4 GR3).
    // BoolResultLength is §2023:8.8.2 rules 9/10's RESULT length, which counts a literal's own positions (§2023:14.9.13.3
    // SR6's "results in one boolean character" turns on it). BoolExprAllLengthOne is §2023:8.8.4.3.3 SR1's "shall
    // reference only boolean items of length 1", a property of EVERY referenced item rather than of the result.
    // Both read an operand's length through ONE reader, StaticBoolRefLength.

    /// <summary>The static width of a boolean-result function reference — BOOLEAN-OF-INTEGER's argument-2 (§2023:15.13.4
    /// r1 "a boolean item of length argument-2") when it is a numeric literal; null when the length is a runtime
    /// value (the §2023:8.8.4.3.3 SR1 length-1 test and the §2023:14.9.13.3 SR6 test then fail OPEN — no false rejection).</summary>
    private static int? StaticBoolCallWidth(BoundBoolCall c) =>
        c.Call.Sig.Id == IntrinsicFunction.BooleanOfInteger && c.Call.Args.Count == 2
        && c.Call.Args[1] is BoundNumericLiteral { Text: { } t }
        // THE ONE integer-literal reader: an int.TryParse read an 11-digit length as "runtime" and
        // the length-1 tests failed open; saturated, it is a static width that is not 1.
        && WiseOwl.Cobol.Compiler.Validation.IntegerOperandRules.TryHostValue(t, out int w) ? w : null;

    /// <summary>The COMPILE-TIME length of a boolean item operand, or null when it is a run-time quantity. A
    /// reference-modified operand is the §2023:8.4.3.3.4 GR5 unique data item of the SLICE's positions
    /// (<see cref="RefModPlace.StaticLength"/>) — never its inner item's full length, which is what the deleted
    /// <c>RefModLen</c> substituted for an unknown slice (`IF B(1:N)` over a PIC 1(8) item would be
    /// rejected by SR1 as an 8-position operand). OperandPic — a bit group's as-if 1(m).</summary>
    private static int? StaticBoolRefLength(BoundBoolRef r) =>
        r.Place is RefModPlace rm ? rm.StaticLength(rm.StaticInnerPositions) : r.Place.Item.OperandPic?.Length;

    /// <summary>The most boolean positions a boolean argument can have when it is read, or null when its description bounds none (an ANY LENGTH
    /// or dynamic-length item, a function whose length is a run-time value). A position is one bit of the value whatever the usage, so
    /// this is no count of storage characters (<see cref="DataItem.ImageWidth"/> packs a usage-bit item eight to a character).</summary>
    internal static int? GreatestPositions(BoundOperand boolean) => boolean switch
    {
        BoundStringLiteral literal => literal.Value.Length,
        BoundBoolOperand { Expr: var expression } => BoolResultLength(expression),
        BoundComputedOperand { Expr: BoundIntrinsicCall call } => StaticBoolCallWidth(new BoundBoolCall(call)),
        BoundFieldOperand { Place: RefModPlace slice } => slice.StaticLength(slice.StaticInnerPositions) ?? slice.StaticInnerPositions,
        BoundFieldOperand { Place.Item: { IsAnyLength: true } or { IsDynamicLength: true } } => null,
        BoundFieldOperand { Place.Item.OperandPic: { Category: PicCategory.Boolean } pic } => pic.Length,
        _ => null,
    };

    /// <summary>Bind a SIMPLE boolean condition (ISO §2023:8.8.4.3): a bare boolean expression used as a condition,
    /// true iff its value is boolean 1 (GR1). SR1 (:9810) — every referenced boolean item AND literal shall be
    /// of length 1; a wider operand is COBOL1511. Called from the sole-operand comparison path.</summary>
    internal BoundCondition BindSimpleBooleanCondition(BoundBoolExpr expr)
    {
        using var _ = ctx.Edition.On(expr);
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
        // syntax rule and its length is unknowable at compile time.
        BoundBoolRef r => StaticBoolRefLength(r) is { } len ? len == 1 : r.Place is RefModPlace,
        BoundBoolBinary b => BoolExprAllLengthOne(b.Left) && BoolExprAllLengthOne(b.Right),
        BoundBoolNot n => BoolExprAllLengthOne(n.Operand),
        BoundBoolShift s => BoolExprAllLengthOne(s.Operand),   // shift preserves length (rule 9)
        BoundBoolCall c => (StaticBoolCallWidth(c) ?? 1) == 1,   // a runtime-length result fails open
        BoundBoolAll => true,   // positionless — materializes to the sibling's length
        _ => true,              // error nodes already reported
    };

    /// <summary>Bind the boolRelationAhead()-gated <c>primaryCondition</c> boolean alternative (ISO §2023:8.8.4.2.2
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
            var order = host.OperandOrder.Operands();   // §2023:14.6.4 GR7
            BoundOperand left = order.Operand(() => BindBoolOrValueOperand(be[0]));
            RelationalOperator op = RelationalOperators.Of(opCtx);
            BoundOperand right = order.Operand(() => BindBoolOrValueOperand(be[1]));
            // A relation of boolean expressions is a boolean relation (§2023:8.8.4.2.2 Format 2): no abbreviation follows
            // it (§2023:8.8.4.12.3 SR1). The carry holds no subject — the relation is not one an
            // abbreviation may insert from — and says why, so the refusal names the rule.
            carry.BooleanRelation = true;
            // ⛔ The Format 2 rules themselves (equality only; a boolean operand against a boolean operand or ZERO) are the ONE
            // relation checkpoint's, StatementValidation.CheckRelationalOperands (COBOL5995), which RelationConditionBinder.WrittenRelational reaches:
            // written here too they drew a second diagnostic for one fault.
            return cond.Relation.WrittenRelational(cond.Relation.HeldBefore(order, left), op, right);
        }
        // A bare boolean expression ⇒ a simple boolean condition (§2023:8.8.4.3).
        if (HasBoolOp(be[0])) return BindSimpleBooleanCondition(BindBoolExpr(be[0]));
        // Defensive: a B-op-free bare operand (the predicate should have excluded it) unwraps to the normal
        // sole-operand resolution.
        var vo = ActivationArguments.UnwrapBareBool(be[0]);
        return cond.BindSoleOperandCondition(vo, () => vo is not null ? cond.Relation.ComparisonOperandOf(vo) : BoundFailure.Refused<BoundOperandError>(ctx.Edition, "operand"), carry);
    }

    /// <summary>Bind a boolean-expression RELATION operand: a real boolean expression (contains a B-op) →
    /// <see cref="BoundBoolOperand"/>; a B-op-free operand → its normal comparison-operand binding (so a plain
    /// boolean-item / literal / numeric operand rides its existing channel).</summary>
    private BoundOperand BindBoolOrValueOperand(Core.BooleanExpressionContext ctx) =>
        HasBoolOp(ctx) ? new BoundBoolOperand(BindBoolExpr(ctx)) : cond.Relation.ComparisonOperandOf(ActivationArguments.UnwrapBareBool(ctx));

    /// <summary>True when a bound relation operand is of CLASS boolean. §2023:8.8.4.2.1 calls a relation "involving operands of
    /// class boolean" a boolean relation condition, so this is the question that seeds <see cref="AbbrevCarry.BooleanRelation"/>.
    /// Asked of THE ONE category reader (<see cref="IntrinsicResultType.OperandCategory"/>, total over boolean expressions,
    /// boolean literals, boolean items and their reference-modified views, bit groups (§2023:13.18.29.4 GR1a) and boolean-result
    /// functions), never re-derived here. Figurative ZERO answers no category there, which is right: it is boolean
    /// only BY CONTEXT (§2023:8.3.3.6.4 GR4: <c>N = ZERO</c> over a numeric item is a general relation, <c>B = ZERO</c> a boolean
    /// one), so it does not make a relation boolean by itself.</summary>
    internal static bool IsBooleanClassOperand(BoundOperand o) => IntrinsicResultType.OperandCategory(o) is PicCategory.Boolean;

    /// <summary>True when a boolean expression has a boolean operator of its own — the discriminator
    /// between a genuine boolean expression and a bare operand parsed through the booleanExpression rule. The
    /// token set, and what is the expression's own, are <see cref="BooleanOperatorTokens"/>'s, which the parser's look-ahead
    /// and the introduction gate read too.</summary>
    internal static bool HasBoolOp(Antlr4.Runtime.Tree.IParseTree t) => BooleanOperatorTokens.ContainsOperator(t);

    /// <summary>ISO §2023:8.8.2 rules 9 and 10 — the number of boolean positions the RESULT of a boolean expression
    /// occupies: r10 "a boolean value whose length shall be the number of boolean positions of the larger item
    /// referenced in that operation", r9 the shift's "the number of boolean positions of the first item
    /// referenced". <see langword="null"/> when the length is POSITIONLESS (figurative ZERO / <c>ALL B"…"</c>,
    /// which materialize to the sibling's length — §2023:8.3.3.6.4 GR4) or is not statically known (a boolean
    /// function whose length argument is a run-time value).
    /// <para>This is the length §2023:14.9.13.3 SR6 turns on ("a boolean expression that results in one boolean
    /// character"): a boolean literal counts with its own length (<c>EVALUATE TRUE WHEN B"1"</c> vs <c>WHEN B"01"</c> differ on it, and the difference is a Table-15
    /// verdict).</para></summary>
    internal static int? BoolResultLength(BoundBoolExpr e) => e switch
    {
        BoundBoolLiteral l => l.Bits.Length,
        BoundBoolRef r => StaticBoolRefLength(r),              // null for a run-time-length slice
        BoundBoolNot n => BoolResultLength(n.Operand),
        BoundBoolShift s => BoolResultLength(s.Operand),      // r9 — the FIRST item's positions
        BoundBoolBinary b => LargerOf(BoolResultLength(b.Left), BoolResultLength(b.Right)),   // r10
        BoundBoolCall c => StaticBoolCallWidth(c),
        BoundBoolAll => null,                                  // positionless (§2023:8.3.3.6.4 GR4)
        _ => null,                                             // error nodes already reported
    };

    /// <summary>r10's "the larger item referenced" with a positionless operand contributing nothing.</summary>
    private static int? LargerOf(int? a, int? b) => a is null ? b : b is null ? a : System.Math.Max(a.Value, b.Value);

    /// <summary>⛔ A BOOLEAN OPERAND ENCLOSED IN PARENTHESES, as a relation or EVALUATE operand:
    /// §2023:8.8.2 lists "a boolean expression enclosed in parentheses" as a boolean expression, so <c>(BW)</c> — or a
    /// parenthesized boolean function — IS the boolean operand it encloses, in the boolean relation of §2023:8.8.4.2.2
    /// Format 2. It is not read as the arithmetic expression the grammar's parenthesized primary spells, which
    /// would draw COBOL0844 "not a numeric operand" for `IF (BW) = BZ`. An enclosed NON-boolean
    /// operand stays an arithmetic expression (§2023:8.8.1.1), and null says so. The ONE reading both operand binders
    /// ask (RelationConditionBinder.ComparisonOperandOf and EVALUATE's BindValueOperand answer one question).</summary>
    internal BoundOperand? EnclosedBooleanOperand(Core.ValueOperandContext? vo)
    {
        if (vo?.arithmeticExpression() is not { } whole || ConditionBinder.ConditionOperandExpression(vo) is not { } enclosed
            || ReferenceEquals(whole, enclosed) || !IsBooleanValueOperand(vo))
            return null;
        // ExpressionAsWritten: the enclosed item's own operand carries no trace of the parentheses.
        return SoleOperand.DataRef(enclosed) is { } enclosedRef ? host.Operand.FieldOperand(enclosedRef) with { ExpressionAsWritten = true }
            : new BoundBoolOperand(BindBoolOperandValue(vo).PlacedAt(vo)) { ExpressionAsWritten = true };
    }
}
