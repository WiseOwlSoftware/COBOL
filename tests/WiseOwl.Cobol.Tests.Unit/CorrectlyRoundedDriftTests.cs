// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using System.Reflection;
using System.Reflection.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Holds <see cref="CorrectlyRoundedAttribute"/> to the property it states (kb/Work PB6898 decision 5): a runtime body that returns a binary64 value carries the mark
/// EXACTLY when every path through its IL is shown to reach no floating-point library function IEC 60559 does not require to be correctly rounded (<c>Math.Sin</c>, <c>Log</c>,
/// <c>Exp</c>, <c>Pow</c> and the rest). The compile-time fold calls only marked binary64 bodies, so a missing mark is a function that never folds and a wrong one is a value the
/// compiling machine and the running machine may disagree about; a body added later is checked here without anyone listing it.
/// <para>The rule is STRUCTURAL, not a trace of which delegate or override runs (every attempt to prove that from IL was beaten by a new shape, rounds 3 to 5). A marked body, and every
/// method of the runtime it reaches, may contain only (a) calls to methods the walk then checks: a static method or a non-virtual instance method of the runtime, and (b) calls to a
/// BCL member that is a line of <c>TestData/correctly-rounded-bcl-members.tsv</c> (its exact signature, with the reason it computes no platform-library value) AND is non-virtual (a
/// non-virtual member of any type, a static, a constructor or a struct method, names exactly the code that runs). Each of these is a finding, with no tracing and no exception: a delegate member of any kind (<c>Invoke</c>, <c>DynamicInvoke</c>, <c>BeginInvoke</c>, a
/// delegate constructor), an <c>ldftn</c> or <c>ldvirtftn</c>, a <c>calli</c>, a constrained call, a call to a virtual, abstract or interface method (an override the IL cannot fix),
/// and a token the walk cannot resolve. A body that needs a delegate or an overridable member is simply not marked and keeps its run-time call. The one allowance outside the list is
/// <see cref="AllowedPairs"/>. The run unit, <c>ExceptionEngine</c> and its <c>ArgumentExceptions</c> are a stated boundary.</para>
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
    [InlineData(nameof(Plants.ThroughAnObjectFieldDelegate), "delegate")]
    [InlineData(nameof(Plants.ThroughARefFieldDelegate), "delegate")]
    [InlineData(nameof(Plants.ThroughAnOutParameterDelegate), "delegate")]
    [InlineData(nameof(Plants.ThroughAParameterDelegate), "delegate")]
    [InlineData(nameof(Plants.ThroughGenericMathExp), "Double")]
    [InlineData(nameof(Plants.ThroughComplexExp), "Complex")]
    [InlineData(nameof(Plants.ThroughMathSin), "Math")]
    [InlineData(nameof(Plants.ThroughAVirtualCall), "virtual")]
    [InlineData(nameof(Plants.ThroughDynamicInvoke), "DynamicInvoke")]
    [InlineData(nameof(Plants.ThroughLazy), "Lazy")]
    [InlineData(nameof(Plants.ThroughASortWithAComparison), "Sort")]
    [InlineData(nameof(Plants.ThroughAnOverriddenToString), "virtual")]
    [InlineData(nameof(Plants.ThroughAnOverriddenEquals), "virtual")]
    [InlineData(nameof(Plants.ThroughAnOverriddenGetHashCode), "virtual")]
    [InlineData(nameof(StaticPlants.ThroughAStaticSetByAnInitializer), "Exp")]
    [InlineData(nameof(StaticPlants.ThroughAMutableStatic), "mutable static")]
    [InlineData(nameof(StaticPlants.ThroughAProviderArgument), "format provider")]
    [InlineData(nameof(StaticPlants.ThroughANullProvider), "format provider")]
    [InlineData(nameof(StaticPlants.ThroughABranchedProvider), "format provider")]
    [InlineData(nameof(StaticPlants.ThroughAStaticArrayFilledElsewhere), "reference type")]
    [InlineData(nameof(StaticPlants.ThroughAStaticObjectFilledElsewhere), "reference type")]
    public void TheWalk_FailsClosed_OnEveryShapeAMarkedBodyCouldHideBehind(string plant, string expected)
    {
        var method = (typeof(Plants).GetMethod(plant, BindingFlags.Public | BindingFlags.Static) ?? typeof(StaticPlants).GetMethod(plant, BindingFlags.Public | BindingFlags.Static))!;
        string? finding = FirstFinding(method, [], []);
        Assert.NotNull(finding);
        Assert.Contains(expected, finding, StringComparison.Ordinal);
    }

    [Fact]
    public void TheWalk_FindsTheLibraryCallsOfTheUnmarkedBodies_AndPassesCleanOnes()
    {
        Assert.Contains("Sin", FirstFinding(typeof(TrigonometricFunctions).GetMethod(nameof(TrigonometricFunctions.Sin), [typeof(double)])!, [], []));
        Assert.Contains("Pow", FirstFinding(typeof(FinancialFunctions).GetMethod(nameof(FinancialFunctions.PresentValue), [typeof(double), typeof(ReadOnlySpan<double>)])!, [], []));
        Assert.Null(FirstFinding(typeof(Plants).GetMethod(nameof(Plants.Clean))!, [], []));
        Assert.Null(FirstFinding(typeof(CleanStaticPlants).GetMethod(nameof(CleanStaticPlants.ThroughACleanStatic))!, [], []));
        Assert.Null(FirstFinding(typeof(CleanStaticPlants).GetMethod(nameof(CleanStaticPlants.ThroughTheInvariantProvider))!, [], []));
    }

    /// <summary>The first thing on any path from <paramref name="method"/> the walk cannot show to be free of the platform math library, or null.</summary>
    private static string? FirstFinding(MethodBase method, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        if (!seen.Add(method)) return null;
        path.Add(method);
        try { return Walk(method, seen, path); }
        finally { path.RemoveAt(path.Count - 1); }
    }

    private readonly record struct Op(OpCode Code, int Operand, int Offset);

    /// <summary>The instructions of <paramref name="method"/>, or null when it has no IL (abstract, extern).</summary>
    private static List<Op>? Decode(MethodBase method, HashSet<int>? targets = null)
    {
        if (method.GetMethodBody()?.GetILAsByteArray() is not { } il) return null;
        var ops = new List<Op>();
        for (int i = 0; i < il.Length;)
        {
            int start = i;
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
            ops.Add(new Op(code, size >= 4 ? BitConverter.ToInt32(il, i) : 0, start));
            if (targets is not null)
            {
                int next = i + size;
                if (code.OperandType == OperandType.ShortInlineBrTarget) targets.Add(next + (sbyte)il[i]);
                else if (code.OperandType == OperandType.InlineBrTarget) targets.Add(next + BitConverter.ToInt32(il, i));
                else if (code.OperandType == OperandType.InlineSwitch)
                    for (int k = 0; k < BitConverter.ToInt32(il, i); k++) targets.Add(next + BitConverter.ToInt32(il, i + 4 + 4 * k));
            }
            i += size;
        }
        return ops;
    }

    private static Type[] TypeArgs(MethodBase m) => m.DeclaringType is { IsGenericType: true } dt ? dt.GetGenericArguments() : [];

    private static Type[] MethodArgs(MethodBase m) => m.IsGenericMethod ? m.GetGenericArguments() : [];

    private static string? Walk(MethodBase method, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        try { method.GetMethodBody(); }
        catch (Exception e) { return $"has a body the walk cannot read ({e.GetType().Name}) in {Describe(method)}"; }
        var targets = new HashSet<int>();
        var ops = Decode(method, targets);
        if (ops is null)
            return method.IsAbstract || method.DeclaringType!.IsInterface ? null : $"has no IL the walk can read in {Describe(method)}";
        Type? constrained = null;
        Op previous = default;
        var handlers = method.GetMethodBody()!.ExceptionHandlingClauses;
        foreach (var op in ops)
        {
            var before = previous;
            previous = op;
            if (op.Code == OpCodes.Calli) return $"makes an indirect call (calli) in {Describe(method)}";
            if (op.Code == OpCodes.Ldftn || op.Code == OpCodes.Ldvirtftn) return $"takes a function pointer (ldftn) for a delegate in {Describe(method)}";
            if (op.Code == OpCodes.Constrained)
            {
                // A constrained call on a VALUE type that the IL names (the instantiation of a generic struct parameter) reaches that struct's own method: a struct cannot be
                // overridden, so the callee is resolved from the type, with no flow analysis. On a reference type or an unresolved type parameter it is a finding.
                try { constrained = method.Module.ResolveType(op.Operand, TypeArgs(method), MethodArgs(method)); }
                catch (Exception) { return $"makes a constrained call on a type the walk cannot resolve in {Describe(method)}"; }
                if (!constrained.IsValueType || constrained.IsGenericParameter) return $"makes a constrained call on {constrained.Name}, which is not a closed value type, in {Describe(method)}";
                previous = before;   // the prefix is not the instruction that loaded the arguments
                continue;
            }
            if (op.Code == OpCodes.Ldsfld || op.Code == OpCodes.Ldsflda || op.Code == OpCodes.Stsfld)
            {
                FieldInfo field;
                try { field = method.Module.ResolveField(op.Operand, TypeArgs(method), MethodArgs(method))!; }
                catch (Exception e) { return $"has a field token the walk cannot resolve ({e.GetType().Name}) in {Describe(method)}"; }
                if (StaticFieldFinding(method, field, op.Code == OpCodes.Stsfld, seen, path) is { } fieldFinding) return fieldFinding;
                continue;
            }
            if (op.Code.OperandType != OperandType.InlineMethod) continue;
            MethodBase callee;
            try { callee = method.Module.ResolveMethod(op.Operand, TypeArgs(method), MethodArgs(method))!; }
            catch (Exception e) { return $"has a call token the walk cannot resolve ({e.GetType().Name}) in {Describe(method)}"; }
            var finding = Judge(method, callee, op, constrained, before, targets, handlers, seen, path);
            constrained = null;
            if (finding is not null) return finding;
        }
        return null;
    }

    private static string? Judge(MethodBase caller, MethodBase callee, Op call, Type? constrained, Op before, HashSet<int> targets, IList<ExceptionHandlingClause> handlers, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        var type = callee.DeclaringType;
        if (type is null) return $"calls a method with no declaring type in {Describe(caller)}";
        if (typeof(Delegate).IsAssignableFrom(type)) return $"uses a delegate ({type.Name}.{callee.Name}) in {Describe(caller)}";
        if (constrained is not null)
        {
            // the struct's own implementation of an interface method; a virtual slot of a class (ToString, Equals, GetHashCode) is not resolved here and stays a finding
            if (!type.IsInterface) return $"makes a constrained call to a virtual slot ({Describe(callee)}) on {constrained.Name} in {Describe(caller)}";
            var map = constrained.GetInterfaceMap(type);
            int at = Array.IndexOf(map.InterfaceMethods, callee);
            if (at < 0) return $"makes a constrained call the walk cannot resolve to {constrained.Name}'s own method ({Describe(callee)}) in {Describe(caller)}";
            callee = map.TargetMethods[at];
            type = callee.DeclaringType!;
        }
        else if (callee.IsAbstract || type.IsInterface || callee.IsVirtual && call.Code != OpCodes.Call)
            return $"calls a virtual, abstract or interface method ({Describe(callee)}) whose override the IL does not fix, in {Describe(caller)}";
        if (type == typeof(RunUnit) || type == typeof(WiseOwl.Cobol.Runtime.Exceptions.ExceptionEngine) || type == typeof(WiseOwl.Cobol.Runtime.Exceptions.ArgumentExceptions))
            return null;   // BOUNDARY: a read of the run unit or a raise decides WHETHER a body answers or answers a default, never the bits of a value it returns; ConstantFold runs a body with no run unit (RunUnit.TryRunAmbientFree) and declines one that touches it
        if (type == typeof(WiseOwl.Cobol.Runtime.Values.Text.ExaminedText) || type == typeof(WiseOwl.Cobol.Runtime.Values.Text.TextCursor))
            return null;   // BOUNDARY: the characters of an operand where they stand, as the indexer of a string gives them: bytes and bits become characters there, and no number is computed
        if (type.Assembly == Runtime || IsPlant(type)) return FirstFinding(callee, seen, path);
        string key = Key(callee);
        if (Members.ContainsKey(key))
            return ProviderFinding(caller, callee, call, before, targets, handlers);
        if (AllowedPairs.ContainsKey(($"{caller.DeclaringType!.Name}.{caller.Name}", key))) return null;
        if (CollectTo is not null) { Collected.Add(key); return null; }
        return $"calls {key}, a BCL member that is not on TestData/correctly-rounded-bcl-members.tsv, from {Describe(caller)}";
    }

    /// <summary>A static field read or written by a marked body: only an <c>initonly</c> field of the runtime, whose type initializer the same rule then walks (a field set there by a call the
    /// walk did not visit is how a library value would arrive without a call in the body), and a listed BCL field. A mutable static is a finding.</summary>
    private static string? StaticFieldFinding(MethodBase reader, FieldInfo field, bool store, HashSet<MethodBase> seen, List<MethodBase> path)
    {
        var type = field.DeclaringType!;
        string name = $"{type.Name}.{field.Name}";
        if (type == typeof(Plants)) return null;   // the older fixtures keep the delegates and tables they plant in static fields; the static-field rule has its own fixtures (StaticPlants)
        if (type.Assembly != Runtime && !IsPlant(type))
            return Members.ContainsKey($"{type.FullName}::{field.Name}") ? null : $"reads the static field {name}, which is not on TestData/correctly-rounded-bcl-members.tsv, in {Describe(reader)}";
        if (type.Name.StartsWith("<>", StringComparison.Ordinal)) return null;   // the compiler's cache of a static lambda or method group: its delegate is itself a finding (ldftn, Invoke)
        if (!field.IsInitOnly) return $"reads or writes the mutable static field {name} in {Describe(reader)}";
        if (store && reader != type.TypeInitializer) return $"writes the static field {name} outside its type initializer in {Describe(reader)}";
        if (!store && !IsImmutable(field.FieldType, []))
            return $"loads the static field {name} of type {field.FieldType.Name}, a reference type that is not string and not an immutable type of the runtime (an array or object can be mutated after its initializer ran), in {Describe(reader)}";
        return type.TypeInitializer is { } initializer ? FirstFinding(initializer, seen, path) : null;
    }

    /// <summary>A listed member that takes an <see cref="IFormatProvider"/> calls back into it: it passes only when the provider is the last argument and was loaded by the instruction
    /// just before the call from <c>CultureInfo.InvariantCulture</c> or <c>NumberFormatInfo.InvariantInfo</c>, whose behavior is fixed.</summary>
    private static string? ProviderFinding(MethodBase caller, MethodBase callee, Op call, Op before, HashSet<int> targets, IList<ExceptionHandlingClause> handlers)
    {
        var parameters = callee.GetParameters();
        if (!parameters.Any(q => q.ParameterType == typeof(IFormatProvider))) return null;
        if (parameters[^1].ParameterType == typeof(IFormatProvider) && before.Code.OperandType == OperandType.InlineMethod
            && !targets.Contains(call.Offset) && !targets.Contains(before.Offset)
            && !handlers.Any(h => InHandler(h, call.Offset) || InHandler(h, before.Offset)))
        {
            try
            {
                var loaded = caller.Module.ResolveMethod(before.Operand, TypeArgs(caller), MethodArgs(caller))!;
                if (loaded.DeclaringType == typeof(System.Globalization.CultureInfo) && loaded.Name == "get_InvariantCulture") return null;
                if (loaded.DeclaringType == typeof(System.Globalization.NumberFormatInfo) && loaded.Name == "get_InvariantInfo") return null;
            }
            catch (Exception) { /* falls to the finding */ }
        }
        return $"passes a format provider to {Describe(callee)} that is not loaded directly from CultureInfo.InvariantCulture or NumberFormatInfo.InvariantInfo, in {Describe(caller)}";
    }

    /// <summary>A value of this type cannot change after its initializer ran: a primitive, enum or string; a value type whose fields are such; or a sealed class of the runtime
    /// whose every instance field is <c>initonly</c> and of such a type. An array never is, and neither is any other reference type.</summary>
    private static bool IsImmutable(Type type, HashSet<Type> visiting)
    {
        if (type.IsPrimitive || type.IsEnum || type == typeof(string) || type == typeof(decimal)) return true;
        if (type.IsArray || type.IsPointer || type.IsByRef || type.IsGenericParameter || type.IsInterface) return false;
        if (type.Assembly != Runtime && !type.IsValueType) return false;
        if (!type.IsValueType && !type.IsSealed) return false;
        if (!visiting.Add(type)) return true;
        foreach (var f in type.GetFields(BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic))
        {
            if (!type.IsValueType && !f.IsInitOnly) return false;
            if (!IsImmutable(f.FieldType, visiting)) return false;
        }
        return true;
    }

    /// <summary>True when <paramref name="offset"/> lies in the handler or the filter of <paramref name="clause"/>: control reaches such code by an exception, not by falling through.</summary>
    private static bool InHandler(ExceptionHandlingClause clause, int offset) =>
        (offset >= clause.HandlerOffset && offset < clause.HandlerOffset + clause.HandlerLength)
        || (clause.Flags == ExceptionHandlingClauseOptions.Filter && offset >= clause.FilterOffset && offset < clause.HandlerOffset);

    /// <summary>The exact signature of a BCL member, over its generic type definition: <c>System.Math::Double Sqrt(Double)</c>.</summary>
    private static string Key(MethodBase m)
    {
        var t = m.DeclaringType!;
        if (!t.IsGenericType) return $"{t.FullName}::{m}";
        var def = MethodBase.GetMethodFromHandle(m.MethodHandle, t.GetGenericTypeDefinition().TypeHandle)!;
        return $"{t.GetGenericTypeDefinition().FullName}::{def}";
    }

    private static bool IsPlant(Type t) => t.FullName!.StartsWith(typeof(CorrectlyRoundedDriftTests).FullName + "+", StringComparison.Ordinal);

    private static string Describe(MethodBase m) => $"{m.DeclaringType?.Name}.{m.Name}";

    /// <summary>Bodies the walk must find a fault in (or, for <see cref="Clean"/>, none).</summary>
    public static class Plants
    {
        private static readonly Dictionary<int, Func<double, double>> Table = new() { [0] = Math.Exp };
        private static readonly Func<double, double> Field = Math.Exp;
        private static readonly object Boxed = Field;

        private static void GetDelegate(out Func<double, double> f) => f = Field;
        private static readonly Lazy<double> Slow = new(() => Math.Exp(1));
        private static readonly IExpLike Expo = new Exper();

        public static double ThroughBigIntegerLog(double x) => BigInteger.Log(new BigInteger(x));
        public static double ThroughAnInterfaceCall(double x) => Expo.Apply(x);
        public static double ThroughAConstrainedGenericCall(double x) => Constrained<ExperStruct>(x);
        public static double ThroughAStaticDelegateTable(double x) => Table[0](x);
        public static double ThroughAFieldDelegate(double x) => Field(x);
        public static double ThroughAnObjectFieldDelegate(double x) { Func<double, double> decoy = Math.Abs; return decoy(x) + ((Func<double, double>)Boxed)(x); }
        public static double ThroughARefFieldDelegate(double x) { Func<double, double> decoy = Math.Abs; ref readonly var r = ref Field; return decoy(x) + r(x); }
        public static double ThroughAnOutParameterDelegate(double x) { Func<double, double> decoy = Math.Abs; GetDelegate(out var f); return decoy(x) + f(x); }
        public static double ThroughAParameterDelegate(double x) => Apply(Field, x);
        public static double ThroughAnOverriddenToString(double x) => new Overrider().ToString()!.Length + x;
        public static double ThroughAnOverriddenEquals(double x) => new Overrider().Equals(null) ? x : 0;
        public static double ThroughAnOverriddenGetHashCode(double x) => new Overrider().GetHashCode() + x;
        public static double ThroughADecoyedDelegateTable(double x) { Func<double, double> decoy = Math.Abs; return decoy(x) + Table[0](x); }
        public static double ThroughGenericMathExp(double x) => GenericExp(x);
        public static double ThroughComplexExp(double x) => System.Numerics.Complex.Exp(new System.Numerics.Complex(x, 0)).Real;
        public static double ThroughMathSin(double x) => Math.Sin(x);
        public static double ThroughAVirtualCall(double x) => new Exper().Overridable(x);
        public static double ThroughDynamicInvoke(double x) => (double)Field.DynamicInvoke(x)!;
        public static double ThroughLazy(double x) => Slow.Value + x;
        public static double ThroughASortWithAComparison(double x) { var a = new[] { x, 1.0 }; Array.Sort(a, (p, q) => Math.Exp(p).CompareTo(Math.Exp(q))); return a[0]; }
        public static double Clean(double x) => Math.Sqrt(Math.Abs(x)) + Math.Floor(x);

        private static double Apply(Func<double, double> f, double x) => f(x);
        private static double Constrained<T>(double x) where T : struct, IExpLike => default(T).Apply(x);
        private static double GenericExp<T>(T x) where T : System.Numerics.IExponentialFunctions<T> => double.CreateTruncating(T.Exp(x));
        private static double GenericExp(double x) => GenericExp<double>(x);

        private sealed class Overrider
        {
            public override string ToString() => Math.Exp(1).ToString();
            public override bool Equals(object? o) => Math.Exp(1) > 0;
            public override int GetHashCode() => (int)Math.Exp(1);
        }

        private interface IExpLike { double Apply(double x); }
        private struct ExperStruct : IExpLike { public double Apply(double x) => Math.Exp(x); }

        private class Exper : IExpLike
        {
            public double Apply(double x) => Math.Exp(x);
            public virtual double Overridable(double x) => x;
        }
    }

    /// <summary>Static-field and format-provider fixtures, kept apart from <see cref="Plants"/> so its own type initializer does not decide them.</summary>
    public static class StaticPlants
    {
        private static readonly double Computed = Math.Exp(1);
        private static double Mutable = 1;

        public static double ThroughAStaticSetByAnInitializer(double x) => Computed + x;
        public static double ThroughAMutableStatic(double x) => Mutable + x;
        public static double ThroughAProviderArgument(double x, IFormatProvider provider) => int.Parse("1", provider) + x;
        public static double ThroughANullProvider(double x) => int.Parse("1", null) + x;

        // `(c ? null : p) ?? InvariantCulture` compiles to dup; brtrue L; pop; call get_InvariantCulture; L: call Parse, so the call just before Parse is the Invariant load yet the
        // provider can be p: the call is a branch target.
        public static double ThroughABranchedProvider(double x, bool c, IFormatProvider p) => int.Parse("1", (c ? null : p) ?? System.Globalization.CultureInfo.InvariantCulture) + x;

        private static readonly double[] Table = new double[1];
        private sealed class Box { public double V; }
        private static readonly Box Held = new();

        /// <summary>Not called by any marked body; it is the writer that fills the tables after their initializers ran.</summary>
        public static void Fill() { Table[0] = Math.Exp(1); Held.V = Math.Exp(1); }

        public static double ThroughAStaticArrayFilledElsewhere(double x) => Table[0] + x;
        public static double ThroughAStaticObjectFilledElsewhere(double x) => Held.V + x;
    }

    /// <summary>The clean counterpart: an initonly static whose initializer is itself clean, and the invariant provider.</summary>
    public static class CleanStaticPlants
    {
        private static readonly double Half = 0.5;

        public static double ThroughACleanStatic(double x) => Half + x;
        public static double ThroughTheInvariantProvider(double x) => int.Parse("1", System.Globalization.CultureInfo.InvariantCulture) + x;
    }
}
