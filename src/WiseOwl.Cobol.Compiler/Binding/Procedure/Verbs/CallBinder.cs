// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>
/// The CALL / inter-program slice of the binder (ISO §2023:14.9.4 / §2023:14.9.5 / §2023:14.9.18; deep-dive design
/// INTERPROGRAM_DESIGN). All semantic resolution happens here ONCE — target form, the GR5 transitive
/// pass-mode threading, the receiving-operand checks, and the per-edition gates (the G1 four-compilers rule:
/// the complete behavior where the edition HAS the construct, a targeted COBOL08xx diagnostic where it
/// lacks it — see the deep-dive "Edition gating" section). P7 Step 10j: a real collaborator over
/// <see cref="BinderContext"/>; the two hooks that outlive the batch stay HOST edges — <c>InMethod</c>/
/// <c>OoBindMethodGoback</c> (the OO half converts LAST, 10s) and <c>EcBindRaising</c> (EcBinder lands 10r).
/// The 0884/0880 gates moved VERBATIM incl. the 0880 bare-GOBACK null-condition that encodes the
/// 0900-subsumption contract with the VersionConformancePass. The five bound types stayed in
/// <c>Binding/Bound/BoundCall.cs</c>.</summary>
internal sealed class CallBinder(BinderContext ctx, StatementBinder host)
{
    /// <summary>⛔ WHETHER THIS EDITION HAS PROGRAM-PROTOTYPE-NAMES AT ALL — the ONE edition read that routes a
    /// bare word written where CALL's identifier-1 or CANCEL's identifier-1 stands. ISO/IEC 1989:2002 introduced them
    /// (its clause 8.4.5.7, the 2023 §2023:8.4.6.8: "the program-name of a containing program definition or a program-prototype-name
    /// declared in the REPOSITORY paragraph"), and with them §2023:14.9.4.2 Format 2's bracket-omitted spelling and §2023:14.9.5.2's
    /// third operand alternative. COBOL-85 has neither: its CALL and CANCEL name a program by literal-1 or by an identifier
    /// that §2023:14.9.4.3 SR1 / §2023:14.9.5.3 SR1 require to be a data item, so below 2002 a word that names no data item is the
    /// §2023:8.4.2.1 undefined reference, even when it spells the element's own or a containing program definition's
    /// program-name, which <c>RepositoryPrototypeBinder.ResolvePrograms</c> registers at every edition. A BEHAVIORAL read
    /// (DESIGN-version-conformance-pipeline §1.1 item 3, the IntrinsicBinder keyword-omission routing's twin): it selects
    /// the meaning and emits nothing, and the construct's own row (program-prototype-name-2002) is the edition fact.</summary>
    private bool ProgramPrototypeNamesExist =>
        ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ProgramPrototypeName2002);

    /// <summary>Bind <c>CALL</c> (ISO §2023:14.9.4 Format 1; design D2 — the uniform opaque ABI call).</summary>
    public BoundStatement BindCall(Core.CallStatementContext call)
    {
        // ── §2023:14.9.4.2 FORMAT 2 ─────────────────────────────────────────────────────────────────────────────────
        // The RENDERED general format (PDF page 619) is
        //     CALL ⎡{ identifier-1 | literal-1 } AS⎤ { NESTED | program-prototype-name-1 }
        // — the optional bracket encloses the target brace AND the word AS, and the outer brace is NOT optional.
        // So Format 2 has TWO spellings, and the compiler must recognize both:
        //   (a) `… AS NESTED` / `… AS program-prototype-name-1` — a SYNTACTIC discriminator (Format 1 has no AS
        //       phrase at all), so the two formats are distinguishable at parse time;
        //   (b) the bracket omitted whole: `CALL program-prototype-name-1`, spelled EXACTLY like Format 1's
        //       `CALL identifier-1`. That one IS semantic, and §2023:14.9.4.4 GR3b) is written for it ("If neither
        //       identifier-1 nor literal-1 is specified, program-prototype-name-1 determines the externalized
        //       program-name of the program being called").
        // Spelling (b) is resolved AFTER the data-reference attempt, below: a word that names a data item stays
        // identifier-1.
        // ⛔ BELOW THE EDITION THAT INTRODUCED THE PROGRAM-PROTOTYPE CALL THERE IS ONE CALL FORMAT.
        // COBOL-85 has no program-prototype-names (ProgramPrototypeNamesExist), so with no AS phrase (itself refused below 2002
        // by `call-as-phrase-2002`) nothing can select Format 2, and every argument's spelling is judged HERE, each one, before
        // the target or any operand resolves: a CALL whose bind fails on an undefined name, or on an earlier refused argument,
        // still reports every spelling COBOL-85 lacks. From 2002 on the format depends on what the target resolves to (a
        // program-prototype-name is Format 2), so the judgement stays in the argument loop below. The two answers must
        // agree, so spelling (b) below asks the same ProgramPrototypeNamesExist: a disagreement would make a bare
        // self-name at 85 a CALL both judged up front AND Format 2.
        var refusedUpFront = new HashSet<Core.CallArgumentContext>();
        bool judgedUpFront = call.callAsPhrase() is null && !ProgramPrototypeNamesExist;
        if (judgedUpFront)
        {
            var carried = CobolPassMode.Reference;
            foreach (var a in call.callUsingPhrase()?.callArgument() ?? [])
            {
                var reduced = ActivationArguments.Reduce(a.expressionArgument());
                if (Format2OnlySpellingOf(a, reduced, carried) is { } spelling && !Format1Narrowing(spelling))
                    refusedUpFront.Add(a);
                // §1985:X.5.2.3 SR4 (Amendment 1): "Identifier-2 must not be a function-identifier." — the operand of
                // both USING phrases, so BY CONTENT as well as the keyword-less argument. The later editions take one in their
                // program-prototype CALL only, as they take a literal, so the edition gate is a construct row, asked here with the other
                // spellings COBOL-85 lacks, and the argument is skipped so the storage-section rule does not refuse it a second time.
                else if (FunctionIdentifierArgumentOf(a, reduced) is { } fnArg
                         && !ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.CallFunctionIdentifierArgument2002))
                {
                    ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.CallFunctionIdentifierArgument2002,
                        $"CALL USING {WrittenSource.Of(fnArg)}");
                    refusedUpFront.Add(a);
                }
                carried = CallArgumentModes.CarriedAfter(a, carried);
            }
        }
        bool asNested = false;
        ProgramPrototype? prototype = null;
        // literal-1, as written or spelled by a constant-name (ISO §2023:13.10.3 SR2), asked ONCE: §2023:14.9.4.3 SR15's
        // presence test, the NESTED scope lookup and the static target all read it.
        var callTarget = call.callTarget();
        var target = callTarget?.sendingOperand();
        ProgramNameOperand? literal1 = Literal1Of(callTarget?.litProgramName1, target?.dataReference());
        if (call.callAsPhrase() is { } asPhrase)
        {
            // The grammar decided the brace: the NESTED keyword arm is a formatWord, recognized
            // through the >>COBOL-WORDS map (ISO §2023:7.3.10.4) — an EQUATEd synonym takes it and an
            // UNDEFINE'd NESTED falls to the program-prototype-name arm, a cobolWord.
            asNested = asPhrase.formatWord() is not null;
            if (!asNested)
            {
                // §2023:14.9.4.3 SR16: "Program-prototype-name-1 shall be specified in a program-specifier in the
                // REPOSITORY paragraph." ONE lookup answers it, because the symbol table's prototypes also register
                // §2023:8.4.6.8's no-specifier spelling (a containing program definition's program-name).
                if (ResolvePrototype(asPhrase.cobolWord(), "CALL AS") is not { } proto) return BoundRejected.Reported(ctx.Edition);
                prototype = proto;
            }
            else
            {
                // §2023:14.9.4.3 SR13: "The NESTED phrase may be specified only in a program definition" — ONE
                // question of the §2023:14.2.2 SR10 enumeration. A two-bit predicate `InMethod || UdfSelfName is not null`
                // would exclude a method and a function but ADMIT a program PROTOTYPE definition — the fifth element, which
                // the rule's "program definition" does not name.
                if (ctx.Enclosing.SourceElement is var element and not SourceElementKind.Program)
                {
                    string noun = element switch
                    {
                        SourceElementKind.MethodDefinition => "method definition",
                        SourceElementKind.ProgramPrototype => "program prototype definition",
                        SourceElementKind.FunctionPrototype => "function prototype definition",
                        _ => "function definition",
                    };
                    return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallAsNestedContext,
                        $"CALL AS NESTED inside a {noun}: the NESTED phrase may be specified only in a program "
                        + $"definition ({CallSyntaxRules.Rule(ctx.Edition.Edition, 13)})");
                }
                // §2023:14.9.4.3 SR15: literal-1 shall be specified, and shall name a COMMON program or a program
                // directly contained in the calling program.
                if (literal1 is null)
                {
                    return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallAsNestedScope,
                        "CALL AS NESTED: literal-1 shall be specified — the NESTED phrase names a contained or "
                        + $"COMMON program by its PROGRAM-ID literal, not through an identifier ({CallSyntaxRules.Rule(ctx.Edition.Edition, 15)})");
                }
            }
        }
        // ⛔ ONE Format-2 callee signature, TWO producers. Everything downstream — GR9's
        // formal-decides mode derivation, SR19/SR21's explicit-phrase agreement, SR24's OPTIONAL correspondence,
        // §2023:14.8.2's argument conformance and §2023:14.9.4.3 SR25→§2023:14.8.3's returning conformance — reads `calleeFormals` /
        // `callee`, never "was this AS NESTED". Wiring the prototype producer therefore delivered the whole
        // §2023:14.8.2/§2023:14.8.3 regime to prototype calls in one assignment rather than by copying seven checks.
        CalleeSignature? callee = null;
        // ⛔ Whether the element this CALL activates is a definition this compilation group compiles — AS NESTED, or a
        // prototype through §2023:12.3.8.4 GR10a)'s definition that names no other program (DESIGN-external-repository §4.2).
        // Only then can the activated program not differ from the signature checked here; otherwise
        // §2023:14.9.4.4 GR3d is asked again at run time against the program actually activated.
        bool calleeCompiledHere = false;
        // The AS NESTED callee's bound formals (§2023:14.9.4.3 SR15 sentence 2 enforced here:
        // the name shall be a directly-contained or visible-COMMON program; the flag is bound and kept, so
        // ProgramTable never resolves ANY outermost program at run time).
        // A program-name literal its edition gate refuses (a national or boolean literal below COBOL-2002) is the statement's
        // one report: the CALL binds quietly, as a statement its own gate refuses does (kb/Work PB7431).
        if (literal1 is { } gated && gated.Form(ctx.Edition.Edition.Year).Fault == ProgramNameFault.RefusedLiteral) return new BoundNop();
        if (asNested && literal1 is { } asLit)
        {
            // The name is read and FORMED by the ONE program-name-literal reader, exactly as the target below is,
            // so the bind-time scope table and the run-time resolver match the same string.
            if (ProgramName(asLit, "CALL AS NESTED", CallProgramNameRule, "§1985:X.5.2.3 SR1") is not { } nestedName)
                return BoundRejected.Reported(ctx.Edition);
            if (host.NestedCallables is { } nc && nc.TryGetValue(new(nestedName), out var sig))
                (callee, calleeCompiledHere) = (sig, true);
            else
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallAsNestedScope,
                    $"CALL AS NESTED \"{nestedName}\": the name shall be a program contained directly within "
                    + $"the calling program, or a visible common program ({CallSyntaxRules.Rule(ctx.Edition.Edition, 15)})");
            }
        }

        // ── Target: literal (static) or identifier (dynamic, resolved at run time — GR3b) ──
        string? literalName = null;
        BoundOperand? dynamicName = null;
        bool isPointerTarget = false;   // identifier-1 is a PROGRAM-POINTER item (§2023:14.9.4.3 SR1; P10 Step 7)
        if (literal1 is { } lit)
        {
            // Through the ONE program-name-literal reader — SR2 admits alphanumeric AND
            // national literals (a hexadecimal literal IS §2023:8.3.3.2 Format 2 of an alphanumeric one), so a
            // STRINGLIT-only read would send N"P" / X".." to a run-time loud on legal source. A constant-name is
            // literal-1 too, so `CALL K` is a static call of the program K's literal names.
            if (ProgramName(lit, "CALL", CallProgramNameRule, "§1985:X.5.2.3 SR1") is not { } pn) return BoundRejected.Reported(ctx.Edition);
            literalName = pn;
            RecordProgramName(callTarget?.litProgramName1, pn);
        }
        // A function-identifier without the word FUNCTION (§2023:8.4.3.2.3 SR2) is the computed target below.
        else if (target?.dataReference() is { } dref && !host.Intrinsic.IsKeywordOmittedFunction(dref))
        {
            // §2023:14.9.4.2 Format 2 spelling (b): with the whole `⎡{identifier-1|literal-1} AS⎤`
            // bracket omitted, the operand IS program-prototype-name-1 and is spelled exactly like identifier-1.
            // The DATA REFERENCE is tried first, and through Probe rather than Resolve because an unresolved
            // Probe reports nothing — so a word that names a data item stays identifier-1 and no program that
            // binds as Format 1 changes meaning. When the AS phrase already named a prototype, identifier-1 IS
            // specified and GR3 b)'s FIRST bullet governs: the item's content is the program-name and the
            // prototype only supplies the characteristics (GR7) — hence the `prototype is null` guard. Below the edition
            // that has program-prototype-names neither arm is taken: the word is identifier-1, and one
            // that names no data item is refused by the resolver as undefined (§2023:14.9.4.3 SR1, §2023:8.4.2.1).
            bool spellingB = prototype is null && ProgramPrototypeNamesExist && ctx.Refs.Probe(dref) is null;
            if (spellingB && BarePrototypeWord(dref) is { } bareWord
                && ctx.Symbols.Identify(bareWord, NameClasses.ProgramPrototype, report: true)?.Symbol is { } bareProto)
                // GR3 b) third bullet: "If neither identifier-1 nor literal-1 is specified,
                // program-prototype-name-1 determines the externalized program-name of the program being
                // called, according to the rules specified in 12.3.8, REPOSITORY paragraph."
                prototype = bareProto;
            else if (spellingB && BarePrototypeWord(dref) is { } declaredWord
                     && ctx.Symbols.Prototypes.DeclaresProgramSpecifier(declaredWord.GetText()))
                // The word is a declared PROGRAM specifier that registered no prototype — no provider answered it (REPO-1 at
                // the specifier, DESIGN-external-repository §8.2 step 4) or its literal-3 was refused (silent: reported at
                // the specifier) — so this is SR16's undeclared prototype, never a data name.
            {
                _ = ResolvePrototype(declaredWord, "CALL");
                return BoundRejected.Reported(ctx.Edition);
            }
            else if (host.Expr.ResolveSending(dref) is var calleeAnswer && calleeAnswer.Place is not { } place)
                return calleeAnswer.Refusal(ctx.Edition);   // the resolver's answer picks the node
            else
            {
                dynamicName = new BoundFieldOperand(place);
                if (Identifier1Screen(dynamicName, WrittenSource.Of(dref), prototype, out isPointerTarget) is { } refused)
                    return refused;
            }
        }
        else if (target is not null)
        {
            // A function-identifier or an inline method invocation is identifier-1 too: an identifier
            // barred only from a receiving operand (§2023:8.4.3.2.3 SR1, §2023:8.4.3.4.3 SR1; §1985:IV.4.3.8.3.3 SR3), whose
            // value names the program, or whose returning item is the program-pointer the CALL activates through.
            dynamicName = host.Move.SendingOperand(target, "CALL target");
            if (Identifier1Screen(dynamicName, WrittenSource.Of(target), prototype, out isPointerTarget) is { } refused)
                return refused;
        }
        else if (prototype is null)
            // The bracket may be omitted only in Format 2, where the outer brace then supplies the operand. With
            // neither a target nor a prototype there is nothing to activate.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "CALL with neither a program identifier or literal nor a "
                + "program-prototype-name: every CALL format names the program to activate (ISO §2023:14.9.4.2)");

        // §2023:14.9.4.4 GR7: "If the NESTED phrase is not specified, program-prototype-name-1 is used to determine
        // the characteristics of the called program." Its externalized name is the program-name whenever
        // identifier-1/literal-1 was not written (GR3 b)), and its signature — when §2023:12.3.8.4 GR10a found the
        // definition in this compilation group — is the ONE callee signature every §2023:14.8.2/§2023:14.8.3 check below
        // reads. A GR10 c) prototype (a separately-compiled program) legally carries none; the locate and the
        // EC-PROGRAM-ARG-MISMATCH conformance check then happen at activation, per GR3 b) and GR3 d).
        if (prototype is { } proto2)
        {
            // GR3 b): with neither identifier-1 nor literal-1 written, the program activated IS the prototype's; a written
            // target names a program by its own value, which only a literal naming that same program pins at bind time.
            bool activatesPrototypeProgram = dynamicName is null
                && (literalName is null || ExternalizedNames.Same(literalName, proto2.ExternalizedName));
            if (literalName is null && dynamicName is null) literalName = proto2.ExternalizedName;
            if (callee is null)
                (callee, calleeCompiledHere) = (proto2.Signature, proto2.DefinitionCompiledHere && activatesPrototypeProgram);
        }
        // Format 2 is selected by the AS phrase OR by a bare program-prototype-name operand (the two spellings of
        // §2023:14.9.4.2 Format 2). Every narrowing below that reads `formatTwo` — Format 1's ban on BY VALUE, on a
        // BY CONTENT literal and on bare non-identifier arguments — therefore relaxes for both.
        bool formatTwo = call.callAsPhrase() is not null || prototype is not null;
        IReadOnlyList<LinkageFormal>? calleeFormals = callee?.Formals;
        // How the shared §2023:14.8.2/§2023:14.8.3 messages below name the callee they resolved. One string, because the
        // CHECKS are one set: only the provenance of the signature differs.
        string calleeWhere = asNested
            ? "CALL AS NESTED"
            : $"CALL of program-prototype '{prototype?.Name}'";
        // §2023:14.9.4.3 SR25 is the rule that imports §2023:14.8.2 into a Format-2 CALL (the function-identifier's twin is
        // §2023:8.4.3.2.3 SR13 — UdfBinder).
        var conformanceSite = new ActivationSite(calleeWhere, CallSyntaxRules.Clause(ctx.Edition.Edition, 25), DiagnosticCatalog.CallArgumentConformance);

        // ── USING arguments — the §2023:14.9.4.4 GR5 TRANSITIVE pass mode: BY REFERENCE is assumed before the
        //    first phrase; each explicit BY REFERENCE / BY CONTENT / BY VALUE phrase applies to every following
        //    bare argument until the next phrase (the legacy CallBinder mode-threading, re-derived from GR5). ──
        var args = new List<BoundCallArg>();
        var mode = CobolPassMode.Reference;
        // ⛔ GR3a: "Arithmetic-expression-1, boolean-expression-1, identifier-1, identifier-2, and identifier-4 are evaluated and item identification
        // is done for identifier-3 at the beginning of the execution of the CALL statement", left to right (§2023:14.6.4 GR7): the program's name
        // or pointer and each argument whose value crosses are held against a later argument's activation, and a BY REFERENCE argument is
        // identified. The rules below are asked of the arguments as written, so the hold is made when they are done.
        var order = host.OperandOrder.Operands();
        if (dynamicName is not null) order.Operand(() => dynamicName);
        var beforeArg = host.Window.Mark;
        int stated = 0;
        void StateArgument()
        {
            if (args.Count > stated)
            {
                int at = stated++;
                order.Bound(beforeArg, args[at].Mode is CobolPassMode.Reference ? null : h =>
                {
                    var written = args[at];
                    args[at] = written.Value is { } value
                        ? written.Holding(h.Operand(value))
                        : written with
                        {
                            Place = written.Place is { } place ? h.Item(place) : null,
                            ContentBool = written.ContentBool is { } boolean ? h.Boolean(boolean) : null,
                        };
                });
            }
            beforeArg = host.Window.Mark;
        }
        foreach (var a in call.callUsingPhrase()?.callArgument() ?? [])
        {
            StateArgument();
            // ⛔ THE KEYWORD-LESS ARGUMENT IS REDUCED ONCE, BEFORE ITS SHAPE IS DISPATCHED (§2023:14.9.4.4 GR8). The
            // parse node is not the meaning: an identifier or a literal that reached the boolean node on a
            // LATER argument's B-operator is identifier-2 / literal-2 all the same, and takes GR9's mode. The boolean
            // arm does not pass such an identifier BY CONTENT: in `USING N B1 B-AND B2` a callee's store into its BY
            // REFERENCE formal must reach N. (The phrase arms reduce their own operands.)
            var bareArg = ActivationArguments.Reduce(a.expressionArgument());
            // ⛔ §2023:14.9.4.2 FORMAT 1'S NARROWING IS ASKED HERE, ONCE PER ARGUMENT, BEFORE ANY ARM. The
            // grammar parses every argument alternative WIDE (the two formats share callArgument), so a Format-2-only
            // spelling reaches an arm that binds it; a narrowing written inside each arm would leave an arm without
            // one (`USING W OMITTED` and `USING BY REFERENCE OMITTED` would compile clean). A new arm is
            // refused by default: Format2OnlySpellingOf names every alternative (CallArgumentFormatDriftTests).
            // ⛔ A NULL THE EDITION DOES NOT HAVE IS AN UNDECLARED USER WORD, WHEREVER THE ARGUMENT WRITES IT.
            // §2023:8.9 reserves NULL from COBOL-2002 only, so at 85 the token names no declared item and the verdict is
            // the §2023:8.4.2.1 undefined reference every other NULL position draws — asked BEFORE the Format-1 narrowing and the
            // BY REFERENCE NULL screen below, which word a predefined address the edition does not have.
            if (IsUndeclaredNullWord(a, bareArg))
            {
                UnreservedKeywordReference.Report(ctx.Edition, "NULL");
                return BoundRejected.Reported(ctx.Edition);
            }
            if (judgedUpFront)
            {
                if (refusedUpFront.Contains(a))
                {
                    mode = CallArgumentModes.CarriedAfter(a, mode);
                    continue;
                }
            }
            else if (!formatTwo && Format2OnlySpellingOf(a, bareArg, mode) is { } format2Only && !Format1Narrowing(format2Only))
                return BoundRejected.Reported(ctx.Edition);
            mode = CallArgumentModes.CarriedAfter(a, mode);
            if (a.callByReference() is { } byRef)
            {
                // §2023:14.9.4.2 Format 2: `[BY REFERENCE] {identifier-2 | OMITTED}`; Format 1 reaches
                // this arm with OMITTED only under the --permissive vendor lane Format1Narrowing admitted it by,
                // and binds it with this same Format-2 meaning.
                if (byRef.OMITTED() is not null)
                {
                // §2023:14.9.4.4 GR11: the omitted argument occupies its position with
                    // the NULL carrier — the callee's Present test, the §2023:8.8.4.8 condition, and §2023:14.9.4.4 GR12's checked
                    // raise all read that one fact. SR24's OPTIONAL correspondence is checked after the loop.
                    args.Add(new BoundCallArg(CobolPassMode.Reference, null, null, Omitted: true));
                    continue;
                }
                if (byRef.addressIdentifier() is { } refAddr)
                {
                    // §2023:14.9.4.3 SR3/SR4 — an address-identifier BY REFERENCE is still a SENDING operand, so it
                    // never meets the receiving chokepoint below.
                    if (AddressArg(refAddr, CobolPassMode.Reference) is not { } ra) return BoundRejected.Reported(ctx.Edition);
                    args.Add(ra);
                    continue;
                }
                // §2023:14.9.4.3 SR3 — BY REFERENCE passes identifier-2, "an address-identifier or a data item defined in
                // the file, working-storage, local-storage, or linkage section". The predefined NULL is an identifier
                // (§2023:8.4.3.1.2 Format 8) that references neither, so it is refused by THAT rule's name;
                // BY CONTENT / BY VALUE NULL are the §2023:8.4.3.10.3 SR1a argument the arms below admit.
                if (byRef.predefinedNull() is not null)
                    return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallOperandSection,
                        $"CALL USING BY REFERENCE NULL: {CallSyntaxRules.Rule(ctx.Edition.Edition, 3)} — identifier-2 \"shall reference an "
                        + $"address-identifier or {StorageSectionRule.CallUsing(ctx.Edition.Edition).Sections}\", and the predefined address "
                        + "NULL is neither; pass it BY CONTENT "
                        + "or BY VALUE");
                if (byRef.receivingIdentifier() is not { } byRefId)
                    return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "CALL USING BY REFERENCE with neither an identifier nor OMITTED "
                        + "(ISO §2023:14.9.4.2)");
                // §2023:14.9.4.3 SR5: identifier-2 BY REFERENCE that is not an address-identifier "is a receiving operand", so
                // SELF, SUPER, an object-view or a function-address-identifier written here is refused by its own §2023:8.4.3
                // rule at the receiving chokepoint.
                if (byRefId.dataReference() is not { } byRefDref)
                {
                    _ = host.Expr.ResolveReceiving(byRefId);
                    return BoundRejected.Reported(ctx.Edition);
                }
                // A BY REFERENCE argument is a RECEIVING operand and rides the ONE receiving
                // chokepoint — a direct Refs.Resolve would bypass the CONSTANT RECORD (§2023:13.18.15.3 SR2),
                // CAPACITY-register (§2023:13.18.38.3 SR30–32), constant-name and LINE-COUNTER screens, letting a
                // structured constant be silently overwritten by the callee (and a CAPACITY register reach
                // PlaceTree.Write's internal throw — an unhandled compiler exception).
                if (host.Expr.ResolveReceiving(byRefDref) is not { } p)
                    return OperandUnresolved(byRefDref, "USING argument");
                ScreenCallOperand(p, byRefDref, CobolPassMode.Reference, formatTwo, isReturning: false);
                args.Add(new BoundCallArg(CobolPassMode.Reference, p, null));
            }
            else if (a.callByContent() is { } byContent)
            {
                // Format 1's `{ identifier-2 } …` includes the address-identifier SR3 names.
                if (byContent.expressionArgument().addressIdentifier() is { } contentAddr)
                {
                    if (AddressArg(contentAddr, CobolPassMode.Content) is not { } ca) return BoundRejected.Reported(ctx.Edition);
                    args.Add(ca);
                    continue;
                }
                // ── ONE OPERAND, THREE CHANNELS — normalized once, by the reduction OoBindInvocationArg asks ──
                // The grammar parses BY CONTENT wide (both formats share this rule). The reduction is
                // §2023:14.9.4.4 GR8's and lives in ONE place, ActivationArguments.Reduce (the BY
                // VALUE arm below and both keyword-less arms read it, and so does every INVOKE argument).
                var (cLit, cBareLit, _, cDref, cBool, cArith, cGrouped) = ActivationArguments.Reduce(byContent.expressionArgument());
                // A bare word that stands for a literal — a constant-name (§2023:13.10.4 GR1) or a symbolic-character
                // (§2023:12.3.7.4 GR11a) — is literal-2, never identifier-2, asked of the ONE alias
                // resolution.
                var cAlias = cDref is null ? null : host.Expr.LiteralAliasOf(cDref);
                // (§2023:14.9.4.2 Format 1's BY CONTENT is `{ identifier-2 } …` and nothing else: Format2OnlySpellingOf
                // refused an expression operand before this arm.)
                // Probe to DISCRIMINATE (the cArith arm below is the legal alternative and its bind demands —
                // R30), then RESOLVE to commit: a probe is unscreened, so its Place must never enter the bound
                // tree (a committed probe Place would let `BY CONTENT E(XE)` with
                // `XE PIC X(4)` compile clean while the BY REFERENCE operand of the same statement draws
                // COBOL0844, and a function-bearing subscript bind occurrence 1).
                // A NON-numeric alias is literal-2 by its own arm; a numeric constant-name keeps the expression arm a
                // written numeric literal takes (RefExpr substitutes it), so the two spellings bind alike.
                if (cAlias is { IsNumeric: false } contentAlias)
                    args.Add(new BoundCallArg(CobolPassMode.Content, null, host.Expr.AliasOperand(contentAlias)));
                else if (cDref is not null && host.Expr.SendingRegisterOperand(cDref) is { } cRegister)
                {
                    if (!formatTwo) ScreenNoSection(SectionDataItem.CounterKind(ctx.Edition.Edition, cDref.Register()), WrittenSource.Of(cDref));
                    args.Add(OperandArg(cRegister, CobolPassMode.Content));   // a counter's value: no program storage holds it
                }
                else if (cDref is not null && ctx.Refs.Probe(cDref) is not null)
                {
                    // Discriminated as identifier-2: the committed answer decides, never a fall-through to the
                    // expression arms.
                    if (host.Expr.ResolveSending(cDref) is var cr && cr.Place is not { } cp) return cr.Refusal(ctx.Edition);
                    ScreenCallOperand(cp, cDref, CobolPassMode.Content, formatTwo, isReturning: false);
                    args.Add(new BoundCallArg(CobolPassMode.Content, cp, null));
                }
                else if (cLit is { } clit)
                    args.Add(new BoundCallArg(CobolPassMode.Content, null, host.Expr.NullAdmittingOperand(clit)));
                else if (cBareLit is { } cbl && host.Expr.NullAdmittingOperand(cbl) is { } cblOp)
                    args.Add(new BoundCallArg(CobolPassMode.Content, null, cblOp));
                else if (cArith is { } cax)
                {
                    // Format-2 arithmetic-expression-1, or a sole function-identifier, method invocation, object-view or SELF (GR8), which
                    // in Format 1 is identifier-2 and owes SR3: bind through the ONE expression path and pass its value.
                    if (!formatTwo && (IsSoleIdentifierExpression(cax) || (cDref is not null && host.Intrinsic.IsKeywordOmittedFunction(cDref))))
                        ScreenSoleIdentifier(cax);
                    args.Add(ExpressionArg(cax, CobolPassMode.Content));
                }
                // `(3)` or `(N)` an operator-free boolean node held inside its grouping parentheses: arithmetic-expression-1,
                // bound as the computed operand it is, never as the literal or identifier it encloses.
                else if (cGrouped is { } cgx)
                    args.Add(OperandArg(host.Cond.Relation.CompoundOperand(cgx), CobolPassMode.Content));
                else if (cBool is { } cbx)
                    args.Add(BooleanContentArg(cbx));
                else
                    return new BoundUnsupported($"CALL USING BY CONTENT argument '{WrittenSource.Of(byContent)}'");
            }
            else if (a.callByValue() is { } byValue)
            {
                // (§2023:14.9.4.2 Format 1 has no BY VALUE arm: Format2OnlySpellingOf refused it before this arm.)
                // BY VALUE (§2023:14.9.4) is a COBOL-2002 introduction, judged with the other Format 1 spellings in
                // Format1Narrowing.
                // identifier-4 as an address-identifier: §2023:14.9.4.3 SR22 admits class pointer BY VALUE, and
                // §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 make each arm "a unique data item of class pointer".
                if (byValue.addressIdentifier() is { } valueAddr)
                {
                    if (AddressArg(valueAddr, CobolPassMode.Value) is not { } va) return BoundRejected.Reported(ctx.Edition);
                    args.Add(va);
                    continue;
                }
                // ── §2023:14.9.4.4 GR8 APPLIES HERE TOO ────────────────────────────────────────────────────────
                // "An argument that consists merely of a single identifier or literal is regarded as an
                // identifier or literal rather than an arithmetic or boolean expression." The printed
                // §2023:14.9.4.2 Format-2 BY VALUE brace is `arithmetic-expression-1 | identifier-4 | literal-2`,
                // and this arm does not bind ALL THREE as arithmetic-expression-1: identifier-4 would lose its
                // own carrier and its own PICTURE meta on the way to CallEmitter.ArgText, which would then spell
                // the crossing `ManagedPointer<Int128>.Cell((Int128)(expr)), 38, scale`: the item's digits
                // replaced by a constant, and a FLOAT item's fractional part TRUNCATED AWAY (e.g.
                // `01 F FLOAT-LONG VALUE 1.5` would reach a `PIC S9(3)V99` BY VALUE formal as 001.00, where
                // §2023:14.2.3 GR10 requires "a COMPUTE statement without the ROUNDED phrase" ⇒ 001.50). The
                // reduction is the SAME one the BY CONTENT arm runs, from the SAME helper.
                var (vLit, _, vSoleNum, vDref, _, vArith, _) = ActivationArguments.Reduce(
                    byValue.literal(), null, null, byValue.arithmeticExpression());
                if (vLit is { } vlit)
                {
                    // §2023:14.9.4.3 SR23 — reported BY NAME. The `literal` alternative exists in `callByValue`
                    // solely so this verdict is the compiler's, with its citation, instead of a raw ANTLR
                    // "no viable alternative" (the numeric spelling never reaches here: `arithmeticExpression`
                    // is the earlier alternative and subsumes every numeric literal and the figurative ZERO).
                    Sr23LiteralIsNumeric(vlit, "BY VALUE");
                    args.Add(new BoundCallArg(CobolPassMode.Value, null, host.Expr.NullAdmittingOperand(vlit)));
                }
                // literal-2 written as a sole numeric literal, its sign included (§2023:8.3.3.3.2 SR2): the literal operand
                // the BY CONTENT and keyword-less spellings bind. Bound as an expression it was a computed
                // operand a reader had to recover the literal from, and that recovery could not tell `(3)` from 3.
                else if (vSoleNum is { } vnum)
                    args.Add(new BoundCallArg(CobolPassMode.Value, null, host.Expr.NumericLiteralOperand(vnum)));
                else if (vDref is not null && host.Expr.LiteralAliasOf(vDref) is { IsNumeric: false } valueAlias)
                {
                    // A non-numeric constant-name or a symbolic-character is literal-2, and SR23 is
                    // asked of the literal it stands for — reported BY NAME, as for the written literal above (a
                    // numeric constant-name keeps the expression arm below, which a written numeric literal takes).
                    Sr23AliasIsNumeric(valueAlias, "BY VALUE");
                    args.Add(new BoundCallArg(CobolPassMode.Value, null, host.Expr.AliasOperand(valueAlias)));
                }
                else if (vDref is not null && host.Expr.SendingRegisterOperand(vDref) is { } vRegister)
                    args.Add(OperandArg(vRegister, CobolPassMode.Value));   // class numeric, so SR22 admits it
                else if (vDref is { } vdref && ctx.Refs.Probe(vdref) is not null)
                {
                    if (host.Expr.ResolveSending(vdref) is var vr && vr.Place is not { } vp) return vr.Refusal(ctx.Edition);
                    // identifier-4 — a SENDING operand (SR17), crossing on ITS OWN carrier and its own
                    // Digits/Scale through the Place arm of CallEmitter.ArgText, exactly as the BY CONTENT
                    // identifier does. Probe-to-discriminate then Resolve-to-commit.
                    // Resolve, never ResolveReceiving: SR17 makes it sending, so the receiving screens do
                    // not apply and their diagnostics would be false rejections.
                    ScreenCallOperand(vp, vdref, CobolPassMode.Value, formatTwo, isReturning: false);
                    // §2023:14.9.4.3 SR22 over the RESOLVED item — the same screen the keyword-less BY VALUE
                    // argument runs. It need not unwrap a BoundComputedOperand to recover the
                    // identifier-ness GR8 says is never lost.
                    ValueClassScreen(new BoundFieldOperand(vp), WrittenSource.Of(vdref));
                    args.Add(new BoundCallArg(CobolPassMode.Value, vp, null));
                }
                else if (vArith is { } vsole && IsSoleIdentifierExpression(vsole))
                {
                    // identifier-4 that is a function-identifier or an inline method invocation (§2023:14.9.4.4 GR8):
                    // a SENDING temporary of ITS OWN class, which SR22 screens as it screens any identifier-4
                    // (a function returning an object reference or a pointer crosses BY VALUE).
                    var soleOperand = ExpressionOperand(vsole);
                    ValueClassScreen(soleOperand, WrittenSource.Of(vsole));
                    args.Add(OperandArg(soleOperand, CobolPassMode.Value));
                }
                else if (vArith is { } vomit && SoleOperand.DataRef(vomit) is { } vomitRef
                         && host.Intrinsic.KeywordOmittedFunction(vomitRef) is { } vomitFn)
                {
                    // the same identifier with the word FUNCTION omitted (§2023:8.4.3.2.3 SR2) -- it parses as a data reference
                    var omittedOperand = IntrinsicBinder.OperandOf(vomitFn, functionValue: true);
                    ValueClassScreen(omittedOperand, WrittenSource.Of(vomit));
                    args.Add(OperandArg(omittedOperand, CobolPassMode.Value));
                }
                else if (vArith is { } vax)
                {
                    // arithmetic-expression-1 — the genuine residue.
                    // ⛔ BindByValueExpr, NOT BindExpr — §2023:14.9.4.3 SR22 governs a BY VALUE operand, not
                    // §2023:8.8.1.1. The production is named arithmeticExpression and binding it as arithmetic put
                    // DA6's §2023:8.8.1.1 screen on it, so an alphanumeric operand was refused with a message about
                    // arithmetic expressions and a "digit-decoding extension" — the right verdict quoting the
                    // wrong rule.
                    var byValueOperand = new BoundComputedOperand(host.Expr.BindByValueExpr(vax));
                    ValueClassScreen(byValueOperand, WrittenSource.Of(vax));
                    args.Add(new BoundCallArg(CobolPassMode.Value, null, byValueOperand));
                }
                else
                    return new BoundUnsupported($"CALL USING BY VALUE argument '{WrittenSource.Of(byValue)}'");
            }
            else if (a.expressionArgument()?.addressIdentifier() is { } bareAddr)
            {
                // A keyword-less address-identifier. Format 1: the prevailing GR5 mode.
                // Format 2: GR9 a)1 assumes BY REFERENCE for an argument that meets SR3 — which names the
                // address-identifier explicitly — and GR9 b) BY VALUE when the corresponding formal is BY VALUE.
                CobolPassMode addrMode = CallArgumentModes.KeywordLessIdentifier(formatTwo, mode,
                    CallArgumentModes.FormalIsByValue(calleeFormals, args.Count));
                if (AddressArg(bareAddr, addrMode) is not { } ba) return BoundRejected.Reported(ctx.Edition);
                args.Add(ba);
            }
            else if (bareArg.Reference is { } bare)
            {
                // §2023:8.4.3.2.3 SR2: a repository function-name written WITHOUT the word FUNCTION parses as a data reference
                // (KeywordOmittedFunction yields to a declared data item) -- it is a function-identifier, so it takes the
                // temporary's arm, never the data item's.
                if (host.Intrinsic.KeywordOmittedFunction(bare) is { } omittedFn)
                {
                    if (!formatTwo && mode is CobolPassMode.Content)
                        ScreenNoSection(SectionDataItem.FunctionValueKind(ctx.Edition.Edition), WrittenSource.Of(bare), vendorLane: true);
                    if (AddBareTemporaryArg(IntrinsicBinder.OperandOf(omittedFn, functionValue: true), WrittenSource.Of(bare)) is { } omittedRefusal)
                        return omittedRefusal;
                    continue;
                }
                // Format 1: a bare argument takes the prevailing transitive mode — §2023:14.9.4.4 GR5 names
                // BY REFERENCE and BY CONTENT only. Format 2: GR5 is a FORMAT 1 rule; GR9
                // takes the keyword-less identifier's mode from the CORRESPONDING FORMAL, resolved at bind
                // through the AS NESTED callee table (the old single transitive `mode` silently passed
                // `USING BY VALUE A B`'s B detached, losing the callee's writeback).
                // ⛔ §2023:14.9.4.4 GR8 FIRST: a constant-name substitutes a LITERAL — §2023:13.10.4 GR1 ("the effect of
                // specifying constant-name-1 in other than this entry is as if literal-1 … were written where
                // constant-name-1 is written") with §2023:13.10.3 SR2 admitting it "anywhere that a format
                // specifies a literal", which the Format-2 figure's literal-2 slot does —
                // so `CALL … AS NESTED USING K` is a bare LITERAL-2 argument, never identifier-2 — and
                // literal-2 never meets Syntax rule 3, so GR9 a)2 assumes BY CONTENT (or GR9 b) BY VALUE).
                // The old arm resolve-RECEIVED it and drew COBOL1548 "constant-name shall not be specified
                // as a receiving operand", rejecting conforming Format-2 source. A symbolic-character
                // is literal-2 the same way — a figurative constant (§2023:12.3.7.4 GR11a), asked of the ONE alias
                // resolution.
                if (formatTwo && host.Expr.LiteralAliasOf(bare) is { } bareAlias)
                {
                    var kMode = NonIdentifierMode();
                    if (kMode is CobolPassMode.Value) Sr23AliasIsNumeric(bareAlias, "a BY VALUE formal parameter");
                    args.Add(new BoundCallArg(kMode, null, host.Expr.AliasOperand(bareAlias)));
                    continue;
                }
                CobolPassMode bareMode = CallArgumentModes.KeywordLessIdentifier(formatTwo, mode,
                    CallArgumentModes.FormalIsByValue(calleeFormals, args.Count));
                // ── §2023:14.9.4.4 GR9 a)2 + §2023:14.9.4.3 SR20 — the leg with no arm at all ────────
                // GR9 a)'s test is SYNTAX RULE 3 ("an address-identifier or a data item defined in the file,
                // working-storage, local-storage, or linkage section"), NOT "the receiving chokepoint accepted
                // it": a)1 assumes BY REFERENCE only when the argument MEETS SR3, and a)2 assumes BY CONTENT
                // when it does not. An OBJECT PROPERTY is the standard's own worked example of the second leg —
                // it is not a data item of any of those four sections, and SR20 names it explicitly as the ONE
                // identifier permitted as a receiving operand for which "BY CONTENT may be omitted". Binding it
                // BY REFERENCE made §2023:8.4.3.9.4's desugar classify the occurrence ReadWrite (BoundStores) and
                // invoke the SET accessor on an operand SR17 calls SENDING. The test is the ONE SR3 question
                // INVOKE's GR6 a) asks too (ParameterConformance), so a special register or
                // factory/instance object data takes the same a)2 leg the property does.
                bool contentAssumed = formatTwo && bareMode is CobolPassMode.Reference && !host.Params.MeetsByReferenceRules(bare);
                if (contentAssumed) bareMode = CobolPassMode.Content;
                // A sending operand resolves through the SENDING resolver: the receiving chokepoint's screens
                // (§2023:13.18.15.3 SR2, the CAPACITY register, LINE-COUNTER) are receiving-operand rules and would
                // be false rejections here.
                // Under Format 1 the BY CONTENT phrase GR5 carries over makes it a sending operand too (SR4).
                Place? bp;
                if (bareMode is not CobolPassMode.Reference)
                {
                    // A counter register is identifier-4 with no storage: GR9 a)2 and b) pass its value.
                    if (host.Expr.SendingRegisterOperand(bare) is { } register)
                    {
                        if (contentAssumed && bare.PAGE_COUNTER() is not null) ReportOmittedContent(bare);
                        if (!formatTwo) ScreenNoSection(SectionDataItem.CounterKind(ctx.Edition.Edition, bare.Register()), WrittenSource.Of(bare));
                        args.Add(OperandArg(register, bareMode));
                        continue;
                    }
                    if (host.Expr.ResolveSending(bare) is var br && (bp = br.Place) is null)
                        return OperandUnresolved(bare, "USING argument", br);
                    if (contentAssumed && !ctx.Refs.ObjectProperties.IsObjectPropertyReference(bare) && host.Expr.PermitsReceiving(bare, bp))
                        ReportOmittedContent(bare);
                }
                else if ((bp = host.Expr.ResolveReceiving(bare)) is null)
                    return OperandUnresolved(bare, "USING argument");
                ScreenCallOperand(bp, bare, bareMode, formatTwo, isReturning: false);
                // §2023:14.9.4.3 SR22's OTHER arm: "identifier-4 OR ITS CORRESPONDING FORMAL
                // PARAMETER is specified with a BY VALUE phrase" — the formal-derived Value mode (GR9 b))
                // must meet the same class screen the explicit BY VALUE arm runs.
                if (bareMode is CobolPassMode.Value)
                    ValueClassScreen(new BoundFieldOperand(bp), WrittenSource.Of(bare));
                args.Add(new BoundCallArg(bareMode, bp, null));
            }
            // §2023:14.9.4.2 Format 2's keyword-less non-identifier arguments: literal-2,
            // arithmetic-expression-1, boolean-expression-1 and OMITTED all print bare in Format 2 (its BY
            // phrases are plain brackets — GR9 a)2 exists precisely for the non-identifier bare argument);
            // Format 1's bare argument is identifier-2 only, which Format2OnlySpellingOf enforced before this
            // chain. A bare non-identifier crosses BY CONTENT semantics (a value, never a writeback carrier).
            else if (a.OMITTED() is not null)
                // §2023:14.9.4.4 GR11 — same carrier as the BY REFERENCE spelling.
                args.Add(new BoundCallArg(CobolPassMode.Reference, null, null, Omitted: true));
            else if (a.expressionArgument()?.literal() is { } bLit)
            {
                // §2023:14.9.4.4 GR9b — BY VALUE is assumed when the corresponding formal is BY VALUE, and the
                // MODE is the mechanism, not a side effect of the copy-out (hard-coding Content would give the VALUE
                // outcome only because a Content literal has no storage to copy
                // back to — right by accident, and it would not survive a change to the copy-out).
                var bLitMode = NonIdentifierMode();
                // §2023:14.9.4.3 SR23's SECOND subject — "or its corresponding formal parameter is specified with
                // the BY VALUE phrase" — which had no reachable arm at all before the mode was derived here.
                if (bLitMode is CobolPassMode.Value) Sr23LiteralIsNumeric(bLit, "a BY VALUE formal parameter");
                args.Add(new BoundCallArg(bLitMode, null, host.Expr.NullAdmittingOperand(bLit)));
            }
            else if (bareArg.Bool is { } bBool)
            {
                // boolean-expression-1 prints ONLY in the BY CONTENT brace of §2023:14.9.4.2 Format 2, so the omitted
                // phrase can only be BY CONTENT; §2023:14.9.4.3 SR19 is then checked against the corresponding formal by
                // the loop below (a BY VALUE formal draws its own diagnostic).
                args.Add(BooleanContentArg(bBool));
            }
            // A literal the reduction recovered from an operator-free boolean node is literal-2, and its mode is GR9's,
            // as the written literal's is (a BY VALUE formal makes it BY VALUE, and SR23 is asked of it).
            else if (bareArg.NonNumericLiteral is { } nbl)
            {
                if (host.Expr.NullAdmittingOperand(nbl) is not { } nblOp)
                    return new BoundUnsupported($"CALL USING argument '{WrittenSource.Of(nbl)}'");
                var nblMode = NonIdentifierMode();
                if (nblMode is CobolPassMode.Value) Sr23LiteralIsNumeric(nbl, "a BY VALUE formal parameter");
                args.Add(new BoundCallArg(nblMode, null, nblOp));
            }
            else if (bareArg.SoleNumericLiteral is { } nNum)
            {
                args.Add(new BoundCallArg(NonIdentifierMode(), null,
                    host.Expr.NumericLiteralOperand(nNum)));
            }
            else if (bareArg.Arith is { } bArith)
            {
                // A SOLE reference or literal never reaches here — the arms above took it (§2023:14.9.4.4 GR8). What is
                // left is a real arithmetic-expression-1: `N + 1` is ONE argument.
                if (IsSoleIdentifierExpression(bArith))
                {
                    // §2023:14.9.4.3 SR5: under Format 1's prevailing BY REFERENCE (GR5) a keyword-less identifier-2 "is a
                    // receiving operand", so SELF, SUPER or an object-view is refused by its own §2023:8.4.3 rule, exactly as
                    // when BY REFERENCE is written — not as a temporary it is not.
                    if (!formatTwo && mode is CobolPassMode.Reference
                        && SoleOperand.OoIdentifier(bArith) is { } oo && ReceivingOperandForms.FormOfOoIdentifier(oo) is { } ooForm)
                    {
                        _ = host.Expr.RefuseNonReceivable(ooForm, oo);
                        return BoundRejected.Reported(ctx.Edition);
                    }
                    // A function-identifier is identifier-2 (§2023:14.9.4.4 GR8), not an expression.
                    if (!formatTwo && mode is CobolPassMode.Content) ScreenSoleIdentifier(bArith);
                    if (AddBareTemporaryArg(ExpressionOperand(bArith), WrittenSource.Of(bArith)) is { } refusal) return refusal;
                    continue;
                }
                AddBareExpressionArg(ExpressionOperand(bArith), WrittenSource.Of(bArith));
            }
            // `(3)` or `(N)` an operator-free boolean node held inside its grouping parentheses: arithmetic-expression-1,
            // never the literal or identifier it encloses (§2023:14.9.4.4 GR8, §2023:8.8.1.1). Bound as
            // the expression it is, it takes GR9 a)2's BY CONTENT, so a callee's store never reaches N.
            else if (bareArg.Grouped is { } bGrouped)
            {
                AddBareExpressionArg(host.Cond.Relation.CompoundOperand(bGrouped), WrittenSource.Of(a));
            }
            else
                return new BoundUnsupported($"CALL USING argument '{WrittenSource.Of(a)}'");
        }
        StateArgument();
        // An argument the up-front judgement refused was skipped above, so the rest bound and reported their own faults;
        // the statement itself is refused.
        if (refusedUpFront.Count > 0)
            return BoundRejected.Reported(ctx.Edition);

        // ⛔ ONE BOOLEAN VALUE CHANNEL for the CALL side, mirroring BoundInvokeArg.ContentBool exactly
        // (the INVOKE half is the same channel). §2023:14.9.4.3 SR17 makes every
        // identifier inside boolean-expression-1 a SENDING operand, and a boolean expression evaluates to a
        // '0'/'1' bit-string VALUE (§2023:8.8.2) whose length is fixed by §2023:8.8.2 GR10 — it is neither an
        // algebraic value nor a storage reference, so it is its own channel rather than a spelling of the
        // arithmetic one. BY CONTENT by construction: an expression has no storage to write back to.
        BoundCallArg BooleanContentArg(Core.BooleanExpressionContext bx)
        {
            var bound = host.Cond.Boolean.BindBoolExpr(bx);
            return new BoundCallArg(CobolPassMode.Content, null, null) { ContentBool = bound };
        }

        // ⛔ A FUNCTION-IDENTIFIER IS AN IDENTIFIER, NOT arithmetic-expression-1 — §2023:14.9.4.4 GR8: "An
        // argument that consists merely of a single identifier or literal is regarded as an identifier or literal rather
        // than an arithmetic or boolean expression." §2023:8.4.3.1.2 makes FUNCTION f(…) Format 1 of an identifier, an inline
        // method invocation Format 4, an object-view Format 5 and SELF / SUPER Format 6, and §2023:8.4.3.2.1 / §2023:8.4.3.4.4 GR1
        // make each reference "the unique data item" (a temporary) its function or method returns. `arithmeticExpression`
        // subsumes all four, so a sole one reached the expression spine and was screened by §2023:8.8.1.1, which refused
        // `BY CONTENT FUNCTION UPPER-CASE(X)` and a function returning an object reference or a pointer as "not a numeric
        // operand" (COBOL0844). The recovery is the ConditionBinder / EvaluateBinder / SET / INVOKE one: the sole
        // identifier binds through its own door; an expression binds as before. A user function's or invocation's result
        // is a temporary data item, so it crosses as a PLACE (the object-reference or pointer SET copy, §2023:14.2.3 GR9, is
        // the place crossing); an intrinsic function's computed value crosses as an operand (CallEmitter.ArgText).
        BoundCallArg ExpressionArg(Core.ArithmeticExpressionContext ax, CobolPassMode argMode) =>
            OperandArg(ExpressionOperand(ax), argMode);


        // §2023:14.9.4.4 GR9b for an arithmetic-expression-1 as for a literal-2: "When the BY VALUE phrase is specified or
        // implied for the corresponding formal parameter, BY VALUE is assumed" (the BY VALUE brace prints
        // arithmetic-expression-1). It was hard-coded BY CONTENT, so `USING (7)` against a BY VALUE formal drew
        // §2023:14.9.4.3 SR19's mode mismatch (COBOL1687) on conforming source. SR22 then screens the value's class.
        void AddBareExpressionArg(BoundOperand operand, string written)
        {
            var exprMode = NonIdentifierMode();
            var exprArg = OperandArg(operand, exprMode);
            if (exprMode is CobolPassMode.Value && exprArg.Value is { } exprValue) ValueClassScreen(exprValue, written);
            args.Add(exprArg);
        }

        BoundOperand ExpressionOperand(Core.ArithmeticExpressionContext ax) =>
            SoleOperand.FunctionCall(ax) is { } sfc ? host.Intrinsic.IntrinsicOperand(sfc)
                : SoleOperand.OoIdentifier(ax) is { } soi ? host.Oo.OoIdentifierOperand(soi)
                : SoleOperand.DataRef(ax) is { } kd && host.Intrinsic.KeywordOmittedFunction(kd) is { } kof
                    ? IntrinsicBinder.OperandOf(kof, functionValue: true)   // §2023:8.4.3.2.3 SR2: the word FUNCTION omitted
                // A sole NUMERIC constant-name is literal-1 (§2023:13.10.4 GR1), the literal a written 42 is: the ONE alias resolution
                // answers it and the operand it substitutes crosses (wrapped as an expression it would
                // reach the MOVE leg of an elementary non-numeric formal as a computed value with no character image).
                : SoleOperand.DataRef(ax) is { } kd2 && host.Expr.LiteralAliasOf(kd2) is { } kalias
                    ? host.Expr.AliasOperand(kalias)
                // A sole numeric LITERAL stays the literal operand, as the relation operand's does (ConditionBinder, §2023:8.8.4.2.1).
                : SoleOperand.NumericLiteralOrZero(ax) is { } knum ? host.Expr.NumericLiteralOperand(knum)
                // Every sole shape (function, OO identifier, keyword-less function, constant-name, literal) has its arm above, so what is left carries an operator, a sign or enclosing parentheses: an
                // ARITHMETIC EXPRESSION (§2023:14.9.4.4 GR8 regards as an identifier or literal only an argument that "consists
                // merely of a single identifier or literal"), whatever tree the binder reduced it to - `(C)` binds to C's
                // BoundNumRef and `(FUNCTION MIN(N 3))` to the sole call's BoundIntrinsicCall.
                : host.Cond.Relation.CompoundOperand(ax);

        // A KEYWORD-LESS function-/method-identifier (Format 1's identifier-2, Format 2's GR9). It is never "a data item
        // defined in the file, working-storage, local-storage, or linkage section" (SR3), so GR9 a)2 assumes BY CONTENT
        // and GR9 b) BY VALUE when the corresponding formal is BY VALUE (the literal's rule, NonIdentifierMode), whose
        // SR22 class screen then applies. In Format 1 it is identifier-2, which SR3 refuses in either mode (ScreenSoleIdentifier says it
        // of BY CONTENT); a prevailing BY REFERENCE (GR5) has no storage to pass, so it is refused under --permissive too.
        BoundStatement? AddBareTemporaryArg(BoundOperand operand, string text)
        {
            if (!formatTwo && mode is not CobolPassMode.Content)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallOperandSection,
                    $"CALL USING {text}: a function-identifier or inline method invocation references a temporary, not "
                    + $"{StorageSectionRule.CallUsing(ctx.Edition.Edition).Sections} ({CallSyntaxRules.Rule(ctx.Edition.Edition, 3)}); "
                    + NoSectionRemedy);
            var temporaryMode = formatTwo ? NonIdentifierMode() : CobolPassMode.Content;
            if (temporaryMode is CobolPassMode.Value) ValueClassScreen(operand, text);
            args.Add(OperandArg(operand, temporaryMode));
            return null;
        }

        // A temporary (a user function's or an invocation's result) is a PLACE; an intrinsic function's value, a folded
        // constant and an expression are OPERANDS (CallEmitter.ArgText's two lanes).
        static BoundCallArg OperandArg(BoundOperand operand, CobolPassMode argMode) =>
            operand is BoundFieldOperand { Place: { } temp }
                ? new BoundCallArg(argMode, temp, null)
                : new BoundCallArg(argMode, null, operand);

        // §2023:14.9.4.4 GR9 for the keyword-less argument at the next position that is not an identifier of storage:
        // the one rule's answer (CallArgumentModes.KeywordLessValue) over the corresponding formal.
        CobolPassMode NonIdentifierMode() =>
            CallArgumentModes.KeywordLessValue(CallArgumentModes.FormalIsByValue(calleeFormals, args.Count));

        // §2023:14.8.2.1 + §2023:14.9.4.3 SR24: with the Format-2 callee's
        // formals known at BIND time — from the AS NESTED containment table or from the program prototype's
        // §2023:12.3.8.4 GR10a definition — the argument COUNT (equality, except trailing OPTIONAL formals omitted)
        // and each written OMITTED's OPTIONAL correspondence are compile-time checks — the design doc's "or
        // diagnostic" lane; the dynamic Format-1 count check (EC-PROGRAM-ARG-MISMATCH) happens at activation.
        if (calleeFormals is not null)
        {
            if (host.Params.CountViolated(calleeFormals, args.Count, f => f.Optional))
                ctx.Edition.Error(DiagnosticCatalog.CallArgumentCount,
                    $"{calleeWhere} supplies {args.Count} argument(s) where the program declares "
                    + $"{calleeFormals.Count} formal parameter(s); {EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ArgumentCount)} requires the counts to be "
                    + "equal, except for trailing formal parameters declared OPTIONAL and omitted");
            for (int i = 0; i < args.Count && i < calleeFormals.Count; i++)
            {
                var f = calleeFormals[i];
                // ISO §2023:14.2.3 GR2's positional correspondence, RECORDED. This loop is where the
                // activating element learns the formal's description, and GR9's second branch / GR10 make the
                // ACTIVATING element perform the argument crossing against it — "a COMPUTE statement without the
                // ROUNDED phrase" for a numeric formal — so the emitter needs the same fact this conformance
                // screen reads. Recorded for EVERY argument, not only the ones a check below rejects. The same
                // formal decides how a figurative ZERO reads (§2023:14.8.2.3.3 2) a)).
                var arg = args[i] with { Formal = f.Item, Value = ParameterConformance.ArgumentForFormal(args[i].Value, f.Item) };
                args[i] = arg;
                if (arg.Omitted)
                {
                    if (!f.Optional)
                        ctx.Edition.Error(DiagnosticCatalog.CallOmittedNeedsOptional,
                            $"CALL USING OMITTED at argument {i + 1}: the corresponding formal parameter "
                            + $"'{f.Item.DisplayName}' is not declared OPTIONAL ({CallSyntaxRules.Rule(ctx.Edition.Edition, 24)})");
                    continue;
                }
                // §2023:14.9.4.3 SR19/SR21: the EXPLICIT phrase's mode must match the
                // corresponding formal's (a keyword-less argument already DERIVED its mode from that formal
                // — GR9 — so only a written phrase can disagree).
                if (arg.Mode is CobolPassMode.Reference or CobolPassMode.Content && f.ByValue)
                    ctx.Edition.Error(DiagnosticCatalog.CallArgumentMode,
                        $"CALL argument {i + 1} passes {(arg.Mode == CobolPassMode.Content ? "BY CONTENT" : "BY REFERENCE")} "
                        + $"where the corresponding formal parameter '{f.Item.DisplayName}' is BY VALUE "
                        + $"({CallSyntaxRules.Rule(ctx.Edition.Edition, 19)})");
                else if (arg.Mode is CobolPassMode.Value && !f.ByValue)
                    ctx.Edition.Error(DiagnosticCatalog.CallArgumentMode,
                        $"CALL argument {i + 1} passes BY VALUE where the corresponding formal parameter "
                        + $"'{f.Item.DisplayName}' is not BY VALUE ({CallSyntaxRules.Rule(ctx.Edition.Edition, 21)})");
                // §2023:14.8.2.3.2 / §2023:14.8.2.2 (BY REFERENCE) and §2023:14.8.2.3.3 (BY CONTENT / BY VALUE), the address-
                // identifier's class-pointer paragraph and the restricted-pointer sentence — THE ONE ARGUMENT HALF
                // OF §2023:14.8.2, shared with the function-identifier's §2023:8.4.3.2.3 SR13 lane so the two
                // activations cannot drift. Run-time it would be EC-PROGRAM-ARG-MISMATCH; at bind it is the design's
                // diagnostic lane.
                else
                    host.Params.CheckArgument(f.Item, arg, i + 1, conformanceSite);
            }
        }

        // ── RETURNING (CALL side) — COBOL-2002+ (deep-dive "Edition gating"); maps to the activation result
        //    delivered through the opaque ABI's returning carrier (§2023:14.2.3 GR7). ──
        Place? returning = null;
        if (call.callReturningPhrase() is { } rp)
        {
            // call-returning-2002: the VersionConformancePass owns the edition gate (Exec Step E).
            // Identifier-3 is a pure receiver — the chokepoint's screens apply.
            // A RETURNING identifier that is no data reference (SELF, NULL, an address-identifier, a view) was refused
            // by its own rule at the chokepoint.
            if (rp.receivingIdentifier().dataReference() is not { } rpRef)
            {
                _ = host.Expr.ResolveReceiving(rp.receivingIdentifier());
                return BoundRejected.Reported(ctx.Edition);
            }
            if (host.Expr.ResolveReceiving(rpRef) is not { } rpl)
                return OperandUnresolved(rpRef, "RETURNING item");
            ScreenCallOperand(rpl, rpRef, CobolPassMode.Reference, formatTwo, isReturning: true);
            ProcedureHeaderScreen.ReturningIndexItem(ctx.Edition, rpl.Item, $"CALL RETURNING item '{WrittenSource.Of(rpRef)}'");
            returning = rpl;
        }
        // §2023:14.9.4.3 SR25 → §2023:14.8.3, RETURNING ITEMS — the half that had NO home at all. SR25
        // makes §2023:14.8.3's rules apply to a Format-2 CALL, and wherever the callee's PD header is bound — the
        // AS NESTED containment table, or a program prototype's §2023:12.3.8.4 GR10a definition —
        // §2023:14.8.3.1's "if and only if" and §2023:14.8.3.2/§2023:14.8.3.3's description rules are compile-time facts
        // rather than the run-time EC-PROGRAM-ARG-MISMATCH a dynamically-resolved callee would need. THE SAME
        // comparator the USING loop and INVOKE use, so the three can never drift.
        // §2023:14.8.3.1: "The returning item in the activated element is the sending operand, the corresponding
        // returning item in the activating element is the receiving operand" — hence the callee's item is
        // parameter 1, which is also what the §2023:14.8.3.3 rule-4/5 ANY LENGTH relaxation keys on. No prefix
        // latitude: §2023:14.8.3.2 asks for "the same length", not §2023:14.8.2.2 SR1's "same or smaller".
        if (callee is { } calleeSig)
        {
            if ((returning is null) != (calleeSig.Returning is null) && (host.Params.ChecksConformance || returning is not null))   // a RETURNING item the callee does not declare has nothing to deliver from: asked whatever the suboption says (INTERPROGRAM_DESIGN D9)
                ctx.Edition.Error(DiagnosticCatalog.CallReturningConformance,
                    returning is null
                        ? $"{calleeWhere}: the activated program's procedure division header declares "
                          + $"RETURNING '{calleeSig.Returning!.DisplayName}' but the CALL statement specifies no "
                          + $"RETURNING item ({ReturningGeneral} — one shall be specified if and only if the "
                          + "activated element specifies one)"
                        : $"{calleeWhere} specifies a RETURNING item but the activated program's procedure "
                          + $"division header declares none ({ReturningGeneral})");
            else if (returning is { } rr && calleeSig.Returning is { } cr
                     && (host.Params.ReturningConformanceReason(cr, rr)
                         ?? ParameterConformance.ReturningCarrierResidue(cr, rr, ctx.Edition.Edition)) is { } rwhy)
                ctx.Edition.Error(DiagnosticCatalog.CallReturningConformance,
                    $"{calleeWhere} RETURNING '{rr.Item.DisplayName}' does not conform to the activated "
                    + $"program's returning item '{cr.DisplayName}': {rwhy} ({EditionInfo.Designated(CallSyntaxRules.Conformance(ctx.Edition.Edition, returning: true))} via {CallSyntaxRules.Clause(ctx.Edition.Edition, 25)})");
        }

        // ── Exception phrases — edition-gated spellings (deep-dive "Edition gating"; VERSION_CHANGE_REFERENCE
        //    row 3): [NOT] ON EXCEPTION is ANSI X3.23-1985 surface (CALL Format 2; CCVS-85 IC222A tests both
        //    phrases — "'ON OVERFLOW' CAN BE USED IN PLACE OF 'ON EXCEPTION'"); ON OVERFLOW is the 74-carried
        //    synonym, accepted 85–2014 and REMOVED at 2023 (Annex E.2 item 1c). ──
        // The phrases are the ONE conditionalPhrases rule (kb/Work PB3830), so either order parses — ISO 5.2.6.4 choice
        // indicators — and each phrase keeps its own role whatever the order of writing. §2023:14.5.3.3's association
        // (ConditionalPhraseAssociation) admits the 85–2014 format's ON OVERFLOW only ALONE, as that format prints it:
        // never beside an EXCEPTION phrase and never as a NOT ON OVERFLOW, which no CALL format prints at any edition.
        var (onExc, notOnExc) = PhraseBlocks.Bind(call.conditionalPhrases(), ConditionalPhraseFamily.Exception, b => host.BindBlocks([b]));
        var (onOverflow, _) = PhraseBlocks.Bind(call.conditionalPhrases(), ConditionalPhraseFamily.Overflow, b => host.BindBlocks([b]));
        bool usedOverflow = onOverflow is not null;
        onExc ??= onOverflow;

        // ON OVERFLOW is the COBOL-74-carried synonym for ON EXCEPTION, REMOVED at ISO 2023; the edition gate
        // (CallOnOverflowRemoved2023) moved to the post-bind VersionConformancePass (Step 14d), reading the flag.
        // ⛔ A CALL WHOSE ACTIVATED PROGRAM THIS GROUP DOES NOT COMPILE (a dynamic Format-1 CALL; a §2023:12.3.8.4 GR10 b) / c)
        // prototype; a pointer target) has §2023:14.8.2 / §2023:14.8.3 asked at run time against the program actually activated
        // (§2023:14.9.4.4 GR3d): each operand's description rides its CobolArg when the site checks
        // EC-PROGRAM-ARG-MISMATCH — whether or not a signature was also checked here, because the callee may have been
        // recompiled since (DESIGN-external-repository §4.2).
        if (!calleeCompiledHere)
            for (int i = 0; i < args.Count; i++)
                args[i] = Described(host, ctx.Symbols, args[i], ctx.Edition.Edition);
        // The CALL's receivers -- each BY REFERENCE argument and the RETURNING item -- are identified at its start
        // (§2023:14.9.4.4 GR3a) and stored at the return, before either EXCEPTION phrase runs: CallEmitter places an
        // object-property receiver's accessors there.
        order.Settle();
        ctx.Data.Procedure.ClaimInterleavedReceiver(BoundCallProgram.Receivers(args, returning));
        var identification = new OperandIdentification(ctx.Data);
        var (identifiedArgs, identifiedReturning) = IdentifyAliasing(identification, args, returning);
        return new BoundCallProgram(literalName, order.Of(dynamicName), identifiedArgs, identifiedReturning, onExc, notOnExc)
        {
            Identify = identification.Step(),
            UsedOverflowSpelling = usedOverflow,
            IsPointerTarget = isPointerTarget,
            CalleeSignatureKnown = callee is not null,
            CalleeCompiledHere = calleeCompiledHere,
            ReturningDescription = !calleeCompiledHere && returning is { } described ? ActivationDescriptions.OfPlace(described, host.OoClasses, ctx.Edition.Edition) : null,
        };
    }

    /// <summary>§2023:14.9.4.4 GR3a's once-only identification: "item identification is done for identifier-3 at the beginning of the execution of
    /// the CALL statement" and §2023:14.2.3 GR8 fixes each BY REFERENCE argument's storage area at the same point, so the ALIASING operands' places — each
    /// BY REFERENCE argument and the RETURNING identifier, in that order — are identified through <paramref name="identification"/>: the one identification
    /// point of the statement (<see cref="BoundCallProgram.Identify"/>), shared with INSPECT, STRING, UNSTRING and a user-defined function's activation. The value
    /// operands (BY CONTENT / BY VALUE snapshots) are read once when the arguments array is built.</summary>
    internal static (List<BoundCallArg> Args, Place? Returning) IdentifyAliasing(OperandIdentification identification, IReadOnlyList<BoundCallArg> args, Place? returning) =>
        ([.. args.Select(a => a.Mode == CobolPassMode.Reference && a.Place is { } p ? a with { Place = identification.Identify(p) } : a)],
         identification.IdentifyOptional(returning));

    /// <summary>⛔ ONE ARGUMENT, DESCRIBED FOR §2023:14.9.4.4 GR3d's RUN-TIME CHECK: <paramref name="arg"/>
    /// with its §2023:14.8.2 description (<see cref="ActivationDescriptions.OfCallArgument"/>, the builder a universal INVOKE's
    /// operands take; a program-address-identifier described by its prototype's restriction, through the
    /// element's prototype table, <paramref name="symbols"/>). The CALL statement and the user-defined function reference
    /// (<c>UdfBinder</c>) both describe their arguments through it whenever the element they activate is not a definition
    /// this compilation group compiles (<see cref="BoundCallProgram.CalleeCompiledHere"/>).</summary>
    internal static BoundCallArg Described(StatementBinder host, SymbolTable symbols, BoundCallArg arg, EditionInfo edition) => arg with
    {
        Description = ActivationDescriptions.OfCallArgument(arg, symbols.Prototypes.ProgramRestrictionOf(arg.ProgramAddress), host.OoClasses, edition),
    };

    /// <summary>Bind ONE address-identifier argument (ISO §2023:8.4.3.1.2 identifier Format 9; §2023:14.9.4.3 SR3/SR4)
    /// through the ONE operand binder of each arm — <c>AddressIdentifierBinder.BindDataAddress</c> for
    /// §2023:8.4.3.11, <c>AddressIdentifierBinder.BindProgramAddress</c> for §2023:8.4.3.13 — the same binders the SET senders use,
    /// so the operand rules (the cell-backing check, §2023:8.4.3.13.3 SR1–SR3) are stated once. Null having reported.
    /// <para>⚠ DETERMINATION — §2023:14.9.4.3 SR10 does not reach it. SR10 bars a Format-1 BY REFERENCE identifier-2
    /// "of class object or pointer", and §2023:8.4.3.11.4 GR1 makes an address-identifier "a unique data item of class
    /// pointer". Read literally the two would forbid `CALL "S" USING ADDRESS OF R` (BY REFERENCE implied); the
    /// reading chosen is the one SR3–SR5 and Annex D.6.5.6.4 state — "address-identifiers may be passed in the
    /// non-prototype formats of the CALL statements, and with all three passing mechanisms … it will never be
    /// updated even when passed by reference. It behaves like being passed by content." SR10 protects program
    /// storage from being aliased by a callee that sees it untyped; an address-identifier crosses as a detached
    /// value (SR4, SR5), so there is no storage for that rule to protect. GnuCOBOL, IBM and Micro Focus all accept
    /// the spelling (the CLAUDE.md rule-1 precedence, were the text read as latitude).</para></summary>
    private BoundCallArg? AddressArg(Core.AddressIdentifierContext ai, CobolPassMode mode) =>
        host.AddressId.BindAddressIdentifier(ai, "CALL USING") is { } ao
            ? new BoundCallArg(mode, null, null) { DataAddress = ao.Data, ProgramAddress = ao.Program }
            : null;

    static bool IsSoleIdentifierExpression(Core.ArithmeticExpressionContext ax) =>
        SoleOperand.FunctionCall(ax) is not null || SoleOperand.OoIdentifier(ax) is not null;

    /// <summary>The general format of the program-prototype CALL at the edition in force: §2023:14.9.4.2 Format 2, Format 3 of
    /// §2002:14.8.4.1 and §2014:14.9.4.1. COBOL-85 has no such format (§1985:X.5.2.2 prints one), and a spelling only it prints is
    /// reported there as the construct the edition lacks, except an OMITTED no edition admits, which is named against the 2023 format.</summary>
    private string PrototypeFormatCitation() =>
        ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.4.1 Format 3", "§2023:14.9.4.2 Format 2", "§2014:14.9.4.1 Format 3");

    /// <summary>A USING argument spelling that only §2023:14.9.4.2 Format 2 prints, and the refusal text that names it.
    /// <paramref name="VendorLane"/> is true for the spellings GnuCOBOL accepts on a CALL naming no prototype and the
    /// dialect axis admits under <c>--permissive</c>: the five literal / expression / BY VALUE
    /// spellings, and OMITTED passed BY REFERENCE (owner decision). It is false for an
    /// OMITTED a BY CONTENT or BY VALUE phrase carries over (§2023:14.9.4.4 GR5's transitivity), which GnuCOBOL refuses
    /// too (cobc 3.2). <paramref name="Written"/> is the argument as written
    /// (<c>CALL USING BY VALUE N</c>), and <paramref name="Construct"/> the construct row of the edition that introduced the
    /// spelling: below it (COBOL-85, which has one CALL format and neither the AS phrase nor program prototypes) the spelling
    /// is not a Format-2 spelling in the wrong format but a construct the edition lacks.</summary>
    private readonly record struct Format2OnlySpelling(string Written, string Refusal, bool VendorLane, string Construct);

    /// <summary>The predefined NULL an argument writes as its operand, in any of the four places the grammar lets an
    /// argument carry one: BY REFERENCE <c>NULL</c>, and the operand ActivationArguments.Reduce reduces BY CONTENT,
    /// BY VALUE and the bare argument to (§2023:8.4.3.10.3 SR1a); a NULL that reached the boolean node is still the
    /// literal). Null = the argument writes no NULL. One reader, so the edition verdict
    /// (<see cref="UnreservedKeywordReference"/>) is asked once per argument, not once per arm.</summary>
    private static Core.PredefinedNullContext? NullSpellingOf(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bare)
    {
        if (a.callByReference() is { } byRef) return byRef.predefinedNull();
        if (a.callByContent() is { } byContent)
            return ActivationArguments.Reduce(byContent.expressionArgument()).NonNumericLiteral?.predefinedNull();
        if (a.callByValue() is { } byValue)
            return ActivationArguments.Reduce(byValue.literal(), null, null, byValue.arithmeticExpression())
                .NonNumericLiteral?.predefinedNull();
        return bare.NonNumericLiteral?.predefinedNull();
    }

    /// <summary>True when the argument's NULL is an undeclared user word at this edition: §2023:8.9 reserves NULL from COBOL-2002 only,
    /// so below it <see cref="NullSpellingOf"/> names a token that is no predefined address, no literal-2 and no
    /// BY REFERENCE address, but identifier-2 (a Format 1 spelling) whose reference §2023:8.4.2.1 refuses. The ONE reader of that
    /// verdict: the argument loop reports it, and <see cref="Format2OnlySpellingOf"/> reads it so no pass judges the word as a
    /// literal the edition lacks, in whichever order the passes run.</summary>
    private bool IsUndeclaredNullWord(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bare) =>
        NullSpellingOf(a, bare) is not null && UnreservedKeywordReference.IsFreeAt("NULL", ctx.Edition);

    /// <summary>⛔ THE ONE QUESTION "IS THIS ARGUMENT SPELLING FORMAT 2's?", asked once per
    /// argument before any arm binds it. §2023:14.9.4.2 prints Format 1's USING as <c>[ BY REFERENCE ] { identifier-2 } …</c>
    /// or <c>BY CONTENT { identifier-2 } …</c>; Format 2 alone prints BY VALUE, OMITTED, arithmetic-expression-1,
    /// boolean-expression-1 and literal-2. The grammar parses all of them wide because the formats share
    /// <c>callArgument</c>, so every alternative is named HERE and refused here, never by the arm that binds it: the
    /// per-arm narrowing would leave the two OMITTED arms without one. <c>CallArgumentFormatDriftTests</c> pins
    /// that every alternative of <c>callArgument</c>, <c>callByReference</c>, <c>callByContent</c> and
    /// <c>callByValue</c> is read here.
    /// <para>Null = Format 1 prints the spelling (identifier-2, an address-identifier, a function-identifier, which
    /// §2023:14.9.4.4 GR8 makes an identifier and SR3 then refuses, <see cref="ScreenSoleIdentifier"/>). A literal and a parenthesized expression an operator-free boolean node held
    /// are literal-2 and arithmetic-expression-1 exactly as their written spellings are. A NULL the
    /// edition leaves free is none of those but an undeclared identifier-2 (<see cref="IsUndeclaredNullWord"/>), so it is null
    /// here and the argument draws the undefined reference alone.</para></summary>
    private Format2OnlySpelling? Format2OnlySpellingOf(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bare,
        CobolPassMode carriedMode)
    {
        // The program-prototype format is the one a CALL selects by writing NESTED or program-prototype-name-1 after its optional
        // `{ identifier-1 | literal-1 } AS` (§2023:14.9.4.2 Format 2; Format 3 of §2002:14.8.4.1 and §2014:14.9.4.1); the formats that
        // name no prototype print USING as `[ BY REFERENCE ] { identifier-2 } …` or `BY CONTENT { identifier-2 } …` only.
        string prototypeFormat = PrototypeFormatCitation();
        string shared = $" belongs to the program-prototype CALL ({prototypeFormat}), which a CALL selects by writing NESTED or a "
            + "program-prototype-name";
        if (a.callByValue() is { } byValue)
            return new($"CALL USING {WrittenSource.Of(byValue)}",
                $"CALL USING {WrittenSource.Of(byValue)}{shared} — a CALL that names no prototype admits BY REFERENCE and BY CONTENT only", true,
                Constructs.CallByValue2002);
        if (a.callByReference() is { } byRef)
            return byRef.OMITTED() is not null ? OmittedSpelling("BY REFERENCE OMITTED", vendorLane: true) : null;
        if (a.callByContent() is { } byContent)
        {
            if (byContent.expressionArgument().addressIdentifier() is not null || IsUndeclaredNullWord(a, bare)) return null;
            var (cLit, cBareLit, _, cDref, cBool, cArith, cGrouped) = ActivationArguments.Reduce(byContent.expressionArgument());
            bool expressionOperand = cBool is not null || cLit is not null || cBareLit is not null || cGrouped is not null
                || (cDref is not null && host.Expr.LiteralAliasOf(cDref) is not null)
                || (cArith is not null && cDref is null && !IsSoleIdentifierExpression(cArith));
            return expressionOperand
                ? new($"CALL USING {WrittenSource.Of(byContent)}",
                      $"CALL USING {WrittenSource.Of(byContent)}: an expression operand{shared}. "
                      + "The BY CONTENT phrase of a CALL that names no prototype admits `{ identifier-2 } …` only", true, Constructs.CallLiteralExpressionArgument2002)
                : null;
        }
        if (a.expressionArgument()?.addressIdentifier() is not null || bare.Reference is not null || IsUndeclaredNullWord(a, bare)) return null;
        // A bare OMITTED takes the mode the last BY phrase carries (GR5): BY REFERENCE (the default) is the vendor
        // spelling; after BY CONTENT or BY VALUE it is an omitted argument passed by a mode that has none.
        if (a.OMITTED() is not null)
            return carriedMode is CobolPassMode.Reference
                ? OmittedSpelling("OMITTED", vendorLane: true)
                : OmittedSpelling($"OMITTED (after BY {(carriedMode is CobolPassMode.Content ? "CONTENT" : "VALUE")})", vendorLane: false);
        bool bareNonIdentifier = a.expressionArgument()?.literal() is not null || bare.Bool is not null || bare.NonNumericLiteral is not null
            || bare.SoleNumericLiteral is not null || bare.Grouped is not null
            || (bare.Arith is { } arith && !IsSoleIdentifierExpression(arith));
        return bareNonIdentifier
            ? new($"CALL USING {WrittenSource.Of(a)}",
                  $"CALL USING {WrittenSource.Of(a)}: a keyword-less literal or expression argument{shared} — the "
                  + "bare argument of a CALL that names no prototype is identifier-2 only", true, Constructs.CallLiteralExpressionArgument2002)
            : null;

        Format2OnlySpelling OmittedSpelling(string spelling, bool vendorLane) =>
            new($"CALL USING {spelling}", $"CALL USING {spelling}: the OMITTED phrase{shared} — the USING phrase of a CALL that "
                + "names no prototype prints `{ identifier-2 } …` only"
                + (vendorLane ? "" : "; an omitted argument is passed BY REFERENCE, never by the BY CONTENT or BY VALUE "
                    + "phrase that precedes it, so no --permissive vendor spelling admits it"), vendorLane, Constructs.OmittedArguments2002);
    }

    /// <summary>The function-identifier argument <paramref name="a"/> writes as identifier-2 — a sole <c>FUNCTION</c> reference
    /// after BY CONTENT or with no phrase (§2023:14.9.4.4 GR8 regards it as an identifier) — or null. The COBOL-85 question of
    /// §1985:X.5.2.3 SR4, "Identifier-2 must not be a function-identifier"; BY REFERENCE prints no function
    /// operand in the grammar (<c>receivingIdentifier</c>), and the function-name without the word FUNCTION needs a REPOSITORY
    /// paragraph, which COBOL-85 has not.</summary>
    private static Core.FunctionCallContext? FunctionIdentifierArgumentOf(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bare)
    {
        var operand = a.callByContent() is { } byContent
            ? ActivationArguments.Reduce(byContent.expressionArgument()).Arith
            : a.callByReference() is null && a.callByValue() is null ? bare.Arith : null;
        return operand is null ? null : SoleOperand.FunctionCall(operand);
    }

    /// <summary>⛔ THE ONE FRAMING OF §2023:14.9.4.2 FORMAT 1'S NARROWING, for every spelling
    /// <see cref="Format2OnlySpellingOf"/> names. Strict: the error (the ISO-correct narrowing).
    /// <c>--permissive</c> (the dialect axis every leniency rides): a WARNING under the same code for a
    /// <see cref="Format2OnlySpelling.VendorLane"/> spelling, and the argument binds with the Format-2 semantics the
    /// spelling plainly intends — a literal or expression is a detached BY CONTENT value, BY VALUE is the Value mode.
    /// GnuCOBOL accepts those five spellings, and IBM Enterprise COBOL and Micro Focus accept BY VALUE and a BY CONTENT
    /// literal, on the CALL that names no prototype (CLAUDE.md rule 1's precedence for implementor latitude; the strict
    /// verdict is the standard's, not latitude). OMITTED passed BY REFERENCE — bare or written `BY REFERENCE OMITTED` —
    /// is the sixth vendor spelling (GnuCOBOL, IBM and Micro Focus all accept it; owner decision) and binds as
    /// §2023:14.9.4.4 GR11's omitted argument. True = bind on.</summary>
    private bool Format1Narrowing(Format2OnlySpelling spelling)
    {
        // Below the edition that introduced the spelling (COBOL-85) there is one CALL format and no program-prototype CALL
        // to point to: strict reports the construct the edition lacks, COBOL0900 through its row, once; --permissive takes
        // the vendor spelling as it does from 2002 on (owner decision). This is the ONE place
        // a CALL argument's spelling is judged at every edition, so the edition-conformance pass gates none of them.
        bool introduced = ConstructRegistry.IsAvailable(ctx.Edition.Edition, spelling.Construct);
        if (spelling.VendorLane && ctx.Edition.Permissive)
        {
            ctx.Edition.Warning(DiagnosticCatalog.CallContentOperandFormat, introduced
                ? spelling.Refusal + "; accepted under --permissive as the vendor extension (GnuCOBOL, IBM, Micro Focus) and "
                    + "bound with the Format-2 semantics it spells"
                : spelling.Written + ": not in the COBOL-85 CALL statement (ISO/IEC 1989:2002 introduced it, in the "
                    + "program-prototype CALL only); accepted under --permissive as the vendor extension (GnuCOBOL, IBM, Micro "
                    + "Focus) and bound with the meaning ISO/IEC 1989:2002 gives it");
            return true;
        }
        // A spelling no edition admits (an OMITTED that BY CONTENT or BY VALUE carries over: not a vendor spelling) keeps its own
        // refusal below 2002 too, because "requires COBOL-2002" would promise an edition that refuses it.
        if (!introduced && spelling.VendorLane)
            ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, spelling.Construct, spelling.Written);
        else
            ctx.Edition.Error(DiagnosticCatalog.CallContentOperandFormat, spelling.Refusal);
        return false;
    }

    /// <summary>⛔ THE ONE CALL identifier-1 SCREEN, whatever form identifier-1 takes — a data item, a function-identifier or an
    /// inline method invocation (the computed arm has a program-pointer case, so a user-defined
    /// function returning a program-pointer is admitted as §2023:14.9.4.3 SR1 admits "an alphanumeric, national, or
    /// program-pointer data item", and §2023:8.4.3.2.4 GR1 gives the function's result temporary the returning item's
    /// category). A program-pointer operand sets <paramref name="isPointerTarget"/>: the activation goes through the HELD
    /// program (ProgramRegistry.CallPointer, P10 Step 7), after the SR14 signature check; any other category is screened by
    /// <see cref="OperandTargetRefusal"/>. Null when admitted, else the rejection the statement returns.</summary>
    private BoundStatement? Identifier1Screen(BoundOperand name, string written, ProgramPrototype? prototype, out bool isPointerTarget)
    {
        isPointerTarget = false;
        // identifier-1 of category program-pointer, in either form: a data item, or a program-address-identifier
        // (§2023:8.4.3.13.4 GR1), whose program-prototype-name-1 restricts it (GR3) as a pointer's TO phrase does.
        (string? Restriction, CalleeSignature? Signature)? pointer = name switch
        {
            BoundFieldOperand { Place.Item: { Pic: { Category: PicCategory.ProgramPointer } pic } item } =>
                (pic.RestrictedPrototypeName, ctx.Symbols.Prototypes.ProgramSignatureOf(item)),
            BoundAddressOperand { Program: { } program } => (program.Prototype, ctx.Symbols.Prototypes.ProgramSignatureOf(program)),
            _ => null,
        };
        if (pointer is { } target)
        {
            isPointerTarget = true;
            // §2023:14.9.4.3 SR14 (Format 2): "If identifier-1 references a restricted program-pointer, the
            // signature of the program-prototype specified in the definition of that pointer shall be the
            // same as the signature of program-prototype-name-1." — the pointer's own prototype
            // (§2023:13.18.60.3 SR19 / §2023:13.18.60.4 GR25, PicInfo.RestrictedPrototypeName) against the AS phrase's,
            // through the ONE signature comparator and the ONE name-to-signature reader the SET
            // program-pointer pairs spend. An unrestricted pointer has no prototype to disagree with; a
            // prototype whose details are the external repository's (§2023:12.3.8.4 GR10c) has that entry's
            // signature (DESIGN-external-repository §8.2), and so is compared as any other.
            // The rule is 2014's (§2014:14.9.4.2 SR14): COBOL-2002 says only that program-prototype-name-1 "or the program
            // prototype specified in the definition of identifier-1 if it is defined as a restricted program-pointer, is used
            // to determine the characteristics of the called program" (§2002:14.8.4.3 GR7), and asks no agreement of the two
            // (DialectBehavior.CallRestrictedPointerSignatureSame).
            if (prototype is { } named && target.Restriction is { } held
                && DialectBehaviors.IsActive(DialectBehavior.CallRestrictedPointerSignatureSame, ctx.Edition.DialectLevel)
                && PrototypeSignatures.Differ(target.Signature, named.Signature))
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallRestrictedProgramPointerSignature,
                    $"CALL {written} AS {named.Name}: '{written}' is a "
                    + $"restricted program-pointer declared with program-prototype '{held}', and the signature of "
                    + $"'{held}' is not the same as the signature of program-prototype-name-1 '{named.Name}' ("
                    // The rule is no COBOL-2002 or COBOL-85 rule (the predicate above), so its 2014 text, the first to state it, stands at both.
                    + ctx.Edition.Edition.CiteRuleFrom2014("§2014:14.9.4.2 SR14", "§2023:14.9.4.3 SR14") + "; "
                    + ctx.Edition.Edition.CiteFrom2014("§2014:13.18.60.3 GR24", "§2023:13.18.60.4 GR25") + ")");
            }
            return null;
        }
        // §2023:14.9.4.3 SR1: any OTHER category is rejected here (the arm reads the category, not only the
        // pointer flag, since a numeric or boolean target would fall through to a garbage name-string read at run time; and the
        // class lattice's alphanumeric answer for a strongly-typed group would let that group through, so the
        // screen asks the category reader).
        return OperandTargetRefusal(name) is { } face
            ? BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallTargetCategory,
                $"CALL target '{written}' is {face}; "
                + ctx.Edition.Edition.Choose("§1985:X.5.2.3 SR2 admits an alphanumeric data item whose value can be a program-name",
                    $"{CallSyntaxRules.Rule(ctx.Edition.Edition, 1)} admits an alphanumeric, national, or program-pointer data item"))
            : null;
    }

    /// <summary>The §2023:14.9.4.3 SR1 / §2023:14.9.5.3 SR1 screen of a bound identifier-1 target, whatever its form:
    /// a data item, or the returning item of a user-defined function or an inline method invocation, through the ONE
    /// category reader <see cref="NameTargetRefusal"/>; an intrinsic function through its §2023:15.2 result category. An
    /// operand already refused, or one whose category is not statically known, is not refused again. CALL tests
    /// program-pointer first (<see cref="Identifier1Screen"/>). Null when admitted, else the face the diagnostic names.</summary>
    private string? OperandTargetRefusal(BoundOperand target) => target switch
    {
        BoundOperandError => null,
        BoundFieldOperand { Place: var place } => NameTargetRefusal(place),
        BoundAddressOperand address => $"an address-identifier, a data item of category {ItemCategory.CategoryName(address.Category)}",
        _ => IntrinsicArgumentRules.FunctionIdentifierCategory(target) is not { } category
             || category is PicCategory.Alphanumeric or PicCategory.National
            ? null
            : $"a function-identifier of category {ItemCategory.CategoryName(category)}",
    };

    /// <summary>⛔ THE ONE §2023:14.9.4.3 SR1 / §2023:14.9.5.3 SR1 CATEGORY SCREEN of an identifier-1 program-name target:
    /// what the operand IS when the rule refuses it, else null. SR1 reads "Identifier-1 shall be
    /// defined as an alphanumeric or national data item" (CALL adds program-pointer, which its caller tests first),
    /// and §2023:8.5.2.1 — "Use of the name of a data class or data category in the rules of COBOL refers to the category
    /// unless class is specifically indicated" — makes that the CATEGORY, the reading <see cref="ItemCategory"/> holds
    /// for every rule so worded (ASSIGN USING, the record keys, SET … ADDRESS OF PROGRAM). The screen asked the class
    /// lattice instead (<c>IntrinsicArgumentRules.ClassOf</c>), whose answer for a strongly-typed group is
    /// ALPHANUMERIC — §2023:15.3 AR2's reading of a function ARGUMENT, not the group's own class, which §2023:8.5.2.1 makes
    /// its type-name — so a strongly-typed group (and a variable-length one, which §2023:13.18.29.4 GR3 excludes from the
    /// alphanumeric group items) was accepted and its character image read as a program-name at run time.
    /// <para>⚠ An operand whose class is not statically decidable (a recovery profile for an entry whose PICTURE was
    /// already refused) is admitted, exactly as every class screen over the lattice fails open.</para></summary>
    private string? NameTargetRefusal(Place target) =>
        IntrinsicArgumentRules.ClassOfPlace(target) is null || ItemCategory.IsAlphanumericOrNational(target, ctx.Edition.Edition)
            ? null
            : ItemCategory.Face(target, ctx.Edition.Edition);

    /// <summary>literal-1 of a CALL or CANCEL target written <c>literal | dataReference</c>: the written literal, or
    /// the literal a constant-name or symbolic-character spells (ISO §2023:13.10.3 SR2; §2023:8.3.3.6.3 SR1), or
    /// <see langword="null"/> when the data reference is identifier-1 or program-prototype-name-1. The alias is asked
    /// FIRST, as every procedure operand asks it (<see cref="ExpressionBinder.FieldOperand"/>), so a word the element
    /// declares as a constant-name is never read as an inherited program-prototype-name of the same spelling.</summary>
    private ProgramNameOperand? Literal1Of(Core.LiteralContext? lit, Core.DataReferenceContext? dref) =>
        lit is not null ? ProgramNameLiteral.Of(host.Expr, lit.nonNumericLiteral(), ConcatFolder.Spelling(lit))
        : dref is not null ? ProgramNameLiteral.Of(host.Expr, dref)
        : null;

    /// <summary>The literal-1 syntax rule of CALL or CANCEL (SR2) in each edition from COBOL-2002 on, which number it alike
    /// under their own statement clauses; COBOL-85's is the caller's other argument.</summary>
    private readonly record struct ProgramNameRule(string Y2023, string Y2002, string Y2014);

    /// <summary>CALL's literal-1 rule: §2023:14.9.4.3 SR2, §2014:14.9.4.2 SR2, §2002:14.8.4.2 SR2.</summary>
    private static readonly ProgramNameRule CallProgramNameRule = new("§2023:14.9.4.3 SR2", "§2002:14.8.4.2 SR2", "§2014:14.9.4.2 SR2");

    /// <summary>The program-name <paramref name="literal1"/> forms, through the ONE reader (<see cref="ProgramNameLiteral"/>)
    /// — §2023:14.9.4.3 SR2 / §2023:14.9.5.3 SR2 admit an alphanumeric OR national literal whose length is not
    /// zero. Reports the SR violation itself and returns null — a boolean literal, a numeric literal and a
    /// zero-length name each draw the cited diagnostic instead of a run-time loud.</summary>
    private string? ProgramName(ProgramNameOperand literal1, string verb, ProgramNameRule clause, string clause1985)
    {
        var (name, fault) = literal1.Form(ctx.Edition.Edition.Year);
        string rule = ctx.Edition.Edition.Cite(clause1985, clause.Y2023, y2002: clause.Y2002, y2014: clause.Y2014);
        if (fault == ProgramNameFault.ZeroLength)
            ctx.Edition.Error(DiagnosticCatalog.CallProgramNameLiteral,
                $"{verb} with a zero-length literal program name ({EditionInfo.Designated(rule)})");
        else if (fault == ProgramNameFault.NotAlphanumericOrNational)
            ctx.Edition.Error(DiagnosticCatalog.CallProgramNameLiteral,
                $"{verb} '{literal1.Spelling}': the literal program name "
                + ctx.Edition.Edition.Choose("must be a nonnumeric literal", "shall be an alphanumeric or national literal")
                + $" ({EditionInfo.Designated(rule)})");
        return name;
    }

    /// <summary>⛔ THE OCCURRENCE OF A PROGRAM NAMED BY A LITERAL (DESIGN-listing.md sections 6.7 and 6.7.1, "The program-name literal"): the CALL
    /// or CANCEL literal-1 <paramref name="written"/> names a program (§2023:14.9.4.3 SR2, §2023:14.9.5.3 SR2; §1985:X.5.2.3 SR1,
    /// §1985:X.5.3.3 SR1), the one this element resolves <paramref name="name"/> to (the same four scope arms the run-time resolver applies),
    /// or the external program of that name when the compilation group defines none; the occurrence is at the literal and the CALL graph's
    /// edge. A literal a constant-name spells (§2023:13.10.3 SR2) is written as that constant's reference, which is the occurrence of its
    /// position: no literal is written then (<paramref name="written"/> null), and its edge is a decision of the design, not a gap.</summary>
    private void RecordProgramName(Core.LiteralContext? written, string name)
    {
        if (written is null) return;
        var program = new ExternalizedProgramName(name);
        ctx.Symbols.Prototypes.RecordProgramName(written, program,
            host.ProgramsInScope is { } scope && scope.TryGetValue(program, out var reached) ? reached : null);
    }

    /// <summary>THE program-prototype-name lookup — ONE place, because §2023:14.9.4.3 syntax rule 16
    /// ("Program-prototype-name-1 shall be specified in a program-specifier in the REPOSITORY paragraph") and
    /// §2023:14.9.5.3 syntax rule 3 ("Program-prototype-name-1 shall be a program prototype specified in the REPOSITORY
    /// paragraph") state the SAME obligation about the same subject, and §2023:8.4.6.8 adds the one further spelling
    /// they both inherit — "the program-name of a containing program definition". The table
    /// (<see cref="RepositoryPrototypeBinder.ResolvePrograms"/>) carries all of it, so both verbs ask this one question:
    /// <c>SymbolTable.Identify</c> of the written
    /// <paramref name="word"/>. Reports COBOL1760 and returns null when the name is not a program prototype here; the sentence says
    /// WHY (<see cref="PrototypeNames.WhyNoPrototype"/>).</summary>
    private ProgramPrototype? ResolvePrototype(Antlr4.Runtime.ParserRuleContext word, string verb, string alsoNot = "")
    {
        if (ctx.Symbols.Identify(word, NameClasses.ProgramPrototype, report: true)?.Symbol is { } proto) return proto;
        string name = word.GetText();
        string nameWritten = WrittenSource.Of(word);
        if (ctx.Edition.NoteCauseReportedAtEntry(ctx.Symbols.Prototypes.LiteralRefusedProgramSpecifier(name))) return null;   // reported at the specifier
        ctx.Edition.Error(DiagnosticCatalog.ProgramPrototypeUndeclared,
            $"{verb} {nameWritten}: '{nameWritten}' is not a program prototype — {ctx.Symbols.Prototypes.WhyNoPrototype(name, ctx.Edition.Edition)}{alsoNot}");
        return null;
    }

    /// <summary>The signature a Format-2 CALL activates, asked WITHOUT binding the statement: the statement funnel
    /// (<see cref="StatementBinder"/>'s gated-message-tag question) needs it before <see cref="BindCall"/> runs, and a
    /// pure question reports nothing. The same three producers <see cref="BindCall"/> reads into <c>callee</c> -- AS NESTED
    /// literal-1 through the contained-program table (§2023:14.9.4.3 SR15), AS program-prototype-name-1 and a bare
    /// program-prototype-name-1 (§2023:14.9.4.4 GR7, spelling (b) of §2023:14.9.4.2) through the prototype table -- so the
    /// two cannot name different callees. Null when the callee is not statically known (a Format 1 CALL, an unresolved name,
    /// a separately compiled prototype). The literal-1 read is diagnostic-free
    /// (<see cref="ExpressionBinder.PeekNonNumericLiteralOperand"/>): a malformed literal is reported by <see cref="BindCall"/> when the
    /// statement binds.</summary>
    internal CalleeSignature? CalleeSignatureOf(Core.CallStatementContext call)
    {
        var callTarget = call.callTarget();
        var target = callTarget?.sendingOperand();
        if (call.callAsPhrase() is { } asPhrase)
        {
            if (asPhrase.formatWord() is null)
                return (ctx.Symbols.Identify(asPhrase.cobolWord(), NameClasses.ProgramPrototype, report: false)?.Symbol)?.Signature;
            BoundOperand? literal1 = callTarget?.litProgramName1 is { } lit ? host.Expr.PeekNonNumericLiteralOperand(lit.nonNumericLiteral())
                : target?.dataReference() is { } reference && host.Expr.LiteralAliasOf(reference) is { } alias ? host.Expr.AliasOperand(alias)
                : null;
            return ProgramNameLiteral.Form(literal1, ctx.Edition.Edition.Year).Name is { } nested
                && host.NestedCallables is { } nestedCallables && nestedCallables.TryGetValue(new(nested), out var sig) ? sig : null;
        }
        // Spelling (b): a bare word that is no constant-name and names no data item.
        return ProgramPrototypeNamesExist && target?.dataReference() is { } dref && BarePrototypeWord(dref) is { } word
            && host.Expr.LiteralAliasOf(dref) is null && ctx.Refs.Probe(dref) is null
            ? (ctx.Symbols.Identify(word, NameClasses.ProgramPrototype, report: false)?.Symbol)?.Signature
            : null;
    }

    /// <summary>The BARE user-defined word a data reference spells, or null when it is qualified, subscripted,
    /// reference-modified, or one of the special registers the rule lists first. A program-prototype-name is a
    /// plain word (§2023:8.4.6.8 — it names a source unit, so it takes no qualification and no subscript), so this is
    /// the SHAPE test that decides whether an operand written like identifier-1 can be read as
    /// program-prototype-name-1 at all. Used by both reference sites, so CALL and CANCEL cannot
    /// disagree about what a prototype operand looks like, and by the storage-claim scan, which asks the same shape of a CALL
    /// without the AS phrase to find its Format-2 spelling (StorageClaimScan).</summary>
    internal static Core.CobolWordContext? BarePrototypeWord(Core.DataReferenceContext dref) =>
        dref.cobolWord() is { } w && dref.dataReferenceSuffix().Length == 0 ? w : null;

    /// <summary>Bind <c>CANCEL {literal|identifier}…</c> (ISO §2023:14.9.5 — targets resolved like CALL's, §2023:8.4.6.3).</summary>
    public BoundStatement BindCancel(Core.CancelStatementContext cancel)
    {
        var targets = new List<(string?, BoundOperand?)>();
        var order = host.OperandOrder.Operands();   // the targets, as written (§2023:14.6.4 GR7)
        foreach (var cancelTarget in cancel.cancelTarget())
        {
            var t = cancelTarget.sendingOperand();   // absent exactly when the target is a literal (the grammar's first alternative)
            if (Literal1Of(cancelTarget.litProgramName1, cancelTarget.litProgramName1 is null ? t.dataReference() : null) is { } lit)
            {
                // The ONE reader (national + hex admitted per §2023:14.9.5.3 SR2); a bad target reports and the LOOP CONTINUES,
                // so a statement with one illegal target does not discard its legal ones. A constant-name is
                // literal-1 too (§2023:13.10.3 SR2).
                if (ProgramName(lit, "CANCEL", new("§2023:14.9.5.3 SR2", "§2002:14.8.5.2 SR2", "§2014:14.9.5.2 SR2"), "§1985:X.5.3.3 SR1") is { } pn)
                {
                    targets.Add((pn, null));
                    RecordProgramName(cancelTarget.litProgramName1, pn);
                }
            }
            // A function-identifier without the word FUNCTION (§2023:8.4.3.2.3 SR2) is the computed target below.
            else if (t.dataReference() is { } dref && !host.Intrinsic.IsKeywordOmittedFunction(dref))
            {
                // §2023:14.9.5.2's THIRD brace alternative — program-prototype-name-1. It has no
                // production of its own because it is spelled exactly like identifier-1, so the discrimination is
                // semantic and takes the SAME order the CALL twin takes: Probe the data reference first (Probe,
                // not Resolve — an unresolved Probe reports nothing), and only a word that is NOT a data item is
                // read as a prototype. §2023:14.9.5.4 GR1c then makes the prototype the identification of the program
                // to be canceled, and §2023:12.3.8.4 GR10 NOTE 1 says which name that is — literal-3 if the specifier
                // wrote AS, otherwise the prototype name. A prototype cancel is therefore a STATIC-name cancel,
                // the same bound shape literal-1 produces (GR1 b)); the run-time locate is GR2's. Below the edition that
                // has program-prototype-names the alternative does not exist (the CALL twin's spelling
                // (b)): the word is identifier-1, and the resolver refuses one that names no data item (§2023:8.4.2.1).
                if (ProgramPrototypeNamesExist && ctx.Refs.Probe(dref) is null && BarePrototypeWord(dref) is { } cWord)
                {
                    if (ctx.Symbols.Identify(cWord, NameClasses.ProgramPrototype, report: true)?.Symbol is { } cProto)
                    {
                        targets.Add((cProto.ExternalizedName, null));
                        continue;
                    }
                    // §2023:14.9.5.3 SR1 and SR3 together: the word is neither an alphanumeric/national data item nor a
                    // program prototype, so NEITHER identifier-shaped alternative of §2023:14.9.5.2's operand brace is
                    // available. The resolver's §2023:8.4.2.1 "not defined" report names only the data reading, which
                    // would leave SR3's obligation invisible on the one operand that can violate it.
                    ResolvePrototype(cWord, "CANCEL",
                        ", and no data item of that name is defined either — §2023:14.9.5.2's operand brace is "
                        + "identifier-1, literal-1 or program-prototype-name-1");
                    continue;
                }
                // ⛔ A TARGET THAT DID NOT RESOLVE IS NEVER DROPPED SILENTLY: a reported one keeps
                // binding the rest for their diagnostics (the compile fails anyway); a DEFERRED one refuses the
                // statement, which would otherwise run and skip that target.
                var beforeTarget = host.Window.Mark;
                if (host.Expr.ResolveSending(dref) is var cr && cr.Outcome == RefOutcome.Deferred) return cr.Refusal(ctx.Edition);
                if (cr.Place is { } p)
                {
                    // §2023:14.9.5.3 SR1: "Identifier-1 shall be defined as an alphanumeric or
                    // national data item" — the CALL twin's class screen that this arm never got:
                    // CANCEL WS-NUM compiled clean and the digit image resolved to no program, a silent
                    // no-op at both stages. Same rule family, but NOT the same rule — §2023:14.9.4.3 SR1 also
                    // admits program-pointer, so CANCEL carries its own descriptor (and the one category
                    // screen, NameTargetRefusal, serves both).
                    if (NameTargetRefusal(p) is { } targetFace)
                    {
                        ctx.Edition.Error(DiagnosticCatalog.CancelTargetCategory,
                            $"CANCEL target '{WrittenSource.Of(dref)}' is {targetFace}; "
                            + ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.5.3 SR1", y2002: "§2002:14.8.5.2 SR1", y2014: "§2014:14.9.5.2 SR1")
                            + ctx.Edition.Edition.Choose(" admits an alphanumeric data item", " admits an alphanumeric or national data item"));
                        continue;
                    }
                    int at = targets.Count;
                    targets.Add((null, new BoundFieldOperand(p)));
                    order.Bound(beforeTarget, h => targets[at] = (null, h.Operand(targets[at].Item2!)));
                }
                // an unresolved name was already diagnosed by the resolver; keep binding the rest
            }
            else
            {
                // A function-identifier or an inline method invocation is identifier-1 (the CALL twin's arm):
                // §2023:14.9.5.3 SR1 asks its category.
                var computed = order.Operand(() => host.Move.SendingOperand(t, "CANCEL target"));
                if (OperandTargetRefusal(computed) is { } computedFace)
                {
                    using (ctx.Edition.At(t))
                        ctx.Edition.Error(DiagnosticCatalog.CancelTargetCategory,
                            $"CANCEL target '{WrittenSource.Of(t)}' is {computedFace}; "
                            + ctx.Edition.Edition.CiteRuleByChain("§2023:14.9.5.3 SR1", y2002: "§2002:14.8.5.2 SR1", y2014: "§2014:14.9.5.2 SR1")
                            + ctx.Edition.Edition.Choose(" admits an alphanumeric data item", " admits an alphanumeric or national data item"));
                    continue;
                }
                if (computed is not BoundOperandError) targets.Add((null, computed));
            }
        }
        order.Settle();
        return new BoundCancel([.. targets.Select(t => (t.Item1, order.Of(t.Item2)))],
            DialectBehaviors.IsActive(DialectBehavior.CancelRefusesEveryActiveProgram, ctx.Edition.Edition.Year));
    }

    /// <summary>Bind <c>GOBACK [RETURNING x]</c> (ISO §2023:14.9.18). GOBACK itself was introduced by ISO/IEC
    /// 1989:2002 — at <c>--std 85</c> it is rejected with a targeted diagnostic (the G1 lacks-it obligation;
    /// COBOL-85 programs use STOP RUN / EXIT PROGRAM). The 2023 WITH ERROR/NORMAL STATUS phrase (§2023:14.9.18.2,
    /// VERSION_CHANGE_REFERENCE row 75) parses through the shared <c>statusPhrase</c> rule and is introduction-
    /// gated by the VersionConformancePass (GobackStatus2023); it is decoded and screened by the shared
    /// STOP+GOBACK termination-status slice (<see cref="DecodeGobackPhrases"/>), before the program/method fork.</summary>
    public BoundStatement BindGoback(Core.GobackStatementContext g)
    {
        // §2023:14.9.18.3 SR1, asked BEFORE the program/method fork because the rule has no such qualifier — through
        // the ONE asker that also serves EXIT's §2023:14.9.14.3 SR2. The run-time twin, §2023:14.9.18.4
        // GR6's "executed within the RANGE of" a global declarative, is LEGAL source and is raised by
        // CallEmitter.EmitGoback as EC-FLOW-GLOBAL-GOBACK; this screen must not try to approximate it.
        if (PlacementRules.RefusedInGlobalDeclarative(ctx, EcRaiseSite.Goback)) return BoundRejected.Reported(ctx.Edition);
        var p = DecodeGobackPhrases(g);
        if (host.InMethod) return host.Oo.OoBindMethodGoback(p);   // §2023:14.9.18.4 GR4 — a METHOD return, never an activation return (D8)
        // goback-bare-2002 / goback-returning-2002: the VersionConformancePass owns both edition gates
        // (Exec Step E folded the bare-GOBACK 0880; the RETURNING 0900 subsumption lives in its parse arm).
        Place? source = null;
        if (p.Returning is { } dref)
        {
            // GOBACK RETURNING x ≡ move x into the procedure-division RETURNING item, then return (§2023:14.9.18.4 GR2
            // — the activation result; the grammar already 2002-gates the phrase).
            if (host.Expr.ResolveSending(dref) is var gr && gr.Place is not { } rp)
                return gr.Refusal(ctx.Edition);
            source = rp;
        }
        // ⛔ The RETURNING move is BOUND here — into the program's procedure-division RETURNING
        // item, the same item ProgramEmitter hands the activation result from. It is built here, before
        // every bind-time MOVE screen and storage fact runs, not by CallEmitter.EmitGoback.
        BoundMove? returningMove = source is not null && ctx.Data.Linkage.Returning is { } retItem
                                   && ctx.Refs.Places.ResolveItem(retItem) is { } retPlace
            ? host.Move.BindMoveOf(new BoundFieldOperand(source), [retPlace], ImplicitMovePhrase.GobackReturning)
            : null;
        // GOBACK … WITH {NORMAL|ERROR} STATUS [value] (§2023:14.9.18.2, COBOL-2023, 2023-gated in the pass). The emit passes
        // the decoded status to the OS only in a MAIN program (§2023:14.9.18.4 GR3/GR10 — a called-program status is inert).
        // ⛔ THE STATUS TRAVELS WITH EVERY SHAPE OF THE STATEMENT: §2023:14.9.18.2's bracket carries CHOICE
        // INDICATORS, so RAISING and the status phrase may both be written — and the RAISING arm builds its node
        // with p.Status: without it `GOBACK RAISING EXCEPTION x WITH ERROR STATUS 3` would compile clean and exit 0 in a main
        // program (GR3 ignores RAISING there; GR10 still hands the status to the OS).
        // A RETURNING source with no header RETURNING item to move into is the extension's exit status (see
        // TerminationStatusBinder.ReturningAsStatus); a written status phrase is the standard's and wins over it.
        var status = p.Status;
        if (status is null && source is not null && returningMove is null)
            status = host.TerminationStatus.ReturningAsStatus(source);
        if (p.Raising is { } raising)
            return host.Raising.EcBindRaising(raising, g.Start.Line, EcRaiseSite.Goback) is { } r
                ? new BoundGoback(source, r, status) { ReturningMove = returningMove }
                : new BoundUnsupported("GOBACK RAISING identifier (the exception-object form of the RAISING phrase — the OO wave)");
        return new BoundGoback(source, null, status) { ReturningMove = returningMove };
    }

    /// <summary>⛔ <b>THE ONE DECODE of every phrase §2023:14.9.18.2's general format gives GOBACK</b>, run BEFORE the
    /// program/method fork so no arm can be reached without it.
    /// <para>WHY IT IS A DECODE AND NOT TWO BINDERS. A fork that hands the whole
    /// <c>GobackStatementContext</c> to <c>OoBinder.OoBindMethodGoback</c> would RE-DECIDE which phrases
    /// exist — and read only <c>dataReference()</c> and <c>raisingPhrase()</c>. The 2023 status phrase would
    /// therefore be discarded in silence on the method arm: §2023:14.9.18.3 SR6/SR7/SR8 would never run there, and neither would
    /// the COBOL-2023 introduction gate (<c>GOBACK WITH ERROR STATUS ""</c> inside a method would compile
    /// and run clean at 2023, and <c>… STATUS 1.5</c> at 2014). That is the two-arm dispatch shape: a phrase is
    /// added to the ONE grammar rule and only one consumer learns of it. With the decode here and the method arm
    /// taking <see cref="GobackPhrases"/> instead of the parse node, an arm CANNOT read past a phrase it does
    /// not know about — <c>GobackPhraseDecodeDriftTests</c> holds both halves of that true.</para>
    /// <para>The STATUS phrase is decoded to its bound form because its screen is CONTEXT-FREE: §2023:14.9.18.3's
    /// syntax rules carry no "in a main program" qualifier (only General rules 7–10 do), so SR6/SR7/SR8 are owed
    /// by a method's GOBACK exactly as by a program's. RETURNING and RAISING stay parse contexts: what the two
    /// arms DO with them genuinely differs (§2023:14.9.18.4 GR2's activation result vs GR4's method return).</para></summary>
    /// <remarks>⛔ THE TAIL IS A LIST because §2023:14.9.18.2's bracket carries CHOICE INDICATORS:
    /// both phrases may be written, in either order, each once. The grammar says zero-or-more-any-order with a
    /// <c>*</c>; §2023:5.2.6.4's "only once" half is read HERE, through the shared
    /// <see cref="ChoiceIndicators.AtMostOnce"/> — not as a hand-written "if both, error", so the next figure
    /// with choice indicators inherits it.</remarks>
    private GobackPhrases DecodeGobackPhrases(Core.GobackStatementContext g)
    {
        // ⛔ §2023:14.9.18.2's general format has no RETURNING/GIVING phrase (the grammar's own note), so
        // writing one is a nonstandard extension (ISO §2023:4.2.10), named here — the ONE decode both the
        // program and the method arm read — and not at either arm.
        if (g.dataReference() is not null) ctx.Edition.Extension(ExtensionIds.GobackReturning, "GOBACK RETURNING");
        return new(g.dataReference(),
            ChoiceIndicators.AtMostOnce(ctx.Edition, g.raisingPhrase(), "GOBACK", "the RAISING phrase", "14.9.18.2", clause2014: "14.9.17.1", clause2002: "14.8.17.1", clause1985: null, ConstructRegistry.Row(Constructs.StatementRaising2002)),
            host.TerminationStatus.BindTerminationStatus(
                ChoiceIndicators.AtMostOnce(ctx.Edition, g.statusPhrase(), "GOBACK", "the status phrase", "14.9.18.2", clause2014: null, clause2002: null, clause1985: null, ConstructRegistry.Row(Constructs.GobackStatus2023))));
    }

    /// <summary>The phrases of ONE <c>gobackStatement</c>, decoded once by <see cref="DecodeGobackPhrases"/> and
    /// consumed by both arms of the §2023:14.9.18.4 GR2/GR4 fork — the activation return (<see cref="BindGoback"/>)
    /// and the method return (<c>OoBinder.OoBindMethodGoback</c>).</summary>
    /// <param name="Returning">RETURNING/GIVING identifier-1 (§2023:14.9.18.4 GR2's activation result) — the only
    /// direct <c>dataReference</c> child of the rule; the RAISING tail nests its own.</param>
    /// <param name="Raising">The RAISING phrase (§2023:14.9.18.3 SR2–SR5), unbound: the program arm binds it through
    /// <c>RaisingBinder.EcBindRaising</c> and the method arm through <c>OoBinder.OoBindMethodRaising</c>.</param>
    /// <param name="Status">The 2023 status phrase, ALREADY SCREENED by §2023:14.9.18.3 SR6/SR7/SR8 (the shared
    /// <c>TerminationStatusBinder.BindTerminationStatus</c>), or null when the phrase is absent.</param>
    internal readonly record struct GobackPhrases(
        Core.DataReferenceContext? Returning,
        Core.RaisingPhraseContext? Raising,
        TerminationStatus? Status);


    /// <summary>⛔ THE ONE answer to "may this literal-position operand cross BY VALUE?" — CALL §2023:14.9.4.3 SR23 and
    /// its INVOKE twin §2023:14.9.23.3 SR16 are the same sentence ("If literal-2 or its corresponding formal parameter
    /// is specified with the BY VALUE phrase, literal-2 shall be a numeric literal"), so both screens ask here
    /// (BY VALUE ZERO is admitted, not only NULL).
    /// <list type="bullet">
    /// <item>A numeric literal.</item>
    /// <item>The figurative ZERO without ALL. It is a numeric literal wherever a literal is restricted to numeric
    /// (§2023:8.3.3.6.3 SR1a, <see cref="ExpressionBinder.IsNumericRestrictedZero"/>). <c>ALL ZERO</c> is not one:
    /// the former <c>zeroWord() is not null</c> test admitted it.</item>
    /// <item>NULL, which is not literal-2 at all. §2023:8.4.3.1.2 makes it an IDENTIFIER (Format 8,
    /// predefined-address; Format 6, predefined-object) of class pointer (§2023:8.4.3.10.1) or object (§2023:8.4.3.7.3
    /// SR2), carried by the grammar's `predefinedNull` rule. As identifier-4 it answers to §2023:14.9.4.3 SR22
    /// ("identifier-4 shall be of class numeric, object, or pointer"), which both of its classes satisfy.</item>
    /// </list></summary>
    internal static bool ByValueLiteralAdmitted(Core.LiteralContext lit) =>
        lit.numericLiteral() is not null || lit.nonNumericLiteral() is { } nn && ByValueLiteralAdmitted(nn);

    /// <summary>The nonnumeric literal's half of <see cref="ByValueLiteralAdmitted(Core.LiteralContext)"/>: the
    /// figurative ZERO without ALL, or NULL. It is asked of a literal the §2023:14.9.4.4 GR8 reduction recovered from a
    /// boolean node, which carries no <c>literal</c> context of its own.</summary>
    internal static bool ByValueLiteralAdmitted(Core.NonNumericLiteralContext nn) =>
        ExpressionBinder.IsNumericRestrictedZero(nn.figurativeConstant()) || nn.predefinedNull() is not null;

    /// <summary>ISO §2023:14.9.4.3 SR23 — "If literal-2 or its corresponding formal parameter is specified with the
    /// BY VALUE phrase, literal-2 shall be a numeric literal." Reported BY NAME: the rule was
    /// previously enforced only as a side effect of the grammar's expression spine, which bottoms out at
    /// <c>numericLiteral | ZERO_ARITH | functionCall | dataReference | ( … )</c> — the right verdict, delivered
    /// as a raw ANTLR "no viable alternative" that names no rule, and unreachable altogether for the rule's
    /// second subject (a keyword-less literal-2 whose FORMAL carries the phrase).</summary>
    private void Sr23LiteralIsNumeric(Core.LiteralContext lit, string subject)
    {
        if (ByValueLiteralAdmitted(lit)) return;
        Sr23Refusal(ConcatFolder.Spelling(lit), subject);
    }

    /// <summary><see cref="Sr23LiteralIsNumeric(Core.LiteralContext, string)"/> for a nonnumeric literal the §2023:14.9.4.4
    /// GR8 reduction recovered from a boolean node.</summary>
    private void Sr23LiteralIsNumeric(Core.NonNumericLiteralContext lit, string subject)
    {
        if (ByValueLiteralAdmitted(lit)) return;
        Sr23Refusal(ConcatFolder.Spelling(lit), subject);
    }

    private void Sr23Refusal(string spelling, string subject) =>
        ctx.Edition.Error(DiagnosticCatalog.CallByValueLiteralKind,
            $"CALL USING {spelling} with {subject}: literal-2 shall be a NUMERIC literal ({CallSyntaxRules.Rule(ctx.Edition.Edition, 23)})");

    /// <summary>The general rule of the returning-item conformance clause, "A returning item shall be specified in the activating
    /// statement if and only if a returning item is specified in the procedure division header of the activated element", as the
    /// edition in force numbers it: §2023:14.8.3.1, §2014:14.8.2, §2002:14.7.2.</summary>
    private string ReturningGeneral => EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ReturningGeneral);

    /// <summary>The <see cref="Sr23LiteralIsNumeric"/> twin for a literal-alias argument. A
    /// constant-name is literal-2 by substitution (§2023:13.10.4 GR1) with the SUBSTITUTED literal's class and category
    /// (GR2), so SR23 is a question about that literal and never about the name (§2023:13.10.3 SR2 is the admission — a
    /// constant-name "may be used anywhere that a format specifies a literal of [its] class and category"); a
    /// symbolic-character is a figurative constant other than ZERO, the only one §2023:8.3.3.6.3 SR1a admits where a
    /// literal is restricted to numeric, so it never satisfies SR23.</summary>
    private void Sr23AliasIsNumeric(ExpressionBinder.LiteralAlias alias, string subject)
    {
        if (alias.IsNumeric) return;
        ctx.Edition.Error(DiagnosticCatalog.CallByValueLiteralKind,
            $"CALL USING {alias.Word} with {subject}: the argument is the {alias.Described}, and {CallSyntaxRules.Rule(ctx.Edition.Edition, 23)} "
            + "requires literal-2 to be a numeric literal when it or its corresponding formal parameter is specified "
            + "with the BY VALUE phrase");
    }

    /// <summary>
    /// ISO §2023:14.9.4.3 SR22 — a BY VALUE operand "shall be of class numeric, object, or pointer": the ONE class screen,
    /// shared by the EXPLICIT BY VALUE arm and the Format-2 bare argument whose FORMAL is BY VALUE (so the
    /// two arms do not each run half the rule).
    /// </summary>
    /// <remarks>
    /// <para>
    /// ⛔ CLASSIFY THE UNDERLYING REFERENCE, NOT THE WRAPPER — <see cref="ParameterConformance.ValueArgumentClass"/>
    /// unwraps a bare identifier (BoundNumRef) and an index-name (BoundIndexRef, class index). It is
    /// the SAME class answer the function-identifier's §2023:8.4.3.2.3 SR10 screen asks, and every arm
    /// asks it, so no arm classifies by its own reading. The refusal names the class through
    /// <c>IntrinsicArgumentRules.ClassNameOf</c>: a strongly-typed group's class is its type-name (§2023:8.5.2.1).
    /// </para>
    /// <para>
    /// Strict-reject with the leniency dialect-gated, the disposition DA6 established for the sibling §2023:8.8.1.1
    /// question. GnuCOBOL accepts an alphanumeric operand as an extension and silently assumes BY CONTENT — a
    /// DIFFERENT passing mode from the one written, which is why accepting it quietly is the wrong kindness: the
    /// callee would receive an address where the source said value.
    /// </para>
    /// <para>
    /// ⚠ Fail-open on an undecidable class, exactly as the intrinsic screen does: a false reject turns legal
    /// COBOL away, a missed one leaves a rule unenforced, and only the first is forbidden outright.
    /// </para>
    /// </remarks>
    private void ValueClassScreen(BoundOperand operand, string what)
    {
        if (ParameterConformance.ValueArgumentClass(operand) is not { } actual
            || actual is CobolClass.Numeric or CobolClass.Object or CobolClass.Pointer) return;
        string rule = $"CALL USING BY VALUE operand '{what}' is of class {IntrinsicArgumentRules.ClassNameOf(operand, actual)}; "
            + $"{CallSyntaxRules.Rule(ctx.Edition.Edition, 22)} admits only class numeric, object or pointer by value";
        if (ctx.Edition.Permissive)
            ctx.Edition.Warning(DiagnosticCatalog.CallByValueOperandClass, $"{rule}; accepted under --permissive");
        else
            ctx.Edition.Error(DiagnosticCatalog.CallByValueOperandClass, $"{rule}. --permissive accepts it as an extension");
    }

    /// <summary>An unresolved CALL operand: a SCREEN SECTION name draws the CITED §2023:14.9.4.3
    /// SR3/SR7 rejection at bind time — the R32 posture distinguishes "declared in an unsupported section"
    /// from "not defined", and BoundUnsupported would stage the answer to run time (a wrong-stage
    /// shape). Everything else keeps the staged-loud posture.</summary>
    /// <param name="answer">The SENDING resolver's closed answer; absent for a receiving operand,
    /// whose chokepoint (<see cref="ExpressionBinder.ResolveReceiving"/>) reports every null it returns.</param>
    private BoundStatement OperandUnresolved(Core.DataReferenceContext dref, string role, RefResolution? answer = null)
    {
        if (dref.cobolWord() is { } screenWord && ctx.Data.Symbols.DataNames.DeclaresScreenName(screenWord.GetText()))
        {
            string text = WrittenSource.Of(dref);
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallOperandSection,
                $"CALL {role} '{text}' names a SCREEN SECTION entry; ISO §2023:14.9.4.3 "
                + (role.StartsWith("RETURNING") ? "SR7" : "SR3")
                + " requires a data item defined in the file, working-storage, local-storage, or linkage section");
        }
        return answer?.Refusal(ctx.Edition) ?? BoundRejected.Reported(ctx.Edition);
    }

    /// <summary>What a program does about an operand that SR3 refuses in the CALL that names no prototype.</summary>
    private const string NoSectionRemedy = "move the value to a data item and pass that, or name the program's prototype in the CALL (or write AS NESTED), "
        + "which passes the value BY CONTENT";

    /// <summary>⛔ SR3 OF THE CALL THAT NAMES NO PROTOTYPE, asked of an argument that is no reference to storage. "Identifier-2 shall reference
    /// an address-identifier or a data item defined in the file, working-storage, local-storage, or linkage section" (§2023:14.9.4.3 SR3; §2014:14.9.4.2
    /// SR3; §2002:14.8.4.2 SR3 with the communication section) stands before the rule's BY REFERENCE sentence and has no condition, so it governs the BY
    /// CONTENT operand of that format, whose only operand is identifier-2 (the program-prototype format's BY CONTENT operand is identifier-4, which no
    /// section rule names). <paramref name="kind"/> says what the operand references instead; null when it meets the rule. An object property is
    /// "specified wherever a data item with that description would be valid" (§2023:8.4.3.9.3 SR5) and never comes here.</summary>
    /// <param name="vendorLane">The operand is a function-identifier: <c>--permissive</c> takes it, with a warning, as it takes an arithmetic
    /// expression in the same place (<see cref="Format1Narrowing"/>; docs/CONFORMANCE.md D-CALLV).</param>
    private void ScreenNoSection(string? kind, string written, bool vendorLane = false)
    {
        if (kind is null) return;
        var rule = StorageSectionRule.CallUsing(ctx.Edition.Edition);
        string message = $"CALL USING argument '{written}' references {kind}; {EditionInfo.Designated(rule.Clause)} requires "
            + ctx.Edition.Edition.Choose("", "an address-identifier or ") + rule.Sections;
        if (vendorLane && ctx.Edition.Permissive)
            ctx.Edition.Warning(DiagnosticCatalog.CallOperandSection, message + "; accepted under --permissive and passed BY CONTENT");
        else
            ctx.Edition.Error(DiagnosticCatalog.CallOperandSection, message + ctx.Edition.Edition.Choose("", "; " + NoSectionRemedy));
    }

    /// <summary><see cref="ScreenNoSection"/> of an argument that is a function-identifier, an inline method invocation, an object-view
    /// or SELF. An object-view is a reference of its identifier-1 (§2023:8.4.3.5.4 GR1), so the rule is asked of that. SUPER and NULL
    /// have rules of their own, which their binding reports.</summary>
    private void ScreenSoleIdentifier(Core.ArithmeticExpressionContext expression)
    {
        string written = WrittenSource.Of(expression);
        switch (SoleOperand.OoIdentifier(expression))
        {
            case null:
                ScreenNoSection(SectionDataItem.FunctionValueKind(ctx.Edition.Edition), written, vendorLane: true);
                break;
            case Core.InlineMethodInvocationContext:
                ScreenNoSection("a temporary data item, the value the method returns", written);
                break;
            case Core.SelfAndSuperContext self when self.SELF() is not null:
                ScreenNoSection(SelfKind, written);
                break;
            case Core.ObjectViewContext { } view when view.objectReferenceTerm() is var term:
                if (term.functionCall() is not null)
                    ScreenNoSection(SectionDataItem.FunctionValueKind(ctx.Edition.Edition), written, vendorLane: true);
                else if (term.selfAndSuper()?.SELF() is not null)
                    ScreenNoSection(SelfKind, written);
                else if (term.dataReference() is { } viewed && !ctx.Refs.ObjectProperties.IsObjectPropertyReference(viewed))
                    ScreenNoSection(ctx.Refs.Probe(viewed)?.NonSectionKind, written);
                break;
        }
    }

    private const string SelfKind = "the predefined object reference SELF, which no DATA DIVISION entry describes";

    /// <summary>ISO §2023:14.9.4.3 SR20, broken by a keyword-less identifier of the program-prototype CALL for which GR9 a)2 assumes BY
    /// CONTENT: the phrase "shall not be omitted when identifier-4 is an identifier that is permitted as a receiving operand, except
    /// that BY CONTENT may be omitted when identifier-4 is an object property". Such an identifier is one that may receive and that SR3 keeps
    /// from BY REFERENCE: PAGE-COUNTER, a sum counter, and the working-storage and file data of a factory or an instance object. A
    /// BY VALUE formal parameter gives the argument BY VALUE (GR9 b) and the question does not arise.</summary>
    private void ReportOmittedContent(Core.DataReferenceContext written) =>
        ctx.Edition.Error(DiagnosticCatalog.CallContentPhraseOmitted,
            $"CALL USING argument '{WrittenSource.Of(written)}' is permitted as a receiving operand and cannot be passed BY REFERENCE "
            + $"({CallSyntaxRules.Rule(ctx.Edition.Edition, 3)}), so BY CONTENT shall not be omitted "
            + $"({CallSyntaxRules.Rule(ctx.Edition.Edition, 20)}); write BY CONTENT {WrittenSource.Of(written)}");

    /// <summary>The CALL operand chokepoint — ISO §2023:14.9.4.3 SR3/SR6/SR8/SR10/SR11/SR12/SR18
    /// over the RESOLVED mode (after GR5's transitivity or GR9's formal derivation), for every Place-carrying
    /// USING argument and the RETURNING item, so both arms of every dispatch meet the same law.</summary>
    /// <param name="written">The operand's reference as written — the storage-section screen's object-property
    /// test and its diagnostic text.</param>
    private void ScreenCallOperand(Place p, Core.DataReferenceContext written, CobolPassMode mode, bool formatTwo,
                                   bool isReturning)
    {
        var item = p.Item;
        string? name = item.CobolName;
        string role = isReturning ? "RETURNING item" : "USING argument";

        // SR3 sentence 1 / SR7 — "a data item defined in the file, working-storage, local-storage, or linkage
        // section" (a report's PAGE-COUNTER crossing BY REFERENCE is refused as a RETURNING item). SR3
        // governs identifier-2, which is every USING operand of Format 1 and the BY REFERENCE operand of Format 2
        // (Format 2's BY CONTENT / BY VALUE operand is identifier-4, which no section rule names); SR7 governs the
        // RETURNING item of both formats. The ONE screen (ParameterConformance) INVOKE's SR9/SR11 ask too.
        // At COBOL-85 the SAME requirement is the edition's own §1985:X.5.2.3 SR3, which names EVERY operand of the
        // USING phrase and admits no address-identifier (the 1985 CALL has no 2002+ Format 2, so formatTwo is
        // false and every operand was always screened): the '85
        // DEBUG-ITEM register is refused under that rule, not under a 2023 rule about a register that edition lacks.
        if (ctx.Edition.Edition.Year < 2002)
            host.Params.ScreenSection(p, written, DiagnosticCatalog.CallOperandSection, $"CALL {role}",
                StorageSectionRule.CallUsing(ctx.Edition.Edition), addressAdmitted: false);
        else if (isReturning || !formatTwo || mode is CobolPassMode.Reference)
            host.Params.ScreenSection(p, written, DiagnosticCatalog.CallOperandSection, $"CALL {role}",
                isReturning ? StorageSectionRule.CallReturning(ctx.Edition.Edition) : StorageSectionRule.CallUsing(ctx.Edition.Edition),
                addressAdmitted: !isReturning);

        // ⛔ THE ANY LENGTH SCREEN IS EXACTLY AS WIDE AS THE TWO RULES THAT STATE IT:
        //   SR11 (FORMAT 1) — "Identifier-2 and identifier-3 shall not be described with the ANY LENGTH clause":
        //        every USING operand in every mode, and the RETURNING item.
        //   SR18 (FORMAT 2) — "Identifier-4 shall not be described with the ANY LENGTH clause": identifier-4 is
        //        the BY CONTENT / BY VALUE operand of the Format-2 figure, so only those modes.
        // A FORMAT-2 BY REFERENCE identifier-2 and a Format-2 identifier-3 are NOT screened here, because no
        // syntax rule forbids them: SR25 hands both to §2023:14.8's conformance rules, which ADMIT an ANY LENGTH
        // operand against an ANY LENGTH formal/returning item — §2023:14.8.2.3.2 rule e) ("If the argument is
        // described with the ANY LENGTH clause, the corresponding formal parameter shall be described with the
        // ANY LENGTH clause") and §2023:14.8.3.3 rule 4 (the receiving returning item likewise) — and the
        // run-time relation the conformance loop below asks (ArgumentConformance / ReturningConformance) states exactly those. The screen
        // does not fire for EVERY Format-2 operand, which would refuse a contained program that forwards its own ANY
        // LENGTH formal `CALL "C" AS NESTED USING BY REFERENCE L` to another ANY LENGTH formal — legal source
        // (§2023:13.18.2.3 SR2/SR3 make such a formal exist only in a contained program, function or method).
        // The split by format is 2014's (§2014:14.9.4.2 SR11 / SR18). COBOL-2002 states ONE rule under ALL FORMATS —
        // "Identifier-2, identifier-3, and identifier-4 shall not be described with the ANY LENGTH clause"
        // (§2002:14.8.4.2 SR10) — so there every USING operand and the RETURNING item of every format is screened
        // (DialectBehavior.CallAnyLengthOperandRuleByFormat).
        bool byFormat = DialectBehaviors.IsActive(DialectBehavior.CallAnyLengthOperandRuleByFormat, ctx.Edition.DialectLevel);
        bool anyLengthBanned = !byFormat || !formatTwo || (!isReturning && mode is CobolPassMode.Content or CobolPassMode.Value);
        if (item.IsAnyLength && anyLengthBanned)
            ctx.Edition.Error(DiagnosticCatalog.AnyLengthCallArgument, $"CALL {role} '{name}' is described with the ANY LENGTH clause ("
                // COBOL-85 has no ANY LENGTH clause; the first edition to state the rule is cited there.
                + ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.4.2 SR10", formatTwo ? "§2023:14.9.4.3 SR18" : "§2023:14.9.4.3 SR11", y2014: formatTwo ? "§2014:14.9.4.2 SR18" : "§2014:14.9.4.2 SR11") + ")");

        // SR3 sentence 2: BY REFERENCE (specified or implied) shall not carry factory/instance object data.
        if (!isReturning && mode is CobolPassMode.Reference && ctx.Data.Oo.IsObjectData(item))
            ctx.Edition.Error(DiagnosticCatalog.CallByReferenceObjectData,
                $"CALL USING BY REFERENCE '{name}': identifier-2 shall not be defined in the working-storage "
                + $"or file section of a factory or an instance object ({CallSyntaxRules.Rule(ctx.Edition.Edition, 3)})");

        // SR10 (Format 1, BY REFERENCE specified or implied).
        if (!isReturning && !formatTwo && mode is CobolPassMode.Reference)
        {
            string? kind =
                StrongTypeModel.IsStrongGroup(item) ? "a strongly-typed group item"
                : p.Pic?.Category is PicCategory.ObjectReference ? "a data item of class object"
                : p.Pic?.Category is PicCategory.Pointer or PicCategory.ProgramPointer
                                     or PicCategory.FunctionPointer ? "a data item of class pointer"
                : null;
            if (kind is not null)
                ctx.Edition.Error(DiagnosticCatalog.CallByReferenceOperandKind,
                    $"CALL USING BY REFERENCE '{name}' is {kind} ({CallSyntaxRules.Rule(ctx.Edition.Edition, 10)} — Format 1 shall pass "
                    + $"neither by reference; the program-prototype CALL admits them under {CallSyntaxRules.Conformance(ctx.Edition.Edition)})");
        }

        // SR12 (Format 1, any mode): no variable-length group (§2023:8.5.1.12.1) — the ONE predicate.
        // ⛔ THE `!isReturning && !formatTwo` GATE IS SPEC-CORRECT ON BOTH CONJUNCTS. DO NOT "FIX" IT, and do
        // not clone this screen at INVOKE (arm C of the derivation reversed the finding that
        // proposed exactly that). In the PRINTED standard SR12 sits under the **FORMAT 1** heading, which opens
        // at SR10 and closes at SR13's `FORMAT 2`, and its sentence names **identifier-2** only — never
        // identifier-3, the RETURNING item of SR7/SR9. Format 2's own law is SR25: "The rules for conformance
        // specified in 14.8.2, Parameters and 14.8.3, Returning items apply" — and §2023:14.8.2.2 / §2023:14.8.3.2 ADMIT
        // a variable-length group subject to the §2023:8.5.1.12 COMPATIBILITY relation rather than forbidding it,
        // with §2023:14.9.4.4 GR3d making the verdict a RUNTIME EC-PROGRAM-ARG-MISMATCH where the callee's
        // description is not statically visible. §2023:14.9.23.3 SR1–SR17 (INVOKE) contains no such prohibition at
        // all; an SR12 clone there would REJECT LEGAL SOURCE. The compatibility relation itself now EXISTS —
        // the §2023:8.5.1.12 walk ActivationClauses.VariableLengthViolation asks at all three Format-2 / INVOKE
        // boundaries, with the crossing carried by CobolVarGroup — so this gate stays
        // exactly as narrow as SR12's own sentence.
        if (!isReturning && !formatTwo && item.IsGroup && DataItem.HasVariableLengthSubordinate(item))
            ctx.Edition.Error(DiagnosticCatalog.CallVariableLengthGroup,
                $"CALL USING argument '{name}' references a variable-length group (a DYNAMIC LENGTH item or "
                + $"dynamic-capacity table is subordinate to it) — {CallSyntaxRules.Rule(ctx.Edition.Edition, 12)}");

        // SR6 (BY REFERENCE argument) / SR8 (RETURNING): a bit item must sit statically on a byte boundary — the
        // proof the function-identifier's §2023:8.4.3.2.3 SR14 asks too, so it lives in ParameterConformance.
        if ((isReturning || mode is CobolPassMode.Reference) && BitLayout.IsBitItem(item))
            host.Params.ScreenBitAlignment(p, DiagnosticCatalog.CallBitAlignment, $"CALL {role}",
                isReturning ? BitAlignmentStatement.CallReturning : BitAlignmentStatement.CallReference);
    }
}
