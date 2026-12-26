// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Oo;

using Core = CobolParserCore;

/// <summary>
/// The PASS-1 class symbol table of a compilation group (OO deep-dive D1; ISO §2023:11.2/§2023:11.3/§2023:11.7): built from
/// every <c>classDefinition</c> parse context BEFORE any unit binds, so a driver program's INVOKE / typed
/// <c>USAGE OBJECT REFERENCE</c> resolves a class defined LATER in the source file (the cross-unit hard
/// problem — "a genuine two-pass over the compilation group, owned by the BINDER"). Pass-2 (statement binding)
/// consults it to choose each INVOKE's call form and validate the method roster; the emitters only render the
/// bound facts. Class and method names compare case-insensitively (§2023:8.3.2.2).
/// </summary>
public sealed class OoClassTable
{
    /// <summary>A table over the group's per-source-element tier (<paramref name="elements"/>; <see cref="SourceElementScopes"/>), which
    /// the table's name tier resolves in and which learns from the table which method a method definition declares
    /// (<see cref="MethodDefinedBy"/>).</summary>
    /// <param name="expansionNames">the parameterized definitions' names (<see cref="IsParameterized"/>).</param>
    /// <param name="importer">the external repository's importer, null when the compilation names none.</param>
    /// <param name="sources">the bind session's source map, where <see cref="OoClassTableBuilder.Build"/> records each symbol's definition.</param>
    /// <param name="skeletons">the skeletons the group publishes (<see cref="Skeletons"/>).</param>
    internal OoClassTable(SourceElementScopes elements, ExpansionNames expansionNames, IOoImporter? importer, SourceMap sources,
        IReadOnlyList<SkeletonSource> skeletons)
    {
        (_expansionNames, _importer, _sources, Skeletons) = (expansionNames, importer, sources, skeletons);
        Names = new ObjectClassNames(this, elements);
        elements.LocateMethodsBy(MethodDefinedBy);
    }

    /// <summary>Append a class definition <see cref="OoClassTableBuilder.Build"/> admitted to <see cref="Classes"/>.</summary>
    internal void AddClass(OoClassSymbol symbol) => _classes.Add(symbol);

    /// <summary>Append an interface definition <see cref="OoClassTableBuilder.Build"/> admitted to <see cref="Interfaces"/>.</summary>
    internal void AddInterface(OoInterfaceSymbol symbol) => _interfaces.Add(symbol);

    /// <summary>Append a parameterized class definition bound as itself to <see cref="ParameterizedClasses"/>.</summary>
    internal void AddParameterized(OoClassSymbol symbol) => _parameterizedClasses.Add(symbol);

    /// <summary>Append a parameterized interface definition bound as itself to <see cref="ParameterizedInterfaces"/>.</summary>
    internal void AddParameterized(OoInterfaceSymbol symbol) => _parameterizedInterfaces.Add(symbol);

    /// <summary>The group's object-class-names and interface-names: the symbol table's compilation-group tier
    /// (<see cref="ObjectClassNames"/>; docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, the OO names"), where
    /// every class and interface this table builds is declared and every written or carried name of one resolves.</summary>
    internal ObjectClassNames Names { get; }

    /// <summary>All classes in source order (the emitter's deterministic emission order).</summary>
    public IReadOnlyList<OoClassSymbol> Classes => _classes;
    private readonly List<OoClassSymbol> _classes = [];

    /// <summary>All interfaces in source order (§2023:11.6 — emitted as C# interfaces BEFORE the classes, purely
    /// for readability; Roslyn needs no ordering). Interfaces and classes share ONE name namespace
    /// (<see cref="ObjectClassNames"/> is asked for both at Build — a collision is COBOL0820, §2023:8.3.2.2).</summary>
    public IReadOnlyList<OoInterfaceSymbol> Interfaces => _interfaces;
    private readonly List<OoInterfaceSymbol> _interfaces = [];

