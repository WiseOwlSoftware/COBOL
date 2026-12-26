// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>The USING phrase of one CALL statement (ISO §2023:14.9.4.4 GR5, GR8, GR9): each argument bound in the order written, with the
/// mode it crosses in. One instance binds one statement, because the mode of a phrase carries over to the arguments that write none and
/// the position of an argument finds its formal parameter.</summary>
internal sealed class CallArgumentBinder(BinderContext ctx, StatementBindContext host, CallOperandScreens screens, CallArgumentSpellings spellings,
    CallTarget target, OperandOrder.Sequence order)
{
    private readonly List<BoundCallArg> _args = [];

    // The §2023:14.9.4.4 GR5 TRANSITIVE pass mode: BY REFERENCE is assumed before the
    // first phrase; each explicit BY REFERENCE / BY CONTENT / BY VALUE phrase applies to every following
    // bare argument until the next phrase.
    private CobolPassMode _mode = CobolPassMode.Reference;

    // ⛔ GR3a: "Arithmetic-expression-1, boolean-expression-1, identifier-1, identifier-2, and identifier-4 are evaluated and item identification
    // is done for identifier-3 at the beginning of the execution of the CALL statement", left to right (§2023:14.6.4 GR7): the program's name
    // or pointer and each argument whose value crosses are held against a later argument's activation, and a BY REFERENCE argument is
    // identified. The rules below are asked of the arguments as written, so the hold is made when they are done.
    private OperandEvaluationWindow.PendingMark _beforeArg = host.Window.Mark;
    private int _stated;

    /// <summary>The arguments bound so far, each at its written position.</summary>
    internal List<BoundCallArg> Arguments => _args;

    /// <summary>The first refusal of an operand that lets the operands beside it bind: identifier-1's, or an argument's.</summary>
    internal BoundStatement? OperandRefusal { get; private set; } = target.OperandRefusal;

    /// <summary>Bind the arguments of the USING phrase. The answer is null, or the statement a refused argument makes of the CALL at
    /// once. <paramref name="refusedUpFront"/> is <see cref="CallArgumentSpellings.RefusedUpFront"/>'s: those arguments are skipped, and
    /// the statement is refused after the rest reported their own faults.</summary>
    internal BoundStatement? Bind(IReadOnlyList<Core.CallArgumentContext> written, IReadOnlySet<Core.CallArgumentContext>? refusedUpFront)
    {
        foreach (var a in written)
        {
            StateArgument();
            if (BindArgument(a, refusedUpFront) is { } refusal) return refusal;
        }
        StateArgument();
        if (refusedUpFront is { Count: > 0 }) OperandRefusal ??= BoundRejected.Reported(ctx.Edition);
        return null;
    }

    private void StateArgument()
    {
        if (_args.Count > _stated)
        {
            int at = _stated++;
            if (_args[at].Mode is CobolPassMode.Reference) order.Identified(_beforeArg, _args[at].Place);
            else order.Bound(_beforeArg, _args[at].Value ?? _args[at].Place ?? (object?)_args[at].ContentBool, h =>
            {
                var written = _args[at];
                _args[at] = written.Value is { } value
                    ? written.Holding(h.Operand(value))
                    : written with
                    {
                        Place = written.Place is { } place ? h.Item(place) : null,
                        ContentBool = written.ContentBool is { } boolean ? h.Boolean(boolean) : null,
                    };
            });
        }
        _beforeArg = host.Window.Mark;
    }
    // A refused argument keeps its place in the list, because the corresponding formal parameter is found by position.
    private void RefusedArgument(BoundStatement refusal)
    {
        OperandRefusal ??= refusal;
        _args.Add(new BoundCallArg(CobolPassMode.Content, null, null));
    }

    private BoundStatement? BindArgument(Core.CallArgumentContext a, IReadOnlySet<Core.CallArgumentContext>? refusedUpFront)
    {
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
        if (spellings.IsUndeclaredNullWord(a, bareArg))
        {
            using var atNull = ctx.Edition.At(a.Stop);   // the word is the last of each form of the argument
            UnreservedKeywordReference.Report(ctx.Edition, "NULL");
            return BoundRejected.Reported(ctx.Edition);
        }
        if (refusedUpFront is not null)
        {
            if (refusedUpFront.Contains(a))
            {
                _mode = CallArgumentModes.CarriedAfter(a, _mode);
                return null;
            }
        }
        else if (!target.FormatTwo && spellings.Format2OnlySpellingOf(a, bareArg) is { } format2Only)
        {
            spellings.Format1Narrowing(format2Only);
            return BoundRejected.Reported(ctx.Edition);
        }
        _mode = CallArgumentModes.CarriedAfter(a, _mode);
        return a.callByReference() is { } byRef ? BindByReference(byRef)
            : a.callByContent() is { } byContent ? BindByContent(byContent)
            : a.callByValue() is { } byValue ? BindByValue(byValue)
            : BindKeywordLess(a, bareArg);
    }

    private BoundStatement? BindByReference(Core.CallByReferenceContext byRef)
    {
        // §2023:14.9.4.2 Format 2: `[BY REFERENCE] {identifier-2 | OMITTED}`; Format 1 prints no OMITTED, and
        // Format1Narrowing refused it before this arm.
        if (byRef.OMITTED() is not null)
        {
        // §2023:14.9.4.4 GR11: the omitted argument occupies its position with
            // the NULL carrier — the callee's Present test, the §2023:8.8.4.8 condition, and §2023:14.9.4.4 GR12's checked
            // raise all read that one fact. SR24's OPTIONAL correspondence is checked after the loop.
            _args.Add(new BoundCallArg(CobolPassMode.Reference, null, null, Omitted: true));
            return null;
        }
        if (byRef.addressIdentifier() is { } refAddr)
        {
            // §2023:14.9.4.3 SR3/SR4 — an address-identifier BY REFERENCE is still a SENDING operand, so it
            // never meets the receiving chokepoint below.
            if (AddressArg(refAddr, CobolPassMode.Reference) is { } ra) _args.Add(ra);
            else RefusedArgument(BoundRejected.Reported(ctx.Edition));
            return null;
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
            _ = host.Receiving.ResolveReceiving(byRefId);
            return BoundRejected.Reported(ctx.Edition);
        }
        // A BY REFERENCE argument is a RECEIVING operand and rides the ONE receiving
        // chokepoint — a direct Refs.Resolve would bypass the CONSTANT RECORD (§2023:13.18.15.3 SR2),
        // CAPACITY-register (§2023:13.18.38.3 SR30–32), constant-name and LINE-COUNTER screens, letting a
        // structured constant be silently overwritten by the callee (and a CAPACITY register reach
        // PlaceTree.Write's internal throw — an unhandled compiler exception).
        if (host.Receiving.ResolveReceiving(byRefDref) is not { } p)
        {
            RefusedArgument(screens.OperandUnresolved(byRefDref, "USING argument"));
            return null;
        }
        screens.ScreenCallOperand(p, byRefDref, CobolPassMode.Reference, target.FormatTwo, isReturning: false);
        _args.Add(new BoundCallArg(CobolPassMode.Reference, p, null));
        return null;
    }

    private BoundStatement? BindByContent(Core.CallByContentContext byContent)
    {
        // Format 1's `{ identifier-2 } …` includes the address-identifier SR3 names.
        if (byContent.expressionArgument().addressIdentifier() is { } contentAddr)
        {
            if (AddressArg(contentAddr, CobolPassMode.Content) is { } ca) _args.Add(ca);
            else RefusedArgument(BoundRejected.Reported(ctx.Edition));
            return null;
        }
        // ── ONE OPERAND, THREE CHANNELS — normalized once, by the reduction InvocationArgumentBinder asks ──
        // The grammar parses BY CONTENT wide (both formats share this rule). The reduction is
        // §2023:14.9.4.4 GR8's and lives in ONE place, ActivationArguments.Reduce (the BY
        // VALUE arm below and both keyword-less arms read it, and so does every INVOKE argument).
        var (cLit, cBareLit, _, cDref, cBool, cArith) = ActivationArguments.Reduce(byContent.expressionArgument());
        // A bare word that stands for a literal — a constant-name (§2023:13.10.4 GR1) or a symbolic-character
        // (§2023:12.3.7.4 GR11a) — is literal-2, never identifier-2, asked of the ONE alias
        // resolution.
        var cAlias = cDref is null ? null : host.Literal.LiteralAliasOf(cDref);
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
            _args.Add(new BoundCallArg(CobolPassMode.Content, null, host.Literal.AliasOperand(contentAlias)));
        else if (cDref is not null && host.Operand.SendingRegisterOperand(cDref) is { } cRegister)
        {
            if (!target.FormatTwo) screens.ScreenNoSection(SectionDataItem.CounterKind(ctx.Edition.Edition, cDref.Register()), cDref);
            _args.Add(OperandArg(cRegister, CobolPassMode.Content));   // a counter's value: no program storage holds it
        }
        else if (cDref is not null && ctx.Refs.NamedItem(cDref) is not null)
        {
            // Discriminated as identifier-2: the committed answer decides, never a fall-through to the
            // expression arms.
            if (host.Operand.ResolveSending(cDref) is var cr && cr.Place is not { } cp)
            {
                RefusedArgument(cr.Refusal(ctx.Edition));
                return null;
            }
            screens.ScreenCallOperand(cp, cDref, CobolPassMode.Content, target.FormatTwo, isReturning: false);
            _args.Add(new BoundCallArg(CobolPassMode.Content, cp, null));
        }
        else if (cLit is { } clit)
            _args.Add(new BoundCallArg(CobolPassMode.Content, null, host.Literal.NullAdmittingOperand(clit)));
        else if (cBareLit is { } cbl && host.Literal.NullAdmittingOperand(cbl) is { } cblOp)
            _args.Add(new BoundCallArg(CobolPassMode.Content, null, cblOp));
        else if (cArith is { } cax)
        {
            // Format-2 arithmetic-expression-1, or a sole function-identifier, method invocation, object-view or SELF (GR8), which
            // in Format 1 is identifier-2 and owes SR3: bind through the ONE expression path and pass its value.
            if (!target.FormatTwo && (IsSoleIdentifierExpression(cax) || (cDref is not null && host.Intrinsic.IsKeywordOmittedFunction(cDref))))
                screens.ScreenSoleIdentifier(cax);
            _args.Add(ExpressionArg(cax, CobolPassMode.Content));
        }
        else if (cBool is { } cbx)
            _args.Add(BooleanContentArg(cbx));
        else
            return new BoundUnsupported($"CALL USING BY CONTENT argument '{WrittenSource.Of(byContent)}'");
        return null;
    }

    private BoundStatement? BindByValue(Core.CallByValueContext byValue)
    {
        // (§2023:14.9.4.2 Format 1 has no BY VALUE arm: Format2OnlySpellingOf refused it before this arm.)
        // BY VALUE (§2023:14.9.4) is a COBOL-2002 introduction, judged with the other Format 1 spellings in
        // Format1Narrowing.
        // identifier-4 as an address-identifier: §2023:14.9.4.3 SR22 admits class pointer BY VALUE, and
        // §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 make each arm "a unique data item of class pointer".
        if (byValue.addressIdentifier() is { } valueAddr)
        {
            if (AddressArg(valueAddr, CobolPassMode.Value) is { } va) _args.Add(va);
            else RefusedArgument(BoundRejected.Reported(ctx.Edition));
            return null;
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
        var (vLit, _, vSoleNum, vDref, _, vArith) = ActivationArguments.Reduce(
            byValue.literal(), null, null, byValue.arithmeticExpression());
        if (vLit is { } vlit)
        {
            // §2023:14.9.4.3 SR23 — reported BY NAME. The `literal` alternative exists in `callByValue`
            // solely so this verdict is the compiler's, with its citation, instead of a raw ANTLR
            // "no viable alternative" (the numeric spelling never reaches here: `arithmeticExpression`
            // is the earlier alternative and subsumes every numeric literal and the figurative ZERO).
            screens.Sr23LiteralIsNumeric(vlit, "BY VALUE");
            _args.Add(new BoundCallArg(CobolPassMode.Value, null, host.Literal.NullAdmittingOperand(vlit)));
        }
        // literal-2 written as a sole numeric literal, its sign included (§2023:8.3.3.3.2 SR2): the literal operand
        // the BY CONTENT and keyword-less spellings bind. Bound as an expression it was a computed
        // operand a reader had to recover the literal from, and that recovery could not tell `(3)` from 3.
        else if (vSoleNum is { } vnum)
            _args.Add(new BoundCallArg(CobolPassMode.Value, null, host.Literal.NumericLiteralOperand(vnum)));
        else if (vDref is not null && host.Literal.LiteralAliasOf(vDref) is { IsNumeric: false } valueAlias)
        {
            // A non-numeric constant-name or a symbolic-character is literal-2, and SR23 is
            // asked of the literal it stands for — reported BY NAME, as for the written literal above (a
            // numeric constant-name keeps the expression arm below, which a written numeric literal takes).
            screens.Sr23AliasIsNumeric(valueAlias, "BY VALUE");
            _args.Add(new BoundCallArg(CobolPassMode.Value, null, host.Literal.AliasOperand(valueAlias)));
        }
        else if (vDref is not null && host.Operand.SendingRegisterOperand(vDref) is { } vRegister)
            _args.Add(OperandArg(vRegister, CobolPassMode.Value));   // class numeric, so SR22 admits it
        else if (vDref is { } vdref && ctx.Refs.NamedItem(vdref) is not null)
        {
            if (host.Operand.ResolveSending(vdref) is var vr && vr.Place is not { } vp)
            {
                RefusedArgument(vr.Refusal(ctx.Edition));
                return null;
            }
            // identifier-4 — a SENDING operand (SR17), crossing on ITS OWN carrier and its own
            // Digits/Scale through the Place arm of CallEmitter.ArgText, exactly as the BY CONTENT
            // identifier does. Probe-to-discriminate then Resolve-to-commit.
            // Resolve, never ResolveReceiving: SR17 makes it sending, so the receiving screens do
            // not apply and their diagnostics would be false rejections.
            screens.ScreenCallOperand(vp, vdref, CobolPassMode.Value, target.FormatTwo, isReturning: false);
            // §2023:14.9.4.3 SR22 over the RESOLVED item — the same screen the keyword-less BY VALUE
            // argument runs. It need not unwrap a BoundComputedOperand to recover the
            // identifier-ness GR8 says is never lost.
            screens.ValueClassScreen(new BoundFieldOperand(vp), WrittenSource.Of(vdref));
            _args.Add(new BoundCallArg(CobolPassMode.Value, vp, null));
        }
        else if (vArith is { } vsole && IsSoleIdentifierExpression(vsole))
        {
            // identifier-4 that is a function-identifier or an inline method invocation (§2023:14.9.4.4 GR8):
            // a SENDING temporary of ITS OWN class, which SR22 screens as it screens any identifier-4
            // (a function returning an object reference or a pointer crosses BY VALUE).
            var soleOperand = ExpressionOperand(vsole);
            screens.ValueClassScreen(soleOperand, WrittenSource.Of(vsole));
            _args.Add(OperandArg(soleOperand, CobolPassMode.Value));
        }
        else if (vArith is { } vomit && SoleOperand.DataRef(vomit) is { } vomitRef
                 && host.Intrinsic.KeywordOmittedFunction(vomitRef) is { } vomitFn)
        {
            // the same identifier with the word FUNCTION omitted (§2023:8.4.3.2.3 SR2) -- it parses as a data reference
            var omittedOperand = IntrinsicBinder.OperandOf(vomitFn, functionValue: true);
            screens.ValueClassScreen(omittedOperand, WrittenSource.Of(vomit));
            _args.Add(OperandArg(omittedOperand, CobolPassMode.Value));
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
            screens.ValueClassScreen(byValueOperand, WrittenSource.Of(vax));
            _args.Add(new BoundCallArg(CobolPassMode.Value, null, byValueOperand));
        }
        else
            return new BoundUnsupported($"CALL USING BY VALUE argument '{WrittenSource.Of(byValue)}'");
        return null;
    }

    private BoundStatement? BindKeywordLess(Core.CallArgumentContext a, ActivationArguments.ArgumentOperand bareArg)
    {
        if (a.expressionArgument()?.addressIdentifier() is { } bareAddr)
        {
            // A keyword-less address-identifier. Format 1: the prevailing GR5 mode.
            // Format 2: GR9 a)1 assumes BY REFERENCE for an argument that meets SR3 — which names the
            // address-identifier explicitly — and GR9 b) BY VALUE when the corresponding formal is BY VALUE.
            CobolPassMode addrMode = CallArgumentModes.KeywordLessIdentifier(target.FormatTwo, _mode,
                CallArgumentModes.FormalIsByValue(target.Formals, _args.Count));
            if (AddressArg(bareAddr, addrMode) is { } ba) _args.Add(ba);
            else RefusedArgument(BoundRejected.Reported(ctx.Edition));
        }
        else if (bareArg.Reference is { } bare)
        {
            // §2023:8.4.3.2.3 SR2: a repository function-name written WITHOUT the word FUNCTION parses as a data reference
            // (KeywordOmittedFunction yields to a declared data item) -- it is a function-identifier, so it takes the
            // temporary's arm, never the data item's.
            if (host.Intrinsic.KeywordOmittedFunction(bare) is { } omittedFn)
            {
                if (!target.FormatTwo && _mode is CobolPassMode.Content)
                    screens.ScreenNoSection(SectionDataItem.FunctionValueKind(ctx.Edition.Edition), bare);
                if (AddBareTemporaryArg(IntrinsicBinder.OperandOf(omittedFn, functionValue: true), WrittenSource.Of(bare)) is { } omittedRefusal)
                    return omittedRefusal;
                return null;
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
            if (target.FormatTwo && host.Literal.LiteralAliasOf(bare) is { } bareAlias)
            {
                var kMode = NonIdentifierMode();
                if (kMode is CobolPassMode.Value) screens.Sr23AliasIsNumeric(bareAlias, "a BY VALUE formal parameter");
                _args.Add(new BoundCallArg(kMode, null, host.Literal.AliasOperand(bareAlias)));
                return null;
            }
            CobolPassMode bareMode = CallArgumentModes.KeywordLessIdentifier(target.FormatTwo, _mode,
                CallArgumentModes.FormalIsByValue(target.Formals, _args.Count));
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
            bool contentAssumed = target.FormatTwo && bareMode is CobolPassMode.Reference && !host.Params.MeetsByReferenceRules(bare);
            if (contentAssumed) bareMode = CobolPassMode.Content;
            // A sending operand resolves through the SENDING resolver: the receiving chokepoint's screens
            // (§2023:13.18.15.3 SR2, the CAPACITY register, LINE-COUNTER) are receiving-operand rules and would
            // be false rejections here.
            // Under Format 1 the BY CONTENT phrase GR5 carries over makes it a sending operand too (SR4).
            Place? bp;
            if (bareMode is not CobolPassMode.Reference)
            {
                // A counter register is identifier-4 with no storage: GR9 a)2 and b) pass its value.
                if (host.Operand.SendingRegisterOperand(bare) is { } register)
                {
                    if (contentAssumed && bare.PAGE_COUNTER() is not null) screens.ReportOmittedContent(bare);
                    if (!target.FormatTwo) screens.ScreenNoSection(SectionDataItem.CounterKind(ctx.Edition.Edition, bare.Register()), bare);
                    _args.Add(OperandArg(register, bareMode));
                    return null;
                }
                if (host.Operand.ResolveSending(bare) is var br && (bp = br.Place) is null)
                {
                    RefusedArgument(screens.OperandUnresolved(bare, "USING argument", br));
                    return null;
                }
                if (contentAssumed && !ctx.Refs.ObjectProperties.IsObjectPropertyReference(bare) && host.Receiving.PermitsReceiving(bare, bp))
                    screens.ReportOmittedContent(bare);
            }
            else if ((bp = host.Receiving.ResolveReceiving(bare)) is null)
            {
                RefusedArgument(screens.OperandUnresolved(bare, "USING argument"));
                return null;
            }
            screens.ScreenCallOperand(bp, bare, bareMode, target.FormatTwo, isReturning: false);
            // §2023:14.9.4.3 SR22's OTHER arm: "identifier-4 OR ITS CORRESPONDING FORMAL
            // PARAMETER is specified with a BY VALUE phrase" — the formal-derived Value mode (GR9 b))
            // must meet the same class screen the explicit BY VALUE arm runs.
            if (bareMode is CobolPassMode.Value)
                screens.ValueClassScreen(new BoundFieldOperand(bp), WrittenSource.Of(bare));
            _args.Add(new BoundCallArg(bareMode, bp, null));
        }
        // §2023:14.9.4.2 Format 2's keyword-less non-identifier arguments: literal-2,
        // arithmetic-expression-1, boolean-expression-1 and OMITTED all print bare in Format 2 (its BY
        // phrases are plain brackets — GR9 a)2 exists precisely for the non-identifier bare argument);
        // Format 1's bare argument is identifier-2 only, which Format2OnlySpellingOf enforced before this
        // chain. A bare non-identifier crosses BY CONTENT semantics (a value, never a writeback carrier).
        else if (a.OMITTED() is not null)
            // §2023:14.9.4.4 GR11 — same carrier as the BY REFERENCE spelling.
            _args.Add(new BoundCallArg(CobolPassMode.Reference, null, null, Omitted: true));
        else if (a.expressionArgument()?.literal() is { } bLit)
        {
            // §2023:14.9.4.4 GR9b — BY VALUE is assumed when the corresponding formal is BY VALUE, and the
            // MODE is the mechanism, not a side effect of the copy-out (hard-coding Content would give the VALUE
            // outcome only because a Content literal has no storage to copy
            // back to — right by accident, and it would not survive a change to the copy-out).
            var bLitMode = NonIdentifierMode();
            // §2023:14.9.4.3 SR23's SECOND subject — "or its corresponding formal parameter is specified with
            // the BY VALUE phrase" — which had no reachable arm at all before the mode was derived here.
            if (bLitMode is CobolPassMode.Value) screens.Sr23LiteralIsNumeric(bLit, "a BY VALUE formal parameter");
            _args.Add(new BoundCallArg(bLitMode, null, host.Literal.NullAdmittingOperand(bLit)));
        }
        else if (bareArg.Bool is { } bBool)
        {
            // boolean-expression-1 prints ONLY in the BY CONTENT brace of §2023:14.9.4.2 Format 2, so the omitted
            // phrase can only be BY CONTENT; §2023:14.9.4.3 SR19 is then checked against the corresponding formal by
            // the loop below (a BY VALUE formal draws its own diagnostic).
            _args.Add(BooleanContentArg(bBool));
        }
        // A literal the reduction recovered from an operator-free boolean node is literal-2, and its mode is GR9's,
        // as the written literal's is (a BY VALUE formal makes it BY VALUE, and SR23 is asked of it).
        else if (bareArg.NonNumericLiteral is { } nbl)
        {
            if (host.Literal.NullAdmittingOperand(nbl) is not { } nblOp)
                return new BoundUnsupported($"CALL USING argument '{WrittenSource.Of(nbl)}'");
            var nblMode = NonIdentifierMode();
            if (nblMode is CobolPassMode.Value) screens.Sr23LiteralIsNumeric(nbl, "a BY VALUE formal parameter");
            _args.Add(new BoundCallArg(nblMode, null, nblOp));
        }
        else if (bareArg.SoleNumericLiteral is { } nNum)
        {
            _args.Add(new BoundCallArg(NonIdentifierMode(), null,
                host.Literal.NumericLiteralOperand(nNum)));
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
                if (!target.FormatTwo && _mode is CobolPassMode.Reference
                    && SoleOperand.OoIdentifier(bArith) is { } oo && ReceivingOperandForms.FormOfOoIdentifier(oo) is { } ooForm)
                {
                    _ = host.Receiving.RefuseNonReceivable(ooForm, oo);
                    return BoundRejected.Reported(ctx.Edition);
                }
                // A function-identifier is identifier-2 (§2023:14.9.4.4 GR8), not an expression.
                if (!target.FormatTwo && _mode is CobolPassMode.Content) screens.ScreenSoleIdentifier(bArith);
                if (AddBareTemporaryArg(ExpressionOperand(bArith), WrittenSource.Of(bArith)) is { } refusal) return refusal;
                return null;
            }
            AddBareExpressionArg(ExpressionOperand(bArith), WrittenSource.Of(bArith));
        }
        else
            return new BoundUnsupported($"CALL USING argument '{WrittenSource.Of(a)}'");
        return null;
    }

    // ⛔ ONE BOOLEAN VALUE CHANNEL for the CALL side, mirroring BoundInvokeArg.ContentBool exactly
    // (the INVOKE half is the same channel). §2023:14.9.4.3 SR17 makes every
    // identifier inside boolean-expression-1 a SENDING operand, and a boolean expression evaluates to a
    // '0'/'1' bit-string VALUE (§2023:8.8.2) whose length is fixed by §2023:8.8.2 GR10 — it is neither an
    // algebraic value nor a storage reference, so it is its own channel rather than a spelling of the
    // arithmetic one. BY CONTENT by construction: an expression has no storage to write back to.
    private BoundCallArg BooleanContentArg(Core.BooleanExpressionContext bx)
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
    private BoundCallArg ExpressionArg(Core.ArithmeticExpressionContext ax, CobolPassMode argMode) =>
        OperandArg(ExpressionOperand(ax), argMode);

    // §2023:14.9.4.4 GR9b for an arithmetic-expression-1 as for a literal-2: "When the BY VALUE phrase is specified or
    // implied for the corresponding formal parameter, BY VALUE is assumed" (the BY VALUE brace prints
    // arithmetic-expression-1). It was hard-coded BY CONTENT, so `USING (7)` against a BY VALUE formal drew
    // §2023:14.9.4.3 SR19's mode mismatch (COBOL1687) on conforming source. SR22 then screens the value's class.
    private void AddBareExpressionArg(BoundOperand operand, string written)
    {
        var exprMode = NonIdentifierMode();
        var exprArg = OperandArg(operand, exprMode);
        if (exprMode is CobolPassMode.Value && exprArg.Value is { } exprValue) screens.ValueClassScreen(exprValue, written);
        _args.Add(exprArg);
    }

    private BoundOperand ExpressionOperand(Core.ArithmeticExpressionContext ax) =>
        SoleOperand.FormOf(ax) switch
        {
            SoleOperandForm.Function f => host.Intrinsic.IntrinsicOperand(f.Call),
            SoleOperandForm.OoIdentifier o => host.OoIdentifier.OoIdentifierOperand(o.Identifier),
            SoleOperandForm.PredefinedObject p => host.OoIdentifier.OoIdentifierOperand(p.Identifier),
            SoleOperandForm.DataReference d when host.Intrinsic.KeywordOmittedFunction(d.Reference) is { } kof
                => IntrinsicBinder.OperandOf(kof, functionValue: true),   // §2023:8.4.3.2.3 SR2: the word FUNCTION omitted
            // A sole NUMERIC constant-name is literal-1 (§2023:13.10.4 GR1), the literal a written 42 is: the ONE alias resolution
            // answers it and the operand it substitutes crosses (wrapped as an expression it would
            // reach the MOVE leg of an elementary non-numeric formal as a computed value with no character image).
            SoleOperandForm.DataReference d when host.Literal.LiteralAliasOf(d.Reference) is { } kalias => host.Literal.AliasOperand(kalias),
            // A sole numeric LITERAL stays the literal operand, as the relation operand's does (ConditionBinder, §2023:8.8.4.2.1).
            SoleOperandForm.NumericLiteral n => host.Literal.NumericLiteralOperand(n.Text),
            // Every sole shape (function, OO identifier, keyword-less function, constant-name, literal) has its arm above, so what is left carries an operator, a sign or enclosing parentheses: an
            // ARITHMETIC EXPRESSION (§2023:14.9.4.4 GR8 regards as an identifier or literal only an argument that "consists
            // merely of a single identifier or literal"), whatever tree the binder reduced it to - `(C)` binds to C's
            // BoundNumRef and `(FUNCTION MIN(N 3))` to the sole call's BoundIntrinsicCall.
            SoleOperandForm.DataReference or SoleOperandForm.Compound => host.Cond.Relation.CompoundOperand(ax),
        };

    // A KEYWORD-LESS function-/method-identifier (Format 1's identifier-2, Format 2's GR9). It is never "a data item
    // defined in the file, working-storage, local-storage, or linkage section" (SR3), so GR9 a)2 assumes BY CONTENT
    // and GR9 b) BY VALUE when the corresponding formal is BY VALUE (the literal's rule, NonIdentifierMode), whose
    // SR22 class screen then applies. In Format 1 it is identifier-2, which SR3 refuses in either mode (ScreenSoleIdentifier says it
    // of BY CONTENT); a prevailing BY REFERENCE (GR5) has no storage to pass.
    private BoundStatement? AddBareTemporaryArg(BoundOperand operand, string text)
    {
        if (!target.FormatTwo && _mode is not CobolPassMode.Content)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.CallOperandSection,
                $"CALL USING {text}: a function-identifier or inline method invocation references a temporary, not "
                + $"{StorageSectionRule.CallUsing(ctx.Edition.Edition).Sections} ({CallSyntaxRules.Rule(ctx.Edition.Edition, 3)}); "
                + CallOperandScreens.NoSectionRemedy);
        var temporaryMode = target.FormatTwo ? NonIdentifierMode() : CobolPassMode.Content;
        if (temporaryMode is CobolPassMode.Value) screens.ValueClassScreen(operand, text);
        _args.Add(OperandArg(operand, temporaryMode));
        return null;
    }

    // A temporary (a user function's or an invocation's result) is a PLACE; an intrinsic function's value, a folded
    // constant and an expression are OPERANDS (CallEmitter.ArgText's two lanes).
    private static BoundCallArg OperandArg(BoundOperand operand, CobolPassMode argMode) =>
        operand is BoundFieldOperand { Place: { } temp }
            ? new BoundCallArg(argMode, temp, null)
            : new BoundCallArg(argMode, null, operand);

    // §2023:14.9.4.4 GR9 for the keyword-less argument at the next position that is not an identifier of storage:
    // the one rule's answer (CallArgumentModes.KeywordLessValue) over the corresponding formal.
    private CobolPassMode NonIdentifierMode() =>
        CallArgumentModes.KeywordLessValue(CallArgumentModes.FormalIsByValue(target.Formals, _args.Count));

    /// <summary>Bind ONE address-identifier argument (ISO §2023:8.4.3.1.2 identifier Format 9; §2023:14.9.4.3 SR3/SR4)
    /// through the ONE operand binder of each arm — <c>AddressIdentifierBinder.BindDataAddress</c> for
    /// §2023:8.4.3.11, <c>AddressIdentifierBinder.BindProgramAddress</c> for §2023:8.4.3.13, <c>AddressIdentifierBinder.BindFunctionAddress</c> for
    /// §2023:8.4.3.12 — the same binders the SET senders use,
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
    private BoundCallArg? AddressArg(Core.AddressIdentifierContext ai, CobolPassMode _mode) =>
        host.AddressId.BindAddressIdentifier(ai, "CALL USING") is { } ao
            ? new BoundCallArg(_mode, null, null) { Address = ao }
            : null;

    /// <summary>Whether an operand is nothing but an identifier that references a temporary (§2023:14.9.4.4 GR8): a function-identifier, an
    /// inline method invocation, an object-view, SELF or SUPER.</summary>
    internal static bool IsSoleIdentifierExpression(Core.ArithmeticExpressionContext ax) =>
        SoleOperand.FormOf(ax) is SoleOperandForm.Function or SoleOperandForm.OoIdentifier or SoleOperandForm.PredefinedObject;
}
