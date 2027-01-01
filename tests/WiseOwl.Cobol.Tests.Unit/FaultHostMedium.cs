// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE FAULT-INJECTING HOST MEDIUM of docs/rearchitecture/DESIGN-runtime-library.md 2.2.2: the
/// <see cref="IHostMedium"/> a run unit's files and their transaction logs are written through, over REAL files,
/// which counts every operation that changes the medium — a create or open of a file it may write, a write, a sync
/// (<see cref="FileStream.Flush(bool)"/> with <c>true</c>), a truncation, a removal, a directory sync, a holder published — and
/// at the n-th one REFUSES it (an <see cref="IOException"/>, the process continues), DIES (the run unit's handles and locks go
/// as a killed process's do, its unsynced writes stay in the operating environment, and nothing it runs afterwards touches the
/// medium) or LOSES POWER (as a death, and then every file keeps only what was synced: its last synced bytes, and its name only
/// when a directory sync made the creation or the removal durable). The model (<c>scripts/models/commit_model.py</c>)
/// holds the protocol over tokens; this re-runs the same rows over bytes, framings and checksums.
/// </summary>
internal sealed class FaultHostMedium : IHostMedium
{
    /// <summary>What happens at the target operation.</summary>
    internal enum Fault { None, Refuse, Die, Power, PowerKeepingData, PowerKeepingSome, RefuseInPart, DieInPart }

    /// <summary>The unit in which the operating system takes a write: a write that is refused in part (<see cref="Fault.RefuseInPart"/>: a full disk) has been taken up to the first border of two.</summary>
    private const int CacheBlock = 4096;

    /// <summary>How many of the <paramref name="count"/> bytes at <paramref name="at"/> are taken of a write that is refused.</summary>
    private int TakenOfTheRefused(long at, int count) => _fault is Fault.RefuseInPart && Fired && _operations == _target ? (int)Math.Min(count, ((at / CacheBlock + 1) * CacheBlock) - at) % count : 0;

    /// <summary>The run unit dies in the next operation (<see cref="Fault.DieInPart"/>). Of a write that goes on behind the end of a block, the part before it is in the file.</summary>
    private bool DiesInPartOfTheNext => _fault is Fault.DieInPart && !Fired && _operations + 1 == _target;

    /// <summary>Which of the writes that were not synced the medium has after <see cref="Fault.PowerKeepingSome"/>: each block of each by a throw of this seed's dice.</summary>
    internal int Seed { get; init; }

    /// <summary>The power fails later, by <see cref="FailPower"/>: whoever comes then finds the machine started anew.</summary>
    internal bool LosesPower { get; init; }

    private bool IsToLosePower => LosesPower || On is not null || _fault is Fault.Power or Fault.PowerKeepingData or Fault.PowerKeepingSome;

    /// <summary>The machine that several run units are on: a loss of power starts it anew, and takes what none of them has made durable. The flow that makes it, and every thread that begins there, is on
    /// it from then on: whoever asks there for the identity of a file gets the machine's own (<see cref="FileNumbers"/>).</summary>
    internal sealed class Machine
    {
        internal Machine() => HostFile.IdentityObserver.Value = Files.Of;

        internal Guid Boot { get; set; } = Guid.NewGuid();

        internal Disk Disk { get; } = new();

        internal FileNumbers Files { get; } = new();
    }

    /// <summary>The identities of a machine's files: the number of a file is its place in the order in which they were met, and it has that by whatever name, wherever it is moved. A COMMIT takes the files
    /// in the order of their identities, and a host gives its numbers as it likes: that of a removed file again, or one before those of older files. By these a run goes the same way whenever it is
    /// repeated, on every host.</summary>
    internal sealed class FileNumbers
    {
        private static long _machines;

        /// <summary>No other machine of the process has this volume, so what the process keeps by identity is not mixed.</summary>
        private readonly ulong _volume = 0x574F_0000_0000_0000 + (ulong)Interlocked.Increment(ref _machines);

        private readonly Dictionary<PhysicalFileIdentity, PhysicalFileIdentity> _numbers = [];
        private ulong _last;