    /// <summary>The skeletons this group publishes, one per parameterized definition it writes (§2023:9.3.12 / §2023:9.3.13; DESIGN-external-repository
    /// §2023:10.5), expanded or not, in source order.</summary>
    internal IReadOnlyList<SkeletonSource> Skeletons { get; }

    /// <summary>The PARAMETERIZED class and interface definitions (§2023:9.3.12 / §2023:9.3.13), in source order: kept OUT of
    /// <see cref="Classes"/> / <see cref="Interfaces"/> and out of every name lookup — each is a skeleton, its
    /// expansions are the classes (<see cref="OoExpansion"/>) — but each is still a class or interface definition, so
    /// the binder binds it as itself, for its own rules, and emits nothing from it (OO deep-dive D12).</summary>
    public IReadOnlyList<OoClassSymbol> ParameterizedClasses => _parameterizedClasses;
    private readonly List<OoClassSymbol> _parameterizedClasses = [];
    /// <summary>The interface twin of <see cref="ParameterizedClasses"/>.</summary>
    public IReadOnlyList<OoInterfaceSymbol> ParameterizedInterfaces => _parameterizedInterfaces;
    private readonly List<OoInterfaceSymbol> _parameterizedInterfaces = [];

    /// <summary>⛔ EVERY CLASS DEFINITION BOUND AS ITSELF — the emitted classes and the unexpanded parameterized ones — the ONE
    /// enumeration each syntax-rule pass over class definitions reads: the OVERRIDE / FINAL
    /// resolution (<see cref="OverrideResolver.ResolveOverrides"/>) and the post-bind conformance passes (<see cref="OoConformance"/>).
    /// §2023:9.3.12 makes a parameterized definition a skeleton, but each rule of its text still governs it "whether or not
    /// anything expands it" (<c>OoDriver.BindParameterized</c>), so a pass that walks <see cref="Classes"/> alone
    /// leaves the skeleton's rules unasked. An EXPANDED parameterized definition is in neither list: its expansions are
    /// <see cref="Classes"/>.</summary>
    internal IEnumerable<OoClassSymbol> ClassDefinitions => _classes.Concat(_parameterizedClasses);

    /// <summary>⛔ THE CLASSES IMPORTED CLASSES' CARRIED DEFINITIONS BIND TO (<see cref="OoClassSymbol.CopySource"/>; docs/OO_DESIGN.md,
    /// "A copy of an imported class"), in the order <c>OoClassTableBuilder.Build</c> made them. In no name table and not in
    /// <see cref="Classes"/>: each binds as a class (its data, its signatures, its bodies) only so that a class of the group can render
    /// a copy of it, and is neither emitted as a type of its own nor published.</summary>
    internal IReadOnlyList<OoClassSymbol> CopySources => _copySources;
    private readonly List<OoClassSymbol> _copySources = [];

    internal void AddCopySource(OoClassSymbol symbol, Editions.DiagnosticRegion region)
    {
        _copySources.Add(symbol);
        _copyRegions.Add(region);
    }

    /// <summary>The region each copy source's text is bound in (<see cref="CopySources"/>' order): a text read from the repository, whose
    /// diagnostics are reported at the INHERITS clause that asked for the copy, and whose warnings its own module's compilation answers for.</summary>
    internal IReadOnlyList<Editions.DiagnosticRegion> CopyRegions => _copyRegions;
    private readonly List<Editions.DiagnosticRegion> _copyRegions = [];

    /// <summary>The interface twin of <see cref="ClassDefinitions"/>.</summary>
    internal IEnumerable<OoInterfaceSymbol> InterfaceDefinitions => _interfaces.Concat(_parameterizedInterfaces);

    /// <summary>True for a parameterized class definition bound as itself: a skeleton, which nothing emits.</summary>
    internal bool IsSkeleton(OoClassSymbol cls) => _parameterizedClasses.Contains(cls);

    /// <summary>The classes this compilation IMPORTED from the external repository (DESIGN-external-repository §10.1), in
    /// the order they were first asked for. They are in no other list: nothing emits one, binds its data or walks its
    /// source, and a lookup reaches one by identity (<see cref="ObjectClassNames.ImportClass"/>) or by its table key
    /// (<see cref="ImportedKey"/>).</summary>
    public IReadOnlyList<OoClassSymbol> ImportedClasses => _importedList;
    private readonly List<OoClassSymbol> _importedList = [];

