// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>A tree's last cursor stays (<see cref="BTree.Seek"/>): a READ NEXT or PREVIOUS seeks from the key the READ before it answered, and goes on from that cursor without a search.</summary>
public sealed class StayingCursorTests
{
    private static readonly SeekRelation[] Relations =
        [SeekRelation.Equal, SeekRelation.GreaterThan, SeekRelation.GreaterOrEqual, SeekRelation.LessThan, SeekRelation.LessOrEqual];

    private static int? Expected(SortedSet<int> model, int probe, SeekRelation relation) => relation switch
    {
        SeekRelation.Equal => model.Contains(probe) ? probe : null,
        SeekRelation.GreaterThan => model.GetViewBetween(probe + 1, int.MaxValue) is { Count: > 0 } above ? above.Min : null,
        SeekRelation.GreaterOrEqual => model.GetViewBetween(probe, int.MaxValue) is { Count: > 0 } above ? above.Min : null,
        SeekRelation.LessThan => probe > 0 && model.GetViewBetween(0, probe - 1) is { Count: > 0 } below ? below.Max : null,
        _ => model.GetViewBetween(0, probe) is { Count: > 0 } below ? below.Max : null,
    };

    /// <summary>Seeks near the last answer and far from it, cursors that went on by themselves, changes, checkpoints and dropped caches in any order: every answer is the sorted model's.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    public void A_seek_answers_what_a_sorted_model_answers_whatever_cursor_stayed(int seed)
    {
        var (_, _, store) = StoreKit.NewStore(coherent: false);
        var random = new Random(seed);
        var model = new SortedSet<int>();
        for (int i = 0; i < 700; i++) Put(random.Next(2_000));
        int at = 0;
        for (int i = 0; i < 6_000; i++)
        {
            switch (random.Next(40))
            {
                case 0: Put(random.Next(2_000)); break;
                case 1: Put(at); break;
                case 2 when model.Contains(at): Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, at)); model.Remove(at); break;
                case 3 when random.Next(4) == 0: Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint()); break;
                case 4: store.DropCache(); break;
                case 5: at = random.Next(2_000); break;
            }
            var relation = Relations[random.Next(Relations.Length)];
            int probe = Math.Clamp(at + (random.Next(3) == 0 ? random.Next(-3, 4) : 0), 0, 2_000);
            Assert.Equal(StoreStatus.Ok, StoreKit.Prime(store).Seek(StoreKit.Key(probe), relation, out var cursor));
            int? expected = Expected(model, probe, relation);
            Assert.Equal(expected, At(cursor));
            if (expected is not { } found) continue;
            Assert.Equal(StoreStatus.Ok, cursor.ReadValue(out var value));
            Assert.Equal(StoreKit.Value($"r{found}", 0), value);
            at = found;
            // As a READ that looks whether the next record has the same key: the cursor that stays is one further than the record that was read.
            if (random.Next(3) != 0) continue;
            bool forward = random.Next(2) == 0;
            Assert.Equal(StoreStatus.Ok, forward ? cursor.Next() : cursor.Previous());
            Assert.Equal(Expected(model, found, forward ? SeekRelation.GreaterThan : SeekRelation.LessThan), At(cursor));
        }

        void Put(int id)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, id, $"r{id}"));
            model.Add(id);
        }
    }

    /// <summary>Reading the file from one end to the other searches no node: the cursor stands on the last key.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void A_walk_by_seeks_from_the_last_key_searches_no_node(bool forward)
    {
        var (_, _, store) = StoreKit.NewStore(coherent: false);
        for (int i = 0; i < 3_000; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i, "record"));
        var tree = StoreKit.Prime(store);
        Assert.Equal(StoreStatus.Ok, forward ? tree.First(out var cursor) : tree.Last(out cursor));
        long before = store.Counters.Searches;
        int records = 0;
        while (At(cursor) is { } id)
        {
            records++;
            Assert.Equal(StoreStatus.Ok, tree.Seek(StoreKit.Key(id), forward ? SeekRelation.GreaterThan : SeekRelation.LessThan, out cursor));
        }
        Assert.Equal(3_000, records);
        Assert.Equal(before, store.Counters.Searches);
    }

    private static int? At(BTreeCursor cursor) => cursor.HasCurrent ? (int)KeyOrders.PageOf(cursor.Key) : null;
}
