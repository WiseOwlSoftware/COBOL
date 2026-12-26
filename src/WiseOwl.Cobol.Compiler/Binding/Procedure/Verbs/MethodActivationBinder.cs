// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;


/// <summary>An invocation bound to the method it activates: the correspondence of the arguments, the returning item and their conformance
/// (ISO §2023:14.8). The methods of the standard class BASE have a call of their own.</summary>
internal sealed class MethodActivationBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind an invocation of a method of the standard class BASE (ISO §2023:16.2) — New or FactoryObject. Their
    /// §2023:16.2 signatures take no parameters and return an item described with ACTIVE-CLASS (New: <c>object reference
    /// active-class</c>; FactoryObject: <c>object reference factory of active-class</c>), whose class is the class of
    /// the object the method runs on. So the RESULT's description is the receiver's own class view with the
    /// FACTORY phrase the method implies: <paramref name="classView"/> is that view (the named class, exactly for a
    /// class-name; the declared class or ACTIVE-CLASS of a typed reference, or of SELF/SUPER), and New's result is its
    /// instance description, FactoryObject's its factory description. That description is then delivered by the
    /// §2023:14.8.3.3 rule-1 SET conformance every other RETURNING takes.</summary>
    internal BoundStatement OoBindStandardInvoke(InvocationSite site, OoMethodSymbol m, InvokeForm form,
        Place? receiver, OoClassSymbol? receiverClass, ObjectRefDescriptor classView)
    {
        string verb = $"{site.Verb} \"{m.DisplayName}\"";
        if (site.ArgsWritten)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeBaseClassMethodRule,
                $"{verb}: the method {m.DisplayName} of the standard class BASE takes no arguments (ISO §2023:16.2 — its "
                + $"procedure division header has no USING phrase; {ctx.Edition.Edition.CiteFrom2002("§2002:14.7.1", "§2023:14.8.2.1", y2014: "§2014:14.8.1")})");
        // §2023:8.4.3.4.3 SR4: "The data item referenced in the RETURNING phrase of the invoked method's procedure division
        // header shall not be described with the ANY LENGTH clause or with the ACTIVE-CLASS phrase" — and §2023:16.2
        // describes BOTH of BASE's returning items with ACTIVE-CLASS, so neither is inline-invocable at 2014 and later.
        // §2002:8.4.2.4.2 SR4 bans ANY LENGTH alone, so below 2014 the inline form is legal and
        // delivers into a temporary described as the result (below).
        if (site.ReturningImplicit && !ctx.Edition.Edition.InlineInvocationMayReturnActiveClass)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InlineInvocationReturningShape,
                $"the inline method invocation of \"{m.DisplayName}\": the returning item of the standard class BASE's "
                + $"{m.DisplayName} ('{m.Binding!.Returning!.DisplayName}') is described with the ACTIVE-CLASS phrase (ISO §2023:16.2; "
                + $"{ctx.Edition.Edition.CiteFrom2014("§2014:8.4.2.4.2 SR4", "§2023:8.4.3.4.3 SR4")}) — use the INVOKE statement with a RETURNING identifier");
        var result = classView with { Factory = m.Standard is StandardMethod.FactoryObject };
        Place ret;
        if (site.ReturningImplicit)
        {
            if (ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForInvocationObject(result, site.Written)) is not { } tempPlace)
                return new BoundUnsupported($"the inline method invocation of \"{m.DisplayName}\" (result temporary)");
            site.ImplicitReturningPlace = tempPlace;
            ret = tempPlace;
        }
        else
        {
            if (site.ReturningRef is not { } retRef)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeBaseClassMethodRule,
                    $"{verb} without RETURNING — the method {m.DisplayName} of the standard class BASE returns an object "
                    + "reference, and the INVOKE shall specify RETURNING to receive it (ISO §2023:16.2; §2023:14.9.23.4 GR8)");
            using var atReturning = ctx.Edition.At(retRef);
            if (host.Receiving.ResolveReceiving(retRef) is not { } rp)
                return BoundRejected.Reported(ctx.Edition);   // the receiving chokepoint reported it — not a deferral
            if (rp.Item.Pic is not { Category: PicCategory.ObjectReference })
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeBaseClassMethodRule,
                    $"{verb} RETURNING '{WrittenSource.Of(retRef)}': the receiving item shall be a USAGE OBJECT REFERENCE data "
                    + $"item ({host.InvokeOperand.InvokeReturningRule} / {ConformanceChapter.Of(ctx.Edition.Edition).ReturningElementary})");
            ret = rp;
            // The edition's returning-items elementary clause, named before the SET question is asked.
            string elementaryClause = EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ReturningElementary);
            if (OoConformance.ObjectRefAssignmentMismatch(host.OoClasses, PicInfo.ObjectReferenceItem(result), rp.Item.Pic,
                    OoConformance.SetRules(ctx.Edition.Edition))
                is { } err)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeBaseClassMethodRule,
                    $"{verb} RETURNING '{WrittenSource.Of(retRef)}': {err} ({elementaryClause} rule 1)");
        }
        return m.Standard switch
        {
            // Every New form renders through the ONE runtime body (OoEmitter.EmitNew): the class-name form names
            // the factory by class, a FACTORY OF reference is the receiver, SELF/SUPER is `this`.
            StandardMethod.New => host.PropertyAccess.Identified(new BoundInvoke(
                form switch
                {
                    InvokeForm.Self => InvokeForm.NewSelf,
                    InvokeForm.Super => InvokeForm.NewSuper,
                    InvokeForm.SuperOf => InvokeForm.NewSuperOf,
                    _ => InvokeForm.New,
                },
                receiverClass?.ClrName, receiver, null, ret, Method: m)),
            // FactoryObject is an ordinary instance call on the runtime BASE's virtual member (a COBOL override
            // adopts its ClrName), so the Instance/Self/Super rendering and its GR5 null guard apply unchanged.
            _ => host.PropertyAccess.Identified(new BoundInvoke(form, null, receiver, m.ClrName, ret, [], m.Binding!.Returning, m.Owner.ClrName, m)),
        };
    }

    /// <summary>The shared USING + RETURNING binding tail for a RESOLVED method — the Instance / SELF / SUPER
    /// forms differ only in receiver resolution and dispatch rendering (§2023:8.4.3.8), never in marshaling.
    /// <paramref name="invokedWith"/> is how the object the method runs on is described (§2023:14.8.3.3 rule 2 b)'s four
    /// cases), which an ACTIVE-CLASS formal or returning item conforms against.</summary>
    internal BoundStatement OoBindResolvedInvoke(
        InvocationSite site, OoMethodSymbol m, InvokeForm form, Place? receiver, ObjectRefDescriptor invokedWith)
    {
        // ── USING marshaling (slice 2 — D6; §2023:14.9.23.4 GR3: positional correspondence) ──
        var argCtxs = site.Args;
        var formals = m.Binding!.Formals;
        // §2023:14.8.2.1: "The number of arguments in the activating element shall be equal to the number of formal
        // parameters in the activated element, with the exception of trailing formal parameters that are specified
        // with an OPTIONAL phrase in the procedure division header of the activated element and omitted from the
        // list of arguments" (§2023:9.3.6 match rule 1 states the same equality for method resolution). The trap-#3
        // rule still holds for everything else: an arity mismatch is LOUD — a silently dropped/extra argument
        // would shift every following slot (the legacy DEVLOG-449 blocker: the first USING bound to RETURNING).
        if (host.Params.CountViolated(formals, argCtxs.Count, f => f.Optional))
        {
            string why = argCtxs.Count > formals.Count ? ""
                : $" — only trailing OPTIONAL formal parameters may be omitted, and '{formals.Skip(argCtxs.Count).First(f => !f.Optional).Item.DisplayName}' is not OPTIONAL";
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeArgumentNotConforming,
                $"{site.Verb} \"{m.DisplayName}\": {argCtxs.Count} USING argument(s) for {formals.Count} formal "
                + $"parameter(s) of the method ({EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ArgumentCount)}; "
                + $"{ctx.Edition.Edition.CiteFrom2002("§2002:14.8.22.3 GR3", "§2023:14.9.23.4 GR3", "§2014:14.9.22.3 GR3")} — "
                + $"correspondence is positional){why}");
        }
        // ⛔ §2023:9.3.6 MATCH RULES 1, 6 AND 7 ARE ASKED WHATEVER THE SUBOPTION SAYS (kb/Work PB7520): the suboption suppresses the
        // conformance check above (§2023:4.2.2), never the run-time resolution (§2023:14.9.23.4 GR7b), so a shortfall or a missing
        // RETURNING item compiled with the checking off locates no method, as each argument's non-match does (InvocationArgumentBinder).
        bool matches = host.MethodSearch.ResolvesByMatch;
        string? invocationNoMatch = null;
        void Unmatched(string why, bool elsewhere)
        {
            if (!matches || invocationNoMatch is not null) return;
            invocationNoMatch = why;
            ctx.Edition.Warning(DiagnosticCatalog.InvokeArgumentNeverMatches,
                $"{site.Verb} \"{m.DisplayName}\": the invocation does not match the method"
                + (host.Params.ChecksConformance ? "" : " (its conformance is not checked: --conformance-checking off, ISO §2023:4.2.2)")
                + $", {MethodSearchBinder.NothingLocated(elsewhere)} ("
                + $"{ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.22.3 GR7b", "§2023:14.9.23.4 GR7b; §2023:9.3.6 6)", y2014: "§2014:14.9.22.3 GR7b; §2014:9.3.6 6)")}): {why}");
        }
        if (!ParameterConformance.ArgumentCountConforms(formals, argCtxs.Count, f => f.Optional))
            Unmatched($"the invocation has {argCtxs.Count} argument(s) and the method {formals.Count} formal parameter(s), of which "
                + "only trailing OPTIONAL ones may be omitted (ISO §2023:9.3.6 match rule 1)", elsewhere: host.MethodSearch.ResolvedByObject && argCtxs.Count <= formals.Count);
        // §2023:14.9.23.4 GR7a: identifier-1 and the arguments "are evaluated … at the beginning of the execution of the INVOKE statement", left to
        // right (§2023:14.6.4 GR7): one that crosses by value is held against a later one's activation.
        var order = host.OperandOrder.Operands(identificationStep: true);
        if (receiver is not null) order.Item(() => receiver);
        var args = new List<BoundInvokeArg>(formals.Count);
        bool argumentRefused = false;
        for (int i = 0; i < argCtxs.Count; i++)
        {
            var before = host.Window.Mark;
            if (new InvocationArgumentBinder(ctx, host, argCtxs[i], formals[i], m.DisplayName, site.Verb, invokedWith).Bind() is not { } a)
            {
                argumentRefused = true;   // the arguments beside it and the RETURNING item report their own faults
                continue;
            }
            int at = args.Count;
            args.Add(a);
            if (a.WriteBack) order.Identified(before, a.Source);
            else order.Bound(before, a.Source ?? a.ContentExpr ?? (object?)a.ContentBool, h => args[at] = a with
            {
                Source = a.Source is { } source ? h.Item(source) : null,
                ContentExpr = a.ContentExpr is { } expr ? h.Expr(expr) : null,
                ContentBool = a.ContentBool is { } boolean ? h.Boolean(boolean) : null,
            });
        }
        if (argumentRefused)
        {
            if (site.ReturningRef is { } returningBeside) _ = host.Receiving.ResolveReceiving(returningBeside);
            return BoundRejected.Reported(ctx.Edition);
        }
        order.Settle();
        // The trailing omitted arguments (§2023:14.9.23.4 GR9 — "or a trailing argument is omitted"): each takes its
        // positional slot explicitly, so the emitter renders one argument pair per formal and never infers arity.
        for (int i = argCtxs.Count; i < formals.Count; i++)
            args.Add(InvocationArgumentBinder.OmittedArg(formals[i].Item));

        // ── RETURNING pairing + conformance (GR8; §2023:14.8.3; the deep-dive signature-check edge case:
        // BOTH mismatch directions are compile-time diagnostics) ──
        var retRef = site.ReturningRef;
        Place? retPlace = null;
        Place? returningVia = null;
        // ⛔ THE INLINE FORM'S RETURNING ITEM IS THE §2023:8.4.3.4.4 GR1 b)/c) TEMPORARY, not a written
        // identifier: "temp-identifier has the same description, class, and category as the RETURNING
        // parameter in the specification of the method identified by literal-1", and it "is a temporary item
        // that exists for the purpose of effecting the inline invocation in this way and for no other
        // purpose". Cloning the method's own RETURNING item is what makes the delivery an IDENTITY crossing,
        // so §2023:14.8.3.3's conformance check below has nothing to reject and is correctly skipped.
        if (site.ReturningImplicit)
        {
            if (m.Binding!.Returning is not { } retModel)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InlineInvocationNoReturning,
                    $"the inline method invocation of \"{m.DisplayName}\": the method's procedure division header "
                    + "declares no RETURNING item, so there is no temporary data item for the invocation to "
                    + $"reference ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.4", "§2023:8.4.3.4.1", y2014: "§2014:8.4.2.4")}; "
                    + $"{ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.4.3 GR1 b)", "§2023:8.4.3.4.4 GR1 b)", y2014: "§2014:8.4.2.4.3 GR1 b)")})");
            }
            if (retModel.IsAnyLength)
            {
                // §2002:8.4.2.4.2 SR4 bans ANY LENGTH alone; the ACTIVE-CLASS half is the 2014 addition.
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InlineInvocationReturningShape,
                    $"the inline method invocation of \"{m.DisplayName}\": the data item referenced in the "
                    + "RETURNING phrase of the invoked method's procedure division header shall not be "
                    + InlineReturningShapeRule(ctx.Edition.Edition));
            }
            if (!ctx.Edition.Edition.InlineInvocationMayReturnActiveClass && retModel.Pic is { Category: PicCategory.ObjectReference, ObjectRef: { Kind: ObjectRefKind.ActiveClass } })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InlineInvocationReturningShape,
                    $"the inline method invocation of \"{m.DisplayName}\": the invoked method's RETURNING item is "
                    + $"described with the ACTIVE-CLASS phrase ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.4.2.4.2 SR4", "§2023:8.4.3.4.3 SR4")})");
            }
            var temp = ctx.Data.Temps.ForInvocation(retModel, m.Name, site.Written);
            if (ctx.Refs.Places.ResolveItem(temp) is not { } tempPlace)
                return new BoundUnsupported($"the inline method invocation of \"{m.DisplayName}\" (result temporary)");
            site.ImplicitReturningPlace = tempPlace;
            return host.PropertyAccess.Identified(new BoundInvoke(form, null, order.Of(receiver), m.ClrName, tempPlace, args, m.Binding!.Returning,
                m.ProfileOwnerClrName, m) { InvocationNoMatch = invocationNoMatch });
        }
        if (retRef is not null && m.Binding!.Returning is null)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeArgumentNotConforming,
                $"{site.Verb} \"{m.DisplayName}\" RETURNING: the method declares no RETURNING item ({host.InvokeOperand.InvokeReturningRule} / "
                + $"{ConformanceChapter.Of(ctx.Edition.Edition).Returning} — nothing to deliver)");
        }
        if (retRef is null && m.Binding!.Returning is not null)
        {
            if (host.Params.ChecksConformance)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeArgumentNotConforming,
                    $"INVOKE \"{m.DisplayName}\": the method declares a RETURNING item ('{m.Binding!.Returning.DisplayName}') — "
                    + $"the INVOKE must specify RETURNING to receive it ({host.InvokeOperand.InvokeReturningRule})");
            Unmatched($"the method declares a RETURNING item ('{m.Binding!.Returning.DisplayName}') and the invocation specifies none "
                + "(ISO §2023:9.3.6 match rule 1)", elsewhere: host.MethodSearch.ResolvedByObject);
        }
        if (retRef is not null)
        {
            if (host.InvokeOperand.OoResolveReturning(retRef, m.DisplayName) is not { } rp) return BoundRejected.Reported(ctx.Edition);
            // §2023:14.8.3.3 — the ONE returning-item half of §2023:14.8.3, shared with the Format-2 CALL
            // (ParameterConformance.ReturningConformanceReason): an object reference conforms "as if
            // a SET statement were performed" (rule 1; rule 2's ACTIVE-CLASS sender is described by the INVOCATION),
            // everything else keeps the strict description check.
            using var atReturning = ctx.Edition.At(retRef);
            string? rerr = host.Params.ReturningConformanceViolation(m.Binding!.Returning!, rp, invokedWith);
            if (rerr is not null && host.Params.ChecksConformance)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeArgumentNotConforming,
                    $"INVOKE \"{m.DisplayName}\" RETURNING '{WrittenSource.Of(retRef)}': {rerr} "
                    + $"({EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ReturningElementary)} returning-item conformance)");
            }
            string? returningNoMatch = ReturningMatchViolation(m.Binding!.Returning!, rp, invokedWith);
            if (matches && returningNoMatch is not null)
                Unmatched(returningNoMatch, elsewhere: host.MethodSearch.ResolvedByObject);
            retPlace = rp;
            // ⛔ A RETURNING ITEM THAT MATCHES BUT DOES NOT CONFORM (kb/Work PB7521) — compiled only under --conformance-checking off — has no
            // §2023:14.8.3.3 delivery: that rule's delivery is the identity of two items of one description. The relation the standard does state
            // between the two is §2023:9.3.6 rule 7's: the method's returning item "may be a sending item in a MOVE statement" with identifier-4 as
            // the receiver, so the result is received into a temporary of the method's own description (§2023:8.4.3.4.4 GR1's inline temporary)
            // and MOVEd to identifier-4 (docs/conformance/D-NONCONFORMING-ACTIVATION). COBOL-2002 binds by name and asks no match (§2002:9.3.5),
            // so every nonconforming elementary pair is delivered that way. A reference-modified receiver is an elementary item whatever it windows.
            if (rerr is not null && (returningNoMatch is null || !matches) && !m.Binding!.Returning!.IsGroup && (rp is RefModPlace || !rp.Item.IsGroup)
                && m.Binding!.Returning!.Pic is not { Category: PicCategory.ObjectReference }
                && ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForInvocation(m.Binding!.Returning!, m.Name, m.Binding!.Returning!.DisplayName)) is { } via)
                returningVia = via;
        }
        return host.PropertyAccess.Identified(new BoundInvoke(form, null, order.Of(receiver), m.ClrName, retPlace, args, m.Binding!.Returning, m.ProfileOwnerClrName, m)
            { InvocationNoMatch = invocationNoMatch, ReturningVia = returningVia });
    }

    /// <summary>§2023:9.3.6 match rules 6 and 7 for a typed invocation: the method's returning item <paramref name="sending"/> "may be a
    /// sending item in a SET statement" (rule 6, an object reference, pointer or index receiver) or "in a MOVE statement" (rule 7) with
    /// the invocation's <paramref name="receiving"/> as the receiver. Two object references take the SET relation the conformance asks
    /// (<see cref="OoConformance.ObjectRefAssignmentMismatch"/>) with an ACTIVE-CLASS sender described by the invocation
    /// (<see cref="OoConformance.ReturningSender"/>, §2023:14.8.3.3 rule 2), which a static description cannot carry; every other pair
    /// takes the descriptions the universal switch compares at run time (<see cref="WiseOwl.Cobol.Runtime.ActivationMatch.ReturningMatches"/>).
    /// Null when the returning items match, else the reason.</summary>
    private string? ReturningMatchViolation(DataItem sending, Place receiving, ObjectRefDescriptor invokedWith)
    {
        const string Rule = "(ISO §2023:9.3.6 match rules 6 and 7)";
        if (ActivationDescriptions.EitherRefused(sending, receiving.Item)) return null;
        if (sending.Pic is { Category: PicCategory.ObjectReference } sendPic
            && receiving.Item.Pic is { Category: PicCategory.ObjectReference } recvPic)
            return host.OoClasses is { } classes
                   && OoConformance.ObjectRefAssignmentMismatch(classes,
                       OoConformance.ReturningSender(sendPic.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith),
                       recvPic.ObjectRef ?? ObjectRefDescriptor.Universal, OoConformance.SetRules(ctx.Edition.Edition)) is { } why
                ? $"the method's returning item may not be the sending item of a SET statement with the invocation's returning item as "
                  + $"the receiving item: {why} {Rule}"
                : null;
        return ActivationDescriptions.OfPlace(receiving, host.OoClasses) is { } r
               && ActivationDescriptions.Of(sending, host.OoClasses) is { } d
               && !WiseOwl.Cobol.Runtime.ActivationMatch.ReturningMatches(r, d)
            ? $"the method's returning item ({d}) may not be the sending item of the SET or MOVE statement with the invocation's "
              + $"returning item ({r}) as the receiving item {Rule}"
            : null;
    }

    /// <summary>What an inline invocation's RETURNING item shall not be described with, by edition: ANY LENGTH at 2002 (and at 85,
    /// which has no methods: its edition gate reads 2002), ANY LENGTH or ACTIVE-CLASS from 2014.</summary>
    private static string InlineReturningShapeRule(EditionInfo edition)
    {
        const string y2002 = "described with the ANY LENGTH clause (ISO §2002:8.4.2.4.2 SR4)";
        const string from2014 = "described with the ANY LENGTH clause or with the ACTIVE-CLASS phrase (ISO §2023:8.4.3.4.3 SR4)";
        return edition.Cite(y2002, from2014, y2002, from2014);
    }
}
