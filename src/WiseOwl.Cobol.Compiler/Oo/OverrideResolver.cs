// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>
/// The override resolution of a compilation group's BUILT class table (DESIGN-architecture-review
/// §8.3 (13)): the OVERRIDE / FINAL marking of each class half over the superclass's matching roster (§2023:11.7.3), the
/// §2023:13.18.42.3 SR4 property-name screen, and the naming of each C# method slot. One job, run once by
/// <c>CompilationGroupBinder.Bind</c> after every class's data has bound and before any body binds; it holds no state, and
/// <see cref="OoClassTable"/> keeps the lists it reads.
/// </summary>
internal static class OverrideResolver
{
    /// <summary>
    /// OVERRIDE marking and the method-attribute rules, over rosters that are COMPLETE — run by <c>CompilationGroupBinder</c>
    /// once every class's data has bound (and so once every PROPERTY clause has defined its accessors), before any
    /// signature is compared. A PROPERTY clause "causes a method to be defined for the containing object" (ISO
    /// §2023:13.18.42.4 GR1/GR2), and §2023:8.4.3.9.1 calls it "a method implicitly generated for a data item described with the
    /// PROPERTY clause" — so its accessors are superclass methods like any other: an explicit `GET PROPERTY N OVERRIDE`
    /// overrides one, and a FINAL one (§2023:13.18.42.4 GR3) refuses it. Which entries carry the clause is a fact of the
    /// BOUND data, not of the entry's own text (a SAME AS entry is "as though the data description identified by
    /// data-name-1 had been coded in place", §2023:13.18.49.4 GR1), so the roster is complete only after data binding.
    /// It runs here and not inside <see cref="OoClassTableBuilder.Build"/>, where no clause accessor exists yet: there the OVERRIDE of
    /// one would be refused (0838), a FINAL one could be redefined, and §2023:13.18.42.3 SR4 would depend on SOURCE ORDER.
    /// <para>The rules, both rosters (instance + factory) alike — per-interface, never cross-roster (D11): an EXPLICIT
    /// OVERRIDE marks the override (0839 when the overridden method is FINAL — §2023:11.7.3 SR3 "The method in the
    /// superclass shall not be defined with the FINAL clause"); a name match WITHOUT the attribute is the §2023:11.7.3
    /// SR4 a) 0837 via EditionContext.Removed (error strict; warning + the pre-wave inference under --permissive — the
    /// documented migration leniency), and the override is STILL marked so 0829 signature messages stay coherent;
    /// OVERRIDE with NO matching base method is the SR3 0838. The override and the method it overrides are one slot, which
    /// <see cref="NameMethodSlots"/> names once every override is marked (C# requires the exact member name). A PROPERTY clause's own accessors carry
    /// no OVERRIDE (its implicit METHOD-ID has none), so a clause accessor that meets a superclass method of its name
    /// is §2023:13.18.42.3 SR4 — asked here too, by property-name, since SR4 bars the name whichever accessors either side
    /// defines.</para>
    /// </summary>
    public static void ResolveOverrides(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        foreach (var sym in table.ClassDefinitions.Concat(table.CopySources))
        {
            // A superclass written as a parameter-name is the actual's, known only in an expansion (§2023:9.3.8.2.4):
            // the comparison with its methods is each expansion's, so the skeleton is not asked it.
            if (sym.FormalBaseName is not null) continue;
            MarkRoster(sym, factory: false, sources, edition);
            MarkRoster(sym, factory: true, sources, edition);
            ScreenInheritedPropertyNames(sym, factory: false, edition);
            ScreenInheritedPropertyNames(sym, factory: true, edition);
        }
    }

