// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// <b>The §2023:8.4.3.1.2 FORMAT 5 IDENTIFIER, the object-view</b>: <c>identifier-1 AS { [FACTORY OF]
/// object-class-name-1 [ONLY] | interface-name-1 | UNIVERSAL }</c>, §2023:8.4.3.5.
///
/// <para><b>What it binds to.</b> §2023:8.4.3.5.4 GR1: "This reference of identifier-1 is treated at compile-time as though
/// it had the description specified by the AS phrase." The view is therefore a reference to identifier-1's object
/// under another description, and the binder gives it exactly that: a compiler temporary described by the AS phrase
/// (<c>CompilerTemps.ForObjectView</c>), filled by a statement pre-op (<see cref="BoundObjectView"/>) that copies
/// identifier-1's reference and makes GR2-GR6's run-time conformance check. The view is then the temporary, read by
/// the same <see cref="BoundNumRef"/> an inline invocation's result is, so every object-reference position that admits
/// a computed identifier (the INVOKE receiver, the inline receiver, SET Format 5's sender, RAISE) takes a view with no
/// arm of its own: <c>OoBindComputedObjectReference</c> is their one door.</para>
///
/// <para><b>Why a temporary is the reference itself.</b> An object reference holds a reference, never the object
/// (§2023:13.18.60.4 GR22), so a copy of it designates the same object; and §2023:8.4.3.5.3 SR2 forbids the view as a receiving
/// operand, so nothing can write through it. The pre-op runs where every identifier's activation runs, at its place
/// in the statement, before the statement's own action (the <c>PendingPreOps</c> hoist, §2023:8.4.3.1.4 GR1's order).</para>
/// </summary>
internal sealed class ObjectViewBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind one object-view and return the expression that reads it: a <see cref="BoundNumRef"/> over the
    /// view's temporary. Each AS phrase applies to the identifier on its left (§2023:8.4.3.1.4 GR1c), so a repeated phrase
    /// re-views the previous view.</summary>
    internal BoundExpr OoBindObjectView(Core.ObjectViewContext ov)
    {
        // The edition that introduced the object-view is checked on the parse tree, by ExpressionConstructGate.CheckObjectView.
        var beforeSubject = host.Window.Mark;
        var term = ov.objectReferenceTerm();
        string written = WrittenSource.Of(term);
        if (term.selfAndSuper() is { } viewSelf && host.PredefinedObject.UnreservedPredefinedObjectRefusal(viewSelf) is { } unreserved)
            return unreserved;

        // §2023:8.4.3.5.3 SR1: "Identifier-1 shall be of class object; the predefined object references SUPER and NULL shall
        // not be specified." The grammar, which parses a superset of the language, admits both, so they are refused by this rule.
        if (term.predefinedNull() is not null || term.selfAndSuper()?.SUPER() is not null)
        {
            using var atWord = ctx.Edition.At(term);   // the refusal is about the NULL / SUPER word
            return RefuseViewSubject(written, $"the predefined object reference {(term.predefinedNull() is not null ? "NULL" : "SUPER")} "
                + "shall not be specified as identifier-1");
        }

        Place? source = null;   // null = SELF, the object the method was invoked on (§2023:8.4.3.8.4)
        if (term.selfAndSuper() is not null)
        {
            if (!host.InMethod || host.OoCurrentClass is null)
            {
                // The shared §2023:8.4.3.8.3 SR1 refusal reports, at the SELF word; the expression channel carries it on.
                using var atWord = ctx.Edition.At(term);
                _ = host.PredefinedObject.RefusePredefinedObjectOutsideMethod($"the object-view '{WrittenSource.Of(ov)}': SELF");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "object-view of SELF outside a method");
            }
        }
        else if (host.OoIdentifier.OoBindComputedTerm(term) is { } computed)
        {
            // A function-identifier (§2023:8.4.3.1.2 Format 1) is an identifier-1 of class object exactly when the item it
            // references is an object reference (§2023:8.4.3.2.1): asked of its temporary, named as written.
            if ((source = host.OoIdentifier.OoObjectReferenceTemporary(computed, term, WrittenSource.Of(term), DiagnosticCatalog.ObjectViewSubject,
                    "identifier-1 of an object-view shall be of class object (ISO §2023:8.4.3.5.3 SR1)")) is null)
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "object-view of a non-object identifier-1");
        }
        else
        {
            var resolved = host.Operand.ResolveSending(term.dataReference()!);
            if (resolved.IsSpecialRegister)
                return RefuseViewSubject(written, "identifier-1 is not of class object (it is not an object reference)");
            if (resolved.PlaceOrReported(ctx.Edition) is not { } place)
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "object-view of an unresolved identifier-1");
            if (place.Item.Pic is not { Category: PicCategory.ObjectReference })
                return RefuseViewSubject(written, "identifier-1 is not of class object (it is not an object reference)");
            source = place;
        }

        host.Window.PlacePropertyGetsAtArgument(beforeSubject);   // identifier-1's own value is taken before the view of it
        return OoApplyViewPhrases(source, written, ov);
    }

    /// <summary>The AS phrases of <paramref name="ov"/> applied, in order, to identifier-1 already bound to
    /// <paramref name="source"/> (null = SELF): each phrase a temporary described by it, filled by a
    /// <see cref="BoundObjectView"/> pre-op from the previous one (§2023:8.4.3.5.4 GR1-GR7).</summary>
    private BoundExpr OoApplyViewPhrases(Place? source, string written, Core.ObjectViewContext ov)
    {
        foreach (var phrase in ov.objectViewPhrase())
        {
            string phraseText = WrittenSource.Of(phrase);
            ObjectRefDescriptor view = phrase.UNIVERSAL() is not null
                ? ObjectRefDescriptor.Universal   // GR7
                : ctx.Data.Oo.DescribeNamedReference(phrase, phrase.className(),
                    factory: phrase.FACTORY() is not null, only: phrase.ONLY() is not null,
                    $"the object-view '{written} {phraseText}'", "ISO §2023:8.4.3.5.2",
                    DiagnosticCatalog.ObjectViewInterfacePhrase, "ISO §2023:8.4.3.5.2; §2023:8.4.3.5.4 GR6");
            if (ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForObjectView(view, $"{written} {phraseText}")) is not { } temp)
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "the object-view's temporary");
            ctx.Data.Procedure.PendingPreOps.Add(new BoundObjectView(temp, source, view, $"{written} {phraseText}"));
            source = temp;
            written += " " + phraseText;
        }
        return new BoundNumRef(source!);
    }

    /// <summary>The resolver's view edge (<see cref="IStatementSite.ApplyObjectView"/>): the object-view of a qualified data
    /// item written as one chain, <c>A OF G AS C</c> (§2023:8.4.3.1.4 GR1a before c)), over the item already resolved.
    /// §2023:8.4.3.5.3 SR1 asks identifier-1's class here as it does for every other subject. <paramref name="subjectWritten"/>
    /// is identifier-1 as written, which a refusal names; <paramref name="subjectProperties"/> is the property-op mark from before it was resolved. Null having
    /// reported.</summary>
    internal Place? OoApplyObjectView(Place subject, Core.ObjectViewContext ov, WrittenReference subjectWritten, int subjectProperties)
    {
        string written = subjectWritten.Text;
        if (subject.Item.Pic is not { Category: PicCategory.ObjectReference })
        {
            _ = RefuseViewSubject(written, "identifier-1 is not of class object (it is not an object reference)");
            return null;
        }
        ctx.Data.Procedure.PendingPreOps.AddRange(host.PropertyAccess.OoDrainPropertyGets(subjectProperties));   // a subscript's property, before the view
        return OoApplyViewPhrases(subject, written, ov) is BoundNumRef { Place: var viewed } ? viewed : null;
    }

    /// <summary>§2023:8.4.3.5.3 SR1's refusal, naming identifier-1 as written.</summary>
    private BoundExpr RefuseViewSubject(string written, string why) =>
        BoundFailure.Report<BoundExprError>(ctx.Edition, DiagnosticArms.ObjectViewSubject.Identifier1ClassObjectPredefinedObject,
        "object-view identifier-1", written, why);
}
