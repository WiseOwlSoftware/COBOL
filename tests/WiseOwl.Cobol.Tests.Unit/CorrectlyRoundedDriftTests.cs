// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using System.Reflection;
using System.Reflection.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Holds <see cref="CorrectlyRoundedAttribute"/> to the property it states (kb/Work PB6898 decision 5): a runtime body that returns a binary64 value carries the mark
/// EXACTLY when every path through its IL is shown to reach no floating-point library function IEC 60559 does not require to be correctly rounded (<c>Math.Sin</c>, <c>Log</c>,
/// <c>Exp</c>, <c>Pow</c> and the rest). The compile-time fold calls only marked binary64 bodies, so a missing mark is a function that never folds and a wrong one is a value the
/// compiling machine and the running machine may disagree about; a body added later is checked here without anyone listing it.
/// <para>The walk is a CLOSED WORLD: it follows every call, <c>newobj</c> and <c>ldftn</c> into the runtime's own methods, and a call into the BCL passes only if its exact method
/// signature is a line of <c>TestData/correctly-rounded-bcl-members.tsv</c>, each with the reason it computes no platform-library value. There is no list of types: a member not on the
/// list is a finding, whatever its type, so a new BCL shape (a <c>Lazy&lt;T&gt;</c>, a sort with a comparison, <c>DynamicInvoke</c>, a generic-math call) is a finding until someone
/// states why it is deterministic. A <c>calli</c>, an interface or overridable virtual call whose target the IL does not fix, a constrained call on a type parameter and a token the
/// walk cannot resolve are findings. A delegate invocation passes only when its targets are fixed by an <c>ldftn</c> in a frame on the walked path (the method that invokes it
/// receives the delegate as a parameter, or builds it) and no frame between loads a delegate from a field, an array or a call: the targets are then walked as well. The one allowance
/// outside the list is <see cref="AllowedPairs"/>. The run unit and <c>ExceptionState</c> are a stated boundary.</para>
/// <para>Contraction: the .NET runtime gives no guarantee that the JIT will never fuse <c>a * b + c</c> into one fused multiply-add (ECMA-335 §I.12.1.3 lets an implementation keep
/// extra precision in an intermediate); RyuJIT on x64 and arm64 does not do so today and uses a fused operation only where the source calls <c>Math.FusedMultiplyAdd</c>, which is
/// itself correctly rounded. The decision recorded in PB6898 is to rely on that observed behavior.</para></summary>
public sealed class CorrectlyRoundedDriftTests
{
    /// <summary>The BCL members a walk may pass, by exact signature, from <c>TestData/correctly-rounded-bcl-members.tsv</c> (signature, tab, reason).</summary>
    private static readonly Dictionary<string, string> Members = File
        .ReadAllLines(TestRepo.At("tests", "WiseOwl.Cobol.Tests.Unit", "TestData", "correctly-rounded-bcl-members.tsv"))
        .Where(l => l.Length > 0 && l[0] != '#')
        .Select(l => l.Split('\t'))
        .ToDictionary(c => c[0], c => c[1], StringComparer.Ordinal);

    /// <summary>(caller, callee) pairs a walk may pass although the callee is not on the list, each with the reason it cannot change a result bit.</summary>
    private static readonly Dictionary<(string Caller, string Callee), string> AllowedPairs = new()
    {
        [("CobolBig.Digits", "System.Numerics.BigInteger::Double Log10(System.Numerics.BigInteger)")] =
            "the logarithm is only an ESTIMATE of the digit count: Digits compares it with the exact powers of ten on both sides (Pow10(digits - 1), Pow10(digits)) and corrects it by one, "
            + "so any libm whose estimate is within one of the truth gives the same integer",
    };

    private static readonly Dictionary<short, OpCode> OpCodesByValue = typeof(OpCodes).GetFields(BindingFlags.Public | BindingFlags.Static)
        .Select(f => (OpCode)f.GetValue(null)!).ToDictionary(o => o.Value);

