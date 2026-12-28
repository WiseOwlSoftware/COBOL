// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// Which C# method a call of a COBOL method names, and how a SUPER call reaches it (ISO §2023:8.4.3.8.4; §2023:9.3.6): the one place that answers it for a statement
/// of a program or method and for the members a class's type declares of its own, read from the derivation the type being rendered stands in
/// (<see cref="ElementEmissionScope.Derivation"/>).
/// </summary>
internal sealed class MethodCallNodes(EmitContext ctx, OtherModules modules)
{
    /// <summary>The C# method an INVOKE calls, as the type that declares it states it (C# member lookup from the receiver's type): the method of the interface that presents
    /// it for a reference described with an interface-name (<see cref="BoundInvoke.ReceiverInterface"/>); for a class that crosses as its C# interface, that of the class whose
    /// interface declares the method (<see cref="OoClassSymbol.InterfacePresenting"/>), typed by the root of its override chain (<c>InterfaceUnitEmitter.EmitClassInterfaces</c>); the runtime's <c>BASE</c> or <c>__FACTORY_BASE</c> for a method of
    /// the standard class BASE (§2023:16.2); for SELF, the method a call on <c>this</c> finds in the definition being rendered (<see cref="OoClassSymbol.SelfCallReach"/>: a
    /// copy renders no method an earlier class of the emitted base's lineage defines); the type of the derivation that renders the method's owner, of the class it was resolved
    /// in (<see cref="BoundInvoke.ReceiverClass"/>) or, for SUPER, of the class being rendered; and otherwise the type of the method's owner (<see cref="OoMethodSymbol.ProfileOwnerClrName"/>:
    /// an accessor's class).</summary>
    public MethodRef InvokedMethod(BoundInvoke inv, OoMethodSymbol m, Place? receiver)
    {
        string name = m.ClrName;
        if (inv.ReceiverInterface is { } through) return OoSignatureNodes.MethodRefOf(CarrierTypes.OfClass(through.Presenting(m).ClrName), name, m);
        if (receiver?.Item.Pic?.ObjectRef is { IsClrInterface: true }) return OoSignatureNodes.MethodRefOf(ClassInterfaceOf(inv, m), name, m, typed: m.OverriddenRoot);
        if (m.Standard is not StandardMethod.None) return OoSignatureNodes.MethodRefOf(m.IsFactory ? RuntimeRefs.Types.__FACTORY_BASE : RuntimeRefs.Types.BASE, name, m);
        if (inv.ReceiverClass is { } resolvedIn) return OoSignatureNodes.MethodRefOf(DerivationFrame.DeclaringTypeOf(resolvedIn, m), name, m);
        if (ctx.Element.Derivation is { } f && m.Owner is not null)
        {
            if (inv.Form is InvokeForm.Self && f.Stack.SelfCallReach(f.Position, m.Slot) is { } found)
                return OoSignatureNodes.MethodRefOf(DerivationFrame.DeclaringTypeOf(f.Stack, found), name, found);
            if (inv.Form is InvokeForm.Self or InvokeForm.Super or InvokeForm.SuperOf) return OoSignatureNodes.MethodRefOf(DerivationFrame.DeclaringTypeOf(f.Stack, m), name, m);
        }
        return OoSignatureNodes.MethodRefOf(CarrierTypes.OfClass(m.ProfileOwnerClrName), name, m);
    }

    /// <summary>A SELF call as a node (§2023:8.4.3.8.4 GR1/GR2), of the method <paramref name="m"/>, made in the type being rendered, <paramref name="self"/>: on <c>this</c>, whose
    /// dispatch runs the object's override. In a copy the method can stand above the caller alone, because copies stack in lineage order and the class a diamond shares may come
    /// before a class that inherits it (§2002:11.2.3 GR4); every object of the derivation is of the type that declares it, so <c>this</c> is converted to that type.</summary>
    public Call SelfCall(EmitBuilder b, ModuleType self, BoundInvoke inv, OoMethodSymbol m, ImmutableArray<EmitExpr> args)
    {
        var method = InvokedMethod(inv, m, null);
        EmitExpr receiver = b.Load(b.ThisAt(self));
        if (m.Standard is StandardMethod.None && ctx.Element.Derivation is { Position: > 0 } f && f.Stack.SelfCallReach(f.Position, m.Slot) is null)
            receiver = b.Convert(receiver, method.DeclaringType, ConversionKind.Reference, isImplicit: false);
        return b.Call(method, receiver, args);
    }

