// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Holds <see cref="CorrectlyRoundedAttribute"/> to the property it states (kb/Work PB6898 decision 5): a runtime body that returns a binary64 value carries the mark
/// EXACTLY when no path through its IL, into the runtime's own methods, reaches a floating-point library function IEC 60559 does not require to be correctly rounded
/// (<c>Math.Sin</c>, <c>Log</c>, <c>Exp</c>, <c>Pow</c> and the rest). The compile-time fold calls only marked binary64 bodies, so a missing mark is a function that never folds and
/// a wrong one is a value the compiling machine and the running machine may disagree about; a body added later is checked here without anyone listing it.
/// <para>The walk follows <c>call</c>, <c>callvirt</c>, <c>newobj</c> and <c>ldftn</c> into every method of the runtime assembly; a callee in the BCL is judged by its type: the
/// <c>Math</c> and <c>MathF</c> members IEC 60559 fixes (Sqrt, Abs, Floor, Ceiling, Truncate, Round, Min, Max, MaxMagnitude, MinMagnitude, Sign, CopySign, ScaleB, BitIncrement, BitDecrement,
/// IEEERemainder, FusedMultiplyAdd) are correctly rounded, any other is not, and the generic-math spelling of the same functions on <c>double</c> and <c>float</c> is judged by
/// name. A virtual call is judged by the method it names, not by an override it cannot see.</para>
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

    private static readonly Dictionary<short, OpCode> OpCodesByValue = typeof(OpCodes).GetFields(BindingFlags.Public | BindingFlags.Static)
        .Select(f => (OpCode)f.GetValue(null)!).ToDictionary(o => o.Value);

    private static readonly Assembly Runtime = typeof(CorrectlyRoundedAttribute).Assembly;

    [Fact]
    public void ABinary64Body_IsMarkedCorrectlyRounded_ExactlyWhenItReachesNoPlatformMathLibraryFunction()
    {
        var wrong = new List<string>();
        int n = 0;
        foreach (var body in ConstantEvaluator.Binary64Bodies().OrderBy(m => m.DeclaringType!.Name + "." + m.Name + m.GetParameters().Length, StringComparer.Ordinal))
        {
            n++;
            string? library = FirstLibraryFunction(body, []);
            bool marked = body.GetCustomAttribute<CorrectlyRoundedAttribute>() is not null;
            string name = $"{body.DeclaringType!.Name}.{body.Name}({string.Join(", ", body.GetParameters().Select(p => p.ParameterType.Name))})";
            if (marked && library is not null) wrong.Add($"{name} is marked [CorrectlyRounded] but reaches {library}");
            if (!marked && library is null) wrong.Add($"{name} reaches no platform math library function and is not marked [CorrectlyRounded]");
        }
        Assert.Contains("Math.Sin", FirstLibraryFunction(typeof(CobolIntrinsics).GetMethod(nameof(CobolIntrinsics.Sin), [typeof(double)])!, []));   // the walker finds a library call
        Assert.Contains("Math.Pow", FirstLibraryFunction(typeof(CobolIntrinsics).GetMethod(nameof(CobolIntrinsics.PresentValue), [typeof(double), typeof(ReadOnlySpan<double>)])!, []));
        Assert.True(n > 40, $"only {n} binary64 bodies found: the evaluator's scope moved and this test measures nothing");
        Assert.True(wrong.Count == 0, "the [CorrectlyRounded] mark and the IL disagree (kb/Work PB6898 decision 5):\n  " + string.Join("\n  ", wrong));
    }

    private static string? FirstLibraryFunction(MethodBase method, HashSet<MethodBase> seen)
    {
        if (!seen.Add(method)) return null;
        var body = method.GetMethodBody();
        if (body?.GetILAsByteArray() is not { } il) return null;
        Type[] typeArgs = method.DeclaringType is { IsGenericType: true } dt ? dt.GetGenericArguments() : [];
        Type[] methodArgs = method.IsGenericMethod ? method.GetGenericArguments() : [];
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
            if (op.OperandType == OperandType.InlineMethod)
            {
                MethodBase? callee;
                try { callee = method.Module.ResolveMethod(BitConverter.ToInt32(il, i), typeArgs, methodArgs); }
                catch (ArgumentException) { callee = null; }
                if (callee is not null && Judge(callee, seen) is { } hit) return hit;
            }
            i += size;
        }
        return null;
    }

    private static string? Judge(MethodBase callee, HashSet<MethodBase> seen)
    {
        var type = callee.DeclaringType;
        if (type is null) return null;
        if (type.Assembly == Runtime) return FirstLibraryFunction(callee, seen);
        if (type == typeof(Math) || type == typeof(MathF))
            return CorrectMath.Contains(callee.Name) ? null : $"{type.Name}.{callee.Name}";
        if (type == typeof(double) || type == typeof(float))
            return LibraryFunctions.Contains(callee.Name) ? $"{type.Name}.{callee.Name}" : null;
        return null;
    }
}
