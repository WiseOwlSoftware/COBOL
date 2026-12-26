// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Expressions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;


/// <summary>The INVOKE through a universal object reference (ISO §2023:14.9.23), whose method is found when the statement runs: each operand crosses with its
/// description.</summary>
internal sealed class UniversalInvokeBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind an INVOKE through a UNIVERSAL receiver (D10/D-U5; §2023:14.9.23.4 GR7c): no compile-time
    /// conformance — each argument and the RETURNING item carry their CONFORMANCE DESCRIPTOR for the
    /// callee's runtime check (§2023:9.3.8.2.1 NOTE). Argument rules, all COBOL0866 with citations: explicit
    /// BY CONTENT/BY VALUE are forbidden (SR6 — BY REFERENCE is assumed implicitly); a literal or
    /// arithmetic-expression argument cannot cross by reference (SR6 + GR6's non-universal-only scope);
    /// OBJECT data may not cross at all (SR10 bans by-reference and SR6 removes the typed path's GR6a2
    /// auto-CONTENT fallback); a Tier-C group (no character image) has no crossing form. An ADDRESS-IDENTIFIER
    /// is identifier-3 by SR9 and a SENDING operand by SR19, so it crosses as its pointer value with a class-pointer
    /// descriptor and is never copied out. Every identifier-3 and the RETURNING item take the storage-section
    /// (SR9/SR11) and bit-alignment (SR12) screens CALL's SR3/SR6/SR7/SR8 take, from
    /// <see cref="ParameterConformance"/>.</summary>
    internal BoundStatement OoBindUniversalInvoke(
        InvocationSite site, Place receiver, string? methodLiteral, Place? methodSource)
    {
        // §2023:8.4.3.4.3 SR2 bars a universal receiver from the INLINE form outright, and OoBindInlineInvocation
        // reports it there for EVERY segment's receiver — so this path is reached only by the
        // INVOKE statement, and an inline site here would end in the internal-error refusal.
        System.Diagnostics.Debug.Assert(!site.ReturningImplicit,
            "a universal receiver reached the inline-invocation path past the §2023:8.4.3.4.3 SR2 screen");
        var argCtxs = site.Args;
        var order = host.OperandOrder.Operands(identificationStep: true);   // identifier-1 and identifier-2 before the arguments (§2023:14.9.23.4 GR7a; §2023:14.6.4 GR7)
        order.Item(() => receiver);
        order.Item(() => methodSource);
        var args = new List<BoundUniversalArg>(argCtxs.Count);
        bool argumentRefused = false;
        foreach (var a in argCtxs)
        {
            // §2023:14.9.23.2's OMITTED operand is the BY REFERENCE branch's, so SR6 admits it; with no
            // formal known until runtime, §2023:14.9.23.3 SR18's OPTIONAL requirement is the callee switch's GR7c check.
            if (a.Omitted)
            {
                args.Add(new BoundUniversalArg(null, WiseOwl.Cobol.Runtime.ActivationDescription.Omitted));
                continue;
            }
            if (a.ByValueWritten || a.ByContentWritten)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    "INVOKE through a universal object reference: neither BY CONTENT nor BY VALUE may be "
                    + "specified — BY REFERENCE is assumed implicitly (ISO §2023:14.9.23.3 SR6)");
            }
            // ⛔ THIS PATH CARRIES THE TYPED PATH'S ADDRESS-IDENTIFIER ARM TOO
            // (the two-arm dispatch). §2023:14.9.23.3 SR9: "Identifier-3 shall be an address-identifier or …", and
            // SR6 makes every universal argument identifier-3 (BY REFERENCE "is assumed implicitly"), so
            // `INVOKE U "M" USING ADDRESS OF X` is legal; it must not fall to the literal arm below and be refused with a
            // message about a literal. SR19 makes it a SENDING operand: its pointer VALUE crosses in the box under
            // its class-pointer descriptor (the §2023:14.9.23.4 GR7c check at the callee decides conformance) and the
            // box is never copied back.
            if (a.Address is { } addrCtx)
            {
                if (host.AddressId.BindAddressIdentifier(addrCtx, "INVOKE USING") is not { } ao)
                    return BoundRejected.Reported(ctx.Edition);
                args.Add(new BoundUniversalArg(null,
                    ActivationDescriptions.OfAddress(ao, ctx.Symbols.Prototypes.RestrictionOf(ao)))
                { Address = ao });
                continue;
            }
            // SR6 makes a keyword-less SELF, SUPER or object-view identifier-3 too, and SR20 a receiving operand: it is
            // refused by its own §2023:8.4.3 rule, exactly as when BY REFERENCE is written —
            // never as the literal or expression the arm below names.
            if (SoleOperand.OoIdentifier(a.Arith) is { } oo && ReceivingOperandForms.FormOfOoIdentifier(oo) is { } ooForm)
            {
                _ = host.Receiving.RefuseNonReceivable(ooForm, oo);
                return BoundRejected.Reported(ctx.Edition);
            }
            if (a.Ref is not { } dref || host.SendingId.NamesTemporary(dref))
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    "INVOKE through a universal object reference: a literal or arithmetic-expression "
                    + "argument cannot cross BY REFERENCE (ISO §2023:14.9.23.3 SR6 — every universal argument "
                    + "is implicitly BY REFERENCE)");
            }
            // The receiving chokepoint reports every null it returns (a second diagnostic here only repeated it).
            if (order.Receiving(() => host.Receiving.ResolveReceiving(dref)) is not { } p)
            {
                argumentRefused = true;   // the arguments beside it and the RETURNING item report their own faults
                continue;
            }
            // SR9 and SR12 over identifier-3 — with no GR6 a) 2. fallback here (SR6), a special register or a
            // compiler temporary is refused rather than passed BY CONTENT.
            if (!host.Params.ScreenSection(p, dref, DiagnosticCatalog.InvokeOperandSection,
                    "INVOKE USING argument (through a universal object reference, BY REFERENCE by SR6)",
                    StorageSectionRule.InvokeUsing(ctx.Edition.Edition), addressAdmitted: true))
                return BoundRejected.Reported(ctx.Edition);
            if (BitLayout.IsBitItem(p.Item))
                host.Params.ScreenBitAlignment(p, DiagnosticCatalog.InvokeBitAlignment, "INVOKE USING argument",
                    BitAlignmentStatement.Invoke);
            if (!host.InvokeOperand.ActiveClassSubordinateAdmitted(p, "INVOKE USING argument")) return BoundRejected.Reported(ctx.Edition);
            if (ctx.Data.Oo.IsObjectData(p.Item))
            {
                host.InvokeOperand.ReportObjectDataByReference("INVOKE through a universal object reference", WrittenSource.Of(dref),
                    "the universal path has no BY CONTENT fallback (SR6)");
                return BoundRejected.Reported(ctx.Edition);
            }
            // A REFERENCE-MODIFIED argument is the unique data item §2023:8.4.3.3.4 GR5/GR6 create, never the description of
            // the item it windows (it never crosses under identifier-1's whole description).
            if (ActivationDescriptions.OfPlace(p, host.OoClasses) is not { } d)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    $"INVOKE: the argument '{p.Item.DisplayName}' has no crossing form — "
                    + (p.Item.IsGroup ? ImagelessGroup.Reason(p.Item, "argument group") : "it has no PICTURE description"));
            }
            args.Add(new BoundUniversalArg(p, d));
        }

        Place? retPlace = null;
        WiseOwl.Cobol.Runtime.ActivationDescription? retDesc = null;
        if (argumentRefused)
        {
            if (site.ReturningRef is { } returningBeside) _ = host.Receiving.ResolveReceiving(returningBeside);
            return BoundRejected.Reported(ctx.Edition);
        }
        if (site.ReturningRef is { } retRef)
        {
            if (host.InvokeOperand.OoResolveReturning(retRef, methodName: null) is not { } rp) return BoundRejected.Reported(ctx.Edition);
            retDesc = ActivationDescriptions.OfPlace(rp, host.OoClasses);   // a slice as itself, like an argument
            if (retDesc is null)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    $"INVOKE RETURNING '{rp.Item.DisplayName}': no crossing form — "
                    + (rp.Item.IsGroup ? ImagelessGroup.Reason(rp.Item, "returning group") : "it has no PICTURE description"));
            }
            retPlace = rp;
        }
        // GR2a/§2023:8.3.2.2: the selector is a user-defined word — the lowering normalizes the LITERAL through the SAME
        // mapping the identifier-2 value takes at run time and every case label is built from (OoMethodSymbol.DispatchKey).
        return host.PropertyAccess.Identified(new BoundInvokeUniversal(order.Of(receiver), methodLiteral, order.Of(methodSource),
            args, retPlace, retDesc));
    }
}
