// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>Where a class, interface or method symbol came from: the one answer to the question every consumer
/// asks, "has it a source definition?" (the same for <see cref="OoMethodSymbol"/>).</summary>
public enum OoSymbolOrigin
{
    /// <summary>A CLASS-ID, INTERFACE-ID or METHOD-ID definition of the compilation group (it has a parse context and is emitted).</summary>
    Source,

    /// <summary>The standard class BASE (ISO §2023:16.1), implemented by the runtime (<see cref="OoStandardClasses"/>).</summary>
    Standard,

    /// <summary>A class another compilation group published in an assembly of the external repository (ISO §2023:8.13), built by
    /// <c>ImportedOoSymbols.Class</c> from its record: reached by identity, never emitted.</summary>
    Imported,

    /// <summary>A METHOD the compiler built from other source of the group, a PROPERTY clause's accessor (ISO §2023:13.18.42): emitted like a
    /// source method, but with no METHOD-ID of its own (<c>SourceMap.Of</c> throws for it). No class is generated.</summary>
    Generated,

    /// <summary>A plain .NET type a CLR type provider answers: named so the origin set is
    /// closed; there is no such provider, so nothing builds one.</summary>
    Clr,
}

/// <summary>One override of a SUPER entry (<see cref="OoClassSymbol.SuperEntryOverrides"/>): the entry of
/// <paramref name="Containing"/> whose first method is <paramref name="Declared"/>, the one that gives the entry its signature, which in an
/// object of the overriding class resolves the invocation among <paramref name="Answers"/>, the methods of that CLR member (§2023:8.4.3.8.4 GR3).</summary>
public sealed record SuperEntryOverride(OoClassSymbol Containing, OoMethodSymbol Declared, IReadOnlyList<OoMethodSymbol> Answers)
{
    /// <summary>The half the entry is of (§2023:11.4).</summary>
    public bool Factory => Declared.IsFactory;
}

/// <summary>One search that a class's own type makes when a method is invoked by a name (<see cref="OoClassSymbol.UniversalSearches"/>): the <paramref name="Methods"/> it asks, in resolution
/// order, in the <paramref name="Factory"/> or the instance half, for the name or, with <paramref name="Containing"/>, for that name after an unqualified SUPER in a method of that
/// superclass (§2023:8.4.3.8.4 GR3). <paramref name="ResultsHeld"/> says whether each CLR member returns the results of all its methods: two inherited methods that differ
/// in the class of the returned object alone have one member.</summary>
public sealed record MethodSearchByName(bool Factory, IReadOnlyList<OoMethodSymbol> Methods, bool ResultsHeld, OoClassSymbol? Containing = null)
{
    /// <summary>What the invocation goes by: the name's dispatch key, or an unqualified SUPER's.</summary>
    public string Key => Containing is { } super ? NamingConvention.SuperSearchKey(super, Methods[0].DispatchKey) : Methods[0].DispatchKey;

    /// <summary>Whether no one CLR member leads to all the methods, so that a typed invocation is made by the name too: they have several members, or one that does not return the results
    /// of them all.</summary>
    public bool IsApart => !ResultsHeld || Methods.Any(m => m.Slot != Methods[0].Slot);
}

/// <summary>The assembly an imported class or interface was taken from: its file, its
/// module version id and the CLR namespace its types live in (<c>Cobol.&lt;assembly&gt;</c>), which is how
/// <c>ImportedOoSymbols.NamespaceCollision</c> finds two assemblies a compilation needs that share a namespace, and its
/// assembly simple name, which is how another assembly's <c>AssemblyRef</c> table names it (<c>ExpansionPlacementPass</c>: an existing expansion
/// serves a compilation only when it is compiled against the assemblies that compilation's classes live in; ISO §2023:9.3.12).</summary>
public sealed record ImportedFrom(string AssemblyFile, Guid Mvid, string ClrNamespace, string AssemblyName);

/// <summary>One class of the pass-1 table: identity, base link, and the method roster (name → symbol,
/// case-insensitive per §2023:8.3.2.2). <see cref="ClrName"/> is the emitted C# type name.</summary>
public sealed class OoClassSymbol
{
    /// <summary>The key an imported class has in the class table and in every object-reference description naming it
    /// (<see cref="Name"/>): <c>class "&lt;identity&gt;"</c>, a spelling for an identity no source element needs to have
    /// a word for. A word is per source element (§2023:8.4.6.4), so two elements may give one
    /// identity two words or two identities one word; the key is group-wide and (a quote and a space are in no COBOL word)
    /// can be neither a group class's word nor another identity's.</summary>
    public static string ImportedKey(string identity) => $"class \"{identity}\"";

    /// <summary>A class of origin <paramref name="origin"/>: <see cref="OoSymbolOrigin.Source"/> (a CLASS-ID of this group, whose definition
    /// the bind session's source map holds), <see cref="OoSymbolOrigin.Standard"/> (BASE) or
    /// <see cref="OoSymbolOrigin.Imported"/>.</summary>
    public OoClassSymbol(string name, ClrTypeName clrName, OoSymbolOrigin origin)
    {
        (Name, ExternalizedName, ClrName, Origin) = (name, name, clrName, origin);
    }

    /// <summary>The class-name in the lexer's edition spelling (<c>CobolNames.EditionSpelling</c>): the comparison key every
    /// lookup resolves by. A diagnostic prints <see cref="DisplayName"/>.</summary>
    public string Name { get; }

    /// <summary>The word the definition declares, in the edition's spelling, which its repository record names it by: <see cref="Name"/>,
    /// except for an expansion the table holds under a key of its externalized name (<c>ExpansionNames.GroupNameOf</c>).</summary>
    public string DeclaredName { get => field ?? Name; init; }

    /// <summary><see cref="DeclaredName"/> as the declaring token wrote it (<c>CobolWordRule.WrittenSpelling</c>) for a definition of this group; null
    /// for an imported class, which no word of this group declares; for the standard one the name ISO §2023:16.1 prints.</summary>
    public string? WrittenName { get; init; }

    /// <summary>The name a diagnostic prints: <see cref="WrittenName"/> when the declaring token wrote the word otherwise than its
    /// comparison spelling <see cref="Name"/> (a 2002 stand-in), else <see cref="Name"/>.</summary>
    public string DisplayName => WrittenName ?? Name;

    /// <summary>The name externalized to the operating environment (ISO §2023:11.3.4 GR1: "literal-1, if
    /// specified, is the name of the class that is externalized to the operating environment"), from the
    /// CLASS-ID <c>AS literal-1</c>; else <see cref="Name"/>. An object-class-name is only ever referenced
    /// by a user-defined word (§2023:8.4.6.4, the containing definition or a REPOSITORY entry), so nothing
    /// in COBOL resolves against this, and a written class's <see cref="ClrName"/> does not derive from it: a description
    /// with no type name of its own is typed by the class's word (<see cref="ObjectRefDescriptor.Class"/>). An expansion's does,
    /// because its externalized name is its identity (§2023:9.3.12), and its descriptions carry it (<see cref="DescribedClrName"/>).</summary>
    public string ExternalizedName { get; init; }

