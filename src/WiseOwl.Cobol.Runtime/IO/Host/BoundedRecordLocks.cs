// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The endpoint of a host that walks the locks of a file at each request (<see cref="IRegionLockHost.HoldCost"/>), in front of that host's own endpoint. A
/// transaction holds the lock of every record it reads (§2023:9.1.16), so on such a host its n-th request costs n steps. Here the host never holds more than
/// <see cref="MostHostHolds"/> entries for the records of one endpoint; the locks beyond them are in the endpoint's LOCK LOG, and a request costs the
/// same whether a thousand records are locked or a million.
/// <para><b>The log</b> is a file of 8-byte entries in the lock directory (<see cref="SidecarLockFiles"/>), written by one endpoint and read by all: the byte that
/// stands for a record (<see cref="HostRegionLocks.RecordLockByte"/>) when its lock is taken, its negative when it is given back. The locks in it are held for as
/// long as the holder file of the same name lives, so those of a run unit that is killed end with it, as its host locks do. The name is random and
/// never used again. An asker keeps what it has read of each log and reads on from there, so it reads each entry once.</para>
/// <para><b>Taking a lock is publish, then test</b>, in both places: a host hold is taken and the logs are asked, or an entry is appended and the host
/// byte and the other logs are asked, and a lock that meets another's is given back. So two endpoints never both believe they hold a record. Two that ask at the
/// same instant can both be refused, which the keyed organizations exclude (a statement that locks holds the store mutex) and a sequential file does not reach (the
/// locks of consecutive records are one host entry).</para>
/// <para><b>The question costs one host request while nobody has a log</b>: an endpoint with a log holds <see cref="HostRegionLocks.LockLogByte"/> shared, from
/// before its first entry until its last lock is given back.</para>
/// <para>The host's own endpoint answers <see cref="RegionLocks.HeldByAnother"/> for other holders alone, also about a byte it holds itself, as Linux and the lock
/// files do.</para>
/// <para>Bytes that stand for no record pass through. Every lock stays with the host where the other run units could not find a log: a directory this process
/// may not write, and a physical file that has a name in another directory too.</para>
/// </summary>
internal sealed class BoundedRecordLocks : RegionLocks
{
    /// <summary>The most entries the host holds for the records locked through one endpoint. Fewer would open a log for a short transaction; more would make
    /// each request walk longer.</summary>
    internal const int MostHostHolds = 256;

    /// <summary>The names of a log: <c>locks-&lt;id&gt;.live</c>, held while it is in force, and <c>locks-&lt;id&gt;.log</c>, its entries.</summary>
    private const string Prefix = "locks-", HolderSuffix = ".live", LogSuffix = ".log";

    /// <summary>How often an asker lists the logs again when one is announced and none is there.</summary>
    private const int Listings = 3;

    private readonly RegionLocks _host;
    private readonly bool _adjacentAreOne;
    private readonly string _hostPath;
    private readonly string? _directory;
    private readonly Lock _gate = new();

    /// <summary>The records' bytes the host holds for this endpoint, and how many entries they are to it.</summary>
    private readonly HashSet<long> _hostHolds = [];
    private int _hostEntries;

    /// <summary>The records' bytes this endpoint's log holds.</summary>
    private readonly HashSet<long> _logged = [];
    private Log? _log;
    private bool _logRefused;

    /// <summary>What this endpoint has read of the other endpoints' logs, by the holder's name.</summary>
    private readonly Dictionary<string, ReadLog> _others = new(StringComparer.Ordinal);

    /// <summary>The bounded endpoint in front of <paramref name="host"/>, for the physical file at <paramref name="hostPath"/>;
    /// <paramref name="adjacentAreOne"/> when the host keeps adjacent bytes of one holder as one entry.</summary>
    internal BoundedRecordLocks(RegionLocks host, string hostPath, bool adjacentAreOne) : base(host.Writable)
    {
        _host = host;
        _adjacentAreOne = adjacentAreOne;
        _hostPath = hostPath;
        try { _directory = SidecarLockFiles.LockDirectoryOf(hostPath); }
        catch (Exception e) when (e is ArgumentException or PathTooLongException or NotSupportedException) { return; }
        RetireDeadLogs();
    }

    /// <summary>A witness's count of the entries that are read of other endpoints' logs on this flow.</summary>
    internal static readonly AsyncLocal<Action<int>?> EntriesRead = new();

    /// <summary>Whether the endpoint this one stands in front of is a <typeparamref name="T"/>.</summary>
    internal bool HostIs<T>() where T : RegionLocks => _host is T;

    /// <summary>How many entries the host holds for the records of this endpoint.</summary>
    internal int HostEntries { get { lock (_gate) return _hostEntries; } }

    internal override bool ExclusiveNeedsWritableHandle => _host.ExclusiveNeedsWritableHandle;

