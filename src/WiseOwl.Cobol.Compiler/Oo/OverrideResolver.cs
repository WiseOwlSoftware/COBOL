// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>Works out which methods override which, once the class table of a compilation group is built. It marks each
/// method that overrides an inherited one and applies the OVERRIDE and FINAL rules of §2023:11.7.3, checks that a
/// PROPERTY clause does not reuse a property-name of a superclass (§2023:13.18.42.3 SR4), and gives each method the C#
/// member name it is emitted under. <c>CompilationGroupBinder.Bind</c> runs it once, after every class's data has bound
/// and before any method body binds. It keeps no state of its own; the lists it reads belong to <see
/// cref="OoClassTable"/>.</summary>
internal static class OverrideResolver
{
    /// <summary>Marks every override in the group and reports the methods that break the OVERRIDE and FINAL rules.
    /// <para>This has to wait until every class's data has bound. A PROPERTY clause "causes a method to be defined
    /// for the containing object" (ISO §2023:13.18.42.4 GR1/GR2), and §2023:8.4.3.9.1 calls it "a method implicitly
    /// generated for a data item described with the PROPERTY clause". So the methods of a PROPERTY clause are
    /// superclass methods like any other: an explicit <c>GET PROPERTY N OVERRIDE</c> overrides one, and a FINAL one
    /// (§2023:13.18.42.4 GR3) cannot be overridden. Which entries carry the clause is known only from the bound data,
    /// because a SAME AS entry is described "as though the data description identified by data-name-1 had been coded
    /// in place" (§2023:13.18.49.4 GR1). Run any earlier, the answers would depend on the order of the source.</para>
    /// <para>The instance methods and the factory methods of a class are checked separately and never against each
    /// other. A method written with OVERRIDE is marked as overriding the inherited method of its name. COBOL0839
    /// reports it when that method is FINAL (§2023:11.7.3 SR3: "The method in the superclass shall not be defined
    /// with the FINAL clause"), and COBOL0838 when no superclass has such a method. A method that has the name of an
    /// inherited one and no OVERRIDE breaks §2023:11.7.3 SR4 a) (COBOL0837: an error, or a warning under
    /// --permissive). It is still marked as an override, so that the signature messages of COBOL0829 name the right
    /// pair. An override and the method it overrides share one C# member name, which <see cref="NameMethodSlots"/>
    /// assigns afterwards.</para>
    /// <para>The methods of a PROPERTY clause never carry OVERRIDE, since their implicit METHOD-ID has none. One that
    /// meets a superclass property of its name is refused by §2023:13.18.42.3 SR4, which bars the name whichever of
    /// the two methods either side defines.</para></summary>
    public static void ResolveOverrides(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        foreach (var sym in table.ClassDefinitions.Concat(table.CopySources))
        {
            // When the superclass is written as a parameter-name, the real superclass is known only in each
            // expansion (§2023:9.3.8.2.4). The expansions are checked, and the parameterized definition itself
            // is skipped.
            if (sym.InheritsFormal) continue;
            MarkRoster(sym, factory: false, sources, edition);
            MarkRoster(sym, factory: true, sources, edition);
            ScreenInheritedPropertyNames(sym, factory: false, edition);
            ScreenInheritedPropertyNames(sym, factory: true, edition);
        }
    }

