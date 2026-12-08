// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using System.Reflection;
using System.Reflection.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Holds <see cref="CorrectlyRoundedAttribute"/> to the property it states (kb/Work PB6898 decision 5): a runtime body that returns a binary64 value carries the mark
/// EXACTLY when every path through its IL is known to reach no floating-point library function IEC 60559 does not require to be correctly rounded (<c>Math.Sin</c>, <c>Log</c>,
/// <c>Exp</c>, <c>Pow</c> and the rest). The compile-time fold calls only marked binary64 bodies, so a missing mark is a function that never folds and a wrong one is a value the
/// compiling machine and the running machine may disagree about; a body added later is checked here without anyone listing it.
/// <para>The walk FAILS CLOSED: it follows <c>call</c>, <c>callvirt</c>, <c>newobj</c> and <c>ldftn</c> into every method of the runtime assembly, and a callee it cannot resolve
/// and judge is a finding, not a pass. A callee in the BCL is judged by its type: the <c>Math</c>/<c>MathF</c> members IEC 60559 fixes are correct, any other is a library
/// function, the generic-math spelling of the same functions on <c>double</c>/<c>float</c> is judged by name, and any other BCL type must be on <see cref="DeterministicBcl"/>
/// (integer, string, span and big-integer types, whose members have no floating-point library behind them) or the pair on <see cref="AllowedPairs"/>. A <c>calli</c>, a delegate
/// invocation, an interface or overridable virtual call whose target the IL does not fix, a constrained call on a type parameter and a token the walk cannot resolve are each a
/// finding. Six shapes a wrongly marked body could hide behind (BigInteger.Log, an interface call, a constrained generic call, a static delegate table, generic-math
/// <c>T.Exp</c>, <c>Complex.Exp</c>) are held as fixtures that must be found.</para>
/// <para>Contraction: the .NET runtime gives no guarantee that the JIT will never fuse <c>a * b + c</c> into one fused multiply-add (ECMA-335 §I.12.1.3 lets an implementation keep
/// extra precision in an intermediate); RyuJIT on x64 and arm64 does not do so today and uses a fused operation only where the source calls <c>Math.FusedMultiplyAdd</c>, which is
/// itself correctly rounded. The decision recorded in PB6898 is to rely on that observed behavior.</para></summary>
public sealed class CorrectlyRoundedDriftTests
{
    private static readonly HashSet<string> CorrectMath = new(StringComparer.Ordinal)
    {
        "Sqrt", "Abs", "Floor", "Ceiling", "Truncate", "Round", "Min", "Max", "MaxMagnitude", "MinMagnitude", "Sign", "CopySign", "ScaleB", "IEEERemainder", "FusedMultiplyAdd",
        "BitIncrement", "BitDecrement", "IsNaN", "IsInfinity", "IsFinite", "IsNegative", "IsNormal", "IsSubnormal", "DivRem", "BigMul", "Clamp", "ILogB",
    };

    private static readonly HashSet<string> LibraryFunctions = new(StringComparer.Ordinal)
    {
        "Sin", "Cos", "Tan", "Asin", "Acos", "Atan", "Atan2", "Sinh", "Cosh", "Tanh", "Asinh", "Acosh", "Atanh", "Log", "Log2", "Log10", "LogP1", "Log2P1", "Log10P1",
        "Exp", "Exp2", "Exp10", "ExpM1", "Exp2M1", "Exp10M1", "Pow", "Cbrt", "Hypot", "RootN", "SinPi", "CosPi", "TanPi", "AsinPi", "AcosPi", "AtanPi", "Atan2Pi",
        "SinCos", "SinCosPi", "ReciprocalEstimate", "ReciprocalSqrtEstimate",
    };

