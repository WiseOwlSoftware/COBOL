// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>
/// WHY an expression is being bound, which decides whether an ALPHANUMERIC operand is admissible in it (DA6).
/// <para>
/// The COBOL grammar production is named <c>arithmeticExpression</c> but is REUSED as the generic argument
/// expression, so one spine serves two rule sets and the leaf cannot tell them apart on its own:
/// </para>
/// <list type="bullet">
///   <item><see cref="Arithmetic"/> — ISO §2023:8.8.1.1: "An arithmetic expression may be an identifier referencing a
///         NUMERIC data item, a numeric literal, the figurative constant ZERO …". A group (never numeric: its
///         §2023:8.5.2.1 class is alphanumeric, boolean, national or its type-name), an elementary alphanumeric/national
///         item, and a reference-modified slice (§2023:8.4.3.3.4 GR6) are all inadmissible. This is the default and by
///         far the common case: COMPUTE, the arithmetic verbs, subscripts, reference-modifier offsets, relation
///         conditions, SET, PERFORM VARYING.</item>
///   <item><see cref="FunctionArgument"/> — governed instead by the individual function's §15.x ARGUMENT RULE,
///         which for the string functions explicitly admits alphanumeric data: <c>FUNCTION TRIM(S)</c>,
///         <c>SUBSTITUTE</c>, <c>FIND-STRING</c> and <c>CONVERT</c> over a <c>PIC X</c> item are all legal.</item>
///   <item><see cref="CallByValue"/> — governed by ISO §2023:14.9.4.3 SR22 ("identifier-4 shall be of class numeric,
///         object, or pointer"), a NARROWER rule than §2023:8.8.1.1 rather than a wider one. Binding it as arithmetic
///         happened to reject the right programs while citing the wrong rule.</item>
/// </list>
/// <para>
/// ⛔ This is an ENUM and not a <c>bool</c> deliberately. A boolean would read as <c>BindExpr(node, true)</c> at the
/// call site, would not survive the arrival of a third context, and — as an optional parameter — silently breaks
/// the method-group conversions this spine is used through (<c>Select(host.Expr.BindExpr)</c>). The public surface
/// is therefore three intention-revealing entry points over one private core, so no caller ever passes a flag.
/// </para></summary>
internal enum OperandContext
{
    /// <summary>An ISO §2023:8.8.1.1 arithmetic expression: numeric operands only.</summary>
    Arithmetic,

    /// <summary>An intrinsic-function argument: the function's own §15.x argument rule governs, so an alphanumeric
    /// operand may be perfectly legal here.</summary>
    FunctionArgument,

    /// <summary>
    /// A <c>CALL … USING BY VALUE</c> operand: ISO §2023:14.9.4.3 SR22 governs, NOT §2023:8.8.1.1.
    /// </summary>
    /// <remarks>
    /// ⛔ The grammar production is named <c>arithmeticExpression</c>, and the binder took that at its word and
    /// bound the operand as arithmetic — so DA6's §2023:8.8.1.1 screen fired on it and
    /// <c>CALL "PROG2" USING BY VALUE X</c> (X alphanumeric) was refused with a message about *arithmetic
    /// expressions* and a "digit-decoding extension". The VERDICT was right by accident — SR22 requires class
    /// numeric, object or pointer, so an alphanumeric operand is indeed illegal — but the rule quoted was not the
    /// rule broken, which tells the programmer to look in the wrong place. Caught by the pre-merge GnuCOBOL
    /// differential as a two-case AGREE_ACCEPT→WE_REJECT flip, then traced rather than waved through.
    /// <para>
    /// A production's NAME is not its operand's rule. This is the same shape DA6 recorded for itself: a rule
    /// enforced at a site that could not know its own context.
    /// </para>
    /// </remarks>
    CallByValue,

    /// <summary>The sending operand of an index-assignment SET statement written as ONE data reference (§2023:14.9.39.2 Format 1,
    /// <c>{ arithmetic-expression-1 | index-name-2 | identifier-2 }</c>): an INDEX-NAME is index-name-2 and an INDEX DATA ITEM is
    /// identifier-2, each an alternative of its own beside the arithmetic expression, so <c>SET IX TO IDN</c> is legal. The
    /// §2023:8.8.1.1 class screening is otherwise identical to <see cref="Arithmetic"/>.
    /// ⚠ NO OTHER SET AMOUNT IS HERE. The formats print arithmetic-expression-2 to -5 alone, and an arithmetic expression is built from
    /// "an identifier referencing a numeric data item" and numeric literals, so <c>SET IX UP BY IY</c>, <c>SET IX TO IY + 1</c>
    /// and <c>SET CAP TO IX</c> break §2023:8.8.1.1 though §2023:13.18.38.3 SR7 lists the SET statement.
    /// ⚠ A RELATION OPERAND IS NOT HERE. r7's "as an operand in a relation condition" and
    /// §2023:8.8.4.2.13's "Relation tests may be made only between" an index-name and a numeric data item or numeric
    /// literal name the relation's OPERAND, which <c>RelationConditionBinder.ComparisonOperandOf</c> binds through
    /// <c>FieldOperand</c> when it is a bare name. An operand that is an arithmetic expression
    /// (<c>IF N &lt; (K + 2)</c>, <c>IF IX + 1 = 4</c>) holds the name as an operand of the EXPRESSION, which §2023:8.8.1.1
    /// does not admit, so it binds under <see cref="Arithmetic"/>. R29 had bound the whole relation operand here and
    /// its golden read "inside an expression" as legal, a wider reading than r7 and §2023:8.8.4.2.13 give.</summary>
    ArithmeticIndexWindow,

    /// <summary>An arithmetic-expression position that §2023:13.18.38.3 SR7 lists and §2023:13.18.60.3 SR10 does NOT — a
    /// SUBSCRIPT and the VARYING phrase of a PERFORM statement. An index-NAME is a legal operand
    /// here (<c>T(IX + 1)</c>, <c>PERFORM … VARYING V FROM IX</c>); an index DATA ITEM is not, because SR10's
    /// closed list has no subscript and no PERFORM entry — so <c>E(IDX / 1)</c> and
    /// <c>PERFORM VARYING V FROM IDX</c> take §2023:8.8.1.1's class screen like any arithmetic operand.</summary>
    ArithmeticIndexNameWindow,

    /// <summary>A PARENTHESIZED SOLE intrinsic-function argument, <c>(N)</c> / <c>(3)</c> / <c>(FUNCTION f(…))</c>.
    /// Enclosing parentheses make it an arithmetic expression (§2023:8.4.3.2.3 SR8: "Argument-1 shall be an identifier, a literal, a
    /// boolean expression, or an arithmetic expression"; §2023:8.8.1.1), so §2023:8.8.1.1's class screen governs its operand — except that the same written shape is
    /// also "a boolean expression enclosed in parentheses" (§2023:8.8.2), which §2023:8.4.3.2.3 SR8 and §2023:15.45.3 AR1 admit as an argument, so
    /// a class-BOOLEAN item or function is admitted here beside the numeric ones (<see cref="OperandContextRules.Rules"/>' fourth
    /// axis). A compound argument (an operator, a unary sign) is no boolean expression and binds under
    /// <see cref="Arithmetic"/>.</summary>
    GroupedFunctionArgument,
}

/// <summary>⛔ THE TWO AXES EVERY OPERAND SLOT DECIDES, AS A TABLE. An operand position acquires ISO §2023:8.8.1.1 by
/// declaring that §2023:8.8.1.1 governs it, never BY DEFAULT by being handed to
/// <see cref="ExpressionBinder.BindExpr"/>, and the two questions it has to answer are recorded in this one table
/// that every site (including <c>ReferenceResolver</c>'s subscript reader) reads, never at the site itself.
/// <list type="number">
///   <item><b>NumericClassScreen</b> — does §2023:8.8.1.1's class-numeric screen govern this position, or does the
///         position have its own syntax rule? <c>CALL … BY VALUE</c> (§2023:14.9.4.3 SR22) and an intrinsic argument
///         (§2023:15.3) are governed by NARROWER rules of their own, so quoting §2023:8.8.1.1 at their programmer names a
///         rule that was not broken.</item>
///   <item><b>IndexNameScreen</b> — is the §2023:13.18.38.3 SR7 index-name screen applied HERE? r7's closed context
///         list is "as a subscript · PERFORM VARYING · SEARCH VARYING · SET · an operand in a relation
///         condition", which is exactly <see cref="OperandContext.ArithmeticIndexWindow"/> plus
///         <see cref="OperandContext.ArithmeticIndexNameWindow"/>; CALL BY VALUE is exempt because SR22 screens
///         the operand itself.</item>
///   <item><b>IndexDataItemAdmitted</b> — does §2023:13.18.60.3 SR10 admit a class-INDEX <i>data item</i> here?
///         ⛔ THIS IS A THIRD AXIS, NOT A CONSEQUENCE OF THE FIRST, and treating it as one was a measured
///         over-reach: SR10's list is "a SEARCH or SET statement, a relation condition, an intrinsic function
///         argument, an inline method invocation argument, the USING phrase of a procedure division header, or
///         the USING phrase of a CALL or INVOKE statement" — which is NOT §2023:13.18.38.3 SR7's list and NOT
///         §2023:8.8.1.1's class rule. Deriving it from "class index is not class numeric" rejected
///         <c>SET IN1 TO IDN1</c> in EIGHT NIST programs (IC106A · IC107A · IC207A · IC208A · NC131A · NC133A ·
///         NC135A · NC236A), every one of them a SET statement SR10 names outright. A rule that enumerates
///         CONTEXTS cannot be modelled as a property of the operand (feedback_model_the_rule_shape_not_one_case).
///         </item>
///   <item><b>BooleanOperandAdmitted</b> — does the position's written shape ALSO read as a boolean expression, so that a
///         class-boolean operand is as legal here as a numeric one? A parenthesized sole intrinsic argument is both "an
///         arithmetic expression" (§2023:8.8.1.1) and "a boolean expression enclosed in parentheses" (§2023:8.8.2), the two
///         alternatives §2023:8.4.3.2.3 SR8 lists; no other position does.</item>
/// </list>
/// ⛔ A NEW MEMBER CANNOT SILENTLY INHERIT §2023:8.8.1.1. The discard arm THROWS rather than defaulting — an enum
/// switch expression needs one at all (CS8509 covers the undeclared-value space, and this repository builds with
/// <c>TreatWarningsAsErrors</c>), and a defaulting arm is exactly the mechanism this table exists to remove: it
/// would hand a new context whichever answer the author of the default happened to prefer. `OperandContextRules`
/// is therefore guarded from OUTSIDE as well — <c>OperandContextRulesTests</c> enumerates
/// <c>Enum.GetValues&lt;OperandContext&gt;()</c> and calls this for each, and a second fact asserts no screen has
/// gone back to keying on a hand-written member list. That is what turns "which arm did I fix" — the
/// repository's most reproducible defect shape — into a question that cannot be asked.</summary>
internal static class OperandContextRules
{
    /// <summary>⛔ SR10's ANSWER AT AN EDITION — the one question an operand position asks about an index
    /// data item. The table's <c>IndexDataItemAdmitted</c> column is §2023:13.18.60.3 SR10's list, which is
    /// §2002:13.16.58.2 SR9's; the COBOL-85 list, §1985:VI.5.14.3 SR5 ("a SEARCH or SET statement, a relation condition,
    /// the USING phrase of a Procedure Division header, or the USING phrase of a CALL statement"), lacks "an intrinsic
    /// function argument", so below 2002 that row answers no. Every other row of the column is on both lists.</summary>
    internal static bool IndexDataItemAdmittedAt(this OperandContext c, EditionInfo edition) =>
        c.Rules().IndexDataItemAdmitted && (edition.IndexItemMayBeFunctionArgument || c != OperandContext.FunctionArgument);

    internal static (bool NumericClassScreen, bool IndexNameScreen, bool IndexDataItemAdmitted, bool BooleanOperandAdmitted) Rules(
        this OperandContext c) => c switch
    {
        //                                       §2023:8.8.1.1   §2023:13.18.38.3 SR7   §2023:13.18.60.3 SR10   §2023:8.8.2
        OperandContext.Arithmetic            => (true,      true,            false,              false),
        OperandContext.FunctionArgument      => (false,     true,            true,               false),   // SR10: "an intrinsic function argument"
        OperandContext.CallByValue           => (false,     false,           true,               false),   // SR10: "the USING phrase of a CALL"
        // A parenthesized sole argument: Arithmetic's row, plus the boolean expression the same written shape can be.
        OperandContext.GroupedFunctionArgument => (true,    true,            false,              true),
        // ⛔ THE TWO INDEX LISTS ARE DIFFERENT, SO THEY ARE TWO ROWS. r7 (index-NAME) lists "as
        // a subscript; in the VARYING phrase of a PERFORM statement; in the VARYING phrase of a SEARCH
        // statement; in the SET statement; as an operand in a relation condition". SR10 (index DATA ITEM)
        // lists "a SEARCH or SET statement, a relation condition, an intrinsic function argument, …". One
        // member serving both could not say no to an index data item in a subscript or PERFORM
        // VARYING, and every such site would answer SR10's question with r7's list.
        //   · the bare sender of an index-assignment SET: on BOTH. Every other SET amount is an arithmetic expression, which
        //     neither list opens to an index. (A relation condition and SEARCH are on both lists too, but their OPERAND is
        //     a bare name — FieldOperand — never an expression.)
        OperandContext.ArithmeticIndexWindow => (true,      false,           true,               false),
        //   · a subscript's compound segment, PERFORM VARYING FROM/BY: on r7's list only. (The SIMPLE
        //     subscript never comes through here — ReferenceResolver screens it by the same two rules.)
        OperandContext.ArithmeticIndexNameWindow => (true,  false,           false,              false),
        //   · the Report Writer's VARYING FROM/BY (§2023:13.18.64.2: plain arithmetic-expression-1/-2) is on
        //     NEITHER list, so it binds under Arithmetic — both screens on. It needs no member of its own: the
        //     row it would declare IS Arithmetic's.
        _ => throw new ArgumentOutOfRangeException(nameof(c), c,
            "a new OperandContext must declare ALL FOUR axes in OperandContextRules.Rules() — whether ISO "
            + "§2023:8.8.1.1's class screen governs the position, whether §2023:13.18.38.3 r7's index-name screen applies, "
            + "whether §2023:13.18.60.3 SR10 admits a class-index DATA item, and whether §2023:8.8.2 makes a class-boolean "
            + "operand a legal alternative to the numeric ones. A context that declares none "
            + "acquires §2023:8.8.1.1 by default, which is the shape of kb/Work PB169–PB172."),
    };
}

