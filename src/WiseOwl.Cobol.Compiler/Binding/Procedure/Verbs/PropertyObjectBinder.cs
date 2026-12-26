// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// ⛔ <b>THE OBJECT OF AN OBJECT PROPERTY WHEN A WORD CANNOT SPELL IT</b> — the procedure
/// binder's half of §2023:8.4.3.1.2 Format 7 (<c>property-name-1 OF identifier-3</c>), reached through the resolver's
/// statement site (<see cref="IStatementSite.BindPropertyObject"/>) for the <c>propertyObject</c> suffix: SELF, SUPER and <c>object-class-name-1 OF
/// SUPER</c> (§2023:8.4.3.8.3 SR3 names "the object in an object-property identifier" as one of SUPER's two homes), an
/// object-view, a function-identifier, NULL. The word chains (a qualified or subscripted data name, a chained property)
/// never reach here: the resolver reads them itself.
/// <para>SELF and SUPER select the accessor exactly as an INVOKE through them selects a method — the ONE
/// <see cref="OoPredefinedSearchRoot"/>, so SR1 (a method only), SR4 (the qualifier names the INHERITS class) and GR3 / GR4
/// (where the search starts) are asked once for both — and the accessor is invoked on the current object
/// (<see cref="InvokeForm.Self"/>, <see cref="InvokeForm.Super"/> or <see cref="InvokeForm.SuperOf"/>), the object "used to invoke
/// the method" (§2023:8.4.3.8.4 GR1). A view or a function is bound by its own binder to the temporary it references, which
/// is then an ordinary instance receiver.</para>
/// </summary>
internal sealed class PropertyObjectBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Bind <paramref name="po"/>'s object as a property receiver (see the class summary); null having reported,
    /// or — under a resolver <paramref name="probe"/> — null whenever the answer would need a side effect (a function's
    /// activation) or a diagnostic.</summary>
    internal PropertyReceiver? OoBindPropertyObject(Core.PropertyObjectContext po,
        Core.CobolWordContext? superQualifier, bool probe)
    {
        if (po.SELF() is not null || po.SUPER() is not null)
        {
            bool isSuper = po.SUPER() is not null;
            if (host.PredefinedObject.OoPredefinedSearchRoot(isSuper, (po.SELF() ?? po.SUPER()).Symbol, superQualifier, "the object-property object",
                    report: !probe) is not { } root)
                return null;
            // SUPER over a formal superclass: the accessor is the actual's, each expansion's question.
            if (root.SearchRoot is null)
            {
                if (!probe) ctx.Edition.NoteExpansionDeferred($"an object property of {(superQualifier is null ? "SUPER" : superQualifier.GetText() + " OF SUPER")}");
                return null;
            }
            // §2023:14.9.23.3 SR4 f)–i): a factory method's SELF / SUPER resolve over the FACTORY interface.
            return new(!isSuper ? InvokeForm.Self : superQualifier is null ? InvokeForm.Super : InvokeForm.SuperOf, null, root.SearchRoot,
                null, host.OoInFactory, SuperFrom: isSuper ? root.Current : null);
        }
        if (po.predefinedNull() is not null)
        {
            // §2023:8.4.3.9.3 SR2: "Identifier-1 shall be an object reference; neither a universal object reference nor the
            // predefined object reference NULL shall be specified."
            if (!probe)
                ctx.Edition.Error(DiagnosticCatalog.PropertyObject,
                    $"'{WrittenSource.Of(po.Parent.Parent as Antlr4.Runtime.ParserRuleContext ?? po)}': its object "
                    + "shall not be the predefined object reference NULL (ISO §2023:8.4.3.9.3 SR2)");
            return null;
        }
        if (probe)
            return po.objectView() is { } pv ? DescribedByView(pv)
                : po.functionCall() is { } fc ? DescribedByFunction(host.Intrinsic.SignatureOf(fc)) : null;

        BoundExpr bound = po.objectView() is { } ov ? host.ObjectView.OoBindObjectView(ov) : host.Intrinsic.BindIntrinsic(po.functionCall(), resultModified: ObjectPropertyResolver.ResultRefModsOf(po).Length == 0);
        return ComputedPropertyObject(bound, po, WrittenSource.Of(po));

        // A probe's reading of a view: the roster its LAST phrase describes, looked up without a diagnostic (the ONE reading
        // the invocation probe asks too).
        PropertyReceiver? DescribedByView(Core.ObjectViewContext view) =>
            host.InvokedMethods.ViewTarget(view) is { } target ? new(InvokeForm.Instance, null, target.Class, target.Interface, target.Factory) : null;
    }

    /// <summary>The property object that is a function-identifier written without the word FUNCTION (<c>P OF OBJF</c>, ISO §2023:8.4.3.2.3 SR2),
    /// which parses as a word of the reference's chain: true when <paramref name="written"/> is one, with <paramref name="receiver"/> as
    /// <see cref="OoBindPropertyObject"/> answers it for the form with the word.</summary>
    internal bool OoTryBindPropertyFunction(WrittenReference written, bool probe, out PropertyReceiver? receiver)
    {
        receiver = null;
        if (!host.Intrinsic.IsKeywordOmittedFunction(written)) return false;
        receiver = probe ? DescribedByFunction(host.Intrinsic.SignatureOf(written.Head!.Start))
            : host.Intrinsic.KeywordOmittedFunction(written) is { } bound ? ComputedPropertyObject(bound, written.Node, written.Text) : null;
        return true;
    }

    /// <summary>The receiver a computed property object is: the temporary it references, which shall be an object reference.</summary>
    private PropertyReceiver? ComputedPropertyObject(BoundExpr bound, Antlr4.Runtime.ParserRuleContext written, string text) =>
        host.OoIdentifier.OoObjectReferenceTemporary(bound, written, text, DiagnosticCatalog.PropertyObject.Code,
                "identifier-1 of an object property shall be an object reference (ISO §2023:8.4.3.9.3 SR2)") is { } temp
            ? new(InvokeForm.Instance, temp, null, null, false)
            : null;

    /// <summary>A probe's reading of a function-identifier: activating it is a side effect, so the probe takes the description its result
    /// temporary WOULD carry — §2023:8.4.3.2.4 GR1: "the description, class, and category of the temporary data item is that specified by the
    /// description in the linkage section of the item specified in the RETURNING phrase" of the function (prototype) — and the resolver reads
    /// the roster off it, the same fact the committing arm reads off the bound temporary. An intrinsic function, or one that returns no object
    /// reference, answers null: it is no property's object.</summary>
    private static PropertyReceiver? DescribedByFunction(UserFunctionSignature? function) =>
        function?.Returning is { Pic.Category: PicCategory.ObjectReference } item
            ? new(InvokeForm.Instance, null, null, null, false, item)
            : null;
}