    /// <summary>The class interface that declares the C# member which <paramref name="inv"/>, an invocation through a reference typed by one, names for <paramref name="m"/>.</summary>
    public static EmitType ClassInterfaceOf(BoundInvoke inv, OoMethodSymbol m)
    {
        var described = inv.ReceiverClass ?? throw new InvalidOperationException($"MethodCallNodes: the invocation of '{m.Name}' through a class interface states no class of the receiver");
        var declaring = described.InterfacePresenting(m.Slot).ClrName;
        return CarrierTypes.OfClass(m.IsFactory ? NamingConvention.FactoryInterfaceName(declaring) : NamingConvention.ClassInterfaceName(declaring));
    }

    /// <summary>The receiver <paramref name="reference"/> of <paramref name="inv"/>, an invocation through identifier-1, as the type that declares <paramref name="method"/>: a reference typed by a
    /// class interface is converted to that of the class whose interface declares the method, which the object implements too (<c>InterfaceUnitEmitter.EmitClassInterfaces</c>); any other
    /// reference is of a type that has the method, its own or inherited.</summary>
    public static EmitExpr ReceiverOf(EmitBuilder b, BoundInvoke inv, EmitExpr reference, MethodRef method) =>
        inv.ReceiverInterface is null && inv.Receiver?.Item.Pic?.ObjectRef is { IsClrInterface: true } ? ObjectNodes.ReferenceAs(b, reference, method.DeclaringType, cast: false) : reference;

    /// <summary>A SUPER call as a node (§2023:8.4.3.8.4 GR3/GR4), of the method <paramref name="method"/> the selected definition <paramref name="selected"/> overrides or is, made in
    /// the type being rendered, <paramref name="self"/>: through the virtual SUPER entry of the class whose definitions the type renders when <paramref name="entry"/> (an
    /// unqualified SUPER) and the class has one; else a non-virtual base call when the emitted derivation reaches the selected method below the type, naming the type that
    /// defines it; else the selected method's SUPER target in the type that defines it, reached directly.</summary>
    public Call SuperCall(EmitBuilder b, ModuleType self, OoMethodSymbol? selected, MethodRef method, bool entry, params ImmutableArray<EmitExpr> args)
    {
        MethodRef Named(EmitType type, string name) => method with { DeclaringType = type, Name = name, Role = MethodRole.Ordinary };
        if (entry && selected is not null && ctx.Element.Derivation is { } f && f.Rendered.SuperEntries.Contains((selected.RosterKey, selected.IsFactory)))
            return b.Call(Named(self, NamingConvention.SuperEntryName(f.Rendered, selected.ClrName)), b.Load(b.ThisAt(self)), args);
        if (selected is null || ctx.Element.Derivation is not { } frame || frame.Stack.SuperCallReaches(frame.Position, selected))
        {
            // the base call names the method of the type that defines what it reaches: the selected definition's (DeclaringTypeOf), or the declaring runtime type's
            return modules.Linked(b, b.BaseCall(self, selected is null || ctx.Element.Derivation is not { } at ? method : method with { DeclaringType = DerivationFrame.DeclaringTypeOf(at.Stack, selected) }, args),
                selected?.DisplayName ?? method.Name);
        }
        return SuperTargetCall(b, self, frame.Stack, selected, method, args);
    }

    /// <summary>The call of <paramref name="selected"/>'s SUPER target on <c>this</c>, an object of <paramref name="stack"/>, in the type of its derivation that defines the method.</summary>
    private Call SuperTargetCall(EmitBuilder b, ModuleType self, OoClassSymbol stack, OoMethodSymbol selected, MethodRef method, ImmutableArray<EmitExpr> args)
    {
        var (host, hostPosition) = stack.DefinitionSite(selected.Owner);
        if (host.Origin is OoSymbolOrigin.Source && !host.SuperTargets.Contains((hostPosition, selected)))
            throw new InvalidOperationException($"MethodCallNodes: SUPER selects '{selected.Owner.Name}'.'{selected.Name}', which no base call "
                + $"of '{stack.Name}' reaches and no SUPER target renders (OoClassTable.ResolveSuperCalls)");
        var hostType = CarrierTypes.OfClass(DerivationFrame.TypeName(host, hostPosition, selected.IsFactory));
        return modules.Linked(b, b.Call(method with { DeclaringType = hostType, Name = NamingConvention.SuperTargetName(selected.Owner, selected.ClrName), Role = MethodRole.Ordinary },
            b.Convert(b.Load(b.ThisAt(self)), hostType, ConversionKind.Reference, isImplicit: false), args), selected.DisplayName);
    }
}
