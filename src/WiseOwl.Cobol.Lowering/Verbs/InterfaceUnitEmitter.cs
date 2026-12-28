// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The C# interfaces a module declares: one of each INTERFACE-ID (ISO §2023:11.6), and the two of a class that other classes carry copies of. Each member is a prototype's signature
/// by the one method ABI (<see cref="OoSignatureNodes"/>).
/// </summary>
internal sealed class InterfaceUnitEmitter(ProgramEmitter program, IReadOnlyDictionary<OoInterfaceSymbol, DataBindResult> ifaceData,
    IReadOnlyDictionary<OoInterfaceSymbol, RepositoryRecord> ifaceRecords, ExpansionPlacements expansions)
{
    private EmitContext Ctx => program.Current.Ctx;

    /// <summary>Emit one INTERFACE-ID as an interface declaration (§2023:11.6), which extends exactly the interfaces its INHERITS clause names (§2023:9.3.10): the .NET interface that a host written in
    /// another language uses as such. Members are the prototypes' signatures
    /// (the same builder class methods use, <see cref="OoSignatureNodes"/>); the prototypes' numeric profiles and group struct types are interface statics (C# 8+) so
    /// cross-unit CONTENT conversions can qualify them. Its repository record (ISO §2023:8.13) is its attributes: its <c>[CobolUnit]</c> always,
    /// and with <c>--repository-update on</c> its facts, tables and properties here and each prototype's on its method.</summary>
    public TypeDecl EmitInterfaceUnit(OoInterfaceSymbol iface)
    {
        var data = ifaceData[iface];
        // Interface units emit no statements, so the per-unit resolver is never consulted, and none can
        // exist: interfaces emit first, before any program/class unit begins.
        program.BeginUnit(data, null!, containers: null, ElementEmissionScope.None, selfType: iface.ClrName.Name);
        var b = Ctx.Tree!.Builder;
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var record = ifaceRecords.GetValueOrDefault(iface);
        var attributes = ImmutableArray.CreateBuilder<AttributeUse>();
        attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.UnitAttribute(expansions.KindOf(iface.ClrName, RepositoryUnitKind.Interface), iface.Name, iface.ExternalizedName, record)));
        if (record is not null)
            attributes.AddRange(RepositoryAttributes.TableAttributes(record).Concat(RepositoryAttributes.PropertyAttributes(record.Class!, factory: false))
                .Select(a => RepositoryAttributeNodes.Node(b, a)));
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        members.AddRange(Ctx.DataDivision.Emit());   // profiles + struct types only (LINKAGE roots are suppressed)
        MethodDecl Prototype(OoMethodSymbol proto, MethodRecord? methodRecord, bool hides) => OoSignatureNodes.Slot(b, CarrierTypes.OfModuleClass(iface.ClrName), iface.DisplayName, proto, proto, methodRecord, hides);
        // A prototype of another signature than an inherited one of its name (§2023:11.7.3 SR4 b)) conforms to it, so the two have one member name, and this one hides that one.
        var inheritedMembers = iface.Prototypes.Select(p => p.ClrName).ToHashSet();
        inheritedMembers.IntersectWith(iface.InheritedClosure(includeSelf: false).SelectMany(i => i.Prototypes).Select(p => p.ClrName));
        for (int i = 0; i < iface.Prototypes.Count; i++)   // METHOD-ID (prototype, §2023:10.6.2 SR4f)
            members.Add(Prototype(iface.Prototypes[i], record?.Class!.Methods[i], hides: inheritedMembers.Contains(iface.Prototypes[i].ClrName)));
        // §2023:11.6.3 SR5: a name inherited from several interfaces is one method of this interface (the prototype the
        // others conform to). C# sees two base-interface members and every call through this interface is ambiguous
        // (CS0121), so the presented prototype is declared here, hiding both; a class's one public method still
        // implements all three. The presented prototype is the inherited interface's method, which that interface's record states: it carries
        // no [CobolMethod] here (§2023:6.2 "Anchoring": a reader skips a CLR method without one).
        foreach (var presented in iface.PresentedInherited)
            members.Add(Prototype(presented, methodRecord: null, hides: true));
        return b.Stamp(new TypeDecl(iface.ClrName.Name, TypeDeclKind.Interface, Visibility.Public, [.. iface.Inherits.Select(i => CarrierTypes.OfClass(i.ClrName))],
            members.ToImmutable(), attributes.ToImmutable()));
    }

    /// <summary>The class interfaces of a carried class: the type of every reference to the class that admits a
    /// subclass (<see cref="ObjectRefDescriptor.Class"/>), implemented by the class and by every copy of it, so an object of
    /// a class that carries it as a copy is an object of it (§2023:9.3.9). Each declares the methods the class itself defines and no other (<see cref="OoClassSymbol.InterfaceMethods"/>; the class below the
    /// standard class BASE also those of BASE, New and FactoryObject, §2023:16.2), with the signature the method's own type
    /// declares, except its return type, which is the C# return type of the method it overrides at the root of its override
    /// chain (<see cref="OoMethodSymbol.OverriddenRoot"/>): C# implements an interface member through an override's overridden member, so a
    /// copy whose slot is another superclass's override of the same root implements it too.
    /// <para>It extends nothing. A subclass would list an interface that extends its superclass's with every one above it, and the CLR and the C# compiler search
    /// the whole hierarchy for the implementation of each interface a class lists, so the cost of a line of n classes would grow faster than n³. A reference to the class is therefore converted where
    /// it is used as a reference to a superclass or to an interface the class implements (<see cref="ObjectNodes.ReferenceAs"/>), and an inherited method is called through the interface of the class
    /// that defines it (<see cref="MethodCallNodes.ClassInterfaceOf"/>): every object of the class implements each of them. What a reference typed by it conforms to it states with <c>[ConformsTo&lt;T&gt;]</c>, which the runtime reads. Returns the two interfaces' type declarations.</para></summary>
    public static ImmutableArray<TypeDecl> EmitClassInterfaces(OoClassSymbol sym)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        return [Interface(NamingConvention.ClassInterfaceName(sym.ClrName), sym.ClrName, factory: false), Interface(NamingConvention.FactoryInterfaceName(sym.ClrName), sym.FactoryClrName, factory: true)];

        TypeDecl Interface(ClrTypeName name, ClrTypeName of, bool factory) => b.Stamp(new TypeDecl(name.Name, TypeDeclKind.Interface, Visibility.Public, [],
            [.. sym.InterfaceMethods(factory).Select(m => OoSignatureNodes.Slot(b, CarrierTypes.OfModuleClass(name), sym.DisplayName, m, m.OverriddenRoot, record: null, hides: false))],
            [b.Stamp(new AttributeUse(RuntimeRefs.ConformsToAttribute_1.New.On(CarrierTypes.OfClass(of)), [], []))]));
    }
}
