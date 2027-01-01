// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>Run units that change one store (§2023:9.1.15) while one of them waits for the disk on behalf of a checkpoint, outside the store mutex: every statement answered successfully stays, what a CLOSE or
/// a sync promised survives a power failure, and nobody waits for the one that waits.</summary>
public sealed class CheckpointBetweenRunUnitsTests
{
    /// <summary>The byte locks of one file, between the run units of a test.</summary>
    private sealed class Locks
    {
        private readonly Dictionary<long, Endpoint> _held = [];

        public Endpoint Open() => new(this);

        internal sealed class Endpoint(Locks file) : RegionLocks(writable: true)
        {
            internal override bool ExclusiveNeedsWritableHandle => false;

            internal override RegionLockResult Hold(long offset, bool exclusive, bool wait)
            {
                if (!file._held.TryGetValue(offset, out var holder)) file._held.Add(offset, this);
                else if (!ReferenceEquals(holder, this))
                {
                    Assert.False(wait, "the only thread of the test would wait for itself");
                    return RegionLockResult.Held;
                }
                return RegionLockResult.Ok;
            }

            internal override RegionLockResult HeldByAnother(long offset) =>
                file._held.TryGetValue(offset, out var holder) && !ReferenceEquals(holder, this) ? RegionLockResult.Held : RegionLockResult.Ok;

            internal override void Release(long offset)
            {
                if (file._held.TryGetValue(offset, out var holder) && ReferenceEquals(holder, this)) file._held.Remove(offset);
            }

            public override void Dispose()
            {
                foreach (long offset in file._held.Where(h => ReferenceEquals(h.Value, this)).Select(h => h.Key).ToList()) file._held.Remove(offset);
            }
        }
    }

    /// <summary>What the file held after each statement that may be in it, in their order, and how many of them were promised.</summary>
    private sealed class History
    {
        private SortedDictionary<int, string> _now = [];
        private int _count;

        public List<string> States { get; } = [""];
        public int Promised { get; set; }

        /// <summary>A statement whose answer was no success: it is in the file or it is not, and whoever reads the file next says which.</summary>
        public (string State, SortedDictionary<int, string> Records)? Open { get; private set; }

        public static string Show(IEnumerable<KeyValuePair<int, string>> records) => string.Concat(records.Select(r => $"{r.Key}={r.Value};"));

        public void Do(Unit unit)
        {
            int n = _count++, id = n * 37 % 397;
            bool delete = n % 5 == 4 && _now.Count > 0;
            if (delete) id = _now.Keys.ElementAt(n % _now.Count);
            string text = new((char)('a' + n % 26), 100 + n * 13 % 700);
            var next = new SortedDictionary<int, string>(_now);
            if (delete) next.Remove(id);
            else next[id] = text;
            Open = (Show(next), next);
            var status = delete ? StoreKit.Delete(unit.Store!, id) : StoreKit.Put(unit.Store!, id, text);
            if (status == StoreStatus.Ok) Settle(isThere: true);
        }

        public void Settle(bool isThere)
        {
            if (Open is not { } open) return;
            if (isThere)
            {
                _now = open.Records;
                States.Add(open.State);
            }
            Open = null;
        }

        private static string Difference(string shown, string made)
        {
            HashSet<string> a = [.. shown.Split(';')], b = [.. made.Split(';')];
            return $"only shown: {string.Join(' ', a.Except(b).Select(r => r[..Math.Min(12, r.Length)]))}, only made: {string.Join(' ', b.Except(a).Select(r => r[..Math.Min(12, r.Length)]))}";
        }

        public void IsWhat(PagedFile store, string what)
        {
            string content = StoreKit.Show(store);
            if (Open is { } open && content != States[^1]) Assert.True(content == open.State, $"{what}: neither the state before the refused statement nor after it");
            Settle(isThere: Open is { } o && content == o.State);
            Assert.True(content == States[^1], $"{what}: the store shows another state than the {States.Count - 1} statements made (it is number {States.LastIndexOf(content)}): {Difference(content, States[^1])}");
        }
    }

    private sealed class Unit(MemoryPageMedium medium, Locks locks, string name, Func<bool>? isFull = null)
    {
        private Locks.Endpoint? _regions;

        public MemoryPageMedium.Handle? Handle { get; private set; }
        public PagedFile? Store { get; private set; }
        public string Name => name;

        /// <summary>The checkpoint this run unit began and waits for.</summary>
        public bool Waits { get; set; }