    /// <summary>The repository record an imported class was decoded from (null for a class of this group and for the standard class):
    /// what an expansion that names the class is keyed on (<c>ExpansionKey</c>).</summary>
    internal Binding.Model.RepositoryRecord? Record { get; init; }
    /// <summary>The CLR type name of the class's object half, the module's ABI, the same for every backend:
    /// <see cref="CsNames.WordIdentifier"/> of the class-name, an upper-case fold, so never a C#
    /// keyword.</summary>
    public ClrTypeName ClrName { get; }

    /// <summary>Where this symbol came from (<see cref="OoSymbolOrigin"/>). A <see cref="OoSymbolOrigin.Source"/> class is built by
    /// <c>OoClassTableBuilder.Build</c>, which records its CLASS-ID definition and what made it an expansion in the bind session's
    /// <c>SourceMap</c> (no parse context rides a symbol); the others are built by <see cref="OoStandardClasses"/> and
    /// <c>ImportedOoSymbols</c>.</summary>
    public OoSymbolOrigin Origin { get; }

    /// <summary>The assembly an <see cref="OoSymbolOrigin.Imported"/> class was taken from;
    /// null for every other origin. Its <see cref="ClrName"/> is the type's full name under <c>global::</c>, so the
    /// generated code reaches the type without a source declaration of it, and the backend references the assembly
    /// (<c>BackendOptions.RepositoryReferences</c>).</summary>
    public ImportedFrom? Imported { get; init; }
    /// <summary>The first INHERITS class-name as written: null for a root class.</summary>
    public string? BaseName { get; init; }

    /// <summary>The full `INHERITS FROM` list as written (§2002:11.2.1, §2023:11.3.2: "INHERITS FROM { object-class-name-2 } …"),
    /// in the order written, the order method resolution inspects them in (§2002:9.3.5 GRL2.2).</summary>
    public IReadOnlyList<string> Bases { get; init; } = [];

    /// <summary>The superclasses the INHERITS clause names, resolved, in the order written (§2002:9.3.9: a subclass "inherits from
    /// one or more classes"). A name that resolved to nothing, a FINAL class (§2023:11.3.3 SR5) and a link on a
    /// cycle (SR4) are not here. Written by the table that builds the class (<c>OoClassTableBuilder.Build</c>,
    /// <c>ImportedOoSymbols</c>) and read through <see cref="Lineage"/>.</summary>
    public IReadOnlyList<OoClassSymbol> Superclasses => _superclasses;
    private readonly List<OoClassSymbol> _superclasses = [];

    /// <summary>Add a resolved superclass in INHERITS order (see <see cref="Superclasses"/>).</summary>
    internal void AddSuperclass(OoClassSymbol superclass)
    {
        if (_settled) throw new InvalidOperationException($"class '{Name}' has its superclasses settled");
        _superclasses.Add(superclass);
    }

    /// <summary>The superclass links of this class and of every class above it are final (written by the table that builds them, once it has linked and cut them). From here on the
    /// <see cref="Lineage"/> of a class that has several ways up, and the arrangement of its copies (<see cref="CopiedSuperclasses"/>), are found once and kept.</summary>
    internal void SettleLineage()
    {
        var pending = new Stack<OoClassSymbol>([this]);
        while (pending.TryPop(out var c))
        {
            if (c._settled) continue;
            c._lineage = c.IsLine() ? null : [.. LineageOf([c])];
            c._settled = true;
            foreach (var superclass in c._superclasses) pending.Push(superclass);
        }
    }

    /// <summary>Whether the links of this class and of every class above it are final (<see cref="SettleLineage"/>).</summary>
    internal bool LineageIsSettled => _settled;
    private bool _settled;
    private OoClassSymbol[]? _lineage;   // null for a line of single superclasses, which is read by walking it

    /// <summary>Drop every superclass link: a class on an INHERITS cycle (§2023:11.3.3 SR4), whose links the table cuts so
    /// every walk stays finite.</summary>
    internal void CutSuperclasses()
    {
        if (_settled) throw new InvalidOperationException($"class '{Name}' has its superclasses settled");
        _superclasses.Clear();
        NoteInheritanceRefused();
    }

    /// <summary>A name in the INHERITS clause was refused (it names no class this source element may reference, or it closes a cycle), so what this
    /// class inherits from it is not known (<see cref="LineageUndecided"/>).</summary>
    internal void NoteInheritanceRefused() => _inheritanceRefused = true;
    private bool _inheritanceRefused;

    /// <summary>Does this class or a class it INHERITS from have a refused INHERITS clause? A method, a property or an interface such a class
    /// lacks may be one the refused superclass has, so no rule may say that the class does not have it, and none may say that the class has no
    /// INHERITS clause: the refusal at that clause is the one diagnostic. Every asker of "is it inherited?" that would refuse
    /// a No asks this first.</summary>
    public bool LineageUndecided => Lineage().Any(static c => c._inheritanceRefused);

    /// <summary>The first superclass the INHERITS clause names (null for a root class): the superclass of a class that has one,
    /// and where an unqualified SUPER search starts (§2023:8.4.3.8.4 GR3). Every superclass reaches the class through
    /// <see cref="Lineage"/>; which one the emitted halves derive from is <see cref="EmittedBase"/>.
    /// </summary>
    public OoClassSymbol? Base => _superclasses.Count > 0 ? _superclasses[0] : null;

    /// <summary>The class of this class's lineage whose emitted halves this class's emitted halves derive from (null for a root
    /// class): the first superclass, unless the lineage holds a class this compilation cannot copy (the standard class BASE, an
    /// imported class) off the first superclass's lineage; then the first class of the lineage, a superclass before any other
    /// ancestor, whose lineage holds every such class in the order this class's lineage inspects them
    /// (<c>OoClassTableBuilder.ChooseEmittedBase</c>). Every other class of the lineage is a copy
    /// (<see cref="CopiedSuperclasses"/>).</summary>
    public OoClassSymbol? EmittedBase => _emittedBase ?? Base;
    private OoClassSymbol? _emittedBase;

    /// <summary>Derive the emitted halves from <paramref name="ancestor"/>, a class of <see cref="Lineage"/> other than this one
    /// (see <see cref="EmittedBase"/>).</summary>
    internal void DeriveFrom(OoClassSymbol ancestor)
    {
        _arrangement = null;
        _emittedBase = !ReferenceEquals(ancestor, this) && Lineage().Contains(ancestor, ReferenceEqualityComparer.Instance) ? ancestor
            : throw new InvalidOperationException($"class '{Name}' cannot derive from '{ancestor.Name}', which it does not inherit");
    }

    /// <summary>The classes whose definitions this class carries as a COPY (§2002:9.3.9 NOTE: "the subclasses are treated as if
    /// their source code had a copy of the superclass definitions"): every class of <see cref="Lineage"/>, in
    /// its order, that is neither this class nor a class of the <see cref="EmittedBase"/>'s lineage, which the emitted class
    /// reaches by derivation. A diamond's shared class is on that lineage once, so its data is added once
    /// (§2002:11.2.3 GR4). Empty for a class with at most one superclass. The emitted derivation stacks the class's own type
    /// (position 0), then each copy in this order (position k is the k-th copy), then the emitted base.</summary>
    public IReadOnlyList<OoClassSymbol> CopiedSuperclasses() => _superclasses.Count < 2 ? [] : Arranged().Copies;

