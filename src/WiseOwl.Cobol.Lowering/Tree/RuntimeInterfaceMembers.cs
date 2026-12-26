// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Collections.Frozen;
using System.Collections.Immutable;
using System.Reflection;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One member an interface declares, as the checker compares it with a declaration: a method (<c>Name(parameters)</c> returning <paramref name="Type"/>) or a get-only
/// property (<paramref name="Parameters"/> empty).</summary>
/// <param name="Interface">The interface that DECLARES the member (an explicit implementation names this one, never a derived interface).</param>
/// <param name="Name">The member's name.</param>
/// <param name="Parameters">The canonical shapes of the parameter types (<see cref="TypeTextParts.Shape"/>).</param>
/// <param name="Type">The canonical shape of the return type, or of the property's type.</param>
/// <param name="IsProperty">Whether this is a property.</param>
/// <param name="IsAbstract">Whether an implementing type MUST implement it (C# CS0535): false for a member the interface gives a default body.</param>
/// <param name="HasSetter">For a property: whether the interface also declares a setter, which a get-only declaration cannot implement.</param>
/// <param name="IsStaticAbstract">Whether this is a static abstract member (C# 11): the checker does not model what implements one, so a type that lists such an interface is refused (D17) rather than passed.</param>
internal sealed record InterfaceMember(string Interface, string Name, ImmutableArray<string> Parameters, string Type, bool IsProperty, bool IsAbstract, bool HasSetter, bool IsStaticAbstract = false);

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

    /// <summary>The runtime or core-library type <paramref name="type"/> names, or null when neither declares it.</summary>
    internal static Type? Resolve(TypeRef type) => ByKey(Key(type));

    private static Type? ByKey(string key) =>
        s_runtime.GetType(key, throwOnError: false)
        ?? Type.GetType(key, throwOnError: false);   // not a compilation input: the core library's own metadata, the same for every compilation of this compiler build

    /// <summary>Whether <paramref name="type"/> is a runtime or core-library enum, by the same metadata (kb/Work PB6906: B-rule equality of an enum).</summary>
    public static bool IsEnum(TypeRef type) => s_enums.GetOrAdd(Key(type), _ => Resolve(type) is { IsEnum: true });

    private static readonly ConcurrentDictionary<string, bool> s_enums = new(StringComparer.Ordinal);

    /// <summary>Whether <paramref name="type"/> is a runtime or core-library VALUE type (a struct or an enum), by the same metadata: D11 refuses a nullability annotation on one.
    /// False when neither declares the type.</summary>
    public static bool IsValueType(TypeRef type) => s_valueTypes.GetOrAdd(Key(type), _ => Resolve(type) is { IsValueType: true });

    private static readonly ConcurrentDictionary<string, bool> s_valueTypes = new(StringComparer.Ordinal);

    /// <summary>Whether the runtime struct's instance method <paramref name="method"/> is readonly, itself or by its type; true for a type the runtime does not resolve, which no rule judges.</summary>
    public static bool IsReadOnlyMember(MethodRef method)
    {
        var definition = method.DeclaringType switch
        {
            RuntimeType r => r.Type,
            GenericInstance { Definition: RuntimeType r } => r.Type,
            _ => null,
        };
        if (definition is null || Resolve(definition) is not { } type || type.IsDefined(typeof(IsReadOnlyAttribute), inherit: false)) return true;
        var named = type.GetMember(method.Name, MemberTypes.Method, BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic).Cast<MethodInfo>()
            .Where(m => m.GetParameters().Length == method.ParameterTypes.Length).ToArray();
        return named.All(m => m.IsDefined(typeof(IsReadOnlyAttribute), inherit: false));
    }

    /// <summary>The members <paramref name="type"/> declares ITSELF (its bases' are theirs), or null when the runtime has no such interface.</summary>
    public static ImmutableArray<InterfaceMember>? Declared(TypeRef type) => s_declared.GetOrAdd(Key(type), _ => Resolve(type) is { IsInterface: true } t ? Members(t) : null);

    /// <summary>The keys of every interface <paramref name="type"/> inherits (its bases, transitively), or null when the runtime has no such interface.</summary>
    public static ImmutableArray<string>? Bases(TypeRef type) =>
        Resolve(type) is { IsInterface: true } t ? s_bases.GetOrAdd(Key(type), _ => [.. t.GetInterfaces().Select(i => i.FullName!).OrderBy(x => x, StringComparer.Ordinal)]) : null;

    /// <summary>The keys of every interface the interface <paramref name="key"/> names inherits (empty when the runtime has none).</summary>
    public static ImmutableArray<string> BasesByKey(string key) =>
        s_bases.GetOrAdd(key, _ => ByKey(key) is { IsInterface: true } t ? [.. t.GetInterfaces().Select(i => i.FullName!).OrderBy(x => x, StringComparer.Ordinal)] : []);

    /// <summary>The members of the interface the key names (a key <see cref="Bases"/> gave), or null when the runtime has none.</summary>
    public static ImmutableArray<InterfaceMember>? DeclaredByKey(string key) =>
        s_declared.GetOrAdd(key, _ => ByKey(key) is { IsInterface: true } t ? Members(t) : null);

    private static readonly ConcurrentDictionary<string, FrozenSet<string>> s_defaults = new(StringComparer.Ordinal);

    /// <summary>⛔ THE BASE MEMBERS AN INTERFACE GIVES A BODY: C# lets <c>interface IProg : ISel { int ISel.D(string s) =&gt; -1; }</c> implement a base member by default, so a
    /// class that lists <c>IProg</c> needs no <c>D</c> (CS0535 asks for a most-specific implementation among the class's interfaces, default bodies included). Each is the interface's own
    /// private method named <c>Namespace.Base.Member</c> (a property's accessor <c>get_Member</c> names the property); the result holds <c>Base|Member(parameter shapes)</c> for each, so a default for one overload
    /// releases that overload alone.</summary>
    public static FrozenSet<string> DefaultBodiesOf(string key) => s_defaults.GetOrAdd(key, _ =>
    {
        var supplied = new HashSet<string>(StringComparer.Ordinal);
        if (ByKey(key) is { IsInterface: true } iface)
            foreach (var m in iface.GetMethods(BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.DeclaredOnly).Where(m => !m.IsAbstract && m.IsVirtual))
            {
                int dot = m.Name.LastIndexOf('.');
                if (dot <= 0) continue;
                string member = m.Name[(dot + 1)..];
                bool getter = member.StartsWith("get_", StringComparison.Ordinal);
                supplied.Add(m.Name[..dot] + "|" + SignatureKey(getter ? member[4..] : member, getter ? [] : [.. m.GetParameters().Select(Shape)]));
            }
        return supplied.ToFrozenSet(StringComparer.Ordinal);
    });

    /// <summary>The key of one member signature, as <see cref="DefaultBodiesOf"/> and the checker both write it.</summary>
    public static string SignatureKey(string name, IEnumerable<string> parameters) => name + "(" + string.Join(", ", parameters) + ")";

    private static ImmutableArray<InterfaceMember> Members(Type iface)
    {
        const BindingFlags All = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;
        var members = new List<InterfaceMember>();
        foreach (var m in iface.GetMethods(All | BindingFlags.Static).Where(m => (!m.IsSpecialName && (m.IsAbstract || !m.IsStatic)) || (m.IsStatic && m.IsAbstract && m.Name.StartsWith("op_", StringComparison.Ordinal))))
            members.Add(new(iface.FullName!, m.Name, [.. m.GetParameters().Select(Shape)], Shape(m.ReturnType), false, m.IsAbstract, false, m.IsStatic && m.IsAbstract));
        foreach (var p in iface.GetProperties(All))
        {
            if ((p.GetMethod ?? p.SetMethod) is { IsStatic: true, IsAbstract: true })      // a static abstract property: refused by D17, never skipped
            {
                members.Add(new(iface.FullName!, p.Name, [], Shape(p.PropertyType), true, true, p.SetMethod is not null, true));
                continue;
            }
            if (p.GetMethod is not { IsStatic: false } getter || p.GetIndexParameters().Length != 0) continue;
            members.Add(new(iface.FullName!, p.Name, [], Shape(p.PropertyType), true, getter.IsAbstract || (p.SetMethod?.IsAbstract ?? false), p.SetMethod is not null));
        }
        return [.. members.OrderBy(m => m.Name, StringComparer.Ordinal)];
    }

    /// <summary>The signature shape of a reflected parameter's type (<see cref="TypeTextParts.Shape"/>), a by-reference one as <c>ref</c>.</summary>
    internal static string ShapeOf(Type parameterType) => EmitTypeText.Format(TreeType(parameterType), TypeTextParts.Shape);

    private static string Shape(ParameterInfo p) => EmitTypeText.Format(TreeType(p), TypeTextParts.Shape);

    private static string Shape(Type t) => EmitTypeText.Format(TreeType(t), TypeTextParts.Shape);

    /// <summary>The tree type of a reflected parameter: a by-reference one of its kind (<c>out</c>, <c>in</c>, else <c>ref</c>).</summary>
    private static EmitType TreeType(ParameterInfo p, ImmutableArray<EmitType> typeArguments = default) =>
        p.ParameterType.IsByRef
            ? new ByRefType(TreeType(p.ParameterType.GetElementType()!, typeArguments), p.IsOut ? EmitRefKind.Out : p.IsIn ? EmitRefKind.In : EmitRefKind.Ref)
            : TreeType(p.ParameterType, typeArguments);

    /// <summary>⛔ THE TREE TYPE A REFLECTED TYPE NAMES, so the runtime's metadata and the tree are compared and printed in one type system (<see cref="EmitTypeText"/>): a primitive
    /// as its <see cref="PrimitiveType"/>, an array, a by-reference type (<c>ref</c>), a generic instance, a type's generic parameter as the tree's type argument of
    /// <paramref name="typeArguments"/> when they are given (a delegate's <c>Func&lt;int, T&gt;</c> returns the tree's <c>T</c>) and as a <see cref="GenericParameter"/> otherwise,
    /// and any other type as a <see cref="RuntimeType"/>. A core-library type is named through <c>System.Runtime</c>, the reference assembly the tree names it by (the
    /// implementation assembly is not a reference a module makes); the IL emitter imports a type only from the catalogue, which refuses one it does not list.</summary>
    internal static EmitType TreeType(Type t, ImmutableArray<EmitType> typeArguments = default)
    {
        if (t.IsByRef) return new ByRefType(TreeType(t.GetElementType()!, typeArguments), EmitRefKind.Ref);
        if (t.IsArray) return new ArrayType(TreeType(t.GetElementType()!, typeArguments));
        if (t.IsGenericParameter)
            return t.DeclaringMethod is null && !typeArguments.IsDefault ? typeArguments[t.GenericParameterPosition]
                : new GenericParameter(t.GenericParameterPosition, t.DeclaringMethod is null ? GenericOwner.Type : GenericOwner.Method);
        if (t.IsConstructedGenericType)
            return new GenericInstance(TreeType(t.GetGenericTypeDefinition()), [.. t.GetGenericArguments().Select(a => TreeType(a, typeArguments))]);
        if (s_primitives.TryGetValue(t, out var primitive)) return new PrimitiveType(primitive);
        Type outermost = t;
        while (outermost.DeclaringType is { } outer) outermost = outer;
        string ns = outermost.Namespace ?? "";
        string name = (t.FullName ?? t.Name)[(ns.Length == 0 ? 0 : ns.Length + 1)..];
        string assembly = t.Assembly == typeof(object).Assembly ? "System.Runtime" : t.Assembly.GetName().Name!;
        return new RuntimeType(new TypeRef(assembly, ns, name, t.IsGenericTypeDefinition ? t.GetGenericArguments().Length : 0));
    }

    /// <summary>The reflected types the tree states as a <see cref="Primitive"/>.</summary>
    private static readonly FrozenDictionary<Type, Primitive> s_primitives = new Dictionary<Type, Primitive>
    {
        [typeof(void)] = Primitive.Void, [typeof(bool)] = Primitive.Boolean, [typeof(char)] = Primitive.Char, [typeof(sbyte)] = Primitive.SByte, [typeof(byte)] = Primitive.Byte,
        [typeof(short)] = Primitive.Int16, [typeof(ushort)] = Primitive.UInt16, [typeof(int)] = Primitive.Int32, [typeof(uint)] = Primitive.UInt32, [typeof(long)] = Primitive.Int64,
        [typeof(ulong)] = Primitive.UInt64, [typeof(Int128)] = Primitive.Int128, [typeof(UInt128)] = Primitive.UInt128, [typeof(float)] = Primitive.Single,
        [typeof(double)] = Primitive.Double, [typeof(decimal)] = Primitive.Decimal, [typeof(string)] = Primitive.String, [typeof(object)] = Primitive.Object,
    }.ToFrozenDictionary();

    /// <summary>⛔ THE EXCEPTION CLASS A CATCH NAMES (rule B6): the runtime's or the core library's class <paramref name="type"/> states (a generic instance by
    /// its definition) when it is <c>System.Exception</c> or derives from it, by the same metadata; null for every other type (a module type, which the node set gives no base type; a
    /// primitive, an interface, a struct, an array, a generic parameter, or a class outside the hierarchy), which C# refuses as a catch type (CS0155).</summary>
    public static Type? ExceptionClass(EmitType type) =>
        (type switch { RuntimeType r => Resolve(r.Type), GenericInstance { Definition: RuntimeType d } => Resolve(d.Type), _ => null }) is { IsClass: true } t
            && typeof(Exception).IsAssignableFrom(t) ? t : null;

    /// <summary>⛔ A DELEGATE TYPE'S <c>Invoke</c> SIGNATURE (rules B4 and B5, kb/Work PB6882), as tree types: the parameters and the return type a lambda or a method group of
    /// <paramref name="delegateType"/> must have, read from the runtime's or the core library's metadata with the delegate's generic parameters replaced by the tree's type arguments
    /// (<c>Func&lt;int, T&gt;</c> returns the tree's <c>T</c>), so every delegate, <c>Predicate&lt;T&gt;</c> and the runtime's own among them, answers by its own declaration. The
    /// one answer the checker holds a lambda to and the IL emitter declares a lambda's method by. Null when <paramref name="delegateType"/> names no runtime delegate of that
    /// arity.</summary>
    public static (ImmutableArray<EmitType> Parameters, EmitType Return)? DelegateSignature(EmitType delegateType)
    {
        var (definition, args) = delegateType switch
        {
            RuntimeType r => (r.Type, ImmutableArray<EmitType>.Empty),
            GenericInstance { Definition: RuntimeType r } g => (r.Type, g.Args),
            _ => default,
        };
        if (definition is null || Resolve(definition) is not { } t || !t.IsSubclassOf(typeof(MulticastDelegate)) || t.GetGenericArguments().Length != args.Length) return null;
        if (t.GetMethod("Invoke") is not { } invoke) return null;
        return ([.. invoke.GetParameters().Select(p => TreeType(p, args))], TreeType(invoke.ReturnType, args));
    }
}
