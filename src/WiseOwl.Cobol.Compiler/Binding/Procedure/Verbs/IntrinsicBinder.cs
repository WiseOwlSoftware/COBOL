// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// What a function-identifier is (§2023:8.4.3.2): the form with the word FUNCTION and the form the REPOSITORY paragraph lets omit it, which of
/// the parentheses after the name is an argument list, reference modification of the value, and which function the name names: a user-defined
/// function, a function-pointer or an intrinsic function, in that order (§2023:12.3.8.4 GR12).
/// <para>The arguments are parse trees: <c>functionCall : FUNCTION functionName (FNARG_LPAREN functionArgList? FNARG_RPAREN)?</c>, the
/// parentheses of an argument list with a token type of their own (§2023:8.4.3.2.3 SR6). The keyword-omitted form <c>name(args)</c>
/// (§2023:8.4.3.2.3 SR2) arrives as a <c>dataReference</c> whose <c>subscriptPart</c> carries the arguments, because a grammar alternative
/// would be an irreducible ambiguity; every item of that list is a <c>functionArgument</c> too, so both forms bind through
/// <see cref="IntrinsicArgumentBinder"/>. <see cref="IntrinsicCallBinder"/> binds the call of a function the catalog holds.</para>
/// <para>That an edition below COBOL-2002 has no keyword-omitted form is decided at the top of <see cref="KeywordOmittedFunction"/>, because it
/// decides what the parse means and not only whether it is conforming.</para></summary>
internal sealed class IntrinsicBinder(BinderContext ctx, StatementBindContext host, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    public IntrinsicBinder(BinderContext ctx, StatementBindContext host) : this(ctx, host, new(ctx, host), new(ctx)) { }

    /// <summary>The reader of a written argument list, which a function-prototype activation asks as well.</summary>
    internal IntrinsicArgumentBinder Arguments => arguments;

    internal IntrinsicCallTail Tail => tail;

    /// <summary>The binder of a call once the function is known.</summary>
    internal IntrinsicCallBinder Calls { get; } = new(ctx, host, arguments, tail);

    /// <summary>FUNCTION call in an expression position (the <c>BindPrimary</c> hook). A trailing
    /// <c>refModPart</c> reference-modifies the RESULT (ISO §2023:8.4.3.3.3 SR2), unless <paramref name="resultModified"/> is false: the
    /// object of a property is the function's value, and a modifier written after it is the property value's (§2023:8.4.3.1.4 GR1g).</summary>
    public BoundExpr BindIntrinsic(Core.FunctionCallContext fc, bool resultModified = true)
    {
        using var _ = ctx.Edition.At(fc);   // a rule of the function stands at the function-identifier
        // A numeric or integer function that is an operation of its own binds under the arithmetic its own operands put in
        // force (§2002:8.8.1.3; BinderContext.OperationArithmetic), and carries it to the renderer.
        if (ctx.OperationArithmetic(fc) is not { } native) return BindIntrinsicCall(fc, resultModified).PlacedAt(fc);
        using var arithmetic = ctx.InOperationArithmetic(native);
        return (BindIntrinsicCall(fc, resultModified) with { NativeArithmeticOperation = native }).PlacedAt(fc);
    }

    private BoundExpr BindIntrinsicCall(Core.FunctionCallContext fc, bool resultModified)
    {
        // The KEYWORD-OMITTED alternative for a reserved intrinsic name (RANDOM / SIGN / SUM —
        // §2023:8.9-reserved words that are also §2023:8.11 intrinsic function names). §2023:8.4.3.2.3 SR2 permits the omission
        // ONLY when the REPOSITORY declares the function, which the grammar cannot know; enforce it here.
        // Rejecting is unambiguous: a reserved word cannot be a data name (§2023:8.3.2.4.1), so there is no other
        // reading to fall back to and a plain, cited error is the whole answer.
        IToken? reservedToken = fc.reservedIntrinsicArgFn()?.Start ?? fc.RANDOM()?.Symbol;
        if (reservedToken is not null)
        {
            // The word the DIRECTIVE made of the token, resolved once: the lexer already respelled a
            // SUBSTITUTE synonym canonically, so a second resolution would read the de-reserved literal-4 as removed.
            var fw = FunctionWord.OfToken(reservedToken, ctx.CobolWords);
            string fn = fw.Written;
            if (ReportSumClauseWord(fc))
            {
                // Below 2014 there is no such rule and the REPOSITORY check below decides (§2002:12.2.7.3 GR13), so this
                // fires at 2014 and 2023 alone and the y1985 text is never chosen.
                ctx.Edition.Error(DiagnosticCatalog.ReportSumWithoutFunctionKeyword,
                    $"'{fn}' is written as a function call without the word FUNCTION, and within a "
                    + "report description entry a SUM not preceded by FUNCTION is the SUM clause even when the REPOSITORY declares the "
                    + $"intrinsic ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:13.18.54.2 SR9", "§2023:13.18.54.3 SR9")}) "
                    + $"— write 'FUNCTION {fn}'.");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {fn}");
            }
            if (!ctx.Data.Words.IsRepositoryIntrinsic(fw))   // the ONE REPOSITORY membership
            {
                RefuseMissingFunctionKeyword(fn);
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {fn}");
            }
            // The parenthesis after the name is the ARGUMENT LIST (subscriptPart) unless it holds a colon, in which
            // case the parser read it as a reference modifier (refModPart) of a zero-argument result — the same two
            // shapes, decided the same way, as KeywordOmittedFunction. §2023:8.4.3.2.3 SR6 is then applied exactly as for
            // the FUNCTION-keyword form, so `RANDOM (1:4)` is rejected as an argument list on both routes.
            var sp = fc.subscriptPart();
            if (sp is null && fc.refModPart().Length > 0 && DefinitionPermitsArguments(fw, reservedToken)) return Sr6ArgumentListError(fn);
            var args = sp is null ? [] : ArgumentsOf(sp);
            return args is null
                ? BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {fn} arguments")
                : FinishIntrinsic(fc, BindIntrinsicCore(fc, fw, reservedToken, args), fn, resultModified);
        }
        IToken nameToken = fc.functionName().Start;
        var functionWord = FunctionWord.OfToken(nameToken, ctx.CobolWords);
        string name = functionWord.Written;
        string display = $"FUNCTION {name}";
        // §2023:8.4.3.2.3 SR6 is decided HERE, from the function's DEFINITION and BEFORE the arguments bind — never
        // after. `FUNCTION UPPER-CASE (1:4)` parses as a name plus a refModPart (the FNARG_LPAREN is the
        // ref-mod's, not a direct child), so the argument list is EMPTY; binding first would report the §2023:15.3
        // arity error ("takes 1 argument(s); 0 given") about an argument
        // list the user never wrote, and the SR6 arm inside the ref-mod applier would then never see the call.
        if (fc.FNARG_LPAREN() is null && fc.refModPart().Length != 0 && DefinitionPermitsArguments(functionWord, nameToken))
            return Sr6ArgumentListError(display);
        // §2023:8.4.3.2.3 SR5 — "If function-pointer-name-1 is specified, the parentheses shall be specified" — decided
        // from the parse like SR6 above, before any bind: `FUNCTION FP` and `FUNCTION FP (1:4)` write no argument
        // list.
        if (fc.FNARG_LPAREN() is null && FunctionPointerNamed(nameToken, report: false) is not null)
        {
            using var _ = ctx.Edition.At(nameToken);
            ctx.Edition.Error(DiagnosticCatalog.FunctionPointerParenthesesRequired,
                $"{display}: '{name}' is a function-pointer, so the function-identifier shall write its argument "
                + $"list in parentheses — '(' ')' for none ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.4.2.2.2 SR5", "§2023:8.4.3.2.3 SR5")})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, display);
        }
        return ReadArguments(fc.functionArgList)
            ? FinishIntrinsic(fc, BindIntrinsicCore(fc, functionWord, nameToken, fc.functionArgList()?.functionArgument() ?? []), display, resultModified)
            : BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{display} arguments");
    }

    /// <summary>ISO §2023:13.18.54.3 SR9 (from COBOL 2014, §2014:13.18.54.2 SR9): "Within a report description entry, if the keyword
    /// SUM is preceded by the keyword FUNCTION, SUM is a reference to the SUM intrinsic function. Otherwise, SUM refers to the report
    /// writer SUM clause". True for a keyword-omitted SUM call inside a report description entry at an edition that has the rule.
    /// The parse gives `SUM (` the call's argument list only where the clause reading cannot stand: where the entry owes an operand
    /// (CobolLexer.IsReportSumClauseKeyword), or where the paren holds what no parenthesized addend can (ReportSumReading,
    /// `SUM WA SUM (WB WC)`), so this tree is the SUM clause written as a function call. The token's type is its effective keyword
    /// (the lexer retyped a >>COBOL-WORDS synonym of SUM to SUM).</summary>
    private bool ReportSumClauseWord(Core.FunctionCallContext call)
    {
        if (call.reservedIntrinsicArgFn()?.SUM() is null || !ctx.Edition.Edition.SumInReportEntryIsTheClause) return false;
        for (var node = call.Parent; node is not null; node = node.Parent)
            if (node is Core.ReportDescriptionEntryContext) return true;
        return false;
    }

    /// <summary>ISO §2023:8.4.3.2.3 SR6 — "If a function's definition permits arguments and a left parenthesis
    /// immediately follows function-prototype-name-1 or intrinsic-function-name-1, the left parenthesis is
    /// always treated as the left parenthesis of that function's arguments." The ONE answer to "does this
    /// function's DEFINITION permit arguments", read from the definition the reference names: the
    /// REPOSITORY-declared user function's prototype (its USING formals — SR6 names function-prototype-name-1
    /// too, and §2023:12.3.8.4 GR12 gives the user function precedence over a same-named intrinsic) or the catalog
    /// signature (a >>COBOL-WORDS synonym resolves to its canonical first). Asked BEFORE any argument binds, by
    /// every route a `NAME (start:length)` can arrive on — the FUNCTION-keyword form, the reserved-name
    /// keyword-omitted form and <see cref="KeywordOmittedFunction"/> — because once the group has been read as
    /// a ref-mod the bind reports an ARITY error about an empty argument list, and no later check can undo a
    /// diagnostic already issued. False for a name that is neither: the ordinary paths report it. <paramref name="written"/> is the
    /// token <paramref name="word"/> was read from; the user function is the symbol table's (a probe: it records nothing).</summary>
    private bool DefinitionPermitsArguments(FunctionWord word, IToken written)
    {
        // >>COBOL-WORDS, already resolved ONCE in the FunctionWord (ISO §2023:7.3.10.4 GR2/GR3/GR4). A name the directive REMOVED (UNDEFINE literal-3 / SUBSTITUTE literal-4) is not a function
        // name, so its definition permits nothing — the '(' that follows is a ref-mod, not an argument list.
        if (word.Canonical is not { } name) return false;
        if (FunctionPrototypeWritten(written, report: false) is { } function)
            return function.Signature is { } fn && fn.Formals.Count > 0;
        return IntrinsicCatalog.TryGet(name, out var sig) && sig.PermitsArgumentsAt(ctx.Edition.Edition);
    }

    /// <summary>The other side of <see cref="DefinitionPermitsArguments"/>: the name is a function's, and its definition permits no
    /// arguments, so the parenthesis after it is not the function's (§2023:8.4.3.2.3 SR6, §2014:8.4.2.2.2 SR6, §2002:8.4.2.2.2 SR4). False
    /// for a prototype without a known signature, and for a function-pointer, whose parentheses SR5 requires.</summary>
    private bool DefinitionPermitsNoArguments(FunctionWord word, IToken written)
    {
        if (word.Canonical is not { } name) return false;
        if (FunctionPrototypeWritten(written, report: false) is { } function)
            return function.Signature is { Formals.Count: 0 };
        return ctx.Refs.Names.FunctionPointerNamed(written, report: false) is null && IntrinsicCatalog.TryGet(name, out var sig)
            && !sig.PermitsArgumentsAt(ctx.Edition.Edition);
    }

    /// <summary>Reads the lists under <paramref name="root"/> by the definitions of the functions in them, before any operand binds: where
    /// a parenthesis with no colon follows the name of a function that permits no arguments, it begins the next item of the list around
    /// the function (<c>FUNCTION MAX (FUNCTION PI (A) B)</c> has three arguments), and the tree takes that reading
    /// (<see cref="ListReading"/>). A parenthesis that no list can take stays where the parse put it, and the function's binding refuses it.</summary>
    internal void ReadListsByDefinition(ParserRuleContext root)
    {
        HashSet<IToken>? refused = null;
        while (FirstNotOfItsFunction(root, refused) is (var reference, var open, var close))
            if (!ListReading.TryReadAsNextItem(reference, open, close, ctx.Edition.Edition, ctx.CobolWords)) (refused ??= []).Add(open);
    }

    /// <summary>The first function-identifier under <paramref name="node"/> whose parenthesis its function does not permit, with that
    /// parenthesis, except those in <paramref name="refused"/>.</summary>
    private (ParserRuleContext Reference, IToken Open, IToken Close)? FirstNotOfItsFunction(ParserRuleContext node, HashSet<IToken>? refused)
    {
        switch (node)
        {
            case Core.FunctionCallContext call when call.FNARG_LPAREN() is { } open && call.functionArgList() is not null
                    && refused?.Contains(open.Symbol) is not true
                    && DefinitionPermitsNoArguments(FunctionWord.OfToken(call.functionName().Start, ctx.CobolWords), call.functionName().Start):
                return (call, open.Symbol, call.FNARG_RPAREN().Symbol);
            case Core.DataReferenceContext dref when dref.dataReferenceSuffix() is [{ } suffix, ..]
                    && suffix.subscriptPart() is { } part && part.subscriptList() is not null && dref.cobolWord() is { } word
                    && refused?.Contains(part.Start) is not true
                    && DefinitionPermitsNoArguments(FunctionWord.OfToken(word.Start, ctx.CobolWords), word.Start)
                    && KeywordOmittedFunctionName(dref) is not null:
                return (dref, part.Start, part.Stop);
        }
        for (int i = 0; i < node.ChildCount; i++)
            if (node.GetChild(i) is ParserRuleContext child && FirstNotOfItsFunction(child, refused) is { } found) return found;
        return null;
    }

    /// <summary>The refusal of a catalogued intrinsic written without the word FUNCTION that REPOSITORY does not declare
    /// (§2023:8.4.3.2.3 SR2), for the reserved names and every other one. Where the REPOSITORY FUNCTION entry does not exist yet (the
    /// construct catalogue row the entry's own gate reads) there is nothing to add: the word FUNCTION is the only form.</summary>
    private void RefuseMissingFunctionKeyword(string fn)
    {
        string remedy = ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.RepositoryFunction2002)
            ? $"write 'FUNCTION {fn}', or add 'REPOSITORY. FUNCTION {fn} INTRINSIC.' (or FUNCTION ALL INTRINSIC)."
            : $"the REPOSITORY FUNCTION entry is a COBOL-2002 introduction (targeting COBOL-{ctx.Edition.DialectLevel}), "
              + $"so write 'FUNCTION {fn}'.";
        ctx.Edition.Error(DiagnosticCatalog.FunctionKeywordOrArgumentListForm,
            $"'{fn}' is written without the word FUNCTION, but the REPOSITORY paragraph does not declare "
            + $"it. {ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.2 prints the word FUNCTION in every function-identifier and has no omission of it", "§2023:8.4.3.2.3 SR2 allows the omission only for an intrinsic named in REPOSITORY", "§2002:8.4.2.2.2 SR2 allows the omission only for an intrinsic named in REPOSITORY", "§2014:8.4.2.2.2 SR2 allows the omission only for an intrinsic named in REPOSITORY")} — {remedy}");
    }

    /// <summary>The SR6/SR8 verdict for a `(start:length)` group written directly after the NAME of a function
    /// whose definition permits arguments (<see cref="DefinitionPermitsArguments"/>): that '(' opened an
    /// ARGUMENT LIST, and <c>start:length</c> is not one of the §2023:8.4.3.2.3 SR8 argument shapes — so it is
    /// reported as the argument-list error it is, never as an arity error, a class error about a ref-mod that
    /// was never written, or (keyword-omitted) an undefined data-name. <c>FUNCTION RANDOM (1:4)</c> is the
    /// standard's own cautionary shape (the SR6 NOTE, where the empty list <c>FUNCTION RANDOM ()</c> is how a
    /// function with only optional arguments is written argument-less); the legal way to reference-modify a
    /// result is to write the argument list first — <c>FUNCTION UPPER-CASE(x) (1:2)</c>.</summary>
    private BoundExprError Sr6ArgumentListError(string display)
    {
        ctx.Edition.Error(DiagnosticCatalog.FunctionKeywordOrArgumentListForm, $"'{display} (…)' — the '(' after the name of a function that "
            + $"takes arguments is ALWAYS its argument list ({ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.2, whose general format writes the argument list before the reference-modifier", "§2023:8.4.3.2.3 SR6", "§2002:8.4.2.2.2 SR4", "§2014:8.4.2.2.2 SR6")}), so this is an argument list "
            + $"and 'start:length' is not a valid argument ({ctx.Edition.Edition.Cite("§1985:IV.4.3.8.3.3 SR1", "SR8", "SR6", "SR8")}). Reference-modify the RESULT by writing the "
            + $"argument list first: {display}(<arguments>) (start:length).");
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{display} arguments");
    }

    /// <summary>The tail both <c>functionCall</c> alternatives share: the §2023:8.4.3.3.3 ref-mod on the RESULT.
    /// Shared so the FUNCTION-keyword form and the reserved-name keyword-omitted form cannot
    /// drift apart on SR2/SR3/SR6.</summary>
    private BoundExpr FinishIntrinsic(Core.FunctionCallContext fc, BoundExpr call, string display, bool resultModified)
    {
        if (call is BoundNumRef { Place.Item: { } returned }) ctx.Data.State.ResolvedOperands.RecordResult(fc, returned);
        if (!resultModified || fc.refModPart() is not { Length: > 0 } refMods) return call;
        // §2023:8.4.3.3.3 SR3, enforced by the ONE count screen rather than by the grammar's arity, so that a function
        // result, an inline invocation and a data reference report the SAME diagnostic.
        if (!ctx.Refs.RefMods.ScreenRefModCount(refMods.Length, fc, display))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"reference modification of {display}");
        // §2023:8.4.3.2.3 SR6 was already decided by the caller, from the definition, before the call bound — the
        // only ref-mod that reaches here is one that FOLLOWS the argument list (or a zero-argument function).
        return ResultRefMod(call, refMods[0], display);
    }

    /// <summary>
    /// Apply a reference modification to a FUNCTION RESULT — the ONE applier, shared by the
    /// FUNCTION-keyword form and both keyword-omitted shapes, so §2023:8.4.3.3.3 SR2 is enforced once.
    /// <para><b>ISO §2023:8.4.3.2.3 SR6</b> is NOT decided here, and deliberately so: a
    /// <c>(1:4)</c> misread as a ref-mod leaves the argument list EMPTY, so for every function that REQUIRES an
    /// argument the bind would report an arity error and return a <see cref="BoundExprError"/> before
    /// this applier could look (<c>FUNCTION UPPER-CASE (1:4)</c> would draw "takes 1 argument(s); 0
    /// given" while <c>FUNCTION RANDOM (1:4)</c> (MinArgs 0) would draw the SR6 message). Every caller asks
    /// <see cref="DefinitionPermitsArguments"/> BEFORE binding and returns <see cref="Sr6ArgumentListError"/>;
    /// what reaches here is a ref-mod that follows an argument list, or one on a zero-argument function.</para>
    /// <para><b>ISO §2023:8.4.3.3.3 SR2</b> — "If identifier-1 is a function-identifier, it shall reference an
    /// alphanumeric, boolean, or national function." A numeric/integer function has no character positions for
    /// §2023:8.4.3.3.4 GR4 to number, so it is rejected with <c>COBOL1629</c>.</para>
    /// <para>A USER-DEFINED function's result is already a real <see cref="Place"/> (the §2023:8.4.3.2.4 GR1 caller
    /// temp cloned from the RETURNING item), so it reference-modifies through the SAME
    /// <see cref="RefModPlace"/> a data item does — no second slicer, and the temp's own category answers SR2.</para>
    /// </summary>
    private BoundExpr ResultRefMod(BoundExpr call, Core.RefModPartContext modifier, string display)
    {
        var spec = ctx.Refs.RefMods.ReadRefMod(modifier, out _);
        if (call is BoundExprError) return call;                    // already loud — do not stack a second report
        // The result's category through the ONE operand-category reader: a user function's temporary is the
        // RETURNING item's clone (§2023:8.4.3.2.4 GR1), so an alphanumeric group answers alphanumeric (§2023:8.5.2.1) and a national
        // or bit group its as-if picture's category — the Item.Pic this arm read is null for every group. A strongly-typed group's
        // class is its type-name (§2023:8.5.2.1), none of SR2's three, and is refused as MoveBinder.ScreenFromFunctionClass names it.
        var operand = OperandOf(call, functionValue: true);
        PicCategory? category = operand is BoundFieldOperand { Place.Item: var returningItem }
                && StrongTypeModel.StrongGroupType(returningItem).Name is not null
            ? null
            : OperandClass.OperandCategory(operand);
        // §2023:8.4.3.3.3 SR2. NumericEdited is NOT admitted: SR2 names the three FUNCTION types (§2023:15.2), and no
        // intrinsic is numeric-edited — the category exists here only for a user-function RETURNING item.
        if (category is not (PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean))
        {
            ctx.Edition.Error(DiagnosticCatalog.RefModFunctionResultClass,
                $"'{display}' is not an {ctx.Edition.Edition.Choose("alphanumeric function", "alphanumeric, boolean, or national function")}, so its result cannot be "
                + $"reference-modified ({ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.3 SR2", "§2023:8.4.3.3.3 SR2", "§2002:8.4.2.3.2 SR2", "§2014:8.4.2.3.2 SR2")}).");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"reference modification of {display}");
        }
        if (spec is not { } rm) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"reference modification of {display}");
        // §2023:8.4.3.3.4 GR5b and GR5c: the literal range screen the data reference meets applies to a function result, whose
        // positions are a user-defined function's RETURNING item's (its temporary's description) or the
        // intrinsic's returned length where its definition fixes it (IntrinsicSig.Length: CURRENT-DATE's 21, UPPER-CASE's
        // argument-1 width). A length only the run time knows is the run-time range test's.
        int? positions = call switch
        {
            BoundIntrinsicCall c => OperandWidth.WholeResultWidth(c),
            BoundNumRef { Place.Item: { } resultItem } => RefModBinder.FixedPositionCount(resultItem),
            _ => null,
        };
        if (!ctx.Refs.RefMods.ScreenRefModLiterals(modifier, positions, rm, modifier.Start.Line, display))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"reference modification of {display}");
        return call switch
        {
            BoundIntrinsicCall c => c with { RefMod = rm },
            // THE ONE view builder a data reference takes (RefModBinder.RefModView): a group RETURNING item is sliced
            // through its character, national or bit image exactly as `GRP (1:3)` is.
            BoundNumRef r when ctx.Refs.RefMods.RefModView(r.Place.Item, r.Place, rm) is { } view => new BoundNumRef(view),
            _ => BoundFailure.Refused<BoundExprError>(ctx.Edition, $"reference modification of {display}"),
        };
    }

    /// <summary>FUNCTION call as a MOVE sending operand (the <c>BindMove</c> hook) — and the operand shape every
    /// general-operand channel shares: the bound expression wrapped as a <see cref="BoundComputedOperand"/> (a
    /// LENGTH fold surfaces as its literal; an error stays a loud named operand).</summary>
    public BoundOperand IntrinsicOperand(Core.FunctionCallContext fc) => ScreenIdentifierPlacement(fc, BindIntrinsic(fc));

    /// <summary>⛔ A NUMERIC OR INTEGER FUNCTION-IDENTIFIER WRITTEN WHERE AN IDENTIFIER STANDS IS AN EDITION INTRODUCTION.
    /// "A function-identifier which references an integer or numeric function may be used only in an arithmetic expression"
    /// (§1985:IV.4.3.8.3.3 SR4, the 1989 Amendment 1 text restated by §1989:A.2.3 GR2 and GR3), so at COBOL-85 `MOVE FUNCTION SQRT (4) TO N`,
    /// `DISPLAY FUNCTION LENGTH (W)`, `PERFORM FUNCTION INTEGER (2.5) TIMES` and an `ADD FUNCTION LENGTH (W) TO Y` operand are no
    /// COBOL-85 source: each position prints an identifier, and the function is no arithmetic expression there. ISO/IEC 1989:2002
    /// Annex F.2 item 60 removed the restriction ("Numeric and integer functions may now be used anywhere a numeric sender is
    /// allowed"; §2002:F.2), so the edge is the construct row <c>numeric-function-identifier-operand-2002</c>, asked of the
    /// ONE function-identifier-as-identifier door (<see cref="IntrinsicOperand"/>) and of the arithmetic verbs' operand wrapper
    /// (<c>ArithmeticExpressionBinder.BindArithmeticStatementOperand</c>), never of a function inside an arithmetic expression (COMPUTE, a
    /// relation operand, a subscript), which is the one place SR4 admits it. An ALPHANUMERIC function is the identifier SR3
    /// admits wherever an identifier is, and stays legal. Returns the operand the function is, so the door reads once.</summary>
    internal BoundOperand ScreenIdentifierPlacement(Core.FunctionCallContext fc, BoundExpr bound)
    {
        var operand = OperandOf(bound, functionValue: true);
        if (!ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.NumericFunctionIdentifierOperand2002)
            && OperandClass.OperandCategory(operand) is PicCategory.Numeric)
        {
            using var _ = ctx.Edition.At(fc);
            ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.NumericFunctionIdentifierOperand2002,
                $"{WrittenSource.Of(fc)} as an identifier operand");
        }
        return operand;
    }

    /// <summary>The operand a bound expression is. <paramref name="functionValue"/> is true when the expression is a bound
    /// FUNCTION-IDENTIFIER (the word FUNCTION written or omitted, §2023:8.4.3.2.3 SR2) and false for an arithmetic expression:
    /// both can be the same <see cref="BoundBinary"/>, and only the first is a MOVE sender (<see cref="BoundComputedOperand.FunctionValue"/>).
    /// Required, so a new position states which it is.</summary>
    public static BoundOperand OperandOf(BoundExpr e, bool functionValue) => e switch
    {
        BoundNumLiteral l => l.AsOperand(),   // a folded function (LENGTH …) keeps saying so, and its type
        // A user-function result temp (M2-UDF-1). ⚠ Nothing here can tell it from a numeric data item whose grouping
        // parentheses the expression binder dropped: `(C)` binds to C's BoundNumRef. A position whose operand is an
        // arithmetic expression by SHAPE wraps the bound expression itself (RelationConditionBinder.CompoundOperand), never maps it through here.
        BoundNumRef r => r.AsOperand(),
        BoundExprError err => BoundFailure.Carry<BoundOperandError>(err.Feature, err.IsUnbuilt),
        _ => new BoundComputedOperand(e) { FunctionValue = functionValue },
    };

    /// <summary>The temporary data item a bound function-identifier or inline method invocation REFERENCES — the item
    /// whose class and category §2023:8.4.3.2.1 / §2023:8.4.3.4.4 GR1 give the identifier — or null for an intrinsic function
    /// (a computed value with no item of its own) and for any other expression. The ONE reading every position that
    /// asks an identifier's item asks (a SET sender, an object-reference operand).</summary>
    public static Place? TemporaryItemOf(BoundExpr e) => OperandOf(e, functionValue: true) is BoundFieldOperand f ? f.Place : null;

    /// <summary>The FUNCTION-POINTER data item the name <paramref name="written"/> resolves to in the active scope, as a Place,
    /// or null — the ONE §2023:8.4.3.2.3 SR4 test ("Function-pointer-name-1 shall be defined as a function-pointer data
    /// item") both function-identifier forms ask (with and without the word FUNCTION). A name that
    /// resolves to anything else, or to more than one function-pointer, is not function-pointer-name-1 and takes
    /// the ordinary paths: after the word FUNCTION, <see cref="NotAFunctionPointer"/> says why the data item is none. <paramref name="report"/> is true where the
    /// answer IS the reference's identification (the item is then used): that reference asks the procedure division's
    /// LINKAGE screen (§1985:X.5.1 GR4, §2023:13.7.3 SR4; <c>NameResolution.ScreenLinkageFunctionPointer</c>), which refuses a
    /// function-pointer of a record the header does not admit (`FUNCTION L-FP (1)`).</summary>
    private Place? FunctionPointerNamed(IToken written, bool report)
    {
        if (ctx.Refs.Names.FunctionPointerNamed(written, report) is not { } only) return null;
        if (report) ctx.Refs.Names.ScreenLinkageFunctionPointer(written, only);
        return ctx.Refs.Places.ResolveItem(only);
    }

    /// <summary>Why the data item <paramref name="written"/> names after the word FUNCTION is not function-pointer-name-1
    /// (ISO §2023:8.4.3.2.3 SR4), or null when the word names no data item, or at an edition with no function-pointer.</summary>
    private string? NotAFunctionPointer(IToken written)
    {
        if (!ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.UsageFunctionPointer2014)) return null;
        var items = ctx.Symbols.IdentifyDataName(new WrittenQualifiedName(written, []), report: false);
        if (items.Count == 0) return null;
        string rule = ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.4.2.2.2 SR4", "§2023:8.4.3.2.3 SR4");
        return items.Single is { Pic.Category: PicCategory.FunctionPointer }
            ? $"'{WrittenSource.Of(written)}' is a function-pointer data item in a table, and the name in a function-identifier takes no "
              + $"subscript ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.4.2.2.1", "§2023:8.4.3.2.2")})"
            : $"'{WrittenSource.Of(written)}' is a data item that is not a function-pointer, and a data-name in a function-identifier shall name a "
              + $"function-pointer data item ({rule})";
    }

    /// <summary>Is <paramref name="reference"/> a function-identifier written without the word FUNCTION (ISO §2023:8.4.3.2.3 SR2)? The
    /// classification of <see cref="KeywordOmittedFunction"/> alone (<see cref="KeywordOmittedFunctionName"/>): nothing is bound and nothing is
    /// reported, for a position that refuses the format before it reads the operand (a receiving operand, SR1).</summary>
    internal bool IsKeywordOmittedFunction(WrittenReference reference) => KeywordOmittedFunctionName(reference) is not null;

    /// <summary>⛔ THE ONE DIAGNOSTIC-FREE ANSWER TO "WHICH USER FUNCTION DOES THIS FUNCTION-IDENTIFIER ACTIVATE": the signature of
    /// the REPOSITORY-declared user function or the containing function itself (function-prototype-name-1) and of a
    /// FUNCTION-POINTER (function-pointer-name-1, through the prototype its USAGE TO phrase names) — or null for an intrinsic
    /// function (its description is the catalog's, <see cref="IntrinsicCatalog"/>) and a name that is neither. Its
    /// <see cref="UserFunctionSignature.Returning"/> is the item whose "description, class, and category" the identifier's
    /// temporary takes (§2023:8.4.3.2.4 GR1), null for a function whose definition has none; its formals are the parameters the
    /// arguments conform to (§2023:14.8.2). Nothing is bound and nothing is reported, so a resolver PROBE may ask it, so may a routing predicate (<see cref="ConditionBinder"/>'s boolean-operand test) and the statement funnel
    /// (<c>GatedMessageTagScreen.NamesGatedMessageTag</c>); the activation (<see cref="UdfBinder"/>) reads the same
    /// signature when it binds.</summary>
    internal UserFunctionSignature? SignatureOf(Core.FunctionCallContext fc) =>
        fc.functionName() is { } written ? SignatureOf(written.Start) : null;

    /// <summary><see cref="SignatureOf(Core.FunctionCallContext)"/> for the function name <paramref name="written"/> holds (a
    /// keyword-omitted reference's head word, too), in <see cref="BindFunctionResult"/>'s dispatch order: the user function
    /// first (§2023:12.3.8.4 GR12), the function-pointer second. Both are the symbol table's, asked as probes.</summary>
    internal UserFunctionSignature? SignatureOf(IToken written)
    {
        if (FunctionPrototypeWritten(written, report: false) is { } function) return function.Signature;
        return ctx.Refs.Names.FunctionPointerNamed(written, report: false) is { } pointer
            ? ctx.Symbols.Prototypes.FunctionPrototypeOf(pointer)?.Signature
            : null;
    }

    /// <summary>The function name of a data reference that is a function-identifier written without the word FUNCTION (§2023:8.4.3.2.3
    /// SR2), or null: the diagnostic-free question a routing predicate or an argument reduction asks before anything is bound, over the
    /// suffix shapes and the names <see cref="KeywordOmittedFunction"/> binds. A catalogued function the REPOSITORY does not
    /// declare is not answered: that reference is the binder's to refuse.</summary>
    internal IToken? KeywordOmittedFunctionName(WrittenReference reference)
    {
        if (!ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.RepositoryFunction2002)
            || reference.Head is not { } word || !FunctionSuffixes.TryRead(reference, out var suffixes)) return null;
        var name = word.Start;
        if (suffixes.Arguments is not null && FunctionPointerNamed(name, report: false) is not null) return name;
        var functionWord = FunctionWord.OfToken(name, ctx.CobolWords);
        if (ctx.Data.Words.IsRepositoryIntrinsic(functionWord))
            return suffixes.Arguments is not null || suffixes.ResultRefMod is not null
                || (ctx.Data.Words.TryIntrinsicOfThisCompilation(functionWord, out var sig) && sig.MinArgs == 0) ? name : null;
        return FunctionPrototypeWritten(name, report: false) is not null && !ctx.Symbols.DeclaresDataName(word.GetText(), ctx.ActiveScope) ? name : null;
    }

    /// <summary>The function-prototype-name <paramref name="written"/> names in this element (ISO §2023:8.4.6.6), through the ONE
    /// lookup (<see cref="SymbolTable.Identify{T}(WrittenWord, NameClassOf{T}, bool, NameReach)"/>, keyed by the word the
    /// &gt;&gt;COBOL-WORDS directive made of the token), or null. <paramref name="report"/> is false for a probe that only
    /// classifies the word and true for the reference itself (docs/rearchitecture/DESIGN-listing.md section 6.7.1).</summary>
    private FunctionPrototypeReference? FunctionPrototypeWritten(IToken written, bool report) =>
        ctx.Symbols.Identify(WrittenWord.Of(written), NameClasses.FunctionPrototype, report)?.Symbol;

    /// <summary>The §2023:8.4.3.2.3 SR2 FUNCTION-keyword-OMITTED reference form (M2-UDF-4): a data reference whose head
    /// is a REPOSITORY-declared user-function / function-prototype-name (or the containing function's own name),
    /// or — when <c>FUNCTION ALL INTRINSIC</c> / <c>FUNCTION name INTRINSIC</c> is in effect — an
    /// intrinsic-function-name, followed by a single subscript part, is a FUNCTION CALL, not a subscripted data
    /// item (SR6 :6918 — a <c>(</c> after such a name is ALWAYS its argument list). Bind-side, no grammar change
    /// (D2 — the discriminator is semantic, so a keyword-omitted <c>functionCall</c> grammar alternative would be
    /// an irreducible ambiguity with subscripted <c>dataReference</c>). Data-item-safe: a name that ALSO resolves
    /// to a declared data item stays a subscript (a data item wins — zero regression). Called at the two
    /// dataReference chokepoints (<see cref="RefExpr"/> / <see cref="FieldOperand"/>). Null = not one.</summary>
    public BoundExpr? KeywordOmittedFunction(WrittenReference reference)
    {
        // Keyword omission via the REPOSITORY FUNCTION specifier is a COBOL-2002 introduction (§2023:12.3.8) — below
        // 2002 the routing is inert, so the 85/NIST surface is byte-invariant (a lone name(args) stays a data
        // reference exactly as before). The FUNCTION-keyword form is unaffected at every edition. ⛔ The edition is
        // the construct catalogue row of the declaration that licenses the omission: the entry's own gate
        // (EnvironmentConstructGate.CheckRepositoryEntry) and this route read ONE fact, not two copies of 2002.
        if (!ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.RepositoryFunction2002)) return null;
        if (reference.Head is not { } cw) return null;                    // special registers (LINAGE/LINE/PAGE-COUNTER) are never functions
        // ⛔ ZERO SUFFIXES IS A LEGAL FORM, and requiring exactly one made every ZERO-ARGUMENT intrinsic
        // unreachable in the keyword-omitted form. §2023:15.21.2's general format is
        // `FUNCTION CURRENT-DATE` with no parentheses at all, so with the keyword omitted it is a BARE NAME —
        // zero suffixes, not one. `REPOSITORY. FUNCTION ALL INTRINSIC.` + `MOVE CURRENT-DATE TO X` therefore
        // fell through to a data reference, resolved to nothing, COMPILED CLEAN and threw
        // NotImplementedCobolFeatureException at RUN TIME. PI, E, WHEN-COMPILED and the rest of the family
        // failed identically; the standard writes the form itself at §2023:D.14.3.6.
        // Admitted ONLY when the catalog says the function can take zero arguments, so a bare word can never be
        // re-routed away from a data reference on the strength of merely sharing a name with some function.
        // ── The suffix shapes a keyword-omitted function reference can wear ──────────────────────────────────
        // With FUNCTION omitted the reference parses as a dataReference, so its parenthesised groups arrive as
        // dataReferenceSuffixes and the ARGUMENT list is indistinguishable from a subscript until this point.
        // Reference modification of the RESULT (§2023:8.4.3.3.3 SR2) adds two more shapes, and the
        // standard writes one of them itself at §2023:D.14.3.6: `FUNCTION LOCALE-DATE (CURRENT-DATE (1:8))`.
        //   ()                       zero suffixes  — a bare zero-argument reference
        //   (args)                   subscriptPart — the argument list
        //   (start:len)              refModPart — a ref-mod on a ZERO-ARGUMENT result
        //   (args) (start:len)       the argument list, then a ref-mod
        // The parser tells the middle two apart by the colon (both open with the REF_LPAREN the lexer
        // gives every '(' after a name). Both ref-mods are read by the ONE RefModBinder.ReadRefMod.
        // Anything else — two argument lists, a qualification, a second ref-mod (§2023:8.4.3.3.3 SR3) — is not a function
        // reference and stays a data reference, which reports through the ordinary unresolved-name path rather than being turned
        // into a function-arity error here.
        if (!FunctionSuffixes.TryRead(reference, out var suffixes)) return null;
        var sp = suffixes.Arguments;
        var capturedRefMod = sp is null ? suffixes.ResultRefMod : null;   // `name (start:len)` — a zero-argument result
        var tailRefMod = sp is null ? null : suffixes.ResultRefMod;       // `name (args) (start:len)`
        string name = cw.GetText();
        var functionWord = FunctionWord.OfToken(cw.Start, ctx.CobolWords);   // the directive's answer, resolved once
        // §2023:8.4.3.2.3 SR2 — "if function-prototype-name-1 or function-pointer-name-1 is specified, the word FUNCTION
        // may be omitted" — and SR5 — "If function-pointer-name-1 is specified, the parentheses shall be
        // specified". So `FP (args)` over a FUNCTION-POINTER item is a function-identifier, and a
        // bare `FP` (no parentheses) stays the data reference to the pointer itself, which is what SET and a
        // pointer comparison read. A function-pointer is not a table, so the '(' can be no subscript here: the
        // routing takes nothing from the data path. An argument list followed by a reference-modifier of the
        // RESULT is the same two-suffix shape the prototype form wears.
        if (sp is not null && FunctionPointerNamed(cw.Start, report: true) is { } fp)
        {
            var viaPointer = ArgumentsOf(sp) is { } fpArgs
                ? host.Udf.UdfBindPointerCall(fp, fpArgs)
                : BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name} arguments");
            return Activated(tailRefMod is null ? viaPointer : ResultRefMod(viaPointer, tailRefMod, name));
        }
        // The word as an intrinsic-function-name OF THIS COMPILATION (>>COBOL-WORDS and the edition window —
        // UserWordDeclarations.TryIntrinsicOfThisCompilation), and the REPOSITORY half through UserWordDeclarations.IsRepositoryIntrinsic,
        // the one membership the declaration screen asks too.
        bool catalogued = ctx.Data.Words.TryIntrinsicOfThisCompilation(functionWord, out var sig);
        bool repositoryIntrinsic = ctx.Data.Words.IsRepositoryIntrinsic(functionWord);
        bool declaredFn = FunctionPrototypeWritten(cw.Start, report: false) is not null || repositoryIntrinsic;
        if (!declaredFn && !catalogued) return null;
        // A catalogued name the REPOSITORY does NOT identify may be a user-defined word (§2023:8.3.2.1 SR5 — a
        // table named MOD or SQRT is legal): the declared item wins, never a mis-routed subscript. A name the
        // REPOSITORY DOES identify cannot be a user-defined word in this unit (rule 5's second exception — screened
        // at every declaration, UserWordDeclarations.DeclareUserWord), so the reference IS the function
        // (§2023:8.4.3.2.3 SR2; a shadowing table would otherwise answer where §2023:15.43.4 requires +999). A user-function-prototype name keeps the
        // data-item precedence (its declaration is not screened by rule 5).
        // A class-name or interface-name this source element may reference (§2023:8.4.6.4) — or a parameter-name of the
        // parameterized definition bound as itself, which stands where they do (§2023:11.3.4 GR6) — is a user-defined word
        // too (§2023:8.3.2.1 SR5), so `INVOKE E "NEW"` with `CLASS E` in the REPOSITORY names the class, never the intrinsic
        // E (COBOL1543 is not drawn for a class or a formal spelled like a zero-argument intrinsic).
        // So are an index-name, a constant-name, a symbolic-character and a report's VARYING counter: the forms ClassifyBareReference asks for next.
        if (!repositoryIntrinsic && (ctx.Symbols.DeclaresDataName(name, ctx.ActiveScope)
            || host.Operand.NamesAnotherForm(reference)
            || host.OoClasses?.Names.Lookup(reference.Node, cw, Compiler.Oo.OoNameWant.Either)
                is { Ok: true } or { IsFormal: true }))
            return null;
        if (!declaredFn)
        {
            // The OTHER arm of the §2023:8.4.3.2.3 SR2 discrimination: the name is a catalogued
            // intrinsic, no data item shadows it, and the REPOSITORY does not declare it — so the reference
            // is not a legal function-identifier (SR2: without the declaration "the word FUNCTION" is
            // required) and nothing else resolves it. The RESERVED names (SIGN/SUM/RANDOM,
            // the grammar alternative in BindIntrinsic) draw COBOL1543 there; every other catalogued name draws it here, so none
            // falls through to generic unresolved-reference staging and dies at RUN time. A bare name (no argument
            // list) reads as a function only when the function admits zero arguments — mirroring the declared
            // arm below — so a mere name-collision with, say, SQRT still reports as the ordinary unresolved
            // name it is.
            if (sp is null && sig.MinArgs != 0) return null;
            RefuseMissingFunctionKeyword(name);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name}");
        }
        if (sp is null)
        {
            // `NAME (start:length)` on a DECLARED name whose definition permits arguments is §2023:8.4.3.2.3 SR6's
            // case in the keyword-omitted form: the REPOSITORY declared the name
            // a function and no data item shadows it, so nothing else can resolve it — and the '(' after it is
            // ALWAYS its argument list, of which `1:4` is not a member (SR8). It does not fall through the
            // MinArgs guard below to the data path (which would say "'UPPER-CASE(1:4)' is not defined" while the
            // reserved-word RANDOM draws the SR6 message through the grammar's own arm — one rule, two verdicts).
            // Decided from the DEFINITION and before any bind, exactly as the FUNCTION-keyword form does.
            if (capturedRefMod is not null && DefinitionPermitsArguments(functionWord, cw.Start)) return Sr6ArgumentListError(name);
            // A REPOSITORY-DECLARED USER function referenced bare is §2023:8.4.3.2.3 SR2's own case too
            // (the bare-name form asks the UDF arm as well as the intrinsic arm, so `MOVE WITHOUTPAR TO X` over a declared zero-argument
            // function is not left to the data path to die as "undefined"). Route it to the UDF bind, whose
            // prototype machinery owns the zero-vs-N arity verdict — a bare reference to a declared
            // 2-argument function is an ARITY error about a function, never an undefined name: the user
            // DECLARED it a function, so there is no coincidental-collision reading to protect.
            if (FunctionPrototypeWritten(cw.Start, report: true) is { } declared)
            {
                var udfBare = host.Udf.UdfBindCall(declared, []);
                return Activated(capturedRefMod is null
                    ? udfBare
                    : ResultRefMod(udfBare, capturedRefMod, name));
            }
            // A bare CATALOGUED name only becomes a function reference when the function genuinely admits
            // ZERO arguments (MinArgs 0 — CURRENT-DATE, PI, E, WHEN-COMPILED, and RANDOM's no-argument form,
            // whose §2023:15.75.2 format brackets the whole parenthesised part). Anything else stays a data
            // reference: for a name that merely COLLIDES with the catalog, the ordinary unresolved-name path
            // is the honest verdict, not an arity error about a function never intended.
            if (!catalogued || sig.MinArgs != 0) return null;
            var bare = BindIntrinsicCore(reference.Whole, functionWord, cw.Start, []);
            // `CURRENT-DATE (1:8)` — the parenthesis carries a colon, so it is a reference modification of the
            // RESULT, not an argument list: SR6 was answered above (a zero-argument
            // definition permits none), so the group is applied to the result exactly as the FUNCTION-keyword
            // form applies it, and the two reference forms cannot drift apart.
            return Activated(capturedRefMod is null
                ? bare
                : ResultRefMod(bare, capturedRefMod, name));
        }
        // A numeric or integer intrinsic that is an operation of its own binds under its own arithmetic, as BindIntrinsic's does.
        bool? native = ctx.OperationArithmetic(reference.Node);
        using var arithmetic = native is { } ofItsOwn ? ctx.InOperationArithmetic(ofItsOwn) : (Scoped<bool>.RestoreScope?)null;
        var call = ArgumentsOf(sp) is { } args
            ? BindIntrinsicCore(reference.Whole, functionWord, cw.Start, args) is var bound && native is not null
                ? bound with { NativeArithmeticOperation = native } : bound
            : BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name} arguments");
        return Activated(tailRefMod is null
            ? call
            : ResultRefMod(call, tailRefMod, name));

        // Every non-null return of this method IS a function activation (§2023:8.4.3.2.3 SR2); record the decision where it
        // is made so the migration-flag pass (§2023:7.3.14.4 GR4b) need not re-derive it from syntax.
        BoundExpr Activated(BoundExpr result)
        {
            if (reference.Whole is not { } whole) return result;
            ctx.Data.State.ActivationSites.Add(whole);
            if (result is BoundNumRef { Place.Item: { } returned }) ctx.Data.State.ResolvedOperands.RecordResult(whole, returned);
            return result;
        }
    }

    /// <summary>The D2 keyword-omitted form's ARGUMENTS (§2023:8.4.3.2.3 SR2): the reference's parenthesized list, which
    /// the grammar parses item by item. Every item but ALL is a <c>functionArgument</c> — the rule the
    /// FUNCTION-keyword form's <c>functionArgList</c> uses — so both reference forms bind the same parse through the
    /// same pipeline (<see cref="WrittenListReader.ArgumentItems"/>). ALL alone is a subscript (§2023:8.4.2.3.3 SR6), never an argument
    /// (SR8): null after a COBOL1543 diagnostic.</summary>
    private IReadOnlyList<Core.FunctionArgumentContext>? ArgumentsOf(Core.SubscriptPartContext sp)
    {
        using var _ = ctx.Edition.At(sp);
        if (!ReadArguments(sp.subscriptList)) return null;
        if (sp.subscriptList() is not { } list) return [];
        var args = new List<Core.FunctionArgumentContext>();
        foreach (var item in WrittenListReader.ArgumentItems(list))
        {
            if (item is { } a) { args.Add(a); continue; }
            ctx.Edition.Error(DiagnosticCatalog.FunctionKeywordOrArgumentListForm, $"malformed function-argument list '{WrittenSource.Of(sp)}' — an "
                + "argument is an identifier, a literal, a boolean expression, or an arithmetic expression, and ALL is "
                + $"none of them ({ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.3 SR1", "§2023:8.4.3.2.3 SR8", "§2002:8.4.2.2.2 SR6", "§2014:8.4.2.2.2 SR8")})");
            return null;
        }
        return args;
    }

    /// <summary>⛔ THE ARGUMENT LIST AS THE DECLARATIONS READ IT, for both function-identifier forms, before any argument binds
    /// (<see cref="WrittenListReader.ReadByDeclarations"/>, the reader the subscript list uses): <c>FUNCTION MIN (A (- B))</c> with A no
    /// table has two arguments. A paren that begins no expression, one that holds none, several or a literal, is no argument
    /// (§2023:8.4.3.2.3 SR8): false after the diagnostic.</summary>
    private bool ReadArguments(Func<ParserRuleContext?> list)
    {
        if (ctx.Refs.Subscripts.ReadList(list) is not { } paren) return true;
        using var _ = ctx.Edition.At(paren);
        ctx.Edition.Error(DiagnosticCatalog.FunctionKeywordOrArgumentListForm,
            $"'{WrittenSource.Of(paren)}' follows '{WrittenBefore(paren)}', "
            + $"on which no subscript may be written ({ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.2.3 SR1", "§2023:8.4.2.3.3 SR2", "§2002:8.4.1.2.2 SR2", "§2014:8.4.1.2.2 SR2")}), so it begins the next argument — and an "
            + $"argument written in parentheses is an arithmetic {ctx.Edition.Edition.Choose("expression", "or a boolean expression")}, which this is not ({ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.3 SR1", "§2023:8.4.3.2.3 SR8", "§2002:8.4.2.2.2 SR6", "§2014:8.4.2.2.2 SR8")})");
        return false;
    }

    /// <summary>The name <paramref name="paren"/> follows, its qualifiers included, as written.</summary>
    private static string WrittenBefore(Core.SubscriptPartContext paren)
    {
        RuleContext reference = paren.Parent;
        while (reference is not Core.DataReferenceContext) reference = reference.Parent;
        return paren.Start.InputStream.GetText(new Antlr4.Runtime.Misc.Interval(((ParserRuleContext)reference).Start.StartIndex, paren.Start.StartIndex - 1)).Trim();
    }

    /// <summary>Bind one FUNCTION reference from its name + argument parse trees (shared by the FUNCTION-keyword
    /// entry, the keyword-omitted re-parse, and — through <c>BindExpr</c>'s <c>BindPrimary</c> — every nested
    /// FUNCTION recursion).</summary>
    private BoundExpr BindIntrinsicCore(ParserRuleContext? reference, FunctionWord word, IToken written,
        IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        // ⛔ THE ONE POINT EVERY BOUND FUNCTION RESULT PASSES (the FUNCTION-keyword entry, the reserved-name and the
        // keyword-omitted forms all call this): a result the binder FOLDED to a literal says so, because the written operand is a function-identifier and the syntax rules judge what was written.
        // ⛔ AND THE ONE POINT WHERE §2023:8.4.3.2.4 GR2's LEFT-TO-RIGHT ARGUMENT ORDER IS SETTLED: the window
        // records every argument operand bound while the call binds, and Settle freezes each one that a later
        // argument's function activation would otherwise overtake (OperandOrder).
        using var window = host.OperandOrder.Open();
        // ⛔ AND THE ONE POINT WHERE A LOCALE-DEPENDENT FUNCTION'S LOCALE IS IDENTIFIED (§2023:14.6.4 step 1), before its arguments (HoldLocale).
        int beforeArguments = ctx.Data.Procedure.PendingPreOps.Mark();
        var result = window.Settle(HoldLocale(BindFunctionResult(word, written, argCtxs), beforeArguments));
        // ⛔ AND THE ONE POINT WHERE AN INTRINSIC FUNCTION'S ARGUMENTS ARE KNOWN TO BE EVALUATED BEFORE IT IS (§2023:8.4.3.2.4 GR6a). A user-defined function's or a
        // function-pointer's own activation is registered by now and is no argument of itself, so its binder marks its arguments (UdfBinder.UdfActivate).
        if (IntrinsicNamedBy(word, written) is not null) host.Window.MarkArgumentSteps(beforeArguments);
        // A folded result's CHARACTER image is the literal form of the value, spelled with the unit's decimal separator
        // (§2023:12.3.7.4 GR14a): HIGHEST-ALGEBRAIC of a PIC 9V99 item displays 9,99 under DECIMAL-POINT IS COMMA.
        if (result is BoundNumLiteral folded)
            result = folded with { FunctionValue = true, DecimalSeparator = ctx.Data.State.Configuration.DecimalSeparator };
        // What the reference names and the value it has, for the reader that asks a parse node after binding (the migration flags).
        if (reference is not null && IntrinsicNamedBy(word, written) is { } intrinsic)
            ctx.Data.State.ResolvedOperands.RecordIntrinsic(reference, new(intrinsic, OperandOf(result, functionValue: true)));
        arguments.RecordKeywordArguments(argCtxs);
        return result;
    }

    /// <summary>The intrinsic function <paramref name="written"/> names, in <see cref="BindFunctionResult"/>'s dispatch order: a user-defined
    /// function and a function-pointer precede the catalog (§2023:12.3.8.4 GR12). Null for those and for a word that names no intrinsic.</summary>
    private IntrinsicSig? IntrinsicNamedBy(FunctionWord word, IToken written) =>
        word.Canonical is { } name && IntrinsicCatalog.TryGet(name, out var sig)
        && FunctionPrototypeWritten(written, report: false) is null && ctx.Refs.Names.FunctionPointerNamed(written, report: false) is null
            ? sig : null;

    /// <summary>⛔ THE INTRINSIC FUNCTION A WRITTEN REFERENCE NAMES, asked before it binds and without a diagnostic: the word FUNCTION
    /// written, a reserved name without it, or a data reference <see cref="KeywordOmittedFunction"/> reads as a function-identifier
    /// (§2023:8.4.3.2.3 SR2: the REPOSITORY declares the name, so it is no user-defined word of this unit). Null for every other node.</summary>
    internal IntrinsicSig? IntrinsicReferencedBy(ParserRuleContext reference)
    {
        switch (reference)
        {
            case Core.FunctionCallContext call when (call.functionName()?.Start ?? call.reservedIntrinsicArgFn()?.Start ?? call.RANDOM()?.Symbol) is { } name:
                return IntrinsicNamedBy(FunctionWord.OfToken(name, ctx.CobolWords), name);
            case Core.DataReferenceContext dref when dref.cobolWord() is { } word
                    && ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.RepositoryFunction2002)
                    && FunctionSuffixes.TryRead(dref, out var suffixes):
                var function = FunctionWord.OfToken(word.Start, ctx.CobolWords);
                return ctx.Data.Words.IsRepositoryIntrinsic(function) && IntrinsicNamedBy(function, word.Start) is { } sig
                    && (suffixes.Arguments is not null
                        || sig.MinArgs == 0 && (suffixes.ResultRefMod is null || !sig.PermitsArgumentsAt(ctx.Edition.Edition)))
                    ? sig : null;
            default:
                return null;
        }
    }

    private BoundExpr BindFunctionResult(FunctionWord word, IToken written, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        // >>COBOL-WORDS (ISO §2023:7.3.10.4 GR2/GR3/GR4) is applied ONCE, when the FunctionWord is made (resolving the name again here would read the canonical literal-4 of a SUBSTITUTE as removed): an
        // intrinsic-function-name synonym (EQUATE literal-2 / SUBSTITUTE literal-5 whose canonical is an intrinsic)
        // is its canonical name; an intrinsic that was UNDEFINE'd (literal-3) or SUBSTITUTE'd away (literal-4) is not
        // a function. A removed word keeps its WRITTEN name for the user-function dispatch below, so a
        // REPOSITORY-declared function may still carry it.
        string name = word.Name;
        bool cobolWordsRemoved = word.RemovedByDirective;

        // §2023:12.3.8.4 GR12 (:14885): within the environment division's scope, a REPOSITORY-declared
        // function-prototype-name refers to the USER-DEFINED function "and not to an intrinsic function of
        // the same name" (the spec's own factorial-override example, :43651) — so the user-function
        // dispatch PRECEDES the catalog. §2023:8.4.6.6 adds the CONTAINING function definition's own name with
        // no repository declaration (self-recursion; a present self-entry is ignored, §2023:12.3.8.4 GR11).
        if (FunctionPrototypeWritten(written, report: true) is { } function)
            return host.Udf.UdfBindCall(function, argCtxs);

        // §2023:8.4.3.2.2 — the function-identifier's THIRD name form, function-pointer-name-1 (SR4: "shall be defined
        // as a function-pointer data item"). Without this arm `FUNCTION FP (3)` would reach the catalog and
        // be refused as "not an intrinsic function" while SET Format 8 fills FP.
        if (FunctionPointerNamed(written, report: true) is { } fpItem)
            return host.Udf.UdfBindPointerCall(fpItem, argCtxs);

        if (cobolWordsRemoved || !IntrinsicCatalog.TryGet(name, out var sig))
        {
            using var refused = ctx.Edition.At(written);   // the name is what no function has
            // The two causes are told apart: a name the user's own >>COBOL-WORDS directive withdrew
            // IS an intrinsic function of ISO/IEC 1989 (§15) — only this compilation group does not have it — so the
            // refusal names the directive and where it is written; any other name is no intrinsic function at all.
            string upper = name.ToUpperInvariant();
            // The REPOSITORY paragraph and the user-defined function are COBOL-2002 (§2023:12.3.8.4 GR12); 1985 has neither, so
            // at COBOL-85 the hint would send the reader to a construct the edition lacks (kb/Work PB4950).
            string hint = $"; the compilation group defines FUNCTION-ID {upper} — declare FUNCTION {upper} in this unit's "
                + "REPOSITORY paragraph to reference it as a user-defined function ("
                + ctx.Edition.Edition.CiteRuleFrom2002("§2002:12.2.7.3 GR12", "§2023:12.3.8.4 GR12", y2014: "§2014:12.3.7.3 GR12") + ")";
            string declareHint = ctx.Symbols.Prototypes.GroupDefinesFunction(name) ? ctx.Edition.Edition.Choose("", hint) : "";
            // ⛔ The directive's SR3 lets it name a RESERVED word that never named a function (UNDEFINE "ACCEPT"); it
            // withdrew nothing the FUNCTION keyword could reach, so COBOL1501 is the true answer there. The cause is
            // told only for a word the catalog holds.
            if (cobolWordsRemoved && IntrinsicCatalog.TryGet(word.Written, out _)
                && ctx.CobolWords.RemovedBy(word.Written) is { } removedBy)
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicRemovedByCobolWords,
                    $"FUNCTION {upper} is not available in this compilation group: " + IntrinsicAvailability.RemovalClause(removedBy, ctx.Edition)
                    + declareHint);
            else if (NotAFunctionPointer(written) is { } notPointer)
                ctx.Edition.Error(DiagnosticCatalog.FunctionPointerNameRequired, $"FUNCTION {upper}: {notPointer}");
            else
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionUnknown, $"FUNCTION {upper} is not an intrinsic function of ISO/IEC 1989 "
                    + $"({ctx.Edition.Edition.Cite("§1989:A.2.4 summary of functions", "§2023:15.6 summary of functions", "§2002:15.5 summary of functions", "§2014:15.6 summary of functions")})"
                    + ctx.Edition.Edition.Choose("", ", nor a function named in the REPOSITORY paragraph") + declareHint);
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name}");
        }

        // D8 edition window: a function is rejected, BY NAME AND EDITION, outside [IntroducedIn, RemovedIn).
        // The 42-function 1989 Intrinsic Function Module rows carry IntroducedIn 85 — the amendment is part of
        // the CCVS-85 corpus, so --std 85 accepts them.
        // COBOL1502 states a FACT about the standard — "was introduced by ISO/IEC 1989:{year}" — and the year is
        // each edition's own new-function list: §2002:F.2 item 78, §2014:E.2 item 13 and §2023:E.2 item 13
        // (tests/version-matrix/intrinsic-introductions.json, held by IntrinsicIntroductionDriftTests).
        // ⚙ STANDARD-COMPARE binds Runtime, so its 2002 window is enforced (`standard-compare-2002` in the construct catalogue asserts the
        // 1502 at 85). The year is quoted from the edition texts: §2002:15.69 and §2002:F.2 item 78
        // introduce the function and §2002:12.2.6.1 the ORDER TABLE clause it depends on, while the 1985 function table
        // (§1989:A.2.4) has no STANDARD-COMPARE; VERSION_CHANGE_REFERENCE row 7.19 carries the quotations.
        // ⚙ The four LOCALE functions bind Runtime, so no catalog row is
        // Unsupported — the window below is enforced for every function.
        // ⛔ THE VERDICT AND ITS SEVERITY ARE THE WINDOW'S (EditionWindow.VerdictAt): a removed function is an
        // error strict and a warning under --permissive, as every removed construct is; this arm owns only its codes and words.
        IntrinsicAvailability.ReportOutsideWindow(sig, ctx.Edition, $"FUNCTION {sig.Name}");

        return Calls.Bind(sig, argCtxs);
    }

    /// <summary>⛔ LOCALE IDENTIFICATION PRECEDES FUNCTION EVALUATION (§2002:14.5.4; §2014:14.6.4; §2023:14.6.4), for every function whose value
    /// depends on the current locale (<see cref="BoundIntrinsicCall.CurrentLocaleCategory"/>, the one list of them): item identification of a
    /// function-identifier identifies that locale before it evaluates the function, arguments and all. An argument that activates a function
    /// (its activation registered after <paramref name="beforeArguments"/>) can switch the locale (§2023:14.6.6 GR3, GR9), so the locale is saved,
    /// ahead of those activations, into a data-pointer temporary the call reads; with no activation among the arguments the locale current at the
    /// call is the identified one and nothing is held.</summary>
    private BoundExpr HoldLocale(BoundExpr result, int beforeArguments)
    {
        var pending = ctx.Data.Procedure.PendingPreOps;
        if (result is not BoundIntrinsicCall { CurrentLocaleCategory: not null } call || !pending.AnyAfter(beforeArguments)) return result;
        var model = new DataItem { Level = 1, CobolName = "__LOCHELD", ClrName = "__locheld", Pic = PicInfo.PointerItem() };
        var temp = ctx.Data.Temps.Create(model, "__LOCHELD-", "__locheld", call.Sig.Name);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } held)
            throw new InvalidOperationException($"FUNCTION {call.Sig.Name}: the data-pointer temporary that holds its locale has no place");
        pending.InsertAt(beforeArguments, new BoundSaveLocale(held, UserDefault: false));
        return call with { HeldLocale = held };
    }
}
