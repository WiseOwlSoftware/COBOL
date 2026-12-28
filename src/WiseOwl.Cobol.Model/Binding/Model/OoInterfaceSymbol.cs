// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One INTERFACE-ID of the compilation group (§2023:11.6, pass-1): the PROTOTYPE roster (reusing
/// <see cref="OoMethodSymbol"/>, headers + LINKAGE formals, no bodies), the INHERITS list (several names
/// supported, C# interface lists are native), and the emitted C# interface name.</summary>
public sealed class OoInterfaceSymbol
{
    /// <summary>The interface twin of <see cref="OoClassSymbol.ImportedKey"/>: <c>interface "&lt;identity&gt;"</c>.</summary>
    public static string ImportedKey(string identity) => $"interface \"{identity}\"";

    /// <summary>An interface of origin <paramref name="origin"/>: <see cref="OoSymbolOrigin.Source"/> (an INTERFACE-ID of this group,
    /// whose definition the bind session's source map holds), <see cref="OoSymbolOrigin.Standard"/> (the two interfaces of the
    /// standard class BASE, ISO §2023:16.2; <see cref="OoStandardClasses"/>) or <see cref="OoSymbolOrigin.Imported"/>.</summary>
    public OoInterfaceSymbol(string name, ClrTypeName clrName, OoSymbolOrigin origin)
    {
        (Name, ExternalizedName, ClrName, Origin) = (name, name, clrName, origin);
    }

    /// <summary>The interface-name in the lexer's edition spelling (<c>CobolNames.EditionSpelling</c>): the comparison key
    /// every lookup resolves by. A diagnostic prints <see cref="DisplayName"/>.</summary>
    public string Name { get; }

    /// <summary>The interface twin of <see cref="OoClassSymbol.DeclaredName"/>.</summary>
    public string DeclaredName { get => field ?? Name; init; }

    /// <summary><see cref="DeclaredName"/> as the declaring token wrote it (<c>CobolWordRule.WrittenSpelling</c>) for a definition of this group; null
    /// for an imported interface, which no word of this group declares; for a standard one the name ISO §2023:16.2 prints.</summary>
    public string? WrittenName { get; init; }

    /// <summary>The name a diagnostic prints: <see cref="WrittenName"/> when the declaring token wrote the word otherwise than its
    /// comparison spelling <see cref="Name"/> (a 2002 stand-in), else <see cref="Name"/>.</summary>
    public string DisplayName => WrittenName ?? Name;

    /// <summary>The name externalized to the operating environment (ISO §2023:11.6.4 GR1: "literal-1, if
    /// specified, is the name of the interface that is externalized to the operating environment"), from
    /// the INTERFACE-ID <c>AS literal-1</c>; else <see cref="Name"/>. An interface-name is only ever
    /// referenced by a user-defined word (§2023:8.4.6.4), so nothing in COBOL resolves against this: it is
    /// the operating-environment identity this implementation records for the definition.</summary>
    public string ExternalizedName { get; init; }

    /// <summary>The repository record an imported interface was decoded from (null for an interface of this group).</summary>
    internal Binding.Model.RepositoryRecord? Record { get; init; }
    /// <summary>The CLR type name of the interface: the module's ABI, the same for every backend.</summary>
    public ClrTypeName ClrName { get; }
    /// <summary>Where this symbol came from (<see cref="OoSymbolOrigin"/>): <see cref="OoSymbolOrigin.Source"/> (its INTERFACE-ID
    /// definition and what made it an expansion are in the bind session's <c>SourceMap</c>), <see cref="OoSymbolOrigin.Standard"/>
    /// (ISO §2023:16.2) or <see cref="OoSymbolOrigin.Imported"/>.</summary>
    public OoSymbolOrigin Origin { get; }

    /// <summary>The assembly an <see cref="OoSymbolOrigin.Imported"/> interface was taken from;
    /// null for every other origin. An imported one's <see cref="ClrName"/> names that module.</summary>
    public ImportedFrom? Imported { get; init; }