/// <summary>
/// The shared operand/expression/receiving spine (P7 Step 10q — the expression-spine flip; the plan’s
/// `Binding/Procedure/ExpressionBinder`, a SIBLING of <see cref="BinderContext"/>/<see cref="PhraseBlocks"/>,
/// deliberately NOT `Verbs/` — every verb binder consumes it). Three families over <see cref="BinderContext"/>:
/// the OPERAND family (LiteralOperand / national §2023:8.3.3.5 / boolean §2023:8.3.3.4 / figurative §2023:8.3.3.6.4 /
/// FieldOperand with the keyword-omitted-function, LINAGE-COUNTER §2023:8.4.3.14, RW-counter §2023:8.4.3.15 and
/// index-name §2023:13.18.38 interceptions), the EXPRESSION spine (<see cref="BindExpr"/> / BindChain / BindPower /
/// BindPrimary / the breadth-first <see cref="BindOperandExpr"/> wrapper descent / NumLiteral, with
/// <see cref="CheckLiteral"/> carrying its DECIMAL-POINT normalization + exponent-range window AS-IS (the digit capacity is asked by LiteralScreen) — the
/// sanctioned binder-side pattern), and the RECEIVING family (<see cref="ResolveReceiving"/> — THE one
/// receiving-side chokepoint — ResolveReceiving / ResolveReceivingAtStore / Receivers×3 / RoundingOf §2023:14.7.4). Host edges that remain
/// (host.Intrinsic / host.Rw) flip at 10t; the generic tree static Children STAYS on
/// <see cref="StatementBinder"/> (it is not expression-specific).
/// </summary>
internal sealed class ExpressionBinder(BinderContext ctx, StatementBinder host)
{
    /// <summary>The C# <c>long</c> index cell when <paramref name="dref"/> is an INDEXED BY index-name reference
    /// — bare or QUALIFIED (§2023:8.4.2.2.2 Format 3; §2023:8.4.2.2.3 SR6 — <c>SET IX OF T TO 1</c>) — else
    /// <see langword="null"/>. Index-names are a separate name class (<see cref="ForestSlice.IndexNames"/>), not the
    /// data-item tree; the ONE resolution <see cref="NameResolution.ResolveIndexName"/> counts the candidates, so
    /// a duplicated spelling written without the qualifiers that settle it is §2023:8.4.2.2.3 SR1's error — reported
    /// there, and still answered with an (inert) cell so the caller keeps the index-name shape instead of
    /// re-resolving the word as a data-name.</summary>
    public string? IndexFieldOf(Core.DataReferenceContext dref) => IndexRefOf(dref)?.Cell;

    /// <summary>The resolved index-name reference behind <see cref="IndexFieldOf"/> (cell and declaring table), or
    /// <see langword="null"/> when <paramref name="dref"/> is no index-name reference.</summary>
    private IndexRef? IndexRefOf(Core.DataReferenceContext dref)
    {
        if (WrittenQualifiedName.Of(dref) is not { } written) return null;
        foreach (var suffix in dref.dataReferenceSuffix())
        {
            // Only qualification: an index-name is never subscripted or reference-modified (§2023:8.4.2.2.2 Format 3
            // has neither), so such a reference is not an index-name reference.
            if (suffix.qualification() is not { } q || q.ChildCount != 2) return null;
        }
        var ix = ctx.Refs.Names.ResolveIndexName(written, dref);
        return ix.Outcome is IndexRefOutcome.NotAnIndexName ? null : ix;
    }

    /// <summary>The receiver an INDEXED BY index-name written as <paramref name="dref"/> is (SET, PERFORM VARYING, SEARCH VARYING), linked to
    /// the index-name's occurrence so the cross-reference finds the store (<see cref="ReferenceResolver.Linked(Bound.SetIndexTarget, Antlr4.Runtime.IToken)"/>);
    /// <see langword="null"/> when it is no index-name (<see cref="IndexFieldOf"/>).</summary>
    public SetIndexTarget? IndexTargetOf(Core.DataReferenceContext dref) =>
        IndexRefOf(dref) is { } ix ? ctx.Refs.Linked(new SetIndexTarget(ix.Cell, ix.Decl?.Table.Occurs), dref.Start) : null;

    /// <summary>A Format-1 / Format-2 SET receiving operand or a PERFORM VARYING induction variable: an INDEXED BY
    /// index-name (<see cref="IndexTargetOf"/>, its <c>long</c> field) or a resolvable data item (an index data item or an
    /// integer item — the emitter dispatches on its usage).
    /// <para>It applies NO class screen, and that is deliberate: SET's receiver and PERFORM VARYING's induction
    /// variable take different class rules. Each caller asks the ONE operand-class screen for its OWN position —
    /// <c>SetIndexBinder.BindIndexAssignment</c> for §2023:14.9.39.3 SR1, the varying phrase for §2023:14.9.28.3 SR2 /
    /// SR5 a). The FORMAT question is not carried here either — for SET, <see cref="SetFormatSelection"/> has already
    /// established that every receiver belongs to Format 1's or Format 2's brace.</para></summary>
    internal BoundSetTarget? SetTargetOf(Core.DataReferenceContext dref) =>
        host.Expr.IndexTargetOf(dref) is { } ix ? ix
        : host.Expr.ResolveReceivingAtStore(dref) is { } p ? new SetPlaceTarget(p)   // a SET receiver IS a receiving operand, identified as it is set (GR2)
        : null;

    // ── Operands & expressions ─────────────────────────────────────────────────────────────────────────────

    /// <summary>⛔ THE ONE <c>nonNumericLiteral</c> → <see cref="BoundOperand"/> MAPPING (ISO §2023:8.3.3). Returns
    /// <see langword="null"/> when the node is absent or is not a non-numeric literal, so each caller supplies its
    /// own fallback — a numeric literal for <see cref="LiteralOperand"/>, a named error for an intrinsic argument,
    /// the expression path for a comparison operand.
    /// <para>
    /// ⛔ WHY THIS IS EXTRACTED. This chain existed in THREE hand-maintained copies — here, in
    /// <c>IntrinsicBinder.NonNumericOperand</c>, and inline in <c>ConditionBinder</c>'s comparison-operand binder —
    /// and that duplication IS the defect DA3 reported. A hexadecimal-alphanumeric literal was simply MISSING from
    /// one copy, so <c>IF G = X"6162"</c> (conforming source) staged loud as a "comparison operand" at run time
    /// while the same literal worked in a MOVE. Three copies of one dispatch guarantee that the next literal form
    /// added will be wired into two of them; one copy makes the next form a one-line change.
    /// </para></summary>
    public BoundOperand? NonNumericLiteralOperand(Core.NonNumericLiteralContext? nn)
    {
        if (nn is null) return null;
        using var _ = ctx.Edition.At(nn);   // a refusal of this literal stands at the literal
        // A concatenation expression folds to its equivalent single literal at COMPILE time (ISO §2023:8.8.3.3
        // GR3 — "equivalent to a literal of the same class and value"): no BoundConcat node, no emitter leg;
        // the folded value rides the same operand shapes the plain literals produce (P10 Step 14).
        if (nn.concatenationExpression() is { } ce) return ConcatOperand(ce);
        if (nn.figurativeConstant() is { } fig) return FigurativeOperand(fig);
        // ⛔ DA3 — X"…" is an ALPHANUMERIC literal, not a separate species: §2023:8.3.3.2 Format 2 IS the
        // hexadecimal-alphanumeric FORMAT of the alphanumeric literal, and §2023:8.3.3.2.1 makes every format of it "of
        // the class and category alphanumeric" (both cite.py-verified). So it belongs wherever an alphanumeric
        // literal belongs — a relation condition (§2023:8.8.4.2.1 constrains only that not BOTH operands be
        // literals, so a literal on one side is admitted; there is no "§8.8.4.1.1" in the standard
        // (cite.py --check); the both-literals half is
        // StatementValidation.CheckRelationHasNonLiteralOperand's), MOVE, STRING, an
        // intrinsic argument. CobolLiteral.DecodeHex is the ONE hex codec (landed by DA1 for the §2023:12.3.7 ALPHABET
        // path); the one QuotedLiteral reader decodes through it.
        // National N"…" (§2023:8.3.3.5) / boolean B"…" (§2023:8.3.3.4) literals — LIVE (Phase 4a): the introduction
        // gate rides every occurrence (0900 below 2002); the length rule (COBOL0814) is LiteralScreen's, for
        // every class and position. The lexer already restricts a BOOLLIT's content to [01]+ (CobolLexer.g4).
        if (QuotedLiteral.In(nn) is { } literal) return QuotedLiteralOperand(literal, ctx.Edition);
        if (nn.predefinedNull() is { } pn) return RefusePredefinedNull(pn);
        return null;
    }

    /// <summary>The operand a non-numeric literal reads as WITHOUT reporting anything: the diagnostic-free twin of
    /// <see cref="NonNumericLiteralOperand"/> for a reader that only needs the value of an alphanumeric or national literal -- the
    /// callee name of a statement-funnel question that is not the literal's reporting site. A concatenation expression is the pure fold
    /// (<see cref="ConcatFolder.Peek"/>), and a figurative constant is the operand it always is; a boolean literal and NULL are null,
    /// which is what they are to such a reader (neither names a program).</summary>
    internal BoundOperand? PeekNonNumericLiteralOperand(Core.NonNumericLiteralContext? nn)
    {
        if (nn is null) return null;
        if (nn.concatenationExpression() is { } ce)
        {
            return ConcatFolder.StringLiteral(ConcatFolder.Peek(ce, ctx.Data.LiteralEnv), ctx.Edition);
        }
        if (nn.figurativeConstant() is { } fig) return FigurativeOperand(fig, report: null);
        return QuotedLiteral.In(nn) is { Class: not LiteralClass.Boolean } literal ? QuotedLiteralOperand(literal, ctx.Edition) : null;
    }

    /// <summary>A <c>literal</c> node as an operand: the non-numeric forms through the ONE
    /// <see cref="NonNumericLiteralOperand"/> mapping, else a numeric literal (its digit capacity is asked by
    /// LiteralScreen, ISO §2023:8.3.3.3.2).</summary>
    public BoundOperand LiteralOperand(Core.LiteralContext lit)
    {
        using var _ = ctx.Edition.At(lit);   // the exponent-range screen stands at the literal
        return (NonNumericLiteralOperand(lit.nonNumericLiteral())
            ?? NumericLiteralOperand(lit.GetText())).PlacedAt(lit);
    }

    /// <summary>⛔ THE ONE PRODUCER OF A NUMERIC LITERAL OPERAND THE PROGRAM WROTE (a literal, or the constant-name that
    /// substitutes one): the value is <see cref="CheckLiteral"/>'s canonical dot-decimal text, and the literal keeps
    /// the program's decimal separator for its character image. ISO §2023:14.9.11.4 GR1 leaves the conversion of a literal
    /// to the device to the implementor, and §2023:12.3.7.4 GR14a makes the comma the character "written in numeric
    /// literals to represent the decimal separator", so `DISPLAY 1,5` under DECIMAL-POINT IS COMMA shows `1,5`
    /// (DOC-A.1-56: the value is kept apart from the decimal separator its character image is written with).</summary>
    public BoundNumericLiteral NumericLiteralOperand(string asWritten) =>
        new(CheckLiteral(asWritten)) { DecimalSeparator = ctx.Data.State.Configuration.DecimalSeparator };

    /// <summary>The arithmetic-expression-tier twin of <see cref="NumericLiteralOperand"/>: the same literal, the same
    /// separator, as a <see cref="BoundNumLiteral"/> (it reaches a character image through
    /// <c>IntrinsicBinder.OperandOf</c>, e.g. a numeric literal argument of a function).</summary>
    private BoundNumLiteral NumericLiteralExpr(string asWritten) =>
        new(CheckLiteral(asWritten)) { DecimalSeparator = ctx.Data.State.Configuration.DecimalSeparator };

    /// <summary>⛔ THE ONE PRODUCER OF <see cref="BoundPredefinedNull"/> — the operand slot of a §2023:8.4.3.10.3 SR1
    /// context, which the predefined NULL may occupy: "it may be used only as a sending operand in an INITIALIZE or
    /// a SET statement; as an argument in a program-prototype format CALL statement, a function-prototype format
    /// function activation, or a method invocation; or in a pointer-or-object-reference relation condition" (SR1
    /// a; SR1 b's message-tag relation condition is the same relation slot). Every other slot binds through
    /// <see cref="NonNumericLiteralOperand"/>, which REFUSES NULL (COBOL2576) — so a slot nobody thought about is
    /// refused by construction instead of running NULL as LOW-VALUE.
    /// <para>Admission is not acceptance: each caller still decides NULL against its other operand or formal —
    /// the relation checkpoint's §2023:8.8.4.2.3 SR5 band (COBOL0869), the §2023:14.8.2 argument conformance
    /// (<c>ParameterConformance</c>), INITIALIZE's §2023:14.9.20.3 SR4 category agreement. A new caller
    /// must be an SR1 context.</para>
    /// <para>⛔ An SR1 context admits the predefined NULL only at an edition that HAS it: where §2023:8.9
    /// leaves NULL free (COBOL-85) the token names no declared item, and it is refused as every other slot refuses it
    /// there (<see cref="PredefinedNullRule.Report"/>'s undefined-reference arm).</para></summary>
    public BoundOperand? NullAdmittingOperand(Core.NonNumericLiteralContext? nn) =>
        nn?.predefinedNull() is { } pn
            ? UnreservedKeywordReference.IsFreeAt("NULL", ctx.Edition) ? RefusePredefinedNull(pn) : BoundPredefinedNull.Instance.PlacedAt(pn)
            : NonNumericLiteralOperand(nn)?.PlacedAt(nn);

