// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Collections.Immutable;
using System.Reflection;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE RUNTIME'S CLASSES AS THE CHECKER ASKS ABOUT THEM (kb/Work PB7251 wave D; rules B17 and D23): which runtime class derives from which, which virtual members a module class
/// may override and with what access, and which classes a derived class may construct through a parameterless constructor. The answers come from the runtime assembly's own
/// metadata, the same for every compilation of this compiler build, as <see cref="RuntimeInterfaceMembers"/>' do for interfaces.
/// </summary>
internal static class RuntimeClassMembers
{
    private static readonly ConcurrentDictionary<(string, string), bool> s_derives = new();
    private static readonly ConcurrentDictionary<(string, string), bool> s_converts = new();
    private static readonly ConcurrentDictionary<string, Visibility?> s_overridable = new(StringComparer.Ordinal);
    private static readonly ConcurrentDictionary<string, bool> s_parameterless = new(StringComparer.Ordinal);

    /// <summary>Whether the runtime class <paramref name="type"/> is <paramref name="ancestor"/> or derives from it.</summary>
    public static bool DerivesFrom(TypeRef type, TypeRef ancestor) =>
        s_derives.GetOrAdd((RuntimeInterfaceMembers.Key(type), RuntimeInterfaceMembers.Key(ancestor)), _ =>
            RuntimeInterfaceMembers.Resolve(type) is { } t && RuntimeInterfaceMembers.Resolve(ancestor) is { } a && (t == a || t.IsSubclassOf(a)));

    /// <summary>Whether a value of the runtime type <paramref name="type"/> converts to <paramref name="target"/> by an implicit reference conversion: a class to a base or an
    /// interface it implements, an interface to one it inherits (<see cref="Type.IsAssignableFrom"/> of two reference types).</summary>
    public static bool ConvertsByReference(TypeRef type, TypeRef target) =>
        s_converts.GetOrAdd((RuntimeInterfaceMembers.Key(type), RuntimeInterfaceMembers.Key(target)), _ =>
            RuntimeInterfaceMembers.Resolve(type) is { IsValueType: false } t && RuntimeInterfaceMembers.Resolve(target) is { IsValueType: false } a && a.IsAssignableFrom(t));

    /// <summary>The access an override of the runtime class <paramref name="owner"/>'s virtual, non-final instance member <paramref name="name"/> of the parameter shapes
    /// <paramref name="parameters"/> (<see cref="RuntimeInterfaceMembers.Shape"/>) states from a module of its own: public for a public member, protected for a protected or
    /// <c>protected internal</c> one (ECMA-335 II.10.3.3, <c>famorassem</c> narrowed to <c>family</c> across assemblies); null when there is no such member.</summary>
    public static Visibility? OverridableAccess(TypeRef owner, string name, ImmutableArray<string> parameters) =>
        s_overridable.GetOrAdd(RuntimeInterfaceMembers.Key(owner) + "::" + RuntimeInterfaceMembers.SignatureKey(name, parameters), _ =>
        {
            if (RuntimeInterfaceMembers.Resolve(owner) is not { } type) return null;
            var method = type.GetMethods(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly)
                .FirstOrDefault(m => m.Name == name && m.GetParameters().Select(p => RuntimeInterfaceMembers.ShapeOf(p.ParameterType)).SequenceEqual(parameters));
            if (method is not { IsVirtual: true, IsFinal: false }) return null;
            return method.IsPublic ? Visibility.Public : method.IsFamily || method.IsFamilyOrAssembly ? Visibility.Protected : null;
        });

    /// <summary>Whether the runtime class <paramref name="type"/> has a public or protected constructor of no parameters, which a derived class's constructor may call.</summary>
    public static bool HasParameterlessConstructor(TypeRef type) =>
        s_parameterless.GetOrAdd(RuntimeInterfaceMembers.Key(type), _ =>
            RuntimeInterfaceMembers.Resolve(type)?.GetConstructor(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic, Type.EmptyTypes) is { } c
            && (c.IsPublic || c.IsFamily || c.IsFamilyOrAssembly));
}
