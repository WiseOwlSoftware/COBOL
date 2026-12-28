// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The one place a method name is looked up on a receiver's roster. A receiver of a known
/// description selects one roster (§2023:14.9.23.3 SR4): a class's FACTORY interface or its instance interface, both searched
/// over the inheritance chain (§2023:9.3.6), or an interface's prototype closure (SR4 e)). The roster is keyed by the
/// externalized name (§2023:14.9.23.4 GR2a → §2023:8.3.2.2; §2023:11.7.4 GR1b: "literal-1, if specified, is the name of
/// method that is externalized"), on every arm alike, so
/// <c>INVOKE I "Y"</c> finds a prototype <c>METHOD-ID. X AS "Y"</c> as it does a class's method.
/// <para>Every reader that selects a method by name (an invocation through a typed receiver, SELF or SUPER, a property's
/// accessor, the diagnostic-free probe of the statement funnel and the conformance walks) asks <see cref="Find"/>, never a
/// <c>factory ? FindFactoryMethod : FindMethod</c> of its own.</para></summary>
public readonly record struct MethodRoster(OoClassSymbol? Class, OoInterfaceSymbol? Interface, IReadOnlyList<OoMethodSymbol>? Prototypes, bool Factory)
{
    /// <summary>The factory (<paramref name="factory"/>) or instance interface of <paramref name="cls"/> (§2023:9.3.6).</summary>
    public static MethodRoster Of(OoClassSymbol cls, bool factory) => new(cls, null, null, factory);

    /// <summary>The prototype closure of <paramref name="iface"/> (§2023:9.3.8.2.2), which has no factory half: <paramref name="presented"/>, the surface the symbol
    /// table's name tier presents for it, one prototype per externalized method-name (<c>ObjectClassNames.AllPrototypes</c>), and beside each the others of its name.</summary>
    public static MethodRoster Of(OoInterfaceSymbol iface, IReadOnlyList<OoMethodSymbol> presented) => new(null, iface, presented, false);

    /// <summary>The method this roster holds under the externalized name <paramref name="key"/>, or null.</summary>
    public OoMethodSymbol? Find(ExternalizedMethodName key) =>
        Prototypes is { } prototypes
            ? prototypes.FirstOrDefault(p => p.RosterKey == key)
            : Class is not { } cls ? null
            : Factory ? cls.FindFactoryMethod(key) : cls.FindMethod(key);

    /// <summary>The first method of this roster whose METHOD-ID paragraph writes <paramref name="word"/> as method-name-1, whatever name it is
    /// externalized under (§2023:11.7.4 GR1 b)), or null. No invocation finds a method by it: it is what the refusal of a method-name says.</summary>
    public OoMethodSymbol? DeclaredWithWord(string word)
    {
        bool factory = Factory;
        var key = new ExternalizedMethodName(word);
        var methods = Prototypes ?? Class?.Lineage().SelectMany(c => factory ? c.FactoryMethods : c.Methods) ?? [];
        return methods.FirstOrDefault(m => m.Accessor == '\0' && new ExternalizedMethodName(m.Name) == key);
    }

    /// <summary>The method the roster's class declares itself under <paramref name="key"/>, its superclasses not searched (an interface's
    /// closure has no such split: <see cref="Find"/>), or null, the class's own entry a conformance walk compares with what it inherits.</summary>
    public OoMethodSymbol? FindOwn(ExternalizedMethodName key) =>
        Class is { } cls ? cls.OwnMethod(key, Factory) : Find(key);

    /// <summary>The method the roster's class inherits under <paramref name="key"/>: its superclasses searched in <see cref="OoClassSymbol.Lineage"/>
    /// order without the class's own (§2023:9.3.6), or null, what an OVERRIDE overrides (§2023:11.7.3 SR3) and where an unqualified SUPER
    /// search starts (§2023:8.4.3.8.4 GR3).</summary>
    public OoMethodSymbol? FindInherited(ExternalizedMethodName key)
    {
        if (Class is not { } cls) return null;
        foreach (var c in cls.Lineage().Skip(1))
            if (c.OwnMethod(key, Factory) is { } m) return m;
        return null;
    }

    /// <summary>The first class that the INHERITS clause of <paramref name="containing"/> names whose factory (<paramref name="factory"/>) or instance
    /// interface has a method <paramref name="key"/>, and that method, or null when no inherited class has one: what an INVOKE through SUPER asks of literal-1
    /// (§2023:14.9.23.3 SR4 h), i): a method contained in the interface "of a class inherited by the class containing the INVOKE
    /// statement"). An object-class-name-1 written before OF SUPER limits the search for the method (§2023:8.4.3.8.4 GR4), not this rule.</summary>
    public static (OoMethodSymbol Method, OoClassSymbol Class)? InSuperclassOf(OoClassSymbol containing, bool factory, ExternalizedMethodName key)
    {
        foreach (var superclass in containing.Superclasses)
            if (Of(superclass, factory).Find(key) is { } method) return (method, superclass);
        return null;
    }

    /// <summary>The methods an invocation of <paramref name="key"/> can bind, in the order resolution inspects them (<see cref="Resolve"/>):
    /// each class of the lineage's own method of the name, but none that an earlier one is matched alike with
    /// (<see cref="OoMethodSymbol.IsMatchedAlike"/>), because that one matches whatever the later one matches,
    /// and as exactly. At COBOL-2002 every method of the name is matched alike, so the first is the only one (§2002:9.3.5). A
    /// lineage in which each redefinition is an OVERRIDE has one candidate at every edition (§2023:11.7.3 SR3: the same signature);
    /// more than one comes of several superclasses, or of a subclass's method of another signature, declared without
    /// OVERRIDE (§2023:11.7.3 SR4a). An interface "has all the method specifications defined for the inherited interface definition or
    /// definitions" (§2023:9.3.10), so its candidates are the prototype it presents, which conforms to every other, then the others, the
    /// nearest first (§2023:11.7.3 SR4b, §2023:11.6.3 SR5).</summary>
    public IReadOnlyList<OoMethodSymbol> Candidates(ExternalizedMethodName key)
    {
        bool factory = Factory;
        return Class is { } cls ? Distinct(cls.Lineage().Select(c => c.OwnMethod(key, factory)))
            : Interface is { } iface ? Distinct(iface.InheritedClosure(includeSelf: true).Select(i => i.FindOwnPrototype(key)).Prepend(Find(key))) : [];
    }

    /// <summary>The methods of <paramref name="inspected"/>, the classes' own methods of one name in the order they are inspected, that an
    /// invocation can bind (<see cref="Candidates"/>). A later method that is not matched alike is one of them when it is of another CLR member
    /// (<see cref="OoMethodSymbol.Slot"/>: two superclasses' methods that do not conform to each other), or when their one member can choose
    /// (<see cref="OoMethodSymbol.TakesInvocation"/>). Two methods of one member that cannot choose stand in a class only when the compilation
    /// does not check conformance (§2023:4.2.2's suboption): the standard defines no result for it, and the method the class of the object
    /// declares, or inherits first, is the one that runs.</summary>
    internal static IReadOnlyList<OoMethodSymbol> Distinct(IEnumerable<OoMethodSymbol?> inspected)
    {
        var candidates = new List<OoMethodSymbol>();
        foreach (var m in inspected.OfType<OoMethodSymbol>())
            if (!candidates.Exists(earlier => earlier.IsMatchedAlike(m))
                && (candidates.Find(earlier => earlier.Slot == m.Slot) is null or { Binding: null } or { TakesInvocation: true }))
                candidates.Add(m);
        return candidates;
    }

    /// <summary>Method resolution, the one statement of its steps (§2023:9.3.6, §2014:9.3.6).
    /// <paramref name="candidates"/> are the methods of the name in the order the classes are inspected (<see cref="Candidates"/>: the
    /// class of the object, then each inherited class in the order of the INHERITS phrase, each before its own superclasses),
    /// and <paramref name="ask"/> how the invocation meets one of them.
    /// <list type="number">
    /// <item>Steps 1 and 2: the first class whose method is an exact match. An exact match in any class is bound before an
    /// inexact one in a class inspected earlier.</item>
    /// <item>Steps 3 and 4: otherwise the first class whose method matches.</item>
    /// <item>Step 5: otherwise steps 3 and 4 again, with the methods whose only failing is that a SET or MOVE of a literal argument truncates it
    /// (<see cref="MethodMatch.Truncating"/>).</item>
    /// <item>Step 6: otherwise null, EC-OO-METHOD when the statement runs.</item>
    /// </list>
    /// "A method invocation is considered to match exactly if all parameters match exactly": the returning item has to match, and its
    /// exactness only ranks two methods of one class, which no class has (parametric polymorphism is not provided, COBOL0822). "All
    /// parameters passed by reference are exact matches", so for an invocation that passes every argument by reference the first
    /// method that matches is the answer: that is the search the universal dispatch makes at run time
    /// (<c>UniversalDispatchEmitter.CobolInvokeMembers</c>), in this same order.</summary>
    public static OoMethodSymbol? Resolve(IReadOnlyList<OoMethodSymbol> candidates, Func<OoMethodSymbol, MethodMatch> ask) =>
        candidates.FirstOrDefault(m => ask(m) is MethodMatch.Exact) ?? candidates.FirstOrDefault(m => ask(m) is MethodMatch.Match)
        ?? candidates.FirstOrDefault(m => ask(m) is MethodMatch.Truncating);
}

