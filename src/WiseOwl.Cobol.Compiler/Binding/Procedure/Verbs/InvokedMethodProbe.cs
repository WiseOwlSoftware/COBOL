// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>Which method an invocation names, and what its RETURNING item is, asked without binding the invocation or reporting anything: the answer decides how a
/// reference to its result is read.</summary>
internal sealed class InvokedMethodProbe(BinderContext ctx, StatementBindContext host)
{
    // ── THE DIAGNOSTIC-FREE PROBE OF THE METHODS AN INVOCATION ACTIVATES ─────────────────────

    /// <summary>⛔ THE METHODS AN INLINE METHOD INVOCATION ACTIVATES, SELECTED WITHOUT BINDING OR REPORTING ANYTHING, so a
    /// statement-level question may ask it (<c>GatedMessageTagScreen.NamesGatedMessageTag</c>) as
    /// <see cref="IntrinsicBinder.SignatureOf(Core.FunctionCallContext)"/> answers it for a function. One method per segment,
    /// in order: each segment's identifier-1 is the previous segment's temporary (§2023:8.4.3.1.3 SR1), whose description is
    /// the RETURNING item of the method that segment invoked (§2023:8.4.3.4.4 GR1b), and the first segment's is the written
    /// receiver's (<see cref="ProbedRoster(Core.ObjectReferenceAtomContext)"/>). The list stops at the first segment whose
    /// roster or method the probe cannot select — a universal receiver (dynamic, and SR2's refusal inline), a description
    /// through a parameter-name (each expansion's), a method name that is no literal, a method the roster lacks — and the
    /// binder's own refusals speak when the invocation is bound.</summary>
    internal IReadOnlyList<OoMethodSymbol> InvokedMethodsOf(Core.InlineMethodInvocationContext imi)
    {
        var methods = new List<OoMethodSymbol>();
        var roster = ProbedRoster(imi.objectReferenceAtom());
        foreach (var seg in imi.inlineInvocationSegment())
        {
            if (roster is not { } r
                || ProbedMethodName(seg.cobolWord() is { } word ? host.Literal.LiteralAliasOf(word) : null, seg.literal()) is not { } name
                || r.Find(new ExternalizedMethodName(name)) is not { } method)
                break;
            methods.Add(method);
            roster = method.Binding?.Returning is { } returned ? ProbedRoster(returned) : null;
        }
        return methods;
    }

    /// <summary>The method an INVOKE statement activates, selected as <see cref="InvokedMethodsOf"/> selects an inline
    /// segment's — the same receiver, the same roster, the same externalized name (§2023:8.4.3.4.4 GR1 defines the inline form
    /// as this statement) — or null where the probe cannot select it, identifier-2 included (SR7: a universal receiver's
    /// method is chosen at run time).</summary>
    internal OoMethodSymbol? InvokedMethodOf(Core.InvokeStatementContext inv)
    {
        var target = inv.invokeTarget().objectReference();
        var roster = target.inlineMethodInvocation() is { } chain ? ProbedResultRoster(chain) : ProbedRoster(target.objectReferenceAtom()!);
        var written = inv.invokeMethodName();
        return roster is { } r
               && ProbedMethodName(written.sendingIdentifier()?.dataReference() is { } word ? host.Literal.LiteralAliasOf(word) : null, written.literal()) is { } name
            ? r.Find(new ExternalizedMethodName(name))
            : null;
    }

    /// <summary>The roster an inline invocation's RESULT selects when it is itself a receiver (<c>INVOKE A :: "M" "N"</c>):
    /// its last method's RETURNING item's (§2023:8.4.3.4.4 GR1b), only when every segment was selected.</summary>
    private MethodRoster? ProbedResultRoster(Core.InlineMethodInvocationContext imi) =>
        InvocationResultOf(imi) is { } returned ? ProbedRoster(returned) : null;

    /// <summary>The RETURNING item of the method an inline invocation's last segment activates, which describes its value
    /// (§2023:8.4.3.4.4 GR1b), or null when the probe cannot select every segment's method (<see cref="InvokedMethodsOf"/>).</summary>
    internal DataItem? InvocationResultOf(Core.InlineMethodInvocationContext imi) =>
        InvokedMethodsOf(imi) is var methods && methods.Count == imi.inlineInvocationSegment().Length
            ? methods[^1].Binding?.Returning
            : null;

