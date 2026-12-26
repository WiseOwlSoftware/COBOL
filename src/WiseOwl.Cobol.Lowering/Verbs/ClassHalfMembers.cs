// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The members a class's object and factory types declare for the runtime (ISO §2023:9.3; OO deep-dive D1-D11): the run-time class relation (§2023:9.3.6 match rule 3 d) 4./5.),
/// FactoryObject's class (§2023:16.2.2.2 GR1), the factory singleton (§2023:9.3.14.2), New's creation step (§2023:16.2.1.2 GR1), the adoption of method WORKING-STORAGE into the run
/// unit (§2023:14.6.2.3.2, §2023:14.6.11) and the check of a copied definition.
/// </summary>
internal static class ClassHalfMembers
{
    private static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary>The instance half's override of <c>CobolObject.__FactoryClassType</c>: the factory half's type (§2023:9.3.6 match rule 3 d) 5.).</summary>
    public static PropertyDecl FactoryClassTypeOverride(EmitBuilder b, ClrTypeName factoryClr) =>
        b.Stamp(new PropertyDecl("__FactoryClassType", RuntimeRefs.Types.Type, Nullability.Nullable, false, Visibility.Protected, b.Block(b.Return(b.TypeOf(CarrierTypes.OfModuleClass(factoryClr))))))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.CobolObject.get___FactoryClassType };

    /// <summary>The factory half's override of <c>CobolObject.__InstanceClassType</c>: the instance half's type (§2023:9.3.6 match rule 3 d) 4.).</summary>
    public static PropertyDecl InstanceClassTypeOverride(EmitBuilder b, ClrTypeName instanceClr) =>
        b.Stamp(new PropertyDecl("__InstanceClassType", RuntimeRefs.Types.Type, Nullability.Nullable, false, Visibility.Protected, b.Block(b.Return(b.TypeOf(CarrierTypes.OfModuleClass(instanceClr))))))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.CobolObject.get___InstanceClassType };

    /// <summary>The instance half's override of <c>BASE.__FactoryOfClass</c> (FactoryObject, §2023:16.2.2.2 GR1: it "determines the class of the object"): the class's factory
    /// singleton, so the most derived override is the runtime class's factory.</summary>
    public static PropertyDecl FactoryOfClassOverride(EmitBuilder b, ClrTypeName factoryClr)
    {
        return b.Stamp(new PropertyDecl("__FactoryOfClass", RuntimeRefs.Types.__FACTORY_BASE, Nullability.Oblivious, false, Visibility.Protected,
                b.Block(b.Return(b.Convert(b.Call(ObjectNodes.FactoryInstanceGetter(factoryClr), null), RuntimeRefs.Types.__FACTORY_BASE, ConversionKind.Reference, isImplicit: true)))))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.BASE.get___FactoryOfClass };
    }

    /// <summary>The factory half's singleton accessor (§2023:9.3.14.2: the factory object is "created before it is first referenced by a run unit" and "deleted after it is last
    /// referenced by a run unit"): the CURRENT RUN UNIT's, created on first reference (<c>RunUnit.FactoryObject</c>), never a process-lifetime static. A factory with any
    /// superclass hides that superclass's accessor (a COBOL class's, or the runtime <c>__FACTORY_BASE</c>'s, which declares the same singleton).</summary>
    public static PropertyDecl FactoryInstance(EmitBuilder b, ClrTypeName factoryClr, bool hides)
    {
        var factory = CarrierTypes.OfModuleClass(factoryClr);
        return b.Stamp(new PropertyDecl(NamingConvention.FactoryInstanceField, factory, Nullability.Oblivious, true, Visibility.Public,
                b.Block(b.Return(b.Call(new MethodInstance(RuntimeRefs.RunUnit.FactoryObject, [factory]), b.Call(RuntimeRefs.RunUnit.get_Current, null))))))
            with { HidesInherited = hides };
    }

    /// <summary>New's creation step (§2023:16.2.1.2 GR1): the factory half's covariant override of <c>__Create</c>, <c>new C()</c>, so New invoked on a subclass's factory, or
    /// through SELF in an inherited factory method, creates the RUNTIME factory's class. It overrides the <c>__Create</c> of the factory its class's emitted base renders
    /// (<paramref name="baseFactory"/>, creating <paramref name="baseInstance"/>), the runtime <c>__FACTORY_BASE</c>'s for a class that derives from BASE; the copies stacked
    /// between declare none.</summary>
    public static MethodDecl CreateOverride(EmitBuilder b, ClrTypeName instanceClr, EmitType baseFactory, EmitType baseInstance)
    {
        var instance = CarrierTypes.OfModuleClass(instanceClr);
        MethodRef overridden = baseFactory is RuntimeType ? RuntimeRefs.__FACTORY_BASE.__Create : new MethodRef(baseFactory, "__Create", [], baseInstance, false, 0);
        return b.Stamp(new MethodDecl("__Create", [], instance, Nullability.Oblivious, false, Visibility.Protected, b.Block(b.Return(b.New(new CtorRef(instance, [])))), []))
            with { Slot = MethodSlot.Override, Overridden = overridden };
    }

    /// <summary>The factory half's adoption of its class's method WORKING-STORAGE (OO deep-dive D3: static data) into the run unit that creates it, reset at its start
    /// (§2023:14.6.2.3.2 case 1) and released at its termination (§2023:14.6.11 3/4/6): the base's adoption first (<paramref name="baseAdoption"/>, the nearest factory below
    /// that declares one, so every class on the chain adopts its own), then each of <paramref name="resetOwners"/>' <c>__ResetStatics</c>.</summary>
    public static MethodDecl AdoptRunUnitStorageOverride(EmitBuilder b, ClrTypeName factoryClr, MethodRef baseAdoption, IReadOnlyList<ClrTypeName> resetOwners)
    {
        var runUnit = b.Stamp(new ParameterDecl("runUnit", RuntimeRefs.Types.RunUnit, Nullability.Oblivious, null));
        EmitExpr RunUnitArg() => b.Load(b.ParamAt(0, runUnit.Name, runUnit.Type));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.Do(b.BaseCall(CarrierTypes.OfModuleClass(factoryClr), baseAdoption, RunUnitArg())));
        foreach (ClrTypeName owner in resetOwners)
            body.Add(b.Do(b.Call(RuntimeRefs.RunUnit.AdoptStaticStorage, RunUnitArg(),
                b.MethodGroup(new MethodRef(CarrierTypes.OfModuleClass(owner), "__ResetStatics", [], OoSignatureNodes.Void, true, 0), RuntimeRefs.Types.Action))));
        return b.Stamp(new MethodDecl("__AdoptRunUnitStorage", [runUnit], OoSignatureNodes.Void, Nullability.Oblivious, false, Visibility.Protected, b.Block(body.ToImmutable()), []))
            with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.CobolObject.__AdoptRunUnitStorage };
    }

    /// <summary>⛔ THE TYPE INITIALIZER OF A COPY OF AN IMPORTED CLASS'S FACTORY (docs/OO_DESIGN.md, "A copy of an imported class", R2): before any of the copy's methods runs
    /// (<c>RunUnit.FactoryObject</c> initializes the factory type first), it verifies the deployed class <paramref name="imported"/> still carries the definition the copy was made
    /// from, by its digest; a stale copy's methods are unavailable (ISO §2023:14.9.23.4 GR7b).</summary>
    public static StaticConstructorDecl CopiedDefinitionCheck(EmitBuilder b, OoClassSymbol imported) =>
        b.Stamp(new StaticConstructorDecl(b.Block(b.Commented(
            b.Do(b.Call(RuntimeRefs.CopiedDefinition.Verify, null, b.TypeOf(CarrierTypes.OfModuleClass(imported.ClrName)), b.Constant(Str, imported.Record!.Class!.Definition!.Digest))),
            "a stale copy's methods are unavailable (ISO §2023:14.9.23.4 GR7b)"))));
}