        /// <summary>The identity here of the file that the host knows by <paramref name="ofTheHost"/>.</summary>
        internal PhysicalFileIdentity Of(PhysicalFileIdentity ofTheHost)
        {
            lock (_numbers) return _numbers.TryGetValue(ofTheHost, out var here) ? here : _numbers[ofTheHost] = new(_volume, ++_last);
        }

        /// <summary>A run unit has opened a file. One that <paramref name="isNew"/> gets the next number, also where the host gives it all that a removed one had.</summary>
        internal void Meet(SafeFileHandle handle, bool isNew)
        {
            if (HostFileIdentity.Of(handle) is not { } ofTheHost) return;
            lock (_numbers)
            {
                if (isNew) _numbers.Remove(ofTheHost);
                Of(ofTheHost);
            }
        }
    }

    /// <summary>What the medium holds of the files that somebody has touched, and what only the operating environment's cache has.</summary>
    internal sealed class Disk
    {
        internal Dictionary<string, Durable> Durable { get; } = new(HostFile.PhysicalFileComparer);

        /// <summary>What was written to each file since its last sync: the bytes at an offset, or null for a length.</summary>
        internal Dictionary<string, List<(long At, byte[]? Bytes)>> Unsynced { get; } = new(HostFile.PhysicalFileComparer);

        /// <summary>After a refused sync the operating environment takes what it had for written, though the medium has not: only what was written since goes there with the next sync.</summary>
        internal Dictionary<string, List<(long At, long Length)>> WrittenSinceARefusedSync { get; } = new(HostFile.PhysicalFileComparer);

        /// <summary>Every path that somebody has used, with its number in the order in which they were met.</summary>
        internal Dictionary<string, int> Met { get; } = new(HostFile.PhysicalFileComparer);

        /// <summary>Where a removed file waits whose removal is not durable: a power loss brings back THAT file, with its identity.</summary>
        internal Dictionary<string, (string Waits, byte[] Bytes)> Removed { get; } = new(HostFile.PhysicalFileComparer);

        /// <summary>The path that a file had before it was given this one, where no directory has been made durable since: a power loss gives it the old one again.</summary>
        internal Dictionary<string, string> Moved { get; } = new(HostFile.PhysicalFileComparer);

        /// <summary>The file at <paramref name="path"/> keeps its name from here on, whether its directory is made durable or not.</summary>
        internal void NameIsDurable(string path)
        {
            if (Durable.TryGetValue(path, out var file)) file.Exists = true;
        }
    }

    private readonly Disk _own = new();

    private Disk OnDisk => On?.Disk ?? _own;

    /// <summary>The machine; null for one of its own, whose next run unit is on the production medium or on a medium that loses no power.</summary>
    internal Machine? On { get; init; }

    private readonly Guid _ownBoot = Guid.NewGuid();

    public Guid? BootId => On is { } machine ? machine.Boot : IsToLosePower ? _ownBoot : HostMedium.Production.BootId;

    /// <summary>The files are on a volume of another machine.</summary>
    internal bool IsOnAnotherMachine { get; init; }

    public bool IsKeptByAnotherMachine(string directory) => IsOnAnotherMachine;

    /// <summary>The run unit died at an operation: thrown from that operation and from every one after it, so nothing a dead
    /// run unit's code runs on the way out (a cleanup in a <c>finally</c>) reaches the medium.</summary>
    internal sealed class Death : Exception
    {
        internal Death() : base("the run unit died at a medium operation (the fault-injecting test medium)") { }
    }

    private readonly Fault _fault;
    private readonly int _target;
    private int _operations;
    private bool _dead;
    private readonly List<FileStream> _streams = [];
    private readonly List<SidecarLockFiles.LockFileHolder> _holders = [];

    /// <summary>What the medium holds of one file whatever becomes of the operating environment's cache.</summary>
    internal sealed class Durable
    {
        internal bool Exists;
        internal byte[] Bytes = [];
    }

    internal FaultHostMedium(Fault fault = Fault.None, int target = 0) => (_fault, _target) = (fault, target);

    /// <summary>Run before every counted operation with its log entry (<c>kind name</c>), before the fault is considered: the
    /// seam a case uses to run another run unit's statement at an exact point of this one's (2.2.2.12's interleavings over
    /// bytes), or to REFUSE every operation of a kind for as long as it chooses (an <see cref="IOException"/> it throws is the
    /// medium's refusal: a ROLLBACK refused, and its retry refused again).</summary>
    internal Action<string>? BeforeOperation { get; init; }

