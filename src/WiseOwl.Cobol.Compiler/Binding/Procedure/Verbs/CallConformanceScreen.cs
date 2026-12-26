// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>A CALL's operands against the signature of the callee, where it is known at bind time (ISO §2023:14.9.4.3 SR19, SR21, SR24, SR25;
/// §2023:14.8.2, §2023:14.8.3): from the containment table of AS NESTED, or from the definition a program prototype names.</summary>
internal sealed class CallConformanceScreen(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Check the arguments against the formal parameters, and record on each the formal it corresponds to.</summary>
    internal void CheckArguments(Core.CallStatementContext call, CallTarget target, List<BoundCallArg> args)
    {
        if (target.Formals is not { } calleeFormals) return;
        // §2023:14.9.4.3 SR25 is the rule that imports §2023:14.8.2 into a Format-2 CALL (the function-identifier's twin is
        // §2023:8.4.3.2.3 SR13 — UdfBinder).
        var conformanceSite = new ActivationSite(target.Where, CallSyntaxRules.Clause(ctx.Edition.Edition, 25), DiagnosticCatalog.CallArgumentConformance);
        // §2023:14.8.2.1 + §2023:14.9.4.3 SR24: with the Format-2 callee's
        // formals known at BIND time — from the AS NESTED containment table or from the program prototype's
        // §2023:12.3.8.4 GR10a definition — the argument COUNT (equality, except trailing OPTIONAL formals omitted)
        // and each written OMITTED's OPTIONAL correspondence are compile-time checks — the design doc's "or
        // diagnostic" lane; the dynamic Format-1 count check (EC-PROGRAM-ARG-MISMATCH) happens at activation.
        if (host.Params.CountViolated(calleeFormals, args.Count, f => f.Optional))
            ctx.Edition.Error(DiagnosticCatalog.CallArgumentCount,
                $"{target.Where} supplies {args.Count} argument(s) where the program declares "
                + $"{calleeFormals.Count} formal parameter(s); {EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ArgumentCount)} requires the counts to be "
                + "equal, except for trailing formal parameters declared OPTIONAL and omitted");
        var written = call.callUsingPhrase()?.callArgument() ?? [];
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
            using var atWritten = ctx.Edition.At((Antlr4.Runtime.ParserRuleContext?)written[i].expressionArgument() ?? written[i]);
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

    /// <summary>Check the RETURNING item, or its absence, against the callee's returning item.</summary>
    internal void CheckReturning(Core.CallStatementContext call, CallTarget target, Place? returning)
    {
        if (target.Callee is not { } calleeSig) return;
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
        using var atReturning = ctx.Edition.At(calleeSig.Returning is null ? call.callReturningPhrase() : call.callReturningPhrase()?.receivingIdentifier());
        if ((returning is null) != (calleeSig.Returning is null) && (host.Params.ChecksConformance || returning is not null))   // a RETURNING item the callee does not declare has nothing to deliver from: asked whatever the suboption says (INTERPROGRAM_DESIGN D9)
            ctx.Edition.Error(DiagnosticCatalog.CallReturningConformance,
                returning is null
                    ? $"{target.Where}: the activated program's procedure division header declares "
                      + $"RETURNING '{calleeSig.Returning!.DisplayName}' but the CALL statement specifies no "
                      + $"RETURNING item ({ReturningGeneral} — one shall be specified if and only if the "
                      + "activated element specifies one)"
                    : $"{target.Where} specifies a RETURNING item but the activated program's procedure "
                      + $"division header declares none ({ReturningGeneral})");
        else if (returning is { } rr && calleeSig.Returning is { } cr
                 && (host.Params.ReturningConformanceReason(cr, rr)
                     ?? ParameterConformance.ReturningCarrierResidue(cr, rr, ctx.Edition.Edition)) is { } rwhy)
            ctx.Edition.Error(DiagnosticCatalog.CallReturningConformance,
                $"{target.Where} RETURNING '{rr.Item.DisplayName}' does not conform to the activated "
                + $"program's returning item '{cr.DisplayName}': {rwhy} ({EditionInfo.Designated(CallSyntaxRules.Conformance(ctx.Edition.Edition, returning: true))} via {CallSyntaxRules.Clause(ctx.Edition.Edition, 25)})");
    }

    /// <summary>The general rule of the returning-item conformance clause, "A returning item shall be specified in the activating
    /// statement if and only if a returning item is specified in the procedure division header of the activated element", as the
    /// edition in force numbers it: §2023:14.8.3.1, §2014:14.8.2, §2002:14.7.2.</summary>
    private string ReturningGeneral => EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ReturningGeneral);
}