    private CopyArrangement Arranged() => _settled ? _arrangement ??= Arrange() : Arrange();
    private CopyArrangement? _arrangement;

    /// <summary>The copies of a class of several superclasses in the order they are stacked, the position of each, and for each position the copies whose interfaces the type there implements.
    /// <see cref="Rendered"/> is written once every method is bound (<see cref="RenderedBySlot"/>).</summary>
    private sealed record CopyArrangement(IReadOnlyList<OoClassSymbol> Copies, IReadOnlyDictionary<OoClassSymbol, int> PositionOf, ILookup<int, OoClassSymbol> ImplementedAt)
    {
        public IReadOnlyDictionary<MethodSlotKey, RenderedMethod>? Rendered { get; set; }
    }

    private CopyArrangement Arrange()
    {
        var derived = new HashSet<OoClassSymbol>(EmittedBase!.Lineage(), ReferenceEqualityComparer.Instance);
        OoClassSymbol[] copies = [.. Lineage().Skip(1).Where(c => !derived.Contains(c))];
        var positions = new Dictionary<OoClassSymbol, int>(ReferenceEqualityComparer.Instance);
        for (int k = 0; k < copies.Length; k++) positions.Add(copies[k], k + 1);
        // The highest copy in the lineage of each: its own position or the highest of its superclasses', which are asked before it.
        var highest = new Dictionary<OoClassSymbol, int>(ReferenceEqualityComparer.Instance);
        var pending = new Stack<(OoClassSymbol Class, bool Asked)>();
        foreach (var copy in copies)
        {
            pending.Push((copy, false));
            while (pending.TryPop(out var c))
            {
                if (highest.ContainsKey(c.Class)) continue;
                if (c.Asked) highest.Add(c.Class, c.Class._superclasses.Select(s => highest[s]).Append(positions.GetValueOrDefault(c.Class, int.MaxValue)).Min());
                else
                {
                    pending.Push((c.Class, true));
                    foreach (var superclass in c.Class._superclasses) pending.Push((superclass, false));
                }
            }
        }
        return new(copies, positions, copies.ToLookup(c => highest[c]));
    }

    /// <summary>The copies whose interfaces the type at <paramref name="position"/> of this class's emitted derivation implements
    /// (0: the class's own type; k: its k-th copy, <see cref="CopiedSuperclasses"/>): the class interface of each copied class and
    /// the interfaces it IMPLEMENTS, which make an object of this class an object of the copied class (§2023:9.3.9). C# admits an
    /// interface on a type only when every member is that type's or a base's, so a copy's interfaces stand on the copy itself unless
    /// a class of its lineage is a copy stacked above it, which happens when this class derives from an ancestor that is not its
    /// first superclass; then on the highest such copy. Copies stack in lineage order, so in every other
    /// derivation each copy's ancestors stand below it and each copy implements its own.</summary>
    public IEnumerable<OoClassSymbol> CopiesImplementedAt(int position) => _superclasses.Count < 2 ? [] : Arranged().ImplementedAt[position];

    /// <summary>Whether the copy at <paramref name="position"/> (1-based, <see cref="CopiedSuperclasses"/>) renders its class's
    /// method <paramref name="m"/>. A copy stands above the emitted base, so a method it renders wins over the base's by C#
    /// dispatch: it renders <paramref name="m"/> unless a class of the emitted base's lineage that <see cref="Lineage"/>
    /// inspects before the copied class defines a method of the same CLR member (<see cref="MethodSlotKey"/>; §2002:9.3.5 GRL2.2 binds that one first). With the first
    /// superclass as the base, a copy renders exactly the methods the first lineage lacks.</summary>
    public bool CopyRenders(int position, OoMethodSymbol m) =>
        Rendered(position, m.Slot) is { } first && ReferenceEquals(first.Host, this) && first.Position == position;

    /// <summary>The method a C# base call made in the definition at <paramref name="position"/> of this class's emitted derivation
    /// (0: the class's own type; k: its k-th copy) runs for the CLR member <paramref name="slot"/>: the nearest copy below
    /// that renders it, else the emitted base's (C# dispatch below the copies follows <see cref="Lineage"/>), or null.</summary>
    public OoMethodSymbol? BaseCallReach(int position, MethodSlotKey slot) => Rendered(position + 1, slot)?.Method;

    /// <summary>The method a C# call on <c>this</c> made in the definition at <paramref name="position"/> of this class's emitted derivation (0: the class's own type; k: its k-th
    /// copy) names for the CLR member <paramref name="slot"/>: the definition's own when it renders one (a copy renders what <see cref="CopyRenders"/> says), else what a
    /// base call made there reaches (<see cref="BaseCallReach"/>), or null. C# dispatch then runs the object's override (§2023:8.4.3.8.4 GR1: SELF is the object).</summary>
    public OoMethodSymbol? SelfCallReach(int position, MethodSlotKey slot) => Rendered(position, slot)?.Method;

    /// <summary>The definition of the CLR member <paramref name="slot"/> that the types of this class's emitted derivation render first, from the type at <paramref name="position"/>
    /// (0: the class's own type; k: its k-th copy) down through the emitted bases, or null: what C# dispatch from there runs. A copy stands above the emitted base, so it renders a
    /// method of its class only where no class of the emitted base's lineage that <see cref="Lineage"/> inspects before the copied class defines one of the same CLR member.</summary>
    public RenderedMethod? Rendered(int position, MethodSlotKey slot)
    {
        for (OoClassSymbol? host = this; host is not null; host = host.EmittedBase, position = 0)
        {
            if (host._superclasses.Count > 1)
            {
                var first = host.RenderedBySlot().GetValueOrDefault(slot);
                while (first is not null && ReferenceEquals(first.Host, host) && first.Position < position) first = first.Below;
                return first;
            }
            if (position == 0 && host.OwnMethod(slot) is { } own) return new(host, 0, own, null);
        }
        return null;
    }

    /// <summary>Each CLR member of this class's emitted derivation with its definitions, the first one rendered leading to those below it: those of the emitted base's derivation, then what
    /// this class's copies and its own type render over them. Kept for the classes of several superclasses alone; between them the derivation is a line, which is walked.</summary>
    private IReadOnlyDictionary<MethodSlotKey, RenderedMethod> RenderedBySlot()
    {
        if (Arranged().Rendered is { } known) return known;
        var hosts = new Stack<OoClassSymbol>();
        OoClassSymbol? host = this;
        for (; host is not null && (host._superclasses.Count < 2 || host.Arranged().Rendered is null); host = host.EmittedBase) hosts.Push(host);
        Dictionary<MethodSlotKey, RenderedMethod> rendered = host is null ? [] : new(host.Arranged().Rendered!);
        while (hosts.TryPop(out var at))
        {
            if (at._superclasses.Count > 1)
            {
                var positions = at.Arranged().PositionOf;
                var defined = new HashSet<MethodSlotKey>();
                var byCopies = new List<(int Position, OoMethodSymbol Method)>();
                foreach (var c in at.Lineage().Skip(1))
                {
                    var methods = c.Methods.Concat(c.FactoryMethods);
                    if (positions.TryGetValue(c, out int copy)) byCopies.AddRange(methods.Where(m => !defined.Contains(m.Slot)).Select(m => (copy, m)));
                    else defined.UnionWith(methods.Select(static m => m.Slot));
                }
                for (int i = byCopies.Count - 1; i >= 0; i--) Render(byCopies[i].Position, byCopies[i].Method);
            }
            foreach (var own in at.Methods.Concat(at.FactoryMethods)) Render(0, own);
            if (at._superclasses.Count > 1)
            {
                at.Arranged().Rendered = rendered;
                if (hosts.Count > 0) rendered = new(rendered);
            }

            void Render(int position, OoMethodSymbol m) => rendered[m.Slot] = new(at, position, m, rendered.GetValueOrDefault(m.Slot));
        }
        return rendered;
    }

