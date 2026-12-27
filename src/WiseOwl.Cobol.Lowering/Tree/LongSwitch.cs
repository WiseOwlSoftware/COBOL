// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// How a switch of many cases is stated. The procedure-names after GO TO, the paragraphs of a program and the literals of a table's VALUE clause have no limit of number, and each is a switch of one
/// case an element. The C# compiler builds the decision graph of a switch in time and memory that grow with the square of its cases, and an IL emitter tests the arms of a switch expression one after
/// another at run time. This pass over the finished module therefore divides a switch past its bound: a binary search over the case values (<c>value &lt;= 511 ? … : …</c>) ends at a switch within it.
/// <list type="bullet">
/// <item>A <see cref="Switch"/> of more than <see cref="Labels"/> cases becomes a tree of IF statements over switches. A section keeps all its values and its body stands once, so the labels and the
/// locals it declares stay unique. Consecutive values of one section are one case, the range the C# printer states them as.</item>
/// <item>A <see cref="SwitchExpr"/> of more than <see cref="Arms"/> arms, ascending constants or ranges, becomes a tree of conditional expressions over switch expressions.</item>
/// </list>
/// <para>The value is read once per level, so only a value that is a variable (for an expression also an arithmetic of variables and constants) is divided; every switch whose cases a source can
/// make many is on one.</para>
/// </summary>
internal static class LongSwitch
{
    /// <summary>The most cases of a switch statement. The C# compiler takes about 5 ms for the decision graph of this many.</summary>
    public const int Labels = 512;

    /// <summary>The most arms of a switch expression, whose decision graph costs about ten times as much an arm.</summary>
    public const int Arms = 64;

    private static readonly PrimitiveType Int = new(Primitive.Int32);

    /// <summary><paramref name="module"/> with every switch past its bound divided; the module itself when none is.</summary>
    public static EmitModule Divide(EmitModule module)
    {
        bool any = false;
        bool Enter(EmitNode node) => !(any |= (node is Switch s && Cases(s) > Labels) || (node is SwitchExpr e && e.Arms.Length > Arms));
        foreach (var unit in module.Units) EmitWalk.Walk(unit.Body, Enter);
        EmitWalk.Walk(module.Declaration, Enter);
        if (!any) return module;
        return DeepStack.Run(() => module with
        {
            Units = [.. module.Units.Select(unit => unit with { Body = EmitRewrite.Rewrite(unit.Body, Divided) })],
            Declaration = EmitRewrite.Rewrite(module.Declaration, Divided),
        });
    }

    /// <summary>The cases of a switch: a section has one for each range of consecutive values.</summary>
    internal static int Cases(Switch s) => s.Sections.Sum(Cases);

    private static int Cases(SwitchSection section)
    {
        if (section.Values.Length < 2) return section.Values.Length;
        int cases = 1;
        int[] values = [.. section.Values.Order()];
        for (int i = 1; i < values.Length; i++)
            if (values[i] != values[i - 1] + 1) cases++;
        return cases;
    }

    private static object? Divided(object node) => node switch
    {
        Switch s when Cases(s) > Labels => Divided(s),
        SwitchExpr e when e.Arms.Length > Arms => Divided(e),
        _ => null,
    };

    // ── the statement ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Consecutive sections by their case values: no value of another section lies between <paramref name="Least"/> and <paramref name="Most"/>.</summary>
    private readonly record struct Run(int Least, int Most, int Count, List<SwitchSection> Sections);

    private static EmitStmt Divided(Switch s)
    {
        ImmutableArray<SwitchSection> sections = [.. s.Sections.Select(section => section with { Body = EmitRewrite.Rewrite(section.Body, Divided) })];
        var whole = s with { Sections = sections, Default = s.Default is { } d ? EmitRewrite.Rewrite(d, Divided) : null };
        // the default stands beside each switch the search can end at, so a switch is divided only when its default can be written several times: it declares nothing
        if (s.Value is not Load { Place: LocalPlace or ParamPlace } || !(s.Default is null or { Statements: [ExprStmt] })) return whole;
        var runs = Runs(sections);
        if (runs.Count == 1) return whole;
        var b = new EmitBuilder();
        using var family = b.Family(s.Origin);
        return Search(b, whole with { Comments = [] }, runs, 0, runs.Count) with { Comments = s.Comments };
    }