        public StoreStatus Open()
        {
            Handle ??= medium.Open(name);
            _regions ??= locks.Open();
            IPageMedium pages = isFull is null ? Handle : new RefusingPageMedium(Handle, grow: () => isFull() ? new IOException("simulated full medium") : null);
            Assert.True(PagedFile.TryAskWhetherNeverMade(pages, out bool never));
            var status = never
                ? PagedFile.Create(pages, StoreKind.Of(StoreKit.Relative), coherent: true, StoreKit.Orders, out var store, new(6))
                : PagedFile.Open(pages, writable: true, coherent: true, StoreKit.Orders, out store, new(6));
            if (status != StoreStatus.Ok) return status;
            Store = store;
            Store!.Turn = new CheckpointTurn();
            Store.Turn.GoThrough(_regions);
            return status;
        }

        /// <summary>The run unit is gone, by its own end or by its death: the host gives its locks back.</summary>
        public void Leave()
        {
            _regions?.Dispose();
            (_regions, Handle, Store, Waits) = (null, null, null, false);
        }
    }

    /// <summary>How the two of a run meet a fault.</summary>
    public enum Trouble { None, RefusedSync, RefusedWrite, Death }

    /// <summary>Two run units take turns in any order, one of them in the middle of what the other does with the disk; faults meet them anywhere; at the end the power fails.</summary>
    [Theory]
    [InlineData(Trouble.None)]
    [InlineData(Trouble.RefusedSync)]
    [InlineData(Trouble.RefusedWrite)]
    [InlineData(Trouble.Death)]
    public void Whatever_the_others_do_while_one_waits_for_the_disk_nothing_promised_is_lost(Trouble trouble)
    {
        int doneMeanwhile = 0, promisedMeanwhile = 0, faults = 0;
        for (int seed = 0; seed < 120; seed++)
        {
            var random = new Random(seed);
            var medium = new MemoryPageMedium();
            var locks = new Locks();
            var history = new History();
            Unit[] units = [new(medium, locks, "A"), new(medium, locks, "B"), new(medium, locks, "C")];
            string what = $"{trouble}, seed {seed}";
            foreach (var unit in units) Assert.Equal(StoreStatus.Ok, unit.Open());
            int steps = random.Next(60, 260);
            for (int step = 0; step < steps; step++)
            {
                var unit = units[random.Next(units.Length)];
                bool another = units.Any(u => u != unit && u.Waits);
                if (trouble != Trouble.None && step > 20 && random.Next(40) == 0) Arm(unit.Handle!, trouble, random);
                try
                {
                    if (!Step(unit)) Again(unit);
                }
                catch (SimulatedDeath)
                {
                    faults++;
                    EndSoon();
                    unit.Leave();
                    Assert.Equal(StoreStatus.Ok, unit.Open());
                    history.IsWhat(unit.Store!, $"{what}, step {step}, after the death of {unit.Name}");
                }

                // The power fails while the traces of the fault are fresh: a later checkpoint writes over them.
                void EndSoon()
                {
                    if (units.Any(u => u.Waits) && random.Next(3) > 0) steps = Math.Min(steps, step + random.Next(2, 14));
                }

                bool Step(Unit u)
                {
                    if (u.Waits)
                    {
                        // The rest of its last statement: the wait, and the end inside the mutex.
                        if (u.Store!.OwesSync) { u.Store.SyncOwed(); return true; }
                        u.Waits = false;
                        return u.Store.EndOwedCheckpoint() == StoreStatus.Ok;
                    }
                    if (u.Store!.Enter() != StoreStatus.Ok) return false;
                    if (random.Next(4) == 0) history.IsWhat(u.Store, $"{what}, step {step}, {u.Name}");
                    else history.Settle(isThere: history.Open is { } open && StoreKit.Show(u.Store) == open.State);
                    switch (random.Next(14))
                    {
                        case 0:
                            if (u.Store.Sync() != StoreStatus.Ok) return false;
                            history.Promised = history.States.Count - 1;
                            if (another) promisedMeanwhile++;
                            return true;
                        case 1:
                            int before = history.States.Count - 1;
                            int syncs = u.Handle!.SyncsPerformed;
                            if (u.Store.Close() != StoreStatus.Ok) return false;
                            if (u.Handle.SyncsPerformed > syncs) history.Promised = before;
                            u.Leave();
                            return u.Open() == StoreStatus.Ok;
                        default:
                            history.Do(u);
                            if (another) doneMeanwhile++;
                            u.Waits = u.Store.OwesSync;
                            return history.Open is null;
                    }
                }

                void Again(Unit u)
                {
                    faults++;
                    EndSoon();
                    u.Handle?.Heal();
                    u.Leave();
                    Assert.Equal(StoreStatus.Ok, u.Open());
                    history.IsWhat(u.Store!, $"{what}, step {step}, after the refusal to {u.Name}");
                }
            }
            int kept = seed % 4 switch { 0 => 0, 1 => 100, _ => random.Next(20, 95) };
            medium.PowerLoss(_ => random.Next(100) < kept);
            var last = new Unit(medium, new Locks(), "after");
            Assert.Equal(StoreStatus.Ok, last.Open());
            string content = StoreKit.Show(last.Store!);
            Assert.True(history.States.FindIndex(history.Promised, s => s == content) >= 0 || history.Open?.State == content,
                $"{what}: after the power failure the file holds state {history.States.LastIndexOf(content)}, and {history.Promised} were promised");
            last.Store!.Account();
        }
        Assert.True(doneMeanwhile > 300 && promisedMeanwhile > 20, $"{doneMeanwhile} statements and {promisedMeanwhile} syncs while another run unit waited");
        if (trouble != Trouble.None) Assert.True(faults > 50, $"{faults} faults met");
    }

