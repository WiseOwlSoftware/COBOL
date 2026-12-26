// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Collation;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>
/// Intrinsic-function binding (ISO §15; INTRINSICS_DESIGN spine 1). P7 Step 12: FUNCTION arguments
/// are REAL parse trees — <c>functionCall : FUNCTION functionName (FNARG_LPAREN functionArgList? FNARG_RPAREN)?</c>
/// (the argument-list parens carry their own token type — ISO §2023:8.4.3.2.3 SR6), each
/// <c>functionArgument</c> one of the §2023:8.4.3.2.3 SR8 shapes (phrase word / OMITTED / non-numeric literal /
/// arithmetic expression) — and every arithmetic argument binds through the ONE
/// <see cref="ArithmeticExpressionBinder.BindExpr"/> (nested <c>FUNCTION</c> calls recurse naturally through
/// <c>BindPrimary</c>). The keyword-omitted form <c>name(args)</c> (§2023:8.4.3.2.3 SR2) arrives as a
/// <c>dataReference</c> whose <c>subscriptPart</c> carries the arguments (D2 — a grammar alternative is an
/// irreducible ambiguity); every item of that list is a <c>functionArgument</c>, the SAME rule the FUNCTION-keyword
/// form's <c>functionArgList</c> uses, so both reference forms bind one parse through one argument pipeline. <c>table(ALL)</c> arguments expand
/// at bind time to one operand per occurrence (§2023:15.3), detected from the argument's sole data reference whose
/// subscript list holds an ALL item. ALL semantics — D8 edition gating,
/// §2023:15.3 arity, MAX/MIN category resolution, the §2023:15.68.3 AR3 default-currency injection, the D7 LENGTH fold —
/// happen HERE; backends only render the resulting <see cref="BoundIntrinsicCall"/>.
/// P7 Step 10k: a real collaborator over <see cref="BinderContext"/>, landed TOGETHER with
/// <see cref="UdfBinder"/> (the bidirectional §2023:12.3.8.4 GR12 pair: the user-function dispatch here PRECEDES
/// the catalog lookup and reaches <c>host.Udf</c>; UdfBinder's argument bind reaches BACK into
/// <see cref="BindArgOperand"/>). The D8 IntroducedIn/RemovedIn windows, the &lt;2002 keyword-omitted
/// routing gate, and TRIM-arg2 moved VERBATIM (Exec Step E folds the diagnostics; the &lt;2002 routing gate
/// at the top of <see cref="KeywordOmittedFunction"/> is PARSE-ROUTING behavior and stays a binder switch by
/// design — the premise audit's finding). The WHEN-COMPILED clock is <c>Frontend.Common.CompilationInputs.CompileClock</c>.</summary>
internal sealed class IntrinsicBinder(BinderContext ctx, StatementBindContext host)
{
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

