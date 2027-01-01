// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>A process death injected by <see cref="MemoryPageMedium"/>: the run unit stops at that instant, keeping every
/// write it handed over (2.2.1.16: "a process death keeps every write handed to the operating environment, in order").
/// No production code catches it — it is not an <see cref="IOException"/> — so the store's memory dies with it.</summary>
internal sealed class SimulatedDeath : Exception
{
    public SimulatedDeath() : base("simulated process death") { }
}

/// <summary>One write the medium received.</summary>
internal sealed record MediumWrite(long Seq, string Unit, uint Page, ulong Generation, PageKind Kind)
{
    /// <summary>Whether a sync after it made it durable.</summary>
    public bool Synced { get; set; }
}

/// <summary>One sync: every write up to <see cref="UpToSeq"/> is durable.</summary>
internal sealed record MediumSync(long UpToSeq, string Unit);

/// <summary>⛔ THE DETERMINISTIC FAULT-INJECTING PAGE MEDIUM of docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.12:
/// an in-memory page array that logs every write and sync, and can LOSE every unsynced write or any
/// chosen subset of them (a power loss), KEEP them (a process death: nothing to do), TEAR one named page, or SERVE AN
/// OLDER VERSION of one named page (a lost write over a reused page). Each run unit reaches it through its own
/// <see cref="Handle"/>, whose fault plan kills or refuses that run unit at its n-th write, sync or truncation (an
/// OPERATION) or at its n-th read — so two run units interleave at every step deterministically, on every host, with no
/// VM.</summary>
internal sealed class MemoryPageMedium
{
    private sealed class PageVersions
    {
        /// <summary>Every version the page was written as, oldest first; the last is what a read serves.</summary>
        public readonly List<(byte[] Bytes, long Seq)> Versions = [];

        /// <summary>The newest version a sync made durable (-1: none; the page reads as zeros after a power loss).</summary>
        public int Durable = -1;
    }

    private readonly Dictionary<uint, PageVersions> _pages = [];
    private readonly List<MediumWrite> _writes = [];
    private readonly List<MediumSync> _syncs = [];
    private long _length;   // in BYTES: a previous file need not be a whole number of pages
    private long _durableLength;
    private readonly List<(long Seq, long Length)> _given = [];
    private long _seq;

    /// <summary>Every write, in order.</summary>
    public IReadOnlyList<MediumWrite> Writes => _writes;

    /// <summary>Every sync, in order.</summary>
    public IReadOnlyList<MediumSync> Syncs => _syncs;

    /// <summary>The medium's length in bytes.</summary>
    public long Length => _length;

    /// <summary>The medium's whole content: <see cref="Length"/> bytes, as a read of every page serves them.</summary>
    public byte[] Contents()
    {
        var bytes = new byte[_length];
        for (long offset = 0; offset < _length; offset += PageHeader.PageSize)
        {
            var page = Snapshot((uint)(offset / PageHeader.PageSize));
            page.AsSpan(0, (int)Math.Min(PageHeader.PageSize, _length - offset)).CopyTo(bytes.AsSpan((int)offset));
        }
        return bytes;
    }

    /// <summary>A medium holding exactly <paramref name="content"/>, durable — a previous file of ANY length, a whole
    /// number of pages or not (a format-5 whole store, a foreign file), for <c>OPEN OUTPUT</c> to create over.</summary>
    public static MemoryPageMedium Holding(byte[] content)
    {
        var medium = new MemoryPageMedium();
        for (int offset = 0; offset < content.Length; offset += PageHeader.PageSize)
        {
            var page = new byte[PageHeader.PageSize];
            content.AsSpan(offset, Math.Min(PageHeader.PageSize, content.Length - offset)).CopyTo(page);
            medium.Apply("previous", (uint)(offset / PageHeader.PageSize), page);
        }
        medium._length = content.Length;
        medium.SyncAll("previous", medium._seq, medium._length);
        return medium;
    }