    /// <summary>Every handle a connector opens for READING reports that it cannot be positioned (<see cref="Stream.CanSeek"/> false),
    /// as the handle on a FIFO, a pipe or a terminal does: the medium §1985:VII.4.3.4 GR10 says REVERSED does not apply to.</summary>
    internal bool NonSeekableReads { get; init; }

    /// <summary>Run before a handle is opened for a purpose of the runtime's own (<see cref="OpenAuxiliary"/>), for reading too.</summary>
    internal Action? OnAuxiliary { get; init; }

    /// <summary>The operations counted so far.</summary>
    internal int Operations => _operations;

    /// <summary>The operations, of <paramref name="count"/>, at which a sweep over another sweep lets its fault come: all at both ends, and some of the many in the middle, which write one record after
    /// the other.</summary>
    internal static IEnumerable<int> SomeOf(int count) => Enumerable.Range(1, count).Where(n => IsWholeSweep || n <= 12 || n > count - 12 || n % 37 == 0);

    /// <summary>Set in the environment to have the sweeps over two deaths take every case, which is many minutes: for a change of the protocol.</summary>
    private static readonly bool IsWholeSweep = Environment.GetEnvironmentVariable("WISEOWL_COBOL_TEST_WHOLE_SWEEP") is not null;

    /// <summary>Takes about <paramref name="wanted"/> of the <paramref name="all"/> cases of a sweep over two deaths, spread over both.</summary>
    internal static Func<bool> Sample(int all, int wanted)
    {
        int step = IsWholeSweep || all <= wanted ? 1 : (all / wanted) | 1, seen = 0;
        return () => seen++ % step == 0;
    }

    /// <summary>Whether the fault fired.</summary>
    internal bool Fired { get; private set; }

    /// <summary>Run before a lock directory is listed. An OPEN lists the one that is there at each of its attempts, before it looks for the file.</summary>
    internal Action? OnListing { get; init; }

    /// <summary>The lock directory refuses its listing to this process (the host a directory of mode 000 hides it on): every
    /// <see cref="ListNames"/> raises <see cref="UnauthorizedAccessException"/>.</summary>
    internal bool RefusesListing { get; init; }

    /// <summary>Every counted operation, in order: its kind and its file's name.</summary>
    internal List<string> Log { get; } = [];

    /// <summary>Run in the middle of a write of more than one byte, with its log entry and whether the part that is in the file ends at the border of two blocks: there a run unit can die. Else the part
    /// is half of the write, which others may see, but which no death leaves.</summary>
    internal Action<string, bool>? InAWrite { get; init; }

    /// <summary>Run before a stream reads, with <c>read name</c>.</summary>
    internal Action<string>? BeforeARead { get; init; }

    /// <summary>As <see cref="BeforeOperation"/>, for a test that has the medium before it has what is to be asked.</summary>
    internal Action<string>? WhenOperated { get; set; }

    /// <summary>Count one operation on <paramref name="path"/>, and fire the fault when it is the target.</summary>
    internal void Operation(string kind, string path)
    {
        if (_dead) throw new Death();
        BeforeOperation?.Invoke($"{kind} {Path.GetFileName(path)}");
        WhenOperated?.Invoke($"{kind} {Path.GetFileName(path)}");
        _operations++;
        Log.Add($"{kind} {Path.GetFileName(path)}");
        if (Fired || _operations != _target) return;
        Fired = true;
        switch (_fault)
        {
            case Fault.Refuse or Fault.RefuseInPart: throw new IOException($"the test medium refused operation {_operations} ({kind} {Path.GetFileName(path)})");
            case Fault.Die or Fault.DieInPart: Kill(); throw new Death();
            case Fault.Power: Kill(); LosePower(keepData: false); throw new Death();
            case Fault.PowerKeepingData: Kill(); LosePower(keepData: true); throw new Death();
            case Fault.PowerKeepingSome: Kill(); LosePower(keepData: false, Dice(Seed)); throw new Death();
        }
    }

