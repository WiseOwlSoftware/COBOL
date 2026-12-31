// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.IO.Compression;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>Files of version 6 of the paged format, which has no log. The ones here were written by the program beside them (<c>FormatSix/fixture.cob</c>) with the engine that wrote that version:
/// closed in order, by a program that was killed before its CLOSE, and by one that was killed inside a transaction. Each has the records 1 to 400 less every third one; the
/// indexed ones have an alternate key with seven values, and records of 6 000 bytes that go on in pages of their own.</summary>
public class FormatSixTests
{
    private const int Records = 400;

    private static MemoryPageMedium File(string name)
    {
        using var packed = typeof(FormatSixTests).Assembly.GetManifestResourceStream($"FormatSix.{name}.gz")!;
        using var plain = new GZipStream(packed, CompressionMode.Decompress);
        var bytes = new MemoryStream();
        plain.CopyTo(bytes);
        return MemoryPageMedium.Holding(bytes.ToArray());
    }

    private static StoreOrders Orders(string name) => name.StartsWith("indexed", StringComparison.Ordinal)
        ? new StoreOrders(KeyOrders.Ordinal, [KeyOrders.Ordinal], HoldingsKeyOrder.RecordNumbers)
        : StoreKit.Orders;

    private static StoreStatus Open(MemoryPageMedium.Handle handle, string name, bool writable, out PagedFile? store) =>
        PagedFile.Open(handle, writable, coherent: false, Orders(name), out store);

    /// <summary>What the file has, record by record in the order of each key.</summary>
    private static string Show(PagedFile store, string name)
    {
        var text = new StringBuilder();
        if (RelativeStore.SlotsIn(store) is { } slots)
        {
            for (long at = 0; ;)
            {
                Assert.Equal(StoreStatus.Ok, slots.Seek(at, SeekRelation.GreaterThan, out var found));
                if (found is not { } number) return text.Append("--\n").ToString();
                Assert.Equal(StoreStatus.Ok, slots.Get(at = number, inOrder: true, out var frame));
                text.Append(Convert.ToHexString(KeyOrders.RecordNumberKey((ulong)number))).Append('=').Append(Convert.ToHexString(SHA256.HashData(frame!))).Append('\n');
            }
        }
        foreach (var id in name.StartsWith("indexed", StringComparison.Ordinal) ? new[] { TreeId.Prime, TreeId.Alternate(0) } : [TreeId.Prime])
        {
            Assert.Equal(StoreStatus.Ok, store.Tree(id).First(out var cursor));
            while (cursor.HasCurrent)
            {
                Assert.Equal(StoreStatus.Ok, cursor.ReadValue(out var value));
                text.Append(Convert.ToHexString(cursor.Key)).Append('=').Append(Convert.ToHexString(SHA256.HashData(value))).Append('\n');
                Assert.Equal(StoreStatus.Ok, cursor.Next());
            }
            text.Append("--\n");
        }
        return text.ToString();
    }

    private static int[] Expected() => [.. Enumerable.Range(1, Records).Where(static n => n % 3 != 0)];

    /// <summary>An OPEN INPUT reads the file as it is, and writes nothing.</summary>
    [Theory]
    [InlineData("indexed")]
    [InlineData("indexed-killed")]
    [InlineData("relative")]
    [InlineData("relative-killed")]
    public void An_open_that_only_reads_leaves_the_file_as_it_is(string name)
    {
        var medium = File(name);
        var before = medium.Contents();
        var handle = medium.Open("A");
        Assert.Equal(StoreStatus.Ok, Open(handle, name, writable: false, out var store));
        AssertRecords(store!, name);
        Assert.Equal(StoreStatus.Ok, store!.Close());
        Assert.Equal((0, 0), (handle.WritesPerformed, handle.SyncsPerformed));
        Assert.True(before.AsSpan().SequenceEqual(medium.Contents()));
    }

    /// <summary>The first OPEN that may write makes it a file of today: the same records, every page of it with one owner, and a statement and a CLOSE as in any other.</summary>
    [Theory]
    [InlineData("indexed")]
    [InlineData("indexed-killed")]
    [InlineData("relative")]
    [InlineData("relative-killed")]
    public void An_open_that_may_write_gives_it_the_form_of_today(string name)
    {
        var medium = File(name);
        Assert.Equal(StoreStatus.Ok, Open(medium.Open("A"), name, writable: true, out var store));
        AssertRecords(store!, name);
        Assert.Equal(medium.Length / PageHeader.PageSize, store!.Account().Count);
        string before = Show(store, name);
        Assert.Equal(StoreStatus.Ok, Change(store, new byte[90]));
        Assert.Equal(StoreStatus.Ok, Change(store, null));
        Assert.Equal(StoreStatus.Ok, store.Close());
        medium.PowerLoss();
        Assert.Contains(MetaPage.FormatVersion, Versions(medium));
        Assert.Equal(StoreStatus.Ok, Open(medium.Open("B"), name, writable: true, out var again));
        Assert.Equal(before, Show(again!, name));
        Assert.Equal(medium.Length / PageHeader.PageSize, again!.Account().Count);
        Assert.Equal(StoreStatus.Ok, Change(again, new byte[90]));
        Assert.Equal(StoreStatus.Ok, again.Close());
        Assert.Equal([MetaPage.FormatVersion, MetaPage.FormatVersion], Versions(medium));   // nothing of version 6 is left to be taken for the file
    }

