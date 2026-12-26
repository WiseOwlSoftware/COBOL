// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The program a CALL statement activates (ISO §2023:14.9.4.4 GR3b), as <see cref="CallTargetResolver.Resolve"/> found it:
/// its name (literal-1, the content of identifier-1, or the externalized name of the program prototype), and what is known at bind time
/// of the program that name reaches.</summary>
internal sealed record CallTarget
{
    /// <summary>The program-name known at bind time (literal-1, or a program prototype's externalized name), else null.</summary>
    internal required string? LiteralName { get; init; }

    /// <summary>identifier-1, whose content at run time names the program or whose program-pointer locates it, else null.</summary>
    internal required BoundOperand? DynamicName { get; init; }

    /// <summary>Where the program a program-prototype-name identifies is located (§2023:12.3.8.4 GR10).</summary>
    internal required string? ScopePath { get; init; }

    /// <summary>identifier-1 is a PROGRAM-POINTER item (§2023:14.9.4.3 SR1).</summary>
    internal required bool IsPointerTarget { get; init; }

    /// <summary>The NESTED phrase is written.</summary>
    internal required bool AsNested { get; init; }

    /// <summary>The program prototype the statement names, by the AS phrase or by a bare program-prototype-name.</summary>
    internal required ProgramPrototype? Prototype { get; init; }

    /// <summary>The signature of the callee, from the containment table (AS NESTED) or from the program prototype; every conformance rule
    /// reads it and none asks which of the two produced it.</summary>
    internal required CalleeSignature? Callee { get; init; }

    /// <summary>Whether the element this CALL activates is a definition this compilation group compiles — AS NESTED, or a
    /// prototype through §2023:12.3.8.4 GR10a)'s definition that names no other program (DESIGN-external-repository §4.2).
    /// Only then can the activated program not differ from the signature checked here; otherwise
    /// §2023:14.9.4.4 GR3d is asked again at run time against the program actually activated.</summary>
    internal required bool CalleeCompiledHere { get; init; }

    /// <summary>The statement is §2023:14.9.4.2 Format 2, selected by the AS phrase or by a bare program-prototype-name.</summary>
    internal required bool FormatTwo { get; init; }

    /// <summary>The refusal of an identifier-1 that did not resolve. The statement is refused after its other operands and its exception
    /// phrases are bound, so each reports its own fault.</summary>
    internal required BoundStatement? OperandRefusal { get; init; }

    internal IReadOnlyList<LinkageFormal>? Formals => Callee?.Formals;

    /// <summary>How the conformance diagnostics name the callee: the checks are one set, and only the provenance of the signature
    /// differs.</summary>
    internal string Where => AsNested ? "CALL AS NESTED" : $"CALL of program-prototype '{Prototype?.Name}'";
}

