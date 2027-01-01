// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The two contents a store can have (<see cref="StoreContent"/>), on the store itself: the one everybody works in, and the one a transaction begins and its COMMIT takes or its ROLLBACK drops. Each is
/// held against a dictionary of its own, over checkpoints, CLOSE and OPEN, the death of the process and a power failure, and no page is lost or used twice.</summary>
public sealed class StoreContentTests
{
    private static readonly StoreOrders Orders = StoreOrders.RecordNumbers;

    /// <summary>Relative files with slots of different sizes, and so with extents of different sizes.</summary>
    private static readonly StoreKind[] Kinds =
        [.. new[] { 100, 3000, 40 }.Select(static longest => StoreKind.ToCreate(new FixedFileAttributes(FixedFileAttributes.Relative, true, 1, longest, [])))];

    /// <summary>What the two contents hold; <see cref="New"/> is null when there is one only.</summary>
    private sealed class Model
    {
        public SortedDictionary<long, byte[]> Current = [];
        public SortedDictionary<long, byte[]>? New;

        public string Show() => $"{Show(Current)}|{(New is null ? "none" : Show(New))}";

        private static string Show(SortedDictionary<long, byte[]> records) => string.Concat(records.Select(static r => $"{r.Key}={Convert.ToHexString(r.Value)};"));
    }

    private static string Show(PagedFile store)
    {
        static SortedDictionary<long, byte[]> All(StoreContent content)
        {
            var all = new SortedDictionary<long, byte[]>();
            for (long at = 0; ;)
            {
                Assert.Equal(StoreStatus.Ok, content.Slots!.Seek(at, SeekRelation.GreaterThan, out var found));
                if (found is not { } number) return all;
                Assert.Equal(StoreStatus.Ok, content.Slots!.Get(number, inOrder: true, out var frame));
                all.Add(at = number, frame!);
            }
        }
        return new Model { Current = All(store.Current), New = store.New is { } begun ? All(begun) : null }.Show();
    }

    /// <summary>One random statement: a change of one content or of both, or the beginning or the end of a new one.</summary>
    private static StoreStatus Statement(PagedFile store, Model model, Random random)
    {
        store.BeginStatement();
        store.Current.Slots!.Forget();
        store.New?.Slots!.Forget();
        var edits = new StatementEdits().Clear();
        switch (random.Next(14))
        {
            case 0:
                if (store.New is { } before) edits.Drop(before.Number);
                store.Begin(edits, Kinds[random.Next(Kinds.Length)], Orders, isOnlyOne: false);
                model.New = [];
                return store.Execute(edits, out _);
            case 1 when store.New is { } made:
                edits.Take(made.Number);
                (model.Current, model.New) = (model.New!, null);
                return store.Execute(edits, out _);
            case 2 when store.New is { } made:
                edits.Drop(made.Number);
                model.New = null;
                return store.Execute(edits, out _);
        }
        int which = random.Next(3);
        long number = random.Next(3) == 0 ? 1 + random.Next(4) * 1000 : random.Next(1, 25);
        byte[]? frame = random.Next(4) == 0 ? null : new byte[random.Next(1, random.Next(12) == 0 ? 200 : 60)];
        if (frame is not null) random.NextBytes(frame);
        foreach (var (content, records) in new[] { (store.Current, model.Current), (store.New, model.New) })
        {
            if (content is null || which == (ReferenceEquals(content, store.New) ? 0 : 1) && store.New is not null) continue;
            var status = frame is null ? content.Slots!.Delete(edits, number) : content.Slots!.Put(edits, number, frame);
            if (status != StoreStatus.Ok) return status;
            if (frame is null) records!.Remove(number);
            else records![number] = frame;
        }
        foreach (var content in new[] { store.Current, store.New })
            if (content is not null && !content.Slots!.Finish(edits)) return store.Pages.LastRefusal;
        return store.Execute(edits, out _);
    }

