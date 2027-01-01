// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>A checkpoint of a store nobody shares while the host has not answered its sync (<see cref="PagedFile"/>): the statements go on, the meta before it and that one's log stay the truth, and
/// the host's answer, whichever it is, reaches the program. The medium holds its answer back until the test gives it (<see cref="MemoryPageMedium.Handle.HoldSyncs"/>).</summary>
public sealed class PendingCheckpointTests
{
    private const int SmallCache = 12;

    private static PagedFile Created(MemoryPageMedium.Handle handle, int cachePages = SmallCache)
    {
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var store, new(cachePages)));
        Assert.Equal(StoreStatus.Ok, store!.Close());   // the creation's own checkpoint, and the file's name
        return Opened(handle, cachePages);
    }

    private static PagedFile Opened(MemoryPageMedium.Handle handle, int cachePages = SmallCache)
    {
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(handle, writable: true, coherent: false, StoreKit.Orders, out var store, new(cachePages)));
        return store!;
    }

    private static string Text(int n) => new((char)('a' + n % 26), 200 + n % 90);

    /// <summary>Put records from <paramref name="n"/> on until a checkpoint waits for the host; the number after the last.</summary>
    private static int UntilPending(PagedFile store, int n = 0)
    {
        for (; !store.IsCheckpointPending; n++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, n, Text(n)));
        return n;
    }

    private static List<string> Metas(MemoryPageMedium medium) => [.. Enumerable.Range(0, (int)MetaPage.MetaPages).Select(slot => Convert.ToHexString(medium.Snapshot((uint)slot)))];

    [Fact]
    public void Statements_go_on_while_the_host_has_not_answered_and_the_first_change_after_the_answer_writes_the_meta()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle);
        handle.HoldSyncs = true;
        int syncs = handle.SyncsPerformed;
        int n = UntilPending(store);
        var metas = Metas(medium);
        for (int more = 0; more < 5; more++, n++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, n, Text(n)));
        Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, 1));
        string content = StoreKit.Show(store);
        Assert.Equal(syncs, handle.SyncsPerformed);
        Assert.Equal(metas, Metas(medium));

        handle.Answer();
        Assert.Equal(content, StoreKit.Show(store));
        Assert.Equal(metas, Metas(medium));             // a READ finishes nothing
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 0, "last"));
        Assert.Single(Metas(medium).Except(metas));     // one meta, in the older one's place
        store.Account();
    }

    /// <summary>Windows lets a call that makes a file longer, or maps it, wait until the sync on its way has ended. So a checkpoint takes the room for the statements that go on beside it before it
    /// syncs: none of them asks the host for more, as long as no statement has to wait for the checkpoint itself.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void Statements_beside_a_checkpoint_on_its_way_neither_lengthen_nor_map_the_file(bool maps)
    {
        const int records = 60_000, memory = 1_600;
        string text = new('x', 300);
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        handle.Maps = maps;
        var store = Created(handle, memory);
        static int Key(int n) => (int)(n * 7_919L % records);
        int n = 0, checkpoints = 0;
        for (; n < records / 2; n++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, Key(n), text));
        handle.HoldSyncs = true;
        for (; n < records; n++)
        {
            bool underWay = handle.IsHoldingSync;
            int before = handle.Operations.Count, views = handle.ViewsMade;
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, Key(n), text));
            if (!underWay) continue;
            Assert.DoesNotContain(handle.Operations.Skip(before), static operation => operation[0] == 'A');
            Assert.Equal(views, handle.ViewsMade);
            if (store.Dirty < store.Pages.ChangedForWaiting - 8) continue;
            handle.Answer();
            checkpoints++;
        }
        Assert.True(checkpoints >= 2, $"{checkpoints} checkpoints");
    }

    /// <summary>The program dies with a checkpoint on its way: every answered statement is there. The power fails: the file is the last one that was synced and some number of statements after it.</summary>
    [Fact]
    public void A_death_and_a_power_failure_with_a_checkpoint_on_its_way_fall_back_to_the_meta_before_it()
    {
        for (int kept = 0; kept <= 100; kept += 25)
        {
            var medium = new MemoryPageMedium();
            var handle = medium.Open("A");
            var store = Created(handle);
            for (int i = 0; i < 6; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 1_000 + i, "promised"));
            Assert.Equal(StoreStatus.Ok, store.Close());
            store = Opened(handle);
            var states = new List<string> { StoreKit.Show(store) };
            handle.HoldSyncs = true;
            for (int n = 0, after = 0; after < 5; n++)
            {
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, n, Text(n)));
                states.Add(StoreKit.Show(store));
                if (store.IsCheckpointPending) after++;
            }
            Assert.Equal(states[^1], StoreKit.Show(Opened(MemoryPageMedium.Holding(medium.Contents()).Open("death"))));

            var random = new Random(kept);
            medium.PowerLoss(_ => random.Next(100) < kept);
            var next = Opened(medium.Open("power"));
            Assert.Contains(StoreKit.Show(next), states);
            next.Account();
        }
    }

    /// <summary>No page a meta on the medium needs is written, however long the host takes to answer; and at every moment the file holds what was answered.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(4)]
    [InlineData(23)]
    public void A_late_answer_lets_nothing_be_written_over_that_a_meta_needs(int statementsLate)
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle);
        handle.HoldSyncs = true;
        var random = new Random(statementsLate);
        int late = 0, checkpoints = 0;
        for (int i = 0; i < 400; i++)
        {
            int id = random.Next(120);
            Assert.Equal(StoreStatus.Ok, random.Next(4) == 0 ? StoreKit.Delete(store, id) is StoreStatus.Ok ? StoreStatus.Ok : StoreStatus.PermanentError : StoreKit.Put(store, id, Text(i), i % 9 == 0 ? 2 : 0));
            store.Account();
            if (store.IsCheckpointPending && ++late > statementsLate)
            {
                handle.Answer();
                (late, checkpoints) = (0, checkpoints + 1);
            }
            if (i % 40 == 0) Assert.Equal(StoreKit.Show(store), StoreKit.Show(Opened(MemoryPageMedium.Holding(medium.Contents()).Open("copy"))));
        }
        Assert.True(checkpoints >= 3, $"{checkpoints} checkpoints");
        StoreKit.AssertNoNeededPageWritten(medium);
    }

    /// <summary>The host refuses the sync. No meta is written; a READ goes on; the next statement that writes, or a CLOSE or a COMMIT's sync when none comes before, answers '30' with nothing done; and
    /// the next OPEN finds every answered statement.</summary>
    [Theory]
    [InlineData("write")]
    [InlineData("sync")]
    [InlineData("close")]
    public void A_refused_sync_is_reported_once_the_program_writes_or_waits(string next)
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle);
        handle.HoldSyncs = true;
        UntilPending(store);
        var metas = Metas(medium);
        handle.Answer(refused: true);
        handle.HoldSyncs = false;
        string content = StoreKit.Show(store);
        var answered = next switch
        {
            "write" => StoreKit.Put(store, 9_999, "not done"),
            "sync" => store.Sync(),
            _ => store.Close(),
        };
        Assert.Equal(StoreStatus.PermanentError, answered);
        Assert.Equal(metas, Metas(medium));
        Assert.True(store.IsLost);
        Assert.Equal(StoreStatus.PermanentError, StoreKit.Put(store, 9_998, "nor this"));

        var again = Opened(medium.Open("B"));
        Assert.Equal(content, StoreKit.Show(again));
        Assert.Equal(StoreStatus.Ok, again.Close());
        medium.PowerLoss();                              // what the successor's CLOSE answered for is on the medium, whatever the refused sync lost
        Assert.Equal(content, StoreKit.Show(Opened(medium.Open("C"))));
    }

    /// <summary>The pages of the checkpoint are written where the waiting is done, here only with the answer. Until then a statement that needs one which has left the cache, much smaller than the
    /// checkpoint, gets it as the checkpoint made it, and the arrays of the pages that left are not used for others. Each round changes and removes records on pages that are still to be written.</summary>
    [Fact]
    public void Pages_that_are_still_to_be_written_are_read_as_the_checkpoint_made_them()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle);
        int n = 0;
        for (; n < 600; n++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, n, Text(n)));
        handle.HoldSyncs = true;
        for (int round = 0; round < 4; round++)
        {
            n = UntilPending(store, n);
            int writes = handle.WritesPerformed;
            var expected = StoreKit.ReadAll(store)!;
            Assert.Equal(n - round, expected.Count);
            for (int i = 1 + round; i < n; i += 37)
                if (expected.ContainsKey(i))
                {
                    expected[i] = Text(i + round + 1);
                    Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i, expected[i]));
                }
            expected.Remove(round * 2);
            Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store, round * 2));
            Assert.Equal(writes, handle.WritesPerformed);
            Assert.Equal(expected, StoreKit.ReadAll(store));
            handle.Answer();
            Assert.True(handle.WritesPerformed > writes);
            Assert.Equal(expected, StoreKit.ReadAll(store));
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, n, Text(n)));   // it writes the meta
            n++;
        }
        if (handle.IsHoldingSync) handle.Answer();
        handle.HoldSyncs = false;
        string content = StoreKit.Show(store);
        Assert.Equal(StoreStatus.Ok, store.Close());
        medium.PowerLoss();
        Assert.Equal(content, StoreKit.Show(Opened(medium.Open("B"))));
        StoreKit.AssertNoNeededPageWritten(medium);
    }

    /// <summary>A disk so slow that every statement runs while the pages of a checkpoint are still to be written, or waits for the answer: the one that waited begins the next checkpoint at once, so none
    /// finds them written. The arrays of the pages that left the cache meanwhile are used again all the same. Otherwise the process would grow with every checkpoint.</summary>
    [Fact]
    public void Statements_that_only_run_while_pages_are_written_leave_no_array_behind()
    {
        const int records = 6_000, limit = 1_200, checkpoints = 12;
        var handle = new MemoryPageMedium().Open("A");
        var memory = new StoreMemory(limit, static () => false);
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var store, memory));
        for (int i = 0; i < records; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, i, new string('x', 200)));
        Assert.Equal(StoreStatus.Ok, store!.MakeCheckpoint());
        int made = memory.ArraysMade, answers = 0;
        handle.HoldSyncs = true;
        var random = new Random(1);
        var status = StoreStatus.Ok;
        var statements = new Thread(() =>
        {
            while (Volatile.Read(ref answers) < checkpoints && status == StoreStatus.Ok) status = StoreKit.Put(store, random.Next(records), new string('y', 200));
        }) { IsBackground = true };
        statements.Start();
        while (answers < checkpoints && statements.IsAlive)
            // Only a statement that waits for the answer sleeps for long.
            if (Waits() && Thread.Yield() && Waits())
            {
                handle.Answer();
                Interlocked.Increment(ref answers);
                while (handle.IsHoldingSync && Waits()) Thread.Yield();
            }
            else Thread.Sleep(1);
        statements.Join();
        Assert.Equal(StoreStatus.Ok, status);
        Assert.InRange(memory.ArraysMade - made, 0, limit);

        bool Waits() => handle.IsHoldingSync && (statements.ThreadState & ThreadState.WaitSleepJoin) != 0;
    }

    /// <summary>The host refuses a page of the checkpoint (the first, one in the middle) before it was asked for the sync. Nothing it had is in doubt: a statement that is refused the page again has
    /// done nothing and answers '30', the next one writes all pages, and the store goes on. Somebody who finds the file in between has every statement.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(3)]
    public void A_refused_page_is_written_again_by_the_next_statement(int refused)
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle);
        handle.HoldSyncs = true;
        UntilPending(store);
        string content = StoreKit.Show(store);
        var metas = Metas(medium);
        handle.FaultAtWrite(refused, MemoryPageMedium.Fault.Refuse);
        handle.Answer();
        handle.HoldSyncs = false;
        int syncs = handle.SyncsPerformed;
        handle.FaultAtWrite(refused, MemoryPageMedium.Fault.Refuse);
        Assert.Equal(StoreStatus.PermanentError, StoreKit.Put(store, 9_999, "not done"));
        Assert.Equal(syncs, handle.SyncsPerformed);
        Assert.Equal(metas, Metas(medium));
        Assert.False(store.IsLost);
        Assert.Equal(content, StoreKit.Show(store));
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(medium.Open("B"), writable: false, coherent: false, StoreKit.Orders, out var reader, new(SmallCache)));
        Assert.Equal(content, StoreKit.Show(reader!));

        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 9_999, "done"));
        Assert.Single(Metas(medium).Except(metas));
        store.Account();
        content = StoreKit.Show(store);
        Assert.Equal(StoreStatus.Ok, store.Close());
        medium.PowerLoss();
        Assert.Equal(content, StoreKit.Show(Opened(medium.Open("C"))));
        StoreKit.AssertNoNeededPageWritten(medium);
    }

    /// <summary>The host refuses the meta after a good sync. The statement that writes it answers '30' and has done nothing; the store stays, and the next one writes the same bytes: the
    /// first ones can have arrived.</summary>
    [Fact]
    public void A_refused_meta_is_written_again_with_the_same_bytes()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle);
        handle.HoldSyncs = true;
        UntilPending(store);
        string content = StoreKit.Show(store);
        handle.Answer();
        handle.HoldSyncs = false;
        handle.FaultAtWrite(1, MemoryPageMedium.Fault.Refuse);
        Assert.Equal(StoreStatus.PermanentError, StoreKit.Put(store, 9_999, "not done"));
        Assert.False(store.IsLost);
        Assert.True(store.IsCheckpointPending);
        Assert.Equal(content, StoreKit.Show(store));
        long before = medium.LastSeq;
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 9_999, "done"));
        Assert.Single(medium.Writes, w => w.Seq > before && w.Kind == PageKind.Meta);
        content = StoreKit.Show(store);
        Assert.Equal(StoreStatus.Ok, store.Close());
        medium.PowerLoss();
        Assert.Equal(content, StoreKit.Show(Opened(medium.Open("B"))));
        StoreKit.AssertNoNeededPageWritten(medium);
    }

    /// <summary>A CLOSE with nothing done since the checkpoint began: that checkpoint's sync was for its pages, not for the views of the log, and its meta is behind the sync. The CLOSE promises, so it
    /// makes one of its own; afterwards a power failure takes nothing.</summary>
    [Fact]
    public void A_close_right_behind_a_checkpoint_on_its_way_promises_what_that_one_did_not()
    {
        for (int kept = 0; kept <= 100; kept += 50)
        {
            var medium = new MemoryPageMedium();
            var handle = medium.Open("A");
            handle.Maps = true;
            var store = Created(handle);
            handle.HoldSyncs = true;
            UntilPending(store);
            string content = StoreKit.Show(store);
            handle.Answer();
            handle.HoldSyncs = false;
            Assert.Equal(StoreStatus.Ok, store.Close());
            var random = new Random(kept);
            medium.PowerLoss(_ => random.Next(100) < kept);
            Assert.Equal(content, StoreKit.Show(Opened(medium.Open("B"))));
        }
    }

    /// <summary>A CLOSE and a COMMIT's sync wait for the answer, then for their own.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task A_close_and_a_sync_wait_for_the_checkpoint_on_its_way_and_then_make_their_own_durable(bool close)
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle);
        handle.HoldSyncs = true;
        int n = UntilPending(store);
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, n, "after it began"));
        string content = StoreKit.Show(store);
        handle.HoldSyncs = false;
        int syncs = handle.SyncsPerformed;
        var waiting = Task.Run(() => close ? store.Close() : store.Sync());
        Assert.Equal(syncs, handle.SyncsPerformed);      // nothing of its own before the answer: it is not given yet
        handle.Answer();
        Assert.Equal(StoreStatus.Ok, await waiting);
        Assert.Equal(syncs + 2, handle.SyncsPerformed);
        medium.PowerLoss();
        Assert.Equal(content, StoreKit.Show(Opened(medium.Open("B"))));
    }

    /// <summary>A host that does not answer does not let the changes in memory grow without end: a statement waits when they are three quarters of the memory.</summary>
    [Fact]
    public async Task A_statement_waits_when_the_changes_are_most_of_the_memory_and_the_host_has_not_answered()
    {
        const int memory = 400, full = 300;
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var store = Created(handle, memory);
        handle.HoldSyncs = true;
        int n = UntilPending(store), most = 0, last = n + 60_000;
        var loading = Task.Run(() =>
        {
            for (int i = n; i < last; i++)
            {
                if (StoreKit.Put(store, i, Text(i)) != StoreStatus.Ok) return i;
                Volatile.Write(ref most, Math.Max(most, store.Dirty));
            }
            return last;
        });
        // It goes on by itself to the statement that passes the limit, whose record is in the log by then: that one waits, and nothing is written to the medium while it is answered.
        SpinWait.SpinUntil(() => store.Dirty > full || loading.IsCompleted);
        Assert.False(loading.IsCompleted);
        handle.HoldSyncs = false;
        handle.Answer();
        Assert.Equal(last, await loading);
        Assert.InRange(most, full, full + 4);
        Assert.Equal(StoreStatus.Ok, store.Close());
        Assert.Equal(last, StoreKit.ReadAll(store)!.Count);
    }
}
