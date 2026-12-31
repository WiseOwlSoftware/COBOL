// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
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
/// expression binds into the <see cref="BoundBoolExpr"/> value channel (a '0'/'1' string world), never the numeric
/// or DISPLAY operand channels; operand shapes are validated here (the COBOL1511 constraint band). One of the four parts
/// <see cref="ConditionBinder"/> composes; a relation it binds goes
/// through the relation part's one <see cref="RelationConditionBinder.CheckedRelational"/> checkpoint.
/// </summary>
internal sealed class BooleanExpressionBinder(BinderContext ctx, StatementBindContext host, ConditionBinder cond)
{
    /// <summary>Bind a <c>booleanExpression</c> (ISO §2023:8.8.2) to a bound boolean tree via the one shared
    /// <see cref="BooleanExpressionResolver"/> (the same mechanism the compile-time expression evaluator uses).
    /// Precedence and grouping are resolved there: B-NOT &gt; B-AND &gt; B-XOR &gt; B-OR (rule 7b), left-to-right at
    /// equal precedence (rule 7c), and the context-inherited shift precedence a context-free grammar cannot express
    /// (a shift takes the precedence of the operator before it, B-AND if none). So the mixed shift-with-binary form
    /// is accepted and grouped per the standard rather than refused. The combine operations build the bound nodes:
    /// a leaf operand via <see cref="BindBoolOperandValue"/>; B-NOT of an operand at its own length (<see cref="AtOwnLength"/>);
    /// a binary op via <see cref="MakeBoolBinary"/> (rule 4, not both operands ALL); and a shift via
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

    /// <summary>A figurative constant takes the length of another operand only where it is associated with one: "moved to it, compared with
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
    /// (COBOL2513), asked through the one integer classifier (<see cref="OperandClass.IsIntegerOperand(BoundExpr)"/>:
    /// §2023:5.5 SR2's integer literal, integer data item, or integer-type function; a numeric function is refused even
    /// when its value is integral, §2023:8.4.3.2.3 SR11). The count's shape (Table 4's single identifier or literal)
    /// is <see cref="ArithmeticFormationRules.ShiftCountNotSoleOperand"/>'s, reported by ExpressionFormationPass
    /// (COBOL1719); a malformed count is not asked the integer question too, so it draws one diagnostic. The 2023
    /// introduction is gated in the VersionConformancePass parse arm, so there is no binder-side edition gate here.</summary>
    /// <param name="operand">The first operand, already of its own length.</param>
    /// <param name="suf">The shift as written, which says the direction and whether it is circular.</param>
    /// <param name="count">The second operand as written, which the rules are asked of.</param>
    /// <param name="heldCount">The second operand as the shift reads it (<see cref="OperandOrder.Sequence.Of{T}"/>).</param>
    private BoundBoolExpr BindBoolShiftSuffix(BoundBoolExpr operand, Core.BooleanShiftSuffixContext suf, BoundExpr count, BoundExpr heldCount)
    {
        using var _ = ctx.Edition.On(operand);
        var kind = suf.B_SHIFT_LC() is not null ? BoolShiftKind.LeftCircular
                 : suf.B_SHIFT_RC() is not null ? BoolShiftKind.RightCircular
                 : suf.B_SHIFT_L() is not null ? BoolShiftKind.Left
                 : BoolShiftKind.Right;
        if (operand is BoundBoolAll { IsAllLiteral: true })   // not figurative ZERO: a disjoint §2023:8.8.2 operand
            ctx.Edition.Error(DiagnosticArms.BooleanExpressionRule.FirstOperandBooleanShiftOperationNot);
        using var second = ctx.Edition.At(suf.arithmeticExpression());
        if (count is not BoundExprError && ArithmeticFormationRules.ShiftCountNotSoleOperand(suf) is null
            && !OperandClass.IsIntegerOperand(count))
            ctx.Edition.Error(DiagnosticArms.BooleanShiftCountNotInteger.IntegerOperandIntegerLiteralNoDecimal,
                WrittenSource.Of(suf.arithmeticExpression()));
        return new BoundBoolShift(AtOwnLength(operand), kind, heldCount);
    }