    /// <summary>Why the parenthesis after the name of a function that permits no arguments has no place, for the refusal of what
    /// <see cref="ReadListsByDefinition"/> found no list for.</summary>
    internal string ParenthesisNotOfTheFunction => "the function's definition permits no arguments, so the left parenthesis after its name does not "
        + "begin an argument list (" + ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.2", "§2023:8.4.3.2.3 SR6", "§2002:8.4.2.2.2 SR4", "§2014:8.4.2.2.2 SR6")
        + "), and no expression in parentheses can begin here";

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
            : IntrinsicResultType.OperandCategory(operand);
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
            BoundIntrinsicCall c => WholeResultWidth(c),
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
            && IntrinsicResultType.OperandCategory(operand) is PicCategory.Numeric)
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
        // (VersionConformancePass ParseArm.VisitRepositoryEntry) and this route read ONE fact, not two copies of 2002.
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


    private static string Name(DateTimeFormatKind k) => k switch
    {
        DateTimeFormatKind.Date => "DATE",
        DateTimeFormatKind.Time => "TIME",
        _ => "COMBINED date-and-time",
    };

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
        RecordKeywordArguments(argCtxs);
        return result;
    }

    /// <summary>The arguments bound as operands (<see cref="BindArgOperand"/>).</summary>
    private readonly HashSet<Core.FunctionArgumentContext> _operandArguments = new(ReferenceEqualityComparer.Instance);

    /// <summary>A bare word among the arguments that was not bound as an operand is one of the function's keywords (or the name of
    /// another class its format takes there), and no reference to a data item of the same spelling: recorded as one.</summary>
    private void RecordKeywordArguments(IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        foreach (var a in argCtxs)
            if (!_operandArguments.Contains(a) && KeywordWordContext(a)?.Parent is Core.DataReferenceContext dref)
                ctx.Data.State.ResolvedOperands.RecordNoReference(dref);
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

        // ANNUITY / PRESENT-VALUE / VARIANCE / STANDARD-DEVIATION evaluate their §2023:15.4.1 r1 equivalent
        // arithmetic expressions on the SDIDI carrier (CobolIntrinsics.Dec.cs, dispatched by
        // IntrinsicRenderer.RenderDec), so a standard-arithmetic program gets the standard-decimal values the
        // rule requires.

        // A.4.9 LOCALE MODULE — fully implemented (owner decision Q1; DESIGN-locale-facility §12):
        // the four LOCALE functions (BindLocaleFunction below), STANDARD-COMPARE, the
        // case functions' LOCALE phrase, and NUMVAL-C / TEST-NUMVAL-C's LOCALE keyword
        // (BindNumvalCFamily's r5 arm — §2023:15.94.3 AR1 imports every §2023:15.68.3 rule). Nothing in §15 binds as
        // documented non-support.
        if (BindByItsOwnFormat(sig, argCtxs) is { } own) return own is BoundIntrinsicCall phraseCall ? TypedCall(phraseCall, screened: false) : own;

        var args = BindIntrinsicArgs(sig, argCtxs);
        int before = ctx.Edition.ErrorsRecorded;   // what follows are this function's own rules about the arguments
        // Arity over the arguments as WRITTEN, with a table(ALL) argument counted as the elements it stands for
        // when its ranges are fixed (the pre-expansion count would make `FUNCTION MOD(E(ALL) B)` read "takes 2
        // argument(s); 4 given" for a 3-element table, an incidental rejection about a count the user never wrote; the
        // §2023:15.3 admissibility screen in TryBindAllArgument fires first, so an ALL only reaches here on a function
        // whose MaxArgs is unbounded). ⛔ A RANGE THAT IS A RUN-TIME VALUE HAS NO COUNT TO REFUSE: `CONCAT(V(ALL))` over an
        // OCCURS 1 TO 3 DEPENDING table stands for three arguments when three occurrences are current ("as if each table
        // element associated with that subscript position were specified"), so the function's minimum is asked at run time,
        // of the list the enumeration gives (IntrinsicArguments.RequireArguments, docs/conformance/3/D-ALL-SUBSCRIPT-ARGUMENTS.md).
        long? given = 0;
        foreach (var arg in args) given += ArgSchema.ElementsOf(arg);   // null, as any sum with a run-time number of elements is
        if (given is { } count && RowArityRefused(sig, count, ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.3 SR1", "§2023:15.3", "§2002:15.2", "§2014:15.3")))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} arity");

        // ISO §2023:15.3 ARGUMENT-CLASS screen. THE catalog-driven enforcement of every catalogued
        // function's argument rule — see IntrinsicArgumentRules for why it is needed: a class code on a catalog row that
        // nothing reads would let `FUNCTION REVERSE` over a numeric item and `FUNCTION ABS`
        // over an alphanumeric one both compile clean and produce garbage.
        // It sits HERE — after arity, before the per-function rules below — so a new catalog row is screened the day it
        // is added rather than the day someone remembers to write its arm. A phrase-bearing function returned above, and
        // its arm ends in PhraseCall, the one tail that screens it the same way.
        var refusedPositions = CheckArgumentClasses(sig, args);

        // §2023:15.38–15.41 / §2023:15.48 / §2023:15.79 / §2023:15.92 rule 1: the date/time FORMAT (argument-1) shall be a LITERAL —
        // the format is analyzed/derived at compile time (SECONDS-FROM-FORMATTED-TIME needs the fraction scale).
        // §2023:8.3.3.6.3 SR1 — "A figurative constant may be used whenever 'literal' appears in a format or when a
        // rule allows it": ALL "hh:mm:ss" IS a literal here,
        // and in a length-unspecified context it takes the literal once (§2023:8.3.3.6.4 GR3c), so it re-binds as
        // that string literal for every downstream format reader.
        // An argument-1 of another class is refused above, and an edition without the function has no rule for its format.
        var format = refusedPositions.Contains(0) || IntrinsicAvailability.Refuses(sig, ctx.Edition) ? null : DateTimeFormatArgument.Of(sig.Id);
        if (format is not null && args.Count > 0 && args[0] is BoundAllLiteral allFmt)
            args[0] = new BoundStringLiteral(allFmt.Literal) { Category = allFmt.Category, IsRefused = allFmt.IsRefused, NoValue = allFmt.NoValue }.PlacedAs(allFmt);
        if (format is not null && args.Count > 0) ScreenDateTimeFormat(sig, args, format);

        // FUNCTION LENGTH (§2023:15.50; deep-dive D7) and BYTE-LENGTH (§2023:15.14) fold at compile time in BindLengthFamily, which returns
        // before this point; the algebraic family folds below.

        // SMALLEST/HIGHEST/LOWEST-ALGEBRAIC fold at compile time from the argument item's PICTURE metadata
        // (§2023:15.83/§2023:15.43/§2023:15.58; the same Fold discipline as LENGTH).
        if (sig.Bind == IntrinsicBind.Fold
                && sig.Id is IntrinsicFunction.SmallestAlgebraic or IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.LowestAlgebraic)
            return Folded(sig, args, BindAlgebraicFold(sig, args));

        // ⛔ THE ONE RESULT-TYPE RESOLUTION (§15.x.1 result-type tables). Twenty functions have a
        // type that DEPENDS ON THEIR ARGUMENTS; the rule
        // lives on the catalog ROW (IntrinsicSig.Result) and is read HERE and nowhere else; adding a function is
        // a column, not an edit to this method. IntrinsicResultTypeDriftTests re-derives the population from
        // specs/ISO_COBOL_2023.md so a new §15.x.1 table cannot be missed.
        var category = IntrinsicSig.CategoryOf(IntrinsicResultType.Resolve(sig, args, ctx.Options.Arithmetic));
        // ⛔ AN INTEGER-ROW CALL TAKES ITS ARGUMENTS WITHOUT FRACTION DIGITS (§2023:15.2 GR5) - "no digits to the right of the decimal point",
        // e.g. ABS(I2 + 1.0) is Integer by §2023:15.3 AR6 (the expression always results in an integer), and its returned
        // value must then be 4, not 4.0.
        if (IntrinsicResultType.IntegerRowArguments(sig, args, ctx.Options.Arithmetic) is var scaleZero && !ReferenceEquals(scaleZero, args))
        {
            // The argument window keys its entries by the operand AS BOUND (§2023:8.4.3.2.4 GR2, OperandOrder): each operand the rewrite
            // replaced says so, or it is never frozen against a later argument's activation.
            for (int i = 0; i < args.Count; i++)
                if (!ReferenceEquals(args[i], scaleZero[i])) host.OperandOrder.Rebind(args[i], scaleZero[i]);
            args = [.. scaleZero];
        }

        // ⚠ SEPARATE CONCERN, DELIBERATELY NOT MERGED ABOVE: which runtime BODY compares the arguments.
        // MAX/MIN/ORD-MAX/ORD-MIN over string arguments dispatch to the string comparison body; ORD-MAX/ORD-MIN
        // still return an ordinal (§2023:15.71.1/§2023:15.72.1 carry NO result-type table — only MAX/MIN do), which is why
        // this is a fact about the comparison (BoundIntrinsicCall.ComparesStrings) and not a type one, and why the two
        // must not be folded together.
        // ⛔ A CLASS-NEUTRAL ARGUMENT MUST NOT VOTE. Reading `args.All(IsStringOperand)` would
        // silently count the figurative ZERO as a NON-string argument and so force the numeric body on a list
        // that is alphanumeric: `FUNCTION MAX(ZERO "A")` would return "0" — a WRONG ANSWER, since §2023:15.59.4 RV1 takes
        // the greatest by §2023:8.8.4.2 relation rules and "A" (65) exceeds "0" (48) — and `FUNCTION MAX(SPACE "A")`,
        // two plainly alphanumeric arguments, would drive SPACE into the numeric channel and abort at RUN TIME.
        // §2023:15.59.3 AR2 requires all arguments to be of the SAME class, and §2023:8.3.3.6.4 GR4 says ZERO takes its class
        // from the context — so the non-neutral arguments are the context, and they are what chooses the body.
        // With every argument neutral (`FUNCTION MAX(ZERO ZERO)`) there is no such context and the numeric reading
        // stands, which is both GR4's first-listed value and §2023:8.8.1.1's.
        bool comparesStrings = IntrinsicArgumentRules.SchemaOf(sig.Id) is { IsPolymorphic: true } && args.Count > 0
            && args.All(a => IsStringOperand(a) || IsClassNeutralOperand(a))
            && args.Any(IsStringOperand);

        // CHAR/ORD are PCS-relative (§2023:15.15.4 RV2 / §2023:15.70.4 RV1): flag the call when a NON-identity ALPHANUMERIC
        // program collating sequence is in effect so the backend passes its weights table — and only then
        // (hazard H5: the emitted __COLLATE field exists only under a non-identity PCS; STANDARD-1/2/NATIVE
        // normalize to identity). A NATIONAL ORD argument reads the NATIONAL program collating sequence instead
        // (§2023:15.70.4 RV2), and CHAR-NATIONAL always does (§2023:15.16.4) — so the alphanumeric weights table must NOT
        // be passed for those (its 256-entry domain would alias national characters): they take the H5-twin
        // CollateNat flag, set only under a NON-native national sequence (an ALPHABET … FOR NATIONAL literal
        // phrase — NATIVE/UCS-4 are the D-N3 code-unit identity the parameterless runtime bodies realize).
        // The CLASS decides, so the collating reader is asked: a numeric-edited item of usage national is class national (§2023:8.5.2.1 Table 2).
        bool nationalArg = args.Any(a => CollatingSelection.OperandCategory(a) is PicCategory.National);
        // MAX/MIN/ORD-MAX/ORD-MIN over string arguments compare by the SAME PCS as CHAR/ORD (§2023:15.59.4 RV1 → §2023:8.8.4.2.7
        // alphanumeric / §2023:8.8.4.2.9 national) — flag the STRING form (comparesStrings above) so the backend passes __COLLATE /
        // __COLLATE_NAT, else it silently uses the native ordinal and disagrees with the program's relation conditions. (CA23.)
        bool collate = (sig.Id is IntrinsicFunction.Char or IntrinsicFunction.Ord || comparesStrings) && ctx.Data.State.Configuration.Collating is not null && !nationalArg;
        bool collateNat = ctx.Data.State.Configuration.NationalCollating is not null
            && (sig.Id is IntrinsicFunction.CharNational || ((sig.Id is IntrinsicFunction.Ord || comparesStrings) && nationalArg));
        // An identity sequence over fewer characters than the native set (STANDARD-1 / STANDARD-2, the ASCII code-name)
        // needs no carrier, but its extent bounds CHAR's argument (§2002:15.13.2 AR2, §2023:15.15.3 AR2).
        int? charPositions = sig.Id is IntrinsicFunction.Char && !collate
            ? ctx.Data.State.Configuration.CollatingSequence?.BoundedIdentityPositions : null;

        // DISPLAY-OF / NATIONAL-OF (§2023:15.26.3 / §2023:15.66.3) — the argument class/category rules of the sanctioned
        // national↔alphanumeric repertoire pair.
        if (sig.Id is IntrinsicFunction.DisplayOf or IntrinsicFunction.NationalOf) CheckRepertoireArgs(sig, args);
        // BASECONVERT (§2023:15.12.3 AR1) — the bind-time screen family (AR-15.12.3-1 legs (b)–(f)).
        if (sig.Id is IntrinsicFunction.Baseconvert) CheckBaseConvertArgs(args);

        // A FUNCTION EXCEPTION-* reference reads the runtime last-exception register (§2023:15.28–15.33) — flag the
        // program's EC usage so the generated source carries the Exceptions using (the group EC gate).
        if (sig.Id is IntrinsicFunction.ExceptionFile or IntrinsicFunction.ExceptionFileN or IntrinsicFunction.ExceptionLocation
            or IntrinsicFunction.ExceptionLocationN or IntrinsicFunction.ExceptionStatement or IntrinsicFunction.ExceptionStatus) host.Ec.EcNoteFunction();

        // §2023:15.18.4 RV3 — CONCAT returns an ALPHABETIC value when argument-1 is usage display and argument-1 and
        // all argument-2 are of class alphabetic. Class alphabetic is a PIC A
        // DATA ITEM — §2023:8.3.3 (to which §2023:8.5.2.1 delegates a literal's class) gives no literal that class, a ref-mod view of a PIC A item stays alphabetic
        // (§2023:8.4.3.3.4 GR6's exhaustive exception list), and a nested CONCAT contributes through its own rider — and every PIC A item is usage
        // display, so all-alphabetic subsumes r3's usage-display precondition. Fail-soft: any shape not
        // provably alphabetic keeps r3's "otherwise" arm (alphanumeric).
        bool alphabetic = sig.Id == IntrinsicFunction.Concat && args.Count > 0 && args.All(IsAlphabeticArg);

        // The four 1989 integer-date conversions take the year's upper bound from the edition: the 1989
        // module bounds it below only (§1989:A.2.16.3 AR1), 2002 and later at 9999 (§2023:15.5.2).
        bool integerDateUnbounded = sig.Id is IntrinsicFunction.DateOfInteger or IntrinsicFunction.DayOfInteger or IntrinsicFunction.IntegerOfDate or IntrinsicFunction.IntegerOfDay
            && !DialectBehaviors.IsActive(DialectBehavior.IntegerDateFormBounded, ctx.Edition.Edition.Year);

        // §2023:15.12.3 AR1's below-11 half under a base the binder cannot read: the run time asks it of the base's value.
        bool baseConvertIntegerSource = sig.Id is IntrinsicFunction.Baseconvert && args.Count > 0
            && IntrinsicArgumentRules.UnsignedIntegerItemOrLiteralViolation(args[0], ctx.Edition.Edition) is null;

        return TypedCall(new BoundIntrinsicCall(sig, args, category, collate)
        {
            Arithmetic = ctx.Options.Arithmetic, CollateNat = collateNat, CharPositions = charPositions, ComparesStrings = comparesStrings,
            ResultIsAlphabetic = alphabetic, IntegerDateFormUnbounded = integerDateUnbounded,
            BaseConvertIntegerSource = baseConvertIntegerSource,
        }, screened: ctx.Edition.ErrorsRecorded != before);
    }

    /// <summary>⛔ A CALL HAS A TYPE ONLY WHEN ITS ARGUMENTS GIVE IT ONE. When an argument of <paramref name="call"/> was refused (by a rule of the function
    /// itself, <paramref name="screened"/>, or because the operand is itself a refusal), the call keeps the type its function has whatever the arguments are,
    /// and is a refused operand where there is none (<see cref="IntrinsicResultType.KnownWithRefusedArguments"/>), so no statement judges a
    /// category no argument list gave.</summary>
    private BoundExpr TypedCall(BoundIntrinsicCall call, bool screened)
    {
        if (!screened && !call.Args.Any(IsRefusedOperand)) return call;
        return IntrinsicResultType.KnownWithRefusedArguments(call.Sig, call.Args, call.Arithmetic) is not { } known
            ? BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {call.Sig.Name} arguments")
            : known == call.ResultType ? call
            : call with { ResultType = known };
    }

    private static bool IsRefusedOperand(BoundOperand argument) => argument is BoundOperandError or BoundComputedOperand { Expr: BoundExprError };

    /// <summary>⛔ THE FUNCTIONS WHOSE GENERAL FORMAT IS NOT A LIST OF OPERANDS: a phrase word, a name of the SPECIAL-NAMES paragraph or a
    /// file-name stands in it, so each is bound by its own reading of the argument list. Null for a reference whose arguments are operands
    /// alone, which the general path binds.</summary>
#pragma warning disable CS8524 // every member has an arm, and Sig.Id holds no other value
    private BoundExpr? BindByItsOwnFormat(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs) => sig.Id switch
    {
        // UPPER-CASE / LOWER-CASE `( argument-1 [ LOCALE locale-name-1 ] )` (§2023:15.97.2 / §2023:15.57.2; A.4.9 items 13 / 6)
        // — the phrase's locale-name is a SPECIAL-NAMES LOCALE clause's name, and the
        // function maps case by that locale's LC_CTYPE (r2).
        IntrinsicFunction.LowerCase or IntrinsicFunction.UpperCase => HasLocalePhrase(argCtxs) ? BindCaseFunctionWithLocale(sig, argCtxs) : null,

        // STANDARD-COMPARE (§2023:15.85) — argument-1 argument-2 [ordering-name-1] [argument-4]: the third position
        // is a §2023:15.3 type-12 NAME (an ORDER TABLE ordering-name), not an operand, so the argument list is walked
        // positionally rather than bound as three operands.
        IntrinsicFunction.StandardCompare => BindStandardCompare(sig, argCtxs),

        // LOCALE-COMPARE / LOCALE-DATE / LOCALE-TIME / LOCALE-TIME-FROM-SECONDS (§2023:15.51–§2023:15.54) — the optional
        // trailing position is a §2023:15.3 type-8 LOCALE-NAME, not an operand.
        IntrinsicFunction.LocaleCompare or IntrinsicFunction.LocaleDate or IntrinsicFunction.LocaleTime or IntrinsicFunction.LocaleTimeFromSeconds =>
            BindLocaleFunction(sig, argCtxs),

        // TRIM (§2023:15.96) — a phrase keyword (LEADING/TRAILING) after argument-1.
        IntrinsicFunction.Trim => BindTrim(sig, argCtxs),

        // FIND-STRING (§2023:15.37) — argument-1 argument-2 [LAST] [[START AFTER] argument-3] [ANYCASE]: phrase
        // keywords interleaved with operands.
        IntrinsicFunction.FindString => BindFindString(sig, argCtxs),

        // SUBSTITUTE (§2023:15.87) — argument-1 { [ANYCASE] [FIRST|LAST] argument-2 argument-3 } …: per-pair phrase
        // keywords ahead of each replacement pair.
        IntrinsicFunction.Substitute => BindSubstitute(sig, argCtxs),

        // CONVERT (§2023:15.19) — argument-1 source-format destination-format: two keyword groups after the operand
        // (the result category is computed per §2023:15.19.1).
        IntrinsicFunction.Convert => BindConvert(sig, argCtxs),

        // MODULE-NAME (§2023:15.65) — one mandatory keyword (ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL), resolved
        // from the runtime module call-name stack.
        IntrinsicFunction.ModuleName => BindModuleName(sig, argCtxs),

        // LENGTH / BYTE-LENGTH (§2023:15.50.2 / §2023:15.14.2) — `( argument-1 [ PHYSICAL ] )`: PHYSICAL is a KEYWORD, not an
        // operand, and counting it as one would refuse the conforming `FUNCTION LENGTH(WS-G PHYSICAL)`.
        IntrinsicFunction.Length or IntrinsicFunction.ByteLength => BindLengthFamily(sig, argCtxs),

        // NUMVAL-C / TEST-NUMVAL-C (§2023:15.68.2 / §2023:15.94.2) — the optional ANYCASE keyword (orthogonal to the
        // argument-2 currency; §2023:15.94.3 AR1 imports every §2023:15.68.3 argument rule), the LOCALE keyword, and the
        // §2023:15.68.3 AR3 compilation-unit currency injection.
        IntrinsicFunction.NumvalC or IntrinsicFunction.TestNumvalC => BindNumvalCFamily(sig, argCtxs),

        // EXCEPTION-FILE / EXCEPTION-FILE-N with a file-connector-name argument (§2023:15.28.4 RV2 / §2023:15.29.4 RV2,
        // COBOL-2023 — E.3.3 items 25/26): the argument is an FD file-name (a file connector, NOT a data
        // reference — it reports the NAMED connector's I-O status).
        IntrinsicFunction.ExceptionFile or IntrinsicFunction.ExceptionFileN => argCtxs.Count == 1 ? BindExceptionFileArg(sig, argCtxs[0]) : null,

        IntrinsicFunction.Abs or IntrinsicFunction.Acos or IntrinsicFunction.Annuity or IntrinsicFunction.Asin or IntrinsicFunction.Atan
            or IntrinsicFunction.Baseconvert or IntrinsicFunction.BooleanOfInteger or IntrinsicFunction.Char or IntrinsicFunction.CharNational
            or IntrinsicFunction.CombinedDatetime or IntrinsicFunction.Concat or IntrinsicFunction.Cos or IntrinsicFunction.CurrentDate
            or IntrinsicFunction.DateOfInteger or IntrinsicFunction.DateToYyyymmdd or IntrinsicFunction.DayOfInteger
            or IntrinsicFunction.DayToYyyyddd or IntrinsicFunction.DisplayOf or IntrinsicFunction.E or IntrinsicFunction.ExceptionLocation
            or IntrinsicFunction.ExceptionLocationN or IntrinsicFunction.ExceptionStatement or IntrinsicFunction.ExceptionStatus
            or IntrinsicFunction.Exp or IntrinsicFunction.Exp10 or IntrinsicFunction.Factorial or IntrinsicFunction.FormattedCurrentDate
            or IntrinsicFunction.FormattedDate or IntrinsicFunction.FormattedDatetime or IntrinsicFunction.FormattedTime
            or IntrinsicFunction.FractionPart or IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.Integer
            or IntrinsicFunction.IntegerOfBoolean or IntrinsicFunction.IntegerOfDate or IntrinsicFunction.IntegerOfDay
            or IntrinsicFunction.IntegerOfFormattedDate or IntrinsicFunction.IntegerPart or IntrinsicFunction.Log or IntrinsicFunction.Log10
            or IntrinsicFunction.LowestAlgebraic or IntrinsicFunction.Max or IntrinsicFunction.Mean or IntrinsicFunction.Median
            or IntrinsicFunction.Midrange or IntrinsicFunction.Min or IntrinsicFunction.Mod or IntrinsicFunction.NationalOf
            or IntrinsicFunction.Numval or IntrinsicFunction.NumvalF or IntrinsicFunction.Ord or IntrinsicFunction.OrdMax or IntrinsicFunction.OrdMin
            or IntrinsicFunction.Pi or IntrinsicFunction.PresentValue or IntrinsicFunction.Random or IntrinsicFunction.Range or IntrinsicFunction.Rem
            or IntrinsicFunction.Reverse or IntrinsicFunction.SecondsFromFormattedTime or IntrinsicFunction.SecondsPastMidnight
            or IntrinsicFunction.Sign or IntrinsicFunction.Sin or IntrinsicFunction.SmallestAlgebraic or IntrinsicFunction.Sqrt
            or IntrinsicFunction.StandardDeviation or IntrinsicFunction.Sum or IntrinsicFunction.Tan or IntrinsicFunction.TestDateYyyymmdd
            or IntrinsicFunction.TestDayYyyyddd or IntrinsicFunction.TestFormattedDatetime or IntrinsicFunction.TestNumval
            or IntrinsicFunction.TestNumvalF or IntrinsicFunction.Variance or IntrinsicFunction.WhenCompiled or IntrinsicFunction.YearToYyyy => null,
    };
#pragma warning restore CS8524

    /// <summary>Is this argument provably CLASS ALPHABETIC (§2023:8.5.2.1 Table 2 — category alphabetic, the PIC A
    /// shape)? A field is exactly when its Table-16 position says so, a ref-mod view of a PIC A item included
    /// (§2023:8.4.3.3.4 GR6's exception list is exhaustive and does not rewrite alphabetic); a nested CONCAT is exactly when its own §2023:15.18.4 RV3 rider says so.</summary>
    private static bool IsAlphabeticArg(BoundOperand op) => op switch
    {
        BoundFieldOperand f => Table16Operand.Of(f.Place).IsAlphabetic,
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultIsAlphabetic: true } } => true,
        _ => false,
    };

    /// <summary>The rules of the date and time format a function takes as argument-1: that it is a literal, that it is a format of a kind the
    /// function admits, and that no offset argument is written beside a local time.</summary>
    private void ScreenDateTimeFormat(IntrinsicSig sig, IReadOnlyList<BoundOperand> args, DateTimeFormatArgument format)
    {
        using var _ = ctx.Edition.On(args[0]);
        if (args[0] is not BoundStringLiteral)
            ctx.Edition.Error(DiagnosticCatalog.FormattedDateFormatNotLiteral, $"FUNCTION {sig.Name} argument-1 shall be a national or alphanumeric "
                + $"literal, the date and time format ({EditionInfo.Designated(format.LiteralRule)})");

        // §2023:15.38.3/§2023:15.39.3/§2023:15.40.3/§2023:15.41.3/§2023:15.48.3/§2023:15.79.3/§2023:15.92.3 AR2 — the format's CONTENT.
        // The literal screen above establishes only that argument-1 IS a literal; this asks
        // the further question: is it one of the §2023:15.3.1–§2023:15.3.3 formats, and is it a kind THIS
        // function admits? Character-wise validation cannot answer that — every counter-example is assembled
        // from individually legal subfields.
        // §2023:15.40.3 AR6 / §2023:15.41.3 AR5 — the OFFSET ARGUMENT vs the format's ZONE.
        // "Argument-4 [argument-3] shall not be specified if the time portion of the format in argument-1 is
        // neither a UTC format nor an offset format." Decidable HERE because rule 1 above already established
        // argument-1 is a literal, so `Describe` knows the zone, and the argument's presence is syntactic.
        // ⚠ ONE-SIDED, deliberately: the CONVERSE is explicitly legal — omitting the argument for a UTC/offset
        // format "shall be evaluated as though 0 were specified" (§2023:15.40.3 AR7 / §2023:15.41.3 AR6), which the emitter
        // already does by passing an offset of 0. Screening that too would reject conforming source.
        // Without this the argument would bind cleanly and then be SILENTLY DISCARDED by a local format.
        if (args[0] is BoundStringLiteral { NoValue: false } zoneFmt
            && format is { Offset: (int offIx, string offsetRule) } && args.Count > offIx
            && DateTimeFormatGrammar.Describe(zoneFmt.Value, ctx.Data.State.Configuration.DecimalPointIsComma) is { } zoneInfo
            && zoneInfo.Zone is DateTimeZone.Local)
            using (ctx.Edition.On(args[offIx]))
                ctx.Edition.Error(DiagnosticCatalog.DateTimeOffsetArgumentNotPermitted,
                    $"FUNCTION {sig.Name} is given an offset-from-UTC argument (argument-{offIx + 1}), but its format "
                    + $"'{zoneFmt.Value}' has a LOCAL time portion — neither a UTC format (a trailing 'Z') nor an "
                    + "offset format (an explicit '+hhmm' / '+hh:mm' subformat), " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3.3.4") + "–" + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.3.3.6") + ". "
                    + IntrinsicCitations.BareRule(ctx.Edition.Edition, offsetRule)
                    + " bars the argument there. Use a UTC or offset format, or drop the argument");

        if (args[0] is BoundStringLiteral { NoValue: false } fmt
            && format is { Kinds: var admitted, KindRule: var kindRule })
        {
            var actual = DateTimeFormatGrammar.Classify(fmt.Value, ctx.Data.State.Configuration.DecimalPointIsComma);
            if (actual is null || !admitted.Contains(actual.Value))
                ctx.Edition.Error(DiagnosticCatalog.DateTimeFormatKindMismatch,
                    $"FUNCTION {sig.Name} argument-1 is '{fmt.Value}', which is "
                    + (actual is null
                        ? "not a date, time or combined date-and-time format at all (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3.1.1") + " / " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.3.2") + " / "
                          + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.3.3.7") + " — note that basic and extended forms never mix)"
                        : $"a {Name(actual.Value)} format; this function admits "
                          + string.Join(" or ", admitted.Select(Name)))
                    + $" ({IntrinsicCitations.Rule(ctx.Edition.Edition, kindRule)}).");
        }
    }

    /// <summary>⛔ THE ONE ROW-ARITY SCREEN: <paramref name="given"/> arguments against the catalog row's
    /// <see cref="IntrinsicSig.MinArgs"/>..<see cref="IntrinsicSig.MaxArgs"/>, reported as COBOL1504 citing
    /// <paramref name="citation"/> (§2023:15.3 on the generic path, the function's own general format on an arm whose
    /// arguments are a positional walk). True when the count is refused. A function whose format interleaves phrase keywords with its operands
    /// (TRIM, FIND-STRING, SUBSTITUTE, CONVERT, MODULE-NAME, NUMVAL-C) states its form rule in its own words, since the
    /// count of written arguments is not its operand count.</summary>
    private bool RowArityRefused(IntrinsicSig sig, long given, string citation)
    {
        if (given >= sig.MinArgs && given <= sig.MaxArgs) return false;
        if (!sig.PermitsArgumentsAt(ctx.Edition.Edition))
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, $"FUNCTION {sig.Name}: {ParenthesisNotOfTheFunction}");
            return true;
        }
        ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, $"FUNCTION {sig.Name} takes "
            + (sig.MinArgs == sig.MaxArgs ? $"{sig.MinArgs}" : sig.MaxArgs == int.MaxValue ? $"at least {sig.MinArgs}" : $"{sig.MinArgs}..{sig.MaxArgs}")
            + $" argument(s); {given} given ({citation})");
        return true;
    }

    /// <summary>⛔ THE ONE TAIL OF A PHRASE-BEARING FUNCTION. STANDARD-COMPARE, the LOCALE functions, the case
    /// functions' LOCALE phrase, TRIM, FIND-STRING, SUBSTITUTE, CONVERT, MODULE-NAME, NUMVAL-C / TEST-NUMVAL-C and the
    /// EXCEPTION-FILE file-connector argument each READ their phrases and operands from the general format (the positional
    /// walk is the format's own rule), and then end HERE: the §2023:15.3 argument-class screen over the operands read
    /// (<see cref="CheckArgumentClasses"/>), the phrase's own rules that read screened operands
    /// (<paramref name="screenedRules"/>: SUBSTITUTE's zero-length argument-2, CONVERT's §2023:15.19.3 format rules,
    /// NUMVAL-C's currency content and injection), and the §15.x.1 result type (<see cref="IntrinsicResultType.Resolve"/>),
    /// unless the phrase itself selects the type (<paramref name="category"/>: CONVERT's destination-format, the
    /// §2023:15.19.1 table the arguments cannot answer). The caller adds its phrase facts with a <c>with</c>.
    /// <para>Every arm returns through this one node, so the class screen is applied in one place and no arm hard-codes a category
    /// (a national argument-1 would otherwise move into PIC X unrefused).</para></summary>
    private BoundIntrinsicCall PhraseCall(IntrinsicSig sig, List<BoundOperand> operands, Action? screenedRules = null,
        PicCategory? category = null)
    {
        CheckArgumentClasses(sig, operands);
        screenedRules?.Invoke();
        return new BoundIntrinsicCall(sig, operands,
            category ?? IntrinsicSig.CategoryOf(IntrinsicResultType.Resolve(sig, operands, ctx.Options.Arithmetic)))
            { Arithmetic = ctx.Options.Arithmetic };
    }

    /// <summary>Bind FUNCTION EXCEPTION-FILE(file-connector-name) / EXCEPTION-FILE-N(...) (§2023:15.28.4 RV2 / §2023:15.29.4 RV2,
    /// COBOL-2023, E.3.3 items 25/26): argument-1 is an FD file-name (a file connector, §2023:15.28.3 AR1) resolved to
    /// its <see cref="FileModel"/>; the runtime reports that connector's I-O status + SELECT-spelled name (r2b), or
    /// two spaces when it was never opened/attempted/accessed (r2a). Introduction-gated at 2023 (COBOL0900).</summary>
    private BoundExpr BindExceptionFileArg(IntrinsicSig sig, Core.FunctionArgumentContext argCtx)
    {
        using var _ = ctx.Edition.At(argCtx);
        // Below its edition the function has no argument-1, so the gate's report is the one report: no rule of the later format is
        // asked of the argument.
        ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, sig.ArgumentsIntroducedBy!, $"FUNCTION {sig.Name}(file-connector-name)");
        if (ctx.Edition.GateRefuses(sig.ArgumentsIntroducedBy!)) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
        // The argument is a FILE-NAME, so it is written alone: a qualified, subscripted or
        // reference-modified reference is refused by the ONE file-name shape rule, never looked up by its glued
        // text (`F OF G` → `FOFG`). Any other shape is no name at all and falls to the not-a-file refusal below.
        string name;
        Core.CobolWordContext? written = null;   // null: the argument is no name, so it is never looked up
        if (SoleOperand.DataRef(argCtx.arithmeticExpression()) is { } dref)
        {
            if (ctx.FileOperands.ScreenFileNameOperand(dref, $"FUNCTION {sig.Name}") is not { } word)
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
            (name, written) = (word.GetText(), word);
        }
        else name = WrittenSource.Of(argCtx);
        // §2023:15.28.3 AR1 / §2023:15.29.3 AR1 (word for word): "Argument-1 is optional and when specified shall be the name of
        // a file connector that is specified in an FD statement." BOTH halves: the name must be a
        // file-name, and that file must be FD-described — an SD (a sort-merge file description) or a SELECT with no
        // description entry at all fails the second half; matching on the bare name only would let
        // both compile clean and answer r2a's two spaces. The clause cited is the function's OWN.
        string clause = sig.Id == IntrinsicFunction.ExceptionFile ? IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.28.3 AR1") : IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.29.3 AR1");
        // Resolve through SymbolTable.Identify — the ONE file-name resolution every other site uses (scanning ctx.Data.Files,
        // the program's OWN FD list, would make a contained program naming its
        // container's GLOBAL FD — visible per §2023:13.18.27.4 GR1–2 — draw "not the name of a file connector" on legal source).
        if (written is null || ctx.Symbols.IdentifyFile(written, report: true) is not { } file)
        {
            ctx.Edition.Error(DiagnosticCatalog.ExceptionFileArgumentNotFile, $"FUNCTION {sig.Name} argument '{name}' "
                + $"is not the name of a file connector specified in an FD statement ({EditionInfo.Designated(clause)})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
        }
        if (file.IsSortMerge || !file.HasFd)
        {
            ctx.Edition.Error(DiagnosticCatalog.ExceptionFileArgumentNotFile, $"FUNCTION {sig.Name} argument '{name}' "
                + (file.IsSortMerge ? "names a sort-merge file (an SD entry)" : "names a SELECTed file that has no FD entry")
                + $" — argument-1 shall be the name of a file connector specified in an FD statement ({EditionInfo.Designated(clause)})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
        }
        // §2023:13.4.5.3 SR9: a report file's name "may be referenced in the procedure division only by" USE, PERFORM's
        // WHEN phrase, CLOSE and OPEN OUTPUT / EXTEND — a function argument is none of them.
        if (!ctx.FileOperands.ScreenReportFileReference(file, $"FUNCTION {sig.Name}"))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
        host.Ec.EcNoteFunction();
        return PhraseCall(sig, []) with { FileArg = file };
    }

    /// <summary>
    /// STANDARD-COMPARE (§2023:15.85.2) — <c>FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ]
    /// [ argument-4 ] )</c>: two string operands, then a NAME and an integer, bound apart from the generic
    /// argument path because ordering-name-1 is a §2023:15.3 argument type 12 — "An ordering-name defined in the
    /// SPECIAL-NAMES paragraph shall be specified" — not an operand at all. The resolved literal-9 rides
    /// <see cref="BoundIntrinsicCall.OrderingTable"/>; a call with no ordering-name carries the name of
    /// the default table of the edition in force (§2002:15.69.2 AR4, §2014:15.79.2 AR5, §2023:15.85.3 AR5;
    /// <see cref="DefaultOrderingTable"/>).
    /// </summary>
    /// <remarks>
    /// ⛔ THE WALK IS POSITIONAL, AND THE THREE-ARGUMENT FORM IS THE ONLY AMBIGUOUS ONE. §2023:15.85.2 prints two
    /// bracketed optionals in a fixed order with no choice indicators, so §2023:5.2.6 makes them positional: with FOUR
    /// arguments written, position 3 IS ordering-name-1 and position 4 IS argument-4, and a position-3 operand
    /// that is not a declared ordering-name is a form violation (COBOL1663). With THREE, position 3 is either
    /// one, and only §2023:15.85.3 can decide — r5's "shall be associated with a cultural ordering table in the ORDER
    /// TABLE clause" versus r6's "positive nonzero integer" — so a bare word that names a declared ordering-name
    /// is that name and anything else is argument-4.
    /// <para>⚠ A BARE WORD IS NOT AUTOMATICALLY A NAME. §2023:15.3 type 6 admits "an integer data item", so
    /// <c>FUNCTION STANDARD-COMPARE(A B WS-LEVEL)</c> is legal COBOL with WS-LEVEL a data-name; keying the
    /// ordering-name arm on "is a bare word" rather than on "is a DECLARED ordering-name" would reject it.</para>
    /// <para>⛔ AND A DECLARED ORDERING-NAME MAY BE ANOTHER ELEMENT'S. A contained program or a
    /// method sees the ORDER TABLE names its container declares, and "a source element's reference to such a name,
    /// even when it is a different type of user-defined word, is to the item which that source element describes"
    /// (§2023:8.4.6.1). So in the two positions that admit argument-4 (position 3 of the three-argument form, position 4
    /// of the four-argument form), the referring element's own item of that spelling is asked FIRST, and only the
    /// ordering-name reading records the §2023:8.3.2.2 use. In one element the two cannot coexist (COBOL2692 at the
    /// second declaration), so the probe changes no answer there.</para>
    /// </remarks>
    private BoundExpr BindStandardCompare(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        BoundExpr Malformed(string why)
        {
            ctx.Edition.Error(DiagnosticCatalog.StandardCompareArgument, $"FUNCTION STANDARD-COMPARE {why}");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION STANDARD-COMPARE");
        }

        if (RowArityRefused(sig, argCtxs.Count, IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.85.2")))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION STANDARD-COMPARE arity");

        string? orderingTable = null;
        var operands = new List<BoundOperand>();
        for (int at = 0; at < argCtxs.Count; at++)
        {
            var a = argCtxs[at];
            using var _ = ctx.Edition.At(a);
            if (at < 2) { operands.Add(BindArgOperand(a, sig)); continue; }   // argument-1 / argument-2 (r1/r2)
            // The ordering-name slot: position 3 always when four arguments are written, position 3 in the
            // three-argument form only when the word actually names an ORDER TABLE clause's ordering-name.
            bool mustBeName = at == 2 && argCtxs.Count == 4;
            // An argument-4 position: the element's own item of the word's spelling is the referent (§2023:8.4.6.1).
            bool ownItem = !mustBeName && SoleOperand.DataRef(a.arithmeticExpression()) is { } own && ctx.Refs.DescribesOwnItem(own);
            if (at == 2 && !ownItem && KeywordWordOf(a) is not null && KeywordWordContext(a) is { } written
                && ctx.Symbols.Identify(written, NameClasses.OrderingName, report: true)?.Symbol is { } literal9)
            {
                orderingTable = literal9;
                continue;
            }
            if (mustBeName)
                return Malformed($"argument-3 '{WrittenSource.Of(argCtxs[2]).Trim()}' is not an ordering-name declared in an "
                    + "ORDER TABLE clause of the SPECIAL-NAMES paragraph — with four arguments written, the "
                    + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.85.2") + " general format's third position IS ordering-name-1 (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.85.3 AR5") + "; " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.3") + " "
                    + "argument type 12)"
                    + (ctx.Symbols.Configuration.OrderingNames is not { Count: > 0 } declared
                        ? "; this compilation unit declares no ORDER TABLE clause"
                        : $"; declared: {string.Join(", ", declared.Names)}"));
            // A SECOND ordering-name where argument-4 belongs. Reachable, and worth its own message: the operand
            // path would otherwise report it as an unresolved data-name, which is true and useless.
            if (!ownItem && KeywordWordOf(a) is { } second && ctx.Symbols.DeclaresConfigurationName(NameClasses.OrderingName, second))
                return Malformed($"is given the ordering-name '{second}' in the argument-4 position — the "
                    + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.85.2") + " general format admits ONE [ ordering-name-1 ], and the fourth position is "
                    + "argument-4, the ordering level (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.85.3 AR6") + ")");
            var level = BindArgOperand(a, sig);
            // §2023:15.85.3 AR6 — "Argument-4, if specified, shall be a positive nonzero integer." Decidable here only
            // for a LITERAL; a data item's value is a run-time fact, and §2023:15.85.4 RV2 owns the outcome of a level
            // the ordering table does not define (EC-ORDER-NOT-SUPPORTED).
            // Read through THE ONE integer-literal reader: a long.TryParse refused a 20-to-31-digit
            // POSITIVE level as "not a positive nonzero integer" — a false sentence; the level beyond the table's
            // highest is §2023:15.85.4 RV2's run-time outcome.
            if (level is BoundNumericLiteral { Text: { } text }
                && (!IntegerOperandRules.TryHostValue(text, out int n) || n <= 0))
                return Malformed($"argument-4 is {text}, which is not a positive nonzero integer "
                    + "(" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.85.3 AR6") + ") — the ordering level is 1 (primary) through the highest level the "
                    + "ordering table defines");
            operands.Add(level);
        }
        // §2023:15.85.1: "The function type is alphanumeric", a FIXED result rule the tail answers from the row.
        // §2023:15.85.3 AR5: with no ordering-name-1 "the default ordering table … shall be used", the one the edition names.
        return PhraseCall(sig, operands) with { OrderingTable = orderingTable ?? DefaultOrderingTable.For(ctx.Edition.Edition.Year).Name };
    }

    /// <summary>The LOCALE functions (§2023:15.51 LOCALE-COMPARE, §2023:15.52 LOCALE-DATE, §2023:15.53 LOCALE-TIME, §2023:15.54
    /// LOCALE-TIME-FROM-SECONDS; DESIGN-locale-facility §4.7/§4.8): <c>( argument… [ locale-name-1 ] )</c>
    /// — the leading positions bind as operands (their §15.x.3 class/width rules screened by the row's Verified
    /// schema), and the optional LAST position is a LOCALE-NAME (§2023:15.3 argument type 8; §2023:15.51.3 AR4 / §2023:15.52.3 AR3 /
    /// §2023:15.53.3 AR4 / §2023:15.54.3 AR2 — "shall be associated with a locale in the SPECIAL-NAMES paragraph"), resolved in
    /// the SPECIAL-NAMES locale table to the ONE <see cref="LocaleRef"/>. A word in that position that is not a
    /// declared locale-name is COBOL1664 (the one undeclared-locale-name diagnostic, citing the rule); a
    /// non-word there is a form violation (the position admits only a name). Absent, the locale current at use
    /// applies (§2023:14.6.6 GR7/r8).</summary>
    private BoundExpr BindLocaleFunction(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        // The operand positions before the trailing locale-name (ArgClass.LocaleName).
        // The row's arity is the operand count plus the optional locale-name, which
        // IntrinsicArgumentClassDriftTests.EachLocaleFunctionRow_IsItsOperandsAndOneOptionalLocaleName holds together.
        int operandCount = IntrinsicArgumentRules.SchemaOf(sig.Id)!.OperandCount;
        if (RowArityRefused(sig, argCtxs.Count, IntrinsicCitations.Rule(ctx.Edition.Edition, LocaleFunctionClauses(sig.Id).Format)))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} arity");
        var operands = new List<BoundOperand>(operandCount);
        for (int at = 0; at < operandCount; at++) operands.Add(BindArgOperand(argCtxs[at], sig));
        var locale = LocaleRef.Current;
        if (argCtxs.Count > operandCount)
        {
            var a = argCtxs[operandCount];
            using var _ = ctx.Edition.At(a);
            string rule = IntrinsicCitations.Rule(ctx.Edition.Edition, LocaleFunctionClauses(sig.Id).LocaleName)
                + " — locale-name-1 shall be associated with a locale in the SPECIAL-NAMES paragraph";
            string site = $"FUNCTION {sig.Name}'s locale-name-1 '{WrittenSource.Of(a).Trim()}'";
            if (KeywordWordOf(a) is { } word)
            {
                var sym = ctx.Data.SpecialNames.ResolveLocaleName(KeywordWordContext(a)!, word, site, rule);
                if (sym is null) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
                locale = new LocaleRef(sym);
            }
            else
            {
                ctx.Edition.Error(DiagnosticCatalog.LocaleNameUndeclared, $"{site}: the position after the operand(s) admits only a locale-name declared by a "
                    + $"SPECIAL-NAMES LOCALE clause ({rule}; the general format is {IntrinsicCitations.BareRule(ctx.Edition.Edition, LocaleFunctionClauses(sig.Id).Format)})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
            }
        }
        // §2023:15.51.1–§2023:15.54.1: "The function type is alphanumeric" — a FIXED result rule. The LENGTH of the
        // date/time results is run-time-determined (§2023:15.52.4 RV3 / §2023:15.53.4 RV3 / §2023:15.54.4 RV3) — the returned
        // CobolString carries its own length, and the receiving context (a MOVE, a reference modification) bounds
        // it at run time, exactly as every dynamic-length result already does.
        return PhraseCall(sig, operands) with { Locale = locale };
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

    /// <summary>UPPER-CASE / LOWER-CASE with the LOCALE phrase (§2023:15.97.2 / §2023:15.57.2 — <c>( argument-1 [ LOCALE
    /// locale-name-1 ] )</c>): argument-1 binds as the operand (§2023:15.97.3 AR1 / §2023:15.57.3 AR1 through the
    /// row's Verified schema), the keyword LOCALE must be followed by exactly one locale-name declared by a
    /// SPECIAL-NAMES LOCALE clause (COBOL1664 otherwise — the ONE undeclared-locale-name diagnostic), which rides
    /// the bound node's <see cref="BoundIntrinsicCall.Locale"/>.</summary>
    private BoundExpr BindCaseFunctionWithLocale(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        using var _ = ctx.Edition.At(argCtxs[1]);   // the LOCALE phrase
        string rule = sig.Id == IntrinsicFunction.UpperCase ? IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.97.2") + " / " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.97.4 RV2") + " — LOCALE locale-name-1, a locale-name of the SPECIAL-NAMES LOCALE clause"
            : IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.57.2") + " / " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.57.4 RV2") + " — LOCALE locale-name-1, a locale-name of the SPECIAL-NAMES LOCALE clause";
        // The phrase is a 2014 introduction (the function is 1985; the printed 2002 formats are
        // `( argument-1 )`): the construct gate, like EXCEPTION-FILE's argument. It speaks FIRST, and an edition without the
        // phrase hears nothing after it: the form below is the 2014 phrase's, so a malformed phrase at COBOL-85 is not a second
        // report citing a 2023 rule the program's edition does not have.
        ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.CaseFunctionLocalePhrase2014,
            $"the LOCALE phrase of FUNCTION {sig.Name}");
        if (ConstructRegistry.VerdictAt(ctx.Edition.Edition, Constructs.CaseFunctionLocalePhrase2014) is { Availability: ConstructAvailability.NotYetIntroduced })
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
        if (argCtxs.Count != 3 || KeywordWordOf(argCtxs[1]) != "LOCALE")
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, $"FUNCTION {sig.Name} takes argument-1 optionally followed by LOCALE locale-name-1 "
                + $"({rule}); {argCtxs.Count} argument(s) given");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
        }
        var operand = BindArgOperand(argCtxs[0], sig);
        using var name = ctx.Edition.At(argCtxs[2]);
        LocaleRef locale;
        if (KeywordWordOf(argCtxs[2]) is { } word)
        {
            var sym = ctx.Data.SpecialNames.ResolveLocaleName(KeywordWordContext(argCtxs[2])!, word, $"FUNCTION {sig.Name}'s LOCALE phrase '{word}'", rule);
            if (sym is null) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
            locale = new LocaleRef(sym);
        }
        else
        {
            ctx.Edition.Error(DiagnosticCatalog.LocaleNameUndeclared, $"FUNCTION {sig.Name}'s LOCALE phrase: the word after LOCALE shall be a locale-name declared by a "
                + $"SPECIAL-NAMES LOCALE clause ({rule}), not '{WrittenSource.Of(argCtxs[2]).Trim()}'");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
        }
        return PhraseCall(sig, [operand]) with { Locale = locale };   // §2023:15.97.1 / §2023:15.57.1 — the type follows argument-1
    }

    /// <summary>The clause that prints a LOCALE function's general format, and its argument rule of locale-name-1.</summary>
    private static (string Format, string LocaleName) LocaleFunctionClauses(IntrinsicFunction function) => function switch
    {
        IntrinsicFunction.LocaleCompare => ("§2023:15.51.2", "§2023:15.51.3 AR4"),
        IntrinsicFunction.LocaleDate => ("§2023:15.52.2", "§2023:15.52.3 AR3"),
        IntrinsicFunction.LocaleTime => ("§2023:15.53.2", "§2023:15.53.3 AR4"),
        IntrinsicFunction.LocaleTimeFromSeconds => ("§2023:15.54.2", "§2023:15.54.3 AR2"),
        _ => throw new UnreachableException($"FUNCTION {IntrinsicFunctionNames.NameOf(function)} has no locale-name-1"),
    };

    /// <summary>TRIM (§2023:15.96) — a phrase keyword in the argument list (<c>[LEADING|TRAILING]</c>, §2023:15.96.2),
    /// extracted here (the <see cref="KeywordWordOf"/> bare-word view) so the remaining arguments bind as
    /// ordinary operands: argument-1 (the string, required) followed by zero-or-more single-character
    /// argument-2 trim characters (§2023:15.96.3 AR2 — the default when none is given is a space, rule 3.a).
    /// The LEADING/TRAILING mode rides on the bound node's <see cref="BoundIntrinsicCall.TrimMode"/>
    /// (0 = both, rule 3).</summary>
    private BoundExpr BindTrim(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        int mode = 0;   // 0 = both leading+trailing (r3), 1 = LEADING (r1), 2 = TRAILING (r2)
        bool sawKeyword = false, sawAll = false;
        var operands = new List<BoundOperand>();
        const string Trim2014 = "argument-1 [LEADING|TRAILING]";   // §2014:15.89.1; argument-2 is 2023's (§2023:15.96.2)
        BoundExpr Malformed(string why)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION TRIM takes "
                + ctx.Edition.Edition.Choose(Trim2014, "argument-1 [LEADING|TRAILING] [argument-2]…", Trim2014, Trim2014) + ", in that order (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.96.2") + $") — {why}");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION TRIM");
        }
        foreach (var a in argCtxs)
        {
            using var _ = ctx.Edition.At(a);
            switch (KeywordWordOf(a))
            {
                // ⛔ A POSITIONAL WALK OVER THE §2023:15.96.2 FORMAT (AR-15.3-7/FMT-15.96.2): the
                // [LEADING|TRAILING] group sits AFTER argument-1 and BEFORE every argument-2, at most once;
                // an order-free switch would take the keyword ANYWHERE and repeatedly.
                case ("LEADING" or "TRAILING") and var kw:
                    if (operands.Count == 0) return Malformed($"{kw} precedes argument-1");
                    if (sawKeyword) return Malformed("the [LEADING|TRAILING] group appears more than once");
                    // A table(ALL) in argument-1's place stands for argument-1 alone when one element is in its range; a range
                    // of several puts an argument-2 before the keyword, known here for a fixed table and asked at run time for a
                    // run-time range (CobolIntrinsics.TrimEnumerated; docs/conformance/3/D-ALL-SUBSCRIPT-ARGUMENTS.md).
                    if (operands.Count > 1 || operands[0] is BoundFieldOperand { Place: TableAllPlace { StaticCount: > 1 } })
                        return Malformed($"{kw} follows an argument-2");
                    mode = kw == "LEADING" ? 1 : 2;
                    sawKeyword = true;
                    continue;
            }
            // §2023:15.96.2's `[ argument-2 ] …` repeats argument-2, so a table(ALL) is admissible in either position
            // (§2023:15.3) — one enumerating operand, exactly as on the generic path; the plain subscript path would throw
            // at run time.
            if (TryBindAllArgument(sig, a, operands)) { sawAll = true; continue; }
            operands.Add(BindArgOperand(a, sig));
        }
        if (operands.Count == 0)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION TRIM takes at least a string argument-1 (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.96.2") + "; " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.96.3") + ")");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION TRIM");
        }
        // The argument-2 form (delete characters OTHER than space) is a 2023 enhancement — TRIM removed only
        // spaces through 2014 (Annex E.3.3 item 31; VERSION_CHANGE_REFERENCE row 74). Its introduction is gated
        // by name+edition, like the whole-function 1502 gate above. A table(ALL) argument is the SAME form
        // whatever its element count (ALL enumerates a
        // variable argument list, which only the 2023 format has; a `> 1` gate would count the enumeration
        // as ONE operand and let `TRIM(ALL T)` through at 2014).
        using var characters = ctx.Edition.On(operands[Math.Min(1, operands.Count - 1)]);
        if ((operands.Count > 1 || sawAll) && !ctx.Edition.Edition.TrimNamesItsCharacters)
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionNotYetIntroduced, "the FUNCTION TRIM argument-2 form (removing characters other than "
                + "space) was introduced by ISO/IEC 1989:2023 (§2023:15.96; Annex E.3.3 item 31) — it requires "
                + $"--std 2023 or later (targeting COBOL-{ctx.Edition.DialectLevel}); TRIM removed only spaces through 2014");
        // The §2023:15.96.1 result-type table follows argument-1, and the tail resolves it.
        return PhraseCall(sig, operands) with { TrimMode = mode };
    }

    /// <summary>FIND-STRING (§2023:15.37) — <c>argument-1 argument-2 [LAST] [[START AFTER] argument-3] [ANYCASE]</c>
    /// (§2023:15.37.2). The phrase words arrive as bare-word arguments (<see cref="KeywordWordOf"/>): LAST selects the
    /// last occurrence (rule 1); ANYCASE folds case (rule 4); START/AFTER are the optional argument-3 introducer
    /// (noise — argument-3's mere presence selects the skip form, rule 2). The operand arguments are argument-1
    /// (the haystack), argument-2 (the needle), and the optional integer argument-3 (the number of matches to
    /// ignore). The two flags ride on <see cref="BoundIntrinsicCall.FindLast"/> /
    /// <see cref="BoundIntrinsicCall.Anycase"/>; argument-3 (if given) is the third operand.</summary>
    private BoundExpr BindFindString(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        bool last = false, anycase = false;
        var operands = new List<BoundOperand>();
        BoundExpr Malformed(string why)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION FIND-STRING takes argument-1 argument-2 [LAST] "
                + "[[START AFTER] argument-3] [ANYCASE], in that order (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.37.2") + $") — {why}");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION FIND-STRING");
        }
        // ⛔ A POSITIONAL WALK OVER THE §2023:15.37.2 FORMAT, not an order-free switch.
        // An order-free walk would accept the phrase words ANYWHERE, REPEATED, and — the dangerous case — a dangling
        // `START AFTER` with no argument-3, where the two written words would be silently DISCARDED and the call
        // degrade to the plain two-argument form. The general format fixes order and multiplicity; each slot
        // below is one bracket of it. (BindSubstitute/BindConvert walk positionally too.)
        //   slot 0/1 = argument-1/-2 · 2 = [LAST] open · 3 = LAST taken · 4 = START seen · 5 = AFTER seen ·
        //   6 = argument-3 taken · 7 = ANYCASE taken (nothing may follow)
        int slot = 0;
        foreach (var a in argCtxs)
        {
            using var _ = ctx.Edition.At(a);
            switch (KeywordWordOf(a))
            {
                case "LAST":
                    if (slot < 2) return Malformed("LAST precedes the two operand arguments");
                    if (slot > 2) return Malformed(last ? "LAST is repeated" : "LAST follows a later phrase");
                    last = true; slot = 3; continue;
                case "START":
                    if (slot is not (2 or 3)) return Malformed(slot < 2
                        ? "START precedes the two operand arguments" : "START follows a later phrase");
                    slot = 4; continue;
                case "AFTER":
                    if (slot != 4) return Malformed("AFTER without an immediately preceding START");
                    slot = 5; continue;
                case "ANYCASE":
                    if (slot < 2) return Malformed("ANYCASE precedes the two operand arguments");
                    if (slot == 7) return Malformed("ANYCASE is repeated");
                    if (slot is 4 or 5) return Malformed("START AFTER is not followed by argument-3");
                    anycase = true; slot = 7; continue;
            }
            if (slot == 4) return Malformed("START is not followed by AFTER");
            if (slot == 7) return Malformed("an argument follows ANYCASE, which the format places last");
            operands.Add(BindArgOperand(a, sig));
            slot = slot switch { 0 => 1, 1 => 2, _ => 6 };   // arg-1 → arg-2 → argument-3 (bare or after START AFTER)
        }
        if (slot is 4 or 5)
            return Malformed(slot == 4 ? "START is not followed by AFTER"
                : "START AFTER is not followed by argument-3 — the two written words would be discarded");
        if (operands.Count is < 2 or > 3)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION FIND-STRING takes argument-1 argument-2 "
                + "[[START AFTER] argument-3] (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.37.2") + $"); {operands.Count} operand argument(s) given");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION FIND-STRING");
        }
        return PhraseCall(sig, operands) with { FindLast = last, Anycase = anycase };
    }

    /// <summary>SUBSTITUTE (§2023:15.87) — <c>argument-1 { [ANYCASE] [FIRST|LAST] argument-2 argument-3 } …</c>
    /// (§2023:15.87.2). argument-1 is the source; each following group is a replacement PAIR (argument-2 matched,
    /// argument-3 substituted) preceded by its own optional phrase keywords: ANYCASE (case fold, rule 5),
    /// FIRST (first occurrence only, rule 3.a) or LAST (last only, rule 3.b) — default replaces ALL occurrences.
    /// The keyword words arrive as bare-word arguments (<see cref="KeywordWordOf"/>); each pair's mode (bits
    /// 0=FIRST/1=LAST/2=ANYCASE) rides on <see cref="BoundIntrinsicCall.SubstituteModes"/>, and
    /// <see cref="BoundIntrinsicCall.Args"/> carries [source, from₁, to₁, from₂, to₂, …]. A table(ALL) argument, in any
    /// position, gives the flat form of <see cref="BoundIntrinsicCall.SubstituteFlat"/>.</summary>
    private BoundExpr BindSubstitute(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        var operands = new List<BoundOperand>();   // [source, from₁, to₁, from₂, to₂, …] — or [part₀, part₁, …] when flat
        var modes = new List<int>();               // one mode per completed pair
        int pending = 0;                           // phrase flags accumulating for the NEXT pair
        // The place in the format of the next argument, a table(ALL) of a fixed number of elements counted as the arguments it writes
        // out: 0 is argument-1, an odd number an argument-2, an even one an argument-3. Null once a run-time number of elements stands before it.
        long? next = 0;
        // ⛔ A table(ALL) argument (§2023:15.3 — admissible, SUBSTITUTE's `{ argument-2 argument-3 } …` repeats, and
        // admissible in EVERY position, argument-1's included: the rule asks whether the function's definition repeats an
        // argument, never which argument the table stands at; docs/conformance/3/D-ALL-SUBSCRIPT-ARGUMENTS.md): its elements are
        // argument-1 and the PAIRS at run time — a from/to interleave over a runtime count — so the call
        // switches to the FLAT form: every operand is a PART (a written operand, or an enumeration),
        // and the flag list carries the keywords preceding each part, which attach to the pair the part's FIRST
        // element starts (§2023:15.3: "as if each table element … were specified", in order — the keywords precede
        // argument-2 of the pair an element opens). CobolIntrinsics.SubstituteFlat takes the first element as argument-1,
        // pairs the rest, and takes each pair's mode from its argument-2 element. The §2023:15.87.2 shapes (an argument-2 without its
        // argument-3, a keyword before an argument-3) are asked HERE of every element whose place is known, as of a list written
        // out; past an element count that is a run-time value SubstituteFlat asks them and raises EC-ARGUMENT-FUNCTION.
        bool flat = false;
        var partFlags = new List<int>();           // the keywords preceding each operand; argument-1 has none
        BoundExpr Malformed() { ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION SUBSTITUTE takes argument-1 and one "
            + "or more [ANYCASE][FIRST|LAST] argument-2 argument-3 pairs (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.87.2") + ")"); return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION SUBSTITUTE"); }

        BoundExpr MalformedOrder(string why)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION SUBSTITUTE's phrase keywords precede their pair in the "
                + "format's order — [ANYCASE] [FIRST|LAST] argument-2 argument-3 (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.87.2") + $") — {why}");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION SUBSTITUTE");
        }
        foreach (var a in argCtxs)
        {
            using var _ = ctx.Edition.At(a);
            string? word = KeywordWordOf(a);
            if (word is "ANYCASE" or "FIRST" or "LAST" && next is { } place && (place & 1) == 0)
                return MalformedOrder(place == 0 ? $"{word} precedes argument-1" : $"{word} sits between argument-2 and argument-3");
            switch (word)
            {
                // ⛔ POSITIONAL PER PAIR (AR-15.3-7): §2023:15.87.2 prints `[ANYCASE] [FIRST|LAST]`
                // BEFORE each argument-2/argument-3 pair, in that written order; a keyword between argument-2 and
                // argument-3 (the place asked above), a repeated one, or one in another order is refused.
                case "ANYCASE":
                    if ((pending & 4) != 0) return MalformedOrder("ANYCASE is repeated");
                    if ((pending & 3) != 0) return MalformedOrder("ANYCASE follows FIRST/LAST");
                    pending |= 4; continue;
                case "FIRST":
                    if ((pending & 3) != 0) return MalformedOrder((pending & 1) != 0
                        ? "FIRST is repeated" : "FIRST and LAST are mutually exclusive");
                    pending |= 1; continue;
                case "LAST":
                    if ((pending & 3) != 0) return MalformedOrder((pending & 2) != 0
                        ? "LAST is repeated" : "FIRST and LAST are mutually exclusive");
                    pending |= 2; continue;
            }
            bool all = TryBindAllArgument(sig, a, operands);
            if (!all) operands.Add(BindArgOperand(a, sig));
            flat |= all;
            partFlags.Add(pending);   // the keywords this operand carries as a PART (the flat form's per-part list)
            if (!flat && (next & 1) == 1) modes.Add(pending);   // a pair's mode is the keywords before its argument-2
            pending = 0;
            // A table(ALL) that was refused has its own report and no number of elements.
            next += all && operands[^1] is BoundOperandError ? null : ArgSchema.ElementsOf(operands[^1]);
        }
        // The list is argument-1 and one or more complete pairs, an odd number of arguments of three or more, and no keyword
        // follows the last (§2023:15.87.2). With a run-time number of elements the keyword alone can be asked here.
        if (pending != 0 || next is { } given && (given < 3 || (given & 1) == 0)) return Malformed();
        if (flat)
            return PhraseCall(sig, operands, () => CheckSubstituteZeroLengthArgument2(operands))
                with { SubstituteModes = partFlags, SubstituteFlat = true };
        // §2023:15.87.1's result-type table follows argument-1, and the tail resolves it.
        return PhraseCall(sig, operands, () => CheckSubstituteZeroLengthArgument2(operands)) with { SubstituteModes = modes };
    }

    /// <summary>§2023:15.87.3 AR3 — "Neither argument-1 nor argument-2 shall be of zero length" — for every pair's
    /// ARGUMENT-2. Argument-1's half is the schema's <c>MinWidth(1)</c> predicate; the pairs' first members are
    /// the ODD argument positions (argument-1 is position 0), which one variadic tail kind cannot single out, so they are
    /// walked here. Static widths only: a genuinely run-time width is the documented fail-open, and the runtime
    /// twin (<c>CobolIntrinsics.Substitute</c>, §2023:15.87.4 RV1) answers it.</summary>
    /// <remarks>⛔ ONE WALK, BOTH EXITS. It runs BEFORE <c>BindSubstitute</c>'s <c>if (flat)</c>
    /// early return; placed below it, the moment any operand was a table(ALL) enumeration the whole rule would go unenforced and
    /// <c>FUNCTION SUBSTITUTE(X3 "" "Q" T(ALL))</c> would bind clean on a STATICALLY known zero-length argument-2. The pair ROLE of an operand is decidable exactly as far as the
    /// element counts are static, so the walk advances a slot counter by each operand's static element count and
    /// STOPS at the first operand whose count is a run-time fact (an OCCURS DEPENDING or DYNAMIC ALL level);
    /// everything before it keeps its compile-time answer, which is strictly more than "all or nothing".</remarks>
    private void CheckSubstituteZeroLengthArgument2(IReadOnlyList<BoundOperand> operands)
    {
        long slot = 0;                                  // 0 = argument-1, 1 = pair 1's argument-2, 2 = pair 1's argument-3, …
        foreach (var operand in operands)
        {
            using var _ = ctx.Edition.On(operand);
            if (ArgSchema.ElementsOf(operand) is not { } c || c <= 0) return;   // the pairing past here is a run-time fact
            // The FIRST ODD slot this operand occupies, in arithmetic rather than by walking its elements —
            // a fixed OCCURS may be thousands wide and this runs at bind time for every SUBSTITUTE call.
            long firstArg2Slot = (slot & 1) == 1 ? slot : (c >= 2 ? slot + 1 : 0);
            slot += c;
            if (firstArg2Slot != 0 && KnownWidth(operand) is 0)
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentClass, $"FUNCTION SUBSTITUTE argument-2 of pair "
                    + $"{(firstArg2Slot + 1) / 2} is of zero length, which " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.87.3 AR3") + " does not admit");
        }
    }

    /// <summary>CONVERT (§2023:15.19) — data-representation conversion (2023). Argument-1 is followed BY POSITION by
    /// two keyword groups: source-format (ANY | ANUM | HEX | NAT) and destination-format (ANUM | NAT [HEX] |
    /// BYTE), each a bare-word argument (§2023:15.19.2; <see cref="KeywordWordOf"/> — ANY/ALPHANUMERIC/NATIONAL are
    /// reserved words, the rest §2023:8.10 context-sensitive words that arrive as bare names and stay legal as
    /// argument-1's own data-name). The operand binds ordinarily; the format words ride the node's
    /// <c>Convert*</c> init-properties. The argument/SR rules (§2023:15.19.3) are enforced here (COBOL1514); the
    /// result category (§2023:15.19.1) is National for a NAT destination, Alphanumeric otherwise.</summary>
    private BoundExpr BindConvert(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        // §2023:15.19.2: ( argument-1 source-format destination-format ) — a POSITIONAL walk, not an order-free
        // harvest (FMT-15.19.2). Slot 0 is ALWAYS argument-1 and binds as an OPERAND: NAT /
        // ANUM / HEX / BYTE are §2023:8.10 CONTEXT-SENSITIVE words, reserved only inside CONVERT's own format
        // ("otherwise it is treated as a user-defined word"), so a data item NAMED one of them is legal as
        // argument-1 — a harvest would swallow it as a keyword (1504 "0 operand + 3 format
        // keyword(s) given") and, symmetrically, accept CONVERT(ANUM WS-A ANUM HEX) with the operand
        // mid-list. ANY/ALPHANUMERIC/NATIONAL stay §2023:8.9 reserved and can never be data-names, so only the
        // four context-sensitive words are affected.
        var operands = new List<BoundOperand>();
        var kws = new List<string>();
        foreach (var (a, at) in argCtxs.Select((a, at) => (a, at)))
        {
            using var _ = ctx.Edition.At(a);
            if (at == 0)
            {
                // Table 21 marks Type1 for CONVERT, but §2023:15.19.3/§2023:15.19.4 define NO argument rule and NO
                // returned value for a type-name (a type declaration has neither storage nor a value for any
                // source-format to read) — a standard-text inconsistency, recorded in CONFORMANCE.md.
                // Rejected with the reason named rather than "undefined data-name".
                if (TypeNameArgument(a) is { } td)
                {
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, $"FUNCTION CONVERT: argument-1 names the type "
                        + $"declaration '{td.DisplayName}' — Table 21 lists a type-name here, but " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.19") + " "
                        + "defines no semantics for one (recorded as a standard-text inconsistency, "
                        + "CONFORMANCE.md); write a data item described with the type instead");
                    return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION CONVERT type argument");
                }
                operands.Add(BindArgOperand(a, sig));
                continue;
            }
            if (KeywordWordOf(a) is { } w && IsConvertFormatWord(w)) { kws.Add(w); continue; }
            ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: the arguments after argument-1 shall be the "
                + "source-format and destination-format keywords, in that order (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.2") + ")");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION CONVERT format");
        }
        if (operands.Count != 1 || kws.Count is < 2 or > 3)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION CONVERT takes ( argument-1 source-format "
                + "destination-format ) (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.2") + $"); {operands.Count} operand + {kws.Count} format keyword(s) given");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION CONVERT arity");
        }

        using var formats = ctx.Edition.At(argCtxs[1]);   // the source-format, where the pair of keywords begins
        int src = kws[0] switch { "ANY" => 0, "ALPHANUMERIC" or "ANUM" => 1, "HEX" => 2, "NATIONAL" or "NAT" => 3, _ => -1 };
        int i = 1, dst; bool hex = false;
        dst = kws[i] switch { "BYTE" => 4, "ALPHANUMERIC" or "ANUM" => 1, "NATIONAL" or "NAT" => 3, _ => -1 };
        if (dst >= 0) i++;
        if (dst is 1 or 3 && i < kws.Count && kws[i] == "HEX") { hex = true; i++; }

        if (src < 0 || dst < 0 || i != kws.Count)
        {
            ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, $"FUNCTION CONVERT: '{string.Join(' ', kws)}' is not a valid "
                + "source-format destination-format pair (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.2") + " — ANY|ANUM|HEX|NAT then ANUM|NAT [HEX] | BYTE)");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION CONVERT");
        }
        // §2023:15.19.1's table: the destination-format keyword, which no argument writes, selects the result type.
        return PhraseCall(sig, operands, ConvertFormatRules, dst == 3 ? PicCategory.National : PicCategory.Alphanumeric)
            with { ConvertSource = src, ConvertDest = dst, ConvertDestHex = hex };

        // The §2023:15.19.3 rules that read the screened operands and the format keywords.
        void ConvertFormatRules()
        {
            // SR3 — source shall differ from destination (only ANUM→ANUM / NAT→NAT with no HEX collide, §2023:15.19.3).
            if ((src == 1 && dst == 1 && !hex) || (src == 3 && dst == 3 && !hex))
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: the source-format and destination-format are the "
                    + "same (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR3") + ")");
            // SR8 — an ANY source requires an ANUM HEX or NAT HEX destination.
            if (src == 0 && !(hex && dst is 1 or 3))
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: a source-format of ANY requires a destination of "
                    + "ANUM HEX or NAT HEX (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR8") + ")");
            // SR9 — a BYTE destination requires a HEX source.
            if (dst == 4 && src != 2)
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: a destination-format of BYTE requires a "
                    + "source-format of HEX (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR9") + ")");
            // SR1 — argument-1 shall not be zero length. This arm is the COMPILE-TIME catch for the one shape
            // knowable here (an empty literal — ISO 8.5.4's shape 8); the RUNTIME twin at the top of
            // CobolIntrinsics.Convert screens the other 8.5.4 zero-length shapes (a DYNAMIC LENGTH item at
            // length 0, a zero-occurrence ODO group, …) with EC-ARGUMENT-FUNCTION (AR-15.19.3-1).
            using var argument = ctx.Edition.On(operands[0]);
            if (operands[0] is BoundStringLiteral { IsZeroLength: true })
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: argument-1 is of zero length (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR1") + ")");

            // §2023:15.19.3 AR4/r5/r6/r7 — the source-format keys what argument-1's STORAGE must hold, and the static
            // half of each rule is its REPRESENTATION (IntrinsicArgumentRules.StaticUsageOf — the keyword-dependent
            // axis the ordinal ArgSchema cannot express; DeliberatelyUnscreened["CONVERT"] records the disposition).
            // r4 names the axis outright ("a valid string of hexadecimal digits of display or national usage");
            // r5 wants "a valid string of characters from the program's alphanumeric coded character set", and its
            // NOTE ("distinct from simply requiring the string to be of class alphanumeric") cuts by representation,
            // not class — a numeric or edited DISPLAY item qualifies, a COMP or national item does not; r6 wants
            // national characters. The VALUE halves (r4's digit validity, r5/r6 membership of the coded set) are
            // the runtime screens' territory (the hex-digit screen, the Annex A.1 item-33 total correspondence), except
            // r4 over a LITERAL, whose characters are known here (below); shapes with no static representation pass to runtime.
            if (IntrinsicArgumentRules.StaticUsageOf(operands[0]) is { } u)
            {
                if (src == 1 && u is not Usage.Display)
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: an ANUM source-format reads argument-1 as "
                        + $"a string of characters from the alphanumeric coded character set, which usage {UsageFamilies.UsageWord(u)} does "
                        + "not hold (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR5") + ")");
                if (src == 3 && u is not Usage.National)
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: a NAT source-format reads argument-1 as a "
                        + $"string of national characters, which usage {UsageFamilies.UsageWord(u)} does not hold (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR6") + ")");
                if (src == 2 && u is not (Usage.Display or Usage.National))
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: a HEX source-format takes argument-1 of "
                        + $"display or national usage, not {UsageFamilies.UsageWord(u)} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR4") + ")");
                // r7 — ANY takes any usage EXCEPT the address-holding ones; "it is not necessary for the contents
                // to be valid according to the usage", so this exclusion is the ONLY screen on an ANY source.
                // ClassOfCategory cannot express it (the pointer/program-pointer collapse), which is why the
                // predicate reads Usage. MESSAGE-TAG is the sixth member the rule names (omitting it would let
                // `CONVERT(T ANY ANUM HEX)` over a tag compile and abort at run time).
                if (src == 0 && u is Usage.Index or Usage.ObjectReference or Usage.Pointer or Usage.ProgramPointer
                        or Usage.FunctionPointer or Usage.MessageTag)
                    ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, "FUNCTION CONVERT: an ANY source-format argument-1 shall not "
                        + "be of usage index, message-tag, object reference, pointer, function-pointer or "
                        + "program-pointer (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR7") + ")");
            }

            // §2023:15.19.3 AR4's value half over a literal HEX source (§2023:4.2.2: the violation is visible at compile time),
            // by the one rule the run time applies. A zero-length literal is AR1's, reported above.
            string? hexCharacters = operands[0] switch
            {
                BoundStringLiteral { Value.Length: > 0 } text => text.Value,
                BoundNumericLiteral { FunctionValue: false } number => number.Image,
                _ => null,
            };
            if (src == 2 && hexCharacters is not null && CobolIntrinsics.ConvertHexSourceViolation(hexCharacters) is { } badHex)
                ctx.Edition.Error(DiagnosticCatalog.ConvertFunctionRule, $"FUNCTION CONVERT: the HEX source {badHex} ("
                    + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.19.3 AR4") + "; §2023:4.2.2 — a literal violation is flagged at compile time)");

            // §2023:15.19.3 AR7 — a source-format of ANY takes the operand's RAW storage bits regardless of usage. The
            // node carries the WRITTEN source; the RENDERER's storage channel (IntrinsicRenderer.StorageArg)
            // delivers the bytes per the operand's own representation (no bind-time ANY→NAT remap exists).
        }
    }

    /// <summary>The statically knowable data category of a function argument (drives the §2023:15.3 per-function
    /// argument class/category rules): a categorized literal, a non-group field reference (a reference-modified
    /// operand keeps its item's category — a national item's ref-mod is category national, §2023:8.4.3.3.4), a nested
    /// intrinsic's result category, or numeric for a computed arithmetic expression. Null = no fixed static
    /// class (groups, figuratives, ALL literals, error operands) — the caller skips its check.
    /// <para>⚠ THE DEFINITION LIVES IN <see cref="IntrinsicResultType"/>: the §15.x.1 RESULT-type rules need the
    /// same §2023:8.5.2.1 answer these §2023:15.3 ARGUMENT rules do, and two copies of one rule is how they drift apart
    /// (<c>feedback_one_rule_one_place</c>). This is a local alias, not a second implementation.</para></summary>
    private static PicCategory? OperandCategory(BoundOperand op) => IntrinsicResultType.OperandCategory(op);

    /// <summary>The statically knowable width (character positions) of a function argument — TOTAL over the
    /// static shapes (AR-15.26.3-2, AR-15.66.3-2): null ONLY when the length genuinely exists
    /// at run time. A partial function returning null for a GROUP, a REF-MOD view, an ALL literal
    /// or a figurative would let the call site's <c>is {{ }}</c> guard read every null as "skip the screen" —
    /// so a six-position group or <c>ALL "QQ"</c> as a substitution character would sail past the §2023:15.26.3 AR2 /
    /// §2023:15.66.3 AR2 one-position rule with no diagnostic, while the equivalent plain literal is rejected: a
    /// partial function where the rule needs a total one.</summary>
    /// <remarks>The CATEGORY twin (<c>OperandCategory</c>) is TOTAL as well: groups answer their §2023:8.5.2.1 class, ALL literals their literal's category,
    /// and a ref-mod view the §2023:8.4.3.3.4 GR6 rewrite, with MAX/MIN's type resolution and body choice aligned
    /// on the one classifier.</remarks>
    internal static int? KnownWidth(BoundOperand op) => op switch
    {
        BoundStringLiteral sl => sl.NoValue ? null : sl.Value.Length,
        // §2023:8.4.3.3 — a ref-mod view with a LITERAL length has that static width, and so has one whose length is omitted
        // over an identifier-1 of static length with a literal leftmost position (the positions from the leftmost to the end,
        // §2023:8.4.3.3.4 GR5c); a computed position is genuinely runtime.
        // A table(ALL) argument is its element as a static classifier sees it (TableAllPlace's own contract), so
        // `N-EL (ALL) (1:1)` has the reference-modified element's width, not the numeric element's.
        BoundFieldOperand { Place: TableAllPlace all } => KnownWidth(new BoundFieldOperand(all.Element)),
        BoundFieldOperand { Place: RefModPlace rm } => rm.StaticLength(rm.StaticInnerPositions),
        // A function-identifier whose definition fixes its returned value's length (IntrinsicSig.Length).
        BoundComputedOperand { Expr: BoundIntrinsicCall call } => ResultWidth(call),
        BoundFieldOperand { Place.Item: { IsAnyLength: true } or { IsDynamicLength: true } } => null,
        // An item whose description (or a subordinate's) was refused has no width the program declared (kb/Work PB7383).
        BoundFieldOperand { Place.Item: { } refused } when RecordTree.HasRefusedDescription(refused) => null,
        // A group's width is static exactly when nothing beneath it varies at run time — the §2023:15.50.4 RV7
        // dynamic guards plus an ODO subordinate's varying current length (§2023:13.18.38.4 GR7/GR8).
        BoundFieldOperand { Place.Item: { IsGroup: true } g } => HasRuntimeLength(g) ? null : g.ImageWidth,
        BoundFieldOperand { Place.Item: { } item } => item.ImageWidth,
        BoundAllLiteral a => a.NoValue ? null : a.Literal.Length,   // §2023:8.3.3.6.4 GR3c — a length-unspecified context takes the literal once
        BoundFigurative => 1,                    // §2023:8.3.3.6.4 GR3b — a bare figurative is ONE character
        BoundPredefinedNull => null,             // §2023:8.4.3.10.1 — an address of class pointer: no character width
        _ => null,   // computed results / error operands — genuinely runtime
    };

    /// <summary>The static character positions of a function call's returned value, or of its reference-modified part: the catalog's
    /// <see cref="IntrinsicResultLength"/> (a fixed count, or argument-1's own static width), then a modifier's literal length, or
    /// with the length omitted the positions from a literal leftmost position to the end; null for a length only the run time knows.</summary>
    private static int? ResultWidth(BoundIntrinsicCall call)
    {
        int? whole = WholeResultWidth(call);
        if (call.RefMod is not { } rm) return whole;
        if (rm.Length is { } length) return length is PositionConstant { Value: >= 0 and <= int.MaxValue } n ? (int)n.Value : null;
        return whole is { } size && rm.Start is PositionConstant { Value: >= 1 and <= int.MaxValue } left ? size - (int)left.Value + 1 : null;
    }

    /// <summary>The static character positions of a function call's whole returned value, before any reference modification: the
    /// catalog's <see cref="IntrinsicResultLength"/>, a fixed count or argument-1's own static width; null for a length only the run
    /// time knows.</summary>
    private static int? WholeResultWidth(BoundIntrinsicCall call) => call.Sig.Length switch
    {
        { Positions: { } n } => n,
        { OfArgument1: true } when call.Args is [{ } argument1, ..] => KnownWidth(argument1),
        _ => null,
    };

    /// <summary>The most character positions <paramref name="op"/> can have when it is read: <see cref="KnownWidth"/> where the length is
    /// static, and where it exists only at run time the bound its description, its reference modification or its function's
    /// definition (<see cref="IntrinsicResultLength"/>) gives. Null when nothing bounds it.</summary>
    internal static int? GreatestWidth(BoundOperand op) => KnownWidth(op) ?? op switch
    {
        BoundFieldOperand { Place: TableAllPlace all } => GreatestWidth(new BoundFieldOperand(all.Element)),
        BoundFieldOperand { Place: RefModPlace slice } => PartOf(GreatestWidth(new BoundFieldOperand(slice.Inner)), slice.Start),
        BoundComputedOperand { Expr: BoundIntrinsicCall { RefMod: { } modifier } call } =>
            PartOf(GreatestWidth(new BoundComputedOperand(call with { RefMod = null })), modifier.Start),
        BoundComputedOperand { Expr: BoundIntrinsicCall call } => call.Sig.Length switch
        {
            { AtMost: { } most } => most,
            { LongestOf: IntrinsicLengthBound.Argument1 } when call.Args is [{ } argument1, ..] => GreatestWidth(argument1),
            { LongestOf: IntrinsicLengthBound.EveryArgument } when call.Args.Select(GreatestWidth).ToList() is var widths
                && widths.All(w => w is not null) => widths.Max(),
            _ => null,
        },
        BoundFieldOperand { Place.Item: { IsDynamicLength: true } dynamic } => dynamic.DynMaxSize,
        BoundFieldOperand { Place.Item: { IsGroup: true } group } when !RecordTree.HasVariableLengthSubordinate(group) => group.ImageWidth,   // an OCCURS DEPENDING table at its most occurrences
        _ => null,
    };

    // The positions left of a whole of at most `whole` from the leftmost position, one when it is not a literal.
    private static int? PartOf(int? whole, Position start) =>
        whole is { } most ? start is PositionConstant { Value: >= 1 and <= int.MaxValue } left ? most - (int)left.Value + 1 : most : null;

    /// <summary>Whether <paramref name="op"/> can be a zero-length item (§2014:8.5.4, §2002:8.5.4): an item whose minimum length is zero, or an
    /// intrinsic function that can return a zero-length value (§2014:8.5.4 GR6, §2002:8.5.4 GR5) — TRIM, and a function whose returned value is as
    /// long as an argument that can be one.</summary>
    internal static bool CanBeZeroLength(BoundOperand op) => op switch
    {
        BoundStringLiteral literal => literal.IsZeroLength,
        BoundFieldOperand { Place.Item: var item } => item.MinimumLengthIsZero,
        BoundComputedOperand { Expr: BoundIntrinsicCall call } => call.Sig.Length switch
        {
            { CanBeEmpty: true } => true,
            { LongestOf: IntrinsicLengthBound.Argument1 } => call.Args is [{ } argument1, ..] && CanBeZeroLength(argument1),
            { LongestOf: IntrinsicLengthBound.EveryArgument } => call.Args.Any(CanBeZeroLength),
            _ => false,
        },
        _ => false,
    };

    /// <summary>DISPLAY-OF / NATIONAL-OF argument rules — DISPLAY-OF (§2023:15.26.3): argument-1 shall be of class
    /// national (r1); argument-2 shall be of class alphabetic or alphanumeric and one character position in
    /// length (r2 — the alphanumeric SUBSTITUTION character). NATIONAL-OF (§2023:15.66.3): argument-1 shall be of
    /// class alphabetic or alphanumeric (r1) and shall not be a zero-length literal (r3); argument-2 shall be
    /// of category national and one character in length (r2 — the national substitution character). Class
    /// alphanumeric spans the alphanumeric, alphanumeric-edited, and numeric-edited categories (§2023:8.4.2 table 2);
    /// the checks fire on the statically classifiable shapes and skip shapes with no fixed class.</summary>
    private void CheckRepertoireArgs(IntrinsicSig sig, List<BoundOperand> args)
    {
        using var _ = ctx.Edition.On(args[0]);
        bool toNat = sig.Id == IntrinsicFunction.NationalOf;

        // §2014:15.61.2 rule 3 has the rule and §2002:15.53.2 has not: COBOL 2002 has no zero-length literal, which COBOL0900 says of the literal itself.
        if (toNat && ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ZeroLengthLiteral2014) && args[0] is BoundStringLiteral { IsZeroLength: true })
            ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION NATIONAL-OF: argument-1 shall not be a zero-length "
                + "literal (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.66.3 AR3") + ")");

        // ⛔ CLASS, NOT CATEGORY: every rule below but NATIONAL-OF's argument-2 is worded "class", and
        // §2023:8.5.2.1 Table 2 splits numeric-edited between alphanumeric (usage display) and national (usage national)
        // and puts national-edited in national — which the CATEGORY cannot see: reading it would refuse a national
        // numeric-edited item as DISPLAY-OF's argument-1 and admit it as NATIONAL-OF's. The one class
        // answer is IntrinsicArgumentRules.ClassOf read through TableTwoClass, as every other class-worded screen does.
        if (IntrinsicArgumentRules.ClassOf(args[0]) is { } k1)
        {
            CobolClass c1 = IntrinsicArgumentRules.TableTwoClass(k1);
            if (!toNat && c1 is not CobolClass.National)
                ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION DISPLAY-OF: argument-1 shall be of class national "
                    + "(" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.26.3 AR1") + ") — FUNCTION NATIONAL-OF is the alphanumeric→national conversion");
            else if (toNat && c1 is not (CobolClass.Alphabetic or CobolClass.Alphanumeric))
                ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION NATIONAL-OF: argument-1 shall be of class alphabetic "
                    + "or alphanumeric (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.66.3 AR1") + ") — FUNCTION DISPLAY-OF is the national→alphanumeric "
                    + "conversion");
        }

        if (args.Count < 2) return;
        using var substitution = ctx.Edition.On(args[1]);
        if (!toNat && IntrinsicArgumentRules.ClassOf(args[1]) is { } k2)
        {
            if (IntrinsicArgumentRules.TableTwoClass(k2) is not (CobolClass.Alphabetic or CobolClass.Alphanumeric))
                ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION DISPLAY-OF: argument-2 (the substitution character) "
                    + "shall be of class alphabetic or alphanumeric (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.26.3 AR2") + ")");
        }
        else if (toNat && OperandCategory(args[1]) is { } c2)
        {
            if (c2 is not PicCategory.National)
                ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, "FUNCTION NATIONAL-OF: argument-2 (the substitution character) "
                    + "shall be of category national (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.66.3 AR2") + ")");
        }
        if (KnownWidth(args[1]) is { } w && w != 1)
            ctx.Edition.Error(DiagnosticCatalog.NationalConversionArgumentRule, $"FUNCTION {sig.Name}: argument-2 (the substitution character) "
                + $"shall be one character position in length, not {w} "
                + $"({IntrinsicCitations.Rule(ctx.Edition.Edition, toNat ? "§2023:15.66.3 AR2" : "§2023:15.26.3 AR2")})");
    }

    /// <summary>BASECONVERT argument rules (§2023:15.12.3 AR1 and AR2), the COMPILE-TIME halves; the run-time twins (the
    /// digit screen, a data-item base's range and equality, and the below-11 rule under a data-item base) live in
    /// <c>CobolIntrinsics.BaseConvert</c>.
    /// <list type="bullet">
    ///   <item>Argument-1 "shall be a usage display or national data item or literal" — the
    ///   <see cref="IntrinsicArgumentRules.StaticUsageOf"/> axis (a COMP or PACKED item's storage is not a digit string;
    ///   the same reader the CONVERT usage screens ride).</item>
    ///   <item>"if the base specified in argument-2 is less than 11, shall also be an unsigned integer data item or literal" —
    ///   asked here when argument-2 is a literal, through <see cref="IntrinsicArgumentRules.UnsignedIntegerItemOrLiteralViolation"/>.
    ///   The rule names a kind of operand: an alphanumeric or national literal or item is refused whatever its characters
    ///   (an integer literal is a numeric literal, §2023:8.3.3.3.2), as are a signed, scaled, floating-point or
    ///   numeric-edited item and a signed or non-integer literal.</item>
    ///   <item>Argument-2 and argument-3 "shall be positive nonzero numeric integer literals or data items with unequal values
    ///   in the range 2 to 16": every literal violation of the values is flagged at compile time per §2023:4.2.2 (a literal
    ///   base outside 2..16, two equal literal bases). The class half of that sentence (numeric, integer, "integer literals or
    ///   data items", a literal with a decimal point included) is the row's schema and its
    ///   <see cref="ArgPredicateKind.IntegerDataItemOrLiteralOnly"/> predicate, screened by <see cref="CheckArgumentClasses"/>
    ///   before this method runs.</item>
    ///   <item>AR2: "The characters used in argument-1 shall be digits in the range appropriate to the base indicated by
    ///   argument-2" — when both are literals the characters are known, and the one digit rule
    ///   (<c>CobolIntrinsics.BaseConvertDigitViolation</c>, the screen the run time applies) flags them here.</item>
    /// </list></summary>
    private void CheckBaseConvertArgs(List<BoundOperand> args)
    {
        using var _ = ctx.Edition.On(args.Count > 0 ? args[0] : null);
        bool usageRefused = false;
        if (args.Count > 0 && IntrinsicArgumentRules.StaticUsageOf(args[0]) is { } u
            && u is not (Usage.Display or Usage.National))
        {
            usageRefused = true;
            ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: argument-1 shall be a usage display or "
                + $"national data item or literal, not usage {UsageFamilies.UsageWord(u)} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + ")");
        }

        var s2 = StaticIntLiteral(args, 1);
        var s3 = StaticIntLiteral(args, 2);
        if (s2 is { } r2 && r2.Value is < 2 or > 16)
            using (ctx.Edition.On(args[1]))
                ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: argument-2 shall be in the range 2 to 16, "
                    + $"not {r2.Text} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + "; §2023:4.2.2 — a literal violation is flagged at compile time)");
        if (s3 is { } r3 && r3.Value is < 2 or > 16)
            using (ctx.Edition.On(args[2]))
                ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: argument-3 shall be in the range 2 to 16, "
                    + $"not {r3.Text} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + "; §2023:4.2.2 — a literal violation is flagged at compile time)");
        // Equal VALUES, not equal saturated bounds: two different over-range literals both read as HostLimit.
        if (s2 is { Beyond: false } e2 && s3 is { Beyond: false } e3 && e2.Value == e3.Value)
            using (ctx.Edition.On(args[2]))
                ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: argument-2 and argument-3 shall have "
                    + $"unequal values — both are {e2.Value} (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + ")");
        // A base that is a data item or a function is the run time's: the call carries argument-1's kind
        // (BoundIntrinsicCall.BaseConvertIntegerSource) and the run time asks the rule of the base's value.
        if (usageRefused || args.Count == 0 || s2 is not { Beyond: false, Value: >= 2 and <= 16 } b2) return;
        if (b2.Value < 11 && IntrinsicArgumentRules.UnsignedIntegerItemOrLiteralViolation(args[0], ctx.Edition.Edition) is { } why)
        {
            ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, "FUNCTION BASECONVERT: when the base in argument-2 is less than "
                + $"11, argument-1 shall be an unsigned integer data item or literal; argument-1 {why} ("
                + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR1") + ")");
            return;
        }
        // AR2 over a literal argument-1: its characters are known at compile time. A numeric literal's characters are its
        // digits as written (the string-argument visitor passes them so). ZERO is the digit 0, valid in every base.
        string? characters = args[0] switch
        {
            BoundStringLiteral { NoValue: false } sl => sl.Value,
            BoundNumericLiteral { FunctionValue: false } nl when NumericLiteral.IsIntegerLiteralForm(nl.Text) && NumericLiteral.IsUnsignedForm(nl.Text) => nl.Text,
            _ => null,
        };
        if (characters is not null && CobolIntrinsics.BaseConvertDigitViolation(characters, b2.Value) is { } bad)
            ctx.Edition.Error(DiagnosticCatalog.BaseConvertArgumentRule, $"FUNCTION BASECONVERT: argument-1 {bad} ("
                + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.12.3 AR2") + "; §2023:4.2.2 — a literal violation is flagged at compile time)");
    }

    /// <summary>The statically known integer value of argument <paramref name="i"/> — a plain numeric literal
    /// only (a data item or expression is runtime territory); null when absent or not an integer literal. Read
    /// through THE ONE integer-literal reader: a <c>long.TryParse</c> answered "not an integer
    /// literal" for a 20-to-31-digit base, and the compile-time range screen was skipped. <c>Value</c> is the host
    /// value (saturated when <c>Beyond</c>); a diagnostic quotes <c>Text</c>, the literal as written.</summary>
    private static (int Value, bool Beyond, string Text)? StaticIntLiteral(IReadOnlyList<BoundOperand> args, int i) =>
        i < args.Count && args[i] is BoundNumericLiteral nl
        && IntegerOperandRules.TryHostValue(nl.Text, out int v, out bool beyond)
            ? (v, beyond, nl.Text) : null;

    /// <summary>The §2023:15.19.2 CONVERT format words (reserved within the argument list, like TRIM's LEADING/TRAILING).</summary>
    private static bool IsConvertFormatWord(string w) =>
        WiseOwl.Cobol.Runtime.CobolNames.UpperFold(w) is "ANY" or "ALPHANUMERIC" or "ANUM" or "HEX" or "NATIONAL" or "NAT" or "BYTE";

    /// <summary>MODULE-NAME (§2023:15.65) — one mandatory phrase keyword selecting a runtime element of the running
    /// COBOL hierarchy (§2023:15.65.2: ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL; <c>TOP-LEVEL</c> is one hyphenated
    /// word). The selector rides on <see cref="BoundIntrinsicCall.ModuleNameKeyword"/>; the value resolves at
    /// runtime from the module call-name stack (<c>CobolModule</c>). NESTED requires a contained program
    /// (§2023:15.65.3 argument rule 1) — a compile-time conformance check.</summary>
    private BoundExpr BindModuleName(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        ModuleNameKeyword? kind = null;
        foreach (var a in argCtxs)
        {
            using var _ = ctx.Edition.At(a);
            // The one binding of the written keyword to the type the runtime switches on.
            ModuleNameKeyword? k = KeywordWordOf(a) switch
            {
                "CURRENT" => ModuleNameKeyword.Current,
                "ACTIVATING" => ModuleNameKeyword.Activating,
                "NESTED" => ModuleNameKeyword.Nested,
                "STACK" => ModuleNameKeyword.Stack,
                "TOP-LEVEL" => ModuleNameKeyword.TopLevel,
                _ => null,
            };
            if (k is null || kind is not null)
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION MODULE-NAME takes exactly one keyword argument "
                    + "(ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL) (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.65.2") + $"), not '{WrittenSource.Of(a)}'");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION MODULE-NAME");
            }
            kind = k;
        }
        if (kind is not { } keyword)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, "FUNCTION MODULE-NAME requires one keyword argument "
                + "(ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL) (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.65.2") + ")");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "FUNCTION MODULE-NAME");
        }
        // §2023:15.65.3 argument rule 1 — NESTED only within a nested (contained) program.
        using var written = ctx.Edition.At(argCtxs[0]);
        if (keyword == ModuleNameKeyword.Nested && !host.InNestedProgram)
            ctx.Edition.Error(DiagnosticCatalog.ModuleNameNestedOutsideNestedProgram, "FUNCTION MODULE-NAME NESTED shall be specified only within a "
                + "nested program (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.65.3 AR1") + ") — this compilation unit is not contained");
        return PhraseCall(sig, []) with { ModuleNameKeyword = keyword };
    }

    // (COBOL1518, the retired A.4.9 documented-non-support diagnostic, is never reallocated — see the
    // renumbering record at DataBinder.cs's 1577 note.)

    /// <summary>Detect the <c>LOCALE</c> phrase in a function's argument list — the keyword appears as a
    /// bare-word argument (via <see cref="KeywordWordOf"/>) at argument position 2 or later (never argument-1,
    /// the operand): <c>LOWER-CASE(arg-1 LOCALE locale-name-1)</c> (§2023:15.57.2), <c>NUMVAL-C(arg-1 LOCALE
    /// [locale-name-1])</c> (§2023:15.68.2). LOCALE is not a LEXER TOKEN here, so the phrase parses as extra space- or
    /// comma-separated arguments and is recognised by NAME.
    /// <para>⚠ It IS a reserved word from 2002 (§2023:8.9; <c>reserved-words.json</c> r2002/r2014/r2023). Not tokenizing it is a deliberate choice, not
    /// a consequence of the reservation: this detection depends on the word arriving as an ordinary argument, so a
    /// token would silently break the recognition.</para>
    /// The argument-1 exclusion is POSITIONAL — the format puts argument-1 there, so a bare word in slot 0 is the
    /// operand whatever it spells. (It is not "a data item happening to be named LOCALE": from 2002 §2002:8.9 reserves
    /// the word, so only a &gt;&gt;COBOL-WORDS UNDEFINE can free it — and then <see cref="KeywordWordOf"/> resolves
    /// it to null and no slot sees the keyword at all; at COBOL-85, where §2023:8.9 leaves it free, a DECLARED data item
    /// of that name is an operand and <see cref="KeywordWordOf"/> answers null for it as well.)</summary>
    private bool HasLocalePhrase(IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        for (int i = 1; i < argCtxs.Count; i++)
            if (KeywordWordOf(argCtxs[i]) == "LOCALE") return true;
        return false;
    }

    /// <summary><c>FUNCTION NUMVAL (text)</c> or <c>FUNCTION NUMVAL-C (text)</c> over an operand the compiler names: the argument-class
    /// screen and the result type of the call a statement of the program would make. The ACCEPT screen statement stores a numeric or
    /// numeric-edited screen item so (docs/rearchitecture/DESIGN-screen-facility.md section 3.1).
    /// <para>NUMVAL-C looks for <paramref name="currency"/>, the currency string the caller's item has, and for none when it is empty.
    /// The rules of the currency string of a function-identifier are rules of what a program writes and are not asked here: the one
    /// currency string of the compilation unit (§2023:15.68.3 AR3) and the content of argument-2 (AR2), which a currency string of the
    /// CURRENCY SIGN clause need not meet (§2023:12.3.7.3 SR23 b).</para></summary>
    internal BoundExpr NumericValueOf(IntrinsicFunction function, BoundOperand text, string currency)
    {
        var sig = IntrinsicCatalog.Of(function);
        return function == IntrinsicFunction.NumvalC
            ? PhraseCall(sig, [text, new BoundStringLiteral(currency)]) with { CurrencyContentUnrestricted = true }
            : PhraseCall(sig, [text]);
    }

    /// <summary>NUMVAL-C / TEST-NUMVAL-C (§2023:15.68 / §2023:15.94) — argument-1, then EITHER the argument-2 currency
    /// string OR the <c>LOCALE [locale-name-1]</c> keyword (a bracketed stack of alternatives, §2023:15.68.2/§2023:15.94.2
    /// — at most one may be written), plus the orthogonal optional ANYCASE keyword (§2023:15.68.3 AR4f, or r5b.1/3
    /// under LOCALE — rides the ONE <see cref="BoundIntrinsicCall.Anycase"/> flag). With neither argument-2 nor
    /// LOCALE there is exactly ONE currency string for the compilation unit — the SPECIAL-NAMES CURRENCY string
    /// or the default sign (§2023:15.68.3 AR3) — injected HERE at bind time so the SPECIAL-NAMES config stays out of
    /// the backend (bound nodes carry complete semantics). Under LOCALE (r5 — the
    /// A.4.9 item-12 claim) NO currency is injected (r3 reads "If neither argument-2 nor the LOCALE keyword is
    /// specified") and the bound node carries the resolved <see cref="BoundIntrinsicCall.Locale"/> plus the
    /// <see cref="BoundIntrinsicCall.LocaleWritten"/> flag — the r4 and r5 arms accept DIFFERENT languages and
    /// the renderer must tell a bare LOCALE from no phrase at all.</summary>
    private BoundExpr BindNumvalCFamily(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        bool isNumvalC = sig.Id == IntrinsicFunction.NumvalC;
        string fmt = isNumvalC ? "§2023:15.68.2" : "§2023:15.94.2";
        // §2023:15.68.2/§2023:15.94.2: ( argument-1 [argument-2 | LOCALE [locale-name-1]] [ANYCASE] ) — a POSITIONAL walk,
        // not an order-free keyword sweep (FMT-15.68.2). Slot 0 is ALWAYS argument-1 and binds
        // as an operand — POSITIONALLY, because the format puts argument-1 there, not because a data item may be
        // named ANYCASE or LOCALE: both are §2023:8.9 RESERVED words from 2002 (reserved-words.json r2002/r2014/r2023)
        // and NEITHER is in the §2023:8.10 context-sensitive table, so from 2002 absent a >>COBOL-WORDS UNDEFINE no data
        // item may carry either name at all; at COBOL-85 §2023:8.9 leaves them free and a DECLARED data item of that name
        // is an operand — KeywordWordOf returns null for it (the words above resolve through CobolWordsMap). ANYCASE is admitted
        // ONCE, after the operands, and nothing may follow it; an order-free sweep would
        // accept NUMVAL-C(ANYCASE WS-A "USD") and a doubled trailing ANYCASE.
        bool anycase = false, localeWritten = false;
        var locale = LocaleRef.Current;
        var operands = new List<BoundOperand>();
        for (int at = 0; at < argCtxs.Count; at++)
        {
            var a = argCtxs[at];
            using var _ = ctx.Edition.At(a);
            if (at > 0 && KeywordWordOf(a) == "ANYCASE")
            {
                if (anycase)
                {
                    ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, $"FUNCTION {sig.Name}: the ANYCASE keyword is repeated "
                        + $"({IntrinsicCitations.Rule(ctx.Edition.Edition, fmt)} — argument-1 [argument-2 | LOCALE [locale-name-1]] [ANYCASE])");
                    return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} format");
                }
                anycase = true;
                // ANYCASE is a 2002 introduction (§2023:15.68.2 / §2023:15.94.2 print it; ISO/IEC 1989:2002 §2002:15.55 / §2002:15.76
                // already did, and §2023:8.9 reserves the word only from 2002): below 2002 it is an ordinary user-defined
                // word, so the keyword is refused by edition like the LOCALE keyword below.
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.NumvalCAnycaseKeyword2002,
                    $"the ANYCASE keyword of FUNCTION {sig.Name}");
                continue;
            }
            if (anycase)
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, $"FUNCTION {sig.Name}: an argument follows ANYCASE, which "
                    + $"the format places last ({IntrinsicCitations.Rule(ctx.Edition.Edition, fmt)})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} format");
            }
            // The LOCALE keyword (§2023:15.68.3 AR5a): optionally followed by a locale-name declared
            // in SPECIAL-NAMES (SR37's family rule → the ONE COBOL1664); absent, LC_MONETARY of the locale
            // current at use. A 2002 introduction with the locale facility — the construct gate answers below.
            if (at > 0 && !localeWritten && KeywordWordOf(a) == "LOCALE")
            {
                localeWritten = true;
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.NumvalCLocalePhrase2002,
                    $"the LOCALE keyword of FUNCTION {sig.Name}");
                if (at + 1 < argCtxs.Count && KeywordWordOf(argCtxs[at + 1]) is { } lname && lname != "ANYCASE")
                {
                    using var name = ctx.Edition.At(argCtxs[at + 1]);
                    var sym = ctx.Data.SpecialNames.ResolveLocaleName(KeywordWordContext(argCtxs[at + 1])!, lname, $"FUNCTION {sig.Name}'s LOCALE {lname}",
                        NumvalCRule(sig, "AR5a") + " — locale-name-1 shall be associated with a locale in the SPECIAL-NAMES paragraph");
                    if (sym is null) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
                    locale = new LocaleRef(sym);
                    at++;
                }
                continue;
            }
            operands.Add(BindArgOperand(a, sig));
        }
        if (localeWritten && operands.Count > 1)
        {
            using var _ = ctx.Edition.On(operands[1]);
            // §2023:15.68.2's bracketed stack: argument-2 and the LOCALE keyword are ALTERNATIVES (§2023:5.2.6.2 — at
            // most one of a bracketed stack may be written).
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, $"FUNCTION {sig.Name}: argument-2 and the LOCALE keyword are "
                + $"alternatives — at most one may be written ({IntrinsicCitations.Rule(ctx.Edition.Edition, fmt)}; "
                + $"{ctx.Edition.Edition.CiteFrom2002("§2002:5.1.5.1", "§2023:5.2.6.2", y2014: "§2014:5.2.5.1")})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} format");
        }
        return NumvalCCall(sig, operands, anycase, locale, localeWritten);
    }

    /// <summary>An argument rule of NUMVAL-C (§2023:15.68.3) as the function written has it: TEST-NUMVAL-C's import of it
    /// (§2023:15.94.3 AR1), or COBOL-2002's own rule for TEST-NUMVAL-C (§2002:15.76.2).</summary>
    private string NumvalCRule(IntrinsicSig sig, string rule) => sig.Id == IntrinsicFunction.NumvalC
        ? IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.68.3 " + rule)
        : EditionInfo.Designated(IntrinsicCitations.Clause(ctx.Edition.Edition, sig.Id, "§2023:15.94.3 AR1 → §2023:15.68.3 " + rule));

    /// <summary>The call of NUMVAL-C or TEST-NUMVAL-C over operands already read, the one tail of the two functions: the count of
    /// the operands, the rules of the currency string, and the currency string of the compilation unit as argument-2 when neither
    /// argument-2 nor the LOCALE keyword is written (§2023:15.68.3 AR2, AR3). <see cref="BindNumvalCFamily"/> reads the operands of
    /// a function-identifier of the program.</summary>
    private BoundExpr NumvalCCall(IntrinsicSig sig, List<BoundOperand> operands, bool anycase, LocaleRef locale, bool localeWritten)
    {
        bool isNumvalC = sig.Id == IntrinsicFunction.NumvalC;
        string fmt = isNumvalC ? "§2023:15.68.2" : "§2023:15.94.2";
        if (operands.Count is < 1 or > 2)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, $"FUNCTION {sig.Name} takes "
                + ctx.Edition.Edition.Choose("argument-1 [argument-2] (§1989:A.2.30.2)",
                    $"argument-1 [argument-2 | LOCALE [locale-name-1]] [ANYCASE] ({IntrinsicCitations.Rule(ctx.Edition.Edition, fmt)})")
                + $"; {operands.Count} operand argument(s) given");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} arity");
        }
        // §2023:15.68.3 AR1 (mirrored onto TEST-NUMVAL-C by §2023:15.94.3 AR1) — argument-1 of CATEGORY alphanumeric or
        // national — is the schema row's CharacterCategory predicate, screened by the tail's CheckArgumentClasses (PhraseCall)
        // with NUMVAL and NUMVAL-F's §2023:15.67.3 / §2023:15.69.3 AR1.
        // §2023:15.68.3 AR2's CONTENT halves for a LITERAL argument-2 (the same-class half rides the schema row;
        // a data item's content is the runtime guard's): at least one non-space character; none of the digits
        // 0-9 or the characters * + - , . ; no CR/DB pair in any case. The characters are named OUTRIGHT —
        // the comma/period ban does not flex with DECIMAL-POINT IS COMMA. ONE copy of the rule, the runtime's
        // (CobolIntrinsics.CurrencyStringViolatesContentRules), asked here of the literal and there of a data item.
        // ⛔ A 2002 RULE: the 1989 module asks of argument-2 only its class (§1989:A.2.30.3 AR4) and makes
        // cs "the string of one or more characters specified by argument-2" (AR1), so below 2002 neither screen runs and
        // a currency string such as "Fr." or "CRC" is scanned as written.
        // ⛔ A 2014 RULE FOR TEST-NUMVAL-C: §2014:15.87.2 AR1 and §2023:15.94.3 AR1 import NUMVAL-C's argument rules
        // whole, so from 2014 the content screen applies to TEST-NUMVAL-C too; §2002:15.76.2 AR2 asks of its argument-2 only the
        // class of argument-1, and the 2002 NUMVAL-C text (§2002:15.55.2 AR2) is the only 2002 text with the content screen.
        bool argumentRulesApply = isNumvalC
            || DialectBehaviors.IsActive(DialectBehavior.TestNumvalCImportsNumvalCArgumentRules, ctx.Edition.Edition.Year);
        bool contentRules = argumentRulesApply
            && DialectBehaviors.IsActive(DialectBehavior.NumvalCCurrencyContentRules, ctx.Edition.Edition.Year);
        return PhraseCall(sig, operands, CurrencyRules)
            with { Anycase = anycase, Locale = locale, LocaleWritten = localeWritten, CurrencyContentUnrestricted = !contentRules };

        // The §2023:15.68.3 AR2/AR3 currency rules, run on the screened operands: the injected currency string is no
        // written argument, so the class screen never sees it.
        void CurrencyRules()
        {
            using var _ = ctx.Edition.On(operands.ElementAtOrDefault(1));
            if (contentRules && operands.Count == 2 && operands[1] is BoundStringLiteral { NoValue: false } curLit
                && CobolIntrinsics.CurrencyStringViolatesContentRules(curLit.Value))
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentClass, $"FUNCTION {sig.Name} argument-2 shall contain at least one "
                    + "non-space character and none of the digits 0-9, the characters '*' '+' '-' ',' '.', or "
                    + "the letter pair CR/DB in any case (" + NumvalCRule(sig, "AR2") + ")");
            if (operands.Count == 1 && !localeWritten)
            {
                // §2023:15.68.3 AR3: "If NEITHER argument-2 NOR THE LOCALE KEYWORD is specified, there shall be only one
                // currency string for the compilation unit, either the default currency sign or a currency string
                // specified in the SPECIAL-NAMES paragraph" — the unit's SoleCurrencyString ("$" with no clause, the
                // one explicitly specified string, NULL past that). Two or more distinct strings make the reference
                // illegal (AR-15.68.3-3 — injecting whichever clause bound last would make
                // NUMVAL-C("#1,234.56") silently return 0 in a '#'-then-'@' unit). Under LOCALE nothing is
                // injected — the currency strings are the locale's (r5b.3).
                // ⛔ r3 is not COBOL-85's rule (the descriptor's No1985Rule): SPECIAL-NAMES admits one CURRENCY SIGN
                // clause there (§1985:VI.4.5.4 GR11), so a unit with two strings has had its second clause refused (COBOL2423), and a
                // second report of the same source would cite a 2023 rule the edition does not have.
                if (ctx.Data.State.Configuration.SoleCurrencyString is { } sole)
                    operands.Add(new BoundStringLiteral(sole));
                else if (ctx.Edition.Edition.NumvalCNeedsOneCurrencyString)
                    ctx.Edition.Error(DiagnosticCatalog.NumvalCAmbiguousCurrency, $"FUNCTION {sig.Name} without "
                        + $"argument-2: the compilation unit specifies {ctx.Data.State.Configuration.ExplicitCurrencyStringCount} distinct "
                        + "currency strings in its SPECIAL-NAMES paragraph; when neither argument-2 nor LOCALE is "
                        + "specified there shall be only one currency string for the compilation unit (" + NumvalCRule(sig, "AR3")
                        + ") — name the currency string as argument-2");
            }
        }
    }

    /// <summary>
    /// Screen every argument's CLASS against the function's ONE argument schema (<see cref="IntrinsicArgumentRules.Verified"/>;
    /// ISO §2023:15.3 argument types).
    /// </summary>
    /// <remarks>
    /// <para>
    /// Rejects under strict conformance and warns under <c>--permissive</c>, matching DA6/<c>COBOL0844</c>,
    /// which settled the same question for §2023:8.8.1.1 arithmetic operands — the leniency is
    /// dialect-gated, never silent.
    /// </para>
    /// <para>
    /// ⚠ Binding CONTINUES after a violation rather than returning a <c>BoundExprError</c>. The argument is
    /// well-formed, its class is merely wrong, so the rest of the call still binds and later rules still report —
    /// which is what lets one compile name every bad argument in a statement instead of the first. Under
    /// <c>--permissive</c> the existing coercion runs unchanged, so the leniency is the existing
    /// behaviour and not a second code path.
    /// </para>
    /// </remarks>
    /// <returns>The positions whose argument is not what the position takes: of a class it excludes, or no data item where it asks for one.</returns>
    private IReadOnlySet<int> CheckArgumentClasses(IntrinsicSig sig, IReadOnlyList<BoundOperand> args)
    {
        // The argument rules are the function's, so an edition that lacks the function has none to ask (kb/Work PB9223).
        if (IntrinsicAvailability.Refuses(sig, ctx.Edition)) return System.Collections.Frozen.FrozenSet<int>.Empty;
        List<(DiagnosticCursor At, string Where, bool Coercible)>? violations = null;
        var refused = ArgumentViolations(sig, args, (where, coercible) => (violations ??= []).Add((ctx.Edition.Cursor, where, coercible)));
        if (violations is null) return refused;
        // --permissive accepts the CALL where it accepts every violation of it; beside one it does not relax, the sentence would promise a
        // compilation that fails (kb/Work PB9224).
        bool accepted = violations.TrueForAll(v => v.Coercible);
        foreach (var (at, where, coercible) in violations)
        {
            using var _ = ctx.Edition.At(at);
            if (!coercible)
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentClass, where);
            else if (ctx.Edition.Permissive)
                ctx.Edition.Warning(DiagnosticCatalog.IntrinsicArgumentClass,
                    $"{where}; accepted under --permissive with the existing coercion");
            else
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentClass,
                    accepted ? $"{where}. --permissive accepts it as a coercion extension" : where);
        }
        return refused;
    }

    /// <summary>Tells <paramref name="report"/> each argument rule the call <paramref name="sig"/>(<paramref name="args"/>) breaks, and
    /// whether the <c>--permissive</c> coercion covers it, with the edition context at the argument that breaks it.</summary>
    /// <returns>As <see cref="CheckArgumentClasses"/>.</returns>
    private IReadOnlySet<int> ArgumentViolations(IntrinsicSig sig, IReadOnlyList<BoundOperand> args, Action<string, bool> report)
    {
        // §2023:15.3's trailing block: "A variable-length group shall be referenced as an
        // argument to a function only when explicitly permitted in the function definition." Exactly TWO
        // definitions permit one — §2023:15.50.4 RV7/r8 (LENGTH) and §2023:15.14.4 RV6/r7 (BYTE-LENGTH) define the
        // variable-length-group value — so every other function rejects one, tested by the
        // §2023:8.5.1.12.1 definition (IsVariableLengthGroup — an ODO group is FIXED-length and stays legal).
        // Placed BEFORE the Verified early-return: a
        // deliberately-unscreened function is unscreened for CLASS, not for this shape rule.
        // An operand is named by the number the general format gives it (ArgSchema.NumberOf), which its place in the list is not
        // where an optional name stands before it.
        var schema = IntrinsicArgumentRules.SchemaOf(sig.Id);
        // Every rule below is of a POSITION in the list as a table(ALL) writes it out (ArgSchema.WrittenOut).
        var written = ArgSchema.WrittenOut(schema, args).ToList();
        if (sig.Id is not (IntrinsicFunction.Length or IntrinsicFunction.ByteLength))
            foreach (var (operand, i) in written)
            {
                using var _ = ctx.Edition.On(operand);
                if (operand is BoundFieldOperand { Place.DescribedItem: { IsGroup: true } g }
                    && IsVariableLengthGroup(g))
                    Report($"FUNCTION {sig.Name} argument-{schema?.NumberOf(i) ?? i + 1} ('{g.DisplayName}') is a variable-length "
                        + "group, which " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3") + " admits only where the function definition explicitly "
                        + "permits it — only LENGTH (" + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.50.4 RV7") + ") and BYTE-LENGTH (" + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.14.4 RV6") + ") do");
            }

        // ⛔ Driven by the SPEC-VERIFIED table, the function's one argument schema (an unaudited per-function hint would declare
        // BYTE-LENGTH "s" where §2023:15.14.3 admits any class, and default an empty row to numeric, rejecting legal programs). A function absent from Verified is not
        // screened, so this can only ever ADD rejections that a cited §15 rule demands. `schema.At(i)` counts OPERANDS: a
        // name position its binder consumed (an ordering-name, a locale-name) is no operand.
        var refusedPositions = new HashSet<int>();
        if (schema is null) return refusedPositions;

        // PER-POSITION. `schema.At(i)` is null for a position the clause does not describe —
        // UNSCREENED, never screened by whatever the previous position declared, which is exactly the mistake a
        // one-kind-per-function table forced on FIND-STRING and the FORMATTED-* family.
        foreach (var (operand, i) in written)
        {
            if (schema.At(i) is not { } rule) continue;
            using var _ = ctx.Edition.On(operand);
            // "Argument-N shall not be a zero-length literal" — a LENGTH rule, not a class one,
            // so it is tested beside the class rule rather than through it. SIX §15 clauses state it (NATIONAL-OF's, MAX, MIN, ORD-MAX,
            // ORD-MIN and STANDARD-COMPARE) from COBOL-2014 on. The earlier editions have no zero-length literal, which COBOL0900 says of the literal itself.
            // ⚠ THE TEST IS ON THE LITERAL, NOT ON THE LENGTH. A zero-length ITEM is legal in every one of these
            // positions — the clauses each say "zero-length LITERAL" — so screening on width would reject legal
            // source, which would turn conforming programs away.
            if (ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ZeroLengthLiteral2014) && rule.NoZeroLengthClause is { } zlClause && operand is BoundStringLiteral { IsZeroLength: true })
                Report($"FUNCTION {sig.Name} argument-{schema.NumberOf(i)} is a zero-length literal, which {EditionInfo.Designated(IntrinsicCitations.ClauseSince2002(ctx.Edition.Edition, sig.Id, zlClause))} "
                    + "does not admit");
            // The position's OTHER predicates — width, operand shape, the strong-type exclusion —
            // each its own rule with its own clause; the class kind below is the last of them, not the only one.
            // A "shall be a data item" violation is about the operand's SHAPE (a literal or an expression written where
            // an item is required), which no --permissive coercion relaxes: it stays an error
            // (§2023:15.48.3 AR3); IntrinsicArgumentRules.IsCoercible says which predicates are.
            // A predicate is asked only at an edition whose rule states it (ArgPredicate.Since).
            // An operand that is not the DATA ITEM its position requires (a literal, a figurative, an expression) is one
            // mistake, whatever its class: the shape diagnostic is its one report, and the class is not asked of it
            // (`FUNCTION TRIM(5)` is refused once, by §2023:15.96.3 AR1's "data item", not again for class numeric).
            // A length rule measures characters, and an operand of a class the position refuses holds none the rule could count
            // ("shall be of class alphabetic, alphanumeric, or national and shall be at least one character position in length",
            // §2023:15.57.3 AR1): the class diagnostic is that operand's one report (kb/Work PB7989).
            string? classViolation = IntrinsicArgumentRules.Violation(rule, operand, ctx.Edition.Edition, ctx.Options.Arithmetic, sig.Id);
            bool notADataItem = false;
            foreach (var p in rule.Predicates)
                if (p.AppliesAt(ctx.Edition.Edition.Year)
                    && (classViolation is null || p.Kind is not (ArgPredicateKind.MinWidth or ArgPredicateKind.ExactWidth))
                    && IntrinsicArgumentRules.PredicateViolation(p, operand, KnownWidth(operand), ctx.Edition.Edition, sig.Id) is { } pWhy)
                {
                    bool coercible = IntrinsicArgumentRules.IsCoercible(p, rule, operand);
                    Emit($"FUNCTION {sig.Name} argument-{schema.NumberOf(i)} {pWhy}", coercible);
                    notADataItem |= p.Kind is ArgPredicateKind.DataItemOnly
                        || (!coercible && p.Kind is (ArgPredicateKind.DataItemOrLiteralOnly or ArgPredicateKind.IntegerDataItemOrLiteralOnly));
                }
            if (notADataItem) { refusedPositions.Add(i); continue; }
            if (classViolation is not { } why) continue;
            refusedPositions.Add(i);
            ReportClass($"FUNCTION {sig.Name} argument-{schema.NumberOf(i)} {why} ({IntrinsicCitations.Clause(ctx.Edition.Edition, sig.Id, rule.Clause)})", operand,
                // A date and time format is read when the program is compiled, so no coercion gives it another class.
                isRead: i == 0 && DateTimeFormatArgument.Of(sig.Id) is not null);
        }

        // CROSS-ARGUMENT — §2023:15.59.3 AR2 and its siblings, which no per-position check can see.
        if (IntrinsicArgumentRules.CrossViolation(schema, written, refusedPositions, ctx.Edition.Edition, sig.Id) is ({ } disagreeing, { } cross))
            using (ctx.Edition.On(disagreeing))
                Report($"FUNCTION {sig.Name} {cross}");

        // CONCAT's USAGE halves: §2023:15.18.3 AR2 "If any argument is usage national, all arguments
        // shall be usage national, otherwise all arguments shall be usage display", and r3 "If argument-1 or
        // argument-2 is numeric, it shall be usage display or national and shall be an unsigned integer" — the
        // StaticUsageOf axis (the same shared reader the BASECONVERT/CONVERT screens ride), which a class kind
        // structurally cannot carry. Static shapes only; a runtime-shaped operand (a group, a figurative) fails open.
        if (sig.Id == IntrinsicFunction.Concat) CheckConcatArgs(written, (where, operand) =>
        {
            if (!written.Exists(w => refusedPositions.Contains(w.Position) && ReferenceEquals(w.Operand, operand))) ReportClass(where, operand);
        });

        // ⛔ The --permissive coercion exists only for an operand that HOLDS CHARACTERS to coerce: an item of class
        // pointer or object holds a reference (§2023:8.5.2.1 Table 2), so there is nothing to render or decode and the
        // class violation stays an error — the same IsDigitDecodable question the §2023:8.8.1.1 operand screen asks
        // (ArithmeticExpressionBinder). Otherwise `BASECONVERT("1A" P 10)` / `ABS(P)` under --permissive would warn, then die in
        // Roslyn (CS1503: ManagedPointer to Int128).
        void ReportClass(string where, BoundOperand operand, bool isRead = false) =>
            Emit(where, !isRead && IntrinsicArgumentRules.IsDigitDecodable(operand));

        void Report(string where) => Emit(where, coercible: true);

        void Emit(string where, bool coercible) => report(where, coercible);

        return refusedPositions;
    }

    /// <summary>§2023:15.18.3 AR2/r3 for CONCAT — see the call site in <see cref="CheckArgumentClasses"/>.
    /// r2: one usage family for the whole list (national, else display) — a COMP/PACKED/BINARY argument is neither,
    /// and a display+national mixture is the disagreement. r3: a NUMERIC argument (class numeric — a numeric item
    /// or numeric literal) shall be usage display or national AND an unsigned integer: a signed or scaled numeric
    /// item, and a signed or fractional numeric literal, are rejected. Each violation is reported with its operand, so
    /// the --permissive coercion is offered only for an operand that holds characters (a pointer or object argument
    /// stays an error whose text does not advertise --permissive; <c>ReportClass</c>).</summary>
    private void CheckConcatArgs(IReadOnlyList<(BoundOperand Operand, int Position)> args, Action<string, BoundOperand> report)
    {
        bool anyNational = args.Any(a => IntrinsicArgumentRules.StaticUsageOf(a.Operand) is Usage.National);
        foreach (var (a, i) in args)
        {
            using var _ = ctx.Edition.On(a);
            // r3 for a NUMERIC FUNCTION argument: the function's returned value is the numeric
            // argument, and §2023:8.4.3.2.3 SR11/SR12 bar every numeric function and every integer function but the
            // integer form of ABS from a position that requires an unsigned integer. The ABS form is legal and
            // renders as its digits (IntrinsicRenderer.StrArgVisitor's numeric-function arm).
            if (IntrinsicArgumentRules.NumericFunctionResult(a) is not null)
            {
                if (IntrinsicArgumentRules.UnsignedIntegerViolation(a, ctx.Edition.Edition) is { } fnWhy)
                    report($"FUNCTION CONCAT argument-{i + 1} {fnWhy}; " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR3") + " requires a numeric argument "
                        + "to be an unsigned integer", a);
                continue;
            }
            // r3 first: a numeric argument's own usage/sign/scale conditions.
            // A COUNTER REGISTER is a numeric item too, unsigned and integral, of the usage its description gives
            // (AlgebraicRanges.CounterRegisterUsage): LINAGE-COUNTER display, LINE-/PAGE-COUNTER binary.
            (Usage Usage, bool Signed, int Scale)? numeric = a switch
            {
                BoundFieldOperand { Place.DescribedItem: { IsGroup: false, Pic: { Category: PicCategory.Numeric } np } }
                    => (np.Usage, np.Signed, np.Scale),
                BoundComputedOperand { Expr: var register } when AlgebraicRanges.CounterRegisterUsage(register) is { } registerUsage
                    => (registerUsage, false, 0),
                _ => null,
            };
            if (numeric is { Usage: var nUsage, Signed: var nSigned, Scale: var nScale })
            {
                if (nUsage is not (Usage.Display or Usage.National))
                {
                    report($"FUNCTION CONCAT argument-{i + 1} is a numeric item of usage {nUsage}; " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR3") + " "
                        + "requires a numeric argument to be usage display or national", a);
                    continue;
                }
                // An integer BY VALUE, not by spelling: a P-scaled item (PIC 99P, scale below 0) holds an
                // integer, so this is the one question NumericLanes.IsIntegerByValue asks of a fixed-point description's scale.
                if (nSigned || !NumericLanes.IsIntegerByValue(NumericLane.Scaled, nScale))
                {
                    report($"FUNCTION CONCAT argument-{i + 1} is a {(nSigned ? "signed" : "non-integer")} numeric item; "
                        + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR3") + " requires a numeric argument to be an unsigned integer", a);
                    continue;
                }
                // A numeric DISPLAY or NATIONAL item satisfies r3 and goes on to r2's usage family below, like any other argument.
            }
            if (a is BoundNumericLiteral nl)
            {
                if (!NumericLiteral.IsUnsignedForm(nl.Text) || !NumericLiteral.IsIntegerLiteralForm(nl.Text))
                {
                    report($"FUNCTION CONCAT argument-{i + 1} is the numeric literal {nl.Text}; " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR3") + " "
                        + "requires a numeric argument to be an unsigned integer", a);
                    continue;
                }
                // An unsigned integer literal satisfies r3 and goes on to r2's usage family below: a numeric literal's implied
                // usage is DISPLAY (ISO §2023:9.3.6 GRL4.3, "the implied usage is DISPLAY"), so it is refused
                // beside a national argument like a numeric display item.
            }
            // r2: the usage family.
            if ((a is BoundNumericLiteral ? Usage.Display : IntrinsicArgumentRules.StaticUsageOf(a)) is not { } u) continue;   // fail open
            if (u is not (Usage.Display or Usage.National))
                report($"FUNCTION CONCAT argument-{i + 1} is of usage {u}; " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR2") + " requires every argument "
                    + "to be usage national or every argument to be usage display", a);
            else if (anyNational && u is Usage.Display)
                report($"FUNCTION CONCAT argument-{i + 1} is usage display while another argument is usage national; "
                    + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR2") + " — if any argument is usage national, all arguments shall be usage national", a);
        }
    }

    /// <summary>An operand whose comparison/result category is alphanumeric (drives MAX/MIN resolution): a string
    /// literal, an alphanumeric/edited/group item, or a nested alphanumeric-result intrinsic.</summary>
    private static bool IsStringOperand(BoundOperand op) => op switch
    {
        BoundStringLiteral => true,
        // National/boolean operands participate through the char pipeline (MAX/MIN over national compares
        // ordinal per D-N3); a nested intrinsic with a string-class result (alphanumeric OR national —
        // NATIONAL-OF/CONVERT-to-NAT) is a string operand likewise. ⛔ The FIELD arm reads the ONE classifier so the BODY choice and UniformArgumentType's TYPE resolution can never split on a
        // shape again: a group takes its §2023:8.5.2.1 category (an alphanumeric group alphanumeric, a national group
        // national, a bit group boolean), and a ref-mod view takes GR6's rewrites —
        // the pre-7b split crashed MAX(G1 G2) at run time ("no numeric render recipe").
        BoundFieldOperand => OperandCategory(op) is PicCategory.Alphanumeric or PicCategory.NumericEdited
            or PicCategory.National or PicCategory.Boolean,
        // A nested intrinsic with a STRING-class result — alphanumeric, national OR boolean (§2023:15.2 types 1/2/4; the
        // boolean image is its '0'/'1' string, D-B1) — is a string operand.
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } } => true,
        // A figurative whose ONLY reading is a character value — SPACE, QUOTE, HIGH-VALUE, LOW-VALUE (§2023:8.3.3.6.4
        // GR5–GR8) — is a string operand exactly as a one-character alphanumeric literal is. ZERO is excluded by
        // the neutrality test rather than by name, so the §2023:8.3.3.6.4 table stays written down once.
        BoundFigurative => !IsClassNeutralOperand(op),
        // ALL "literal" is an alphanumeric literal repeated (§2023:8.3.3.6.4 GR9); never numeric (§2023:8.3.3.6.3 SR1a).
        BoundAllLiteral => true,
        _ => false,
    };

    /// <summary>Can this operand present a NUMERIC class and a character one both — i.e. does it take its class
    /// from the context rather than bringing one (§2023:8.3.3.6.4 GR4)? True for the figurative ZERO and nothing else
    /// the binder can build today.</summary>
    /// <remarks>Derived from <see cref="IntrinsicArgumentRules.CandidateClasses"/> rather than testing
    /// <c>Kind == 'Z'</c>, so the §2023:8.3.3.6.4 GR1/GR4–GR8 reading lives in ONE table and a change there cannot
    /// leave this dispatch behind (<c>feedback_one_rule_one_place</c>).</remarks>
    private static bool IsClassNeutralOperand(BoundOperand op) =>
        IntrinsicArgumentRules.CandidateClasses(op) is { Length: > 1 } candidates
        && candidates.Contains(CobolClass.Numeric);

    /// <summary>⛔ FUNCTION LENGTH (§2023:15.50.4) AND FUNCTION BYTE-LENGTH (§2023:15.14.4) ARE ONE FOLD: which
    /// argument shapes fold at compile time, which route to the run-time body and how an inadmissible argument is reported is one
    /// rule with two units, positions (<paramref name="bytes"/> false) and bytes (true). A repair to an arm applies to both units. An arm asks the unit only where the count
    /// differs; the literal admission is the one per-function rule (§2023:15.50.3 AR1 admits a boolean literal, §2023:15.14.3 AR1
    /// does not).
    /// <para>LENGTH: the argument's length in character positions. A literal or a
    /// fixed-size item folds to its compile-time size — <c>DataItem.ImageWidth</c> IS the character-position
    /// count (digits + a separate-sign position for numerics, §2023:13.18.52; PICTURE length otherwise; the leaf-sum
    /// for groups; P positions occupy none). A nested string-function argument keeps a RUNTIME <c>.Length</c>
    /// over its rendered fixed-width image (the image length IS the count — equivalent to the legacy's
    /// length-recursion). Reference-modified and occurs-depending arguments have RUNTIME lengths (§2023:15.50.4
    /// rules 4/7) — staged loud by name until a consumer exists (none in the NIST corpus; loud-failure §1.4).</para>
    /// <para>BYTE-LENGTH (§2023:15.14.4 RV1): the same shapes counted in BYTES (D7): an alphanumeric literal is 1 byte per
    /// character, a national literal 2 (D-N1), a fixed data item its <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> (the pinned per-usage
    /// widths), and the run-time shapes take the run-time body, whose ByteLength arm counts bytes.</para></summary>
    private BoundExpr BindLengthFold(IntrinsicSig sig, List<BoundOperand> args, bool bytes) => args[0] switch
    {
        // A zero-length literal has length ZERO (§2023:8.5.4 — "a data item or a literal whose … length at runtime is
        // zero"; §2023:15.50.4 RV2/r3 count its positions, §2023:15.14.4 RV1 its bytes): there is no Math.Max(1, …) clamp,
        // so `""` and `N""` answer 0 (RV-15.50.4-2, RV-15.14.4-1).
        BoundStringLiteral s when !bytes => new BoundNumLiteral(s.Value.Length.ToString()),
        BoundStringLiteral { Category: PicCategory.National } s => new BoundNumLiteral((PicInfo.BytesPerPositionOf(Usage.National) * s.Value.Length).ToString()),
        BoundStringLiteral { Category: PicCategory.Alphanumeric } s => new BoundNumLiteral(s.Value.Length.ToString()),
        // A BYTE-LENGTH literal of any OTHER class — in practice a BOOLEAN literal. §2023:15.14.3 AR1 admits "an alphanumeric or
        // national literal" and stops there, where §2023:15.50.3 AR1 admits "an alphanumeric, national, or BOOLEAN literal": the one
        // admission the two functions do not share.
        BoundStringLiteral => InadmissibleArgument(sig,
            $"is a literal of a class {ArgumentClause(sig, "§2023:15.14.3 AR1")} does not admit — it takes an alphanumeric or national literal "
            + "(a boolean literal is admissible to FUNCTION LENGTH, " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.50.3 AR1") + ", but not here)", ArgumentClause(sig, "§2023:15.14.3 AR1")),
        // ⛔ A REFERENCE-MODIFIED ARGUMENT IS LEGAL AND ITS LENGTH IS THE RUNTIME CHANNEL'S ANSWER. §2023:15.50.3 AR1 admits "a data item of any class or category", and §2023:8.4.3.3.3 SR5 makes a
        // reference-modified item a data item — so `FUNCTION LENGTH(WS-NAME(1:5))` is conforming source. Binding it to a BoundExprError would COMPILE CLEAN and throw NotImplementedCobolFeatureException at RUN
        // TIME (a wrong-stage failure).
        // No new machinery is needed. `IntrinsicRenderer`'s Length arm renders its argument through the ONE
        // string channel, and a ref-modified place renders as the SUBSTRING — so the runtime `.Length` over that
        // image IS §2023:15.50.4's character-position count, for the literal `(1:5)` form and the runtime `(I:L)` form
        // alike, and the omitted-length `(I:)` form comes out right because the substring already ends where the
        // item does.
        BoundFieldOperand { Place: RefModPlace } => new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic },
        // ⛔ A GROUP WHOSE LENGTH IS A RUNTIME VALUE — an OCCURS DEPENDING table beneath it (§2023:15.50.4 RV4b),
        // dynamic-length elementary items or dynamic-capacity tables beneath it (r7, the §2023:8.5.1.12.1
        // variable-length group), in any combination — is ONE arm and ONE builder (RV-15.50.4-4 /
        // RV-15.14.4-6 / RV-15.14.4-2), so a dynamic-length leaf sitting BESIDE the table is counted with it (separate arms would under-count with no
        // diagnostic). The builder derives every subordinate's place from the group's own path, so a subscripted
        // group works too, and names the ONE shape it will not sum (a runtime-length item INSIDE a table
        // element — a per-occurrence loop) instead of miscounting it.
        BoundFieldOperand g when g.Place.Item.IsGroup && HasRuntimeLength(g.Place.Item) =>
            VariableLengthGroupSum(sig, g, bytes),
        // An ANY LENGTH item's length exists only at RUNTIME (ISO §2023:13.18.2.4 GR1 — n = the length of the
        // corresponding argument): never the compile-time fold, always the runtime .Length over the carrier
        // (the same BoundIntrinsicCall channel a nested string-function argument uses).
        BoundFieldOperand { Place.Item.IsAnyLength: true } =>
            new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic },
        // A DYNAMIC LENGTH item's LENGTH is its CURRENT length in BYTES (ISO §2023:15.50.4 RV6 — unlike the
        // character-position count of rules 2/3), never a compile-time fold. A PIC X item has one byte per character
        // position, so the runtime .Length over the native string is the answer (the ANY LENGTH channel); a PIC N
        // (national) item has 2 (D-N1), read from the storage channel.
        // BYTE-LENGTH's run-time body (the renderer's ByteLength arm) counts the storage bytes already (§2023:15.14.4 RV5), so only
        // LENGTH asks the doubling.
        BoundFieldOperand { Place.Item: { IsDynamicLength: true, Pic.Usage: Usage.National } } =>
            new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic, LengthInBytes = !bytes },
        BoundFieldOperand { Place.Item.IsDynamicLength: true } =>
            new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic },
        // ⛔ §2023:15.50.4 RV1 — AN ELEMENTARY BOOLEAN ITEM'S LENGTH IS IN BOOLEAN POSITIONS, NOT IN THE CHARACTER
        // POSITIONS IT OCCUPIES: "If argument-1 is a bit group item, an elementary boolean data item, a boolean
        // literal, or a type declaration for a boolean item, the returned value is an integer equal to the length
        // of argument-1 in boolean positions." The generic fold below reads ImageWidth, and for a USAGE BIT item
        // that is ceil(n/8) — its OCCUPANCY (design D19) — so `PIC 1(8) USAGE BIT` would fold
        // to 1 instead of 8.
        // ⚠ Boolean positions and occupied positions differ for a bit item, so r1 and r3 are two rules and r1 needs its own arm.
        // Both usages come here: a DISPLAY-form boolean item (§2023:13.18.60.3 SR13(b)) is equally "an elementary
        // boolean data item", and for it the answer is unchanged because occupancy IS the boolean-position count.
        // BYTE-LENGTH counts the bytes the item occupies (§2023:15.14.4 RV1), the fixed fold below.
        BoundFieldOperand { Place.Item: { IsElementary: true, Pic.Category: PicCategory.Boolean } b } when !bytes =>
            new BoundNumLiteral(b.Pic!.Length.ToString()),
        // The fixed fold — LengthPositions (RV-15.50.4-3): §2023:15.50.4 RV2 gives an elementary
        // usage-national item its NATIONAL positions; r3 gives everything else — an alphanumeric group, a
        // DISPLAY leaf, a COMP/PACKED leaf, an INDEX/POINTER/COMP-1/COMP-2 carrier — its length "in alphanumeric
        // character positions", which under the 1-byte-per-position model IS its byte width. The former
        // Math.Max(1, ImageWidth) answered 1 for every carrier (a POINTER is 8) and undercounted a group holding a
        // national or carrier child (X(3)+N(2) is 7, not 5).
        BoundFieldOperand f => new BoundNumLiteral((bytes ? f.Place.Item.ByteWidth : ItemLength.Positions(f.Place.Item)).ToString()),
        // A FUNCTION-IDENTIFIER IS THE DATA ITEM ITS §2023:15.2 TYPE DESCRIBES, WHATEVER THAT TYPE IS:
        // §2023:15.50.3 AR1's "a data item of any class or category" admits it (§2023:8.4.3.2.1). The arm covers every result type, not only the
        // three string types, so an integer, numeric or index result does not fall to the catch-all below, which
        // calls it "a numeric literal".
        // ⛔ ASKED OF THE BINDER'S STATEMENT, NEVER THE TREE'S SHAPE: the expression binder drops grouping
        // parentheses, so `(FUNCTION ABS(N))` - an arithmetic expression (§2023:8.8.1.1), no data item - binds to the same call the sole
        // function does, and a tree-shape arm would admit it (and the boolean `(FUNCTION BOOLEAN-OF-INTEGER(5 4))`, a boolean expression
        // enclosed in parentheses, §2023:8.8.2) where `(X9)` and `(FUNCTION TRIM(X9))` are refused. FunctionValue is set through
        // OperandOf only for a function written unparenthesized (IsSoleFunctionIdentifier), whatever tree the call lowered to: the BoundBinary a
        // variable-length group's LENGTH lowers to is a function-identifier too, and its temporary is the run-time LENGTH's.
        BoundComputedOperand { FunctionValue: true } or BoundNumericLiteral { FunctionValue: true } =>
            FunctionResultLength(sig, args, bytes),
        // An ADDRESS-IDENTIFIER creates "a unique data item of class pointer" (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1), so
        // r1's "a data item of any class or category" admits it, and its length is the pointer item's r3 length —
        // the same carrier width a USAGE POINTER / PROGRAM-POINTER item folds to above.
        BoundAddressOperand => new BoundNumLiteral(DataItemLayout.PointerByteWidth.ToString(System.Globalization.CultureInfo.InvariantCulture)),
        // ⛔ A FIGURATIVE CONSTANT IS A LEGAL LENGTH ARGUMENT, AND THE ARM BELOW REFUSES ONLY THE
        // NUMERIC LITERAL. One arm standing for TWO rules would enforce neither:
        // §2023:15.50.3 AR1 restricts a LITERAL argument to "an alphanumeric, national, or boolean literal", which
        // excludes a NUMERIC literal — but says nothing about figurative constants, and §2023:8.3.3.6.3 SR1 admits one
        // "whenever 'literal' appears in a format" except where the literal is restricted to NUMERIC (a) or a
        // syntax rule prohibits it (b). Neither exception applies, and §2023:8.3.3.6.4 GR1 makes SPACE/QUOTE an
        // ALPHANUMERIC character value here — precisely what r1 permits. So `FUNCTION LENGTH(SPACE)` is legal.
        // The length is §2023:8.3.3.6.4 GR3's, the "length not specified by the context" case that a bare argument is:
        //   (b) a figurative other than ALL literal-1 is ONE character;
        //   (c) otherwise, the length of literal-1.
        // Both are compile-time constants, so they fold exactly like the literal arm above rather than reaching
        // the runtime channel.
        BoundFigurative => new BoundNumLiteral("1"),                                     // §2023:8.3.3.6.4 GR3b
        BoundAllLiteral a => new BoundNumLiteral(a.Literal.Length.ToString()),           // §2023:8.3.3.6.4 GR3c
        // A COUNTER REGISTER (LINAGE-/LINE-/PAGE-COUNTER) is a DATA ITEM — "a temporary unsigned integer data item"
        // (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1) — so §2023:15.50.3 AR1's "a data item of any class or category" admits it;
        // it does not fall to the default arm below, which would refuse it as "a numeric literal". Its
        // length is that of its implicit description (docs/CONFORMANCE.md, "the counter registers' declared
        // description"): d positions for LINAGE-COUNTER's PIC 9(d) USAGE DISPLAY item, the 4 bytes of a 32-bit
        // binary integer for LINE-/PAGE-COUNTER — AlgebraicRanges.CounterRegisterByteLength.
        BoundComputedOperand { CounterRegisterValue: true, Expr: var reg } when AlgebraicRanges.CounterRegisterByteLength(reg) is { } regBytes =>
            new BoundNumLiteral(regBytes.ToString(System.Globalization.CultureInfo.InvariantCulture)),
        // An argument that already failed to bind (a nested call the binder rejected) is already loud — no
        // second, misattributed report ("is a numeric literal") on top of it.
        // The function's type is Integer whatever it is given, so the call stays one: only an operand WiseOwl COBOL has not built is carried.
        BoundOperandError { IsUnbuilt: true } e => BoundFailure.Carry<BoundExprError>(e.Feature, e.IsUnbuilt),
        BoundOperandError or BoundComputedOperand { Expr: BoundExprError { IsUnbuilt: false } } =>
            new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic },
        // A NUMERIC literal is still not a valid LENGTH argument — §2023:15.50.3 AR1 admits only "an alphanumeric,
        // national, or boolean literal" (a numeric *data item* is allowed as "a data item of any class or
        // category", handled by the BoundFieldOperand arm above).
        // A boolean EXPRESSION (a B-operator argument) is neither an identifier nor a literal —
        // §2023:15.50.3 AR1 admits an item, a literal, a based entry or a type-name; name what was written, never
        // "a numeric literal".
        BoundBoolOperand when bytes => InadmissibleArgument(sig,
            $"is a boolean expression, which {ArgumentClause(sig, "§2023:15.14.3 AR1")} does not admit — it takes an alphanumeric or national "
            + "LITERAL, a based entry, a type-name, or a DATA ITEM of any class", ArgumentClause(sig, "§2023:15.14.3 AR1")),
        BoundBoolOperand => InadmissibleArgument(sig,
            $"is a boolean expression, which {ArgumentClause(sig, "§2023:15.50.3 AR1")} does not admit — it takes an alphanumeric, national or "
            + "boolean LITERAL, a based entry, a type-name, or a DATA ITEM of any class (write the expression's "
            + "result to a boolean item and take its LENGTH)", ArgumentClause(sig, "§2023:15.50.3 AR1")),
        _ when bytes => InadmissibleArgument(sig,
            $"is {WrittenForm(args[0])}, which {ArgumentClause(sig, "§2023:15.14.3 AR1")} does not admit — it takes an alphanumeric or national "
            + "literal, a based entry, a type-name, or a DATA ITEM of any class (a numeric ITEM is fine)",
            ArgumentClause(sig, "§2023:15.14.3 AR1")),
        _ => InadmissibleArgument(sig,
            $"is {WrittenForm(args[0])}, which {ArgumentClause(sig, "§2023:15.50.3 AR1")} does not admit — it takes "
            + ctx.Edition.Edition.Choose("a nonnumeric literal or a data item of any class or category (a numeric ITEM is fine)",
                "an alphanumeric, national or boolean literal, a based entry, a type-name, or a DATA ITEM of any class (a numeric ITEM is fine)"),
            ArgumentClause(sig, "§2023:15.50.3 AR1")),
    };

    /// <summary>What a LENGTH / BYTE-LENGTH argument that reached the catch-all WAS, in the words the diagnostic
    /// names it with — the catch-all names each shape it receives instead of saying "a numeric literal" for all of them, so an arithmetic
    /// expression (<c>FUNCTION LENGTH(A + B)</c>) draws no message about a literal nobody wrote.
    /// Only these shapes can get there: every data item, counter register, figurative, ALL literal, boolean expression and
    /// string literal has an arm above, and so does every function-identifier the length folds measure. A parenthesized
    /// function, <c>(FUNCTION ABS(N))</c>, or counter register, <c>(LINAGE-COUNTER)</c>, is the arithmetic expression it is written
    /// as and, when the function returns a boolean, the boolean expression (§2023:8.8.2) - never the function-identifier or the data item.
    /// Every function-identifier has an arm, the <see cref="BoundBinary"/> of a variable-length group's own
    /// LENGTH included, so none reaches here.</summary>
    private static string WrittenForm(BoundOperand arg) => arg switch
    {
        BoundNumericLiteral { FunctionValue: false } => "a numeric literal",
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Boolean } } => "a boolean expression",
        _ => "an arithmetic expression",
    };

    /// <summary>⛔ THE ONE ARM FOR A FUNCTION-IDENTIFIER ARGUMENT OF LENGTH AND BYTE-LENGTH. §2023:8.4.3.2.1:
    /// "A function-identifier references the unique data item that results from the evaluation of a function", and
    /// §2023:15.4 places the returned value in "a temporary elementary data item" of the §2023:15.2 type's class and category —
    /// so §2023:15.50.3 AR1 / §2023:15.14.3 AR1's "a data item of any class or category" admits EVERY function result, and its
    /// length is that item's, by the type:
    /// <list type="bullet">
    /// <item>ALPHANUMERIC (§2023:15.2 GR1, implicit usage display), NATIONAL (item 3, implicit usage national) and
    /// BOOLEAN (item 2, implicit usage bit): a RUNTIME length — the result's string image. LENGTH counts its
    /// positions (§2023:15.50.4 RV1 boolean positions, r2 national positions, r3 alphanumeric positions); BYTE-LENGTH counts
    /// its bytes, which the renderer's ByteLength arm turns into 1 per alphanumeric position, 2 per national position
    /// (D-N1) and ceil(positions / 8) per boolean (§2023:15.14.4 RV4 — the item "does not occupy an integral number of
    /// bytes").</item>
    /// <item>INTEGER (item 5), NUMERIC (item 4): a RUNTIME length too — the bytes of the §2023:15.4 temporary
    /// (<c>FunctionValueField.ByteLength</c>, rendered through <c>FunctionDeviceText.Field</c>). §2023:15.4.1 leaves "the
    /// characteristics and representation of the returned value" to the implementor under native arithmetic, so the
    /// precedence of CLAUDE.md rule 1 gives them to GnuCOBOL 3.2.0, and the temporary is ONE item that DISPLAY shows and LENGTH
    /// measures: a copy of the argument ABS, MAX, MIN, an odd MEDIAN and a single MEAN return, a fixed-width integer
    /// (DATE-OF-INTEGER, DAY-OF-INTEGER), or the item the value describes (a 4-byte or 8-byte binary item, or its DISPLAY digits).
    /// So <c>FUNCTION LENGTH(FUNCTION ABS(S))</c> is the size of S, not a fixed S9(30) for every
    /// numeric function (docs/CONFORMANCE.md DOC-A.1-92). Its length is §2023:15.50.4 RV3's alphanumeric
    /// positions / §2023:15.14.4 RV1's bytes, the same number for a non-national item.</item>
    /// <item>INDEX (item 6): a class-index item (§2023:8.5.2.8 GR2), whose length is the index carrier's — the same
    /// <see cref="PicInfo.IndexItem"/> a USAGE INDEX data item has.</item>
    /// </list></summary>
    /// <remarks>The argument is a <see cref="BoundComputedOperand"/> over the call (or over the <see cref="BoundBinary"/> sum of a
    /// variable-length group's LENGTH), or the literal the binder FOLDED a
    /// constant function to (<see cref="BoundNumericLiteral.FunctionValue"/> — <c>FUNCTION LENGTH(FUNCTION LENGTH(X))</c>);
    /// the fold's value is an integer or numeric one, so it takes the numeric arm: a folded literal is the numeric
    /// literal's own field (<c>FunctionDeviceText.Field</c>).</remarks>
    private BoundExpr FunctionResultLength(IntrinsicSig sig, List<BoundOperand> args, bool bytes)
    {
        // An INDEX result is the index carrier, a compile-time constant. Every other result, string or numeric, is measured at run time.
        if (args[0] is BoundComputedOperand { Expr: BoundIntrinsicCall fn } && fn.ResultType is IntrinsicType.Index)
        {
            var item = new DataItem { Level = 1, CobolName = "__FN-RESULT", ClrName = "__fnResult", Pic = PicInfo.IndexItem };
            return new BoundNumLiteral((bytes ? item.ByteWidth : ItemLength.Positions(item)).ToString());
        }
        return new BoundIntrinsicCall(sig, args, PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic };   // the renderer measures the result image (string) or the temporary (FunctionDeviceText)
    }

    /// <summary>A bare-word argument that names a TYPE (§2023:15.50.3 AR1 / §2023:15.14.3 AR1: "… a based entry, a type-name,
    /// or a data item of any class or category") — a level-1 TYPEDEF's type-name is the symbol table's (<c>NameClass.TypeName</c>), off the
    /// data-name namespace, so <c>BindArgOperand</c> would report it undefined (AR-15.50.3-1 /
    /// AR-15.14.3-1). Returns the type's template item, or null when the word is not a type-name. An own data-name
    /// of the same spelling cannot exist beside an own type-name (one user-word namespace); but a data-name VISIBLE
    /// here wins over an INHERITED global type-name (§2023:8.4.6.2.1 3 a — a name declared in the referencing element is
    /// the one referenced), which is why the guard resolves the data-name first — in the statement's
    /// scope, so inside a METHOD its own declarations of either kind come first (§2023:11.7.4 GR5).</summary>
    private DataItem? TypeNameArgument(Core.FunctionArgumentContext a) =>
        KeywordWordOf(a) is { } w && a.fnArgPhraseWord() is null && !ctx.Symbols.TryResolveUnqualified(w, ctx.ActiveScope)
            && ctx.Symbols.Identify(KeywordWordContext(a)!, NameClasses.TypeName, report: true) is { Symbol: var t } ? t : null;

    /// <summary>
    /// FUNCTION LENGTH (§2023:15.50.2) — argument-1 plus the optional PHYSICAL keyword.
    /// </summary>
    /// <remarks>
    /// <para>⛔ <b>PHYSICAL IS A KEYWORD, NOT AN ARGUMENT</b>, and the generic argument path would count it as one:
    /// `FUNCTION LENGTH(WS-G PHYSICAL)` — conforming source — would be rejected with "COBOL1504: FUNCTION LENGTH
    /// takes 1 argument(s); 2 given". Consumed here exactly as ANYCASE is for the NUMVAL-C
    /// family, so no grammar change is needed: a bare word already parses as an argument context.</para>
    /// <para>⚖ <b>WHAT IT RETURNS IS AN IMPLEMENTOR DETERMINATION, AND §2023:15.50.4 RV8 IS THE ONE THAT MAKES IT
    /// SMALL.</b> r8's closing sentence: <i>"If argument-1 is physically located where it is defined, LENGTH
    /// returns the same value that would be returned had the PHYSICAL argument not been specified."</i> WiseOwl COBOL
    /// determines that a variable-length group IS physically located where it is defined: the rule asks about argument-1,
    /// the group, whose storage is the record its description entry defines. Its dynamic-capacity tables and dynamic-length
    /// items hold their content outside the record (A.1 item 61), which moves them and not the group, and r7 counts them at
    /// their current capacity and length. So PHYSICAL returns the r7 value, and r8's middle sentence ("the returned value
    /// includes only the length of the implementor-defined pointer") has no group to speak of. Recorded in
    /// <c>docs/CONFORMANCE.md</c> per §2023:4.2.16.</para>
    /// <para>The keyword is therefore ACCEPTED and semantically transparent: rejecting it
    /// would reject legal source.</para>
    /// </remarks>
    private BoundExpr BindLengthFamily(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        bool physical = false, isByte = sig.Id == IntrinsicFunction.ByteLength;
        using var measured = ctx.Data.Procedure.ShowsValues.Push(true);
        var operands = new List<BoundOperand>();
        DataItem? typeArg = null;
        for (int i = 0; i < argCtxs.Count; i++)
        {
            var a = argCtxs[i];
            using var _ = ctx.Edition.At(a);
            // ⛔ POSITIONAL (AR-15.3-7): §2023:15.50.2 / §2023:15.14.2 print `argument-1 [ PHYSICAL ]`,
            // and PHYSICAL is NOT a reserved word (§2023:8.10 has no row; reserved-words.json r2023: false), so the
            // word is the keyword ONLY in the keyword's position — after argument-1, last, once. Anywhere
            // else it is an ordinary word: `LENGTH(PHYSICAL)` measures a data item NAMED PHYSICAL (an unordered
            // swallow would consume the user's data-name and degrade the call to zero arguments).
            if (KeywordWordOf(a) == "PHYSICAL" && operands.Count == 1 && !physical && i == argCtxs.Count - 1)
            {
                physical = true;
                // PHYSICAL is a 2014 introduction: the printed 2002 format is `( argument-1 )`, and below
                // 2014 the word is an ordinary user word (reserved-words.json r85/r2002 false), so the construct gate
                // answers here, once for LENGTH and BYTE-LENGTH, exactly as TRIM's argument-2 and EXCEPTION-FILE's argument do.
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.LengthPhysicalArgument2014,
                    $"the PHYSICAL phrase of FUNCTION {sig.Name}");
                continue;
            }
            // A type-name argument (§2023:15.50.3 AR1 / §2023:15.14.3 AR1): the length of the type
            // declaration — for a subordinate OCCURS DEPENDING, "the rules of the OCCURS clause for a receiving
            // data item" (§2023:15.50.4 RV4a / §2023:15.14.4 RV2a): the maximum the template's widths hold when data-name-1 is
            // inside the type (§2023:13.18.38.4 GR8b), data-name-1's value when it is outside (GR8a; TypeDeclarationLength).
            if (TypeNameArgument(a) is { } t) { typeArg = t; operands.Add(new BoundNumericLiteral("0").PlacedAt(a)); continue; }   // a placeholder for the arity count
            operands.Add(BindArgOperand(a, sig));
        }
        if (operands.Count != 1)
        {
            string format = IntrinsicCitations.Rule(ctx.Edition.Edition, isByte ? "§2023:15.14.2" : "§2023:15.50.2");
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid,
                $"FUNCTION {sig.Name} takes "
                + ctx.Edition.Edition.Choose("argument-1 (§1985:IV.4.3.8.3.3 SR1; §1989:A.2.19.1)",
                    $"argument-1 [PHYSICAL] ({format})", y2002: $"argument-1 ({format})",   // the phrase is 2014's (§2002:15.39.1, §2014:15.46.1)
                    y2014: $"argument-1 [PHYSICAL] ({format})")
                + $"; {operands.Count} operand argument(s) given");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} arity");
        }
        if (typeArg is not null)
        {
            using var _ = ctx.Edition.On(operands[0]);
            // §2023:15.3's second trailing sentence: "If any function permits a type
            // declaration as an argument, the type declaration shall not describe a variable-length group."
            if (IsVariableLengthGroup(typeArg))
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentClass, $"FUNCTION {sig.Name}: the type "
                    + $"declaration '{typeArg.DisplayName}' describes a variable-length group, which " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3") + " "
                    + "does not admit as a type-declaration argument");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} type argument");
            }
            return Folded(sig, operands, RecordTree.HasOdoBeneath(typeArg)
                ? TypeDeclarationLength(sig, typeArg, isByte)
                : new BoundNumLiteral((isByte ? typeArg.ByteWidth : ItemLength.Positions(typeArg)).ToString()));
        }
        // The §2023:15.3 screen, after this binder's own arity check as the generic path orders it. A fold
        // builds no call, so it is the one phrase arm that does not end in PhraseCall.
        CheckArgumentClasses(sig, operands);
        using var argument = ctx.Edition.On(operands[0]);
        _ = physical;   // §2023:15.50.4 RV8 / §2023:15.14.4 RV7 — see the remarks: transparent under this implementation's determination.
        // ⛔ THROUGH Folded, LIKE EVERY FOLD: a folded literal carries its function's §2023:15.2 type and name, which the
        // function-identifier screens (IntrinsicArgumentRules.NumericFunctionResult, §2023:8.4.3.2.3 SR11/SR12) read. This binder returns
        // before the generic path's LENGTH / BYTE-LENGTH arms, which therefore do not exist.
        return Folded(sig, operands, BindLengthFold(sig, operands, bytes: isByte));
    }

    /// <summary>Does this group have a DYNAMIC LENGTH elementary item somewhere beneath it? (§2023:15.50.4 r7b.)
    /// Recursive, because r7 says "all subordinate", not "all immediate children".</summary>
    private static bool HasDynamicLengthLeaf(DataItem g) =>
        g.StorageChildren.Any(c => c.IsDynamicLength || (c.IsGroup && HasDynamicLengthLeaf(c)));

    /// <summary>Does this group have a DYNAMIC-CAPACITY table beneath it? (§2023:15.50.4 RV7c / §2023:15.14.4 r6c.)</summary>
    private static bool HasDynamicCapacityTable(DataItem g) =>
        g.StorageChildren.Any(c => c.IsDynamicTable || (c.IsGroup && HasDynamicCapacityTable(c)));

    /// <summary>THE §2023:8.5.1.12.1 DEFINITION, verbatim: "A variable-length group is a group item whose data
    /// description has at least one dynamic-length elementary item or dynamic-capacity table as a subordinate
    /// item. All other group items are referred to as fixed-length groups." — an OCCURS DEPENDING group is a
    /// FIXED-length group (its maximum is fixed), so the §2023:15.3 prohibitions do NOT reach it; using
    /// <see cref="HasRuntimeLength"/> here would over-reject the §2023:15.50.4 RV4a typedef leg.
    /// <para>Delegates to THE one predicate (§2023:13.18.44.3 SR17
    /// bars a dynamic item under REDEFINES, so no redefines-skip is needed on legal source).
    /// <see cref="HasDynamicLengthLeaf"/>/<see cref="HasDynamicCapacityTable"/> stay: they serve
    /// <see cref="HasRuntimeLength"/>, which answers a LAYOUT question, not the §2023:8.5.1.12.1 classification.</para></summary>
    private static bool IsVariableLengthGroup(DataItem g) =>
        RecordTree.HasVariableLengthSubordinate(g);

    /// <summary>Is this group's length a RUNTIME value — an OCCURS DEPENDING table (§2023:15.50.4 RV4b / §2023:15.14.4 RV2b),
    /// or a dynamic-length elementary item or dynamic-capacity table (r7 / r6 — the §2023:8.5.1.12.1 variable-length
    /// group) anywhere beneath it? The ONE predicate behind the folds' group arm and <see cref="KnownWidth"/>.</summary>
    private static bool HasRuntimeLength(DataItem g) =>
        RecordTree.HasOdoBeneath(g) || HasDynamicLengthLeaf(g) || HasDynamicCapacityTable(g);

    /// <summary>
    /// The length of a group whose length is a RUNTIME value, as ONE expression — §2023:15.50.4 RV4b + r7 (LENGTH) /
    /// §2023:15.14.4 RV2b + r6 (BYTE-LENGTH): the fixed subordinates, plus the CURRENT extent of an OCCURS
    /// DEPENDING table (r4b — "the rules of the OCCURS clause for a sending data item", §2023:13.18.38.4 GR8), plus the
    /// CURRENT length of every dynamic-length elementary item (r7b), plus every dynamic-capacity table's current
    /// capacity × its element width (r7c). Every unit is BYTES: an alphanumeric group's r3 "alphanumeric character
    /// positions" ARE its bytes (<see cref="LengthPositions"/>), and r6 makes a dynamic-length item's length a
    /// byte count.
    /// </summary>
    /// <remarks>
    /// <para>The fixed part is <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> — one width walk, the one every layout depends on —
    /// CORRECTED for what that walk cannot know: it counts an ODO table at its MAXIMUM (integer-2), a
    /// dynamic-capacity table as ONE occurrence and a dynamic-length leaf as zero, so the builder subtracts the
    /// first two and adds the runtime term for each. Two independent width walks would be two things to keep in
    /// agreement.</para>
    /// <para>Every subordinate's place is DERIVED from the group's own access path (a member segment per level),
    /// so a group that is itself a table element or a nested member sums correctly — nothing is re-resolved by
    /// name from the root. The ODO term reads data-name-1 through the <see cref="OdoGroupPlace"/> the resolver
    /// already wrapped the operand in.</para>
    /// <para>⚠ THE SHAPE NOT SUMMED, AND WHAT IT BECOMES: a runtime-length item INSIDE the element of an OCCURS
    /// DEPENDING or dynamic-capacity table — its total is a per-occurrence loop over run-time storage that no
    /// term-by-term expression writes down (the standard's own phrase for r7c, "based on their current capacity",
    /// defines only the fixed-element case; a FIXED table of such elements is summed per occurrence below). Its
    /// length is the length of the group's own CURRENT IMAGE (<see cref="BoundIntrinsicCall.OverCurrentImage"/>,
    /// the same composer DISPLAY uses, so LENGTH(G) equals the displayed width) - for a struct-resident group
    /// and, through the cell's own composition, for a cell-backed one (an EXTERNAL record, an ADDRESS-OF-taken
    /// record); a group neither can take is reported as a named loud stage (§1.4), never as an
    /// under-count. A group holding USAGE BIT items takes the same paths: its ByteWidth is
    /// the §2023:8.5.1.6.3 layout extent, and each runtime-length subordinate it holds is a whole-byte item on byte
    /// boundaries, so subtracting its counted extent leaves the fixed part exactly; the OCCURS DEPENDING table of
    /// bit elements, whose occurrences share bytes, is counted in bit positions
    /// (<see cref="BoundOdoExtent.PositionsPerCharacter"/>), and a bit GROUP's LENGTH is those positions
    /// (§2023:15.50.4 RV1) rather than the bytes they occupy. The occurrences of a table with an ALIGNED subject or member
    /// are padded to whole bytes (§2023:13.18.1.4 GR2): the positions are counted a stride apart with the LAST occurrence's padding given back
    /// (<see cref="BitLayout.TableBits"/>, <see cref="BoundOdoExtent.TrailingWidth"/>), so the answer is the one the same
    /// table fixed at that many occurrences has.</para>
    /// </remarks>
    private BoundExpr VariableLengthGroupSum(IntrinsicSig sig, BoundFieldOperand op, bool bytes) =>
        GroupLengthSum(sig, op.Place.Undecorated.Item, op, bytes);

    /// <summary>The length of a type declaration that holds an OCCURS DEPENDING table (§2023:15.50.4 RV4a / §2023:15.14.4 RV2a: "in
    /// accordance with the rules of the OCCURS clause for a receiving data item"): <see cref="GroupLengthSum"/> over the type's
    /// template, which has no data, so each table's extent is the one §2023:13.18.38.4 GR8 gives a receiving operand, by where
    /// its data-name-1 lies.</summary>
    private BoundExpr TypeDeclarationLength(IntrinsicSig sig, DataItem type, bool bytes) => GroupLengthSum(sig, type, null, bytes);

    /// <summary>The length of <paramref name="group"/> as ONE expression: the operand <paramref name="op"/>'s
    /// (<see cref="VariableLengthGroupSum"/>), or with no operand a type declaration's (<see cref="TypeDeclarationLength"/>).</summary>
    private BoundExpr GroupLengthSum(IntrinsicSig sig, DataItem group, BoundFieldOperand? op, bool bytes)
    {
        string rules = bytes ? IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.14.4 RV2") + "; " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.14.4 RV6") : IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.50.4 RV4") + "; " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.50.4 RV7");
        OdoGroupPlace? odo = op?.Place as OdoGroupPlace;
        // The STORAGE place, every decoration peeled — the switch two lines down is over
        // storage FORMS, and `odo?.Inner` peeled exactly one known layer, so any other (or nested) decoration
        // fell into its `_ => null` and staged the whole intrinsic loud. A type declaration has none.
        Place? inner = op?.Place.Undecorated;
        AccessPath? basePath = inner switch { MemberPlace m => m.Path, DynTablePlace d => d.Path, _ => null };
        BoundExprError Stage(string what) => BoundFailure.Unbuilt<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} of '{group.DisplayName}': {what} ({EditionInfo.Designated(rules)})");
        // ⛔ A TABLE OF VARIABLE-LENGTH ELEMENTS — an OCCURS DEPENDING or dynamic-capacity table
        // whose occurrences each hold a runtime-length member — is a per-occurrence loop over run-time storage the
        // term-by-term sum below cannot write down. The group's own CurrentImage composes exactly that extent (A.1
        // item 57: LENGTH(G) equals the displayed width), so the length is the image's, through the ONE composer
        // DISPLAY uses (a bit-bearing group included); a group the composer cannot take, or a place
        // none of the composer's storage forms reaches, stays the named stage.
        BoundExpr ImageOrStage(string what) =>
            op is not null && group.CurrentExtentTransferImageCapable
                && inner is MemberPlace or DynTablePlace or RedefViewPlace { Coding: VarGroupWindow }
                ? new BoundIntrinsicCall(sig, [op], PicCategory.Numeric) { Arithmetic = ctx.Options.Arithmetic, OverCurrentImage = true }
                : Stage(what);

        // ⛔ A BIT-BEARING GROUP IS LAID OUT, NOT SUMMED (§2023:8.5.1.6.3) — and its layout is
        // what makes the fixed part computable: DataItem.ByteWidth already folds the bit runs (BitLayout.ExtentBits),
        // and every runtime-length subordinate is a WHOLE-BYTE item that starts on a byte boundary and leaves the
        // next item on one (BitLayout.SharesByteWith: a dynamic-capacity table shares no byte, a non-bit item
        // advances to its natural boundary), so taking its counted extent out of the byte total leaves exactly the
        // fixed part. Only an OCCURS DEPENDING table of bit elements breaks that — its occurrences pack into
        // shared bytes — and it is counted in BIT positions below (the OdoGroupPlace unit).
        // §2023:15.50.4 RV1: a bit GROUP's length is its boolean positions, not bytes — the unit the table term is built in.
        bool bitPositions = !bytes && group.GroupUsage is GroupUsage.Bit;
        // §2023:15.50.4 RV2: a national GROUP's length is its national character positions (2 bytes each, D-N1) — the
        // unit its table term is built in. Neither a bit nor a national group can be variable-length (§2023:13.18.29.3
        // SR1), so an OCCURS DEPENDING table is the only runtime part either can hold.
        bool nationalPositions = !bytes && group.GroupUsage is GroupUsage.National;
        long fixedPart = bitPositions || nationalPositions ? ItemLength.Positions(group) : group.ByteWidth;
        long dynamicBytes = 0;   // the bytes of dynamic-capacity tables subtracted so far (one occurrence each)
        BoundExpr? runtime = null;
        void Add(BoundExpr e) => runtime = runtime is null ? e : new BoundBinary(runtime, '+', e);
        BoundExpr? failure = null;

        // A component of a CELL-BACKED group has no member path: it is reached by THE ONE group cursor
        // over the group's window (ViewCursor), whose per-occurrence step is the one per-OCCURS-level law
        // (WindowScope.Cross) — so its table's cell segment, its component ordinal and its dynamic slot are
        // the ones a resolved reference to the same component is given, never a third reading of the ordinal law.
        ViewCursor? entry = inner is RedefViewPlace { Coding: VarGroupWindow } window ? ViewCursor.Over(window) : null;

        void Walk(DataItem g, AccessPath? path, ViewCursor? view)
        {
            foreach (var c in g.StorageChildren)
            {
                if (failure is not null) return;
                var cPath = path?.Add(new MemberSegment(c));
                var cView = view?.Child(c) as ViewCursor;
                if (c.IsDynamicTable)
                {
                    // r7c / r6c — the current capacity × the element width. ByteWidth counted ONE occurrence.
                    if (HasRuntimeLength(c) || (c.IsElementary && c.IsDynamicLength))
                    { failure = ImageOrStage($"the dynamic-capacity table '{c.DisplayName}' has a runtime-length element — a per-occurrence sum"); return; }
                    // A CELL-BACKED group's table is a component of the cell: its path is the one
                    // the group cursor gives it (ViewCursor.StoragePath: the scope's cell at the table's ordinal).
                    var tablePath = cPath ?? cView?.StoragePath;
                    if (tablePath is null || c.OccursSpec?.CapacityRegister is not { } reg)
                    { failure = Stage($"the dynamic-capacity table '{c.DisplayName}' could not be addressed"); return; }
                    fixedPart -= c.ByteWidth;
                    dynamicBytes = RecordLayout.ItemSize(RecordLayout.Plus(dynamicBytes, c.ByteWidth));
                    Add(new BoundBinary(new BoundNumRef(new CapacityRegisterPlace(tablePath, reg)), '*',
                                        new BoundNumLiteral(c.ByteWidth.ToString())));
                }
                else if (c.OccursSpec is { DependingOperand: not null } spec)
                {
                    // r4b / r2b — the ODO table's CURRENT extent: data-name-1's clamped count × the element
                    // width (EC-BOUND-ODO outside integer-1..integer-2, §2023:13.18.38.4 GR7). ByteWidth counted the
                    // MAXIMUM. data-name-1's place is the one the resolver wrapped the operand with (SR22 makes
                    // the table the record's trailing part, so the operand IS the OdoGroupPlace).
                    // ⛔ WHERE DATA-NAME-1 LIES decides the extent of a group with no data (§2023:15.50.4 RV4a / §2023:15.14.4 RV2a:
                    // "the rules of the OCCURS clause for a receiving data item"): inside the group, §2023:13.18.38.4 GR8b's
                    // "maximum length of the group"; outside it, GR8a's "value of the data item referenced by data-name-1",
                    // which GR8a gives a receiving operand and a sending one alike. An unresolved data-name-1 answers the maximum.
                    // A type declaration's data-name-1 is read as the declaration is written (DataBinder.DeclarationDepending).
                    DataItem? dataName1 = op is null ? ctx.Data.DeclarationDepending(c) : spec.Depending;
                    bool dependsWithin = dataName1 is null || OdoModel.IsWithin(dataName1, group);
                    // A type declaration's template has no data: inside, the maximum its widths already hold stands.
                    if (op is null && dependsWithin) continue;
                    if (HasRuntimeLength(c))
                    { failure = ImageOrStage($"the OCCURS DEPENDING table '{c.DisplayName}' has a runtime-length element — a per-occurrence sum"); return; }
                    // The resolver wraps every ODO group operand — struct member or class-tier window — in data-name-1's place; a
                    // type declaration's data-name-1, outside the type, is an item of its own.
                    if ((op is null ? ctx.Refs.Places.ResolveOccurrence(dataName1!, spec.DependingOccurrence) : odo?.Depending) is not { } depending)
                    { failure = Stage($"the OCCURS DEPENDING table '{c.DisplayName}' has no resolvable data-name-1 place"); return; }
                    int elem = c.ByteWidth, max = RecordLayout.Occurrences(c);
                    // r4a / r2a — a BASED entry not associated with actual data whose data-name-1 is inside it answers the
                    // maximum (GR8b): the entry's data-address field guards the ODO term. One whose data-name-1 is outside
                    // reads data-name-1 whether or not the entry is associated (GR8a).
                    string? basedAddress = dependsWithin ? group.Class?.BasedPointerField : null;   // null for a non-BASED class
                    if (group.HasBitDescendant)
                    {
                        // §2023:8.5.1.6.3 — in a bit-bearing group the table's occurrences may share bytes with each other
                        // and with the items before it, so the extent is counted in BIT positions exactly as the
                        // OdoGroupPlace counts the group's own image (OdoModel.WrapGroup): the table's placement
                        // offset plus count × stride (BitLayout.StartBitOf / StrideBits — never total − elem × max,
                        // which would charge rule 4's trailing filler to the prefix). A character-counted group
                        // takes the ceiling (§2023:15.50.4 RV9 / §2023:15.14.4 RV4); a bit group's LENGTH is the positions.
                        int prefixBits = BitLayout.StartBitOf(group, c), strideBits = BitLayout.StrideBits(c);
                        if (prefixBits < 0)
                        { failure = Stage($"the OCCURS DEPENDING table '{c.DisplayName}' follows an overlay chain whose layout is not modelled"); return; }
                        // A table whose occurrences stride whole bytes (an ALIGNED table or member, §2023:13.18.1.4 GR2) has
                        // its occurrences a stride apart and the LAST one's padding is not part of the extent
                        // (BitLayout.TableBits; §2023:8.5.1.6.3 generates filler "as needed to advance alignment to a required
                        // natural boundary for the next item"), in boolean positions (§2023:15.50.4 RV1) and in characters
                        // alike: such a table can begin mid-byte, and then its stride-counted end lies a byte past its
                        // real one. So the runtime term
                        // gives it back once an occurrence exists (BoundOdoExtent.TrailingWidth), before any ceiling, and
                        // the maximum the constant part is taken from is the table's TableBits.
                        int trailingBits = BitLayout.TrailingFillerBits(c);
                        long endBits = RecordLayout.Plus(prefixBits, RecordLayout.Product(max, strideBits)) - trailingBits;
                        // The dynamic-capacity tables found so far each sit in the prefix as ONE occurrence (whole bytes,
                        // on byte boundaries): their runtime terms add the full capacity, so the prefix counts none.
                        fixedPart += bitPositions ? 0 : dynamicBytes;
                        fixedPart -= bitPositions ? endBits : BitLayout.Characters(endBits);
                        Add(new BoundOdoExtent(depending, spec.Min, max,
                                prefixBits - (bitPositions ? 0 : RecordLayout.ItemSize(RecordLayout.Product(dynamicBytes, BitLayout.BitsPerCharacter))), strideBits,
                                trailingBits, bitPositions ? 1 : BitLayout.BitsPerCharacter)
                            { BasedAddress = basedAddress });
                    }
                    else
                    {
                        if (nationalPositions) elem = ItemLength.Positions(c);
                        fixedPart -= RecordLayout.Product(elem, max);
                        Add(new BoundOdoExtent(depending, spec.Min, max, 0, elem, 0) { BasedAddress = basedAddress });
                    }
                }
                else if (c.Occurs is { } times)
                {
                    // A fixed table: wholly inside ByteWidth — unless an occurrence carries a runtime length.
                    // Then each occurrence is its OWN variable-length group (§2023:8.5.1.12.1: a dynamic-length item
                    // "as a subordinate item" is not exempted by a table above it), and the table's length is the
                    // sum of its occurrences' — the walk is repeated per occurrence, over the occurrence's own
                    // access path, and ByteWidth already counted each occurrence's dynamic items as zero. The
                    // SAME member kind the current-extent composer calls a NestedTable (GroupImageCodec), so
                    // DISPLAY, LENGTH and the boundary agree about which groups have a current extent.
                    bool perOccurrence = c.IsGroup && !RecordTree.HasOdoBeneath(c)
                                         && HasRuntimeLength(c) && (cPath is not null || cView is not null);
                    if (perOccurrence)
                    {
                        for (int i = 1; i <= times && failure is null; i++)
                            Walk(c, cPath?.Add(new FixedTableSegment(new PositionConstant(i), c)), cView?.Indexed(new PositionConstant(i)) as ViewCursor);
                    }
                    else if (HasRuntimeLength(c) || c.IsDynamicLength)
                    { failure = ImageOrStage($"the table '{c.DisplayName}' has a runtime-length element — a per-occurrence sum"); return; }
                }
                else if (c.IsDynamicLength)
                {
                    // r7b / r6b — the CURRENT length of the leaf, in bytes: LENGTH reads a national leaf's storage
                    // channel (LengthInBytes — r6's byte count); BYTE-LENGTH is the storage image already.
                    // A CELL-BACKED group's dynamic-length subordinate (an EXTERNAL record, an ADDRESS-OF-taken
                    // record) has no member path: its content rides the cell's dynamic slot, and
                    // its place is the group cursor's (ViewCursor.ToPlace, through THE ONE window builder), at its
                    // ordinal relative to the group's own first component.
                    Place? cPlace = cPath is not null ? new MemberPlace(cPath, c) : cView?.ToPlace();
                    if (cPlace is null) { failure = Stage($"the dynamic-length subordinate '{c.DisplayName}' could not be addressed"); return; }
                    Add(new BoundIntrinsicCall(sig, [new BoundFieldOperand(cPlace)], PicCategory.Numeric)
                            { Arithmetic = ctx.Options.Arithmetic, LengthInBytes = !bytes && c.Pic is { Usage: Usage.National } });
                }
                else if (c.IsGroup) Walk(c, cPath, cView);
            }
        }
        Walk(group, basePath, entry);
        if (failure is not null) return failure;
        if (fixedPart < 0) return Stage("its fixed extent is negative (an internal width disagreement)");
        BoundExpr sum = new BoundNumLiteral(fixedPart.ToString());
        return runtime is null ? sum : new BoundBinary(sum, '+', runtime);
    }

    /// <summary>The clause that states <paramref name="sig"/>'s argument rule in the edition in force: <paramref name="clause2023"/>, or at
    /// COBOL-85 the "Arguments" subclause of the function's paragraph of the 1989 module (<see cref="IntrinsicCitations.Clause"/>).</summary>
    private string ArgumentClause(IntrinsicSig sig, string clause2023) => IntrinsicCitations.Clause(ctx.Edition.Edition, sig.Id, clause2023);

    /// <summary>An argument the §15 rules make INADMISSIBLE, reported where it is decidable — at BIND. Returns a <see cref="BoundExprError"/> so the caller's expression shape is unchanged.</summary>
    /// <remarks>
    /// ⛔ THE DISTINCTION THIS DRAWS IS THE POINT, because the LENGTH/BYTE-LENGTH folds return
    /// <c>BoundExprError</c> for TWO different reasons and only one of them is a defect. A ref-modified, ODO,
    /// ANY LENGTH or DYNAMIC LENGTH argument has a RUNTIME length these compile-time folds genuinely cannot
    /// produce — a staged gap, correctly loud where it is discovered. **An inadmissible LITERAL is not that**:
    /// §2023:15.14.3 AR1 and §2023:15.50.3 AR1 decide it from the source text alone, so reporting it at run time is the
    /// wrong-STAGE family, not a missing capability.
    /// <para>
    /// ⚠ IT IS A HARD ERROR AND DOES NOT TAKE THE <c>--permissive</c> DOWNGRADE the class screen's
    /// <c>Report</c> helper applies. That helper's warning says "accepted … with the existing coercion", and
    /// here there is no coercion to accept: the fold has no value it could produce for a numeric literal, so a
    /// warning would be followed by the identical run-time abort. Permissive is the migration mode for
    /// constructs an EDITION removed, and this is illegal in every edition.
    /// </para>
    /// </remarks>
    private BoundExpr InadmissibleArgument(IntrinsicSig sig, string why, string clause)
    {
        ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentClass,
            $"FUNCTION {sig.Name} argument-1 {why} ({EditionInfo.Designated(clause)})");
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument ({why}, {EditionInfo.Designated(clause)})");
    }

    /// <summary>A compile-time fold keeps its function's §2023:15.2 type (§15.x.1 through the ONE resolver), because the
    /// folded literal's text cannot say whether an integer or a numeric function produced it and the ONE integer
    /// classifier (<see cref="IntrinsicResultType.IsIntegerOperand(BoundOperand)"/>) answers from the type
    /// (otherwise `GO TO … DEPENDING ON FUNCTION HIGHEST-ALGEBRAIC(E)`, E PIC ZZ9, would compile).</summary>
    private BoundExpr Folded(IntrinsicSig sig, List<BoundOperand> args, BoundExpr fold) =>
        fold is BoundNumLiteral l ? l with { Text = ArithmeticModes.ReturnedValueText(l.Text, ctx.Options), FunctionType = IntrinsicResultType.Resolve(sig, args, ctx.Options.Arithmetic), FoldedFunction = sig.Id } : fold;

    /// <summary>SMALLEST/HIGHEST/LOWEST-ALGEBRAIC (§2023:15.83 / §2023:15.43 / §2023:15.58) — a compile-time PICTURE fold, like
    /// LENGTH. Argument-1 must be a category-numeric DATA ITEM (SMALLEST §2023:15.83.3 AR1) or numeric/numeric-edited
    /// DATA ITEM (HIGHEST/LOWEST §2023:15.43.3/§2023:15.58.3 AR1) — never a literal, expression, group, ref-mod, or function.
    /// SMALLEST = 10^(−scale) (the smallest positive increment, r2). HIGHEST/LOWEST = the greatest/lowest value the
    /// PICTURE represents: all-nines (10^Digits−1) for a DigitCount item, the two's-complement container range for a
    /// BinaryCapacity item (COMP-5 / BINARY-CHAR family), the mask capacity for a numeric-edited item; LOWEST is the
    /// negated magnitude for a sign-representable item, else 0 (Annex D.32). The value returns as a numeric literal
    /// at the correct scale (BoundNumLiteral — the LENGTH-fold precedent).</summary>
    private BoundExpr BindAlgebraicFold(IntrinsicSig sig, List<BoundOperand> args)
    {
        using var _ = ctx.Edition.On(args[0]);
        if (IsRefusedOperand(args[0])) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument-1");
        // §2023:8.5.2.12 items 3/4/5 make the LINAGE-/LINE-/PAGE-COUNTER registers category-numeric DATA ITEMS, so
        // §2023:15.43.3/§2023:15.58.3/§2023:15.83.3 AR1 ADMITS them. Their
        // extremes are AlgebraicRanges.OfCounterRegister's — the ONE statement of the registers' capacity, which
        // the §2023:8.8.4.4.4 class conditions read too.
        if (args[0] is BoundComputedOperand { CounterRegisterValue: true, Expr: var register } && AlgebraicRanges.OfCounterRegister(register) is { } counter)
            return CounterRegisterFold(sig, counter);
        if (args[0] is not BoundFieldOperand f || f.Place is RefModPlace || f.Place.Item.IsGroup
            || f.Place.Item.Pic is not { } pic)
            return AlgebraicArgError(sig);
        // r1 admits "a data item … and shall not be an integer function or numeric function" — an exclusion
        // that must be WRITTEN because §2023:8.5.2.12 items 6/7 make functions category numeric too. A USER-DEFINED
        // function's result binds to a synthesized caller temp that wears BoundFieldOperand exactly like
        // declared data, so `FUNCTION HIGHEST-ALGEBRAIC(FUNCTION MY-FN)` would fold a constant from the TEMP's
        // PICTURE. The temp flag is the positive is-a-declared-item test — placed
        // HERE, not in OperandOf: every other verb legitimately needs the temp→operand mapping.
        if (f.Place.Item.IsCompilerTemp)
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name}: argument-1 is a FUNCTION RESULT, and "
                + $"{AlgebraicRule(sig, 1)} admits a data item and \"shall not be an integer function or numeric "
                + "function\" — name the data item whose description defines the range instead");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} function argument");
        }
        // §2023:15.83.3 AR1: SMALLEST admits ONLY category numeric; HIGHEST/LOWEST also admit numeric-edited.
        bool edited = pic.Category is PicCategory.NumericEdited;
        if (pic.Category is not PicCategory.Numeric && !(edited && sig.Id != IntrinsicFunction.SmallestAlgebraic))
            return AlgebraicArgError(sig);
        if (pic.Usage is Usage.Index)   // class index — not category numeric (§2023:13.18.60)
            return AlgebraicArgError(sig);

        // Float usage — ALL THREE functions share one mode-aware path —
        // the r2/r3 usage bars, the §15.x.4 r1 IN-ARITHMETIC-RANGE screen, then the per-function fold. Under
        // NATIVE arithmetic nothing bars any float (§2023:8.5.2.12 GR2 makes every float usage category
        // numeric); §2023:15.43.4 RV2 / §2023:15.58.4 RV2 define HIGHEST/LOWEST as the greatest finite magnitude
        // representable in argument-1 (negated for LOWEST — every float usage is signed), §2023:15.83.4 RV2
        // SMALLEST as the smallest. Rule 2 bars only the §2023:3.166 STANDARD BINARY usages, not COMP-1/COMP-2 under
        // STANDARD-DECIMAL, and the r4 native latitude cannot license refusing a float under the STANDARD modes
        // (A.1 item 180's documented restriction is "none beyond rules 2 and 3", CONFORMANCE.md).
        if (pic.IsFloat)
        {
            // The two families through the ONE place they are written down (UsageFamilies, PicInfo.cs) — §2023:3.166
            // and §2023:3.167 name them as terms and several rules key on those exact sets, so a second spelling here
            // is a set that can silently disagree when a member is added.
            bool stdBinaryUsage = UsageFamilies.IsStandardBinaryFloat(pic.Usage);
            bool stdDecimalUsage = UsageFamilies.IsStandardDecimalFloat(pic.Usage);
            // §2014:15.39.2 AR2 and §2014:15.54.2 AR2: "If standard arithmetic is in effect, argument-1 shall not be a data item whose data
            // description entry specifies FLOAT-BINARY-32, FLOAT-BINARY-64, FLOAT-BINARY-128, FLOAT-DECIMAL-16, or FLOAT-DECIMAL-34." The rule is
            // COBOL-2014's alone: those usages arrive with it, and COBOL-2023 has neither the rule nor ARITHMETIC IS STANDARD.
            if (ctx.ArithmeticIsStandard && ctx.Edition.Edition.AlgebraicLimitsBarStandardFloats && (stdBinaryUsage || stdDecimalUsage))
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name}: under ARITHMETIC IS STANDARD argument-1 shall not be "
                    + "a data item whose data description entry specifies FLOAT-BINARY-32, FLOAT-BINARY-64, FLOAT-BINARY-128, FLOAT-DECIMAL-16 or "
                    + $"FLOAT-DECIMAL-34 (ISO {(sig.Id == IntrinsicFunction.HighestAlgebraic ? "§2014:15.39.2 AR2" : "§2014:15.54.2 AR2")})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} float argument");
            }
            if (ctx.Options.Arithmetic == ArithmeticMode.StandardDecimal && stdBinaryUsage)
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name}: under STANDARD-DECIMAL arithmetic "
                    + "argument-1 shall not specify a standard binary floating-point usage "
                    + $"({AlgebraicRule(sig, 2)})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} float argument");
            }
            if (ctx.Options.Arithmetic == ArithmeticMode.StandardBinary && stdDecimalUsage)
            {
                ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name}: under STANDARD-BINARY arithmetic "
                    + "argument-1 shall not specify a standard decimal floating-point usage "
                    + $"({AlgebraicRule(sig, 3)})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} float argument");
            }
            // SMALLEST — §2023:15.83.1/§2023:15.83.4 RV2: the smallest algebraic difference between two values the item
            // can represent = the CARRIER's smallest positive (subnormal) value — a property of the FORMAT,
            // like 10^(−scale) for fixed-point (not an "exponent-dependent" increment: that confuses ULP-of-a-value with the format
            // minimum, and r4's implementor latitude covers only NATIVE arithmetic).
            // The constants themselves are AlgebraicRanges' — SET format 15 needs the same
            // three values and a second table would be the same rule written twice.
            return FoldFrom(sig, pic, AlgebraicRanges.Of(pic));
        }

        // (SMALLEST needs no early return of its own: §2023:15.83.3 AR1 admits category numeric ONLY, so the
        // float-edited screen below cannot fire for it, and its 10^(−scale) increment is one of the three
        // extremes AlgebraicRanges computes.)
        // A FLOATING-POINT numeric-edited argument-1 (D21; §2023:15.43.4 RV1-r2 / §2023:15.58.4 RV1-r2): the extreme is the
        // all-nines significand at the maximum exponent (LOWEST = 0 for an unsigned mask, as the standard's own
        // fixed-point NOTE table shows for `$**,**9.99`); FoldFrom screens it by r1.
        return FoldFrom(sig, pic, AlgebraicRanges.Of(pic));
    }

    /// <summary>⛔ RV1 OF THE ALGEBRAIC FUNCTIONS, a condition on the entry that describes argument-1: the extreme value of the
    /// description that the intermediate data item of the mode in effect cannot hold (<see cref="ArithmeticModes.IntermediateExtremes"/>),
    /// or null when the entry conforms. Each function names the values it asks of: HIGHEST-ALGEBRAIC "the positive value farthest from
    /// zero" of a floating-point numeric-edited item (§2023:15.43.4 RV1), LOWEST-ALGEBRAIC the negative one of a signed such item
    /// (§2023:15.58.4 RV1: the lowest value of an unsigned one is zero), SMALLEST-ALGEBRAIC "any value" of a floating-point numeric item
    /// (§2023:15.83.4 RV1). The rule is COBOL-2014's: COBOL-2002 has no IN-ARITHMETIC-RANGE test
    /// (<c>DialectBehavior.AlgebraicArgumentInArithmeticRange</c>).</summary>
    private string? AlgebraicEntryOutOfRange(IntrinsicSig sig, PicInfo pic, AlgebraicRange range)
    {
        if (!DialectBehaviors.IsActive(DialectBehavior.AlgebraicArgumentInArithmeticRange, ctx.Edition.Edition.Year)) return null;
        var (farthest, nearest) = ArithmeticModes.IntermediateExtremes(ctx.Options.Arithmetic);
        string? asked = sig.Id switch
        {
            IntrinsicFunction.HighestAlgebraic when pic.IsFloatEdited => range.Farthest,
            IntrinsicFunction.LowestAlgebraic when pic.IsFloatEdited => range.FarthestNegative,
            IntrinsicFunction.SmallestAlgebraic when pic.IsFloat => range.Farthest,
            _ => null,
        };
        if (asked is not null && AlgebraicRanges.CompareMagnitude(asked, farthest) > 0) return asked;
        return sig.Id == IntrinsicFunction.SmallestAlgebraic && pic.IsFloat && range.Nearest is { } near
            && AlgebraicRanges.CompareMagnitude(near, nearest) < 0 ? near : null;
    }

    /// <summary>Pick the §2023:15.43.4 / §2023:15.58.4 / §2023:15.83.4 RV2 value this FUNCTION names out of the description's
    /// extremes, which <see cref="AlgebraicRanges"/> computes for BOTH surfaces the standard gives them (this and
    /// §2023:14.9.39 SET format 15 — Annex D.32 states the equivalence). The three r2s differ only in
    /// WHICH extreme they name, and that difference is this method.</summary>
    private BoundExpr FoldFrom(IntrinsicSig sig, PicInfo pic, AlgebraicRange? range)
    {
        if (range is not { } r) return AlgebraicArgError(sig);   // no numeric capacity — screened above, belt and braces
        if (AlgebraicEntryOutOfRange(sig, pic, r) is { } beyond)
        {
            ctx.Edition.Error(DiagnosticCatalog.AlgebraicFloatEditedRange, $"FUNCTION {sig.Name}: argument-1's "
                + (pic.IsFloatEdited ? $"picture {pic.EditMask}" : "usage") + $" describes the value {beyond}, outside the "
                + $"{ArithmeticModes.IntermediateName(ctx.Options.Arithmetic)} intermediate's range — the entry shall be such that it passes "
                + $"an IN-ARITHMETIC-RANGE test ({AlgebraicRangeRule(sig)}; "
                + $"{ctx.Edition.Edition.CiteFrom2014("§2014:8.8.4.1.3.3 GR3l", "§2023:8.8.4.4.4 GR3l")})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} floating-point argument");
        }
        // A BINARY float usage's extreme is a carrier value the text only images (BoundNumLiteral.Carrier): §2023:15.43.4 RV2's "represented in argument-1" is that exact binary32/binary64 value.
        var carrier = AlgebraicRanges.BinaryCarrierOf(pic);
        switch (sig.Id)
        {
            case IntrinsicFunction.HighestAlgebraic:
                return new BoundNumLiteral(r.Farthest, carrier);
            case IntrinsicFunction.SmallestAlgebraic:
                // §2023:15.83.3 AR1 admits category numeric ONLY, so the edited descriptions whose Nearest is
                // deliberately unmodelled are already refused above; this arm never sees one.
                return r.Nearest is { } n ? new BoundNumLiteral(n, carrier) : AlgebraicArgError(sig);
            case IntrinsicFunction.LowestAlgebraic:
                // LOWEST: sign-representable → −magnitude; else zero AT THE ITEM'S SCALE (§2023:15.58.4 / Annex D.32).
                // Routed through the range's own Zero rather than a bare "0" literal so the folded text carries
                // the scale (a 9V99 item's lowest value is "0.00", not "0"), matching the runtime rule and
                // keeping the literal's precision for any arithmetic it feeds.
                return new BoundNumLiteral(r.FarthestNegative ?? r.Zero, carrier);
            default:
                throw NotAlgebraic(sig);
        }
    }

    /// <summary>The HIGHEST/LOWEST/SMALLEST fold for a counter register, read off the register's
    /// <see cref="AlgebraicRange"/>: the registers are UNSIGNED integers (§2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1), so
    /// LOWEST is its zero (0) and SMALLEST its nearest nonzero value (1, scale 0); HIGHEST is its capacity.</summary>
    private static BoundExpr CounterRegisterFold(IntrinsicSig sig, AlgebraicRange counter) => sig.Id switch
    {
        IntrinsicFunction.SmallestAlgebraic => new BoundNumLiteral(counter.Nearest!),
        IntrinsicFunction.LowestAlgebraic => new BoundNumLiteral(counter.Zero),
        IntrinsicFunction.HighestAlgebraic => new BoundNumLiteral(counter.Farthest),
        _ => throw NotAlgebraic(sig),
    };

    private BoundExpr AlgebraicArgError(IntrinsicSig sig)
    {
        string cat = sig.Id == IntrinsicFunction.SmallestAlgebraic ? "category numeric" : "category numeric or numeric-edited";
        ctx.Edition.Error(DiagnosticCatalog.IntrinsicArgumentDataItemRule, $"FUNCTION {sig.Name} argument-1 shall be a {cat} DATA ITEM — not a "
            + "literal, an arithmetic expression, a group item, a reference-modified item, an index, or another "
            + $"function ({AlgebraicRule(sig, 1)})");
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
    }

    /// <summary>Argument rule <paramref name="rule"/> (1 to 3) of HIGHEST-ALGEBRAIC (§2023:15.43.3), LOWEST-ALGEBRAIC (§2023:15.58.3) or
    /// SMALLEST-ALGEBRAIC (§2023:15.83.3), as the edition in force numbers it: the one spelling of the three (COBOL1516's sites wrote it
    /// three times).</summary>
    private string AlgebraicRule(IntrinsicSig sig, int rule) => IntrinsicCitations.Rule(ctx.Edition.Edition, (sig.Id, rule) switch
    {
        (IntrinsicFunction.SmallestAlgebraic, 1) => "§2023:15.83.3 AR1",
        (IntrinsicFunction.SmallestAlgebraic, 2) => "§2023:15.83.3 AR2",
        (IntrinsicFunction.SmallestAlgebraic, 3) => "§2023:15.83.3 AR3",
        (IntrinsicFunction.HighestAlgebraic, 1) => "§2023:15.43.3 AR1",
        (IntrinsicFunction.HighestAlgebraic, 2) => "§2023:15.43.3 AR2",
        (IntrinsicFunction.HighestAlgebraic, 3) => "§2023:15.43.3 AR3",
        (IntrinsicFunction.LowestAlgebraic, 1) => "§2023:15.58.3 AR1",
        (IntrinsicFunction.LowestAlgebraic, 2) => "§2023:15.58.3 AR2",
        (IntrinsicFunction.LowestAlgebraic, 3) => "§2023:15.58.3 AR3",
        _ => throw NotAlgebraic(sig),
    });

    /// <summary>The returned-value rule 1 of the same three functions (the IN-ARITHMETIC-RANGE test, §2023:15.43.4, §2023:15.58.4, §2023:15.83.4).</summary>
    private string AlgebraicRangeRule(IntrinsicSig sig) => IntrinsicCitations.Rule(ctx.Edition.Edition, sig.Id switch
    {
        IntrinsicFunction.SmallestAlgebraic => "§2023:15.83.4 RV1",
        IntrinsicFunction.HighestAlgebraic => "§2023:15.43.4 RV1",
        IntrinsicFunction.LowestAlgebraic => "§2023:15.58.4 RV1",
        _ => throw NotAlgebraic(sig),
    });

    private static UnreachableException NotAlgebraic(IntrinsicSig sig) => new($"FUNCTION {sig.Name} is not of the ALGEBRAIC family");

    // ── Argument-list binding: split → ALL expansion → per-segment parse ───────────────────────────────────

    /// <summary>The generic (non-phrase-keyword) argument bind: a table(ALL) argument becomes ONE enumerating operand
    /// (§2023:15.3 — admissible only for a function whose definition repeats an argument), every other
    /// argument one typed operand through <see cref="BindArgOperand"/>.</summary>
    private List<BoundOperand> BindIntrinsicArgs(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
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
    /// not a sole unparenthesized primary is the computed operand it is (<c>RelationConditionBinder.CompoundOperand</c>). Mapped through <see cref="OperandOf"/> alone, <c>(3)</c> would come back as the literal 3 and <c>(N)</c> as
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
            var enclosedOperand = OperandOf(bound, functionValue: false);
            return IntrinsicArgumentRules.ClassOf(enclosedOperand) is not CobolClass.Boolean ? new BoundComputedOperand(bound)
                : enclosedOperand is BoundFieldOperand { Place: var item } ? new BoundBoolOperand(new BoundBoolRef(item))
                : enclosedOperand;
        }
        var operand = OperandOf(bound, functionValue: IsSoleFunctionIdentifier(written, bound));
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
    private static Antlr4.Runtime.ParserRuleContext? KeywordWordContext(Core.FunctionArgumentContext a) =>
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
    private string? KeywordWordOf(Core.FunctionArgumentContext a)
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
    private bool TryBindAllArgument(IntrinsicSig sig, Core.FunctionArgumentContext a, List<BoundOperand> args)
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
