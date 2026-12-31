// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The keyed store against its rules (<see cref="PagedFile"/>), through one run unit and the fault-injecting medium: a statement answered successfully is in the file after the death of the
/// process, one that a CLOSE or a sync followed is in it after a power failure, and the file never holds anything but what some number of the statements, in their order,
/// made.</summary>
public sealed class StatementStoreTests
{
    /// <summary>What a run unit did, step by step, and what the file holds after each step.</summary>
    private sealed class Script
    {
        public List<string> States { get; } = [""];
        public int Answered { get; private set; }
        public int Durable { get; private set; }

        private readonly SortedDictionary<int, string> _records = [];

        /// <summary>Do statement <paramref name="n"/> of a fixed mix of new records, longer and shorter ones, records changed and records taken out.</summary>
        public StoreStatus Statement(PagedFile store, int n)
        {
            int id = n * 37 % 101;
            bool delete = n % 5 == 4 && _records.Count > 0;
            if (delete) id = _records.Keys.ElementAt(n % _records.Count);
            string text = new((char)('a' + n % 26), 1 + n * 13 % 300);
            int blob = n % 11 == 7 ? 2 : 0;
            var next = new SortedDictionary<int, string>(_records);
            if (delete) next.Remove(id);
            else next[id] = text;
            States.Add(string.Concat(next.Select(r => $"{r.Key}={r.Value};")));
            var status = delete ? StoreKit.Delete(store, id) : StoreKit.Put(store, id, text, blob);
            if (status != StoreStatus.Ok)
            {
                Refused = true;
                return status;
            }
            _records.Clear();
            foreach (var (key, value) in next) _records.Add(key, value);
            Answered++;
            return status;
        }

        public bool Refused { get; private set; }

        public void Promise() => Durable = Answered;
    }

    private static StoreStatus Open(MemoryPageMedium.Handle handle, out PagedFile? store, int cachePages)
    {
        Assert.True(PagedFile.TryAskWhetherNeverMade(handle, out bool never));
        return never
            ? PagedFile.Create(handle, StoreKind.Of(StoreKit.Relative), coherent: true, StoreKit.Orders, out store, out _, cachePages)
            : PagedFile.Open(handle, writable: true, coherent: true, StoreKit.Orders, out store, cachePages);
    }

    /// <summary>Two lives of a program, each of an OPEN, statements and a CLOSE, with a sync in the second; small caches make checkpoints between statements.</summary>
    private static void TwoLives(MemoryPageMedium medium, MemoryPageMedium.Handle handle, Script script, int statements)
    {
        int n = 0;
        for (int life = 0; life < 2; life++)
        {
            if (Open(handle, out var store, cachePages: 12) != StoreStatus.Ok) return;
            for (int i = 0; i < statements; i++, n++)
            {
                if (script.Statement(store!, n) != StoreStatus.Ok) return;
                if (life == 1 && i == statements / 2)
                {
                    if (store!.Sync() != StoreStatus.Ok) return;
                    script.Promise();
                }
            }
            if (store!.Close() != StoreStatus.Ok) return;
            script.Promise();
            store.ReleaseViews();
        }
    }

    private static string Reopened(MemoryPageMedium medium, out PagedFile store)
    {
        var handle = medium.Open("reader");
        Assert.Equal(StoreStatus.Ok, Open(handle, out var opened, PageCache.DefaultPages));
        store = opened!;
        Accounted(store);
        return StoreKit.Show(store);
    }

    /// <summary>Every page of the file is somebody's, once.</summary>
    private static void Accounted(PagedFile store)
    {
        var pages = store.Account();
        long length = (store.Pages.TryLength(out long bytes) ? bytes : 0) / PageHeader.PageSize;
        for (uint p = 0; p < length; p++) Assert.True(pages.ContainsKey(p), $"page {p} of {length} is nobody's");
    }

    private static void AssertIsAPrefix(Script script, string content, int least, string what)
    {
        int at = script.States.FindIndex(least, s => s == content);
        Assert.True(at >= 0, $"{what}: the file holds no state from statement {least} on ({script.Answered} answered): {content[..Math.Min(200, content.Length)]}");
    }

    /// <summary>The process dies at every operation of the host, before it and after it, with the log written and mapped: every answered statement is in the file, and at most the one that was under
    /// way beside them.</summary>
    [Theory]
    [InlineData(false, false)]
    [InlineData(false, true)]
    [InlineData(true, false)]
    [InlineData(true, true)]
    public void A_death_at_any_operation_keeps_every_answered_statement(bool maps, bool after)
    {
        for (int nth = 1; ; nth++)
        {
            var medium = new MemoryPageMedium();
            var handle = medium.Open("A");
            handle.Maps = maps;
            handle.FaultAtOperation(nth, after ? MemoryPageMedium.Fault.DeathAfter : MemoryPageMedium.Fault.Death);
            var script = new Script();
            bool died = false;
            try { TwoLives(medium, handle, script, statements: 40); }
            catch (SimulatedDeath) { died = true; }
            AssertIsAPrefix(script, Reopened(medium, out _), script.Answered, $"death {nth}");
            if (!died) break;
        }
    }