    /// <summary>BCL types whose members have no floating-point library function behind them: integers, text, spans and arrays, and the arbitrary-precision integer (its
    /// <c>Log</c> and <c>Log10</c> call <c>Math.Log</c>; <c>Pow</c> is exact integer arithmetic) and are named in <see cref="BigIntegerLibrary"/>). Anything else a body calls is a finding until it is added here with its reason.</summary>
    private static readonly HashSet<Type> DeterministicBcl =
    [
        typeof(object), typeof(ValueType), typeof(Enum), typeof(string), typeof(char), typeof(bool), typeof(byte), typeof(sbyte), typeof(short), typeof(ushort), typeof(int), typeof(uint),
        typeof(long), typeof(ulong), typeof(Int128), typeof(UInt128), typeof(decimal), typeof(BigInteger), typeof(Math), typeof(double), typeof(float), typeof(Array), typeof(Buffer),
        typeof(Span<>), typeof(ReadOnlySpan<>), typeof(MemoryExtensions), typeof(System.Text.StringBuilder), typeof(Exception), typeof(ArgumentException),
        typeof(ArgumentOutOfRangeException), typeof(InvalidOperationException), typeof(OverflowException), typeof(NotSupportedException), typeof(DivideByZeroException),
        typeof(ArgumentNullException), typeof(NotImplementedException), typeof(Nullable<>), typeof(System.Globalization.CultureInfo), typeof(System.Globalization.NumberFormatInfo),
        typeof(System.Globalization.CompareInfo), typeof(System.Globalization.CharUnicodeInfo), typeof(string[]), typeof(Convert), typeof(BitConverter), typeof(System.Numerics.BitOperations),
        typeof(System.Runtime.CompilerServices.RuntimeHelpers), typeof(System.Runtime.CompilerServices.Unsafe), typeof(System.Runtime.InteropServices.MemoryMarshal),
        typeof(System.Buffers.ArrayPool<>), typeof(Comparer<>), typeof(EqualityComparer<>), typeof(List<>), typeof(Dictionary<,>), typeof(HashSet<>), typeof(IEnumerable<>),
        typeof(IEnumerator<>), typeof(System.Collections.IEnumerator), typeof(IComparable<>), typeof(IEquatable<>), typeof(Tuple), typeof(ValueTuple), typeof(Lazy<>),
        typeof(Func<>), typeof(Action),
        // string interpolation builds the text of a raise (an argument error): it computes no floating-point value
        typeof(System.Runtime.CompilerServices.DefaultInterpolatedStringHandler),
        // a tuple only carries values
        typeof(ValueTuple<>), typeof(ValueTuple<,>), typeof(ValueTuple<,,>), typeof(ValueTuple<,,,>), typeof(ValueTuple<,,,,>),
        // reading the ambient run unit decides WHETHER a body raises or answers a default, never the bits of a value it returns; ConstantFold declines any body that reads it
        typeof(AsyncLocal<>), typeof(System.Diagnostics.UnreachableException),
    ];

    /// <summary>The BigInteger members that reach the platform math library: judged finding unless allowed by pair below.</summary>
    private static readonly HashSet<string> BigIntegerLibrary = new(StringComparer.Ordinal) { "Log", "Log10" };

    /// <summary>(caller, callee) pairs a walk may pass although the callee reaches the library, each with the reason it cannot change a result bit.</summary>
    private static readonly Dictionary<(string Caller, string Callee), string> AllowedPairs = new()
    {
        [("CobolBig.Digits", "BigInteger.Log10")] =
            "the logarithm is only an ESTIMATE of the digit count: Digits compares it with the exact powers of ten on both sides (Pow10(digits - 1), Pow10(digits)) and corrects it by one, "
            + "so any libm whose estimate is within one of the truth gives the same integer",
    };

    private static readonly Dictionary<short, OpCode> OpCodesByValue = typeof(OpCodes).GetFields(BindingFlags.Public | BindingFlags.Static)
        .Select(f => (OpCode)f.GetValue(null)!).ToDictionary(o => o.Value);

    private static readonly Assembly Runtime = typeof(CorrectlyRoundedAttribute).Assembly;

    [Fact]
    public void ABinary64Body_IsMarkedCorrectlyRounded_ExactlyWhenEveryPathThroughItIsKnownToReachNoPlatformMathLibraryFunction()
    {
        var wrong = new List<string>();
        int n = 0;
        foreach (var body in ConstantEvaluator.Binary64Bodies().OrderBy(m => m.DeclaringType!.Name + "." + m.Name + m.GetParameters().Length, StringComparer.Ordinal))
        {
            n++;
            string? finding = FirstFinding(body, [], []);
            bool marked = body.GetCustomAttribute<CorrectlyRoundedAttribute>() is not null;
            string name = $"{body.DeclaringType!.Name}.{body.Name}({string.Join(", ", body.GetParameters().Select(p => p.ParameterType.Name))})";
            if (marked && finding is not null) wrong.Add($"{name} is marked [CorrectlyRounded] but {finding}");
            if (!marked && finding is null) wrong.Add($"{name} is clean on every path and is not marked [CorrectlyRounded]");
        }
        Assert.True(n > 40, $"only {n} binary64 bodies found: the evaluator's scope moved and this test measures nothing");
        Assert.True(wrong.Count == 0, "the [CorrectlyRounded] mark and the IL disagree (kb/Work PB6898 decision 5):\n  " + string.Join("\n  ", wrong));
    }

