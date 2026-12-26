// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>MODULE-NAME (§2023:15.65.2): the keyword that selects a runtime element.</summary>
internal sealed class ModuleNameBinder(BinderContext ctx, StatementBindContext host, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>MODULE-NAME (§2023:15.65) — one mandatory phrase keyword selecting a runtime element of the running
    /// COBOL hierarchy (§2023:15.65.2: ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL; <c>TOP-LEVEL</c> is one hyphenated
    /// word). The selector rides on <see cref="BoundIntrinsicCall.ModuleNameKeyword"/>; the value resolves at
    /// runtime from the module call-name stack (<c>CobolModule</c>). NESTED requires a contained program
    /// (§2023:15.65.3 argument rule 1) — a compile-time conformance check.</summary>
    internal BoundExpr BindModuleName(IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        ModuleNameKeyword? kind = null;
        foreach (var a in argCtxs)
        {
            using var _ = ctx.Edition.At(a);
            // The one binding of the written keyword to the type the runtime switches on.
            ModuleNameKeyword? k = arguments.KeywordWordOf(a) switch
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
        return tail.PhraseCall(sig, []) with { ModuleNameKeyword = keyword };
    }
}