    /// <summary>The roster a written receiver selects, read without binding it, in <see cref="InvokeBinder.OoBindByReceiver"/>'s order:
    /// an object-view's last AS phrase (<see cref="ViewRoster"/>); SELF, SUPER and <c>object-class-name-1 OF SUPER</c> through
    /// the ONE search root (<see cref="PredefinedObjectRules.OoPredefinedSearchRoot"/>, not reporting) over the containing method's factory or
    /// instance interface (§2023:14.9.23.3 SR4 f)–i)); a function-identifier's RETURNING item (§2023:8.4.3.2.4 GR1); a data
    /// item's description; and a class-name, whose factory interface it invokes (§2023:14.9.23.4 GR2). Null for NULL and for
    /// a receiver no roster answers.</summary>
    private MethodRoster? ProbedRoster(Core.ObjectReferenceAtomContext atom)
    {
        if (atom.objectView() is { } view) return ViewRoster(view);
        var term = atom.objectReferenceTerm();
        if (term?.selfAndSuper() is { } predefined)
            return ProbedPredefinedRoster(predefined.SUPER() is not null, predefined.Start, qualifier: null);
        if (term?.functionCall() is { } call)
            return host.Intrinsic.SignatureOf(call)?.Returning is { } returned ? ProbedRoster(returned) : null;
        if (term?.dataReference() is not { } dref) return null;
        if (ctx.Refs.ObjectProperties.QualifiedSuperClass(dref) is { } qualifier)
            return ProbedPredefinedRoster(isSuper: true, dref.dataReferenceSuffix()[0].propertyObject().SUPER().Symbol, qualifier);
        if (ctx.Refs.NamedItem(dref) is { } named) return ProbedRoster(named);
        return host.OoClasses?.Names.Lookup(dref, dref, Compiler.Oo.OoNameWant.Class).Class
            is { } cls ? MethodRoster.Of(cls, factory: true) : null;
    }

    /// <summary>The roster SELF or [object-class-name-1 OF] SUPER selects, or null wherever <see cref="PredefinedObjectRules.OoPredefinedSearchRoot"/>
    /// would refuse or defer.</summary>
    private MethodRoster? ProbedPredefinedRoster(bool isSuper, Antlr4.Runtime.IToken word, Core.CobolWordContext? qualifier) =>
        host.PredefinedObject.OoPredefinedSearchRoot(isSuper, word, qualifier, "", report: false) is { SearchRoot: { } root }
            ? MethodRoster.Of(root, host.OoInFactory)
            : null;

    /// <summary>The roster an object reference described as <paramref name="item"/> selects (§2023:14.9.23.3 SR4 a)–e)):
    /// an interface's prototype closure, or a class's (or ACTIVE-CLASS's) factory or instance interface by its FACTORY phrase.
    /// Null for a universal reference, one described through a parameter-name, and any item that is no object reference.</summary>
    private MethodRoster? ProbedRoster(DataItem item)
    {
        if (item.Pic is not { Category: PicCategory.ObjectReference, ObjectRef: { IsUniversal: false, Formal: false, Name: { } name } described })
            return null;
        // Re-looks-up a name the data description entry already scope-checked (COBOL0813), as OoBindInstanceInvoke does.
        return described.Kind is ObjectRefKind.Interface
            ? host.OoClasses?.Names.InterfaceOf(described) is { } iface ? MethodRoster.Of(iface, host.OoClasses.Names.AllPrototypes(iface)) : null
            : host.OoClasses?.Names.ClassOf(described) is { } cls ? MethodRoster.Of(cls, described.Factory) : null;
    }

    /// <summary>The roster an object-view selects: its LAST AS phrase's description, because each phrase views the identifier
    /// on its left (§2023:8.4.3.1.4 GR1c) and the reference "is treated at compile-time as though it had the description
    /// specified by the AS phrase" (§2023:8.4.3.5.4 GR1). Null for AS UNIVERSAL and for a name no roster answers. Diagnostic-free:
    /// the invocation probe and the property-object probe (<see cref="PropertyObjectBinder.OoBindPropertyObject"/>) both read it.</summary>
    internal MethodRoster? ViewRoster(Core.ObjectViewContext view) =>
        ViewTarget(view) is not { } target ? null
        : target.Interface is { } iface ? MethodRoster.Of(iface, host.OoClasses!.Names.AllPrototypes(iface))
        : MethodRoster.Of(target.Class!, target.Factory);

    /// <summary>The class (with its FACTORY phrase) or interface an object-view's LAST AS phrase names, read without a diagnostic
    /// (<see cref="ViewRoster"/>'s receiver, which the property-object probe reads too); null for AS UNIVERSAL and for a name
    /// nothing answers.</summary>
    internal (OoClassSymbol? Class, OoInterfaceSymbol? Interface, bool Factory)? ViewTarget(Core.ObjectViewContext view)
    {
        var last = view.objectViewPhrase()[^1];
        if (last.UNIVERSAL() is not null) return null;
        var found = host.OoClasses?.Names.Lookup(last, last.className(), Compiler.Oo.OoNameWant.Either) ?? default;
        return !found.Ok ? null
            : found.Interface is { } iface ? (null, iface, false)
            : (found.Class, null, last.FACTORY() is not null);
    }

    /// <summary>literal-1 of an invocation as the probe reads it — the written literal, or the constant-name spelling it
    /// (§2023:13.10.3 SR2) — FORMED as the binder forms it (DOC-A.1-68), or null for a word that spells no literal and for a
    /// zero-length name. A concatenation is folded by <see cref="ConcatFolder.Peek"/>, which reports nothing.</summary>
    private string? ProbedMethodName(LiteralOperandBinder.LiteralAlias? alias, Core.LiteralContext? literal) =>
        (alias is { } spelled ? host.InvokeOperand.OoMethodNameOf(spelled) : host.InvokeOperand.OoMethodNameOf(literal, probe: true)) is { Length: > 0 } name
            ? WiseOwl.Cobol.Runtime.ExternalizedNames.Form(name)
            : null;
}
