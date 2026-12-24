// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE CLASS HALVES' OWN MEMBERS AS NODES (kb/Work PB7251 wave D; ISO §2023:9.3, the class's object and factory; OO deep-dive D1-D11): what each emitted type of a class's
/// derivation states besides its data and its methods' bodies. The class's edition (<c>__Edition</c>, kb/Work PB7676), the run-time class relation (<c>__FactoryClassType</c>, <c>__InstanceClassType</c>, §2023:9.3.6 match rule 3 d)
/// 4./5.), FactoryObject's class (<c>__FactoryOfClass</c>, §2023:16.2.2.2 GR1), the factory singleton (<c>__Instance</c>, §2023:9.3.14.2), New's creation step (<c>__Create</c>,
/// §2023:16.2.1.2 GR1), the adoption of method WORKING-STORAGE into the run unit (<c>__AdoptRunUnitStorage</c>, §2023:14.6.2.3.2, §2023:14.6.11), the covariant-return adapters
/// (§2023:9.3.8.2.3 5a/5c2), the SUPER entries and targets (§2023:8.4.3.8.4 GR3/GR4) and each method's slot (D7). Every member that forwards to another passes its parameters
/// through by the one method ABI (<see cref="OoSignatureNodes"/>).
/// </summary>
internal sealed partial class OoEmitter
{
    /// <summary>The getter of the factory singleton <c>F.__Instance</c> (§2023:9.3.14.2) of the factory class named <paramref name="factoryClr"/>: the runtime's
    /// <c>__FACTORY_BASE.__Instance</c> for the standard class BASE's factory (§2023:16.1, a type the runtime declares, as <see cref="ClassNamed"/> names it), else the
    /// module's factory class's.</summary>
    private static MethodRef FactoryInstanceGetter(string factoryClr) =>
        ClassNamed(factoryClr) is ModuleType factory ? new(factory, "get_" + NamingConvention.FactoryInstanceField, [], factory, true, 0, MethodRole.Getter, [], false)
        : factoryClr == OoStandardClasses.BaseFactoryClrName ? RuntimeRefs.__FACTORY_BASE.get___Instance
        : throw new InvalidOperationException($"OoEmitter: '{factoryClr}' names no factory class");

