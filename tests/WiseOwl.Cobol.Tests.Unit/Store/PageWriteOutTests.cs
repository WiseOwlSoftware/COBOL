// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The sync of a real file with pages written here and there in it (<see cref="HandlePageMedium.Sync"/>): on Windows several threads write them out through a view first.</summary>
public sealed class PageWriteOutTests
{
    /// <summary>Few pages and many, in a file held alone and in one that others may have open: the file holds what was written, while other pages are written beside the sync too; and nothing of the sync
    /// stays on the file, which is shortened right behind it.</summary>
    [Theory]
    [InlineData(10, false)]
    [InlineData(3_000, false)]
    [InlineData(3_000, true)]
    public async Task A_sync_of_scattered_pages_changes_none_and_leaves_nothing_on_the_file(int writes, bool othersToo)
    {
        const int pages = 8_000;
        string path = FileHarness.Tmp("scattered");
        try
        {
            using var stream = new FileStream(path, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.ReadWrite);
            var medium = new HandlePageMedium(stream.SafeFileHandle, othersToo);
            medium.Allocate((long)pages * PageHeader.PageSize);
            var holds = new byte[pages];
            var random = new Random(writes);
            for (int round = 1; round <= 3; round++)
            {
                for (int i = 0; i < writes; i++) Write(random.Next(pages / 2), (byte)round);
                var sync = medium.BeginSync(null);
                for (int i = 0; i < writes; i++) Write(pages / 2 + random.Next(pages / 2), (byte)(0x80 + round));
                await sync;
            }
            medium.Sync();
            var bytes = new byte[pages * PageHeader.PageSize];
            using (var other = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite)) other.ReadExactly(bytes);
            for (int page = 0; page < pages; page++)
                Assert.Equal(-1, bytes.AsSpan(page * PageHeader.PageSize, PageHeader.PageSize).IndexOfAnyExcept(holds[page]));
            medium.SetLength(PageHeader.PageSize);
            Assert.Equal(PageHeader.PageSize, medium.Length);

            void Write(int page, byte value)
            {
                var content = new byte[PageHeader.PageSize];
                Array.Fill(content, value);
                medium.Write((uint)page, content);
                holds[page] = value;
            }
        }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>The device refuses a page on one of the threads that write the pages out: the checkpoint is refused, the process goes on, and whoever opens the file next finds every record that was
    /// answered. Only Windows answers there; the sync of Linux reports such a page itself.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(9)]
    [InlineData(70)]
    public void A_page_refused_on_a_thread_of_the_write_out_refuses_the_checkpoint_and_loses_no_record(int refused)
    {
        if (!OperatingSystem.IsWindows()) return;
        const int records = 20_000, errorDiskFull = 112;
        string path = FileHarness.Tmp("refused-write-out");
        try
        {
            string expected;
            using (var handle = File.OpenHandle(path, FileMode.Create, FileAccess.ReadWrite, FileShare.ReadWrite))
            {
                var medium = new HandlePageMedium(handle);
                Assert.Equal(StoreStatus.Ok, PagedFile.Create(medium, StoreKind.Of(StoreKit.Relative), coherent: false, StoreOrders.RecordNumbers, out var store));
                string padding = new('x', 400);
                for (int i = 1; i <= records; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, i, "first " + padding));
                for (int round = 1; round <= 4; round++)
                {
                    Assert.Equal(StoreStatus.Ok, store!.MakeCheckpoint());   // the pages that the round before changed are free now, here and there
                    for (int i = round; i <= records; i += 29) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i, $"{round} {padding}"));
                }
                expected = StoreKit.Show(store!);
                int met = 0;
                medium.WriteOut!.RefusalOf = i => i == refused && Interlocked.Increment(ref met) > 0 ? errorDiskFull : 0;
                Assert.Equal(StoreStatus.PermanentError, store!.MakeCheckpoint());
                Assert.Equal(1, met);
                store.ReleaseViews();
            }
            using (var handle = File.OpenHandle(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite))
            {
                Assert.Equal(StoreStatus.Ok, PagedFile.Open(new HandlePageMedium(handle), writable: true, coherent: false, StoreOrders.RecordNumbers, out var next));
                Assert.Equal(expected, StoreKit.Show(next!));
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(next!, 1, "fourth"));
                Assert.Equal(StoreStatus.Ok, next!.Close());
            }
        }
        finally { FileHarness.TryDelete(path); }
    }
}
