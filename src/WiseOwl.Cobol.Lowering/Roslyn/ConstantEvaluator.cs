// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Numerics;
using System.Reflection;

using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// Evaluates a <see cref="ConstantNode"/> by calling the runtime (<see cref="ConstantFold"/> says why that is the whole
/// point): a static call resolves to a public static member of one of <see cref="Scope"/>'s runtime types by the C# overload rule's
/// essentials (an exact match beats a widening, a widening beats a user-defined implicit conversion, a tie is not a decision), and runs.
/// Whatever it cannot resolve unambiguously, or cannot prove is the call the C# compiler would bind, it declines (<see cref="FoldDeclined"/>) and
/// the program keeps its run-time call; a wrong resolution cannot be silent because <c>ConstantFoldDifferentialTests</c> runs every function
/// both ways.
/// </summary>
internal static class ConstantEvaluator
{
    /// <summary>The types a rendered intrinsic call can name: the runtime's numeric and text carriers and the function bodies, and the two
    /// 128-bit integers of the BCL. No I/O, run-unit or program-state type is in scope.</summary>
    private static readonly Dictionary<string, Type> Scope = new(StringComparer.Ordinal)
    {
        [nameof(NumericArguments)] = typeof(NumericArguments),
        [nameof(NumericResults)] = typeof(NumericResults),
        [nameof(NumericFunctions)] = typeof(NumericFunctions),
        [nameof(StatisticalFunctions)] = typeof(StatisticalFunctions),
        [nameof(FinancialFunctions)] = typeof(FinancialFunctions),
        [nameof(TrigonometricFunctions)] = typeof(TrigonometricFunctions),
        [nameof(SelectionFunctions)] = typeof(SelectionFunctions),
        [nameof(NumvalFunctions)] = typeof(NumvalFunctions),
        [nameof(TextFunctions)] = typeof(TextFunctions),
        [nameof(ConversionFunctions)] = typeof(ConversionFunctions),
        [nameof(DateTimeFunctions)] = typeof(DateTimeFunctions),
        [nameof(CobolNum)] = typeof(CobolNum),
        [nameof(DeviceNumber)] = typeof(DeviceNumber),
        [nameof(FixedPointStore)] = typeof(FixedPointStore),
        [nameof(NumericImage)] = typeof(NumericImage),
        [nameof(NumericText)] = typeof(NumericText),
        [nameof(ZonedImage)] = typeof(ZonedImage),
        [nameof(CobolDec)] = typeof(CobolDec),
        [nameof(CobolExact)] = typeof(CobolExact),
        [nameof(CobolWide)] = typeof(CobolWide),
        [nameof(CobolString)] = typeof(CobolString),
        [nameof(DecArithmetic)] = typeof(DecArithmetic),
        [typeof(FunctionValueField).Name] = typeof(FunctionValueField),
        [nameof(CobolRounding)] = typeof(CobolRounding),
        [nameof(Int128)] = typeof(Int128),
        [nameof(UInt128)] = typeof(UInt128),
    };

    /// <summary>The segments of the namespaces the types of <see cref="Scope"/> are in.</summary>
    private static readonly HashSet<string> NamespaceSegments = [.. Scope.Values.SelectMany(t => t.Namespace!.Split('.'))];

    private static readonly Dictionary<string, Type> Keywords = new(StringComparer.Ordinal)
    {
        ["sbyte"] = typeof(sbyte), ["byte"] = typeof(byte), ["short"] = typeof(short), ["ushort"] = typeof(ushort),
        ["int"] = typeof(int), ["uint"] = typeof(uint), ["long"] = typeof(long), ["ulong"] = typeof(ulong),
        ["char"] = typeof(char), ["double"] = typeof(double), ["float"] = typeof(float), ["decimal"] = typeof(decimal),
        ["bool"] = typeof(bool), ["string"] = typeof(string),
    };

