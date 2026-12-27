// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Collation.Cache;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;
using Xunit.Abstractions;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE THREAD'S ALLOCATION COUNTER IS EXACT IN THIS TEST HOST, EVEN WHILE ANOTHER THREAD'S GEN2 COLLECTIONS RUN.
/// Every zero-allocation witness of this assembly (<see cref="Store.WeightedKeyOrderLocaleTests"/>,
/// <c>NumericImageAllocationTests</c>, <c>SequentialReadAllocationDriftTests</c> and the rest) reads
/// <see cref="GC.GetAllocatedBytesForCurrentThread"/> around code that allocates nothing. Under a BACKGROUND (concurrent) GC
/// that counter is not an allocation count: a background gen2 collection that completes inside the window retires the
/// measured thread's allocation context and the counter adds its unused remainder, with no object allocated
/// (dotnet/runtime#134724), and a parallel test's collection turns a witness red with no key rebuilt. The test host
/// therefore runs blocking collections only (tests/Directory.Build.props, <c>ConcurrentGarbageCollection</c> false),
/// and this class forces the condition: each trial requests a non-blocking gen2 collection, allocates while it runs,
/// and measures the locale key order's comparisons of cached keys until the collection has completed.
/// </summary>
[Collection("process-globals")]   // resolves the cs locale, which reads WISEOWL_COBOL_CLDR_DIR / WISEOWL_COBOL_COLLATION_DIR
public sealed class AllocationCounterHostTests(ITestOutputHelper output)
{
    /// <summary>Batch is the latency mode of a GC with background collection off; Interactive is the mode with it on.</summary>
    [Fact]
    public void The_host_runs_no_background_collection() =>
        Assert.Equal(System.Runtime.GCLatencyMode.Batch, System.Runtime.GCSettings.LatencyMode);

    [Fact]
    public void Cached_key_comparisons_measure_zero_while_gen2_collections_are_requested_without_blocking()
    {
        var collation = (LocaleCollation)new LocaleCollation("cs").Snapshot();
        var order = new WeightedKeyOrder(null, collation, 6);
        byte[] left = [(byte)'a', 0xE1, (byte)'c', (byte)'h', 0x20], right = [(byte)'a', (byte)'a', (byte)'c', (byte)'h'];
        var probe = order.Prepare(right, prefix: false)!;
        var partial = order.Prepare(right.AsSpan(0, 2), prefix: true)!;
        int sum = order.Compare(left, right) + probe.Against(left) + partial.Against(left) + order.ComparePrefix(left, right.AsSpan(0, 2));
        var cache = CollationKeyCache.For(collation.Resolve());
        long missesBefore = cache.Misses;

        // A live heap a gen2 collection has to mark, so a background one is still running when the windows begin.
        object[] roots = new object[262_144];
        for (int i = 0; i < roots.Length; i++) roots[i] = new object();

        const int Trials = 24, BatchesPerTrial = 2000;
        var nonzero = new List<long>();
        int completedInside = 0;
        for (int t = 0; t < Trials; t++)
        {
            long collected = GC.GetGCMemoryInfo(GCKind.Any).Index;
            GC.Collect(2, GCCollectionMode.Forced, blocking: false, compacting: false);
            object anchor = new byte[37];   // allocated while the collection runs: the context it retires on completion
            long allocated = 0;
            for (int batch = 0; batch < BatchesPerTrial; batch++)
            {
                long before = GC.GetAllocatedBytesForCurrentThread();
                for (int i = 0; i < 100; i++)
                    sum += order.Compare(left, right) + probe.Against(left) + partial.Against(left) + order.ComparePrefix(left, right.AsSpan(0, 2));
                allocated += GC.GetAllocatedBytesForCurrentThread() - before;
                if (GC.GetGCMemoryInfo(GCKind.Any).Index != collected) { completedInside++; break; }
            }
            GC.KeepAlive(anchor);
            if (allocated != 0) nonzero.Add(allocated);
        }
        GC.KeepAlive(roots);
        output.WriteLine($"{completedInside} of {Trials} collections completed inside the measurement; {nonzero.Count} trials nonzero: {string.Join(",", nonzero)}");
        Assert.NotEqual(0, sum);
        Assert.Equal(missesBefore, cache.Misses);   // no key was rebuilt: the comparisons themselves allocate nothing
        Assert.True(completedInside > 0, "no collection completed while the comparisons were measured");
        Assert.Empty(nonzero);
    }
}