    /// <summary>One statement: a record that none of the files has, put or taken out.</summary>
    private static StoreStatus Change(PagedFile store, byte[]? frame)
    {
        const int Number = 9_999;
        if (RelativeStore.SlotsIn(store) is null)
            return frame is null ? StoreKit.Delete(store, Number) : StoreKit.PutOne(store, StoreKit.Key(Number), frame);
        if (store.Enter() is var entered and not StoreStatus.Ok) return entered;
        var (slots, edits) = (RelativeStore.SlotsIn(store)!, new StatementEdits().Clear());
        var built = frame is null ? slots.Delete(edits, Number) : slots.Put(edits, Number, frame);
        return built != StoreStatus.Ok ? built : slots.Finish(edits) ? store.Execute(edits, out _) : store.Pages.LastRefusal;
    }

    private static byte[] Versions(MemoryPageMedium medium) => [MetaPage.VersionOf(medium.Snapshot(MetaPage.SlotA)), MetaPage.VersionOf(medium.Snapshot(MetaPage.SlotB))];

    /// <summary>A transaction that was open when the program was killed: its before-images are in a form nothing of today reads, so no OPEN takes the file, and none changes it.</summary>
    [Theory]
    [InlineData("indexed-open", false)]
    [InlineData("indexed-open", true)]
    [InlineData("relative-open", false)]
    [InlineData("relative-open", true)]
    public void A_transaction_that_is_open_in_it_is_told_and_the_file_stays(string name, bool writable)
    {
        var medium = File(name);
        var before = medium.Contents();
        Assert.Equal(StoreStatus.UnfinishedTransaction, Open(medium.Open("A"), name, writable, out _));
        Assert.True(before.AsSpan().SequenceEqual(medium.Contents()));
    }

    /// <summary>The conversion interrupted at every operation it makes, by the death of the process, by a refusal and by a power failure of which any part of what was not synced arrives: the
    /// next OPEN has every record, whichever version it finds.</summary>
    [Theory]
    [InlineData("indexed")]
    [InlineData("indexed-killed")]
    [InlineData("relative")]
    [InlineData("relative-killed")]
    public void Interrupted_anywhere_it_is_a_file_of_one_version_or_the_other(string name)
    {
        var whole = File(name).Open("A");
        Assert.Equal(StoreStatus.Ok, Open(whole, name, writable: true, out var store));
        string expected = Show(store!, name);
        int operations = File(name).Open("A") is var counted && Open(counted, name, writable: true, out _) == StoreStatus.Ok ? counted.Operations.Count : 0;
        Assert.True(operations > 3);
        foreach (var fault in new[] { MemoryPageMedium.Fault.Death, MemoryPageMedium.Fault.Refuse })
            for (int k = 1; k <= operations; k++)
                for (int arrives = 0; arrives < 6; arrives++)
                {
                    var medium = File(name);
                    var handle = medium.Open("A");
                    handle.FaultAtOperation(k, fault);
                    try { _ = Open(handle, name, writable: true, out _); }
                    catch (SimulatedDeath) { }
                    // 0: the process alone is gone. 1: nothing that was not synced arrives. The others: some of it.
                    var chance = new Random(1000 * k + arrives);
                    if (arrives == 1) medium.PowerLoss();
                    else if (arrives > 1) medium.PowerLoss(_ => chance.Next(2) == 0);
                    string at = $"{fault} at operation {k}, {arrives}";
                    Assert.True(Open(medium.Open("R"), name, writable: false, out var read) == StoreStatus.Ok, at);
                    Assert.True(expected == Show(read!, name), at);
                    Assert.True(Open(medium.Open("W"), name, writable: true, out var written) == StoreStatus.Ok, at);
                    Assert.True(expected == Show(written!, name), at);
                }
    }

    /// <summary>The same with a work slot that cannot be read, which a power failure left: whether records are lost is asked of every page of the file, and the pages of a conversion that was
    /// interrupted are no answer to that.</summary>
    [Theory]
    [InlineData("indexed")]
    [InlineData("relative")]
    public void Interrupted_with_a_damaged_work_slot_it_is_still_taken(string name)
    {
        MemoryPageMedium Damaged()
        {
            var bytes = File(name).Contents();
            bytes[2 * PageHeader.PageSize + 60] ^= 0xFF;
            return MemoryPageMedium.Holding(bytes);
        }
        Assert.Equal(StoreStatus.Ok, Open(Damaged().Open("A"), name, writable: false, out var store));
        string expected = Show(store!, name);
        for (int k = 1; ; k++)
            for (int arrives = 0; arrives < 4; arrives++)
            {
                var medium = Damaged();
                var handle = medium.Open("A");
                handle.FaultAtOperation(k, MemoryPageMedium.Fault.Death);
                bool died = false;
                try { Assert.Equal(StoreStatus.Ok, Open(handle, name, writable: true, out _)); }
                catch (SimulatedDeath) { died = true; }
                if (!died) return;
                var chance = new Random(1000 * k + arrives);
                if (arrives > 0) medium.PowerLoss(_ => chance.Next(3) < arrives - 1);
                Assert.True(Open(medium.Open("W"), name, writable: true, out var written) == StoreStatus.Ok, $"operation {k}, {arrives}");
                Assert.Equal(expected, Show(written!, name));
            }
    }

    private static void AssertRecords(PagedFile store, string name)
    {
        var shown = Show(store, name).Split("--\n");
        Assert.Equal(Expected().Length, shown[0].Count(static c => c == '\n'));
        if (name.StartsWith("indexed", StringComparison.Ordinal))
        {
            var keys = shown[0].Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(static line => Encoding.ASCII.GetString(Convert.FromHexString(line.Split('=')[0])));
            Assert.Equal(Expected().Select(static n => n.ToString("D6")), keys);
            Assert.Equal(Expected().Length, shown[1].Count(static c => c == '\n'));
        }
    }
}
