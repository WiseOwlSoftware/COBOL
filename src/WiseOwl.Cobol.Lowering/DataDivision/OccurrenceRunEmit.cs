// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>⛔ THE ONE EMIT OF A TABLE'S INITIAL CONTENT FROM ITS OCCURRENCE RUNS (kb/Work PB1722). Every lane that
/// writes the initial state of a table — the record-struct arrays (<see cref="FieldInitializer.FieldInit"/>), the
/// character-image and bit-carrier seeds (<see cref="ImageInitializer"/>), the dynamic-capacity seed switch
/// (<see cref="ValueInitializer.DynTableNew"/>) and the group-VALUE slicer (<see cref="GroupValueSlicer"/>) — composes
/// ONE element per run period and emits the run, never one element per occurrence. The runs come from
/// <see cref="TableValueRuns.Of"/> (or, for the slicer, <see cref="RunsOfRepeats"/>), so the emitted text is
/// proportional to the table's DESCRIPTION, not to its element count: a `10000 x 10000` table used to compile to an
/// array literal of one hundred million element initializers.
/// <para>⛔ EMIT-TREE NODES (kb/Work PB6882, decision 8): each form is a node of the Tables family built with <see cref="EmitBuilder"/> and <c>RuntimeRefs</c>, and an element is a node too, composed by a producer that
/// states nodes (no text enters here, so no hatch node is made). Elements are compared by their canonical dump (<see cref="EmitTreeDump"/>), the one equality of nodes. A caller that composes text takes a node
/// through <see cref="EmitHole.Text"/>.</para></summary>
internal static class OccurrenceRunEmit
{
    private static readonly PrimitiveType IntType = SeedNodes.IntType;

    /// <summary>Every occurrence 1..<paramref name="n"/> in one uniform run — a table whose occurrences all
    /// initialize alike (§2023:13.18.63.4 GR9).</summary>
    public static IReadOnlyList<OccurrenceRun> Uniform(int n) => n > 0 ? [new OccurrenceRun(1, n, 1)] : [];

    /// <summary>The runs of occurrences 1..<paramref name="n"/> whose content REPEATS, where
    /// <paramref name="same"/>(a, b) compares occurrences a and b — the slicer's runs, whose occurrences are windows
    /// of one compile-time area (<see cref="GroupArea"/>) and are compared directly rather than derived from a table
    /// VALUE. Each run is grown from its first occurrence under period 1 and under <paramref name="hint"/> (the
    /// period the area's repeated unit gives this element width, <see cref="GroupArea.PeriodFor"/>), and the longer
    /// one is kept, so a figurative fill is one run and an ALL literal one periodic run.</summary>
    public static IReadOnlyList<OccurrenceRun> RunsOfRepeats(int n, int hint, Func<int, int, bool> same)
    {
        var runs = new List<OccurrenceRun>();
        int start = 1;
        while (start <= n)
        {
            int bestPeriod = 1, bestLast = start;
            foreach (int p in hint > 1 ? new[] { 1, hint } : [1])
            {
                int o = start + p;
                while (o <= n && same(o - p, o)) o++;
                int last = Math.Min(o - 1, n);
                if (last > bestLast) (bestPeriod, bestLast) = (p, last);
            }
            runs.Add(new OccurrenceRun(start, bestLast, Math.Min(bestPeriod, bestLast - start + 1)));
            start = bestLast + 1;
        }
        return runs;
    }

    /// <summary>A FIXED table's initial elements as a run-time-built array: <c>CobolTable.Fill&lt;T&gt;(n, (int
    /// __oD) =&gt; …)</c>, the lambda selecting the run and, inside a periodic run, the element by its phase.
    /// <paramref name="depth"/> (the number of OCCURS levels above the table) names the parameter, so a nested
    /// table's lambda never shadows its enclosing one.</summary>
    public static EmitExpr Array(EmitBuilder b, EmitType elementType, int n, IReadOnlyList<OccurrenceRun> runs, Func<int, EmitExpr> elementAt, int depth)
    {
        using var family = b.Family(EmitFamily.Tables);
        var parameter = Parameter(b, $"__o{depth}");
        var arms = Arms(b, parameter, runs, elementAt);
        EmitExpr body = arms.Count switch
        {
            0 => b.Default(elementType),
            1 => arms[0].Expr,
            _ => b.SwitchExpr(Occurrence(b, parameter),
                [.. arms.Take(arms.Count - 1).Select(a => b.SwitchArm(b.RelationalPattern(BinaryOp.LessOrEqual, b.Constant(IntType, a.Last)), a.Expr))], arms[^1].Expr),
        };
        var fill = new MethodInstance(RuntimeRefs.CobolTable.Fill, [elementType]);
        return b.Call(fill, null, SeedNodes.Int(b, n), Lambda(b, new GenericInstance(RuntimeRefs.Types.Func_2, [IntType, elementType]), [parameter], body));
    }

