// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

/// <summary>The CALL / CANCEL / GOBACK / EXIT PROGRAM verb emitter (P7 Step 9m, BATCH-3a — a real collaborator
/// over the per-unit <see cref="EmitContext"/>; ISO §2023:14.9.4 / §2023:14.9.5 / §2023:14.9.14 / §2023:14.9.18): the activation
/// call with its BY REFERENCE/CONTENT/VALUE carriers, the EC-PROGRAM catch + RAISING propagation pickup, and
/// the ONE CALL-boundary string-carrier trio (<see cref="CallPlaceIsString"/>/<see cref="CallStringRead"/>/
/// <see cref="CallStringWrite"/>) Report Writer and the program-class emission reuse.</summary>
internal sealed class CallEmitter(EmitContext ctx, NumericRenderer num, EcState ecState,
    EcEmitter ec, MoveEmitter move, MovedRecordBuilder records, DispatchState dispatch, PtrEmitter ptr, ReceiverBracketEmitter brackets, IStatementSink statements, DebugTriggerEmitter debug)
{
    internal static string CallBool(bool b) => b ? "true" : "false";

    // ── Statement emitters: CALL / CANCEL / GOBACK ──────────────────────────────────────────────────────────

    /// <summary>Emit one CALL (ISO §2023:14.9.4.4). With no exception phrase, a CALL failure (not found / recursive
    /// re-entry) propagates and terminates the run unit loudly (the 85 abnormal-termination surface; the
    /// EC-PROGRAM model is the §11 subsystem). With a phrase, the failure runs the ON imperative and control
    /// falls to the end of the CALL (GR3h); NOT ON runs only on a successful return (GR3i).</summary>
    public bool EmitCall(BoundCallProgram c)
    {
        var w = ctx.Writer;
        // §2023:14.9.4.4 GR3a (kb/Work PB133 wave B): "item identification is done for identifier-3 at the
        // beginning of the execution of the CALL statement" — and 14.2.3 GR8 fixes each BY REFERENCE
        // argument's STORAGE AREA at the same point. The aliasing carriers re-render their subscript and
        // ref-mod expressions on every access, so a callee that reaches the caller's index item through
        // another BY REFERENCE argument could re-aim them mid-call; each variable index is hoisted into a
        // statement-local evaluated here, once.
        c = HoistOnceOnlyIdentification(c);
        // §2023:14.9.4.4 GR12 + GR3a (kb/Work PB5623): RETURNING identifier-3 is an ordinary reference, not an argument, so when it is
        // (part of) a formal parameter whose argument was omitted the reference raises EC-PROGRAM-ARG-OMITTED right here, in this
        // CALL's own checking scope; the activated program's delivery of the result is outside it.
        if (c.Returning is { } returned && PlaceRenderer.RootGuard(returned) is { } omittedGuard)
            w.Line(PlaceRenderer.OmittedReferenceRaise(omittedGuard));
        // ⛔ kb/Work PB2078: the same identification for an object-property receiver -- its object, and the GET of a BY
        // REFERENCE argument -- here; its SET runs at the return (Settle below), before either EXCEPTION phrase reads it.
        var receivers = BoundCallProgram.Receivers(c.Args, c.Returning).ToList();
        brackets.Identify(receivers);
        // An EC-active group's CALL site consumes a callee-staged RAISING propagation itself (the pickup below
        // runs the §2023:14.9.49 F3 selection and honors RESUME); an EC-free site emits none, and the staging — which
        // names THIS activation (kb/Work PB892 Arm B) — is then never raised anywhere (§2023:14.9.18.4 GR1b).
        // §2023:14.9.4.4 GR3d's ACTIVATING half (kb/Work PB133 wave C2b): this statement's TURN state.
        string invocation = InvocationText(c,
            argMismatchChecking: EnabledProgramNames().Contains("EC-PROGRAM-ARG-MISMATCH"));

        var ecProg = EnabledProgramNames();
        // The ACTIVATING half of §2023:14.8.4.1's both-elements rule is NOT emitted here: this CALL statement's enabled
        // EC-EXTERNAL-* names are statement-guard checking flags (EcEmitter.FatalAmbientGates), and the activation
        // boundary (ProgramTable.CallProgram) reads them before the activated element's checking scope opens — the
        // ONE handshake the CALL, a function activation and an INVOKE's method activation share (kb/Work PB1138).
        // ── §2023:14.9.4.4 GR3h/GR3i: the CALL statement's exception partition (kb/Work PB233) ────────────────────
        // ON EXCEPTION is the ONLY phrase that diverts a failed activation. GR3h item 1 names it explicitly,
        // and §2023:14.6.13.1.3 #1 admits only "a conditional phrase WITHOUT the NOT phrase" — so a CALL written
        // with only NOT ON EXCEPTION behaves exactly like a CALL with no phrase at all (item 2 or item 3
        // governs). Keying the catch on "either phrase" let a NOT-ON-only CALL SWALLOW a failed activation.
        bool hasOn = c.OnException is not null;
        bool hasPhrase = hasOn || c.NotOnException is not null;
        var ecOther = EnabledOtherCallNames();
        if (!hasOn && ecProg.Count == 0 && ecOther.Count == 0)
        {
            // Nothing catches: the condition leaves the statement and takes §2023:14.6.13.1 (item 3 → #8, this
            // implementation's loud abnormal termination). A NOT ON phrase can only be reached by a normal
            // return, so it needs no guard here — GR3i.
            w.Line(invocation);
            brackets.Settle(receivers);
            string? propagatedBare = EmitActivationReturned(c, reportRaised: c.NotOnException is not null);
            if (c.NotOnException is { } notBare)
                ConditionalPhrase.EmitNot(w, statements, notBare, NotOnException(callErr: null, propagatedBare));
            return false;
        }
        int id = ctx.Names.NextCall();
        if (hasPhrase) w.Line($"bool __callErr{id} = false;");
        // ⛔ A RECEIVING PROPERTY'S SET RUNS OUTSIDE THE ACTIVATION'S EXCEPTION PARTITION (kb/Work PB2078, train 1039b review). The catch arms
        // below are §2023:14.9.4.4 GR3h's "program not successfully called"; a condition the SET method raises (its own failed
        // CALL, say) arises after a SUCCESSFUL call, which GR3i hands to 14.6.13.1, never to ON EXCEPTION. So the SET is
        // settled after the try, on a successful return only (a failed activation stored nothing).
        string? called = brackets.Settles(receivers) ? $"__callOk{id}" : null;
        if (called is not null) w.Line($"bool {called} = false;");
        using (w.Block("try"))
        {
            w.Line(invocation);
            if (called is not null) w.Line($"{called} = true;");
        }
        // The arms, in the ONE order that keeps each reachable (a narrower filter must precede a broader one):
        //   1. enabled EC-PROGRAM-*/EC-EXTERNAL-*  → status set, then the phrase (item 1) or the declaratives (item 2)
        //   2. enabled non-EC-PROGRAM carriers     → status set, then the declaratives ALWAYS (item 2, 2nd disjunct)
        //   3. UNenabled EC-PROGRAM-*/EC-EXTERNAL-* → the phrase only (item 1 carries no checking-enabled qualifier),
        //      with NO status set (§2023:14.6.13.1.1 sets an indicator only when checking is enabled).
        // Anything else — a name no arm claims, or ANY condition that escaped the CALLED program's execution —
        // falls through to §2023:14.6.13.1, because §2023:14.9.4.4 GR3i says that once the program "was successfully
        // called" the ON EXCEPTION phrase is ignored.
        string? flag = hasPhrase ? $"__callErr{id}" : null;
        if (ecProg.Count > 0) EmitCallEcCatch(ecProg, byPhrase: hasOn, flag);
        if (ecOther.Count > 0) EmitCallEcCatch(ecOther, byPhrase: false, flag);
        if (hasOn)
        {
            int pid = ctx.Names.NextEc();
            w.Line($"catch (CobolCallException __cp{pid}) when (!__cp{pid}.ControlTransferred "
                + $"&& {RuntimeApi.CallEcIsProgramOrExternalText($"__cp{pid}.EcName")}) {{ {flag} = true; }}"
                + "   // §2023:14.9.4.4 GR3h item 1 (checking not enabled → no status is set) / GR3i");
        }
        if (called is not null)
            using (w.Block($"if ({called})")) brackets.Settle(receivers);
        else
            brackets.Settle(receivers);   // nothing to close: marks an accessor-less bracket placed
        // §2023:14.9.4.4 GR3i's two outcomes of a SUCCESSFUL call are ALTERNATIVES (kb/Work PB606): "If an exception
        // condition is propagated from the called program, execution continues as specified in 14.6.13.1 …;
        // otherwise, control is transferred … to imperative-statement-2". So the propagation is picked up FIRST
        // — before either phrase body, which also keeps an activation inside a phrase body from consuming THIS
        // CALL's staging — and NOT ON EXCEPTION runs only when the pickup raised nothing. A failed activation
        // stages nothing, so the pickup is a no-op on the ON EXCEPTION path.
        string? propagated = EmitActivationReturned(c, reportRaised: c.NotOnException is not null);
        ConditionalPhrase.EmitPair(w, statements, $"__callErr{id}", c.OnException, c.NotOnException,
            NotOnException(callErr: $"__callErr{id}", propagated));
        return false;
    }

    /// <summary>The test of the CALL statement's NOT ON EXCEPTION arm (<see cref="ConditionalPhrase"/> renders it) — ISO §2023:14.9.4.4 GR3i: imperative-statement-2 runs only
    /// when the program was successfully called (<paramref name="callErr"/> is false, or null when nothing can
    /// fail the activation catchably) AND no exception condition was propagated from it
    /// (<paramref name="propagated"/>, the pickup's raised flag, or null when the group emits no pickup).
    /// §2023:14.6.13.1.4 GR3 says the same from the other side: a nonfatal condition whose declarative completes
    /// normally leaves "the imperative-statement in that phrase … not executed".</summary>
    private static NotPhraseCondition NotOnException(string? callErr, string? propagated) =>
        new(callErr is null ? null : $"!{callErr}", ComplementsPhrase: true, propagated is null ? null : $"!{propagated}",
            "§2023:14.9.4.4 GR3i — a successful call that propagated nothing");

    /// <summary>§2023:14.9.4.4 GR3a's once-only identification (kb/Work PB133 wave B; PB1123): "item identification is done
    /// for identifier-3 at the beginning of the execution of the CALL statement" and §2023:14.2.3 GR8 fixes each BY
    /// REFERENCE argument's storage area at the same point, so the ALIASING operands' places — each BY REFERENCE
    /// argument and the RETURNING identifier — have every run-time address fragment (subscript, reference-modifier
    /// position, ODO extent window) frozen into a statement-local by THE one mechanism,
    /// <see cref="PlaceIdentification"/>, shared with INSPECT, STRING, UNSTRING and INVOKE. The value operands
    /// (BY CONTENT / BY VALUE snapshots) already read once when the args array is built.</summary>
    private BoundCallProgram HoistOnceOnlyIdentification(BoundCallProgram c)
    {
        var hoist = PlaceIdentification.Hoister(ctx);
        var args = c.Args
            .Select(a => a.Mode == CobolPassMode.Reference && a.Place is { } p ? a with { Place = PlaceIdentification.Freeze(p, hoist) } : a)
            .ToList();
        var ret = c.Returning is { } rp ? PlaceIdentification.Freeze(rp, hoist) : c.Returning;
        return c with { Args = args, Returning = ret };
    }
    /// <summary>⛔ WHETHER THIS SITE DESCRIBES ITS OPERANDS FOR §2023:14.9.4.4 GR3d)'s RUN-TIME CONFORMANCE CHECK (kb/Work PB165,
    /// PB2103): it checks EC-PROGRAM-ARG-MISMATCH, and the element it activates is not a definition this compilation group
    /// compiles (<see cref="BoundCallProgram.CalleeCompiledHere"/> false — a dynamic Format-1 CALL, a program-prototype whose
    /// details §2023:12.3.8.4 GR10 b) or c) took from a prototype or the external repository, a GR11 b) / c) function, a
    /// pointer target), so the program actually activated may have been recompiled with another signature after the bind
    /// checked §2023:14.8.2 / §2023:14.8.3, or the bind had none to check (DESIGN-external-repository §4.2). Which ELEMENTARY rule applies — §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1 ("the same length") for "a program for which
    /// there is no program-specifier in the REPOSITORY paragraph of the activating element", rule 2 (the clause identity,
    /// or a COMPUTE / SET / MOVE) for a program there is one for — depends on which program the CALL reaches, which a CALL
    /// by data-name or through a program-pointer knows only at run time, so the site states the element's program-specifiers
    /// (<see cref="ProgramSpecifiersText"/>) and <c>ProgramTable.CallProgram</c> decides.</summary>
    private static bool DescribesOperands(BoundCallProgram c, bool argMismatchChecking) =>
        argMismatchChecking && !c.CalleeCompiledHere;

    /// <summary>⛔ WHETHER THIS SITE LEAVES §2023:14.2.3 GR9 / GR10's COMPUTE TO THE ACTIVATION BOUNDARY (kb/Work PB2549): it held no
    /// signature of the activated program (<see cref="BoundCallProgram.CalleeSignatureKnown"/> false, so no argument carries
    /// the <see cref="BoundCallArg.Formal"/> <see cref="LandedForFormal"/> lands into) and passes some argument BY CONTENT or
    /// BY VALUE. GR10 fills every BY VALUE record by "a COMPUTE statement without the ROUNDED phrase", and GR9 every BY
    /// CONTENT one whose program the activating element has a program-specifier for, or whose value is a COMPUTED numeric
    /// (<c>MoveSending.Computed</c>, kb/Work PB3969: a function's returned value has no representation for GR9's first regime
    /// to move "without conversion") — which program a CALL by data-name or
    /// through a program-pointer reaches is known only at run time — so the site states its program-specifiers and its
    /// EC-SIZE-TRUNCATION state, and <c>ProgramTable.CallProgram</c> lands each argument through the formal's registered
    /// carrier.</summary>
    private static bool LandsAtRunTime(BoundCallProgram c) =>
        !c.CalleeSignatureKnown && c.Args.Any(a => !a.Omitted && a.Mode is CobolPassMode.Content or CobolPassMode.Value);

    /// <summary>The <c>programSpecifiers:</c> argument of a site that held no signature of the activated program and
    /// describes its operands (<see cref="DescribesOperands"/>) or leaves its crossings to the activation boundary
    /// (<see cref="LandsAtRunTime"/>): the externalized names of the activating element's §2023:12.3.8.2 program-specifiers (its
    /// own and its containers', §2023:12.3.8.3). When the element writes none every program it can reach is on rule 1's lane, so
    /// a site with crossings to land states the EMPTY array (the runtime still lands its BY VALUE arguments, GR10, and its computed BY CONTENT ones, kb/Work PB3969) and one
    /// with none states nothing. A site that states nothing (null) has no argument for the runtime to land: it held the
    /// signature and landed every argument at compile time, or it passes every argument BY REFERENCE.</summary>
    private string ProgramSpecifiersText(bool landsAtRunTime) => ctx.Data.Configuration.ProgramSpecifierNames.Count > 0
        ? $", programSpecifiers: new string[] {{ {string.Join(", ", ctx.Data.Configuration.ProgramSpecifierNames.Select(CsLiteral))} }}"
        : landsAtRunTime ? ", programSpecifiers: global::System.Array.Empty<string>()" : "";

    /// <summary>The <c>CobolArg[]</c> expression of one bound call's arguments — the ONE argument-array text of
    /// <see cref="EmitCall"/>, which renders every activation, statement-position or operand (kb/Work PB892).</summary>
    private string ArgsArrayText(BoundCallProgram c, bool describeArguments)
    {
        if (c.Args.Count == 0) return "global::System.Array.Empty<CobolArg>()";
        bool landsAtRunTime = LandsAtRunTime(c);
        return $"new CobolArg[] {{ {string.Join(", ", c.Args.Select(a => ArgText(a, describeArguments, landsAtRunTime)))} }}";
    }

    /// <summary>⛔ THE ONE ACTIVATION-INVOCATION RENDERER — <see cref="EmitCall"/> renders every activation through it —
    /// statement-position and operand (kb/Work PB892) — so the three activation
    /// targets cannot be taught to one site and not the other (the two-arm dispatch, kb/Work PB847: the
    /// per-evaluation site read <c>c.LiteralName!</c> and had no pointer arm at all).
    /// <list type="bullet">
    ///   <item>a PROGRAM-POINTER CALL target (§2023:14.9.4.3 SR1; P10 Step 7) — <c>ProgramRegistry.CallPointer</c>;</item>
    ///   <item>a FUNCTION-POINTER function-identifier (§2023:8.4.3.2.4 GR4/GR6c) — <c>ProgramRegistry.CallFunctionPointer</c>,
    ///         whose NULL raise is EC-FUNCTION-PTR-NULL and whose locate miss is GR6b's EC-FUNCTION-NOT-FOUND;</item>
    ///   <item>a name — a literal, an identifier's value at CALL time (GR3b, read once per GR3a), or a
    ///         function-prototype's externalized name — <c>ProgramRegistry.CallProgram</c>.</item>
    /// </list>
    /// A pointer's carrier goes straight to the registry, never a name-string read.</summary>
    private string InvocationText(BoundCallProgram c, bool argMismatchChecking)
    {
        bool describe = DescribesOperands(c, argMismatchChecking);
        string head = $"{CsLiteral(ctx.Element.SelfPath)}, {ArgsArrayText(c, describe)}, "
            + $"{(c.Returning is { } rp ? ReturningArgText(rp, describe ? c.ReturningDescription : null) : "null")}";
        // ⛔ GR3d's activating half rides EVERY arm (kb/Work PB1040's sweep): the two pointer arms used to drop it, so
        // a CALL through a program-pointer or a function-pointer never raised the argument-count or RETURNING
        // mismatch that the same CALL by name did.
        bool landsAtRunTime = LandsAtRunTime(c);
        string site = (argMismatchChecking ? ", siteArgMismatchChecking: true" : "")
            + (describe || landsAtRunTime ? ProgramSpecifiersText(landsAtRunTime) : "")
            + (landsAtRunTime && ecState.SizeTruncationChecking ? ", siteSizeTruncationChecking: true" : "");
        if (c.IsPointerTarget && c.DynamicName is BoundFieldOperand pf)
            return c.IsFunction
                ? $"{RuntimeApi.Access.ProgramRegistryCallFunctionPointer}({PlaceRenderer.Read(pf.Place)}, {head}{site});"
                : $"{RuntimeApi.Access.ProgramRegistryCallPointer}({PlaceRenderer.Read(pf.Place)}, {head}{site}{SiteRulesText(pointer: true)});";
        string nameExpr = c.LiteralName is { } literal
            ? CsLiteral(literal)
            : RuntimeApi.ExternalizedNameInEdition(OperandText.AsString(c.DynamicName!, num),
                ctx.Data.DialectLevel);   // GR3b — the identifier's value at CALL time (GR3a: read once), formed in the edition's spelling (PB2991)
        return $"{RuntimeApi.Access.ProgramRegistryCallProgram}({nameExpr}, {head}"
            + $"{(c.IsFunction ? $", notFoundEc: \"{Editions.ExceptionNameRule.NameInEdition("EC-FUNCTION-NOT-FOUND", ctx.Data.DialectLevel)}\", asFunction: true" : SiteRulesText())}"   // §2023:8.4.3.2.4 GR6b; §2002:8.4.2.2.3 GR5 names EC-PROGRAM-NOT-FOUND
            + $"{site});";
    }

    /// <summary>⛔ THE RULES A CALL'S FAILED ACTIVATION CITES AT RUN TIME, AT THE EDITION THE CALL WAS COMPILED UNDER (kb/Work PB4950's
    /// decision; PB6712, PB6760): the activation boundary has no edition of its own, so the call site hands it the citation its
    /// edition chooses for each failure the boundary detects (the runtime's <c>CallSiteRules</c>), as <c>EditionInfo.CiteRule</c>
    /// prints it, and nothing where that is the text the run time already writes (COBOL-2023's). COBOL-85 has no exception condition
    /// by name. Its rule for a program that cannot be located and for one whose resources are not available is one rule,
    /// §1985:X.5.2.4 GR3, "the program specified by the CALL statement cannot be made available for execution at that time"; for a
    /// program already active it is §1985:X.5.2.4 GR15, "a called program must not execute a CALL statement that directly or
    /// indirectly calls the calling program". COBOL-2002 and COBOL-2014 state EC-PROGRAM-NOT-FOUND in the paragraph that closes their
    /// CALL GR3 b (§2002:14.8.4.3 GR3, §2014:14.9.4.3 GR3: "If the program cannot be located ... the EC-PROGRAM-NOT-FOUND exception
    /// condition is set to exist"), EC-PROGRAM-RESOURCES in GR3 c and EC-PROGRAM-RECURSIVE-CALL in GR3 e; COBOL-2023 in GR3b, GR3c
    /// and GR3f (§2023:14.9.4.4).</summary>
    private string SiteRulesText(bool pointer = false)
    {
        var edition = Editions.EditionInfo.Of(ctx.Data.DialectLevel);
        var latest = Editions.EditionInfo.Latest;
        return RuleArgument("notFoundRule", NotFoundRule(edition), NotFoundRule(latest))
            + RuleArgument("resourcesRule", ResourcesRule(edition), ResourcesRule(latest))
            + RuleArgument("recursiveCallRule", RecursiveCallRule(edition), RecursiveCallRule(latest))
            + (pointer ? RuleArgument("pointerNullRule", PointerNullRule(edition), PointerNullRule(latest)) : "");
    }

    /// <summary>The citation for a CALL through a program-pointer holding NULL (<see cref="SiteRulesText"/>), at <paramref name="edition"/>;
    /// COBOL-85 has no program-pointer, so its arm is never emitted.</summary>
    private static string PointerNullRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3b — EC-PROGRAM-PTR-NULL",
            y2002: "§2002:14.8.4.3 GR3 — EC-PROGRAM-PTR-NULL", y2014: "§2014:14.9.4.3 GR3 — EC-PROGRAM-PTR-NULL");

    /// <summary>The named argument that passes <paramref name="rule"/>, or nothing where it is COBOL-2023's text, the run time's default.</summary>
    private static string RuleArgument(string parameter, string rule, string latest) =>
        rule == latest ? "" : $", {parameter}: {CsLiteral(rule)}";

    /// <summary>The citation for a program that cannot be located (<see cref="SiteRulesText"/>), at <paramref name="edition"/>.</summary>
    private static string NotFoundRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND",
            y2002: "§2002:14.8.4.3 GR3 — EC-PROGRAM-NOT-FOUND", y2014: "§2014:14.9.4.3 GR3 — EC-PROGRAM-NOT-FOUND");

    /// <summary>The citation for a located program whose resources are not available (<see cref="SiteRulesText"/>), at
    /// <paramref name="edition"/>.</summary>
    private static string ResourcesRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3c — EC-PROGRAM-RESOURCES",
            y2002: "§2002:14.8.4.3 GR3c — EC-PROGRAM-RESOURCES", y2014: "§2014:14.9.4.3 GR3c — EC-PROGRAM-RESOURCES");

    /// <summary>The citation for a program already active without the RECURSIVE attribute (<see cref="SiteRulesText"/>), at
    /// <paramref name="edition"/>.</summary>
    private static string RecursiveCallRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR15", "§2023:14.9.4.4 GR3f — EC-PROGRAM-RECURSIVE-CALL",
            y2002: "§2002:14.8.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL", y2014: "§2014:14.9.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL");

    /// <summary>The current statement's enabled level-3 names that a <see cref="CobolCallException"/> can
    /// actually carry (empty when none / no wrapper). ONE filter, asked once and split two ways below: an
    /// enabled name outside <see cref="CobolCallException.CarriedNames"/> — EC-PROGRAM-ARG-OMITTED is the live
    /// example, having left this carrier at kb/Work PB133 —
    /// has no raise site to match, so naming it in a catch filter emits a disjunct that can never be true, and
    /// a <c>&gt;&gt;TURN EC-ALL CHECKING ON</c> unit would emit a two-hundred-way one on every CALL.</summary>
    private List<string> EnabledCallNames() =>
        ecState.Info?.Enabled.Select(p => p.Ec).Where(RuntimeApi.CallEcIsCarried).ToList() ?? [];

    /// <summary>The enabled EC-PROGRAM-* / EC-EXTERNAL-* names of the current statement — the two families a
    /// CALL raises through <see cref="CobolCallException"/> (ISO §2023:14.9.4.4 GR3b–f: locate/recursion/argument
    /// failures; GR3e: the §2023:14.8.4 external-conformance trio). All are Table 13 Fatal and GR3h item 1 gives the
    /// ON EXCEPTION phrase both families, so they share one catch arm. The partition itself is
    /// <see cref="CobolCallException.IsProgramOrExternal"/> — written down ONCE, next to the carrier, so this
    /// compile-time split and the emitted runtime filter cannot drift apart. Also the source of GR3d's
    /// ACTIVATING-half argument-checking flag.</summary>
    private List<string> EnabledProgramNames() =>
        EnabledCallNames().Where(RuntimeApi.CallEcIsProgramOrExternal).ToList();

    /// <summary>The complement: enabled carriable names NOT in GR3h item 1's two families (today only
    /// EC-FUNCTION-NOT-FOUND — §2023:8.4.3.2.4 GR6b, a user-defined-function locate miss). These take ISO §2023:14.9.4.4
    /// GR3h item 2's SECOND disjunct — "or if the exception condition is not one of the EC-PROGRAM exception
    /// conditions, any applicable exception processing statements are executed" — with NO ON EXCEPTION escape,
    /// which is why they need an arm of their own rather than a share of the family arm.</summary>
    private List<string> EnabledOtherCallNames() =>
        EnabledCallNames().Where(n => !RuntimeApi.CallEcIsProgramOrExternal(n)).ToList();

    /// <summary>Emit ONE name-filtered <c>catch (CobolCallException)</c> arm of a CALL under enabled checking
    /// (§2023:9.1.13-style bridge for the inter-program family: the runtime latched the Table 13 level-3 name in
    /// <see cref="CobolCallException.EcName"/>): set the last exception status (§2023:14.6.13.1.1), flag the
    /// statement as failed (so GR3i's NOT ON phrase cannot run over a failed activation), then either leave it
    /// to the statement's own ON EXCEPTION phrase — <paramref name="byPhrase"/>, §2023:14.6.13.1.3 #1 / §2023:14.9.4.4
    /// GR3h item 1 — or run the §2023:14.9.49 F3 selection with the fatal default (every name reachable here is
    /// Table 13 Fatal: the EC-PROGRAM-*/EC-EXTERNAL-* families and EC-FUNCTION-NOT-FOUND).
    /// <para><c>!ControlTransferred</c> is the GR3h/GR3i boundary: GR3h speaks only of a program that "was not
    /// successfully called", so an exception raised INSIDE the called program's execution is none of this
    /// statement's business (GR3i) and must fall through to §2023:14.6.13.1. A CobolCallException whose name is not
    /// enabled likewise falls through to the next arm / propagates — the checking-off behavior unchanged.</para>
    /// </summary>
    private void EmitCallEcCatch(List<string> ecNames, bool byPhrase, string? phraseFlag)
    {
        var w = ctx.Writer;
        int id = ctx.Names.NextEc();
        string nameTest = string.Join(" || ", ecNames.Select(n => $"__ce{id}.EcName == {CsLiteral(n)}"));
        using (w.Block($"catch (CobolCallException __ce{id}) when (!__ce{id}.ControlTransferred && ({nameTest}))"))
        {
            // The §2023:15.32.3 RV2 pair rides the CALL statement's ambient context (kb/Work R14) — the callee's own
            // contexts were restored on unwind, so this Set attributes the CALL, not the callee's last statement.
            w.Line($"{RuntimeApi.Access.ExceptionStateSet}(__ce{id}.EcName, true);   // §2023:14.6.13.1.1 — every name reachable here is fatal (Table 13)");
            if (phraseFlag is not null)
                w.Line($"{phraseFlag} = true;   // the activation failed — GR3i's NOT ON phrase shall not run");
            if (byPhrase)
                w.Line("// the statement's ON EXCEPTION phrase handles it (§2023:14.6.13.1.3 #1; §2023:14.9.4.4 GR3h item 1)");
            else
                ec.EmitSelection($"__ce{id}.EcName",
                    EcEmitter.FatalTermination($"__ce{id}.EcName", $"__ce{id}.Message"));   // every name here is fatal (Table 13)
        }
    }

    /// <summary>⛔ THE ACTIVATING STATEMENT'S TAIL, ONCE FOR EVERY ACTIVATION (kb/Work PB3246): what the activator does when
    /// the activation has returned and its RETURNING item is delivered, in the one order the standard gives it - the
    /// propagation pickup (<see cref="EmitPropagationPickup"/>), THEN §2023:14.9.40.4 GR17's question. A <c>GOBACK … RAISING</c>
    /// condition is raised in the activating element "after the result, if any, of the activated element is returned"
    /// (§2023:14.9.18.4 GR1b); a USE procedure of the activated element that ended in EXIT PROGRAM / GOBACK while a format 1
    /// SORT whose range activated it is active terminates that SORT (§2023:14.9.40.4 GR17), and the termination unwinds the
    /// rest of the range, so it must come last: asked first, it left before the pickup and the staged condition was raised
    /// at the activator's next, unrelated activation. The CALL lane (<see cref="EmitCall"/>, a function activation and a
    /// program-pointer CALL included) and the INVOKE lane (every <c>OoEmitter</c> form: instance, SELF, SUPER, factory,
    /// universal and New, whose <c>NEW OVERRIDE</c> is a user method, kb/Work PB1582; an inline method invocation and an
    /// object-property access are INVOKEs bound as their statement's pre-ops) both end here, so the order cannot be taught to
    /// one and not the other. The INVOKE tail is emitted after the RETURNING delivery (§2023:14.9.23.4 GR8) and the copy-outs, so
    /// identifier-4 holds the result exactly as a CALL's RETURNING item does; asked in the method's own epilogue, the
    /// termination unwound past that delivery and dropped the result. ⛔ The request is TAKEN before the pickup and ACTED ON
    /// after it (kb/Work PB3246, review R1-1): the pickup can run the activator's own USE procedure, a declarative may
    /// CALL, INVOKE or activate a function, and that nested activation's tail would otherwise consume THIS activation's
    /// request and terminate the SORT in the middle of the declarative (its RESUME and the rest of it skipped). A RESUME AT
    /// procedure-name the pickup's declarative takes leaves the statement before the termination is acted on: the
    /// declarative's own transfer supersedes the request (the raise, which GR1 b) puts first, has chosen where control goes).
    /// The GR17 question is unconditional: the activated
    /// element can be another compilation group's, so whether it has declaratives is not known here. The pickup is gated on
    /// <c>EcState.Active</c>, which spans class units.</summary>
    /// <returns><see cref="EmitPropagationPickup"/>'s raised flag.</returns>
    public string? EmitActivationReturned(IProfiledStatement site, bool reportRaised = false)
    {
        var w = ctx.Writer;
        if (!ecState.Active)
        {
            // No pickup is emitted, so nothing runs between the return and the question: ask it at once.
            w.Line($"{RuntimeApi.SortAfterActivationReturn};   // §2023:14.9.40.4 GR17 - a declarative's EXIT PROGRAM / GOBACK ended the SORT this activation ran in");
            return null;
        }
        // The request is THIS activation's: taken before the pickup, which can run the activator's own USE procedure and so
        // activate again - the nested return must not find it (review R1-1).
        string taken = $"__gr17{ctx.Names.NextEc()}";
        w.Line($"var {taken} = {RuntimeApi.SortTakeActivationReturnTermination};   // §2023:14.9.40.4 GR17 request of THIS activation's return");
        string? raised = EmitPropagationPickup(site, reportRaised);
        w.Line($"{RuntimeApi.SortTerminateAfterActivation(taken)};   // §2023:14.9.40.4 GR17 - after the pickup");
        return raised;
    }

    /// <summary>Emit the activator-side pickup of a callee-staged <c>GOBACK / EXIT PROGRAM / method-return …
    /// RAISING</c> exception condition — ISO §2023:14.9.18.4 GR1b, RAISED HERE, in the activating runtime element,
    /// "as if a RAISE statement" at the end of the activating statement (§2023:14.6.13.1.3 #6): test the ACTIVATOR's
    /// checking state for the propagated name, and when it is enabled set the last exception status
    /// (§2023:14.6.13.1.1), run the §2023:14.9.49 Format-3 selection over the DYNAMIC name, honor RESUME and apply the
    /// fatal default.
    /// <para>Whether the pickup is EMITTED still gates on the group's EC participation (<c>EcState.Active</c>) —
    /// zero scaffolding for a group that uses no EC feature. Whether it RAISES gates on
    /// <paramref name="site"/>'s own <see cref="WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile"/>, which answers
    /// the per-name question for a name chosen at run time. Before kb/Work PB408 the group gate was the ONLY
    /// gate and the per-name test was taken in the callee, so this site raised conditions the activating element
    /// had turned off and skipped ones it had turned on.</para></summary>
    /// <returns>With <paramref name="reportRaised"/>, the name of a <c>bool</c> local that is true once a
    /// propagated condition (a name or an object) was RAISED here — the §2023:14.9.4.4 GR3i "propagated" test the
    /// CALL's NOT ON EXCEPTION phrase keys on (kb/Work PB606). Null when no pickup is emitted (nothing can be
    /// raised) or no caller asked.</returns>
    private string? EmitPropagationPickup(IProfiledStatement site, bool reportRaised = false)
    {
        if (!ecState.Active) return null;
        var w = ctx.Writer;
        int id = ctx.Names.NextEc();
        string? raised = reportRaised ? $"__praised{id}" : null;
        if (raised is not null) w.Line($"bool {raised} = false;");
        using (w.Block($"if ({RuntimeApi.Access.ExceptionStateTakePropagatedObject}(out var __po{id}))   // §2023:14.6.13.1.5 — an exception OBJECT propagated"))
        {
            w.Line($"{RuntimeApi.Access.ExceptionStateSetObject}(__po{id});   // GR1b2 — the current exception object HERE (the activator)");
            w.Line($"int __or{id} = {ec.ObjDispatchExpr($"__po{id}")};   // rule 2 — USE AFTER EXCEPTION OBJECT (GR14)");
            w.Line(dispatch.ResumeTransfer($"__or{id}", "   // RESUME AT procedure-name"));
            // The object was RAISED here iff a USE AFTER EXCEPTION OBJECT declarative took it. One that no declarative
            // took becomes the NAMED EC-OO-EXCEPTION below, and THAT is raised (and reported) only by the named arm's
            // activator-checking gate (§2023:14.9.4.4 GR3i: the NOT ON EXCEPTION phrase keys on a condition "propagated"
            // and raised, the reading the named arm already follows — kb/Work PB606, PB1121).
            if (raised is not null)
                w.Line($"if (__or{id} != {RuntimeApi.Access.DispatchResultNoHandler}) {raised} = true;");
            using (w.Block($"if (__or{id} == {RuntimeApi.Access.DispatchResultNoHandler})   // no declarative took it: item 3 (PROPAGATE ON), else item 4"))
            {
                // Item 3 — under >>PROPAGATE ON the activator re-propagates it (kb/Work PB1119); it returns, so what
                // follows is item 4 for an element without the directive (or a main program, which has no activator).
                if (ec.ObjectPropagationReturn($"__po{id}") is { } propagate)
                    w.Line(propagate + "   // §2023:14.6.13.1.5 item 3");
                // Item 4 — "as if EXCEPTION EC-OO-EXCEPTION were specified in the RAISING phrase, instead of an
                // exception object": re-stage it as that NAMED propagation, which the named arm below takes through
                // §2023:14.9.18.4 GR1b — raised HERE only if EC-OO-EXCEPTION checking is enabled HERE, then the F3
                // selection and Table 13's fatal default. With checking off nothing is raised and the activation
                // completes (§2023:14.6.13.1.1: "By default, checking is not enabled for any exception condition").
                w.Line($"{RuntimeApi.Access.ExceptionStateConvertObjectPropagationToNamed}();   // §2023:14.6.13.1.5 item 4");
            }
            w.Line("// Normal/ResumeNext: declarative completed / RESUME NEXT — normal continuation (:24604)");
        }
        using (w.Block($"if ({RuntimeApi.Access.ExceptionStateTakeRaisedPropagation}({CsLiteral(site.CheckingProfile.Encoded)}, "
            + $"out var __pn{id}, out var __pf{id}))   // §2023:14.9.18.4 GR1b — raised HERE iff checking is enabled HERE"))
        {
            if (raised is not null) w.Line($"{raised} = true;");
            // The propagated name — and so its fatality — is chosen at run time: the staged flag gates the default.
            ec.EmitSelection($"__pn{id}",
                EcEmitter.FatalTermination($"__pn{id}",
                    "\"exception condition propagated by GOBACK/EXIT PROGRAM RAISING and not resumed "
                    + "(ISO 14.9.18; 14.6.13.1.3 #6/#7)\""),
                fatalWhen: $"__pf{id}");
        }
        return raised;
    }

    /// <summary>The C# <c>CobolArg</c> expression for one bound CALL argument (caller side; design D1/D2).
    /// BY REFERENCE builds an accessor carrier over the caller's storage (§2023:14.2.3 GR8); BY CONTENT/BY VALUE
    /// snapshot the value into a cell AT CALL INITIATION — which also realizes the §2023:14.9.4.4 GR3a once-only
    /// evaluation for those modes. (A BY REFERENCE accessor over a SUBSCRIPTED operand re-evaluates the
    /// subscript inside the closure — the GR3a capture-into-locals refinement is a known follow-up.)
    /// <para><paramref name="landsAtRunTime"/> (<see cref="LandsAtRunTime"/>): the site leaves GR9 / GR10 to the activation
    /// boundary, so each BY CONTENT argument also states itself as the sending operand of GR9's MOVE
    /// (<see cref="WithMoveSending"/>).</para></summary>
    private string ArgText(BoundCallArg a, bool describe, bool landsAtRunTime)
    {
        bool approximateReal = false;
        string built = Described(LandedForFormal(a, ArgCarrierText(a, ref approximateReal)), a, describe);
        return landsAtRunTime ? WithMoveSending(a, built, approximateReal) : built;
    }

    /// <summary>⛔ THE ACTIVATING ELEMENT'S HALF OF §2023:14.2.3 GR9's MOVE AT A SITE THAT CANNOT SEE THE FORMAL (kb/Work PB2587), AND
    /// THE MARK THAT LANDS A COMPUTED VALUE IN GR9's FIRST REGIME TOO (kb/Work PB3969): the BY CONTENT
    /// argument <paramref name="a"/>'s <c>CobolArg</c> (<paramref name="built"/>) with its <c>Sending</c> stated — what a MOVE's SENDER decides, rendered from the argument's own description, for the activated
    /// unit's <c>MoveLanding</c> to apply the receiver's half to when the program reached is one the element has a
    /// program-specifier for and the formal is a non-numeric elementary item (<c>ActivationConformance.LandArguments</c>):
    /// <list type="bullet">
    ///   <item>a GROUP item — §2023:14.9.25.4 GR4's move: its storage image through the one representation codec
    ///     (<see cref="StorageImage.GroupMoveSender"/>), flagged so the receiver neither converts nor edits;</item>
    ///   <item>an elementary item or literal — its characters as a MOVE sends them (<see cref="OperandText.AsString"/>,
    ///     the operational sign dropped — GR6 a)) and, for a numeric or numeric-edited one (de-edited, GR5), its value,
    ///     which a numeric-edited receiver edits; a numeric function the binder folded to a literal
    ///     (FUNCTION LENGTH) is also marked <c>MoveSending.Computed</c>;</item>
    ///   <item>a figurative constant or ALL literal — one occurrence, flagged for repetition to the receiver's size
    ///     (§2023:8.3.3.6.4 GR2), ZERO also as the value 0;</item>
    ///   <item>an arithmetic expression, a function-identifier or a boolean expression — read back from the cell it was
    ///     evaluated into ONCE (§2023:14.9.4.4 GR3a), never evaluated again (<c>CobolArgAdapt.WithValueSending</c>); a NUMERIC
    ///     value is marked <c>MoveSending.Computed</c> (kb/Work PB3969): it has no representation of its own (§2023:15.4.1), so the
    ///     boundary lands it through the formal in GR9's first regime too, never handing the formal the cell's image.</item>
    /// </list>
    /// Nothing for an argument with no MOVE to send — omitted, BY REFERENCE or BY VALUE, a pointer, an address-identifier,
    /// NULL — or whose formal the site knows (then it performed the MOVE itself, <see cref="MovedFormal"/>).</summary>
    private string WithMoveSending(BoundCallArg a, string built, bool approximateReal)
    {
        if (a.Omitted || a.Mode is not CobolPassMode.Content || a.Formal is not null) return built;
        // A boolean expression's value is its '0'/'1' text, a boolean literal's too (docs/CONFORMANCE.md D-B3); a boolean or national
        // FUNCTION value (usage bit / national, StaticUsageOf) also states its representation (kb/Work PB3587).
        if (a.ContentBool is not null) return RuntimeApi.ArgWithValueSending(built, null, approximate: false);
        if (a.Value is BoundComputedOperand computed) return RuntimeApi.ArgWithValueSending(built, StorageImage.Converter(computed), approximateReal);
        string? sending = a.Place is { } p ? PlaceSending(p) : a.Value switch
        {
            BoundStringLiteral or BoundNumericLiteral => ElementarySending(a.Value),
            // A figurative constant has no usage of its own: its characters are what it sends (image: null).
            BoundFigurative f => RuntimeApi.MoveSendingNew(FigurativeArgumentImage(f, null, ctx.Data), image: null, fill: true,
                value: f.Kind == 'Z' ? ("0", 0) : null),
            BoundAllLiteral all => RuntimeApi.MoveSendingNew(FigurativeArgumentImage(all, null, ctx.Data), image: null, fill: true),
            _ => null,
        };
        return sending is null ? built : $"({built} with {{ Sending = {sending} }})";
    }

    /// <summary>The sending operand of an argument PLACE (<see cref="WithMoveSending"/>), read under the forwarded formal's
    /// presence guard exactly as its carrier is (§2023:8.8.4.8.4 GR1c, §2023:14.9.4.4 GR12), or null for storage a MOVE cannot send:
    /// a pointer or object reference, an index item, a group with no boundary image.</summary>
    private string? PlaceSending(Place p)
    {
        if (SlotWindow.CarriedBySlot(p.Item) || p.DescribedItem is { Pic.Usage: Usage.Index }
            || HasNoBoundaryImage(p))
            return null;
        var op = new BoundFieldOperand(p);
        string sending = MoveClassifier.IsGroupSender(op)
            // A group's characters ARE its storage image (GR4): the one alphabet, so image: null.
            ? RuntimeApi.MoveSendingNew(StorageImage.GroupMoveSender(op, num, "CALL argument"), image: null, group: true)
            : ElementarySending(op);
        return ctx.Element.WholeFormalProbe(p) is { } probe ? $"({OmittedTest(probe)} ? null : {sending})" : sending;
    }

    /// <summary>A GROUP argument with no image to cross as (a pointer / object-class leaf, a variable-length shape outside
    /// the current-extent gate — <see cref="Place.BoundaryImageCapable"/>, asked of the OPERAND, kb/Work PB204): the carrier
    /// arm stages it loud and the MOVE's sending half states nothing for it. A redefinition view is the group's storage
    /// and always has one.</summary>
    private static bool HasNoBoundaryImage(Place p) => p.Item.IsGroup && !p.BoundaryImageCapable && p is not RedefViewPlace;

    /// <summary>An elementary sender's characters as a MOVE sends them, and the value of a numeric or numeric-edited one
    /// (§2023:14.9.25.4 GR5's de-editing is the numeric read's own) — see <see cref="WithMoveSending"/>. A sender of usage national
    /// or bit states its representation beside its characters (<see cref="StorageImage.IfDiffers"/>): the activated
    /// unit sends the characters to an elementary formal and the representation to a plain-group formal (kb/Work PB3587).</summary>
    private string ElementarySending(BoundOperand op)
    {
        string chars = OperandText.AsString(op, num, deSign: true);
        string? image = StorageImage.IfDiffers(op, num, "CALL argument");
        bool numeric = op switch
        {
            BoundNumericLiteral => true,
            BoundFieldOperand f => f.Place.DescribedItem?.Pic?.Category is PicCategory.Numeric or PicCategory.NumericEdited,
            _ => false,
        };
        if (!numeric) return RuntimeApi.MoveSendingNew(chars, image);
        // ⛔ A NUMERIC FUNCTION THE BINDER FOLDED TO A LITERAL (FUNCTION LENGTH) IS STILL A FUNCTION'S RETURNED VALUE (kb/Work PB3969):
        // it has no representation of its own (§2023:15.4.1), so it is marked Computed exactly as the evaluated-cell arm marks one
        // (CobolArgAdapt.WithValueSending) and the boundary lands it through the formal, not as the literal's one-digit image.
        bool computed = op is BoundNumericLiteral { FunctionValue: true };
        NumX x = num.AsNum(op, ReceiverContext.None, SendingRef.MoveToNumeric);
        return x.Real ? RuntimeApi.MoveSendingNew(chars, image, real: x.Expr, computed: computed)
            : x.Dec ? RuntimeApi.MoveSendingNew(chars, image, computed: computed)
            : RuntimeApi.MoveSendingNew(chars, image, value: (x.Expr, x.Scale), computed: computed);
    }

    /// <summary>⛔ THE ACTIVATING ELEMENT'S §2023:14.2.3 GR9/GR10 COMPUTE (kb/Work PB640) — wrapped around EVERY
    /// argument carrier shape <see cref="ArgCarrierText"/> builds, which is why it is a wrapper and not a
    /// branch inside one of them.
    /// <para>GR9's second branch and GR10 both say the linkage record is "allocated by the activating runtime
    /// element during the process of initiating the activation" and make the argument the sending operand of
    /// "a COMPUTE statement without the ROUNDED phrase" into it. This implementation used to perform that
    /// COMPUTE entirely CALLEE-side (<c>CobolArgAdapt.NumValue</c> / <c>Num</c>), where the activating
    /// element's <c>&gt;&gt;TURN EC-SIZE CHECKING</c> state, its USE declaratives and §2023:14.9.4.4 GR3g's
    /// "control is transferred to the called program" have all already been left behind — so a BY CONTENT /
    /// BY VALUE argument overflowing its formal's description under checking stored DOC-A.1-70's low-order
    /// digits silently where §2023:14.7.5's no-phrase rule 4 sets EC-SIZE-TRUNCATION to exist.</para>
    /// <para>The raise needs no new machinery: EC-SIZE-TRUNCATION is a FATAL ambient gate
    /// (<c>EcEmitter.FatalAmbientGates</c>) and a CALL is not an <c>IArithmeticStatement</c>, so a CALL
    /// compiled under EC-SIZE checking already carries the try/catch that sets the last exception status, runs
    /// the §2023:14.9.49 F3 selection and honours RESUME. The landing is emitted INSIDE the argument expression, so
    /// the throw happens while the <c>CobolArg[]</c> is being built — before <c>ProgramRegistry.CallProgram</c>
    /// is entered, which is exactly GR3g's ordering — and it works in an EXPRESSION-position activation (a
    /// user-defined function reference inside a per-evaluation condition window) as well as at statement
    /// position.</para>
    /// <para>Only BY CONTENT / BY VALUE, and only a NUMERIC formal: BY REFERENCE is GR8's storage
    /// aliasing with no crossing conversion; a group, index, pointer, object or edited formal takes GR9's
    /// MOVE leg; a formal "of class index, object, or pointer" takes GR9's SET leg — and USAGE INDEX is why the
    /// guard is <c>PicInfo.IsClassNumeric</c> and not a bare category test: an index item's storage
    /// description carries category Numeric with ZERO digits, so landing it through a numeric profile stored
    /// <c>value % 10^0</c> = 0 and <c>BY CONTENT</c> an index of 3 crossed as 0 (measured). A FLOATING-POINT
    /// formal is a numeric receiver of the same COMPUTE (§2023:14.8.2.3.3 2) a) names no exemption — kb/Work PB1114:
    /// the activator's COMPUTE covered the fixed-point formals only, so a fixed-point argument BY CONTENT to a
    /// FLOAT-LONG formal of a NESTED activation arrived as 0): it lands through <c>FloatResultant</c> rather
    /// than <c>CobolNum.Store</c>, because a float description has no digit positions to reduce to (§2023:14.6.8.3
    /// GR1 — the IEEE receiver takes the algebraic value, rounded as the no-ROUNDED COMPUTE rounds it).
    /// <c>a.Formal</c> is null for exactly GR9's FIRST branch, whose
    /// record is moved "without conversion" — see <see cref="BoundCallArg.Formal"/>.</para>
    /// <para>⛔ The carrier is <c>PicInfo.Carrier</c>, NOT <c>DataItem.Carrier</c>: an IMAGE-STORED numeric
    /// formal (a REDEFINED elementary one, a Tier-B window) answers <c>"string"</c> for its field type, which
    /// the landing's <c>where T : struct, INumberBase&lt;T&gt;</c> constraint cannot take — generated C# that
    /// does not compile. The allocated record of GR9/GR10 is a data item of the FORMAL'S DESCRIPTION, and that
    /// description's value carrier is its PICTURE's; the callee's image-carried adapters
    /// (<c>CobolArgAdapt.Text</c> / <c>TextValue</c>) read a native numeric cell through the
    /// <c>(Digits, Scale)</c> meta, which the landing has just set to the formal's own.</para>
    /// <para>The kernel selection is COMPILE-time (<c>EcState.SizeTruncationChecking</c>), like the arithmetic
    /// store's <c>checkedLanding</c>: a unit with checking off emits the unchecked landing and the §2023:14.7.5
    /// no-phrase disposition documented in <c>CONFORMANCE.md</c> DOC-A.1-70 stands.</para></summary>
    private string LandedForFormal(BoundCallArg a, string built) =>
        !a.Omitted
        && a.Mode is CobolPassMode.Content or CobolPassMode.Value
        && a.Formal is { } f
        && NumericLandingPic(f) is { } fp
            ? RuntimeApi.ArgLandForFormal(built, EmitHole.Text(NumProfileTree.Of(fp, ctx.SignEncoding)), $"{fp.Scale}",
                                          fp.EmitType(), ecState.SizeTruncationChecking)
            : built;

    /// <summary>⛔ THE DESCRIPTION a place's storage carries across the activation boundary, as the trailing
    /// <c>CobolArg</c> constructor arguments (kb/Work PB873 + PB965): an elementary NUMERIC item's whole
    /// <c>NumProfile</c> (Place.DescribedItem — a reference-modified view denotes no item and is character storage;
    /// a USAGE INDEX item's storage description has no digit positions for a profile to state), and a GROUP's
    /// §2023:8.5.1.12 atoms when it has a table or a variable-length member (<see cref="BoundaryAtoms"/> — the fact
    /// §2023:8.5.1.12.2's correspondence needs from each side, since the two sides are compiled apart). ONE
    /// renderer for the argument and the RETURNING item, because both are storage the activating element owns
    /// and the activated element reaches through a carrier.</summary>
    private string PlaceDescription(Place p)
    {
        string meta = BoundaryProfile(p, ctx.SignEncoding) ?? "null";
        return BoundaryAtoms(p, ctx.Atoms) is { } atoms ? $"{meta}, {atoms}" : meta;
    }

    /// <summary>The emitted <c>NumProfile</c> of an elementary NUMERIC place's storage, or null when it has none
    /// (see <see cref="PlaceDescription"/>) — the ONE place that decides which items state a numeric profile, for the
    /// activating element's <c>CobolArg</c> and the activated unit's registration alike (kb/Work PB1040).</summary>
    private static string? BoundaryProfile(Place p, SignEncoding signEncoding) => BoundaryProfile(p.DescribedItem, signEncoding);

    /// <summary>The emitted <c>NumProfile</c> storage of <paramref name="item"/>'s description states across the boundary,
    /// or null — the rule of <see cref="BoundaryProfile(Place, SignEncoding)"/>, for storage that is no place's: the .NET
    /// host entry's detached storage of a formal's description (<c>HostEntryEmitter</c>; DESIGN-external-repository
    /// §2023:4.3).</summary>
    internal static string? BoundaryProfile(DataItem? item, SignEncoding signEncoding) =>
        BoundaryProfileNode(item, signEncoding) is { } profile ? EmitHole.Text(profile) : null;

    /// <summary>The node of <see cref="BoundaryProfile(DataItem, SignEncoding)"/>: the one rule of which storage states a profile.</summary>
    internal static EmitExpr? BoundaryProfileNode(DataItem? item, SignEncoding signEncoding) =>
        item is { Pic: { Category: PicCategory.Numeric } pp } && pp.Usage is not Usage.Index ? NumProfileTree.Of(pp, signEncoding) : null;

    /// <summary>⛔ THE REGISTERED DESCRIPTION of a unit's RETURNING item (<c>BoundaryItem</c>, kb/Work PB1040): the same
    /// facts the activating element's <c>CobolArg</c> states for its receiver — <see cref="BoundaryProfile(Place, SignEncoding)"/> and
    /// <see cref="BoundaryLength(Place)"/> always, and its §2023:14.8.3 <paramref name="description"/> when the unit checks
    /// EC-PROGRAM-ARG-MISMATCH itself (null otherwise; the binder built it, <see cref="BoundUnit.ReturningDescription"/>, kb/Work
    /// PB165, PB2403) — emitted at the unit's <c>ProgramRegistry.Register</c>, so §2023:14.9.4.4 GR3d can compare the pair at call
    /// initiation. A node (kb/Work PB6902): every fact is one. Null when it states nothing.</summary>
    internal EmitExpr? RegisteredReturning(EmitBuilder b, Place p, ActivationDescription? description)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return RegisteredBoundary(b, p.DescribedItem, BoundaryLength(p), description, landing: null);
    }

    /// <summary>⛔ THE REGISTERED DESCRIPTION of one FORMAL (<c>BoundaryItem</c>, kb/Work PB165): what the activated unit
    /// states for a formal so that §2023:14.8.2 has something to compare an argument with at a CALL whose activated program is
    /// located by name at run time — its storage length, measured by the function that measures the activating element's
    /// argument (<see cref="ArgumentLength(Place)"/>), and its <paramref name="description"/>, which the binder built with the builder
    /// that describes that argument (<see cref="BoundUnit.FormalDescriptions"/>; kb/Work PB2403), so the two sides cannot
    /// disagree about what they compare — both stated only by a unit that checks EC-PROGRAM-ARG-MISMATCH
    /// (<paramref name="describe"/>; the description is null otherwise). A NUMERIC formal also states its
    /// CARRIER (<c>CarrierLanding</c>; kb/Work PB2549) whatever the unit checks, so that §2023:14.2.3 GR9's second regime and
    /// GR10 can land an argument into it at a CALL whose activating element did not know it (<c>BoundaryItem.Land</c>):
    /// the same profile and the same carrier type argument <see cref="LandedForFormal"/> lands with, from the one
    /// <see cref="NumericLandingPic"/>. A non-numeric ELEMENTARY formal (<see cref="IsMovedFormal"/>) states its RECORD
    /// BUILDER instead (<c>MoveLanding</c>; kb/Work PB2587) — GR9's "otherwise, a MOVE statement", the receiving half
    /// rendered by the MOVE emitter (<see cref="MovedRecordBuilder.MovedRecord"/>) over the sending half the activating element states.
    /// <para>Every fact is a node (kb/Work PB6902) except the record builder: <see cref="MovedRecordBuilder.MovedRecord"/> returns C# text over a run-time
    /// <c>MoveSending</c>, which a node cannot take (kb/Work PB6882 decision 7), so a moved formal's description is text (<see cref="RegisteredFormal.MovedText"/>)
    /// until that producer is a node (kb/Work PB6882 decision 8). A formal that states nothing has neither, and its registration is the unstated
    /// <see cref="UnstatedFormal"/>, so the array stays positional.</para></summary>
    internal RegisteredFormal RegisterFormal(EmitBuilder b, Place p, bool describe, ActivationDescription? description)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        int length = describe ? ArgumentLength(p) : RuntimeApi.UnstatedBoundaryLength;
        var formal = p.DescribedItem;
        var landingPic = formal is null ? null : NumericLandingPic(formal);
        if (formal is not null && landingPic is null && IsMovedFormal(formal))
        {
            const string sending = "__s";
            string? profile = BoundaryProfile(formal, ctx.SignEncoding);
            return new RegisteredFormal(null, $"new BoundaryItem({profile ?? "null"}"
                + $"{(length == RuntimeApi.UnstatedBoundaryLength ? "" : $", {length}")}"
                + $"{(description is null ? "" : $", Description: {EmitHole.Text(ActivationDescriptionTree.Of(description))}")}"
                + $", Landing: {RuntimeApi.MoveLandingNew(sending, records.MovedRecord(formal, sending))})");
        }
        // the numeric COMPUTE's carrier: CarrierLanding<T>.Instance as the CarrierLanding the parameter takes (an upcast, which C# and the IL leave implicit)
        EmitExpr? landing = landingPic is { } pic
            ? b.Convert(b.Load(b.FieldAt(null, RuntimeRefs.CarrierLanding_1.Instance.On(CarrierTypes.Of(pic.Carrier)))), RuntimeRefs.Types.CarrierLanding, ConversionKind.Reference)
            : null;
        return new RegisteredFormal(RegisteredBoundary(b, formal, length, description, landing), null);
    }

    /// <summary>The unstated registered formal, <c>new BoundaryItem(null)</c>: neither compared nor landed, present only so the registered array stays positional.</summary>
    internal static EmitExpr UnstatedFormal(EmitBuilder b)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return BoundaryItemNew(b, null, RuntimeApi.UnstatedBoundaryLength, null, null);
    }

    /// <summary>One formal's registered description (<see cref="RegisterFormal"/>): <see cref="Node"/> when every fact is a node, <see cref="MovedText"/> when its landing is the
    /// MOVE's record builder (text of <see cref="MovedRecordBuilder.MovedRecord"/>), neither when it states nothing.</summary>
    internal sealed record RegisteredFormal(EmitExpr? Node, string? MovedText)
    {
        /// <summary>Whether the formal states anything.</summary>
        public bool States => Node is not null || MovedText is not null;
    }

    /// <summary>The <c>BoundaryItem</c> of <paramref name="item"/>'s storage: its profile (<see cref="BoundaryProfileNode"/>), <paramref name="length"/>, <paramref name="description"/> and
    /// <paramref name="landing"/>, or null when it states none of them.</summary>
    private EmitExpr? RegisteredBoundary(EmitBuilder b, DataItem? item, int length, ActivationDescription? description, EmitExpr? landing)
    {
        var profile = BoundaryProfileNode(item, ctx.SignEncoding);
        return profile is null && length == RuntimeApi.UnstatedBoundaryLength && description is null && landing is null ? null
            : BoundaryItemNew(b, profile, length, description is null ? null : ActivationDescriptionTree.Of(description), landing);
    }

    private static readonly EmitType NullableProfile = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.NumProfile]);

    /// <summary><c>new BoundaryItem(profile, length, description, landing)</c>, every argument positional (the C# printer drops the trailing ones at their defaults).</summary>
    private static EmitExpr BoundaryItemNew(EmitBuilder b, EmitExpr? profile, int length, EmitExpr? description, EmitExpr? landing) =>
        b.New(RuntimeRefs.BoundaryItem.New,
            profile is null ? b.Constant(NullableProfile, null) : b.New(new CtorRef(NullableProfile, [RuntimeRefs.Types.NumProfile]), profile),
            b.Constant(new PrimitiveType(Primitive.Int32), length),
            description ?? b.Constant(RuntimeRefs.Types.ActivationDescription, null),
            landing ?? b.Constant(RuntimeRefs.Types.CarrierLanding, null));

    /// <summary>⛔ THE ONE TEST OF WHICH FORMALS §2023:14.2.3 GR9's second regime and GR10 fill by "a COMPUTE statement without
    /// the ROUNDED phrase" — "if the formal parameter is numeric" — and the <c>PicInfo</c> whose profile, scale and CLR
    /// carrier the landing takes: a CLASS-numeric formal (<c>PicInfo.IsClassNumeric</c>, so a USAGE INDEX item — "of class
    /// index", GR9's SET leg — is not one). Asked by the activating element's compile-time landing
    /// (<see cref="LandedForFormal"/>) and by the activated unit's registration (<see cref="RegisteredFormal"/>), so the two
    /// lanes of one crossing cannot disagree about which formals they land (kb/Work PB2549).</summary>
    private static PicInfo? NumericLandingPic(DataItem formal) => formal.Pic is { IsClassNumeric: true } pic ? pic : null;

    /// <summary>⛔ THE ACTIVATING ELEMENT'S STATEMENT OF ONE ARGUMENT for §2023:14.9.4.4 GR3d)'s run-time comparison (kb/Work
    /// PB165) — wrapped around EVERY argument shape <see cref="ArgCarrierText"/> builds, so no arm can be left undescribed:
    /// the argument's storage LENGTH (<see cref="ArgumentLength"/> — §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1's "same length") and
    /// its DESCRIPTION (<see cref="BoundCallArg.Description"/>, built at bind time by the builder the activated unit's
    /// registration uses). A reference-modified argument's length is its EVALUATED length (§2023:8.4.3.3.4 GR5c), so its
    /// description takes the positions of the slice the carrier holds, as a universal INVOKE's does
    /// (<c>CobolInvokeArg.ReferenceModified</c>). Emitted only at a site that describes its arguments (<paramref name="describe"/>:
    /// it checks EC-PROGRAM-ARG-MISMATCH and holds no signature of the activated program), so every other CALL's text is
    /// what it always was.</summary>
    private static string Described(string built, BoundCallArg a, bool describe)
    {
        if (!describe) return built;
        int length = a.Place is { } p ? ArgumentLength(p) : RuntimeApi.UnstatedBoundaryLength;
        string? description = a.Description is not { } d ? null
            : a.Place is RefModPlace slice
                ? $"({EmitHole.Text(ActivationDescriptionTree.Of(d))} with {{ Positions = {OperandText.FieldImage(slice)}.Length }})"
                : EmitHole.Text(ActivationDescriptionTree.Of(d));
        return Described(built, length, description);
    }

    /// <summary>⛔ THE ONE RENDERER OF WHAT AN ARGUMENT STATES for §2023:14.9.4.4 GR3d's comparison: the <c>CobolArg</c>
    /// <paramref name="built"/> with its storage <paramref name="length"/> (unless unstated) and its
    /// <paramref name="description"/> (the rendered <c>ActivationDescription</c>, or null). A CALL statement's argument and
    /// a generated host entry's argument (<c>HostEntryEmitter</c>, the .NET counterpart of a CALL, DESIGN-external-repository
    /// §2023:4.3, §17.3 "One renderer") are both stated here, so the two activating elements cannot describe one formal's
    /// storage two ways.</summary>
    internal static string Described(string built, int length, string? description)
    {
        var facts = new List<string>(2);
        if (length != RuntimeApi.UnstatedBoundaryLength) facts.Add($"Length = {length}");
        if (description is not null) facts.Add($"Description = {description}");
        return facts.Count == 0 ? built : $"({built} with {{ {string.Join(", ", facts)} }})";
    }

    /// <summary>The node of <see cref="Described(string, int, string?)"/>, the same rule: <paramref name="built"/> cloned with its storage <paramref name="length"/>
    /// (unless unstated) and its <paramref name="description"/> (the <c>ActivationDescription</c> node, or null) — the .NET host entry's argument (kb/Work PB6912).</summary>
    internal static EmitExpr Described(EmitBuilder b, EmitExpr built, int length, EmitExpr? description)
    {
        var facts = ImmutableArray.CreateBuilder<PropertyInit>(2);
        if (length != RuntimeApi.UnstatedBoundaryLength) facts.Add(b.PropertyInit(RuntimeRefs.CobolArg.Length, b.Constant(new PrimitiveType(Primitive.Int32), length)));
        if (description is not null) facts.Add(b.PropertyInit(RuntimeRefs.CobolArg.Description, description));
        return facts.Count == 0 ? built : b.CloneWith(built, facts.ToImmutable());
    }

    /// <summary>⛔ THE STORAGE LENGTH an item states for §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1's "same length" (kb/Work PB165):
    /// <see cref="BoundaryLength"/> for a text-carried item, and the item's BYTE-LENGTH (<c>DataItem.ImageWidth</c>, the one
    /// width authority) for a fixed-point or floating-point native cell — so a <c>PIC 9(4)</c> argument and a <c>PIC X(4)</c>
    /// formal are both four long. A USAGE INDEX item, a pointer or object reference and a variable-length group state none
    /// (their conformance is another rule's); ONLY a RETURNING item's FIT uses <see cref="BoundaryLength"/> alone, because a
    /// native cell is not fitted.</summary>
    internal static int ArgumentLength(Place p) => ArgumentLength(p.DescribedItem, ActivationCrossing.Of(p));

    /// <summary>The rule of <see cref="ArgumentLength(Place)"/> for storage of <paramref name="item"/>'s description that
    /// crosses as <paramref name="crossing"/> — also the .NET host entry's detached storage, which is no place
    /// (<c>HostEntryEmitter</c>; DESIGN-external-repository §4.3).</summary>
    internal static int ArgumentLength(DataItem? item, CallCrossing crossing) =>
        BoundaryLength(item, crossing) is var text && text != RuntimeApi.UnstatedBoundaryLength ? text
        : crossing is CallCrossing.Native
          && item is { IsGroup: false, IsAnyLength: false, Pic: { } pic } && pic.Usage is not Usage.Index
          && item.ImageWidth is > 0 and var width
            ? width
            : RuntimeApi.UnstatedBoundaryLength;

    /// <summary>The emitted §2023:8.5.1.12 ATOMS of a group place that has a table or a variable-length member
    /// (<c>CobolArg.Atoms</c>; kb/Work PB2280), or null when it has neither (its one §2023:8.5.1.12 fact is then its length,
    /// which the runtime reads off the carrier). A reference-modified view is character storage, never a group.</summary>
    internal static string? BoundaryAtoms(Place p, GroupAtomTable table) =>
        // A redefinition or cell VIEW of a group is that group's storage and states its atoms like any other (the
        // group a CALL claims onto a cell is one — kb/Work PB2087); a reference-modified one denotes no item.
        // A bit / national group crosses as its ELEMENTARY value, which has no image layout (kb/Work PB1166).
        p.DescribedItem is { IsAsIfElementary: false } item
        && VariableLengthCompatibility.GroupAtoms(item) is { } atoms
        && VariableLengthCompatibility.HasTableOrVariable(atoms)
            ? table.Ref(atoms)
            : null;

    /// <summary>⛔ THE STORAGE AREA OF A BY REFERENCE ARGUMENT (kb/Work PB2087) — the C# expression of the cell area it
    /// occupies, or null when its storage is not a cell. ISO §2023:14.2.3 GR8: "If the argument is passed by reference,
    /// the activated runtime element operates as if the formal parameter occupies the same storage area as the argument."
    /// An argument whose class lives in a <c>StorageCell</c> — a group a CALL claims (<c>PtrBindBasedAndAddressablesPass</c>),
    /// an EXTERNAL, BASED or ADDRESS-OF-taken record, an area formal passed on — states the cell and the offset it begins
    /// at, the same pair <c>ADDRESS OF</c> renders (<c>PtrEmitter.AddressOfText</c>), and an area formal is laid over
    /// exactly those positions. A reference-modified operand is "a subset of the data item referenced by identifier-1" (§2023:8.4.3.3.4 GR5) beginning at its leftmost-position — the inner
    /// view's offset displaced by the checked zero-based start, as ADDRESS OF displaces it. A CALL states it as the
    /// <c>CobolArg</c>'s <c>Area</c> (<see cref="AreaArgument"/>) and an INVOKE passes it as the method formal's area
    /// parameter; a whole formal of the current source element answers through <see cref="ArgumentArea"/>.</summary>
    internal static string? AreaOf(Place p, GroupAtomTable table)
    {
        string? start = null, extent = null;
        if (p is RefModPlace rm)
        {
            if (rm.Inner is not RedefViewPlace) return null;
            // ⛔ A SLICE WHOSE LENGTH IS A RUN-TIME VALUE STATES ITS EVALUATED EXTENT (kb/Work PB2077 review round 3;
            // docs/CONFORMANCE.md D-RM1 a)). §2023:14.8.2.2 SR1 was proved on its MAXIMUM extent, so the evaluated slice
            // can be shorter than a group formal, and a formal laid over identifier-1 would then read and write the
            // positions past the slice. The area still states the slice (GR8 — every slice at least as long as the formal
            // is shared storage, so a second argument over the same positions sees the formal's stores), and its extent
            // lets the boundary (CobolArgAdapt.Area) give a SHORTER slice a fresh copy instead: the slice padded to the
            // formal's width, written back through the slice's own receiving store, truncated to it. A slice that states
            // no area at all broke GR8 for every run-time-length argument on the CALL and the INVOKE lanes alike.
            if (rm.StaticLength(rm.StaticInnerPositions) is null) extent = PlaceRenderer.SliceLength(rm);
            start = PositionRenderer.Render(rm.Start);
            p = rm.Inner;
        }
        // A bit item's positions are bits and a national one's two bytes each, so only an identity-coded view's start is
        // a character offset a reference-modified slice can be displaced by.
        if (FullAllocation(p) is not RedefViewPlace { Cell: { } cell } view
            || start is not null && view.Coding is not null) return null;
        // ⛔ A BIT ITEM HAS AN AREA TOO (kb/Work PB2095): its window is stated in BIT positions of the cell
        // (BitWindow.Offset, absolute in the cell), and §2023:14.9.4.3 SR6 — "identifier-2 shall be described such that
        // it is aligned on a byte boundary" — makes a BY REFERENCE bit item's first bit a whole number of characters
        // into the cell, so its area begins at that bit offset over the bits a character holds. The activated element's
        // bit-group area formal windows its bits at BitsPerCharacter × the area's offset (PlaceRenderer), the same unit.
        string at = view.Bit is { } bit
            ? $"({PositionRenderer.Render(bit.Offset)}) / {BitLayout.BitsPerCharacter}"
            : PositionRenderer.Render(view.Offset);
        string offset = start is null ? at : $"({at}) + ({start}) - 1";
        // ⛔ A VARIABLE-LENGTH GROUP'S AREA ALSO BEGINS AT A COMPONENT (kb/Work PB2094): its dynamic-length items and
        // dynamic-capacity tables are slots of the cell numbered from the group's first component ordinal
        // (VarGroupWindow.DynBase), so the area states that ordinal and the group's §2023:8.5.1.12 atoms, and a formal of the
        // same storage numbers its own components from there (CobolArgAdapt.Area). A group whose atoms cannot be stated
        // (one the binder already refused; a USAGE BIT run is one fixed atom since kb/Work PB2691) states no area: no
        // description could be shown to share its storage, so the formal holds a copy.
        if (view.Coding is VarGroupWindow g)
            return view.DescribedItem is { } group && VariableLengthCompatibility.GroupAtoms(group) is { } atoms
                ? RuntimeApi.ArgArea(PlaceRenderer.RenderPath(cell, AccessDir.Sending), offset, PositionRenderer.Render(g.DynBase), table.Ref(atoms))
                : null;
        return RuntimeApi.ArgArea(PlaceRenderer.RenderPath(cell, AccessDir.Sending), offset, extent: extent);
    }

    /// <summary>The area expression of a BY REFERENCE argument for any activation lane: a whole formal of the current
    /// source element passes on the area it occupies (<c>ElementEmissionScope.WholeFormalArea</c>), any other operand its own
    /// cell area (<see cref="AreaOf"/>); "null" when it has none.</summary>
    internal string ArgumentArea(Place p) => ctx.Element.WholeFormalArea(p) ?? AreaOf(p, ctx.Atoms) ?? "null";

    /// <summary>The trailing named <c>Area</c> argument of a BY REFERENCE <c>CobolArg</c>, or empty when it has none.</summary>
    private string AreaArgument(Place p) => ArgumentArea(p) is var area && area != "null" ? $", Area: {area}" : "";

    /// <summary>⛔ THE BY CONTENT RECORD OF A GROUP WHOSE VALUES RIDE MANAGED SLOTS (kb/Work PB1940): ISO §2023:14.2.3 GR9 —
    /// "the activated runtime element operates as if the record in the linkage section were allocated by the activating
    /// runtime element during the process of initiating the activation and as if this record does not occupy the same
    /// storage area as the argument". A strongly-typed group with an object-reference or pointer leaf has no character
    /// image to snapshot, so its record is a DETACHED COPY of its area — the characters and every reference
    /// (<c>CobolArgAdapt.ContentRecord</c>) — stated as the argument's <c>Area</c>, which the formal (of the same type,
    /// §2023:14.8.2.2) is laid over: GR9's MOVE between two groups of one type, with the references set. Empty for every
    /// other BY CONTENT argument, which crosses as its value.</summary>
    private string ContentRecordArgument(BoundCallArg a, Place p) =>
        a.Mode is CobolPassMode.Content && ActivationCrossing.LeafCarried(p.Item)
        && ArgumentArea(p) is var area && area != "null"
            ? $", Area: {RuntimeApi.ArgAdaptContentRecord(area, p.Item.ByteWidth, CellComponents.PerOccurrence(p.Item))}"
            : "";

    /// <summary>The RETURNING item's <c>CobolArg</c> (kb/Work PB962/PB965): the same BY REFERENCE carrier an
    /// argument gets (§2023:14.2.3 GR6 NOTE 1 — "the storage for the returning item is allocated in the activating
    /// source unit") plus the same description, so the activated element's delivery can place the result by
    /// the RECEIVER's shape.
    /// <para>⛔ It also states the receiver's fixed CHARACTER LENGTH (<see cref="BoundaryLength"/>, kb/Work PB1040): the
    /// delivery fits the result to it and the activation checks it against the callee's, §2023:14.8.3.3's same-PICTURE
    /// rule for the one boundary fact a string carrier does not carry itself — and, at a site that describes its operands
    /// (kb/Work PB165), the receiver's §2023:14.8.3 <paramref name="description"/>.</para></summary>
    private string ReturningArgText(Place rp, ActivationDescription? description) =>
        $"new CobolArg({RuntimeApi.PassModeText(CobolPassMode.Reference)}, {RefCarrier(rp)}, {PlaceDescription(rp)}"
        + $"{(BoundaryLength(rp) is var length && length != RuntimeApi.UnstatedBoundaryLength ? $", Length: {length}" : "")}"
        + $"{(description is null ? "" : $", Description: {EmitHole.Text(ActivationDescriptionTree.Of(description))}")}"
        // A receiver whose values ride managed slots states its AREA, the storage §2023:14.6.5's delivery places the result
        // in (§2023:14.2.3 GR6 NOTE 1 — "the storage for the returning item is allocated in the activating source unit";
        // kb/Work PB1940): its references cannot cross as characters.
        + $"{(rp.DescribedItem is { } g && ActivationCrossing.LeafCarried(g) ? AreaArgument(rp) : "")})";

    /// <summary>⛔ THE FIXED CHARACTER LENGTH a place's text-carried storage has across the activation boundary
    /// (<see cref="CobolArg.Length"/>; kb/Work PB1040), <see cref="CobolArg.Unstated"/> when it has none. ONE
    /// answer for both ends of a RETURNING crossing — the activating element's receiver
    /// (<see cref="ReturningArgText"/>) and the activated unit's registration (<c>ProgramEmitter</c>) — measured in
    /// the unit <see cref="CallStringRead"/> measures the image in (<see cref="BoundaryImageWidth"/>), so the two
    /// sides cannot disagree about what a "length" counts. Only the TEXT crossing has one: a native cell, a
    /// managed slot and a variable-length group carry their own description. A DYNAMIC LENGTH item's length is a
    /// run-time value and an ANY LENGTH item takes the other side's (§2023:14.8.3.3 rules 4 and 5).</summary>
    internal static int BoundaryLength(Place p) =>
        // DescribedItem is null for a reference-modified view, which is an alphanumeric slice with no item length of
        // its own (§2023:8.4.3.3.4 GR5/GR6); the identity question is the model's, never re-derived here (kb/Work PB602).
        BoundaryLength(p.DescribedItem, ActivationCrossing.Of(p));

    /// <summary>The rule of <see cref="BoundaryLength(Place)"/> for storage of <paramref name="item"/>'s description that
    /// crosses as <paramref name="crossing"/> (see <see cref="ArgumentLength(DataItem, CallCrossing)"/>).</summary>
    internal static int BoundaryLength(DataItem? item, CallCrossing crossing) =>
        crossing is CallCrossing.Text
        && item is { IsDynamicLength: false, IsAnyLength: false }
        && BoundaryImageWidth(item) is > 0 and var width
            ? width
            : RuntimeApi.UnstatedBoundaryLength;

    /// <summary>The C# <c>CobolArg</c> expression for one bound CALL argument BEFORE the §2023:14.2.3 GR9/GR10
    /// landing <see cref="LandedForFormal"/> wraps around it.</summary>
    /// <param name="a">The argument.</param>
    /// <param name="approximateReal">Set when the argument is an expression whose binary64 value is an engine's APPROXIMATION
    /// (a function's returned value; <c>NumX.Approximate</c>): the cell cannot say so, and the MOVE that sends it must read it
    /// by its shortest round-trip decimal (<c>MoveSending.Approximate</c>, kb/Work PB1606).</param>
    private string ArgCarrierText(BoundCallArg a, ref bool approximateReal)
    {
        // §2023:14.9.4.4 GR11 (kb/Work PB133 wave C): the omitted argument crosses as the NULL carrier —
        // CobolArgAdapt.Present answers false, the formal's adapters hand out the GR12 checked-raise carrier,
        // and a forwarded omitted formal stays omitted (GR1c) because IsNull rides the carrier itself.
        if (a.Omitted)
            return $"new CobolArg({RuntimeApi.PassModeText(CobolPassMode.Reference)}, {RuntimeApi.Access.ManagedPointerNull}, null)";
        // §2023:14.9.4.2 Format 2's boolean-expression-1 (kb/Work PB238) — FIRST, because a boolean value is
        // string-CARRIED like an alphanumeric one and the Place/Value arms below read a place or an operand
        // this argument does not have. §2023:8.8.2 rule 10 fixes the value's length at the largest boolean ITEM
        // referenced (0 = literals only, which carry no item width, so the callee's own store fits it) — the
        // same width §2023:14.9.8.4 GR3 states for a boolean COMPUTE, applied here exactly as EmitCompute and
        // OoEmitter's INVOKE twin apply it. Digits/Scale are 0: this is character storage, not numeric meta.
        if (a.ContentBool is { } cb)
        {
            // A known formal's record is filled by GR9's MOVE (kb/Work PB2587, PB1014) through the one boolean-argument record
            // the INVOKE lane uses; with no formal known the value crosses as itself (GR9's first regime).
            string record = a.Formal is { } bf ? BooleanArgumentRecord(cb, bf) : BooleanRenderer.RenderAtItemWidth(cb, num);
            return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<string>.Cell({record}), null)";
        }
        // ⛔ AN ADDRESS-IDENTIFIER CROSSES AS A DETACHED POINTER VALUE IN EVERY MODE (kb/Work PB239). §2023:14.9.4.3
        // SR4 makes it a SENDING operand even BY REFERENCE and SR5 withholds the receiving role, so the carrier is
        // a cell holding "the unique data item of class pointer" §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 create — the
        // callee's pointer formal adopts it through the Managed crossing like any pointer argument, and a store
        // into that formal reaches the cell, never the program's storage (Annex D.6.5.6.4: "it will never be
        // updated even when passed by reference"). The mode still rides the wire for the callee's adapters.
        if (a.DataAddress is { } da)
            return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<ManagedPointer>.Cell({ptr.AddressOfText(da)}), null)";
        if (a.ProgramAddress is { } pa)
            return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<ProgramPointer>.Cell("
                + $"{ptr.ProgramAddressText(pa, callArgument: true)}), null)";
        if (a.Place is { } p)
        {
            // THE CARRIED DESCRIPTION (kb/Work PB873): the argument's WHOLE numeric profile — sign, sign
            // position and byte form, not just (digits, scale) — because a formal that sees this storage as
            // characters sees its representation (§2023:14.2.3 GR8 / GR9's first branch). Only an elementary NUMERIC
            // item has one (Place.DescribedItem — a reference-modified view denotes no item and is character storage), and a USAGE INDEX item's storage
            // description has no digit positions for a profile to state.
            // ⛔ …and a GROUP's §2023:8.5.1.12 layout (kb/Work PB965) rides beside it: the one description a
            // variable-length group formal needs to meet a fixed-length group argument (§2023:14.8.2.2).
            // (Its §2023:14.8.2 description and length for GR3 d)'s run-time check are stated around every arm by
            // Described — kb/Work PB165. A forwarded formal states its OWN description, which is the same place.)
            string meta = PlaceDescription(p);
            // ⛔ V59 RESIDUE FIX: the predicate is IsImageCapable, not the pre-V59 IsCharacterImage. A group whose
            // only non-character leaf is BINARY/PACKED now HAS a whole-group image — V59 gave those leaves their
            // pinned bytes — and `RecordStructEmitter` emits AsImage()/FromImage() for exactly IsImageCapable
            // items. Guarding on the stricter predicate therefore loud-staged a CALL whose codec had actually been
            // generated: `01 G. 05 N PIC S9(4) COMP. 05 A PIC X(3).` answered BYTE-LENGTH(G) = 5 and then threw
            // "no whole-group character image" on `CALL "SUB" USING G`. That claim was false, and refusing the
            // CALL rejected conforming source — §2023:14.2.3 GR8 (`cite.py`-verified): "If the argument is passed by
            // reference, the activated runtime element operates as if the formal parameter occupies the same
            // storage area as the argument", which WiseOwl COBOL realizes through the very image round-trip that
            // exists. Only a variable-length group or a group with a pointer/object-class leaf is still
            // genuinely imageless and stays loud (every NUMERIC leaf kind joined the image across kb/Work
            // PB164 waves 1–2 + the R40 INDEX pin) — the wording matches the predicate actually tested.
            // ⛔ THE PREDICATE IS BoundaryImageCapable, NOT IsImageCapable (kb/Work PB204). §2023:14.8.2.2 admits a
            // VARIABLE-LENGTH group across a Format-2 boundary "subject to compatibility as described in
            // 8.5.1.12" — an admission, checked at bind by ArgumentConformance (kb/Work PB3101) — so staging it
            // loud here refused conforming source. Only a group with NO boundary image at all (a
            // pointer/object-class leaf, or a variable-length shape outside the current-extent gate) is loud.
            // Asked of the OPERAND (Place.BoundaryImageCapable — a subscripted dynamic-table element has an image
            // although its entry does not, kb/Work PB189).
            if (HasNoBoundaryImage(p))
                return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<string>.Cell("
                    + LoudValue("string", TierCIsland.Reason(p.Item, "CALL USING group"))
                    + "), null)";
            // ⛔ FORWARDING A FORMAL PARAMETER AS AN ARGUMENT — ISO §2023:8.8.4.8.4 GR1c and §2023:14.9.4.4 GR12, for
            // EVERY passing mode and EVERY residency (kb/Work PB165; PB133 wave C landed only the
            // BY REFERENCE + carrier-resident corner). GR1c: the omitted-argument condition is true "if the
            // argument corresponding to data-name-1 is itself a formal parameter for which the omitted-argument
            // condition is true" — so omission is TRANSITIVE through any number of forwardings. GR12 exempts
            // exactly this reference form ("except as an argument"), so the forward must not read the formal
            // either. `WholeFormal` recognizes the case STRUCTURALLY, so a SUBITEM or subscripted reference
            // keeps the ordinary build below and still raises inside an omitted formal, as GR12 requires.
            var fwd = WholeFormal(p);
            var probe = ctx.Element.WholeFormalProbe(p);
            if (a.Mode == CobolPassMode.Reference)
            {
                // A CARRIER-RESIDENT formal's carrier IS the caller's storage (§2023:14.2.3 GR8), so passing it
                // through is both the presence fact and the aliasing — and its argument's AREA rides along, so an area
                // formal of the next activation is laid over the same positions (kb/Work PB2089).
                if (fwd is { CarrierResident: true } rf)
                    return $"new CobolArg({RuntimeApi.PassModeText(CobolPassMode.Reference)}, "
                        + $"{rf.CarrierField}, {meta}{AreaArgument(p)})";
                // A NON-resident formal (an AREA formal — a group, a REDEFINED or an addressed one — or a
                // variable-length group's image) is passed on as a fresh view over its storage, and only the
                // PRESENCE has to be taken from the incoming carrier. Rebuilding it unconditionally is what made an
                // omitted group formal arrive at the next callee as PRESENT (measured: `CALL "S8" AS NESTED USING
                // OMITTED` → the inner `LH IS OMITTED` test answered false). An area formal's AREA is its carrier
                // field itself — the argument's own cell area it was laid over (kb/Work PB2087) — read WITHOUT
                // dereferencing it, because GR12 exempts this reference form even when the formal is omitted.
                // A method formal forwarded to a CALL passes the area it occupies the same way (kb/Work PB2087).
                return $"new CobolArg({RuntimeApi.PassModeText(CobolPassMode.Reference)}, "
                    + $"{Forwarded(probe, RefCarrier(p))}, {meta}{AreaArgument(p)})";
            }
            // §2023:14.2.3 GR9's MOVE leg (kb/Work PB2587): the record of a known non-numeric formal's description, filled by
            // the MOVE — read through the same omitted-formal guard as the snapshot below, so a forwarded omitted formal
            // stays omitted and is never read (§2023:8.8.4.8.4 GR1c, §2023:14.9.4.4 GR12).
            if (MovedFormal(a) is { } record)
                return MovedArgText(Forwarded(probe, $"ManagedPointer<string>.Cell({records.RecordValue(new BoundFieldOperand(p), record)})"));
            // ⛔ …AND A KNOWN GROUP FORMAL's is GR4's non-elementary MOVE (kb/Work PB3562): "no conversion of data from one
            // form of internal representation to another", so a USAGE BIT or USAGE NATIONAL elementary argument crosses as
            // its STORAGE image (packed bits, UTF-16BE pairs), the one codec a MOVE to the group uses
            // (StorageImage.GroupMoveSender), not as its operand text, which the formal's text adapter would copy
            // as the characters '0' / '1' / one byte per national position.
            if (GroupFormal(a) is not null && StorageImage.CarrierDiffersFromStorage(p))
                return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, {Forwarded(probe, $"ManagedPointer<string>.Cell({StorageImage.GroupMoveSender(new BoundFieldOperand(p), num, "CALL argument")})")}, {meta})";
            // BY CONTENT — "a record … allocated by the activating element" (§2023:14.2.3 GR9) — and BY VALUE with
            // an identifier argument (a UDF BY VALUE formal, §2023:8.4.3.2.4 GR5c): both are value snapshots at
            // call initiation; the mode rides the wire so the arg is honest about which rule produced it
            // (the BY VALUE callee re-conforms through its own NumValue cell, GR10).
            // ⛔ The snapshot READS the operand, so when the operand is a forwarded formal the read has to be
            // guarded: a reference to an omitted formal raises its *-ARG-OMITTED (kb/Work PB971), and GR12 says this
            // reference form does not. The guard also carries the omission on, per GR1c.
            // ⛔ A GROUP WHOSE VALUES RIDE MANAGED SLOTS crosses BY CONTENT as its detached record (ContentRecordArgument,
            // kb/Work PB1940), which the formal of the same type is laid over; its carrier is read only by a formal that
            // cannot be, so it is a VIEW, read when (if ever) it is asked for — a variable-length one has no character
            // image at all (kb/Work PB3139), and an eager snapshot of it staged that loud on every CALL.
            string contentRecord = ContentRecordArgument(a, p);
            string snapshot = contentRecord != "" ? RuntimeApi.ReadOnlyTextView(CallContentRead(p)) : ActivationCrossing.Of(p) switch
            {
                CallCrossing.VarGroup => RuntimeApi.VarGroupCell(PlaceRenderer.VarGroupBoundaryImage(p, "CALL argument")),
                CallCrossing.Text => $"ManagedPointer<string>.Cell({CallContentRead(p)})",
                // Native and Managed both snapshot the storage's own value into a detached cell of its own
                // carrier — §2023:14.2.3 GR9/GR10's allocated record, whose filling is "a COMPUTE statement without
                // the ROUNDED phrase" for a numeric formal and "a SET statement" for one of class object or
                // pointer. A SET between two items of the same category IS this copy (kb/Work PB663).
                _ => $"ManagedPointer<{CallCellCarrier(p)}>.Cell({PlaceRenderer.Read(p)})",
            };
            return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, {Forwarded(probe, snapshot)}, {meta}{contentRecord})";
        }
        switch (a.Value)
        {
            // §2023:14.2.3 GR9's MOVE leg (kb/Work PB2587) for every operand shape a MOVE can send — a nonnumeric or numeric
            // literal, a figurative constant, an arithmetic expression (§2023:14.8.2.3.3 rule 2 d) takes its VALUE as the
            // sending operand, kb/Work PB1946) or a function-identifier — into the record of a known non-numeric
            // formal's description. `12.5` into PIC ZZ9.99 is edited and `-5` into PIC X(4) loses its sign (§2023:14.9.25.4
            // GR6), a literal into a JUSTIFIED formal is right-justified, and a figurative fills an edited formal's data
            // positions while its insertion positions keep their own characters.
            case { } sent when sent is not BoundPredefinedNull && MovedFormal(a) is { } record:
                return MovedArgText($"ManagedPointer<string>.Cell({records.RecordValue(sent, record)})");
            // ⛔ A national literal (usage national, §2023:8.3.3.5.4 GR3a) into a KNOWN GROUP formal is GR4's unconverted move, so
            // it crosses as its storage image (kb/Work PB3562: StorageImage.GroupMoveSender, the one sending codec);
            // into any other formal it crosses as its characters.
            case BoundStringLiteral s:
                return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<string>.Cell("
                    + (GroupFormal(a) is not null ? StorageImage.GroupMoveSender(s, num, "CALL argument") : CsLiteral(s.Value))
                    + "), null)";
            // ⛔ ONE NUMERIC-ARGUMENT FUNNEL (kb/Work PB263 + PB264, PB3760). A written numeric literal reaches this switch
            // in ONE bound shape, BoundNumericLiteral, in every mode: the binder states §2023:14.9.4.4 GR8's answer by the operand's
            // kind (BoundCallArg), so a BoundComputedOperand is an arithmetic expression - `(3)` included, whose grouping
            // parentheses the expression binder dropped - and takes the expression arm below. A reader here that recovered a
            // literal from a computed operand sent `(3)` into a plain-group formal as a numeric cell (its overpunched image).
            // ⛔ …EXCEPT INTO A KNOWN FORMAL OF ANOTHER CATEGORY (kb/Work PB1113): an elementary one took the MOVE leg
            // above, and a GROUP formal is §2023:14.9.25.4 GR4's non-elementary move - "as if it were an alphanumeric to
            // alphanumeric elementary move ... no conversion" - so the literal crosses as a MOVE of it to the group stores
            // it: the digits of its value, through the one sending codec (kb/Work PB3570, StorageImage.GroupMoveSender;
            // docs/CONFORMANCE.md D-B4), as the written `MOVE -12 TO G` and the INVOKE lane store them (the numeric cell
            // crossed as the overpunched "1K").
            case BoundNumericLiteral n when a.Formal is { IsGroup: true }:
                return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<string>.Cell({StorageImage.GroupMoveSender(n, num, "CALL argument")}), null)";
            case BoundNumericLiteral n:
                return NumericArgText(a.Mode, n.Text, ctx.SignEncoding);
            // ⛔ A CHARACTER-VALUED INTRINSIC FUNCTION-IDENTIFIER CROSSES ON THE STRING CHANNEL (kb/Work PB1418).
            // `FUNCTION F(FUNCTION UPPER-CASE(X))` binds its argument as a computed operand over an alphanumeric
            // BoundIntrinsicCall, and the arithmetic arm below rendered it as a NUMBER — the callee's PIC X(4)
            // formal received "0000" for "ABCD" (measured). §2023:15.4 puts the returned value in "a temporary
            // elementary data item" of the function's category, so it crosses exactly as a nonnumeric literal of
            // that category does: its character image, through the ONE string channel (OperandText.AsString).
            case BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } } sc:
                return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<string>.Cell("
                    // …and a KNOWN GROUP formal takes a national or boolean function value as GR4's unconverted move does, its
                    // storage image (kb/Work PB3562 - the same codec as the literal arm above and a MOVE to the group).
                    + (GroupFormal(a) is not null ? StorageImage.GroupMoveSender(sc, num, "CALL argument") : OperandText.AsString(sc, num))
                    + "), null)";
            // ⛔ A NUMERIC FUNCTION'S VALUE INTO A KNOWN PLAIN-GROUP FORMAL IS GR4's UNCONVERTED MOVE (kb/Work PB3613): it crosses as the
            // digits of its value through the one group-move sender (StorageImage.GroupMoveSender; docs/CONFORMANCE.md D-B4),
            // as the numeric literal arm above and `MOVE FUNCTION f TO G` store them - not as a numeric cell, which the group formal's
            // text adapter would read as the cell's own 38-digit image. A formal this activating element cannot see (a Format-1 CALL)
            // reads the digits of the argument's Sending - of the value the receiver-less evaluation below delivers, at its OWN
            // exponent for an SDIDI value (CobolArgAdapt.SdidiValue, kb/Work PB3677: a STANDARD-DECIMAL function, COMP-2 0.0001, was
            // cut to the 6 working fraction digits before the Format-1 formal saw it).
            case BoundComputedOperand { IsNumericFunctionValue: true } nf when GroupFormal(a) is not null:
                return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<string>.Cell({StorageImage.GroupMoveSender(nf, num, "CALL argument")}), null)";
            case BoundComputedOperand expr:
            {
                // A GENUINE runtime expression snapshots its computed value (§2023:14.2.3 GR9/GR10 — the CALL BY
                // VALUE grammar leg binds Mode=Value; a UDF expression argument to a BY REFERENCE formal binds
                // Mode=Content per §2023:8.4.3.2.4 GR5b — the mode is bound, not assumed here).
                // An unsigned-wide result (a HIGHEST-ALGEBRAIC fold literal — kb/Work R10) funnels through the
                // same DeU rule as every arithmetic consumer: loud beyond the Int128 intermediate, never a wrap.
                // An SDIDI intermediate (a STANDARD-DECIMAL expression; a native integer power — kb/Work PB69) lands
                // through the ONE landing at the receiver-less working scale (kb/Work PB84 — `(long)(CobolDec)` was
                // a Roslyn error on `CALL … BY VALUE A ** 2`).
                // ⛔ THE EXPRESSION IS EVALUATED FOR THE FORMAL'S DESCRIPTION WHEN THE ACTIVATING ELEMENT KNOWS IT (kb/Work
                // PB289; PB165's BoundCallArg.Formal is the spine). §2023:14.2.3 GR9's second branch and GR10 make the crossing "a
                // COMPUTE statement without the ROUNDED phrase" into a record of the formal's description, so the argument is
                // the COMPUTE's sending operand and the formal its resultant: a quotient or product lands at the formal's
                // fraction digits, an expression into a floating-point formal evaluates in binary64, and a nested product
                // past the Int128 carrier is rounded once, at the formal's scale (the final transfer). The receiver-less
                // working scale (6 fraction digits) silently dropped the digits a PIC S9(5)V9(20) formal could hold —
                // `CALL … AS NESTED USING BY VALUE 1 / 3` reached it as 0.333333 — BEFORE the callee's own landing ran.
                // The ONE derivation of "the context of a resultant of this description" is ReceiverContext.Of, which the
                // arithmetic statements use for their resultants; checking is the ambient EC-SIZE state, as for any
                // receiver-less render in this statement (NumericRenderer.Checked). GR9's FIRST branch (no formal known)
                // moves the argument "without conversion", so it keeps the receiver-less render.
                ReceiverContext rcv = !a.Omitted && a.Mode is CobolPassMode.Content or CobolPassMode.Value
                                      && a.Formal is { IsGroup: false, Pic: { IsClassNumeric: true } formalPic }
                    ? ReceiverContext.Of(formalPic, CobolRounding.Truncation, rounded: false, ecState.EnabledChecks)
                    : ReceiverContext.None;
                NumX rendered = NumericRenderer.DeU(num.Render(expr.Expr, rcv, outermost: !rcv.Receiverless));
                // ⛔ …AND AN SDIDI VALUE NO FORMAL CAN CUT CROSSES AT ITS OWN EXPONENT (kb/Work PB3677). Landing it at the receiver-less
                // floor (6 fraction digits) cut the value before any formal saw it: GR9 moves it "without conversion" and GR10 / GR9's
                // second regime COMPUTE it into the formal "without the ROUNDED phrase", so only the formal cuts. A Format-1 CALL of
                // FUNCTION MIN(F 3), F COMP-2 0.0001, sent 0000100 where AS NESTED and MOVE send the value's 24 digits, and the value 2
                // sent 2000000; with a program-specifier the COMPUTE into PIC 9V9(12) landed 0.333333000000 of 0.3333333333333333.
                if (rcv.Receiverless && num.SdidiOf(rendered) is { } dec)
                    return RuntimeApi.ArgSdidiValue(RuntimeApi.PassModeText(a.Mode), dec, ctx.SignEncoding);
                // ⛔ …AND SO DOES AN ENGINE'S APPROXIMATION, BY ITS SHORTEST ROUND-TRIP DECIMAL (kb/Work PB4516). A function's returned
                // binary64 (`FUNCTION EXP10 (-6)`, no formal known) is one value in every channel (§2023:15.4), and a binary cell carries the
                // double's EXPANSION to the boundary, where GR10's COMPUTE into a fixed-point formal truncated 9.99999999999999954748E-7
                // to 0.000000 at six places. The decimal round-trips to the same double for a floating-point formal, and lands exactly
                // as `COMPUTE R = FUNCTION EXP10 (-6)` does for a fixed-point one.
                if (rcv.Receiverless && rendered is { Real: true, Approximate: true })
                    return RuntimeApi.ArgSdidiValue(RuntimeApi.PassModeText(a.Mode), RuntimeApi.DecFromApproximation(rendered.Expr), ctx.SignEncoding);
                NumX x = num.Landed(rendered, rcv);
                // ⛔ THE FLOAT LANE CROSSES AS A FLOAT (kb/Work PB238). `Landed` documents its own contract:
                // "A float under NATIVE arithmetic stays binary64 — the consumer's own float arm applies", and
                // this consumer had none, so `(Int128)(…)` TRUNCATED the fraction away: `01 F FLOAT-LONG
                // VALUE 1.5` reached a `PIC S9(3)V99` BY VALUE formal as 001.00 (measured), where §2023:14.2.3 GR10
                // makes the crossing "a COMPUTE statement without the ROUNDED phrase" ⇒ 001.50. The FIX IS THE
                // LANE'S OWN CARRIER, not a pre-rounding at some working scale the receiver never chose — the
                // same answer PB264 gave the 19+-digit case (widen to Int128 rather than check the narrowing)
                // and PB201 gave the position operand ("a position operand's CARRIER, not its class"). No
                // Digits/Scale meta rides with it: a binary floating-point item has neither, and
                // CobolArgAdapt's float arm reads the value itself.
                if (x.Real)
                {
                    approximateReal = x.Approximate;
                    return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<double>.Cell((double)({x.Expr})), null)";
                }
                // ⛔ THE CELL IS Int128, NOT long, AND THE CONVERSION IS WIDENING (kb/Work PB264). This used to
                // be `ManagedPointer<long>.Cell((long)(x.Expr))` — an UNCHECKED narrowing of a value that the
                // DeU/Landed funnel above delivers on the Int128 lane, so an argument beyond 18 digits crossed
                // as its MODULAR LOW-ORDER BITS: a silent wrong value, in the one direction the callee cannot
                // detect. Widening to the lane's own carrier removes the narrowing rather than checking it —
                // there is no value on the Int128 lane that an Int128 cell cannot hold — and every carrier the
                // ABI accepts is read back through CobolArgAdapt's ReadNumericCell (kb/Work R12).
                return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, ManagedPointer<Int128>.Cell((Int128)({x.Expr})), {ValueMeta(ctx.SignEncoding, 38, x.Scale, signed: true)})";
            }
            // ⛔ NULL IS AN IDENTIFIER, NOT A FILL (kb/Work PB1630). §2023:8.4.3.1.2 Format 8 (predefined-address) and
            // §2023:8.4.3.10.3 SR1a admit it "as an argument in a program-prototype format CALL statement, a
            // function-prototype format function activation", and §2023:14.8.2.3.3 hands it to a pointer / object-reference
            // formal by a SET. This arm used to fall into the figurative fill below and cross as a one-character
            // string, which every slot adapter refused at run time (EC-PROGRAM-ARG-MISMATCH on legal source). It
            // crosses in its OWN mode — BY CONTENT or BY VALUE (§2023:14.9.4.3 SR22 admits class pointer and object) — as
            // the storage-free NULL carrier whose value the formal's own slot adapter supplies, so the crossing is
            // the same whether or not this activating element knows the formal (§2023:12.3.8.4 GR10c).
            case BoundPredefinedNull:
                return $"new CobolArg({RuntimeApi.PassModeText(a.Mode)}, {RuntimeApi.PredefinedNullArgumentCarrier}, null)";
            // ⛔ A FIGURATIVE CONSTANT / ALL LITERAL FILLS THE FORMAL'S ALLOCATED RECORD (kb/Work PB1418 + PB1617) —
            // through the ONE fill the INVOKE lane shares (FigurativeArgumentImage).
            case BoundAllLiteral or BoundFigurative:
                return $"new CobolArg({RuntimeApi.PassModeText(CobolPassMode.Content)}, ManagedPointer<string>.Cell({FigurativeArgumentImage(a.Value, a.Formal, ctx.Data)}), null)";
            default:
                return $"new CobolArg({RuntimeApi.PassModeText(CobolPassMode.Content)}, ManagedPointer<string>.Cell("
                    + LoudValue("string", "CALL USING argument form") + "), null)";
        }
    }

    /// <summary>⛔ THE FORMAL WHOSE RECORD §2023:14.2.3 GR9's MOVE LEG FILLS (kb/Work PB2587), or null. GR9's second regime — "a
    /// program for which there is a program-specifier in the REPOSITORY paragraph of the activating runtime element", "a
    /// program and the NESTED phrase is specified on the CALL statement", "a function" — allocates "a data item with the
    /// same description and the same number of bytes as the formal parameter" and fills it, when the formal is neither
    /// numeric (the COMPUTE, <see cref="LandedForFormal"/>) nor "of class index, object, or pointer" (the SET), by
    /// "otherwise, a MOVE statement". The activating element performs it when it knows the formal
    /// (<see cref="BoundCallArg.Formal"/>, set only on that regime): a BY CONTENT argument to an ELEMENTARY formal (a bit
    /// or national group is "treated as an elementary item", §2023:14.9.25.4 GR4) of a category that is not numeric and not
    /// slot-carried. Excluded: a GROUP formal, whose GR4 group move is the character copy the formal's own text adapter
    /// already performs, and an ANY LENGTH formal, whose record is "a data item of the same category, usage, and length
    /// as the argument" and so the argument itself. BY VALUE has no MOVE leg (GR10 names only the COMPUTE and the SET).</summary>
    private static DataItem? MovedFormal(BoundCallArg a) =>
        !a.Omitted && a.Mode is CobolPassMode.Content && a.Formal is { } f && IsMovedFormal(f) ? f : null;

    /// <summary>The KNOWN plain-group formal a BY CONTENT argument is moved into (kb/Work PB3562), or null. A group is not
    /// <see cref="IsMovedFormal"/>'s: its record is filled by §2023:14.9.25.4 GR4's move "as if it were an alphanumeric to
    /// alphanumeric elementary move, except that there is no conversion", which the formal's text adapter performs as a
    /// character copy of the cell - so the cell must hold the sender's storage image, not its operand text. A bit or
    /// national group is the as-if-elementary formal <see cref="IsMovedFormal"/> takes.</summary>
    private static DataItem? GroupFormal(BoundCallArg a) =>
        !a.Omitted && a.Mode is CobolPassMode.Content && a.Formal is { } f && f.IsPlainGroup ? f : null;

    /// <summary>⛔ THE ONE TEST OF WHICH FORMALS §2023:14.2.3 GR9's MOVE LEG FILLS (see <see cref="MovedFormal"/>) — asked by the
    /// activating element's compile-time MOVE and by the activated unit's registration (<see cref="RegisteredFormal"/>), so
    /// the two lanes of one crossing cannot disagree about which formals they move into (kb/Work PB2587; the
    /// <see cref="NumericLandingPic"/> of the MOVE).</summary>
    internal static bool IsMovedFormal(DataItem f) =>
        f is { IsAnyLength: false, OperandPic: { Category: not PicCategory.Numeric } }
        && (f.IsElementary || f.IsAsIfElementary) && !SlotWindow.CarriedBySlot(f);

    /// <summary>The <c>CobolArg</c> of GR9's moved record (<see cref="MovedFormal"/>): <paramref name="carrier"/>, a cell
    /// holding the record's characters, BY CONTENT and with no numeric description — the record is of the formal's
    /// non-numeric description, which the activated element's own text adapter reads (GR11).</summary>
    private static string MovedArgText(string carrier) =>
        $"new CobolArg({RuntimeApi.PassModeText(CobolPassMode.Content)}, {carrier}, null)";

    /// <summary>⛔ THE RECORD OF A KNOWN FORMAL FILLED FROM A BOOLEAN VALUE (kb/Work PB46, PB2587, PB1014) — the C# string
    /// expression a BY CONTENT boolean-expression-1 or boolean literal-2 (<paramref name="value"/>) crosses as into
    /// <paramref name="formal"/>, for the CALL and function lanes (<see cref="ArgCarrierText"/>) and the INVOKE lane alike.
    /// <para>⛔ ANY LENGTH IS TESTED FIRST, AND THE ORDER IS THE WHOLE POINT. §2023:13.18.2.3 SR1 admits the picture symbol '1'
    /// as well as 'N' and 'X', so a category-BOOLEAN formal can carry ANY LENGTH — and §2023:13.18.2.4 GR1b then makes n "the
    /// length of the corresponding argument", not the one symbol its PICTURE spells (measured: `01 AL PIC 1 ANY LENGTH`
    /// received B"1000" as B"1" while the category test came first). Otherwise §2023:14.8.2.3.3 rule 2d makes the crossing a MOVE
    /// with the argument as its sending operand, so the value is that MOVE's sender (<see cref="BoundBoolOperand"/>, at
    /// §2023:8.8.2 GR10's width) and the record is the MOVE's own (<see cref="MovedRecordBuilder.RecordValue"/>): the one receiving
    /// store of every category — a BOOLEAN receiver pads and truncates in boolean ZEROS (§2023:14.6.8.6), an ALPHANUMERIC or
    /// NATIONAL one in spaces with the boolean characters moved as-is (§2023:14.9.25.4 GR6a — "If the sending item is of class
    /// boolean, its boolean value shall be moved"), an alphanumeric-edited or national-edited one EDITS them (GR6 —
    /// `B"10"` into PIC XBX is "1 0"), and a JUSTIFIED one right-justifies — and a plain GROUP formal takes the characters
    /// as §2023:14.9.25.4 GR4's group move does, an alphanumeric copy to the group's image width, space-filled (kb/Work
    /// PB1113). There is no second store of a boolean beside the MOVE's (PB1014: the hand-written one skipped the editing).
    /// A NUMERIC formal never reaches here: §2023:14.8.2.3.3 rule 2 a) refuses a boolean sender at bind (COBOL0828).</para></summary>
    internal string BooleanArgumentRecord(BoundBoolExpr value, DataItem formal)
    {
        var sender = new BoundBoolOperand(value, AtItemWidth: true);
        if (formal.IsAnyLength) return OperandText.AsString(sender, num);
        if (formal.IsPlainGroup)
            return RuntimeApi.StrStore(OperandText.AsString(sender, num), $"{BoundaryImageWidth(formal)}");
        return IsMovedFormal(formal)
            ? records.RecordValue(sender, formal)
            : throw new InvalidOperationException(
                $"CallEmitter.BooleanArgumentRecord: a BY CONTENT boolean argument reached formal '{formal.CobolName}', which no MOVE fills (bind refuses it)");
    }

    /// <summary>⛔ THE ONE VALUE OF A FIGURATIVE-CONSTANT / ALL-LITERAL ARGUMENT (kb/Work PB1418 + PB1617) — the C#
    /// string expression every activation that knows its formal crosses: the Format-2 CALL and the user-defined
    /// function (<see cref="ArgText"/>) and the INVOKE (<c>OoEmitter</c>'s content-fill arm).
    /// <para>The rule is §2023:14.2.3 GR9's second branch: for "a program and the NESTED phrase", a prototyped program, "a
    /// method" or "a function", the allocated record is "a data item with the same description and the same number
    /// of bytes as the formal parameter, where the maximum length is used if the formal parameter is described as a
    /// variable-occurrence data item", and the argument is moved into it by "a MOVE statement" unless the formal is
    /// numeric (then "a COMPUTE statement"). A figurative constant moved to "a fixed-length data item" is "repeated
    /// character by character" to that item's character positions and truncated from the right (§2023:8.3.3.6.4 GR2) —
    /// so the value that crosses is the fill at the RECORD's width (<see cref="FigurativeFillWidth"/>), in the
    /// formal's own category for HIGH-/LOW-VALUE (a national formal reads the national sequence, §2023:8.3.3.6.4 GR1).
    /// Where no fixed width exists — no formal known (GR9's FIRST branch, whose record is "of the same length as the
    /// argument"), a numeric formal (the COMPUTE reads the value), an ANY LENGTH formal (whose record takes "the
    /// same … length as the argument") or a dynamic-length one (not a fixed-length item) — the figurative's length
    /// is the one §2023:8.3.3.6.4 GR3 b)/c) gives it: one character, or one occurrence of literal-1.</para>
    /// <para>Before PB1617 the width was stated for an ELEMENTARY formal only, so a GROUP formal received one
    /// occurrence that the callee space-padded (measured: <c>CALL … AS NESTED USING BY CONTENT ALL "*"</c> into
    /// <c>01 G. 05 A PIC X(2). 05 B PIC X(2).</c> displayed <c>*   </c>), and the INVOKE lane had no arm at all.</para></summary>
    internal static string FigurativeArgumentImage(BoundOperand fill, DataItem? formal, DataBindResult data)
    {
        int? width = FigurativeFillWidth(formal);
        return fill switch
        {
            // §2023:8.3.3.6.4 GR2's repetition is the ONE runtime rule EmitText.RepeatToWidth folds (kb/Work PB297).
            BoundAllLiteral all => CsLiteral(width is { } w ? RepeatToWidth(all.Literal, w) : all.Literal),
            BoundFigurative fig =>
                $"new string({FigurativeLiterals.Literal(formal is null ? MoveClassifier.FillFor(fig, PicCategory.Alphanumeric) : MoveClassifier.FillFor(fig, formal))}, {width ?? 1})",
            _ => throw new ArgumentException(
                $"{fill.GetType().Name} is not a figurative constant or ALL literal", nameof(fill)),
        };
    }

    /// <summary>The character positions of §2023:14.2.3 GR9's allocated record for a figurative-constant / ALL-literal
    /// argument — the width <see cref="FigurativeArgumentImage"/> fills to — or null when the record has no fixed
    /// character width to fill (see there). It is the formal's TEXT-crossing window
    /// (<see cref="BoundaryImageWidth"/>, the width the callee's carrier and the INVOKE argument window use), so the
    /// fill and the window cannot disagree: an alphanumeric group's record image width, a bit / national group's
    /// as-if position count (§2023:14.8.2.1 NOTE: "A bit group or national group is treated as an elementary item"), a
    /// non-numeric elementary item's character positions.
    /// <para>An OCCURS DEPENDING group needs no run-time extent: GR9 allocates the record at the MAXIMUM length, which
    /// is the record image width. A VARIABLE-LENGTH group (§2023:8.5.1.12) has no fixed record at all — and needs none,
    /// because §2023:8.5.1.12.1 bars any move into it from an operand that is not a compatible group, which
    /// <c>ParameterConformance</c> reports at bind — so it answers null.</para></summary>
    private static int? FigurativeFillWidth(DataItem? formal) =>
        formal is null || formal.IsAnyLength || formal.IsDynamicLength ? null
        : formal.IsElementary
            ? formal.Pic is { Category: not PicCategory.Numeric } && BoundaryImageWidth(formal) is > 0 and var window ? window : null
        : VariableLengthCompatibility.IsVariableLength(formal) ? null
        : BoundaryImageWidth(formal);

    /// <summary>The PROCEDURE DIVISION USING formal this argument place denotes AS A WHOLE, or null
    /// (ISO §2023:8.8.4.8.4 GR1c / §2023:14.9.4.4 GR12 — kb/Work PB165).
    /// <para>⛔ THE TEST IS IDENTITY AGAINST THE UNIT'S FORMAL LIST, not a <c>__lnk</c> prefix match on the
    /// emitted field name. The name match could only ever see a CARRIER-RESIDENT formal — only those are reached
    /// through a <c>__lnk{Uid}</c> carrier — so a GROUP formal, whose carrier is a copy-in field with
    /// an ordinary name, fell through and lost its omitted state on every forward. Identity sees both, and it
    /// keeps seeing both when a future residency rule changes.</para>
    /// <para>Identity against the formal's own <c>DataItem</c> is itself the whole-item test: a SUBITEM
    /// resolves to the subordinate item, never to the level-01 root, and a level-01 entry cannot carry OCCURS,
    /// so no subscripted place has a formal root as its item. A REFERENCE-MODIFIED view is excluded
    /// explicitly — §2023:8.8.4.8.4 GR1c speaks of an argument that "is itself a formal parameter", and a window
    /// into one is not; referencing INSIDE an omitted formal is exactly the error GR12 states.</para></summary>
    private LinkageFormal? WholeFormal(Place p) =>
        p is RefModPlace ? null : ctx.Element.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, p.Item));

    /// <summary>⛔ THE ONE RENDERING OF THE PRESENCE FACT (§2023:8.8.4.8.4 GR1; kb/Work PB757): a C# boolean that is
    /// true when the formal's argument was omitted. The program arm tests its null carrier; the method arm reads
    /// its presence parameter. The §2023:8.8.4.8 condition, the CALL forward and the INVOKE forward all render it
    /// here, so no consumer spells either arm itself.</summary>
    public static string OmittedTest(OmittedProbe probe) => probe switch
    {
        OmittedProbe.Carrier c => $"{c.CarrierField}.IsNull",
        OmittedProbe.MethodFlag m => m.FlagParam,
    };

    /// <summary>Guard a freshly built argument carrier with the FORWARDED formal's presence (ISO §2023:8.8.4.8.4
    /// GR1c — omission is transitive; §2023:14.9.4.4 GR12 — a reference "as an argument" is exempt, so the built
    /// carrier's read must not happen at all when the formal is omitted). <paramref name="built"/> is returned
    /// unguarded when the argument is not a formal forward.
    /// <para>The guard is a C# conditional, not a runtime helper taking a factory: the omitted case allocates
    /// nothing and the present case allocates exactly what it allocated before — a <c>Func&lt;T&gt;</c> closure
    /// per argument per CALL would be a new allocation on the hot path for a rule that needs none.</para></summary>
    private static string Forwarded(OmittedProbe? formal, string built) =>
        formal is null ? built : $"({OmittedTest(formal)} ? {RuntimeApi.Access.ManagedPointerNull} : {built})";

    // ⛔ WHETHER AN ARGUMENT IS A NUMERIC LITERAL IS THE BINDER'S STATEMENT, NEVER A RECOVERY FROM A BOUND EXPRESSION (kb/Work
    // PB165, PB3760): the emitted carrier and the §2023:14.8.2.3.3 conformance verdict must agree about what §2023:14.9.4.4 GR8 says an
    // argument IS, and both read the operand's kind. A literal's sign is inside it (§2023:8.3.3.3.2 SR2), and the parse-tree
    // reduction that says so (SoleOperand.NumericLiteralOrZero) also sees what the bound tree cannot: `-1.234E-5` (a lexer
    // spelling the expression binder takes as BoundNegate(BoundNumLiteral)) is one literal, and `(3)` is an expression.

    /// <summary>⛔ THE ONE numeric-LITERAL argument carrier build, for every notation and every pass mode
    /// (kb/Work PB263 + PB264). A numeric literal argument crosses as the <c>(unscaled value, scale)</c> pair
    /// that <see cref="NumericLiteral.TryUnscaledParts"/> derives EXACTLY from the literal — its §2023:8.3.3.3.2 rule-4
    /// value for the fixed-point form, its §2023:8.3.3.3.3 rule-5 value ("the algebraic product of the value of its
    /// significand and the quantity derived by raising ten to the power of the exponent") for the
    /// floating-point form — so the two notations of one value cross identically, and the callee's own
    /// conformance (<c>CobolArgAdapt.Num</c> for §2023:14.2.3 GR9, <c>NumValue</c> for GR10's "COMPUTE statement
    /// without the ROUNDED phrase") receives the value the program actually wrote.
    /// <para>THE CARRIER AND THE DIGIT META COME FROM THE RENDERED VALUE, never from the source text. The digit
    /// count used to be <c>Text.Count(char.IsAsciiDigit)</c>, which counts a floating-point literal's EXPONENT
    /// digits as significand digits, and the cell type was re-derived from that miscount — so
    /// <c>BY CONTENT 1.5E+3</c> asked for a <c>long</c> cell and got a <c>double</c> expression, a raw Roslyn
    /// CS1503 on conforming source with no COBOL diagnostic at all (PB263). <c>IntLiteralCore</c> now decides
    /// the rendering and its carrier together, so they cannot disagree.</para></summary>
    private static string NumericArgText(CobolPassMode mode, string literalText, SignEncoding signEncoding)
    {
        // ONE decomposition, then ONE carrier decision over it. ⛔ Deliberately NOT `UnscaledLit` here: that
        // would decompose the literal a SECOND time and take only half of the result, leaving the rendered
        // expression and the cell type derived independently again — which is the precise shape of the defect
        // this method exists to remove.
        if (!NumericLiteral.TryUnscaledParts(literalText, out string unscaled, out int scale))
            // Not a canonical numeric literal — the binder has already diagnosed it (COBOL1661 for an
            // out-of-range exponent, the §2023:8.3.3.3.3 SR2/SR3 form checks otherwise). Stage loud rather than
            // emit a cell whose type cannot be derived; never a silent value.
            return $"new CobolArg({RuntimeApi.PassModeText(mode)}, ManagedPointer<string>.Cell("
                + LoudValue("string", $"CALL USING numeric literal '{literalText}'") + "), null)";
        var (cell, _, carrier) = IntLiteralCore(unscaled);
        int digits = unscaled.Count(char.IsAsciiDigit);
        return $"new CobolArg({RuntimeApi.PassModeText(mode)}, "
            + $"ManagedPointer<{carrier}>.Cell({cell}), {ValueMeta(signEncoding, digits, scale, signed: unscaled.Contains('-'))})";
    }

    /// <summary>The carried description of a numeric argument with NO data item behind it — a literal or a
    /// computed expression (kb/Work PB873): a DISPLAY item of the value's own digit count and scale, signed when
    /// the value can be negative. §2023:14.2.3 GR9's first branch allocates such an argument's record "of the same
    /// length as the argument" and moves it "without conversion", so its image is that DISPLAY form; the pair
    /// this replaced (digits, scale) spelled only the unsigned digit run and so could not carry a negative
    /// literal's sign to a formal that reads the argument as characters.</summary>
    private static string ValueMeta(SignEncoding signEncoding, int digits, int scale, bool signed) =>
        EmitHole.Text(NumProfileTree.Of(new PicInfo(PicCategory.Numeric, Usage.Display, Length: digits, Digits: digits, Scale: scale, Signed: signed), signEncoding));

    /// <summary>An accessor carrier over a caller place — the BY REFERENCE / RETURNING aliasing form (design D1:
    /// <c>OverField</c> over the native field; a whole group crosses as its character image, distributed back
    /// through <c>FromImage</c> — the deep-dive group round-trip). One arm per <see cref="CallCrossing"/>, so
    /// the ACTIVATING element's carrier and the ACTIVATED element's formal are built from the ONE
    /// classification and cannot drift apart (kb/Work PB663).</summary>
    public string RefCarrier(Place p) => ActivationCrossing.Of(p) switch
    {
        // §2023:14.8.2.2's variable-length sentence, realized (kb/Work PB204): the carrier is the group's
        // current-extent components, aliased through the SAME OverField shape every other form uses.
        // ⛔ It reads the argument's STORAGE (kb/Work PB2690): a formal's fixed table past a dynamic-capacity table's
        // capacity sees, and creates, the occurrences the table creates (ISO §2023:14.2.3 GR8, §2023:8.5.1.9.3, §2023:8.5.1.9.5).
        CallCrossing.VarGroup => RuntimeApi.VarGroupOverField(
            PlaceRenderer.VarGroupBoundaryImage(p, "CALL argument", byReference: true),
            PlaceRenderer.WriteVarGroupImage(p, "__v", "CALL boundary copy into")),
        CallCrossing.Text =>
            $"ManagedPointer<string>.OverField(() => {CallStringRead(p)}, __v => {{ {BoundaryCopyWrite(p, "__v")} }})",
        // Native AND Managed share one rendering — the item's own carrier over its own field — because both
        // ARE their storage rather than an image of it (§2023:14.2.3 GR8's "same storage area"). They are two arms
        // rather than one so the callee's matching arms have something to be matched against.
        _ => $"ManagedPointer<{CallCellCarrier(p)}>.OverField(() => {PlaceRenderer.Read(p)}, __v => {{ {PlaceRenderer.Write(p, "__v")} }})",
    };

    /// <summary>True when a place's storage crosses the CALL boundary as a character image (string carrier):
    /// groups, Tier-B windows, zoned-image leaves, alphanumeric / numeric-edited items. EVERY native
    /// fixed-point leaf crosses as its own CARRIER (<c>long</c> / <c>ulong</c> / <c>Int128</c> /
    /// <c>UInt128</c> — kb/Work R12): the former <c>Digits &gt; 18</c> leg routed the wide tiers onto a string
    /// crossing whose write half was NEVER implemented (the generated C# assigned a string to the native field
    /// and did not compile) and whose read half was the picture-digit image (lossy for a BinaryCapacity item's
    /// beyond-picture container values), while the CALLEE side built a <c>ManagedPointer&lt;long&gt;</c> cell
    /// its own carrier-typed reads could not use. One predicate, both sides, native and value-exact.
    /// <para>⛔ AND THE FLOAT LEAF JOINED THEM (kb/Work PB238). R12's argument was about the four FIXED-POINT
    /// carriers and left <c>p.Item.Pic is { IsFloat: true }</c> on the character route, where a binary64 value
    /// decoded through the RECEIVER's zoned profile (<c>CobolArgAdapt.NumValue</c>'s string arm calls
    /// <c>CobolNum.ParseDisplay</c>) — a numeric item read as digit characters it was never written as. The
    /// float lane's own carrier is <c>double</c>/<c>float</c>, <c>CallCellCarrier</c> already answers with it
    /// (<c>DataItem.Carrier</c>), and <c>CobolArgAdapt.ReadRealCell</c> is the callee half — so the same
    /// R12 sentence now covers all six carriers rather than four. A float reaching a CHARACTER formal has no
    /// arm on either side and takes the OMITTED (loud) carrier: §2023:14.8.2.3.2 requires the same category and
    /// usage for a BY REFERENCE pairing and §2023:14.8.2.3.3's MOVE rules give a float sender no alphanumeric
    /// receiver, so that pairing is a conformance violation to report, never a crossing to invent.</para>
    /// </summary>
    internal static bool CallPlaceIsString(Place p) =>
        // A string-carried item (the ONE carrier decision, kb/Work PB3255): both ABI sides are C# strings, char-correct. A
        // view's storage is its backing's characters.
        p is RedefViewPlace || ActivationCrossing.StringCarried(p.Item);

    /// <summary>The C# carrier type of a place that crosses in its OWN storage type rather than as an image —
    /// <see cref="CallCrossing.Native"/> and <see cref="CallCrossing.Managed"/> alike. It is the item's own
    /// <c>EmitElementType</c> (kb/Work R12: the cell type IS the field type, so the aliasing lambdas and the
    /// callee's carrier-typed reads compile and carry the full container range by construction), which for a
    /// managed item is its <c>PicInfo.Carrier</c> — <c>ManagedPointer</c>, <c>ProgramPointer</c>,
    /// <c>FunctionPointer</c> or the object reference's own class type. §2023:14.8.2.3.2 forces the two sides to the
    /// same category and the same object class, so the same <c>T</c> arrives on both ends by construction.</summary>
    internal static string CallCellCarrier(Place p) => p.Item.EmitElementType();

    /// <summary>The string image a place contributes ACROSS THE CALL BOUNDARY. An occurs-depending group reads
    /// its FULL maximum-allocation image here, never the ODO window: BY REFERENCE "operates as if the [formal]
    /// occupies the same storage area as the argument" (ISO §2023:14.2.3 GR8 — the STORAGE is the maximum allocation)
    /// and a BY CONTENT copy is of the whole record (GR9); the current-extent window of §2023:13.18.38.4 GR8 is a
    /// SENDING-OPERAND rule for MOVE/compare/INSPECT, not a storage-aliasing rule (IC207A: CALL … USING TABLE-01
    /// with DN3=3 must still carry all 15 character positions in, and carry the callee's full table back out).
    /// Every call site of this helper (the BY REFERENCE carrier, BY CONTENT snapshot, callee copy-out, and
    /// RETURNING delivery) is such a boundary.
    /// <para>⛔ A GROUP CROSSES AS ITS STORAGE IMAGE, NOT AS ITS OPERAND VALUE (kb/Work PB173 — measured, and
    /// PRE-EXISTING at cefa0e12: `01 G GROUP-USAGE BIT. 05 B1 PIC 1(4). 05 B2 PIC 1(4).` holding 11001010 and
    /// passed BY REFERENCE arrived in the callee as 00110001 and came home as 00110000). §2023:14.2.3 GR8 makes the
    /// formal occupy "the same storage area as the argument", so the carrier is the group's character IMAGE —
    /// the exact inverse of the write half's <c>FromImage</c>. Routing through <c>OperandText.FieldImage</c>
    /// instead delivered a BIT group's OPERAND value (§2023:13.18.29.4 GR1b's m boolean positions, <c>AsBits</c>)
    /// into a <c>FromImage</c> that reads ceil(m/8) PACKED characters — two alphabets, one carrier, silent
    /// argument corruption on legal source that §2023:14.9.4.3 SR6 explicitly admits ("If the BY REFERENCE phrase is
    /// specified or implied for an identifier-2 that is a bit data item, identifier-2 shall be described such
    /// that it is aligned on a byte boundary …", which a level-01 bit group satisfies by construction).
    /// <c>PlaceRenderer.GroupImage</c> is THE ONE reader and already owns all four arms — the Tier-B window, the
    /// <c>OdoGroupPlace</c> unwrap to the FULL allocation, the capability guard and the struct image — so this
    /// is now the exact mirror of <see cref="CallStringWrite"/>'s group arm, arm for arm.</para></summary>
    internal static string CallStringRead(Place p) =>
        // ⛔ A REFERENCE-MODIFIED OPERAND IS AN ELEMENTARY ALPHANUMERIC ITEM OVER THE SLICE (§2023:8.4.3.3.4 GR6),
        // whatever the inner item is — it must NOT take the group arm below. Its own substrate wrap
        // (GroupImagePlace / BitImagePlace / NumericImagePlace) is already inside the RefModPlace, so
        // `PlaceRenderer.Read` gives the slice and `PlaceRenderer.Write` splices it back: an exact pair. This
        // arm is stated FIRST and explicitly on BOTH halves because the alternative is invisible — widening the
        // read half's group test to `p.Item.IsGroup` (RefModPlace.Item forwards to the INNER item, so a
        // ref-modded group answers true) rendered `CobolStr.RefMod(G.AsImage(),1,3).AsImage()`, a backend
        // CS1061 on `string`, and the write half had been emitting the `.FromImage(` half of exactly that pair
        // since before this change (measured at cefa0e12: `CALL "S" USING G(1:3)` = one CS1061; with the group
        // test widened, two).
        p is RefModPlace ? OperandText.FieldImage(p)
        // ⛔ A BIT / NATIONAL GROUP CROSSES AS THE ELEMENTARY ITEM IT IS TREATED AS (kb/Work PB1166). §2023:14.8.2.1 /
        // §2023:14.8.3.1 NOTE: "A bit group or national group is treated as an elementary item", and §2023:14.8.2.3.2
        // "Additionally" b)/c) and §2023:14.8.3.3 "Additionally" 2)/3) pair it with an elementary bit / national item of
        // the same position count — so both ends of every such crossing must speak the ELEMENTARY alphabet, the
        // m boolean or m national positions of its §2023:13.18.29.4 GR1b/GR2b as-if picture. Its storage image speaks
        // another (ceil(m/8) packed characters; two bytes per national position), and while the comparator
        // refused every group ⇄ elementary pairing that difference was invisible; admitting the pairing on the
        // image made `CALL … RETURNING GN` deliver "ABCDE" as NUL-interleaved bytes. The FULL allocation, like
        // every boundary read here (§2023:14.2.3 GR8), so an occurs-depending wrapper is unwrapped.
        : IsAsIfGroupCrossing(p) ? PlaceRenderer.SendingGroupValue(FullAllocation(p))
        : p.Item.IsGroup
            ? PlaceRenderer.GroupImage(p)   // the FULL image (GR8 is a sending-operand rule, not a boundary one) — window or struct (kb/Work PB80)
        // ⛔ AN IMAGE-CARRIED NUMERIC LEAF CROSSES AS ITS STORAGE BYTES (kb/Work PB970), for the same reason the
        // group arm above does: §2023:14.2.3 GR8 — "the activated runtime element operates as if the formal parameter
        // occupies the same storage area as the argument" — and GR9's first branch moves the argument "without
        // conversion". The window already HOLDS those bytes (zoned digits, radix-2, BCD, IEEE), so the read is the
        // window itself. It used to be `OperandText.FieldImage` — the OPERAND (DISPLAY) text — while the other
        // half of the same channel, `CobolArgAdapt.Text`'s native-cell arm, delivers the STORAGE image (kb/Work
        // PB873): one carrier, two alphabets, so `PIC S9(5) COMP-3` −42 reached a redefined COMP-3 formal as
        // bytes 00 00 0C and came home as garbage. The predicate is exactly the one the write half keys on.
        : IsImageCarriedNumeric(p)
            ? PlaceRenderer.Read(p)
            : OperandText.FieldImage(p);

    /// <summary>True when an ELEMENTARY numeric place's storage is a character window holding its record image
    /// (an image-stored leaf, or a Tier-B REDEFINES view) — the numeric population of the <see cref="CallCrossing.Text"/>
    /// form, whose boundary image is its STORAGE (kb/Work PB970). ONE predicate for the read and the write half.
    /// The item whose description the reference has — none for a reference-modified view, the renamed item for a level-66
    /// alias — is <see cref="Place.DescribedItem"/>'s (kb/Work PB602, PB5335).</summary>
    internal static bool IsImageCarriedNumeric(Place p) =>
        p.DescribedItem is { IsGroup: false, Pic.Category: PicCategory.Numeric } item
        && PlaceRenderer.HoldsNumericImage(p);

    /// <summary>⛔ THE BY CONTENT READ of a character-image argument — <see cref="CallStringRead"/>, except that an
    /// OCCURS DEPENDING group sends only its current extent. ISO §2023:14.8.2.2 states the two lengths apart: "For an
    /// argument or formal parameter that is described as an occurs-depending group item passed by reference, the
    /// maximum length is used. For an occurs-depending group item passed by content, the length of the argument
    /// is determined by the rules of the OCCURS clause for a sending data item" — §2023:13.18.38.4 GR8's current-count
    /// part, which <see cref="PlaceRenderer.SendingGroupImage"/> owns. Both the CALL and the INVOKE BY CONTENT
    /// arms read through here (kb/Work PB965 finisher — measured: `CALL … USING BY CONTENT OG` with the ODO count
    /// at 2 of 5 delivered all five occurrences).</summary>
    internal static string CallContentRead(Place p) =>
        // SendingGroupValue is the ONE sending dispatch: an alphanumeric group's current-extent image, a bit /
        // national group's current-extent boolean / national positions (the elementary alphabet — kb/Work PB1166).
        p is OdoGroupPlace ? PlaceRenderer.SendingGroupValue(p, "CALL BY CONTENT argument") : CallStringRead(p);

    /// <summary>A place that crosses the boundary as a bit / national group's ELEMENTARY value (kb/Work PB1166 —
    /// see <see cref="CallStringRead"/>). A redefinition view over one crosses the same way (kb/Work PB1653): its
    /// window's coding IS the elementary alphabet (<see cref="BitWindow"/> boolean positions, <see cref="NationalWindow"/>
    /// national positions), so the view's value is exactly what <c>PlaceRenderer.SendingGroupValue</c> /
    /// <c>PlaceRenderer.Write</c> read and store — excluding it sent a national group's 2m storage bytes against a
    /// formal that counts m positions.</summary>
    private static bool IsAsIfGroupCrossing(Place p) => p.Item.IsAsIfElementary;

    /// <summary>The full-allocation place of a boundary operand (§2023:14.2.3 GR8): an occurs-depending wrapper unwrapped.</summary>
    private static Place FullAllocation(Place p) => p is OdoGroupPlace o ? o.Inner : p;

    /// <summary>The character width of a formal's TEXT crossing — the unit <see cref="CallStringRead"/> measures it
    /// in: a bit / national group's as-if position count (kb/Work PB1166), else its record image width. ONE
    /// answer for the CALL callee's carrier window and the INVOKE argument / copy-out windows.
    /// <para>⛔ An ELEMENTARY <c>USAGE BIT</c> item crosses as its boolean POSITIONS too (kb/Work PB3586), exactly as a bit
    /// group does: <see cref="DataItem.ImageWidth"/> is its OCCUPANCY (<c>ceil(n/8)</c> storage characters,
    /// <c>BitLayout.Characters</c>), so a <c>PIC 1(8) USAGE BIT</c> RETURNING item stated length 1 and the delivery fitted
    /// its eight-position result to one position: the caller read all zeros.</para></summary>
    internal static int BoundaryImageWidth(DataItem item) =>
        item.IsAsIfElementary ? item.AsIfPic!.Length
        : BitLayout.IsBitLeaf(item) ? item.Pic!.Length
        : item.ImageWidth;

    /// <summary>The character window of an ELEMENTARY string-carried formal — its carrier's width: the PICTURE's
    /// length for every character category, and for an image-stored NUMERIC formal its storage image
    /// (<see cref="DataItem.ImageWidth"/>, the one width authority), which for a BINARY / PACKED formal is its BYTES,
    /// not its digit count (kb/Work PB1466: a promoted <c>USAGE BINARY-DOUBLE</c> formal is 8 positions, not 19). ONE
    /// answer for the CALL callee's resident carrier and the INVOKE argument / copy-out windows.</summary>
    internal static int ElementaryFormalWindow(DataItem formal) =>
        Math.Max(1, formal.StoreAsImage ? formal.ImageWidth : formal.Pic!.Length);

    /// <summary>⛔ A BOUNDARY COPY of a character image into its storage — the write half of a BY REFERENCE argument's view
    /// (<see cref="RefCarrier"/>, the typed INVOKE's argument store, the universal box's copy-out) and a formal's copy-in:
    /// <see cref="CallStringWrite"/>, except that a GROUP of a cell-backed class takes the image as the copy it is, which
    /// records no receiving reference (<see cref="PlaceRenderer.WriteGroupCopy"/>; kb/Work PB2690). The test is on the
    /// group's FULL allocation, the storage <see cref="CallStringWrite"/> itself stores into, so every group arm of it is
    /// covered: a plain group, an occurs-depending group (its <c>OdoGroupPlace</c> wrapper; branch review R1-2), and a bit
    /// or national group crossing as its elementary value (the as-if arm, whose store is the same view's coded write). A
    /// group's write half is a whole-image copy at the activated element's return, whichever occurrences it stored into, so
    /// recording it would make every occurrence a receiving reference; an ELEMENTARY or reference-modified argument's view
    /// is written per store, so its write half IS the activated element's receiving reference and keeps recording.</summary>
    internal static string BoundaryCopyWrite(Place p, string value) =>
        p.Item.IsGroup && FullAllocation(p) is RedefViewPlace v
            ? PlaceRenderer.WriteGroupCopy(v, value)
            : CallStringWrite(p, value);

    internal static string CallStringWrite(Place p, string value) =>
        // The boundary WRITE half of the §2023:14.2.3 GR8/GR9 full-allocation rule above: a group (including an
        // occurs-depending group — OdoGroupPlace.Write delegates to the full-width struct) distributes the whole
        // image through FromImage, never the GR8a current-extent splice.
        // ⛔ NO `&& p.Item.IsImageCapable` HERE — THE ONE WRITER OWNS THE GUARD (kb/Work PB177 arm B, the EIGHTH
        // two-arm-dispatch instance in this repo). This arm used to carry the capability test itself and an
        // imageless group therefore FELL THROUGH to the raw `PlaceRenderer.Write(p, value)` at the bottom, which
        // for a group MemberPlace renders `_G = <string>;` — a backend CS0029 (measured: a sub-program whose
        // `PROCEDURE DIVISION USING G` names a group with a USAGE POINTER leaf, compiled ALONE, so the
        // caller-side ArgText screen above gives it no cover). Its READ twin `CallStringRead` correctly staged
        // the Tier-C loud through `OperandText.FieldImage`, and the comment right here claimed the two were
        // "kept in lockstep deliberately" while they were not. Routing EVERY non-RedefViewPlace group to
        // `WriteFullGroupImage` makes the lockstep a STRUCTURAL fact — `WriteGroupImage`'s own arm order stages
        // the same loud — instead of something a drift test has to assert. All FIVE live callers inherit it with
        // no edit: ProgramEmitter's callee formal copy-in (ProgramEmitter.cs), the CALL BY REFERENCE cell
        // (CallEmitter.cs), the two INVOKE argument write-backs (OoEmitter.cs — the BY REFERENCE copy-out and
        // the RETURNING delivery), and ReportWriterEmitter's `CONTROL IS <group>` restore. (⚠ this sentence used
        // to say "three", which under-counted the two OO sites — the enumeration is now the grep.)
        // The RECEIVING twin of CallStringRead's first arm: a ref-modded operand splices its slice back
        // (§2023:8.4.3.3.4 GR6 — an elementary alphanumeric item over the slice), and takes NEITHER the group image
        // store NOR the numeric decode/re-encode below, whose predicates both read through to the INNER item.
        p is RefModPlace ? PlaceRenderer.Write(p, value)
        // The receiving twin of CallStringRead's bit / national group arm (kb/Work PB1166): the ONE as-if writer
        // (PlaceRenderer.Write's as-if arm — FromBits / FromNat) distributes the elementary value to the subordinates.
        : IsAsIfGroupCrossing(p) ? PlaceRenderer.Write(FullAllocation(p), value)
        : p.Item.IsGroup && p is not RedefViewPlace
            ? PlaceRenderer.WriteFullGroupImage(p, value, "CALL boundary copy")   // the FULL image — an ODO wrapper is unwrapped (kb/Work PB80)
        // ⛔ AN IMAGE-CARRIED NUMERIC LEAF: the boundary text IS its storage image, of EVERY byte form (kb/Work
        // PB970 — the mirror of CallStringRead's arm). §2023:14.6.5 delivers "the content of the data item" and
        // §2023:14.2.3 GR8: a BY REFERENCE formal "occupies the same storage area as the argument" — content in,
        // content out — so the text is stored as it stands, fitted to the item's character positions: no decode,
        // and so no value conversion to lose content that is not a valid representation (a RETURNING item
        // holding spaces came home as 000 — kb/Work PB962). This used to be TWO arms: the zoned one stored the
        // text, and a BINARY/PACKED one decoded it as DISPLAY digits and re-encoded it (kb/Work PB181) — right
        // only while the channel carried operand text, and wrong for every native argument, whose adapter has
        // delivered the storage image since kb/Work PB873. A float leaf fell to the raw write below with no arm.
        : IsImageCarriedNumeric(p)
            ? PlaceRenderer.Write(p, RuntimeApi.StrStore(value, $"{p.Item.ImageWidth}"))
            : PlaceRenderer.Write(p, value);

    /// <summary>Emit CANCEL (ISO §2023:14.9.5): one registry call per target, left to right (GR2). Under enabled
    /// EC-PROGRAM checking (>>TURN, §2023:7.3.25) each target's <see cref="CobolCallException"/> runs the
    /// §2023:14.6.13.1.3 sequence (status, F3 selection, fatal default) instead of crashing raw.</summary>
    public void EmitCancel(BoundCancel c)
    {
        var w = ctx.Writer;
        var ecProg = EnabledProgramNames();
        foreach (var (literal, dynamic) in c.Targets)
        {
            string nameExpr = literal is { } l ? CsLiteral(l)
                : RuntimeApi.ExternalizedNameInEdition(OperandText.AsString(dynamic!, num), ctx.Data.DialectLevel);
            string call = $"{RuntimeApi.Access.ProgramRegistryCancel}({nameExpr}, {CsLiteral(ctx.Element.SelfPath)}, "
                + $"refusesEveryActiveProgram: {CallBool(c.RefusesEveryActiveProgram)});";
            if (ecProg.Count == 0)
            {
                w.Line(call);
                continue;
            }
            using (w.Block("try"))
                w.Line(call);
            // §2023:14.9.5.2 gives CANCEL no conditional phrase at all, so the arm is always the §2023:14.6.13.1.3
            // sequence; and every name it can raise (EC-PROGRAM-CANCEL-ACTIVE) is raised OUTSIDE any
            // activation, so the shared arm's !ControlTransferred filter is vacuously true here.
            EmitCallEcCatch(ecProg, byPhrase: false, phraseFlag: null);
        }
    }

    /// <summary>Emit GOBACK (ISO §2023:14.9.18): move the RETURNING source into the header RETURNING item (GR2 — the
    /// activation result), stage a RAISING exception condition for the activator (the EC model — picked up at
    /// the activating statement's pickup, and never raised when the activator emitted none — kb/Work PB892), then return to
    /// THIS program's activation entry (<see cref="DispatchState.ReturnToActivator"/>: directly, or by <see cref="ProgramReturn"/>),
    /// returning control to the activator (called program) or ending the run unit (main program, GR3).</summary>
    public bool EmitGoback(BoundGoback g)
    {
        var w = ctx.Writer;
        if (TerminationNodes.TryGoback(ctx, dispatch, ec, g, out var before, out var after))
        {
            foreach (var node in before) w.Node(node);
            if (g.ReturningMove is { } returning) move.Emit(returning);
            foreach (var node in after) w.Node(node);
            return true;
        }
        // §2023:14.9.18.4 GR6 — "If a GOBACK statement is executed within the range of a declarative procedure whose
        // USE statement contains the GLOBAL phrase and that USE statement is specified in the same program as
        // the GOBACK statement, the EC-FLOW-GLOBAL-GOBACK exception condition is set to exist." This is the
        // RUN-TIME half of the rule pair whose syntax half (§2023:14.9.18.3 SR1) the binder refuses; GR6 governs
        // LEGAL source — a GOBACK in an ordinary paragraph a global declarative PERFORMs — so it cannot be
        // decided at bind time (kb/Work PB409). The raise is FIRST: the condition exists when the statement is
        // executed, and with checking enabled and no applicable handler §2023:14.6.13.1.3 #7 terminates the run unit
        // before the return happens. With checking off the helper returns and the GOBACK proceeds.
        // ⛔ CHECKING-GATED at EMIT, like every other raise site: with the name not enabled at this statement the
        // condition is not raised at all (§2023:14.6.13.1.1) and a declarative-bearing program that never names it
        // keeps byte-identical generated source — which also keeps the raise out of an EC-FREE group, whose
        // generated file carries no ExceptionState using.
        if (ctx.Element.InGlobalDeclarativeRangeTest is { } inGlobalRange && ec.EnabledHere("EC-FLOW-GLOBAL-GOBACK"))
            w.Line($"if ({inGlobalRange}) {RuntimeApi.Access.ExceptionStateFlowGlobalGobackError}({CsLiteral(TerminationNodes.GlobalGobackDetail)});");
        // §2002:14.8.17.3 GR1/GR3 (kb/Work PB5715): a GOBACK in a function, or in a program under a calling element, "operates as if
        // executing" the EXIT FUNCTION / EXIT PROGRAM statement, so it also sets EC-FLOW-GLOBAL-EXIT (§2002:14.8.13.3 GR2). A
        // GOBACK in a main program operates as STOP (GR2) and sets nothing; `__asCalled` is true in every function activation.
        EmitFlowGlobalExit(TerminationNodes.GobackAsExit, calledOnly: true);
        // The move was BOUND by CallBinder.BindGoback (kb/Work PB880) into the header's RETURNING item. A RETURNING
        // source with no such item has no move: the binder folded it into Status (the main-program exit status,
        // kb/Work PB4335), emitted below with the written status phrase.
        if (g.ReturningMove is { } rm)
            move.Emit(rm);
        if (g.Raising is { } r)
            // §2023:14.9.18.4 GR3 (the P13 review C3 fix): in a program NOT under the control of a calling runtime
            // element, GOBACK operates as STOP and "a RAISING phrase, if specified, is ignored" — so the staging
            // (including the checking-off fatal termination arm) is __asCalled-gated, exactly like EmitExitProgram.
            using (w.Block("if (__asCalled)   // §2023:14.9.18.4 GR1b/GR3 — a main-program GOBACK ignores RAISING"))
                EmitRaisingStage(r, "GOBACK");
        // GOBACK … WITH {NORMAL|ERROR} STATUS [value] (§2023:14.9.18.4 GR10): the status reaches the OS ONLY in a main
        // program (GR3 — a called-program GOBACK returns to the activator, GR2, so its status phrase is inert);
        // guard on __asCalled, the same activation flag EmitExitProgram uses.
        if (g.Status is { } st)
            w.Line($"if (!__asCalled) {RuntimeApi.SetExitStatus(num.ExitStatus(st))};   // §2023:14.9.18.4 GR3/GR10 — a main program passes the status");
        w.Line($"{dispatch.ReturnToActivator(inMethod: false)}   // return to the activator; in a main program ≡ STOP (ISO §2023:14.9.18.4 GR2/GR3)");
        return true;
    }

    /// <summary>The EC-FLOW-GLOBAL-EXIT raise (§2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2): "If an EXIT statement is executed within the
    /// range of a declarative procedure whose USE statement contains the GLOBAL phrase and that USE statement is specified in the same
    /// function, method, or program as the function format, method format, or program format EXIT statement respectively, the
    /// EC-FLOW-GLOBAL-EXIT exception condition is set to exist." The ONE test of "within the range" is
    /// <see cref="ElementEmissionScope.InGlobalDeclarativeRangeTest"/>, the same as GOBACK's GR6. ⛔ CHECKING-GATED at EMIT: <see cref="EcEmitter.EnabledHere"/>
    /// is false from 2023, whose binder declares no such raise (<c>DialectBehavior.FlowGlobalExitIsNeverSet</c>), so a 2023 program
    /// keeps byte-identical generated source. <paramref name="calledOnly"/> is a GOBACK's own gate: it is an EXIT only when it returns
    /// to an activator (a function always does; a program does while <c>__asCalled</c>).</summary>
    private void EmitFlowGlobalExit(string statement, bool calledOnly)
    {
        if (ctx.Element.InGlobalDeclarativeRangeTest is not { } inGlobalRange || !ec.EnabledHere("EC-FLOW-GLOBAL-EXIT"))
            return;
        string called = calledOnly ? "__asCalled && " : "";
        ctx.Writer.Line($"if ({called}({inGlobalRange})) {RuntimeApi.Access.ExceptionStateFlowGlobalExitError}({CsLiteral(TerminationNodes.GlobalExitDetail(statement))});");
    }

    /// <summary>Emit EXIT PROGRAM [RAISING …] (ISO §2023:14.9.14 Format 2): GR2 — in a program NOT under the control
    /// of a calling runtime element the statement is CONTINUE and "no exception condition is raised even if the
    /// RAISING phrase is specified", so BOTH the staging and the return are <c>__asCalled</c>-gated; GR3 — in a
    /// called program it returns per the GOBACK rules, staging the RAISING condition for the activator.</summary>
    public void EmitExitProgram(BoundExitProgram ep)
    {
        var w = ctx.Writer;
        // §2002:14.8.13.3 GR2 / §2014:14.9.13.3 GR2 (kb/Work PB5715): FIRST, like GOBACK's GR6 — the condition exists when the statement
        // is executed, before GR6's return. __asCalled-gated: in a program not under a calling runtime element GR5 treats the statement as
        // CONTINUE and "No exception condition is raised" (§2002:14.8.13.3 GR5, §2014:14.9.13.3 GR5), the more specific rule.
        if (TerminationNodes.TryExitProgram(ctx, dispatch, ec, debug, ep, out var nodes))
        {
            foreach (var node in nodes) w.Node(node);
            return;
        }
        EmitFlowGlobalExit(TerminationNodes.ExitProgram, calledOnly: true);
        if (ep.Raising is null)
        {
            using (w.Block("if (__asCalled)   // ISO §2023:14.9.14.4 GR2: CONTINUE in a non-called program; GR3: return in a called one"))
            {
                debug.LandBeforeTransfer();   // the return is the transfer: the enclosing statements' after-statement debugging sections run first
                w.Line(dispatch.ReturnToActivator(inMethod: false));
            }
            return;
        }
        using (w.Block("if (__asCalled)   // GR2 — a non-called program raises nothing, even with RAISING"))
        {
            debug.LandBeforeTransfer();
            EmitRaisingStage(ep.Raising, "EXIT PROGRAM");
            w.Line($"{dispatch.ReturnToActivator(inMethod: false)}   // return to the activator (ISO §2023:14.9.14.4 GR3)");
        }
    }

    /// <summary>Stage a <c>RAISING</c> phrase's exception condition for the ACTIVATOR (ISO §2023:14.9.18.4 GR1b) /
    /// §2023:14.9.14.4 GR3 — consumed by the activating statement's pickup; the staging names the activating
    /// ACTIVATION, so when that activator emitted no pickup nothing else can take it — kb/Work PB892 Arm B).
    /// Staging is UNCONDITIONAL and raises nothing here.
    /// <para>⛔ IT USED TO BRANCH ON A BIND-TIME <c>Enabled</c> FLAG, AND THAT FLAG WAS THIS ELEMENT'S OWN
    /// <c>&gt;&gt;TURN</c> STATE (kb/Work PB408). GR1 b) names one element and it is the other one: "an exception
    /// condition is raised in the activating runtime element if checking for that exception condition is enabled
    /// in the activating runtime element". So a declarative in an activator that had enabled the condition never
    /// ran when the callee had it off, and one in an activator that had DISABLED it ran when the callee had it
    /// on — measured in both directions inside a single compilation group, which §2023:7.3.25.4 GR6/GR8 make possible
    /// because a TURN directive scopes to the statements that FOLLOW IT IN THE COMPILATION GROUP. The disabled +
    /// fatal arm additionally terminated the run unit from inside the CALLEE citing §2023:14.6.13.1.3 #8; that rule's
    /// latitude governs a fatal condition that already EXISTS, and GR1 b) stops one coming into existence in an
    /// unchecked activator at all — the identical misapplication <c>ProgramTable.ApplyPropagationDefault</c> had
    /// already had removed on the runtime side.</para></summary>
    public void EmitRaisingStage(BoundRaising r, string verb)
    {
        var w = ctx.Writer;
        if (r.ObjectSource is { } os)
        {
            // The exception-OBJECT leg (§2023:14.9.18.4 GR1b.2; the EC-OO wave): objects are not TURN-gated
            // (§2023:7.3.25 takes names only); the activator's §2023:14.6.13.1.5 rules decide.
            w.Line($"{RuntimeApi.Access.ExceptionStateSetPropagatingObject}({RuntimeApi.AsExceptionObject(PlaceRenderer.Read(os))});   // {verb} RAISING identifier-1 — staged for the activator");
            return;
        }
        if (r.IsLast)
        {
            // §2023:14.9.18.4 GR1b.3: the name is the run-unit last exception status (GR1b3b — a clear status stages
            // nothing), and GR1b3a substitutes EC-RAISING-NOT-SPECIFIED for a level-3 EC-USER condition the
            // containing element's PD-header RAISING phrase does not name. That list crosses to the RUNTIME
            // because only the runtime knows which name is being propagated; the membership test is written
            // ONCE, there, over the names themselves.
            string names = r.PdRaising is { Count: > 0 } pdr
                ? $"new[] {{ {string.Join(", ", pdr.Select(CsLiteral))} }}"
                : "null";
            string loc = r.WithLocation
                ? $", {CsLiteral(r.StatementName!)}, {CsLiteral(r.Location!)}"
                : "";
            // An OBJECT status is admitted only when the header's RAISING phrase names its class or an interface it
            // implements (§2023:14.6.13.1.5 item 1 — the one census, ElementEmissionScope.PdRaisingObjectCsTypes); otherwise the GOBACK
            // is "as if EXCEPTION EC-OO-EXCEPTION were specified" (kb/Work PB1121).
            w.Line($"{RuntimeApi.Access.ExceptionStateSetPropagatingLast}({ec.ObjectApplicableTest($"{RuntimeApi.Access.ExceptionStateExceptionObject}")}, {names}{loc});"
                + "   // RAISING LAST EXCEPTION (§2023:14.9.18.4 GR1b.3.a — the PD-header RAISING list is GR1b3a's operand; §2023:14.6.13.1.5 item 1 for an object)");
            return;
        }
        // kb/Work R07: the §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands travel WITH the staged condition and are applied by
        // the activator-side raise, when THIS name's TURN said WITH LOCATION. §2023:7.3.25.4 GR7 keys them on the
        // directive governing the SOURCE STATEMENT ("all information necessary to identify a source statement …
        // is made available to the run unit"), and that statement is this GOBACK/EXIT — so the RAISING element's
        // own fold is the right one here even though the RAISE happens in the activator. Without LOCATION the
        // two-arg call stages null-null and the activator's Set falls back to ITS ambient statement context,
        // which is the §2023:14.6.13.1.3 #6 reading: the condition is raised as if by a RAISE at the end of the
        // activating statement.
        w.Line(r.WithLocation
            ? $"{RuntimeApi.Access.ExceptionStateSetPropagating}({CsLiteral(r.EcName!)}, {(r.Fatal ? "true" : "false")}, "
              + $"{CsLiteral(r.StatementName!)}, {CsLiteral(r.Location!)});   // staged for the activator (§2023:14.9.18.4 GR1b)"
            : $"{RuntimeApi.Access.ExceptionStateSetPropagating}({CsLiteral(r.EcName!)}, {(r.Fatal ? "true" : "false")});   // staged for the activator (§2023:14.9.18.4 GR1b)");
    }
}