    private static void Arm(MemoryPageMedium.Handle handle, Trouble trouble, Random random)
    {
        if (trouble == Trouble.RefusedSync) handle.FaultAtSync(1, MemoryPageMedium.Fault.Refuse);
        else if (trouble == Trouble.RefusedWrite) handle.FaultAtWrite(random.Next(1, 12), MemoryPageMedium.Fault.Refuse);
        else handle.FaultAtOperation(random.Next(1, 30), random.Next(2) == 0 ? MemoryPageMedium.Fault.Death : MemoryPageMedium.Fault.DeathAfter);
    }

    /// <summary>One run unit makes a checkpoint at a time: while it waits, another whose own is due goes on without one, and a CLOSE keeps its promise by a sync of the log. When the first one is dead the turn
    /// is the next one's.</summary>
    [Fact]
    public void While_one_makes_a_checkpoint_nobody_else_does()
    {
        var medium = new MemoryPageMedium();
        var locks = new Locks();
        Unit a = new(medium, locks, "A"), b = new(medium, locks, "B");
        Assert.Equal(StoreStatus.Ok, a.Open());
        Assert.Equal(StoreStatus.Ok, b.Open());
        int id = 0;
        while (!a.Store!.OwesSync) Assert.Equal(StoreStatus.Ok, StoreKit.Put(a.Store, id++, "of A"));

        for (int i = 0; i < 200; i++, id++)
        {
            Assert.Equal(StoreStatus.Ok, b.Store!.Enter());
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(b.Store, id, "of B"));
            Assert.False(b.Store.OwesSync);
        }
        ulong generation = b.Store!.Meta.Generation;
        Assert.Equal(StoreStatus.Ok, b.Store.Close());
        Assert.Equal(generation, b.Store.Meta.Generation);
        medium.PowerLoss();
        a.Leave();
        b.Leave();

