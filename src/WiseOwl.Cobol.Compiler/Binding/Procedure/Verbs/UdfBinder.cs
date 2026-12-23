// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// User-defined function invocation (ISO §2023:9.4 / §2023:8.4.3.2; M2-UDF-1).
/// A <c>FUNCTION user-name(args)</c> reference LOWERS at bind time onto the
/// program-activation machinery the group already has: a caller-side result temporary cloned from the
/// callee's RETURNING description (§2023:8.4.3.2.4 GR1 :6963), a <see cref="BoundCallProgram"/> = CALL
/// "name" USING «args» RETURNING «temp» registered on a statement-scoped pending list, and the reading
/// expression/operand over the temp. <see cref="OperandEvaluationWindow.Hoist"/> (the statement funnel's window) drains the list at the BindStatement
/// chokepoint into a <see cref="BoundSequence"/> that HOISTS each activation before the carrying
/// statement — always a PRE-op, because a function-identifier is never a receiving operand
/// (§2023:8.4.3.2.3 SR1), so no store-polarity classification is needed (unlike property references).
/// Argument evaluation order (§2023:8.4.3.2.4 GR2 — left to right, nested function-identifiers allowed): a nested
/// call registers while its consumer's arguments bind, so it precedes the consumer in the sequence, and an
/// EARLIER argument that only reads state is stored into an intermediate result item before a later argument's
/// activation can change it (<see cref="OperandOrder"/>). A hoist is EXACT only where the reference is unconditionally
/// evaluated exactly once per statement execution; every conditionally- or repeatedly-evaluated CONDITION
/// window (a PERFORM UNTIL/VARYING UNTIL condition, a SEARCH WHEN, an EVALUATE object term, a non-first
/// AND, OR or XOR operand) instead drains its suffix into a per-evaluation <see cref="BoundUdfEvaluated"/> wrapper
/// (<see cref="OperandEvaluationWindow.AttachPerEvaluation(BoundCondition, OperandEvaluationWindow.PendingMark)"/> — §2023:8.8.4.13 GR2 "if and when the conditions containing them are
/// evaluated"); every repeatedly-evaluated OPERAND window — a PERFORM VARYING BY operand and an AFTER level's
/// FROM operand, §2023:14.9.28.4 GR12's "each time … is used in a setting or augmenting operation" — drains its
/// suffix into the expression twin <see cref="BoundUdfEvaluatedExpr"/>. No window stages
/// loud: an EVALUATE selection subject binds once for the statement — a <b>value</b> subject's value
/// materialized into §2023:14.9.25.4 GR1's intermediate result item, a <b>condition</b> subject's
/// TRUTH value into a one-position boolean intermediate (§2023:14.9.13.4 GR3e), and a
/// partial-expression object splices that one value in rather than re-binding the subject — so the statement
/// hoist is EXACT for every subject.
/// Emission is
/// 100% existing surface:
/// <c>CallEmitCall</c> → <c>ProgramRegistry.CallProgram</c>; FUNCTION-ID units already emit as callable
/// program classes with the RETURNING carrier.
/// P7 Step 10k: a real collaborator over <see cref="BinderContext"/>, landed TOGETHER with
/// <see cref="IntrinsicBinder"/> (the argument bind reaches back into its <c>BindArgOperand</c>). The
/// user functions a reference names are the symbol table's (<c>RepositoryPrototypeBinder.ResolveFunctions</c>, docs/rearchitecture/
/// DESIGN-listing.md section 6.7.1, step 6b slice 7), handed in as the reference's identified prototype; the statement-scoped mark/drain
/// suffix protocol over the pending list is <see cref="OperandEvaluationWindow"/>'s, which the host's BindStatement
/// and BindFlatSequence chokepoints ask. The line-65 <c>ConstructRegistry.Check</c> stays THE documented bind-time
/// gate exception (fires on RECOGNITION, pre-hoist), moved VERBATIM.</summary>
internal sealed class UdfBinder(BinderContext ctx, StatementBinder host)
{
    /// <summary>The statement-scoped pre-op list this binder registers each activation on: the shared
    /// <see cref="ProcedureBindState.PendingPreOps"/>, which <see cref="OperandEvaluationWindow"/> marks and drains.</summary>
    private DrainQueue<BoundStatement> Pending => ctx.Data.Procedure.PendingPreOps;

