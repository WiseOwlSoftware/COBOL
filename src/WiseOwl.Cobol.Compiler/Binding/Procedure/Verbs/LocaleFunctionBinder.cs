// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The functions whose format ends in a locale-name: LOCALE-COMPARE, LOCALE-DATE, LOCALE-TIME and LOCALE-TIME-FROM-SECONDS
/// (§2023:15.51 to §2023:15.54), and the LOCALE phrase of UPPER-CASE and LOWER-CASE (§2023:15.97.2, §2023:15.57.2).</summary>
internal sealed class LocaleFunctionBinder(BinderContext ctx, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>The LOCALE functions (§2023:15.51 LOCALE-COMPARE, §2023:15.52 LOCALE-DATE, §2023:15.53 LOCALE-TIME, §2023:15.54
    /// LOCALE-TIME-FROM-SECONDS; DESIGN-locale-facility §4.7/§4.8): <c>( argument… [ locale-name-1 ] )</c>
    /// — the leading positions bind as operands (their §15.x.3 class/width rules screened by the row's argument
    /// schema), and the optional LAST position is a LOCALE-NAME (§2023:15.3 argument type 8; §2023:15.51.3 AR4 / §2023:15.52.3 AR3 /
    /// §2023:15.53.3 AR4 / §2023:15.54.3 AR2 — "shall be associated with a locale in the SPECIAL-NAMES paragraph"), resolved in
    /// the SPECIAL-NAMES locale table to the ONE <see cref="LocaleRef"/>. A word in that position that is not a
    /// declared locale-name is COBOL1664 (the one undeclared-locale-name diagnostic, citing the rule); a
    /// non-word there is a form violation (the position admits only a name). Absent, the locale current at use
    /// applies (§2023:14.6.6 GR7/r8).</summary>
    internal BoundExpr BindLocaleFunction(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        // The operand positions before the trailing locale-name (ArgClass.LocaleName).
        // The row's arity is the operand count plus the optional locale-name, which
        // IntrinsicArgumentClassDriftTests.EachLocaleFunctionRow_IsItsOperandsAndOneOptionalLocaleName holds together.
        int operandCount = sig.Schema!.OperandCount;
        if (tail.RowArityRefused(sig, argCtxs.Count, IntrinsicCitations.Rule(ctx.Edition.Edition, LocaleFunctionClauses(sig.Id).Format)))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} arity");
        var operands = new List<BoundOperand>(operandCount);
        for (int at = 0; at < operandCount; at++) operands.Add(arguments.BindArgOperand(argCtxs[at], sig));
        var locale = LocaleRef.Current;
        if (argCtxs.Count > operandCount)
        {
            var a = argCtxs[operandCount];
            using var _ = ctx.Edition.At(a);
            string rule = IntrinsicCitations.Rule(ctx.Edition.Edition, LocaleFunctionClauses(sig.Id).LocaleName)
                + " — locale-name-1 shall be associated with a locale in the SPECIAL-NAMES paragraph";
            string site = $"FUNCTION {sig.Name}'s locale-name-1 '{WrittenSource.Of(a).Trim()}'";
            if (arguments.KeywordWordOf(a) is { } word)
            {
                var sym = ctx.Data.SpecialNames.ResolveLocaleName(IntrinsicArgumentBinder.KeywordWordContext(a)!, word, site, rule);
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
        return tail.PhraseCall(sig, operands) with { Locale = locale };
    }

    /// <summary>UPPER-CASE / LOWER-CASE with the LOCALE phrase (§2023:15.97.2 / §2023:15.57.2 — <c>( argument-1 [ LOCALE
    /// locale-name-1 ] )</c>): argument-1 binds as the operand (§2023:15.97.3 AR1 / §2023:15.57.3 AR1 through the
    /// row's argument schema), the keyword LOCALE must be followed by exactly one locale-name declared by a
    /// SPECIAL-NAMES LOCALE clause (COBOL1664 otherwise — the ONE undeclared-locale-name diagnostic), which rides
    /// the bound node's <see cref="BoundIntrinsicCall.Locale"/>.</summary>
    internal BoundExpr BindCaseFunctionWithLocale(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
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
        if (argCtxs.Count != 3 || arguments.KeywordWordOf(argCtxs[1]) != "LOCALE")
        {
            ctx.Edition.Error(DiagnosticCatalog.IntrinsicFunctionFormInvalid, $"FUNCTION {sig.Name} takes argument-1 optionally followed by LOCALE locale-name-1 "
                + $"({rule}); {argCtxs.Count} argument(s) given");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
        }
        var operand = arguments.BindArgOperand(argCtxs[0], sig);
        using var name = ctx.Edition.At(argCtxs[2]);
        LocaleRef locale;
        if (arguments.KeywordWordOf(argCtxs[2]) is { } word)
        {
            var sym = ctx.Data.SpecialNames.ResolveLocaleName(IntrinsicArgumentBinder.KeywordWordContext(argCtxs[2])!, word, $"FUNCTION {sig.Name}'s LOCALE phrase '{word}'", rule);
            if (sym is null) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
            locale = new LocaleRef(sym);
        }
        else
        {
            ctx.Edition.Error(DiagnosticCatalog.LocaleNameUndeclared, $"FUNCTION {sig.Name}'s LOCALE phrase: the word after LOCALE shall be a locale-name declared by a "
                + $"SPECIAL-NAMES LOCALE clause ({rule}), not '{WrittenSource.Of(argCtxs[2]).Trim()}'");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
        }
        return tail.PhraseCall(sig, [operand]) with { Locale = locale };   // §2023:15.97.1 / §2023:15.57.1 — the type follows argument-1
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

    // (COBOL1518, the retired A.4.9 documented-non-support diagnostic, is never reallocated — see the
    // renumbering record at DataBinder.cs's 1577 note.)

    /// <summary>Detect the <c>LOCALE</c> phrase in a function's argument list — the keyword appears as a
    /// bare-word argument (via <see cref="IntrinsicArgumentBinder.KeywordWordOf"/>) at argument position 2 or later (never argument-1,
    /// the operand): <c>LOWER-CASE(arg-1 LOCALE locale-name-1)</c> (§2023:15.57.2), <c>NUMVAL-C(arg-1 LOCALE
    /// [locale-name-1])</c> (§2023:15.68.2). LOCALE is not a LEXER TOKEN here, so the phrase parses as extra space- or
    /// comma-separated arguments and is recognised by NAME.
    /// <para>⚠ It IS a reserved word from 2002 (§2023:8.9; <c>reserved-words.json</c> r2002/r2014/r2023). Not tokenizing it is a deliberate choice, not
    /// a consequence of the reservation: this detection depends on the word arriving as an ordinary argument, so a
    /// token would silently break the recognition.</para>
    /// The argument-1 exclusion is POSITIONAL — the format puts argument-1 there, so a bare word in slot 0 is the
    /// operand whatever it spells. (It is not "a data item happening to be named LOCALE": from 2002 §2002:8.9 reserves
    /// the word, so only a &gt;&gt;COBOL-WORDS UNDEFINE can free it — and then <see cref="IntrinsicArgumentBinder.KeywordWordOf"/> resolves
    /// it to null and no slot sees the keyword at all; at COBOL-85, where §2023:8.9 leaves it free, a DECLARED data item
    /// of that name is an operand and <see cref="IntrinsicArgumentBinder.KeywordWordOf"/> answers null for it as well.)</summary>
    internal bool HasLocalePhrase(IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        for (int i = 1; i < argCtxs.Count; i++)
            if (arguments.KeywordWordOf(argCtxs[i]) == "LOCALE") return true;
        return false;
    }
}