    /// <summary>Rule 4 (§2023:8.8.2): both operands of a binary boolean op shall not both be ALL "literal".</summary>
    private BoundBoolExpr MakeBoolBinary(BoundBoolExpr left, char op, BoundBoolExpr right)
    {
        using var _ = ctx.Edition.On(right);
        if (left is BoundBoolAll { IsAllLiteral: true } && right is BoundBoolAll { IsAllLiteral: true })
            // Rule 4 restricts the Format-6 ALL literal, not figurative ZERO: `ZERO B-AND ALL B"1"` has one
            // ALL-literal operand and is legal.
            ctx.Edition.Error(DiagnosticArms.BooleanExpressionRule.BothOperandsBooleanOperatorNotAll);
        return left is BoundBoolAll && right is BoundBoolAll
            ? new BoundBoolBinary(AtOwnLength(left), op, AtOwnLength(right))   // ZERO beside ZERO or an ALL literal: no operand with a length
            : new BoundBoolBinary(left, op, right);
    }

    /// <summary>Resolve a boolean-expression leaf operand (ISO §2023:8.8.2 operand list): a boolean literal, the
    /// figurative ZERO / <c>ALL B"…"</c>, or a category-boolean data item. Anything else (a non-boolean item,
    /// a plain string, an arithmetic expression, another figurative) is COBOL1511.</summary>
    internal BoundBoolExpr BindBoolOperandValue(Core.ValueOperandContext vo)
    {
        using var _ = ctx.Edition.At(vo);   // every refusal below is about this operand
        var nn = vo.nonNumericLiteral();
        // A boolean concatenation expression (B"01" & B"10", ISO §2023:8.8.3) folds to its equivalent single
        // boolean literal at compile time (§2023:8.8.3.3 GR3): the §2023:8.8.2 operand list admits a boolean literal,
        // and the folded result is one. A non-boolean concat is not a boolean operand (1511, below).
        if (nn?.concatenationExpression() is { } ce && ConcatFolder.ClassOf(ce, ctx.Data.LiteralEnv) is PicCategory.Boolean)
            return new BoundBoolLiteral(ConcatFolder.Fold(ce, ctx.Edition, ctx.Data.LiteralEnv).Value);
        if (QuotedLiteral.In(nn) is { Class: LiteralClass.Boolean } bl)
            // BooleanLiteral2002 (the B"…" literal introduction) is the literal token's format gate, position-blind
            // (LiteralScreen.GateFormat).
            return new BoundBoolLiteral(bl.Value);
        // The predefined NULL is no boolean operand and a boolean expression is no §2023:8.4.3.10.3 SR1 context: the one
        // SR1 refusal (COBOL2576), through the literal mapping that owns it.
        if (nn?.predefinedNull() is not null && host.Literal.NonNumericLiteralOperand(nn) is BoundOperandError nullErr)
            return BoundFailure.Carry<BoundBoolError>(nullErr.Feature, nullErr.IsUnbuilt);
        if ((nn?.figurativeConstant() ?? FigurativeNamedBy(vo.arithmeticExpression())) is { } fig)
        {
            if (fig.zeroWord() is not null) return new BoundBoolAll("0");   // figurative ZERO: boolean zeros by context (§2023:8.3.3.6.4 GR4)
            // ALL literal-1 of class boolean (a concatenated or constant-name literal-1 folds through the one Format 6
            // reader, classed by §2023:8.8.3.3 GR1). The routing predicate IsBooleanValueOperand
            // asks the same fold diagnostic-free, so the route and the reported class cannot disagree.
            if (ConcatFolder.FoldAllLiteral(fig, ctx.Data.LiteralEnv, ctx.Edition) is { Category: PicCategory.Boolean } literal1)
                return new BoundBoolAll(literal1.Value, IsAllLiteral: true);   // the one Format-6 construction site
            // The refusal carries a diagnostic (`COMPUTE B = B B-AND SPACE` must not compile clean and abort the
            // run unit); it is the §2023:8.8.2 operand list's figurative half, reported as its siblings are.
            ctx.Edition.Error(DiagnosticArms.BooleanExpressionRule.NotValidBooleanOperandOnlyFigurative, WrittenSource.Of(fig));
            return BoundFailure.Refused<BoundBoolError>(ctx.Edition, $"figurative constant '{WrittenSource.Of(fig)}' in a boolean expression "
                + "(ISO §2023:8.8.2)");
        }
        // A sole data reference or sole function reference: through the enclosing parentheses, as the routing
        // predicate IsBooleanValueOperand reads it (§2023:8.8.2).
        if (BindSoleBooleanOperand(vo.arithmeticExpression()) is { } sole) return sole;
        ctx.Edition.Error(DiagnosticArms.BooleanExpressionRule.NotValidBooleanOperandBooleanExpression, WrittenSource.Of(vo));
        return BoundFailure.Refused<BoundBoolError>(ctx.Edition, $"boolean operand '{WrittenSource.Of(vo)}'");
    }