    /// <summary>Applies ISO §2023:13.18.42.3 SR4: "The data-name for the subject of the entry shall not be the same
    /// as a property-name defined in a superclass". The rule's note says a superclass defines a property-name either
    /// with GET and SET PROPERTY methods or with a PROPERTY clause, and the method lists record both. Each data item
    /// with a PROPERTY clause is checked once, against the instance methods or the factory methods of the
    /// superclasses, whichever half it belongs to.</summary>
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
                    edition.Error(DiagnosticArms.PropertyClauseRule.PropertySubjectSuperclassAlreadyDefinesProperty, sym.DisplayName,
                        factory ? " (FACTORY)" : "", accessor.PropertyName, b.DisplayName);
                    break;
                }
        }
    }

    /// <summary>Marks each method in one half of <paramref name="sym"/> (its <paramref name="factory"/> methods or
    /// its instance methods, §2023:11.4) that overrides a method in the same half of a superclass. The superclasses
    /// are searched in the order of <see cref="OoClassSymbol.Lineage"/>, which is the order §2023:9.3.6 gives for
    /// method resolution (<see cref="MethodRoster.FindInherited"/>).</summary>
    private static void MarkRoster(OoClassSymbol sym, bool factory, SourceMap sources, EditionContext edition)
    {
        string kind = factory ? "factory " : "";
        foreach (var m in factory ? sym.FactoryMethods : sym.Methods)
        {
            // A method that a PROPERTY clause defines has no METHOD-ID paragraph, so it is never an override.
            // The only way it can meet a superclass method of its name is the one §2023:13.18.42.3 SR4
            // refuses.
            if (m.PropertySubject is not null) continue;
            using var atMethod = edition.At(sources.Of(m));
            var baseM = MethodRoster.Of(sym, factory).FindInherited(m.RosterKey);   // searches the superclasses in Lineage order
            if (baseM is null)
            {
                if (m.HasOverride && !sym.LineageUndecided)   // with a refused superclass, the method may be defined there
                    edition.Error(DiagnosticArms.OverrideWithoutInheritedMethod.MethodSpecifiesOverrideNoSuperclassDefines,
                        sym.DisplayName, kind, m.SourceName, sym.Bases.Count == 0 ? " (the class has no INHERITS clause)" : "");
                continue;
            }
            // From COBOL 2014 on the signature decides whether this redefines an inherited method or overrides
            // a FINAL one. That needs every parameter described, so CheckSignatures reports both later.
            if (!ResolvesBySignature(edition))
            {
                if (!m.HasOverride) ReportRedefinition(sym, m, baseM, edition);
                if (baseM.IsFinal) ReportFinalOverridden(sym, m, baseM, edition);
            }
            m.OverrideOf = baseM;
        }
    }

    /// <summary>Links each OVERRIDE method of the imported class <paramref name="imported"/> to the method it overrides: the nearest one of
    /// its superclasses that has its C# member name, because an override and what it overrides are one member (<see
    /// cref="NameMethodSlots"/>). A superclass that this group defines (an expansion can be one) names its methods only in
    /// <see cref="NameMethodSlots"/>, so the class is asked when it is imported and again after that; a link found stands.</summary>
    internal static void LinkImportedOverrides(OoClassSymbol imported)
    {
        foreach (var m in MethodsOf(imported))
            if (m is { HasOverride: true, OverrideOf: null })
                m.OverrideOf = imported.Lineage().Skip(1).Select(c => c.OwnMethod(m.RosterKey, m.IsFactory)).FirstOrDefault(b => b?.ClrName == m.ClrName);
    }

    /// <summary>Reports COBOL0839: <paramref name="m"/> of <paramref name="sym"/> overrides <paramref
    /// name="inherited"/>, which is FINAL (§2023:11.7.3 SR3, §2023:11.7.4 GR3).</summary>
    private static void ReportFinalOverridden(OoClassSymbol sym, OoMethodSymbol m, OoMethodSymbol inherited, EditionContext edition) =>
        edition.Error(DiagnosticArms.FinalMethodOverridden.MethodOverridesDeclaredFinalFinalMethod, sym.DisplayName,
        m.IsFactory ? "factory " : "", m.SourceName, inherited.Owner.DisplayName, inherited.SourceName);

    /// <summary>Reports COBOL0837: <paramref name="m"/> redefines the inherited method <paramref name="inherited"/>
    /// without OVERRIDE.</summary>
    private static void ReportRedefinition(OoClassSymbol sym, OoMethodSymbol m, OoMethodSymbol inherited, EditionContext edition) =>
        edition.Removed(DiagnosticCatalog.RedefinitionWithoutOverride.Code,
            $"class '{sym.DisplayName}': {(m.IsFactory ? "factory " : "")}method '{m.SourceName}' redefines a method inherited from "
            + $"'{inherited.Owner.DisplayName}' without the OVERRIDE attribute ("
            + edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR4a", "§2023:11.7.3 SR4a", y2014: "§2014:11.7.2 SR4a")
            + " — an inherited method may be redefined only with OVERRIDE; add OVERRIDE to the METHOD-ID paragraph)");

    /// <summary>True when the edition resolves a method by its signature (§2014:9.3.6, §2023:9.3.6) and so pairs an
    /// OVERRIDE with the inherited method of the same signature (§2014:11.7.2 SR3, §2023:11.7.3 SR3). COBOL 2002
    /// pairs them by the method-name alone (§2002:9.3.5, §2002:11.6.2 SR3).</summary>
    [EditionDerived]
    internal static bool ResolvesBySignature(EditionContext edition) =>
        DialectBehaviors.IsActive(DialectBehavior.MethodResolutionBySignatureMatch, edition.DialectLevel);

    /// <summary>Computes the resolution signature (<see cref="OoMethodSymbol.ResolutionSignature"/>) of every method
    /// of the group's classes and every prototype of its interfaces. <c>CompilationGroupBinder</c> runs this after
    /// every restricted pointer is linked to its prototype, because the TO phrase of a USAGE clause is part of the
    /// signature, and before any signature is compared or any method body binds. COBOL 2002 has no signatures:
    /// §2002:9.3.5 resolves a method by its name alone.</summary>
    public static void DescribeSignatures(OoClassTable table, EditionContext edition) =>
        DescribeSignatures(table.ClassDefinitions.Concat(table.CopySources).Append(table.StandardBase).SelectMany(MethodsOf)
            .Concat(table.InterfaceDefinitions.SelectMany(static i => i.Prototypes)), edition);

    /// <summary>The instance methods and the factory methods that <paramref name="cls"/> declares.</summary>
    internal static IEnumerable<OoMethodSymbol> MethodsOf(OoClassSymbol cls) => cls.Methods.Concat(cls.FactoryMethods);

    /// <summary>Computes the resolution signature of each of <paramref name="methods"/>, as <see
    /// cref="DescribeSignatures(OoClassTable, EditionContext)"/> does for a whole table. <see
    /// cref="OoClassTable.DescribeImports"/> calls this for the methods of an imported class or interface.</summary>
    internal static void DescribeSignatures(IEnumerable<OoMethodSymbol> methods, EditionContext edition)
    {
        if (!ResolvesBySignature(edition)) return;
        foreach (var m in methods)
            if (m.Binding is { } binding)
                m.ResolutionSignature = string.Join(";", binding.Formals.Select(f => ItemDescriptions.SignatureOf(f.Item, edition.Edition)))
                    + (binding.Returning is { } returning ? " returning " + ItemDescriptions.SignatureOf(returning, edition.Edition) : "");
    }

    /// <summary>Applies the OVERRIDE rules by signature, in the editions that have one. §2023:11.7.3 SR3
    /// (§2014:11.7.2 SR3): "If the OVERRIDE phrase is specified, there shall be a method with the same method
    /// resolution signature as the method declared by this method definition defined in a superclass". SR4 a) adds
    /// that without the phrase "no inherited method shall have the same method resolution signature".
    /// <para>So a method whose parameters or returning item are described by different clauses from every inherited
    /// method of its name is a new method. A returning item of a subclass makes one, and so does a group where the
    /// inherited method has <c>PIC X(n)</c>. A new method is declared without OVERRIDE, and only SR9 relates it to
    /// the inherited one. FINAL "indicates that this method shall not be overridden in any subclasses" (§2023:11.7.4
    /// GR3); a new method overrides nothing, so an inherited FINAL method refuses only a method of its own
    /// signature.</para>
    /// <para>When SR9 refuses a pair, <see cref="OoConformance.ValidateOverrideSignatures"/> has already reported it,
    /// because it runs first, and nothing more is reported here. COBOL 2002 pairs the two methods by name
    /// (§2002:11.6.2 SR3, SR4 a)), which <see cref="ResolveOverrides"/> handles.</para></summary>
    public static void CheckSignatures(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        if (!ResolvesBySignature(edition)) return;
        foreach (var sym in table.ClassDefinitions.Concat(table.CopySources))
        {
            if (sym.InheritsFormal) continue;   // checked in each expansion, as in ResolveOverrides
            foreach (var m in sym.Methods.Concat(sym.FactoryMethods))
            {
                if (m.OverrideOf is not { } inherited) continue;
                // When a description in either signature was refused, the two signatures can be called
                // neither the same nor different (§2023:9.3.5.3 6) compares the clauses). The error at the
                // entry is enough, so nothing is reported here.
                if (HasRefusedSignature(m) || HasRefusedSignature(inherited)) continue;
                using var atMethod = edition.At(sources.Of(m));
                var same = sym.Lineage().Skip(1).Select(c => c.OwnMethod(m.RosterKey, m.IsFactory))
                    .FirstOrDefault(b => b is not null && b.ResolutionSignature == m.ResolutionSignature);
                if (!m.HasOverride && same is not null) ReportRedefinition(sym, m, same, edition);
                if (same is { IsFinal: true }) ReportFinalOverridden(sym, m, same, edition);
                if (!m.HasOverride || same is not null) continue;
                if (OoConformance.MethodConformanceMismatches(table, edition.Edition, m, inherited, "", sym.Name, inherited.Owner.Name).Any()) continue;
                edition.Error(DiagnosticArms.OverrideWithoutInheritedMethod.MethodSpecifiesOverrideNoSuperclassDefinesMethod,
                    sym.DisplayName, m.IsFactory ? "factory " : "", m.SourceName, inherited.Owner.DisplayName, inherited.SourceName);
            }
        }
    }

    /// <summary>The same check for an interface: a prototype whose name the interface also inherits. §2023:11.7.3 SR4
    /// b) (§2014:11.7.2 SR4 b)): "no inherited method prototype shall have the same method resolution signature as
    /// the method prototype declared by this method definition". SR2 forbids OVERRIDE in a prototype, so a prototype
    /// with the signature of an inherited one is always refused (COBOL2761). COBOL 2002 compares the names
    /// (§2002:11.6.2 SR4 b)).
    /// <para>A prototype of the same name and another signature is legal when it conforms to the inherited one.
    /// Examples are a group where the inherited prototype has an elementary alphanumeric item, and a returning item
    /// of a subclass. SR9 requires conformance of a method-name "inherited or implemented by the containing
    /// definition" (COBOL0829), and "The inheriting interface shall always conform to each of the inherited
    /// interfaces" (§2023:9.3.10).</para>
    /// <para>Parametric polymorphism (§2023:A.4.10 item 3) is a different matter: it is two methods of one name in a
    /// single definition (COBOL0822). SR4 b) compares a declared prototype with an inherited one and does not depend
    /// on any optional feature.</para></summary>
    public static void CheckPrototypes(OoClassTable table, SourceMap sources, EditionContext edition)
    {
        foreach (var isym in table.InterfaceDefinitions)
            foreach (var own in isym.Prototypes)
                foreach (var inherited in isym.InheritedClosure(includeSelf: false))
                {
                    if (inherited.FindOwnPrototype(own.RosterKey) is not { } proto) continue;
                    if (ResolvesBySignature(edition) && (HasRefusedSignature(own) || HasRefusedSignature(proto))) continue;   // for the same reason as in CheckSignatures
                    using var atPrototype = edition.At(sources.Of(own));
                    if (!own.HasOverride && own.ResolutionSignature == proto.ResolutionSignature)   // "If the OVERRIDE phrase is not specified"; SR2 refuses the phrase itself
                    {
                        // The rule compares the names in COBOL 2002 and the method resolution
                        // signatures from 2014 on.
                        edition.Error(DiagnosticArms.InterfacePrototypeRedeclaresInherited.MethodPrototypeSameMethodResolutionSignature,
                            isym.DisplayName, own.DisplayName, inherited.DisplayName);
                        break;
                    }
                    if (!edition.ConformanceChecking) continue;   // conformance checking can be switched off (§2023:4.2.2), as in OoConformance.ValidateOverrideSignatures
                    bool conforms = true;
                    foreach (var err in OoConformance.InheritedPrototypeMismatches(table, edition.Edition, isym, (isym, own), (inherited, proto)))
                    {
                        conforms = false;
                        edition.Error(DiagnosticArms.OverrideSignatureMismatch.InterfaceMethodNameInheritedFromInterface, isym.DisplayName,
                            own.DisplayName, inherited.DisplayName, err);
                    }
                    if (!conforms) break;
                }
    }

    /// <summary>True when a parameter or the returning item of <paramref name="m"/>, or the description of one, was
    /// refused.</summary>
    private static bool HasRefusedSignature(OoMethodSymbol m) =>
        m.Binding is { } binding && (binding.HeaderItemRefused || binding.Formals.Any(static f => Refused(f.Item)) || binding.Returning is { } returned && Refused(returned));

    private static bool Refused(DataItem item) =>
        RecordTree.HasRefusedDescription(item) || item.LengthClauseRefused || item.Pic?.ObjectRef is { NameRefused: true };

    /// <summary>Finds the method of the class of <paramref name="methods"/> that implements the prototype <paramref
    /// name="proto"/>, or null when the class has no method of that name. A class can have several methods of one
    /// name (<see cref="OoMethodSymbol.Slot"/>). The one wanted has the same description as the prototype, because
    /// methods that conform to each other share one description.</summary>
    private static OoMethodSymbol? Implementing(MethodsByName methods, OoMethodSymbol proto) =>
        methods.Declared(proto.RosterKey).FirstOrDefault(m => m.Slot.Digest == proto.Slot.Digest) ?? methods.Declared(proto.RosterKey).FirstOrDefault();

    /// <summary>Gives every method the C# member name it is emitted under.
    /// <para>Some methods have to share one C# name, and such a set is called a slot. An override and the method it
    /// overrides are one slot, because C# overrides by name (§2023:11.7.3 SR3 pairs them by method resolution
    /// signature). A class's method and every interface prototype it implements are one slot too, because C#
    /// implements an interface member implicitly by name. §2023:9.3.11 pairs those by the externalized name, which
    /// <see cref="OoConformance.ValidateImplements"/> looks up through the same <see cref="MethodsByName"/>. A
    /// slot is named once, after its first method in source order that overrides nothing, or after the runtime's
    /// member when the slot holds a standard method. Every member of the slot takes that name.</para>
    /// <para>A C# member cannot have the name of its enclosing type (CS0542), so a slot cannot be named like the
    /// instance class, the factory class or the interface that declares one of its members. Such a slot takes <see
    /// cref="NamingConvention.ClassNamedMethodName"/>, a prefixed name that no user word and no type can spell. The
    /// COBOL itself is legal: §2023:8.3.2.2 bars one word as two types of user-defined word only "Within a source
    /// element", and §2023:10.5 says "A source element is a source unit excluding any contained source units". A
    /// method-name belongs to the source element of its METHOD-ID, and the name of the class or interface that
    /// contains it belongs to another. The whole slot is renamed together, so an override of an inherited method
    /// spelled like the class stays legal, and so does an implementation of a prototype spelled like the
    /// class.</para>
    /// <para>The name also states what the parameters and the returning item are (<see
    /// cref="NamingConvention.DescribedMethodName"/>), so that a module compiled against a different description
    /// cannot reach the method. The members of a slot conform to each other (§2023:11.7.3 SR9, §2023:9.3.11), and
    /// descriptions that conform have one digest (<see cref="MethodSignatureKey"/>), so the digest of the slot's
    /// first method serves for all of them.</para>
    /// <para>A slot has one externalized name (§2023:11.7.4 GR1b), while its members may have method-names of their
    /// own: the prototypes <c>M AS "X"</c> and <c>M AS "Y"</c> are two slots that one class can implement. A name
    /// that literal-1 gives is therefore stated together with the description.</para>
    /// <para>This runs once every override is marked (<see cref="ResolveOverrides"/>) and every restricted pointer
    /// has its prototype, and before any procedure binds an INVOKE, because <c>MethodActivationBinder</c> reads <see
    /// cref="OoMethodSymbol.ClrName"/>.</para></summary>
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
            foreach (var proto in iface.Prototypes) Add(proto, iface.ClrName.Name);
        foreach (var cls in table.Classes)
        {
            foreach (var m in cls.Methods) Add(m, cls.ClrName.Name);
            foreach (var m in cls.FactoryMethods) Add(m, cls.FactoryClrName.Name);
        }
        // A copy source's method is the imported class's method bound a second time. It joins that method's slot
        // and takes the name already fixed in the imported class's module (OoClassTable.CopySources).
        foreach (var copy in table.CopySources)
            foreach (var m in copy.Methods.Concat(copy.FactoryMethods))
            {
                Add(m, (m.IsFactory ? copy.FactoryClrName : copy.ClrName).Name);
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
                    Add(baseM, baseM.Owner is { } o ? (baseM.IsFactory ? o.FactoryClrName : o.ClrName).Name : "");
                    Join(m, baseM);
                }
        foreach (var cls in table.Classes)
            foreach (bool factory in new[] { false, true })
            {
                var implemented = ObjectReferenceFacts.ImplementsClosure(cls, factory);
                if (implemented.Count == 0) continue;
                var methods = new MethodsByName(cls, factory);
                foreach (var proto in implemented.SelectMany(static i => i.Prototypes))
                    if (Implementing(methods, proto) is { } impl)
                    {
                        // The prototype of a standard or imported interface was not added above.
                        // It joins the slot of the method that implements it and keeps the name
                        // the runtime or the imported assembly gave it. A prototype of this group
                        // that a standard or imported class's method implements joins that
                        // method's slot in the same way.
                        if (proto.HasFixedClrName) Add(proto, "");
                        if (impl.HasFixedClrName) Add(impl, "");
                        if (parent.ContainsKey(impl) && parent.ContainsKey(proto)) Join(impl, proto);
                    }
            }

        foreach (var slot in order.GroupBy(Root, ReferenceEqualityComparer.Instance))
        {
            var members = slot.ToList();
            // A method-name of BASE maps to the runtime's member in every class (a prototype with a different
            // fixed name is adapted to it). A name that is already fixed, for a standard or an imported
            // method, cannot change, so the slot takes it.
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