    /// <summary>The interfaces this compilation IMPORTED from the external repository (the twin of <see cref="ImportedClasses"/>),
    /// in the order they were first asked for: in no emission list, reached by identity (<see cref="ObjectClassNames.ImportInterface"/>)
    /// or by their table key (<see cref="ImportedInterfaceKey"/>).</summary>
    public IReadOnlyList<OoInterfaceSymbol> ImportedInterfaces => _importedInterfaceList;
    private readonly List<OoInterfaceSymbol> _importedInterfaceList = [];
    private readonly IOoImporter? _importer;

    /// <summary>The external repository's importer (null: the compilation names none), which the name tier asks
    /// (<see cref="ObjectClassNames.ImportClass"/>).</summary>
    internal IOoImporter? Importer => _importer;

    /// <summary>Append a class the name tier imported to <see cref="ImportedClasses"/>.</summary>
    internal void AddImported(OoClassSymbol symbol) => _importedList.Add(symbol);

    /// <summary>Append an interface the name tier imported to <see cref="ImportedInterfaces"/>.</summary>
    internal void AddImported(OoInterfaceSymbol symbol) => _importedInterfaceList.Add(symbol);

    /// <summary>The key an imported class has in this table and in every object-reference description naming it
    /// (<see cref="OoClassSymbol.Name"/>): <c>class "&lt;identity&gt;"</c>, the spelling DESIGN-external-repository §8.7 gives an
    /// identity no source element has a word for. A word is per source element (§2023:8.4.6.4), so two elements may give one
    /// identity two words or two identities one word; the key is group-wide and — a quote and a space are in no COBOL word —
    /// can be neither a group class's word nor another identity's.</summary>
    public static string ImportedKey(string identity) => $"class \"{identity}\"";

    /// <summary>The interface twin of <see cref="ImportedKey"/>: <c>interface "&lt;identity&gt;"</c>.</summary>
    public static string ImportedInterfaceKey(string identity) => $"interface \"{identity}\"";

    /// <summary>This compilation group's symbol for the standard class BASE (ISO §16; <see cref="OoStandardClasses"/>).
    /// Never in <see cref="Classes"/>: it has no source, binds nothing and emits nothing.</summary>
    public OoClassSymbol StandardBase { get; } = OoStandardClasses.BuildBase();

    /// <summary>True when a PARAMETERIZED class or interface definition of the group declares <paramref name="name"/>.
    /// Such a definition is a skeleton (§2023:9.3.12 / §2023:9.3.13) and is deliberately NOT in this table
    /// — <see cref="OoExpansion"/> puts its EXPANSIONS here instead — so a lookup of its name misses; this is what
    /// lets <see cref="OoNameResolution.Resolve"/> say WHY (ISO §2023:12.3.8.4 GR1: "If object-class-name-1 is a class
    /// described with the USING phrase, object-class-name-1 may be specified only in the REPOSITORY
    /// paragraph").</summary>
    internal bool DeclaresParameterized(string name) => _expansionNames.DeclaresParameterized(name);

    /// <summary><see cref="ExpansionNames.Specified"/>, over this group's definitions and its importer.</summary>
    internal ExpansionNames.SpecifiedClass Specified(Core.RepositoryEntryContext specifier, string word, string? literal) =>
        _expansionNames.Specified(specifier, word, literal, _importer);

    private readonly ExpansionNames _expansionNames;