    /// <summary>The widening conversions of the C# numeric types (the C# language specification, implicit numeric conversions), the ones that are not user-defined operators.</summary>
    private static readonly Dictionary<Type, Type[]> Widening = new()
    {
        [typeof(sbyte)] = [typeof(short), typeof(int), typeof(long), typeof(float), typeof(double), typeof(decimal)],
        [typeof(byte)] = [typeof(short), typeof(ushort), typeof(int), typeof(uint), typeof(long), typeof(ulong), typeof(float), typeof(double), typeof(decimal)],
        [typeof(short)] = [typeof(int), typeof(long), typeof(float), typeof(double), typeof(decimal)],
        [typeof(ushort)] = [typeof(int), typeof(uint), typeof(long), typeof(ulong), typeof(float), typeof(double), typeof(decimal)],
        [typeof(int)] = [typeof(long), typeof(float), typeof(double), typeof(decimal)],
        [typeof(uint)] = [typeof(long), typeof(ulong), typeof(float), typeof(double), typeof(decimal)],
        [typeof(long)] = [typeof(float), typeof(double), typeof(decimal)],
        [typeof(ulong)] = [typeof(float), typeof(double), typeof(decimal)],
        [typeof(char)] = [typeof(ushort), typeof(int), typeof(uint), typeof(long), typeof(ulong), typeof(float), typeof(double), typeof(decimal)],
        [typeof(float)] = [typeof(double)],
    };

    /// <summary>A value with the static type the expression has in C#.</summary>
    internal readonly record struct Typed(object? Value, Type? Type);

    /// <summary>A collection expression whose element type its parameter supplies.</summary>
    private sealed record Pending(Typed[] Items);

    /// <summary>The value and static type of <paramref name="node"/>, the one expression of a rendered call.</summary>
    public static (object? Value, Type? Type) Evaluate(ConstantNode node)
    {
        var t = Eval(node);
        if (t.Value is Pending) throw new FoldDeclined("a collection expression has no type of its own");
        return (t.Value, t.Type);
    }

    private static Typed Eval(ConstantNode node)
    {
        switch (node)
        {
            case ConstantNode.Literal l:
                if (l.Value is float) throw new FoldDeclined("a binary32 constant has no literal this fold writes");
                return new Typed(l.Value, l.Value?.GetType());
            case ConstantNode.Negate n: return Negate(Eval(n.Operand));
            case ConstantNode.Cast c: return CastTo(TypeOf(c.TypeParts), Eval(c.Operand));
            case ConstantNode.Collection c: return new Typed(new Pending([.. c.Items.Select(Eval)]), null);
            case ConstantNode.NewArray a: return NewArray(a);
            case ConstantNode.Member m: return MemberOf(m.Parts);
            case ConstantNode.Parenthesis p: return Eval(p.Inner);
            case ConstantNode.Call call:
            {
                var type = TypeOf(call.Parts[..^1]);
                string name = call.Parts[^1];
                var candidates = type.GetMethods(BindingFlags.Public | BindingFlags.Static)
                    .Where(m => m.Name == name && IsCallable(m)).ToArray<MethodBase>();
                return Invoke(candidates, null, Arguments(call.Arguments), $"{type.Name}.{name}");
            }
            case ConstantNode.Construct k:
            {
                var type = TypeOf(k.TypeParts);
                var ctors = type.GetConstructors(BindingFlags.Public | BindingFlags.Instance).Where(IsCallable).ToArray<MethodBase>();
                return Invoke(ctors, null, Arguments(k.Arguments), $"new {type.Name}");
            }
            case ConstantNode.InstanceCall ic:
            {
                var target = Eval(ic.Target);
                var type = InScope(target);
                var candidates = type.GetMethods(BindingFlags.Public | BindingFlags.Instance)
                    .Where(m => m.Name == ic.Name && IsCallable(m)).ToArray<MethodBase>();
                return Invoke(candidates, target.Value, Arguments(ic.Arguments), $"{type.Name}.{ic.Name}");
            }
            case ConstantNode.Property pr:
            {
                var target = Eval(pr.Target);
                var type = InScope(target);
                var property = type.GetProperty(pr.Name, BindingFlags.Public | BindingFlags.Instance);
                if (property is not { CanRead: true } || property.GetIndexParameters().Length != 0) throw new FoldDeclined($"{type.Name}.{pr.Name} is not a property");
                var rt = property.PropertyType;
                if (rt == typeof(double) || rt == typeof(float)) throw new FoldDeclined("a binary64 property is not marked correctly rounded");
                return new Typed(property.GetValue(target.Value), rt);
            }
            default: throw new FoldDeclined("unsupported node");
        }
    }

    private static Args Arguments(ConstantNode.Argument[] written)
    {
        var positional = new List<Typed>();
        Dictionary<string, Typed>? named = null;
        foreach (var a in written)
        {
            var v = Eval(a.Value);
            if (a.Name is null)
            {
                if (named is not null) throw new FoldDeclined("a positional argument after a named one");
                positional.Add(v);
            }
            else (named ??= new Dictionary<string, Typed>(StringComparer.Ordinal))[a.Name] = v;
        }
        return new Args([.. positional], named);
    }

