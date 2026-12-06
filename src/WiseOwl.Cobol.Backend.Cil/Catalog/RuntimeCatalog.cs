// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Backend.Cil.Catalog;

/// <summary>
/// THE RUNTIME AND LIBRARY MEMBERS THE LOWERING CALLS (kb/Work PB6834), each named once, by <c>typeof</c> and
/// <c>nameof</c>, and resolved through <see cref="ReferenceImporter"/> the first time it is asked for. A lookup of an
/// overloaded method names its exact parameter types (a property or a method with one overload is found by name) and
/// throws when the library has no such member or more than one, so a renamed or re-shaped runtime
/// member stops the compiler's build or the lowering, never a compiled program at run time.
/// </summary>
internal sealed class RuntimeCatalog(ReferenceImporter import)
{
    private const BindingFlags Any = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static | BindingFlags.DeclaredOnly;

    private readonly Dictionary<(Type, string, string), MethodBase> _found = [];

    /// <summary>The importer every reference of the module goes through.</summary>
    public ReferenceImporter Import { get; } = import;

    /// <summary>The method <paramref name="name"/> of <paramref name="type"/> whose parameters are exactly
    /// <paramref name="parameters"/> (a by-reference parameter is named by its by-reference type).</summary>
    public MethodInfo Method(Type type, string name, params Type[] parameters) =>
        (MethodInfo)Find(type, name, parameters, null);

    /// <summary>A conversion operator: <paramref name="name"/> from <paramref name="from"/> to <paramref name="to"/>
    /// (conversion operators overload on their return type).</summary>
    public MethodInfo Conversion(Type type, string name, Type from, Type to) => (MethodInfo)Find(type, name, [from], to);

    /// <summary>The constructor of <paramref name="type"/> whose parameters are exactly <paramref name="parameters"/>.</summary>
    public ConstructorInfo Constructor(Type type, params Type[] parameters) =>
        (ConstructorInfo)Find(type, ConstructorInfo.ConstructorName, parameters, null);

    /// <summary>The set accessor of the property <paramref name="name"/> of <paramref name="type"/>.</summary>
    public MethodInfo Setter(Type type, string name) =>
        type.GetProperty(name, Any)?.SetMethod ?? throw new IlModelException($"{type.FullName} has no settable property {name}");

    /// <summary>The get accessor of the property <paramref name="name"/> of <paramref name="type"/>.</summary>
    public MethodInfo Getter(Type type, string name) =>
        type.GetProperty(name, Any)?.GetMethod ?? throw new IlModelException($"{type.FullName} has no readable property {name}");

    /// <summary>The module's reference to <paramref name="method"/>.</summary>
    public IlMethod Ref(MethodBase method) => Import.Method(method);

    /// <summary>The module's reference to <paramref name="type"/>.</summary>
    public IlType Ref(Type type) => Import.Type(type);

    // The members of the first families, named once.

    /// <summary><c>CobolNum.Store(Int128, int, in NumProfile, CobolRounding)</c>.</summary>
    public MethodInfo NumStore => Method(typeof(CobolNum), nameof(CobolNum.Store), typeof(Int128), typeof(int), typeof(NumProfile).MakeByRefType(), typeof(CobolRounding));

    /// <summary><c>CobolNum.DisplayDecimal(Int128, in NumProfile, bool)</c>.</summary>
    public MethodInfo NumDisplayDecimal => Method(typeof(CobolNum), nameof(CobolNum.DisplayDecimal), typeof(Int128), typeof(NumProfile).MakeByRefType(), typeof(bool));

    /// <summary><c>(Int128)long</c>.</summary>
    public MethodInfo Int128FromInt64 => Conversion(typeof(Int128), "op_Implicit", typeof(long), typeof(Int128));

    /// <summary><c>(long)Int128</c>, unchecked.</summary>
    public MethodInfo Int128ToInt64 => Conversion(typeof(Int128), "op_Explicit", typeof(Int128), typeof(long));

    /// <summary><c>Int128 + Int128</c>, unchecked.</summary>
    public MethodInfo Int128Add => Method(typeof(Int128), "op_Addition", typeof(Int128), typeof(Int128));

    /// <summary><c>new Int128(ulong upper, ulong lower)</c>.</summary>
    public ConstructorInfo Int128New => Constructor(typeof(Int128), typeof(ulong), typeof(ulong));

    /// <summary><c>ProgramRegistry.RegisterModule</c>.</summary>
    public MethodInfo RegisterModule => Method(typeof(ProgramRegistry), nameof(ProgramRegistry.RegisterModule), typeof(string), typeof(string), typeof(int), typeof(Action));

    /// <summary><c>ProgramRegistry.Register</c>, the one overload.</summary>
    public MethodInfo Register => Single(typeof(ProgramRegistry), nameof(ProgramRegistry.Register));

    /// <summary><c>ProgramRegistry.CallProgram</c>, the one overload.</summary>
    public MethodInfo CallProgram => Single(typeof(ProgramRegistry), nameof(ProgramRegistry.CallProgram));

    /// <summary><c>ProgramRegistry.Cancel(string, string?, bool)</c>.</summary>
    public MethodInfo Cancel => Method(typeof(ProgramRegistry), nameof(ProgramRegistry.Cancel), typeof(string), typeof(string), typeof(bool));

    /// <summary><c>ProgramRegistry.Reset()</c>.</summary>
    public MethodInfo Reset => Method(typeof(ProgramRegistry), nameof(ProgramRegistry.Reset));

    /// <summary><c>ProgramRegistry.RunModule(Action, string)</c>.</summary>
    public MethodInfo RunModule => Method(typeof(ProgramRegistry), nameof(ProgramRegistry.RunModule), typeof(Action), typeof(string));

    /// <summary>A delegate type's <c>(object, native int)</c> constructor.</summary>
    public ConstructorInfo DelegateConstructor(Type delegateType) => Constructor(delegateType, typeof(object), typeof(nint));

    /// <summary><c>[RuntimeCompatibility]</c>'s constructor.</summary>
    public ConstructorInfo RuntimeCompatibility => Constructor(typeof(RuntimeCompatibilityAttribute));

    private static MethodInfo Single(Type type, string name)
    {
        MethodInfo[] named = [.. type.GetMethods(Any).Where(m => m.Name == name)];
        return named.Length == 1 ? named[0]
            : throw new IlModelException($"{type.FullName} has {named.Length} methods named {name}; the lowering names one");
    }

    private MethodBase Find(Type type, string name, Type[] parameters, Type? returns)
    {
        var key = (type, name, string.Join(",", parameters.Select(p => p.AssemblyQualifiedName)) + "->" + returns?.AssemblyQualifiedName);
        if (_found.TryGetValue(key, out MethodBase? found)) return found;
        IEnumerable<MethodBase> candidates = name == ConstructorInfo.ConstructorName
            ? type.GetConstructors(Any).Where(c => !c.IsStatic)
            : type.GetMethods(Any).Where(m => m.Name == name && (returns is null || m.ReturnType == returns));
        MethodBase[] matches = [.. candidates.Where(m => m.GetParameters().Select(p => p.ParameterType).SequenceEqual(parameters))];
        if (matches.Length != 1)
            throw new IlModelException($"{type.FullName} has {matches.Length} members {name}({string.Join(", ", parameters.Select(p => p.Name))}); the lowering names exactly one");
        _found.Add(key, matches[0]);
        return matches[0];
    }
}
