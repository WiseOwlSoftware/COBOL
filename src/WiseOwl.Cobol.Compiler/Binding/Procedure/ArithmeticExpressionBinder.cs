// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>The arithmetic expression (ISO §2023:8.8.1): its operators, and the descent to each operand. An entry point names the position the
/// expression stands in (<see cref="OperandContext"/>); <see cref="ArithmeticOperandScreen"/> judges the operand found there.</summary>
internal sealed class ArithmeticExpressionBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind a data reference in a numeric-expression position: an INDEXED BY index-name reads its
    /// occurrence number (valid in SET/SEARCH/relations, ISO §2023:13.18.38); the LINAGE-COUNTER register reads its
    /// file's runtime counter (ISO §2023:8.4.3.14.4 GR1 — an unsigned integer); otherwise the resolved item's value.
    /// The ONE dataReference→<see cref="BoundExpr"/> mapping, used by every expression path.</summary>
    /// <param name="statement">The rule the operand is refused by when it is written directly in an arithmetic statement
    /// (<see cref="BindArithmeticStatementOperand"/>); null in an arithmetic expression, whose rule is §2023:8.8.1.1.</param>
    private BoundExpr RefExpr(Core.DataReferenceContext dref, OperandContext context, ArithmeticStatementRule? statement = null)
    {
        // ⛔ A DIAGNOSTIC ABOUT A REFERENCE STANDS AT THE REFERENCE (the post-resolution half):
        // every screen below runs AFTER ReferenceResolver.ResolveImpl positioned its own — the index-name
        // COBOL1637, the §2023:8.8.1.1 class COBOL0844, the LINAGE-COUNTER refusal, a keyword-omitted function's
        // COBOL1543 — so this scope is what puts them on the operand's line of a continued statement.
        using var _ = ctx.Edition.At(dref);
        return (host.Operand.ClassifyBareReference(dref) switch
        {
            // A function-identifier like any other, so it takes the SAME §2023:8.8.1.1 class screen.
            BareDataReference.KeywordOmittedFunction k => host.ArithmeticOperand.ScreenIdentifierOperand(k.Function, dref, context, statement),
            BareDataReference.LinageCounter { File: { } lcf } => new BoundLinageCounterRef(lcf),
            BareDataReference.LinageCounter l => BoundFailure.Refused<BoundExprError>(ctx.Edition, l.Refusal),
            // In the PROCEDURE DIVISION the LINE-COUNTER / PAGE-COUNTER registers may appear wherever an integer item may
            // (§2023:8.4.3.15.3 SR1).
            BareDataReference.ReportRegister rr => rr.Value,
            BareDataReference.IndexName ix => host.ArithmeticOperand.IndexNameExpr(dref, ix.Field, context),
            // A constant-name substitutes its literal (§2023:13.10.3 SR2 / §2023:13.10.4 GR1) — in a numeric-expression
            // position only a NUMERIC constant is legal, exactly as for a written literal (§2023:8.8.1.1); a symbolic-character
            // is a figurative constant other than ZERO, never a numeric operand.
            BareDataReference.LiteralAlias { Alias: var alias } => alias.Constant is { Category: PicCategory.Numeric } k
                ? host.Literal.NumericLiteralExpr(k.Text) : host.ArithmeticOperand.NonNumericAliasExpr(alias, statement),
            // the resolver's answer picks Refused or Unbuilt
            BareDataReference.Resolved { Resolution: var r } => r.Place is { } p ? host.ArithmeticOperand.OperandRef(p, context, statement) : r.ExprError(ctx.Edition),
        }).PlacedAt(dref);
    }

    /// <summary>Bind any numeric node (expression, operand wrapper, literal, or data reference) as an ISO §2023:8.8.1.1
    /// ARITHMETIC expression — numeric operands only. THE entry for COMPUTE, the arithmetic verbs and
    /// reference-modifier offsets; the §2023:13.18.38.3 SR7 index-name windows (subscripts, SET, PERFORM/SEARCH
    /// VARYING, relation/EVALUATE operands) move to <see cref="BindIndexWindowExpr"/>, which keeps the §2023:8.8.1.1 screening.
    /// <para>Deliberately takes NO context parameter: an optional one would break the method-group conversions this
    /// spine is used through (<c>Select(host.Expr.BindExpr)</c>) and would put a bare <c>true</c> at a call site.
    /// The contexts that differ have their own named entries, <see cref="BindFunctionArgumentExpr"/> and
    /// <see cref="BindByValueExpr"/>.</para></summary>
    public BoundExpr BindExpr(IParseTree node) => BindExprCore(node, OperandContext.Arithmetic);

    /// <summary>Bind a SENDING operand of ADD, SUBTRACT, MULTIPLY or DIVIDE: the <c>sendingOperand</c> or <c>arithmeticPhraseOperand</c>
    /// wrapper, which §2023:14.9.2.2, §2023:14.9.44.2, §2023:14.9.26.2 and §2023:14.9.12.2 print as `identifier | literal`, never an
    /// arithmetic expression. Identical to <see cref="BindExpr"/> except that a function-identifier written as the whole operand is
    /// asked the placement rule of COBOL-85 ("may be used only in an arithmetic expression", §1985:IV.4.3.8.3.3 SR4;
    /// <see cref="IntrinsicBinder.ScreenIdentifierPlacement"/>). Not <see cref="BindExpr"/> itself: the wrapper
    /// walk also serves relation and EVALUATE operands, where a function IS an arithmetic expression.</summary>
    /// <param name="statement">The statement's own rules, which refuse an operand that is not numeric.</param>
    public BoundExpr BindArithmeticStatementOperand(Antlr4.Runtime.ParserRuleContext wrapper, ArithmeticStatementRule statement)
    {
        var bound = BindOperandExprCore(wrapper, OperandContext.Arithmetic, statement: statement);
        if ((wrapper is Core.SendingOperandContext operand ? operand.sendingIdentifier()?.functionCall() : wrapper.GetChild(0) as Core.FunctionCallContext) is { } fc) host.Intrinsic.ScreenIdentifierPlacement(fc, bound);
        return bound;
    }

    /// <summary>Bind the bare sender of an index-assignment SET statement, where an index-name (index-name-2) and an index data item
    /// (identifier-2) stand beside arithmetic-expression-1 (<see cref="OperandContext.ArithmeticIndexWindow"/>).
    /// Identical to <see cref="BindExpr"/> otherwise. A sender with an operator, a sign or parentheses is arithmetic-expression-1
    /// and binds under <see cref="BindExpr"/>, as every other amount of the SET statement does.</summary>
    public BoundExpr BindIndexWindowExpr(IParseTree node) => BindExprCore(node, OperandContext.ArithmeticIndexWindow);

    /// <summary>Bind an arithmetic expression at a position §2023:13.18.38.3 SR7 lists and §2023:13.18.60.3 SR10 does not —
    /// a subscript segment: an index-NAME is legal, an index DATA ITEM is not.</summary>
    public BoundExpr BindIndexNameWindowExpr(IParseTree node) =>
        BindExprCore(node, OperandContext.ArithmeticIndexNameWindow);

    /// <summary>Bind a <c>CALL … USING BY VALUE</c> operand. Identical to <see cref="BindExpr"/> except that the
    /// §2023:8.8.1.1 numeric-operand screen does not apply: the operand's legality is ISO §2023:14.9.4.3 SR22's business
    /// ("identifier-4 shall be of class numeric, object, or pointer"), which the CALL binder enforces with its own
    /// diagnostic. Binding it as arithmetic quoted §2023:8.8.1.1 at a programmer who had broken SR22.</summary>
    public BoundExpr BindByValueExpr(IParseTree node) => BindExprCore(node, OperandContext.CallByValue);

    /// <summary>Bind a SOLE (unparenthesized) INTRINSIC-FUNCTION ARGUMENT. Identical to <see cref="BindExpr"/> except that the
    /// §2023:8.8.1.1 numeric-operand screen does not apply: a sole argument's legality is governed by the individual
    /// function's §15.x argument rule, which for the string functions admits alphanumeric data
    /// (<c>FUNCTION TRIM(S)</c> over a <c>PIC X</c> item is legal). The grammar reuses the
    /// <c>arithmeticExpression</c> production for arguments, which is why the distinction has to be made by the
    /// CALLER and cannot be inferred at the leaf. An argument that is an arithmetic expression by its written shape
    /// (an operator, a sign, enclosing parentheses) is screened: <see cref="BindExpr"/>, or
    /// <see cref="BindGroupedFunctionArgumentExpr"/> for a parenthesized sole operand.</summary>
    public BoundExpr BindFunctionArgumentExpr(IParseTree node) => BindExprCore(node, OperandContext.FunctionArgument);

    /// <summary>Bind a PARENTHESIZED SOLE intrinsic-function argument, <c>(N)</c> (<see cref="OperandContext.GroupedFunctionArgument"/>,
    /// an arithmetic expression, so §2023:8.8.1.1's class screen governs it, and also a boolean expression enclosed in
    /// parentheses (§2023:8.8.2), so a class-boolean item or function passes the screen.</summary>
    public BoundExpr BindGroupedFunctionArgumentExpr(IParseTree node) => BindExprCore(node, OperandContext.GroupedFunctionArgument);

    /// <summary>The ONE recursive expression spine. <paramref name="context"/> rides every recursive call rather
    /// than living in a field — the same discipline the render-side receiver follows (P7 Step 3: "travels by
    /// parameter into every public entry, never mutable context state"), and for the same reason: ambient state
    /// goes stale across a re-entrant descent.</summary>
    private BoundExpr BindExprCore(IParseTree node, OperandContext context) => (node switch
    {
        Core.ArithmeticExpressionContext a => ctx.OperationArithmetic(a) is { } native
            ? BindOperation(a, context, native) : BindExprCore(a.GetChild(0), context),
        Core.AdditiveExpressionContext or Core.MultiplicativeExpressionContext => BindChain(node, context),
        Core.PowerExpressionContext p => BindPower(p, context),
        Core.UnaryExpressionContext u => u.primaryExpression() is { } pr ? BindExprCore(pr, context)
            : SignedZeroFloatingLiteral(u) is { } refused ? refused
            : u.addOp().GetText() == "-" ? new BoundNegate(BindExprCore(u.unaryExpression(), context))
                : BindExprCore(u.unaryExpression(), context),
        Core.PrimaryExpressionContext pe => BindPrimary(pe, context),
        Core.LiteralContext l => NumLiteral(l),
        Core.DataReferenceContext d => RefExpr(d, context),
        _ => BindOperandExprCore(node, context),   // operand wrappers (sendingOperand, arithmeticPhraseOperand, …)
    }).PlacedAt(node as Antlr4.Runtime.ParserRuleContext);

    /// <summary>A floating-point literal whose own sign breaks §2023:8.3.3.3.3 SR4 ("neither the significand nor the exponent shall have a
    /// negative sign" when the digits of the significand are all zero), reported as the literal it is; null for every other operand. A
    /// sign that a space does not follow is no unary operator (§2023:8.8.1.1) and belongs to the literal, and the grammar reads both as
    /// <c>addOp unaryExpression</c>.</summary>
    private BoundExpr? SignedZeroFloatingLiteral(Core.UnaryExpressionContext signed)
    {
        if (signed.unaryExpression()?.primaryExpression()?.numericLiteral() is not { } literal
            || signed.addOp().Stop.StopIndex + 1 != literal.Start.StartIndex) return null;
        string text = signed.addOp().GetText() + literal.GetText();
        string canonical = NumericLiteral.Normalize(text, ctx.Data.State.Configuration.DecimalPointIsComma, out _);
        if (SpecialNamesBinder.FloatingFormIssue(canonical, ctx.Edition.Edition.Year) is not NumericLiteral.FloatingLiteralIssue.ZeroForm) return null;
        using var at = ctx.Edition.At(signed);
        return host.Literal.NumericLiteralExpr(text);
    }

    /// <summary>An arithmetic expression that is an operation of its own under ARITHMETIC IS STANDARD, bound under the arithmetic
    /// its own operands put in force and stamped with it (§2002:8.8.1.3; <see cref="BinderContext.OperationArithmetic"/>).</summary>
    private BoundExpr BindOperation(Core.ArithmeticExpressionContext a, OperandContext context, bool native)
    {
        using var arithmetic = ctx.InOperationArithmetic(native);
        return BindExprCore(a.GetChild(0), context) with { NativeArithmeticOperation = native };
    }

    /// <summary>A numeric literal expression from a <c>literal</c> node, mapping a figurative ZERO (incl. <c>ALL ZEROS</c>)
    /// to <c>0</c> (ISO §2023:8.3.3.6.3 SR1a / §2023:8.3.3.6.4 GR4 — ZERO is the one figurative a numeric literal admits, and it is the numeric value 0); a non-numeric figurative (SPACE / HIGH-VALUE / …)
    /// in a numeric context is a loud error rather than the raw word rendered as an identifier. A national or
    /// boolean literal is NOT a numeric operand (§2023:8.8.1.1 — arithmetic operands shall be numeric): COBOL0844
    /// at bind, never raw literal text spliced into the generated expression.</summary>
    /// <param name="positionRule">See <see cref="ArithmeticOperandScreen.NonNumericInNumericContext"/>. Threaded so the WRAPPED literal
    /// form (<c>literal : numericLiteral | nonNumericLiteral</c>) names the same position clause the BARE
    /// <c>nonNumericLiteral</c> arm does — before this, <c>IF "ABC" IS POSITIVE</c> cited §2023:8.8.4.7.3 SR1 and the
    /// wrapped spelling of the same operand cited §2023:8.8.1.1 alone. The remaining two delegating
    /// arms — <c>BindExprCore</c> and <c>RefExpr</c> — still cite §2023:8.8.1.1 alone; that residue is DECLARED in
    /// docs/rearchitecture/DESIGN-binder-bound-tree.md's funnel entry table rather than left to be rediscovered.</param>
    private BoundExpr NumLiteral(Core.LiteralContext lit, string? positionRule = null, ArithmeticStatementRule? statement = null)
    {
        using var _ = ctx.Edition.At(lit);   // the literal's own position, for the range screen
        return host.ArithmeticOperand.NonNumericInNumericContext(lit.nonNumericLiteral(), WrittenSource.Of(lit), positionRule, statement)
            ?? host.Literal.NumericLiteralExpr(lit.GetText()).PlacedAt(lit);
    }

    /// <summary>A COMPUTE right side that parsed as a boolean-expression but is a sole figurative ZERO
    /// (<see cref="ComputeFormats.SoleFigurativeZero"/>), read as the Format 1 arithmetic expression §2023:8.8.1.1 makes it:
    /// through the ONE numeric-context reading every arithmetic operand takes, so <c>ALL ZERO</c> meets the same
    /// §2023:8.3.3.6.3 SR1a edition gate as in <c>ADD ALL ZERO TO X</c>.
    /// <para>Below COBOL-2002 the same reading takes EVERY sole nonnumeric-literal right side (<c>COMPUTE A = "5"</c>,
    /// <c>= SPACE</c>, <c>= ALL "1"</c>): 1985 has no boolean COMPUTE, so the parse's boolean alternative is no Format 2
    /// there and the operand is refused as the non-numeric arithmetic operand it is (§1985:VI.6.2.1).</para></summary>
    internal BoundExpr ComputeSoleLiteralOperand(Core.NonNumericLiteralContext literal) =>
        host.ArithmeticOperand.NonNumericInNumericContext(literal, WrittenSource.Of(literal), positionRule: null)
        ?? throw new InvalidOperationException("a sole COMPUTE literal right side has no nonnumeric-literal node");

    private BoundExpr BindChain(IParseTree node, OperandContext context)
    {
        // The operands are evaluated left to right (§2023:14.6.4 GR7) and the operations follow them: `A + FUNCTION F` adds the A of
        // before F's activation (OperandOrder.Sequence).
        var order = host.OperandOrder.Operands();
        List<BoundExpr> operands = [];
        List<char> operators = [];
        foreach (var child in StatementBinder.Children(node))
        {
            if (child is Core.AddOpContext or Core.MulOpContext) { operators.Add(child.GetText()[0]); continue; }
            operands.Add(order.Expr(() => BindExprCore(child, context)));
        }
        if (operands.Count == 0) return new BoundNumLiteral("0");
        BoundExpr acc = order.Of(operands[0]);
        for (int i = 1; i < operands.Count; i++) acc = new BoundBinary(acc, operators[i - 1], order.Of(operands[i]));
        return acc;
    }

    private BoundExpr BindPower(Core.PowerExpressionContext p, OperandContext context)
    {
        var bases = p.unaryExpression();
        var order = host.OperandOrder.Operands();   // §2023:14.6.4 GR7, as in BindChain
        var operands = bases.Select(b => order.Expr(() => BindExprCore(b, context))).ToList();
        BoundExpr acc = order.Of(operands[0]);
        // Which edition's negative-base rule the power obeys: §1985:VI.6.2.3 GR5c at 85, §2023:8.8.1.2 GR6c from 2002.
        bool realRoots = !DialectBehaviors.IsActive(DialectBehavior.NegativeBaseRequiresIntegerExponent, ctx.Edition.Edition.Year);
        for (int i = 1; i < operands.Count; i++) acc = new BoundPower(acc, order.Of(operands[i]), realRoots);
        return acc;
    }

    private BoundExpr BindPrimary(Core.PrimaryExpressionContext pe, OperandContext context)
    {
        using var _ = ctx.Edition.At(pe);   // every refusal below stands at the primary, not at the statement
        if (pe.numericLiteral() is { } num) return host.Literal.NumericLiteralExpr(num.GetText()).PlacedAt(pe);
        if (pe.ZERO_ARITH() is { } zero)
            return host.ArithmeticOperand.ZeroOperand(writtenAll: pe.ALL() is not null,
                (pe.ALL() is null ? "" : "ALL ") + ZeroTokenRewriter.WrittenWord(zero.Symbol), where: "");
        if (pe.dataReference() is { } dref) return RefExpr(dref, context);
        if (pe.arithmeticExpression() is { } paren) return BindExprCore(paren, context);
        // The two §2023:8.4.3.1.2 identifier formats that are NOT a data-name reference — Format 1 (a FUNCTION call,
        // ISO §15; StatementBinder.Intrinsics.cs) and Format 4 (an inline method invocation, §2023:8.4.3.4; kb/Work
        // take ONE entry, shared with the operand-wrapper walk, so both reach §2023:8.8.1.1's class screen.
        // Formats 5 and 6 — an object-view and SELF / SUPER — are identifiers of class object; they
        // take the same entry, whose screen refuses them in an arithmetic position by §2023:8.8.1.1's class rule.
        if (((Antlr4.Runtime.ParserRuleContext?)pe.functionCall() ?? pe.inlineMethodInvocation()
                ?? (Antlr4.Runtime.ParserRuleContext?)pe.objectView() ?? pe.selfAndSuper()) is { } id)
            return BindIdentifierOperand(id, context);
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, "primary-expression operand");
    }

    /// <summary>⛔ THE ONE ENTRY FOR AN OPERAND WRITTEN AS A FUNCTION-IDENTIFIER (ISO §2023:8.4.3.1.2 Format 1) OR AN
    /// INLINE METHOD INVOCATION (Format 4), from BOTH the expression spine (<see cref="BindPrimary"/>) and the
    /// operand-wrapper walk (<see cref="BindOperandExprCore"/>).
    /// <para>
    /// Both formats reference a TEMPORARY data item whose class is the result's — a function's by §2023:15.2 ("The type
    /// of a function is determined by the class and category of the unique data item that results from the
    /// evaluation of that function"), an invocation's by §2023:8.4.3.4.4 GR1 ("An inline method invocation references
    /// a temporary data item with the same class, category, and content as the temp-identifier") — so §2023:8.8.1.1
    /// ("An arithmetic expression may be an identifier referencing a numeric data item") asks of both the question
    /// <see cref="ArithmeticOperandScreen.OperandRef"/> asks of a data item, through the ONE classifier
    /// (<see cref="OperandClass.IsArithmeticOperandClass"/> over <see cref="IntrinsicBinder.OperandOf"/>),
    /// with the same dialect gate (strict rejects; --permissive decodes the digit characters).
    /// </para>
    /// <para>
    /// ⛔ WHY ONE ENTRY. The screen lives here, not INLINE in <see cref="BindPrimary"/>'s function arm, which covers
    /// only one arm of two dispatches: the walk's function arm — every arithmetic verb's written operand, e.g.
    /// <c>MULTIPLY FUNCTION UPPER-CASE("12") BY B</c> — must not bind the call UNSCREENED and digit-decode an alphanumeric
    /// function where COMPUTE draws COBOL0844; and each dispatch's inline-invocation arm is screened too
    /// (<c>COMPUTE N = O :: "GETNAME"</c> is rejected under STRICT; the data-item screen does not reach it through
    /// the temporary, because the invocation binds to a <see cref="BoundNumRef"/> and never passes
    /// <see cref="ArithmeticOperandScreen.OperandRef"/>).
    /// </para>
    /// <para>
    /// ⛔ BOTH ARITHMETIC CONTEXTS, and why that is safe. The window context serves genuinely
    /// arithmetic positions (SET amounts, VARYING FROM/BY, subscripts) AND relation / EVALUATE comparands, where a
    /// SOLE alphanumeric identifier is a legal §2023:8.8.4.2.1 operand (`IF FUNCTION LOWER-CASE(X) = Y`). The boundary
    /// is SOLE-vs-COMPOUND, not statement-vs-statement, so the comparand binders short-circuit the sole forms
    /// before the spine — <c>SoleOperand.FunctionCall</c> / <c>SoleOperand.OoIdentifier</c> in
    /// <c>RelationConditionBinder.ComparisonOperandOf</c>, which EVALUATE's operands also bind through — and this screen keys on the RULE
    /// (<c>Rules().NumericClassScreen</c>). ⛔ THE VERDICT READS THE CLASS, NOT ResultCategory:
    /// the storage model folds §2023:15.2 GR6's INDEX functions into category numeric.
    /// </para></summary>
    private BoundExpr BindIdentifierOperand(Antlr4.Runtime.ParserRuleContext id, OperandContext context, ArithmeticStatementRule? statement = null)
    {
        using var _ = ctx.Edition.At(id);   // every refusal below is about this identifier
        var bound = id switch
        {
            Core.FunctionCallContext fc => host.Intrinsic.BindIntrinsic(fc),
            Core.InlineMethodInvocationContext or Core.ObjectViewContext or Core.SelfAndSuperContext
                => host.OoIdentifier.OoBindOoIdentifier(id),
            _ => throw new InvalidOperationException(
                $"BindIdentifierOperand serves ISO §2023:8.4.3.1.2 Formats 1, 4, 5 and 6 only, not {id.GetType().Name}"),
        };
        return host.ArithmeticOperand.ScreenIdentifierOperand(bound, id, context, statement).PlacedAt(id);
    }

    /// <summary>Descend an operand-wrapper node to its inner arithmetic expression, or its leaf literal / data
    /// ref. The wrapper chain can nest the expression MORE than one level deep (<c>comparisonOperand →
    /// valueOperand → arithmeticExpression</c>, CobolExpressions.g4), so the walk is BREADTH-FIRST to the
    /// shallowest match — a depth-first leaf grab would collapse a multi-term operand to its first data
    /// reference.
    /// <para>
    /// ⛔ THE CLAUSE THAT MAKES IT BREADTH-FIRST is ISO §2023:8.8.4.7.3 SR1: "Arithmetic-expression-1 shall be any
    /// single numeric data item described with a usage other than a standard floating-point usage, or any form of
    /// arithmetic expression" — so a sign condition's operand is the WHOLE expression (NC250A IF--TEST-55/56),
    /// which a first-data-reference grab would silently truncate.
    /// </para></summary>
    /// <param name="positionRule">See <see cref="ArithmeticOperandScreen.NonNumericInNumericContext"/> — the clause closing this
    /// position's operand list, named in the diagnostic when the wrapper holds a non-numeric literal.</param>
    public BoundExpr BindOperandExpr(IParseTree node, string? positionRule = null) =>
        BindOperandExprCore(node, OperandContext.Arithmetic, positionRule);

    /// <summary>The INDEX-NAME-WINDOW twin of <see cref="BindOperandExpr"/>: the same breadth-first wrapper walk,
    /// run under <see cref="OperandContext.ArithmeticIndexNameWindow"/> so an index-name is a legal operand (ISO
    /// §2023:13.18.38.3 SR7 — "in the VARYING phrase of a PERFORM statement"; kb/Work R29) and an index DATA ITEM is
    /// not (§2023:13.18.60.3 SR10 has no PERFORM entry). It exists because PERFORM VARYING's FROM/BY
    /// slots are a <c>valueOperand</c> WRAPPER (§2023:14.9.28.2's brace group):
    /// <see cref="BindIndexNameWindowExpr"/> would reach <see cref="BindOperandExprCore"/> through
    /// <see cref="BindExprCore"/>'s default arm but could not thread <paramref name="positionRule"/>, so a
    /// non-numeric literal there cited §2023:8.8.1.1 alone instead of the rule that closes THAT operand list.</summary>
    /// <param name="positionRule">See <see cref="ArithmeticOperandScreen.NonNumericInNumericContext"/>.</param>
    public BoundExpr BindIndexNameWindowOperandExpr(IParseTree node, string? positionRule = null) =>
        BindOperandExprCore(node, OperandContext.ArithmeticIndexNameWindow, positionRule);

    /// <inheritdoc cref="BindOperandExpr"/>
    private BoundExpr BindOperandExprCore(IParseTree node, OperandContext context, string? positionRule = null, ArithmeticStatementRule? statement = null)
    {
        var queue = new Queue<IParseTree>();
        queue.Enqueue(node);
        while (queue.Count > 0)
        {
            var n = queue.Dequeue();
            for (int i = 0; i < n.ChildCount; i++)
            {
                var c = n.GetChild(i);
                if (c is Core.ArithmeticExpressionContext ae) return BindExprCore(ae, context);
                // ⛔ A FUNCTION CALL MUST BE CAUGHT HERE, BEFORE THE WALK CAN DESCEND INTO IT.
                // This walk is breadth-first over the wrapper's subtree looking for something bindable, and a
                // functionCall CONTAINS a dataReference — its argument. Without this arm the walk fell through to
                // the arm below and bound `FUNCTION SQRT(W-Z)` as plain `W-Z`: `ADD FUNCTION SQRT(W-Z) TO W-R`
                // with W-Z = 4 added FOUR instead of TWO. Silent, and it survives "does it compile" entirely —
                // it was caught only by checking the VALUE against the spec-derived answer.
                // The Format-4 twin — an inlineMethodInvocation — is caught here for the SAME reason: it CONTAINS
                // a dataReference (its receiver, and every identifier argument), so the walk would bind
                // `O :: "GET" (W)` as plain `O`. Both take the ONE entry BindPrimary uses, so §2023:8.8.1.1's class
                // screen reaches every arithmetic verb's written operand (this arm does not bind
                // the call UNSCREENED, digit-decoding an alphanumeric function COMPUTE rejects).
                // An object-view, SELF and SUPER take it for the refusal by class that a primary draws.
                if (c is Core.FunctionCallContext or Core.InlineMethodInvocationContext or Core.ObjectViewContext or Core.SelfAndSuperContext)
                    return BindIdentifierOperand((Antlr4.Runtime.ParserRuleContext)c, context, statement);
                // ⛔ A RECEIVING IDENTIFIER THAT IS NO DATA REFERENCE, READ IN ITS SENDING ROLE. The
                // mixed arithmetic operand (arithmeticPhraseOperand, the TO / FROM / BY / INTO operand of all four verbs) is
                // a `receivingIdentifier` in Format 1 and identifier-2's SENDING operand in Format 2, so a GIVING
                // statement reads the object-view, SELF, SUPER, NULL or address-identifier the receiving superset
                // parses. It CONTAINS a data reference (a view's subject, ADDRESS OF's identifier-1), so without this
                // arm the walk would bind `ADD 1 TO ADDRESS OF X GIVING Y` as plain X. None of them is numeric.
                if (c is Core.NonReceivableIdentifierContext or Core.AddressIdentifierContext
                    || (c is Core.DataAddressIdentifierContext && c.Parent is Core.ReceivingIdentifierContext))
                    return host.ArithmeticOperand.NotNumericIdentifier((Antlr4.Runtime.ParserRuleContext)c, statement);
                // ⛔ THE BARE nonNumericLiteral ARM, BEFORE the LiteralContext arm and for a
                // reason the tree hides: `valueOperand : arithmeticExpression | nonNumericLiteral` names
                // `nonNumericLiteral` DIRECTLY, bypassing the `literal : numericLiteral | nonNumericLiteral`
                // wrapper this walk knew — so a NonNumericLiteralContext is NOT a LiteralContext and matched no
                // arm at all. The queue drained and the fallback below returned zero: `IF "ABC" IS POSITIVE`
                // compiled clean and evaluated `0 > 0`. Routed through the ONE numeric-context literal reading,
                // never a second copy of the dispatch.
                if (c is Core.NonNumericLiteralContext nn
                    && host.ArithmeticOperand.NonNumericInNumericContext(nn, WrittenSource.Of(nn), positionRule) is { } nnx) return nnx;
                if (c is Core.LiteralContext l) return NumLiteral(l, positionRule, statement);
                if (c is Core.DataReferenceContext d) return RefExpr(d, context, statement);
                queue.Enqueue(c);
            }
        }
        // ⛔ A WRAPPER HOLDING NOTHING BINDABLE FAILS LOUD. It does not `return new
        // BoundNumLiteral("0")`: "a new operand alternative that nobody adds an arm for" must not degrade to `0`
        // rather than failing. Every reachable shape has an arm above, so the
        // next alternative added to `valueOperand` fails at the wrong-stage boundary (DESIGN §1.4)
        // instead of computing zero; an ALREADY-errored parse reaching here costs nothing, because the compile
        // has already failed. `OperandWalkCoverageTests` enumerates the served rules from the .g4 so the arm is
        // added at BUILD time, not after the wrong answer ships.
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"operand wrapper '{WrittenSource.Of(node)}' with no bindable content");
    }
}
