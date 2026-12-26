// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE EXPLICIT INTERFACE IMPLEMENTATIONS OF A CLASS'S TYPES (ISO §2023:9.3.8.2.3 5a/5c2; §2002:11.2.2 SR7): a returning item may conform to an interface's prototype without being
/// of its type, which C# implements by no public method, so the type states an adapter that calls the method and casts its result. An adapter is no COBOL method.
/// </summary>
internal sealed class InterfaceAdapterEmitter(IReadOnlyList<AdapterPair> adapters, OtherModules modules)
{
    /// <summary>The adapters (<see cref="AdapterPair"/>) of the IMPLEMENTS clause of <paramref name="listing"/>'s object or factory half (D-I1), in the type <paramref name="self"/> of
    /// <paramref name="stack"/>'s derivation: each implements the prototype explicitly with the prototype's signature (an adapter is no COBOL method, §2023:6.2 "Anchoring") and
    /// returns the implementing method's result cast to the prototype's type, which rule 5 c) 2. makes an upcast and rule 5 a) an interface-typed value returned as the universal
    /// class, which C# converts only by a cast.</summary>
    public ImmutableArray<EmitMember> Adapters(EmitBuilder b, OoClassSymbol stack, ModuleType self, OoClassSymbol listing, bool factory) =>
        [.. adapters.Where(a => a.Factory == factory && ReferenceEquals(a.Class, listing)).Select(a =>
        {
            var parameters = OoSignatureNodes.Parameters(b, a.Proto, null);
            var (returns, nullability) = OoSignatureNodes.Return(a.Proto);
            // a method of the standard class BASE, and a prototype of its interfaces, takes no invocation (OoMethodSymbol.TakesInvocation), and what the pair's other one is may
            var arguments = (a.Proto.TakesInvocation, a.Impl.TakesInvocation) switch
            {
                (false, true) => ForwardingNodes.PassThrough(b, parameters).Add(OoSignatureNodes.NoInvocation(b)),
                (true, false) => ForwardingNodes.PassThrough(b, parameters).RemoveAt(parameters.Length - 1),
                _ => ForwardingNodes.PassThrough(b, parameters),
            };
            var call = modules.Linked(b, b.Call(OoSignatureNodes.MethodRefOf(DerivationFrame.DeclaringTypeOf(stack, a.Impl), a.Impl.ClrName, a.Impl), b.Load(b.ThisAt(self)), arguments), a.Impl.DisplayName);
            return (EmitMember)b.Stamp(new MethodDecl(a.Proto.ClrName, parameters, returns, nullability, false, Visibility.Private, ForwardingNodes.ForwardingBody(b, call, returns, cast: true), [],
                CarrierTypes.OfClass(a.Iface.ClrName)));
        })];