    /// <summary>The call's arguments: the positional ones in order, then those given by parameter name.</summary>
    private sealed record Args(Typed[] Positional, Dictionary<string, Typed>? Named);

    /// <summary>The type of an instance a member is read from, which must be one of <see cref="Scope"/>'s: no other object is ever called.</summary>
    private static Type InScope(Typed target)
    {
        var type = target.Type;
        if (type is null || target.Value is null || !Scope.ContainsValue(type)) throw new FoldDeclined("a member of a value outside the constant types");
        return type;
    }

    /// <summary>Every method the evaluator can call that returns a binary64 value: the ones that need the <see cref="CorrectlyRoundedAttribute"/> mark to fold. The drift test
    /// <c>CorrectlyRoundedDriftTests</c> reads their IL to hold the mark to the property it states.</summary>
    internal static IEnumerable<MethodInfo> Binary64Bodies() => Scope.Values.Distinct()
        .Where(t => t.Assembly == typeof(CorrectlyRoundedAttribute).Assembly)
        .SelectMany(t => t.GetMethods(BindingFlags.Public | BindingFlags.Static | BindingFlags.Instance | BindingFlags.DeclaredOnly))
        .Where(m => IsCallable(m) && m.ReturnType == typeof(double));

    /// <summary>Can this member be called here? A generic method is not, nor one with a by-reference, pointer or ref-struct parameter other than
    /// <c>ReadOnlySpan&lt;T&gt;</c>, or a ref-struct result. A method whose name says locale takes the host's collation and culture data, which are those of the
    /// machine that runs the program, never the machine that compiled it.</summary>
    private static bool IsCallable(MethodBase m) =>
        !m.IsGenericMethodDefinition
        && !m.Name.Contains("Locale", StringComparison.Ordinal)
        && m.GetParameters().All(p => !p.ParameterType.IsByRef && !p.ParameterType.IsPointer && (!p.ParameterType.IsByRefLike || SpanElement(p.ParameterType) is not null))
        && (m is not MethodInfo { ReturnType.IsByRefLike: true });

    /// <summary>T of a <c>ReadOnlySpan&lt;T&gt;</c> parameter type (the one ref struct a runtime body takes: its <c>params</c> and list
    /// arguments), else null. A ref struct cannot be boxed for reflection, so <see cref="Call"/> builds the span in a dynamic method.</summary>
    private static Type? SpanElement(Type t) => t.IsGenericType && t.GetGenericTypeDefinition() == typeof(ReadOnlySpan<>) ? t.GetGenericArguments()[0] : null;

    /// <summary>The element type of the array a list parameter is, for an array or a <c>ReadOnlySpan&lt;T&gt;</c>; else null.</summary>
    private static Type? ListElement(Type t) => t.IsArray ? t.GetElementType() : SpanElement(t);

    private static Type TypeOf(string[] parts)
    {
        int i = 0;
        // Generated code may write the namespace of a type in scope out ("global::System.Int128").
        while (i < parts.Length - 1 && NamespaceSegments.Contains(parts[i])) i++;
        if (i >= parts.Length) throw new FoldDeclined("empty type name");
        if (parts.Length == 1 && Keywords.TryGetValue(parts[0], out var primitive)) return primitive;
        if (!Scope.TryGetValue(parts[i], out var type)) throw new FoldDeclined($"{parts[i]} is not a constant type");
        for (i++; i < parts.Length; i++)
            type = type.GetNestedType(parts[i], BindingFlags.Public) ?? throw new FoldDeclined($"{parts[i]} is not a nested type");
        return type;
    }

    private static Typed MemberOf(string[] parts)
    {
        if (parts.Length < 2) throw new FoldDeclined($"{parts[0]} is a name of the program, not a constant");
        var type = TypeOf(parts[..^1]);
        string name = parts[^1];
        if (type.IsEnum)
        {
            if (!Enum.IsDefined(type, name)) throw new FoldDeclined($"{name} is not a member of {type.Name}");
            return new Typed(Enum.Parse(type, name), type);
        }
        var field = type.GetField(name, BindingFlags.Public | BindingFlags.Static);
        if (field is not null) return new Typed(field.GetValue(null), field.FieldType);
        var property = type.GetProperty(name, BindingFlags.Public | BindingFlags.Static);
        if (property is { CanRead: true } && property.GetIndexParameters().Length == 0) return new Typed(property.GetValue(null), property.PropertyType);
        throw new FoldDeclined($"{type.Name}.{name} is not a constant member");
    }

