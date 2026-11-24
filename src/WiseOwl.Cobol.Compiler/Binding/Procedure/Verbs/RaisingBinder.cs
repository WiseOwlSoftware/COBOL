// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Generated;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Binding.Procedure;

using Core = CobolParserCore;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// The RAISE statement (§2023:14.9.29) and the GOBACK / EXIT RAISING phrase (§2023:14.9.18 / §2023:14.9.14 F2), with the
/// procedure division header's RAISING phrase (§2023:14.2.1) they are checked against: one exception-name resolution at
/// level 3 for the three statements, and one identifier-1 screen for the object form of RAISE and RAISING. The header
/// phrase lands on <see cref="BinderContext.EcState"/>; the WITH LOCATION operands come from the exception-name set
/// binder's <see cref="EcNameSetBinder.EcLocation"/>, the one §2023:15.30.3 RV2 location string.
/// </summary>
internal sealed class RaisingBinder(BinderContext ctx, StatementBinder host)
{
    // ── RAISE (§2023:14.9.29) ─────────────────────────────────────────────────────────────────────────────────────

    public BoundStatement BindRaise(Core.RaiseStatementContext r)
    {
        // raise-statement-2002: the pass owns the edition gate (Exec Step E).
        if (r.cobolWord() is not { } ecWord)
        {
            // RAISE identifier-1 — an exception OBJECT (§2023:14.9.29.3 SR2/SR3; §2023:14.6.13.1.5). NOT TURN-gated
            // (§2023:7.3.25 takes exception-NAMES only) and never fatal by itself (GR2).
            var oref = r.objectReference();
            // The plain term — null for an inline invocation or an object-view, which the computed arm below binds.
            var atom = oref.objectReferenceAtom()?.objectReferenceTerm();
            // SELF / SUPER are predefined only where §2023:8.9 reserves them; elsewhere an undeclared name (kb/Work PB4153).
            if (atom?.selfAndSuper() is { } selfOrSuper && host.Oo.UnreservedPredefinedObjectRefusal(selfOrSuper) is not null)
                return BoundRejected.Reported(ctx.Edition);
            if (atom?.predefinedNull() is not null || atom?.selfAndSuper()?.SUPER() is not null)
            {
                using var atWord = ctx.Edition.At(atom);   // SR2 is about the NULL / SUPER word (kb/Work PB4652)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.RaiseOperandRule,
                    $"RAISE {(atom.predefinedNull() is not null ? "NULL" : "SUPER")}: NULL and SUPER shall not be "
                    + "specified as the raised object (ISO §2023:14.9.29.3 SR2)");
            }
            ctx.EcState.Raise = true;   // the machinery gate — the object channel is live once used
            // identifier-1 written as an inline invocation or a function-identifier (kb/Work PB1197, PB1425): SR2 asks
            // the CLASS of the item it references, so the temporary is the raised object when it is one.
            if (host.Oo.OoBindComputedObjectReference(oref) is { } computed)
                return host.Oo.OoObjectReferenceTemporary(computed, oref, DiagnosticCatalog.RaiseOperandRule.Code,
                        "identifier-1 shall be an object reference (ISO §2023:14.9.29.3 SR2)") is { } raised
                    ? new BoundRaiseObject(raised) : BoundRejected.Reported(ctx.Edition);
            if (atom!.selfAndSuper()?.SELF() is not null)
            {
                if (!host.InMethod)
                {
                    using var atWord = ctx.Edition.At(atom);   // SR1 is about the SELF word (kb/Work PB4652)
                    return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.RaiseOperandRule,
                        "RAISE SELF may be specified only within a method definition (ISO §2023:8.4.3.8.3 SR1)");
                }
                return new BoundRaiseObject(null);
            }
            // kb/Work PB1030: a reference that did not resolve is the resolver's diagnostic, never SR2's.
            if (host.Expr.ResolveSending(atom.dataReference()!).PlaceOrReported(ctx.Edition) is not { } op)
                return BoundRejected.Reported(ctx.Edition);
            if (op.Item.Pic?.Category is not PicCategory.ObjectReference)
            {
                using var atOperand = ctx.Edition.At(oref);   // SR2 is about identifier-1 (kb/Work PB4722, as EcBindRaising)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.RaiseOperandRule,
                    $"RAISE '{WrittenSource.Of(oref)}': identifier-1 shall be a USAGE OBJECT REFERENCE data item "
                    + "(ISO §2023:14.9.29.3 SR2)");
            }
            return new BoundRaiseObject(op);
        }

        EcInfo? level3;
        using (ctx.Edition.At(ecWord))   // the exception-name refusals are about that word (kb/Work PB4722, as EcBindRaising)
            level3 = EcResolveLevel3(ecWord.GetText(), EcRaiseSite.Raise);
        if (level3 is not { } info)
            return BoundRejected.Reported(ctx.Edition);   // diagnosed — fail the compile, bind a placeholder
        ctx.EcState.Raise = true;
        int line = r.Start.Line;
        bool enabled = ctx.EcState.Turn.Enabled(info.Name, null, line);
        // kb/Work PB2505: a nonfatal name raised with checking off raises nothing (§2023:14.6.13.1.1, §2023:14.6.13.1.4) and the
        // emitter writes no code for it (EcEmitter.EmitRaise reads this same bool), so the statement is a CONTINUE the
        // source does not look like. Say so. A fatal name is not advised: with checking off it terminates (PB2504).
        if (!enabled && !info.IsFatal)
        {
            ctx.Edition.Warning(DiagnosticCatalog.RaiseCheckingNotEnabled,
                $"RAISE EXCEPTION {info.Name}: checking for {info.Name} is not enabled at this statement, so the RAISE "
                + "raises nothing and execution continues as if the exception did not occur (ISO §2023:14.6.13.1.1, "
                + $"§2023:14.6.13.1.4); write >>TURN {info.Name} CHECKING ON before it if it is meant to raise");
        }
        bool withLoc = enabled && ctx.EcState.Turn.WithLocation(info.Name, null, line);
        return new BoundRaise(info.Name, info.IsFatal, enabled, withLoc, host.EcNames.EcLocation(line));
    }

    /// <summary>Resolve and validate a written exception-name for the RAISE/RAISING contexts — the ONE funnel
    /// (kb/Work R05) plus this site's LEVEL-3 requirement (RAISE §2023:14.9.29.3 SR1 / GOBACK §2023:14.9.18.3 SR2 / EXIT
    /// §2023:14.9.14.3 SR3, checked before the introduction gate so the level error keeps priority). The SITE carries
    /// its own clause and ordinal (kb/Work PB388) — this path serves three statements. Null after
    /// diagnosing.</summary>
    private EcInfo? EcResolveLevel3(string name, EcRaiseSite site) =>
        EcNameResolution.TryResolve(ctx.Edition, name, site.Context, out var info, level3: site)
            ? info : null;

    // ── The GOBACK / EXIT PROGRAM RAISING phrase (§2023:14.9.18 / §2023:14.9.14 F2) ────────────────────────────────────

    /// <summary>Table 13's EC-RAISING-NOT-SPECIFIED (§2023:14.6.13.1.6) — GR1b3a's substitute condition, and the
    /// name §2023:14.9.18.3 SR2's compile-time diagnostic names.</summary>
    private const string RaisingNotSpecified = "EC-RAISING-NOT-SPECIFIED";

    /// <summary>Bind a RAISING phrase. Returns null for the identifier (exception-object) form — the caller
    /// degrades to a loud placeholder until the OO wave.</summary>
    public BoundRaising? EcBindRaising(Core.RaisingPhraseContext raising, int line, EcRaiseSite site)
    {
        // statement-raising-2002: the pass owns the edition gate (Exec Step E).
        ctx.EcState.Raising = true;
        if (raising.LAST() is not null)
        {
            // §2023:14.9.18.3 SR5 / §2023:14.9.14.3 SR6 — the LAST phrase's PLACEMENT, through the ONE asker (kb/Work
            // PB410, PB404). It sits HERE, on the shared raising binder, because that is the single path every
            // statement with a RAISING phrase takes — GOBACK, EXIT PROGRAM, EXIT FUNCTION and (since PB410) the
            // method arm — so no verb can acquire the phrase without acquiring its rule.
            // ⛔ REPORT AND KEEP BINDING, never `return null`: null is this method's EXCEPTION-OBJECT signal, and
            // every caller turns it into a BoundUnsupported saying "RAISING identifier (exception object — the OO
            // wave)". A placement violation would then print a SECOND diagnostic about a form the program did not
            // write. The Error above already fails the compile, so the node below is never emitted.
            PlacementRules.RefusedRaisingLastHere(ctx, site);
            // RAISING LAST EXCEPTION (§2023:14.9.18.4 GR1b.3): the name is the run-unit last exception status, so the
            // whole determination is a RUN-TIME one. What the BINDER owns is GR1b3a's other operand — "the
            // RAISING phrase of the procedure division header of the source element in which this EXIT statement
            // is contained" — and the §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands of the SUBSTITUTED condition, which
            // this statement itself causes (§2023:7.3.25.4 GR7 keys them on the TURN governing THAT name HERE).
            bool rnsLoc = ctx.EcState.Turn.WithLocation(RaisingNotSpecified, null, line);
            return new BoundRaising(null, IsLast: true, Fatal: false,
                WithLocation: rnsLoc,
                StatementName: rnsLoc ? site.Verb.Split(' ')[0] : null,
                Location: rnsLoc ? host.EcNames.EcLocation(line) : null,
                PdRaising: [.. ctx.EcState.PdRaising.OrderBy(n => n, CobolNames.Comparer)]);
        }
        if (raising.cobolWord() is not { } ecWord)
        {
            // The identifier leg (GOBACK §2023:14.9.18.3 SR4 / EXIT §2023:14.9.14.3 SR5 — the EC-OO wave): propagate an exception
            // OBJECT to the activator. SR4d: never a universal reference. SR4a: the DECLARED class (or a
            // superclass) shall appear in the containing source element's PD-header RAISING phrase —
            // discharged at COMPILE time, which makes the activated-side EC-OO-EXCEPTION rule-1 check
            // STATICALLY true in v1 (D-EO5: a typed reference only ever holds a conforming object, no
            // universal identifier-1 exists, and factory objects cannot enter a typed reference).
            if (raising.objectReference() is not { } oref) return null;
            // Every refusal below is about identifier-1 (or the NULL / SUPER word standing in its place), so the
            // diagnostic cursor sits ON it, not on the GOBACK / EXIT keyword (kb/Work PB4722, the PB4652 habit).
            using var atOperand = ctx.Edition.At(oref);
            bool isNull = oref.objectReferenceAtom()?.objectReferenceTerm()?.predefinedNull() is not null;
            Place? op = isNull ? null : RaisingObjectOperand(oref, site);
            if (!isNull && op is null) return null;   // reported
            if (op?.Item.Pic is not { Category: PicCategory.ObjectReference } opic)
            {
                // NULL references no object, and §2023:14.9.18.4 GR1b.2 makes "the object referenced by identifier-1"
                // the exception object — there is nothing to propagate (kb/Work PB1425's determination).
                ctx.Edition.Error(DiagnosticCatalog.RaisingObjectOperandRule, isNull
                    ? $"{site.Context} NULL: the predefined NULL references no object, and the object referenced by "
                      + $"identifier-1 is what becomes the exception object in the activating runtime element "
                      + $"({site.Cite(site.ObjectRule)}; GR1 b) 2.)"
                    : $"{site.Context} '{WrittenSource.Of(oref)}': identifier-1 shall be a USAGE OBJECT REFERENCE "
                      + $"data item ({site.Cite(site.ObjectRule)})");
                return null;
            }
            // ⛔ SR5d (EXIT) / SR4d (GOBACK) ask ONE thing — is this reference UNIVERSAL — and before kb/Work PB389 it was
            // spelled "no class name recorded", which is equally true of a factory, an interface and an
            // ACTIVE-CLASS reference: the moment those became declarable, legal operands would have been
            // refused by a message naming a rule the program did not break. The descriptor answers it.
            var od = opic.ObjectRef ?? ObjectRefDescriptor.Universal;
            if (od.IsUniversal)
            {
                ctx.Edition.Error(DiagnosticCatalog.RaisingObjectOperandRule,
                    $"{site.Context} '{op.Item.CobolName}': identifier-1 shall not be a UNIVERSAL object "
                    + $"reference ({site.Cite(site.ObjectRule, "d")})");
                return null;
            }
            // a) / b) / c) — each asks the identifier's description (the ObjectRefDescriptor tuple) against the
            // PD-header RAISING phrase (the RaisingTarget tuples), FACTORY flag to FACTORY flag.
            if (RaisingObjectMismatch(host.OoClasses, od, ctx.EcState.PdRaisingObjects) is { } bad)
                ctx.Edition.Error(DiagnosticCatalog.RaisingObjectOperandRule, $"{site.Context} '{op.Item.CobolName}': {bad.Message} "
                    + $"({site.Cite(site.ObjectRule, bad.Sub)})");
            return new BoundRaising(null, IsLast: false, Fatal: false, ObjectSource: op);
        }

        using var atName = ctx.Edition.At(ecWord);   // the exception-name refusals are about that word (kb/Work PB4722)
        if (EcResolveLevel3(ecWord.GetText(), site) is not { } info)
            return new BoundRaising("EC-RAISING-IMP", false, false);   // diagnosed; placeholder
        // The level-3 rule's SECOND paragraph (GOBACK §2023:14.9.18.3 SR2 / EXIT §2023:14.9.14.3 SR3): an EC-USER name
        // shall appear in the PD-header RAISING phrase — the statically detectable half binds as an error; the
        // runtime condition is EC-RAISING-NOT-SPECIFIED.
        if (info.Level2Parent is "EC-USER" && !ctx.EcState.PdRaising.Contains(info.Name))
            ctx.Edition.Error(DiagnosticCatalog.EcUserNotSpecifiedInRaising, $"{site.Context} {info.Name}: an EC-USER exception-name shall be "
                + "specified in the RAISING phrase of the procedure division header "
                + $"({site.Cite(site.Level3Rule)} — otherwise EC-RAISING-NOT-SPECIFIED, Table 13)");
        // kb/Work R07: the location operands travel like BoundRaise's — WITH LOCATION per THIS name at THIS
        // line (§2023:7.3.25.4 GR7); the statement name is the Table 12 row (verb's first word: GOBACK, or EXIT —
        // EXIT PROGRAM / FUNCTION / METHOD are formats of the EXIT statement).
        // ⛔ NO `Enabled:` ARGUMENT (kb/Work PB408). This element's own §2023:7.3.25 fold answers "is checking
        // enabled HERE"; §2023:14.9.18.4 GR1b asks whether it is enabled in the ACTIVATING runtime element, which
        // is a different element and not knowable here. Staging is unconditional; the activating statement's
        // EcCheckingProfile decides.
        return new BoundRaising(info.Name, IsLast: false,
            Fatal: info.IsFatal,
            WithLocation: ctx.EcState.Turn.WithLocation(info.Name, null, line),
            StatementName: site.Verb.Split(' ')[0], Location: host.EcNames.EcLocation(line));
    }

    /// <summary>⛔ THE RAISING PHRASE'S identifier-1 IS ANY IDENTIFIER THAT IS AN OBJECT REFERENCE (kb/Work PB1425):
    /// GOBACK §2023:14.9.18.3 SR4 / EXIT §2023:14.9.14.3 SR5, "Identifier-1 shall be an object reference", ask its class, and
    /// §2023:8.4.3.1.3 SR1 lets any identifier format answer — so it is bound through the same doors RAISE's identifier-1
    /// takes: a computed identifier (an inline invocation, a function-identifier, an object-view) to the temporary it
    /// references, SELF to its ACTIVE-CLASS temporary (§2023:8.4.3.8.4 GR1 — whose description c) then asks), a data
    /// reference through the sending resolver. SUPER is refused by §2023:8.4.3.8.3 SR3 inside the OO door. NULL is the
    /// caller's (it references no object). Null after reporting.</summary>
    private Place? RaisingObjectOperand(Core.ObjectReferenceContext oref, EcRaiseSite site)
    {
        if (host.Oo.OoBindComputedObjectReference(oref) is { } computed)
            return host.Oo.OoObjectReferenceTemporary(computed, oref, DiagnosticCatalog.RaisingObjectOperandRule.Code,
                $"identifier-1 shall be an object reference ({site.Cite(site.ObjectRule)})");
        var term = oref.objectReferenceAtom()!.objectReferenceTerm()!;
        if (term.selfAndSuper() is { } selfOrSuper)
            return host.Oo.OoBindOoIdentifier(selfOrSuper) is BoundNumRef self ? self.Place : null;
        // kb/Work PB1030: a reference that did not resolve is the resolver's diagnostic (null = reported).
        return host.Expr.ResolveSending(term.dataReference()!).PlaceOrReported(ctx.Edition);
    }

    /// <summary>Capture the PROCEDURE DIVISION header RAISING phrase of a program / function unit (§2023:14.2.1) through
    /// the ONE partition (<see cref="RaisingPhrase.Partition"/>) — consumed by the SR2 exception-name check and
    /// the SR4/SR5 identifier check above. Returns the phrase in written order, which the unit's bound program carries.</summary>
    public IReadOnlyList<RaisingTarget> EcCollectPdRaising(Core.ProcedureDivisionContext pd)
    {
        var targets = RaisingPhrase.Partition(pd.raisingClause(), host.OoClasses, ctx.Edition, "PROCEDURE DIVISION RAISING");
        EcLoadPdRaising(targets);
        return targets;
    }

    /// <summary>Load one source element's partitioned header RAISING phrase as the current per-element state —
    /// a program's (above) or a METHOD's (per-method reset: methods of one class bind through ONE binder).</summary>
    public void EcLoadPdRaising(IReadOnlyList<RaisingTarget> targets)
    {
        ctx.EcState.PdRaising.Clear();
        ctx.EcState.PdRaisingObjects.Clear();
        foreach (var t in targets)
            if (t.Kind is RaisingTargetKind.ExceptionName) ctx.EcState.PdRaising.Add(t.Name);
            else ctx.EcState.PdRaisingObjects.Add(t);
    }

    /// <summary>
    /// GOBACK §2023:14.9.18.3 SR4 and EXIT §2023:14.9.14.3 SR5, items a) to c) of each — ONE rule, printed twice with the same three
    /// sub-items, asked of the identifier's description <paramref name="od"/> (never universal here: d) is
    /// screened first) against the containing element's header RAISING phrase <paramref name="raising"/>.
    /// Returns null when the operand conforms, else the violated sub-item and why (kb/Work PB815/PB814).
    /// <list type="bullet">
    ///   <item>a) object-class-name — "the class identified by that object-class-name or one of the
    ///     superclasses of that class shall be specified in the RAISING phrase … and the presence or absence of
    ///     the FACTORY phrase is the same in the data description entry of identifier-1 as in the RAISING
    ///     phrase".</item>
    ///   <item>b) interface-name — "the interface referenced by that interface-name shall conform to an
    ///     interface specified in the RAISING phrase" (§2023:9.3.8.2.3 — <see cref="OoConformance.InterfaceConformsTo"/>);
    ///     neither side of this alternative carries a FACTORY phrase, so the FACTORY half is satisfied by
    ///     construction.</item>
    ///   <item>c) ACTIVE-CLASS — "the class of the object containing the … statement, or one of the super classes
    ///     of that object, and the presence or absence of the FACTORY phrase shall be the same as that specified
    ///     in the RAISING phrase". The descriptor's name IS the containing class (§2023:13.18.60.3 SR16), so a) and c)
    ///     are the same superclass walk. ⚠ For EXIT PROGRAM this leg has no reachable subject: SR7 confines EXIT
    ///     PROGRAM to a program procedure division and §2023:13.18.60.3 SR16 confines ACTIVE-CLASS to a class — the
    ///     shared walk answers it for GOBACK and the EXIT METHOD form, and no EXIT-specific screen exists.</item>
    /// </list>
    /// </summary>
    private static (string Sub, string Message)? RaisingObjectMismatch(OoClassTable? table,
        ObjectRefDescriptor od, IReadOnlyList<RaisingTarget> raising)
    {
        // A description written with a parameter-name of the definition bound as itself (kb/Work PB2937): its class or
        // interface is each expansion's actual (§2023:9.3.8.2.4), which may be one the RAISING phrase lists or conform to
        // one, so only a phrase that lists no class or interface with the identifier's FACTORY presence refuses it in
        // every expansion.
        if (od.Formal)
            return raising.Any(t => t.Kind is RaisingTargetKind.Interface
                                    || t.Kind is RaisingTargetKind.ObjectClass && t.Factory == od.Factory)
                ? null
                : (od.Kind is ObjectRefKind.Interface ? "b" : "a", $"no class or interface the RAISING phrase of the "
                    + "procedure division header of the containing source element specifies can be the one "
                    + $"'{od.Name}' names in an expansion — it shall be specified there");
        if (od.Kind is ObjectRefKind.Interface)
        {
            var mine = table?.Names.InterfaceOf(od);
            foreach (var t in raising)
                if (t.Kind is RaisingTargetKind.Interface && mine is not null
                    && table?.Names.InterfaceOf(t) is { } listed
                    && OoConformance.InterfaceConformsTo(table!, mine, listed))
                    return null;
            return ("b", $"its interface '{od.Name}' shall conform to an interface specified in the RAISING phrase "
                + "of the procedure division header of the containing source element — interface conformance per "
                + "ISO §2023:9.3.8.2.3, and");
        }

        // a) object-class-name / c) ACTIVE-CLASS: the class or a superclass, with the same FACTORY presence.
        string sub = od.Kind is ObjectRefKind.ActiveClass ? "c" : "a";
        string what = od.Kind is ObjectRefKind.ActiveClass
            ? $"the class containing it ('{od.Name}', ACTIVE-CLASS)" : $"its declared class '{od.Name}'";
        RaisingTarget? factoryMismatch = null;
        for (var c = table?.Names.ClassOf(od); c is not null; c = c.Base)
            foreach (var t in raising)
            {
                if (t.Kind is not RaisingTargetKind.ObjectClass
                    || !CobolNames.Same(t.Name, c.Name)) continue;
                if (t.Factory == od.Factory) return null;
                factoryMismatch ??= t;
            }
        if (factoryMismatch is { } fm)
            return (sub, $"the RAISING phrase of the procedure division header specifies '{fm.Spelled}', and the "
                + $"FACTORY phrase is {(od.Factory ? "" : "not ")}specified in the description of identifier-1 — its "
                + "presence or absence shall be the same in both");
        return (sub, $"{what} (or a superclass) shall be specified in the RAISING phrase of the procedure division "
            + "header of the containing source element");
    }
}
