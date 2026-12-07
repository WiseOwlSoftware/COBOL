// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ RUNTIME MEMBERS AS TREE REFERENCES, READ FROM THE RUNTIME ASSEMBLY'S OWN METADATA (kb/Work PB6869; the interim of PB6870, the generated tree-typed catalogue).
/// A <see cref="MethodRef"/> built here is the exact signature of the member the runtime declares, so it cannot drift from the runtime; nothing is typed by hand. The place
/// builders need a dozen members (<c>CobolTable.At</c>, <c>OmittedFormal</c>, <c>CobolPosition</c>, the <c>Occurrence</c> conversions, the carrier's accessor); PB6870's
/// catalogue replaces this file, and the change that does so deletes it (kb/Work PB6869, "Deletions owed").
/// </summary>
internal static class RuntimeRefs
{
    private static readonly BindingFlags Declared = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static | BindingFlags.Instance | BindingFlags.DeclaredOnly;

    /// <summary>The tree type of a CLR type of the runtime or the base library.</summary>
    public static EmitType TypeOf(Type type)
    {
        if (type.IsByRef) return new ByRefType(TypeOf(type.GetElementType()!), EmitRefKind.Ref);
        if (type.IsArray) return new ArrayType(TypeOf(type.GetElementType()!));
        if (type.IsGenericParameter)
            return new GenericParameter(type.GenericParameterPosition, type.DeclaringMethod is null ? GenericOwner.Type : GenericOwner.Method);
        if (PrimitiveOf(type) is { } primitive) return new PrimitiveType(primitive);
        if (type.IsConstructedGenericType)
            return new GenericInstance(TypeOf(type.GetGenericTypeDefinition()), [.. type.GetGenericArguments().Select(TypeOf)]);
        return new RuntimeType(RefOf(type));
    }

    /// <summary>The metadata identity of a CLR type that is no primitive.</summary>
    public static TypeRef RefOf(Type type)
    {
        string name = type.DeclaringType is { } outer ? RefOf(outer).Name + "+" + type.Name : type.Name;
        int arity = type.IsGenericTypeDefinition ? type.GetGenericArguments().Length : 0;
        return new TypeRef(type.Assembly.GetName().Name!, type.Namespace ?? "", name, arity);
    }

    private static Primitive? PrimitiveOf(Type t) =>
        t == typeof(void) ? Primitive.Void : t == typeof(bool) ? Primitive.Boolean : t == typeof(char) ? Primitive.Char
        : t == typeof(sbyte) ? Primitive.SByte : t == typeof(byte) ? Primitive.Byte : t == typeof(short) ? Primitive.Int16
        : t == typeof(ushort) ? Primitive.UInt16 : t == typeof(int) ? Primitive.Int32 : t == typeof(uint) ? Primitive.UInt32
        : t == typeof(long) ? Primitive.Int64 : t == typeof(ulong) ? Primitive.UInt64 : t == typeof(Int128) ? Primitive.Int128
        : t == typeof(UInt128) ? Primitive.UInt128 : t == typeof(float) ? Primitive.Single : t == typeof(double) ? Primitive.Double
        : t == typeof(decimal) ? Primitive.Decimal : t == typeof(string) ? Primitive.String : t == typeof(object) ? Primitive.Object
        : null;

    /// <summary>The method of <paramref name="declaring"/> named <paramref name="name"/> whose parameter types are exactly <paramref name="parameters"/> (a generic
    /// method's open parameters are matched by <paramref name="matches"/>, since a generic parameter has no <c>typeof</c>).</summary>
    public static MethodRef Method(Type declaring, string name, Func<MethodInfo, bool> matches)
    {
        var found = declaring.GetMethods(Declared).Where(m => m.Name == name && matches(m)).ToArray();
        if (found.Length != 1) throw new InvalidOperationException($"{declaring.Name}.{name}: {found.Length} methods match the reference; the runtime changed under the lowering's place builder");
        return Of(declaring, found[0]);
    }

    /// <summary>The method of <paramref name="declaring"/> named <paramref name="name"/> taking exactly <paramref name="parameters"/>.</summary>
    public static MethodRef Method(Type declaring, string name, params Type[] parameters) =>
        Method(declaring, name, m => m.GetParameters().Select(p => p.ParameterType).SequenceEqual(parameters));

    /// <summary>Every method of <paramref name="declaring"/> named <paramref name="name"/>: the overloads, for a caller that picks one by the type of its argument.</summary>
    public static IEnumerable<MethodRef> Methods(Type declaring, string name) =>
        declaring.GetMethods(Declared).Where(m => m.Name == name).Select(m => Of(declaring, m));

    private static MethodRef Of(Type declaring, MethodInfo m) =>
        new(TypeOf(declaring), m.Name, [.. m.GetParameters().Select(ParameterTypeOf)], TypeOf(m.ReturnType), m.IsStatic, m.IsGenericMethodDefinition ? m.GetGenericArguments().Length : 0);

    private static EmitType ParameterTypeOf(ParameterInfo p) =>
        p.ParameterType.IsByRef
            ? new ByRefType(TypeOf(p.ParameterType.GetElementType()!), p.IsIn ? EmitRefKind.In : p.IsOut ? EmitRefKind.Out : EmitRefKind.Ref)
            : TypeOf(p.ParameterType);

    /// <summary>The field <paramref name="name"/> of <paramref name="declaring"/>.</summary>
    public static FieldRef Field(Type declaring, string name)
    {
        var f = declaring.GetField(name, Declared) ?? throw new InvalidOperationException($"{declaring.Name} declares no field {name}");
        return new FieldRef(TypeOf(declaring), name, TypeOf(f.FieldType), f.IsStatic);
    }

    /// <summary>The getter and the setter of the property <paramref name="name"/> of <paramref name="declaring"/>.</summary>
    public static (MethodRef Get, MethodRef Set) Accessors(Type declaring, string name)
    {
        var p = declaring.GetProperty(name, Declared) ?? throw new InvalidOperationException($"{declaring.Name} declares no property {name}");
        return (Of(declaring, p.GetMethod!), Of(declaring, p.SetMethod!));
    }

    /// <summary>The user-defined conversion operator of <paramref name="declaring"/> from <paramref name="from"/> to <paramref name="to"/>.</summary>
    public static MethodRef Conversion(Type declaring, Type from, Type to) =>
        Method(declaring, "op_Implicit", m => m.ReturnType == to && m.GetParameters() is [var p] && p.ParameterType == from);

    /// <summary>The method <paramref name="m"/> applied to its type arguments, or the method itself when it is not generic.</summary>
    public static MethodTarget Apply(MethodRef m, params EmitType[] typeArguments) =>
        typeArguments.Length == 0 ? m : new MethodInstance(m, [.. typeArguments]);
}