    /// <summary>The run unit's handles and locks go as a killed process's do: every stream closed, every holder's lock dropped
    /// with its name left behind.</summary>
    internal void Kill()
    {
        _dead = true;
        foreach (var holder in _holders) holder.DropAsADeathDoes();
        foreach (var stream in _streams)
        {
            // A death takes every copy of the handle with it. Here a process that another test is starting has one until its exec, and a lock left to the close would outlive the run unit there.
            if (OperatingSystem.IsLinux() && (stream.CanRead || stream.CanWrite))   // open still
            {
                LinuxHostHandle.ReleaseShareMode(stream.SafeFileHandle);
                OfdRegionLocks.Release(stream.SafeFileHandle, 0, length: 0);   // to the end of every file
            }
            stream.Dispose();
        }
        foreach (var column in _columns) column.Dispose();
    }

    /// <summary>The Table 19 column locks established while <see cref="OwnColumnLocks"/> was installed.</summary>
    private readonly List<IDisposable> _columns = [];

    /// <summary>⛔ A KILL ALSO DROPS THE RUN UNIT'S TABLE 19 COLUMN LOCKS, as a death closes their descriptors. The column lock is
    /// not the medium's (<see cref="RunUnitFileLock"/> establishes it through <see cref="IColumnLockHost"/>), so a run unit that
    /// is to die holds its column locks through this medium while the returned scope is installed
    /// (<see cref="RunUnitFileLock.HostObserver"/>, the pattern of <c>ColumnRequestLog</c>) and <see cref="Kill"/> gives them
    /// back. Without it, a host whose column lock is a lock of its own (an open file description's on Linux) kept the dead run
    /// unit's column, and the next run unit's OPEN met it as a live holder's ('61'), which no death leaves behind. A host whose
    /// share mode is the file lock (Windows, under NO OTHER) takes no column, and the stream <see cref="Kill"/> closes is it.</summary>
    internal IDisposable OwnColumnLocks()
    {
        RunUnitFileLock.HostObserver.Value = inner => new OwningHost(inner, this);
        return new ColumnScope();
    }

    private sealed class ColumnScope : IDisposable
    {
        public void Dispose() => RunUnitFileLock.HostObserver.Value = null;
    }

    private sealed class OwningHost(IColumnLockHost inner, FaultHostMedium medium) : IColumnLockHost
    {
        public RunUnitFileLock.Outcome Establish(string hostPath, ExistingSharingColumn own, bool owesWrites,
            IReadOnlyList<ExistingSharingColumn> refused, IDisposable? supersedes, out IDisposable? hold)
        {
            var outcome = inner.Establish(hostPath, own, owesWrites, refused, supersedes, out hold);
            if (hold is not null && !medium._dead) medium._columns.Add(hold);
            return outcome;
        }
    }

    /// <summary>Every file the medium touched keeps only what was synced (the bytes of its last sync; its name only when a
    /// directory sync made it durable) — or, with <paramref name="keepData"/>, the adversarial subset for a write-ahead rule:
    /// every PHYSICAL file keeps everything the operating environment was handed (its cache reached the medium), while the
    /// files in the lock directory keep only what was synced; or, with <paramref name="survives"/>, any part of what was written since: it is asked for each part whether the medium has it.</summary>
    private void LosePower(bool keepData, Func<bool>? survives = null)
    {
        if (On is { } machine) machine.Boot = Guid.NewGuid();
        foreach (var (to, from) in OnDisk.Moved.ToArray())
        {
            if (survives?.Invoke() is true) MoveIsDurable(to, from);   // both names, or neither
            else if (!File.Exists(from) && File.Exists(to)) HardLink.Create(from, to);
        }
        OnDisk.Moved.Clear();
        foreach (var (path, durable) in OnDisk.Durable.OrderBy(d => d.Key, StringComparer.Ordinal))
        {
            if (keepData && !InLockDirectory(path)) continue;
            if (survives is not null)
            {
                if (OnDisk.Unsynced.TryGetValue(path, out var since)) durable.Bytes = WithSomeOf(durable.Bytes, since, survives);
                if (File.Exists(path) != durable.Exists && survives()) durable.Exists = !durable.Exists;
            }
            if (durable.Exists)
            {
                Directory.CreateDirectory(Path.GetDirectoryName(path)!);
                if (OnDisk.Removed.Remove(path, out var aside))
                {
                    File.Move(aside.Waits, path, overwrite: true);
                    durable.Bytes = aside.Bytes;
                }
                File.WriteAllBytes(path, durable.Bytes);
            }
            else if (File.Exists(path)) File.Delete(path);
        }
        OnDisk.Unsynced.Clear();
        OnDisk.WrittenSinceARefusedSync.Clear();
    }

