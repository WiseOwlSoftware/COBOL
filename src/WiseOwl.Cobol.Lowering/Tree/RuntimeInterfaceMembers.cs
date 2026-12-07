// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One member an interface declares, as the checker compares it with a declaration: a method (<c>Name(parameters)</c> returning <paramref name="Type"/>) or a get-only
/// property (<paramref name="Parameters"/> empty).</summary>
/// <param name="Interface">The interface that DECLARES the member (an explicit implementation names this one, never a derived interface).</param>
/// <param name="Name">The member's name.</param>
/// <param name="Parameters">The canonical shapes of the parameter types (<see cref="RuntimeInterfaceMembers.Shape(EmitType)"/>).</param>
/// <param name="Type">The canonical shape of the return type, or of the property's type.</param>
/// <param name="IsProperty">Whether this is a property.</param>
/// <param name="IsAbstract">Whether an implementing type MUST implement it (C# CS0535): false for a member the interface gives a default body.</param>
/// <param name="HasSetter">For a property: whether the interface also declares a setter, which a get-only declaration cannot implement.</param>
internal sealed record InterfaceMember(string Interface, string Name, ImmutableArray<string> Parameters, string Type, bool IsProperty, bool IsAbstract, bool HasSetter);

/// <summary>
/// ⛔ THE INTERFACE MEMBERS A DECLARATION IS HELD TO (kb/Work PB6879, rules D16 and D17; DESIGN-emit-tree.md section 6): read from the runtime's own metadata, by reflection over
/// the type a <see cref="RuntimeType"/> names, never from a hand list, so a member added to <c>ICobolProgram</c> is a member every program class must implement and a new default
/// body releases one. The tree states a type by metadata identity and the checker needs the interface's members and bases, which are the runtime assembly's, not the tree's
/// (the declaration checker's own premise about a runtime type).
/// </summary>
internal static class RuntimeInterfaceMembers
{
    private static readonly ConcurrentDictionary<string, ImmutableArray<InterfaceMember>?> s_declared = new(StringComparer.Ordinal);
    private static readonly ConcurrentDictionary<string, ImmutableArray<string>> s_bases = new(StringComparer.Ordinal);

    /// <summary>The runtime assembly: the one place the tree's interfaces are declared. A BCL interface (<c>IDisposable</c>) resolves through the core library.</summary>
    private static readonly Assembly s_runtime = typeof(ICobolProgram).Assembly;

    /// <summary>The key of an interface: its namespace-qualified metadata name.</summary>
    public static string Key(TypeRef type) => (type.Namespace.Length == 0 ? "" : type.Namespace + ".") + type.Name;

    private static Type? Resolve(TypeRef type) => s_runtime.GetType(Key(type), throwOnError: false) ?? Type.GetType(Key(type), throwOnError: false);

    /// <summary>The members <paramref name="type"/> declares ITSELF (its bases' are theirs), or null when the runtime has no such interface.</summary>
    public static ImmutableArray<InterfaceMember>? Declared(TypeRef type) => s_declared.GetOrAdd(Key(type), _ => Resolve(type) is { IsInterface: true } t ? Members(t) : null);

    /// <summary>The keys of every interface <paramref name="type"/> inherits (its bases, transitively), or null when the runtime has no such interface.</summary>
    public static ImmutableArray<string>? Bases(TypeRef type) =>
        Resolve(type) is { IsInterface: true } t ? s_bases.GetOrAdd(Key(type), _ => [.. t.GetInterfaces().Select(i => i.FullName!).OrderBy(x => x, StringComparer.Ordinal)]) : null;

    /// <summary>The members of the interface the key names (a key <see cref="Bases"/> gave), or null when the runtime has none.</summary>
    public static ImmutableArray<InterfaceMember>? DeclaredByKey(string key) =>
        s_declared.GetOrAdd(key, _ => (s_runtime.GetType(key, throwOnError: false) ?? Type.GetType(key, throwOnError: false)) is { IsInterface: true } t ? Members(t) : null);

    private static ImmutableArray<InterfaceMember> Members(Type iface)
    {
        const BindingFlags All = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;
        var members = new List<InterfaceMember>();
        foreach (var m in iface.GetMethods(All).Where(m => !m.IsSpecialName && !m.IsStatic))
            members.Add(new(iface.FullName!, m.Name, [.. m.GetParameters().Select(Shape)], Shape(m.ReturnType), false, m.IsAbstract, false));
        foreach (var p in iface.GetProperties(All))
        {
            if (p.GetMethod is not { IsStatic: false } getter || p.GetIndexParameters().Length != 0) continue;
            members.Add(new(iface.FullName!, p.Name, [], Shape(p.PropertyType), true, getter.IsAbstract || (p.SetMethod?.IsAbstract ?? false), p.SetMethod is not null));
        }
        return [.. members.OrderBy(m => m.Name, StringComparer.Ordinal)];
    }

    private static string Shape(ParameterInfo p) => p.ParameterType.IsByRef ? (p.IsOut ? "out " : p.IsIn ? "in " : "ref ") + Shape(p.ParameterType.GetElementType()!) : Shape(p.ParameterType);

    /// <summary>The canonical shape of a reflected type, equal to <see cref="Shape(EmitType)"/> of the tree type that names it: a primitive by its C# keyword, a runtime type by its
    /// namespace-qualified metadata name (assemblies differ between a reference assembly and the implementation, so the assembly is not part of it), an array, a generic instance.</summary>
    private static string Shape(Type t)
    {
        if (t.IsArray) return Shape(t.GetElementType()!) + "[]";
        if (t.IsConstructedGenericType) return $"{Shape(t.GetGenericTypeDefinition())}<{string.Join(", ", t.GetGenericArguments().Select(Shape))}>";
        if (t == typeof(void)) return "void";
        if (t == typeof(bool)) return "bool";
        if (t == typeof(char)) return "char";
        if (t == typeof(sbyte)) return "sbyte";
        if (t == typeof(byte)) return "byte";
        if (t == typeof(short)) return "short";
        if (t == typeof(ushort)) return "ushort";
        if (t == typeof(int)) return "int";
        if (t == typeof(uint)) return "uint";
        if (t == typeof(long)) return "long";
        if (t == typeof(ulong)) return "ulong";
        if (t == typeof(Int128)) return "Int128";
        if (t == typeof(UInt128)) return "UInt128";
        if (t == typeof(float)) return "float";
        if (t == typeof(double)) return "double";
        if (t == typeof(decimal)) return "decimal";
        if (t == typeof(string)) return "string";
        if (t == typeof(object)) return "object";
        return t.FullName ?? t.Name;
    }

    /// <summary>The canonical shape of a tree type, by the same rules as the reflected one.</summary>
    public static string Shape(EmitType type) => type switch
    {
        PrimitiveType p => EmitTypeText.PrimitiveName(p.Kind),
        RuntimeType r => Key(r.Type),
        ModuleType m => "this:" + m.QualifiedName,
        ArrayType a => Shape(a.Element) + "[]",
        ByRefType b => b.Kind.ToString().ToLowerInvariant() + " " + Shape(b.Element),
        GenericInstance g => $"{Shape(g.Definition)}<{string.Join(", ", g.Args.Select(Shape))}>",
        GenericParameter gp => (gp.Owner == GenericOwner.Type ? "!" : "!!") + gp.Position,
        _ => throw new InvalidOperationException($"no shape for a {type.GetType().Name}"),
    };
}
