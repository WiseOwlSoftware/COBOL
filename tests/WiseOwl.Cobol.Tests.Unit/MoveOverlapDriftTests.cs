// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE OVERLAPPING-MOVE RULE IS DECIDED ONCE, AT BIND TIME, AND RENDERED BY ONE SWITCH (kb/Work PB1907;
/// docs/CONFORMANCE.md §3 D-OVL1/D-OVL2).
/// <para>ISO §2023:14.6.10 GR1 leaves the result of an overlapping MOVE undefined (Annex A.2 item 36), so WiseOwl COBOL
/// documents what it does and the corpus golden <c>85/pb1907_overlap_move</c> pins it. This class pins the SHAPE
/// that keeps the rule from spreading: <c>MoveOverlap.Classify</c> is the only place an
/// <see cref="OverlapStore"/> is built, <c>StorageExtent</c> is the only static-overlap predicate, and
/// <c>MoveEmitter.EmitOverlapStore</c> renders every <see cref="OverlapStoreKind"/> — so a new corner is one
/// enum member, one classifier arm and one emitter arm, and cannot be classified without being rendered.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class MoveOverlapDriftTests
{
    private static string Src(params string[] parts) =>
        File.ReadAllText(TestRepo.Src(["WiseOwl.Cobol.Compiler", .. parts]));

    [Fact]
    public void OnlyTheClassifier_BuildsAnOverlapStore()
    {
        foreach (string file in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories)))
        {
            string name = Path.GetFileName(file);
            if (name is "MoveOverlap.cs") continue;
            Assert.False(Regex.IsMatch(File.ReadAllText(file), @"new\s+OverlapStore\s*\("),
                $"{name} builds an OverlapStore. The overlapping-MOVE decision is MoveOverlap.Classify's alone, "
                + "carried on MoveStore.Overlap, so the emitter renders it and re-derives nothing (kb/Work PB1907).");
        }
    }

    [Fact]
    public void OnlyTheClassifier_AsksWhetherTwoOperandsStaticallyOverlap()
    {
        foreach (string file in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories)))
        {
            string name = Path.GetFileName(file);
            if (name is "MoveOverlap.cs" or "StorageExtent.cs") continue;
            Assert.False(Regex.IsMatch(File.ReadAllText(file), @"StorageExtent\s*\.\s*Of\s*\("),
                $"{name} asks StorageExtent.Of. Static overlap is a bind-time fact read through MoveOverlap "
                + "(kb/Work PB1907); a second asker is a second rule.");
        }
    }

    [Fact]
    public void TheEmitterRendersEveryStoreKind_AndPassesTheStoresOverlap()
    {
        string emitter = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Lowering", "Verbs", "MoveEmitter.cs"));
        foreach (var kind in Enum.GetValues<OverlapStoreKind>().Where(k => k is not OverlapStoreKind.None))
            Assert.Contains($"case OverlapStoreKind.{kind}:", emitter);
        // The two stores of a receiver (the elementary arm and the zero-length-item arm's non-zero branch) PASS the store's overlap to EmitStore; a read of it that
        // is not that call (a pattern match, a local) is not what the rule is about.
        Assert.Equal(2, StoreCallsPassingTheOverlap(emitter));
        // A planted regression: a store call that drops its overlap is not counted, so the rule goes red.
        string dropped = emitter.Replace("EmitStore(identified, source, kind, origin, senderFirst, m.Stores[i].Overlap);", "EmitStore(identified, source, kind, origin, senderFirst);");
        Assert.NotEqual(emitter, dropped);
        Assert.Equal(0, StoreCallsPassingTheOverlap(dropped));
    }

    private static int StoreCallsPassingTheOverlap(string emitter) =>
        Regex.Matches(emitter, @"EmitStore\([^;]*\bm\.Stores\[i\]\.Overlap\);").Count;

    /// <summary>Every in-place kind IS a runtime algorithm of the same name (<c>OverlappingMove.&lt;Kind&gt;</c>) with its
    /// emitted spelling in <c>RuntimeApi</c>, so a kind cannot be classified without an algorithm to call.</summary>
    [Fact]
    public void EveryInPlaceKind_IsARuntimeAlgorithm_AndHasItsRuntimeApiSpelling()
    {
        string api = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Lowering", "Roslyn", "RuntimeApi.cs"));
        foreach (var kind in Enum.GetValues<OverlapStoreKind>().Where(k => new OverlapStore(k).IsInPlace))
        {
            Assert.NotNull(typeof(WiseOwl.Cobol.Runtime.OverlappingMove).GetMethod(kind.ToString()));
            Assert.Contains($"nameof(OverlappingMove.{kind})", api);
        }
    }
}