    /// <summary>ISO §2023:13.18.42.3 SR4: "The data-name for the subject of the entry shall not be the same as a
    /// property-name defined in a superclass" — and its NOTE names both ways a superclass defines one (GET/SET PROPERTY
    /// methods, or a PROPERTY clause), which is exactly what a roster's accessors record. Asked of each PROPERTY-clause
    /// subject once, over the base chain's matching roster (instance or factory).</summary>
    private static void ScreenInheritedPropertyNames(OoClassSymbol sym, bool factory, EditionContext edition)
    {
        var subjects = new HashSet<DataItem>();
        foreach (var accessor in factory ? sym.FactoryMethods : sym.Methods)
        {
            if (accessor.PropertySubject is not { } subject || !subjects.Add(subject)) continue;
            foreach (var b in sym.Lineage().Skip(1))
                if ((factory ? b.FactoryMethods : b.Methods).Any(bm => CobolNames.Same(bm.PropertyName, accessor.PropertyName)))
                {
                    using var _ = edition.At(subject);
                    edition.Error(DiagnosticCatalog.PropertyClauseRule,
                        $"class '{sym.DisplayName}'{(factory ? " (FACTORY)" : "")}: property subject '{accessor.PropertyName}': "
                        + $"superclass '{b.DisplayName}' already defines a property of that name; the data-name for the subject "
                        + "of the entry shall not be the same as a property-name defined in a superclass "
                        + $"({edition.Edition.CiteRuleFrom2002("§2002:13.16.40.2 SR4", "§2023:13.18.42.3 SR4", y2014: "§2014:13.18.42.2 SR4")})");
                    break;
                }
        }
    }