    private static Typed NewArray(ConstantNode.NewArray a)
    {
        var element = TypeOf(a.ElementTypeParts);
        var array = Array.CreateInstance(element, a.Items.Length);
        for (int i = 0; i < a.Items.Length; i++)
        {
            if (!TryCoerce(Eval(a.Items[i]), element, out var converted, out _)) throw new FoldDeclined("array item does not convert");
            array.SetValue(converted, i);
        }
        return new Typed(array, array.GetType());
    }

    // ── Overload resolution ─────────────────────────────────────────────────────────────────────────────────

    private static Typed Invoke(MethodBase[] candidates, object? instance, Args args, string display)
    {
        MethodBase? best = null;
        object?[]? bestArgs = null;
        int bestCost = int.MaxValue;
        bool tie = false;
        foreach (var candidate in candidates)
        {
            if (!TryBind(candidate, args, out var callArgs, out int cost)) continue;
            if (cost < bestCost) { best = candidate; bestArgs = callArgs; bestCost = cost; tie = false; }
            else if (cost == bestCost) tie = true;
        }
        if (best is null) throw new FoldDeclined($"no overload of {display} takes these constants");
        if (tie) throw new FoldDeclined($"the overload of {display} is ambiguous among the constants");
        if (best is MethodInfo method)
        {
            var rt = method.ReturnType;
            if (rt == typeof(void)) throw new FoldDeclined("a procedure has no value");
            // IEC 60559 fixes the bits of its basic operations on every platform; the platform math library (sin, log, exp, pow) does not.
            if ((rt == typeof(double) || rt == typeof(float)) && method.GetCustomAttribute<CorrectlyRoundedAttribute>() is null)
                throw new FoldDeclined($"{display} returns binary64 and is not marked correctly rounded: it reaches the platform math library or a path the drift test cannot show free of it (RANDOM is one)");
            return new Typed(Call(method, instance, bestArgs!), rt);
        }
        var ctor = (ConstructorInfo)best;
        return new Typed(ctor.Invoke(bestArgs), ctor.DeclaringType);
    }

    /// <summary>Calls <paramref name="method"/>. A body with a <c>ReadOnlySpan&lt;T&gt;</c> parameter cannot go through <see cref="MethodBase.Invoke(object, object[])"/>
    /// (a ref struct has no box), so it is called by a dynamic method that wraps the array each such argument is.</summary>
    private static object? Call(MethodInfo method, object? instance, object?[] args)
    {
        var ps = method.GetParameters();
        if (!ps.Any(p => p.ParameterType.IsByRefLike)) return method.Invoke(instance, args);
        if (instance is not null) throw new FoldDeclined("an instance member with a span parameter");
        if (!s_spanCallers.TryGetValue(method, out var caller))
        {
            var dm = new System.Reflection.Emit.DynamicMethod("fold", typeof(object), [typeof(object?[])], typeof(ConstantEvaluator).Module, skipVisibility: true);
            var il = dm.GetILGenerator();
            for (int i = 0; i < ps.Length; i++)
            {
                il.Emit(System.Reflection.Emit.OpCodes.Ldarg_0);
                il.Emit(System.Reflection.Emit.OpCodes.Ldc_I4, i);
                il.Emit(System.Reflection.Emit.OpCodes.Ldelem_Ref);
                var pt = ps[i].ParameterType;
                if (SpanElement(pt) is { } element)
                {
                    var array = element.MakeArrayType();
                    il.Emit(System.Reflection.Emit.OpCodes.Castclass, array);
                    il.Emit(System.Reflection.Emit.OpCodes.Newobj, pt.GetConstructor([array])!);
                }
                else if (pt.IsValueType) il.Emit(System.Reflection.Emit.OpCodes.Unbox_Any, pt);
                else il.Emit(System.Reflection.Emit.OpCodes.Castclass, pt);
            }
            il.Emit(System.Reflection.Emit.OpCodes.Call, method);
            if (method.ReturnType == typeof(void)) il.Emit(System.Reflection.Emit.OpCodes.Ldnull);
            else if (method.ReturnType.IsValueType) il.Emit(System.Reflection.Emit.OpCodes.Box, method.ReturnType);
            il.Emit(System.Reflection.Emit.OpCodes.Ret);
            caller = (Func<object?[], object?>)dm.CreateDelegate(typeof(Func<object?[], object?>));
            s_spanCallers[method] = caller;
        }
        return caller(args);
    }

