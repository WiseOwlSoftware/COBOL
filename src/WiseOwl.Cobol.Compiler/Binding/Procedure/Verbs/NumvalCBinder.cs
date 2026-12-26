// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>NUMVAL-C and TEST-NUMVAL-C (§2023:15.68.2, §2023:15.94.2): the currency string or the LOCALE phrase, and ANYCASE; and the NUMVAL or
/// NUMVAL-C a statement applies to an operand of its own.</summary>
internal sealed class NumvalCBinder(BinderContext ctx, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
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
            ? tail.PhraseCall(sig, [text, new BoundStringLiteral(currency)]) with { CurrencyContentUnrestricted = true }
            : tail.PhraseCall(sig, [text]);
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
    internal BoundExpr BindNumvalCFamily(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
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
            if (at > 0 && arguments.KeywordWordOf(a) == "ANYCASE")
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
            if (at > 0 && !localeWritten && arguments.KeywordWordOf(a) == "LOCALE")
            {
                localeWritten = true;
                ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.NumvalCLocalePhrase2002,
                    $"the LOCALE keyword of FUNCTION {sig.Name}");
                if (at + 1 < argCtxs.Count && arguments.KeywordWordOf(argCtxs[at + 1]) is { } lname && lname != "ANYCASE")
                {
                    using var name = ctx.Edition.At(argCtxs[at + 1]);
                    var sym = ctx.Data.SpecialNames.ResolveLocaleName(IntrinsicArgumentBinder.KeywordWordContext(argCtxs[at + 1])!, lname, $"FUNCTION {sig.Name}'s LOCALE {lname}",
                        NumvalCRule(sig, "AR5a") + " — locale-name-1 shall be associated with a locale in the SPECIAL-NAMES paragraph");
                    if (sym is null) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
                    locale = new LocaleRef(sym);
                    at++;
                }
                continue;
            }
            operands.Add(arguments.BindArgOperand(a, sig));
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
        return tail.PhraseCall(sig, operands, CurrencyRules)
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
}
