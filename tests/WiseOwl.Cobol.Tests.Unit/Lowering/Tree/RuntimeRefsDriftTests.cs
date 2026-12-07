// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE TREE-TYPED RUNTIME CATALOGUE CANNOT DRIFT FROM THE RUNTIME (kb/Work PB6870; DESIGN-emit-tree.md section 4). <c>RuntimeRefs</c> is generated from the runtime's compiled symbols
/// (<c>RuntimeRefsRenderer</c>), so it cannot name a member that is not there when it is built; these tests hold what a generator cannot: that the reference IS the member a reader of
/// the built assembly finds (name, staticness, parameter and return types, by-ref kinds, optional parameters' defaults, accessors), that every runtime member the C# back end's
/// <c>RuntimeApi</c> names has a reference, and that the CIL catalogue and this one hold the same members.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RuntimeRefsDriftTests
{
    private const string RuntimeAssemblyName = "WiseOwl.Cobol.Runtime";

    private static readonly Assembly Runtime = typeof(CobolNum).Assembly;

    private static readonly BindingFlags Declared = BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static | BindingFlags.DeclaredOnly;

    private static IReadOnlyList<(string Name, EmitValue Reference)> References => [.. RuntimeRefs.All];

    // ── every reference is the member the built runtime holds ────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void EveryReference_ResolvesAgainstTheBuiltRuntime()
    {
        var findings = new List<string>();
        foreach ((string name, EmitValue reference) in References)
        {
            try { Check(reference, findings, name); }
            catch (Exception why) { findings.Add($"{name}: {why.GetType().Name}: {why.Message}"); }
        }
        Assert.True(findings.Count == 0, string.Join("\n", findings.Take(20)) + $"\n({findings.Count} findings of {References.Count} references)");
    }

    [Fact]
    public void TheCatalogue_HoldsEveryKindOfMember_AndTheShapesTheTreeStates()
    {
        var references = References.Select(r => r.Reference).ToList();
        Assert.Contains(references, r => r is MethodRef { IsStatic: true, Role: MethodRole.Ordinary });
        Assert.Contains(references, r => r is MethodRef { IsStatic: false, Role: MethodRole.Ordinary });
        Assert.Contains(references, r => r is MethodRef { Role: MethodRole.Getter });
        Assert.Contains(references, r => r is MethodRef { Role: MethodRole.Setter });
        Assert.Contains(references, r => r is MethodRef { Role: MethodRole.Initializer });
        Assert.Contains(references, r => r is MethodRef { Role: MethodRole.Operator });
        Assert.Contains(references, r => r is MethodRef { GenericArity: > 0 });
        Assert.Contains(references, r => r is MethodRef { Defaults.Length: > 0 });
        Assert.Contains(references, r => r is MethodRef m && m.ParameterTypes.Any(p => p is ByRefType { Kind: EmitRefKind.Out }));
        Assert.Contains(references, r => r is MethodRef { IsParams: true });
        Assert.Contains(references, r => r is CtorRef);
        Assert.Contains(references, r => r is CtorRef { Defaults.Length: > 0 });
        Assert.Contains(references, r => r is FieldRef { IsStatic: true });
        Assert.Contains(references, r => r is FieldRef { IsStatic: false });
        Assert.Contains(references, r => r is PropertyRef { Getter: not null, Setter: not null, InitOnly: false });
        Assert.Contains(references, r => r is PropertyRef { InitOnly: true });
        Assert.Contains(references, r => r is PropertyRef { Setter: null });
        Assert.Contains(references, r => r is MethodRef m && m.DeclaringType is RuntimeType { Type.Arity: > 0 });
    }

    [Fact]
    public void AMemberOfAGenericType_IsHeldOnTheOpenDefinition_AndAppliedWithOn()
    {
        var open = RuntimeRefs.CarrierLanding_1.Instance;
        Assert.Equal(new RuntimeType(new TypeRef(RuntimeAssemblyName, RuntimeAssemblyName, "CarrierLanding`1", 1)), open.DeclaringType);
        var applied = open.On(new PrimitiveType(Primitive.Int64));
        Assert.Equal("WiseOwl.Cobol.Runtime:WiseOwl.Cobol.Runtime.CarrierLanding`1<long>", EmitTypeText.Format(applied.DeclaringType));
        Assert.Equal(open.Name, applied.Name);
    }

    [Fact]
    public void TheTypesTable_HoldsEachTypeOnce_AndEveryTypeAMemberDeclaresIsInIt()
    {
        var types = RuntimeRefs.AllTypes.ToList();
        Assert.Equal(types.Count, types.Select(t => t.Name).Distinct().Count());
        var known = new HashSet<string>(types.Select(t => EmitTypeText.Format(t.Type)));
        foreach ((string name, EmitValue reference) in References)
        {
            EmitType declaring = reference switch { MethodRef m => m.DeclaringType, CtorRef c => c.DeclaringType, FieldRef f => f.DeclaringType, PropertyRef p => p.DeclaringType, _ => throw new InvalidOperationException(name) };
            Assert.True(known.Contains(EmitTypeText.Format(declaring)), $"{name} declares a type absent from RuntimeRefs.AllTypes");
        }
    }

    // ── the runtime members RuntimeApi names ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A runtime member as <c>RuntimeApi</c> names it: <c>nameof(Type.Member)</c> or the text it writes (<c>CobolDec.FromParsed(</c>, <c>CarrierLanding&lt;long&gt;.Instance</c>), also in a comment.</summary>
    private static readonly Regex NameofAnchor = new(@"nameof\(\s*([A-Za-z_][A-Za-z0-9_]*)\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)\s*\)", RegexOptions.Compiled);

    /// <summary>A string literal's text, escapes and interpolation holes included (a hole's own quotes end the literal early, which only shortens what is read).</summary>
    private static readonly Regex StringLiteral = new(@"""(?:[^""\x5C\n]|\x5C.)*""", RegexOptions.Compiled);

    private static readonly Regex MemberName = new(@"\b([A-Z][A-Za-z0-9_]*)(?:<[^<>]*>)?\s*\.\s*([A-Za-z_][A-Za-z0-9_]*)\b", RegexOptions.Compiled);

    /// <summary>Runtime members <c>RuntimeApi</c> READS while it lowers, inside an interpolation hole, and writes only their VALUE into the text: the program carries the
    /// number, never a call. Each is named with why.</summary>
    private static readonly HashSet<string> CompileTimeReads = new(StringComparer.Ordinal)
    {
        "RuntimeAbi.Version",   // the registered ABI version, written as a string literal
        "RuntimeAbi.CallAbi",   // the registered call ABI, written as its number
    };

    [Fact]
    public void EveryRuntimeMember_RuntimeApiNames_HasACatalogueReference()
    {
        // a generic type and its twin of another arity share a simple name: every candidate that declares the member must hold its reference
        var typesByName = Runtime.GetExportedTypes().Where(t => !t.IsNested).GroupBy(t => t.Name.Split('`')[0]).ToDictionary(g => g.Key, g => g.ToList());
        var referencesByType = References.GroupBy(r => TypeOf(r.Reference)).ToDictionary(g => g.Key, g => g.Select(r => NameOfMember(r.Reference)).ToHashSet(StringComparer.Ordinal));
        string text = File.ReadAllText(Path.Combine(TestRepo.Src("WiseOwl.Cobol.Lowering"), "Roslyn", "RuntimeApi.cs"));
        var missing = new SortedSet<string>(StringComparer.Ordinal);
        int anchors = 0, twins = 0;
        // the names the emitted text carries: a nameof anchor anywhere in code, and a Type.Member written inside a string literal; a comment, and a call the compiler itself
        // makes while it lowers (CobolCallException.CanCarry), is no emitted reference
        string code = string.Join('\n', text.Split('\n').Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal)));
        var named = NameofAnchor.Matches(code).Concat(StringLiteral.Matches(code).SelectMany(l => MemberName.Matches(l.Value))).ToList();
        foreach (Match m in named)
        {
            if (!typesByName.TryGetValue(m.Groups[1].Value, out var candidates)) continue;   // not a runtime type (a lowering's own, a BCL one)
            string member = m.Groups[2].Value;
            if (CompileTimeReads.Contains(m.Groups[1].Value + "." + member)) continue;
            foreach (Type type in candidates)
            {
                MemberInfo[] found = type.GetMember(member, BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static | BindingFlags.DeclaredOnly);
                if (found.Length == 0 || found.All(f => f is Type or FieldInfo { IsLiteral: true })) continue;   // a nested type, an enum member or a const: a Constant of the tree, never a reference
                anchors++;
                if (candidates.Count > 1) twins++;
                if (!referencesByType.TryGetValue(type.Namespace + "." + type.Name, out var names) || !(names.Contains(member) || names.Contains("get_" + member)))
                    missing.Add($"{type.Name}.{member}");
            }
        }
        Assert.True(anchors > 500, $"only {anchors} names were read: the pattern no longer reads RuntimeApi");
        Assert.True(twins > 0, "no generic twin was met: the arity resolution is no longer exercised");
        Assert.True(missing.Count == 0, "runtime members RuntimeApi names that RuntimeRefs holds no reference for (mark each [GeneratedCodeCallable]):\n" + string.Join("\n", missing));
    }

    /// <summary>
    /// ⛔ A SHORTENED CALL MEANS WHAT THE FULL ONE DID. The C# printer leaves out each last argument equal to its parameter's default; C# then picks the overload from the shorter
    /// list. So for every member with defaults and every shortening of it (the first <c>kept</c> parameters, <c>kept</c> from its required count up), no OTHER overload of the
    /// same name and staticness may be applicable to those leading parameter types: another overload that accepts the list could be preferred (it needs fewer defaults) or make
    /// the call ambiguous. A runtime overload added later that does is a red here, never a silently different call.
    /// </summary>
    [Fact]
    public void ACallTheCSharpPrinterShortens_IsApplicableToNoOtherOverload()
    {
        var findings = new List<string>();
        int checkedMembers = 0;
        foreach ((string name, EmitValue reference) in References)
        {
            (EmitType declaring, string method, bool isStatic, ImmutableArray<EmitType> parameters, ImmutableArray<ParameterDefault> defaults) = reference switch
            {
                MethodRef m => (m.DeclaringType, m.Name, m.IsStatic, m.ParameterTypes, m.Defaults),
                CtorRef c => (c.DeclaringType, ".ctor", false, c.ParameterTypes, c.Defaults),
                _ => (null!, "", false, default, default),
            };
            if (declaring is null || defaults.IsDefaultOrEmpty) continue;
            checkedMembers++;
            var siblings = References.Select(r => r.Reference).Where(r => !ReferenceEquals(r, reference) && SameName(r, declaring, method, isStatic)).ToList();
            for (int kept = parameters.Length - defaults.Length; kept < parameters.Length; kept++)
            {
                foreach (EmitValue other in siblings)
                {
                    (ImmutableArray<EmitType> otherParameters, ImmutableArray<ParameterDefault> otherDefaults) = other switch
                    {
                        MethodRef m => (m.ParameterTypes, m.Defaults),
                        CtorRef c => (c.ParameterTypes, c.Defaults),
                        _ => throw new InvalidOperationException(),
                    };
                    int otherRequired = otherParameters.Length - otherDefaults.Length;
                    if (otherParameters.Length < kept || otherRequired > kept) continue;
                    if (Enumerable.Range(0, kept).All(i => Text(otherParameters[i]) == Text(parameters[i])))
                        findings.Add($"{name}: a call shortened to its first {kept} argument(s) is also applicable to another overload of {EmitTypeText.Format(declaring)}.{method}");
                }
            }
        }
        Assert.True(checkedMembers > 50, $"only {checkedMembers} members with defaults were read");
        Assert.True(findings.Count == 0, string.Join("\n", findings.Distinct().Take(20)) + $"\n({findings.Distinct().Count()} findings)");
    }

    private static bool SameName(EmitValue r, EmitType declaring, string method, bool isStatic) => r switch
    {
        MethodRef m => method != ".ctor" && m.Name == method && m.IsStatic == isStatic && EmitTypeText.Same(m.DeclaringType, declaring),
        CtorRef c => method == ".ctor" && EmitTypeText.Same(c.DeclaringType, declaring),
        _ => false,
    };

    [Fact]
    public void TheTreeCatalogue_AndTheCilCatalogue_HoldTheSameRuntimeMembers()
    {
        int tree = References.Count(r => r.Reference is MethodRef or CtorRef or FieldRef);
        int cil = RuntimeMembers.AllMembers.Count(m => m.Declaring.Assembly == RuntimeAssemblyName);
        Assert.Equal(cil, tree);
    }

    // ── reading a reference against reflection ───────────────────────────────────────────────────────────────────────────────────────────────

    private static string TypeOf(EmitValue reference)
    {
        EmitType declaring = reference switch { MethodRef m => m.DeclaringType, CtorRef c => c.DeclaringType, FieldRef f => f.DeclaringType, PropertyRef p => p.DeclaringType, _ => throw new InvalidOperationException() };
        TypeRef type = ((RuntimeType)declaring).Type;
        return type.Namespace + "." + type.Name;
    }

    private static string NameOfMember(EmitValue reference) => reference switch
    {
        MethodRef m => m.Name,
        CtorRef => ".ctor",
        FieldRef f => f.Name,
        PropertyRef p => p.Name,
        _ => throw new InvalidOperationException(),
    };

    private static Type DeclaringOf(EmitType declaring)
    {
        TypeRef type = ((RuntimeType)(declaring is GenericInstance g ? g.Definition : declaring)).Type;
        Assert.Equal(RuntimeAssemblyName, type.Assembly);
        return Runtime.GetType((type.Namespace.Length == 0 ? "" : type.Namespace + ".") + type.Name, throwOnError: true)!;
    }

    private static void Check(EmitValue reference, List<string> findings, string name)
    {
        void Fail(string why) => findings.Add($"{name}: {why}");
        switch (reference)
        {
            case MethodRef method:
            {
                Type type = DeclaringOf(method.DeclaringType);
                var found = type.GetMethods(Declared).Where(m => m.Name == method.Name && m.IsStatic == method.IsStatic && Matches(m, method.ParameterTypes, method.ReturnType, method.GenericArity)).ToList();
                if (found.Count != 1) { Fail($"{found.Count} methods of {type.Name} match {method.Name}"); return; }
                CheckDefaults(found[0].GetParameters(), method.Defaults, Fail);
                if (IsParams(found[0].GetParameters()) != method.IsParams) Fail("params-ness differs");
                MethodRole expected = RoleOf(found[0]);
                if (expected != method.Role) Fail($"role {method.Role}, the member is {expected}");
                break;
            }
            case CtorRef ctor:
            {
                Type type = DeclaringOf(ctor.DeclaringType);
                var found = type.GetConstructors(Declared).Where(c => !c.IsStatic && Matches(c, ctor.ParameterTypes, null, 0)).ToList();
                if (found.Count != 1) { Fail($"{found.Count} constructors of {type.Name} match"); return; }
                CheckDefaults(found[0].GetParameters(), ctor.Defaults, Fail);
                if (IsParams(found[0].GetParameters()) != ctor.IsParams) Fail("params-ness differs");
                break;
            }
            case FieldRef field:
            {
                FieldInfo? found = DeclaringOf(field.DeclaringType).GetField(field.Name, Declared);
                if (found is null) Fail("no such field");
                else if (found.IsStatic != field.IsStatic || Text(Shape(found.FieldType)) != Text(field.Type)) Fail("staticness or type differs");
                break;
            }
            case PropertyRef property:
            {
                PropertyInfo? found = DeclaringOf(property.DeclaringType).GetProperty(property.Name, Declared);
                if (found is null) { Fail("no such property"); return; }
                if (Text(Shape(found.PropertyType)) != Text(property.Type)) Fail("type differs");
                MethodInfo? getter = found.GetMethod is { IsPublic: true } g ? g : null, setter = found.SetMethod is { IsPublic: true } t ? t : null;   // the catalogue holds public accessors only
                if (getter?.Name != property.Getter?.Name || setter?.Name != property.Setter?.Name) Fail("accessors differ");
                bool init = setter?.ReturnParameter.GetRequiredCustomModifiers().Any(m => m.Name == "IsExternalInit") == true;
                if (init != property.InitOnly) Fail("init-only differs");
                break;
            }
            default: Fail("not a member reference"); break;
        }
    }

    private static bool IsParams(ParameterInfo[] parameters) =>
        parameters.Length > 0 && parameters[^1].GetCustomAttributes(inherit: false).Any(a => a.GetType().Name is "ParamArrayAttribute" or "ParamCollectionAttribute");

    private static MethodRole RoleOf(MethodInfo method) =>
        method.IsSpecialName && method.Name.StartsWith("get_", StringComparison.Ordinal) ? MethodRole.Getter
        : method.IsSpecialName && method.Name.StartsWith("set_", StringComparison.Ordinal)
            ? (method.ReturnParameter.GetRequiredCustomModifiers().Any(m => m.Name == "IsExternalInit") ? MethodRole.Initializer : MethodRole.Setter)
        : method.IsSpecialName && method.Name.StartsWith("op_", StringComparison.Ordinal) ? MethodRole.Operator
        : MethodRole.Ordinary;

    private static void CheckDefaults(ParameterInfo[] parameters, System.Collections.Immutable.ImmutableArray<ParameterDefault> defaults, Action<string> fail)
    {
        var optional = parameters.Where(p => p.HasDefaultValue).ToList();
        if (optional.Count != defaults.Length) fail($"{defaults.Length} defaults, the member has {optional.Count}");
        foreach (ParameterDefault d in defaults)
        {
            ParameterInfo p = parameters[d.Position];
            object? value = p.RawDefaultValue;
            if (p.Name != d.Name || !p.HasDefaultValue || !d.Matches(value is DBNull or Missing ? null : value)) fail($"default of {d.Name} differs");
        }
    }

    private static bool Matches(MethodBase method, System.Collections.Immutable.ImmutableArray<EmitType> parameters, EmitType? returns, int arity)
    {
        ParameterInfo[] actual = method.GetParameters();
        if (actual.Length != parameters.Length || (method is MethodInfo && method.GetGenericArguments().Length != arity)) return false;
        for (int i = 0; i < actual.Length; i++)
            if (Text(Shape(actual[i])) != Text(parameters[i])) return false;
        return returns is null || (method is MethodInfo m && Text(Shape(m.ReturnType, m.ReturnParameter.IsIn ? EmitRefKind.In : EmitRefKind.Ref)) == Text(returns));
    }

    private static EmitType Shape(ParameterInfo parameter) =>
        parameter.ParameterType.IsByRef ? Shape(parameter.ParameterType, parameter.IsOut ? EmitRefKind.Out : parameter.IsIn ? EmitRefKind.In : EmitRefKind.Ref) : Shape(parameter.ParameterType);

    /// <summary>The tree's type for a reflected one: the same identity the generator writes from the symbol. The assembly is not compared for a base-library type (reference assemblies and
    /// the implementation assembly name one type differently); a runtime type's is.</summary>
    private static EmitType Shape(Type type, EmitRefKind byRef = EmitRefKind.Ref)
    {
        if (type.IsByRef) return new ByRefType(Shape(type.GetElementType()!), byRef);
        if (type.IsArray) return new ArrayType(Shape(type.GetElementType()!));
        if (type.IsGenericParameter) return new GenericParameter(type.GenericParameterPosition, type.DeclaringMethod is null ? GenericOwner.Type : GenericOwner.Method);
        if (type.IsConstructedGenericType) return new GenericInstance(Shape(type.GetGenericTypeDefinition()), [.. type.GetGenericArguments().Select(a => Shape(a))]);
        if (Primitives.TryGetValue(type, out Primitive primitive)) return new PrimitiveType(primitive);
        string name = type.Name;
        for (Type? outer = type.DeclaringType; outer is not null; outer = outer.DeclaringType) name = outer.Name + "+" + name;
        string ns = (type.DeclaringType is null ? type : OutermostOf(type)).Namespace ?? "";
        return new RuntimeType(new TypeRef(type.Assembly.GetName().Name == RuntimeAssemblyName ? RuntimeAssemblyName : "base", ns, name, type.IsGenericTypeDefinition ? type.GetGenericArguments().Length : 0));
    }

    private static Type OutermostOf(Type type)
    {
        while (type.DeclaringType is { } outer) type = outer;
        return type;
    }

    /// <summary>The comparison text: <see cref="EmitTypeText.Format"/> with every non-runtime assembly name made one.</summary>
    private static string Text(EmitType type) => type switch
    {
        RuntimeType r when r.Type.Assembly != RuntimeAssemblyName => EmitTypeText.Format(new RuntimeType(r.Type with { Assembly = "base" })),
        ArrayType a => Text(a.Element) + "[]",
        ByRefType b => b.Kind.ToString().ToLowerInvariant() + " " + Text(b.Element),
        GenericInstance g => Text(g.Definition) + "<" + string.Join(", ", g.Args.Select(Text)) + ">",
        _ => EmitTypeText.Format(type),
    };

    private static readonly Dictionary<Type, Primitive> Primitives = new()
    {
        [typeof(void)] = Primitive.Void, [typeof(bool)] = Primitive.Boolean, [typeof(char)] = Primitive.Char, [typeof(sbyte)] = Primitive.SByte, [typeof(byte)] = Primitive.Byte,
        [typeof(short)] = Primitive.Int16, [typeof(ushort)] = Primitive.UInt16, [typeof(int)] = Primitive.Int32, [typeof(uint)] = Primitive.UInt32, [typeof(long)] = Primitive.Int64,
        [typeof(ulong)] = Primitive.UInt64, [typeof(Int128)] = Primitive.Int128, [typeof(UInt128)] = Primitive.UInt128, [typeof(float)] = Primitive.Single, [typeof(double)] = Primitive.Double,
        [typeof(decimal)] = Primitive.Decimal, [typeof(string)] = Primitive.String, [typeof(object)] = Primitive.Object,
    };
}