    private void MoveIsDurable(string to, string from)
    {
        OnDisk.Durable[to] = new() { Exists = true, Bytes = OnDisk.Durable[from].Bytes };
        OnDisk.Durable[from].Exists = false;
        if (OnDisk.Removed.Remove(to, out var aside)) File.Delete(aside.Waits);
        OnDisk.Moved.Remove(to);
    }

    private static bool InLockDirectory(string path) =>
        Path.GetFileName(Path.GetDirectoryName(path))?.StartsWith(".wolk-", StringComparison.Ordinal) == true;

    /// <summary>Begin tracking <paramref name="path"/>: what is on the disk now is what the medium holds of it.</summary>
    private void Track(string path)
    {
        if (OnDisk.Durable.ContainsKey(path)) return;
        OnDisk.Met.Add(path, OnDisk.Met.Count);
        bool exists = File.Exists(path);
        OnDisk.Durable[path] = new Durable { Exists = exists, Bytes = exists ? CompilationInputs.ReadShared(path) : [] };
    }

    /// <summary>A sync of <paramref name="path"/>: its <paramref name="bytes"/> now are what the medium holds.</summary>
    internal void Synced(string path, byte[] bytes)
    {
        Track(path);
        if (OnDisk.WrittenSinceARefusedSync.TryGetValue(path, out var written))
        {
            byte[] kept = OnDisk.Durable[path].Bytes;
            Array.Resize(ref kept, bytes.Length);
            foreach (var (at, length) in written)
                if (at < bytes.Length) bytes.AsSpan((int)at, (int)Math.Min(length, bytes.Length - at)).CopyTo(kept.AsSpan((int)at));
            bytes = kept;
        }
        OnDisk.Durable[path].Bytes = bytes;
        OnDisk.Unsynced.Remove(path);
    }

    private void Wrote(string path, long at, byte[]? bytes)
    {
        if (On is null && _fault is not Fault.PowerKeepingSome) return;
        if (!OnDisk.Unsynced.TryGetValue(path, out var since)) OnDisk.Unsynced[path] = since = [];
        since.Add((at, bytes));
    }

    /// <summary>The smallest unit that a medium writes whole or not at all.</summary>
    private const int Block = 512;

    /// <summary>What the medium has of <paramref name="kept"/> and the writes <paramref name="since"/>. The host writes a block as it stands in its cache, so a write that has arrived brings with it what
    /// was written to that block before.</summary>
    private static byte[] WithSomeOf(byte[] kept, List<(long At, byte[]? Bytes)> since, Func<bool> survives)
    {
        var inCache = new Dictionary<long, List<(long At, byte[] Bytes)>>();
        foreach (var (at, bytes) in since)
        {
            if (bytes is null)
            {
                if (!survives()) continue;
                Array.Resize(ref kept, (int)at);
                foreach (long block in inCache.Keys.Where(b => b >= at / Block).ToArray()) inCache.Remove(block);
                continue;
            }
            for (int from = 0, to; from < bytes.Length; from = to)
            {
                long block = (at + from) / Block;
                to = (int)Math.Min(bytes.Length, (block + 1) * Block - at);
                if (!inCache.TryGetValue(block, out var waiting)) inCache[block] = waiting = [];
                waiting.Add((at + from, bytes[from..to]));
                if (!survives()) continue;
                foreach (var (place, written) in waiting)
                {
                    if (kept.Length < place + written.Length) Array.Resize(ref kept, (int)place + written.Length);
                    written.CopyTo(kept.AsSpan((int)place));
                }
                waiting.Clear();
            }
        }
        return kept;
    }

    private void SyncRefused(string path) => OnDisk.WrittenSinceARefusedSync[path] = [];

    private void Written(string path, long at, ReadOnlySpan<byte> bytes)
    {
        long length = bytes.Length;
        if (On is not null || _fault is Fault.PowerKeepingSome) Wrote(path, at, bytes.ToArray());
        if (OnDisk.WrittenSinceARefusedSync.TryGetValue(path, out var written)) written.Add((at, length));
    }