    internal override RegionLockResult Hold(long offset, bool exclusive, bool wait)
    {
        if (!HostRegionLocks.IsRecordLockByte(offset)) return _host.Hold(offset, exclusive, wait);
        for (int pause = 1; ; pause = Math.Min(2 * pause, 64))
        {
            var taken = TryHold(offset, exclusive);
            if (taken != RegionLockResult.Held || !wait) return taken;
            Thread.Sleep(pause);
        }
    }

    private RegionLockResult TryHold(long offset, bool exclusive)
    {
        lock (_gate)
        {
            if (_logged.Contains(offset)) return RegionLockResult.Ok;
            if (_hostHolds.Contains(offset)) return _host.Hold(offset, exclusive, wait: false);
            if (_hostEntries + EntriesOf(offset) > MostHostHolds && OwnLog() is { } log && Append(log, offset))
            {
                _logged.Add(offset);
                if (_host.HeldByAnother(offset) != RegionLockResult.Held && !LoggedByAnother(offset)) return RegionLockResult.Ok;
                GiveBackEntry(offset);
                return RegionLockResult.Held;
            }
            var taken = _host.Hold(offset, exclusive, wait: false);
            if (taken != RegionLockResult.Ok) return taken;
            if (LoggedByAnother(offset))
            {
                _host.Release(offset);
                return RegionLockResult.Held;
            }
            _hostEntries += EntriesOf(offset);
            _hostHolds.Add(offset);
            return RegionLockResult.Ok;
        }
    }

    /// <summary>What the host's hold of <paramref name="offset"/>, which <see cref="_hostHolds"/> does not list, adds to its entries: one; none beside a byte that is
    /// held; one less when it closes the gap between two. Giving it back takes the same number away.</summary>
    private int EntriesOf(long offset) =>
        !_adjacentAreOne ? 1 : 1 - (_hostHolds.Contains(offset - 1) ? 1 : 0) - (_hostHolds.Contains(offset + 1) ? 1 : 0);

    internal override RegionLockResult HeldByAnother(long offset)
    {
        var held = _host.HeldByAnother(offset);
        if (held == RegionLockResult.Held || !HostRegionLocks.IsRecordLockByte(offset)) return held;
        lock (_gate) return LoggedByAnother(offset) ? RegionLockResult.Held : held;
    }

    internal override void Release(long offset)
    {
        if (!HostRegionLocks.IsRecordLockByte(offset))
        {
            _host.Release(offset);
            return;
        }
        lock (_gate)
        {
            if (_hostHolds.Remove(offset))
            {
                _hostEntries -= EntriesOf(offset);
                _host.Release(offset);
            }
            else if (!GiveBackEntry(offset)) return;
            if (_hostHolds.Count == 0 && _logged.Count == 0) EndLog();   // the transaction's last lock
        }
    }

    public override void Dispose()
    {
        lock (_gate)
        {
            EndLog();
            _logged.Clear();
            _hostHolds.Clear();
            _hostEntries = 0;
            foreach (var other in _others.Values) other.Dispose();
            _others.Clear();
            _logRefused = true;
        }
        _host.Dispose();
    }

    // ── The endpoint's own log ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The endpoint's log: its holder, which says that it is in force, and the file of its entries.</summary>
    private sealed class Log(SidecarLockFiles.LockFileHolder holder, FileStream entries, string path)
    {
        internal SidecarLockFiles.LockFileHolder Holder { get; } = holder;

        internal FileStream Entries { get; } = entries;

        internal string Path { get; } = path;

        /// <summary>Where the next entry goes.</summary>
        internal long End { get; set; }
    }