    /// <summary>Whether a SUPER call that selected <paramref name="selected"/> (§2023:8.4.3.8.4 GR3/GR4), made in the definition at
    /// <paramref name="position"/> of this class's emitted derivation, is a C# base call: the derivation reaches the selected
    /// method below the caller. Where it does not, the call reaches the selected method's SUPER target (<see cref="SuperTargets"/>)
    /// in the type <see cref="DefinitionSite"/> names.</summary>
    public bool SuperCallReaches(int position, OoMethodSymbol selected) =>
        ReferenceEquals(BaseCallReach(position, selected.Slot), selected);

    /// <summary>The emitted type, in this class's emitted derivation, that holds the definitions of <paramref name="owner"/> (this
    /// class or a class of its lineage): a class and a position of that class's own derivation (see <see cref="BaseCallReach"/>),
    /// so this class's own type, one of its copies, or, down the emitted bases, a type of a superclass's derivation.</summary>
    public (OoClassSymbol Stack, int Position) DefinitionSite(OoClassSymbol owner)
    {
        if (ReferenceEquals(owner, this)) return (this, 0);
        if (_superclasses.Count > 1 && Arranged().PositionOf.TryGetValue(owner, out int position)) return (this, position);
        return EmittedBase is { } b ? b.DefinitionSite(owner)
            : throw new InvalidOperationException($"class '{owner.Name}' is not on the lineage of '{Name}'");
    }

    /// <summary>The SUPER targets of this class's emitted derivation: each method, with the position of the type
    /// that defines it (<see cref="DefinitionSite"/>), that some SUPER call selects and reaches by no base call
    /// (<see cref="SuperCallReaches"/>), chiefly <c>class-name-1 OF SUPER</c> naming a later superclass whose method an earlier
    /// lineage also defines (§2023:8.4.3.8.4 GR4). That type renders the method's body under a non-virtual name
    /// (<see cref="NamingConvention.SuperTargetName"/>), which the call reaches directly. Written once every method body has bound,
    /// by <c>OoClassTable.ResolveSuperCalls</c>.</summary>
    public IReadOnlyList<(int Position, OoMethodSymbol Method)> SuperTargets => _superTargets;
    private readonly List<(int Position, OoMethodSymbol Method)> _superTargets = [];

    /// <summary>Record one SUPER target (see <see cref="SuperTargets"/>).</summary>
    internal void RecordSuperTarget(int position, OoMethodSymbol method)
    {
        if (!_superTargets.Contains((position, method))) _superTargets.Add((position, method));
    }

    /// <summary>The SUPER entries of this class: one per method-name an unqualified SUPER in its method bodies
    /// searches for, in each half (<see cref="UnqualifiedSuperSearches"/>). §2023:8.4.3.8.4 GR3 bases that search on the
    /// methods of the runtime class, ignoring this class and its subclasses (<see cref="SuperSearchMethods"/>), so the call is a
    /// virtual dispatch through the entry (<see cref="NamingConvention.SuperEntryName"/>), declared where this class's
    /// definitions are emitted, whose body reaches the method this class's superclass resolves the name to
    /// (<see cref="SuperEntryDefaults"/>), and which each runtime class whose answer differs overrides
    /// (<see cref="SuperEntryOverrides"/>). A FINAL class has no subclass, so its SUPER reaches its superclass's method
    /// directly and it declares none.</summary>
    public IEnumerable<(ExternalizedMethodName Key, bool Factory)> SuperEntries => IsFinal ? [] : _unqualifiedSuperSearches;

    /// <summary>The methods a SUPER entry of this class (<see cref="SuperEntries"/>) resolves an invocation among as declared: those of
    /// the name this class's superclass has (<see cref="MethodRoster.Candidates"/>, §2023:9.3.6), GR3's search in an object of this
    /// class. An unqualified SUPER is legal only under one superclass (§2023:8.4.3.8.3 SR5).</summary>
    public IReadOnlyList<OoMethodSymbol> SuperEntryDefaults(ExternalizedMethodName key, bool factory) =>
        _superclasses is [var superclass] ? MethodRoster.Of(superclass, factory).Candidates(key) : [];

    /// <summary>The methods the SUPER entry of <paramref name="containing"/> (a class of this class's lineage) resolves an invocation
    /// among in an object of this class before this class's own type overrides it: those of the emitted base, as the runtime class,
    /// when the entry is declared down its derivation, else the entry's declared ones, for the entry is declared in a copy this class
    /// carries (<see cref="CopiedSuperclasses"/>). Every class that overrides the entry overrides it with its own answer, so
    /// what reaches a class from below is always its emitted base's answer.</summary>
    public IReadOnlyList<OoMethodSymbol> SuperEntryBelow(OoClassSymbol containing, ExternalizedMethodName key, bool factory) =>
        EmittedBase is { } b && b.ConformsTo(containing) ? b.SuperSearchMethods(containing, key, factory)
            : containing.SuperEntryDefaults(key, factory);

    /// <summary>The SUPER entry overrides of this class's own emitted types: each SUPER entry of a class of its
    /// lineage (<see cref="SuperEntries"/>) where this class, as the runtime class, answers the search otherwise than what
    /// reaches it from below (<see cref="SuperSearchMethods"/>, <see cref="SuperEntryBelow"/>), with that answer: chiefly a
    /// diamond's second arm, whose SUPER in an object of the subclass selects the first arm's method. Written once every method
    /// body has bound, by <c>OoClassTable.ResolveSuperCalls</c>, which also makes each answer reachable from this class's
    /// own type (a base call or a SUPER target).</summary>
    public IReadOnlyList<SuperEntryOverride> SuperEntryOverrides => _superEntryOverrides;
    private readonly List<SuperEntryOverride> _superEntryOverrides = [];

    /// <summary>Record one SUPER entry override (see <see cref="SuperEntryOverrides"/>).</summary>
    internal void RecordSuperEntryOverride(SuperEntryOverride entry) => _superEntryOverrides.Add(entry);

    /// <summary>True when an object of a class that does not derive from this class's emitted type can still be an object
    /// of this class, because a class of this compilation group or of a module compiled later may carry this class as a copy
    /// (<see cref="CopiedSuperclasses"/>): every class but a FINAL one (§2023:11.3.4 GR3) and the standard class BASE. A reference to such a class is typed by its class interface
    /// (<see cref="NamingConvention.ClassInterfaceName"/>), which this class and every copy of it implement.
    /// A fact of the class's own definition, or of an imported class's record, so that whoever describes a reference to the class reads
    /// it, an imported method's record included, which can be read while the group's classes are still being linked.</summary>
    public bool IsCarried { get; init; }