    /// <summary>Unmarked bodies that reach the library are found (the walker is not blind), and so is each shape a wrongly marked body could hide behind.</summary>
    [Theory]
    [InlineData(nameof(Plants.ThroughBigIntegerLog), "BigInteger.Log")]
    [InlineData(nameof(Plants.ThroughAnInterfaceCall), "interface")]
    [InlineData(nameof(Plants.ThroughAConstrainedGenericCall), "Math.Exp")]
    [InlineData(nameof(Plants.ThroughAStaticDelegateTable), "delegate")]
    [InlineData(nameof(Plants.ThroughGenericMathExp), "Double.Exp")]
    [InlineData(nameof(Plants.ThroughComplexExp), "Complex")]
    [InlineData(nameof(Plants.ThroughMathSin), "Math.Sin")]
    [InlineData(nameof(Plants.ThroughAVirtualCall), "virtual")]
    public void TheWalk_FailsClosed_OnEveryShapeAMarkedBodyCouldHideBehind(string plant, string expected)
    {
        var method = typeof(Plants).GetMethod(plant, BindingFlags.Public | BindingFlags.Static)!;
        string? finding = FirstFinding(method, [], []);
        Assert.NotNull(finding);
        Assert.Contains(expected, finding, StringComparison.Ordinal);
    }

    [Fact]
    public void TheWalk_FindsTheLibraryCallsOfTheUnmarkedBodies_AndPassesACorrectlyRoundedOne()
    {
        Assert.Contains("Math.Sin", FirstFinding(typeof(CobolIntrinsics).GetMethod(nameof(CobolIntrinsics.Sin), [typeof(double)])!, [], []));
        Assert.Contains("Math.Pow", FirstFinding(typeof(CobolIntrinsics).GetMethod(nameof(CobolIntrinsics.PresentValue), [typeof(double), typeof(ReadOnlySpan<double>)])!, [], []));
        Assert.Null(FirstFinding(typeof(Plants).GetMethod(nameof(Plants.Clean))!, [], []));
    }

    /// <summary>The first thing on any path from <paramref name="method"/> the walk cannot show to be free of the platform math library, or null.</summary>
    private static string? FirstFinding(MethodBase method, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        if (!seen.Add(method)) return null;
        path.Add(method);
        try { return Walk(method, seen, path); }
        finally { path.RemoveAt(path.Count - 1); }
    }

    private static string? Walk(MethodBase method, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        MethodBody? body;
        try { body = method.GetMethodBody(); }
        catch (Exception e) { return $"has a body the walk cannot read ({e.GetType().Name}) in {Describe(method)}"; }
        if (body?.GetILAsByteArray() is not { } il)
            return method.IsAbstract || method.DeclaringType!.IsInterface ? null : $"has no IL the walk can read in {Describe(method)}";
        Type[] typeArgs = method.DeclaringType is { IsGenericType: true } dt ? dt.GetGenericArguments() : [];
        Type[] methodArgs = method.IsGenericMethod ? method.GetGenericArguments() : [];
        Type? constrained = null;
        for (int i = 0; i < il.Length;)
        {
            short value = il[i] == 0xFE ? (short)(0xFE00 | il[i + 1]) : il[i];
            i += il[i] == 0xFE ? 2 : 1;
            var op = OpCodesByValue[value];
            int size = op.OperandType switch
            {
                OperandType.InlineNone => 0,
                OperandType.ShortInlineBrTarget or OperandType.ShortInlineI or OperandType.ShortInlineVar => 1,
                OperandType.InlineVar => 2,
                OperandType.InlineI8 or OperandType.InlineR => 8,
                OperandType.InlineSwitch => 4 + 4 * BitConverter.ToInt32(il, i),
                _ => 4,
            };
            if (op == OpCodes.Calli) return $"makes an indirect call (calli) in {Describe(method)}";
            if (op == OpCodes.Constrained)
            {
                try { constrained = method.Module.ResolveType(BitConverter.ToInt32(il, i), typeArgs, methodArgs); }
                catch (Exception) { return $"has a constrained call on a type the walk cannot resolve in {Describe(method)}"; }
                if (constrained.IsGenericParameter) return $"has a constrained call on a type parameter in {Describe(method)}";
            }
            else if (op.OperandType == OperandType.InlineMethod)
            {
                MethodBase callee;
                try { callee = method.Module.ResolveMethod(BitConverter.ToInt32(il, i), typeArgs, methodArgs)!; }
                catch (Exception e) { return $"has a call token the walk cannot resolve ({e.GetType().Name}) in {Describe(method)}"; }
                var finding = Judge(method, callee, op, constrained, seen, path);
                if (finding is not null) return finding;
                constrained = null;
            }
            i += size;
        }
        return null;
    }