    /// <summary>The endpoint's log, begun at the first lock the host is not to hold; null where none can be kept.</summary>
    private Log? OwnLog()
    {
        if (_log is not null || _logRefused || _directory is null) return _log;
        SidecarLockFiles.LockFileHolder? holder = null;
        FileStream? entries = null;
        string path = "";
        try
        {
            if (!HostFileIdentity.HasAnotherName(_hostPath)
                && SidecarLockFiles.Publish(_directory, id => Prefix + id.ToString("N") + HolderSuffix, out holder) == RegionLockResult.Ok)
            {
                path = Path.Combine(_directory, LogOf(holder!.Name));
                entries = HostFile.OpenTransient(path, FileMode.CreateNew, FileAccess.ReadWrite);
                if (_host.Hold(HostRegionLocks.LockLogByte, exclusive: false, wait: true) == RegionLockResult.Ok)
                    return _log = new Log(holder, entries, path);
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        _logRefused = true;   // the host keeps every lock
        if (entries is not null) SidecarLockFiles.Abandon(entries, path);
        holder?.Dispose();
        return null;
    }

    private static bool Append(Log log, long entry)
    {
        try { RandomAccess.Write(log.Entries.SafeFileHandle, MemoryMarshal.AsBytes(new ReadOnlySpan<long>(in entry)), log.End); }
        catch (Exception e) when (e is IOException || HostFaultClassifier.IsRefusalOfAnotherType(e)) { return false; }
        log.End += sizeof(long);
        return true;
    }

    /// <summary>Give back a lock the log holds; false when it holds none. An entry the medium refuses leaves the record locked to the other run units until the
    /// log ends, with the last lock of the transaction.</summary>
    private bool GiveBackEntry(long offset)
    {
        if (!_logged.Remove(offset)) return false;
        Append(_log!, -offset);
        return true;
    }

    /// <summary>End the log: the byte that announces it first, then the entries, then the holder.</summary>
    private void EndLog()
    {
        if (_log is not { } log) return;
        _log = null;
        _host.Release(HostRegionLocks.LockLogByte);
        SidecarLockFiles.Abandon(log.Entries, log.Path);
        log.Holder.Dispose();
    }

    /// <summary>Remove the logs of run units that were killed.</summary>
    private void RetireDeadLogs()
    {
        try
        {
            var holders = HoldersOfLogs();
            if (holders.Count == 0) return;
            foreach (string holder in holders)
                if (HostFile.ProbeLockFile(Path.Combine(_directory!, holder)) == HostFile.LockFileState.Dead) Retire(holder);
            SidecarLockFiles.RetireDirectory(_directory!);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // they stay, and hold nothing
    }

    private void Retire(string holder)
    {
        SidecarLockFiles.Retire(Path.Combine(_directory!, LogOf(holder)));
        SidecarLockFiles.Retire(Path.Combine(_directory!, holder));
    }

    private static string LogOf(string holder) => holder[..^HolderSuffix.Length] + LogSuffix;

    private List<string> HoldersOfLogs() =>
        [.. HostMedium.Production.ListNames(_directory!, Prefix).Where(n => n.EndsWith(HolderSuffix, StringComparison.Ordinal))];

    // ── The other endpoints' logs ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>Another endpoint's log, as far as it was read.</summary>
    private sealed class ReadLog(FileStream entries) : IDisposable
    {
        private readonly HashSet<long> _held = [];
        private long _read;

        /// <summary>Read on to the end of the log, and answer whether it holds <paramref name="offset"/>.</summary>
        internal bool Holds(long offset)
        {
            Span<long> block = stackalloc long[512];
            while (true)
            {
                int whole = RandomAccess.Read(entries.SafeFileHandle, MemoryMarshal.AsBytes(block), _read) / sizeof(long);
                EntriesRead.Value?.Invoke(whole);
                foreach (long entry in block[..whole])
                    if (entry > 0) _held.Add(entry);
                    else _held.Remove(-entry);
                _read += whole * sizeof(long);
                if (whole < block.Length) return _held.Contains(offset);
            }
        }

        public void Dispose() => entries.Dispose();
    }

    /// <summary>Whether another endpoint's log that is in force holds <paramref name="offset"/>. A log this process may not read, or cannot find although one is
    /// announced (the file was reached by the name of another directory), holds every record: a refusal, never a silent grant.</summary>
    private bool LoggedByAnother(long offset)
    {
        if (_directory is null) return LogAnnounced();
        try
        {
            for (int listing = 0; listing < Listings; listing++)
            {
                if (!LogAnnounced()) return false;
                var holders = HoldersOfLogs();
                if (_log is { } own) holders.Remove(own.Holder.Name);
                foreach (string ended in _others.Keys.Except(holders, StringComparer.Ordinal).ToList())
                {
                    _others[ended].Dispose();
                    _others.Remove(ended);
                }
                foreach (string holder in holders)
                    if (Holds(holder, offset)) return true;
                if (holders.Count > 0) return false;
            }
            return LogAnnounced();
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return true; }
    }

    private bool LogAnnounced() => _host.HeldByAnother(HostRegionLocks.LockLogByte) == RegionLockResult.Held;

    /// <summary>Whether the log of <paramref name="holder"/> holds <paramref name="offset"/> and is in force; one whose run unit was killed is removed.</summary>
    private bool Holds(string holder, long offset)
    {
        if (!_others.TryGetValue(holder, out var log))
        {
            try { log = new ReadLog(HostFile.OpenTransient(Path.Combine(_directory!, LogOf(holder)), FileMode.Open, FileAccess.Read)); }
            catch (IOException e) when (HostFaultClassifier.IsRemoved(e)) { return false; }   // it is being begun or ended, and holds nothing
            _others.Add(holder, log);
        }
        if (!log.Holds(offset)) return false;
        switch (HostFile.ProbeLockFile(Path.Combine(_directory!, holder)))
        {
            case HostFile.LockFileState.Dead:
                Retire(holder);
                return false;
            case HostFile.LockFileState.Gone: return false;
            default: return true;
        }
    }
}