    /// <summary>Whether this class's class interface of one half declares the method whose CLR member is <paramref name="slot"/>: a method of the class's own, or of a superclass that has no
    /// class interface to declare it (the standard class BASE). Every other inherited method is declared by the class interface of the class that defines it.</summary>
    public bool InterfaceDeclares(MethodSlotKey slot) => OwnMethod(slot) is not null || _superclasses.Exists(c => !c.IsCarried && c.InheritedMethod(slot) is not null);

    /// <summary>The methods this class's class interface of one half declares (<see cref="InterfaceDeclares"/>), each CLR member once, by its own method where it has one.</summary>
    public IEnumerable<OoMethodSymbol> InterfaceMethods(bool factory) =>
        LineageOf(_superclasses.Where(static c => !c.IsCarried)).Prepend(this).SelectMany(c => factory ? c.FactoryMethods : c.Methods).DistinctBy(static m => m.Slot);

    /// <summary>The class whose class interface declares the C# member a call through a reference to this class names for <paramref name="slot"/>: the first of its lineage, this class before
    /// the inherited, whose interface <see cref="InterfaceDeclares"/> it. An object of this class or of a subclass implements the class interface of every class of the lineage.</summary>
    public OoClassSymbol InterfacePresenting(MethodSlotKey slot) => Lineage().First(c => c.InterfaceDeclares(slot));

    /// <summary>Whether a class of this class's lineage, itself included, has several superclasses, so one CLR member may have two roots.</summary>
    public bool InheritsSeveral
    {
        get
        {
            var at = this;
            while (at._superclasses is [var one]) at = one;
            return at._superclasses.Count > 1;
        }
    }

    /// <summary>For an <see cref="OoSymbolOrigin.Imported"/> class that a class of the compilation carries as a copy
    /// (<see cref="CopiedSuperclasses"/>): the class its carried definition binds to here, whose bound unit renders the copy
    /// (§2002:9.3.9 NOTE: "as if their source code had a copy of the superclass
    /// definitions"). Null for every other class. Set once by <c>OoClassTableBuilder.Build</c>, before any data binds.</summary>
    public OoClassSymbol? CopySource { get; internal set; }

    /// <summary>For the class an imported class's carried definition binds to (<see cref="CopySource"/>): that imported class. Such a
    /// class is no class of the compilation group: it is in no name table, is never emitted as a type of its own nor published, and
    /// its bound unit renders only the copies of the imported class. Null for every other class.</summary>
    public OoClassSymbol? CopyOf { get; init; }

    /// <summary>The parameter-names a parameterized class definition bound as itself names in its INHERITS clause, in the order written
    /// (§2023:11.3.4 GR6 admits one wherever an object-class-name is permitted). Each stands for a superclass that is every expansion's
    /// actual and is in no list of <see cref="Superclasses"/>, so a method this definition does not define itself may be inherited from it,
    /// and the SUPER search that would start there (§2023:8.4.3.8.4 GR3) is the expansion's.</summary>
    public IReadOnlyList<string> FormalBases => _formalBases;
    private readonly List<string> _formalBases = [];

    /// <summary>Add a parameter-name the INHERITS clause writes, in the order written (see <see cref="FormalBases"/>).</summary>
    internal void AddFormalBase(string parameterName) => _formalBases.Add(parameterName);

    /// <summary>Whether a superclass is a parameter-name (<see cref="FormalBases"/>): what the class inherits is then known only in an
    /// expansion.</summary>
    public bool InheritsFormal => _formalBases.Count > 0;

    /// <summary>Record that the IMPLEMENTS clause of the FACTORY paragraph (<paramref name="factory"/>) or of the OBJECT paragraph of a
    /// parameterized class definition bound as itself names a parameter-name.</summary>
    internal void NoteFormalImplemented(bool factory)
    {
        if (factory) _factoryImplementsFormal = true; else _objectImplementsFormal = true;
    }
    private bool _objectImplementsFormal, _factoryImplementsFormal;

    /// <summary>Whether what the factory object (<paramref name="factory"/>) or an instance object of this class implements is known only in
    /// an expansion: its IMPLEMENTS clause names a parameter-name, whose actual may be, or inherit from, any interface, or a superclass is
    /// one (<see cref="InheritsFormal"/>), whose actual may implement any.</summary>
    public bool ImplementsFormal(bool factory) => InheritsFormal || (factory ? _factoryImplementsFormal : _objectImplementsFormal);

    /// <summary>CLASS-ID … IS FINAL (§2023:11.3.4 GR3: a FINAL class shall not be a superclass; an INHERITS naming one
    /// is §2023:11.3.3 SR5, COBOL2791). Emits
    /// C# <c>sealed</c>; every fresh method slot in it emits non-virtual (a virtual member inside a sealed class is
    /// Roslyn error CS0549 on emitted code).</summary>
    public bool IsFinal { get; init; }

    /// <summary>The OBJECT paragraph's IMPLEMENTS interfaces (§2023:11.8.2), resolved at pass-1; the conformance
    /// closure (§2023:11.8.4 GR2: direct + interface-INHERITed + class-INHERITed) is
    /// <c>ObjectReferenceFacts.ImplementsClosure</c>, and what the emitted class lists is <see cref="ListedInterfaces"/>.</summary>
    public List<OoInterfaceSymbol> Implements { get; } = [];

    /// <summary>The FACTORY paragraph's IMPLEMENTS interfaces (§2023:11.8.2). The factory singleton class
    /// (which has real virtual members) emits and satisfies them exactly like the instance side.</summary>
    public List<OoInterfaceSymbol> FactoryImplements { get; } = [];

    /// <summary>The interfaces that the emitted instance or factory half of this class lists for its IMPLEMENTS clause: each one named and each that one inherits (§2023:11.8.4 GR2,
    /// §2023:11.4.4 GR2), so that an object is of an inherited interface also where the module of the one that inherits it is absent. One that its superclass answers for is left to it: the interface's members there are the slots that the methods of
    /// this class override. The class states it again where that does not hold: it has several superclasses, whose methods of one name can have several slots, or the superclass is of another module, which
    /// can be compiled again without the interface.</summary>
    internal IReadOnlyList<OoInterfaceSymbol> ListedInterfaces(bool factory)
    {
        ref var known = ref factory ? ref _listedByFactory : ref _listedByObject;
        if (known is not null) return known;
        var below = new HashSet<OoInterfaceSymbol>();
        if (_superclasses.Count < 2 && (factory ? FactoryImplements : Implements).Count > 0)
            for (var c = EmittedBase; c is { Origin: OoSymbolOrigin.Source }; c = c._superclasses.Count < 2 ? c.EmittedBase : null) AddNamed(c, below);
        return known = AddNamed(this, below);

        // An interface met has had all it inherits met.
        List<OoInterfaceSymbol> AddNamed(OoClassSymbol c, HashSet<OoInterfaceSymbol> met)
        {
            var added = new List<OoInterfaceSymbol>();
            foreach (var named in factory ? c.FactoryImplements : c.Implements)
                if (!met.Contains(named))
                    foreach (var i in named.InheritedClosure(includeSelf: true))
                        if (met.Add(i)) added.Add(i);
            return added;
        }
    }
    private IReadOnlyList<OoInterfaceSymbol>? _listedByObject, _listedByFactory;   // found once the hierarchy is resolved


