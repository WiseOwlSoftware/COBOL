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
/// <c>BinderDriver.Bind</c> after every class's data has bound and before any body binds; it holds no state, and
/// <see cref="OoClassTable"/> keeps the lists it reads.
/// </summary>
internal static class OverrideResolver
{
    /// <summary>
    /// OVERRIDE marking and the method-attribute rules, over rosters that are COMPLETE — run by <c>BinderDriver</c>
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
        NameMethodSlots(table);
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
                if (m.HasOverride)
                    edition.Error(DiagnosticCatalog.OverrideWithoutInheritedMethod,
                        $"class '{sym.DisplayName}': {kind}method '{m.SourceName}' specifies OVERRIDE but no "
                        + "superclass defines a method with that name"
                        + (sym.Base is null ? " (the class has no INHERITS clause)" : "")
                        + $" ({edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR3", "§2023:11.7.3 SR3", y2014: "§2014:11.7.2 SR3")})");
                continue;
            }
            if (!m.HasOverride)
                edition.Removed(DiagnosticCatalog.RedefinitionWithoutOverride.Code,
                    $"class '{sym.DisplayName}': {kind}method '{m.SourceName}' redefines a method inherited from "
                    + $"'{baseM.Owner.DisplayName}' without the OVERRIDE attribute ("
                    + edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR4a", "§2023:11.7.3 SR4a", y2014: "§2014:11.7.2 SR4a")
                    + " — an inherited method may be redefined only with OVERRIDE; add OVERRIDE to the METHOD-ID paragraph)");
            if (baseM.IsFinal)
                edition.Error(DiagnosticCatalog.FinalMethodOverridden,
                    $"class '{sym.DisplayName}': {kind}method '{m.SourceName}' overrides '{baseM.Owner.DisplayName}'."
                    + $"'{baseM.SourceName}', which is declared FINAL — a FINAL method shall not be "
                    + "overridden ("
                    + edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR3 / §2002:11.6.3 GR3", "§2023:11.7.3 SR3 / §2023:11.7.4 GR3",
                        y2014: "§2014:11.7.2 SR3 / §2014:11.7.3 GR3")
                    + ")");
            m.OverrideOf = baseM;
        }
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
    /// <para>Run once every override is marked (<see cref="ResolveOverrides"/>), before any procedure binds an INVOKE
    /// (<c>OoBinder</c> reads <see cref="OoMethodSymbol.ClrName"/>).</para></summary>
    private static void NameMethodSlots(OoClassTable table)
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
                    if (MethodRoster.Of(cls, factory).Find(proto.RosterKey) is { } impl)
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
            // A fixed name (a standard method's, an imported method's) is a fact the slot takes, not one it may change.
            string name = members.FirstOrDefault(m => m.HasFixedClrName)?.ClrName
                ?? members.First(m => m.OverrideOf is null).ClrName;
            if (members.Any(m => enclosing[m] == name && !m.HasFixedClrName)) name = NamingConvention.ClassNamedMethodName(name);
            foreach (var m in members)
                if (!m.HasFixedClrName) m.ClrName = name;
        }
    }
}