    /// <summary>The method symbol <paramref name="md"/> declares: a class's instance or factory method, or an interface's method
    /// prototype, of this table's definitions or of a parameterized definition bound as itself — the one OO question the group's
    /// source-element tier asks to find a method's §2023:8.3.2.2 census (<see cref="SourceElementScopes.CensusOf(Antlr4.Runtime.RuleContext)"/>).
    /// Memoized by the definition's parse node; a definition with no symbol (one refused as a duplicate) is looked up again and
    /// answers null.</summary>
    private OoMethodSymbol? MethodDefinedBy(Core.MethodDefinitionContext md)
    {
        if (_methodsByDefinition.TryGetValue(md, out var known)) return known;
        var found = ClassDefinitions.SelectMany(c => c.Methods.Concat(c.FactoryMethods))
            .Concat(InterfaceDefinitions.SelectMany(i => i.Prototypes))
            .FirstOrDefault(m => m.Origin is OoSymbolOrigin.Source && ReferenceEquals(_sources.Of(m), md));
        if (found is not null) _methodsByDefinition[md] = found;
        return found;
    }

    private readonly Dictionary<Core.MethodDefinitionContext, OoMethodSymbol> _methodsByDefinition = [];

    /// <summary>The bind session's source map, which <see cref="OoClassTableBuilder.Build"/> records each symbol's definition in;
    /// it is what the table's own later question about a definition (<see cref="MethodDefinedBy"/>) reads.</summary>
    private readonly SourceMap _sources;

    /// <summary>⛔ THE ONE WRITER OF THE §2023:11.6.3 SR5 PRESENTED-PROTOTYPE CHOICE. For each method-name an interface
    /// inherits from several interfaces and does not declare itself, the prototype every other one conforms to (<see cref="OoConformance.InheritedPrototypeMismatches"/>)
    /// is what the interface presents (<see cref="ObjectClassNames.ChooseInheritedPrototype"/>): <see cref="ObjectClassNames.AllPrototypes"/>
    /// answers it from then on, and the IMPLEMENTS check, INVOKE binding, <c>StorageFormPass</c> and the emitter's
    /// <see cref="OoInterfaceSymbol.PresentedInherited"/> read it. A name with no such prototype is recorded in
    /// <see cref="InheritedPrototypeConflicts"/>, which <see cref="OoConformance.ValidateInterfaceInheritance"/> reports. Asked once, by
    /// <c>CompilationGroupBinder.Bind</c>, after the pointer restrictions resolve (every signature comparison reads them) and before
    /// any reader; the reporter refuses to run before it. An imported interface presents what its own module's compilation chose, by the
    /// same question over its records (<see cref="DescribeImports"/>); a conflict was that compilation's to report.</summary>
    internal void ResolveInheritedPrototypes(Editions.EditionInfo edition) =>
        _inheritedPrototypeConflicts = [.. InterfaceDefinitions.SelectMany(isym => ChooseInheritedPrototypes(isym, edition))];

    /// <summary>⛔ WHAT AN IMPORTED CLASS OR INTERFACE IS TOLD BY, BESIDE ITS RECORD: the resolution signature of each of its methods
    /// (<see cref="OverrideResolver.DescribeSignatures(IEnumerable{OoMethodSymbol}, Binding.EditionContext)"/>), without which every method of one name is the first
    /// superclass's, and the prototype an interface presents of several it inherits (<see cref="ResolveInheritedPrototypes"/>). Asked by <c>CompilationGroupBinder.Bind</c>
    /// where it describes the group's own, whatever the group defines, and by the name tier at the end of an import that comes later (a class a
    /// procedure division's records name first), so no reader meets an imported type that is not described.</summary>
    internal void DescribeImports(Binding.EditionContext edition)
    {
        _importsDescribedUnder = edition;
        for (; _classesDescribed < _importedList.Count; _classesDescribed++)
            OverrideResolver.DescribeSignatures(OverrideResolver.MethodsOf(_importedList[_classesDescribed]), edition);
        for (; _interfacesDescribed < _importedInterfaceList.Count; _interfacesDescribed++)
        {
            OverrideResolver.DescribeSignatures(_importedInterfaceList[_interfacesDescribed].Prototypes, edition);
            _ = ChooseInheritedPrototypes(_importedInterfaceList[_interfacesDescribed], edition.Edition);
        }
    }

    /// <summary>Describe what an import that has just completed added, when the group's own types are described already.</summary>
    internal void DescribeLateImports()
    {
        if (_importsDescribedUnder is { } edition) DescribeImports(edition);
    }

