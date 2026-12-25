// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>
/// ⛔ THE METHOD SEARCH OF AN INVOCATION WHOSE RECEIVER HAS A DESCRIPTION: an INVOKE through a class-name, a typed object reference,
/// SELF or SUPER, and an inline invocation (§2023:8.4.3.4.4 GR1 makes it one of those). The steps are
/// <see cref="MethodRoster.Resolve"/>'s; this half answers how the invocation meets one method, by binding it against that method
/// without a word (<see cref="EditionContext.Probing"/>). The universal INVOKE asks the same steps of the object at run time.
/// </summary>
internal sealed partial class OoBinder
{
    /// <summary>Where the methods of an invocation are searched (§2023:14.9.23.3 SR3, SR4): the factory or instance interface of
    /// <paramref name="Class"/>, for SUPER the class its search starts in (§2023:8.4.3.8.4 GR3, GR4), or the prototypes of
    /// <paramref name="Interface"/>. <paramref name="Containing"/> is the class whose method body invokes through SELF or SUPER, null
    /// for any other receiver.</summary>
    private readonly record struct MethodSearch(OoClassSymbol? Class, OoInterfaceSymbol? Interface, bool Factory, OoClassSymbol? Containing);

    /// <summary>Set while the invocation being bound also states how it meets the methods of the name another class can have (<see cref="BoundInvoke.Invocation"/>),
    /// because the class of its object is not known here.</summary>
    private bool _resolvedByObject;

    /// <summary>Set while <see cref="OoBindSearchedInvoke"/> asks how the invocation meets one of several methods, by binding it without a word.</summary>
    private bool _asking;

    /// <summary>What an invocation does that does not match the method it is bound to, as its warning says it (COBOL9508, §2023:9.3.6 6)):
    /// <paramref name="elsewhere"/> when an object of another class can have a method it matches.</summary>
    private static string NothingLocated(bool elsewhere) => elsewhere
        ? "so the statement raises EC-OO-METHOD unless the object is of a class whose other method of the name matches"
        : "so no method is located and the statement raises EC-OO-METHOD each time it runs";

    /// <summary>Whether §2023:9.3.6 resolves a method by the match of its signature at the edition in force; COBOL-2002 binds by the name (§2002:9.3.5).</summary>
    private bool ResolvesByMatch => WiseOwl.Cobol.Runtime.DialectBehaviors.IsActive(
        WiseOwl.Cobol.Runtime.DialectBehavior.MethodResolutionBySignatureMatch, ctx.Edition.DialectLevel);