    /// <summary>The sections in the order of their values, joined while a run is within the bound; sections whose values interleave are in one run whatever its length.</summary>
    private static List<Run> Runs(ImmutableArray<SwitchSection> sections)
    {
        var runs = new List<Run>();
        foreach (var run in sections.Where(section => section.Values.Length > 0)
                     .Select(section => new Run(section.Values.Min(), section.Values.Max(), Cases(section), [section])).OrderBy(run => run.Least))
        {
            if (runs.Count > 0 && runs[^1] is var last && (run.Least <= last.Most || last.Count + run.Count <= Labels))
            {
                last.Sections.AddRange(run.Sections);
                runs[^1] = last with { Most = Math.Max(last.Most, run.Most), Count = last.Count + run.Count };
            }
            else runs.Add(run);
        }
        return runs;
    }

    private static EmitStmt Search(EmitBuilder b, Switch whole, List<Run> runs, int first, int end)
    {
        if (end - first > 1)
        {
            int middle = (first + end) / 2;
            return b.If(b.Binary(BinaryOp.LessOrEqual, whole.Value, b.Constant(Int, runs[middle - 1].Most)),
                b.Block(Search(b, whole, runs, first, middle)), b.Block(Search(b, whole, runs, middle, end)));
        }
        return whole with { Sections = [.. runs[first].Sections] };
    }

    // ── the expression ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private static EmitExpr Divided(SwitchExpr e)
    {
        ImmutableArray<SwitchArm> arms = [.. e.Arms.Select(arm => arm with { Value = EmitRewrite.Rewrite(arm.Value, Divided) })];
        var whole = e with { Arms = arms, Default = EmitRewrite.Rewrite(e.Default, Divided) };
        if (!ReadsTheSame(e.Subject) || !Ascending(arms)) return whole;
        var b = new EmitBuilder();
        using var family = b.Family(e.Origin);
        return Search(b, whole, 0, arms.Length);
    }

    /// <summary>Whether every arm matches values greater than those of the arms before it, so a comparison with the greatest value of one arm parts the arms.</summary>
    private static bool Ascending(ImmutableArray<SwitchArm> arms)
    {
        long before = long.MinValue;
        foreach (var arm in arms)
        {
            if (Greatest(arm.Pattern) is not { } greatest || greatest <= before || Least(arm.Pattern) <= before) return false;
            before = greatest;
        }
        return true;
    }

    private static int? Greatest(EmitPattern pattern) => pattern switch
    {
        ConstantPattern { Value.Value: int value } => value,
        RelationalPattern { Op: BinaryOp.LessOrEqual, Bound.Value: int bound } => bound,
        AndPattern { Left: RelationalPattern { Op: BinaryOp.GreaterOrEqual }, Right: RelationalPattern { Op: BinaryOp.LessOrEqual, Bound.Value: int bound } } => bound,
        _ => null,
    };

    /// <summary>The least value the arm states. An upper bound alone states none: the arm is there for the values past the arms before it.</summary>
    private static long Least(EmitPattern pattern) => pattern switch
    {
        ConstantPattern { Value.Value: int value } => value,
        AndPattern { Left: RelationalPattern { Bound.Value: int bound } } => bound,
        _ => long.MaxValue,
    };

    private static bool ReadsTheSame(EmitExpr subject) => subject switch
    {
        Constant or Load { Place: LocalPlace or ParamPlace } => true,
        Binary binary => ReadsTheSame(binary.Left) && ReadsTheSame(binary.Right),
        _ => false,
    };

    private static EmitExpr Search(EmitBuilder b, SwitchExpr whole, int first, int end)
    {
        if (end - first <= Arms) return whole with { Arms = whole.Arms[first..end] };
        int middle = (first + end) / 2;
        return b.Conditional(b.Binary(BinaryOp.LessOrEqual, whole.Subject, b.Constant(Int, Greatest(whole.Arms[middle - 1].Pattern)!.Value)),
            Search(b, whole, first, middle), Search(b, whole, middle, end));
    }
}
