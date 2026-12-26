// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Cst;

/// <summary>The GOBACK statement (ISO §2023:14.9.18): the phrases of every GOBACK, and the activation return of one that is in no
/// method.</summary>
internal sealed class GobackBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind <c>GOBACK [RETURNING x]</c> (ISO §2023:14.9.18). GOBACK itself was introduced by ISO/IEC
    /// 1989:2002 — at <c>--std 85</c> it is rejected with a targeted diagnostic (the G1 lacks-it obligation;
    /// COBOL-85 programs use STOP RUN / EXIT PROGRAM). The 2023 WITH ERROR/NORMAL STATUS phrase (§2023:14.9.18.2,
    /// VERSION_CHANGE_REFERENCE row 75) parses through the shared <c>statusPhrase</c> rule and is introduction-
    /// gated by the VersionConformancePass (GobackStatus2023); it is decoded and screened by the shared
    /// STOP+GOBACK termination-status slice (<see cref="DecodeGobackPhrases"/>), before the program/method fork.</summary>
    public BoundStatement BindGoback(Core.GobackStatementContext g)
    {
        // §2023:14.9.18.3 SR1, asked BEFORE the program/method fork because the rule has no such qualifier — through
        // the ONE asker that also serves EXIT's §2023:14.9.14.3 SR2. The run-time twin, §2023:14.9.18.4
        // GR6's "executed within the RANGE of" a global declarative, is LEGAL source and is raised by
        // CallEmitter.EmitGoback as EC-FLOW-GLOBAL-GOBACK; this screen must not try to approximate it.
        if (PlacementRules.RefusedInGlobalDeclarative(ctx, EcRaiseSite.Goback)) return BoundRejected.Reported(ctx.Edition);
        var p = DecodeGobackPhrases(g);
        if (host.InMethod) return host.MethodReturn.OoBindMethodGoback(p);   // §2023:14.9.18.4 GR4 — a METHOD return, never an activation return (D8)
        // goback-bare-2002 / goback-returning-2002: the VersionConformancePass owns both edition gates
        // (Exec Step E folded the bare-GOBACK 0880; the RETURNING 0900 subsumption lives in its parse arm).
        BoundOperand? source = null;
        if (p.Returning is { } dref)
        {
            // GOBACK RETURNING x ≡ move x into the procedure-division RETURNING item, then return (§2023:14.9.18.4 GR2
            // — the activation result; the grammar already 2002-gates the phrase). A counter register is a sending operand with
            // no place: the operand the MOVE statement would send.
            if (dref.Register() != SpecialRegister.None) source = host.Operand.FieldOperand(dref);
            else if (host.Operand.ResolveSending(dref) is var gr && gr.Place is not { } rp) return gr.Refusal(ctx.Edition);
            else source = new BoundFieldOperand(rp);
        }
        // ⛔ The RETURNING move is BOUND here — into the program's procedure-division RETURNING
        // item, the same item ProgramEmitter hands the activation result from. It is built here, before
        // every bind-time MOVE screen and storage fact runs, not by CallEmitter.EmitGoback.
        BoundMove? returningMove = source is not null && ctx.Data.Linkage.Returning is { } retItem
                                   && ctx.Refs.Places.ResolveItem(retItem) is { } retPlace
            ? host.Move.BindMoveOf(source, [retPlace], ImplicitMovePhrase.GobackReturning)
            : null;
        // GOBACK … WITH {NORMAL|ERROR} STATUS [value] (§2023:14.9.18.2, COBOL-2023, 2023-gated in the pass). The emit passes
        // the decoded status to the OS only in a MAIN program (§2023:14.9.18.4 GR3/GR10 — a called-program status is inert).
        // ⛔ THE STATUS TRAVELS WITH EVERY SHAPE OF THE STATEMENT: §2023:14.9.18.2's bracket carries CHOICE
        // INDICATORS, so RAISING and the status phrase may both be written — and the RAISING arm builds its node
        // with p.Status: without it `GOBACK RAISING EXCEPTION x WITH ERROR STATUS 3` would compile clean and exit 0 in a main
        // program (GR3 ignores RAISING there; GR10 still hands the status to the OS).
        // A RETURNING source with no header RETURNING item to move into is the extension's exit status (see
        // TerminationStatusBinder.ReturningAsStatus); a written status phrase is the standard's and wins over it.
        var status = p.Status;
        if (status is null && source is not null && returningMove is null)
            status = host.TerminationStatus.ReturningAsStatus(source);
        if (p.Raising is { } raising)
            return host.Raising.EcBindRaising(raising, g.Start.Line, EcRaiseSite.Goback) is { } r
                ? new BoundGoback(source, r, status) { ReturningMove = returningMove }
                : new BoundUnsupported("GOBACK RAISING identifier (the exception-object form of the RAISING phrase — the OO wave)");
        return new BoundGoback(source, null, status) { ReturningMove = returningMove };
    }

    /// <summary>⛔ <b>THE ONE DECODE of every phrase §2023:14.9.18.2's general format gives GOBACK</b>, run BEFORE the
    /// program/method fork so no arm can be reached without it.
    /// <para>WHY IT IS A DECODE AND NOT TWO BINDERS. A fork that hands the whole
    /// <c>GobackStatementContext</c> to <c>MethodReturnBinder.OoBindMethodGoback</c> would RE-DECIDE which phrases
    /// exist — and read only <c>dataReference()</c> and <c>raisingPhrase()</c>. The 2023 status phrase would
    /// therefore be discarded in silence on the method arm: §2023:14.9.18.3 SR6/SR7/SR8 would never run there, and neither would
    /// the COBOL-2023 introduction gate (<c>GOBACK WITH ERROR STATUS ""</c> inside a method would compile
    /// and run clean at 2023, and <c>… STATUS 1.5</c> at 2014). That is the two-arm dispatch shape: a phrase is
    /// added to the ONE grammar rule and only one consumer learns of it. With the decode here and the method arm
    /// taking <see cref="GobackPhrases"/> instead of the parse node, an arm CANNOT read past a phrase it does
    /// not know about — <c>GobackPhraseDecodeDriftTests</c> holds both halves of that true.</para>
    /// <para>The STATUS phrase is decoded to its bound form because its screen is CONTEXT-FREE: §2023:14.9.18.3's
    /// syntax rules carry no "in a main program" qualifier (only General rules 7–10 do), so SR6/SR7/SR8 are owed
    /// by a method's GOBACK exactly as by a program's. RETURNING and RAISING stay parse contexts: what the two
    /// arms DO with them genuinely differs (§2023:14.9.18.4 GR2's activation result vs GR4's method return).</para></summary>
    /// <remarks>⛔ THE TAIL IS A LIST because §2023:14.9.18.2's bracket carries CHOICE INDICATORS:
    /// both phrases may be written, in either order, each once. The grammar says zero-or-more-any-order with a
    /// <c>*</c>; §2023:5.2.6.4's "only once" half is read HERE, through the shared
    /// <see cref="ChoiceIndicators.AtMostOnce"/> — not as a hand-written "if both, error", so the next figure
    /// with choice indicators inherits it.</remarks>
    private GobackPhrases DecodeGobackPhrases(Core.GobackStatementContext g)
    {
        // ⛔ §2023:14.9.18.2's general format has no RETURNING/GIVING phrase (the grammar's own note), so
        // writing one is a nonstandard extension (ISO §2023:4.2.10), named here — the ONE decode both the
        // program and the method arm read — and not at either arm.
        if (g.dataReference() is not null) ctx.Edition.Extension(ExtensionIds.GobackReturning, "GOBACK RETURNING");
        return new(g.dataReference(),
            ChoiceIndicators.AtMostOnce(ctx.Edition, g.raisingPhrase(), "GOBACK", "the RAISING phrase", "14.9.18.2", clause2014: "14.9.17.1", clause2002: "14.8.17.1", clause1985: null, ConstructRegistry.Row(Constructs.StatementRaising2002)),
            host.TerminationStatus.BindTerminationStatus(
                ChoiceIndicators.AtMostOnce(ctx.Edition, g.statusPhrase(), "GOBACK", "the status phrase", "14.9.18.2", clause2014: null, clause2002: null, clause1985: null, ConstructRegistry.Row(Constructs.GobackStatus2023))));
    }

    /// <summary>The phrases of ONE <c>gobackStatement</c>, decoded once by <see cref="DecodeGobackPhrases"/> and
    /// consumed by both arms of the §2023:14.9.18.4 GR2/GR4 fork — the activation return (<see cref="BindGoback"/>)
    /// and the method return (<c>MethodReturnBinder.OoBindMethodGoback</c>).</summary>
    /// <param name="Returning">RETURNING/GIVING identifier-1 (§2023:14.9.18.4 GR2's activation result) — the only
    /// direct <c>dataReference</c> child of the rule; the RAISING tail nests its own.</param>
    /// <param name="Raising">The RAISING phrase (§2023:14.9.18.3 SR2–SR5), unbound: the program arm binds it through
    /// <c>RaisingBinder.EcBindRaising</c> and the method arm through <c>MethodReturnBinder.OoBindMethodRaising</c>.</param>
    /// <param name="Status">The 2023 status phrase, ALREADY SCREENED by §2023:14.9.18.3 SR6/SR7/SR8 (the shared
    /// <c>TerminationStatusBinder.BindTerminationStatus</c>), or null when the phrase is absent.</param>
    internal readonly record struct GobackPhrases(
        Core.DataReferenceContext? Returning,
        Core.RaisingPhraseContext? Raising,
        TerminationStatus? Status);
}