    /// <summary>⛔ Bind the invocation to the method §2023:9.3.6 selects. "It is the class of the actual object referenced at runtime that is used in resolving
    /// a method invocation to a particular method implementation", so the object's class makes the search, in its CLR member of the name, and this
    /// half does two things. It makes the same search of the DESCRIBED class (<see cref="MethodRoster.Resolve"/> over its
    /// <see cref="MethodRoster.Candidates"/>), whose answer the conformance rules, the marshaling and every diagnostic are about;
    /// <paramref name="named"/>, the first method of the name, stands where it has none. And it states how the invocation meets each
    /// method another class can have (<see cref="WithInvocation"/>), unless no other class can be the object's: a class-name, a reference described with
    /// ONLY, a FINAL class, and object-class-name-1 OF SUPER, whose search no runtime class changes (§2023:8.4.3.8.4 GR4).
    /// <para>A class that inherits methods of several signatures under the name can resolve the invocation in another CLR member than the one the described class has. What the
    /// invocation passes depends on the method, so the statement calls that member itself on an object of such a class (<see cref="BoundInvoke.OfSubclasses"/>).</para></summary>
    private BoundStatement OoBindSearchedInvoke(InvocationSite site, OoMethodSymbol named, MethodSearch search, InvokeForm form,
        Place? receiver, ObjectRefDescriptor invokedWith)
    {
        var candidates = search.Class is { } searched ? MethodRoster.Of(searched, search.Factory).Candidates(named.RosterKey) : [named];
        // The search is made here and nowhere else: SUPER in a FINAL class has no entry a subclass could answer otherwise (OoClassSymbol.SuperEntries).
        bool madeHere = form is InvokeForm.SuperOf || form is InvokeForm.Super && search.Containing!.IsFinal;
        bool classKnown = madeHere || form is InvokeForm.Factory || form is InvokeForm.Instance && invokedWith.Only
            || form is InvokeForm.Self or InvokeForm.Instance && (search.Containing ?? search.Class) is { IsFinal: true };
        _resolvedByObject = ResolvesByMatch && !classKnown;
        try
        {
            var asked = new Dictionary<OoMethodSymbol, MethodMatch>(ReferenceEqualityComparer.Instance);
            var selected = candidates.Count > 1 ? MethodRoster.Resolve(candidates, m => asked.TryGetValue(m, out var known) ? known : asked[m] = Ask(m)) ?? named : named;
            if (form is InvokeForm.Super or InvokeForm.SuperOf) search.Containing!.RecordSuperSelection(selected, unqualified: form is InvokeForm.Super);
            var elsewhere = _resolvedByObject ? OfSubclasses(selected, asked) : [];
            var bound = Bind(selected);
            if (madeHere || selected.Standard is not StandardMethod.None || bound is not BoundInvoke invoke) return bound;
            // the methods the CLR member of the selected one presents, the first of which gives the member its signature
            var presented = candidates.Where(m => m.Slot == selected.Slot).ToList();
            invoke = invoke with { Presented = presented[0], OfSubclasses = [.. elsewhere.Select(e => WithOperandsOf(invoke, e))] };
            if (!_resolvedByObject && presented.Count == 1) return invoke;
            invoke = WithInvocation(invoke, selected, site.Args.Count);
            if (search.Interface is { } presenting) WarnOfImplementers($"{site.Verb} \"{selected.DisplayName}\"", invoke, presenting);
            return invoke;
        }
        finally { _resolvedByObject = false; }

        // A method of the standard class BASE has a call of its own (§2023:16.2).
        BoundStatement Bind(OoMethodSymbol m) => m.Standard is not StandardMethod.None && search.Class is not null
            ? OoBindStandardInvoke(site, m, form, receiver, search.Containing is null ? search.Class : null, invokedWith)
            : OoBindResolvedInvoke(site, m, form, receiver, invokedWith);

        // Bound without a word, and without the steps its operands put ahead of the statement.
        BoundStatement Silently(OoMethodSymbol m)
        {
            var mark = host.Window.Mark;
            BoundStatement probe;
            using (ctx.Edition.Probing()) probe = Bind(m);
            host.Window.Discard(mark);
            return probe;
        }

        MethodMatch Ask(OoMethodSymbol m)
        {
            _asking = true;
            var probe = Silently(m);
            _asking = false;
            return probe is not BoundInvoke { NoMatch: null } met ? MethodMatch.None
                : (met.Args ?? []).Any(a => a.Truncated) ? MethodMatch.Truncating
                : (met.Args ?? []).All(a => a.MatchesExactly) ? MethodMatch.Exact : MethodMatch.Match;
        }

        // The classes of the described class or interface that inherit methods of several signatures under the name, the most derived first, each with the invocation of the
        // method it resolves to. A class whose answer is the described class's member needs none, unless a class it inherits from has another. For an unqualified SUPER they are
        // the subclasses of the containing class, each with its restricted search as the runtime class (§2023:8.4.3.8.4 GR3), whose answer is called without dispatch.
        List<BoundInvoke> OfSubclasses(OoMethodSymbol selected, Dictionary<OoMethodSymbol, MethodMatch> asked)
        {
            var calls = new List<BoundInvoke>();
            int needed = 0;
            bool super = form is InvokeForm.Super;
            var described = super ? search.Containing : search.Class;
            foreach (var cls in (host.OoClasses is { } table ? table.Classes.Concat(table.ImportedClasses) : []).OrderByDescending(c => c.Lineage().Count()))
                foreach (bool factory in search.Interface is null ? [search.Factory] : (ReadOnlySpan<bool>)[false, true])
                {
                    if (!(search.Interface is { } implemented ? ObjectReferenceFacts.ImplementsClosure(cls, factory).Contains(implemented) : cls.Lineage().Skip(1).Contains(described))) continue;
                    var roster = MethodRoster.Of(cls, factory);
                    var methods = super ? cls.SuperSearchMethods(described!, named.RosterKey, factory) : roster.Candidates(named.RosterKey);
                    if (methods.All(m => m.Slot == methods[0].Slot)) continue;
                    if (MethodRoster.Resolve(methods, m => asked.TryGetValue(m, out var known) ? known : asked[m] = Ask(m)) is not { } bound) continue;
                    if (Silently(bound) is not BoundInvoke { Method.Standard: StandardMethod.None } call) continue;
                    calls.Add(WithInvocation(call with
                    {
                        Presented = super ? bound : methods.First(m => m.Slot == bound.Slot), ReceiverClass = cls, FoundClass = cls.Described(factory, only: false),
                    }, bound, site.Args.Count));
                    if (bound.Slot != (search.Interface is null ? selected : OverrideResolver.Implementing(roster, selected))?.Slot) needed = calls.Count;
                    if (super) described!.RecordSuperSelectionOf(cls, bound);
                }
            return calls[..needed];
        }

        // The operands of the statement are evaluated and identified once (§2023:14.9.23.4 GR7a), whichever method runs. An inline invocation references the temporary of the
        // described class's method, whose description it was compiled for, so the result of another is moved there (match rule 7).
        BoundInvoke WithOperandsOf(BoundInvoke statement, BoundInvoke call) => call with
        {
            Receiver = statement.Receiver,
            Returning = statement.Returning,
            ReturningVia = site.ReturningImplicit && call.ReturningSource?.Pic is not { Category: PicCategory.ObjectReference } ? call.Returning : call.ReturningVia,
            Args = [.. (call.Args ?? []).Select((a, i) => i < site.Args.Count && statement.Args![i] is var evaluated
                ? a with { Source = evaluated.Source, ContentExpr = evaluated.ContentExpr, ContentBool = evaluated.ContentBool } : a)],
        };
    }