    /// <summary>⛔ THE CLASS-INTERFACE ADAPTERS of the type at <paramref name="position"/> of <paramref name="stack"/>'s emitted derivation (0: the class's own type; k: its
    /// k-th copy), <paramref name="self"/>, in one half. A class that inherits one method-name from two superclasses whose prototypes differ declares its own method of that
    /// name, which conforms to each (§2002:11.2.2 SR7 and its NOTE: B's M returns X, C's returns Y, A's override returns a Z that inherits both; §2002:11.6.2 SR9, which
    /// <c>OoConformance.ValidateMultipleInheritance</c> asks). C# gives the type one slot of that name, rooted in the method the emitted derivation reaches first, so a class
    /// interface the type lists (<see cref="ClassInterfacesListedAt"/>, with every carried class's interface it extends) whose member returns another root's type
    /// (<see cref="OoMethodSymbol.OverriddenRoot"/>, as <c>InterfaceUnitEmitter.EmitClassInterfaces</c> declares it) has no implicit implementation: the type would not load. Each such member is
    /// implemented explicitly here, with the member's own signature; its body calls the method a call on <c>this</c> names in the type
    /// (<see cref="OoClassSymbol.SelfCallReach"/>), whose dispatch runs the object's override (§2023:8.4.3.8.4 GR1), and casts the result to the member's type, which SR9's
    /// conformance makes an upcast at run time. An adapter is no COBOL method (§2023:6.2 "Anchoring").</summary>
    public ImmutableArray<EmitMember> ClassInterfaceAdapters(EmitBuilder b, OoClassSymbol stack, int position, ModuleType self, bool factory)
    {
        var adapters = ImmutableArray.CreateBuilder<EmitMember>();
        var seen = new HashSet<(ClrTypeName, MethodSlotKey)>();
        foreach (var carried in ClassInterfacesListedAt(stack, position).SelectMany(c => c.Lineage().Where(a => ReferenceEquals(a, c) || a.IsCarried)))
        {
            ClrTypeName iface = factory ? NamingConvention.FactoryInterfaceName(carried.ClrName) : NamingConvention.ClassInterfaceName(carried.ClrName);
            var declared = new HashSet<MethodSlotKey>();
            foreach (var member in carried.Lineage().SelectMany(c => factory ? c.FactoryMethods : c.Methods))
            {
                // of the methods of one CLR member the first in lineage order is the interface's, as EmitClassInterfaces declares it
                if (!declared.Add(member.Slot) || member.Standard is not StandardMethod.None || !seen.Add((iface, member.Slot))) continue;
                var typed = member.OverriddenRoot;
                if (stack.SelfCallReach(position, member.Slot) is not { } slot || SlotRoot(stack, slot) is not { Standard: StandardMethod.None } root
                    || EmitTypeText.Same(OoSignatureNodes.ReturnTypeOf(root), OoSignatureNodes.ReturnTypeOf(typed))) continue;
                var parameters = OoSignatureNodes.Parameters(b, member, null);
                var (returns, nullability) = OoSignatureNodes.Return(typed);
                var call = modules.Linked(b, b.Call(OoSignatureNodes.MethodRefOf(DerivationFrame.DeclaringTypeOf(stack, slot), slot.ClrName, slot), b.Load(b.ThisAt(self)), ForwardingNodes.PassThrough(b, parameters)), slot.DisplayName);
                adapters.Add(b.Stamp(new MethodDecl(member.ClrName, parameters, returns, nullability, false, Visibility.Private, ForwardingNodes.ForwardingBody(b, call, returns, cast: true), [],
                    CarrierTypes.OfModuleClass(iface))));
            }
        }
        return adapters.ToImmutable();
    }

    /// <summary>The classes whose class interfaces the type at <paramref name="position"/> of <paramref name="stack"/>'s emitted derivation lists: at 0 the class's own when
    /// it is carried, and at every position the copies implemented there (<see cref="OoClassSymbol.CopiesImplementedAt"/>).</summary>
    private static IEnumerable<OoClassSymbol> ClassInterfacesListedAt(OoClassSymbol stack, int position) =>
        position == 0 && stack.IsCarried ? stack.CopiesImplementedAt(0).Prepend(stack) : stack.CopiesImplementedAt(position);

    /// <summary>The root of the C# override chain of <paramref name="m"/>, a method of <paramref name="stack"/>'s emitted derivation: the method each override's base call
    /// reaches (<see cref="DerivationFrame.Overrides"/>' rule: in a copy whenever a base call there reaches one, in a class's own type when the method overrides), until one overrides
    /// nothing. C# implements an interface member through that root's signature.</summary>
    private static OoMethodSymbol SlotRoot(OoClassSymbol stack, OoMethodSymbol m)
    {
        var host = stack;
        while (m.Standard is StandardMethod.None)
        {
            (host, int at) = host.DefinitionSite(m.Owner);
            if ((at > 0 || m.OverrideOf is not null ? host.BaseCallReach(at, m.Slot) : null) is not { } below) break;
            m = below;
        }
        return m;
    }
}