    private Binding.EditionContext? _importsDescribedUnder;
    private int _classesDescribed;
    private int _interfacesDescribed;

    /// <summary>Choose the prototype <paramref name="isym"/> presents for each method-name it inherits from several interfaces; the names no
    /// prototype answers for.</summary>
    private List<(OoInterfaceSymbol, IReadOnlyList<(OoInterfaceSymbol Iface, OoMethodSymbol Proto)>)> ChooseInheritedPrototypes(
        OoInterfaceSymbol isym, Editions.EditionInfo edition)
    {
        List<(OoInterfaceSymbol, IReadOnlyList<(OoInterfaceSymbol Iface, OoMethodSymbol Proto)>)> conflicts = [];
        if (isym.Inherits.Count > 0)
        {
            var byName = new Dictionary<ExternalizedMethodName, List<(OoInterfaceSymbol Iface, OoMethodSymbol Proto)>>();
            foreach (var inherited in isym.InheritedClosure(includeSelf: false))
                foreach (var proto in inherited.Prototypes)
                {
                    if (isym.FindOwnPrototype(proto.RosterKey) is not null) continue;   // it presents its own (ObjectClassNames.AllPrototypes)
                    if (!byName.TryGetValue(proto.RosterKey, out var list))
                        byName[proto.RosterKey] = list = [];
                    list.Add((inherited, proto));
                }
            foreach (var (_, protos) in byName)
            {
                if (protos.Count < 2) continue;
                var chosen = protos.FirstOrDefault(c => protos.All(o =>
                    ReferenceEquals(o.Proto, c.Proto) || !OoConformance.InheritedPrototypeMismatches(this, edition, isym, c, o).Any()));
                if (chosen.Proto is not null) Names.ChooseInheritedPrototype(isym, chosen.Proto);
                else conflicts.Add((isym, protos));
            }
        }
        return conflicts;
    }

    private IReadOnlyList<(OoInterfaceSymbol Inheriting, IReadOnlyList<(OoInterfaceSymbol Iface, OoMethodSymbol Proto)> Protos)>? _inheritedPrototypeConflicts;

    /// <summary>The inherited method-names <see cref="ResolveInheritedPrototypes"/> found no conforming prototype for, each with its
    /// inheriting interface and every prototype it inherits under that name; asking before the resolution ran is a compiler defect.</summary>
    internal IReadOnlyList<(OoInterfaceSymbol Inheriting, IReadOnlyList<(OoInterfaceSymbol Iface, OoMethodSymbol Proto)> Protos)> InheritedPrototypeConflicts =>
        _inheritedPrototypeConflicts ?? throw new InvalidOperationException("the §2023:11.6.3 SR5 choice is read before OoClassTable.ResolveInheritedPrototypes ran");