    /// <summary>A run unit's handle onto the medium.</summary>
    public Handle Open(string unit) => new(this, unit);

    /// <summary>The bytes a read of <paramref name="page"/> serves now.</summary>
    public byte[] Snapshot(uint page)
    {
        var bytes = new byte[PageHeader.PageSize];
        if (_pages.TryGetValue(page, out var v) && v.Versions.Count > 0) v.Versions[^1].Bytes.CopyTo(bytes, 0);
        return bytes;
    }

    /// <summary>The bytes <paramref name="page"/> held just after write <paramref name="seq"/> (zeros before its first
    /// surviving write) — what an auditor reconstructs to ask which pages the slots referenced at an instant.</summary>
    public byte[] SnapshotAt(uint page, long seq)
    {
        var bytes = new byte[PageHeader.PageSize];
        if (_pages.TryGetValue(page, out var v))
            for (int i = v.Versions.Count - 1; i >= 0; i--)
                if (v.Versions[i].Seq <= seq)
                {
                    v.Versions[i].Bytes.CopyTo(bytes, 0);
                    break;
                }
        return bytes;
    }

    /// <summary>The sequence number of the newest write so far.</summary>
    public long LastSeq => _seq;

    /// <summary>A POWER LOSS: every write no sync made durable is lost, except those <paramref name="keep"/> keeps (an
    /// unordered subset, 2.2.1.16's power-loss variant). With no predicate, every unsynced write is lost.</summary>
    public void PowerLoss(Func<MediumWrite, bool>? keep = null)
    {
        var kept = _writes.Where(w => !w.Synced && keep is not null && keep(w)).Select(w => w.Seq).ToHashSet();
        foreach (var (_, v) in _pages)
        {
            var survivors = new List<(byte[] Bytes, long Seq)>();
            for (int i = 0; i < v.Versions.Count; i++)
                if (i <= v.Durable || kept.Contains(v.Versions[i].Seq)) survivors.Add(v.Versions[i]);
            v.Versions.Clear();
            v.Versions.AddRange(survivors);
            v.Durable = v.Versions.Count - 1;
        }
        // The length a sync made durable, or past it the end of an unsynced write the loss kept, or a length that was given before such a write: a host journals the length of a
        // file and writes no page of it before.
        long keptLength = _writes.Where(w => kept.Contains(w.Seq) && _pages.ContainsKey(w.Page))
            .Select(w => ((long)w.Page + 1) * PageHeader.PageSize).DefaultIfEmpty(0).Max();
        long given = kept.Count == 0 ? 0 : _given.Where(g => g.Seq < kept.Max()).Select(g => g.Length).DefaultIfEmpty(0).Max();
        _length = Math.Max(Math.Max(_durableLength, keptLength), given);
        _given.Clear();
        _durableLength = _length;
        foreach (var w in _writes) w.Synced = true;   // what survived is now simply the medium's content
    }

    /// <summary>TEAR <paramref name="page"/>: its second half reverts to the previous version (or zeros), as a write
    /// interrupted half-way leaves it; the checksum does not hold.</summary>
    public void Tear(uint page)
    {
        var v = _pages[page];
        var torn = (byte[])v.Versions[^1].Bytes.Clone();
        var older = v.Versions.Count > 1 ? v.Versions[^2].Bytes : new byte[PageHeader.PageSize];
        Array.Copy(older, PageHeader.PageSize / 2, torn, PageHeader.PageSize / 2, PageHeader.PageSize / 2);
        if (torn.AsSpan().SequenceEqual(v.Versions[^1].Bytes)) torn[PageHeader.PageSize - 1] ^= 0xFF;
        v.Versions[^1] = (torn, v.Versions[^1].Seq);
    }

    /// <summary>SERVE AN OLDER VERSION of <paramref name="page"/>: its newest write is lost (a lost write over a reused
    /// page), so a read serves the version before it — whole, with its own checksum, and an older generation.</summary>
    public void ServeOlder(uint page)
    {
        var v = _pages[page];
        v.Versions.RemoveAt(v.Versions.Count - 1);
        v.Durable = Math.Min(v.Durable, v.Versions.Count - 1);
    }

