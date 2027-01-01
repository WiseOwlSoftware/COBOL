// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>A log that has all the segments there can be, each of one page because the medium is full, and hardly a byte left in the last one. Only a checkpoint gives segments back, so one can always be made:
/// it needs no room of the log (<see cref="StatementLog"/>). Whoever opens the file finds its records, and goes on as soon as there is room for the pages of a checkpoint.</summary>
public sealed class FullLogTests
{
    public enum Form { Slots, Tree }

    /// <summary>A record in the last segment moves those behind it by 8 bytes from one run to the next, over more than the room that the log keeps at the end of a segment.</summary>
    private const int Shifts = 24;

    private static StoreKind Kind(Form form) => form == Form.Tree
        ? StoreKind.Of(StoreKit.Relative)
        : StoreKind.ToCreate(new FixedFileAttributes(FixedFileAttributes.Relative, true, 1, 100, []));

    private sealed class Disk
    {
        public MemoryPageMedium Medium { get; private init; } = new();
        public bool IsFull { get; set; }

        /// <summary>A run unit's handle; the medium under it can be full.</summary>
        public (MemoryPageMedium.Handle Handle, IPageMedium Pages) Handle()
        {
            var handle = Medium.Open("A");
            return (handle, new RefusingPageMedium(handle, grow: () => IsFull ? new IOException("simulated full medium") : null));
        }

        public Disk Copy() => new() { Medium = MemoryPageMedium.Holding(Medium.Contents()), IsFull = IsFull };
    }

    private static PagedFile Opened(Disk disk, StoreOrders? orders = null, bool writable = true, bool coherent = false) => Opened(disk.Handle().Pages, orders, writable, coherent);