    /// <summary>The instance half's override of <c>CobolObject.__FactoryClassType</c>: the factory half's type (§2023:9.3.6 match rule 3 d) 5.).</summary>
    private static PropertyDecl FactoryClassTypeOverride(EmitBuilder b, string factoryClr) =>
        b.Stamp(new PropertyDecl("__FactoryClassType", RuntimeRefs.Types.Type, Nullability.Nullable, false, Visibility.Protected, b.Block(b.Return(b.TypeOf(new ModuleType(factoryClr))))))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.CobolObject.get___FactoryClassType };

    /// <summary>The factory half's override of <c>CobolObject.__InstanceClassType</c>: the instance half's type (§2023:9.3.6 match rule 3 d) 4.).</summary>
    private static PropertyDecl InstanceClassTypeOverride(EmitBuilder b, string instanceClr) =>
        b.Stamp(new PropertyDecl("__InstanceClassType", RuntimeRefs.Types.Type, Nullability.Nullable, false, Visibility.Protected, b.Block(b.Return(b.TypeOf(new ModuleType(instanceClr))))))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.CobolObject.get___InstanceClassType };

    /// <summary>Either half's override of <c>CobolObject.__Edition</c>: the ISO edition <paramref name="edition"/> this class was compiled for (the year
    /// <c>DialectBehaviors.IsActive</c> takes). The run time asks it of the object a method is invoked on where the edition decides what the class's own dispatch would — the
    /// standard class BASE's New and FactoryObject bind by name in COBOL-2002 (§2002:9.3.5) and only on a match from COBOL-2014 (§2023:9.3.6), exactly as this class's emitted
    /// <c>__CobolInvoke</c> arms do by <c>DialectBehavior.MethodResolutionBySignatureMatch</c> (kb/Work PB7676).</summary>
    private static PropertyDecl EditionOverride(EmitBuilder b, int edition) =>
        b.Stamp(new PropertyDecl("__Edition", EditionType, Nullability.Oblivious, false, Visibility.Protected, b.Block(b.Return(b.Constant(EditionType, edition)))))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.CobolObject.get___Edition };

    private static readonly PrimitiveType EditionType = new(Primitive.Int32);

    /// <summary>The instance half's override of <c>BASE.__FactoryOfClass</c> (FactoryObject, §2023:16.2.2.2 GR1: it "determines the class of the object"): the class's factory
    /// singleton, so the most derived override is the runtime class's factory.</summary>
    private static PropertyDecl FactoryOfClassOverride(EmitBuilder b, string factoryClr)
    {
        return b.Stamp(new PropertyDecl("__FactoryOfClass", RuntimeRefs.Types.__FACTORY_BASE, Nullability.Oblivious, false, Visibility.Protected,
                b.Block(b.Return(b.Convert(b.Call(FactoryInstanceGetter(factoryClr), null), RuntimeRefs.Types.__FACTORY_BASE, ConversionKind.Reference, isImplicit: true)))))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.BASE.get___FactoryOfClass };
    }

    /// <summary>The factory half's singleton accessor (§2023:9.3.14.2: the factory object is "created before it is first referenced by a run unit" and "deleted after it is last
    /// referenced by a run unit"): the CURRENT RUN UNIT's, created on first reference (<c>RunUnit.FactoryObject</c>), never a process-lifetime static. A factory with any
    /// superclass hides that superclass's accessor (a COBOL class's, or the runtime <c>__FACTORY_BASE</c>'s, which declares the same singleton).</summary>
    private static PropertyDecl FactoryInstance(EmitBuilder b, string factoryClr, bool hides)
    {
        var factory = new ModuleType(factoryClr);
        return b.Stamp(new PropertyDecl(NamingConvention.FactoryInstanceField, factory, Nullability.Oblivious, true, Visibility.Public,
                b.Block(b.Return(b.Call(new MethodInstance(RuntimeRefs.RunUnit.FactoryObject, [factory]), b.Call(RuntimeRefs.RunUnit.get_Current, null))))))
            with { HidesInherited = hides };
    }

    /// <summary>New's creation step (§2023:16.2.1.2 GR1): the factory half's covariant override of <c>__Create</c>, <c>new C()</c>, so New invoked on a subclass's factory, or
    /// through SELF in an inherited factory method, creates the RUNTIME factory's class. It overrides the <c>__Create</c> of the factory its class's emitted base renders
    /// (<paramref name="baseFactory"/>, creating <paramref name="baseInstance"/>), the runtime <c>__FACTORY_BASE</c>'s for a class that derives from BASE; the copies stacked
    /// between declare none.</summary>
    private static MethodDecl CreateOverride(EmitBuilder b, string instanceClr, EmitType baseFactory, EmitType baseInstance)
    {
        var instance = new ModuleType(instanceClr);
        MethodRef overridden = baseFactory is RuntimeType ? RuntimeRefs.__FACTORY_BASE.__Create : new MethodRef(baseFactory, "__Create", [], baseInstance, false, 0);
        return b.Stamp(new MethodDecl("__Create", [], instance, Nullability.Oblivious, false, Visibility.Protected, b.Block(b.Return(b.New(new CtorRef(instance, [])))), []))
            with { Slot = MethodSlot.Override, Overridden = overridden };
    }

    /// <summary>The factory half's adoption of its class's method WORKING-STORAGE (OO deep-dive D3: static data) into the run unit that creates it, reset at its start
    /// (§2023:14.6.2.3.2 case 1) and released at its termination (§2023:14.6.11 3/4/6): the base's adoption first (<paramref name="baseAdoption"/>, the nearest factory below
    /// that declares one, so every class on the chain adopts its own), then each of <paramref name="resetOwners"/>' <c>__ResetStatics</c>.</summary>
    private static MethodDecl AdoptRunUnitStorageOverride(EmitBuilder b, string factoryClr, MethodRef baseAdoption, IReadOnlyList<string> resetOwners)
    {
        var runUnit = b.Stamp(new ParameterDecl("runUnit", RuntimeRefs.Types.RunUnit, Nullability.Oblivious, null));
        EmitExpr RunUnitArg() => b.Load(b.ParamAt(0, runUnit.Name, runUnit.Type));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.Do(b.BaseCall(new ModuleType(factoryClr), baseAdoption, RunUnitArg())));
        foreach (string owner in resetOwners)
            body.Add(b.Do(b.Call(RuntimeRefs.RunUnit.AdoptStaticStorage, RunUnitArg(),
                b.MethodGroup(new MethodRef(new ModuleType(owner), "__ResetStatics", [], OoSignatureNodes.Void, true, 0), RuntimeRefs.Types.Action))));
        return b.Stamp(new MethodDecl("__AdoptRunUnitStorage", [runUnit], OoSignatureNodes.Void, Nullability.Oblivious, false, Visibility.Protected, b.Block(body.ToImmutable()), []))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.CobolObject.__AdoptRunUnitStorage };
    }

    /// <summary>The C# return type of <paramref name="m"/> as the method ABI states it, its nullability set apart (<see cref="OoSignatureNodes.Return"/>).</summary>
    private static EmitType ReturnTypeOf(OoMethodSymbol m) => OoSignatureNodes.Return(m).Type;

    /// <summary>The parameter types of <paramref name="m"/>'s C# method (<see cref="OoSignatureNodes.Parameters"/>).</summary>
    private static ImmutableArray<EmitType> ParameterTypesOf(OoMethodSymbol m)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        return [.. OoSignatureNodes.Parameters(b, m, null).Select(p => p.Type)];
    }

    /// <summary>Each parameter of a method declared with <paramref name="parameters"/>, read as the argument of the method it forwards to.</summary>
    private static ImmutableArray<EmitExpr> PassThrough(EmitBuilder b, ImmutableArray<ParameterDecl> parameters) =>
        [.. parameters.Select((p, i) => (EmitExpr)b.Load(b.ParamAt(i, p.Name, p.Type)))];

    /// <summary>The arguments of a call that forwards to one method: <see cref="PassThrough"/>, with no invocation, because the method is already bound.</summary>
    private static ImmutableArray<EmitExpr> PassBound(EmitBuilder b, OoMethodSymbol m, ImmutableArray<ParameterDecl> parameters) =>
        m.TakesInvocation ? PassThrough(b, parameters).SetItem(parameters.Length - 1, NoInvocation(b)) : PassThrough(b, parameters);

    /// <summary>The invocation argument of a call whose method is already bound.</summary>
    private static EmitExpr NoInvocation(EmitBuilder b) => b.Constant(new NullableType(RuntimeRefs.Types.MethodInvocation), null);

    /// <summary>⛔ THE OBJECT'S SEARCH (§2023:9.3.6): which of <paramref name="methods"/>, the class's methods of one name in the order it inspects them, the invocation
    /// <paramref name="invocation"/> binds, by its position. No method raises EC-OO-METHOD.</summary>
    private Call Selected(EmitBuilder b, IReadOnlyList<OoMethodSymbol> methods, EmitExpr invocation)
    {
        // An ACTIVE-CLASS returning item has one description in every method of the name, so it decides nothing.
        var returning = methods.All(m => m.ReturningVaries && m.Binding!.ReturningDescription is { ObjectKind: not ObjectReferenceKind.ActiveClass })
            ? resolution.Returning(b, methods.Select(m => m.Binding!.ReturningDescription!)) : b.Constant(new NullableType(new ArrayType(RuntimeRefs.Types.ActivationDescription)), null);
        return b.Call(RuntimeRefs.MethodInvocation.Select, null, invocation, b.Constant(Str, methods[0].DisplayName),
            b.Constant(Str, string.Concat(methods.Select(m => m.ParameterKinds))), b.Constant(Int, methods.Count), returning);
    }

    /// <summary>Whether the CLR member of <paramref name="m"/> asks the invocation it is handed: a method of a class compiled for COBOL-2002 is bound by its name (§2002:9.3.5).</summary>
    private bool AsksInvocation(OoMethodSymbol m) =>
        m.TakesInvocation && DialectBehaviors.IsActive(DialectBehavior.MethodResolutionBySignatureMatch, Ctx.Data.DialectLevel);

    /// <summary>The first statement of a member that presents the one method <paramref name="m"/>, or none: the invocation is asked whether it matches it.</summary>
    private ImmutableArray<EmitStmt> Matched(EmitBuilder b, OoMethodSymbol m, Func<EmitExpr> invocation) =>
        AsksInvocation(m) ? [b.Commented(b.Do(Selected(b, [m], invocation())), "§2023:9.3.6 — the method the class of the object binds")] : [];

    /// <summary>The read of the invocation parameter of a member declared with <paramref name="parameters"/>.</summary>
    private static EmitExpr InvocationOf(EmitBuilder b, ImmutableArray<ParameterDecl> parameters) =>
        b.Load(b.ParamAt(parameters.Length - 1, parameters[^1].Name, new NullableType(parameters[^1].Type)));

    /// <summary>The emitted type of <paramref name="stack"/>'s derivation that declares <paramref name="m"/>'s C# method: the runtime's <c>BASE</c> or <c>__FACTORY_BASE</c> for a
    /// method of the standard class BASE (§2023:16.2), else the type that renders its owner's definitions (<see cref="OoClassSymbol.DefinitionSite"/>).</summary>
    private static EmitType DeclaringTypeOf(OoClassSymbol stack, OoMethodSymbol m)
    {
        if (m.Standard is not StandardMethod.None) return m.IsFactory ? RuntimeRefs.Types.__FACTORY_BASE : RuntimeRefs.Types.BASE;
        var (host, position) = stack.DefinitionSite(m.Owner);
        return ClassNamed(DerivationTypeName(host, position, m.IsFactory));
    }

    /// <summary><paramref name="m"/>'s C# method, declared by <paramref name="declaring"/> under <paramref name="name"/> (its own name, or its SUPER target's), returning the type
    /// of <paramref name="typed"/> (by default <paramref name="m"/>; a class's C# interface types each method by the root of its override chain).</summary>
    private static MethodRef MethodRefOf(EmitType declaring, string name, OoMethodSymbol m, OoMethodSymbol? typed = null) =>
        new(declaring, name, ParameterTypesOf(m), ReturnTypeOf(typed ?? m), false, 0);

    /// <summary>The slot of <paramref name="m"/>'s C# method in the type being rendered (D7's total modifier table): virtual by default (§2023:9.3.6 runtime-class dispatch); an
    /// override (<see cref="Overrides"/>) overrides the method a base call there reaches, sealed when it is FINAL and its class is not already sealed; a FINAL root method, or any
    /// fresh slot of a FINAL class, is direct, because a virtual member of a sealed class is CS0549. A FINAL method whose name can stand for several signatures stays
    /// overridable: a subclass's method of another signature overrides nothing (§2023:11.7.3 SR3) and shares the CLR member, which the subclass overrides to select between them.
    /// COBOL never expresses hiding (§2023:11.7.3 SR4a), so the table is total.</summary>
    private (MethodSlot Slot, MethodRef? Overridden) SlotOf(OoMethodSymbol m)
    {
        if (Overrides(m))
        {
            var f = _frame ?? throw new InvalidOperationException($"OoEmitter: '{m.Name}' overrides outside a class's derivation");
            var reached = f.Stack.BaseCallReach(f.Position, m.RosterKey, m.IsFactory)
                ?? throw new InvalidOperationException($"OoEmitter: '{m.Owner.Name}'.'{m.Name}' is an override that no base call of '{f.Stack.Name}' reaches (OoClassTable binds OVERRIDE to a method below)");
            return (m.IsFinal && !m.Owner.IsFinal && !m.TakesInvocation ? MethodSlot.SealedOverride : MethodSlot.Override, MethodRefOf(DeclaringTypeOf(f.Stack, reached), reached.ClrName, reached));
        }
        return (m.Owner.IsFinal || m.IsFinal && !m.TakesInvocation ? MethodSlot.Direct : MethodSlot.Virtual, null);
    }

    /// <summary>The value <paramref name="call"/> returns, converted to <paramref name="to"/> where the two types differ: by a cast when the source states one
    /// (<paramref name="cast"/>: an interface-typed value returned as the universal type, §2023:9.3.8.2.3 5a), else implicitly (a class to its base).</summary>
    private static EmitExpr Returned(EmitBuilder b, EmitExpr call, EmitType to, bool cast) =>
        cast ? b.Convert(call, to, ConversionKind.Reference)
        : EmitTypeText.Same(call.Type, to) ? call
        : b.Convert(call, to, ConversionKind.Reference, isImplicit: true);

    /// <summary>A body that returns what <paramref name="call"/> returns (converted by <see cref="Returned"/>), or runs it for a method of no result.</summary>
    private static Block ForwardingBody(EmitBuilder b, EmitExpr call, EmitType returns, bool cast) =>
        EmitTypeText.Is(returns, Primitive.Void) ? b.Block(b.Do(call)) : b.Block(b.Return(Returned(b, call, returns, cast)));

    /// <summary>⛔ A SUPER call as a node (§2023:8.4.3.8.4 GR3/GR4), of the method <paramref name="method"/> the selected definition <paramref name="selected"/> overrides or is, made in
    /// the type being rendered, <paramref name="self"/>: through the virtual SUPER ENTRY of the class whose definitions the type renders when <paramref name="entry"/> (an
    /// unqualified SUPER) and the class has one; else a non-virtual base call when the emitted derivation reaches the selected method below the type, naming the type that
    /// defines it; else the selected method's SUPER TARGET in the type that defines it, reached directly.</summary>
    private Call SuperCall(EmitBuilder b, ModuleType self, OoMethodSymbol? selected, MethodRef method, bool entry, params ImmutableArray<EmitExpr> args)
    {
        MethodRef Named(EmitType type, string name) => method with { DeclaringType = type, Name = name, Role = MethodRole.Ordinary };
        if (entry && selected is not null && _frame is { } f && f.Rendered.SuperEntries.Contains((selected.RosterKey, selected.IsFactory)))
            return b.Call(Named(self, NamingConvention.SuperEntryName(f.Rendered, selected.ClrName)), b.Load(b.ThisAt(self)), args);
        if (selected is null || _frame is not { } frame || frame.Stack.SuperCallReaches(frame.Position, selected))
        {
            // the base call names the method of the type that defines what it reaches: the selected definition's (DeclaringTypeOf), or the declaring runtime type's
            return Linked(b, b.BaseCall(self, selected is null || _frame is not { } at ? method : method with { DeclaringType = DeclaringTypeOf(at.Stack, selected) }, args),
                selected?.DisplayName ?? method.Name);
        }
        var (host, hostPosition) = frame.Stack.DefinitionSite(selected.Owner);
        if (host.Origin is OoSymbolOrigin.Source && !host.SuperTargets.Contains((hostPosition, selected)))
            throw new InvalidOperationException($"OoEmitter: SUPER selects '{selected.Owner.Name}'.'{selected.Name}', which no base call "
                + $"of '{frame.Stack.Name}' reaches and no SUPER target renders (OoClassTable.ResolveSuperCalls)");
        var hostType = ClassNamed(DerivationTypeName(host, hostPosition, selected.IsFactory));
        return Linked(b, b.Call(Named(hostType, NamingConvention.SuperTargetName(selected.Owner, selected.ClrName)),
            b.Convert(b.Load(b.ThisAt(self)), hostType, ConversionKind.Reference, isImplicit: false), args), selected.DisplayName);
    }

    /// <summary>The adapters (<see cref="AdapterPair"/>) of the IMPLEMENTS clause of <paramref name="listing"/>'s object or factory half (D-I1), in the type <paramref name="self"/> of
    /// <paramref name="stack"/>'s derivation: each implements the prototype explicitly with the prototype's signature (an adapter is no COBOL method, §2023:6.2 "Anchoring") and
    /// returns the implementing method's result cast to the prototype's type, which rule 5 c) 2. makes an upcast and rule 5 a) an interface-typed value returned as the universal
    /// class, which C# converts only by a cast.</summary>
    private ImmutableArray<EmitMember> Adapters(EmitBuilder b, OoClassSymbol stack, ModuleType self, OoClassSymbol listing, bool factory) =>
        [.. adapters.Where(a => a.Factory == factory && ReferenceEquals(a.Class, listing)).Select(a =>
        {
            var parameters = OoSignatureNodes.Parameters(b, a.Proto, null);
            var (returns, nullability) = OoSignatureNodes.Return(a.Proto);
            // a method of the standard class BASE, and a prototype of its interfaces, takes no invocation (OoMethodSymbol.TakesInvocation), and what the pair's other one is may
            var arguments = (a.Proto.TakesInvocation, a.Impl.TakesInvocation) switch
            {
                (false, true) => PassThrough(b, parameters).Add(NoInvocation(b)),
                (true, false) => PassThrough(b, parameters).RemoveAt(parameters.Length - 1),
                _ => PassThrough(b, parameters),
            };
            var call = Linked(b, b.Call(MethodRefOf(DeclaringTypeOf(stack, a.Impl), a.Impl.ClrName, a.Impl), b.Load(b.ThisAt(self)), arguments), a.Impl.DisplayName);
            return (EmitMember)b.Stamp(new MethodDecl(a.Proto.ClrName, parameters, returns, nullability, false, Visibility.Private, ForwardingBody(b, call, returns, cast: true), [],
                CarrierTypes.OfInterface(a.Iface.ClrName)));
        })];

    /// <summary>⛔ THE CLASS-INTERFACE ADAPTERS of the type at <paramref name="position"/> of <paramref name="stack"/>'s emitted derivation (0: the class's own type; k: its
    /// k-th copy), <paramref name="self"/>, in one half. A class that inherits one method-name from two superclasses whose prototypes differ declares its own method of that
    /// name, which conforms to each (§2002:11.2.2 SR7 and its NOTE: B's M returns X, C's returns Y, A's override returns a Z that inherits both; §2002:11.6.2 SR9, which
    /// <c>OoConformance.ValidateMultipleInheritance</c> asks). C# gives the type one slot of that name, rooted in the method the emitted derivation reaches first, so a class
    /// interface the type lists (<see cref="ClassInterfacesListedAt"/>, with every carried class's interface it extends) whose member returns another root's type
    /// (<see cref="OoMethodSymbol.OverriddenRoot"/>, as <c>EmitClassInterfaces</c> declares it) has no implicit implementation: the type would not load. Each such member is
    /// implemented explicitly here, with the member's own signature; its body calls the method a call on <c>this</c> names in the type
    /// (<see cref="OoClassSymbol.SelfCallReach"/>), whose dispatch runs the object's override (§2023:8.4.3.8.4 GR1), and casts the result to the member's type, which SR9's
    /// conformance makes an upcast at run time. An adapter is no COBOL method (§2023:6.2 "Anchoring").</summary>
    private ImmutableArray<EmitMember> ClassInterfaceAdapters(EmitBuilder b, OoClassSymbol stack, int position, ModuleType self, bool factory)
    {
        var adapters = ImmutableArray.CreateBuilder<EmitMember>();
        var seen = new HashSet<(string, ExternalizedMethodName)>();
        foreach (var carried in ClassInterfacesListedAt(stack, position).SelectMany(c => c.Lineage().Where(a => ReferenceEquals(a, c) || a.IsCarried)))
        {
            string iface = factory ? NamingConvention.FactoryInterfaceName(carried.ClrName) : NamingConvention.ClassInterfaceName(carried.ClrName);
            var declared = new HashSet<ExternalizedMethodName>();
            foreach (var member in carried.Lineage().SelectMany(c => factory ? c.FactoryMethods : c.Methods))
            {
                // the interface's member of this name is the first in lineage order, as EmitClassInterfaces declares it
                if (!declared.Add(member.RosterKey) || member.Standard is not StandardMethod.None || !seen.Add((iface, member.RosterKey))) continue;
                var typed = member.OverriddenRoot;
                if (stack.SelfCallReach(position, member.RosterKey, factory) is not { } slot || SlotRoot(stack, slot, factory) is not { Standard: StandardMethod.None } root
                    || EmitTypeText.Same(ReturnTypeOf(root), ReturnTypeOf(typed))) continue;
                var parameters = OoSignatureNodes.Parameters(b, member, null);
                var (returns, nullability) = OoSignatureNodes.Return(typed);
                var call = Linked(b, b.Call(MethodRefOf(DeclaringTypeOf(stack, slot), slot.ClrName, slot), b.Load(b.ThisAt(self)), PassThrough(b, parameters)), slot.DisplayName);
                adapters.Add(b.Stamp(new MethodDecl(member.ClrName, parameters, returns, nullability, false, Visibility.Private, ForwardingBody(b, call, returns, cast: true), [],
                    new ModuleType(iface))));
            }
        }
        return adapters.ToImmutable();
    }

    /// <summary>The classes whose class interfaces the type at <paramref name="position"/> of <paramref name="stack"/>'s emitted derivation lists: at 0 the class's own when
    /// it is carried, and at every position the copies implemented there (<see cref="OoClassSymbol.CopiesImplementedAt"/>).</summary>
    private static IEnumerable<OoClassSymbol> ClassInterfacesListedAt(OoClassSymbol stack, int position) =>
        position == 0 && stack.IsCarried ? stack.CopiesImplementedAt(0).Prepend(stack) : stack.CopiesImplementedAt(position);

    /// <summary>The root of the C# override chain of <paramref name="m"/>, a method of <paramref name="stack"/>'s emitted derivation: the method each override's base call
    /// reaches (<see cref="Overrides"/>' rule: in a copy whenever a base call there reaches one, in a class's own type when the method overrides), until one overrides
    /// nothing. C# implements an interface member through that root's signature.</summary>
    private static OoMethodSymbol SlotRoot(OoClassSymbol stack, OoMethodSymbol m, bool factory)
    {
        var host = stack;
        while (m.Standard is StandardMethod.None)
        {
            (host, int at) = host.DefinitionSite(m.Owner);
            if ((at > 0 || m.OverrideOf is not null ? host.BaseCallReach(at, m.RosterKey, factory) : null) is not { } below) break;
            m = below;
        }
        return m;
    }

    /// <summary>⛔ THE SUPER ENTRIES of the type being rendered: the virtual entry of each unqualified SUPER search of the class whose definitions it renders
    /// (<see cref="OoClassSymbol.SuperEntries"/>), whose body selects among the methods the class's superclass has of the name, and, in a class's own type, an override of each entry
    /// of its lineage where the class, as the runtime class, answers §2023:8.4.3.8.4 GR3 otherwise (<see cref="OoClassSymbol.SuperEntryOverrides"/>). Each takes the signature of
    /// the first method the superclass has of the name and passes its parameters through, as a covariant adapter does.</summary>
    private ImmutableArray<EmitMember> SuperEntries(EmitBuilder b, ModuleType self)
    {
        if (_frame is not { } f) return [];
        var entries = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var (key, factory) in f.Rendered.SuperEntries.Where(e => e.Factory == f.Factory))
            if (f.Rendered.SuperEntryDefaults(key, factory) is { Count: > 0 } declared)
                entries.Add(SuperEntry(b, self, f.Rendered, declared[0], declared, overridden: null));
        if (f.Position == 0)
            foreach (var o in f.Stack.SuperEntryOverrides.Where(o => o.Factory == f.Factory))
                entries.Add(SuperEntry(b, self, o.Containing, o.Declared, o.Answers,
                    MethodRefOf(ClassNamed(DerivationTypeName(f.Stack.DefinitionSite(o.Containing).Stack, f.Stack.DefinitionSite(o.Containing).Position, o.Factory)),
                        NamingConvention.SuperEntryName(o.Containing, o.Declared.ClrName), o.Declared)));
        return entries.ToImmutable();
    }

    /// <summary>One SUPER entry of <paramref name="containing"/> (see <see cref="SuperEntries"/>): protected, a new virtual slot or the override of <paramref name="overridden"/>,
    /// declared with the signature of <paramref name="declared"/>, its body the object's search of <paramref name="methods"/> and the SUPER call that reaches the one it binds.</summary>
    private MethodDecl SuperEntry(EmitBuilder b, ModuleType self, OoClassSymbol containing, OoMethodSymbol declared, IReadOnlyList<OoMethodSymbol> methods, MethodRef? overridden)
    {
        var parameters = OoSignatureNodes.Parameters(b, declared, null);
        var (returns, nullability) = OoSignatureNodes.Return(declared);
        return b.Stamp(new MethodDecl(NamingConvention.SuperEntryName(containing, declared.ClrName), parameters, returns, nullability, false, Visibility.Protected,
                SelectingBody(b, self, methods, parameters, returns), []))
            with { Slot = overridden is null ? MethodSlot.Virtual : MethodSlot.Override, Overridden = overridden };
    }

    /// <summary>The body of a member that presents <paramref name="methods"/>, the methods of one name an invocation can bind on the object in the order §2023:9.3.6 inspects them: the
    /// object's search, then the call of the method it binds, reached without dispatch (<see cref="SuperCall"/>; the class's own method, by its SUPER target), its result cast to
    /// the member's type where the two differ.</summary>
    private Block SelectingBody(EmitBuilder b, ModuleType self, IReadOnlyList<OoMethodSymbol> methods, ImmutableArray<ParameterDecl> parameters, EmitType returns)
    {
        var f = _frame ?? throw new InvalidOperationException($"OoEmitter: the methods '{methods[0].Name}' are selected among outside a class's derivation");
        ImmutableArray<EmitStmt> Bound(OoMethodSymbol m)
        {
            var type = DeclaringTypeOf(f.Stack, m);
            var args = PassBound(b, m, parameters);
            var call = f.Position == 0 && ReferenceEquals(m.Owner, f.Stack)
                ? b.Call(MethodRefOf(self, NamingConvention.SuperTargetName(m.Owner, m.ClrName), m), b.Load(b.ThisAt(self)), args)
                : SuperCall(b, self, m, MethodRefOf(type, m.ClrName, m), entry: false, args);
            bool cast = m.Standard is StandardMethod.None && !EmitTypeText.Same(ReturnTypeOf(m), returns);
            return EmitTypeText.Is(returns, Primitive.Void) ? [b.Do(call), b.Return(null)] : [b.Return(Returned(b, call, returns, cast))];
        }
        if (methods.Count == 1) return b.Block([.. Matched(b, methods[0], () => InvocationOf(b, parameters)), .. Bound(methods[0])]);
        var bound = b.NewLocal("__bound", Int);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.Commented(b.LocalDecl(bound, Selected(b, methods, InvocationOf(b, parameters))), "§2023:9.3.6 — the method the class of the object binds"));
        for (int i = 1; i < methods.Count; i++)
            body.Add(b.If(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(bound)), b.Constant(Int, i)), b.Block(Bound(methods[i]))));
        body.AddRange(Bound(methods[0]));
        return b.Block(body.ToImmutable());
    }

    /// <summary>⛔ THE CLR MEMBER OF A NAME FOR WHICH THE CLASS HAS SEVERAL METHODS (<see cref="OoClassSymbol.UniversalSearches"/>), in the class's own type: every typed invocation of the
    /// name on an object of the class arrives here, whatever class or interface its receiver is described with and whenever that was compiled, and
    /// the member makes §2023:9.3.6's search. It is the first method's slot when the class declares that method, whose body stands under its SUPER target, else an override of the
    /// member the class's derivation reaches.</summary>
    private MethodDecl MethodSelector(EmitBuilder b, ModuleType self, IReadOnlyList<OoMethodSymbol> methods, MethodRecord? record)
    {
        var f = _frame ?? throw new InvalidOperationException($"OoEmitter: the methods '{methods[0].Name}' are presented outside a class's derivation");
        var first = methods[0];
        if (!first.TakesInvocation)
            throw new InvalidOperationException($"OoEmitter: '{f.Stack.Name}' has {methods.Count} methods '{first.Name}' of different signatures, and the method ABI holds that the name can "
                + "have one only (ActivationDescriptions.KindOf)");
        var parameters = OoSignatureNodes.Parameters(b, first, record);
        var (returns, nullability) = OoSignatureNodes.Return(first);
        var (slot, overridden) = ReferenceEquals(first.Owner, f.Stack) ? SlotOf(first) : (MethodSlot.Override, MethodRefOf(DeclaringTypeOf(f.Stack, first), first.ClrName, first));
        return OoSignatureNodes.WithRecord(b, b.Stamp(new MethodDecl(first.ClrName, parameters, returns, nullability, false, Visibility.Public, SelectingBody(b, self, methods, parameters, returns), []))
            with { Slot = slot, Overridden = overridden, Comments = [b.Stamp(new Comment($"METHOD-ID {first.Name}: {methods.Count} methods of the name (ISO §2023:9.3.6)", CommentPlacement.OwnLine))] }, record);
    }

    /// <summary>The method slot of a method its type renders as a SUPER TARGET (<see cref="EmitMethod"/>): the slot's modifiers and repository record, its body a call of the
    /// target with the slot's own parameters, so the method has one body however it is reached (kb/Work PB5580).</summary>
    private MethodDecl SuperTargetSlot(EmitBuilder b, ModuleType self, OoMethodSymbol m, string target, MethodRecord? record)
    {
        var parameters = OoSignatureNodes.Parameters(b, m, record);
        var (returns, nullability) = OoSignatureNodes.Return(m);
        var (slot, overridden) = SlotOf(m);
        var call = b.Call(MethodRefOf(self, target, m), b.Load(b.ThisAt(self)), PassBound(b, m, parameters));
        var body = b.Block([.. Matched(b, m, () => InvocationOf(b, parameters)), .. ForwardingBody(b, call, returns, cast: false).Statements]);
        return OoSignatureNodes.WithRecord(b, b.Stamp(new MethodDecl(m.ClrName, parameters, returns, nullability, false, Visibility.Public, body, []))
            with { Slot = slot, Overridden = overridden, Comments = [b.Stamp(new Comment($"METHOD-ID {m.Name}: its SUPER target's body (kb/Work PB5580)", CommentPlacement.OwnLine))] }, record);
    }

    /// <summary>⛔ THE TYPE INITIALIZER OF A COPY OF AN IMPORTED CLASS'S FACTORY (docs/OO_DESIGN.md, "A copy of an imported class", R2): before any of the copy's methods runs
    /// (<c>RunUnit.FactoryObject</c> initializes the factory type first), it verifies the deployed class <paramref name="imported"/> still carries the definition the copy was made
    /// from, by its digest; a stale copy's methods are unavailable (ISO §2023:14.9.23.4 GR7b).</summary>
    private static StaticConstructorDecl CopiedDefinitionCheck(EmitBuilder b, OoClassSymbol imported) =>
        b.Stamp(new StaticConstructorDecl(b.Block(b.Commented(
            b.Do(b.Call(RuntimeRefs.CopiedDefinition.Verify, null, b.TypeOf(new ModuleType(imported.ClrName)), b.Constant(Str, imported.Record!.Class!.Definition!.Digest))),
            "a stale copy's methods are unavailable (ISO §2023:14.9.23.4 GR7b)"))));
}