    /// <summary>⛔ THE ONE WRITER OF HOW A SUPER CALL REACHES ITS METHOD: every SUPER reaches the method it selected, and an unqualified
    /// SUPER the runtime class's. Asked once, by <c>CompilationGroupBinder.Bind</c>, after every method body has bound (the
    /// selections are recorded as the bodies bind), of each class of the compilation as the runtime class:
    /// <list type="bullet">
    /// <item>Each SUPER selection made in a definition its emitted types carry (<see cref="OoClassSymbol.SuperSelections"/>: its
    /// own, then each copy's, <see cref="OoClassSymbol.CopiedSuperclasses"/>): a C# base call there runs the nearest definition
    /// below it (<see cref="OoClassSymbol.BaseCallReach"/>); where that is not the method §2023:8.4.3.8.4 GR3 / GR4 selected,
    /// chiefly <c>class-name-1 OF SUPER</c> naming a later superclass whose method an earlier lineage also defines, the call
    /// reaches the method's SUPER TARGET in the type that holds its definition.</item>
    /// <item>Each SUPER entry of a class of its lineage (<see cref="OoClassSymbol.SuperEntries"/>): GR3 bases an unqualified
    /// SUPER's search on the methods of the runtime class, ignoring the containing class and its subclasses
    /// (<see cref="OoClassSymbol.SuperSearchMethods"/>). Where this class's answer differs from what reaches its own type from below
    /// (<see cref="OoClassSymbol.SuperEntryBelow"/>), a diamond's second arm above all, its own type overrides the entry with its
    /// answer (<see cref="OoClassSymbol.RecordSuperEntryOverride"/>), which it reaches the same way.</item>
    /// </list>
    /// A SUPER target in a class of this compilation is recorded on the type that renders it (<see cref="OoClassSymbol.RecordSuperTarget"/>);
    /// a class imported from the external repository renders every method's target, for its module published its record, and so
    /// do the standard class BASE's runtime types (DESIGN-external-repository §6.2, the SUPER contract), so no SUPER is refused.</summary>
    internal void ResolveSuperCalls(EditionInfo edition)
    {
        foreach (var cls in Classes.Where(c => c.Origin is OoSymbolOrigin.Source))
        {
            // Each definition the class's emitted type carries, nearest first: the class itself, then each copy (an imported class's
            // copy is rendered from its copy source, whose bodies made the selections).
            var stack = new List<OoClassSymbol> { cls };
            stack.AddRange(cls.CopiedSuperclasses().Select(c => c.CopySource ?? c));
            for (int i = 0; i < stack.Count; i++)
            {
                foreach (var selected in stack[i].SuperSelections)
                    Reach(cls, i, selected);
                foreach (var (key, factory) in stack[i].SuperEntries)   // an entry resolves among them where its class's definitions are emitted
                    foreach (var m in stack[i].SuperEntryDefaults(key, factory))
                        Reach(cls, i, m);
            }
            // the entries of the class itself select among the methods its superclass has, each in its CLR member, unless a member does not return the results of them all
            foreach (var (key, factory) in cls.SuperEntries)
                if (cls.SuperSearchMethods(cls, key, factory) is var inherited && !OoConformance.MembersHoldResults(this, edition, inherited)) SearchApart(cls, cls, inherited, factory);
            foreach (var containing in cls.Lineage().Skip(1))
                foreach (var (key, factory) in containing.SuperEntries)
                {
                    // an entry per CLR member the containing class's superclass has of the name, each with the methods of its member
                    var searched = cls.SuperSearchMethods(containing, key, factory);
                    if (cls.Superclasses.Count > 1) SearchApart(cls, containing, searched, factory);
                    var below = cls.SuperEntryBelow(containing, key, factory);
                    foreach (var declared in containing.SuperEntryDefaults(key, factory).DistinctBy(m => m.Slot))
                    {
                        var answers = searched.Where(m => m.Slot == declared.Slot).ToList();
                        if (answers.Count == 0 || answers.SequenceEqual(below.Where(m => m.Slot == declared.Slot), ReferenceEqualityComparer.Instance)) continue;
                        cls.RecordSuperEntryOverride(new SuperEntryOverride(containing, declared, answers));
                        foreach (var answer in answers) Reach(cls, 0, answer);
                    }
                }
            foreach (bool factory in new[] { false, true })
                foreach (var key in cls.NamesAnsweredHere(factory))
                {
                    if (UniversalAnswer(cls, key, factory, edition) is not { } methods) continue;
                    cls.RecordUniversalSearch(new MethodSearchByName(factory, methods, OoConformance.MembersHoldResults(this, edition, methods)));
                    foreach (var m in methods)
                        if (methods.Count > 1 || !ReferenceEquals(cls.SelfCallReach(0, m.Slot), m)) Reach(cls, 0, m);
                }
        }

        // The search of an unqualified SUPER in a method of `containing`, on an object of cls, when no one CLR member leads to all its methods.
        void SearchApart(OoClassSymbol cls, OoClassSymbol containing, IReadOnlyList<OoMethodSymbol> searched, bool factory)
        {
            if (new MethodSearchByName(factory, searched, OoConformance.MembersHoldResults(this, edition, searched), containing) is not { IsApart: true } apart) return;
            cls.RecordUniversalSearch(apart);
            foreach (var m in searched) Reach(cls, 0, m);
        }

        // A method reached from the definition at `position` of cls's derivation: by a base call, else by its SUPER target.
        static void Reach(OoClassSymbol cls, int position, OoMethodSymbol method)
        {
            if (!cls.SuperCallReaches(position, method)) RecordTarget(cls, method);
        }
    }