    /// <summary>Bind one user-function reference (the <see cref="BindIntrinsicCore"/> dispatch target for a
    /// REPOSITORY-declared name, which per §2023:12.3.8.4 GR12 refers to the user function and never a same-named
    /// intrinsic): resolve the signature, bind the arguments in the §2023:8.4.3.2.4 GR5 manner, synthesize the
    /// result temporary, register the hoisted activation, and return the temp-reading expression. <paramref name="function"/> is
    /// what the reference's function-prototype-name identified (<c>SymbolTable.Identify</c>, <see cref="NameClass.FunctionPrototype"/>).</summary>
    internal BoundExpr UdfBindCall(FunctionPrototypeReference function, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        string name = function.Word;
        // INTRODUCTION gate: user-defined functions are COBOL-2002+ (§2023:9.4 / §2023:12.3.8; 0900 below 2002). It fires on
        // RECOGNITION — a below-2002 UDF reference is an edition violation independent of whether the function is
        // DEFINED (a locate miss is 1505 / EC-FUNCTION-NOT-FOUND). A bound-arm gate on the hoisted BoundCallProgram
        // loses it when the reference errors before the hoist (UdfInvocationTests.BinderGate_0900_At85), so it stays
        // BIND-TIME here until Step 14h moves ALL introduction gates to the presence-based post-bind parse-arm.
        ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition, Constructs.UserFunctionInvocation2002,
            $"FUNCTION {name.ToUpperInvariant()}");