    /// <summary>Another program appends to the file at <paramref name="path"/>. It is no operation of this run unit, and nobody makes it durable.</summary>
    internal void AnotherAppends(string path, byte[] bytes)
    {
        if (_dead) throw new Death();
        Track(path);
        using var file = HostStream.Open(path, FileMode.Append, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete, bufferSize: 1, FileOptions.None);
        long at = file.Position;
        file.Write(bytes);
        file.Flush();
        Written(path, at, bytes);
    }

    /// <summary>The power fails now, whatever the fault was. <paramref name="survives"/>: whether the medium has the next part of what was not synced; null: it has nothing of that.</summary>
    internal void FailPower(Func<bool>? survives = null)
    {
        Kill();
        LosePower(keepData: false, survives);
    }

    private static Func<bool> Dice(int seed)
    {
        var dice = new Random(seed);
        return () => dice.Next(2) == 0;
    }

    /// <summary>The path of the file that a symbolic link at <paramref name="path"/> leads to, which may not be there: the medium has one file, whatever names lead to it.</summary>
    internal static string EndOf(string path) =>
        new FileInfo(path) is { LinkTarget: not null } link ? link.ResolveLinkTarget(returnFinalTarget: true)!.FullName : path;

    private FileStream Open(string kind, string path, FileMode mode, FileAccess access, FileShare share, FileOptions options)
    {
        path = EndOf(path);
        Track(path);
        if (access != FileAccess.Read) Operation(kind, path);
        else if (_dead) throw new Death();
        bool isNew = !File.Exists(path);
        var stream = FaultFileStream.Open(this, path, mode, access, share, options);
        On?.Files.Meet(stream.SafeFileHandle, isNew);
        _streams.Add(stream);
        return stream;
    }

    public FileStream OpenConnectorStream(string hostPath, FileMode mode, FileAccess access, FileShare share, FileOptions options) =>
        Open("open", hostPath, mode, access, share, options);

    public Stream OpenConnectorWriteStream(string hostPath, FileMode mode, FileAccess access, FileShare share) =>
        HostFile.WriteStreamOf(mode, share, (hostMode, options) => Open("open", hostPath, hostMode, access, share, options));

    public FileStream OpenAuxiliary(string hostPath, FileMode mode, FileAccess access)
    {
        OnAuxiliary?.Invoke();
        return Open("aux", hostPath, mode, access, FileShare.ReadWrite, FileOptions.None);
    }

    public FileStream OpenRerunDevice(string hostPath) =>
        Open("rerun", hostPath, FileMode.Append, FileAccess.Write, FileShare.ReadWrite, FileOptions.None);

    public FileStream OpenMessageDevice(string hostPath, FileMode mode) =>
        Open("device", hostPath, mode, FileAccess.Write, FileShare.ReadWrite, FileOptions.WriteThrough);

    public FileStream OpenTransient(string path, FileMode mode, FileAccess access) =>
        Open("transient", path, mode, access, FileShare.ReadWrite | FileShare.Delete, FileOptions.None);

    public FileStream CreateHeldFile(string directory, string name) =>
        SidecarLockFiles.CreateHeldFile(directory, name, path => Open("log", path, FileMode.CreateNew, FileAccess.ReadWrite, HostFile.HeldFileShare, FileOptions.None));

    public HostFile.LockFileState TakeHeldFile(string path, out FileStream? log)
    {
        if (_dead) throw new Death();
        return HostFile.TakeHeldFile(path, (p, access) => Open("takelog", p, FileMode.Open, access, HostFile.HeldFileShare, FileOptions.None), out log);
    }

    /// <summary>One thread, so that an operation's number is the same in every run.</summary>
    public bool AllowsSeveralThreads => false;

    public void DeleteFile(string hostPath)
    {
        Track(hostPath);
        Operation("delete", hostPath);
        if (IsToLosePower && OnDisk.Durable[hostPath].Exists && !OnDisk.Removed.ContainsKey(hostPath) && File.Exists(hostPath))
        {
            string waits = Path.Combine(Path.GetTempPath(), $"wo-removed-{Guid.NewGuid():N}");
            File.Move(hostPath, waits);
            OnDisk.Removed[hostPath] = (waits, OnDisk.Durable[hostPath].Bytes);
            OnDisk.Durable[hostPath].Bytes = [];   // a file that is made there later has nothing of this one
        }
        else File.Delete(hostPath);
    }