    /// <summary>⛔ WHAT A CLASS'S OWN UNIVERSAL DISPATCH ASKS for a name it can answer (<see cref="OoClassSymbol.NamesAnsweredHere"/>), or null when
    /// the dispatch it inherits answers it. Several methods of the name an invocation can bind are asked here, in resolution order
    /// (<see cref="MethodRoster.Candidates"/>). One method that overrides none is asked here too. One that overrides another is
    /// delivered by C# dispatch from the section below, which calls <c>this.M(…)</c>, unless that section would ask it by another
    /// method's words: its descriptions differ (COBOL-2002 relates an override to its method by name, §2002:11.6.2 SR3, so its
    /// returning item can be of a subclass; the bound method's own descriptions are the ones §2002:14.8.22.3 GR7c compares), or the two do
    /// not check EC-OO-UNIVERSAL alike ("in both the activated method and the activating runtime element", §2023:14.9.23.4 GR7c).</summary>
    private static IReadOnlyList<OoMethodSymbol>? UniversalAnswer(OoClassSymbol cls, ExternalizedMethodName key, bool factory, EditionInfo edition)
    {
        if (!cls.NamesAnsweredHere(factory).Contains(key)) return null;
        var candidates = MethodRoster.Of(cls, factory).Candidates(key);
        if (candidates.Count > 1) return candidates;
        if (candidates is not [{ Standard: StandardMethod.None } only] || cls.SelfCallReach(0, only.Slot) is not { } bound) return null;
        if (ReferenceEquals(bound.Owner, cls) && cls.BaseCallReach(0, bound.Slot) is null) return [bound];
        return Below(cls) is { } section && !AskedAlike(bound, section) ? [bound] : null;

        // The method whose section the dispatch below the class's own type asks: a copy has one for a method that overrides nothing there.
        OoMethodSymbol? Below(OoClassSymbol c)
        {
            var copies = c.CopiedSuperclasses();
            for (int k = 1; k <= copies.Count; k++)
                if (copies[k - 1].OwnMethod(key, factory) is { } m && c.CopyRenders(k, m) && c.BaseCallReach(k, m.Slot) is null) return m;
            return c.EmittedBase is { } b ? UniversalAnswer(b, key, factory, edition)?[0] ?? Below(b) : null;
        }

        bool AskedAlike(OoMethodSymbol a, OoMethodSymbol b) =>
            a.Checking.OoUniversalChecking == b.Checking.OoUniversalChecking
            && a.Binding is { } x && b.Binding is { } y && x.Formals.Count == y.Formals.Count && (x.Returning is null) == (y.Returning is null)
            && x.SignatureItems.Zip(y.SignatureItems).All(p => OoConformance.SignatureDifference(p.First, p.Second, "", "", edition) is null);
    }

    /// <summary>Make the definition of <paramref name="method"/> callable on an object of <paramref name="cls"/> whatever C# dispatch of
    /// its name would run there: the type that holds the definition renders its SUPER target
    /// (<see cref="OoClassSymbol.SuperTargets"/>).</summary>
    private static void RecordTarget(OoClassSymbol cls, OoMethodSymbol method)
    {
        var (host, at) = cls.DefinitionSite(method.Owner);
        if (host.Origin is not OoSymbolOrigin.Source) return;
        host.RecordSuperTarget(at, method);
        // a copy of an imported class is rendered from its copy source, whose methods are the ones the copy renders
        if (method.Owner.CopySource is { } source && MethodRoster.Of(source, method.IsFactory).FindOwn(method.RosterKey) is { } twin)
            host.RecordSuperTarget(at, twin);
    }
}