    private static string? Judge(MethodBase caller, MethodBase callee, OpCode op, Type? constrained, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        string declared = callee.Name;   // the name the IL wrote: a constrained call to T.Exp resolves to an explicit implementation with a longer name
        var type = callee.DeclaringType;
        if (type is null) return $"calls a method with no declaring type in {Describe(caller)}";
        if (typeof(Delegate).IsAssignableFrom(type) && callee.Name == "Invoke")
        {
            // A delegate call is judged by the methods whose address (ldftn) the nearest frame on the walked path that creates one of this signature takes: the delegate is built
            // by a caller and handed down. None on the path (a delegate read from a field or a table) leaves its targets unknown, which is a finding.
            var invoke = type.GetMethod("Invoke")!;
            for (int f = path.Count - 1; f >= 0; f--)
            {
                var targets = LdftnTargets(path[f]).Where(t => SameSignature(t, invoke)).ToList();
                if (targets.Count == 0) continue;
                foreach (var target in targets)
                    if (FirstFinding(target, seen, path) is { } hit) return hit;
                return null;
            }
            return $"invokes a delegate ({type.Name}.Invoke) whose targets are not created on the walked path, in {Describe(caller)}";
        }
        if (typeof(Delegate).IsAssignableFrom(type) || callee.Name is "Invoke" && type.IsSubclassOf(typeof(MulticastDelegate)))
            return null;   // creating a delegate (its constructor) does nothing until it is invoked, and an invocation is a finding above
        if (op == OpCodes.Ldvirtftn) return $"takes a virtual function pointer ({Describe(callee)}) in {Describe(caller)}";
        if (op == OpCodes.Callvirt || op == OpCodes.Call)
        {
            MethodBase target = callee;
            if (constrained is not null) { if (ResolveConstrained(callee, constrained) is { } r) target = r; else return $"has a constrained call on {constrained.Name} the walk cannot resolve in {Describe(caller)}"; }
            else if (type == typeof(object) && callee.Name is "ToString" or "Equals" or "GetHashCode") { /* text, equality and a hash: no binary64 is computed by any override */ }
            else if (callee.IsVirtual && !callee.IsFinal && !type.IsSealed && !type.IsValueType && op == OpCodes.Callvirt)
                return type.IsInterface
                    ? $"calls an interface method ({Describe(callee)}) whose target the IL does not fix, in {Describe(caller)}"
                    : $"calls an overridable virtual method ({Describe(callee)}) whose target the IL does not fix, in {Describe(caller)}";
            callee = target;
            type = callee.DeclaringType!;
        }
        if (type == typeof(RunUnit) || type == typeof(WiseOwl.Cobol.Runtime.Exceptions.ExceptionState))
            return null;   // BOUNDARY: a read of the run unit or a raise decides WHETHER a body answers or answers a default, never the bits of a value it returns; ConstantFold runs a body with no run unit (RunUnit.TryRunAmbientFree) and declines one that touches it, so this machinery is never part of a folded value
        if (type.Assembly == Runtime || IsPlant(type)) return FirstFinding(callee, seen, path);
        if (type == typeof(Math) || type == typeof(MathF))
            return CorrectMath.Contains(callee.Name) ? null : $"reaches {type.Name}.{callee.Name} in {Describe(caller)}";
        if (type == typeof(double) || type == typeof(float))
            return LibraryFunctions.Contains(declared) || LibraryFunctions.Any(f => callee.Name.EndsWith("." + f, StringComparison.Ordinal))
                ? $"reaches {type.Name}.{declared} in {Describe(caller)}" : null;
        if (type == typeof(BigInteger) && BigIntegerLibrary.Contains(callee.Name))
            return AllowedPairs.ContainsKey(($"{caller.DeclaringType!.Name}.{caller.Name}", $"{type.Name}.{callee.Name}")) ? null
                : $"reaches BigInteger.{callee.Name}, which calls the platform math library, in {Describe(caller)}";
        var generic = type.IsGenericType ? type.GetGenericTypeDefinition() : type;
        if (DeterministicBcl.Contains(generic) || DeterministicBcl.Contains(type)) return null;
        return $"calls {Describe(callee)}, a BCL type that is not on the deterministic list, from {Describe(caller)}";
    }

