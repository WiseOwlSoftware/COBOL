// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;
using Xunit.Abstractions;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ A STATEMENT COSTS WHAT IT CHANGES, NOT WHAT THE STORE'S LEDGER LISTS (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.11). The page counts of
/// <see cref="KeyedStorePerformanceWitnessTests"/> do not see work that touches no page. Copying the ledger, which lists up to <see cref="PagedFile.LedgerCheckpoint"/> pages, and
/// taking nodes apart into an object for each entry both show as allocated bytes, which are the same in every run, where a time is not.
/// </summary>
public sealed class KeyedStoreStatementCostTests(ITestOutputHelper output)
{
    /// <summary>What a statement may allocate for each page it reads or writes: the page, what finds the entries of its node, and the test medium's own copies.</summary>
    private const int BytesPerPage = 4 * PageHeader.PageSize;

    /// <summary>What five hundred more pages in the ledger may add to a statement: their numbers in the list of released pages, and some of the ledger's own leaves. A copy of the
    /// ledger's entries would be several times as much.</summary>
    private const int BytesForALongerLedger = 2 * PageHeader.PageSize;

    [Fact]
    public void A_statement_allocates_by_the_pages_it_moves_however_long_the_ledger_is()
    {
        var (_, _, store) = StoreKit.NewStore();
        List<long> bytesOfShort = [], pagesOfShort = [], bytesOfLong = [], pagesOfLong = [];
        for (int i = 1; i <= 900; i++)
        {
            var before = store.Counters;
            long bytes = -GC.GetAllocatedBytesForCurrentThread();
            var status = StoreKit.Put(store, i, "x", blobPages: 1);   // the overflow page is a new one each time, so the ledger grows with every statement
            bytes += GC.GetAllocatedBytesForCurrentThread();
            Assert.Equal(StoreStatus.Ok, status);
            var now = store.Counters;
            if (now.Syncs > before.Syncs) continue;   // a promotion walks the ledger
            long pages = now.PagesRead - before.PagesRead + now.PagesWritten - before.PagesWritten;
            switch (store.LedgerEntries.Count)
            {
                case >= 250 and < 500: bytesOfShort.Add(bytes); pagesOfShort.Add(pages); break;
                case >= 750: bytesOfLong.Add(bytes); pagesOfLong.Add(pages); break;
            }
        }
        Assert.True(bytesOfShort.Count > 100 && bytesOfLong.Count > 100);
        output.WriteLine($"a statement's bytes and pages: {bytesOfShort.Average():F0}, {pagesOfShort.Average():F1}; with the longer ledger {bytesOfLong.Average():F0}, {pagesOfLong.Average():F1}");
        Assert.InRange(bytesOfLong.Average() - bytesOfShort.Average(), -BytesForALongerLedger, BytesForALongerLedger);
        Assert.InRange(bytesOfLong.Average(), 0, BytesPerPage * pagesOfLong.Average());
    }

    /// <summary>Page 2 is read at every statement's entry (2.2.1.7). The bytes that this store wrote there last are not decoded again, and others are.</summary>
    [Fact]
    public void Page_two_is_decoded_again_only_when_its_bytes_have_changed()
    {
        var (medium, _, store) = StoreKit.NewStore();
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 1, "one"));
        Assert.True(store.Pages.TryReadWork(out var first));
        Assert.True(store.Pages.TryReadWork(out var again));
        Assert.NotNull(first);
        Assert.Same(first, again);

        var (_, status, other) = StoreKit.OpenAs(medium, "B");
        Assert.Equal(StoreStatus.Ok, status);
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(other!, 2, "two"));
        Assert.True(store.Pages.TryReadWork(out var now));
        Assert.NotEqual(first, now);
        Assert.Equal(other!.Meta.PrimeRoot, now!.PrimeRoot);
    }
}
