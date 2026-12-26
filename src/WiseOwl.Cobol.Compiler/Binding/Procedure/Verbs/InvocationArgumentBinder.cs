// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Expressions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

using CobolPassMode = WiseOwl.Cobol.Runtime.CobolPassMode;

/// <summary>One argument of an invocation, bound against the formal parameter at its position. The rule it conforms by is the passing mode's
/// (ISO §2023:14.9.23.4 GR6), so the mode is settled first, then what the operand is: it can be written in a parse node that is not its
/// meaning. One instance binds one argument.</summary>
internal sealed class InvocationArgumentBinder(BinderContext ctx, StatementBindContext host, InvocationArg arg, OoFormal oof, string methodName,
    string verb, ObjectRefDescriptor invokedWith)
{
    private readonly DataItem _formal = oof.Item;
    private readonly bool _explicitReference = arg.ByReferenceWritten;
    private bool _byValue = oof.ByValue;

    /// <summary>The BY CONTENT phrase is written, or the argument crosses by value (§2023:14.9.23.4 GR6 b)).</summary>
    private bool _explicitContent;

    /// <summary>No phrase is written and the operand has no storage, so BY CONTENT is assumed (§2023:14.9.23.4 GR6 a)2).</summary>
    private bool _impliedContent;

    // What the operand was found to be. A step that recovers one reading from the parse node withdraws the others.
    private Core.DataReferenceContext? _dref;
    private Core.DataReferenceContext? _soleRef;
    private Core.NonNumericLiteralContext? _nonNumCtx;
    private Core.BooleanExpressionContext? _boolCtx;
    private Core.ArithmeticExpressionContext? _arithCtx;
    private bool _soleFunction;
    private Antlr4.Runtime.ParserRuleContext? _soleObject;
    private BoundNumericLiteral? _writtenLit;

    /// <summary>The value of a counter register, which no program storage holds.</summary>
    private BoundComputedOperand? _registerValue;

    /// <summary>The literal a constant-name or a symbolic-character stands for, and the word that is written.</summary>
    private BoundOperand? _literal2;
    private string? _constantName;

    /// <summary>The temporary item an inline invocation, an object-view or a function-identifier references.</summary>
    private Place? _inlinePlace;

    /// <summary>The value of a function the binder folded to an alphanumeric literal.</summary>
    private string? _foldedAlnum;

    /// <summary>The function whose value an item of this formal's description holds.</summary>
    private BoundOperand? _sentFunction;

    /// <summary>Bind ONE INVOKE argument against its positional formal — the conformance RULE is selected
    /// by the EFFECTIVE passing mode (§2023:14.9.23.4 GR6): BY REFERENCE takes §2023:14.8.2.3.2 strict identity (with
    /// the §2023:14.8.2.2 rule-1 group-prefix allowance); BY CONTENT — explicit, the §2023:14.9.23.3 SR 10 object-data
    /// auto-CONTENT, and every literal — takes §2023:14.8.2.3.3: COMPUTE rules for a numeric formal (any numeric
    /// argument), SET rules for an object-reference formal (widening), MOVE rules otherwise. A
    /// reference-modified argument conforms by the description of the unique data item it is (docs/conformance D-RM1). Null on a diagnostic.</summary>
    internal BoundInvokeArg? Bind()
    {
        using var atArgument = ctx.Edition.At(arg.Written);
        if (arg.Omitted) return BindOmitted();
        if (!PassingModeAdmitted()) return null;
        if (arg.Address is { } addrCtx) return BindAddress(addrCtx);
        if (arg.Self) return BindSelf();
        ReduceOperand();
        if (!RecoverNamedValue() || !RecoverObjectIdentifier() || !RecoverFunction()) return null;
        if (_dref is not null || _inlinePlace is not null) return BindIdentifier();
        if (_boolCtx is { } bx && (_explicitContent || _impliedContent)) return BindBooleanExpression(bx);
        if (_registerValue is not null || (_arithCtx is not null && (_explicitContent || _impliedContent))) return BindArithmeticExpression();
        return BindLiteral();
    }

    /// <summary>A literal-2, boolean or arithmetic-expression argument as the shared §2023:14.8.2.3.3 verdict reads one — a BY
    /// CONTENT value with no storage (<see cref="ParameterConformance.ContentConformanceReason"/>). A boolean value rides <see cref="BoundCallArg.ContentBool"/> beside a null <paramref name="value"/>.</summary>
    private static BoundCallArg LiteralArg(BoundOperand? value) => new(WiseOwl.Cobol.Runtime.CobolPassMode.Content, null, value);

    /// <summary>An omitted argument's slot — spelled OMITTED or trailing-omitted; no source, no
    /// write-back (§2023:14.9.23.4 GR9: the omitted-argument condition is true in the invoked method).</summary>
    internal static BoundInvokeArg OmittedArg(DataItem _formal) =>
        new(_formal, null, null, null, WriteBack: false) { Omitted = true, MatchesExactly = true };   // §2023:9.3.6 rules 3 b), 4 b), 5 b)

    private void Err(string msg) => ctx.Edition.Error(DiagnosticCatalog.InvokeArgumentNotConforming, $"{verb} \"{methodName}\": {msg}");

    private string ContentRefusal(string argument, string why) => $"BY CONTENT argument '{argument}' does not conform to formal '{_formal.DisplayName}': {why} "
        + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.7.1 via §2002:14.8.22.2 SR5c", "§2023:14.8.2 via §2023:14.9.23.3 SR5c", y2014: "§2014:14.8.1 via §2014:14.9.22.2 SR5c")})";

    // ⛔ AN ARGUMENT THAT DOES NOT MATCH IS NEVER BOUND TO THE METHOD (kb/Work PB7491, PB7520): the statement compiles, the method is
    // never located (§2023:14.9.23.4 GR7b, §2023:9.3.6 6)), and the INVOKE raises EC-OO-METHOD when it runs, with the checking on or off.
    private BoundInvokeArg Located(BoundInvokeArg bound, InvocationArgumentVerdicts.ArgumentVerdict verdict, string shown)
    {
        bound = bound with { OfOtherKind = verdict.OfOtherKind, MatchingLength = verdict.MatchingLength, ByName = verdict.ByName };
        bound = bound with { ConvertedForOtherKind = host.ArgumentVerdicts.OtherKindOf(bound, oof) };
        if (verdict.NoMatch is not { } noMatch) return bound with { MatchesExactly = bound.WriteBack || verdict.Exact, Truncated = verdict.Truncated };
        ctx.Edition.Warning(DiagnosticCatalog.InvokeArgumentNeverMatches,
            $"{verb} \"{methodName}\": USING argument '{shown}' "
            + (host.Params.ChecksConformance
                ? $"conforms to formal parameter '{_formal.DisplayName}' but does not match it"
                : $"does not match formal parameter '{_formal.DisplayName}' (its conformance is not checked: "
                  + "--conformance-checking off, ISO §2023:4.2.2)")
            + $", {MethodSearchBinder.NothingLocated(host.MethodSearch.ResolvedByObject)} "
            + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.22.3 GR7b", "§2023:14.9.23.4 GR7b; §2023:9.3.6 6)", y2014: "§2014:14.9.22.3 GR7b; §2014:9.3.6 6)")}): {noMatch}"
            + (!bound.WriteBack ? ""
                : _formal.IsPlainGroup ? $" — '{_formal.DisplayName}' is a group: describe it as the elementary item the argument is or with the ANY LENGTH "
                    + "clause, or pass the argument BY CONTENT"
                : " — describe the argument and the formal parameter alike, or pass the argument BY CONTENT"));
        return bound with { NoMatch = noMatch };
    }

    private BoundInvokeArg? BindOmitted()
    {
        // §2023:14.9.23.2's `[BY REFERENCE] { identifier-3 | OMITTED }` and §2023:8.4.3.4.2's argument brace.
        // §2023:14.9.23.3 SR18: "If an OMITTED phrase is specified, an OPTIONAL phrase shall be specified for
        // the corresponding formal parameter in the procedure division header." Past that there is nothing to
        // conform — §2023:9.3.6 match rule 3 b): "No further checking is performed on this parameter".
        if (!oof.Optional)
        {
            ctx.Edition.Error(DiagnosticCatalog.InvokeOmittedNeedsOptional,
                $"{verb} \"{methodName}\": the OMITTED argument corresponds to formal parameter "
                + $"'{_formal.DisplayName}', which the method's procedure division header does not describe with "
                + "the OPTIONAL phrase (ISO §2023:14.9.23.3 SR18)");
            return null;
        }
        return OmittedArg(_formal);
    }

    /// <summary>The passing mode the phrases of the argument and of its formal parameter give, or false having reported that they disagree.</summary>
    private bool PassingModeAdmitted()
    {
        // ⛔ THE PASSING MODE OF THE ARGUMENT IS THE FORMAL'S WHEN THE FORMAL IS BY VALUE.
        // §2023:14.9.23.3 SR5a: "If a BY CONTENT or BY REFERENCE phrase is specified for an argument, a BY REFERENCE phrase
        // shall be specified or implied for the corresponding formal parameter"; b): "If a BY VALUE phrase is specified for
        // an argument, a BY VALUE phrase shall be specified or implied for the corresponding formal parameter"; and
        // §2023:14.9.23.4 GR6b: "When the BY VALUE phrase is specified or implied for the corresponding formal parameter, BY
        // VALUE is assumed" for a keyword-less argument. A BY VALUE argument is a detached sending value — §2023:14.8.2.3.3's
        // regime ("passed by content or by value": COMPUTE / SET / MOVE rules) — so below it takes the BY CONTENT arms
        // with its own two screens: SR16 (a literal) and SR15 (an identifier's class).
        if (arg.ByValueWritten || _byValue)
        {
            // SR16: "If literal-2 or its corresponding formal parameter is specified with the BY VALUE phrase,
            // literal-2 shall be a numeric literal" — CALL's SR23 word for word, so it is asked of THE ONE
            // predicate: a numeric literal, ZERO without ALL (§2023:8.3.3.6.3 SR1a), or NULL,
            // which is identifier-5 rather than literal-2 (§2023:8.4.3.1.3 SR7) and whose class §2023:14.9.23.3 SR15 admits.
            if (arg.Literal is { } byValueLit && !CallOperandScreens.ByValueLiteralAdmitted(byValueLit))
            {
                host.InvokeOperand.ReportByValueLiteral($"{verb} \"{methodName}\"", ConcatFolder.Spelling(byValueLit));
                return false;
            }
            if (arg.ByValueWritten && !_byValue)
            {
                Err($"BY VALUE argument for formal '{_formal.DisplayName}': the corresponding formal parameter is "
                    + $"BY REFERENCE (ISO {host.InvokeOperand.InvokeSyntaxRule("SR5b")})");
                return false;
            }
            if (_byValue && (arg.ByReferenceWritten || arg.ByContentWritten))
            {
                Err($"{(arg.ByReferenceWritten ? "BY REFERENCE" : "BY CONTENT")} argument for formal '{_formal.DisplayName}': "
                    + $"the corresponding formal parameter is BY VALUE (ISO {host.InvokeOperand.InvokeSyntaxRule("SR5a")})");
                return false;
            }
            _byValue = true;
        }
        return true;
    }

    private BoundInvokeArg? BindAddress(Core.AddressIdentifierContext addrCtx)
    {
        // ⛔ AN ADDRESS-IDENTIFIER ARGUMENT (the INVOKE twin of the CALL arm). §2023:14.9.23.3 SR9:
        // "Identifier-3 shall be an address-identifier or shall reference a data item defined in the file,
        // working-storage, local-storage, or linkage section"; SR19: "If identifier-3 references an
        // address-identifier, identifier-3 is a sending operand" — so whatever phrase was written it crosses as a
        // detached pointer VALUE and never writes back (§2023:8.4.3.11.3 SR5 / §2023:8.4.3.13.3 SR4 withhold the receiving
        // role). SR5 c) applies "14.8.2, Parameters", whose class-pointer law is the ONE verdict the CALL argument
        // reads (PtrBinder.AddressConformanceReason).
        if (host.AddressId.BindAddressIdentifier(addrCtx, verb + " USING") is not { } ao) return null;
        // The conformance regime is the passing mode's (§2023:14.8.2.3.2 BY REFERENCE, §2023:14.8.2.3.3 BY CONTENT / BY VALUE): the
        // formal's BY VALUE or a written BY CONTENT is a sending value; a written or implied BY REFERENCE is §2023:14.8.2.3.2's.
        var addressMode = _byValue ? CobolPassMode.Value : arg.ByContentWritten ? CobolPassMode.Content : CobolPassMode.Reference;
        if (host.Params.ChecksConformance && host.Ptr.AddressConformanceReason(_formal, ao, addressMode) is { } awhy)
        {
            Err($"USING argument '{ao.Written}' does not conform to "
                + $"formal parameter '{_formal.DisplayName}': {awhy}");
            return null;
        }
        return new BoundInvokeArg(_formal, null, null, null, WriteBack: false, ByContent: true)
        {
            Address = ao,
            ByName = host.ArgumentVerdicts.OfAnotherSignature(new BoundCallArg(addressMode, null, null) { Address = ao }, _byValue),
            MatchesExactly = addressMode is CobolPassMode.Reference || host.ArgumentVerdicts.SameDescription(oof,
                new BoundCallArg(addressMode, null, null) { Address = ao }),
        };
    }

    private BoundInvokeArg? BindSelf()
    {
        // ⛔ SELF IS AN IDENTIFIER-5. §2023:8.4.3.8 makes it an identifier format whose only role bar is
        // that it is not a receiving operand, so `USING [BY CONTENT] SELF` passes the containing method's object BY
        // CONTENT (it is in no DATA DIVISION section — GR6 a) 2.). An object-reference formal takes it "as if a SET
        // statement were performed" (§2023:14.8.2.3.3), i.e. by the SAME SELF-sender rules SET Format 5 applies
        // (SelfSenderRefusals).
        if (host.PredefinedObject.RefuseUnreservedPredefinedObject(arg.Arith?.Start, isSuper: false)) return null;
        if (host.OoCurrentClass is not { } selfClass)
        {
            using var atWord = ctx.Edition.At(arg.Arith?.Start);   // SR1 is about the SELF word
            Err("SELF is defined only within a method definition (ISO §2023:8.4.3.8.3 SR1)");
            return null;
        }
        if (_formal.Pic is not { Category: PicCategory.ObjectReference })
        {
            Err($"SELF is an object reference and formal '{_formal.DisplayName}' is not one — an object-reference "
                + $"argument conforms by the SET rules ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3", y2014: "§2014:14.8.1.2.2")})");
            return null;
        }
        bool selfConforms = true;
        // An ACTIVE-CLASS formal takes SELF only by §2023:14.8.2.3.3 alternative 1) — invoked through ACTIVE-CLASS
        // (SELF, SUPER or an ACTIVE-CLASS reference); alternative 2)'s receiver is described ONLY, and §2023:14.9.39.3
        // SR12 c)1. admits no SELF sender into one.
        if (_formal.Pic.ObjectRef is { Kind: ObjectRefKind.ActiveClass }
            && !OoConformance.InvokedThroughActiveClass(invokedWith))
        {
            Err($"SELF for ACTIVE-CLASS formal '{_formal.DisplayName}': the method is invoked with "
                + $"{invokedWith.Spelled}, not with SELF, SUPER or an ACTIVE-CLASS reference, and the other "
                + $"alternative's receiver is described ONLY, which admits no SELF sender ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3", y2014: "§2014:14.8.1.2.2")}; "
                + $"{OoConformance.SetRules(ctx.Edition.Edition)} SR12c.1)");
            selfConforms = false;
        }
        foreach (string why in host.PredefinedObject.SelfSenderRefusals(_formal.Pic.ObjectRef ?? ObjectRefDescriptor.Universal, selfClass))
        {
            Err($"SELF for formal '{_formal.DisplayName}': {why} (the SET rules, {ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3", y2014: "§2014:14.8.1.2.2")})");
            selfConforms = false;
        }
        return selfConforms
            ? new BoundInvokeArg(_formal, null, null, null, WriteBack: false, ByContent: true)
                {
                    SelfObject = true, MatchesExactly = _formal.Pic.ObjectRef is { Kind: ObjectRefKind.ActiveClass, Factory: false },
                    ByName = host.MethodSearch.ResolvedByObject && ActivationDescriptions.OfObjectReference(selfClass.ActiveClass(host.OoInFactory), host.OoClasses) is var self
                        ? new(self, self, null, null, _byValue ? CobolPassMode.Value : CobolPassMode.Content) : null,
                }
            : null;
    }

    /// <summary>What the parse node of the operand says it is, a sole identifier or literal recovered from the expression it parses as.</summary>
    private void ReduceOperand()
    {
        // ⛔ A BARE ARGUMENT OF THE INLINE FORM IS BY CONTENT, AND THAT IS THE GENERAL FORMAT SPEAKING.
        // §2023:8.4.3.4.2 prints NO passing phrase at all, and §2023:8.4.3.4.4 GR1 makes the arguments those of
        // `INVOKE … USING arguments`, so §2023:14.9.23.4 GR6 decides — the same default an INVOKE's bare
        // argument takes. `Expression` marks the shapes that have no storage to write back to
        // (§2023:14.9.23.3 SR9 confines BY REFERENCE to an identifier).
        _explicitContent = arg.ByContentWritten || _byValue;   // a BY VALUE argument is a detached value (GR6 b))
        // An operand that survives the reductions below as an EXPRESSION has no storage, so §2023:14.9.23.3 SR9
        // cannot be met and GR6 a)2 assumes BY CONTENT. Both readers set `arg.Expression` alike: a keyword-less INVOKE
        // argument and an inline argument that is neither an identifier, a literal, an address-identifier, SELF nor
        // OMITTED (InvocationArg; a phrase-written INVOKE argument says its own mode, so it is false there).
        _impliedContent = arg.Expression && !arg.ByValueWritten;

        // ── ONE OPERAND, FOUR CHANNELS — resolved ONCE, here (ISO §2023:14.9.23.2 BY CONTENT: `arithmetic-
        // expression-1 | boolean-expression-1 | identifier-5 | literal-2`) ──────────────────────────────────
        // ⛔ THE PARSE NODE AN OPERAND LANDS IN IS NOT ITS MEANING.
        // `arithmeticExpression` SUBSUMES `dataReference` and every numeric literal, so a sole one is recovered from
        // it. A grouping parenthesis is not crossed: `(3)` stays arithmetic-expression-1.
        // §2023:14.9.23.4 GR4 is §2023:14.9.4.4 GR8's sentence, and both are asked of the ONE reduction.
        (_, _nonNumCtx, var soleNum, _soleRef, _boolCtx, _arithCtx) = arg.Reduced;
        _writtenLit = arg.Literal?.numericLiteral() is { } numericLit ? host.Literal.NumericLiteralOperand(numericLit.GetText()) : null;
        // A SOLE numeric literal is a literal wherever it parsed. The grammar's own `literal` alternative wins
        // it when the boolean/arithmetic arms are not taken, and the two paths must agree: the literal arm
        // admits an unsigned integer into an ALPHANUMERIC formal by the MOVE rules, which the expression arm
        // (§2023:14.8.2.3.3 rule 2a, category-numeric formals only) correctly does not.
        if (_writtenLit is null && soleNum is not null)
        {
            _writtenLit = host.Literal.NumericLiteralOperand(soleNum);
            _arithCtx = null;
        }

        // ⛔ THE IDENTIFIER CASE IS RECOVERED HERE, NOT IN THE GRAMMAR. BY CONTENT's operand
        // list admits an arithmetic expression, and `arithmeticExpression` SUBSUMES `dataReference` — so a bare
        // `BY CONTENT A` now arrives as an expression, and routing it to the expression arm would silently drop
        // the §2023:14.9.23.3 SR9/SR10 object-data rules, the §2023:14.8.2.3.2 conformance check and the ref-mod handling
        // that only the identifier arm performs. The grammar cannot express "a reference, unless it is part of
        // an expression"; the binder can, through the SAME sole-reference reduction ConditionBinder and
        // IntrinsicBinder already use (feedback_one_rule_one_place — that helper is now shared, not re-copied).
        _dref = _soleRef;
        // A function-identifier written without the word FUNCTION (§2023:8.4.3.2.3 SR2) parses as a data reference and is the function: a
        // sending operand (SR1) that takes the function arm below, BY CONTENT when no phrase is written (§2023:14.9.23.4 GR6a.2). Under a
        // written BY REFERENCE it stays identifier-3, which the receiving chokepoint refuses.
        (_soleFunction, _soleObject) = _arithCtx is null ? (false, null) : SoleOperand.FormOf(_arithCtx) switch
        {
            SoleOperandForm.Function => (true, null),
            SoleOperandForm.OoIdentifier o => (false, o.Identifier),
            SoleOperandForm.PredefinedObject o => (false, (Antlr4.Runtime.ParserRuleContext?)o.Identifier),
            SoleOperandForm.DataReference or SoleOperandForm.NumericLiteral or SoleOperandForm.Compound => (false, null),
        };
        if (_dref is not null && !_explicitReference && host.Intrinsic.IsKeywordOmittedFunction(_dref))
            (_dref, _soleFunction, _impliedContent) = (null, true, !arg.ByValueWritten);
    }

    /// <summary>A word that names a value: a constant-name, a symbolic-character, a counter register. False having reported.</summary>
    private bool RecoverNamedValue()
    {
        // ⛔ A CONSTANT-NAME IS LITERAL-2, NEVER AN IDENTIFIER. ISO §2023:13.10.3 SR2: "constant-name-1
        // may be used anywhere that a format specifies a literal of the class and category of constant-name-1", and
        // §2023:14.9.23.2's BY CONTENT branch specifies literal-2 — so a bare or BY CONTENT constant-name is literal-2,
        // passed BY CONTENT (GR6 a) 2.: a literal never meets SR9). It is not read as an identifier: bare, the
        // receiving chokepoint would refuse it as a receiving operand; under BY CONTENT the sending resolver, which knows
        // no constant-names, would answer "not defined". Only an EXPLICIT BY REFERENCE keeps it identifier-3 — the one
        // branch whose operand is identifier-3 or OMITTED — and the receiving chokepoint's §2023:13.10.4 GR1 refusal is
        // then the right verdict. A symbolic-character is literal-2 the same way — a figurative constant (§2023:12.3.7.4
        // GR11 a)), which "may be used whenever 'literal' appears in a format" (§2023:8.3.3.6.3 SR1) — and both are asked of
        // the ONE alias resolution (the symbolic-character does not fall to the sending resolver, which would answer "not defined").
        // A COUNTER REGISTER is identifier-5: §2023:8.4.3.15.3 SR1 lets PAGE-COUNTER and LINE-COUNTER stand "in any context where an integer
        // data item may appear", no section defines one, so SR9 is not met and GR6 a)2 assumes BY CONTENT, and no program storage holds
        // it, so its VALUE crosses (the expression arm below). An explicit BY REFERENCE is SR9's to refuse.
        if (_dref is not null && !_explicitReference && host.Operand.SendingRegisterOperand(_dref) is { } register)
        {
            if (register is not BoundComputedOperand counter) return false;   // reported there
            _registerValue = counter;
            _dref = null;
            _arithCtx = null;
        }
        if (_dref is not null && !_explicitReference && host.Literal.LiteralAliasOf(_dref) is { } alias)
        {
            // §2023:14.9.23.3 SR16 — "If literal-2 or its corresponding formal parameter is specified with the BY VALUE
            // phrase, literal-2 shall be a numeric literal" — asked of the literal the alias stands for, as the
            // written literal is asked above (only a numeric constant-name satisfies it).
            if (_byValue && !alias.IsNumeric)
            {
                host.InvokeOperand.ReportByValueLiteral($"{verb} \"{methodName}\"", $"{alias.Word} (the {alias.Described})");
                return false;
            }
            _literal2 = host.Literal.AliasOperand(alias);
            _constantName = _dref.GetText();
            _dref = null;
            _arithCtx = null;
        }
        return true;
    }

    /// <summary>An inline invocation or an object-view, as the temporary item it references. False having reported.</summary>
    private bool RecoverObjectIdentifier()
    {
        // ⛔ AN INLINE METHOD INVOCATION IS AN IDENTIFIER, NOT AN EXPRESSION — the SAME lesson as the
        // sole-dataReference recovery on the line above, one identifier format later.
        // §2023:8.4.3.4.1: "Inline method invocation references a temporary data item returned from invocation of
        // a method", and §2023:8.4.3.1.2 Format 4 makes it an identifier-2 of §2023:14.9.23.2's argument list, never
        // arithmetic-expression-1. Left to parse alone it reaches the expression arm below, whose rule is
        // §2023:14.8.2.3.3 rule 2a ("the same as for a COMPUTE statement") — category-numeric formals only — so
        // `O :: "ECHO" (O :: "GETNAME")` into a PIC X formal was REFUSED as legal source. Recovered here it
        // takes rule 2d's MOVE lane like any other identifier.
        // ⚠ IT IS STILL BY CONTENT, and that is GR6 a)2 rather than a convenience: §2023:8.4.3.4.4 GR1c makes
        // the referenced item "a temporary item that exists for the purpose of effecting the inline
        // invocation in this way and for no other purpose", which is NOT "a data item defined in the file,
        // working-storage, local-storage, or linkage section" — so §2023:14.9.23.3 SR9 is not met and GR6 a)2
        // assumes BY CONTENT.
        // An object-view (Format 5) is the same shape — an identifier referencing a temporary item (§2023:8.4.3.5.4 GR1) —
        // and crosses the same way; SUPER is refused there by §2023:8.4.3.8.3 SR3 (SELF was taken above).
        if (_dref is null && _soleObject is { } soleInline)
        {
            if (host.OoIdentifier.OoBindOoIdentifier(soleInline) is not BoundNumRef inlineRef) return false;   // reported there
            _inlinePlace = inlineRef.Place;
        }
        return true;
    }

    /// <summary>A function-identifier passed to a formal that is not numeric, as the item or the literal that holds its value. False having reported.</summary>
    private bool RecoverFunction()
    {
        // ⛔ A FUNCTION-IDENTIFIER IS AN IDENTIFIER TOO — the third shape of the same recovery.
        // §2023:8.4.3.1.2 Format 1 makes `FUNCTION f(…)` an identifier, and §2023:15.2 lets a function "be used anywhere a
        // sending data item of that class and category may be specified", so a sole function-identifier argument
        // is §2023:14.9.23.2's identifier-5, not arithmetic-expression-1. Left to parse alone it took the expression
        // arm below, whose rule is §2023:14.8.2.3.3 rule 2 a) — so `BY CONTENT FUNCTION TRIM(X)` into a PIC X formal
        // was REFUSED (COBOL0828, "requires a category-numeric formal") as legal source.
        // The lane is chosen the way §2023:14.8.2.3.3 rule 2 chooses it, by the FORMAL: a numeric formal is rule 2 a)'s
        // COMPUTE lane, which the expression arm already IS for a sole function (a COMPUTE with the function as
        // its only operand), so only a non-numeric formal is re-routed — to rule 2 d)'s MOVE lane, over the §2023:15.4
        // "temporary elementary data item" the ONE sending-value materializer provides (SendingValueTemp, the same
        // intermediate MOVE and EVALUATE use), whose store runs as a statement pre-op ahead of the activation.
        // BY CONTENT, like the inline temporary above: the §2023:15.4 item is not "a data item defined in the file,
        // working-storage, local-storage, or linkage section", so §2023:14.9.23.3 SR9 is not met and GR6 a)2 assumes it.
        if (_dref is null && _inlinePlace is null && _formal.Pic?.Category is not PicCategory.Numeric
            && _soleFunction && _arithCtx is { } soleFn && host.SendingId.Temporary(soleFn) is { } fnOperand)
        {
            if (fnOperand is BoundOperandError) return false;                                        // reported there
            // A function the binder FOLDED to its value (FUNCTION LENGTH of a fixed-length item, …) has no
            // temporary to materialize — its value is a compile-time constant, so it crosses through the literal
            // arms below, whose conformance screen is rule 2 d)'s MOVE question, never the expression arm.
            if (fnOperand is BoundNumericLiteral foldedNum) { _writtenLit = foldedNum; _arithCtx = null; }
            else if (fnOperand is BoundStringLiteral { Category: PicCategory.Alphanumeric } foldedText)
            { _foldedAlnum = foldedText.Value; _arithCtx = null; }
            // ⛔ A NUMERIC-typed function takes the SAME lane. It does not stay on the expression arm,
            // which would refuse `BY CONTENT FUNCTION INTEGER(N)` into a PIC X formal as legal source. It is moved into an item of the
            // formal's description (SendingValueTemp.MaterializeFor), and rule 2 d)'s MOVE question is asked of the function by the ONE chain
            // (ParameterConformance.ContentConformanceReason → the relation's Table 16): an INTEGER function (§2023:15.2 GR5) conforms to an
            // alphanumeric formal and a NUMERIC one (item 4, the Noninteger row) does not — the answer
            // `MOVE FUNCTION f TO x` gets for the same pair.
            // A USER function's result IS a temporary data item (§2023:8.4.3.2.4 GR1) -- an object reference, a pointer, an
            // alphanumeric item -- so it crosses as that place, like the inline invocation above (not the
            // expression arm, where an object-reference formal would draw COBOL0828).
            else if (fnOperand is BoundFieldOperand { Place: { } resultTemp }) _inlinePlace = resultTemp;
            else if (fnOperand is not BoundComputedOperand { Expr: BoundIntrinsicCall }) { }
            // ⛔ …EXCEPT A NUMERIC FUNCTION INTO A PLAIN-GROUP FORMAL: GR4's group move stores the digits of the
            // value (docs/CONFORMANCE.md D-B4), which the §2023:15.4 temporary's own text image ("-15", "-1.500") is not. The call stays on
            // the expression arm, whose value the emitter sends through the one group-move sender (StorageImage.GroupMoveSender).
            else if (fnOperand is BoundComputedOperand { IsNumericFunctionValue: true } && _formal.IsPlainGroup) { }
            // ⛔ A NUMERIC FUNCTION'S VALUE IS MOVED INTO AN ITEM OF THE FORMAL'S DESCRIPTION (§2023:14.2.3 GR9), never into one the compiler chose: its value has no
            // description, and any chosen item would cut the digits a longer one has. Rule 2 d)'s question is asked of the function, not of that item. ⛔ An ANY LENGTH formal
            // describes no such item: its record is "a data item of the same category, usage, and length as the argument", so the call stays on the expression arm and the
            // emitter sends its value at its own length (ParameterRecord.OwnLength).
            else if (OperandClass.OperandCategory(fnOperand) is PicCategory.Numeric)
            {
                if (host.ArgumentVerdicts.ContentArgumentVerdict(oof, LiteralArg(fnOperand)).Refusal is { } unfit) { Err(ContentRefusal(WrittenSource.Of(soleFn), unfit)); return false; }
                if (!_formal.IsAnyLength)
                {
                    _inlinePlace = host.SendingValue.MaterializeFor(fnOperand, _formal, "invokearg");
                    _sentFunction = fnOperand;
                }
            }
            else if (host.SendingValue.Materialize(fnOperand, "invokearg") is { } fnTemp) _inlinePlace = fnTemp;
            else
            {
                Err($"BY CONTENT function-identifier argument '{WrittenSource.Of(soleFn)}' for formal "
                    + $"'{_formal.DisplayName}': its returned value has no intermediate item to cross by");
                return false;
            }
        }
        return true;
    }

    private BoundInvokeArg? BindIdentifier()
    {
        string argText = WrittenSource.Of(_dref ?? (Antlr4.Runtime.ParserRuleContext)_arithCtx!);   // as written — `FUNCTION NUMVAL("3.7")`, never run together
        // ⛔ THE MODE IS DECIDED BEFORE THE OPERAND IS RESOLVED, BECAUSE THE MODE DECIDES ITS ROLE.
        // An explicit BY REFERENCE argument is identifier-3, "a receiving operand" (§2023:14.9.23.3 SR20); an
        // explicit BY CONTENT one is identifier-5, "a sending operand" (SR21). A KEYWORD-LESS identifier is either,
        // and §2023:14.9.23.4 GR6a chooses: BY REFERENCE "if the argument meets the requirements of Syntax rules 9
        // and 10", BY CONTENT otherwise. That test is the ONE storage-section question CALL's GR9 a) asks too
        // (ParameterConformance.MeetsByReferenceRules): a data item of the file, working-storage, local-storage
        // or linkage section that is not factory/instance object data. It is answered BEFORE a receiving
        // resolution and for every data reference, so an OBJECT PROPERTY — §2023:8.4.3.9.4's conceptual temporary, in no
        // section — does not cross BY REFERENCE (the method's write would reach the property through its SET accessor),
        // and neither does a report's PAGE-COUNTER. An inline invocation's or a function's
        // temporary (above) fails SR9 the same way and is BY CONTENT already.
        bool bareMeetsSr9 = _dref is not null && _inlinePlace is null && !_explicitReference && !_explicitContent
            && host.Params.MeetsByReferenceRules(_dref);
        bool byReference = _explicitReference || bareMeetsSr9;
        if ((_inlinePlace ?? (_dref is null ? null
                : byReference ? host.Receiving.ResolveReceiving(_dref)
                : host.Operand.ResolveSending(_dref).PlaceOrReported(ctx.Edition))) is not { } place)
        {
            // A data reference's null is already reported, by the resolver or the receiving chokepoint;
            // only an argument that is neither a reference nor an inline invocation reaches Err.
            if (_dref is null)
                Err($"USING argument '{argText}' is not resolvable to storage (or uses a reference "
                    + "form not yet carried across INVOKE)");
            return null;
        }
        // §2023:14.9.23.3 SR 10: object data (factory/instance WS) cannot cross BY REFERENCE — explicit
        // BY REFERENCE violates the rule; a BARE object-data identifier is assumed BY CONTENT (GR6a2, above).
        if (_explicitReference && ctx.Data.Oo.IsObjectData(place.Item))
        {
            host.InvokeOperand.ReportObjectDataByReference($"{verb} \"{methodName}\"", argText, "pass it BY CONTENT");
            return null;
        }
        // SR9 over the resolved identifier-3 and SR12's byte-alignment proof — the screens CALL's SR3/SR6 run,
        // from the ONE ParameterConformance the CALL and function activations ask.
        if (byReference)
        {
            if (!host.Params.ScreenSection(place, _dref!, DiagnosticCatalog.InvokeOperandSection,
                    $"{verb} \"{methodName}\" USING argument", StorageSectionRule.InvokeUsing(ctx.Edition.Edition), addressAdmitted: true))
                return null;
            if (BitLayout.IsBitItem(place.Item))
                host.Params.ScreenBitAlignment(place, DiagnosticCatalog.InvokeBitAlignment,
                    $"{verb} \"{methodName}\" USING argument", BitAlignmentStatement.Invoke);
        }

        // §2023:14.9.23.3 SR13 over identifier-3 / identifier-5, before any conformance question.
        if (!host.InvokeOperand.ActiveClassSubordinateAdmitted(place, $"{verb} \"{methodName}\" USING argument")) return null;
        // §2023:14.9.23.3 SR15 — a BY VALUE identifier-5's class, before any conformance question.
        if (_byValue && !host.InvokeOperand.ByValueClassAdmitted(new BoundFieldOperand(place), argText, $"{verb} \"{methodName}\""))
            return null;
        // ⛔ BY REFERENCE: THE UNIVERSAL SWITCH'S TWO RELATIONS, ASKED AT COMPILE TIME (OO_DESIGN D6
        // item 6). A reference-modified operand is the unique data item §2023:8.4.3.3.4 GR5 / GR6
        // create, so it is described as itself (ActivationDescriptions.OfPlace), never as the
        // item it windows, and there is no second comparator for it here.
        if (byReference)
        {
            // ⛔ THE SUBOPTION SUPPRESSES THE REFUSAL, NEVER THE MATCH (kb/Work PB7520): §2023:4.2.2's suboption selects
            // "checking for violations of the set of conformance rules specified in 14.8.2" at compile time, while the
            // match locates the method at run time (§2023:14.9.23.4 GR7b, §2023:9.3.6), as the universal lane's does.
            var verdict = InvocationArgumentVerdicts.ByReferenceArgumentVerdict(place, oof, host.OoClasses, invokedWith,
                OoConformance.SetRules(ctx.Edition.Edition), ctx.Edition.Edition,
                ConformanceChapter.Of(ctx.Edition.Edition));
            if (host.Params.ChecksConformance && verdict.Refusal is { } why)
            {
                Err($"USING argument '{argText}' does not conform to formal parameter "
                    + $"'{_formal.DisplayName}' BY REFERENCE: {why}"
                    + (place is RefModPlace && !_formal.IsGroup ? " — pass it BY CONTENT" : ""));
                return null;
            }
            return Located(new BoundInvokeArg(_formal, place, null, null, WriteBack: true),
                host.ArgumentVerdicts.WithMatchOfOtherKind(verdict, place, oof) with { ByName = host.MethodSearch.PassedByReference(place) }, argText);
        }

        // Effective BY CONTENT (§2023:14.8.2.3.3 / §2023:14.8.2.2 SR2): the ONE activation entry CALL and a function ask too,
        // over the run-time relation — a reference-modified operand included, described as the unique
        // data item §2023:8.4.3.3.4 GR5 creates.
        var contentVerdict = host.ArgumentVerdicts.ContentArgumentVerdict(oof,
            new BoundCallArg(WiseOwl.Cobol.Runtime.CobolPassMode.Content, place, null), invokedWith);
        if (contentVerdict.Refusal is { } cerr)
        {
            Err(ContentRefusal(argText, cerr));
            return null;
        }
        // §2023:14.8.2.3.3 rule 2a is "the same as for a COMPUTE statement", and a COMPUTE takes any numeric sender
        // in either direction: the INVOKE marshalling carries the fixed-point⇄float and float⇄float CONTENT
        // conversions (OoEmitter's float landing through FloatResultant).
        if (_sentFunction is not null) contentVerdict = contentVerdict with { ByName = host.ArgumentVerdicts.OfAnotherSignature(LiteralArg(_sentFunction), _byValue) };
        return Located(new BoundInvokeArg(_formal, place, null, null, WriteBack: false, ByContent: true), contentVerdict,
            argText);
    }

    private BoundInvokeArg? BindBooleanExpression(Core.BooleanExpressionContext bx)
    {
        // ── BY CONTENT arithmetic-expression-1 (ISO §2023:14.9.23.2) ─────────────────────────────
        // The general format's BY CONTENT branch admits an arithmetic expression, and this arm is what makes
        // that true end to end. It is BY CONTENT by construction: §2023:14.9.23.3 SR9 confines BY REFERENCE to an
        // identifier, and an expression has no storage to write back to.
        // ── BY CONTENT boolean-expression-1 (ISO §2023:14.9.23.2) ────────────────────────────────
        // The third operand shape the BY CONTENT branch admits, and the ONE the BY VALUE branch does not — the
        // two phrases genuinely differ in the printed general format. It is its own VALUE channel (D-B1: a
        // '0'/'1' bit string, §2023:8.8.2), never the numeric one, which is why it needs a slot of its own rather
        // than a second spelling of ContentExpr.
        // ⛔ BOTH ASK THE ONE ACTIVATION ENTRY: each is described as the sending operand it is — a
        // boolean value, a numeric COMPUTE sender with no character image — and asked §2023:14.8.2.3.3 rule 2's question
        // through ParameterConformance.ContentConformanceReason, the verdict the CALL and function lanes get for the same
        // argument. The boolean arm does not refuse a NATIONAL formal, as Table 16's boolean row says Yes.
        var bound = host.Cond.Boolean.BindBoolExpr(bx);
        var boolVerdict = host.ArgumentVerdicts.ContentArgumentVerdict(oof, LiteralArg(null) with { ContentBool = bound });
        if (boolVerdict.Refusal is { } bErr)
        {
            Err($"BY CONTENT boolean-expression argument '{WrittenSource.Of(bx)}' for formal "
                + $"'{_formal.DisplayName}': {bErr}");
            return null;
        }
        return Located(new BoundInvokeArg(_formal, null, null, null, WriteBack: false, ByContent: true)
            { ContentBool = bound }, boolVerdict, WrittenSource.Of(bx));
    }

    private BoundInvokeArg? BindArithmeticExpression()
    {
        // A SOLE reference / numeric literal / inline invocation was taken above. A parenthesized expression has no sole
        // shape: `(3)` and `(FUNCTION F(X))` are arithmetic-expression-1 (§2023:14.9.23.4 GR4, §2023:8.8.1.1).
        var written = _arithCtx ?? (Antlr4.Runtime.ParserRuleContext)_soleRef!;
        var expr = _registerValue?.Expr ?? host.Expr.BindExpr(_arithCtx!);
        // A SOLE function-identifier is a MOVE sender, not an arithmetic expression: whatever tree the
        // binder lowered it to, the description and the emitter's group arm must read it as the function value it is.
        // A counter register is a data item's value, sent the same way.
        bool functionValue = _registerValue is not null || (_arithCtx is not null && _soleFunction);
        var exprVerdict = host.ArgumentVerdicts.ContentArgumentVerdict(oof, LiteralArg(_registerValue ?? new BoundComputedOperand(expr) { FunctionValue = functionValue }));
        if (exprVerdict.Refusal is { } aErr)
        {
            Err($"BY CONTENT arithmetic-expression argument '{(arg.Bool is { } argBool ? WrittenSource.Of(argBool) : WrittenSource.Of(written))}' for formal "
                + $"'{_formal.DisplayName}': {aErr}");
            return null;
        }
        return Located(new BoundInvokeArg(_formal, null, null, null, WriteBack: false, ByContent: true)
            { ContentExpr = expr, ContentFunctionValue = functionValue }, exprVerdict, WrittenSource.Of(written));
    }

    private BoundInvokeArg? BindLiteral()
    {
        // ── literal-2 (ISO §2023:14.9.23.2) — BY CONTENT, because a literal never meets SR9 (§2023:14.9.23.4 GR6a.2) ──
        // ⛔ THE ONE LITERAL MAPPING, NOT A PRIVATE DECODE. This arm does not decode STRINGLIT, an
        // alphanumeric concatenation, BOOLLIT and a numeric literal by hand — a fourth copy of the §2023:8.3.3 mapping
        // LiteralOperandBinder.NonNumericLiteralOperand exists to be the only copy of — a copy with
        // no hexadecimal arm, no national arm and no length screen would refuse X"4142434445" and N"ABCDE" (legal literal-2)
        // as "not yet carried" while accepting "" (SR17). The shared mapping hands back
        // the literal's VALUE and CATEGORY, so each lane below asks its conformance rule of the category the literal
        // actually has. Per §2023:9.3.6 resolution rule 5 a literal that would TRUNCATE still matches where no method takes it whole
        // (LiteralTruncation), so an overflow converts per the MOVE rules rather than erroring. A constant-name arrived above already substituted (§2023:13.10.4 GR1).
        _literal2 ??= _foldedAlnum is not null ? new BoundStringLiteral(_foldedAlnum)
            : _nonNumCtx is not null ? host.Literal.NullAdmittingOperand(_nonNumCtx)   // §2023:8.4.3.10.3 SR1a: a method-invocation argument
            : _writtenLit is not null ? _writtenLit
            : null;
        // Into a numeric formal §2023:14.8.2.3.3 rule 2a's COMPUTE reads the figurative constant ZERO as the numeric value
        // zero — §2023:8.3.3.6.3 SR1a makes ZERO the one figurative a numeric literal's position admits, and §2023:8.8.1.1 names
        // it among a COMPUTE's operands — so it takes the numeric-literal lane (its verdict and its carrier split), and
        // only a character-carried formal takes the fill below.
        var writtenLiteral = _literal2;
        _literal2 = ParameterConformance.ArgumentForFormal(_literal2, _formal);
        string literalText = _constantName ?? (_nonNumCtx is null ? null : WrittenSource.Of(_nonNumCtx)) ?? _writtenLit?.Image ?? _foldedAlnum ?? "";
        switch (_literal2)
        {
            case BoundStringLiteral { IsZeroLength: true } empty:
                // §2023:14.9.23.3 SR17 — and, through §2023:8.4.3.4.3 SR3, the inline form's arguments too (this body is both).
                _ = host.InvokeOperand.ZeroLengthLiteralAdmitted(empty, $"{literalText} for formal '{_formal.DisplayName}'",
                    $"{verb} \"{methodName}\": the argument");
                return null;
            case BoundStringLiteral { Category: PicCategory.Boolean } boolLit:
                // A BOOLEAN literal (or a boolean concatenation expression, §2023:8.8.3.3 GR3) is a boolean VALUE with no
                // storage, so it rides the boolean channel — Table 16's BOOLEAN row (§2023:14.8.2.3.3 rule 2d), the same
                // receivers the boolean-expression arm takes, from the SAME rule.
                var boolLitVerdict = host.ArgumentVerdicts.ContentArgumentVerdict(oof, LiteralArg(null) with { ContentBool = new BoundBoolLiteral(boolLit.Value) }, literal: true);
                if (boolLitVerdict.Refusal is { } blErr)
                {
                    Err($"boolean literal argument {literalText} for formal '{_formal.DisplayName}': {blErr}");
                    return null;
                }
                return Located(new BoundInvokeArg(_formal, null, null, null, WriteBack: false, ByContent: true)
                    { ContentBool = new BoundBoolLiteral(boolLit.Value) }, boolLitVerdict, literalText);
            case BoundStringLiteral textLit:
                // An ALPHANUMERIC literal — plain or hexadecimal (§2023:8.3.3.2 makes X"…" a FORMAT of the alphanumeric
                // literal) — or a NATIONAL one (§2023:8.3.3.5): the §2023:14.8.2.3.3 verdict the CALL and function activations
                // get for the same literal (rule 2a's COMPUTE into a numeric formal, else rule 2d's MOVE asked of the
                // literal's own category — a national literal does not move to an alphanumeric formal, Table 16).
                var textVerdict = host.ArgumentVerdicts.ContentArgumentVerdict(oof, LiteralArg(textLit), literal: _foldedAlnum is null);
                if (textVerdict.Refusal is { } tErr)
                {
                    Err($"nonnumeric literal argument {literalText} for formal '{_formal.DisplayName}': {tErr}");
                    return null;
                }
                // The BOUND literal crosses, category and all: a national literal is usage NATIONAL, which the
                // emitter's group arm reads through the one sending codec.
                return Located(new BoundInvokeArg(_formal, null, null, textLit, WriteBack: false, ByContent: true),
                    textVerdict, literalText);
            case BoundNumericLiteral numLit:
                var numVerdict = host.ArgumentVerdicts.ContentArgumentVerdict(oof, LiteralArg(numLit), literal: !numLit.FunctionValue);
                if (numVerdict.Refusal is { } nErr)
                {
                    Err($"numeric literal argument {numLit.Text} for formal '{_formal.DisplayName}' — {nErr}");
                    return null;
                }
                // The numeric literal crosses as ITSELF into an elementary formal: rule 2a's COMPUTE for a numeric
                // formal, rule 2d's MOVE for any other — the emitter stores it through the receiving category's ONE
                // MOVE store (it does not cross as its digit TEXT, which is right only for an
                // unsigned integer into PIC X — `-5` keeps no sign there, §2023:14.9.25.4 GR6, and `12.5` edits into a
                // numeric-edited mask). A GROUP formal is §2023:14.9.25.4 GR4's group move, which the emitter sends through the one
                // sending codec as the digits of the literal (docs/CONFORMANCE.md D-B4).
                if (!ReferenceEquals(writtenLiteral, _literal2)) numVerdict = numVerdict with { ByName = host.ArgumentVerdicts.OfAnotherSignature(LiteralArg(writtenLiteral), _byValue) };
                return Located(new BoundInvokeArg(_formal, null, numLit.Text, null, WriteBack: false, ByContent: true), numVerdict,
                    numLit.Text);
            case BoundPredefinedNull:
                // ⛔ NULL IS AN IDENTIFIER, identifier-5: §2023:8.4.3.1.3 SR7 lists the
                // predefined-object references among the identifier formats, §2023:8.4.3.7.3 SR2 describes the NULL object
                // reference as "class object and category object reference", and §2023:8.4.3.10.3 SR1a admits the NULL
                // address of class pointer "as an argument in … a method invocation" — so `USING [BY CONTENT] NULL`
                // passes the formal's null BY CONTENT (it is in no DATA DIVISION section, so GR6 a) 2. assumes
                // CONTENT). Its conformance is the ONE §2023:14.8.2.3.3 verdict the CALL and function lanes ask: a formal of
                // class pointer or object reference takes it by the SET rules, and every other formal refuses it.
                var nullVerdict = host.ArgumentVerdicts.ContentArgumentVerdict(oof, LiteralArg(_literal2));
                if (nullVerdict.Refusal is { } nullErr)
                {
                    Err($"argument NULL for formal '{_formal.DisplayName}': {nullErr}");
                    return null;
                }
                // An ACTIVE-CLASS formal: a SET of NULL is valid into either alternative's receiver (§2023:14.9.39.3 SR14
                // c) and SR12 d)), so what remains of §2023:14.8.2.3.3 is the invocation condition.
                if (_formal.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass }
                    && !OoConformance.InvokedThroughActiveClass(invokedWith)
                    && !OoConformance.InvokedThroughOnlyClass(invokedWith))
                {
                    Err($"argument NULL for ACTIVE-CLASS formal '{_formal.DisplayName}': the method is invoked with "
                        + $"{invokedWith.Spelled} — {ctx.Edition.Edition.CiteFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3", y2014: "§2014:14.8.1.2.2")} requires it to be invoked with SELF, SUPER or an "
                        + $"ACTIVE-CLASS reference, or with {ctx.Edition.Edition.AnObjectClassName} or a reference described with one and ONLY");
                    return null;
                }
                return Located(new BoundInvokeArg(_formal, null, null, null, WriteBack: false, ByContent: true)
                    { PredefinedNull = true }, nullVerdict, "NULL");
            case BoundFigurative or BoundAllLiteral:
                // ⛔ A FIGURATIVE CONSTANT IS literal-2 TOO: §2023:8.3.3.6.3 SR1 — "A figurative constant
                // may be used whenever 'literal' appears in a format" — and this switch refused every one but NULL as
                // "not yet carried". It takes the shared §2023:14.8.2.3.3 verdict (rule 2a refuses any but ZERO into a
                // numeric formal — ZERO arrived above as the numeric literal 0; rule 2d / §2023:14.8.2.2 SR2 ask the
                // MOVE) and crosses on its own fill channel, which §2023:14.2.3 GR9 sizes at the method's formal
                // (ParameterRecord.Fill).
                var fillVerdict = host.ArgumentVerdicts.ContentArgumentVerdict(oof, LiteralArg(_literal2));
                if (fillVerdict.Refusal is { } fErr)
                {
                    Err($"figurative-constant argument {literalText} for formal '{_formal.DisplayName}': {fErr}");
                    return null;
                }
                // §2023:14.8.2.3.3 rule 2 d)'s MOVE also carries §2023:14.9.25.3 SR5's edition rows — the CALL and function
                // lanes ask them through the same method.
                host.Params.GateFigurativeEdition(_formal, _literal2, $"{verb} \"{methodName}\" argument");
                return Located(new BoundInvokeArg(_formal, null, null, null, WriteBack: false, ByContent: true)
                    { ContentFill = _literal2 }, fillVerdict, literalText);
            case BoundOperandError { IsUnbuilt: false }:
                return null;   // refused, and the rule it breaks reported where the operand was bound
        }
        Err($"argument form for formal '{_formal.DisplayName}' is not yet carried across a method activation");
        return null;
    }
}