    /// <summary>The CLR type name an object-reference description of this interface carries (<see cref="ObjectRefDescriptor.ClrName"/>):
    /// null for one of the group whose type name is the one its table name gives, which an expansion's need not be.</summary>
    internal ClrTypeName? DescribedClrName => Origin is OoSymbolOrigin.Source && ClrName == new ClrTypeName(CsNames.WordIdentifier(Name)) ? null : ClrName;

    public List<OoInterfaceSymbol> Inherits { get; } = [];

    /// <summary>A name in the INHERITS clause was refused, so what this interface inherits from it is not known.</summary>
    internal void NoteInheritanceRefused() => _inheritanceRefused = true;
    private bool _inheritanceRefused;

    /// <summary>Does this interface or one it inherits from have a refused INHERITS clause? The twin of
    /// <see cref="OoClassSymbol.LineageUndecided"/>: a prototype the interface lacks may be the refused one's.</summary>
    public bool ClosureUndecided => InheritedClosure(includeSelf: true).Any(static i => i._inheritanceRefused);

    /// <summary>The emitted C# types a COBOL reference to this interface selects when the rule asks whether an
    /// object IMPLEMENTS it, ISO/IEC 1989:2023 §2023:14.9.49.4 GR14b: "the exception object that was raised is
    /// described with an IMPLEMENTS clause that references interface-name-1". The twin of
    /// <see cref="OoClassSymbol.ReferenceClrNames"/>, and the answer is a set for the same reason: one
    /// COBOL name need not be one C# type by construction. Here it is one: a
    /// COBOL INTERFACE-ID emits exactly one C# interface (<c>InterfaceUnitEmitter.EmitInterfaceUnit</c>), which both
    /// emitted halves of an implementing class carry (the instance half from the OBJECT paragraph's IMPLEMENTS,
    /// the factory half from the FACTORY paragraph's, §2023:11.8.2), so a single <c>is</c> test covers both object
    /// kinds where a class-name needs two. If the interface ever emits a second half, this is the one line that
    /// changes and <c>Format4UseObjectSelectorDriftTests</c> is what fails first.
    /// <para>The three legs of §2023:11.8.4 GR2 / §2023:11.4.4 GR2 ("a) defined with an IMPLEMENTS clause specifying
    /// intf-1, b) implements an interface that inherits intf-1, c) the class … inherits a class whose instance
    /// object implements intf-1") ride C#'s <c>is</c> rather than this census: the emitted class lists each
    /// interface of its IMPLEMENTS clause with all that it inherits, and carries its base's implementations.</para></summary>
    public IReadOnlyList<ClrTypeName> ImplementedClrNames => [ClrName];

    private readonly Dictionary<ExternalizedMethodName, OoMethodSymbol> _protos = [];
    public IReadOnlyList<OoMethodSymbol> Prototypes => _protoList;
    private readonly List<OoMethodSymbol> _protoList = [];

    internal bool TryAddPrototype(OoMethodSymbol m)
    {
        if (!_protos.TryAdd(m.RosterKey, m)) return false;   // the roster key
        _protoList.Add(m);
        m.DeclaringInterface = this;
        return true;
    }

    /// <summary>This interface's own prototype of the given roster key (<see cref="OoMethodSymbol.RosterKey"/>),
    /// or null: a method-name is declared once in an interface (COBOL0822), and each interface of the closure is asked (§2023:11.7.3 SR4b, SR9).</summary>
    internal OoMethodSymbol? FindOwnPrototype(ExternalizedMethodName key) => _protos.GetValueOrDefault(key);