    /// <summary>Write a page's raw bytes past every planned fault: a test composing a state the
    /// design names (a page 2 carrying a claim with <c>committing</c> set, say).</summary>
    public void Poke(uint page, byte[] bytes) => Apply("poke", page, bytes);

    private void Apply(string unit, uint page, ReadOnlySpan<byte> source)
    {
        var bytes = source[..PageHeader.PageSize].ToArray();
        long seq = ++_seq;
        if (!_pages.TryGetValue(page, out var v)) _pages[page] = v = new PageVersions();
        v.Versions.Add((bytes, seq));
        _length = Math.Max(_length, ((long)page + 1) * PageHeader.PageSize);
        _writes.Add(new MediumWrite(seq, unit, page, BinaryPrimitives.ReadUInt64LittleEndian(bytes.AsSpan(8)), (PageKind)bytes[0]));
    }

    /// <summary>A stretch of bytes as a reader sees it now; zeros past the end.</summary>
    private void ReadBytes(long offset, Span<byte> destination)
    {
        while (destination.Length > 0)
        {
            int at = (int)(offset % PageHeader.PageSize), share = Math.Min(destination.Length, PageHeader.PageSize - at);
            if (_pages.TryGetValue((uint)(offset / PageHeader.PageSize), out var v) && v.Versions.Count > 0) v.Versions[^1].Bytes.AsSpan(at, share).CopyTo(destination);
            else destination[..share].Clear();
            offset += share;
            destination = destination[share..];
        }
    }

    /// <summary>Change a stretch of bytes: a new version of each page it lies in, as the medium writes whole pages.</summary>
    private void ApplyBytes(string unit, long offset, ReadOnlySpan<byte> source, bool throughView)
    {
        while (source.Length > 0)
        {
            uint page = (uint)(offset / PageHeader.PageSize);
            int at = (int)(offset % PageHeader.PageSize), share = Math.Min(source.Length, PageHeader.PageSize - at);
            var bytes = Snapshot(page);
            source[..share].CopyTo(bytes.AsSpan(at));
            Apply(unit, page, bytes);
            if (throughView) _unflushed.Add(_seq);
            offset += share;
            source = source[share..];
        }
    }

    /// <summary>The writes made through a view that was not flushed since.</summary>
    private readonly HashSet<long> _unflushed = [];

    /// <summary>The processes that had views are gone. What they stored and did not flush is the host's, and the next sync of the file, whoever asks for it, covers it as it covers a write.</summary>
    public void ViewsAreGone() => _unflushed.Clear();

    private void FlushViews(long offset, int length)
    {
        uint first = (uint)(offset / PageHeader.PageSize), end = (uint)((offset + length + PageHeader.PageSize - 1) / PageHeader.PageSize);
        foreach (var w in _writes)
            if (!w.Synced && w.Page >= first && w.Page < end) _unflushed.Remove(w.Seq);
    }

    /// <summary>What was written up to <paramref name="upTo"/>, when the file was <paramref name="length"/> bytes long, is durable.</summary>
    private void SyncAll(string unit, long upTo, long length)
    {
        foreach (var v in _pages.Values)
            for (int i = v.Versions.Count - 1; i > v.Durable; i--)
                if (v.Versions[i].Seq <= upTo && !_unflushed.Contains(v.Versions[i].Seq)) v.Durable = i;
        foreach (var w in _writes) w.Synced |= w.Seq <= upTo && !_unflushed.Contains(w.Seq);
        _durableLength = length;
        _syncs.Add(new MediumSync(upTo, unit));
    }

    /// <summary>What a fault does when it fires.</summary>
    public enum Fault
    {
        /// <summary>The run unit dies at the operation: <see cref="SimulatedDeath"/>, the operation not performed.</summary>
        Death,