    /// <summary>COBOL9508 for an invocation through a reference described with <paramref name="presenting"/> that matches the prototype and no method of a class known here that
    /// implements the interface: the class of the object binds the method (§2023:9.3.6), and a prototype and the method that implements it can be a group and
    /// an elementary item at one parameter (<see cref="ActivationDescriptions.KindOf"/>), which an argument passed by reference does not match alike. An invocation that
    /// does not match the prototype has its own warning. The returning item needs no question: that of the method conforms to the prototype's.</summary>
    private void WarnOfImplementers(string subject, BoundInvoke invoke, OoInterfaceSymbol presenting)
    {
        if (invoke.Invocation is not { NoMatch: null } stated || invoke.Method is not { } prototype) return;
        var missed = new List<string>();
        foreach (var cls in (host.OoClasses is { } table ? table.ClassDefinitions.Concat(table.ImportedClasses) : []))
            foreach (bool factory in (ReadOnlySpan<bool>)[false, true])
                if (ObjectReferenceFacts.ImplementsClosure(cls, factory).Contains(presenting)
                    && MethodRoster.Of(cls, factory).Candidates(prototype.RosterKey) is { Count: > 0 } methods
                    && methods.All(m => m.Binding is not null && !stated.MatchesParameters(m.ParameterKinds)))
                    missed.Add($"'{cls.DisplayName}'");
        if (missed.Count == 0) return;
        ctx.Edition.Warning(DiagnosticCatalog.InvokeArgumentNeverMatches,
            $"{subject}: the invocation matches the prototype of interface '{presenting.DisplayName}' and no method of the class "
            + $"{string.Join(", ", missed)}, which implements the interface, so the statement raises EC-OO-METHOD on an object of that class "
            + $"({ctx.Edition.Edition.CiteRuleFrom2014("§2014:14.9.22.3 GR7b; §2014:9.3.6 6)", "§2023:14.9.23.4 GR7b; §2023:9.3.6 6)")}): an argument passed by reference is "
            + "described as the parameter of the prototype is, and the parameter of the method is a group where that one is elementary, or the reverse "
            + $"({ctx.Edition.Edition.CiteRuleFrom2014("§2014:9.3.6 GRL3.3e", "§2023:9.3.6 GRL3.3e")})");
    }

    /// <summary><paramref name="invoke"/>, bound to <paramref name="m"/>, with what it tells the class of the object
    /// (<see cref="WiseOwl.Cobol.Runtime.MethodInvocation"/>): how each argument meets its parameter in <paramref name="m"/> and in a method whose parameter is of the other kind, and the
    /// returning item. An invocation that does not match <paramref name="m"/> is made all the same when a method of another class can match it, and carries why;
    /// one that no method can match stays as it is, and raises EC-OO-METHOD here (<see cref="BoundInvoke.NoMatch"/>).</summary>
    private BoundInvoke WithInvocation(BoundInvoke invoke, OoMethodSymbol m, int written)
    {
        if (!m.TakesInvocation) return invoke;
        var args = invoke.Args ?? [];
        if (invoke.NoMatch is not null
            && (!_resolvedByObject || args.Any(a => a.NoMatch is not null && a.OfOtherKind is MethodMatch.None)
                || invoke.InvocationNoMatch is not null && !(m.ReturningVaries && invoke.Returning is not null
                    && ParameterConformance.ArgumentCountConforms(m.Binding!.Formals, written, f => f.Optional)))) return invoke;
        string kinds = m.ParameterKinds;
        string Met(char kind) => string.Concat(args.Select((a, i) => Verdict(kinds[i] is WiseOwl.Cobol.Runtime.MethodInvocation.OnlyKind || kinds[i] == kind
            ? a.NoMatch is not null ? MethodMatch.None : a.MatchesExactly ? MethodMatch.Exact : MethodMatch.Match : a.OfOtherKind)));
        return invoke with
        {
            Invocation = new(Met(WiseOwl.Cobol.Runtime.MethodInvocation.ElementaryKind), Met(WiseOwl.Cobol.Runtime.MethodInvocation.GroupKind),
                m.ReturningVaries && invoke.Returning is { } receiving ? ActivationDescriptions.OfPlace(receiving, host.OoClasses) : null, invoke.NoMatch),
            Args = [.. args.Select(a => a.NoMatch is null ? a : a with { NoMatch = null, Formal = a.ConvertedForOtherKind ?? a.Formal, ConvertedForOtherKind = null })],
            InvocationNoMatch = null,
        };

        static char Verdict(MethodMatch match) => match switch
        {
            MethodMatch.Exact => WiseOwl.Cobol.Runtime.MethodInvocation.Exact,
            MethodMatch.Match => WiseOwl.Cobol.Runtime.MethodInvocation.Match,
            _ => WiseOwl.Cobol.Runtime.MethodInvocation.NoMatch,
        };
    }

    /// <summary><paramref name="invoke"/> of a property method, whose temporary has the description of the method's parameter or returning item (§2023:8.4.3.9.4 GR1, GR2), with what it
    /// tells the class of the object: each argument is of its own parameter's kind, and passed by reference meets no other. A property of an interface is
    /// reached through the interface that presents its method, as the method of an INVOKE is.</summary>
    private BoundInvoke WithAccessorInvocation(OoPendingPropertyOp op, BoundInvoke invoke)
    {
        invoke = invoke with { ReceiverInterface = op.Interface };
        if (!ResolvesByMatch) return invoke;
        invoke = WithInvocation(invoke with { Args = invoke.Args?.Select(a => a with { MatchesExactly = true }).ToList() }, invoke.Method!, invoke.Args?.Count ?? 0);
        if (op.Interface is { } presenting) WarnOfImplementers($"object property '{op.PropName}' OF '{op.ReceiverName}'", invoke, presenting);
        return invoke;
    }

    /// <summary><paramref name="verdict"/> with how <paramref name="argument"/>, passed by reference, meets a parameter of the other kind than <paramref name="formal"/>
    /// (<see cref="ActivationDescriptions.OfOtherKind"/>): exactly or not at all (§2023:9.3.6: "All parameters passed by reference are exact matches"), and for a slice whose
    /// length is a run-time value exactly at one length.</summary>
    private ArgumentVerdict WithMatchOfOtherKind(ArgumentVerdict verdict, Place argument, OoFormal formal)
    {
        if (!_resolvedByObject || ActivationDescriptions.OfOtherKind(formal) is not { } other
            || ActivationDescriptions.OfPlace(argument, host.OoClasses) is not { } a) return verdict;
        var clauses = ConformanceChapter.Of(ctx.Edition.Edition);
        if (WiseOwl.Cobol.Runtime.ActivationMatch.MatchViolation(a, other, clauses) is null) return verdict with { OfOtherKind = MethodMatch.Exact };
        return ActivationDescriptions.MatchingLength(a, other, clauses) is { } length
            ? verdict with { OfOtherKind = MethodMatch.Exact, MatchingLength = length } : verdict;
    }

    /// <summary>The item whose description the value of a BY CONTENT argument is converted to for a parameter of the other kind than
    /// <paramref name="formal"/>, or null when the two values are the same: an alphanumeric sending operand fills the positions of a group and of an
    /// elementary alphanumeric item alike, and any other is converted for an elementary item and moved to a group as it stands (§2023:14.9.25.4 GR4).</summary>
    private DataItem? OtherKindOf(BoundInvokeArg argument, OoFormal formal)
    {
        if (_asking || !argument.ByContent || argument.OfOtherKind is MethodMatch.None || argument.ContentFill is not null
            || argument.StringLiteral is { Category: PicCategory.Alphanumeric }) return null;
        if (argument.Source is { } source && (source is RefModPlace || source.DescribedItem is not { } item || item.IsPlainGroup
                || item.Pic is { Usage: Usage.Display, Category: PicCategory.Alphanumeric })) return null;
        return ctx.Data.Temps.ForArgumentOfOtherKind(formal.Item);
    }
}