        // A specifier refused where it is written — its AS literal-5 (§2023:12.3.8.3 SR2) or no provider answering it (REPO-1,
        // §2023:12.3.8.3 SR10) — registers no prototype and is on the refusal ledger; the reference is its cascade and adds no
        // COBOL1505. Asked BEFORE the table: a refused specifier must not let the bare word resolve to a same-named function of
        // the group.
        if (ctx.Edition.NoteCauseReportedAtEntry(function.Specifier))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name}");
        if (function.Signature is not { } fn)
        {
            ctx.Edition.Error(DiagnosticCatalog.UserFunctionPrototypeUnresolved,
                $"FUNCTION {name.ToUpperInvariant()} is declared in the REPOSITORY paragraph but the compilation "
                + "group contains neither a FUNCTION-ID definition specified BEFORE this source element nor a "
                + $"FUNCTION-ID … IS PROTOTYPE for it ({FunctionDetailsRule}: a definition that follows this "
                + "element is not \"specified previously\") — declare a function prototype "
                + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:11.4 / §2002:12.2.7.2 SR10", "§2023:11.5 / §2023:12.3.8.3 SR10",
                    y2014: "§2014:11.5 / §2014:12.3.7.2 SR10")}) so its signature is available for a separately-compiled or later target, or place the "
                + "definition ahead of this element");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name}");
        }
        return UdfActivate(name, fn, argCtxs, pointer: null);
    }

    /// <summary>The rule that says where a function's details come from: a definition specified previously, then a prototype.</summary>
    private string FunctionDetailsRule => ctx.Edition.Edition.CiteRuleFrom2002("§2002:12.2.7.3 GR11a / §2002:12.2.7.3 GR11b",
        "§2023:12.3.8.4 GR11a / §2023:12.3.8.4 GR11b", y2014: "§2014:12.3.7.3 GR11a / §2014:12.3.7.3 GR11b");

    /// <summary>Bind one function-identifier written with FUNCTION-POINTER-NAME-1 (ISO §2023:8.4.3.2). §2023:8.4.3.2.4 GR4: "the function prototype specified in the TO
    /// phrase of the USAGE clause in the definition of function-pointer-name-1 is used to determine the
    /// characteristics of the activated element and the function to be activated", and GR1 takes the result's
    /// description from that prototype's RETURNING item — so this is the prototype activation of
    /// <see cref="UdfBindCall"/> with ONE difference: the activated function is whichever one the pointer holds
    /// at run time (GR6c), NULL raising EC-FUNCTION-PTR-NULL. <paramref name="pointer"/> is the resolved
    /// function-pointer item; the §2023:8.4.3.2.3 SR4 category test was made by the caller.</summary>
    internal BoundExpr UdfBindPointerCall(Place pointer, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        string name = pointer.Item.CobolName ?? "function-pointer";
        // The same RECOGNITION gate as the prototype form (the FUNCTION-POINTER usage is itself 2014-gated at its
        // declaration, so below 2002 this reference is already one edition violation deep).
        ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition, Constructs.UserFunctionInvocation2002,
            $"FUNCTION {name.ToUpperInvariant()}");
        // The mandatory `[TO] function-prototype-name-1` operand (§2023:13.18.60.2, unbracketed) is screened at the
        // declaration (COBOL1958); an item missing it has already been reported, so there is no prototype to
        // take GR4's characteristics from and nothing further to say here.
        if (ctx.Symbols.Prototypes.FunctionPrototypeOf(pointer.Item) is not { } prototype)
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name}");
        string proto = prototype.Word;
        if (ctx.Edition.NoteCauseReportedAtEntry(prototype.Specifier))   // the same cascade
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name}");
        if (prototype.Signature is not { } fn)
        {
            ctx.Edition.Error(DiagnosticCatalog.UserFunctionPrototypeUnresolved,
                $"FUNCTION {name.ToUpperInvariant()}: function-pointer '{name}' is restricted to function-prototype "
                + $"'{proto.ToUpperInvariant()}', but the compilation group contains neither a FUNCTION-ID "
                + $"definition specified before this source element nor a FUNCTION-ID … IS PROTOTYPE for it ({FunctionDetailsRule}) "
                + "— the prototype supplies the characteristics of the activated function "
                + $"({ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.4.2.2.3 GR4", "§2023:8.4.3.2.4 GR4")}) and the result's description");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name}");
        }
        return UdfActivate(name, fn, argCtxs, new BoundFieldOperand(pointer));
    }

    /// <summary>⛔ THE ONE PROTOTYPE ACTIVATION — both function-identifier forms that name a prototype
    /// (function-prototype-name-1 and, through its USAGE TO phrase, function-pointer-name-1) bind their
    /// arguments, result temporary and hoisted activation HERE, so the §2023:14.8.2 / §2023:14.8.3 conformance and the
    /// GR5 argument manner cannot drift between them. <paramref name="pointer"/> null activates the prototype's
    /// own externalized function (GR3); non-null activates the function the pointer holds (GR6c).</summary>
    private BoundExpr UdfActivate(string name, UserFunctionSignature fn,
        IReadOnlyList<Core.FunctionArgumentContext> argCtxs, BoundFieldOperand? pointer)
    {
        if (fn.Returning is null)
        {
            // §2023:14.2.2 SR3: "The RETURNING phrase shall be specified in a function definition and in a function prototype
            // definition." A definition of this compilation group without it was refused once, at its FUNCTION-ID (COBOL1507),
            // and the activation is that refusal's cascade (kb/Work PB7364). A signature from elsewhere that lacks it is
            // refused here, under the same rule.
            if (!ctx.Edition.NoteCauseReportedAtEntry(fn.Definition))
                ctx.Edition.Error(DiagnosticCatalog.FunctionIdReturningRequired,
                    $"FUNCTION {name.ToUpperInvariant()}: the function \"{fn.Externalized}\" specifies no RETURNING phrase, so it delivers "
                    + "no result to activate; the RETURNING phrase shall be specified in a function definition and in a function "
                    + "prototype definition (" + ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.1.2 SR3", "§2023:14.2.2 SR3", "§2014:14.2.2 SR3") + ")");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name} RETURNING");
        }

        // ⛔ THE RESULT TEMPORARY HAS NO CATEGORY RESTRICTION OF ITS OWN (§2023:8.4.3.2.4 GR1 — the temp's "description, class,
        // and category" ARE the RETURNING item's). The one category a function cannot return, index (§2023:13.18.60.3 SR10), is
        // refused at the function's own header (ProcedureHeaderScreen.ReturningIndexItem), not here. Every category the data model can describe — fixed-point and floating-point
        // numeric, alphanumeric/alphabetic, numeric-edited, national, boolean, data pointer, object
        // reference, and a group of any shape (character image, binary / packed / float leaves, strongly typed,
        // internal REDEFINES, variable length) — is carried: the temp clones the full description, every operand
        // chokepoint maps the read to a BoundFieldOperand (category drives MOVE Table-16 legality, relation class
        // dispatch, DISPLAY rendering, the boolean-expression channel and the LENGTH fold), and the CALL-ABI
        // RETURNING delivery (ActivationCrossing.Of / CobolArgAdapt.StoreReturn) places the value by the
        // receiver's own crossing form. No list of "named residues" refuses whole
        // categories of legal source as COBOL1510 here: the CALL path the activation shares handles
        // every one of them.

        // Arguments: one typed operand per argument parse tree, through the SAME BindArgOperand the intrinsic
        // path uses (the ONE argument pipeline). NO table(ALL) expansion here — §2023:9.4 (:12529): "arguments and
        // returned values for user-defined functions may not use the word ALL as a subscript" (an ALL subscript
        // fails resolution and stays a loud named operand). An OMITTED argument (the third arm of
        // the omitted-argument model, beside CALL's and INVOKE's) is a null operand here, checked against
        // §2023:8.4.3.2.3 SR9 below where the formal is known.
        // ⛔ §2023:8.4.3.2.4 GR2 — the arguments evaluate "individually in the order specified in the list of arguments, from
        // left to right": the window records each operand and the pre-ops it registered, and Freeze below stores an
        // earlier argument's value before a later argument's activation can change it (OperandOrder).
        int beforeArguments = Pending.Mark();
        using var order = host.OperandOrder.Open();
        using var crossing = ctx.Data.Procedure.ShowsValues.Push(false);   // an argument is evaluated for its formal parameter (§2023:14.2.3 GR9), whatever shows the function's result
        var operands = new List<BoundOperand?>();
        foreach (var a in argCtxs)
            operands.Add(a.OMITTED() is not null ? null : host.Intrinsic.BindArgOperand(a, function: null));

        // Positional correspondence (§2023:14.8.2.1): one argument per USING formal, "with the exception of trailing
        // formal parameters that are specified with an OPTIONAL phrase in the procedure division header of the
        // activated element and omitted from the list of arguments" — the callee's program-ABI adapters answer a
        // missing trailing slot as the omitted carrier (§2023:8.4.3.2.4 GR7), exactly as they do for CALL.
        if (host.Params.CountViolated(fn.Formals, operands.Count, f => f.Optional))
        {
            ctx.Edition.Error(DiagnosticCatalog.UserFunctionArgumentRule, pointer is null && fn.Formals.Count == 0
                ? $"FUNCTION {name.ToUpperInvariant()}: {host.Intrinsic.ParenthesisNotOfTheFunction}"
                : $"FUNCTION {name.ToUpperInvariant()} takes {fn.Formals.Count} argument(s); {operands.Count} "
                + "given — arguments correspond positionally to the function's PROCEDURE DIVISION USING "
                + "formals, and only trailing OPTIONAL formals may be omitted ("
                + EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ArgumentCount) + ")");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name} arity");
        }

        // ⛔ §2023:8.4.3.2.3 SR13 — "If function-prototype-name-1 or function-pointer-name-1 is specified, the rules for
        // conformance specified in 14.8.2, Parameters and 14.8.3, Returning items, apply" — asked of THE ONE argument
        // half of §2023:14.8.2 the Format-2 CALL asks too (ParameterConformance). Without it
        // a PIC X(4) identifier would alias a PIC 9(4) BY REFERENCE formal and an OBJECT REFERENCE C1 ONLY argument
        // would reach an OBJECT REFERENCE C1 formal with no diagnostic. §2023:14.8.3 needs no screen here: the result temporary IS a clone of the
        // RETURNING item (GR1), so the returning pair conforms by construction.
        var site = new ActivationSite($"FUNCTION {name.ToUpperInvariant()}",
            ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.2.2 SR11", "§2023:8.4.3.2.3 SR13", y2014: "§2014:8.4.2.2.2 SR13"),
            DiagnosticCatalog.FunctionArgumentConformance);
        var callArgs = new List<BoundCallArg>(operands.Count);
        for (int i = 0; i < operands.Count; i++)
        {
            if (operands[i] is not { } operand)
            {
                // §2023:8.4.3.2.3 SR9: "If the word OMITTED is specified, the OPTIONAL phrase shall be specified for the
                // corresponding formal parameter." The argument then crosses as the null carrier (§2023:14.9.4.4 GR11's
                // shape, which CallEmitter renders for every Omitted BoundCallArg) and GR7 holds in the function.
                if (!fn.Formals[i].Optional)
                {
                    ctx.Edition.Error(DiagnosticCatalog.FunctionOmittedNeedsOptional,
                        $"FUNCTION {name.ToUpperInvariant()} argument {i + 1}: OMITTED corresponds to formal "
                        + $"parameter '{fn.Formals[i].Item.DisplayName}', which the function's procedure division "
                        + "header does not describe with the OPTIONAL phrase (ISO §2023:8.4.3.2.3 SR9)");
                    return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name} argument {i + 1} OMITTED");
                }
                callArgs.Add(new BoundCallArg(CobolPassMode.Reference, null, null, Omitted: true) { Formal = fn.Formals[i].Item });
                continue;
            }
            // ⛔ An argument the operand binder already answered for: a refusal reported the rule the source
            // breaks (an undefined name, a phrase word, an ALL subscript), and an unbuilt shape is on the ledger the statement
            // funnel announces (COBOL1756). The activation carries that one failure and reports nothing of its own; a second
            // error here named a capability gap where the source was simply wrong.
            if (operand is BoundOperandError failed) return BoundFailure.Carry<BoundExprError>(failed.Feature, failed.IsUnbuilt);
            var formal = fn.Formals[i];
            // §2023:8.4.3.2.3 SR10 (§2002:8.4.2.2.2 SR8, §2014:8.4.2.2.2 SR10): when the formal corresponding to argument-1 is specified with a BY VALUE phrase,
            // argument-1 shall be of class numeric, object, or pointer. Checked HERE (the one place the
            // formal↔argument pairing exists); the header side's SR2 already restricted the FORMAL. The class is
            // the ONE answer CALL's §2023:14.9.4.3 SR22 screen asks (ParameterConformance.ValueArgumentClass) — the item's
            // CATEGORY is not what is tested, because a USAGE INDEX item (category numeric in the storage
            // model, class index by §2023:13.18.60.4 GR10) would pass it. Fail-open on an undecidable
            // class, exactly as the CALL screen does.
            if (formal.ByValue && ParameterConformance.ValueArgumentClass(operand)
                    is { } cls and not (CobolClass.Numeric or CobolClass.Object or CobolClass.Pointer))
            {
                ctx.Edition.Error(DiagnosticCatalog.ByValueArgumentClass,
                    $"FUNCTION {name.ToUpperInvariant()} argument {i + 1} is of class "
                    + $"{IntrinsicArgumentRules.ClassNameOf(operand, cls)}; an argument passed to a BY VALUE formal parameter "
                    + "shall be of class numeric, object, or pointer ("
                    + ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.2.2 SR8", "§2023:8.4.3.2.3 SR10", y2014: "§2014:8.4.2.2.2 SR10") + ")");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {name} argument {i + 1} BY VALUE class");
            }
            // Every argument FORM §2023:8.4.3.2.3 SR8 names has an arm in UdfArg, so an operand it has no arm for is a bound
            // shape this binder has not learned: WiseOwl COBOL's gap, announced once by the statement funnel (COBOL1756), never
            // a source diagnostic.
            if (UdfArg(operand, argCtxs[i], formal) is not { } arg)
                return BoundFailure.Unbuilt<BoundExprError>(ctx.Edition, $"FUNCTION {name.ToUpperInvariant()} argument {i + 1}");
            // §2023:8.4.3.2.3 SR14: with a BY REFERENCE formal and a bit data item argument, the argument "shall be
            // described such that it is aligned on a byte boundary", with literal-only subscripts and ref-mod
            // leftmost position — the SAME proof CALL's §2023:14.9.4.3 SR6 asks, so it is the same method.
            if (!formal.ByValue && operand is BoundFieldOperand { Place: var bitPlace } && BitLayout.IsBitItem(bitPlace.Item))
                host.Params.ScreenBitAlignment(bitPlace, DiagnosticCatalog.FunctionBitAlignment,
                    $"FUNCTION {name.ToUpperInvariant()} argument {i + 1}", BitAlignmentStatement.Function);
            host.Params.CheckArgument(formal.Item, arg, i + 1, site);
            callArgs.Add(arg);
        }

        // GR2's order for the arguments whose VALUE is read at the activation (BY CONTENT / BY VALUE): a BY REFERENCE
        // identifier designates the caller's storage, and GR6a hands the activated function "the values of argument-1
        // … at the time control is transferred", so it is identified where it is written and never frozen. The conformance above ran on the operands as
        // written; the crossing reads the intermediate result item (BoundCallArg.Holding).
        var frozen = order.Freeze(operands.Where((o, i) => o is not null
            && callArgs[i] is { Omitted: false, Mode: not CobolPassMode.Reference }).Select(o => o!),
            identified: operands.Where((o, i) => o is not null && callArgs[i].Mode is CobolPassMode.Reference).Select(o => o!));
        if (frozen.Count > 0)
            for (int i = 0; i < operands.Count; i++)
                if (operands[i] is { } written && frozen.TryGetValue(written, out var held))
                    callArgs[i] = callArgs[i].Holding(held);

        // The caller-side result temporary (§2023:8.4.3.2.4 GR1 :6963 — "the description, class, and category of
        // the temporary data item is that specified by the description in the linkage section of the item
        // specified in the RETURNING phrase"), declared like any other item via the Roots pipeline. A GROUP
        // model deep-clones its subtree (CompilerTemps.Create's group leg) so the FieldEmitter declares the
        // struct with its AsImage/FromImage codec — the CALL boundary's group crossing form.
        var temp = ctx.Data.Temps.Create(fn.Returning, "__FNRES-", "__fnres", name,
            $"FUNCTION {name}" + (argCtxs.Count == 0 ? "" : $"({string.Join(" ", argCtxs.Select(static a => WrittenSource.Of(a)))})"));
        // A result whose values ride managed slots is delivered into the temporary's AREA.
        ctx.Data.ClaimTemporarySlotCarriedCell(temp, "FUNCTION result temporary");
        if (ctx.Refs.Places.ResolveItem(temp) is not { } tempPlace)
            return BoundFailure.Unbuilt<BoundExprError>(ctx.Edition, $"FUNCTION {name} result temporary");

        // The activation names the callee by its EXTERNALIZED name — the key ProgramRegistry holds it under
        // (§2023:8.3.2.2 2); ordinarily identical to fn.Name, and the AS literal when FUNCTION-ID wrote one).
        // Through a function-pointer the callee is whatever the pointer HOLDS when the activation runs (GR6c):
        // the pointer operand rides DynamicName and the emitter's pointer arm reads its carrier.
        // ⛔ The function lane takes the CALL's rule (DESIGN-external-repository §4.2): unless the activated
        // function is a definition this compilation group compiles (§2023:12.3.8.4 GR11a, or §2023:8.4.6.6's own definition), it
        // may have been recompiled with another signature since §2023:8.4.3.2.3 SR13 checked it here, so every operand is
        // described for §2023:14.9.4.4 GR3d's run-time check — through a function-pointer always (GR6c: whatever it holds).
        bool calleeCompiledHere = pointer is null && fn.DefinitionCompiledHere;
        if (!calleeCompiledHere)
            for (int i = 0; i < callArgs.Count; i++)
                callArgs[i] = CallBinder.Described(host, ctx.Symbols, callArgs[i], ctx.Edition.Edition);
        var returningDescription = calleeCompiledHere ? null : ActivationDescriptions.OfPlace(tempPlace, host.OoClasses, ctx.Edition.Edition);
        // §2023:14.9.4.4 GR3a — the activation's aliasing operands are identified where it begins, as a CALL statement's are.
        var identification = new OperandIdentification(ctx.Data);
        var (identifiedArgs, identifiedReturning) = CallBinder.IdentifyAliasing(identification, callArgs, tempPlace);
        var identify = identification.Step();
        host.Window.MarkArgumentSteps(beforeArguments);   // §2023:8.4.3.2.4 GR6a
        Pending.Add(pointer is null
            ? new BoundCallProgram(fn.Externalized, null, identifiedArgs, identifiedReturning, null, null)
                { IsFunction = true, CalleeSignatureKnown = true, CalleeCompiledHere = calleeCompiledHere, ReturningDescription = returningDescription, Identify = identify }
            : new BoundCallProgram(null, pointer, identifiedArgs, identifiedReturning, null, null)
                { IsFunction = true, IsPointerTarget = true, CalleeSignatureKnown = true, ReturningDescription = returningDescription, Identify = identify });
        // The reading expression: a BoundNumRef over the temp's Place. Every general-operand chokepoint
        // (MOVE source, DISPLAY, relation operands, function arguments — IntrinsicBinder.OperandOf) maps it
        // to a BoundFieldOperand, whose Place.Item carries the cloned category into Table-16 legality, the
        // relation class dispatch, and the LENGTH fold. In a genuinely NUMERIC context (COMPUTE/arithmetic)
        // the temp behaves exactly like a same-category data item — the §2023:14.9.25.4 GR6 unsigned-integer
        // decode for alphanumeric/national, the GR5 de-edit for numeric-edited (NumericRenderer.FieldNum).
        return new BoundNumRef(tempPlace);
    }

    /// <summary>One bound argument in its ISO §2023:8.4.3.2.4 GR5 manner, for every argument FORM §2023:8.4.3.2.3 SR8 names:
    /// <list type="bullet">
    /// <item>c) a formal specified BY VALUE ⇒ BY VALUE for every shape — the caller snapshots the value and the
    /// callee adopts the §2023:14.2.3 GR10 detached copy (SR10 has already screened the class).</item>
    /// <item>a) an identifier "that is permitted as a receiving operand, other than an object property or object
    /// data item" (<see cref="IsReferenceIdentifier"/>) ⇒ BY REFERENCE over the caller's storage.</item>
    /// <item>b) "a literal, an arithmetic expression, a boolean expression, an object property, object data item, or
    /// any identifier that is not permitted as a receiving operand" ⇒ BY CONTENT: a private-copy cell (the runtime
    /// <c>CobolArgAdapt</c> profile adaptation realizes the §2023:14.2.3 GR9 copy-in conformance to the formal). A
    /// CONSTANT RECORD item is such an identifier (§2023:13.18.15.3 SR2), so the function's stores into its formal do not
    /// overwrite the structured constant. A boolean expression rides the same BY CONTENT
    /// boolean value channel as CALL's boolean-expression-1 (<see cref="BoundCallArg.ContentBool"/>); a figurative
    /// constant or ALL literal is a literal wherever 'literal' appears in a rule (§2023:8.3.3.6.3 SR1), and its crossing
    /// fills the formal (<c>CallArgumentNodes.FigurativeArgument</c>, §2023:8.3.3.6.4 GR2), except that ZERO into a numeric
    /// formal is the numeric literal 0 (<see cref="ParameterConformance.ArgumentForFormal"/>).</item>
    /// </list>
    /// Null = an operand shape no arm has learned (the caller announces it as unbuilt; a refused operand never reaches here).</summary>
    /// <remarks>Every arm records <see cref="BoundCallArg.Formal"/>: §2023:14.2.3 GR9's second branch names "a
    /// function" outright, so a UDF argument's crossing into a numeric formal is the ACTIVATING element's
    /// COMPUTE, and this binder has the formal in hand.</remarks>
    private BoundCallArg? UdfArg(BoundOperand op, Core.FunctionArgumentContext a, LinkageFormal formal)
    {
        BoundCallArg? arg = op switch
        {
            BoundFieldOperand f => new BoundCallArg(
                formal.ByValue ? CobolPassMode.Value
                : IsReferenceIdentifier(a, f.Place) ? CobolPassMode.Reference
                : CobolPassMode.Content, f.Place, null),
            // A class-boolean value has no BY VALUE crossing (SR10 refused it above).
            BoundBoolOperand b => new BoundCallArg(CobolPassMode.Content, null, null) { ContentBool = b.Expr },
            BoundNumericLiteral or BoundStringLiteral or BoundFigurative or BoundAllLiteral or BoundComputedOperand
                => new BoundCallArg(formal.ByValue ? CobolPassMode.Value : CobolPassMode.Content, null, op),
            // §2023:8.4.3.10.3 SR1a: the predefined NULL "as an argument in … a function-prototype format function
            // activation" — it references no storage-section item, so it crosses BY CONTENT (BY VALUE to a BY VALUE
            // formal) as the storage-free NULL carrier CallEmitter renders for every lane.
            BoundPredefinedNull => new BoundCallArg(formal.ByValue ? CobolPassMode.Value : CobolPassMode.Content, null, op),
            // An ADDRESS-IDENTIFIER (§2023:8.4.3.1.2 Format 9) is "any identifier that is not permitted as
            // a receiving operand" (GR5 b) — a unique pointer item created at the reference — so it crosses BY
            // CONTENT (BY VALUE to a BY VALUE formal, SR10's class pointer) on the carrier CALL's address argument
            // uses (CallBinder.AddressArg), never by reference to storage it does not have.
            BoundAddressOperand ao => new BoundCallArg(formal.ByValue ? CobolPassMode.Value : CobolPassMode.Content, null, null)
            { DataAddress = ao.Data, ProgramAddress = ao.Program },
            _ => null,
        };
        return arg is null ? null : arg with { Formal = formal.Item, Value = ParameterConformance.ArgumentForFormal(arg.Value, formal.Item) };
    }

    /// <summary>§2023:8.4.3.2.4 GR5a's test — is argument <paramref name="a"/>, bound to <paramref name="place"/>, "an
    /// identifier that is permitted as a receiving operand, other than an object property or object data item"?
    /// Each clause is asked where it is answered: the argument must BE an identifier (a sole data reference that
    /// resolves to a data item — a function-identifier, keyword-omitted or not, is "not specified as a receiving
    /// operand" by §2023:8.4.3.2.3 SR1); an object property and an object data item are named exceptions; and the
    /// receiving-operand prohibitions are the ONE table the receiving chokepoint reports
    /// (<see cref="ExpressionBinder.PermitsReceiving"/>).</summary>
    private bool IsReferenceIdentifier(Core.FunctionArgumentContext a, Place place) =>
        WiseOwl.Cobol.Frontend.Expressions.SoleOperand.DataRef(a.arithmeticExpression()) is { } dref
        && ctx.Refs.Probe(dref) is not null
        && !ctx.Refs.ObjectProperties.IsObjectPropertyReference(dref)
        && !ctx.Data.Oo.IsObjectData(place.Item)
        && host.Expr.PermitsReceiving(dref, place);
}