    private static PagedFile Created(MemoryPageMedium.Handle handle, int cachePages)
    {
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, Kinds[0], coherent: false, Orders, out var store, new(cachePages)));
        return store!;
    }

    private static PagedFile Opened(MemoryPageMedium.Handle handle, int cachePages)
    {
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(handle, writable: true, coherent: false, Orders, out var store, new(cachePages)));
        return store!;
    }

    [Theory]
    [InlineData(1, 1)]
    [InlineData(2, 4)]
    [InlineData(3, 4096)]
    [InlineData(4, 4096)]
    public void Each_content_holds_what_was_written_to_it(int seed, int cachePages)
    {
        var random = new Random(seed);
        var medium = new MemoryPageMedium();
        var store = Created(medium.Open("A"), cachePages);
        var model = new Model();
        for (int i = 0; i < 4000; i++)
        {
            Assert.Equal(StoreStatus.Ok, Statement(store, model, random));
            switch (random.Next(60))
            {
                case 0:
                    Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
                    break;
                case 1:
                    Assert.Equal(StoreStatus.Ok, store.Close());
                    store = Opened(medium.Open("A"), cachePages);
                    break;
                case 2:   // the process dies
                    store = Opened(medium.Open("A"), cachePages);
                    break;
                default: continue;
            }
            Assert.Equal(model.Show(), Show(store));
            store.Account();
        }
        Assert.Equal(model.Show(), Show(store));
    }

    /// <summary>A content of many records is taken, and the one before it dropped, with one record of the log and without a read; the checkpoints after it give its pages back, so a file whose content is
    /// replaced again and again does not grow with every replacement.</summary>
    [Fact]
    public void A_content_is_replaced_with_one_record_and_its_room_is_used_again()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle, 4096);
        long longest = 0;
        for (int round = 0; round < 40; round++)
        {
            var edits = new StatementEdits().Clear();
            uint number = store.Begin(edits, Kinds[0], Orders, isOnlyOne: false).Number;
            Assert.Equal(StoreStatus.Ok, store.Execute(edits, out _));
            for (int n = 1; n <= 4000; n++)
            {
                store.BeginStatement();
                store.New!.Slots!.Forget();
                edits.Clear();
                Assert.Equal(StoreStatus.Ok, store.New.Slots.Put(edits, n, [(byte)round, 1, 2, 3]));
                Assert.True(store.New.Slots.Finish(edits));
                Assert.Equal(StoreStatus.Ok, store.Execute(edits, out _));
            }
            Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
            int reads = handle.ReadsPerformed, writes = handle.LogWritesPerformed;
            edits.Clear().Take(number);
            Assert.Equal(StoreStatus.Ok, store.Execute(edits, out _));
            Assert.Equal((0, 1), (handle.ReadsPerformed - reads, handle.LogWritesPerformed - writes));
            Assert.Null(store.New);
            Assert.Equal(StoreStatus.Ok, store.Current.Slots!.Get(4000, inOrder: false, out var frame));
            Assert.Equal([(byte)round, 1, 2, 3], frame!);
            for (int n = 0; n < 3; n++) Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
            store.Account();
            if (round == 15) longest = medium.Length;
        }
        Assert.InRange(medium.Length, 1, longest + 256 * PageHeader.PageSize);
    }

    /// <summary>The process dies at any operation, or the power fails there: both contents are what some completed statement left, after a death the last one that was answered, or the one on its way.</summary>
    [Theory]
    [InlineData(21, false)]
    [InlineData(22, true)]
    [InlineData(23, false)]
    public void A_death_and_a_power_failure_at_every_operation(int seed, bool held)
    {
        foreach (int? left in (int?[])[null, 0, 50, 100])
            for (int at = 1; Dies(seed, held, at, left); at++) { }
    }

    private static bool Dies(int seed, bool held, int at, int? left)
    {
        string where = $"seed {seed}, operation {at}, left {left}";
        var random = new Random(seed);
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle, cachePages: 1);
        Assert.Equal(StoreStatus.Ok, store.Close());
        store = Opened(handle, cachePages: 1);
        var model = new Model();
        var states = new List<string> { model.Show() };
        int promised = 0;
        bool died = false, answered = true;
        try
        {
            handle.FaultAtOperation(at, MemoryPageMedium.Fault.Death);
            handle.HoldSyncs = held;
            for (int i = 0; i < 70; i++)
            {
                answered = false;
                Assert.Equal(StoreStatus.Ok, Statement(store, model, random));
                answered = true;
                states.Add(model.Show());
                if (i % 4 == 3 && handle.IsHoldingSync) handle.Answer();
                if (i % 23 != 22) continue;
                if (handle.IsHoldingSync) handle.Answer();
                Assert.Equal(StoreStatus.Ok, store.Close());
                promised = states.Count - 1;
                store = Opened(handle, cachePages: 1);
            }
        }
        catch (SimulatedDeath)
        {
            died = true;
            if (!answered) states.Add(model.Show());
        }
        if (left is { } percent)
        {
            var survivors = new Random(at * 3 + percent);
            medium.PowerLoss(_ => survivors.Next(100) < percent);
        }
        var next = Opened(medium.Open("next"), cachePages: 1);
        string shown = Show(next);
        if (left is null) Assert.True(shown == states[^1] || !answered && shown == states[^2], where);
        else Assert.True(states.Skip(promised).Contains(shown), where);
        next.Account();
        for (int i = 0; i < 3; i++) Assert.Equal(StoreStatus.Ok, next.MakeCheckpoint());
        next.Account();
        Assert.Equal(StoreStatus.Ok, next.Close());
        return died;
    }
}