    private readonly Dictionary<ExternalizedMethodName, OoMethodSymbol> _methods = [];

    /// <summary>The instance methods in declaration order (the emitter's roster).</summary>
    public IReadOnlyList<OoMethodSymbol> Methods => _methodList;
    private readonly List<OoMethodSymbol> _methodList = [];

    /// <summary>The emitted C# type of this class's FACTORY OBJECT (a real sibling singleton
    /// class, `__FACTORY_FOO : __FACTORY_BASE | CobolObject`, never statics: §2023:8.6.4 gives every class its own
    /// copy of inherited factory data; SELF in a factory method is polymorphic §2023:14.9.23.3 SR4f + §2023:8.4.3.8
    /// GR2; factory resolution walks INHERITS §2023:9.3.6. A <see cref="NamingConvention.FactoryClassName"/> prefix
    /// family, which no class-name spells).</summary>
    public ClrTypeName FactoryClrName => NamingConvention.FactoryClassName(ClrName);

    /// <summary>The root of every run-unit key this class owns, its factory and object file connectors and its
    /// SORT stores (<c>FileConnectorKeys.QualifyClass</c>), formed by the run-time table's own former
    /// (<see cref="ProgramTable.ClassPath"/>) from the externalized name, never from <see cref="ClrName"/>: the C# name
    /// is a wire contract with <c>PicInfo.Carrier</c> and is the declared name, which two separately compiled modules
    /// may both use for different classes (ISO §2023:8.3.2.2 2)).</summary>
    public string RunUnitKey => ProgramTable.ClassPath(ExternalizedName);

    /// <summary>The run-unit identity of this class's OBJECT or FACTORY half as an EXTERNAL describer
    /// (<see cref="ProgramTable.ClassHalfPath"/>; ISO §2023:14.8.4).</summary>
    public string HalfKey(bool factory) => ProgramTable.ClassHalfPath(ExternalizedName, factory);

    /// <summary>The C# classes this class is emitted as: two disjoint hierarchies, <see cref="ClrName"/> rooted at its emitted base's
    /// instance half and <see cref="FactoryClrName"/> at that base's FACTORY half. They are what a declaration of the class declares, and no
    /// test of an object's class: a subclass with several superclasses derives from one of them alone, so what an object is, is asked over
    /// <see cref="ReferenceClrNames"/>.
    /// A rule that names only one kind takes the single name it means instead, §2023:13.18.60.4 GR22d.1.b:
    /// "If the FACTORY phrase is not specified, the object referenced by this data item shall be an instance
    /// object of the specified class or of a subclass of the specified class" (so an OBJECT REFERENCE without
    /// FACTORY is typed by the instance half alone, <see cref="ObjectRefDescriptor.Class"/>).</summary>
    public IReadOnlyList<ClrTypeName> FactoryOrInstanceClrNames => [ClrName, FactoryClrName];

    /// <summary>The CLR type name an object-reference description of this class carries (<see cref="ObjectRefDescriptor.ClrName"/>): null
    /// for a class of the group whose type name is the one its table name gives, which an expansion's need not be.</summary>
    internal ClrTypeName? DescribedClrName => Origin is OoSymbolOrigin.Imported or OoSymbolOrigin.Standard
        || Origin is OoSymbolOrigin.Source && CopyOf is null && ClrName != new ClrTypeName(CsNames.WordIdentifier(Name)) ? ClrName : null;

    /// <summary>The description of a reference to this class, <c>USAGE OBJECT REFERENCE [FACTORY OF] class-name [ONLY]</c>
    /// (§2023:13.18.60.4 GR22 d)), with the class's identity, its CLR name when it is imported or the runtime's (the
    /// standard class BASE, §2023:16.1) and whether it is carried: every reader of the description
    /// (its emitted type, <see cref="ObjectRefDescriptor.Class"/>; the class table's lookups) sees the class it was resolved
    /// to. A declared item (<c>OoDataBinder</c>), the result of <c>INVOKE class-name "NEW"</c> and the factory object a SET
    /// sends are each described here, so none names BASE as a module type.</summary>
    public ObjectRefDescriptor Described(bool factory, bool only) =>
        ObjectRefDescriptor.ObjectClass(Name, factory, only)
            .Resolved(ExternalizedName, DescribedClrName)
            with { Carried = IsCarried, DisplayName = DisplayName };

    /// <summary>The description <c>USAGE OBJECT REFERENCE [FACTORY OF] ACTIVE-CLASS</c> has where it is written in this class (§2023:13.18.60.4 GR22 e)), which SELF
    /// has too: the class as the table keys it, its externalized name, its C# type when it is imported and whether it is carried. The copy source of an imported class
    /// (<see cref="CopyOf"/>) is that class, and is in no name table, so its text describes the imported one, as every other reference its text makes to its own name does.</summary>
    public ObjectRefDescriptor ActiveClass(bool factory)
    {
        var described = CopyOf ?? this;
        return ObjectRefDescriptor.ActiveClass(described.Name, factory) with
        {
            Identity = described.ExternalizedName, ClrName = described.DescribedClrName, Carried = described.IsCarried, DisplayName = DisplayName,
        };
    }

    /// <summary>Every CLR type an object reference to this class may be typed by (<c>ObjectRefDescriptor.Class</c>): its two halves
    /// (<see cref="FactoryOrInstanceClrNames"/>), and, when the class is <see cref="IsCarried"/>, its class and factory interfaces
    /// (<see cref="NamingConvention.ClassInterfaceName"/>, <see cref="NamingConvention.FactoryInterfaceName"/>), which a reference that admits a
    /// subclass names. The one census of them, for a class of the group and an imported one alike (an imported
    /// carried class's reference is its library's interface, which the emit tree must admit as it admits the class).
    /// <para>So an object is "a factory object or instance object of" this class "or of a subclass of" it (§2023:14.9.49.4 GR14 a)) exactly
    /// when it is of one of these types: a subclass whose type does not derive from this one's implements its interfaces.</para></summary>
    public IReadOnlyList<ClrTypeName> ReferenceClrNames => IsCarried
        ? [ClrName, FactoryClrName, NamingConvention.ClassInterfaceName(ClrName), NamingConvention.FactoryInterfaceName(ClrName)]
        : FactoryOrInstanceClrNames;

    /// <summary>The types of <see cref="ReferenceClrNames"/> an instance object of this class or of a subclass is of, or, for
    /// <paramref name="factory"/>, a factory object of one of them: what a rule that names one kind of object tests (the FACTORY phrase of a
    /// RAISING phrase, §2023:14.2.1).</summary>
    public IReadOnlyList<ClrTypeName> ObjectClrNames(bool factory) => (factory, IsCarried) switch
    {
        (false, false) => [ClrName],
        (true, false) => [FactoryClrName],
        (false, true) => [ClrName, NamingConvention.ClassInterfaceName(ClrName)],
        (true, true) => [FactoryClrName, NamingConvention.FactoryInterfaceName(ClrName)],
    };

