// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;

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

    /// <summary>Set while an invocation that matches no method of the described class is bound and an object of another class has one it matches.</summary>
    private bool _matchedElsewhere;

    /// <summary>What an invocation does that matches no method of the described class, as its warning says it (COBOL9508, §2023:9.3.6 6)).</summary>
    private string NothingLocated => _matchedElsewhere
        ? "so the statement raises EC-OO-METHOD unless the object is of a class whose other method of the name matches"
        : "so no method is located and the statement raises EC-OO-METHOD each time it runs";

    /// <summary>Bind the invocation to the method §2023:9.3.6 selects. <paramref name="named"/> is the first method of the name, the one
    /// COBOL-2002 binds (§2002:9.3.5) and the one every diagnostic of an invocation that matches none is about. Where the searched
    /// class, or a class of the compilation whose object the receiver may reference, has more than one candidate
    /// (<see cref="MethodRoster.Candidates"/>), the search is made on each of them:
    /// the selected method is bound for the described class, and <see cref="BoundInvoke.RuntimeClasses"/> carries each class
    /// an object of which binds another.</summary>
    private BoundStatement OoBindSearchedInvoke(InvocationSite site, OoMethodSymbol named, MethodSearch search, InvokeForm form,
        Place? receiver, ObjectRefDescriptor invokedWith)
    {
        var key = named.RosterKey;
        bool super = form is InvokeForm.Super or InvokeForm.SuperOf;
        IReadOnlyList<OoMethodSymbol> candidates = search.Class is { } searched ? MethodRoster.Of(searched, search.Factory).Candidates(key) : [named];
        var subclasses = super || form is InvokeForm.Factory || invokedWith.Only ? [] : RuntimeClassesOf(search, key);
        if (candidates.Count <= 1 && subclasses.Count == 0)
        {
            if (super) search.Containing!.RecordSuperSelection(named, unqualified: form is InvokeForm.Super);
            return OoBindResolvedInvoke(site, named, form, receiver, invokedWith);
        }

        var asked = new Dictionary<OoMethodSymbol, MethodMatch>(ReferenceEqualityComparer.Instance);
        MethodMatch Ask(OoMethodSymbol m)
        {
            if (asked.TryGetValue(m, out var known)) return known;
            var mark = host.Window.Mark;
            BoundStatement probe;
            using (ctx.Edition.Probing()) probe = OoBindResolvedInvoke(site, m, form, receiver, invokedWith);
            host.Window.Discard(mark);
            return asked[m] = probe is not BoundInvoke { NoMatch: null } met ? MethodMatch.None
                : (met.Args ?? []).All(a => a.MatchesExactly) ? MethodMatch.Exact : MethodMatch.Match;
        }

        var selected = MethodRoster.Resolve(candidates, Ask) ?? named;
        // What C# dispatch of the name runs on an object of the described class: the selected method, or one that stands above it, and then
        // the call names the selected method's own body.
        bool dispatched = search.Class is not { } described
            || (super ? ReferenceEquals(selected, named) : ReferenceEquals(described.SelfCallReach(0, key, search.Factory), selected));
        if (search.Containing is { } containing)
        {
            if (!dispatched) form = InvokeForm.SuperOf;   // the body itself, as object-class-name-1 OF SUPER reaches one
            if (super || !dispatched) containing.RecordSuperSelection(selected, unqualified: form is InvokeForm.Super);
        }
        var answers = subclasses.Select(cls => MethodRoster.Resolve(MethodRoster.Of(cls, search.Factory).Candidates(key), Ask)).ToList();
        _matchedElsewhere = answers.Exists(a => a is not null);
        var bound = OoBindResolvedInvoke(site, selected, form, receiver, invokedWith);
        _matchedElsewhere = false;
        if (bound is not BoundInvoke invoke) return bound;
        if (!dispatched && search.Containing is null) invoke = invoke with { Reach = Reached(search.Class!, selected, search.Factory) };

        // The classes whose object binds another method than the one this call then runs there (a subclass first, as its test is the narrower).
        var differing = new List<OoClassSymbol>();
        var arms = new List<RuntimeClassInvoke>();
        foreach (var (cls, answer) in subclasses.Zip(answers))
        {
            var runs = dispatched ? cls.SelfCallReach(0, key, search.Factory) : selected;
            if (invoke.NoMatch is not null ? answer is not null : !ReferenceEquals(answer, runs)) differing.Add(cls);
            arms.Add(new RuntimeClassInvoke(cls, search.Factory, answer is null
                ? invoke with { InvocationNoMatch = $"no method \"{named.DisplayName}\" an object of class '{cls.DisplayName}' has matches the invocation ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:9.3.6 6)", "§2023:9.3.6 6)")})" }
                : ToMethod(answer) with { Reach = Reached(cls, answer, search.Factory), ReceiverClass = cls }));
        }
        return differing.Count == 0 ? invoke
            : invoke with { RuntimeClasses = [.. arms.Where(a => differing.Exists(a.Class.ConformsTo))] };

        // The same operands crossing to another method of the name: §2023:11.7.3 SR9 gives the two the same parameters, but for an
        // alphanumeric group opposite an elementary item of its length, which cross in one form.
        BoundInvoke ToMethod(OoMethodSymbol m) => invoke with
        {
            Method = m, MethodClrName = m.ClrName, OwnerClrName = m.ProfileOwnerClrName, ReturningSource = m.Binding!.Returning,
            Args = [.. (invoke.Args ?? []).Select((a, i) => a with { Formal = m.Binding!.Formals[i].Item, NoMatch = null })],
            InvocationNoMatch = null, ReturningVia = null,
        };
    }

    /// <summary>How an object of <paramref name="cls"/> is made to run <paramref name="m"/>, whose SUPER target is recorded when C# dispatch of the
    /// name runs another there.</summary>
    private static MethodReach Reached(OoClassSymbol cls, OoMethodSymbol m, bool factory)
    {
        bool target = !ReferenceEquals(cls.SelfCallReach(0, m.RosterKey, factory), m);
        if (target) OoClassTable.RecordTarget(cls, m);
        return new MethodReach(cls, target);
    }

    /// <summary>The classes of the compilation, a subclass before its superclasses, an object of which the receiver may reference beside the
    /// described class's own, and which have more than one method the invocation can bind (§2023:9.3.6: "it is the class of the
    /// actual object referenced at runtime that is used in resolving a method invocation"): the subclasses of the searched class,
    /// or the classes that implement the interface.</summary>
    private List<OoClassSymbol> RuntimeClassesOf(MethodSearch search, ExternalizedMethodName key)
    {
        if (host.OoClasses is not { } table) return [];
        return [.. table.Classes.Concat(table.ImportedClasses)
            .Where(c => search.Class is { } described ? !ReferenceEquals(c, described) && c.ConformsTo(described)
                : search.Interface is { } iface && ObjectReferenceFacts.ImplementsClosure(c, search.Factory).Contains(iface))
            .Where(c => MethodRoster.Of(c, search.Factory).Candidates(key).Count > 1)
            .OrderByDescending(c => c.Lineage().Count())];
    }
}
