// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The GOBACK statement (ISO §2023:14.9.18): the phrases of every GOBACK, and the activation return of one that is in no
/// method.</summary>
internal sealed class GobackBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind <c>GOBACK [RETURNING x]</c> (ISO §2023:14.9.18). GOBACK itself was introduced by ISO/IEC
    /// 1989:2002, so at <c>--std 85</c> it is rejected with a targeted diagnostic (COBOL-85 programs use STOP RUN /
    /// EXIT PROGRAM). The 2023 WITH ERROR/NORMAL STATUS phrase (§2023:14.9.18.2) parses through the shared
    /// <c>statusPhrase</c> rule and is introduction-gated by the version-conformance pass (GobackStatus2023); it is
    /// decoded and screened by the shared STOP+GOBACK termination-status slice (<see cref="DecodeGobackPhrases"/>),
    /// before the program/method fork.</summary>
    public BoundStatement BindGoback(Core.GobackStatementContext g)
    {
        // §2023:14.9.18.3 SR1, asked before the program/method fork because the rule has no such qualifier: through
        // the one asker that also serves EXIT's §2023:14.9.14.3 SR2. The run-time twin, §2023:14.9.18.4
        // GR6's "executed within the RANGE of" a global declarative, is legal source and is raised by the emitted code
        // (TerminationNodes.Goback) as EC-FLOW-GLOBAL-GOBACK; this screen must not try to approximate it.
        if (PlacementRules.RefusedInGlobalDeclarative(ctx, EcRaiseSite.Goback)) return BoundRejected.Reported(ctx.Edition);
        var p = DecodeGobackPhrases(g);
        // goback-bare-2002 / goback-returning-2002: the version-conformance pass owns both edition gates.
        if (BindReturned(p.Returning, "GOBACK RETURNING", ImplicitMovePhrase.GobackReturning) is not { } returned) return BoundRejected.Reported(ctx.Edition);
        var (source, returningMove) = returned;
        if (host.InMethod) return host.MethodReturn.OoBindMethodGoback(p, returningMove);   // §2023:14.9.18.4 GR4: a METHOD return, never an activation return
        // GOBACK … WITH {NORMAL|ERROR} STATUS [value] (§2023:14.9.18.2, COBOL-2023, 2023-gated in the pass). The emit passes
        // the decoded status to the OS only in a main program (§2023:14.9.18.4 GR3/GR10, a called-program status is inert).
        // The STATUS travels with every shape of the statement: §2023:14.9.18.2's bracket carries choice
        // indicators, so RAISING and the status phrase may both be written, and the RAISING arm builds its node
        // with p.Status: without it `GOBACK RAISING EXCEPTION x WITH ERROR STATUS 3` would compile clean and exit 0 in a main
        // program (GR3 ignores RAISING there; GR10 still hands the status to the OS).
        // A RETURNING source with no header RETURNING item to move into is the extension's exit status (see
        // TerminationStatusBinder.ReturningAsStatus); a written status phrase is the standard's and wins over it.
        var status = p.Status;
        if (status is null && source is not null && returningMove is null)
            status = host.TerminationStatus.ReturningAsStatus(source, ImplicitMovePhrase.GobackReturning);
        if (p.Raising is { } raising)
            return host.Raising.EcBindRaising(raising, g.Start.Line, ctx.Enclosing.SourceElement is SourceElementKind.FunctionDefinition or SourceElementKind.FunctionPrototype
                    ? EcRaiseSite.GobackInFunction : EcRaiseSite.Goback) is { } r
                ? new BoundGoback(source, r, status) { ReturningMove = returningMove }
                : BoundRejected.Reported(ctx.Edition);
        return new BoundGoback(source, null, status) { ReturningMove = returningMove };
    }

    /// <summary>The value the RETURNING / GIVING extension of <paramref name="statement"/>, a GOBACK or an EXIT PROGRAM, returns: x is moved into the procedure-division RETURNING
    /// item, then the element returns (§2023:14.9.18.4 GR2, the activation result). The operand is the one the MOVE statement would send, and the move into the program's
    /// RETURNING item, or the method's (GR4), is built at bind time, not by the emitter, so every bind-time MOVE screen and storage fact sees it. No source where the phrase is
    /// not written, no move where the header has no RETURNING item, and null having reported.</summary>
    private (BoundOperand? Source, BoundMove? Move)? BindReturned(Core.SendingOperandContext? written, string statement, ImplicitMovePhrase phrase)
    {
        if (written is null) return (null, null);
        var source = host.TerminationStatus.ReturnedOperand(written, statement);
        if (source is BoundOperandError) return null;
        return (source, (host.InMethod ? ctx.CurrentMethodScope?.Returning : ctx.Data.Linkage.Returning) is { } item && ctx.Refs.Places.ResolveItem(item) is { } receiver
            ? host.Move.BindMoveOf(source, [receiver], phrase) : null);
    }

    /// <summary>EXIT PROGRAM [RETURNING x] [RAISING …] (ISO §2023:14.9.14.2 Format 2), once the statement may stand where it does. The RETURNING / GIVING phrase is the
    /// nonstandard extension <c>ExtensionIds.ExitProgramReturning</c>, and its value goes where GOBACK's does (<see cref="BindGoback"/>).</summary>
    public BoundStatement BindExitProgram(Core.ExitStatementContext e)
    {
        if (e.sendingOperand() is not null) ctx.Edition.Extension(ExtensionIds.ExitProgramReturning, "EXIT PROGRAM RETURNING");
        if (BindReturned(e.sendingOperand(), "EXIT PROGRAM RETURNING", ImplicitMovePhrase.ExitProgramReturning) is not { } returned) return BoundRejected.Reported(ctx.Edition);
        var (source, move) = returned;
        var returnCode = source is not null && move is null ? host.TerminationStatus.ReturningAsStatus(source, ImplicitMovePhrase.ExitProgramReturning) : null;
        BoundRaising? raised = null;
        if (e.raisingPhrase() is { } raising && (raised = host.Raising.EcBindRaising(raising, e.Start.Line, EcRaiseSite.Exit("EXIT PROGRAM"))) is null)
            return BoundRejected.Reported(ctx.Edition);
        return new BoundExitProgram(raised) { ReturningSource = source, ReturningMove = move, ReturnCode = returnCode };
    }

    /// <summary><b>The one decode of every phrase §2023:14.9.18.2's general format gives GOBACK</b>, run before the
    /// program/method fork so no arm can be reached without it.
    /// <para>Why it is a decode and not two binders. A fork that handed the whole
    /// <c>GobackStatementContext</c> to <c>MethodReturnBinder.OoBindMethodGoback</c> would re-decide which phrases
    /// exist, and could read only <c>sendingOperand()</c> and <c>raisingPhrase()</c>. The 2023 status phrase would
    /// then be discarded in silence on the method arm: §2023:14.9.18.3 SR6/SR7/SR8 would never run there, and neither would
    /// the COBOL-2023 introduction gate (<c>GOBACK WITH ERROR STATUS ""</c> inside a method would compile
    /// and run clean at 2023, and <c>… STATUS 1.5</c> at 2014). With the decode here and the method arm
    /// taking <see cref="GobackPhrases"/> instead of the parse node, an arm cannot read past a phrase it does
    /// not know about.</para>
    /// <para>The STATUS phrase is decoded to its bound form because its screen is context-free: §2023:14.9.18.3's
    /// syntax rules carry no "in a main program" qualifier (only General rules 7-10 do), so SR6/SR7/SR8 are owed
    /// by a method's GOBACK exactly as by a program's. RAISING stays a parse context: what the two
    /// arms do with it genuinely differs (§2023:14.9.18.4 GR2's activation result vs GR4's method return).</para></summary>
    /// <remarks>The tail is a list because §2023:14.9.18.2's bracket carries choice indicators:
    /// both phrases may be written, in either order, each once. The grammar says zero-or-more-any-order with a
    /// <c>*</c>; §2023:5.2.6.4's "only once" half is read here, through the shared
    /// <see cref="ChoiceIndicators.AtMostOnce"/>, not as a hand-written "if both, error", so the next figure
    /// with choice indicators inherits it.</remarks>
    private GobackPhrases DecodeGobackPhrases(Core.GobackStatementContext g)
    {
        // §2023:14.9.18.2's general format has no RETURNING/GIVING phrase (the grammar's own note), so
        // writing one is a nonstandard extension (ISO §2023:4.2.10), named here (the one decode both the
        // program and the method arm read) and not at either arm.
        if (g.sendingOperand() is not null) ctx.Edition.Extension(ExtensionIds.GobackReturning, "GOBACK RETURNING");
        return new(g.sendingOperand(),
            ChoiceIndicators.AtMostOnce(ctx.Edition, g.raisingPhrase(), "GOBACK", "the RAISING phrase", "14.9.18.2", clause2014: "14.9.17.1", clause2002: "14.8.17.1", clause1985: null, ConstructRegistry.Row(Constructs.StatementRaising2002)),
            host.TerminationStatus.BindTerminationStatus(
                ChoiceIndicators.AtMostOnce(ctx.Edition, g.statusPhrase(), "GOBACK", "the status phrase", "14.9.18.2", clause2014: null, clause2002: null, clause1985: null, ConstructRegistry.Row(Constructs.GobackStatus2023))));
    }

    /// <summary>The phrases of one <c>gobackStatement</c>, decoded once by <see cref="DecodeGobackPhrases"/> and
    /// consumed by both arms of the §2023:14.9.18.4 GR2/GR4 fork, the activation return (<see cref="BindGoback"/>)
    /// and the method return (<c>MethodReturnBinder.OoBindMethodGoback</c>).</summary>
    /// <param name="Returning">RETURNING/GIVING identifier or literal (§2023:14.9.18.4 GR2's activation result), the only
    /// direct <c>sendingOperand</c> child of the rule; the RAISING tail nests its own. <see cref="BindGoback"/> binds it for both arms.</param>
    /// <param name="Raising">The RAISING phrase (§2023:14.9.18.3 SR2-SR5), unbound: the program arm binds it through
    /// <c>RaisingBinder.EcBindRaising</c> and the method arm through <c>MethodReturnBinder.OoBindMethodRaising</c>.</param>
    /// <param name="Status">The 2023 status phrase, already screened by §2023:14.9.18.3 SR6/SR7/SR8 (the shared
    /// <c>TerminationStatusBinder.BindTerminationStatus</c>), or null when the phrase is absent.</param>
    internal readonly record struct GobackPhrases(
        Core.SendingOperandContext? Returning,
        Core.RaisingPhraseContext? Raising,
        TerminationStatus? Status);
}
