// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The VARYING phrase of the PERFORM statement (§2023:14.9.28.2 varying-phrase; §2023:14.9.28.4 GR12/GR13): its induction
/// levels, the operand positions (<see cref="VaryingSlot"/>) with the brace group and evaluation window of each, and the
/// §2023:14.9.28.3 SR3/SR4/SR5/SR6 operand rules. Its one asker is the PERFORM statement's control-phrase resolver.
///
/// <para>⛔ THE OPERAND'S KIND IS DECIDED EXACTLY ONCE, HERE. Every rule about a varying-phrase operand keys on
/// the same three-way question the printed format asks — is this slot holding a LITERAL, an INDEX-NAME or an
/// IDENTIFIER? — so the answer is computed where the operand is bound (<see cref="VaryingOperand"/>) and carried
/// on the bound level (<see cref="VaryingOperandKind"/>). Before this, SR4/SR5/SR6 were absent entirely and the
/// §2023:14.9.28.4 GR3 guard re-derived the kind in the EMITTER from a bound-node C# type, which is one identifier
/// SHAPE and not the rule's question.</para>
/// </summary>
internal sealed class PerformVaryingBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind a VARYING phrase (ISO §2023:14.9.28, the VARYING phrase of Formats 1 and 2 — §2023:14.9.28.4
    /// GR12/GR13; §2023:14.9.28.2 prints three formats and none of them is "VARYING") into its ordered induction
    /// levels — the VARYING level first, then each AFTER level left-to-right. TEST AFTER is the phrase's own
    /// <c>TEST AFTER</c> (the AFTER tokens of the after-levels live in their sub-contexts, not here).</summary>
    internal BoundPerformControl BindVarying(Core.PerformVaryingContext v)
    {
        var levels = new List<VaryingLevel>();
        BoundPerformControl? refusal = null;   // a refused induction variable refuses the phrase; every level is bound first
        if (BindVaryingLevel(v.receivingIdentifier(), v.valueOperand(), v.performUntilTarget(), firstLevel: true) is { } head) levels.Add(head);
        else refusal = Unsupported($"PERFORM VARYING induction variable '{WrittenSource.Of(v.receivingIdentifier())}'");
        foreach (var a in v.performVaryingAfter())
        {
            if (BindVaryingLevel(a.receivingIdentifier(), a.valueOperand(), a.performUntilTarget(), firstLevel: false) is { } level) levels.Add(level);
            else refusal ??= Unsupported($"PERFORM VARYING AFTER induction variable '{WrittenSource.Of(a.receivingIdentifier())}'");
        }
        if (refusal is not null) return refusal;
        // §2023:14.9.28.4 GR3: an index-name varied/AFTER from an IDENTIFIER FROM whose value is non-positive raises
        // the fatal EC-RANGE-PERFORM-VARYING. Capture the enable flag NOW (F10/V3 template) so the emitter keeps
        // the directive-free output byte-identical (no check emitted when off).
        bool checkIndexRange = ctx.EcState.Turn.Enabled("EC-RANGE-PERFORM-VARYING", null, v.Start.Line);
        // §1985:VI.6.21.4 GR10d 1 augments the outer variable BEFORE setting the inner one; §2002 and §2023:14.9.28.4
        // GR13 e) 2 a–c set the inner one first.
        bool augmentOuterFirst = !DialectBehaviors.IsActive(DialectBehavior.PerformVaryingInitInnerBeforeAugmentOuter, ctx.Edition.Edition.Year);
        return new PerformVarying(levels, v.TEST() is not null && v.AFTER() is not null, augmentOuterFirst, checkIndexRange);
    }

    /// <summary>The refusal node of an induction level that does not bind.</summary>
    private BoundPerformControl Unsupported(string feature) => new PerformTimes(BoundFailure.Unbuilt<BoundOperandError>(ctx.Edition, feature));

    /// <summary>A varying-phrase operand POSITION. It is an enum and not a bool because the position IS the rule:
    /// the §2023:14.9.28.3 operand rules and the §2023:14.9.28.4 GR12 evaluation WINDOW are both functions of it, so a new
    /// position gets both answers by being added here rather than by someone remembering two call sites.</summary>
    private enum VaryingSlot
    {
        /// <summary>The VARYING level's FROM — identifier-3 / index-name-2 / literal-1.</summary>
        FirstFrom,
        /// <summary>An AFTER level's FROM — identifier-6 / index-name-4 / literal-3.</summary>
        AfterFrom,
        /// <summary>Any level's BY — identifier-4 / literal-2, identifier-7 / literal-4.</summary>
        By,
    }

    /// <summary>⛔ THE EVALUATION WINDOW OF EACH VARYING-PHRASE OPERAND, WRITTEN ONCE. ISO
    /// §2023:14.9.28.4 GR12 states it as one sentence: "Item identification for identifier-3, identifier-4,
    /// identifier-6, identifier-7, index-name-2, and index-name-4 is done each time the content of the data item
    /// referenced by the identifier or the index referenced by the index-name is used in a SETTING or AUGMENTING
    /// operation" — so every FROM and every BY is re-read per OPERATION, and a function reference in one
    /// activates per operation (§2023:8.4.3.2.4 GR1/GR6a).
    /// <para>The FIRST level's FROM is the one slot whose setting operation happens exactly ONCE per execution of
    /// the statement — GR13 a) (TEST BEFORE) and GR13 b) (TEST AFTER) both initialize it before any transfer of
    /// control and never again — so the statement-scoped hoist is EXACT for it and it alone. Every other slot
    /// (an AFTER level's FROM, re-initialized on each outer augment by GR13 e) 2 a. / GR13 c) 4; any BY, read at
    /// every augment) must carry its activations to the site. <c>PerformVaryingOperandWindowTests</c> is the
    /// drift test that re-derives this table from GR12's sentence.</para></summary>
    private static bool IsPerEvaluationWindow(VaryingSlot slot) => slot is not VaryingSlot.FirstFrom;

    /// <summary>⛔ THE BRACE GROUP EACH SLOT PRINTS, WRITTEN ONCE. §2023:14.9.28.2's varying-phrase prints
    /// FROM { identifier-3 | index-name-2 | literal-1 } and BY { identifier-4 | literal-2 } (the AFTER phrase's FROM and BY
    /// the same), and §1985:VI.6.21.2 prints the same two braces, so an index-name is an operand of FROM and never of BY at
    /// any edition. A slot × kind question, so a new slot or kind is answered here rather than by a test at one call
    /// site.</summary>
    private static bool Admits(VaryingSlot slot, VaryingOperandKind kind) => kind switch
    {
        VaryingOperandKind.Identifier or VaryingOperandKind.Literal => true,
        VaryingOperandKind.IndexName => slot is not VaryingSlot.By,
        _ => false,
    };

    /// <summary>One varying-phrase operand, classified against the brace group the general format prints.</summary>
    /// <param name="Kind">Which alternative of the brace group this operand is (or <c>Invalid</c>).</param>
    /// <param name="Expr">The bound operand, with its per-evaluation activations attached where the slot's
    /// window requires them.</param>
    /// <param name="Literal">The literal's value when <paramref name="Kind"/> is <c>Literal</c> and the text
    /// parses — SR4 b) ("a positive integer"), SR4 c) ("a nonzero integer") and SR6 ("shall not be zero") are
    /// value tests, and they are decidable entirely at compile time because they constrain a LITERAL.</param>
    /// <param name="IsInteger">The §2023:5.5 SR2 integer test, through the ONE classifier
    /// (<see cref="OperandClass.IsIntegerOperand(BoundExpr)"/>).</param>
    /// <param name="Text">The operand as written, for the diagnostics.</param>
    /// <param name="Present">False for an OMITTED BY phrase — §2023:14.9.28.4 GR12 "For any BY phrase that is
    /// omitted, the augment value is 1", and the SR4 c) / SR5 c) / SR6 rules all speak of "the literal in the BY
    /// phrase", which an omitted phrase does not have.</param>
    private readonly record struct VaryingOperand(
        VaryingOperandKind Kind, BoundExpr Expr, CobolDec? Literal, bool IsInteger, string Text,
        Core.ValueOperandContext? Written = null)
    {
        /// <summary>Whether the operand is written: an omitted BY phrase stands for the literal 1.</summary>
        public bool Present => Written is not null;
    }

    /// <summary>The omitted BY phrase: augment value 1 (§2023:14.9.28.4 GR12), subject to no operand rule.</summary>
    private static readonly VaryingOperand OmittedBy =
        new(VaryingOperandKind.Literal, new BoundNumLiteral("1"), new CobolDec(1, 0), true, "1");

    /// <summary>One induction level: the variable is a SET-style target (index-name or data item); the operand
    /// array is [FROM] or [FROM, BY].</summary>
    private VaryingLevel? BindVaryingLevel(
        Core.ReceivingIdentifierContext varied, Core.ValueOperandContext[] ops, Core.PerformUntilTargetContext until,
        bool firstLevel)
    {
        // identifier-2 / identifier-5 is augmented — a RECEIVING operand, so an identifier format that is never one
        // (SELF, NULL, a view, an address-identifier) is refused by its own rule at the chokepoint.
        if (varied.dataReference() is not { } dref)
        {
            _ = host.Receiving.ResolveReceiving(varied);
            return null;
        }
        var var = host.Operand.SetTargetOf(dref);   // null when it was refused: FROM, BY and UNTIL are bound all the same, so each reports its own fault
        // §2023:14.9.28.4 GR12: "Item identification for identifier-2, identifier-5, index-name-1, or index-name-3 is done each
        // time the content of the data item referenced by the identifier ... is set or augmented", so ControlFlowEmitter
        // places an object-property induction variable's accessors around each setting and augmenting store, where the
        // UNTIL condition's next evaluation sees the value (accessors around the whole PERFORM would leave the condition reading
        // the property's old value, and the loop would never end).
        if (var is SetPlaceTarget { Place: var claimed }) ctx.Data.Procedure.ClaimInterleavedReceiver(claimed);
        // §2023:14.9.28.3 SR2 — "Each identifier shall reference a numeric elementary item described in the data
        // division": the varied identifier is a class-closed position of the ONE operand-class screen. A PIC X
        // induction variable is refused here, not compiled to throw at run time.
        if (var is SetPlaceTarget { Place: var vp }
            && !OperandClassScreen.Screen(ctx.Edition, OperandPositions.PerformVaryingIdentifier, vp, WrittenSource.Of(dref)))
            ctx.Data.Procedure.WithdrawReceiver(vp);
        var from = BindVaryingOperand(ops[0], firstLevel ? VaryingSlot.FirstFrom : VaryingSlot.AfterFrom);
        var by = ops.Length > 1 ? BindVaryingOperand(ops[1], VaryingSlot.By) : OmittedBy;
        if (var is not null) CheckVaryingOperandRules(dref, var, from, by);
        var untilMark = host.Window.Mark;
        // The varying-phrase prints `UNTIL condition-1` / `UNTIL condition-2`: an EXIT here is the superset
        // spelling CheckUntilExitPlacement has already refused under §2023:14.9.28.3 SR8 (COBOL2954), so the level
        // carries a refused condition rather than a loop the program never asked for.
        var cond = until.condition() is { } c
            ? host.Cond.BindCondition(c)
            : BoundFailure.Refused<BoundConditionError>(ctx.Edition, "an UNTIL EXIT in the varying-phrase (ISO §2023:14.9.28.3 SR8)");
        return var is null ? null : new VaryingLevel(var, from.Expr, by.Expr, host.Window.AttachPerEvaluation(cond, untilMark), from.Kind);
    }

    /// <summary>Bind ONE operand of the varying phrase and classify it against the brace group §2023:14.9.28.2 prints.
    /// <para>The slot is parsed as <c>valueOperand</c> (a superset of the group) and narrowed HERE, so a shape
    /// the group does not print is named rather than becoming a bare parse error — and so the figurative ZERO
    /// §2023:8.3.3.6.3 SR1 permits (SR3 restricts every literal here to numeric, which is that rule's precondition)
    /// reaches the ONE numeric-context literal reading instead of failing to parse at all.</para></summary>
    private VaryingOperand BindVaryingOperand(Core.ValueOperandContext op, VaryingSlot slot)
    {
        using var atOperand = ctx.Edition.At(op);
        var mark = host.Window.Mark;
        // §2023:14.9.28.3 SR3 is the rule that closes THIS operand list, so a non-numeric literal is sent to it
        // rather than to §2023:8.8.1.1 alone. PERFORM VARYING is a §2023:13.18.38.3 SR7 index-name window (kb/Work R29) but
        // not on §2023:13.18.60.3 SR10's index-data-item list, and §2023:14.9.28.3 SR2 wants a numeric item.
        BoundExpr e = host.Expr.BindIndexNameWindowOperandExpr(op,
            ctx.Edition.Edition.Cite("\"Each literal represents a numeric literal\" (§1985:VI.6.21.3 SR5)",
                "\"Each literal shall be numeric\" (ISO §2023:14.9.28.3 SR3)",
                y2002: "\"Each literal shall be numeric\" (ISO §2002:14.8.27.2 SR3)", y2014: "\"Each literal shall be numeric\" (ISO §2014:14.9.27.2 SR3)"));
        // GR12's window, applied before anything else can read the operand: an operand whose setting/augmenting
        // operation repeats carries its function activations to that operation.
        if (IsPerEvaluationWindow(slot)) e = host.Window.AttachPerEvaluation(e, mark);

        // As written: GetText() would spell a ZERO the rewriter made arithmetic as its token text "0".
        string text = WrittenSource.Of(op);
        // ⛔ A SOLE FUNCTION-IDENTIFIER IS AN IDENTIFIER WHATEVER TREE THE BINDER LOWERED IT TO: FUNCTION LENGTH
        // of a variable-length group binds to a BoundBinary sum, which the tree-shape Classify below can only read as an
        // arithmetic expression. §2023:8.4.3.1.2 Format 1 makes a function-identifier an identifier (§2023:15.4: it references a temporary
        // data item), so the WRITTEN shape decides, through the one sole-primary reader every sender position asks
        // (SoleOperand.FunctionCall, SetSenders.Classify); a PARENTHESIZED function stays an arithmetic expression
        // (§2023:8.8.1.1) and keeps the Classify verdict.
        var soleFunction = e is not BoundExprError && op.arithmeticExpression() is { } written
            ? SoleOperand.FunctionCall(written) : null;
        bool functionIdentifier = soleFunction is not null;
        // FROM and BY print an identifier, not an arithmetic expression, so a numeric or integer function there is the COBOL-85
        // placement rule's (§1985:IV.4.3.8.3.3 SR4; IntrinsicBinder.ScreenIdentifierPlacement).
        if (soleFunction is not null)
            host.Intrinsic.ScreenIdentifierPlacement(soleFunction, e is BoundUdfEvaluatedExpr window ? window.Inner : e);
        // ⛔ ONLY A SOLE PRIMARY OR ONE SIGNED LITERAL IS A MEMBER OF THE BRACE GROUP (§2023:8.8.1.1, §2023:8.3.3.3.2 SR2):
        // the binder drops grouping parentheses and a separated unary sign, so Classify sees only the BoundNumRef or literal
        // underneath and would admit `BY (FUNCTION TWO)`, `BY + FUNCTION TWO` or `FROM + (1)` as the identifier or literal
        // §2023:14.9.28.2 prints. The WRITTEN shape decides, through the ONE sole-operand readers: a single unparenthesized primary
        // (SoleOperand.Primary, which a grouping parenthesis makes compound) or a single numeric literal with its contiguous sign (SoleOperand.NumericLiteral);
        // anything else written is an arithmetic expression.
        // GROUPING-PAREN-ONLY: the primary's own plain paren is the arithmetic grouping one, never the function-argument or subscript twin.
        bool arithmeticExpression = op.arithmeticExpression() is { } whole
            && !(SoleOperand.Primary(whole) is { } sole && sole.LPAREN() is null) && SoleOperand.NumericLiteral(whole) is null;
        var (kind, literal) = arithmeticExpression ? (VaryingOperandKind.Invalid, null)
            : functionIdentifier ? (VaryingOperandKind.Identifier, null) : Classify(e);
        if (!Admits(slot, kind) && e is not BoundExprError)
        {
            ctx.Edition.Error(DiagnosticCatalog.PerformVaryingOperandShape,
                $"'{text}' is not one of the operands {ctx.Edition.Edition.CiteRule("§1985:VI.6.21.2", "§2023:14.9.28.2", y2002: "§2002:14.8.27.1", y2014: "§2014:14.9.27.1")}'s varying-phrase prints in this slot — "
                + (slot is VaryingSlot.By
                    ? "the BY phrase's brace group is { identifier-4 | literal-2 }"
                    : "the FROM phrase's brace group is { identifier-3 | index-name-2 | literal-1 }")
                + (kind is VaryingOperandKind.IndexName
                    ? ". An index-name is not admitted here; SET a data item to the index's occurrence number and write that"
                    : ". An arithmetic expression is not admitted here; compute it into a data item first"));
            kind = VaryingOperandKind.Invalid;
        }
        // The §2023:5.5 SR2 integer test reads the function value through its OPERAND twin, so the LENGTH sum is the integer function
        // value it is (IntrinsicBinder.OperandOf marks it FunctionValue) and not the unmarked BoundBinary of an expression.
        // The per-evaluation carrier (BoundUdfEvaluatedExpr, the GR12 window's function activations) is transparent to the
        // TYPE as Classify makes it transparent to the KIND: the integer test reads the value the carrier wraps.
        var valued = e is BoundUdfEvaluatedExpr carrier ? carrier.Inner : e;
        bool isInteger = functionIdentifier
            ? OperandClass.IsIntegerOperand(IntrinsicBinder.OperandOf(valued, functionValue: true))
            : OperandClass.IsIntegerOperand(valued);
        return new VaryingOperand(kind, e, literal, isInteger, text, op);
    }

    /// <summary>The bound operand → its §2023:14.9.28.2 brace-group kind, plus a literal's value.
    /// <para>⛔ IT IS A TOTAL CLASSIFICATION OF THE OPERAND, NOT A LIST OF THE SHAPES SOMEONE HAPPENED TO THINK
    /// OF. Only the COMPOSITE shapes are Invalid: an identifier is EVERY §2023:8.4.3.1.2 identifier format — a
    /// (qualified, subscripted, reference-modified) data reference, a function-identifier, a user-function
    /// result, a special register — so a new reference node is an identifier automatically, which is precisely
    /// what the <c>is BoundNumRef</c> test it replaced could never be. A leading sign is part of
    /// the numeric literal (§2023:8.3.3.3.2 SR2), so a negated literal is a literal and a negated identifier is
    /// not an identifier.</para></summary>
    private static (VaryingOperandKind Kind, CobolDec? Literal) Classify(BoundExpr e) => e switch
    {
        BoundUdfEvaluatedExpr w => Classify(w.Inner),   // the per-evaluation carrier is transparent to the KIND
        BoundNumLiteral l => (VaryingOperandKind.Literal, ParseLiteral(l.Text)),
        BoundNegate n when Classify(n.Operand) is (VaryingOperandKind.Literal, var v) =>
            (VaryingOperandKind.Literal, v is { } value ? CobolDec.Negate(value) : null),
        BoundIndexRef => (VaryingOperandKind.IndexName, null),
        BoundBinary or BoundPower or BoundNegate or BoundExprError => (VaryingOperandKind.Invalid, null),
        _ => (VaryingOperandKind.Identifier, null),
    };

    /// <summary>A numeric literal's value in the compile-time carrier (<see cref="CtNumeric.TryParseLiteral"/>): exact for all 31 digits of a
    /// fixed-point literal and for the floating-point form, so SR4 b), SR4 c) and SR6 are asked of every literal. The bound text is
    /// canonical dot-decimal whatever the program's DECIMAL-POINT mode. Null only for a literal its own rules have refused.</summary>
    private static CobolDec? ParseLiteral(string text) =>
        CtNumeric.TryParseLiteral(text, out CobolDec value) ? value : null;

    /// <summary>ISO §2023:14.9.28.3 SR4, SR5 and SR6 over one bound level.
    ///
    /// <para>⛔ SR4 AND SR5 ARE TWO ARMS OF ONE QUESTION — which POSITION holds the index-name. SR4's premise is
    /// "an index-name is specified in the VARYING or AFTER phrase"; SR5's is "an index-name is specified in the
    /// FROM phrase". They are neither exclusive nor nested (both premises hold for
    /// <c>VARYING IX FROM JX BY N</c>), so both arms are asked, always, from the one place that knows both
    /// answers. A screen that asked only the VARYING position would be this project's most reproducible defect
    /// shape written again.</para>
    ///
    /// <para>SR6 ("The literal in the BY phrase shall not be zero") is unconditional and OVERLAPS SR4 c) where
    /// the varied item is an index-name; the stronger, unconditional rule is reported so a programmer is not
    /// told about a premise that is beside the point.</para></summary>
    private void CheckVaryingOperandRules(
        Core.DataReferenceContext dref, BoundSetTarget var, in VaryingOperand from, in VaryingOperand by)
    {
        bool varIsIndexName = var is SetIndexTarget;                     // SR4's premise
        bool fromIsIndexName = from.Kind is VaryingOperandKind.IndexName;   // SR5's premise

        if (varIsIndexName)
        {
            // a) "The identifier in the associated FROM and BY phrases shall reference an integer data item."
            if (from.Kind is VaryingOperandKind.Identifier && !from.IsInteger) Sr(from, "FROM", "SR4 a)",
                "The identifier in the associated FROM and BY phrases shall reference an integer data item",
                "SR7a", "The identifier in the associated FROM and BY phrases must reference an integer data item");
            if (by.Present && by.Kind is VaryingOperandKind.Identifier && !by.IsInteger) Sr(by, "BY", "SR4 a)",
                "The identifier in the associated FROM and BY phrases shall reference an integer data item",
                "SR7a", "The identifier in the associated FROM and BY phrases must reference an integer data item");
            // b) "The literal in the associated FROM phrase shall be a positive integer."
            if (from.Kind is VaryingOperandKind.Literal && !(from.IsInteger && from.Literal is { Sig: var fromSign } && fromSign > 0))
                Sr(from, "FROM", "SR4 b)", "The literal in the associated FROM phrase shall be a positive integer",
                    "SR7b", "The literal in the associated FROM phrase must be a positive integer");
        }
        if (fromIsIndexName)
        {
            // a) "The identifier in the associated VARYING or AFTER phrase shall reference an integer data item."
            // Asked of the SAME screen as SR2 — and only once SR2 has admitted the operand, so a PIC X variable
            // draws SR2 alone rather than both rules.
            if (var is SetPlaceTarget { Place: var p }
                && OperandClassScreen.Admits(OperandPositions.PerformVaryingIdentifier, p))
                OperandClassScreen.Screen(ctx.Edition, OperandPositions.PerformVaryingIdentifierFromIndex, p, WrittenSource.Of(dref));
            // b) "The identifier in the associated BY phrase shall reference an integer data item."
            if (by.Present && by.Kind is VaryingOperandKind.Identifier && !by.IsInteger) Sr(by, "BY", "SR5 b)",
                "The identifier in the associated BY phrase shall reference an integer data item",
                "SR8b", "The identifier in the associated BY phrase must reference an integer data item");
        }
        if (by is { Present: true, Kind: VaryingOperandKind.Literal })
        {
            // SR6 first — it is unconditional, and where SR4 c) also applies it is the stronger statement of the
            // same defect. §2023:14.9.28.4 GR12 makes the consequence concrete: the augment value would be 0, so no
            // induction variable ever changes and the UNTIL condition can never become true through the phrase.
            if (by.Literal is { } augment && augment.Sig == 0)
                Sr(by, "BY", "SR6", "The literal in the BY phrase shall not be zero",
                    "SR9", "Literal in the BY phrase must not be zero");
            // c) of SR4 ("a nonzero integer") and of SR5 ("an integer") — the residue once zero is out.
            else if (varIsIndexName && !by.IsInteger)
                Sr(by, "BY", "SR4 c)", "The literal in the associated BY phrase shall be a nonzero integer",
                    "SR7c", "The literal in the associated BY phrase must be a nonzero integer");
            else if (fromIsIndexName && !by.IsInteger)
                Sr(by, "BY", "SR5 c)", "The literal in the associated BY phrase shall be an integer",
                    "SR8c", "The literal in the associated BY phrase must be an integer");
        }

        // The 1985 text states each of these rules, in its own words and numbers: SR7 (an index-name in the VARYING or AFTER phrase),
        // SR8 (an index-name in the FROM phrase) and SR9 (the BY literal), so every arm passes its 1985 rule: a diagnostic at
        // --std 85 cites §1985:VI.6.21.3, never the 2023 clause (kb/Work PB4950).
        // §2002:14.8.27.2 and §2014:14.9.27.2 state the three rules in the same words as SR5, SR6 and SR7, one above 2023's.
        void Sr(in VaryingOperand operand, string phrase, string rule, string quoted, string rule1985, string quoted1985)
        {
            int space = rule.IndexOf(' ');
            using var atOperand = ctx.Edition.At(operand.Written);
            int number = int.Parse(space < 0 ? rule[2..] : rule[2..space], System.Globalization.CultureInfo.InvariantCulture);
            string earlier = $"SR{number + 1}{(space < 0 ? "" : rule[space..])}";
            ctx.Edition.Error(DiagnosticCatalog.PerformVaryingOperandRule,
                $"the PERFORM VARYING {phrase} operand '{operand.Text}' violates "
                + ctx.Edition.Edition.CiteRule($"§1985:VI.6.21.3 {rule1985}: \"{quoted1985}\"", $"§2023:14.9.28.3 {rule}: \"{quoted}\"",
                    $"§2002:14.8.27.2 {earlier}: \"{quoted}\"", $"§2014:14.9.27.2 {earlier}: \"{quoted}\""));
        }
    }
}
