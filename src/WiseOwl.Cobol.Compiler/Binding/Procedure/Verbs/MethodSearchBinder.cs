// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using CobolPassMode = WiseOwl.Cobol.Runtime.Control.CobolPassMode;

/// <summary>
/// The method SEARCH of an invocation whose receiver has a description: an INVOKE through a class-name, a typed object reference,
/// SELF or SUPER, and an inline invocation (§2023:8.4.3.4.4 GR1 makes it one of those). The steps are
/// <see cref="MethodRoster.Resolve"/>'s; this class answers how the invocation meets one method, by binding it against that method
/// without a word (<see cref="EditionContext.Probing"/>). The universal INVOKE asks the same steps of the object at run time.
/// </summary>
internal sealed class MethodSearchBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Where the methods of an invocation are searched (§2023:14.9.23.3 SR3, SR4): the factory or instance interface of
    /// <paramref name="Class"/>, for SUPER the class its search starts in (§2023:8.4.3.8.4 GR3, GR4), or the prototypes of
    /// <paramref name="Interface"/>. <paramref name="Containing"/> is the class whose method body invokes through SELF or SUPER, null
    /// for any other receiver. <paramref name="NotLocated"/> says why the search finds no method when the statement runs, for object-class-name-1 OF SUPER
    /// with a method that only another superclass has, which is then <paramref name="Class"/> (<see cref="WarnMethodOfAnotherSuperclass"/>); null for every other search.</summary>
    internal readonly record struct MethodSearch(OoClassSymbol? Class, OoInterfaceSymbol? Interface, bool Factory, OoClassSymbol? Containing, string? NotLocated = null);

    /// <summary>A method that only another superclass has, named through object-class-name-1 of SUPER. The source is legal: §2023:14.9.23.3 SR4 h) and i) ask that
    /// literal-1 name a method "of a class inherited by the class containing the INVOKE statement", and §2023:8.4.3.9.3 SR3 and SR4 that the accessor of a property exist
    /// in the object, and <paramref name="other"/> satisfies both. The limit to object-class-name-1 is a general rule on the search (§2023:8.4.3.8.4 GR4), so the search
    /// finds no method and §2023:14.9.23.4 GR7b sets EC-OO-METHOD to exist each time the statement runs. Warns (COBOL9771) and answers the reason the
    /// exception carries (<see cref="BoundInvoke.InvocationNoMatch"/>).</summary>
    internal string WarnMethodOfAnotherSuperclass(string subject, OoClassSymbol searched, OoClassSymbol other)
    {
        string why = $"the search for the method includes only the methods defined for '{searched.DisplayName}', and only '{other.DisplayName}' has the method ("
            + ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.8.3 GR4", "§2023:8.4.3.8.4 GR4", y2014: "§2014:8.4.2.8.3 GR4") + ")";
        ctx.Edition.Warning(DiagnosticArms.SuperQualifierWithoutMethod.WriteSuperInvoke, subject, why, NothingLocated(elsewhere: false),
            host.InvokeOperand.InvokeResolutionRule, other.DisplayName);
        return why;
    }

    /// <summary>Set while the invocation being bound also states how it meets the methods of the name another class can have (<see cref="BoundInvoke.Invocation"/>),
    /// because the class of its object is not known here.</summary>
    internal bool ResolvedByObject { get; private set; }

    /// <summary>Set while <see cref="OoBindSearchedInvoke"/> asks how the invocation meets one of several methods, by binding it without a word.</summary>
    internal bool Asking { get; private set; }

    /// <summary>What each inline invocation written in an argument of the outermost search now being made was bound to on trial. How it meets the parameters around it
    /// depends on the temporary it references alone (§2023:8.4.3.4.4 GR1), which is the same for every method asked about, so it is bound on trial once: an
    /// invocation nested in the argument of an invocation would otherwise be bound again for each method of each invocation around it, twice as often at
    /// each level.</summary>
    private readonly Dictionary<CobolParserCore.InlineMethodInvocationContext, BoundExpr> _onTrial = new(ReferenceEqualityComparer.Instance);

    /// <summary>Told of each binding of an invocation against a method, on trial or not: the work a test counts. <see cref="AsyncLocal{T}"/>, so only the observing test's own
    /// compilation reports here.</summary>
    internal static readonly AsyncLocal<Action?> BindObserver = new();

    /// <summary>How many searches are open, one inside an argument of another.</summary>
    private int _searches;

    /// <summary>Bind <paramref name="invocation"/> with <paramref name="bind"/>, or, on trial, answer what it was bound to on trial before.</summary>
    internal BoundExpr OncePerSearch(CobolParserCore.InlineMethodInvocationContext invocation, Func<CobolParserCore.InlineMethodInvocationContext, BoundExpr> bind)
    {
        if (!Asking) return bind(invocation);
        if (!_onTrial.TryGetValue(invocation, out var bound)) _onTrial[invocation] = bound = bind(invocation);
        return bound;
    }

    /// <summary>What an invocation does that does not match the method it is bound to, as its warning says it (COBOL9508, §2023:9.3.6 6)):
    /// <paramref name="elsewhere"/> when the class of the object is not known here, so that a class of any compilation can have a method it matches.</summary>
    internal static string NothingLocated(bool elsewhere) => elsewhere
        ? "so the statement raises EC-OO-METHOD unless the object is of a class whose other method of the name matches"
        : "so no method is located and the statement raises EC-OO-METHOD each time it runs";

    /// <summary>Whether §2023:9.3.6 resolves a method by the match of its signature at the edition in force; COBOL-2002 binds by the name (§2002:9.3.5).</summary>
    [WiseOwl.Cobol.Runtime.EditionDerived]
    internal bool ResolvesByMatch => WiseOwl.Cobol.Runtime.Control.DialectBehaviors.IsActive(
        WiseOwl.Cobol.Runtime.Control.DialectBehavior.MethodResolutionBySignatureMatch, ctx.Edition.DialectLevel);

    /// <summary>Bind the invocation to the method §2023:9.3.6 selects. "It is the class of the actual object referenced at runtime that is used in resolving
    /// a method invocation to a particular method implementation", so the object's class makes the search, in its CLR member of the name, and this
    /// half does two things. It makes the same search of the described class (<see cref="MethodRoster.Resolve"/> over its
    /// <see cref="MethodRoster.Candidates"/>), whose answer the conformance rules, the marshaling and every diagnostic are about;
    /// <paramref name="named"/>, the first method of the name, stands where it has none. And it states how the invocation meets each
    /// method another class can have (<see cref="WithInvocation"/>), unless no other class can be the object's: a class-name, a reference described with
    /// ONLY, a FINAL class, and object-class-name-1 OF SUPER, whose search no runtime class changes (§2023:8.4.3.8.4 GR4).
    /// <para>An object whose class is known here makes the search itself all the same when the class has methods whose results no one CLR member returns
    /// (<see cref="OoConformance.MembersHoldResults"/>).</para>
    /// <para>A class that inherits methods of several signatures under the name can resolve the invocation in another CLR member than the one the described class has, and it can be compiled
    /// after this statement. What the invocation passes depends on the method, so an object of such a class is invoked by the name (<see cref="BoundInvoke.ByName"/>).</para></summary>
    internal BoundStatement OoBindSearchedInvoke(InvocationSite site, OoMethodSymbol named, MethodSearch search, InvokeForm form,
        Place? receiver, ObjectRefDescriptor invokedWith)
    {
        var roster = search.Class is { } searched ? MethodRoster.Of(searched, search.Factory)
            : MethodRoster.Of(search.Interface!, host.OoClasses!.Names.AllPrototypes(search.Interface!));
        var candidates = roster.Candidates(named.RosterKey);
        // The search is made here and nowhere else: SUPER in a FINAL class has no entry a subclass could answer otherwise (OoClassSymbol.SuperEntries).
        bool madeHere = form is InvokeForm.SuperOf || form is InvokeForm.Super && search.Containing!.IsFinal;
        bool classKnown = madeHere || form is InvokeForm.Factory || form is InvokeForm.Instance && invokedWith.Only
            || form is InvokeForm.Self or InvokeForm.Instance && (search.Containing ?? search.Class) is { IsFinal: true };
        // An argument can be an inline invocation, which makes a search of its own while this one binds its arguments: what each search sets it puts back.
        bool enclosing = ResolvedByObject;
        _searches++;
        ResolvedByObject = ResolvesByMatch && !madeHere && (!classKnown || !OoConformance.MembersHoldResults(host.OoClasses, ctx.Edition.Edition, candidates));
        try
        {
            var asked = new Dictionary<OoMethodSymbol, MethodMatch>(ReferenceEqualityComparer.Instance);
            var selected = candidates.Count > 1 ? MethodRoster.Resolve(candidates, m => asked.TryGetValue(m, out var known) ? known : asked[m] = Ask(m)) ?? named : named;
            // The operands conform to the method that literal-1 names (§2023:14.9.23.3 SR5 c)), and no method is activated, so no SUPER call is recorded.
            if (search.NotLocated is null && form is InvokeForm.Super or InvokeForm.SuperOf) search.Containing!.RecordSuperSelection(selected, unqualified: form is InvokeForm.Super);
            if (!Asking && site.MethodName is { } literal) host.OoClasses!.Names.RecordMethod(selected, literal.Start);
            var bound = Bind(selected);
            if (search.NotLocated is not null && bound is BoundInvoke unlocated) return unlocated with { InvocationNoMatch = search.NotLocated };
            if (madeHere || selected.Standard is not StandardMethod.None || bound is not BoundInvoke invoke) return bound;
            // the methods the CLR member of the selected one presents, the first of which gives the member its signature
            var presented = candidates.Where(m => m.Slot == selected.Slot).ToList();
            invoke = invoke with { Presented = presented[0] };
            if (!ResolvedByObject && presented.Count == 1) return invoke;
            invoke = WithInvocation(ResolvedByObject ? ByTheName(invoke, site.Args.Count) : invoke, selected, site.Args.Count);
            if (search.Interface is { } presenting) WarnOfImplementers($"{site.Verb} \"{selected.DisplayName}\"", invoke, presenting);
            return invoke;
        }
        finally
        {
            ResolvedByObject = enclosing;
            if (--_searches == 0) _onTrial.Clear();
        }

        // A method of the standard class BASE has a call of its own (§2023:16.2).
        BoundStatement Bind(OoMethodSymbol m)
        {
            BindObserver.Value?.Invoke();
            return m.Standard is not StandardMethod.None && search.Class is not null
                ? host.MethodActivation.OoBindStandardInvoke(site, m, form, receiver, search.Containing is null ? search.Class : null, invokedWith)
                : host.MethodActivation.OoBindResolvedInvoke(site, m, form, receiver, invokedWith);
        }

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
            bool within = Asking;
            Asking = true;
            BoundStatement probe;
            try { probe = Silently(m); }
            finally { Asking = within; }
            return probe is not BoundInvoke { NoMatch: null } met ? MethodMatch.None
                : (met.Args ?? []).Any(a => a.Truncated) ? MethodMatch.Truncating
                : (met.Args ?? []).All(a => a.MatchesExactly) ? MethodMatch.Exact : MethodMatch.Match;
        }
    }

    /// <summary><paramref name="argument"/>, passed by reference, for a method whose parameter the statement does not see (<see cref="BoundInvokeArg.ByName"/>).</summary>
    internal ArgumentByName? PassedByReference(Place argument) =>
        ActivationDescriptions.OfPlace(argument, host.OoClasses) is { } described ? new(described, described, null, null, CobolPassMode.Reference) : null;

    /// <summary><paramref name="invoke"/>, which writes <paramref name="written"/> arguments, with what an object whose class resolves the name by a search of its own is told
    /// (<see cref="BoundInvoke.ByName"/>). An item with no description was refused where it was bound,
    /// and an invocation of more arguments than the method has parameters, compiled without the check of its conformance, has bound the first of them only.</summary>
    private BoundInvoke ByTheName(BoundInvoke invoke, int written)
    {
        var returning = invoke.Returning is { } receiving ? ActivationDescriptions.OfPlace(receiving, host.OoClasses) : null;
        return invoke.Returning is not null && returning is null || invoke.Args is var args && ((args?.Count ?? 0) < written || args?.Any(a => a is { Omitted: false, ByName: null }) is true) ? invoke
            : invoke with { ByName = new(written, returning) };
    }

    /// <summary>COBOL9508 for an invocation through a reference described with <paramref name="presenting"/> that matches the prototype and no method of a class known here that
    /// implements the interface: the class of the object binds the method (§2023:9.3.6), and a prototype and the method that implements it can be a group and
    /// an elementary item at one parameter (<see cref="ItemDescriptions.KindOf"/>), which an argument passed by reference does not match alike. An invocation that
    /// does not match the prototype has its own warning, and a method whose number of parameters is not the prototype's does not implement it, which is reported at the class. The returning item needs no question: that of the method conforms to the prototype's.</summary>
    private void WarnOfImplementers(string subject, BoundInvoke invoke, OoInterfaceSymbol presenting)
    {
        if (invoke.Invocation is not { NoMatch: null } stated || invoke.Method is not { } prototype) return;
        var missed = new List<string>();
        foreach (var cls in (host.OoClasses is { } table ? table.ClassDefinitions.Concat(table.ImportedClasses) : []))
            foreach (bool factory in (ReadOnlySpan<bool>)[false, true])
                if (ObjectReferenceFacts.ImplementsClosure(cls, factory).Contains(presenting)
                    && MethodRoster.Of(cls, factory).Candidates(prototype.RosterKey) is { Count: > 0 } methods
                    && methods.All(m => m.Binding is not null && m.ParameterKinds.Length == prototype.ParameterKinds.Length && !stated.MatchesParameters(m.ParameterKinds)))
                    missed.Add($"'{cls.DisplayName}'");
        if (missed.Count == 0) return;
        ctx.Edition.Warning(DiagnosticArms.InvokeArgumentNeverMatches.InvocationMatchesPrototypeInterfaceNoMethod, subject,
            presenting.DisplayName, string.Join(", ", missed));
    }

    /// <summary><paramref name="invoke"/>, bound to <paramref name="m"/>, with what it tells the class of the object
    /// (<see cref="WiseOwl.Cobol.Runtime.Control.MethodInvocation"/>): how each argument meets its parameter in <paramref name="m"/> and in a method whose parameter is of the other kind, and the
    /// returning item. An invocation that does not match <paramref name="m"/> is made all the same when a method of another class can match it, and carries why;
    /// one that no method can match, as one whose returning item no SET and no MOVE transfers, stays as it is, and raises EC-OO-METHOD here (<see cref="BoundInvoke.NoMatch"/>).</summary>
    private BoundInvoke WithInvocation(BoundInvoke invoke, OoMethodSymbol m, int written)
    {
        if (!m.TakesInvocation) return invoke;
        var args = invoke.Args ?? [];
        if (invoke.NoMatch is not null
            && (!ResolvedByObject || args.Any(a => a.NoMatch is not null && a.OfOtherKind is MethodMatch.None)
                || invoke.InvocationNoMatch is not null && !(m.ReturningVaries && invoke.Returning is { } wanted && host.ArgumentVerdicts.UntransferableReturning(m.Binding!.Returning!, wanted) is null
                    && ParameterConformance.ArgumentCountConforms(m.Binding!.Formals, written, f => f.Optional)))) return invoke;
        string kinds = m.ParameterKinds;
        string Met(char kind) => string.Concat(args.Select((a, i) => Verdict(kinds[i] is WiseOwl.Cobol.Runtime.Control.MethodInvocation.OnlyKind || kinds[i] == kind
            ? a.NoMatch is not null ? MethodMatch.None : a.MatchesExactly ? MethodMatch.Exact : MethodMatch.Match : a.OfOtherKind)));
        return invoke with
        {
            Invocation = new(Met(WiseOwl.Cobol.Runtime.Control.MethodInvocation.ElementaryKind), Met(WiseOwl.Cobol.Runtime.Control.MethodInvocation.GroupKind),
                m.ReturningVaries && invoke.Returning is { } receiving ? ActivationDescriptions.OfPlace(receiving, host.OoClasses) : null, invoke.NoMatch),
            Args = [.. args.Select(a => a.NoMatch is null ? a : a with { NoMatch = null, Formal = a.ConvertedForOtherKind ?? a.Formal, ConvertedForOtherKind = null })],
            InvocationNoMatch = null,
        };

        static char Verdict(MethodMatch match) => match switch
        {
            MethodMatch.Exact => WiseOwl.Cobol.Runtime.Control.MethodInvocation.Exact,
            MethodMatch.Match => WiseOwl.Cobol.Runtime.Control.MethodInvocation.Match,
            _ => WiseOwl.Cobol.Runtime.Control.MethodInvocation.NoMatch,
        };
    }

    /// <summary><paramref name="invoke"/> of a property method, whose temporary has the description of the method's parameter or returning item (§2023:8.4.3.9.4 GR1, GR2), with what it
    /// tells the class of the object: each argument is of its own parameter's kind, and passed by reference meets no other. A property of an interface is
    /// reached through the interface that presents its method, as the method of an INVOKE is.</summary>
    internal BoundInvoke WithAccessorInvocation(OoPendingPropertyOp op, BoundInvoke invoke)
    {
        invoke = invoke with { ReceiverInterface = op.Interface, ReceiverClass = op.Form is InvokeForm.Instance ? op.Searched : null };
        if (op.OtherSuperclassOf(invoke.Method!) is { } other)
            return invoke with { InvocationNoMatch = WarnMethodOfAnotherSuperclass($"the object property '{op.PropName}' OF '{op.ReceiverName}'", op.Searched!, other) };
        if (!ResolvesByMatch) return invoke;
        // The class of the object decides which method the reference runs (§2023:9.3.6: "a reference to an object property"), except where it is known here, as for an INVOKE.
        if (op.Form is InvokeForm.Self || op.Form is InvokeForm.Instance && op.Receiver?.Item.Pic?.ObjectRef is not { Only: true } || op.Form is InvokeForm.Super && host.OoCurrentClass is { IsFinal: false })
            invoke = ByTheName(invoke with { Args = invoke.Args?.Select(a => a with { ByName = PassedByReference(a.Source!) }).ToList() }, invoke.Args?.Count ?? 0);
        invoke = WithInvocation(invoke with { Args = invoke.Args?.Select(a => a with { MatchesExactly = true }).ToList() }, invoke.Method!, invoke.Args?.Count ?? 0);
        if (op.Interface is { } presenting) WarnOfImplementers($"object property '{op.PropName}' OF '{op.ReceiverName}'", invoke, presenting);
        return invoke;
    }
}