    /// <summary>The method a constrained call reaches on a concrete value or sealed type, or null when the walk cannot fix it.</summary>
    private static MethodBase? ResolveConstrained(MethodBase callee, Type constrained)
    {
        if (constrained.IsGenericParameter) return null;
        if (!callee.DeclaringType!.IsInterface) return callee;
        if (!constrained.IsValueType && !constrained.IsSealed) return null;
        var map = constrained.GetInterfaceMap(callee.DeclaringType);
        int at = Array.IndexOf(map.InterfaceMethods, callee);
        return at >= 0 ? map.TargetMethods[at] : null;
    }

    private static bool IsPlant(Type t) => t.FullName!.StartsWith(typeof(Plants).FullName!, StringComparison.Ordinal);

    private static bool SameSignature(MethodBase target, MethodInfo invoke) =>
        target is MethodInfo m && m.ReturnType == invoke.ReturnType && m.GetParameters().Select(p => p.ParameterType).SequenceEqual(invoke.GetParameters().Select(p => p.ParameterType));

    /// <summary>The methods whose address <paramref name="m"/> takes (<c>ldftn</c>): where a delegate it builds can point.</summary>
    private static IEnumerable<MethodBase> LdftnTargets(MethodBase m)
    {
        if (m.GetMethodBody()?.GetILAsByteArray() is not { } il) yield break;
        for (int i = 0; i < il.Length;)
        {
            short value = il[i] == 0xFE ? (short)(0xFE00 | il[i + 1]) : il[i];
            i += il[i] == 0xFE ? 2 : 1;
            var op = OpCodesByValue[value];
            int size = op.OperandType switch
            {
                OperandType.InlineNone => 0,
                OperandType.ShortInlineBrTarget or OperandType.ShortInlineI or OperandType.ShortInlineVar => 1,
                OperandType.InlineVar => 2,
                OperandType.InlineI8 or OperandType.InlineR => 8,
                OperandType.InlineSwitch => 4 + 4 * BitConverter.ToInt32(il, i),
                _ => 4,
            };
            if (op == OpCodes.Ldftn) yield return m.Module.ResolveMethod(BitConverter.ToInt32(il, i), m.DeclaringType is { IsGenericType: true } dt ? dt.GetGenericArguments() : null, null)!;
            i += size;
        }
    }

    private static string Describe(MethodBase m) => $"{m.DeclaringType?.Name}.{m.Name}";

    /// <summary>Bodies the walk must find a fault in (or, for <see cref="Clean"/>, none): the six shapes round 3 planted, a plain library call and an overridable virtual call.</summary>
    public static class Plants
    {
        private static readonly Dictionary<int, Func<double, double>> Table = new() { [0] = Math.Exp };
        private static readonly IExpLike Expo = new Exper();

        public static double ThroughBigIntegerLog(double x) => BigInteger.Log(new BigInteger(x));
        public static double ThroughAnInterfaceCall(double x) => Expo.Apply(x);
        public static double ThroughAConstrainedGenericCall(double x) => Constrained<ExperStruct>(x);
        public static double ThroughAStaticDelegateTable(double x) => Table[0](x);
        public static double ThroughGenericMathExp(double x) => GenericExp(x);
        public static double ThroughComplexExp(double x) => System.Numerics.Complex.Exp(new System.Numerics.Complex(x, 0)).Real;
        public static double ThroughMathSin(double x) => Math.Sin(x);
        public static double ThroughAVirtualCall(double x) => new Exper().Overridable(x);
        public static double Clean(double x) => Math.Sqrt(Math.Abs(x)) + Math.Floor(x);

        private static double Constrained<T>(double x) where T : struct, IExpLike => default(T).Apply(x);
        private static double GenericExp<T>(T x) where T : System.Numerics.IExponentialFunctions<T> => double.CreateTruncating(T.Exp(x));
        private static double GenericExp(double x) => GenericExp<double>(x);

        private interface IExpLike { double Apply(double x); }
        private struct ExperStruct : IExpLike { public double Apply(double x) => Math.Exp(x); }

        private class Exper : IExpLike
        {
            public double Apply(double x) => Math.Exp(x);
            public virtual double Overridable(double x) => x;
        }
    }
}