    /// <summary>A DYNAMIC-capacity table's per-occurrence seed, <c>(int __i) =&gt; …</c> over occurrences
    /// 1..cap (the runs), and <paramref name="beyond"/> for every other occurrence number — the element as it
    /// stands with no table VALUE keyed to it. A run that composes exactly <paramref name="beyond"/> needs no arm.</summary>
    public static EmitExpr Switch(EmitBuilder b, EmitType elementType, IReadOnlyList<OccurrenceRun> runs, Func<int, EmitExpr> elementAt, EmitExpr beyond)
    {
        using var family = b.Family(EmitFamily.Tables);
        var parameter = Parameter(b, "__i");
        string beyondKey = EmitTreeDump.Dump(beyond);
        var arms = Arms(b, parameter, runs, elementAt).Where(a => !(a.Uniform && a.Key == beyondKey)).ToList();
        EmitExpr body = arms.Count == 0
            ? beyond
            : b.SwitchExpr(Occurrence(b, parameter),
                [.. arms.Select(a => b.SwitchArm(b.AndPattern(b.RelationalPattern(BinaryOp.GreaterOrEqual, b.Constant(IntType, a.First)),
                    b.RelationalPattern(BinaryOp.LessOrEqual, b.Constant(IntType, a.Last))), a.Expr))],
                beyond);
        return Lambda(b, new GenericInstance(RuntimeRefs.Types.Func_2, [IntType, elementType]), [parameter], body);
    }

    /// <summary>A table's initial IMAGE (a string expression): each run's period of element images concatenated
    /// once and repeated (<c>CobolString.Repeat</c>), the remainder of a periodic run appended.</summary>
    public static EmitExpr Image(EmitBuilder b, IReadOnlyList<OccurrenceRun> runs, Func<int, EmitExpr> elementAt)
    {
        using var family = b.Family(EmitFamily.Tables);
        var parts = new List<EmitExpr>();
        foreach (var run in Merged(runs, elementAt))
        {
            int p = run.Nodes.Count;
            EmitExpr unit = p == 1 ? run.Nodes[0] : b.Concat([.. run.Nodes]);
            int reps = run.Length / p, rem = run.Length % p;
            if (reps > 0) parts.Add(reps == 1 ? unit : SeedNodes.Repeat(b, unit, reps));
            if (rem > 0) parts.AddRange(run.Nodes.Take(rem));
        }
        return SeedNodes.Concat(b, parts);
    }

    /// <summary>The parameter of a lambda over an occurrence number: <c>int name</c>.</summary>
    public static ParameterDecl Parameter(EmitBuilder b, string name) => b.Stamp(new ParameterDecl(name, IntType, Nullability.Oblivious, null));

    /// <summary>The occurrence number: <paramref name="parameter"/>, the first parameter of the lambda being built.</summary>
    private static Load Occurrence(EmitBuilder b, ParameterDecl parameter) => b.Load(b.ParamAt(0, parameter.Name, parameter.Type));

    /// <summary>The lambda <c>(parameters) =&gt; body</c> of <paramref name="delegateType"/>, which captures nothing: a field initializer has no <c>this</c> to capture, so it is static.</summary>
    public static Lambda Lambda(EmitBuilder b, EmitType delegateType, ImmutableArray<ParameterDecl> parameters, EmitExpr body) =>
        b.Lambda(null, parameters, b.Block(b.Return(body)), delegateType, isStatic: true);

    private readonly record struct Arm(int First, int Last, bool Uniform, string Key, EmitExpr Expr);

    /// <summary>One expression per (merged) run: its one element, or — for a periodic run — a switch on the
    /// occurrence's phase within the run.</summary>
    private static List<Arm> Arms(EmitBuilder b, ParameterDecl parameter, IReadOnlyList<OccurrenceRun> runs, Func<int, EmitExpr> elementAt)
    {
        var arms = new List<Arm>();
        foreach (var run in Merged(runs, elementAt))
        {
            int p = run.Nodes.Count;
            EmitExpr expr = p == 1
                ? run.Nodes[0]
                : b.SwitchExpr(b.Binary(BinaryOp.Remainder, b.Binary(BinaryOp.Subtract, Occurrence(b, parameter), b.Constant(IntType, run.First)), b.Constant(IntType, p)),
                    [.. run.Nodes.Take(p - 1).Select((t, i) => b.SwitchArm(b.ConstantPattern(b.Constant(IntType, i)), t))], run.Nodes[^1]);
            arms.Add(new Arm(run.First, run.Last, p == 1, run.Keys[0], expr));
        }
        return arms;
    }

    private sealed record ComposedRun(int First, int Last, IReadOnlyList<EmitExpr> Nodes, IReadOnlyList<string> Keys)
    {
        public int Length => Last - First + 1;
    }

    /// <summary>Each run with its period's elements composed ONCE, adjacent uniform runs of identical element merged (an occurrence range two phrases split for no visible difference is one run).
    /// Elements are compared by their canonical dump (<see cref="EmitTreeDump"/>), the one equality of nodes.</summary>
    private static List<ComposedRun> Merged(IReadOnlyList<OccurrenceRun> runs, Func<int, EmitExpr> elementAt)
    {
        var merged = new List<ComposedRun>();
        foreach (var run in runs)
        {
            var nodes = new EmitExpr[run.Period];
            var keys = new string[run.Period];
            for (int i = 0; i < nodes.Length; i++)
            {
                nodes[i] = elementAt(run.First + i);
                keys[i] = EmitTreeDump.Dump(nodes[i]);
            }
            if (merged.Count > 0 && merged[^1] is { Nodes.Count: 1 } prev && nodes.Length == 1
                && prev.Last + 1 == run.First && string.Equals(prev.Keys[0], keys[0], StringComparison.Ordinal))
            {
                merged[^1] = prev with { Last = run.Last };
                continue;
            }
            merged.Add(new ComposedRun(run.First, run.Last, nodes, keys));
        }
        return merged;
    }
}