    private static readonly System.Collections.Concurrent.ConcurrentDictionary<MethodInfo, Func<object?[], object?>> s_spanCallers = new();

    private static bool TryBind(MethodBase m, Args args, out object?[] callArgs, out int cost)
    {
        var ps = m.GetParameters();
        callArgs = new object?[ps.Length];
        cost = 0;
        int last = ps.Length - 1;
        bool paramsLast = ps.Length > 0 && ListElement(ps[last].ParameterType) is not null
            && ps[last].GetCustomAttributes().Any(a => a is ParamArrayAttribute || a.GetType().Name == "ParamCollectionAttribute");

        // The normal form: one argument per parameter, the rest taken from defaults.
        if (args.Positional.Length <= ps.Length && TryBindForm(ps, args, paramsExpanded: false, out callArgs, out cost)) return true;
        if (paramsLast && args.Named is null && args.Positional.Length >= last && TryBindForm(ps, args, paramsExpanded: true, out callArgs, out int c2))
        {
            cost = c2 + 1;   // the expanded form of a params array is the worse match (the C# language specification, better function member)
            return true;
        }
        return false;
    }

    private static bool TryBindForm(ParameterInfo[] ps, Args all, bool paramsExpanded, out object?[] callArgs, out int cost)
    {
        var args = all.Positional;
        var named = all.Named;
        int used = 0;
        callArgs = new object?[ps.Length];
        cost = 0;
        int fixedCount = paramsExpanded ? ps.Length - 1 : ps.Length;
        for (int i = 0; i < fixedCount; i++)
        {
            if (i < args.Length)
            {
                if (!TryCoerce(args[i], ps[i].ParameterType, out callArgs[i], out int c)) return false;
                cost += c;
            }
            else if (named is not null && ps[i].Name is { } pn && named.TryGetValue(pn, out var byName))
            {
                if (!TryCoerce(byName, ps[i].ParameterType, out callArgs[i], out int c)) return false;
                cost += c;
                used++;
            }
            else if (ps[i].HasDefaultValue)
            {
                var d = ps[i].DefaultValue;
                if (d is DBNull or Missing) return false;
                var pt = ps[i].ParameterType;
                callArgs[i] = d is not null && pt.IsEnum && d.GetType() != pt ? Enum.ToObject(pt, d) : d;
                cost += 1;
            }
            else return false;
        }
        if (paramsExpanded)
        {
            var element = ListElement(ps[^1].ParameterType)!;
            var rest = args.Skip(fixedCount).ToArray();
            var array = Array.CreateInstance(element, rest.Length);
            for (int j = 0; j < rest.Length; j++)
            {
                if (!TryCoerce(rest[j], element, out var item, out int c)) return false;
                array.SetValue(item, j);
                cost += c;
            }
            callArgs[^1] = array;
        }
        else if (args.Length > ps.Length) return false;
        return named is null || used == named.Count;
    }

    /// <summary>Does <paramref name="from"/> convert implicitly to <paramref name="target"/> (the C# language specification, implicit conversions), and at what rank: 0 identical, 1 a
    /// reference or widening numeric conversion, 2 a user-defined implicit operator or an array-to-span conversion, 3 (plus its items' ranks) a collection expression into an array or span?</summary>
    private static bool TryCoerce(Typed from, Type target, out object? converted, out int cost)
    {
        converted = null;
        cost = 0;
        var value = from.Value;
        if (value is Pending pending)
        {
            var element = ListElement(target);
            if (element is null) return false;
            var array = Array.CreateInstance(element, pending.Items.Length);
            for (int i = 0; i < pending.Items.Length; i++)
            {
                if (!TryCoerce(pending.Items[i], element, out var item, out int c)) return false;
                array.SetValue(item, i);
                cost += c;
            }
            converted = array;
            cost += 3;
            return true;
        }
        if (value is Array carried && SpanElement(target) is { } spanOf && carried.GetType() == spanOf.MakeArrayType())
        {
            converted = carried;   // the array-to-span conversion (the C# language specification, implicit span conversion)
            cost = 2;
            return true;
        }
        if (value is null)
        {
            if (target.IsValueType && Nullable.GetUnderlyingType(target) is null) return false;
            return true;
        }
        var source = from.Type ?? value.GetType();
        if (source == target) { converted = value; return true; }
        var underlying = Nullable.GetUnderlyingType(target);
        if (underlying is not null)
        {
            if (!TryCoerce(from, underlying, out converted, out cost)) return false;
            cost += 1;
            return true;
        }
        if (Widening.TryGetValue(source, out var wider) && Array.IndexOf(wider, target) >= 0)
        {
            converted = Convert.ChangeType(value, target, CultureInfo.InvariantCulture);
            cost = 1;
            return true;
        }
        if (!target.IsValueType && target.IsAssignableFrom(source)) { converted = value; cost = 1; return true; }
        var op = FindImplicit(source, target);
        if (op is not null)
        {
            converted = op.Invoke(null, [value]);
            cost = 2;
            return true;
        }
        return false;
    }