        /// <summary>The medium refuses the operation (a full medium, a revoked handle, a failed sync):
        /// <see cref="IOException"/>, the operation not performed.</summary>
        Refuse,

        /// <summary>The run unit dies just AFTER the operation was performed.</summary>
        DeathAfter,

        /// <summary>The host refuses the operation because the FILE cannot grow further (<c>EFBIG</c>,
        /// <c>ERROR_FILE_TOO_LARGE</c>): <see cref="MediumSizeLimitException"/>, the operation not performed.</summary>
        SizeLimit,
    }

    /// <summary>One run unit's handle: an <see cref="IPageMedium"/> with a fault plan.</summary>
    public sealed class Handle(MemoryPageMedium medium, string unit) : IPageMedium
    {
        private int _writeCountdown = -1;
        private Fault _writeFault;
        private int _syncCountdown = -1;
        private Fault _syncFault;
        private int _opCountdown = -1;
        private Fault _opFault;
        private int _readCountdown = -1;
        private Fault _readFault;
        private bool _dead;
        private bool _refuseAll;

        /// <summary>The run unit's name in the logs.</summary>
        public string Unit => unit;

        /// <summary>Every operation this handle performed, in order: <c>W&lt;page&gt;</c> for a write, <c>S</c> for a sync,
        /// <c>T&lt;bytes&gt;</c> for a truncation. Reads are not operations (a death at a read is a death before the next
        /// operation); they have their own count and fault plan.</summary>
        public List<string> Operations { get; } = [];

        /// <summary>Fire <paramref name="fault"/> at this handle's <paramref name="nth"/> operation — write, sync or
        /// truncation — from now (1 = the next): the loop that kills or refuses a path at every point of it.</summary>
        public void FaultAtOperation(int nth, Fault fault) => (_opCountdown, _opFault) = (nth, fault);

        /// <summary>The writes this handle performed.</summary>
        public int WritesPerformed { get; private set; }

        /// <summary>The syncs this handle performed.</summary>
        public int SyncsPerformed { get; private set; }

        /// <summary>The reads this handle performed.</summary>
        public int ReadsPerformed { get; private set; }

        /// <summary>The bytes those reads asked for.</summary>
        public long BytesRead { get; private set; }

        /// <summary>Fire <paramref name="fault"/> at this handle's <paramref name="nth"/> READ from now (1 = the next): the
        /// loop that refuses every read of a path (a refused read is '30', never a verdict on the page).</summary>
        public void FaultAtRead(int nth, Fault fault) => (_readCountdown, _readFault) = (nth, fault);

        /// <summary>Fire <paramref name="fault"/> at this handle's <paramref name="nth"/> write from now (1 = the next).</summary>
        public void FaultAtWrite(int nth, Fault fault) => (_writeCountdown, _writeFault) = (nth, fault);

        /// <summary>Fire <paramref name="fault"/> at this handle's <paramref name="nth"/> sync from now (1 = the next).</summary>
        public void FaultAtSync(int nth, Fault fault) => (_syncCountdown, _syncFault) = (nth, fault);

        /// <summary>Refuse every write, sync and truncation from now until <see cref="Heal"/>: a full medium.</summary>
        public void RefuseEverything() => _refuseAll = true;

        /// <summary>Clear the fault plan.</summary>
        public void Heal() => (_writeCountdown, _syncCountdown, _opCountdown, _readCountdown, _storeCountdown, _refuseAll) = (-1, -1, -1, -1, -1, false);

        /// <inheritdoc/>
        public long Length => medium._length;

        /// <inheritdoc/>
        public void Read(uint page, Span<byte> destination)
        {
            ThrowIfDead();
            bool dieAfter = Fire(ref _readCountdown, _readFault);
            medium.Snapshot(page).CopyTo(destination);
            ReadsPerformed++;
            BytesRead += PageHeader.PageSize;
            if (dieAfter) Die();
        }