    /// <summary>The figurative constant a sole constant-name is (level-number 78), read as the written one, or null.</summary>
    private Core.FigurativeConstantContext? FigurativeNamedBy(Core.ArithmeticExpressionContext? operand) =>
        SoleOperand.DataRef(operand) is { } word ? host.Literal.LiteralAliasOf(word)?.Figurative : null;

    /// <summary>The one binding of a boolean operand that is a sole identifier, a data reference to a
    /// category-boolean item, a boolean constant-name, or an identifier that references a temporary item of category boolean (a
    /// function-identifier in either spelling, an inline method invocation), or the figurative ZERO in parentheses,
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
            // A constant-name is not a data item: "the effect of specifying constant-name-1 … is as if literal-1 … were
            // written where constant-name-1 is written" (§2023:13.10.4 GR1), and it "may be used anywhere that a format
            // specifies a literal of the class and category of constant-name-1" (§2023:13.10.3 SR2). A boolean constant is
            // the boolean literal of §2023:8.8.2's operand list; any other alias (a numeric or string constant, a
            // symbolic-character) is a literal §2023:8.8.2 does not list, named for what it is below.
            var alias = host.Literal.LiteralAliasOf(dref);
            if (alias?.Figurative?.zeroWord() is not null) return new BoundBoolAll("0");
            if (alias?.Constant is { Category: PicCategory.Boolean, Figurative: not null } allLiteral) return new BoundBoolAll(allLiteral.Text, IsAllLiteral: true);
            if (alias?.Constant is { Category: PicCategory.Boolean } boolConstant) return new BoundBoolLiteral(boolConstant.Text);
            if (alias is null)
            {
                // The resolver's own answer when it built no place, never the 1511 default below,
                // which would tell a user whose name was undefined (already COBOL1639) that it was "not a boolean operand".
                if (host.Operand.ResolveSending(dref) is var r && r.Place is not { } p) return r.BoolError(ctx.Edition);
                // The one category reader: a ref-mod view's category (GR6), else the item's own picture or a
                // bit group's as-if PICTURE 1(m), a bit group is a boolean operand (§2023:13.18.29.4 GR1a).
                var cat = p is RefModPlace rm ? rm.Category : p.Item.OperandPic?.Category;
                if (cat is PicCategory.Boolean) return new BoundBoolRef(p);
            }
            ctx.Edition.Error(DiagnosticArms.BooleanExpressionRule.OperandBooleanExpressionBooleanOperandsOnly, WrittenSource.Of(dref),
                alias is null ? "not a boolean data item" : $"{alias.Described}, not a boolean literal");
            return BoundFailure.Refused<BoundBoolError>(ctx.Edition, alias is null ? $"non-boolean operand '{WrittenSource.Of(dref)}'"
                : $"non-boolean literal alias '{WrittenSource.Of(dref)}'");
        }
        // A sole identifier that references a temporary item of category boolean, §2023:8.8.2's "an identifier referencing a boolean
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
        ctx.Edition.Error(DiagnosticArms.BooleanExpressionRule.OperandBooleanExpressionNotBooleanData, WrittenSource.Of(expr));
        return BoundFailure.Refused<BoundBoolError>(ctx.Edition, $"non-boolean operand '{WrittenSource.Of(expr)}'");
    }

    /// <summary>True when a <c>comparisonOperand</c> / <c>valueOperand</c> is a boolean-valued operand, a
    /// boolean expression (B-op tier) OR a sole category-boolean item / boolean literal, so the relation
    /// binder routes it through the boolean channel. (A bare category-boolean item parses as a valueOperand,
    /// not booleanExpression, so this inspects both.)</summary>
    /// <para>Also read by EVALUATE's Table-15 screen, which declines to classify a boolean operand: §2023:14.9.13.3
    /// SR6 reclassifies one by the subject and by whether it "results in one boolean character", and guessing
    /// wrong there rejects legal source.</para>
    public bool IsBooleanValueOperand(Core.ValueOperandContext vo)
    {
        var nn = vo.nonNumericLiteral();
        if (QuotedLiteral.In(nn) is { Class: LiteralClass.Boolean }) return true;
        if ((nn?.figurativeConstant() ?? FigurativeNamedBy(vo.arithmeticExpression())) is { } fig
            && ConcatFolder.FoldAllLiteral(fig, ctx.Data.LiteralEnv, report: null) is { Category: PicCategory.Boolean }) return true;   // ALL B"…"
        // A concatenation expression whose class is boolean (§2023:8.8.3.3 GR1) routes through the boolean channel
        // like the equivalent single B"…" literal it folds to (GR3). ClassOf is diagnostic-free: the fold
        // (and its SR diagnostics) happens exactly once, on the bind path this predicate selects.
        if (nn?.concatenationExpression() is { } ce) return ConcatFolder.ClassOf(ce, ctx.Data.LiteralEnv) is PicCategory.Boolean;
        return IsSoleBooleanOperand(vo.arithmeticExpression());
    }

    /// <summary>The routing predicate of <see cref="BindSoleBooleanOperand"/>, diagnostic-free and over the same
    /// arms: a boolean constant-name, a data reference to a category-boolean item, a function-identifier or an inline method invocation
    /// whose result is boolean, each through the parentheses that enclose the whole of the expression.</summary>
    internal bool IsSoleBooleanOperand(Core.ArithmeticExpressionContext? whole)
    {
        // Through the enclosing parentheses: "a boolean expression enclosed in parentheses" is a boolean expression
        // (§2023:8.8.2), `(BW)` is the boolean item BW (ConditionBinder.ConditionOperandExpression).
        // A boolean constant-name is the boolean literal it substitutes (§2023:13.10.4 GR1): asked before
        // the probe, as the operand binder (OperandBinder.FieldOperand) asks its alias before the resolution.
        // The alias question is the one literal-alias resolution: it records at most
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
            // Probe, because a predicate is diagnostic-free.
            // ProbeResult.OperandCategory is the one category reader for a probed reference: §2023:8.4.3.3.4 GR6 for a ref-modified
            // reference, else DataItem.OperandPic, so a bit group routes boolean like the bind path does. A bit-group ref-mod is not
            // sent to the general channel: that channel compares the packed byte image at bit offsets (a silent wrong answer, e.g.
            // `IF G(1:3) = B"110"` would read the three characters of a one-character image), and the slice is a
            // BitImagePlace in boolean positions, so GR6's unique item keeps usage bit / boolean.
            return ctx.Refs.Probe(dref) is { } p && p.OperandCategory is PicCategory.Boolean;
        }
    }

    /// <summary>True when a function-identifier's result is boolean, asked diagnostic-free in the bind path's own
    /// dispatch order (<c>IntrinsicBinder.BindFunctionResult</c>, §2023:12.3.8.4 GR12: a REPOSITORY-declared user function
    /// or the containing function first): a user-defined function whose RETURNING item is category boolean (§2023:8.4.3.2.4
    /// GR1: the temporary's category is the RETURNING item's), else a catalogued BOOLEAN-typed
    /// intrinsic (§2023:15.2 type 2, today BOOLEAN-OF-INTEGER).
    /// <para>The name is the one <see cref="FunctionWord"/> reading of the token. Re-resolving the written text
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

    /// <summary>Bind a simple boolean condition (ISO §2023:8.8.4.3): a bare boolean expression used as a condition,
    /// true iff its value is boolean 1 (GR1). SR1: every referenced boolean item and literal shall be
    /// of length 1; a wider operand is COBOL1511. Called from the sole-operand comparison path.</summary>
    internal BoundCondition BindSimpleBooleanCondition(BoundBoolExpr expr)
    {
        using var _ = ctx.Edition.On(expr);
        if (!BooleanLengths.BoolExprAllLengthOne(expr))
            ctx.Edition.Error(DiagnosticArms.BooleanExpressionRule.SimpleBooleanConditionReferenceOnlyBoolean);
        return new BoundBooleanCondition(expr);
    }

    /// <summary>Bind the boolRelationAhead()-gated <c>primaryCondition</c> boolean alternative (ISO §2023:8.8.4.2.2
    /// relation / §2023:8.8.4.3 simple condition): <c>booleanExpression (comparisonOperator booleanExpression)?</c>.
    /// Only an expression that actually contains a B-operator uses the boolean channel: the predicate
    /// guarantees at least one B-op somewhere, but an INDIVIDUAL relation operand may still be B-op-free (e.g.
    /// the RHS literal in `(a B-AND b) = c`), so each side unwraps to a normal operand when it has no B-op.</summary>
    internal BoundCondition BindPrimaryBoolean(Core.BooleanExpressionContext[] be, Core.ComparisonOperatorContext? opCtx, AbbrevCarry carry)
    {
        carry.Reset();
        // The COBOL-2002 boolean-operator introduction gate (BooleanOperators2002) fires on recognition in the
        // version-conformance pass (ExpressionConstructGate.CheckPrimaryCondition, BooleanOperatorGate.Check), not here.
        // A B-op-free relation operand takes its own channel here regardless.
        if (opCtx is not null && be.Length >= 2)
        {
            var order = host.OperandOrder.Operands();   // §2023:14.6.4 GR7
            BoundOperand left = order.Operand(() => BindBoolOrValueOperand(be[0]));
            RelationalOperator op = RelationalOperators.Of(opCtx);
            BoundOperand right = order.Operand(() => BindBoolOrValueOperand(be[1]));
            // A relation of boolean expressions is a boolean relation (§2023:8.8.4.2.2 Format 2): no abbreviation follows
            // it (§2023:8.8.4.12.3 SR1). The carry holds no subject (the relation is not one an
            // abbreviation may insert from) and says why, so the refusal names the rule.
            carry.BooleanRelation = true;
            // The Format 2 rules themselves (equality only; a boolean operand against a boolean operand or ZERO) are the one
            // relation checkpoint's, RelationConditionRules.CheckRelationalOperands (COBOL5995), which RelationConditionBinder.WrittenRelational reaches:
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

    /// <summary>True when a bound relation operand is of class boolean. §2023:8.8.4.2.1 calls a relation "involving operands of
    /// class boolean" a boolean relation condition, so this is the question that seeds <see cref="AbbrevCarry.BooleanRelation"/>.
    /// Asked of the one category reader (<see cref="OperandClass.OperandCategory"/>, total over boolean expressions,
    /// boolean literals, boolean items and their reference-modified views, bit groups (§2023:13.18.29.4 GR1a) and boolean-result
    /// functions), never re-derived here. Figurative ZERO answers no category there, which is right: it is boolean
    /// only by context (§2023:8.3.3.6.4 GR4: <c>N = ZERO</c> over a numeric item is a general relation, <c>B = ZERO</c> a boolean
    /// one), so it does not make a relation boolean by itself.</summary>
    internal static bool IsBooleanClassOperand(BoundOperand o) => OperandClass.OperandCategory(o) is PicCategory.Boolean;

    /// <summary>True when a boolean expression has a boolean operator of its own: the discriminator
    /// between a genuine boolean expression and a bare operand parsed through the booleanExpression rule. The
    /// token set, and what is the expression's own, are <see cref="BooleanOperatorTokens"/>'s, which the parser's look-ahead
    /// and the introduction gate read too.</summary>
    internal static bool HasBoolOp(Antlr4.Runtime.Tree.IParseTree t) => BooleanOperatorTokens.ContainsOperator(t);

    /// <summary>A boolean operand enclosed in parentheses, as a relation or EVALUATE operand:
    /// §2023:8.8.2 lists "a boolean expression enclosed in parentheses" as a boolean expression, so <c>(BW)</c> (or a
    /// parenthesized boolean function) IS the boolean operand it encloses, in the boolean relation of §2023:8.8.4.2.2
    /// Format 2. It is not read as the arithmetic expression the grammar's parenthesized primary spells, which
    /// would draw COBOL0844 "not a numeric operand" for `IF (BW) = BZ`. An enclosed non-boolean
    /// operand stays an arithmetic expression (§2023:8.8.1.1), and null says so. The one reading both operand binders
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
