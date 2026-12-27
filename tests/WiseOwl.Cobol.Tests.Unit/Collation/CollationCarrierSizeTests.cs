// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Tests.Unit.Collation;

/// <summary>What a compiled program states of its collating sequence: the runs of the ALPHABET clause (§2023:12.3.7.4 GR7 k), and not one number for each character they cover.</summary>
public sealed class CollationCarrierSizeTests
{
    /// <summary>Each case is an ALPHABET clause's phrases in order, a phrase from its first character through its last: HIGH-VALUE THRU LOW-VALUE;
    /// "Z" THRU "A" "z" THRU "a"; single characters; one that starts at the second character of the native set and ends at its last.</summary>
    [Theory]
    [InlineData(new[] { 0xFFFF, 0 }, 1)]
    [InlineData(new int[] { 'Z', 'A', 'z', 'a' }, 2)]
    [InlineData(new int[] { 'q', 'q', 'a', 'a', 'z', 'z', 'c', 'c' }, 4)]
    [InlineData(new[] { 1, 0xFFFF, 0, 0 }, 2)]
    public void TheTablesOfACarrier_AreStatedAsRuns_AndReadBackWhole(int[] phrases, int count)
    {
        var positions = new Dictionary<char, int>();
        var order = new List<char>();
        for (int p = 0; p < phrases.Length; p += 2)
            for (int c = phrases[p], step = Math.Sign(phrases[p + 1] - c); ; c += step)
            {
                positions.Add((char)c, order.Count);
                order.Add((char)c);
                if (c == phrases[p + 1]) break;
            }
        CollatingTable table = CollatingTable.Build(positions, order, [.. order], order.Count);

        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.ProgramShell);
        var carrier = Assert.IsType<New>(CollationEmit.Node(b, table, null, national: false));

        int[][] stated = [.. carrier.Args.Take(3).Select(a => ((ArrayInit)((Call)a).Args[0]).Elements.Select(e => (int)((Constant)e).Value!).ToArray())];
        Assert.Equal([table.Codes, table.Positions, table.RepByPos], stated.Select(runs => LiteralPhraseCollation.Values(runs)));
        Assert.All(stated, runs => Assert.InRange(runs.Length, 3, 3 * count));
    }
}
