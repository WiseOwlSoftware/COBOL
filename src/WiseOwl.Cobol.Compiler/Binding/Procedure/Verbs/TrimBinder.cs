// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>TRIM (§2023:15.96.2): argument-1 and the LEADING or TRAILING phrase.</summary>
internal sealed class TrimBinder(BinderContext ctx, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>TRIM (§2023:15.96) — a phrase keyword in the argument list (<c>[LEADING|TRAILING]</c>, §2023:15.96.2),
    /// extracted here (the <see cref="IntrinsicArgumentBinder.KeywordWordOf"/> bare-word view) so the remaining arguments bind as
    /// ordinary operands: argument-1 (the string, required) followed by zero-or-more single-character
    /// argument-2 trim characters (§2023:15.96.3 AR2 — the default when none is given is a space, rule 3.a).
    /// The LEADING/TRAILING mode rides on the bound node's <see cref="BoundIntrinsicCall.TrimMode"/>
    /// (0 = both, rule 3).</summary>
    internal BoundExpr BindTrim(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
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
            switch (arguments.KeywordWordOf(a))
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
            if (arguments.TryBindAllArgument(sig, a, operands)) { sawAll = true; continue; }
            operands.Add(arguments.BindArgOperand(a, sig));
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
        return tail.PhraseCall(sig, operands) with { TrimMode = mode };
    }
}