    /// <summary>What the other path had stays aside by a second name until the move is durable, and the move is one step: a host gives the birth of a file that has just lost its name to the next one
    /// of that name.</summary>
    public void MoveFile(string from, string to)
    {
        Track(from);
        Track(to);
        Operation("move", to);
        if (IsToLosePower)
        {
            if (OnDisk.Durable[to].Exists && !OnDisk.Removed.ContainsKey(to) && File.Exists(to))
            {
                string waits = Path.Combine(Path.GetTempPath(), $"wo-removed-{Guid.NewGuid():N}");
                HardLink.Create(waits, to);
                OnDisk.Removed[to] = (waits, OnDisk.Durable[to].Bytes);
            }
            OnDisk.Moved[to] = from;
        }
        HostMedium.Production.MoveFile(from, to);
    }

    public void SyncDirectory(string directory)
    {
        Operation("syncdir", directory);
        foreach (var (to, from) in OnDisk.Moved.ToArray())
            if (HostFile.PhysicalFileComparer.Equals(Path.GetDirectoryName(to), directory))
            {
                MoveIsDurable(to, from);
                OnDisk.Durable[from].Exists = true;   // the other directory has the old name until it is durable too: after a power loss a copy waits there
            }
        foreach (var (path, durable) in OnDisk.Durable)
            if (HostFile.PhysicalFileComparer.Equals(Path.GetDirectoryName(path), directory))
            {
                durable.Exists = File.Exists(path);
                if (OnDisk.Removed.Remove(path, out var aside)) File.Delete(aside.Waits);
            }
    }

    public IReadOnlyList<string> ListNames(string directory, string prefix)
    {
        if (_dead) throw new Death();
        OnListing?.Invoke();
        if (RefusesListing) throw new UnauthorizedAccessException($"the test medium refuses the listing of {directory}");
        var names = HostMedium.Production.ListNames(directory, prefix);
        // Some names are random, and a run that is to repeat itself meets them in the order in which they were made.
        return On is null || names.Count < 2 ? names : [.. names.OrderBy(n => OnDisk.Met.GetValueOrDefault(Path.Combine(directory, n), int.MaxValue)).ThenBy(static n => n, StringComparer.Ordinal)];
    }

    public RegionLockResult PublishHolder(string directory, string name, out SidecarLockFiles.LockFileHolder? holder)
    {
        string path = Path.Combine(directory, name);
        Track(path);
        Operation("publish", path);
        var result = HostMedium.Production.PublishHolder(directory, name, out holder);
        if (holder is not null) _holders.Add(holder);
        return result;
    }

    public HostFile.LockFileState ProbeHolder(string path)
    {
        if (_dead) throw new Death();
        return HostMedium.Production.ProbeHolder(path);
    }

    public void RetireName(string path)
    {
        Track(path);
        Operation("retire", path);
        HostMedium.Production.RetireName(path);
    }

    public void RetireDirectory(string directory)
    {
        if (_dead) throw new Death();
        HostMedium.Production.RetireDirectory(directory);
    }

    /// <summary>The runtime's own stream, whose every write, sync and truncation is one of the medium's operations.</summary>
    private sealed class FaultFileStream : HostStream
    {
        private readonly FaultHostMedium _medium;
        private readonly string _path;

        private FaultFileStream(FaultHostMedium medium, string path, FileMode mode, FileAccess access, FileShare share, FileOptions options)
            : base(path, mode, access, share, bufferSize: 1, options) => (_medium, _path) = (medium, path);

        private FaultFileStream(FaultHostMedium medium, string path, SafeFileHandle handle, string full, FileAccess access)
            : base(handle, full, access, bufferSize: 1) => (_medium, _path) = (medium, path);

        internal static FaultFileStream Open(FaultHostMedium medium, string path, FileMode mode, FileAccess access, FileShare share, FileOptions options) =>
            Open(path, mode, access, share, options, () => new FaultFileStream(medium, path, mode, access, share, options),
                (handle, full) => new FaultFileStream(medium, path, handle, full, access));