    /// <summary>The one walk of an interface's INHERITS graph: every interface this one inherits from,
    /// directly or indirectly (§2023:9.3.10, "the inheriting interface has all the method specifications defined for the
    /// inherited interface definition or definitions"), each once, preceded by this interface itself when
    /// <paramref name="includeSelf"/>. The one order is nearest first: breadth-first over each INHERITS clause in the order it
    /// names its interfaces, so an interface comes before every interface it inherits from unless a nearer path reaches that
    /// one first. This interface is never yielded as its own ancestor, even over a cyclic graph, which the walk terminates
    /// (§2023:11.6.3 SR3 reports the cycle). Every reader of the closure (the method surface, the IMPLEMENTS closure, the
    /// SR3 cycle and §2023:11.7.3 SR4b checks, the RAISING rules) iterates this, never <c>.Inherits</c> in a loop of its own.</summary>
    public IEnumerable<OoInterfaceSymbol> InheritedClosure(bool includeSelf)
    {
        if (includeSelf) yield return this;
        // A line of single inherited interfaces needs no record of those met; one that leads into a cycle, or to several interfaces, does.
        OoInterfaceSymbol at = this, mark = this;
        for (int steps = 1, next = 2; at.Inherits is [var one]; steps++)
        {
            if (ReferenceEquals(one, mark)) break;
            at = one;
            if (steps == next) (mark, next) = (at, next * 2);
        }
        if (at.Inherits.Count == 0)
        {
            for (at = this; at.Inherits is [var one]; at = one)
            {
                ClosureRead++;
                yield return one;
            }
            yield break;
        }
        var visited = new HashSet<OoInterfaceSymbol> { this };
        var queue = new Queue<OoInterfaceSymbol>(Inherits);
        while (queue.Count > 0)
        {
            var i = queue.Dequeue();
            if (!visited.Add(i)) continue;
            yield return i;
            foreach (var b in i.Inherits) queue.Enqueue(b);
        }
    }

    /// <summary>How many interfaces the readers of this interface's <see cref="InheritedClosure"/> have read where it is a line, the figure a test pins.</summary>
    internal int ClosureRead { get; private set; }

    /// <summary>The prototypes this interface presents for a name it inherits from several interfaces (§2023:11.6.3 SR5; chosen
    /// by <c>OoClassTable.ResolveInheritedPrototypes</c> through <c>ObjectClassNames.ChooseInheritedPrototype</c>, which
    /// keys the choice by method-name and sets this): each needs a C# member of its own on the emitted interface, because C#
    /// member lookup over two base interfaces that both declare <c>SPEAK()</c> is ambiguous (CS0121) at every call through a
    /// reference to this interface, where §2023:11.6.3 SR5 says the inheriting interface has one method of that name
    /// (<c>InterfaceUnitEmitter.EmitInterfaceUnit</c>). The interface's full method surface, one prototype per method-name, is
    /// <c>ObjectClassNames.AllPrototypes</c>.</summary>
    internal IReadOnlyCollection<OoMethodSymbol> PresentedInherited { get; private set; } = [];

    /// <summary>The interface whose method <paramref name="m"/> (one of <c>ObjectClassNames.AllPrototypes</c> of this interface) is, reached through a reference to this
    /// interface: the nearest of its INHERITS closure (<see cref="InheritedClosure"/>) that declares <paramref name="m"/> as its own prototype or presents it
    /// (<see cref="PresentedInherited"/>, §2023:11.6.3 SR5: the inheriting interface has one method of that name).</summary>
    public OoInterfaceSymbol Presenting(OoMethodSymbol m)
    {
        if (_presenting is null)
        {
            var presenting = new Dictionary<OoMethodSymbol, OoInterfaceSymbol>(ReferenceEqualityComparer.Instance);
            foreach (var i in InheritedClosure(includeSelf: true))
                foreach (var presented in i.PresentedHere) presenting.TryAdd(presented, i);
            _presenting = presenting;
        }
        return _presenting.GetValueOrDefault(m) ?? throw new InvalidOperationException($"the method '{m.Name}' is no method of the interface '{Name}'");
    }
    private Dictionary<OoMethodSymbol, OoInterfaceSymbol>? _presenting;   // found once every interface presents its methods, by the first invocation through this one

    /// <summary>The methods this interface itself presents: its own prototypes and those it chose among the inherited ones (<see cref="PresentedInherited"/>).
    /// Those of the interfaces of <see cref="InheritedClosure"/> together are every prototype an object that implements this interface answers for.</summary>
    internal IEnumerable<OoMethodSymbol> PresentedHere => _protoList.Concat(PresentedInherited);

    /// <summary>Set <see cref="PresentedInherited"/> (the name tier's chosen set, in the order first chosen).</summary>
    internal void Present(IReadOnlyCollection<OoMethodSymbol> chosen) => PresentedInherited = chosen;
}