    /// <summary>The <c>literal</c>-node twin of <see cref="NullAdmittingOperand(Core.NonNumericLiteralContext?)"/>
    /// — the same §2023:8.4.3.10.3 SR1 admission, else <see cref="LiteralOperand"/>'s mapping.</summary>
    public BoundOperand NullAdmittingOperand(Core.LiteralContext lit) =>
        NullAdmittingOperand(lit.nonNumericLiteral()) ?? NumericLiteralOperand(lit.GetText()).PlacedAt(lit);

    /// <summary>The §2023:8.4.3.10.3 SR1 refusal — the ONE diagnostic for NULL written in a slot the rule does not list.
    /// It replaced the per-statement NULL arms (the STOP/GOBACK status, DISPLAY, MOVE screens),
    /// each of which re-stated the rule for its own verb while every verb without an arm ran NULL as LOW-VALUE. The
    /// text is <see cref="PredefinedNullRule"/>'s, shared with the positions outside the operand model.</summary>
    private BoundOperandError RefusePredefinedNull(Core.PredefinedNullContext pn)
    {
        using var _ = ctx.Edition.At(pn);
        PredefinedNullRule.Report(ctx.Edition, "this operand position");
        return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"NULL at line {pn.Start.Line}");
    }

    /// <summary>Bind a §2023:8.8.3 concatenation expression as a literal operand: fold to the equivalent single
    /// literal (§2023:8.8.3.3 GR2/GR3 — the ONE ConcatFolder chokepoint enforces the §2023:8.8.3.2 SRs) and produce the
    /// SAME bound shape the equivalent plain literal would have produced ("may be used anywhere a literal of
    /// that class may be used"). The introduction gate (concat-operator-2002 → 0900 below 2002) rides the
    /// VersionConformancePass parse arm on recognition, not this bind path.</summary>
    public BoundStringLiteral ConcatOperand(Core.ConcatenationExpressionContext ce)
    {
        return ConcatFolder.StringLiteral(ConcatFolder.Fold(ce, ctx.Edition, ctx.Data.LiteralEnv), ctx.Edition);
    }

    /// <summary>Bind a quoted literal (<see cref="QuotedLiteral"/>): its decoded value in its class's category
    /// (§2023:8.3.3.2.1, §2023:8.3.3.4.1, §2023:8.3.3.5.1). An <c>N"…"</c> national literal (ISO §2023:8.3.3.5): the content repertoire is the FULL national
    /// character set — one UTF-16 char per position (D-N1, §2023:8.1.2 NOTE 2) — including characters above U+00FF: the
    /// alphanumeric↔national correspondence (Annex A.1 item 33 — the TOTAL UTF-16 identity, both directions)
    /// is live through FUNCTION DISPLAY-OF / NATIONAL-OF (§2023:15.26/§2023:15.66), so the former staged-loud Latin-1-only
    /// guard is lifted (P10 national wave). The §2023:8.3.3.5.3 SR1 length and SR5 grouping rules are the literal's
    /// own and LiteralScreen asks them of every literal token — never a binder funnel. A <c>B"…"</c> boolean
    /// literal (ISO §2023:8.3.3.4): SR2 ('0'/'1' only) is lexer-enforced, and the §2023:8.3.3.4.3 SR1 length rule is
    /// LiteralScreen's.</summary>
    public static BoundStringLiteral QuotedLiteralOperand(QuotedLiteral literal, EditionContext edition) =>
        // NationalLiteral2002 / BooleanLiteral2002 (the N"…" / B"…" literal introductions) are the literal token's format
        // gate, position-blind (LiteralScreen.GateFormat).
        ConcatFolder.StringLiteral(ConcatFolder.Folded.Of(literal), edition);

    /// <summary>Bind a figurative constant to a bound operand. <c>ALL "literal"</c> / <c>ALL X"…"</c> (a
    /// multi-character figurative, ISO §2023:8.3.3.6 Format 6) → <see cref="BoundAllLiteral"/>; <c>ALL ZEROS</c> etc.
    /// are the single-character figurative repeated to width, identical to the bare word.</summary>
    /// <remarks>
    /// ⛔ The HEXLIT arm was the FIFTH site of the hexadecimal-literal defect (fix-queue PB4), and the one the
    /// grammar had been ready for all along — <c>figurativeConstant</c> lists <c>ALL HEXLIT</c>, and this method
    /// tested only <c>STRINGLIT</c>, so <c>MOVE ALL X"41" TO X</c> parsed and then died at RUN time with
    /// "figurative constant 'ALLX\"41\"'". §2023:8.3.3.2 makes a hexadecimal literal one form of an ALPHANUMERIC
    /// literal, so Format 6's literal-1 admits it and the two arms are the same case.
    /// </remarks>
    public BoundOperand FigurativeOperand(Core.FigurativeConstantContext fig)
    {
        using var _ = ctx.Edition.At(fig);
        if (FigurativeOperand(fig, ctx.Edition) is { } known) return known;
        if (fig.cobolWord() is { } symWord)
        {
            ctx.Edition.Error(DiagnosticCatalog.SymbolicCharactersViolation, $"ALL {symWord.GetText()}: the word names "
                + "no constant-name (" + ctx.Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2") + ") and no symbolic-character — symbolic-character-1 shall be specified in "
                + "the SYMBOLIC CHARACTERS clause of the SPECIAL-NAMES paragraph (ISO §2023:8.3.3.6.3 SR4)");
            return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"ALL {symWord.GetText()}");
        }
        return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"figurative constant '{ConcatFolder.Spelling(fig)}'");
    }

    /// <summary>The operand of <paramref name="fig"/>, or null when it is no figurative constant this element knows (<c>ALL</c> of a word that
    /// is neither a constant-name nor a symbolic-character). Literal-1's own rules are reported to <paramref name="report"/>, or not at all
    /// for a reader that is not the constant's reporting site (<see cref="PeekNonNumericLiteralOperand"/>).</summary>
    private BoundOperand? FigurativeOperand(Core.FigurativeConstantContext fig, EditionContext? report)
    {
        // ⛔ ONE ARM FOR EVERY LITERAL-1 KIND: §2023:8.3.3.6.3 SR2 admits an alphanumeric (plain or
        // hexadecimal), boolean or national literal-1, and the category rides on the literal's class through
        // ConcatFolder.AllLiteral. Two arms of four were written here: `ALL B"1"` (the grammar HAD the token) parsed and
        // died at RUN time exactly as `ALL X"41"` once did — the PB4 shape, one arm later, under the remark that
        // records it — and `ALL N"…"` had no grammar arm at all. Literal-1 in every written shape — a quoted literal,
        // a §2023:8.8.3 concatenation expression, a constant-name — folds through the ONE reader, which
        // reports §2023:8.3.3.6.3 SR2 and the concatenation's §2023:8.8.3.2 rules.
        if (ConcatFolder.FoldAllLiteral(fig, ctx.Data.LiteralEnv, report) is { } literal1)
            return ConcatFolder.AllLiteral(literal1, ctx.Edition);
        // Format 7 — ALL symbolic-character-1 (§2023:8.3.3.6.2; §2023:12.3.7.4 GR11): the one-character
        // figurative the SYMBOLIC CHARACTERS clause defined, as the ALL literal of that character (§2023:8.3.3.6.4
        // GR10's "one or more of the character" IS the fill semantics BoundAllLiteral carries in every context).
        if (fig.cobolWord() is { } symWord)
        {
            if (ctx.Data.SpecialNames.SymbolicOf(symWord) is { } sym)
                return SymbolicOperand(sym) is BoundAllLiteral al7
                    ? al7 with { BeginsWithAll = true }   // the EXPLICIT ALL form — the word is written
                    : SymbolicOperand(sym);
            return null;
        }
        if (fig.zeroWord() is not null) return FigurativeOperand('Z');
        if (fig.spaceWord() is not null) return FigurativeOperand('S');
        if (fig.highValueWord() is not null) return FigurativeOperand('H');
        if (fig.lowValueWord() is not null) return FigurativeOperand('L');
        if (fig.quoteWord() is not null) return FigurativeOperand('Q');
        return null;
    }

    /// <summary>⛔ THE ONE PRODUCER OF A WRITTEN FIGURATIVE CONSTANT: the operand of <paramref name="kind"/>, with
    /// the digit its character is in the program's alphanumeric and national collating sequences when it is one (§2023:8.3.3.6.4
    /// GR2 repeats that character, GR6/GR7 read it from the receiver's class's sequence) — the bind-time facts
    /// <see cref="MoveClassifier.SendsNumber"/> reads, so no later phase re-derives the fill character to decide what kind of
    /// store it is.</summary>
    internal BoundFigurative FigurativeOperand(char kind)
    {
        var literals = ctx.Data.LiteralEnv;
        return new(kind)
        {
            AlphanumericDigit = FillDigit(kind, literals, PicCategory.Alphanumeric),
            NationalDigit = FillDigit(kind, literals, PicCategory.National),
            Fills = new FigurativeFills(literals.FigurativeCharacter(kind, PicCategory.Alphanumeric), literals.FigurativeCharacter(kind, PicCategory.National),
                literals.FigurativeCharacter(kind, PicCategory.Boolean)),
        };
    }

    /// <summary>The figurative's fill character in the <paramref name="context"/> sequence when it is a digit, else null.</summary>
    private static char? FillDigit(char kind, LiteralEnvironment literals, PicCategory context) =>
        kind is 'H' or 'L' or 'Q' && literals.FigurativeCharacter(kind, context) is var c and >= '0' and <= '9' ? c : null;

    /// <summary>⛔ THE ONE §2023:8.3.3.6.3 SR1a test: "If the literal is restricted to a numeric literal, the only
    /// figurative constant permitted is ZERO (ZEROS, ZEROES) without the ALL phrase." The grammar has a distinct
    /// <c>ALL zeroWord</c> alternative, so <c>zeroWord()</c> alone also answers true for <c>ALL ZERO</c>. The ALL
    /// test is part of the rule, and the numeric-restricted literal positions of CALL §2023:14.9.4.3 SR23
    /// and INVOKE §2023:14.9.23.3 SR16 ask it here. ⚠ The ALL half has an EDITION edge (VCR Table 7 row 7.28): at 85 the word ALL before ZERO is redundant, so the arithmetic operand does not ask this
    /// strict test — <see cref="ZeroOperand"/> routes <c>ALL ZERO</c> through
    /// <see cref="FigurativeAssociation.GateAllZeroAsNumeric"/>; the CALL and INVOKE positions are
    /// COBOL-2002 constructs, where this strict test and the gate agree.</summary>
    internal static bool IsNumericRestrictedZero(Core.FigurativeConstantContext? fig) =>
        fig?.zeroWord() is not null && fig.ALL() is null;

    /// <summary>The bound operand of a symbolic character (§2023:12.3.7.4 GR11): the ALL literal of its
    /// ONE character — GR10 ("one or more of the character") is the figurative fill in a fixed-length association
    /// (§2023:8.3.3.6.4 GR2) and one character where the context does not size it (GR3 b), exactly BoundAllLiteral's
    /// semantics in every consumer.</summary>
    internal static BoundOperand SymbolicOperand((string Value, bool National) sym) =>
        new BoundAllLiteral(sym.Value) { Category = sym.National ? PicCategory.National : PicCategory.Alphanumeric,
            BeginsWithAll = false };   // the BARE Format-7 reference — fill semantics without the word ALL

    public BoundOperand FieldOperand(Core.DataReferenceContext dref)
    {
        // ⛔ A DIAGNOSTIC ABOUT A REFERENCE STANDS AT THE REFERENCE, FOR EVERY ARM BELOW (the
        // post-resolution half): ReferenceResolver.ResolveImpl positions what the resolution reports,
        // and this scope positions what the mapping reports after it (the LINAGE-COUNTER refusal, a keyword-omitted
        // function's COBOL1543), so an operand on a continuation line is never reported at the statement's first token.
        using var _ = ctx.Edition.At(dref);
        return (ClassifyBareReference(dref) switch
        {
            BareDataReference.KeywordOmittedFunction k => IntrinsicBinder.OperandOf(k.Function, functionValue: true),
            BareDataReference.LinageCounter { File: { } lcf } => new BoundComputedOperand(new BoundLinageCounterRef(lcf)) { CounterRegisterValue = true },
            BareDataReference.LinageCounter l => BoundFailure.Refused<BoundOperandError>(ctx.Edition, l.Refusal),
            // A register read inside the computed wrapper; a BoundExprError there stays loud (§1.4).
            BareDataReference.ReportRegister rr => new BoundComputedOperand(rr.Value) { CounterRegisterValue = AlgebraicRanges.IsCounterRegister(rr.Value) },
            BareDataReference.IndexName ix => new BoundComputedOperand(new BoundIndexRef(ix.Field)),
            BareDataReference.LiteralAlias a => AliasOperand(a.Alias),
            BareDataReference.Resolved { Resolution: var r } => r.Place is { } p ? new BoundFieldOperand(p) : r.OperandError(ctx.Edition),
        }).PlacedAt(dref);
    }

    /// <summary>The operand of a SENDING reference to a counter register (LINE-COUNTER, PAGE-COUNTER, LINAGE-COUNTER), or null when
    /// <paramref name="dref"/> references none. Each is a "temporary unsigned integer data item" (§2023:8.4.3.15.4 GR1,
    /// §2023:8.4.3.14.4 GR1) that no program storage holds and no data description entry describes, so what a sending position reads is
    /// the register's value: an argument position that takes the operand's storage when there is some (CALL, INVOKE) asks this first.
    /// The place <see cref="ResolveReceiving(Core.DataReferenceContext)"/> builds for PAGE-COUNTER is a receiver's; its carrier is the runtime's own and no
    /// description of the register a conformance rule may read.</summary>
    internal BoundOperand? SendingRegisterOperand(Core.DataReferenceContext dref) =>
        dref.Register() is SpecialRegister.None ? null : FieldOperand(dref);

    /// <summary>⛔ THE ONE CLASSIFIER OF A BARE DATA REFERENCE: the special forms a <c>dataReference</c> may
    /// denote, asked in this one precedence, else the resolved place. <see cref="FieldOperand"/> and <see cref="RefExpr"/>
    /// project its answer; neither asks a form itself. Each probe that matches binds or reports exactly as it did when the
    /// two paths asked it, so the order IS the rule: a keyword-omitted function (§2023:8.4.3.2.3 SR2) before the LINAGE-COUNTER
    /// register (§2023:8.4.3.14), the report writer's LINE-COUNTER / PAGE-COUNTER (§2023:8.4.3.15) and VARYING counter
    /// (§2023:13.18.64.3 SR2) ahead of name resolution, then an index-name (§2023:13.18.38), then a constant-name or
    /// symbolic-character that stands for a literal, and only then the reference resolver.</summary>
    internal BareDataReference ClassifyBareReference(Core.DataReferenceContext dref) =>
        host.Intrinsic.KeywordOmittedFunction(dref) is { } kof ? new BareDataReference.KeywordOmittedFunction(kof)
        : dref.LINAGE_COUNTER() is not null ? new BareDataReference.LinageCounter(ctx.Refs.Counters.LinageFileOf(dref), WrittenSource.Of(dref))
        : host.Rw.CounterExpr(dref) is { } rcx ? new BareDataReference.ReportRegister(rcx)
        : host.Rw.VaryingExpr(dref) is { } rvx ? new BareDataReference.ReportRegister(rvx)
        : IndexFieldOf(dref) is { } ix ? new BareDataReference.IndexName(ix)
        : LiteralAliasOf(dref) is { } alias ? new BareDataReference.LiteralAlias(alias)
        : new BareDataReference.Resolved(ctx.Refs.Resolve(dref));

    /// <summary>Whether <paramref name="dref"/> names one of the forms <see cref="ClassifyBareReference"/> asks for after a function and before a data item: a
    /// report's VARYING counter, an index-name, a constant-name or a symbolic-character. Such a declared word is no intrinsic function's name unless the REPOSITORY
    /// paragraph makes it one (ISO §2023:8.3.2.1 SR5: "Intrinsic-function-names may be used as user-defined words").</summary>
    internal bool NamesAnotherForm(Core.DataReferenceContext dref) =>
        host.Rw.VaryingExpr(dref) is not null || IndexFieldOf(dref) is not null || LiteralAliasOf(dref) is not null;

    /// <summary>The §2023:13.18.38.3 SR7 screen for an operand slot OUTSIDE the five contexts that may reference an
    /// index-name (a subscript · PERFORM VARYING · SEARCH VARYING · SET · a relation-condition operand) — kb/Work
    /// R16. <see cref="FieldOperand"/> deliberately still BINDS the index-name (the r7-legal consumers share it),
    /// so each ILLEGAL slot screens the result: before this, DISPLAY/STRING/MOVE-to-string aborted at RUN TIME
    /// ("computed expression in a string context") and MOVE-to-numeric silently computed — against the same
    /// judgment COBOL0809 already applies to class-index DATA ITEMS in MOVE. Returns true when the operand
    /// was an index-name (the caller substitutes its own error operand or continues; the diagnostic is
    /// emitted here, once).
    /// <para>⛔ NO <c>--permissive</c> LANE HERE, AND THE REASON IS WRITTEN DOWN RATHER THAN INFERRED (kb/Work
    /// r7's four enforcement sites take ONE of two postures, chosen by what the SLOT IS: an ARITHMETIC
    /// position (<see cref="IndexNameExpr"/>, and <see cref="ReferenceResolver"/>'s ref-mod bound per §2023:8.4.3.3.3
    /// SR4) carries the GnuCOBOL occurrence-number coercion under <c>--permissive</c>; an IDENTIFIER slot — this
    /// screen's callers (DISPLAY, MOVE, STRING, the STOP RUN / GOBACK status operand) and
    /// <c>InspectBinder</c>'s — rejects in BOTH lanes, because the slot needs an IDENTIFIER and an occurrence
    /// number is not one, so there is no coercion to offer. <c>dialect_two_axes</c> constrains the leniencies
    /// this compiler implements; it does not require inventing one.</para></summary>
    public bool ScreenIndexNameOperand(BoundOperand op, string sourceText, string where)
    {
        using var _ = ctx.Edition.On(op);
        if (op is not BoundComputedOperand { Expr: BoundIndexRef }) return false;
        ctx.Edition.Error(DiagnosticCatalog.IndexNameContext,
            $"{where} references the index-name '{sourceText}', which is not an identifier "
            + $"({EditionInfo.Designated(ctx.Edition.Edition.NotAnIdentifier())}); {ctx.Edition.Edition.AdmitsIndexNameOnly()} as a subscript, in PERFORM/SEARCH "
            + "VARYING, in SET, or in a relation condition. SET a data item to the index first "
            + $"(SET data-item TO {sourceText}) and reference the data item");
        return true;
    }

    /// <summary>The reusable operand-CLASS screen: a statement operand slot whose syntax rule
    /// closes a class list ("shall not reference a data item of class …", or a closed reference list like
    /// §2023:13.18.60.3 SR10's for an index DATA item) rejects here, over the ONE classifier
    /// (<see cref="IntrinsicArgumentRules.ClassOf"/> — so "class pointer" spans data-, function- and
    /// program-pointer, class object the object references, class index the index data items, and the
    /// grammar-carried NULL word (class pointer via its CandidateClasses singleton — NULL is NOT a §2023:8.3.3.6.2
    /// figurative constant) rejects through the same gate). A figurative whose class the context would choose
    /// (ZERO, SPACE …) has no singleton class and passes untouched. Returns true when rejected.</summary>
    public bool ScreenOperandClass(BoundOperand op, IReadOnlyList<CobolClass> excluded, string sourceText,
        string where, string cite)
    {
        using var _ = ctx.Edition.On(op);
        if (IntrinsicArgumentRules.ClassOf(op) is not { } cls || !excluded.Contains(cls)) return false;
        ctx.Edition.Error(DiagnosticCatalog.OperandClassExcluded,
            $"{where} operand '{sourceText}' is {(cls is CobolClass.Index ? ctx.Edition.Edition.Choose("an index data item", "of class index") : $"of class {IntrinsicArgumentRules.ClassNameOf(op, cls)}")}, which the "
            + $"statement's rules exclude — {cite}");
        return true;
    }

    /// <summary>A word that stands for a LITERAL where the program wrote a data reference: a
    /// constant-name, whose effect "is as if literal-1 … were written where constant-name-1 is written" (ISO §2023:13.10.4
    /// GR1; §2023:13.10.3 SR2: it "may be used anywhere that a format specifies a literal"), or a symbolic-character, which
    /// "defines a figurative constant" (§2023:12.3.7.4 GR11a; §2023:8.3.2.2.29), and a figurative constant "may be used
    /// whenever 'literal' appears in a format" (§2023:8.3.3.6.3 SR1). Exactly one of <paramref name="Constant"/> and
    /// <paramref name="Symbolic"/> is set.</summary>
    /// <param name="Word">The word as written, for diagnostics.</param>
    internal sealed record LiteralAlias(string Word, ConstantDef? Constant, (string Value, bool National)? Symbolic)
    {
        /// <summary>A numeric constant-name: the one alias a numeric-literal position admits (a symbolic-character is
        /// never numeric — §2023:8.3.3.6.3 SR1a admits only ZERO where a literal is restricted to numeric).</summary>
        public bool IsNumeric => Constant is { Category: PicCategory.Numeric };

        /// <summary>The alias named for a diagnostic, with the rule that makes it a literal.</summary>
        public string Described => Constant is not null
            ? $"constant-name '{Word}', which substitutes the literal {Constant.RawText} (ISO §2023:13.10.4 GR1)"
            : $"symbolic-character '{Word}', a figurative constant (ISO §2023:12.3.7.4 GR11a)";
    }

    /// <summary>⛔ THE ONE LITERAL-ALIAS RESOLUTION: the constant-name table, then the SPECIAL-NAMES
    /// symbolic characters, for a BARE data reference — or <see langword="null"/>. Every procedure-division position
    /// that admits a literal asks HERE (an operand, an intrinsic argument, an INSPECT operand, CALL and INVOKE's
    /// literal-2, the receiving and numeric-expression refusals), so the next literal position gets both kinds by
    /// calling one method. A CALL Format-2 BY CONTENT or BY
    /// VALUE argument and INVOKE take both halves through it, so conforming source is accepted.
    /// No procedure binder reads either table itself.</summary>
    internal LiteralAlias? LiteralAliasOf(Core.DataReferenceContext dref) =>
        ctx.Data.ConstantOfIdentifierPosition(dref) is { } k ? new(WrittenSource.Of(dref), k, null)
        // A symbolic-character a CONTAINING element declares yields to the referring element's own item of the same
        // spelling: "a source element's reference to such a name, even when it is a different type of user-defined
        // word, is to the item which that source element describes" (§2023:8.4.6.1). Asked BEFORE the
        // resolution, which records the word as used as a symbolic-character (§2023:8.3.2.2). In one element the two
        // cannot coexist (COBOL2692 at the second declaration), so the own-item test changes no own-element answer.
        : ctx.Data.SpecialNames.NamesSymbolic(dref) && !ctx.Refs.DescribesOwnItem(dref)
          && ctx.Data.SpecialNames.SymbolicOf(dref) is { } s ? new(WrittenSource.Of(dref), null, s)
        : null;

    /// <summary>The literal-alias a BARE WORD spells where the grammar writes <c>literal | cobolWord</c> — a position no
    /// identifier can occupy (an inline method invocation's literal-1, §2023:8.4.3.4.2; the STOP statement's
    /// literal-1), so there is no own data item for the word to yield to and the §2023:8.4.6.1 own-item test
    /// of the data-reference overload does not arise. The same two tables in the same order: a constant-name, then a
    /// symbolic-character.</summary>
    internal LiteralAlias? LiteralAliasOf(Core.CobolWordContext word) =>
        word.GetText() is var w && ctx.Symbols.Identify(word, NameClasses.Constant, report: true)?.Symbol is { } k ? new(w, k, null)
        : ctx.Data.SpecialNames.NamesSymbolic(w) && ctx.Data.SpecialNames.SymbolicOf(word) is { } s ? new(w, null, s)
        : null;

    /// <summary>The bound operand <paramref name="alias"/> stands for: the SAME shape the equivalent written literal
    /// produces (the <see cref="ConcatOperand"/> precedent) — a numeric constant through <see cref="NumericLiteralOperand"/>,
    /// whose digit capacity the constant entry and the evaluator ask, not this site — and a
    /// symbolic-character as <see cref="SymbolicOperand"/>, the bare figurative.</summary>
    internal BoundOperand AliasOperand(LiteralAlias alias) =>
        alias.Constant is { } k
            ? k.Category switch
            {
                PicCategory.Numeric => NumericLiteralOperand(k.Text),
                PicCategory.National or PicCategory.Boolean => ConcatFolder.StringLiteral(new(k.Category, k.Text), ctx.Edition),
                _ => new BoundStringLiteral(k.Text),
            }
            : SymbolicOperand(alias.Symbolic!.Value);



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
        return (ClassifyBareReference(dref) switch
        {
            // A function-identifier like any other, so it takes the SAME §2023:8.8.1.1 class screen.
            BareDataReference.KeywordOmittedFunction k => ScreenIdentifierOperand(k.Function, dref, context, statement),
            BareDataReference.LinageCounter { File: { } lcf } => new BoundLinageCounterRef(lcf),
            BareDataReference.LinageCounter l => BoundFailure.Refused<BoundExprError>(ctx.Edition, l.Refusal),
            // In the PROCEDURE DIVISION the LINE-COUNTER / PAGE-COUNTER registers may appear wherever an integer item may
            // (§2023:8.4.3.15.3 SR1).
            BareDataReference.ReportRegister rr => rr.Value,
            BareDataReference.IndexName ix => IndexNameExpr(dref, ix.Field, context),
            // A constant-name substitutes its literal (§2023:13.10.3 SR2 / §2023:13.10.4 GR1) — in a numeric-expression
            // position only a NUMERIC constant is legal, exactly as for a written literal (§2023:8.8.1.1); a symbolic-character
            // is a figurative constant other than ZERO, never a numeric operand.
            BareDataReference.LiteralAlias { Alias: var alias } => alias.Constant is { Category: PicCategory.Numeric } k
                ? NumericLiteralExpr(k.Text) : NonNumericAliasExpr(alias, statement),
            // the resolver's answer picks Refused or Unbuilt
            BareDataReference.Resolved { Resolution: var r } => r.Place is { } p ? OperandRef(p, context, statement) : r.ExprError(ctx.Edition),
        }).PlacedAt(dref);
    }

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
    /// r7 there through R16's <see cref="ScreenIndexNameOperand"/> — an IDENTIFIER-slot posture (unconditional
    /// Error, no coercion to offer), not this one. The slot is named here only to say it is not a caller.</para>
    /// <para>The lane split across r7's four sites is written down once, in
    /// <see cref="ReferenceResolver"/><c>.IndexNameInPositionError</c>: an ARITHMETIC position takes THIS
    /// method's two lanes, an IDENTIFIER slot takes R16's single one.</para></summary>
    private BoundExpr IndexNameExpr(Core.DataReferenceContext dref, string ix, OperandContext context)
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
    private BoundExpr OperandRef(Place p, OperandContext context, ArithmeticStatementRule? statement = null)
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
        // ⛔ SR10 IS ASKED BEFORE §2023:8.8.1.1, because it is a DIFFERENT rule about a DIFFERENT thing: §2023:8.8.1.1
        // says what an arithmetic expression may be built from, §2023:13.18.60.3 SR10 enumerates the CONTEXTS an
        // index data item may be referenced in — and SET, SEARCH and a relation condition are on that list by
        // name. Deriving SR10 from "class index is not class numeric" rejected `SET IN1 TO IDN1` in eight NIST
        // programs; the rule enumerates contexts, so the context has to answer — and where it answers no (a
        // subscript, PERFORM VARYING) the operand falls through to §2023:8.8.1.1's class screen.
        bool indexItem = p.DenotedItem is not null && p.Item.Pic is { Usage: Usage.Index };
        if (indexItem && context.IndexDataItemAdmittedAt(ctx.Edition.Edition)) return new BoundNumRef(p);
        // A position with no class screen of its own (an intrinsic argument) that the edition's SR10 list does not name:
        // at COBOL-85 a function argument. The §2023:8.8.1.1 positions fall through to their class screen.
        if (indexItem && !rules.NumericClassScreen)
        {
            ctx.Edition.Error(DiagnosticCatalog.IndexDataItemContext, $"the index data item '{p.Item.DisplayName}' "
                + "is an intrinsic function argument: an index data item can be referenced explicitly only in a SEARCH or "
                + "SET statement, a relation condition, the USING phrase of a Procedure Division header, or the USING "
                + "phrase of a CALL statement (§1985:VI.5.14.3 SR5)");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "an index data item as an intrinsic function argument (§1985:VI.5.14.3 SR5)");
        }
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
    /// (§2023:14.9.13.3 SR8). It is the very body <see cref="RefExpr"/> runs after resolution, so a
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
    /// category arms), a pointer and an object reference, as the receiving-side twin <see cref="ScreenResultant"/>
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
            + edition.IndexDataItemRule().Replace("ISO §2023:13.18.60.3", "§2023:13.18.60.3") + ")",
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
    private BoundExprError NonNumericAliasExpr(LiteralAlias alias, ArithmeticStatementRule? statement = null)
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

    // Receiving references resolve through ResolveReceiving below — the ONE
    // receiving-side chokepoint: a report counter receiver is rejected at bind (LINE-COUNTER illegal per ISO
    // §2023:8.4.3.15.3 SR3; PAGE-COUNTER staged loud) instead of being SILENTLY dropped by .OfType<Place>() (§1.4).

    // ── ROUNDED phrase → rounding mode + receiver resolution (ISO §2023:14.7.4) ───────────────────────────────────

    /// <summary>The rounding mode a (possibly absent) ROUNDED phrase selects (ISO §2023:14.7.4.3). No phrase → TRUNCATION
    /// (rule 2); a bare <c>ROUNDED</c> → the program's DEFAULT ROUNDED mode (rule 1 / §2023:11.9.6 — the OPTIONS
    /// <c>DEFAULT ROUNDED MODE IS x</c> clause, defaulting to NEAREST-AWAY-FROM-ZERO when absent); an explicit
    /// <c>MODE IS x</c> → the named mode (via the shared <see cref="RoundingModes"/> mapping).</summary>
    public CobolRounding RoundingOf(Core.RoundedPhraseContext? phrase)
    {
        if (phrase is null) return CobolRounding.Truncation;
        if (phrase.roundingModeName() is { } mode)
        {
            // The explicit MODE IS phrase (and the 8-mode set) is ISO 2014+ (§2023:14.7.4); at 85/2002 a bare ROUNDED
            // means the single nearest-away-from-zero rounding. The RoundedModeIs2014 introduction gate fires on
            // RECOGNITION in the VersionConformancePass parse-arm (VisitRoundedPhrase, roundingModeName != null); 14h.4a.
            return RoundingModes.Map(mode);
        }
        return ctx.Options.DefaultRounding;
    }

    // ── The RECEIVING chokepoint (hoisted from the ReportWriter partial at 10f; HOME here since 10q —
    //    the shared receiving spine the arithmetic/MOVE/SET pipelines consume). ──

    /// <summary>Resolve a data reference that the statement does NOT store into — a sending operand, a key or
    /// record NAME, a CALL/INVOKE target, a pointer or object reference that is only read — to its
    /// <see cref="Place"/>: the demanding reference resolver (<see cref="ReferenceResolver.Resolve"/>) and
    /// nothing else, because every screen <see cref="ResolveReceiving"/> adds is a RECEIVING-operand rule
    /// (§2023:13.18.15.3 SR2, §2023:8.4.3.15.3 SR3, §2023:8.4.3.6.3 SR1, §2023:13.10.4 GR1) and would be a false rejection here.
    /// <para>⛔ WHY A VERB BINDER NEVER CALLS <c>ctx.Refs.Resolve</c> ITSELF. The resolver answers
    /// only "where does this live", so a binder that reached it directly for a RECEIVING operand opted out of every
    /// receiving-operand prohibition in silence: <c>INSPECT CA REPLACING …</c> and <c>READ … INTO CA</c> rewrote a
    /// CONSTANT RECORD that the identical MOVE refuses (§2023:13.18.15.3 SR2: "Neither the data item described by the
    /// subject of the entry nor any data item subordinate to the subject of the entry shall be specified as a
    /// receiving data item" — a rule over the OPERAND ROLE, never over a statement). Two named entries make the
    /// role a decision written at every site — this one or <see cref="ResolveReceiving"/> — and
    /// no binder under <c>Verbs/</c> bypasses both.</para></summary>
    /// <para>⛔ IT RETURNS THE RESOLVER'S CLOSED ANSWER, so a caller chooses its refusal node FROM
    /// it — <see cref="RefResolution.Refusal"/> and its operand/expression/condition twins — instead of guessing
    /// whether a null was reported or unbuilt, or reporting an "unresolvable" error of its own on top.</para>
    /// <para>⛔ A REPORT'S PAGE-COUNTER RESOLVES HERE AS IT DOES ON THE RECEIVING SIDE (the sending twin
    /// of the receiving side). §2023:8.4.3.15.3 SR1 admits it "in any context where an integer data item may appear", and the ordinary
    /// resolver builds no place for a special register, so a position that needs the SENDING operand's Place was
    /// deferred as "a special register in a position that does not yet read it". The place is the one
    /// <see cref="ResolveReceiving"/> builds, through the ONE counter-to-report resolution (a null there has already
    /// reported the qualification rule, so it is a refusal, never a deferral).</para>
    public RefResolution ResolveSending(Core.DataReferenceContext dref) =>
        dref.PAGE_COUNTER() is null ? ctx.Refs.Resolve(dref)
        : host.Rw.CounterPlace(dref) is { } counter ? RefResolution.Resolved(counter, WrittenSource.Of(dref))
        : RefResolution.Refused(WrittenSource.Of(dref));

    /// <summary>Resolve a RECEIVING data reference to its <see cref="Place"/> — the ONE receiving-side
    /// chokepoint (MOVE targets, arithmetic resultants, SET receivers). A report counter here is rejected at
    /// bind time: LINE-COUNTER shall not be a receiving operand (ISO §2023:8.4.3.15.3 SR3 — illegal); PAGE-COUNTER as a
    /// receiver is legal but not yet implemented (staged loud). Without this guard the
    /// <c>.OfType&lt;Place&gt;()</c> receiver pipelines would DROP the counter silently — a silent-miscompile
    /// hazard (§1.4).</summary>
    /// <para>⛔ ITS PROHIBITIONS ARE A TABLE, ASKED BY TWO QUESTIONS. "Is this identifier permitted as
    /// a receiving operand?" is also a question the standard asks WITHOUT the operand being stored into: §2023:8.4.3.2.4
    /// GR5 a)/b) choose BY REFERENCE or BY CONTENT for a function argument by exactly that test ("any identifier
    /// that is not permitted as a receiving operand" crosses BY CONTENT). The prohibitions therefore live in
    /// <see cref="ReceivingFormBar"/> (the reference's FORM, asked before resolution) and
    /// <see cref="ReceivingPlaceBar"/> (the resolved PLACE), which this chokepoint REPORTS and
    /// <see cref="PermitsReceiving"/> only ASKS — so the two can never disagree about which items are
    /// receivable.</para></summary>
    public Place? ResolveReceiving(Core.DataReferenceContext dref)
    {
        // ⛔ EVERY REFUSAL BELOW STANDS AT THE RECEIVER (the post-resolution half): the form
        // and place bars and the deferred-shape error are raised here, after ResolveImpl's own scope has closed, so a
        // receiver on a continuation line was reported at the statement's first token.
        using var _ = ctx.Edition.At(dref);
        if (ReceivingFormBar(dref) is { } formBar) return Refuse(formBar);
        // ⛔ PAGE-COUNTER IS A RECEIVING-CAPABLE PLACE, NOT A PER-VERB PERMISSION. §2023:8.4.3.15.3
        // SR1 — "In the procedure division, PAGE-COUNTER and LINE-COUNTER may be referenced in any context where
        // an integer data item may appear" — names no statement, and SR3 subtracts LINE-COUNTER and ONLY
        // LINE-COUNTER from the receiving side, so every integer-receiver context admits PAGE-COUNTER. Resolving
        // it HERE, at the one chokepoint, is what makes MOVE, every arithmetic resultant, INITIALIZE, INSPECT
        // TALLYING and every context added later work without an arm apiece — which is why the refusal this
        // replaced (COBOL0899 "not yet implemented", the compiler conceding the construct was legal) could
        // not be repaired verb by verb. The report is resolved by the SAME method the sending side uses.
        if (dref.PAGE_COUNTER() is not null) return host.Rw.CounterPlace(dref);
        var answer = ctx.Refs.Resolve(dref);
        var place = answer.Place;
        // ⛔ THE ONE RECEIVING CHOKEPOINT NEVER DROPS A RECEIVER SILENTLY: `MOVE "Z" TO OK1 TB(2:1) OK2`
        // must not move into OK1 and OK2 and skip TB without a word — the resolver's unsupported-shape null would fall
        // through .OfType<Place>() in the MOVE binder's receiver list / Receivers. An undefined name or a rejected shape was already
        // reported by the resolver (WasDiagnosed); a name that RESOLVED but whose reference shape this compiler does
        // not implement as a receiver is reported HERE, recognized-not-implemented, so the compilation fails instead
        // of the statement running one receiver short.
        if (place is null)
        {
            // An item whose description was refused is still the item the reference names, and the prohibitions below are about
            // WHICH item receives (a formal parameter of a function, an item of a constant record), so a receiver that breaks one is a
            // second mistake and keeps its report.
            if (answer.DescriptionRefused is { } undescribed && ReceivingPlaceBar(dref, undescribed) is { } itemBar) return Refuse(itemBar);
            // ⛔ THE RESOLVER'S ANSWER, NOT A GUESS: only a DEFERRED shape is reported here.
            if (answer.Outcome == RefOutcome.Deferred)
                ctx.Edition.Error(DiagnosticCatalog.ReceivingReferenceNotImplemented,
                    $"receiving operand '{WrittenSource.Of(dref)}' names a declared item in a reference shape WiseOwl COBOL does "
                    + "not yet implement as a receiver (DESIGN §1.4 — rejected rather than dropped)");
            // ⛔ A REPORTED REFUSAL IS A CLAIM THE REFUSAL LEDGER CHECKS. The sending arm builds a
            // refusal NODE through a factory that records itself, so a resolver that said "reported" and did not is
            // caught per statement (COBOL2362). This receiving arm builds no node — the caller simply drops the
            // receiver — so the claim was never checked, and `MOVE "A" TO X (:2)` compiled CLEAN with the whole MOVE
            // missing. Recording the refusal here puts the receiving arm under the same per-statement check.
            else ctx.Edition.NoteRefusal(DiagnosticCatalog.UnreportedRefusal, $"receiving operand '{WrittenSource.Of(dref)}'");
            return null;
        }
        if (ReceivingPlaceBar(dref, place) is { } placeBar) return Refuse(placeBar);
        return place;

        Place? Refuse(ReceivingBar bar)
        {
            ctx.Edition.Error(bar.Code, bar.Message);
            return null;
        }
    }

    /// <summary>Resolve a <c>receivingIdentifier</c> — the grammar's ONE receiving operand: a data
    /// reference resolves through <see cref="ResolveReceiving(Core.DataReferenceContext)"/>, and every identifier
    /// format the position parses only so that it can be refused (an object-view, SELF, SUPER, NULL, an
    /// address-identifier) is refused HERE by the row of <see cref="ReceivingOperandForms"/> that names its rule. Null
    /// means reported, exactly as for a data reference — and for a receiving identifier with no alternative at all,
    /// which only the parser's error recovery builds and the parser has already reported.</summary>
    public Place? ResolveReceiving(Core.ReceivingIdentifierContext r) =>
        r.dataReference() is { } d ? ResolveReceiving(d)
        : r.nonReceivableIdentifier() is { } n ? RefuseNonReceivable(n)
        : r.dataAddressIdentifier() is { } a ? RefuseNonReceivable(NonReceivableForm.DataAddress, a)
        : null;

    /// <summary>⛔ A RECEIVER ITS STATEMENT IDENTIFIES AS IT STORES IT: <see cref="ResolveReceiving(Core.ReceivingIdentifierContext)"/>,
    /// and what the receiver's identification registered on the pending pre-op queue while it resolved (a subscript or
    /// reference modifier lowered to a §2023:15.4 temporary, a function activation in one) is taken off that queue and kept as
    /// the receiver's identification bracket (<see cref="ProcedureBindState.ReceiverIdentifications"/>), keyed on the place
    /// returned. The emitter runs it at the receiver's store (<c>ReceiverBracketEmitter.Receive</c>), never in the hoist before
    /// the statement, so the subscript reads what the statement stored before it:
    /// <list type="bullet">
    ///   <item>MOVE: "Any length evaluation or subscripting associated with identifier-2 is evaluated immediately before the
    ///     data is moved to the respective data item" (§1985:VI.6.19.4 GR2; §2023:14.9.25.4 GR1);</item>
    ///   <item>the arithmetic statements: "Item identification for the receiving data items is done as each data item is
    ///     accessed" (§2023:14.7.7 GR4b; §1985:VI.6.4.6, the left-to-right sequence of statements);</item>
    ///   <item>SET: "item identification of the data item referenced by identifier-1 is done immediately before the value of that data item is
    ///     changed" (§2023:14.9.39.4 GR2, the pointer formats' GR12, GR14, GR16 and GR20 in the same words), and a list of condition-names is a
    ///     separate SET statement each (GR8);</item>
    ///   <item>READ and RETURN … INTO: "Any subscripting associated with identifier-1 is evaluated after the record has been read
    ///     and immediately before it is moved to the data item" (§1985:XI.4.3.4 GR6b; §2023:14.9.34.4 GR5b) "Item
    ///     identification of the data item referenced by identifier-1 is done after the record has been read").</item>
    /// </list>
    /// A subscript the resolver reads in place (an integer data item of a typed record, a literal) registers nothing and is read
    /// at the store already; this is what makes the other subscripts agree with it. Null when the receiver does not resolve, and
    /// whatever it registered then stays on the queue, as for any refused operand.</summary>
    public Place? ResolveReceivingAtStore(Core.ReceivingIdentifierContext r) => IdentifiedAtStore(() => ResolveReceiving(r));

    /// <summary><see cref="ResolveReceivingAtStore(Core.ReceivingIdentifierContext)"/> for a receiver the grammar writes as a bare
    /// data reference: SET's identifier-1 (§2023:14.9.39.4 GR2: "item identification of the data item referenced by identifier-1
    /// is done immediately before the value of that data item is changed") and PERFORM VARYING's identifier-2 (§2023:14.9.28.4
    /// GR12).</summary>
    public Place? ResolveReceivingAtStore(Core.DataReferenceContext dref) => IdentifiedAtStore(() => ResolveReceiving(dref));

    /// <summary>The place <paramref name="resolve"/> answers, its identification kept as the receiver's bracket
    /// (<see cref="ResolveReceivingAtStore(Core.ReceivingIdentifierContext)"/>): also for a conditional variable, which SET Format 4 names through its
    /// condition-name (§2023:14.9.39.4 GR8).</summary>
    internal Place? IdentifiedAtStore(Func<Place?> resolve)
    {
        var (place, identification) = host.Window.Capture(resolve);
        if (identification is not null)
            ctx.Data.Procedure.ReceiverIdentifications.Add(new ReceiverBracket(new WrittenReceiverKey(place!), identification, [], []));
        return place;
    }

    /// <summary>SET's twin of <see cref="ResolveReceiving(Core.ReceivingIdentifierContext)"/>, for the formats that print no
    /// ADDRESS receiver (Format 7 spells <c>ADDRESS OF data-name-1</c> as a receiver of its own).</summary>
    public Place? ResolveReceiving(Core.SetReceivingIdentifierContext r) =>
        r.dataReference() is { } d ? ResolveReceiving(d)
        : r.nonReceivableIdentifier() is { } n ? RefuseNonReceivable(n)
        : r.dataAddressIdentifier() is { } a ? RefuseNonReceivable(NonReceivableForm.DataAddress, a)
        : null;   // error recovery's empty alternative — the parser reported it

    /// <summary>The receiving data references of a list of <c>receivingIdentifier</c>s, each non-receivable one refused
    /// by its own rule on the way — the list form of <see cref="ResolveReceiving(Core.ReceivingIdentifierContext)"/>
    /// for the binders that read the references themselves before resolving them.</summary>
    internal List<Core.DataReferenceContext> ReceivingReferences(IEnumerable<Core.ReceivingIdentifierContext> receivers)
    {
        var refs = new List<Core.DataReferenceContext>();
        foreach (var r in receivers)
            if (r.dataReference() is { } d) refs.Add(d);
            else _ = ResolveReceiving(r);
        return refs;
    }

    /// <summary>Refuse a <c>nonReceivableIdentifier</c> by its form's rule. Null: reported.</summary>
    internal Place? RefuseNonReceivable(Core.NonReceivableIdentifierContext n) =>
        RefuseNonReceivable(ReceivingOperandForms.FormOf(n), n);

    /// <summary>⛔ A WORD §2023:8.9 LEAVES FREE IS AN UNDECLARED USER WORD, NOT THE PREDEFINED IDENTIFIER (the class-condition
    /// precedent in ConditionBinder): a SELF, SUPER, NULL or ADDRESS keyword token
    /// that reaches a receiving position at an edition where §2023:8.9 leaves the word free is the §2023:8.4.2.1 undefined
    /// reference, worded once by <see cref="UnreservedKeywordReference"/>.</summary>
    internal Place? RefuseNonReceivable(NonReceivableForm form, Antlr4.Runtime.ParserRuleContext written)
    {
        using var _ = ctx.Edition.At(written);   // the refusal names the form, so it stands at the form
        if (written.Start.Type is CobolLexer.SELF or CobolLexer.SUPER or CobolLexer.NULL_ or CobolLexer.ADDRESS
            && UnreservedKeywordReference.IsFreeAt(written.Start.Text, ctx.Edition))
        {
            UnreservedKeywordReference.Report(ctx.Edition, written.Start.Text);
            return null;
        }
        var bar = Bar(form, written);
        ctx.Edition.Error(bar.Code, bar.Message);
        return null;
    }

    /// <summary>The <see cref="ReceivingBar"/> of a <see cref="NonReceivableForm"/> — its table row, naming the operand as
    /// written (rendered only here, once a prohibition applies: the screens run on every receiver).</summary>
    private ReceivingBar Bar(NonReceivableForm form, Antlr4.Runtime.ParserRuleContext written)
    {
        var rule = ReceivingOperandForms.Rules[form];
        return new(rule.Descriptor.Code, rule.Message(WrittenSource.Of(written), ctx.Edition.Edition));
    }

    /// <summary>Whether <paramref name="dref"/>, already resolved (as a SENDING operand) to <paramref name="place"/>,
    /// is "an identifier that is permitted as a receiving operand" — the test ISO §2023:8.4.3.2.4 GR5 a)/b) choose a
    /// function argument's passing manner by. Asks the SAME prohibitions <see cref="ResolveReceiving"/> reports,
    /// and reports nothing (the operand is legal either way; only its manner changes).</summary>
    internal bool PermitsReceiving(Core.DataReferenceContext dref, Place place) =>
        ReceivingFormBar(dref) is null && ReceivingPlaceBar(dref, place) is null;

    /// <summary>One receiving-operand prohibition: the diagnostic code it reports under and its message.</summary>
    private readonly record struct ReceivingBar(string Code, string Message);

    /// <summary>The prohibitions decided by the reference's FORM, before it is resolved — a report counter the
    /// input-output control system owns, the predefined EXCEPTION-OBJECT, and a constant-name (a literal).</summary>
    private ReceivingBar? ReceivingFormBar(Core.DataReferenceContext dref)
    {
        if (dref.LINE_COUNTER() is not null) return Bar(NonReceivableForm.LineCounter, dref);
        // ⛔ THE THIRD ARM OF THE SAME DISPATCH. LINE-COUNTER above is rejected by rule and
        // PAGE-COUNTER is a receiving-capable place (ResolveReceiving resolves it); LINAGE-COUNTER — the only one of the three
        // that is flatly ILLEGAL as a receiver — had no arm at all and fell through to the generic
        // recognized-not-implemented catch-all, so permanently illegal source was reported as a promise. The
        // rule that forbids it appeared nowhere in the compiler (feedback_two_arm_dispatch).
        if (dref.LINAGE_COUNTER() is not null) return Bar(NonReceivableForm.LinageCounter, dref);
        // ⛔ THE FOURTH ARM OF THE SAME DISPATCH. ISO §2023:8.4.3.6.3 SR1 — "EXCEPTION-OBJECT shall
        // not be specified as a receiving operand" — is a rule about EVERY receiving operand in the language,
        // not about SET, which is the one statement that had an arm for it. The name RESOLVES now (the resolver
        // knows §2023:8.4.3.6's predefined object reference), so without this screen a receiver would fall through to
        // a place whose PlaceTree.Write is an internal-error backstop; before it resolved, the reference drew
        // "'EXCEPTION-OBJECT' is not defined — Check the spelling, or declare the item" beside "'EXCEPTION-OBJECT'
        // is a reserved word … and cannot be used as a user-defined word": two diagnostics that contradict each
        // other, and neither of them the rule the program broke.
        // ⛔ THE RESOLVER'S OWN PREDICATE, NOT A SECOND SPELLING TEST: it carries the §2023:8.9/2002 edition gate, so
        // a '85 program that legally declares `01 EXCEPTION-OBJECT PIC X(4).` keeps its ordinary receiving path.
        if (ctx.Refs.IsExceptionObjectRegister(dref)) return Bar(NonReceivableForm.ExceptionObject, dref);
        // §2023:8.4.3.5.3 SR2 — "An object-view shall not be specified as a receiving operand" — for the view of a qualified data
        // item the grammar spells as one chain (`A OF G AS C`); the property of a view (`P OF U AS C`) is
        // a property and receivable (§2023:8.4.3.9.3 SR6), and a view of a plain name parses as a `nonReceivableIdentifier`.
        if (ctx.Refs.ObjectProperties.IsObjectViewOfQualifiedItem(dref)) return Bar(NonReceivableForm.ObjectView, dref);
        // §2023:8.4.3.2.3 SR1 — "A function-identifier shall not be specified as a receiving operand" — for one written without the
        // word FUNCTION (SR2), which parses as a data reference; with the word it is a syntax error at FUNCTION, reported by the
        // same rule (ParseErrorDiagnoses).
        if (host.Intrinsic.IsKeywordOmittedFunction(dref))
            return new(DiagnosticCatalog.FunctionIdentifierReceiving.Code, $"'{WrittenSource.Of(dref)}' is a function-identifier written without "
                + $"the word FUNCTION ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.2.2 SR2", "§2023:8.4.3.2.3 SR2", y2014: "§2014:8.4.2.2.2 SR2")}), and a function-identifier shall not be "
                + $"specified as a receiving operand ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.2.2 SR1", "§2023:8.4.3.2.3 SR1", y2014: "§2014:8.4.2.2.2 SR1")})");
        // A constant-name substitutes a LITERAL (ISO §2023:13.10.3 SR2 / §2023:13.10.4 GR1) and a symbolic-character IS one, a
        // figurative constant (§2023:12.3.7.4 GR11a) — a literal can never be a receiving operand; without this the name
        // would fall to Refs.Resolve and fail as merely "unresolved" (a symbolic-character would).
        // A constant-name whose entry yielded no value (reported at the entry) is a constant-name all the same, so the receiving
        // position is a second mistake of its own, reported here rather than lost in the refused declaration's quiet
        // reference (NameResolution; kb/Work PB7440).
        if (dref.dataReferenceSuffix().Length == 0 && dref.cobolWord()?.GetText() is { } refusedWord
            && ctx.Data.Symbols.Constants.IsRefusedConstantName(refusedWord))
            return new(DiagnosticCatalog.ConstantAsReceiver.Code, ConstantReceiverMessage(WrittenSource.Of(dref)));
        if (LiteralAliasOf(dref) is { } alias)
            return new(DiagnosticCatalog.ConstantAsReceiver.Code, alias.Constant is not null
                ? ConstantReceiverMessage(alias.Word)
                : $"symbolic-character '{alias.Word}' shall not be specified as a receiving operand — it is a figurative "
                    + $"constant ({ctx.Edition.Edition.CiteRule("§1985:IV.4.2.2.2.3", "§2023:12.3.7.4 GR11a", y2002: "§2002:12.2.6.3 GR11a", y2014: "§2014:12.3.6.3 GR11a")}), and a literal is never a receiving operand");
        return null;
    }

    /// <summary>The COBOL1548 wording for constant-name <paramref name="word"/> written as a receiving operand.</summary>
    private static string ConstantReceiverMessage(string word) =>
        $"constant-name '{word}' shall not be specified as a receiving operand — it substitutes a literal (ISO §2023:13.10.4 GR1)";

    /// <summary>The prohibitions decided by the RESOLVED place — the OCCURS DYNAMIC CAPACITY register and a
    /// CONSTANT RECORD's content.</summary>
    private ReceivingBar? ReceivingPlaceBar(Core.DataReferenceContext dref, Place place)
    {
        // The OCCURS DYNAMIC CAPACITY register (§2023:13.18.38.3 SR30–32; D9) is set ONLY by a SET Format 14 statement
        // (which reroutes BEFORE this chokepoint). Any other receiving use — MOVE/arithmetic resultant/ordinary SET
        // receiver — is illegal; reject it here rather than reach CapacityRegisterPlace.Write (an internal throw).
        if (place is CapacityRegisterPlace cap)
            return new(DiagnosticCatalog.CapacityRegisterReceiving.Code, $"the CAPACITY register '{cap.RegisterItem.DisplayName}' shall not be a "
                + $"receiving operand except in a SET statement Format 14 ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR32", "§2023:13.18.38.3 SR32")})");
        // The rules of the ITEM: a receiver the statement writes asks them here, one it refers to implicitly in ScreenImplicitStores.
        return ReceivingItemBar(place, WrittenSource.Of(dref), role: null);
    }

    /// <summary>⛔ MAY THIS ITEM RECEIVE? The two prohibitions over the ITEM a statement stores into, however the statement refers to it:
    /// a formal parameter of a function (ISO §2023:13.7.3 SR5: "A formal parameter of a function shall not be used as a receiving
    /// operand") and a data item of a CONSTANT RECORD (§2023:13.18.15.3 SR2). <see cref="ReceivingPlaceBar"/> asks it of the receiver a
    /// statement writes (<paramref name="role"/> null; §2023:8.4.3.2.4 GR5's BY-CONTENT choice for an argument inherits the
    /// answer), <see cref="ScreenImplicitStores"/> of the one it does not, whose <paramref name="role"/> the message names.
    /// <para>A formal parameter is barred in any reference form (whole or reference-modified); an item subordinate to a group
    /// parameter is not "a formal parameter" (SR4 b) of the same clause says "subordinate to" when it means it), and the RETURNING item
    /// is no formal parameter.</para></summary>
    private ReceivingBar? ReceivingItemBar(Place place, string written, string? role)
    {
        if (ctx.Data.Linkage.IsFunctionFormal(place.Item))
            return new(DiagnosticCatalog.FunctionFormalReceiving.Code,
                $"'{written}' is a formal parameter of this function and shall not be used as a receiving operand ("
                + ctx.Edition.Edition.CiteRuleFrom2002("§2002:13.6.2 SR5", "§2023:13.7.3 SR5", "§2014:13.7.2 SR5") + "); "
                + (role is null ? "store into the RETURNING item or a WORKING-STORAGE copy"
                    : $"the statement stores into it as {role}; use the RETURNING item or a WORKING-STORAGE item there"));
        return ConstantStoreProhibition(place, role is null ? $"receiving operand '{written}'" : $"'{written}', into which the statement stores as {role},")
            is { } constant ? new(DiagnosticCatalog.ConstantAsReceiver.Code, constant) : null;
    }

    /// <summary>⛔ THE RECEIVERS A STATEMENT DOES NOT WRITE. "Operands may be referenced either explicitly or
    /// implicitly by a statement" (§2023:14.6.7), and an implicit reference is one to an item whose name "is not written in that
    /// procedure division statement and it contributes to, or is affected by, the execution of the statement" (§2023:8.4.5): the
    /// conditional variable of SET condition-name, the FILE STATUS, RELATIVE KEY and DEPENDING ON items of an input-output
    /// statement's file, the subject of a VALIDATE-STATUS clause, the control data items of a report. Asked by
    /// <c>StatementBinder.BindStatement</c> of every bound statement, over the one store classification
    /// (<see cref="BoundStores.SurveyOwnStores"/>), so no verb binder has to remember it. A receiver the statement wrote was refused by
    /// <see cref="ResolveReceiving(Core.DataReferenceContext)"/> and is not in the bound statement, so it is not reported again. The
    /// clause that names the item is legal by itself: a RELATIVE KEY item a random access only reads, or a DEPENDING ON item a WRITE
    /// only reads, is a sending operand.</summary>
    internal void ScreenImplicitStores(BoundStatement statement)
    {
        HashSet<DataItem>? reported = null;   // one report for a formal, and one for a constant record (a table SORT stores the table and its keys)
        string? clause = null;                // the clause of the file through whose connector the place now asked is stored
        BoundStores.SurveyOwnStores(statement, stored =>
        {
            using var _ = ctx.Edition.On(stored);
            if (!ctx.Data.Linkage.IsFunctionFormal(stored.Item) && !stored.Item.IsWithinConstantRecord) return;
            if (!(reported ??= new(ReferenceEqualityComparer.Instance)).Add(stored.Item.IsWithinConstantRecord ? stored.Item.Root : stored.Item)) return;
            if (ReceivingItemBar(stored, stored.Item.DisplayName, clause ?? RoleIn(statement, stored)) is { } bar)
                ctx.Edition.Error(bar.Code, bar.Message);
        }, Placed, ctx.Refs.Places.ControlStores);

        IEnumerable<Place> Placed(FileModel file, FileConnectorStore store)
        {
            clause = store switch
            {
                FileConnectorStore.Status => $"the FILE STATUS item of file '{file.SelectName}'",
                FileConnectorStore.RelativeKey => $"the RELATIVE KEY item of file '{file.SelectName}'",
                FileConnectorStore.Depending => $"the DEPENDING ON item of the RECORD clause of file '{file.SelectName}'",
                _ => null,
            };
            foreach (var place in ctx.Refs.Places.ConnectorStores(file, store)) yield return place;
            clause = null;
        }

        static string RoleIn(BoundStatement statement, Place stored) => statement switch
        {
            BoundSetConditions set when set.Sets.Any(s => ReferenceEquals(s.Parent, stored)) =>
                $"the conditional variable of condition-name '{set.Sets.First(s => ReferenceEquals(s.Parent, stored)).Condition.DisplayName}'",
            BoundGenerate or BoundTerminate => "a control data item of a report with a control footing, which takes its prior control",
            BoundValidate => "the subject of a VALIDATE-STATUS clause",
            BoundTableSort => "the table it sorts",
            _ => "a receiving operand",
        };
    }

    /// <summary>The §2023:13.18.15.3 SR2 receiving-operand prohibition for CONSTANT RECORD content — "Neither the data
    /// item described by the subject of the entry nor any data item subordinate to the subject of the entry shall be
    /// specified as a receiving data item". The <c>COBOL1548</c> message when the place is (or is subordinate to)
    /// a structured constant (<see cref="DataItem.IsWithinConstantRecord"/>), else null. It REPORTS NOTHING: the receiving
    /// chokepoint reports it, and §2023:8.4.3.2.4 GR5's argument-manner test only asks it.
    /// <para>⛔ IT HAS EXACTLY ONE CALL SITE, AND THAT IS THE DESIGN: <see cref="ReceivingItemBar"/>, the item's own prohibitions, which the
    /// ONE receiving chokepoint and <see cref="ScreenImplicitStores"/> both ask. A verb reaches this rule by RESOLVING ITS RECEIVER through
    /// <c>ResolveReceiving</c>, never by calling here. INITIALIZE would silently destroy a structured constant at run time if
    /// it resolved identifier-1 with the plain resolver:
    /// a verb whose receiver bypasses <c>ResolveReceiving</c> bypasses this rule AND the others that live beside it, so
    /// the repair is always the routing.</para></summary>
    private string? ConstantStoreProhibition(Place place, string what)
    {
        if (!place.Item.IsWithinConstantRecord) return null;
        DataItem root = place.Item.Root;
        return $"{what} names a data item of the CONSTANT RECORD '{root.DisplayName}' — the content "
            + $"of a structured constant cannot be modified ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:13.18.15.2 SR2", "§2023:13.18.15.3 SR2")})";
    }

    /// <summary>The arithmetic RESULTANT category screen: every arithmetic statement's syntax
    /// rules fix its resultants' categories — the in-place receivers (ADD TO §2023:14.9.2.3 SR2, SUBTRACT FROM
    /// §2023:14.9.44.3 SR2, MULTIPLY BY §2023:14.9.26.3 SR1, DIVIDE INTO §2023:14.9.12.3 SR1) shall be elementary NUMERIC;
    /// the GIVING resultants, DIVIDE's REMAINDER (§2023:14.9.12.3 SR2 — edited IS admitted there) and COMPUTE's
    /// identifier-1 (§2023:14.9.8.3 SR1) admit numeric or NUMERIC-EDITED. Nothing screened this before: a PIC X or
    /// group resultant compiled clean and died in StoreArith's run-time loud, where §2023:4.2.2 requires a
    /// compile-time mechanism (the SENDING side has had DA6's screen for a month). Also rejected here: an
    /// index DATA item (category numeric in the storage model, but §2023:13.18.60.3 SR10's closed reference list
    /// has no arithmetic-resultant entry) and a ref-mod slice (§2023:8.4.3.3.4 GR6 — never category numeric).
    /// <para>⛔ WHY THIS IS NOT ROUTED THROUGH <c>IntrinsicArgumentRules.IsArithmeticOperandClass</c>, ASKED AND
    /// ANSWERED (cluster-B review, sweep 478 — "a surviving fourth class-answer copy"). It is not a fourth copy:
    /// it answers a DIFFERENT question on the OTHER side of the statement. <c>IsArithmeticOperandClass</c> is
    /// §2023:8.8.1.1's SENDING question — "is this operand of class numeric" — and has no position axis, because
    /// §2023:8.8.1.1 has none. A RESULTANT's admissibility is fixed per-clause by the statement's own syntax rules and
    /// turns on an axis §2023:8.8.1.1 does not possess: numeric-edited is admitted at GIVING / DIVIDE's REMAINDER
    /// (§2023:14.9.12.3 SR2) / COMPUTE's identifier-1 (§2023:14.9.8.3 SR1) and BARRED at the in-place receivers (ADD TO
    /// §2023:14.9.2.3 SR2, SUBTRACT FROM §2023:14.9.44.3 SR2, MULTIPLY BY §2023:14.9.26.3 SR1, DIVIDE INTO §2023:14.9.12.3 SR1) —
    /// which is the <paramref name="editedOk"/> parameter. Collapsing the two would either lose that axis or
    /// smuggle a receiver rule into the sending screen. The two DO share the class vocabulary
    /// (<c>ClassOfPlace</c> / <c>ClassOfItem</c>) already, which is the part that must not fork.</para></summary>
    internal Place? ScreenResultant(Place p, Antlr4.Runtime.ParserRuleContext written, bool editedOk, EditionRule clause)
    {
        using var _ = ctx.Edition.At(written);   // the resultant's own position, not the statement's
        string refText = WrittenSource.Of(written);
        var pic = p.Item.Pic;
        // ⛔ THE IDENTITY QUESTION, ASKED ONCE. It is not `p is not RefModPlace`, a
        // route AROUND the fact that a decorated place reports the item underneath; §2023:8.4.3.3.4 GR5's
        // "unique data item that is a subset of the data item referenced by identifier-1" is what
        // Place.DenotedItem answers, for every screen that asks it, rather than once per caller.
        // ⛔ THE ANALYZED CATEGORY. A recovery profile — an entry whose PICTURE was already
        // rejected at its declaration — has no category to screen, so the resultant is admitted rather than
        // re-diagnosed as "of category Alphanumeric": the declaration's own diagnostic is the true one.
        bool elementary = p.DenotedItem is not null && !p.Item.IsGroup;
        if (elementary && pic is { AnalyzedCategory: null }) return p;
        bool numeric = elementary
            && pic is { AnalyzedCategory: PicCategory.Numeric, Usage: not Usage.Index };
        bool edited = elementary
            && pic is { AnalyzedCategory: PicCategory.NumericEdited };
        if (numeric || (edited && editedOk)) return p;
        // The category words are the place's own (ItemCategory.CategoryName): a slice has the category §2023:8.4.3.3.4 GR6 gives it,
        // alphanumeric or national for a numeric or edited item and alphabetic for an alphabetic one.
        string actual = p is RefModPlace ? $"a reference-modified slice (category {ItemCategory.CategoryName(p)}, "
                + $"{ctx.Edition.Edition.Cite("§1985:IV.4.3.8.4.4 GR5", "§2023:8.4.3.3.4 GR6", y2002: "§2002:8.4.2.3.3 GR6", y2014: "§2014:8.4.2.3.3 GR6")})"
            : p.Item.IsGroup ? "a group item"
            : pic is { Usage: Usage.Index } ? $"an index data item ({ctx.Edition.Edition.CiteByChain("§2023:13.18.60.3 SR10", y2002: "§2002:13.16.58.2 SR9", y2014: "§2014:13.18.60.2 SR10")})"
            : edited ? "a numeric-edited item, which this receiver position does not admit"
            : $"of category {ItemCategory.CategoryName(p) ?? "unknown"}";
        ctx.Edition.Error(DiagnosticCatalog.ArithmeticResultantCategory,
            $"the arithmetic resultant '{refText}' is {actual}; {EditionInfo.Designated(clause.In(ctx.Edition.Edition))} requires an elementary numeric"
            + (editedOk ? " or numeric-edited" : "") + " data item");
        return null;
    }

    /// <summary>⛔ THE ONE CONSTRUCTION OF AN ARITHMETIC <see cref="Receiver"/>. Every arithmetic
    /// emitter stores its receivers one at a time through <c>ReceiverBracketEmitter.Receive</c>, so a receiver that is an
    /// object property has its accessors placed around ITS store (ISO §2023:14.7.7 GR4b): "Item identification for the
    /// receiving data items is done as each data item is accessed") — the CLAIM that says so is made here, where the
    /// receiver list is built, and nowhere else.</summary>
    private Receiver ReceiverOf(Place resolved, Core.RoundedPhraseContext? rounded)
    {
        ctx.Data.Procedure.ClaimInterleavedReceiver(resolved);
        return new Receiver(resolved, RoundingOf(rounded), Rounded: rounded is not null);
    }

    /// <summary>Resolve the GIVING resultants (<c>receivingArithmeticOperand</c>s) to <see cref="Receiver"/>s, each
    /// carrying its own ROUNDED mode and screened per the caller's syntax rule (<paramref name="editedOk"/> — GIVING-style
    /// positions admit numeric-edited, in-place ones do not); an unresolvable or rejected reference is dropped after its
    /// diagnostic.</summary>
    public List<Receiver> Receivers(IEnumerable<Core.ReceivingArithmeticOperandContext> ops, bool editedOk, EditionRule clause) =>
        ops.Select(o => ResolvedReceiver(o.receivingIdentifier(), o.roundedPhrase(), editedOk, clause)).OfType<Receiver>().ToList();

    /// <summary>Resolve the Format-1 TO / FROM / BY / INTO receivers of ADD, SUBTRACT, MULTIPLY and DIVIDE (the one
    /// <c>arithmeticPhraseOperand</c> rule). The caller has asked <c>ArithmeticOperandRole</c> first, so
    /// every operand here is a receiving identifier; one that is not is dropped, never bound as a receiver.</summary>
    public List<Receiver> Receivers(IEnumerable<Core.ArithmeticPhraseOperandContext> ops, bool editedOk, EditionRule clause) =>
        ops.Select(o => ResolvedReceiver(o.receivingIdentifier(), o.roundedPhrase(), editedOk, clause)).OfType<Receiver>().ToList();

    /// <summary>Resolve the <c>COMPUTE</c> Format-1 resultants (<c>computeStore</c> = data reference + optional
    /// ROUNDED) — §2023:14.9.8.3 SR1 admits elementary numeric or numeric-edited.</summary>
    public List<Receiver> Receivers(IEnumerable<Core.ComputeStoreContext> stores) =>
        stores.Select(s => ResolvedReceiver(s.receivingIdentifier(), s.roundedPhrase(), editedOk: true, new("§1985:VI.6.8.3 SR1", "§2023:14.9.8.3 SR1", "§2002:14.8.7.2 SR1", "§2014:14.9.7.2 SR1")))
              .OfType<Receiver>().ToList();

    /// <summary>The ONE resolution of a written arithmetic receiver, for every receiver list above: the receiving
    /// identifier resolves through the receiving chokepoint, is screened against <paramref name="clause"/>, and carries
    /// its own ROUNDED phrase; null (after the diagnostic) when it does not resolve or is refused, or when the operand
    /// wrote no receiving identifier.</summary>
    private Receiver? ResolvedReceiver(Core.ReceivingIdentifierContext? written, Core.RoundedPhraseContext? rounded,
                                       bool editedOk, EditionRule clause) =>
        written is not null && ResolveReceivingAtStore(written) is { } p && ScreenResultant(p, written, editedOk, clause) is { } sp
            ? ReceiverOf(sp, rounded) : null;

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
        return NumericLiteralExpr(text);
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
    /// <param name="positionRule">See <see cref="NonNumericInNumericContext"/>. Threaded so the WRAPPED literal
    /// form (<c>literal : numericLiteral | nonNumericLiteral</c>) names the same position clause the BARE
    /// <c>nonNumericLiteral</c> arm does — before this, <c>IF "ABC" IS POSITIVE</c> cited §2023:8.8.4.7.3 SR1 and the
    /// wrapped spelling of the same operand cited §2023:8.8.1.1 alone. The remaining two delegating
    /// arms — <c>BindExprCore</c> and <c>RefExpr</c> — still cite §2023:8.8.1.1 alone; that residue is DECLARED in
    /// docs/rearchitecture/DESIGN-binder-bound-tree.md's funnel entry table rather than left to be rediscovered.</param>
    private BoundExpr NumLiteral(Core.LiteralContext lit, string? positionRule = null, ArithmeticStatementRule? statement = null)
    {
        using var _ = ctx.Edition.At(lit);   // the literal's own position, for the range screen
        return NonNumericInNumericContext(lit.nonNumericLiteral(), lit.GetText(), positionRule, statement)
            ?? NumericLiteralExpr(lit.GetText()).PlacedAt(lit);
    }

    /// <summary>A COMPUTE right side that parsed as a boolean-expression but is a sole figurative ZERO
    /// (<see cref="ComputeFormats.SoleFigurativeZero"/>), read as the Format 1 arithmetic expression §2023:8.8.1.1 makes it:
    /// through the ONE numeric-context reading every arithmetic operand takes, so <c>ALL ZERO</c> meets the same
    /// §2023:8.3.3.6.3 SR1a edition gate as in <c>ADD ALL ZERO TO X</c>.
    /// <para>Below COBOL-2002 the same reading takes EVERY sole nonnumeric-literal right side (<c>COMPUTE A = "5"</c>,
    /// <c>= SPACE</c>, <c>= ALL "1"</c>): 1985 has no boolean COMPUTE, so the parse's boolean alternative is no Format 2
    /// there and the operand is refused as the non-numeric arithmetic operand it is (§1985:VI.6.2.1).</para></summary>
    internal BoundExpr ComputeSoleLiteralOperand(Core.NonNumericLiteralContext literal) =>
        NonNumericInNumericContext(literal, literal.GetText(), positionRule: null)
        ?? throw new InvalidOperationException("a sole COMPUTE literal right side has no nonnumeric-literal node");

    /// <summary>⛔ THE ONE NUMERIC READING OF THE FIGURATIVE ZERO AS AN ARITHMETIC OPERAND (ISO §2023:8.8.1.1: "the
    /// figurative constant ZERO (ZEROS, ZEROES)"), for both forms the parse gives it: the figurative-constant node of a
    /// sole operand (<c>ADD ZERO TO X</c>, <c>COMPUTE X = ALL ZERO</c>, through <see cref="NonNumericInNumericContext"/>)
    /// and the <c>[ALL] ZERO_ARITH</c> primary that an operator or a parenthesis beside it makes (<c>1 + ALL ZERO</c>,
    /// through <see cref="BindPrimary"/>). The value is 0 either way (§2023:8.3.3.6.4 GR4). ALL is
    /// §2023:8.3.3.6.2 Format 1's optional word, and §2023:8.3.3.6.3 SR1a) ("If the literal is restricted to a numeric literal,
    /// the only figurative constant permitted is ZERO (ZEROS, ZEROES) without the ALL phrase") gives it an EDITION
    /// edge (VCR Table 7 row 7.28: redundant at 85, COBOL0902 from 2002), asked here through the ONE
    /// gate the VALUE clause asks, so the two forms cannot disagree.</summary>
    /// <param name="spelling">The operand as written, for the diagnostic (<c>ALL ZEROS</c>).</param>
    /// <param name="where">The position clause suffix (see <see cref="NonNumericInNumericContext"/>), or empty.</param>
    private BoundNumLiteral ZeroOperand(bool writtenAll, string spelling, string where)
    {
        if (writtenAll)
            FigurativeAssociation.GateAllZeroAsArithmeticOperand(ctx.Edition.Edition, ctx.Edition.Sink, spelling, where);
        return new BoundNumLiteral("0") { FigurativeZero = true };
    }

    /// <summary>⛔ THE ONE <c>nonNumericLiteral</c> → NUMERIC-CONTEXT reading (ISO §2023:8.8.1.1), the numeric-side twin
    /// of <see cref="NonNumericLiteralOperand"/>. Returns null when the node is absent (so the caller falls back to
    /// its numeric literal), the constant zero for figurative ZERO — the ONE figurative §2023:8.8.1.1 admits — and a
    /// diagnosed <see cref="BoundExprError"/> for every other alternative.
    /// <para>
    /// ⛔ WHY IT IS A SPLIT AND NOT A NEW DISPATCH. This body was reachable only through a
    /// <c>Core.LiteralContext</c>, and the grammar's <c>valueOperand : arithmeticExpression | nonNumericLiteral</c>
    /// puts a BARE <c>NonNumericLiteralContext</c> under <c>comparisonOperand</c> — no <c>literal</c> wrapper — so
    /// <see cref="BindOperandExprCore"/>'s walk had no arm for it, drained, and returned <c>BoundNumLiteral("0")</c>:
    /// <c>IF "ABC" IS POSITIVE</c> compiled clean and evaluated <c>0 &gt; 0</c>. Copying the dispatch into the walk
    /// would have made a SECOND hand-maintained list of the literal forms, which is DA3's defect exactly (three
    /// copies, one missing the hexadecimal arm). One body, two entries.
    /// </para></summary>
    /// <param name="positionRule">The clause that closes THIS position's operand list, appended to the diagnostic so
    /// the programmer is sent to the rule they broke rather than to §2023:8.8.1.1 alone (the COBOL1628 lesson) —
    /// e.g. the sign condition's §2023:8.8.4.7.3 SR1. Null in a plain arithmetic position, where §2023:8.8.1.1 IS the rule.</param>
    private BoundExpr? NonNumericInNumericContext(Core.NonNumericLiteralContext? nn, string text, string? positionRule, ArithmeticStatementRule? statement = null)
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
            RefusePredefinedNull(pn);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"NULL in a numeric context");
        }
        // ⛔ NO SILENT FALL-THROUGH. Every `nonNumericLiteral` alternative the grammar lists is covered above, so
        // reaching here means the RULE grew an alternative this screen has not read — which is exactly the
        // condition that must fail loud rather than be admitted as a number (DESIGN §1.4).
        ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"the literal '{text}' is not a numeric operand "
            + $"({EditionInfo.Designated(ctx.Edition.Edition.ArithmeticCitation())} — arithmetic operands shall be numeric)" + where);
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"literal '{text}' in a numeric context");
    }

    /// <summary>Normalize the decimal separator (DECIMAL-POINT IS COMMA, ISO §2023:12.3.7.4 GR14a) — the comma form
    /// canonicalizes to dot-decimal so every emit-side decoder sees one shape) and bound a floating-point literal's
    /// exponent. The ONE literal chokepoint for the expression paths. The digit count (ISO §2023:8.3.3.3.2 — 1..18 at
    /// COBOL-85, 1..31 at 2002+) is not asked here: it is a property of the literal as written, asked once for every
    /// position by <c>LiteralScreen</c>.</summary>
    public string CheckLiteral(string text)
    {
        text = ctx.Data.SpecialNames.NormalizeNumericLiteral(text);
        // A floating-point literal's digits are not the fixed-point 31/18 cap's subject (§2023:8.3.3.3.3 SR2/SR3 —
        // checked by the normalizer); what it owes is r3's "The maximum permitted value and minimum permitted value
        // of the exponent is implementor-defined" (beyond the range the generated C# double literal
        // would be Roslyn's CS0594, never a COBOL diagnostic).
        // A literal the normalizer refused for its form (SR2/SR3/SR4) is not judged again for its value.
        if (NumericLiteral.IsFloatingPointForm(text)
            && SpecialNamesBinder.FloatingFormIssue(text, ctx.Edition.Edition.Year) is NumericLiteral.FloatingLiteralIssue.None)
        {
            // ⛔ ONE RANGE, IN EVERY ARITHMETIC MODE (owner decision D-B). The
            // literal IS its exact §2023:8.3.3.3.3 rule-5 value wherever it appears, carried on the SDIDI lane
            // (NumericRenderer.LiteralNum), so the implementor-defined range r3 asks for is that carrier's:
            // decimal128's. Screening the literal against IEEE binary64 would REJECT
            // `IF 1.0E+400 > X` — a hard error on source the identical program compiles under
            // ARITHMETIC IS STANDARD-DECIMAL. Nothing about the literal differs
            // between those two modes, and §2023:14.9.2.4 GR4 / §2023:14.9.44.4 GR4 exclude only operands "described with
            // usage" binary-*/float-* — never a literal — so the binary64 bound was screening the value against
            // the carrier of a lane it need not enter.
            // (The VALUE-clause range check is a DIFFERENT rule and keeps its binary64/binary32 bound:
            // §2023:13.18.63.3 SR2 asks for "permissible values within the range indicated by the PICTURE clause or
            // the USAGE clause" of the item being initialized (cite.py-verified verbatim; the elided "the
            // PICTURE clause or" is what makes the rule cover a fixed-point subject too) — DataBinder's FitsBinaryFloat screen, which is where that belongs.)
            bool inRange = NumericLiteral.TryParseExact(text, out var sig, out int exp10);
            if (inRange)
                try { CobolDec.FromParsed(sig, exp10, CobolRounding.NearestEven); }
                catch (CobolSizeError) { inRange = false; }
            if (!inRange)
                ctx.Edition.Error(DiagnosticCatalog.FloatingLiteral, $"floating-point numeric literal '{text}': its value lies outside "
                    + "the implementor-defined exponent range for a floating-point literal — the decimal128 range, about "
                    + "1E-6176 to 9.99E+6144 (ISO " + ctx.Edition.Edition.CiteFrom2002("§2002:8.3.1.2.2.2 SR3", "§2023:8.3.3.3.3 SR3", y2014: "§2014:8.3.1.2.2.2 SR3") + "; " + ctx.Edition.Edition.CiteFrom2014("§2014:8.8.1.5.1", "§2023:8.8.1.5.2") + " r2; CONFORMANCE.md §7)");
            return text;
        }
        return text;
    }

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
        if (pe.numericLiteral() is { } num) return NumericLiteralExpr(num.GetText()).PlacedAt(pe);
        if (pe.ZERO_ARITH() is { } zero)
            return ZeroOperand(writtenAll: pe.ALL() is not null,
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
    /// <see cref="OperandRef"/> asks of a data item, through the ONE classifier
    /// (<see cref="IntrinsicArgumentRules.IsArithmeticOperandClass"/> over <see cref="IntrinsicBinder.OperandOf"/>),
    /// with the same dialect gate (strict rejects; --permissive decodes the digit characters).
    /// </para>
    /// <para>
    /// ⛔ WHY ONE ENTRY. The screen lives here, not INLINE in <see cref="BindPrimary"/>'s function arm, which covers
    /// only one arm of two dispatches: the walk's function arm — every arithmetic verb's written operand, e.g.
    /// <c>MULTIPLY FUNCTION UPPER-CASE("12") BY B</c> — must not bind the call UNSCREENED and digit-decode an alphanumeric
    /// function where COMPUTE draws COBOL0844; and each dispatch's inline-invocation arm is screened too
    /// (<c>COMPUTE N = O :: "GETNAME"</c> is rejected under STRICT; the data-item screen does not reach it through
    /// the temporary, because the invocation binds to a <see cref="BoundNumRef"/> and never passes
    /// <see cref="OperandRef"/>).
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
                => host.Oo.OoBindOoIdentifier(id),
            _ => throw new InvalidOperationException(
                $"BindIdentifierOperand serves ISO §2023:8.4.3.1.2 Formats 1, 4, 5 and 6 only, not {id.GetType().Name}"),
        };
        return ScreenIdentifierOperand(bound, id, context, statement).PlacedAt(id);
    }

    /// <summary>§2023:8.8.1.1's class screen over an ALREADY-BOUND non-data-name identifier — the half of
    /// <see cref="BindIdentifierOperand"/> the keyword-omitted function form (§2023:8.4.3.2.3 SR2: a repository
    /// function-name written without the word FUNCTION, which the grammar parses as a data reference) shares
    /// from <see cref="RefExpr"/>. Before, that third spelling of a function-identifier bypassed the screen in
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
    /// written shape is also a boolean expression (<see cref="OperandContextRules.Rules"/>) — class boolean (§2023:8.8.2).</summary>
    private static bool ClassScreenAdmits(BoundOperand operand, OperandContext context) =>
        IntrinsicArgumentRules.IsArithmeticOperandClass(operand)
        || context.Rules().BooleanOperandAdmitted && IntrinsicArgumentRules.ClassOf(operand) is CobolClass.Boolean;

    /// <summary>The closing sentence of a strict §2023:8.8.1.1 refusal: the <c>--permissive</c> digit-decoding extension is
    /// named only for an operand it can actually read (<see cref="IntrinsicArgumentRules.IsDigitDecodable"/>).</summary>
    private static string PermissiveDecodingHint(bool decodable) =>
        decodable ? " --permissive accepts it as a digit-decoding extension" : "";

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
    /// <param name="positionRule">See <see cref="NonNumericInNumericContext"/> — the clause closing this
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
    /// <param name="positionRule">See <see cref="NonNumericInNumericContext"/>.</param>
    public BoundExpr BindIndexNameWindowOperandExpr(IParseTree node, string? positionRule = null) =>
        BindOperandExprCore(node, OperandContext.ArithmeticIndexNameWindow, positionRule);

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
    private BoundExpr NotNumericIdentifier(Antlr4.Runtime.ParserRuleContext written, ArithmeticStatementRule? statement)
    {
        using var _ = ctx.Edition.At(written);   // the refusal stands at the operand
        string what = $"'{WrittenSource.Of(written)}'";
        ctx.Edition.Error(DiagnosticCatalog.ArithmeticOperandNotNumeric, $"{what} is not a numeric operand: {OperandRequirement(statement)}, "
            + "and it is an object reference, the predefined NULL or an address.");
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{what} as a numeric operand ({OperandCitation(statement)})");
    }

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
                    return NotNumericIdentifier((Antlr4.Runtime.ParserRuleContext)c, statement);
                // ⛔ THE BARE nonNumericLiteral ARM, BEFORE the LiteralContext arm and for a
                // reason the tree hides: `valueOperand : arithmeticExpression | nonNumericLiteral` names
                // `nonNumericLiteral` DIRECTLY, bypassing the `literal : numericLiteral | nonNumericLiteral`
                // wrapper this walk knew — so a NonNumericLiteralContext is NOT a LiteralContext and matched no
                // arm at all. The queue drained and the fallback below returned zero: `IF "ABC" IS POSITIVE`
                // compiled clean and evaluated `0 > 0`. Routed through the ONE numeric-context literal reading,
                // never a second copy of the dispatch.
                if (c is Core.NonNumericLiteralContext nn
                    && NonNumericInNumericContext(nn, nn.GetText(), positionRule) is { } nnx) return nnx;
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
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"operand wrapper '{node.GetText()}' with no bindable content");
    }
}