        /// <summary>Set while an overridden member runs, so the base's own calls to another overridden member count once.</summary>
        private bool _inside;

        public override bool CanSeek => base.CanSeek && !(_medium.NonSeekableReads && !CanWrite);

        private void Count(string kind)
        {
            if (!_inside) _medium.Operation(kind, _path);
        }

        /// <summary>The run unit is to die in this write, when a part of it is in the file.</summary>
        private void TakeAPart(ReadOnlySpan<byte> buffer)
        {
            if (_inside || !_medium.DiesInPartOfTheNext) return;
            long toTheBlocksEnd = CacheBlock - Position % CacheBlock;
            if (buffer.Length <= toTheBlocksEnd) return;
            _inside = true;
            try { base.Write(buffer[..(int)toTheBlocksEnd]); }
            finally { _inside = false; }
        }

        public override void Write(byte[] buffer, int offset, int count)
        {
            TakeAPart(buffer.AsSpan(offset, count));
            Count("write");
            bool outer = !_inside;
            _inside = true;
            long at = CanSeek ? Position : 0;
            try
            {
                int first = outer ? StopInTheMiddle(buffer.AsSpan(offset, count)) : 0;
                base.Write(buffer, offset + first, count - first);
            }
            finally { if (outer) _inside = false; }
            if (outer) _medium.Written(_path, at, buffer.AsSpan(offset, count));
        }

        public override void Write(ReadOnlySpan<byte> buffer)
        {
            TakeAPart(buffer);
            try { Count("write"); }
            catch (IOException) when (!_inside && _medium.TakenOfTheRefused(Position, buffer.Length) is > 0 and var taken)
            {
                _inside = true;
                long from = Position;
                try { base.Write(buffer[..taken]); }
                finally { _inside = false; }
                _medium.Written(_path, from, buffer[..taken]);
                throw;
            }
            bool outer = !_inside;
            _inside = true;
            long at = CanSeek ? Position : 0;
            try { base.Write(buffer[(outer ? StopInTheMiddle(buffer) : 0)..]); }
            finally { if (outer) _inside = false; }
            if (outer) _medium.Written(_path, at, buffer);
        }

        /// <summary>Write the first part of <paramref name="buffer"/> where somebody is to act in the middle of a write. Returns how many bytes that is.</summary>
        private int StopInTheMiddle(ReadOnlySpan<byte> buffer)
        {
            if (_medium.InAWrite is not { } act || buffer.Length < 2) return 0;
            long toTheBlocksEnd = CanSeek ? CacheBlock - Position % CacheBlock : long.MaxValue;
            bool isAtTheBorder = toTheBlocksEnd < buffer.Length;
            int part = isAtTheBorder ? (int)toTheBlocksEnd : buffer.Length / 2;
            base.Write(buffer[..part]);
            base.Flush(false);
            act($"write {System.IO.Path.GetFileName(_path)}", isAtTheBorder);
            return part;
        }

        public override int Read(byte[] buffer, int offset, int count)
        {
            if (!_inside) _medium.BeforeARead?.Invoke($"read {System.IO.Path.GetFileName(_path)}");
            return base.Read(buffer, offset, count);
        }

        public override void WriteByte(byte value) => Write([value], 0, 1);

        public override void Flush(bool flushToDisk)
        {
            if (!flushToDisk) { base.Flush(false); return; }
            try { Count("sync"); }
            catch (IOException)
            {
                _medium.SyncRefused(_path);
                throw;
            }
            base.Flush(false);   // what a power loss leaves is the medium's to say, so nothing waits for the disk
            _medium.Synced(_path, Contents());
        }

        /// <summary>The file's bytes as this handle reads them (the file may be held with a share mode that refuses any other
        /// reader); a write-only handle cannot read, and its file keeps what it held when the medium first met it.</summary>
        private byte[] Contents()
        {
            if (!CanRead) return [];
            long position = Position;
            var bytes = new byte[Length];
            Position = 0;
            ReadExactly(bytes);
            Position = position;
            return bytes;
        }

        public override void SetLength(long value)
        {
            Count("setlength");
            base.SetLength(value);
            _medium.Wrote(_path, value, null);
        }
    }
}