        /// <inheritdoc/>
        public void Write(uint page, ReadOnlySpan<byte> source)
        {
            ThrowIfDead();
            if (_refuseAll) throw new IOException("simulated full medium");
            bool dieAfter = Fire(ref _writeCountdown, _writeFault) | Fire(ref _opCountdown, _opFault);
            medium.Apply(unit, page, source);
            WritesPerformed++;
            Operations.Add($"W{page}");
            if (dieAfter) Die();
        }

        /// <inheritdoc/>
        public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => PageWiseMedium.WriteRun(this, first, pages);

        /// <inheritdoc/>
        public void ReadAt(long offset, Span<byte> destination)
        {
            ThrowIfDead();
            bool dieAfter = Fire(ref _readCountdown, _readFault);
            medium.ReadBytes(offset, destination);
            ReadsPerformed++;
            BytesRead += destination.Length;
            if (dieAfter) Die();
        }

        /// <inheritdoc/>
        public void WriteAt(long offset, ReadOnlySpan<byte> source)
        {
            ThrowIfDead();
            if (_refuseAll) throw new IOException("simulated full medium");
            bool dieAfter = Fire(ref _writeCountdown, _writeFault) | Fire(ref _opCountdown, _opFault);
            medium.ApplyBytes(unit, offset, source, throughView: false);
            LogWritesPerformed++;
            Operations.Add($"L{offset}+{source.Length}");
            if (dieAfter) Die();
        }

        /// <summary>The stretches of the log this handle wrote.</summary>
        public int LogWritesPerformed { get; private set; }

        /// <summary>The records this handle stored through a view.</summary>
        public int StoresPerformed { get; private set; }

        /// <summary>Whether the log can be mapped.</summary>
        public bool Maps { get; set; }

        /// <summary>The views this handle made.</summary>
        public int ViewsMade { get; private set; }

        /// <summary>The views this handle made that were not given back.</summary>
        public int ViewsOut { get; private set; }

        /// <inheritdoc/>
        public void Allocate(long length)
        {
            ThrowIfDead();
            if (_refuseAll) throw new IOException("simulated full medium");
            bool dieAfter = Fire(ref _opCountdown, _opFault);
            medium._length = Math.Max(medium._length, length);
            medium._given.Add((medium._seq, medium._length));
            Operations.Add($"A{length}");
            if (dieAfter) Die();
        }

        /// <inheritdoc/>
        public ILogView? Map(long offset, int length, int? storedFrom)
        {
            ThrowIfDead();
            if (!Maps) return null;
            ViewsOut++;
            ViewsMade++;
            return new View(this, offset, length);
        }

        /// <summary>A view: a store through it is in the medium at once and is no operation of the host, but the next sync does not cover it before it is flushed
        /// (what <c>FlushFileBuffers</c> leaves out). A death can meet it half way.</summary>
        private sealed class View(Handle handle, long offset, int length) : ILogView
        {
            public void Write(int at, ReadOnlySpan<byte> source)
            {
                handle.ThrowIfDead();
                Assert.InRange(at + source.Length, 0, length);
                bool dieAfter = handle.Fire(ref handle._storeCountdown, handle._storeFault);
                handle.StoresPerformed++;
                handle.Medium.ApplyBytes(handle.Unit, offset + at, source, throughView: true);
                if (dieAfter) handle.Die();
            }

            public void Read(int at, Span<byte> destination) => handle.Medium.ReadBytes(offset + at, destination);

            public void Flush() => handle.Medium.FlushViews(offset, length);

            public void Dispose() => handle.ViewsOut--;
        }

        /// <summary>The medium itself, past every fault.</summary>
        public MemoryPageMedium Medium => medium;

        private int _storeCountdown = -1;
        private Fault _storeFault;

        /// <summary>Fire <paramref name="fault"/> at this handle's <paramref name="nth"/> store through a view from now.</summary>
        public void FaultAtStore(int nth, Fault fault) => (_storeCountdown, _storeFault) = (nth, fault);