    /// <summary>Every CLR type another module may name of this class, as they are named when the class itself is <paramref name="name"/>: those a reference to it
    /// may be typed by (<see cref="ReferenceClrNames"/>) and both halves of the copy types of its derivation (<see cref="CopiedSuperclasses"/>,
    /// §2002:9.3.9 NOTE), which a SUPER call or an override names to reach the method a copy defines. The order is the same for every
    /// <paramref name="name"/>.</summary>
    public IReadOnlyList<ClrTypeName> ClrNamesAs(ClrTypeName name)
    {
        ClrTypeName[] halves = [name, NamingConvention.FactoryClassName(name)];
        ClrTypeName[] interfaces = IsCarried ? [NamingConvention.ClassInterfaceName(name), NamingConvention.FactoryInterfaceName(name)] : [];
        return [.. halves, .. interfaces, .. Enumerable.Range(1, CopiedSuperclasses().Count).Select(k => NamingConvention.CopyClassName(name, k))
            .SelectMany(copy => new[] { copy, NamingConvention.FactoryClassName(copy) })];
    }

    private readonly Dictionary<ExternalizedMethodName, OoMethodSymbol> _factoryMethods = [];

    /// <summary>The FACTORY methods in declaration order (§2023:11.4, a separate interface from the instance
    /// roster; the two may share names: each half describes its own interface, §2002:11.6.2 SR9).</summary>
    public IReadOnlyList<OoMethodSymbol> FactoryMethods => _factoryMethodList;
    private readonly List<OoMethodSymbol> _factoryMethodList = [];

    internal bool TryAddMethod(OoMethodSymbol m)
    {
        if (!_methods.TryAdd(m.RosterKey, m)) return false;   // the roster key
        _methodList.Add(m);
        return true;
    }

    internal bool TryAddFactoryMethod(OoMethodSymbol m)
    {
        if (!_factoryMethods.TryAdd(m.RosterKey, m)) return false;   // the roster key
        _factoryMethodList.Add(m);
        return true;
    }

    /// <summary>The one walk of a class's INHERITS graph: this class, then each superclass the
    /// INHERITS clause names in the order written, each followed by its lineage before the next, "each inherited class
    /// upward in the hierarchy of inheritance is inspected in left to right order as written in the INHERITS clause"
    /// (§2002:9.3.5 GRL2.2), read depth-first, a class reached twice (a diamond) taking its first place only. That is
    /// the order method resolution inspects the classes in (docs/conformance records the reading). Cycle-safe: each class
    /// is yielded once (§2023:11.3.3 SR4 reports a cycle and <c>OoClassTableBuilder.Build</c> cuts it). Every reader of the
    /// lineage (method resolution, §2023:9.3.6; the IMPLEMENTS closure, §2023:11.8.4 GR2; conformance, the RAISING rules)
    /// iterates this, never <see cref="Superclasses"/> in a loop of its own.</summary>
    public IEnumerable<OoClassSymbol> Lineage() => _lineage ?? (_settled || IsLine() ? Line() : LineageOf([this]));

    /// <summary>Whether this class and each above it has at most one superclass, and the last has none: its lineage is then the way up, and needs no record of the classes met. The way up a
    /// cycle has no end, and a mark left behind at each power of two steps is met again.</summary>
    private bool IsLine()
    {
        OoClassSymbol at = this, mark = this;
        for (int steps = 1, next = 2; at._superclasses is [var one]; steps++)
        {
            if (ReferenceEquals(one, mark)) return false;
            at = one;
            if (steps == next) (mark, next) = (at, next * 2);
        }
        return at._superclasses.Count == 0;
    }

    /// <summary>How many classes the readers of this class's <see cref="Lineage"/> have read where it is a line, the figure a test pins: a reader that has many names to look up
    /// reads it once (<see cref="MethodsByName"/>).</summary>
    internal int LineageRead { get; private set; }

    private IEnumerable<OoClassSymbol> Line()
    {
        for (var at = this; ; at = at._superclasses[0])
        {
            LineageRead++;
            yield return at;
            if (at._superclasses.Count == 0) yield break;
        }
    }

    /// <summary>The classes of the lineages of <paramref name="classes"/> (<see cref="Lineage"/>), one lineage after another, each class once.</summary>
    public static IEnumerable<OoClassSymbol> LineageOf(IEnumerable<OoClassSymbol> classes)
    {
        var seen = new HashSet<OoClassSymbol>(ReferenceEqualityComparer.Instance);
        var pending = new Stack<OoClassSymbol>(classes.Reverse());
        while (pending.Count > 0)
        {
            var c = pending.Pop();
            if (!seen.Add(c)) continue;
            yield return c;
            for (int i = c._superclasses.Count - 1; i >= 0; i--) pending.Push(c._superclasses[i]);
        }
    }

    /// <summary>The methods a SUPER in this class's method bodies selected (an INVOKE, an inline invocation or an object
    /// property's accessor; §2023:8.4.3.8.4 GR3/GR4), in bind order: what a class with several superclasses checks its emitted
    /// derivation reaches, or else records as a SUPER target (<c>OoClassTable.ResolveSuperCalls</c>).</summary>
    public IReadOnlyList<OoMethodSymbol> SuperSelections => _superSelections;
    private readonly List<OoMethodSymbol> _superSelections = [];

    /// <summary>Record one SUPER selection (see <see cref="SuperSelections"/>); an <paramref name="unqualified"/> SUPER's is also one
    /// of the <see cref="UnqualifiedSuperSearches"/>.</summary>
    internal void RecordSuperSelection(OoMethodSymbol selected, bool unqualified)
    {
        if (!_superSelections.Contains(selected)) _superSelections.Add(selected);
        if (unqualified) RecordUnqualifiedSuperSearch(selected.RosterKey, selected.IsFactory);
    }

    /// <summary>The method names an unqualified SUPER in this class's method bodies searches for, each with its half (§2023:8.4.3.8.4
    /// GR3): the searches whose answer depends on the runtime class, where <c>object-class-name-1 OF SUPER</c>'s does not (GR4). A
    /// source class records them as its bodies bind; an imported class's come from its repository entry
    /// (<c>CobolUnitAttribute.SuperSearches</c>), so a subclass compiled later asks the same question
    /// (<c>OoClassTable.ResolveSuperCalls</c>).</summary>
    public IReadOnlyList<(ExternalizedMethodName Key, bool Factory)> UnqualifiedSuperSearches => _unqualifiedSuperSearches;
    private readonly List<(ExternalizedMethodName Key, bool Factory)> _unqualifiedSuperSearches = [];

    /// <summary>Record one unqualified SUPER search (see <see cref="UnqualifiedSuperSearches"/>).</summary>
    internal void RecordUnqualifiedSuperSearch(ExternalizedMethodName key, bool factory)
    {
        if (!_unqualifiedSuperSearches.Contains((key, factory))) _unqualifiedSuperSearches.Add((key, factory));
    }

