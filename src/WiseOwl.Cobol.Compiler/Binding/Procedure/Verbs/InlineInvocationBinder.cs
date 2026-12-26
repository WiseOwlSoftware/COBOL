// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// ⛔ <b>THE §2023:8.4.3.1.2 FORMAT 4 IDENTIFIER</b> — <c>{object-class-name-1 | identifier-1} ::
/// literal-1 [ ( arguments ) ]</c>, §2023:8.4.3.4.
///
/// <para><b>What it binds to, and why nothing new was invented.</b> §2023:8.4.3.4.4 GR1 writes the semantics out as
/// an INVOKE statement — "An inline method invocation references a temporary data item with the same class,
/// category, and content as the temp-identifier that would be returned from the execution of the applicable
/// form of INVOKE statement" — so this binder does exactly two things the INVOKE binder does not: it
/// SYNTHESIZES GR1 c)'s temporary from the method's own RETURNING item (GR1 b): "temp-identifier has the same
/// description, class, and category as the RETURNING parameter in the specification of the method identified
/// by literal-1"), and it registers the activation as a statement-scoped PRE-OP. Receiver resolution, roster
/// selection, arity, §2023:14.8 argument conformance and the emitted <c>BoundInvoke</c> are the INVOKE binder's,
/// reached through <c>OoBindByReceiver</c> / <c>OoBindResolvedInvoke</c>.</para>
///
/// <para><b>The hoist is the EXISTING one</b> — <c>ProcedureBindState.PendingPreOps</c>, drained by
/// <c>OperandEvaluationWindow.Hoist</c> at the <c>StatementBinder.BindStatement</c> chokepoint and attached
/// per-evaluation by <c>OperandEvaluationWindow.AttachPerEvaluation</c> inside a conditionally-evaluated condition window. That
/// list is documented as the ONE statement-scoped pre-op list precisely so a third client registers rather
/// than grows a fourth ordering rule, and its two existing clients (a user-function activation, a
/// function-bearing subscript's §2023:15.4 temp store) share this one's hoist rules exactly: §2023:8.4.3.4.3 SR1
/// ("Inline method invocation shall not be specified as a receiving operand") is the same non-receiving
/// property §2023:8.4.3.2.3 SR1 gives a function-identifier, so there is no store polarity to classify and there
/// are no post-ops. Registration order gives §2023:8.4.3.1.4 GR1's left-to-right component order for free: a
/// nested invocation registers while its consumer's arguments bind.</para>
///
/// <para><b>Where SR1 is enforced.</b> Format 4 was added to exactly the operand rules that already admit
/// <c>functionCall</c> (§2023:8.4.3.1.2 Format 1), whose exclusion §2023:8.4.3.2.3 SR1 words identically, and no purely
/// RECEIVING rule admits either — <c>InlineMethodInvocationOperandDriftTests</c> keeps that true of the .g4. But
/// four of those rules are MIXED-ROLE: the arithmetic TO / FROM / BY / INTO operand is a receiver in Format 1 and
/// a sender in Format 2, so there the rule is a BIND-time check — the ONE
/// <c>ArithmeticOperandRole</c> classification every arithmetic verb's Format-1 screen asks (pinned by <c>ArithmeticOperandRoleDriftTests</c>). This binder still never has to re-derive it.</para>
/// </summary>
internal sealed class InlineInvocationBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind one inline method invocation and return the expression that READS its result — a
    /// <see cref="BoundNumRef"/> over the §2023:8.4.3.4.4 GR1c temporary, the same carrier a user-defined
    /// function's result takes, so every general-operand chokepoint
    /// (<c>IntrinsicBinder.OperandOf</c> → <see cref="BoundFieldOperand"/>) already serves it.</summary>
    public BoundExpr OoBindInlineInvocation(Core.InlineMethodInvocationContext imi)
    {
        // The INTRODUCTION gate fires on RECOGNITION in the VersionConformancePass parse arm
        // (VisitInlineMethodInvocation → Check(InlineMethodInvocation2002)), never here: a below-2002 inline
        // invocation is an edition violation independent of whether its method resolves.
        var beforeInvocation = host.Window.Mark;
        var target = imi.objectReferenceAtom();
        // The plain term; null for an object-view receiver (§2023:8.4.3.1.4 GR1c applies the view first), which is bound
        // below as a computed receiver — its SR2 screens are the view's own (§2023:8.4.3.5.3), asked of its description.
        var term = target.objectReferenceTerm();

        // §2023:8.4.3.4.3 SR2, screened BEFORE resolution because both rejected shapes are RECEIVER shapes and the
        // general format admits them syntactically (the P3 superset parse: `objectReferenceAtom` is INVOKE's own
        // receiver rule — see CobolOO.g4).
        if (term?.predefinedNull() is not null)
        {
            ctx.Edition.Error(DiagnosticCatalog.InlineInvocationReceiver,
                "an inline method invocation's identifier-1 shall be of class object; the predefined object "
                + $"reference NULL shall not be specified ({InlineReceiverRule})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation through NULL");
        }
        // The universal half asks the diagnostic-free PROBE's item, never a committing resolution: identifier-1 is
        // resolved ONCE, by the receiver dispatch below, so a function-bearing subscript registers one pre-op and
        // is evaluated once (§2023:14.6.4; probe to discriminate, resolve to commit).
        if (term?.dataReference() is { } dr0 && ctx.Refs.Probe(dr0) is { } probed
            && RefuseUniversalInlineReceiver(probed.Item, WrittenSource.Of(dr0)) is { } refusedFirst)
            return refusedFirst;

        // §2023:8.4.3.1.3 SR1 recursion: each segment invokes on the temporary the previous one produced. A
        // function-identifier identifier-1 (`FUNCTION FOBJ (1) :: "M"`) is bound once, here, and its
        // temporary is the first segment's receiver exactly as a chained segment's is — so SR2's universal half below
        // asks it too, and it never reaches the receiver dispatch a second time.
        Place? chained = null;
        if (host.OoIdentifier.OoBindComputedAtom(target) is { } computed
            && (chained = host.OoIdentifier.OoObjectReferenceTemporary(computed, target, WrittenSource.Of(target), DiagnosticCatalog.InlineInvocationReceiver.Code,
                $"an inline method invocation's identifier-1 shall be of class object ({InlineReceiverRule})")) is null)
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation through a non-object identifier-1");
        // The receiver AS WRITTEN (spaces kept), which every diagnostic about a chained receiver names — never the
        // compiler's temporary.
        string written = WrittenSource.Of(target);
        foreach (var seg in imi.inlineInvocationSegment())
        {
            // §2023:8.4.3.4.3 SR2 binds EVERY segment's identifier-1, not only the written first one: identifier is
            // defined recursively (§2023:8.4.3.1.3 SR1), so `A1 :: "UNIV"` IS identifier-1 of `… :: "GETNAME"`, and a
            // universal temp there is the same excluded receiver: the universal
            // dynamic path never sets an implicit returning place and would end in COBOL2362.
            if (chained is { } recv && RefuseUniversalInlineReceiver(recv.Item, written) is { } refusedChained)
                return refusedChained;
            string receiverText = written;
            written += " " + WrittenSource.Of(seg);
            // literal-1 as written, or spelled by a constant-name (§2023:13.10.3 SR2) — a word that names no
            // literal-alias is no literal at all, and takes the same refusal.
            string? segmentMethod = seg.cobolWord() is { } methodWord
                ? host.Literal.LiteralAliasOf(methodWord) is { } alias ? host.InvokeOperand.OoMethodNameOf(alias) : null
                : host.InvokeOperand.OoMethodNameOf(seg.literal());
            if (segmentMethod is not { Length: > 0 } methodName)
            {
                ctx.Edition.Error(DiagnosticCatalog.InlineInvocationReceiver,
                    $"the inline method invocation '{WrittenSource.Of(seg)}': literal-1 (the method name) shall be a "
                    + "non-zero-length literal of class alphanumeric or national, or a constant-name that stands for "
                    + $"one ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.4.1", "§2023:8.4.3.4.2", y2014: "§2014:8.4.2.4.1")}; "
                    + $"{ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.4.2 SR3", "§2023:8.4.3.4.3 SR3", y2014: "§2014:8.4.2.4.2 SR3")} → "
                    + $"{ctx.Edition.Edition.CiteFrom2002("§2002:14.8.22.2 SR2", "§2023:14.9.23.3 SR2", y2014: "§2014:14.9.22.2 SR2")}; "
                    + $"{ctx.Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2")})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation method name");
            }
            ctx.Refs.Subscripts.ReadList(seg.argumentList);   // a '(' no table owns begins the next argument
            var site = InvocationSite.OfInlineSegment(seg, written);
            var activation = chained is { } prev
                ? host.Invoke.OoBindInstanceInvoke(site, prev, methodName, receiverText)
                : host.Invoke.OoBindByReceiver(site, term!, methodName);
            // Through a parameter-name: the method, and so the description of the temporary it returns,
            // is each expansion's; the statement is the expansion's too (the funnel keeps BoundDeferredToExpansion).
            if (activation is BoundDeferredToExpansion deferred)
                return BoundFailure.Carry<BoundExprError>(deferred.Construct, unbuilt: false);
            if (site.ImplicitReturningPlace is not { } result)
                // Every failure path already reported (the receiver, roster, arity and conformance
                // diagnostics are the INVOKE binder's own, re-worded by InvocationSite.Verb).
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"inline method invocation of \"{methodName}\"");
            // A property that is this invocation's identifier-1 or an argument has its value before the method runs (§2023:8.4.3.1.4 GR1d
            // before GR1e); wherever the statement places the invocation, the GET stands ahead of it.
            host.Window.PlacePropertyGetsAtArgument(beforeInvocation);
            host.Window.MarkArgumentSteps(beforeInvocation.PreOps);   // §2023:14.9.23.4 GR7a; a chained segment is evaluated on what the one before it returned
            ctx.Data.Procedure.PendingPreOps.Add(activation);
            chained = result;
        }
        if (chained is not { } place) return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation");

        // §2023:8.4.3.1.4 GR1g: a reference modifier applies to the identifier on the left — and the identifier
        // on the left of the tail IS the invocation, whose value is the temporary. The ONE ref-mod reading
        // (ReferenceResolver) is asked for it, so §2023:8.4.3.3.3's rules screen the temp exactly as they screen
        // any other data item.
        if (imi.refModPart() is { Length: > 0 } refMods)
        {
            if (ctx.Refs.RefMods.RefModOf(place, refMods, imi, imi.GetText()) is not { } modified)
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "reference-modified inline method invocation");
            place = modified;
        }
        ctx.Data.State.ResolvedOperands.RecordResult(imi, place.Item);
        return new BoundNumRef(place);
    }

    /// <summary>An inline method invocation's identifier-1 rule at the edition in force.</summary>
    private string InlineReceiverRule => ctx.Edition.Edition.CiteRuleFrom2002(
        "§2002:8.4.2.4.2 SR2", "§2023:8.4.3.4.3 SR2", y2014: "§2014:8.4.2.4.2 SR2");

    /// <summary>The universal half of §2023:8.4.3.4.3 SR2 — "Identifier-1 shall be of class object; neither the predefined
    /// object reference NULL nor a universal object reference shall be specified" — asked of ONE receiver, the
    /// written first one or a chained segment's temporary alike, so the two can never disagree.
    /// Null when the receiver is not a universal object reference; otherwise the reported refusal.</summary>
    private BoundExpr? RefuseUniversalInlineReceiver(DataItem receiver, string written)
    {
        if (receiver.Pic is not { Category: PicCategory.ObjectReference } pic
            || !(pic.ObjectRef ?? ObjectRefDescriptor.Universal).IsUniversal)
            return null;
        ctx.Edition.Error(DiagnosticCatalog.InlineInvocationReceiver,
            $"the inline method invocation through '{written}': a UNIVERSAL object reference shall "
            + $"not be specified as identifier-1 ({InlineReceiverRule}) — use an INVOKE statement, whose "
            + $"{host.InvokeOperand.InvokeGeneralRule("GR7c")} dynamic path carries the runtime conformance check");
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation through a universal object reference");
    }
}