        /// <inheritdoc/>
        public void Sync()
        {
            ThrowIfDead();
            if (_refuseAll) throw new IOException("simulated failed sync");
            bool dieAfter = Fire(ref _syncCountdown, _syncFault) | Fire(ref _opCountdown, _opFault);
            medium.SyncAll(unit, medium._seq, medium._length);
            SyncsPerformed++;
            Operations.Add("S");
            if (dieAfter) Die();
        }

        /// <summary>Whether a sync that is begun waits for <see cref="Answer"/>; one that is waited for does not.</summary>
        public bool HoldSyncs { get; set; }

        private (TaskCompletionSource Source, long UpTo, long Length, Action? Before)? _held;

        /// <summary>Whether a sync that was begun waits for its answer.</summary>
        public bool IsHoldingSync => _held is not null;

        /// <inheritdoc/>
        public Task BeginSync(Action? before)
        {
            if (!HoldSyncs)
            {
                before?.Invoke();
                Sync();
                return Task.CompletedTask;
            }
            ThrowIfDead();
            if (_held is not null) throw new InvalidOperationException("a second sync was begun before the first was answered");
            _held = (new TaskCompletionSource(), medium._seq, medium._length, before);
            return _held.Value.Source.Task;
        }

        /// <summary>Answer the sync held back: what had been written when it began is durable, or the host <paramref name="refused"/>, keeps none of it and shows it all the same.</summary>
        public void Answer(bool refused = false)
        {
            var (source, upTo, length, before) = _held ?? throw new InvalidOperationException("no sync is held back");
            _held = null;
            if (before is not null)
            {
                // Where the waiting is done, so as late as can be: the statements since then went on without it.
                try { before(); }
                catch (IOException refusal)
                {
                    source.SetException(refusal);
                    return;
                }
                (upTo, length) = (medium._seq, medium._length);
            }
            if (refused)
            {
                source.SetException(new IOException("simulated failed sync"));
                return;
            }
            medium.SyncAll(unit, upTo, length);
            SyncsPerformed++;
            Operations.Add("S");
            source.SetResult();
        }

        /// <inheritdoc/>
        /// <remarks>The bytes cut off are gone from every version: a page wholly past the new length is dropped, and the
        /// tail of the one it ends inside reads as zeros from then on, as a file system zero-fills a later extension.</remarks>
        public void SetLength(long bytes)
        {
            ThrowIfDead();
            if (_refuseAll) throw new IOException("simulated refused truncation");
            bool dieAfter = Fire(ref _opCountdown, _opFault);
            medium._length = bytes;
            foreach (var p in medium._pages.Keys.Where(p => (long)p * PageHeader.PageSize >= bytes).ToList()) medium._pages.Remove(p);
            int tail = (int)(bytes % PageHeader.PageSize);
            if (tail > 0 && medium._pages.TryGetValue((uint)(bytes / PageHeader.PageSize), out var cut))
                foreach (var (version, _) in cut.Versions) version.AsSpan(tail).Clear();
            Operations.Add($"T{bytes}");
            if (dieAfter) Die();
        }

        /// <summary>Count down a fault; throw for a death or a refusal BEFORE the operation, answer true for a death
        /// AFTER it. Each planned fault fires once.</summary>
        private bool Fire(ref int countdown, Fault fault)
        {
            if (countdown < 0) return false;
            if (--countdown > 0) return false;
            switch (fault)
            {
                case Fault.Death:
                    countdown = -1;
                    Die();
                    return false;
                case Fault.Refuse:
                    countdown = -1;
                    throw new IOException("simulated medium refusal");
                case Fault.SizeLimit:
                    countdown = -1;
                    throw new MediumSizeLimitException("simulated file size limit");
                case Fault.DeathAfter:
                    countdown = -1;
                    return true;
                default:
                    throw new InvalidOperationException(fault.ToString());
            }
        }

        private void Die()
        {
            _dead = true;
            throw new SimulatedDeath();
        }

        private void ThrowIfDead()
        {
            if (_dead) throw new SimulatedDeath();
        }
    }
}