    /// <summary>The user-defined implicit conversion from <paramref name="source"/> to <paramref name="target"/>, declared by either type.</summary>
    private static MethodInfo? FindImplicit(Type source, Type target)
    {
        foreach (var declaring in new[] { source, target })
            foreach (var m in declaring.GetMethods(BindingFlags.Public | BindingFlags.Static))
                if (m.Name == "op_Implicit" && m.ReturnType == target && m.GetParameters() is [{ } p] && p.ParameterType == source) return m;
        return null;
    }

    // ── Operators the renderer writes around a constant ────────────────────────────────────────────────────

    private static Typed Negate(Typed v) => v.Value switch
    {
        // The literal 2147483648 is a uint here and, negated, the int minimum: the C# rule for the one literal it admits (the C# language specification, unary minus).
        uint u when u == 2147483648u => new Typed(int.MinValue, typeof(int)),
        ulong ul when ul == 9223372036854775808UL => new Typed(long.MinValue, typeof(long)),
        int i when i != int.MinValue => new Typed(-i, typeof(int)),
        long l when l != long.MinValue => new Typed(-l, typeof(long)),
        decimal d => new Typed(-d, typeof(decimal)),
        double r => new Typed(-r, typeof(double)),
        Int128 w when w != Int128.MinValue => new Typed(-w, typeof(Int128)),
        _ => throw new FoldDeclined("unsupported negation"),
    };

    /// <summary>An explicit conversion of an integral value to an integral type or decimal, in range only: a value that would wrap or truncate is not modelled (the run-time call
    /// stays).</summary>
    private static Typed CastTo(Type target, Typed v)
    {
        if (v.Value is null || v.Value is Pending) throw new FoldDeclined("unsupported cast operand");
        if (!TryBig(v.Value, out var big)) throw new FoldDeclined("a cast of a non-integral value");
        object? r = target switch
        {
            _ when target == typeof(sbyte) && big >= sbyte.MinValue && big <= sbyte.MaxValue => (sbyte)big,
            _ when target == typeof(byte) && big >= byte.MinValue && big <= byte.MaxValue => (byte)big,
            _ when target == typeof(short) && big >= short.MinValue && big <= short.MaxValue => (short)big,
            _ when target == typeof(ushort) && big >= ushort.MinValue && big <= ushort.MaxValue => (ushort)big,
            _ when target == typeof(int) && big >= int.MinValue && big <= int.MaxValue => (int)big,
            _ when target == typeof(uint) && big >= uint.MinValue && big <= uint.MaxValue => (uint)big,
            _ when target == typeof(long) && big >= long.MinValue && big <= long.MaxValue => (long)big,
            _ when target == typeof(ulong) && big >= ulong.MinValue && big <= ulong.MaxValue => (ulong)big,
            _ when target == typeof(char) && big >= char.MinValue && big <= char.MaxValue => (char)big,
            _ when target == typeof(Int128) && big >= (BigInteger)Int128.MinValue && big <= (BigInteger)Int128.MaxValue => (Int128)big,
            _ when target == typeof(UInt128) && big >= 0 && big <= (BigInteger)UInt128.MaxValue => (UInt128)big,
            _ when target == typeof(decimal) => (decimal)big,
            _ => null,
        };
        if (r is null) throw new FoldDeclined("a cast that is not a plain integral conversion");
        return new Typed(r, target);
    }

    private static bool TryBig(object v, out BigInteger big)
    {
        switch (v)
        {
            case sbyte x: big = x; return true;
            case byte x: big = x; return true;
            case short x: big = x; return true;
            case ushort x: big = x; return true;
            case int x: big = x; return true;
            case uint x: big = x; return true;
            case long x: big = x; return true;
            case ulong x: big = x; return true;
            case char x: big = x; return true;
            case Int128 x: big = x; return true;
            case UInt128 x: big = x; return true;
            default: big = default; return false;
        }
    }
}
