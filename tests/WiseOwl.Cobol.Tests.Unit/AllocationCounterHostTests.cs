// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Collation.Cache;
using WiseOwl.Cobol.Runtime.IO;
using Xunit;
using Xunit.Abstractions;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE THREAD'S ALLOCATION COUNTER IS EXACT IN THIS TEST HOST, EVEN WHILE ANOTHER THREAD'S GEN2 COLLECTIONS RUN (kb/Work
/// PB7172). Every zero-allocation witness of this assembly (<see cref="Store.WeightedKeyOrderLocaleTests"/>,
/// <c>NumericImageAllocationTests</c>, <c>SequentialReadAllocationDriftTests</c> and the rest) reads
/// <see cref="GC.GetAllocatedBytesForCurrentThread"/> around code that allocates nothing. Under a BACKGROUND (concurrent) GC
/// that counter is not an allocation count: a background gen2 collection that completes inside the window retires the
/// measured thread's allocation context and the counter adds its unused remainder, with no object allocated
/// (dotnet/runtime#134724). That is the merge-group red of run 49352810591: 1,832 bytes over 1,000 comparisons of
/// cached keys, with no key rebuilt. The test host therefore runs blocking collections only (tests/Directory.Build.props,
/// <c>ConcurrentGarbageCollection</c> false), and this class forces the condition: a worker requests non-blocking gen2
/// collections while the measured thread, its allocation context fresh before each window, runs the locale key order's
/// comparisons of cached keys.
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

        using var stop = new CancellationTokenSource();
        using var ready = new ManualResetEventSlim();
        int requests = 0;
        var worker = new Thread(() =>
        {
            // A live heap a gen2 collection has to mark (27 MB at most), then a large allocation and a non-blocking gen2
            // request every few milliseconds: dotnet/runtime#134724's reproduction.
            byte[][] ring = new byte[16][];
            for (int i = 0; i < ring.Length; i++) ring[i] = new byte[1024 * 1024];
            object[] roots = new object[262_144];
            for (int i = 0; i < roots.Length; i++) roots[i] = new object();
            ready.Set();
            for (int i = 0; !stop.IsCancellationRequested; i++)
            {
                ring[i % ring.Length] = new byte[1024 * 1024];
                Interlocked.Increment(ref requests);
                GC.Collect(2, GCCollectionMode.Forced, blocking: false, compacting: false);
                Thread.Sleep(4);
            }
            GC.KeepAlive(roots);
            GC.KeepAlive(ring);
        }) { IsBackground = true };
        worker.Start();
        Assert.True(ready.Wait(TimeSpan.FromSeconds(30)), "the collecting worker did not start");

        const int Windows = 600;
        var nonzero = new List<long>();
        object? anchor = null;
        try
        {
            for (int w = 0; w < Windows; w++)
            {
                anchor = new byte[37];   // the measured thread holds a fresh allocation context, as after a warm-up
                long before = GC.GetAllocatedBytesForCurrentThread();
                for (int i = 0; i < 1000; i++)
                    sum += order.Compare(left, right) + probe.Against(left) + partial.Against(left) + order.ComparePrefix(left, right.AsSpan(0, 2));
                long allocated = GC.GetAllocatedBytesForCurrentThread() - before;
                if (allocated != 0) nonzero.Add(allocated);
                Thread.Sleep(2);
            }
        }
        finally
        {
            stop.Cancel();
            worker.Join();
        }
        GC.KeepAlive(anchor);
        output.WriteLine($"{requests} gen2 requests; {nonzero.Count} of {Windows} windows nonzero: {string.Join(",", nonzero)}");
        Assert.NotEqual(0, sum);
        Assert.Equal(missesBefore, cache.Misses);   // no key was rebuilt: the comparisons themselves allocate nothing
        Assert.True(requests > 0, "the worker requested no collection");
        Assert.Empty(nonzero);
    }
}
