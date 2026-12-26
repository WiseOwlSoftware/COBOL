// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>FIND-STRING (§2023:15.37.2): its LAST, START AFTER and ANYCASE phrases among the operands.</summary>
internal sealed class FindStringBinder(BinderContext ctx, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>FIND-STRING (§2023:15.37) — <c>argument-1 argument-2 [LAST] [[START AFTER] argument-3] [ANYCASE]</c>
    /// (§2023:15.37.2). The phrase words arrive as bare-word arguments (<see cref="IntrinsicArgumentBinder.KeywordWordOf"/>): LAST selects the
    /// last occurrence (rule 1); ANYCASE folds case (rule 4); START/AFTER are the optional argument-3 introducer
    /// (noise — argument-3's mere presence selects the skip form, rule 2). The operand arguments are argument-1
    /// (the haystack), argument-2 (the needle), and the optional integer argument-3 (the number of matches to
    /// ignore). The two flags ride on <see cref="BoundIntrinsicCall.FindLast"/> /
    /// <see cref="BoundIntrinsicCall.Anycase"/>; argument-3 (if given) is the third operand.</summary>
    internal BoundExpr BindFindString(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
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
            switch (arguments.KeywordWordOf(a))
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
            operands.Add(arguments.BindArgOperand(a, sig));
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
        return tail.PhraseCall(sig, operands) with { FindLast = last, Anycase = anycase };
    }
}
