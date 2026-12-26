// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The operations on object references and on the values a universal invocation boxes, as nodes: the null-receiver guard, the reference conversions, the box and the unbox, and the
/// factory object of a class.
/// </summary>
internal static class ObjectNodes
{
    public static readonly EmitType ObjectType = new PrimitiveType(Primitive.Object);
    public static readonly EmitType NullableObject = new NullableType(new PrimitiveType(Primitive.Object));
    private static readonly IReadOnlyDictionary<string, TypeDecl> NoDeclaredTypes = new Dictionary<string, TypeDecl>();

    /// <summary>The factory singleton class of the class an INVOKE names by class-name (the New and Factory forms): the
    /// binder sets that form's class C# name, so a null here is a binder defect, never a name to emit.</summary>
    public static ClrTypeName FactoryClassOf(ClrTypeName? classClrName) =>
        NamingConvention.FactoryClassName(classClrName
            ?? throw new InvalidOperationException("a class-name INVOKE form carries no class C# name"));

    /// <summary>The getter of the factory singleton <c>F.__Instance</c> (§2023:9.3.14.2) of the factory class named <paramref name="factoryClr"/>: the runtime's
    /// <c>__FACTORY_BASE.__Instance</c> for the standard class BASE's factory (§2023:16.1, a type the runtime declares, as <see cref="CarrierTypes.OfClass"/> names it), else the
    /// module's factory class's.</summary>
    public static MethodRef FactoryInstanceGetter(ClrTypeName factoryClr) =>
        CarrierTypes.OfClass(factoryClr) is ModuleType factory ? new(factory, "get_" + NamingConvention.FactoryInstanceField, [], factory, true, 0, MethodRole.Getter, [], false)
        : factoryClr == OoStandardClasses.BaseFactoryClrName ? RuntimeRefs.__FACTORY_BASE.get___Instance
        : throw new InvalidOperationException($"ObjectNodes: '{factoryClr}' names no factory class");

    /// <summary>The builder and places of an object-oriented statement, under its family's scope (<paramref name="family"/>, which the caller disposes).</summary>
    public static EmitBuilder Open(EmitContext ctx, out TreeEmission tree, out IDisposable family)
    {
        tree = ctx.RequiredTree("ObjectNodes: an object-oriented statement");
        family = tree.Builder.Family(EmitFamily.ObjectOrientedStatements);
        return tree.Builder;
    }

    /// <summary>The null-receiver guard of an invocation (§2023:14.9.23.4 GR5: EC-OO-NULL), <c>CobolObject.RequireNonNull&lt;T&gt;</c> over <paramref name="receiver"/> of the object type
    /// <paramref name="type"/>: the one guard every instance dispatch goes through.</summary>
    public static Call RequireNonNull(EmitBuilder b, EmitExpr receiver, EmitType type) =>
        b.Call(new MethodInstance(RuntimeRefs.CobolObject.RequireNonNull, [type]), null, receiver);

    /// <summary>The object type an object reference <paramref name="target"/> holds, which a reference stored into it converts to (§2023:14.9.39.4 GR9, §2023:8.4.3.5.4).</summary>
    public static EmitType ObjectTypeOf(Place target) => CarrierTypes.Of(target.Item.Carrier);

    /// <summary>The explicit reference conversion of <paramref name="value"/> to the object type <paramref name="target"/> holds: total, since bind proved the conformance
    /// (§2023:14.8.3.3, §2023:14.9.39.3), and a reference conversion changes no object.</summary>
    public static EmitExpr AsObjectOf(EmitBuilder b, EmitExpr value, Place target) =>
        b.Convert(value, ObjectTypeOf(target), ConversionKind.Reference, isImplicit: false);

    /// <summary>A value as the universal box's <c>object</c>: a box of a value type, a reference conversion of anything else.</summary>
    public static EmitExpr ToObject(EmitBuilder b, EmitExpr value) =>
        b.Convert(value, ObjectType, EmitDeclarationChecker.IsValueType(NoDeclaredTypes, value.Type) ? ConversionKind.Box : ConversionKind.Reference);

    /// <summary>A box as <paramref name="type"/>: the unbox of a value type, the cast of anything else.</summary>
    public static EmitExpr FromObject(EmitBuilder b, EmitExpr box, EmitType type) =>
        b.Convert(box, type, EmitDeclarationChecker.IsValueType(NoDeclaredTypes, type) ? ConversionKind.Unbox : ConversionKind.Reference);

    /// <summary>A reference <paramref name="value"/> as the crossing type <paramref name="crossing"/>: the value itself when the two are one type, else its reference conversion —
    /// a cast where the source states one (<paramref name="cast"/>), an upcast otherwise, stated as a conversion because it stands as an argument (rule B2).</summary>
    public static EmitExpr ReferenceAs(EmitBuilder b, EmitExpr value, EmitType crossing, bool cast) =>
        !cast && EmitTypeText.Same(value.Type, crossing) ? value : b.Convert(value, crossing, ConversionKind.Reference, isImplicit: false);
}