    private static readonly Assembly Runtime = typeof(CorrectlyRoundedAttribute).Assembly;

    /// <summary>When set to a path, the walk lists the BCL members it met that are not on the list into that file and passes them: how a new member is found for the list.</summary>
    private static readonly string? CollectTo = Environment.GetEnvironmentVariable("WISEOWL_CR_COLLECT");

    private static readonly SortedSet<string> Collected = [];

    [Fact]
    public void ABinary64Body_IsMarkedCorrectlyRounded_ExactlyWhenEveryPathThroughItIsShownToReachNoPlatformMathLibraryFunction()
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
        if (CollectTo is not null) File.WriteAllLines(CollectTo, Collected);
        Assert.True(n > 40, $"only {n} binary64 bodies found: the evaluator's scope moved and this test measures nothing");
        Assert.True(wrong.Count == 0, "the [CorrectlyRounded] mark and the IL disagree (kb/Work PB6898 decision 5):\n  " + string.Join("\n  ", wrong));
    }

    /// <summary>Each shape a wrongly marked body could hide behind is found, and a clean body passes.</summary>
    [Theory]
    [InlineData(nameof(Plants.ThroughBigIntegerLog), "BigInteger")]
    [InlineData(nameof(Plants.ThroughAnInterfaceCall), "interface")]
    [InlineData(nameof(Plants.ThroughAConstrainedGenericCall), "Math")]
    [InlineData(nameof(Plants.ThroughAStaticDelegateTable), "Dictionary")]
    [InlineData(nameof(Plants.ThroughAFieldDelegate), "delegate")]
    [InlineData(nameof(Plants.ThroughADecoyedDelegateTable), "delegate")]
    [InlineData(nameof(Plants.ThroughGenericMathExp), "Double")]
    [InlineData(nameof(Plants.ThroughComplexExp), "Complex")]
    [InlineData(nameof(Plants.ThroughMathSin), "Math")]
    [InlineData(nameof(Plants.ThroughAVirtualCall), "virtual")]
    [InlineData(nameof(Plants.ThroughDynamicInvoke), "DynamicInvoke")]
    [InlineData(nameof(Plants.ThroughLazy), "Lazy")]
    [InlineData(nameof(Plants.ThroughASortWithAComparison), "Sort")]
    public void TheWalk_FailsClosed_OnEveryShapeAMarkedBodyCouldHideBehind(string plant, string expected)
    {
        var method = typeof(Plants).GetMethod(plant, BindingFlags.Public | BindingFlags.Static)!;
        string? finding = FirstFinding(method, [], []);
        Assert.NotNull(finding);
        Assert.Contains(expected, finding, StringComparison.Ordinal);
    }

    [Fact]
    public void TheWalk_FindsTheLibraryCallsOfTheUnmarkedBodies_AndPassesCleanOnes()
    {
        Assert.Contains("Sin", FirstFinding(typeof(CobolIntrinsics).GetMethod(nameof(CobolIntrinsics.Sin), [typeof(double)])!, [], []));
        Assert.Contains("Pow", FirstFinding(typeof(CobolIntrinsics).GetMethod(nameof(CobolIntrinsics.PresentValue), [typeof(double), typeof(ReadOnlySpan<double>)])!, [], []));
        Assert.Null(FirstFinding(typeof(Plants).GetMethod(nameof(Plants.Clean))!, [], []));
        Assert.Null(FirstFinding(typeof(Plants).GetMethod(nameof(Plants.ThroughATracedDelegate))!, [], []));
    }

    /// <summary>The first thing on any path from <paramref name="method"/> the walk cannot show to be free of the platform math library, or null.</summary>
    private static string? FirstFinding(MethodBase method, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        if (!seen.Add(method)) return null;
        path.Add(method);
        try { return Walk(method, seen, path); }
        finally { path.RemoveAt(path.Count - 1); }
    }

    private readonly record struct Op(OpCode Code, int Operand);

    /// <summary>The instructions of <paramref name="method"/>, or null when it has no IL (abstract, extern).</summary>
    private static List<Op>? Decode(MethodBase method)
    {
        if (method.GetMethodBody()?.GetILAsByteArray() is not { } il) return null;
        var ops = new List<Op>();
        for (int i = 0; i < il.Length;)
        {
            short value = il[i] == 0xFE ? (short)(0xFE00 | il[i + 1]) : il[i];
            i += il[i] == 0xFE ? 2 : 1;
            var code = OpCodesByValue[value];
            int size = code.OperandType switch
            {
                OperandType.InlineNone => 0,
                OperandType.ShortInlineBrTarget or OperandType.ShortInlineI or OperandType.ShortInlineVar => 1,
                OperandType.InlineVar => 2,
                OperandType.InlineI8 or OperandType.InlineR => 8,
                OperandType.InlineSwitch => 4 + 4 * BitConverter.ToInt32(il, i),
                _ => 4,
            };
            ops.Add(new Op(code, size >= 4 ? BitConverter.ToInt32(il, i) : 0));
            i += size;
        }
        return ops;
    }

    private static Type[] TypeArgs(MethodBase m) => m.DeclaringType is { IsGenericType: true } dt ? dt.GetGenericArguments() : [];

    private static Type[] MethodArgs(MethodBase m) => m.IsGenericMethod ? m.GetGenericArguments() : [];

    private static string? Walk(MethodBase method, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        MethodBody? body;
        try { body = method.GetMethodBody(); }
        catch (Exception e) { return $"has a body the walk cannot read ({e.GetType().Name}) in {Describe(method)}"; }
        var ops = Decode(method);
        if (ops is null)
            return method.IsAbstract || method.DeclaringType!.IsInterface ? null : $"has no IL the walk can read in {Describe(method)}";
        Type? constrained = null;
        foreach (var op in ops)
        {
            if (op.Code == OpCodes.Calli) return $"makes an indirect call (calli) in {Describe(method)}";
            if (op.Code == OpCodes.Constrained)
            {
                try { constrained = method.Module.ResolveType(op.Operand, TypeArgs(method), MethodArgs(method)); }
                catch (Exception) { return $"has a constrained call on a type the walk cannot resolve in {Describe(method)}"; }
                if (constrained.IsGenericParameter) return $"has a constrained call on a type parameter in {Describe(method)}";
            }
            else if (op.Code.OperandType == OperandType.InlineMethod)
            {
                MethodBase callee;
                try { callee = method.Module.ResolveMethod(op.Operand, TypeArgs(method), MethodArgs(method))!; }
                catch (Exception e) { return $"has a call token the walk cannot resolve ({e.GetType().Name}) in {Describe(method)}"; }
                var finding = Judge(method, callee, op.Code, constrained, seen, path);
                if (finding is not null) return finding;
                constrained = null;
            }
        }
        return null;
    }

    private static string? Judge(MethodBase caller, MethodBase callee, OpCode op, Type? constrained, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        var type = callee.DeclaringType;
        if (type is null) return $"calls a method with no declaring type in {Describe(caller)}";
        if (op == OpCodes.Ldvirtftn) return $"takes a virtual function pointer ({Describe(callee)}) in {Describe(caller)}";
        if (typeof(Delegate).IsAssignableFrom(type) && type != typeof(Delegate) && type != typeof(MulticastDelegate))
        {
            if (callee.Name == "Invoke") return DelegateFinding(type, caller, seen, path);
            if (callee.IsConstructor) return null;   // creating a delegate does nothing until it is invoked; its targets are judged at the invocation
        }
        if (op == OpCodes.Callvirt || op == OpCodes.Call)
        {
            if (constrained is not null)
            {
                if (ResolveConstrained(callee, constrained) is not { } resolved) return $"has a constrained call on {constrained.Name} the walk cannot resolve in {Describe(caller)}";
                callee = resolved;
                type = callee.DeclaringType!;
            }
            else if (callee.IsVirtual && !callee.IsFinal && !type.IsSealed && !type.IsValueType && op == OpCodes.Callvirt && !Members.ContainsKey(Key(callee)))
                return type.IsInterface
                    ? $"calls an interface method ({Describe(callee)}) whose target the IL does not fix, in {Describe(caller)}"
                    : $"calls an overridable virtual method ({Describe(callee)}) whose target the IL does not fix, in {Describe(caller)}";
        }
        if (type == typeof(RunUnit) || type == typeof(WiseOwl.Cobol.Runtime.Exceptions.ExceptionState))
            return null;   // BOUNDARY: a read of the run unit or a raise decides WHETHER a body answers or answers a default, never the bits of a value it returns; ConstantFold runs a body with no run unit (RunUnit.TryRunAmbientFree) and declines one that touches it
        return Enter(caller, callee, seen, path);
    }

    /// <summary>A callee of the runtime (or of the fixtures) is walked; a BCL callee must be a line of the member list.</summary>
    private static string? Enter(MethodBase caller, MethodBase callee, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        var type = callee.DeclaringType!;
        if (type.Assembly == Runtime || IsPlant(type)) return FirstFinding(callee, seen, path);
        string key = Key(callee);
        if (Members.ContainsKey(key)) return null;
        if (AllowedPairs.ContainsKey(($"{caller.DeclaringType!.Name}.{caller.Name}", key))) return null;
        if (CollectTo is not null) { Collected.Add(key); return null; }
        return $"calls {key}, a BCL member that is not on TestData/correctly-rounded-bcl-members.tsv, from {Describe(caller)}";
    }

    /// <summary>The exact signature of a BCL member, over its generic type definition: <c>System.Math::Double Sqrt(Double)</c>.</summary>
    private static string Key(MethodBase m)
    {
        var t = m.DeclaringType!;
        if (!t.IsGenericType) return $"{t.FullName}::{m}";
        var def = MethodBase.GetMethodFromHandle(m.MethodHandle, t.GetGenericTypeDefinition().TypeHandle)!;
        return $"{t.GetGenericTypeDefinition().FullName}::{def}";
    }

    /// <summary>A delegate invocation is judged by the <c>ldftn</c> targets of the frame that builds the delegate: the invoking method must receive it as a parameter or build it,
    /// and no frame up to the builder may load a delegate from a field, an array or a call. Every target of the builder with the delegate's signature is walked.</summary>
    private static string? DelegateFinding(Type delegateType, MethodBase invoker, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        var invoke = delegateType.GetMethod("Invoke")!;
        for (int f = path.Count - 1; f >= 0; f--)
        {
            var frame = path[f];
            if (LoadsAForeignDelegate(frame) is { } foreign) return $"invokes a delegate ({delegateType.Name}.Invoke) that {foreign}, in {Describe(invoker)}";
            var targets = LdftnTargets(frame).Where(t => SameSignature(t, invoke)).ToList();
            if (targets.Count > 0)
            {
                foreach (var target in targets)
                    if (Enter(frame, target, seen, path) is { } hit) return hit;
                return null;
            }
            if (!frame.GetParameters().Any(p => p.ParameterType == delegateType))
                return $"invokes a delegate ({delegateType.Name}.Invoke) that neither the invoking method receives as a parameter nor any frame on the path builds, in {Describe(invoker)}";
        }
        return $"invokes a delegate ({delegateType.Name}.Invoke) whose builder is not on the walked path, in {Describe(invoker)}";
    }

    /// <summary>Whether <paramref name="frame"/> loads a delegate from a field (other than a compiler's static-lambda cache), an array element or the result of a call.</summary>
    private static string? LoadsAForeignDelegate(MethodBase frame)
    {
        if (Decode(frame) is not { } ops) return null;
        foreach (var op in ops)
        {
            try
            {
                if (op.Code == OpCodes.Ldfld || op.Code == OpCodes.Ldsfld)
                {
                    var field = frame.Module.ResolveField(op.Operand, TypeArgs(frame), MethodArgs(frame))!;
                    bool cache = field.DeclaringType!.Name is "<>O" or "<>c" || field.DeclaringType.Name.StartsWith("<>c__", StringComparison.Ordinal);
                    if (typeof(Delegate).IsAssignableFrom(field.FieldType) && !cache) return $"is loaded from the field {field.DeclaringType.Name}.{field.Name}";
                }
                else if (op.Code == OpCodes.Ldelem_Ref || op.Code == OpCodes.Ldelem)
                    return "may be loaded from an array element";
                else if (op.Code.OperandType == OperandType.InlineMethod && op.Code != OpCodes.Ldftn && op.Code != OpCodes.Newobj && op.Code != OpCodes.Ldvirtftn)
                {
                    var callee = frame.Module.ResolveMethod(op.Operand, TypeArgs(frame), MethodArgs(frame))!;
                    if (callee is MethodInfo { } mi && typeof(Delegate).IsAssignableFrom(mi.ReturnType)) return $"is the result of a call to {Describe(callee)}";
                }
            }
            catch (Exception e) { return $"cannot be traced ({e.GetType().Name})"; }
        }
        return null;
    }

    private static bool SameSignature(MethodBase target, MethodInfo invoke) =>
        target is MethodInfo m && m.ReturnType == invoke.ReturnType && m.GetParameters().Select(p => p.ParameterType).SequenceEqual(invoke.GetParameters().Select(p => p.ParameterType));

    /// <summary>The methods whose address <paramref name="m"/> takes (<c>ldftn</c>): where a delegate it builds can point.</summary>
    private static IEnumerable<MethodBase> LdftnTargets(MethodBase m)
    {
        if (Decode(m) is not { } ops) yield break;
        foreach (var op in ops)
            if (op.Code == OpCodes.Ldftn) yield return m.Module.ResolveMethod(op.Operand, TypeArgs(m), MethodArgs(m))!;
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

    private static string Describe(MethodBase m) => $"{m.DeclaringType?.Name}.{m.Name}";

    /// <summary>Bodies the walk must find a fault in (or, for <see cref="Clean"/> and <see cref="ThroughATracedDelegate"/>, none).</summary>
    public static class Plants
    {
        private static readonly Dictionary<int, Func<double, double>> Table = new() { [0] = Math.Exp };
        private static readonly Func<double, double> Field = Math.Exp;
        private static readonly Lazy<double> Slow = new(() => Math.Exp(1));
        private static readonly IExpLike Expo = new Exper();

        public static double ThroughBigIntegerLog(double x) => BigInteger.Log(new BigInteger(x));
        public static double ThroughAnInterfaceCall(double x) => Expo.Apply(x);
        public static double ThroughAConstrainedGenericCall(double x) => Constrained<ExperStruct>(x);
        public static double ThroughAStaticDelegateTable(double x) => Table[0](x);
        public static double ThroughAFieldDelegate(double x) => Field(x);
        public static double ThroughADecoyedDelegateTable(double x) { Func<double, double> decoy = Math.Abs; return decoy(x) + Table[0](x); }
        public static double ThroughGenericMathExp(double x) => GenericExp(x);
        public static double ThroughComplexExp(double x) => System.Numerics.Complex.Exp(new System.Numerics.Complex(x, 0)).Real;
        public static double ThroughMathSin(double x) => Math.Sin(x);
        public static double ThroughAVirtualCall(double x) => new Exper().Overridable(x);
        public static double ThroughDynamicInvoke(double x) => (double)Field.DynamicInvoke(x)!;
        public static double ThroughLazy(double x) => Slow.Value + x;
        public static double ThroughASortWithAComparison(double x) { var a = new[] { x, 1.0 }; Array.Sort(a, (p, q) => Math.Exp(p).CompareTo(Math.Exp(q))); return a[0]; }
        public static double Clean(double x) => Math.Sqrt(Math.Abs(x)) + Math.Floor(x);
        public static double ThroughATracedDelegate(double x) => Apply(Math.Abs, x);

        private static double Apply(Func<double, double> f, double x) => f(x);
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