    /// <summary>The process dies at every record it stores through a view.</summary>
    [Fact]
    public void A_death_at_any_store_through_a_view_keeps_every_answered_statement()
    {
        foreach (var fault in new[] { MemoryPageMedium.Fault.Death, MemoryPageMedium.Fault.DeathAfter })
            for (int nth = 1; ; nth++)
            {
                var medium = new MemoryPageMedium();
                var handle = medium.Open("A");
                handle.Maps = true;
                handle.FaultAtStore(nth, fault);
                var script = new Script();
                bool died = false;
                try { TwoLives(medium, handle, script, statements: 40); }
                catch (SimulatedDeath) { died = true; }
                AssertIsAPrefix(script, Reopened(medium, out _), script.Answered, $"death {nth}");
                if (!died) break;
            }
    }

    /// <summary>The host refuses every operation once: the statement is answered by it, nothing answered is lost, and a store that goes on goes on right.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_refusal_at_any_operation_loses_no_answered_statement(bool maps)
    {
        for (int nth = 1; ; nth++)
        {
            var medium = new MemoryPageMedium();
            var handle = medium.Open("A");
            handle.Maps = maps;
            handle.FaultAtOperation(nth, MemoryPageMedium.Fault.Refuse);
            var script = new Script();
            int before = handle.Operations.Count;
            TwoLives(medium, handle, script, statements: 40);
            AssertIsAPrefix(script, Reopened(medium, out var store), script.Answered, $"refusal {nth}");
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 500, "after"));
            Assert.Equal(StoreStatus.Ok, store.Close());
            Assert.EndsWith("500=after;", Reopened(medium, out _));
            if (handle.Operations.Count < nth - 1 || nth > 5000) break;
        }
    }

    /// <summary>A power failure at every operation keeps any part of what nobody synced: the file holds the state of some number of statements, no fewer than the last CLOSE or sync answered
    /// for, and none that was not made. The same after a program worked on in the file and the power failed once more.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_power_failure_at_any_operation_keeps_what_was_synced_and_a_prefix_of_the_rest(bool maps)
    {
        for (int seed = 0; seed < 4; seed++)
            for (int nth = 1; ; nth++)
            {
                var random = new Random(seed * 100_003 + nth);
                var medium = new MemoryPageMedium();
                var handle = medium.Open("A");
                handle.Maps = maps;
                handle.FaultAtOperation(nth, MemoryPageMedium.Fault.Death);
                var script = new Script();
                bool died = false;
                try { TwoLives(medium, handle, script, statements: 30); }
                catch (SimulatedDeath) { died = true; }
                int kept = seed switch { 0 => 0, 1 => 100, _ => random.Next(20, 95) };
                medium.PowerLoss(_ => random.Next(100) < kept);
                string what = $"power failure {nth} (seed {seed})";
                string content = Reopened(medium, out var store);
                AssertIsAPrefix(script, content, script.Durable, what);

                // The next life writes the same numbers again over what the failure left behind the end of the log.
                var expected = StoreKit.ReadAll(store)!;
                for (int i = 0; i < 6; i++)
                {
                    Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, 200 + i, "second"));
                    expected[200 + i] = "second";
                }
                Assert.Equal(StoreStatus.Ok, store.Close());
                medium.PowerLoss();
                Assert.Equal(string.Concat(expected.Select(r => $"{r.Key}={r.Value};")), Reopened(medium, out _));
                if (!died) break;
            }
    }

    /// <summary>A sync the host refuses, after which it keeps nothing of what was handed over and shows it all the same: the store is not used again, the next OPEN goes on, and what a later CLOSE answered
    /// for is there after a power failure.</summary>
    [Fact]
    public void After_a_refused_sync_nothing_is_promised_before_the_state_is_whole_on_the_medium()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        Assert.Equal(StoreStatus.Ok, Open(handle, out var store, PageCache.DefaultPages));
        for (int i = 0; i < 30; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, i, "one"));
        handle.FaultAtSync(1, MemoryPageMedium.Fault.Refuse);
        Assert.Equal(StoreStatus.PermanentError, store!.Sync());
        Assert.True(store.IsLost);
        Assert.Equal(StoreStatus.PermanentError, StoreKit.Put(store, 1, "two"));

        var again = medium.Open("B");
        Assert.Equal(StoreStatus.Ok, Open(again, out var next, PageCache.DefaultPages));
        string content = StoreKit.Show(next!);
        int syncs = again.SyncsPerformed;
        Assert.Equal(StoreStatus.Ok, next!.Sync());
        Assert.Equal(1, again.SyncsPerformed - syncs);   // the meta and the log behind it are written again before it, so one is enough
        medium.PowerLoss();
        Assert.Equal(content, Reopened(medium, out _));
    }

    /// <summary>A checkpoint writes no page a meta on the medium leads to, whichever slot it stands in; and each of the two metas leads to the state of the last statement by itself, at every moment
    /// after the second checkpoint.</summary>
    [Fact]
    public void A_page_a_standing_meta_or_its_log_still_needs_is_never_written()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        var script = new Script();
        Assert.Equal(StoreStatus.Ok, Open(handle, out var store, cachePages: 12));
        for (int n = 0; n < 160; n++)
        {
            Assert.Equal(StoreStatus.Ok, script.Statement(store!, n));
            if (n % 40 == 39)
            {
                Assert.Equal(StoreStatus.Ok, store!.Close());
                Assert.Equal(StoreStatus.Ok, Open(handle, out store, cachePages: 12));
            }
            if (n < 60) continue;
            for (uint slot = 0; slot < MetaPage.MetaPages; slot++)
            {
                var copy = MemoryPageMedium.Holding(medium.Contents());
                copy.Poke(slot, Enumerable.Repeat((byte)0x55, PageHeader.PageSize).ToArray());
                Assert.Equal(StoreStatus.Ok, PagedFile.Open(copy.Open("R"), writable: false, coherent: false, StoreKit.Orders, out var other));
                Assert.Equal(script.States[^1], StoreKit.Show(other!));
            }
        }
        StoreKit.AssertNoNeededPageWritten(medium);
    }

    /// <summary>What an OPEN makes of the log is what the statements made of the trees, page by page: a checkpoint by the program that did the statements and one by a program that found
    /// them in the log write the same bytes.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(7)]
    [InlineData(150)]
    public void Replay_makes_the_trees_the_statements_made(int statements)
    {
        var medium = new MemoryPageMedium();
        Assert.Equal(StoreStatus.Ok, Open(medium.Open("A"), out var store, PageCache.DefaultPages));
        var script = new Script();
        for (int n = 0; n < statements; n++) Assert.Equal(StoreStatus.Ok, script.Statement(store!, n));
        var copy = MemoryPageMedium.Holding(medium.Contents());
        Assert.Equal(StoreStatus.Ok, Open(copy.Open("B"), out var replayed, PageCache.DefaultPages));
        Assert.Equal(store!.Dirty, replayed!.Dirty);
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        Assert.Equal(StoreStatus.Ok, replayed.MakeCheckpoint());
        Assert.Equal(store.Account(), replayed.Account());
        // The metas differ in where the log goes on: a program's first record carries random bytes.
        foreach (var (page, owner) in store.Account().Where(p => p.Value is "tree" or "list"))
            Assert.True(medium.Snapshot(page).AsSpan().SequenceEqual(copy.Snapshot(page)), $"page {page} ({owner}) differs at byte {PageHeader.Bytes + medium.Snapshot(page).AsSpan(PageHeader.Bytes).CommonPrefixLength(copy.Snapshot(page).AsSpan(PageHeader.Bytes))}");
    }

    /// <summary>A run unit that slept while another one made checkpoints finds records in the log for pages that have been used again since. It starts from the newest meta, and answers what the file has;
    /// so does one that changes something next.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    [InlineData(6)]
    public void Who_slept_through_checkpoints_goes_on_from_the_newest_meta(int checkpoints)
    {
        var (medium, _, awake) = StoreKit.NewStore();
        var script = new Script();
        for (int n = 0; n < 60; n++) Assert.Equal(StoreStatus.Ok, script.Statement(awake, n));
        Assert.Equal(StoreStatus.Ok, awake.MakeCheckpoint());
        var (_, opened, asleep) = StoreKit.OpenAs(medium, "B");
        Assert.Equal(StoreStatus.Ok, opened);
        for (int n = 60, made = 0; made < checkpoints; n++)
        {
            Assert.Equal(StoreStatus.Ok, script.Statement(awake, n));
            if (n % 10 != 0) continue;
            Assert.Equal(StoreStatus.Ok, awake.MakeCheckpoint());
            made++;
        }
        asleep!.DropCache();   // it has no page of the time before in memory
        Assert.Equal(StoreStatus.Ok, asleep.Enter());
        Assert.Equal(StoreKit.Show(awake), StoreKit.Show(asleep));
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(asleep, 9_000, "mine"));
        Assert.Equal(StoreStatus.Ok, awake.Enter());
        Assert.Equal(StoreKit.Show(asleep), StoreKit.Show(awake));
        asleep.Account();
        StoreKit.AssertNoNeededPageWritten(medium);
    }

    /// <summary>The nodes and overflow pages a store counts as changed are the pages its checkpoint writes for the trees: a statement takes room for them before it is made.</summary>
    [Fact]
    public void The_count_of_changed_pages_is_what_a_checkpoint_writes()
    {
        var (medium, handle, store) = StoreKit.NewStore();
        var script = new Script();
        for (int n = 0; n < 300; n++)
        {
            Assert.Equal(StoreStatus.Ok, script.Statement(store, n));
            if (n % 23 != 0) continue;
            int dirty = store.Dirty, before = handle.WritesPerformed;
            long upTo = medium.LastSeq;
            Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
            int trees = medium.Writes.Count(w => w.Seq > upTo && w.Kind is PageKind.Leaf or PageKind.Internal or PageKind.Overflow && w.Page >= MetaPage.MetaPages && w.Generation == store.Meta.Generation);
            Assert.Equal(dirty, trees);
            Assert.Equal(0, store.Dirty);
        }
    }

    /// <summary>A record of a program alone reaches a mapped log with no call of the host; the file grows by a call for many. A CLOSE after a change waits for the medium once, a CLOSE of a file
    /// nobody changed not at all.</summary>
    [Fact]
    public void A_statement_makes_no_call_of_the_host_and_a_close_waits_once()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        handle.Maps = true;
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, StoreKind.Of(StoreKit.Relative), coherent: false, StoreKit.Orders, out var store, out _));
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, 0, "first"));
        int silent = 0;
        for (int i = 1; i <= 1000; i++)
        {
            long calls = store!.Counters.Calls;
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i, new string('r', 80)));
            if (store.Counters.Calls == calls) silent++;
        }
        Assert.True(silent >= 980, $"{silent} of 1000 statements made no call of the host");
        Assert.Equal(0, store!.Counters.Syncs);
        Assert.Equal(StoreStatus.Ok, store.Close());
        Assert.Equal(1, store.Counters.Syncs);
        store.ReleaseViews();
        Assert.Equal(0, handle.ViewsOut);

        Assert.Equal(StoreStatus.Ok, PagedFile.Open(handle, writable: true, coherent: false, StoreKit.Orders, out var again));
        int writes = handle.WritesPerformed, syncs = handle.SyncsPerformed;
        for (int i = 0; i <= 1000; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Prime(again!).TryGet(StoreKit.Key(i), out _));
        Assert.Equal(StoreStatus.Ok, again!.Close());
        Assert.Equal((writes, syncs), (handle.WritesPerformed, handle.SyncsPerformed));
        Assert.Equal(1001, StoreKit.ReadAll(again)!.Count);
    }

    /// <summary>A run of ascending keys between keys that are there fills its pages as one at the end of the file does: a leaf is split where the run goes on.</summary>
    [Theory]
    [InlineData(1_000_000)]
    [InlineData(500_000)]
    public void An_ascending_run_fills_its_pages_wherever_it_is(int from)
    {
        var (_, _, store) = StoreKit.NewStore(coherent: false);
        const int Run = 4000;
        for (int i = 0; i < 1000; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, i * 1000, new string('o', 80)));
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        int before = store.Account().Count(p => p.Value == "tree");
        for (int i = 1; i <= Run; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store, from + i, new string('n', 80)));
        Assert.Equal(StoreStatus.Ok, store.MakeCheckpoint());
        int added = store.Account().Count(p => p.Value == "tree") - before;
        // A record takes 4 + 82 bytes and 6 of the entry: 44 to a page.
        int full = Run / (PageHeader.BodyBytes / 92);
        Assert.True(added <= full * 11 / 10 + 3, $"{Run} records took {added} pages where {full} hold them");
    }

    /// <summary>Records longer than a segment of the log, and more of them than its table of segments has room for.</summary>
    [Fact]
    public void The_log_goes_on_in_other_segments_and_takes_them_back()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        Assert.Equal(StoreStatus.Ok, Open(handle, out var store, cachePages: 40));
        for (int i = 0; i < 400; i++)
        {
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, i % 50, $"v{i}", blobPages: i % 40));
            if (i % 97 != 0) continue;
            string content = StoreKit.Show(store!);
            Assert.Equal(content, Reopened(medium, out _));
        }
        long length = medium.Length;
        for (int i = 0; i < 400; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, i % 50, $"w{i}", blobPages: i % 40));
        Accounted(store!);
        Assert.True(medium.Length <= length * 3 / 2, $"the file grew from {length} to {medium.Length} bytes for the same records");
    }
}
