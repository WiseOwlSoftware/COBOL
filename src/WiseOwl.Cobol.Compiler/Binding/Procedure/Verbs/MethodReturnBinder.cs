// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The statements that return from a method: GOBACK (ISO §2023:14.9.18.4 GR4) and, before COBOL-2023, EXIT METHOD.</summary>
internal sealed class MethodReturnBinder(BinderContext ctx, StatementBindContext host)
{
    // ── Method-context control flow ──────────────────────────────────────────────────────────

    /// <summary>GOBACK inside a METHOD (§2023:14.9.18.4 GR4): terminate the METHOD, control back to the INVOKE site.
    /// The RETURNING-item delivery is the method entry's job; the RETURNING phrase of the GOBACK, this compiler's extension
    /// (docs/conformance/3.2/goback-returning.md), moves its operand into that item first (<paramref name="returning"/>), as it does in a program.
    /// <para>It takes the decoded phrases, never the parse node: <c>GobackBinder.DecodeGobackPhrases</c> reads the
    /// statement once, before the §2023:14.9.18.4 GR2/GR4 fork, so this arm cannot be reached without every phrase
    /// having been decoded and screened.</para>
    /// <para>The status phrase is screened and then inert, and that is the standard's own division: §2023:14.9.18.3's
    /// syntax rules carry no context qualifier, while every general rule that gives the phrase an effect
    /// (GR7, GR8, GR9 and GR10) opens "If the GOBACK … is executing in a main program". A method is never a main
    /// program, so there is no operating-system indication for this return to carry and nothing to put on
    /// <see cref="BoundMethodReturn"/>; the phrase's whole force in a method is its syntax rules, which
    /// <c>GobackBinder.GobackPhrases.Status</c> has already applied.</para></summary>
    /// <param name="p">The statement's phrases.</param>
    /// <param name="returning">The move of the RETURNING phrase's operand into the method's RETURNING item, or null when the phrase is not written or the method has no such
    /// item (its value then has nowhere to go, as in a called program).</param>
    public BoundStatement OoBindMethodGoback(in GobackBinder.GobackPhrases p, BoundMove? returning)
    {
        var goback = new BoundMethodReturn(OoBindMethodRaising(p.Raising, EcRaiseSite.GobackInMethod));
        return returning is null ? goback : new BoundSequence([returning, goback]);
    }

    /// <summary>Bind a method-context RAISING phrase (§2023:14.9.18.4 GR1b, staged before the MethodReturn
    /// throw; the INVOKE site picks up). The <see cref="EcRaiseSite"/> carries which of the two statements this
    /// is (GOBACK §2023:14.9.18.3 / EXIT METHOD §2023:14.9.14.3).
    /// <para>This arm does not decide the last phrase's placement. Refusing
    /// <c>RAISING LAST</c> unconditionally inside a method would quote §2023:14.9.18.3 SR5's two
    /// admitted positions and then reject source sitting in one of them: a WHEN phrase of an exception-
    /// checking PERFORM, which a method body may contain. SR5 has no method qualifier, so the method arm
    /// asks the same <c>PlacementRules.RefusedRaisingLastHere</c> screen the program arm asks, inside the shared
    /// <c>RaisingBinder.EcBindRaising</c>; a method's own declaratives are the other position it admits.</para></summary>
    private BoundRaising? OoBindMethodRaising(Core.RaisingPhraseContext? raising, EcRaiseSite site) =>
        raising is null ? null : host.Raising.EcBindRaising(raising, raising.Start.Line, site);

    /// <summary>EXIT METHOD (pre-2023 editions, removed by 2023, Annex E.2; the <c>exit-method-window</c>
    /// registry row already flags 0900/0902 at the window edges): inside a method it is the method-return
    /// synonym (≡ the §2023:14.9.18.4 GR4 GOBACK); outside one it violates its placement rule.</summary>
    public BoundStatement OoBindExitMethod(Core.ExitStatementContext e)
    {
        // The pre-2023 METHOD format's placement rule, through the one bind-position probe the other EXIT
        // formats ask: §2023:14.2.2 SR10's source-element kind.
        if (ctx.Enclosing.SourceElement is not SourceElementKind.MethodDefinition)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticArms.ExitStatementPlacement.ExitMethodMaySpecifiedOnlyMethod);
        }
        // §2002:14.8.13.2 SR2: a flat prohibition over every EXIT format.
        if (PlacementRules.RefusedInGlobalDeclarative(ctx, EcRaiseSite.Exit("EXIT METHOD")))
            return BoundRejected.Reported(ctx.Edition);
        return new BoundMethodReturn(OoBindMethodRaising(e.raisingPhrase(), EcRaiseSite.Exit("EXIT METHOD")));
    }
}