/// <summary>The methods of the factory (<paramref name="factory"/>) or instance interface of <paramref name="cls"/> by name, for a reader that asks for many of them: it answers as
/// <see cref="MethodRoster"/> does, and walks the <see cref="OoClassSymbol.Lineage"/> once and not for each name.</summary>
internal sealed class MethodsByName(OoClassSymbol cls, bool factory)
{
    private readonly ILookup<ExternalizedMethodName, OoMethodSymbol> _methods =
        cls.Lineage().SelectMany(c => factory ? c.FactoryMethods : c.Methods).ToLookup(static m => m.RosterKey);

    /// <summary>The methods that the classes of the lineage declare under <paramref name="key"/>, in the order they are inspected.</summary>
    public IEnumerable<OoMethodSymbol> Declared(ExternalizedMethodName key) => _methods[key];

    /// <summary><see cref="MethodRoster.Candidates"/> of the class.</summary>
    public IReadOnlyList<OoMethodSymbol> Candidates(ExternalizedMethodName key) => MethodRoster.Distinct(_methods[key]);
}

/// <summary>One CLR member of a class: the method-name, the half (§2023:11.4) and the digest of what the parameters and the returning item are
/// (<c>MethodSignatureKey</c>), which the member's C# name states. Methods that conform to each other have one, and a class has as many
/// members of a name as it inherits methods that do not (§2023:11.3.3 has no rule against them; §2002:11.2.2 SR7 has).</summary>
public readonly record struct MethodSlotKey(ExternalizedMethodName Name, bool Factory, string Digest);

/// <summary>How an invocation meets the method resolution signature of a method (§2023:9.3.6), from the worst to the best: an invocation meets
/// it as its worst argument does.</summary>
public enum MethodMatch
{
    /// <summary>A rule of the match fails: the method is not bound.</summary>
    None,

    /// <summary>The invocation matches only when the requirement of match rules 4 and 5 that a literal is not truncated is ignored, which step 5 does.</summary>
    Truncating,

    /// <summary>The invocation matches, and an argument passed by content or by value is described otherwise than its formal parameter.</summary>
    Match,

    /// <summary>The invocation matches and every parameter matches exactly.</summary>
    Exact,
}