    private static PagedFile Opened(IPageMedium pages, StoreOrders? orders = null, bool writable = true, bool coherent = false)
    {
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(pages, writable, coherent, orders ?? StoreKit.Orders, out var store));
        return store!;
    }

    private static StoreStatus Put(PagedFile store, int n, byte value)
    {
        if (store.Enter() is var entered and not StoreStatus.Ok) return entered;
        var edits = new StatementEdits().Clear();
        byte[] record = [.. Enumerable.Repeat(value, 90)];
        if (store.Current.Slots is not { } slots) edits.Put(TreeId.Prime, StoreKit.Key(n), record);
        else
        {
            slots.Forget();
            if (slots.Put(edits, n, record) is var status and not StoreStatus.Ok) return status;
        }
        return store.Execute(edits, out _);
    }

    private static string Show(PagedFile store)
    {
        Assert.Equal(StoreStatus.Ok, store.Enter());
        var records = new List<string>();
        for (int n = 1; n <= 80; n++)
        {
            byte[]? value;
            if (store.Current.Slots is { } slots) Assert.Equal(StoreStatus.Ok, slots.Get(n, inOrder: false, out value));
            else Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).TryGet(StoreKit.Key(n), out value));
            if (value is not null) records.Add($"{n}={value[0]}x{value.Length}");
        }
        return string.Join(' ', records);
    }

    /// <summary>A file with free pages on a medium that is full then, and a run unit that knows only the transactions in it, which cannot make a checkpoint: its syncs fill the log.</summary>
    private static Disk WithFullLog(Form form, int shift)
    {
        _ = WithFullLog(form, 0, before: 0, out int syncs);
        return WithFullLog(form, shift, before: syncs - 10, out _);
    }

    private static Disk WithFullLog(Form form, int shift, int before, out int syncs)
    {
        var disk = new Disk();
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(disk.Handle().Pages, Kind(form), coherent: false, StoreKit.Orders, out var store));
        for (int n = 1; n <= 60; n++) Assert.Equal(StoreStatus.Ok, Put(store!, n, (byte)n));
        Assert.Equal(StoreStatus.Ok, StoreKit.Execute(store!, edits => edits.Put(TreeId.Transactions, StoreKit.Key(1), new byte[150_000])));
        Assert.Equal(StoreStatus.Ok, store!.MakeCheckpoint());
        Assert.Equal(StoreStatus.Ok, StoreKit.Execute(store, edits => edits.Delete(TreeId.Transactions, StoreKit.Key(1))));
        for (int i = 0; i < 2; i++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        for (int n = 1; n <= 20; n++) Assert.Equal(StoreStatus.Ok, Put(store, n, (byte)(100 + n)));
        store.ReleaseViews();

        disk.IsFull = true;
        var knowsLittle = Opened(disk, StoreOrders.OfTransactions, coherent: true);
        for (syncs = 0; ; syncs++)
        {
            Assert.True(syncs < 5_000, "the log is never full");
            if (syncs == before) Assert.Equal(StoreStatus.Ok, StoreKit.Execute(knowsLittle, edits => edits.Put(TreeId.Transactions, StoreKit.Key(2), new byte[1 + 8 * shift])));
            if (knowsLittle.Sync() != StoreStatus.Ok) break;
        }
        Assert.False(knowsLittle.IsLost);
        return disk;
    }

    private static string Expected => string.Join(' ', Enumerable.Range(1, 60).Select(static n => $"{n}={(n <= 20 ? 100 + n : n)}x90"));

    /// <summary>In every way a file can be opened, on the full medium and on one with room: the records are there, and a program that changes the file goes on. Also when it stops after each of its first
    /// checkpoints, and when the next run unit knows as little as the one that filled the log.</summary>
    [Theory]
    [InlineData(Form.Slots)]
    [InlineData(Form.Tree)]
    public void A_file_whose_log_is_full_can_be_opened_and_goes_on(Form form)
    {
        int jumps = 0;
        for (int shift = 0; shift < Shifts; shift++)
        {
            var full = WithFullLog(form, shift);
            foreach (bool coherent in (bool[])[false, true])
            {
                Assert.Equal(Expected, Show(Opened(full.Copy(), writable: false, coherent: coherent)));
                foreach (bool hasRoom in (bool[])[false, true])
                    for (int checkpoints = 0; checkpoints <= 5; checkpoints++)
                    {
                        var disk = full.Copy();
                        disk.IsFull = !hasRoom;
                        var store = Opened(disk, coherent: coherent);
                        for (int i = 0; i < checkpoints; i++)
                        {
                            Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
                            store.Account();
                            if (store.Meta.Log.Start.Offset == StatementLog.SegmentHeaderBytes) jumps++;
                        }
                        // The one that knows little is next, and it asks for no more than it can have.
                        var knowsLittle = Opened(disk, StoreOrders.OfTransactions, coherent: true);
                        Assert.Equal(StoreStatus.Ok, knowsLittle.Enter());
                        if (checkpoints > StatementLog.CheckpointsToGoOn) Assert.Equal(StoreStatus.Ok, knowsLittle.Sync());
                        else _ = knowsLittle.Sync();
                        Assert.False(knowsLittle.IsLost);

                        store = Opened(disk, coherent: coherent);
                        Assert.Equal(Expected, Show(store));
                        for (int n = 61; n <= 70; n++) Assert.Equal(StoreStatus.Ok, Put(store, n, (byte)n));
                        string now = Show(store);
                        Assert.Equal(StoreStatus.Ok, store.Close());
                        store.Account();
                        disk.Medium.PowerLoss();
                        Assert.Equal(now, Show(Opened(disk)));
                    }
            }
        }
        Assert.True(jumps > 0, "no checkpoint ended a segment");
    }

    /// <summary>The run unit that brings the log on dies at any of its operations, the process alone or with the power, and the next one brings it on all the same.</summary>
    [Theory]
    [InlineData(Form.Slots, false)]
    [InlineData(Form.Slots, true)]
    [InlineData(Form.Tree, false)]
    [InlineData(Form.Tree, true)]
    public void A_death_while_the_log_is_brought_on_changes_nothing(Form form, bool losesPower)
    {
        int deaths = 0;
        for (int shift = 0; shift < Shifts; shift += 2)
        {
            var full = WithFullLog(form, shift);
            for (int at = 1; ; at++)
            {
                var disk = full.Copy();
                var random = new Random(at);
                var (handle, pages) = disk.Handle();
                handle.FaultAtOperation(at, at % 2 == 0 ? MemoryPageMedium.Fault.Death : MemoryPageMedium.Fault.DeathAfter);
                bool died = false;
                try
                {
                    var store = Opened(pages);
                    for (int i = 0; i < StatementLog.CheckpointsToGoOn; i++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
                }
                catch (SimulatedDeath) { died = true; }
                if (losesPower) disk.Medium.PowerLoss(_ => random.Next(3) == 0);
                var next = Opened(disk);
                Assert.Equal(Expected, Show(next));
                Assert.Equal(StoreStatus.Ok, Put(next, 61, 61));
                for (int i = 0; i < StatementLog.CheckpointsToGoOn; i++) Assert.Equal(StoreStatus.Ok, next.MakeCheckpoint());
                next.Account();
                Assert.Equal(Expected + " 61=61x90", Show(Opened(disk)));
                if (!died) break;
                deaths++;
            }
        }
        Assert.True(deaths > 100, $"{deaths} deaths");
    }
}
