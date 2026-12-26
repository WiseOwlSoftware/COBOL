// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>The written argument list of a function-identifier, read into operands (§2023:8.4.3.2.3 SR8): one argument to one typed operand, a
/// <c>table(ALL)</c> argument to the one operand that enumerates its elements (§2023:15.3), and the word of an argument that is one of the
/// function's keywords or a name its format takes there. Every binder of a function-identifier reads its arguments here.</summary>
internal sealed class IntrinsicArgumentBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The arguments bound as operands (<see cref="BindArgOperand"/>).</summary>
    private readonly HashSet<Core.FunctionArgumentContext> _operandArguments = new(ReferenceEqualityComparer.Instance);

    /// <summary>A bare word among the arguments that was not bound as an operand is one of the function's keywords (or the name of
    /// another class its format takes there), and no reference to a data item of the same spelling: recorded as one.</summary>
    internal void RecordKeywordArguments(IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        foreach (var a in argCtxs)
            if (!_operandArguments.Contains(a) && KeywordWordContext(a)?.Parent is Core.DataReferenceContext dref)
                ctx.Data.State.ResolvedOperands.RecordNoReference(dref);
    }

    /// <summary>A bare-word argument that names a TYPE (§2023:15.50.3 AR1 / §2023:15.14.3 AR1: "… a based entry, a type-name,
    /// or a data item of any class or category") — a level-1 TYPEDEF's type-name is the symbol table's (<c>NameClass.TypeName</c>), off the
    /// data-name namespace, so <c>BindArgOperand</c> would report it undefined (AR-15.50.3-1 /
    /// AR-15.14.3-1). Returns the type's template item, or null when the word is not a type-name. An own data-name
    /// of the same spelling cannot exist beside an own type-name (one user-word namespace); but a data-name VISIBLE
    /// here wins over an INHERITED global type-name (§2023:8.4.6.2.1 3 a — a name declared in the referencing element is
    /// the one referenced), which is why the guard resolves the data-name first — in the statement's
    /// scope, so inside a METHOD its own declarations of either kind come first (§2023:11.7.4 GR5).</summary>
    internal DataItem? TypeNameArgument(Core.FunctionArgumentContext a) =>
        KeywordWordOf(a) is { } w && a.fnArgPhraseWord() is null && !ctx.Symbols.TryResolveUnqualified(w, ctx.ActiveScope)
            && ctx.Symbols.Identify(KeywordWordContext(a)!, NameClasses.TypeName, report: true) is { Symbol: var t } ? t : null;

    // ── Argument-list binding: split → ALL expansion → per-segment parse ───────────────────────────────────

    /// <summary>The generic (non-phrase-keyword) argument bind: a table(ALL) argument becomes ONE enumerating operand
    /// (§2023:15.3 — admissible only for a function whose definition repeats an argument), every other
    /// argument one typed operand through <see cref="BindArgOperand"/>.</summary>
    internal List<BoundOperand> BindIntrinsicArgs(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        var args = new List<BoundOperand>();
        foreach (var a in argCtxs)
        {
            if (TryBindAllArgument(sig, a, args)) continue;
            args.Add(BindArgOperand(a, sig));
        }
        return args;
    }

    /// <summary>Bind one function argument to a typed operand (the §2023:8.4.3.2.3 SR8 shapes): a non-numeric literal
    /// stays a categorized literal operand; a sole data reference stays a field operand through the ONE
    /// <c>BindExpr</c>→<c>RefExpr</c> mapping (its category decides string-vs-numeric rendering; a bare
    /// index-name reads its occurrence number, §2023:13.18.38); anything that is not a sole operand (an operator, a unary
    /// sign on an item, enclosing parentheses) is an arithmetic expression: it binds through the §2023:8.8.1.1-screened
    /// <c>BindExpr</c> and is a computed operand, a parenthesized item or literal included. OMITTED is barred for an intrinsic argument
    /// (§2023:8.4.3.2.3 SR7); an unconsumed phrase word is a loud named operand — never a silent skip (§1.4).
    /// <para><paramref name="function"/> is the intrinsic function the argument is written for, null ONLY for a function-prototype activation (UdfBinder), the one
    /// position where the argument crosses to a formal parameter, and it decides two things an intrinsic argument does not
    /// (both kinds of argument are asked their WRITTEN shape, a parenthesized item or literal being an arithmetic
    /// expression to each):
    /// <list type="bullet">
    /// <item>§2023:8.4.3.10.3 SR1a admits the predefined NULL "as an argument in … a function-prototype format function
    /// activation", and an intrinsic-function argument is no such context (§2023:8.4.3.2.2 distinguishes intrinsic-function-name-1
    /// from function-prototype-name-1), so every intrinsic keeps the ONE SR1 refusal, COBOL2576.</item>
    /// <item>§2023:8.4.3.2.4 GR5 decides the manner of passing by whether the argument "is a literal, an arithmetic expression"
    /// or an identifier, so the operand's KIND must say which, as a CALL argument's does (§2023:14.9.4.4 GR8,
    /// <c>BoundCallArg</c>): a sole numeric literal, its sign included, is the literal operand, and an expression that is
    /// not a sole unparenthesized primary is the computed operand it is (<c>RelationConditionBinder.CompoundOperand</c>). Mapped through <see cref="IntrinsicBinder.OperandOf"/> alone, <c>(3)</c> would come back as the literal 3 and <c>(N)</c> as
    /// the item N, because the expression binder drops grouping parentheses; the intrinsic arm wraps them as well (the tail
    /// of <c>BindArgOperandCore</c>), but only an activation argument's sole numeric literal is read from the parse tree.</item>
    /// </list></para></summary>
    internal BoundOperand BindArgOperand(Core.FunctionArgumentContext a, IntrinsicSig? function)
    {
        _operandArguments.Add(a);
        var before = host.Window.Mark;
        using var _ = ctx.Edition.At(a);   // every refusal below is about this argument
        var operand = BindArgOperandCore(a, function).PlacedAt(a);
        host.OperandOrder.Record(operand, before);   // §2023:8.4.3.2.4 GR2 — the window settles the order (OperandOrder)
        return operand;
    }

    private BoundOperand BindArgOperandCore(Core.FunctionArgumentContext a, IntrinsicSig? function)
    {
        bool activationArgument = function is null;
        if (a.OMITTED() is not null)
        {
            ctx.Edition.Error(DiagnosticCatalog.OmittedIntrinsicArgument, "OMITTED shall not be specified as an intrinsic-function argument "
                + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.2.2 SR5", "§2023:8.4.3.2.3 SR7", y2014: "§2014:8.4.2.2.2 SR7")} — OMITTED "
                + "applies to user-defined function parameters declared OPTIONAL)");
            return BoundFailure.Refused<BoundOperandError>(ctx.Edition, "OMITTED intrinsic argument");
        }
        if (a.fnArgPhraseWord() is { } kw)
        {
            // A phrase word this function does not take — REPORTED, not silently staged: the
            // OMITTED arm above reports and this arm does too, so `FUNCTION EXP10(LEADING)` never compiles with zero
            // diagnostics and throws at run time (§2023:4.2.2 ¶3 obliges the indication).
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentNotAValue,
                $"the reserved word '{kw.GetText()}' is written as an argument, which it is not ("
                + ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.3 SR1", "§2023:8.4.3.2.3 SR8", "§2002:8.4.2.2.2 SR6", "§2014:8.4.2.2.2 SR8") + ")"
                + (function is { } named
                    ? $", and the general format of FUNCTION {named.Name} has no phrase that takes it there ({IntrinsicCitations.GeneralFormat(ctx.Edition.Edition, named.Id)})"
                    : ""));
            return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"intrinsic argument '{kw.GetText()}'");
        }
        if (a.nonNumericLiteral() is { } nn)
            // Asked of the parse node first, so an ordinary literal is bound ONCE (by NonNumericOperand) and its
            // screens report once.
            return activationArgument && nn.predefinedNull() is not null
                ? host.Literal.NullAdmittingOperand(nn)!
                : NonNumericOperand(nn);
        // §2023:8.4.3.2.3 SR8 — "a boolean expression" as an argument (FMT-15.45.2): bound through the ONE
        // boolean-expression binder; the class-boolean operand every §2023:15.3 item-3 rule (INTEGER-OF-BOOLEAN,
        // BOOLEAN-OF-INTEGER's siblings) admits and the renderer images as its '0'/'1' string.
        if (a.booleanExpression() is { } be) return new BoundBoolOperand(host.Cond.Boolean.BindBoolExpr(be));
        // §2023:8.4.3.2.3 SR8 — "an identifier", and an ADDRESS-IDENTIFIER is one (§2023:8.4.3.1.2 Format 9):
        // bound through the ONE address-identifier binder into a class-pointer operand (§2023:8.4.3.11.4 GR1 /
        // §2023:8.4.3.13.4 GR1), which a user-defined function's BY VALUE pointer formal admits (SR10) and each
        // intrinsic's own §15.x argument-class rule accepts or refuses by name. A refusal was reported there.
        if (a.addressIdentifier() is { } ai) return host.AddressId.AddressIdentifierOperand(ai, "a function argument");
        // ⛔ A LITERAL ALIAS SUBSTITUTES ITS LITERAL, OF ITS OWN CLASS — HERE, BEFORE THE NUMERIC PATH BELOW. A constant-name: §2023:13.10.4 GR1 "the effect of specifying constant-name-1 in other
        // than this entry is as if literal-1 … were written where constant-name-1 is written", and §2023:13.10.3 SR2 admits
        // it "anywhere that a format specifies a literal of the class and category of constant-name-1". A
        // symbolic-character "defines a figurative constant" (§2023:12.3.7.4 GR11a), which "may be used whenever 'literal'
        // appears in a format" (§2023:8.3.3.6.3 SR1) — `FUNCTION ORD(SPACE)` compiles, so `FUNCTION ORD(S67)` does. An
        // intrinsic argument is such a position for whatever class the function's own §15.x argument rule admits.
        // Without this arm the reference would fall to `BindFunctionArgumentExpr` — the §2023:8.8.1.1 NUMERIC-expression bind —
        // and an alphanumeric or national constant would be "not a numeric operand", a symbolic-character "not defined".
        // Asked of the ONE alias resolution (LiteralOperandBinder.LiteralAliasOf), so the shape is the one every position
        // gets: the substituted literal, or the bare figurative (taken once here, §2023:8.3.3.6.4 GR3).
        // ⚠ A NUMERIC constant deliberately falls through: the expression path already substitutes it correctly
        // (ArithmeticExpressionBinder.RefExpr → BoundNumLiteral) and it must keep participating in arithmetic — an argument
        // like `FUNCTION MAX(K-NUM + 1)` is an expression, not a bare literal, and only that path can bind it.
        if (SoleOperand.DataRef(a.arithmeticExpression()) is { } aliasRef && host.Literal.LiteralAliasOf(aliasRef) is { IsNumeric: false } alias)
            return host.Literal.AliasOperand(alias);
        // A SOLE argument (an unparenthesized item, literal or function-identifier) is NOT an §2023:8.8.1.1 arithmetic expression: its
        // legality comes from this function's own §15.x ARGUMENT RULE, and the string functions admit alphanumeric data. The named
        // entry (BindFunctionArgumentExpr) says so at the call site — TRIM / SUBSTITUTE / FIND-STRING / CONVERT over a PIC X item are
        // legal (DA6). An argument that is not sole IS one, and is screened below.
        // A function-prototype activation's argument is a literal, an identifier or an arithmetic expression by its WRITTEN
        // shape (§2023:8.4.3.2.4 GR5), asked of the parse tree: the bound one has lost the parentheses. A sole
        // figurative ZERO keeps the path below (SoleOperand.NumericLiteral answers a written numeric literal only).
        if (activationArgument && a.arithmeticExpression() is { } ax)
        {
            if (WiseOwl.Cobol.Frontend.Expressions.SoleOperand.NumericLiteral(ax) is { } literal)
                return host.Literal.NumericLiteralOperand(literal);
            // GROUPING-PAREN-ONLY: a primaryExpression's own parenthesis is the arithmetic grouping one (a function's argument
            // list is FNARG_LPAREN inside functionCall, a subscript REF_LPAREN inside dataReference), and only it makes (3) an expression.
            if (WiseOwl.Cobol.Frontend.Expressions.SoleOperand.Primary(ax) is not { } primary || primary.LPAREN() is not null)
                return host.Cond.Relation.CompoundOperand(ax);
        }
        var written = a.arithmeticExpression();
        // ⛔ AN ARGUMENT THAT IS NOT A SOLE OPERAND IS AN ARITHMETIC EXPRESSION, AND §2023:8.8.1.1 SCREENS ITS OPERANDS. The function-argument context suspends the numeric-class screen because a SOLE argument's legality is its function's
        // own §15.x rule (TRIM over a PIC X item). An operator, a unary sign on an item or enclosing parentheses make the argument "an
        // arithmetic expression" (§2023:8.4.3.2.3 SR8), whose identifiers must reference numeric data items (§2023:8.8.1.1): `ABS(X9 + 1)` would digit-decode
        // an alphanumeric X9 under STRICT, and so would `ABS((X9))` if the parentheses were dropped to the field operand the
        // per-function class rule screens. A sole operand is asked of the written shape (SoleOperand), as the activation arm above asks it.
        // ⛔ A PARENTHESIZED SOLE operand, `(BB)`, is ALSO "a boolean expression enclosed in parentheses" (§2023:8.8.2), which the same SR8 admits
        // as an argument (INTEGER-OF-BOOLEAN((BB)), §2023:15.45.3 AR1): it binds under its own context, whose class screen admits class boolean
        // (OperandContext.GroupedFunctionArgument). A compound argument is no boolean expression and binds as arithmetic.
        bool soleOperand = IsSoleOperand(written);
        bool groupedSoleOperand = !soleOperand && WiseOwl.Cobol.Frontend.Expressions.SoleOperand.Unparenthesized(written) is { } enclosed
            && !ReferenceEquals(enclosed, written) && IsSoleOperand(enclosed);
        var bound = soleOperand ? host.Expr.BindFunctionArgumentExpr(written)
            : groupedSoleOperand ? host.Expr.BindGroupedFunctionArgumentExpr(written)
            : host.Expr.BindExpr(written);
        // ⛔ A PARENTHESIZED ARGUMENT IS AN ARITHMETIC EXPRESSION, NEVER THE ITEM OR LITERAL IT ENCLOSES (§2023:8.4.3.2.3 SR8
        // "an identifier, a literal, a boolean expression, or an arithmetic expression", §2023:8.8.1.1 "an arithmetic expression enclosed in
        // parentheses"; the CALL and activation doors ask the same). The expression binder drops grouping parentheses, so (I2) binds
        // to I2's BoundNumRef and (3) to the literal 3; OperandOf would then hand back a field or literal operand, and a "data item or
        // literal" position (FIND-STRING argument-3, §2023:15.37.3 AR3; BASECONVERT arguments 2 and 3, §2023:15.12.3 AR1) would admit it as if the bare
        // item had been written. Asked of the written shape, as IsSoleFunctionIdentifier is; every other bound shape is already the
        // computed operand OperandOf makes of it. A class-BOOLEAN item is the boolean expression it encloses (§2023:8.8.2), not an arithmetic
        // one (INTEGER-OF-BOOLEAN((BB))), and so a boolean-expression operand like `BB B-AND BC`, which a position that
        // takes a data item or a literal and no boolean expression (LENGTH, BYTE-LENGTH, CONCAT) refuses as it refuses that.
        if (!soleOperand && bound is BoundNumRef or BoundNumLiteral)
        {
            var enclosedOperand = IntrinsicBinder.OperandOf(bound, functionValue: false);
            return OperandClass.ClassOf(enclosedOperand) is not Table2Class.Boolean ? new BoundComputedOperand(bound)
                : enclosedOperand is BoundFieldOperand { Place: var item } ? new BoundBoolOperand(new BoundBoolRef(item))
                : enclosedOperand;
        }
        var operand = IntrinsicBinder.OperandOf(bound, functionValue: IsSoleFunctionIdentifier(written, bound));
        // ⛔ A COUNTER REGISTER IS A DATA ITEM ONLY AS WRITTEN SOLE: `(LINAGE-COUNTER)` is an arithmetic expression
        // (§2023:8.8.1.1) and binds to the same BoundLinageCounterRef the bare register does, so the binder says which one was written, as
        // IsSoleFunctionIdentifier does for a function. The data-item screens (IsDataItem, the LENGTH / BYTE-LENGTH / ALGEBRAIC folds) ask it.
        return soleOperand && operand is BoundComputedOperand { Expr: var register } computed && AlgebraicRanges.IsCounterRegister(register)
            ? computed with { CounterRegisterValue = true }
            : operand;
    }

    /// <summary>Is this argument expression, as WRITTEN, a single unparenthesized operand - one primary, or one numeric literal with the sign
    /// that abuts it (<see cref="WiseOwl.Cobol.Frontend.Expressions.SoleOperand"/>)? The boundary between an argument whose legality is its
    /// function's own §15.x rule and an arithmetic expression (§2023:8.4.3.2.3 SR8).
    /// GROUPING-PAREN-ONLY: the primary a parenthesized expression reduces to carries its own LPAREN (a function's argument list
    /// is FNARG_LPAREN inside functionCall, a subscript REF_LPAREN inside dataReference).</summary>
    private static bool IsSoleOperand(Core.ArithmeticExpressionContext? written) =>
        WiseOwl.Cobol.Frontend.Expressions.SoleOperand.Primary(written) is { } sole && sole.LPAREN() is null
        || WiseOwl.Cobol.Frontend.Expressions.SoleOperand.NumericLiteral(written) is not null;

    /// <summary>⛔ THE BINDER'S STATEMENT THAT AN ARGUMENT IS A FUNCTION-IDENTIFIER, ASKED OF THE WRITTEN SHAPE AND NEVER OF THE
    /// BOUND TREE'S (as for <see cref="BoundComputedOperand.IsNumericFunctionValue"/>).
    /// An argument that CONSISTS OF a sole unparenthesized primary which the binder lowered to a call (<c>FUNCTION name (...)</c>) or
    /// to the sum of a variable-length group's length (the keyword-omitted spelling of a function reaches here as a data reference,
    /// §2023:8.4.3.2.3 SR2) is a function-identifier, hence "a temporary data item" (§2023:8.4.3.2.4 GR1). A parenthesized one is an
    /// arithmetic expression (§2023:8.8.1.1) although the expression binder drops the parentheses and gives the same tree; and
    /// <c>FUNCTION LENGTH (VG)</c> of a variable-length group is a <see cref="BoundBinary"/>, which no tree-shape reading calls a
    /// function. A user function's result temp and a folded LENGTH are already a field operand and a function-valued literal.</summary>
    private static bool IsSoleFunctionIdentifier(Core.ArithmeticExpressionContext? written, BoundExpr bound) =>
        // GROUPING-PAREN-ONLY: a primaryExpression's own parenthesis is the arithmetic grouping one (the function's argument
        // list is FNARG_LPAREN inside functionCall, a subscript REF_LPAREN inside dataReference), and only it parenthesizes.
        WiseOwl.Cobol.Frontend.Expressions.SoleOperand.Primary(written) is { } primary && primary.LPAREN() is null
            && (primary.functionCall() is not null || primary.dataReference() is not null)
            && bound is BoundIntrinsicCall or BoundBinary;

    /// <summary>A non-numeric-literal argument as a categorized operand (§2023:8.3.3.4/.5/.6.4 — the same decode +
    /// introduction-gate helpers every literal channel uses). HEXLIT decodes as the alphanumeric literal it is
    /// (§2023:8.3.3.2 Format 2) — DA3.</summary>
    private BoundOperand NonNumericOperand(Core.NonNumericLiteralContext nn)
    {
        // Through the ONE literal mapping (LiteralOperandBinder.NonNumericLiteralOperand), so every literal position
        // supports the same forms (the hexadecimal form included). §2023:8.8.3.3 GR3 concatenation folding and the §2023:8.3.3.4/.5/.6.4
        // decode + introduction gates all live there.
        if (host.Literal.NonNumericLiteralOperand(nn) is { } op) return op;
        // A literal shape the mapping does not take is refused here with a diagnostic, never left to a silent runtime stage.
        ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentNotAValue,
            $"the literal '{WrittenSource.Of(nn)}' is not a form this intrinsic-argument position admits (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3") + ")");
        return BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"literal argument '{WrittenSource.Of(nn)}'");
    }

    /// <summary>The word <see cref="KeywordWordOf"/> reads, as written: the argument's phrase word or its sole unqualified data
    /// reference's word, or null. A name read there is identified through the symbol table from this context.</summary>
    internal static Antlr4.Runtime.ParserRuleContext? KeywordWordContext(Core.FunctionArgumentContext a) =>
        a.fnArgPhraseWord() is { } kw ? kw
        : SoleOperand.DataRef(a.arithmeticExpression()) is { } d && d.dataReferenceSuffix().Length == 0 ? d.cobolWord() : null;

    /// <summary>The bare-word view of an argument for the §15 phrase-keyword functions: a reserved phrase word
    /// (<c>fnArgPhraseWord</c>) or a bare unqualified, unsubscripted name (the IDENTIFIER-shaped phrase words —
    /// ANYCASE, HEX, NAT, ANUM, BYTE, CURRENT, ACTIVATING, NESTED, STACK, TOP-LEVEL). Uppercase; null when the
    /// argument is not a bare word. A word that matches no phrase keyword falls back to the ordinary operand
    /// bind, so a data-name argument is never swallowed.
    /// <para>⛔ THE ONE >>COBOL-WORDS FUNNEL FOR §15 PHRASE WORDS (ISO §2023:7.3.10.4 GR2/GR3/GR4).
    /// Every phrase-keyword function reads its words through here, so the directive is applied ONCE, for the
    /// whole class, in both directions — <see cref="WiseOwl.Cobol.Editions.CobolWordsMap.Resolve"/> maps an EQUATE/
    /// SUBSTITUTE synonym onto the canonical keyword (GR2/GR4) and returns null for an UNDEFINE'd/SUBSTITUTE'd-away
    /// word (GR3/GR4), which drops the argument into the ordinary operand bind as the user-defined word it now is.
    /// This is NOT redundant with the lexer's token retype: it is the ONLY mechanism that reaches a phrase word
    /// the lexer does not make a keyword token (ANYCASE and LOCALE are §2023:8.9 RESERVED words yet arrive as plain
    /// IDENTIFIERs — <c>CobolExpressions.g4</c> functionArgument), and it is also what closes the de-reserved arm
    /// for the words that ARE tokens: the retype turns a de-reserved LEADING into an IDENTIFIER, which would
    /// otherwise reach the <c>cobolWord</c> branch below and be re-read as the keyword by its raw text.</para></summary>
    internal string? KeywordWordOf(Core.FunctionArgumentContext a)
    {
        bool bareName = a.fnArgPhraseWord() is null;
        var tok = KeywordWordContext(a)?.Start;   // the ONE choice of the word, which the symbol-table identification reads too
        var word = WiseOwl.Cobol.Frontend.Parsing.CobolWordsRewriter.CanonicalWordOf(tok, ctx.CobolWords);
        // ⛔ A WORD INTRODUCED AFTER THIS EDITION IS A USER-DEFINED WORD EXACTLY WHEN THE PROGRAM DECLARES IT
        // (the parser's IsKeywordReadingHere determination, one layer down). ANYCASE and LOCALE are
        // §2023:8.9 reserved only from 2002 (reserved-words.json), so at COBOL-85 `01 ANYCASE PIC X(3)` is legal and
        // NUMVAL-C('USD1,234.56' ANYCASE) names it as argument-2 — reading it as the keyword would refuse
        // conforming source (or, before the keyword's edition gate, swallow the operand). A not-yet-introduced word
        // that NO declaration names keeps its keyword reading, so the edition gate ("requires COBOL-2002") still
        // answers. ReservedWords.AdmitsAsKeyword is the ONE "introduced after this edition" predicate: from the
        // edition that introduced it a word stays the keyword in its own position even when a data item shares the
        // spelling (PHYSICAL, which no edition reserves; pb7732_length_of_item_named_physical).
        if (bareName && word is not null
            && !WiseOwl.Cobol.Editions.ReservedWords.AdmitsAsKeyword(word, ctx.Edition.Edition.Year)
            && ctx.Symbols.DeclaresDataName(word, ctx.ActiveScope))
            return null;
        return word;
    }

    /// <summary>
    /// A <c>table(… ALL …)</c> argument (ISO §2023:15.3): detected from an argument that is a sole data
    /// reference whose one subscript list (a parsed subscriptPart) holds an
    /// ALL, and bound as ONE <see cref="TableAllPlace"/> operand the backend ENUMERATES — never a bind-time
    /// expansion into N operands. Returns true when the argument IS such a reference (consuming it — including a
    /// loud error operand for an unresolvable shape); false hands the argument to the ordinary operand bind.
    /// <para><b>§2023:15.3 admissibility, decided FIRST and from the DEFINITION:</b> "When the definition of a function
    /// permits an argument to be repeated a variable number of times, a table may be referenced by … ALL" — so on a
    /// function whose format repeats no argument (MOD, ANNUITY, LOG, INTEGER-OF-DAY …) the ALL is rejected as such
    /// (COBOL1645), at ANY table cardinality (a bind-time expansion would accept `MOD(E(ALL) B)` over a
    /// one-occurrence table outright and reject the three-occurrence twin only through the arity count). The
    /// property is <see cref="IntrinsicSig.RepeatsAnArgument"/>, pinned to the §15.x.2 formats by drift test.</para>
    /// <para><b>The ranges are the standard's three</b>, one <see cref="AllCount"/> per ALL level, outermost first:
    /// a fixed OCCURS count; an OCCURS DEPENDING table's data-name-1 value ("the range of values is determined by
    /// the object of the OCCURS DEPENDING ON clause" — the runtime quantity, the
    /// FMT-15.60.2 family); a dynamic-capacity table's current capacity ("from 1 to the current capacity of the
    /// table" — a level a walk over <c>Occurs</c> alone cannot build, because a dynamic table has no <c>Occurs</c>). A nested dynamic
    /// table's capacity path carries the OUTER index variables, so each occurrence's own capacity is read.</para>
    /// </summary>
    internal bool TryBindAllArgument(IntrinsicSig sig, Core.FunctionArgumentContext a, List<BoundOperand> args)
    {
        if (SoleOperand.DataRef(a.arithmeticExpression()) is not { } dref || WrittenQualifiedName.Of(dref) is not { } named) return false;
        using var at = ctx.Edition.At(a);
        string name = named.Name;
        var before = host.Window.Mark;   // the pre-ops its subscripts register are the argument's own (§2023:8.4.3.2.4 GR2, recorded below)

        // Collect OF/IN qualifiers and the ONE trailing subscript group — which the grammar hangs off the LAST
        // qualification when qualifiers are present (qualification : (OF|IN) cobolWord (subscriptPart|refModPart)*).
        // A reference modifier written AFTER the subscript group is part of the shape: the identifier
        // format prints `[ ( {subscript} ... ) ] [ reference-modifier ]` (§1985:IV.4.3.8.5.2), and "If an ALL subscript
        // is specified for an operand, the reference-modifier is applied to each of the implicitly specified elements of
        // the table" (§1985:IV.4.3.8.4.4 GR3a; §2023:15.3: "the effect is as if each table element associated with that
        // subscript position were specified", each one the identifier with its modifier). It is admitted below through
        // the one reference-modification tail. A modifier BEFORE the subscripts is not this shape.
        // A qualifier written AFTER the subscripts (`TE (ALL) OF TT`, `TE (ALL) OF TT (2:2)`) is ExpressionFormationPass's
        // COBOL2776 at every edition (§2023:8.4.2.3.2 Format 1 and §1985:IV.4.3.8.5.2: the subscripts follow the whole
        // qualified name); like every other reader of a reference (ReferenceResolver.ReadWritten) the ALL bind flattens it into
        // the qualifier list, so that one diagnostic is the whole report — handing the argument to the ordinary bind instead
        // would draw a second, COBOL2363, claiming the ALL itself is misplaced.
        // ⛔ ONE RULE FOR EVERY WRITTEN PART, wherever the grammar hangs it (a suffix of the name, or a part of a qualification:
        // `qualification : (OF|IN) cobolWord (subscriptPart|refModPart)*`), in written order: a subscript group is the first
        // and only one, and a reference modifier stands after it. A chain of arms per position would refuse a
        // qualifier that carries a modifier and no subscripts even when the subscript group comes before that
        // qualifier.
        var quals = new List<string>();
        Core.SubscriptPartContext? sp = null;
        bool Admit(Antlr4.Runtime.ParserRuleContext part)
        {
            if (part is Core.SubscriptPartContext group)
            {
                if (sp is not null) return false;                // a second subscript group — not the shape
                sp = group;
                return true;
            }
            return sp is not null;                               // a reference modifier: after the subscript group only
        }
        foreach (var suffix in dref.dataReferenceSuffix())
        {
            if (suffix.refModPart() is { } rm) { if (!Admit(rm)) return false; continue; }
            if (suffix.subscriptPart() is { } direct) { if (!Admit(direct)) return false; continue; }
            if (suffix.qualification() is not { } q || q.cobolWord() is not { } qw) return false;
            quals.Add(qw.GetText());
            foreach (var part in q.children)
                if (part is Antlr4.Runtime.ParserRuleContext writtenPart and (Core.SubscriptPartContext or Core.RefModPartContext)
                    && !Admit(writtenPart))
                    return false;
        }
        if (sp is null) return false;

        // THE SAME declaration-informed '(' predicate the two reference-resolution callers use:
        // without it the "unknown → no split" fallback would apply here and a
        // §2023:8.4.2.3.2 NOTE-2 parenthesized-expression subscript (`T (CTR (- OFF) ALL)`) would join itself to the
        // preceding name. Three callers, one §2023:8.4.2.3.3 SR2 answer.
        var innerSegs = ctx.Refs.Subscripts.SubscriptSegmentsOf(sp);
        if (!innerSegs.Any(SubscriptBinder.IsAllSegment)) return false;

        if (!sig.RepeatsAnArgument)
        {
            ctx.Edition.Error(DiagnosticCatalog.AllSubscriptNotRepeatable,
                $"FUNCTION {sig.Name} argument '{name}(… ALL …)': the ALL subscript is permitted only when the "
                + "function's definition permits an argument to be repeated a variable number of times ("
                + ctx.Edition.Edition.CiteRule("§1989:A.2.2", "§2023:15.3", "§2002:15.2", "§2014:15.3") + "), and "
                + $"FUNCTION {sig.Name}'s general format repeats none — write the occurrence you mean, or use a function "
                + "whose format is `{ argument } …` (MAX, MIN, SUM, MEAN, …).");
            args.Add(BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"FUNCTION {sig.Name} table(ALL) argument"));
            return true;
        }
        // A REPEATING SUM entry's counter is a table too (ISO §2023:13.18.54.4 GR8a: "corresponding occurrence of the
        // sum counter"): it is asked of the ONE counter resolver FIRST, in the order
        // ReferenceResolver.Resolve asks it, and its register carries the OCCURS levels the walk below reads.
        var counter = ctx.Refs.Counters.SumCounterFamilyFor(dref, report: true);
        if ((counter?.Family.Register ?? ctx.Refs.Names.FindReportedItem(dref, named)) is not { } item)
        {
            // The resolver's ONE reported lookup (reported, and screened by §2023:13.7.3 SR4 for a
            // LINKAGE table the procedure division may not reference): the §2023:8.4.2.1 /
            // §2023:8.4.2.2 report and the LINKAGE screen are FindReportedItem's.
            args.Add(BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"table(ALL) reference '{name}'"));
            return true;
        }
        // The table levels on the item's ancestor chain, outermost first — the AccessPath subscript order, from
        // THE one §2023:8.4.2.3.3 SR3 walk (DataItem.SubscriptLevels). A dynamic-capacity table IS a
        // level (IsTable), which an `Occurs is not null` walk would miss.
        var levels = item.SubscriptLevels();
        if (levels.Count != innerSegs.Count)
        {
            // The resolver's ONE §2023:8.4.2.3.3 SR2/SR3 report.
            ctx.Refs.Subscripts.ScreenSubscriptArity(dref, item, innerSegs.Count);
            args.Add(BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"table(ALL) subscript count for '{name}'"));
            return true;
        }

        var indices = new LocalVector(new StatementLocal(StatementLocalRole.TableAllIndices, _allSerial++));
        var exprs = new Position[innerSegs.Count];
        var counts = new List<AllCount>();
        var outerExprs = new List<Position>();   // the index of every level ABOVE the current one
        List<IndexUse> indexNames = [];   // §2023:8.4.2.3.3 SR4's collector — see below the loop
        for (int i = 0; i < innerSegs.Count; i++)
        {
            DataItem level = levels[i];
            if (SubscriptBinder.IsAllSegment(innerSegs[i]))
            {
                exprs[i] = new PositionLocalElement(indices, counts.Count);
                // The level's range is the ONE current-occurrence-count model (fixed / ODO / dynamic capacity) — or,
                // for a repeating sum counter, its report-writer twin (a DEPENDING level counts by §2023:13.18.38.4 GR13).
                if ((counter is (_, { } countedFamily)
                        ? ctx.Refs.Counters.SumCounterOccurrenceCount(countedFamily, i)
                        : ctx.Refs.Places.CurrentOccurrenceCount(level, outerExprs)) is not { } count)
                {
                    args.Add(BoundFailure.Unbuilt<BoundOperandError>(ctx.Edition, level.OccursSpec is { Depending: { } dep }
                        ? $"table(ALL) over OCCURS DEPENDING table '{name}': data-name-1 '{dep.DisplayName}' could not be addressed"
                        : $"table(ALL) over dynamic-capacity table '{name}': the table could not be addressed"));
                    return true;
                }
                counts.Add(count);
            }
            else if (ctx.Refs.Subscripts.BindIndexSegment(innerSegs[i], indexNames) is { } bound)
                exprs[i] = bound;
            else
            {
                args.Add(BoundFailure.Unbuilt<BoundOperandError>(ctx.Edition, $"table(ALL) subscript of '{name}'"));
                return true;
            }
            outerExprs.Add(exprs[i]);
        }
        // §2023:8.4.2.3.3 SR4 — "Index-name-1 shall correspond to a data description entry in the hierarchy of the table
        // being referenced that contains an INDEXED BY phrase specifying that index-name" — through THE ONE screen the
        // ordinary subscript reading asks (SubscriptBinder.ReadSubscripts), over the index-names the written
        // non-ALL segments carried. The ALL segments name none.
        ctx.Refs.Subscripts.ScreenIndexNameAssociation(item, indexNames);
        // Each ALL level's OCCURS DEPENDING count is an implicit reference of the argument (§2023:15.3: every current
        // occurrence): one in a LINKAGE record the header does not admit is refused.
        ctx.Refs.Names.ScreenImplicitLinkageCounts(dref, counts);
        if ((counter is ({ } counterReport, { } counterFamily)
                ? ctx.Refs.Counters.SumCounterPlace(counterReport, counterFamily, exprs)
                : ctx.Refs.ResolveByName(named, exprs)) is not { } element)
        {
            args.Add(BoundFailure.Unbuilt<BoundOperandError>(ctx.Edition, $"table(ALL) occurrence of '{name}'"));
            return true;
        }
        // The reference modifier written after the subscripts, through THE ONE reference-modification tail every
        // identifier takes (ReferenceResolver.ResolveImplCore's): the §2023:8.4.3.3.3 SR3 count, the SR1 admission of the
        // element's description and its literal range screens, and the GR5 view. The view is the ELEMENT's, so the backend's one
        // enumeration applies it to each occurrence.
        var written = ReferenceResolver.ReadWritten(dref);
        if (written.IsReferenceModified)
        {
            if (!ctx.Refs.RefMods.ScreenRefModCount(written.RefModCount, dref, name)
                || ctx.Refs.RefMods.ReadScreenedRefMod(written, element.Item, out _) is not { } spec)
            {
                args.Add(BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"reference modification of table(ALL) argument '{name}'"));
                return true;
            }
            if (ctx.Refs.RefMods.RefModView(element.Item, element, spec) is not { } view)
            {
                args.Add(BoundFailure.Unbuilt<BoundOperandError>(ctx.Edition, $"reference modification of table(ALL) argument '{name}'"));
                return true;
            }
            element = view;
        }
        // ⛔ AN ALL ARGUMENT IS AN ARGUMENT OF THE LIST LIKE ANY OTHER: §2023:15.3 makes it "as if each table element ...
        // were specified", each evaluated at its place in the argument list (§2023:8.4.3.2.4 GR2), so the window records it and a later
        // argument's activation holds it (OperandOrder.Hold -> SendingValueTemp.MaterializeTableAll) - it is not enumerated
        // where the call renders, after the activation.
        var operand = new BoundFieldOperand(new TableAllPlace(element, indices, counts)).PlacedAt(a);
        args.Add(operand);
        host.OperandOrder.Record(operand, before);
        return true;
    }

    /// <summary>One index vector per table(ALL) operand in the unit (the ordinal of its
    /// <see cref="StatementLocalRole.TableAllIndices"/> local): a nested
    /// function inside a fixed subscript of an ALL argument renders its own enumeration lambda INSIDE the outer
    /// one, and C# forbids a lambda parameter that shadows an enclosing one.</summary>
    private int _allSerial;
}