    /// <summary>The methods an unqualified SUPER searches in an object of this class (§2023:8.4.3.8.4 GR3: "the method resolution
    /// is based on the set of methods defined within the runtime class of the object … and ignores all the methods defined in
    /// the class containing the invocation and all the methods defined in any subclass of that class"; §2002:8.4.2.8.3 GR3 with
    /// §2002:9.3.5): this class being the runtime class, the methods of <paramref name="key"/> in the half that an invocation can bind
    /// (<see cref="MethodRoster.Distinct"/>), over the classes of its <see cref="Lineage"/> that are neither <paramref name="containing"/>
    /// nor a subclass of it. In a lineage of single superclasses they are the containing class's superclass's whatever the runtime
    /// class; a lineage that reaches another arm before it can have others.</summary>
    public IReadOnlyList<OoMethodSymbol> SuperSearchMethods(OoClassSymbol containing, ExternalizedMethodName key, bool factory)
    {
        var ignored = new Dictionary<OoClassSymbol, bool>(ReferenceEqualityComparer.Instance) { [containing] = true };
        return MethodRoster.Distinct(Lineage().Where(c => !IsIgnored(c)).Select(c => c.OwnMethod(key, factory)));

        bool IsIgnored(OoClassSymbol c)
        {
            if (!ignored.TryGetValue(c, out bool subclass)) ignored.Add(c, subclass = c._superclasses.Exists(IsIgnored));
            return subclass;
        }
    }

    /// <summary>The names this class's own type resolves, for its universal dispatch and, where there are several methods, for the CLR member that
    /// presents them to a typed invocation: for each, the methods of the name it asks, in the order §2023:9.3.6
    /// inspects them (<see cref="MethodRoster.Candidates"/>). Any other name is answered by the dispatch below it, the inherited class's.
    /// Written once every body has bound, by <c>OoClassTable.ResolveSuperCalls</c>, which makes each method reachable from this class's
    /// own type; <c>UniversalAnswers</c> says which names those are. The searches of the unqualified SUPERs of this class and its superclasses whose answers in an object of this class
    /// no one CLR member leads to are among them, each under a key of its own (<see cref="MethodSearchByName.Key"/>).</summary>
    public IReadOnlyList<MethodSearchByName> UniversalSearches => _universalSearches;
    private readonly List<MethodSearchByName> _universalSearches = [];

    /// <summary>Record one search (see <see cref="UniversalSearches"/>).</summary>
    internal void RecordUniversalSearch(MethodSearchByName search) => _universalSearches.Add(search);

    /// <summary>The keys whose search an object of this class makes itself, for a typed invocation too (<see cref="WiseOwl.Cobol.Runtime.Control.CobolObject.ResolvesApart"/>), each with whether it does:
    /// the CLR member the described class's method has does not lead to all its methods (<see cref="MethodSearchByName.IsApart"/>). A class that declares the method itself where its
    /// superclass inherits several overrides them all, and does not.</summary>
    public IEnumerable<(string Key, bool Apart)> SearchedApart(bool factory) =>
        _universalSearches.Where(s => s.Factory == factory && (s.IsApart
                || s.Containing is null && EmittedBase is { } b && MethodRoster.Of(b, factory).Candidates(s.Methods[0].RosterKey).Count > 1))
            .Select(s => (s.Key, s.IsApart));

    /// <summary>The method-names of one half of this class's lineage whose answer this class can change: every name when it has several
    /// superclasses, else the names it declares itself.</summary>
    public IEnumerable<ExternalizedMethodName> NamesAnsweredHere(bool factory) =>
        (_superclasses.Count > 1 ? Lineage() : [this]).SelectMany(c => factory ? c.FactoryMethods : c.Methods).Select(m => m.RosterKey).Distinct();

    /// <summary>The method this class's own definition declares under <paramref name="name"/> in one half (§2023:11.4), its superclasses
    /// not searched, or null: the one step every roster walk takes per class. Read through <see cref="MethodRoster"/>
    /// (<c>FindOwn</c>, <c>FindInherited</c>), never by a reader of its own.</summary>
    internal OoMethodSymbol? OwnMethod(ExternalizedMethodName name, bool factory) =>
        (factory ? _factoryMethods : _methods).TryGetValue(name, out var m) ? m : null;

    /// <summary>The first method of the lineage, this class's own first, whose CLR member is <paramref name="slot"/>, or null.</summary>
    public OoMethodSymbol? InheritedMethod(MethodSlotKey slot) => Lineage().Select(c => c.OwnMethod(slot)).FirstOrDefault(static m => m is not null);

    /// <summary>The method this class's own definition declares whose CLR member is <paramref name="slot"/>, its superclasses not searched, or null.</summary>
    internal OoMethodSymbol? OwnMethod(MethodSlotKey slot) =>
        OwnMethod(slot.Name, slot.Factory) is { } m && m.Slot == slot ? m : null;

    /// <summary>Resolve a FACTORY method by name over this class's <see cref="Lineage"/> (§2023:9.3.6, factory
    /// resolution walks INHERITS exactly like instance resolution, over the factory interface).</summary>
    public OoMethodSymbol? FindFactoryMethod(ExternalizedMethodName name)
    {
        foreach (var c in Lineage())
            if (c._factoryMethods.TryGetValue(name, out var m))
                return m;
        return null;
    }

    /// <summary>Resolve a method by name over this class's <see cref="Lineage"/> (§2023:9.3.6 method resolution).</summary>
    public OoMethodSymbol? FindMethod(ExternalizedMethodName name)
    {
        foreach (var c in Lineage())
            if (c._methods.TryGetValue(name, out var m))
                return m;
        return null;
    }

    /// <summary>True when the standard class BASE is this class or one of its superclasses: i.e. the class has
    /// BASE's life-cycle methods, New in its factory interface and FactoryObject in its object interface (ISO §2023:16.2;
    /// §2023:9.3.9). The emitter derives the class's two C# halves from the runtime BASE pair exactly when this holds.</summary>
    public bool InheritsStandardBase => Lineage().Any(c => c.Origin is OoSymbolOrigin.Standard);

    /// <summary>True when <paramref name="other"/> is this class or one of its superclasses, the object-view /
    /// RETURNING-receiver conformance direction (§2023:14.8: a subclass object conforms to its superclass). The copy source of an imported
    /// class is that class (<see cref="CopyOf"/>), which is what its own name means in its text.</summary>
    public bool ConformsTo(OoClassSymbol other) => Lineage().Any(c => ReferenceEquals(c.CopyOf ?? c, other.CopyOf ?? other));
}

/// <summary>One definition of a CLR member in a class's emitted derivation (<see cref="OoClassSymbol.Rendered"/>).</summary>
/// <param name="Host">The class of whose derivation the defining type is a part.</param>
/// <param name="Position">The type's position in it (0: the class's own type; k: its k-th copy).</param>
/// <param name="Method">The method the type renders.</param>
/// <param name="Below">The next definition of the member below this one, where the derivation of a class of several superclasses holds it; <see cref="OoClassSymbol.Rendered"/>
/// from the next position of <paramref name="Host"/> answers it for every class.</param>
public sealed record RenderedMethod(OoClassSymbol Host, int Position, OoMethodSymbol Method, RenderedMethod? Below);
