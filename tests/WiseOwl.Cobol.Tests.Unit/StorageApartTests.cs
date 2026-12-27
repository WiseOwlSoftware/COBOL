// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <see cref="StorageExtent.AreApart"/> answers from the data description alone, and a MOVE asks it before it measures its two operands in their record. It may leave a pair undecided; it may
/// never call two references apart that share a byte (§2023:14.6.10 GR1), and it must decide the ordinary pair, or each MOVE of a large record would walk that record.
/// </summary>
public sealed class StorageApartTests
{
    private static readonly string[] Names = ["A", "B", "B1", "B2", "C", "C1", "C2", "R1", "R2", "R2A", "D", "D-V", "O", "RN"];

    private const string Record = """
        01 G.
           05 A PIC X(4).
           05 B.
              10 B1 PIC X(2).
              10 B2 PIC X(6).
           05 C.
              10 C1 PIC X(3).
              10 C2 PIC X(3).
           05 R1 PIC X(6).
           05 R2 REDEFINES R1.
              10 R2A PIC X(2).
              10 FILLER PIC X(4).
           05 D PIC 9(4).
           05 D-V REDEFINES D PIC 9(2)V9(2).
        66 RN RENAMES B2 THRU C1.
        01 O PIC X(4).
        """;

    private static List<(Place From, Place To)> Moves()
    {
        string moves = string.Concat(from x in Names from y in Names where x != y select $"MOVE {x} TO {y}.\n");
        string path = Path.Combine(Path.GetTempPath(), "cn_apart_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, $"IDENTIFICATION DIVISION.\nPROGRAM-ID. APART.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n{Record}\nPROCEDURE DIVISION.\nP-1.\n{moves}STOP RUN.\n");
        try
        {
            var diagnostics = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = WiseOwl.Cobol.Frontend.Preprocessor.InitialReferenceFormat.Free, Edition = EditionInfo.Of(2023) }).Parse(path, diagnostics).Tree;
            Assert.False(diagnostics.HasErrors, string.Join('\n', diagnostics.Diagnostics));
            var edition = new EditionContext(EditionInfo.Of(2023));
            var bound = new CompilationGroupBinder().Bind(tree!, edition);
            var pending = new Stack<BoundStatement>(bound.Units[0].Bound!.Paragraphs.SelectMany(p => p.Statements));
            var pairs = new List<(Place, Place)>();
            while (pending.TryPop(out var statement))
            {
                if (statement is BoundMove { Source: BoundFieldOperand from } move) pairs.AddRange(move.Targets.Select(to => (from.Place, to)));
                foreach (var child in statement.StatementChildren()) pending.Push(child);
            }
            return pairs;
        }
        finally { FileHarness.TryDelete(path); }
    }

    [Fact]
    public void TwoReferencesCalledApart_ShareNoByte_AndTheOrdinaryPairIsDecided()
    {
        var pairs = Moves();
        Assert.True(pairs.Count > 100, $"{pairs.Count} moves were bound");
        var overlapping = new HashSet<string>();
        foreach (var (from, to) in pairs)
        {
            string pair = $"{from.Item.CobolName} and {to.Item.CobolName}";
            bool share = StorageExtent.Of(from) is { } a && StorageExtent.Of(to) is { } b && a.Overlaps(b);
            if (share) overlapping.Add(pair);
            Assert.False(share && StorageExtent.AreApart(from, to), $"{pair} share storage and are called apart");
            Assert.Equal(StorageExtent.AreApart(from, to), StorageExtent.AreApart(to, from));
        }
        Assert.Contains("R1 and R2A", overlapping);
        Assert.Contains("D and D-V", overlapping);
        string[] ordinary = ["A and B1", "B1 and B2", "B2 and C1", "C1 and C2", "A and O", "R1 and A"];
        var apart = pairs.Where(p => StorageExtent.AreApart(p.From, p.To)).Select(p => $"{p.From.Item.CobolName} and {p.To.Item.CobolName}").ToHashSet();
        Assert.All(ordinary, pair => Assert.Contains(pair, apart));
    }
}
