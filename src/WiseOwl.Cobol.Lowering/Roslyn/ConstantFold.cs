// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Runtime.CompilerServices;

using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The one compile-time fold of an intrinsic-function call (the compiler folds anything it can at
/// compile time, rather than at runtime).
/// <para>The renderer has already decided everything about a call: which runtime body, at which argument carrier, with which arguments. The call node
/// it builds (<see cref="IntrinsicNodes"/>) is read as a constant expression (<see cref="ConstantCalls"/>), and when every part of it is a constant it is evaluated by the runtime body itself, by reflection over the runtime assembly the program will
/// run against, and the call is replaced by the constant node of the same static type (<see cref="Fold"/>). There is no second implementation of any function in the
/// compiler, and a function added to the runtime folds with no edit here.</para>
/// <para>What keeps a fold the run-time behaviour, not an approximation of it:
/// (1) the body runs with no ambient run unit (<see cref="RunUnit.TryRunAmbientFree"/>), so a body that reads the clock, the random sequence, the
/// locale, the last-exception register, the activation's edition or the exception-checking flags an argument error consults, is seen to have
/// touched it and keeps its run-time call; (2) a body that throws (a size error, a domain breach under COBOL-85) is not folded and raises at run
/// time, so SQRT(-1), CHAR out of range and the other argument errors keep their EC-ARGUMENT-FUNCTION behaviour exactly, whatever
/// the statement's checking turns out to be; (3) the body runs under three cultures and a result that differs is not folded; (4) a body returning
/// <c>double</c> or <c>float</c> runs only when it is marked <see cref="CorrectlyRoundedAttribute"/> (a transcendental function is the C library's of the
/// machine that runs it, and the compiling machine need not be that one), and a <c>float</c> result has no literal; (5) the literal carries the call's
/// declared C# type, so every consumer sees the same type.
/// Any construct this fold does not recognise leaves the call as it is.</para>
/// </summary>
internal static class ConstantFold
{
    /// <summary>A fold switched off for the current async flow only (<see cref="Disabled"/>), so a test that compiles a program both ways does not
    /// change what a parallel test compiles.</summary>
    private static readonly AsyncLocal<bool> s_disabledHere = new();

    private static readonly CultureInfo[] s_cultures = [CultureInfo.InvariantCulture, .. new[] { "tr-TR", "th-TH" }.Select(Installed).OfType<CultureInfo>()];

    private static long s_folded;

    /// <summary>The nodes evaluated in this async flow, where a test counts them.</summary>
    private static readonly AsyncLocal<StrongBox<long>?> s_evaluated = new();

    /// <summary>The number of calls folded in this process.</summary>
    internal static long Folded => Interlocked.Read(ref s_folded);

    /// <summary>Counts, from here on in this async flow, the nodes of constant calls the fold evaluates: they grow with the calls written, however they are nested.</summary>
    internal static StrongBox<long> CountEvaluated() => s_evaluated.Value = new StrongBox<long>();

    /// <summary>Is the fold on? (Not inside <see cref="Disabled"/>.)</summary>
    internal static bool Enabled => !s_disabledHere.Value;

    /// <summary>The scope inside which this async flow compiles without the fold: the baseline of the differential test
    /// (<c>ConstantFoldDifferentialTests</c>).</summary>
    internal static IDisposable Disabled()
    {
        bool prior = s_disabledHere.Value;
        s_disabledHere.Value = true;
        return new Restore(prior);
    }

    private sealed class Restore(bool prior) : IDisposable
    {
        public void Dispose() => s_disabledHere.Value = prior;
    }

    /// <summary><paramref name="call"/>, a runtime call the renderer built, folded to the constant node of its value when it is a constant call; otherwise <paramref name="call"/> itself.</summary>
    public static EmitExpr Fold(EmitBuilder b, EmitExpr call)
    {
        if (!Enabled) return call;
        ConstantEvaluator.Typed[]? values = null;
        // A body that touched the run unit or raised has no constant value, whatever it computed first.
        if (ConstantCalls.Read(call) is { } node && !RunUnit.TryRunAmbientFree(() => values = EvaluateAcrossCultures(node))) values = null;
        if (values is [var first, ..] && Array.TrueForAll(values, v => SameValue(v, first)) && Constant(b, first) is { } literal)
        {
            Interlocked.Increment(ref s_folded);
            return literal;
        }
        // A value that has only no literal, or not the same one under every culture, is an argument of the call around it all the same.
        ConstantCalls.Judge(call, values);
        return call;
    }

    /// <summary>The constant node of <paramref name="folded"/> in the static type the call declared, or null when the type, or the value in it, has no literal.</summary>
    private static EmitExpr? Constant(EmitBuilder b, ConstantEvaluator.Typed folded)
    {
        var k = new NumNodes(b);
        return folded.Value switch
        {
            // The minimum of a signed type is no literal of it: its digits are a larger type's, negated.
            long v when folded.Type == typeof(long) && v != long.MinValue => b.Constant(NumNodes.Long, v),
            int v when folded.Type == typeof(int) && v != int.MinValue => b.Constant(NumNodes.Int, v),
            bool v when folded.Type == typeof(bool) => b.Constant(NumNodes.Bool, v),
            string { Length: <= MaxStringLiteral } v when folded.Type == typeof(string) => b.Constant(NumNodes.Str, v),
            Int128 v when folded.Type == typeof(Int128) => Wide(b, k, v),
            CobolDec v when folded.Type == typeof(CobolDec) => b.Call(RuntimeRefs.CobolDec.From, null, Wide(b, k, v.Sig), b.Constant(NumNodes.Int, -v.Exp)),
            double v when folded.Type == typeof(double) && ConstantCalls.HasLiteral(v) => b.Constant(NumNodes.Dbl, v),
            _ => null,
        };
    }

    /// <summary>Is the value the same to the last bit? Two binary64 zeros of different sign, and two equal decimals of different scale, are not.</summary>
    private static bool SameValue(ConstantEvaluator.Typed a, ConstantEvaluator.Typed b) => (a.Value, b.Value) switch
    {
        (double x, double y) => BitConverter.DoubleToInt64Bits(x) == BitConverter.DoubleToInt64Bits(y),
        (CobolDec x, CobolDec y) => x.Sig == y.Sig && x.Exp == y.Exp,
        var (x, y) => Equals(x, y),
    };

    private static EmitExpr Wide(EmitBuilder b, NumNodes k, Int128 v)
    {
        if (v >= long.MinValue + 1 && v <= long.MaxValue) return k.W(b.Constant(NumNodes.Long, (long)v));
        var bits = (UInt128)v;
        return b.New(RuntimeRefs.Int128.New, b.Constant(NumNodes.ULong, (ulong)(bits >> 64)), b.Constant(NumNodes.ULong, (ulong)bits));
    }

    /// <summary>The value of <paramref name="node"/> under each culture of <see cref="s_cultures"/>.</summary>
    private static ConstantEvaluator.Typed[] EvaluateAcrossCultures(ConstantNode node)
    {
        var thread = Thread.CurrentThread;
        var culture = thread.CurrentCulture;
        var uiCulture = thread.CurrentUICulture;
        var values = new ConstantEvaluator.Typed[s_cultures.Length];
        try
        {
            for (int i = 0; i < values.Length; i++)
            {
                thread.CurrentCulture = thread.CurrentUICulture = s_cultures[i];
                values[i] = ConstantEvaluator.Evaluate(node, i, out int evaluated);
                if (s_evaluated.Value is { } count) count.Value += evaluated;
            }
        }
        finally
        {
            thread.CurrentCulture = culture;
            thread.CurrentUICulture = uiCulture;
        }
        return values;
    }

    private static CultureInfo? Installed(string name)
    {
        try { return CultureInfo.GetCultureInfo(name); }
        catch (CultureNotFoundException) { return null; }
    }

    /// <summary>The longest string result written as a literal into the program.</summary>
    private const int MaxStringLiteral = 8192;
}
