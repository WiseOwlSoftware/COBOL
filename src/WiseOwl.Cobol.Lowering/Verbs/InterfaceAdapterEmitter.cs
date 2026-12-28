// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The explicit interface implementations of a class's types (ISO §2023:9.3.8.2.3 5a/5c2; §2002:11.2.2 SR7): a returning item may conform to an interface's prototype without being
/// of its type, which C# implements by no public method, so the type states an adapter that calls the method and casts its result. An adapter is no COBOL method.
/// </summary>
internal sealed class InterfaceAdapterEmitter(IReadOnlyList<AdapterPair> adapters, OtherModules modules)
{
    private readonly ILookup<(OoClassSymbol, bool), AdapterPair> _adapters = adapters.ToLookup(static a => (a.Class, a.Factory));

    /// <summary>The adapters (<see cref="AdapterPair"/>) of the IMPLEMENTS clause of <paramref name="listing"/>'s object or factory half, in the type <paramref name="self"/> of
    /// <paramref name="stack"/>'s derivation: each implements the prototype explicitly with the prototype's signature (an adapter is no COBOL method, §2023:6.2 "Anchoring") and
    /// returns the implementing method's result cast to the prototype's type, which rule 5 c) 2. makes an upcast and rule 5 a) an interface-typed value returned as the universal
    /// class, which C# converts only by a cast.</summary>
    public ImmutableArray<EmitMember> Adapters(EmitBuilder b, OoClassSymbol stack, ModuleType self, OoClassSymbol listing, bool factory) =>
        [.. _adapters[(listing, factory)].Select(a =>
        {
            var parameters = OoSignatureNodes.Parameters(b, a.Proto, null);
            var (returns, nullability) = OoSignatureNodes.Return(a.Proto);
            // a method of the standard class BASE, and a prototype of its interfaces, takes no invocation (OoMethodSymbol.TakesInvocation), while the other method of the pair may take one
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

    /// <summary>The class-interface adapters of the type at <paramref name="position"/> of <paramref name="stack"/>'s emitted derivation (0: the class's own type; k: its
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
        if (!stack.InheritsSeveral) return [];   // one root for each member
        var apart = MembersApart(stack, position);
        if (apart.Count == 0) return [];
        var adapters = ImmutableArray.CreateBuilder<EmitMember>();
        var seen = new HashSet<(ClrTypeName, MethodSlotKey)>();
        foreach (var carried in ClassInterfacesListedAt(stack, position).SelectMany(c => c.Lineage().Where(a => ReferenceEquals(a, c) || a.IsCarried)))
        {
            ClrTypeName iface = factory ? NamingConvention.FactoryInterfaceName(carried.ClrName) : NamingConvention.ClassInterfaceName(carried.ClrName);
            var declared = new HashSet<MethodSlotKey>();
            foreach (var member in carried.Lineage().SelectMany(c => factory ? c.FactoryMethods : c.Methods))
            {
                // of the methods of one CLR member the first in lineage order is the interface's, as EmitClassInterfaces declares it
                if (!apart.TryGetValue(member.Slot, out var reached) || !declared.Add(member.Slot) || !carried.InterfaceDeclares(member.Slot) || member.Standard is not StandardMethod.None || !seen.Add((iface, member.Slot))) continue;
                var typed = member.OverriddenRoot;
                if (EmitTypeText.Same(OoSignatureNodes.ReturnTypeOf(reached.Root), OoSignatureNodes.ReturnTypeOf(typed))) continue;
                var slot = reached.Called;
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

    /// <summary>The CLR members the type at <paramref name="position"/> of <paramref name="stack"/>'s emitted derivation has with the type of one root where a method of the lineage has
    /// another root's type, each with the method a call on <c>this</c> names there and the root of its C# override chain: the method each override's base call reaches
    /// (<see cref="DerivationFrame.Overrides"/>' rule: in a copy whenever a base call there reaches one, in a class's own type when the method overrides), until one overrides nothing.
    /// C# implements an interface member through that root's signature. One walk down the derivation answers for every member. A member of the standard class BASE is none of them.</summary>
    private Dictionary<MethodSlotKey, (OoMethodSymbol Called, OoMethodSymbol Root)> MembersApart(OoClassSymbol stack, int position)
    {
        var apart = new Dictionary<MethodSlotKey, (OoMethodSymbol Called, OoMethodSymbol Root)>();
        foreach (var (slot, returned) in SlotsOfSeveralTypes(stack))
        {
            if (stack.Rendered(position, slot) is not { } called) continue;
            var root = called;
            while (root.Method.Standard is StandardMethod.None && (root.Position > 0 || root.Method.OverrideOf is not null)
                   && root.Host.Rendered(root.Position + 1, slot) is { } below) root = below;
            if (root.Method.Standard is not StandardMethod.None) continue;
            var there = ReturnTypeOf(root.Method);
            if (returned.Exists(type => !EmitTypeText.Same(there, type))) apart.Add(slot, (called.Method, root.Method));
        }
        return apart;
    }

    /// <summary>The CLR members of <paramref name="stack"/>'s lineage whose methods, and the roots of whose override chains, do not all return one type, each with the types the roots
    /// return: the only ones that can be apart at a position of its derivation. Found once for all positions.</summary>
    private IReadOnlyList<(MethodSlotKey Slot, List<EmitType> Returned)> SlotsOfSeveralTypes(OoClassSymbol stack)
    {
        if (_severalTypes.TryGetValue(stack, out var known)) return known;
        var first = new Dictionary<MethodSlotKey, EmitType>();
        var several = new Dictionary<MethodSlotKey, List<EmitType>>();
        foreach (var m in Methods())
        {
            var (own, root) = (ReturnTypeOf(m), ReturnTypeOf(m.OverriddenRoot));
            if (!first.TryAdd(m.Slot, own) && !EmitTypeText.Same(first[m.Slot], own) || !EmitTypeText.Same(first[m.Slot], root)) several.TryAdd(m.Slot, []);
        }
        if (several.Count > 0)
            foreach (var m in Methods())
                if (m.Standard is StandardMethod.None && several.TryGetValue(m.Slot, out var returned)) returned.Add(ReturnTypeOf(m.OverriddenRoot));
        return _severalTypes[stack] = [.. several.Select(s => (s.Key, s.Value))];

        IEnumerable<OoMethodSymbol> Methods() => stack.Lineage().SelectMany(c => c.Methods.Concat(c.FactoryMethods));
    }
    private readonly Dictionary<OoClassSymbol, IReadOnlyList<(MethodSlotKey Slot, List<EmitType> Returned)>> _severalTypes = new(ReferenceEqualityComparer.Instance);

    private EmitType ReturnTypeOf(OoMethodSymbol m) => _returnTypes.TryGetValue(m, out var known) ? known : _returnTypes[m] = OoSignatureNodes.ReturnTypeOf(m);
    private readonly Dictionary<OoMethodSymbol, EmitType> _returnTypes = new(ReferenceEqualityComparer.Instance);
}