        Assert.Equal(StoreStatus.Ok, b.Open());
        Assert.Equal(id, StoreKit.ReadAll(b.Store!)!.Count);
        Assert.Equal(StoreStatus.Ok, b.Store!.MakeCheckpoint());
        Assert.True(b.Store.Meta.Generation > generation);
    }

    /// <summary>A run unit sleeps while it has the turn to make a checkpoint, and the medium is full, so the log of the others comes to its end. They are refused then and lose nothing. When it wakes, or is dead,
    /// they go on.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void The_others_fill_the_log_while_one_sleeps_over_its_checkpoint(bool wakes)
    {
        var medium = new MemoryPageMedium();
        var locks = new Locks();
        bool full = false;
        Unit a = new(medium, locks, "A", () => full), b = new(medium, locks, "B", () => full);
        Assert.Equal(StoreStatus.Ok, a.Open());
        Assert.Equal(StoreStatus.Ok, b.Open());
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(a.Store!, 1_000, "large", blobPages: 60));
        Assert.Equal(StoreStatus.Ok, a.Store!.MakeCheckpoint());
        Assert.Equal(StoreStatus.Ok, StoreKit.Delete(a.Store, 1_000));
        for (int i = 0; i < 2; i++) Assert.Equal(StoreStatus.Ok, a.Store.MakeCheckpoint());
        int id = 0;
        while (!a.Store.OwesSync) Assert.Equal(StoreStatus.Ok, StoreKit.Put(a.Store, id++, "of A"));
        full = true;

        int syncs = 0;
        while (b.Store!.Enter() == StoreStatus.Ok && b.Store.Sync() == StoreStatus.Ok) Assert.True(++syncs < 50_000, "the log is never full");
        Assert.False(b.Store.IsLost);
        Assert.Equal(StoreStatus.PermanentError, b.Store.MakeCheckpoint());
        Assert.False(b.Store.IsLost);
        Assert.Equal(id, StoreKit.ReadAll(b.Store)!.Count);

        if (wakes)
        {
            a.Store.SyncOwed();
            Assert.Equal(StoreStatus.Ok, a.Store.EndOwedCheckpoint());
        }
        else a.Leave();
        full = false;
        Assert.Equal(StoreStatus.Ok, b.Store.Enter());
        for (int i = 0; i < 400; i++) Assert.Equal(StoreStatus.Ok, StoreKit.Put(b.Store, id++, "of B"));
        Assert.Equal(StoreStatus.Ok, b.Store.MakeCheckpoint());
        b.Store.Account();
        medium.PowerLoss();
        var last = new Unit(medium, new Locks(), "after");
        Assert.Equal(StoreStatus.Ok, last.Open());
        Assert.Equal(id, StoreKit.ReadAll(last.Store!)!.Count);
    }

    /// <summary>What the host can refuse of a checkpoint.</summary>
    public enum Refused { Sync, Meta, EntryBeforeTheMeta }

    /// <summary>A checkpoint whose sync, whose end or whose meta the host refuses: the run unit that began it has lost the store, and the others make theirs, whether or not the program of the first one ever does anything again.</summary>
    [Theory]
    [InlineData(Refused.Sync)]
    [InlineData(Refused.Meta)]
    [InlineData(Refused.EntryBeforeTheMeta)]
    public void A_refused_checkpoint_keeps_nobody_from_the_next_one(Refused refused)
    {
        var medium = new MemoryPageMedium();
        var locks = new Locks();
        Unit a = new(medium, locks, "A"), b = new(medium, locks, "B");
        Assert.Equal(StoreStatus.Ok, a.Open());
        Assert.Equal(StoreStatus.Ok, b.Open());
        int id = 0;
        while (!a.Store!.OwesSync) Assert.Equal(StoreStatus.Ok, StoreKit.Put(a.Store, id++, "of A"));
        if (refused == Refused.Sync) a.Handle!.FaultAtSync(1, MemoryPageMedium.Fault.Refuse);
        a.Store.SyncOwed();
        if (refused == Refused.Meta) a.Handle!.FaultAtWrite(1, MemoryPageMedium.Fault.Refuse);
        if (refused == Refused.EntryBeforeTheMeta) a.Handle!.FaultAtRead(1, MemoryPageMedium.Fault.Refuse);
        Assert.Equal(StoreStatus.PermanentError, a.Store.EndOwedCheckpoint());
        Assert.True(a.Store.IsLost);
Assert.Equal(StoreStatus.PermanentError, a.Store.Enter());

        Assert.Equal(StoreStatus.Ok, b.Store!.Enter());
        ulong generation = b.Store.Meta.Generation;
        Assert.Equal(StoreStatus.Ok, StoreKit.Put(b.Store, id++, "of B"));
        Assert.Equal(StoreStatus.Ok, b.Store.MakeCheckpoint());
        Assert.True(b.Store.Meta.Generation > generation);
        Assert.Equal(StoreStatus.Ok, b.Store.Sync());
        medium.PowerLoss();
        a.Leave();
        b.Leave();
        Assert.Equal(StoreStatus.Ok, b.Open());
        Assert.Equal(id, StoreKit.ReadAll(b.Store!)!.Count);
    }

    /// <summary>Another run unit's sync is refused while one waits for its own, which is then answered well: the host has dropped pages of the checkpoint and says nothing of it. No meta names them, and
    /// nothing promised before is lost.</summary>
    [Fact]
    public void A_sync_refused_to_another_run_unit_meanwhile_takes_the_checkpoint_with_it()
    {
        var medium = new MemoryPageMedium();
        var locks = new Locks();
        Unit a = new(medium, locks, "A"), b = new(medium, locks, "B");
        Assert.Equal(StoreStatus.Ok, a.Open());
        Assert.Equal(StoreStatus.Ok, b.Open());
        int id = 0;
        while (!a.Store!.OwesSync) Assert.Equal(StoreStatus.Ok, StoreKit.Put(a.Store, id++, "of A"));
        ulong generation = a.Store.Meta.Generation;
        Assert.Equal(StoreStatus.Ok, b.Store!.Enter());
        b.Handle!.FaultAtSync(1, MemoryPageMedium.Fault.Refuse);
        Assert.Equal(StoreStatus.PermanentError, b.Store.Sync());
        b.Leave();

        a.Store.SyncOwed();
        Assert.Equal(StoreStatus.Ok, a.Store.EndOwedCheckpoint());
        Assert.Equal(generation, a.Store.Meta.Generation);
        Assert.Equal(id, StoreKit.ReadAll(a.Store)!.Count);
        Assert.Equal(StoreStatus.Ok, a.Store.Sync());
        medium.PowerLoss();
        a.Leave();
        Assert.Equal(StoreStatus.Ok, b.Open());
        Assert.Equal(id, StoreKit.ReadAll(b.Store!)!.Count);
    }
}