/// <summary>Resolves the program a CALL statement names (ISO §2023:14.9.4.3 SR1, SR2, SR13, SR15, SR16; §2023:14.9.4.4 GR3b, GR7), and holds
/// the readings of a program-name operand that CANCEL shares: literal-1, a program-prototype-name, and the category of
/// identifier-1.</summary>
internal sealed class CallTargetResolver(BinderContext ctx, StatementBindContext host)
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
    internal bool ProgramPrototypeNamesExist =>
        ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ProgramPrototypeName2002);

    /// <summary>The target of <paramref name="call"/>, or null when a rule refuses the statement for it, with what the statement binds to
    /// in <paramref name="refusal"/>.</summary>
    internal CallTarget? Resolve(Core.CallStatementContext call, out BoundStatement? refusal)
    {
        refusal = null;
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
        bool asNested = false;
        ProgramPrototype? prototype = null;
        // literal-1, as written or spelled by a constant-name (ISO §2023:13.10.3 SR2), asked ONCE: §2023:14.9.4.3 SR15's
        // presence test, the NESTED scope lookup and the static target all read it.
        var callTarget = call.callTarget();
        var target = callTarget?.sendingOperand();
        ProgramNameOperand? literal1 = Literal1Of(callTarget?.litProgramName1, target?.sendingIdentifier()?.dataReference());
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
                if (ResolvePrototype(asPhrase.cobolWord(), "CALL AS") is not { } proto) return Refused(BoundRejected.Reported(ctx.Edition), out refusal);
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
                    return Refused(BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallAsNestedContext,
                        $"CALL AS NESTED inside a {noun}: the NESTED phrase may be specified only in a program "
                        + $"definition ({CallSyntaxRules.Rule(ctx.Edition.Edition, 13)})"), out refusal);
                }
                // §2023:14.9.4.3 SR15: literal-1 shall be specified, and shall name a COMMON program or a program
                // directly contained in the calling program.
                if (literal1 is null)
                {
                    return Refused(BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallAsNestedScope,
                        "CALL AS NESTED: literal-1 shall be specified — the NESTED phrase names a contained or "
                        + $"COMMON program by its PROGRAM-ID literal, not through an identifier ({CallSyntaxRules.Rule(ctx.Edition.Edition, 15)})"), out refusal);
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
        using var atProgram = ctx.Edition.At((Antlr4.Runtime.ParserRuleContext?)callTarget ?? call.callAsPhrase());   // a rule about the program called stands at its name
        if (literal1 is { } gated && gated.Form(ctx.Edition.Edition.Year).Fault == ProgramNameFault.RefusedLiteral) return Refused(new BoundNop(), out refusal);
        if (asNested && literal1 is { } asLit)
        {
            // The name is read and FORMED by the ONE program-name-literal reader, exactly as the target below is,
            // so the bind-time scope table and the run-time resolver match the same string.
            if (ProgramName(asLit, "CALL AS NESTED", CallProgramNameRule, "§1985:X.5.2.3 SR1") is not { } nestedName)
                return Refused(BoundRejected.Reported(ctx.Edition), out refusal);
            if (host.NestedCallables is { } nc && nc.TryGetValue(new(nestedName), out var sig))
                (callee, calleeCompiledHere) = (sig, true);
            else
            {
                return Refused(BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallAsNestedScope,
                    $"CALL AS NESTED \"{nestedName}\": the name shall be a program contained directly within "
                    + $"the calling program, or a visible common program ({CallSyntaxRules.Rule(ctx.Edition.Edition, 15)})"), out refusal);
            }
        }

        // ── Target: literal (static) or identifier (dynamic, resolved at run time — GR3b) ──
        string? literalName = null;
        BoundOperand? dynamicName = null;
        // A refused identifier-1, argument or RETURNING item refuses the statement, after the operands beside it and the
        // exception phrases are bound: each reports its own fault.
        BoundStatement? operandRefusal = null;
        string? scopePath = null;   // where the program a program-prototype-name identifies is located (§2023:12.3.8.4 GR10)
        bool isPointerTarget = false;   // identifier-1 is a PROGRAM-POINTER item (§2023:14.9.4.3 SR1; P10 Step 7)
        if (literal1 is { } lit)
        {
            // Through the ONE program-name-literal reader — SR2 admits alphanumeric AND
            // national literals (a hexadecimal literal IS §2023:8.3.3.2 Format 2 of an alphanumeric one), so a
            // STRINGLIT-only read would send N"P" / X".." to a run-time loud on legal source. A constant-name is
            // literal-1 too, so `CALL K` is a static call of the program K's literal names.
            if (ProgramName(lit, "CALL", CallProgramNameRule, "§1985:X.5.2.3 SR1") is not { } pn) return Refused(BoundRejected.Reported(ctx.Edition), out refusal);
            literalName = pn;
            RecordProgramName(callTarget?.litProgramName1, pn);
        }
        else if (target?.sendingIdentifier() is { } identifier1 && identifier1.dataReference() is var dref)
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
            var protoWord = dref is not null && prototype is null && ProgramPrototypeNamesExist && ctx.Refs.NamedItem(dref) is null
                ? BarePrototypeWord(dref) : null;
            if (protoWord is { } bareWord
                && ctx.Symbols.Identify(bareWord, NameClasses.ProgramPrototype, report: true)?.Symbol is { } bareProto)
                // GR3 b) third bullet: "If neither identifier-1 nor literal-1 is specified,
                // program-prototype-name-1 determines the externalized program-name of the program being
                // called, according to the rules specified in 12.3.8, REPOSITORY paragraph."
                prototype = bareProto;
            else if (protoWord is { } declaredWord
                     && ctx.Symbols.Prototypes.DeclaresProgramSpecifier(declaredWord.GetText()))
                // The word is a declared PROGRAM specifier that registered no prototype — no provider answered it (REPO-1 at
                // the specifier, DESIGN-external-repository §8.2 step 4) or its literal-3 was refused (silent: reported at
                // the specifier) — so this is SR16's undeclared prototype, never a data name.
            {
                _ = ResolvePrototype(declaredWord, "CALL");
                return Refused(BoundRejected.Reported(ctx.Edition), out refusal);
            }
            else
            {
                // identifier-1 in any format: an identifier barred only from a receiving operand (§2023:8.4.3.2.3 SR1,
                // §2023:8.4.3.4.3 SR1; §1985:IV.4.3.8.3.3 SR3) is one here, and the temporary item it references holds
                // the name of the program, or is the program-pointer the CALL activates through.
                dynamicName = host.SendingId.Temporary(identifier1, "CALL");
                if (dynamicName is null)
                {
                    if (dref is null) return Refused(BoundRejected.Reported(ctx.Edition), out refusal);
                    if (host.Operand.ResolveSending(dref) is var calleeAnswer && calleeAnswer.Place is not { } place)
                        operandRefusal = calleeAnswer.Refusal(ctx.Edition);   // the resolver's answer picks the node
                    else dynamicName = new BoundFieldOperand(place);
                }
                if (dynamicName is not null && Identifier1Screen(dynamicName, WrittenSource.Of(identifier1), prototype, out isPointerTarget) is { } refused)
                    return Refused(refused, out refusal);
            }
        }
        else if (target is not null)
        {
            // A literal target that is no program-name literal: the one mapping reports or screens it.
            dynamicName = host.SendingId.Bind(target, "CALL");
            if (Identifier1Screen(dynamicName, WrittenSource.Of(target), prototype, out isPointerTarget) is { } refused)
                return Refused(refused, out refusal);
        }
        else if (prototype is null)
            // The bracket may be omitted only in Format 2, where the outer brace then supplies the operand. With
            // neither a target nor a prototype there is nothing to activate.
            return Refused(BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "CALL with neither a program identifier or literal nor a "
                + "program-prototype-name: every CALL format names the program to activate (ISO §2023:14.9.4.2)"), out refusal);

        // §2023:14.9.4.4 GR7: "If the NESTED phrase is not specified, program-prototype-name-1 is used to determine
        // the characteristics of the called program." Its externalized name is the program-name whenever
        // identifier-1/literal-1 was not written (GR3 b)), and its signature — when §2023:12.3.8.4 GR10a found the
        // definition in this compilation group — is the ONE callee signature every §2023:14.8.2/§2023:14.8.3 check below
        // reads. A GR10 c) prototype (a separately-compiled program) legally carries none; the locate and the
        // EC-PROGRAM-ARG-MISMATCH conformance check then happen at activation, per GR3 b) and GR3 d).
        if (prototype is { } proto2)
        {
            // GR3 b): with neither identifier-1 nor literal-1 written, the program activated IS the prototype's; a written
            // target names a program by its own value, and only a literal that reaches that same program by the scope of
            // program-names pins it at bind time: a program contained in the caller can have the prototype's externalized name
            // (§2023:8.4.6.3 SR1).
            bool activatesPrototypeProgram = dynamicName is null
                && (literalName is null || proto2.Names(host.ProgramReached?.Invoke(new(literalName))));
            if (literalName is null && dynamicName is null)
                (literalName, scopePath) = (proto2.ExternalizedName, proto2.ScopePath);
            if (callee is null)
                (callee, calleeCompiledHere) = (proto2.Signature, proto2.DefinitionCompiledHere && activatesPrototypeProgram);
        }
        return new CallTarget
        {
            LiteralName = literalName,
            DynamicName = dynamicName,
            ScopePath = scopePath,
            IsPointerTarget = isPointerTarget,
            AsNested = asNested,
            Prototype = prototype,
            Callee = callee,
            CalleeCompiledHere = calleeCompiledHere,
            // Format 2 is selected by the AS phrase OR by a bare program-prototype-name operand (the two spellings of
            // §2023:14.9.4.2 Format 2). Every narrowing that reads it — Format 1's ban on BY VALUE, on a
            // BY CONTENT literal and on bare non-identifier arguments — therefore relaxes for both.
            FormatTwo = call.callAsPhrase() is not null || prototype is not null,
            OperandRefusal = operandRefusal,
        };

        static CallTarget? Refused(BoundStatement statement, out BoundStatement? refusal)
        {
            refusal = statement;
            return null;
        }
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
                    // SR14 is no COBOL-2002 or COBOL-85 rule (the predicate above), so its 2014 text, the first to state it, stands at both;
                    // the pointer's restriction is COBOL-2002's too.
                    + ctx.Edition.Edition.CiteRuleFrom2014("§2014:14.9.4.2 SR14", "§2023:14.9.4.3 SR14") + "; "
                    + ctx.Edition.Edition.Cite("§2014:13.18.60.3 GR24", "§2023:13.18.60.4 GR25", y2002: "§2002:13.16.58.3 GR17", y2014: "§2014:13.18.60.3 GR24") + ")");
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
    internal string? OperandTargetRefusal(BoundOperand target) => target switch
    {
        BoundOperandError => null,
        BoundFieldOperand { Place: var place } => NameTargetRefusal(place),
        BoundComputedOperand { Expr: BoundLinageCounterRef or BoundReportCounterRef } => "an unsigned integer data item",
        _ => OperandUsage.FunctionIdentifierCategory(target) is not { } category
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
    /// lattice instead (<c>OperandClass.ClassOf</c>), whose answer for a strongly-typed group is
    /// ALPHANUMERIC — §2023:15.3 AR2's reading of a function ARGUMENT, not the group's own class, which §2023:8.5.2.1 makes
    /// its type-name — so a strongly-typed group (and a variable-length one, which §2023:13.18.29.4 GR3 excludes from the
    /// alphanumeric group items) was accepted and its character image read as a program-name at run time.
    /// <para>⚠ An operand whose class is not statically decidable (a recovery profile for an entry whose PICTURE was
    /// already refused) is admitted, exactly as every class screen over the lattice fails open.</para></summary>
    private string? NameTargetRefusal(Place target) =>
        OperandClass.ClassOfPlace(target) is null || ItemCategory.IsAlphanumericOrNational(target, ctx.Edition.Edition)
            ? null
            : ItemCategory.Face(target, ctx.Edition.Edition);

    /// <summary>literal-1 of a CALL or CANCEL target written <c>literal | dataReference</c>: the written literal, or
    /// the literal a constant-name or symbolic-character spells (ISO §2023:13.10.3 SR2; §2023:8.3.3.6.3 SR1), or
    /// <see langword="null"/> when the data reference is identifier-1 or program-prototype-name-1. The alias is asked
    /// FIRST, as every procedure operand asks it (<see cref="OperandBinder.FieldOperand"/>), so a word the element
    /// declares as a constant-name is never read as an inherited program-prototype-name of the same spelling.</summary>
    internal ProgramNameOperand? Literal1Of(Core.LiteralContext? lit, Core.DataReferenceContext? dref) =>
        lit is not null ? ProgramNameLiteral.Of(host.Literal, lit)
        : dref is not null ? ProgramNameLiteral.Of(host.Literal, dref)
        : null;

    /// <summary>The literal-1 syntax rule of CALL or CANCEL (SR2) in each edition from COBOL-2002 on, which number it alike
    /// under their own statement clauses; COBOL-85's is the caller's other argument.</summary>
    internal readonly record struct ProgramNameRule(string Y2023, string Y2002, string Y2014);

    /// <summary>CALL's literal-1 rule: §2023:14.9.4.3 SR2, §2014:14.9.4.2 SR2, §2002:14.8.4.2 SR2.</summary>
    private static readonly ProgramNameRule CallProgramNameRule = new("§2023:14.9.4.3 SR2", "§2002:14.8.4.2 SR2", "§2014:14.9.4.2 SR2");

    /// <summary>The program-name <paramref name="literal1"/> forms, through the ONE reader (<see cref="ProgramNameLiteral"/>)
    /// — §2023:14.9.4.3 SR2 / §2023:14.9.5.3 SR2 admit an alphanumeric OR national literal whose length is not
    /// zero. Reports the SR violation itself and returns null — a boolean literal, a numeric literal and a
    /// zero-length name each draw the cited diagnostic instead of a run-time loud.</summary>
    internal string? ProgramName(ProgramNameOperand literal1, string verb, ProgramNameRule clause, string clause1985)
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
    internal void RecordProgramName(Core.LiteralContext? written, string name)
    {
        if (written is null) return;
        var program = new ExternalizedProgramName(name);
        ctx.Symbols.Prototypes.RecordProgramName(written, program, () => host.ProgramReached?.Invoke(program));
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
    internal ProgramPrototype? ResolvePrototype(Antlr4.Runtime.ParserRuleContext word, string verb, string alsoNot = "")
    {
        using var atName = ctx.Edition.At(word);
        if (ctx.Symbols.Identify(word, NameClasses.ProgramPrototype, report: true)?.Symbol is { } proto) return proto;
        string name = word.GetText();
        string nameWritten = WrittenSource.Of(word);
        if (ctx.Edition.NoteCauseReportedAtEntry(ctx.Symbols.Prototypes.RefusedProgramSpecifier(name))) return null;   // reported at the specifier
        ctx.Edition.Error(DiagnosticCatalog.ProgramPrototypeUndeclared,
            $"{verb} {nameWritten}: '{nameWritten}' is not a program prototype — {ctx.Symbols.Prototypes.WhyNoPrototype(name, ctx.Edition.Edition)}{alsoNot}");
        return null;
    }

    /// <summary>The signature a Format-2 CALL activates, asked WITHOUT binding the statement: the statement funnel
    /// (<see cref="GatedMessageTagScreen"/>) needs it before <see cref="Resolve"/> runs, and a
    /// pure question reports nothing. The same three producers <see cref="Resolve"/> reads into the target's callee -- AS NESTED
    /// literal-1 through the contained-program table (§2023:14.9.4.3 SR15), AS program-prototype-name-1 and a bare
    /// program-prototype-name-1 (§2023:14.9.4.4 GR7, spelling (b) of §2023:14.9.4.2) through the prototype table -- so the
    /// two cannot name different callees. Null when the callee is not statically known (a Format 1 CALL, an unresolved name,
    /// a separately compiled prototype). The literal-1 read is diagnostic-free
    /// (<see cref="LiteralOperandBinder.PeekNonNumericLiteralOperand"/>): a malformed literal is reported by <see cref="Resolve"/> when the
    /// statement binds.</summary>
    internal CalleeSignature? CalleeSignatureOf(Core.CallStatementContext call)
    {
        var callTarget = call.callTarget();
        var target = callTarget?.sendingOperand();
        if (call.callAsPhrase() is { } asPhrase)
        {
            if (asPhrase.formatWord() is null)
                return (ctx.Symbols.Identify(asPhrase.cobolWord(), NameClasses.ProgramPrototype, report: false)?.Symbol)?.Signature;
            BoundOperand? literal1 = callTarget?.litProgramName1 is { } lit ? host.Literal.PeekNonNumericLiteralOperand(lit.nonNumericLiteral())
                : target?.sendingIdentifier()?.dataReference() is { } reference && host.Literal.LiteralAliasOf(reference) is { } alias ? host.Literal.AliasOperand(alias)
                : null;
            return ProgramNameLiteral.Form(literal1, ctx.Edition.Edition.Year).Name is { } nested
                && host.NestedCallables is { } nestedCallables && nestedCallables.TryGetValue(new(nested), out var sig) ? sig : null;
        }
        // Spelling (b): a bare word that is no constant-name and names no data item.
        return ProgramPrototypeNamesExist && target?.sendingIdentifier()?.dataReference() is { } dref && BarePrototypeWord(dref) is { } word
            && host.Literal.LiteralAliasOf(dref) is null && ctx.Refs.NamedItem(dref) is null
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
}