    /// <summary>Mark each method of one half of <paramref name="sym"/> (its <paramref name="factory"/> or instance interface,
    /// §2023:11.4) that overrides a method of the same half of a superclass, found over the superclasses' matching halves in
    /// <see cref="OoClassSymbol.Lineage"/> order (<see cref="MethodRoster.FindInherited"/>, §2023:9.3.6).</summary>
    private static void MarkRoster(OoClassSymbol sym, bool factory, SourceMap sources, EditionContext edition)
    {
        string kind = factory ? "factory " : "";
        foreach (var m in factory ? sym.FactoryMethods : sym.Methods)
        {
            // A PROPERTY clause's accessor (no METHOD-ID of its own) is never an override: §2023:13.18.42.3 SR4 above
            // refuses the only way one can meet a superclass method of its name.
            if (m.PropertySubject is not null) continue;
            using var atMethod = edition.At(sources.Of(m));
            var baseM = MethodRoster.Of(sym, factory).FindInherited(m.RosterKey);   // the roster key, over the superclasses in Lineage order
            if (baseM is null)
            {
                if (m.HasOverride && !sym.LineageUndecided)   // the method may be the refused superclass's
                    edition.Error(DiagnosticCatalog.OverrideWithoutInheritedMethod,
                        $"class '{sym.DisplayName}': {kind}method '{m.SourceName}' specifies OVERRIDE but no "
                        + "superclass defines a method with that name"
                        + (sym.Base is null ? " (the class has no INHERITS clause)" : "")
                        + $" ({edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR3", "§2023:11.7.3 SR3", y2014: "§2014:11.7.2 SR3")})");
                continue;
            }
            // Where the signature decides, whether this is a redefinition, and of a FINAL method, is asked once every formal is described (CheckSignatures).
            if (!ResolvesBySignature(edition))
            {
                if (!m.HasOverride) ReportRedefinition(sym, m, baseM, edition);
                if (baseM.IsFinal) ReportFinalOverridden(sym, m, baseM, edition);
            }
            m.OverrideOf = baseM;
        }
    }

    /// <summary>COBOL0839: <paramref name="m"/> of <paramref name="sym"/> overrides <paramref name="inherited"/>, which is FINAL (§2023:11.7.3 SR3, §2023:11.7.4 GR3).</summary>
    private static void ReportFinalOverridden(OoClassSymbol sym, OoMethodSymbol m, OoMethodSymbol inherited, EditionContext edition) =>
        edition.Error(DiagnosticCatalog.FinalMethodOverridden,
            $"class '{sym.DisplayName}': {(m.IsFactory ? "factory " : "")}method '{m.SourceName}' overrides '{inherited.Owner.DisplayName}'."
            + $"'{inherited.SourceName}', which is declared FINAL — a FINAL method shall not be "
            + "overridden ("
            + edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR3 / §2002:11.6.3 GR3", "§2023:11.7.3 SR3 / §2023:11.7.4 GR3",
                y2014: "§2014:11.7.2 SR3 / §2014:11.7.3 GR3")
            + ")");

    /// <summary>COBOL0837: <paramref name="m"/> redefines the inherited method <paramref name="inherited"/> without OVERRIDE.</summary>
    private static void ReportRedefinition(OoClassSymbol sym, OoMethodSymbol m, OoMethodSymbol inherited, EditionContext edition) =>
        edition.Removed(DiagnosticCatalog.RedefinitionWithoutOverride.Code,
            $"class '{sym.DisplayName}': {(m.IsFactory ? "factory " : "")}method '{m.SourceName}' redefines a method inherited from "
            + $"'{inherited.Owner.DisplayName}' without the OVERRIDE attribute ("
            + edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR4a", "§2023:11.7.3 SR4a", y2014: "§2014:11.7.2 SR4a")
            + " — an inherited method may be redefined only with OVERRIDE; add OVERRIDE to the METHOD-ID paragraph)");

    /// <summary>Whether the edition resolves a method by its signature (§2014:9.3.6, §2023:9.3.6) and so relates an OVERRIDE to a method of
    /// the same signature (§2014:11.7.2 SR3, §2023:11.7.3 SR3), or by the method-name alone (§2002:9.3.5, §2002:11.6.2 SR3).</summary>
    [EditionDerived]
    internal static bool ResolvesBySignature(EditionContext edition) =>
        DialectBehaviors.IsActive(DialectBehavior.MethodResolutionBySignatureMatch, edition.DialectLevel);

    /// <summary>Write the resolution signature of every method of the table's classes and every prototype of its interfaces (<see cref="OoMethodSymbol.ResolutionSignature"/>): run by
    /// <c>CompilationGroupBinder</c> once every restricted pointer names its prototype (a USAGE clause's TO phrase is part of the signature) and
    /// before any signature is compared or any body binds. COBOL-2002 has none (§2002:9.3.5 asks the name alone).</summary>
    public static void DescribeSignatures(OoClassTable table, EditionContext edition) =>
        DescribeSignatures(table.ClassDefinitions.Concat(table.CopySources).Append(table.StandardBase).SelectMany(MethodsOf)
            .Concat(table.InterfaceDefinitions.SelectMany(static i => i.Prototypes)), edition);

    /// <summary>The methods both halves of <paramref name="cls"/> declare.</summary>
    internal static IEnumerable<OoMethodSymbol> MethodsOf(OoClassSymbol cls) => cls.Methods.Concat(cls.FactoryMethods);

    /// <summary><see cref="DescribeSignatures(OoClassTable, EditionContext)"/> over <paramref name="methods"/>: those of an imported class or interface are written by
    /// <see cref="OoClassTable.DescribeImports"/>.</summary>
    internal static void DescribeSignatures(IEnumerable<OoMethodSymbol> methods, EditionContext edition)
    {
        if (!ResolvesBySignature(edition)) return;
        foreach (var m in methods)
            if (m.Binding is { } binding)
                m.ResolutionSignature = string.Join(";", binding.Formals.Select(f => ActivationDescriptions.SignatureOf(f.Item, edition.Edition)))
                    + (binding.Returning is { } returning ? " returning " + ActivationDescriptions.SignatureOf(returning, edition.Edition) : "");
    }

    /// <summary>⛔ OVERRIDE BY SIGNATURE, WHERE THE EDITION HAS ONE. §2023:11.7.3 SR3 (§2014:11.7.2 SR3): "If the OVERRIDE phrase is specified,
    /// there shall be a method with the same method resolution signature as the method declared by this method definition defined in a
    /// superclass"; SR4 a): without it, "no inherited method shall have the same method resolution signature". So a method whose
    /// parameters or returning item are described by other clauses than those of every inherited method of its name (a returning item
    /// of a subclass, a group opposite a <c>PIC X(n)</c>) is a method of its own: it is declared without OVERRIDE, and SR9 alone relates
    /// it to the inherited one. FINAL "indicates that this method shall not be overridden in any subclasses" (§2023:11.7.4 GR3), and such a method overrides
    /// none, so an inherited FINAL method refuses only one of its own signature. A pair SR9 refuses draws that one diagnostic (<see cref="OoConformance.ValidateOverrideSignatures"/>,
    /// which runs before this). COBOL-2002 relates the two by name (§2002:11.6.2 SR3, SR4 a)), which <see cref="ResolveOverrides"/> asks.</summary>
    public static void CheckSignatures(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        if (!ResolvesBySignature(edition)) return;
        foreach (var sym in table.ClassDefinitions.Concat(table.CopySources))
        {
            if (sym.FormalBaseName is not null) continue;   // the superclass is each expansion's (ResolveOverrides)
            foreach (var m in sym.Methods.Concat(sym.FactoryMethods))
            {
                if (m.OverrideOf is not { } inherited) continue;
                // A signature with a refused description in it (§2023:9.3.5.3 6) compares the clauses) is neither the same as another nor
                // different from it: whether this method overrides is not decided, and the refusal at the entry is the one diagnostic.
                if (HasRefusedSignature(m) || HasRefusedSignature(inherited)) continue;
                using var atMethod = edition.At(sources.Of(m));
                var same = sym.Lineage().Skip(1).Select(c => c.OwnMethod(m.RosterKey, m.IsFactory))
                    .FirstOrDefault(b => b is not null && b.ResolutionSignature == m.ResolutionSignature);
                if (!m.HasOverride && same is not null) ReportRedefinition(sym, m, same, edition);
                if (same is { IsFinal: true }) ReportFinalOverridden(sym, m, same, edition);
                if (!m.HasOverride || same is not null) continue;
                if (OoConformance.MethodConformanceMismatches(table, edition.Edition, m, inherited, "", sym.Name, inherited.Owner.Name).Any()) continue;
                edition.Error(DiagnosticCatalog.OverrideWithoutInheritedMethod,
                    $"class '{sym.DisplayName}': {(m.IsFactory ? "factory " : "")}method '{m.SourceName}' specifies OVERRIDE but no superclass "
                    + $"defines a method with the same method resolution signature: a parameter or the returning item of '{inherited.Owner.DisplayName}'."
                    + $"'{inherited.SourceName}' is described by other clauses ("
                    + edition.Edition.CiteRuleFrom2014("§2014:11.7.2 SR3; §2014:9.3.5.2 6)", "§2023:11.7.3 SR3; §2023:9.3.5.3 6)")
                    + "). A method of another signature is declared without OVERRIDE, and method resolution then binds the one an invocation matches");
            }
        }
    }

    /// <summary>⛔ A PROTOTYPE OF A NAME ITS INTERFACE INHERITS, the interface twin of <see cref="CheckSignatures"/>. §2023:11.7.3 SR4 b) (§2014:11.7.2 SR4 b)): "no
    /// inherited method prototype shall have the same method resolution signature as the method prototype declared by this method definition", and SR2 forbids OVERRIDE in a
    /// prototype, so one of the same signature is refused (COBOL2761); COBOL-2002 compares the names (§2002:11.6.2 SR4 b)). One of another signature (a group opposite an
    /// elementary alphanumeric item, a returning item of a subclass) is legal when it conforms to the inherited one: SR9 asks it of a method-name "inherited or
    /// implemented by the containing definition" (COBOL0829), and "The inheriting interface shall always conform to each of the inherited interfaces" (§2023:9.3.10).
    /// <para>This is no parametric polymorphism (§2023:A.4.10 item 3): that is two methods of one name in ONE definition (COBOL0822), while SR4 b) compares a declared
    /// prototype with an INHERITED one and states no optional feature as its condition.</para></summary>
    public static void CheckPrototypes(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        foreach (var isym in table.InterfaceDefinitions)
            foreach (var own in isym.Prototypes)
                foreach (var inherited in isym.InheritedClosure(includeSelf: false))
                {
                    if (inherited.FindOwnPrototype(own.RosterKey) is not { } proto) continue;
                    if (ResolvesBySignature(edition) && (HasRefusedSignature(own) || HasRefusedSignature(proto))) continue;   // as for a class's method (CheckSignatures)
                    using var atPrototype = edition.At(sources.Of(own));
                    if (!own.HasOverride && own.ResolutionSignature == proto.ResolutionSignature)   // "If the OVERRIDE phrase is not specified"; SR2 refuses the phrase itself
                    {
                        edition.Error(DiagnosticCatalog.InterfacePrototypeRedeclaresInherited,
                            $"interface '{isym.DisplayName}', method '{own.DisplayName}': the method prototype has the same "
                            // What the rule compares: the name in COBOL-2002, the method resolution signature from 2014.
                            + $"{edition.Edition.Choose("name", "method resolution signature", y2002: "name", y2014: "method resolution signature")} as one inherited from interface '{inherited.DisplayName}' ({edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR4b", "§2023:11.7.3 SR4b", y2014: "§2014:11.7.2 SR4b")}; "
                            + "OVERRIDE, the only way to redeclare an inherited method, is forbidden in a prototype by SR2)");
                        break;
                    }
                    if (!edition.ConformanceChecking) continue;   // §2023:4.2.2's suboption, as for a class's method (OoConformance.ValidateOverrideSignatures)
                    bool conforms = true;
                    foreach (var err in OoConformance.InheritedPrototypeMismatches(table, edition.Edition, isym, (isym, own), (inherited, proto)))
                    {
                        conforms = false;
                        edition.Error(DiagnosticCatalog.OverrideSignatureMismatch,
                            $"interface '{isym.DisplayName}', method '{own.DisplayName}', a name inherited from interface '{inherited.DisplayName}': {err}; "
                            + edition.Edition.CiteRule("§2023:11.7.3 SR9", "§2023:11.7.3 SR9", y2002: "§2002:11.6.2 SR9", y2014: "§2014:11.7.2 SR9"));
                    }
                    if (!conforms) break;
                }
    }

    /// <summary>Was a parameter or the returning item of <paramref name="m"/>, or its description, refused?</summary>
    private static bool HasRefusedSignature(OoMethodSymbol m) =>
        m.Binding is { } binding && (binding.HeaderItemRefused || binding.Formals.Any(static f => Refused(f.Item)) || binding.Returning is { } returned && Refused(returned));

    private static bool Refused(DataItem item) =>
        RecordTree.HasRefusedDescription(item) || item.LengthClauseRefused || item.Pic?.ObjectRef is { NameRefused: true };

    /// <summary>The method of <paramref name="roster"/>'s class whose CLR member the prototype <paramref name="proto"/> is implemented by, or null when the class has none of the name: of the
    /// several members a class can have of one name (<see cref="OoMethodSymbol.Slot"/>), the one described as the prototype is, since methods that conform have one description.</summary>
    internal static OoMethodSymbol? Implementing(MethodRoster roster, OoMethodSymbol proto)
    {
        var first = roster.Find(proto.RosterKey);
        return first is null || first.Slot.Digest == proto.Slot.Digest ? first
            : roster.Class!.Lineage().Select(c => c.OwnMethod(proto.RosterKey, roster.Factory)).FirstOrDefault(m => m?.Slot.Digest == proto.Slot.Digest) ?? first;
    }

    /// <summary>⛔ ONE C# MEMBER NAME PER METHOD SLOT, NEVER THE NAME OF A TYPE THAT DECLARES IT.
    /// Every method that C# requires to share one member name is one SLOT: an override and the method it overrides
    /// (C# overrides by name; §2023:11.7.3 SR3 pairs them by method resolution signature), and a class's method and every
    /// interface prototype it implements (C# implements implicitly by name; §2023:9.3.11 pairs them by the roster key, the
    /// externalized name, which <see cref="OoConformance.ValidateImplements"/> asks through the same
    /// <see cref="MethodRoster.Find"/>). A slot is named once, from the word of its first non-overriding method
    /// in source order (a standard method's runtime name when the slot holds one), and every member takes that name.
    /// <para>The name a slot cannot take is the name of a type that declares one of its members — the instance class,
    /// the factory class or the interface — because a C# member may not be named like its enclosing type (CS0542).
    /// Such a slot takes <see cref="NamingConvention.ClassNamedMethodName"/>, a prefix family no user word and no type
    /// spells. The COBOL is legal: §2023:8.3.2.2 bars one word as two types of user-defined word only "Within a source
    /// element"; §2023:10.5 "A source element is a source unit excluding any contained source units", so a method-name (a
    /// METHOD-ID's own source element) and the object-class-name or interface-name of a definition containing it sit in
    /// different source elements, and an override or an implementation of a method spelled like the class keeps the
    /// legality of the method it overrides or implements. Before this rule a class's OWN method was renamed alone,
    /// so an override of an inherited method spelled like the class was refused (COBOL4213, retired)
    /// and an implementation of a prototype spelled like the class failed in Roslyn (CS0535).</para>
    /// <para>⛔ THE NAME STATES WHAT THE PARAMETERS AND THE RETURNING ITEM ARE (<see cref="NamingConvention.DescribedMethodName"/>), so that a module compiled against another description does not reach the
    /// method. The members of a slot conform to each other (§2023:11.7.3 SR9, §2023:9.3.11), and descriptions that conform have one digest (<see cref="MethodSignatureKey"/>), so the slot's
    /// first method states it for all.</para>
    /// <para>A slot is of one externalized name (§2023:11.7.4 GR1b), and its members can have method-names of their own: two prototypes <c>M AS "X"</c> and <c>M AS "Y"</c>
    /// are two slots that one class implements, so a name that literal-1 gives is stated with the description.</para>
    /// <para>Run once every override is marked (<see cref="ResolveOverrides"/>) and every restricted pointer has its prototype, before any procedure binds an INVOKE
    /// (<c>MethodActivationBinder</c> reads <see cref="OoMethodSymbol.ClrName"/>).</para></summary>
    public static void NameMethodSlots(OoClassTable table)
    {
        var parent = new Dictionary<OoMethodSymbol, OoMethodSymbol>(ReferenceEqualityComparer.Instance);
        var enclosing = new Dictionary<OoMethodSymbol, string>(ReferenceEqualityComparer.Instance);
        var order = new List<OoMethodSymbol>();
        void Add(OoMethodSymbol m, string type)
        {
            if (parent.TryAdd(m, m)) order.Add(m);
            enclosing.TryAdd(m, type);
        }
        OoMethodSymbol Root(OoMethodSymbol m)
        {
            while (!ReferenceEquals(parent[m], m)) m = parent[m] = parent[parent[m]];
            return m;
        }
        void Join(OoMethodSymbol a, OoMethodSymbol b) => parent[Root(a)] = Root(b);

        foreach (var iface in table.Interfaces)
            foreach (var proto in iface.Prototypes) Add(proto, iface.ClrName);
        foreach (var cls in table.Classes)
        {
            foreach (var m in cls.Methods) Add(m, cls.ClrName);
            foreach (var m in cls.FactoryMethods) Add(m, cls.FactoryClrName);
        }
        // A copy source's method is its imported class's method bound a second time, so its slot is that method's, whose name the
        // imported class's module fixed (OoClassTable.CopySources).
        foreach (var copy in table.CopySources)
            foreach (var m in copy.Methods.Concat(copy.FactoryMethods))
            {
                Add(m, m.IsFactory ? copy.FactoryClrName : copy.ClrName);
                if (MethodRoster.Of(copy.CopyOf!, m.IsFactory).FindOwn(m.RosterKey) is { } twin)
                {
                    Add(twin, "");
                    Join(m, twin);
                }
            }
        foreach (var cls in table.Classes.Concat(table.CopySources))
            foreach (var m in cls.Methods.Concat(cls.FactoryMethods))
                if (m.OverrideOf is { } baseM)
                {
                    Add(baseM, baseM.Owner is { } o ? (baseM.IsFactory ? o.FactoryClrName : o.ClrName) : "");
                    Join(m, baseM);
                }
        foreach (var cls in table.Classes)
            foreach (bool factory in new[] { false, true })
                foreach (var proto in ObjectReferenceFacts.ImplementsClosure(cls, factory).SelectMany(table.Names.AllPrototypes))
                    if (Implementing(MethodRoster.Of(cls, factory), proto) is { } impl)
                    {
                        // A standard or imported interface's prototype is in no roster above; it joins the slot of the method that
                        // implements it, under the name the runtime or the built assembly gave it. A prototype of the group that a
                        // standard or imported class's method implements joins that method's slot the same way.
                        if (proto.HasFixedClrName) Add(proto, "");
                        if (impl.HasFixedClrName) Add(impl, "");
                        if (parent.ContainsKey(impl) && parent.ContainsKey(proto)) Join(impl, proto);
                    }

        foreach (var slot in order.GroupBy(Root, ReferenceEqualityComparer.Instance))
        {
            var members = slot.ToList();
            // A method-name of BASE is the runtime's member in every class (a prototype of another fixed name is adapted), and a fixed name (a
            // standard method's, an imported method's) is a fact the slot takes, not one it may change.
            string? fixedName = members.Select(OoStandardClasses.RuntimeMemberName).FirstOrDefault(n => n is not null)
                ?? members.FirstOrDefault(m => m.HasFixedClrName)?.ClrName;
            var described = fixedName is null ? members.First(m => m.OverrideOf is null) : null;
            string name = fixedName ?? described!.ClrName;
            if (members.Any(m => enclosing[m] == name && !m.HasFixedClrName)) name = NamingConvention.ClassNamedMethodName(name);
            if (described is { Binding: { } binding })
                name = NamingConvention.DescribedMethodName(name, MethodSignatureKey.Digest(binding,
                    described.Accessor is '\0' && new ExternalizedMethodName(described.Name) != described.RosterKey ? described.RosterKey : null));
            foreach (var m in members)
                if (!m.HasFixedClrName) m.ClrName = name;
        }
    }
}
