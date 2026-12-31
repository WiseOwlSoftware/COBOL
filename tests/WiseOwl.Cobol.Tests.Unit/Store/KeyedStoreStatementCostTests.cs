// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;
using Xunit.Abstractions;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ A STATEMENT COSTS WHAT IT CHANGES, NOT WHAT WAITS FOR THE NEXT CHECKPOINT (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.11). The page counts of
/// <see cref="KeyedStorePerformanceWitnessTests"/> do not see work that touches no page: a copy of a changed node, or of a list of pages, shows as allocated
/// bytes, which are the same in every run, where a time is not.
/// </summary>
public sealed class KeyedStoreStatementCostTests(ITestOutputHelper output)
{
    /// <summary>What a statement on a leaf that is in memory may allocate beside the bytes of its record: its key, its value, a cursor.</summary>
    private const int BytesPerStatement = 1024;

    /// <summary>REWRITEs of records in leaves that changed already, with few and with many changed leaves: no page is copied, whatever waits.</summary>
    [Fact]
    public void A_rewrite_in_a_changed_leaf_allocates_no_page_however_many_leaves_have_changed()
    {
        var (_, handle, store) = StoreKit.NewStore();
        const int records = 20_000;
        for (int i = 1; i <= records; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i, "x"));
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        double Mean(int count)
        {
            for (int i = 1; i <= count; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i, "y"));   // the leaves are changed ones now
            int operations = handle.Operations.Count;
            long bytes = -GC.GetAllocatedBytesForCurrentThread();
            for (int i = 1; i <= count; i++) _ = StoreKit.Put(store, i, "z");
            bytes += GC.GetAllocatedBytesForCurrentThread();
            output.WriteLine($"{store.Dirty} changed pages: {(double)bytes / count:F0} bytes a statement, {handle.Operations.Count - operations} operations for {count}");
            return (double)bytes / count;
        }
        double few = Mean(200), many = Mean(10_000);
        Assert.InRange(few, 0, BytesPerStatement);
        Assert.InRange(many, 0, BytesPerStatement);
    }
}
