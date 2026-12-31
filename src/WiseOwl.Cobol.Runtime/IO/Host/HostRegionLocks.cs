// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The map of every byte a run unit publishes about a physical FILE, and the choice of host that carries them.
/// The endpoint is <see cref="RegionLocks"/>; this class is the byte map
/// (<see cref="StoreMutexByte"/>, <see cref="LockPresenceByte"/>, <see cref="RecordLockByte"/>) and the one choice of
/// host, made once from facts of the process:
/// <list type="bullet">
/// <item><b>Linux (x86-64, arm64)</b>, open-file-description locks (<see cref="OfdRegionLocks"/>):
/// classic <c>fcntl</c> locks and <c>FileStream.Lock</c> are keyed on the process and dropped when any descriptor
/// it holds on the file closes.</item>
/// <item><b>Windows</b>, <c>LockFileEx</c>/<c>UnlockFileEx</c>, which are per-handle. They are mandatory for the
/// bytes they cover, which is harmless here because every byte this class names lies at 2^62 or beyond, far past the
/// end of the largest file the keyed store's format can describe, 2^44 bytes (<see cref="Store.PagedFile.FormatPages"/> pages of 4 096 bytes).
/// </item>
/// <item><b>Everywhere else</b> (macOS above all), a lock file per holder beside the physical file
/// (<see cref="SidecarRegionLocks"/>): a byte offset cannot be locked there without a native call
/// whose ABI differs on Apple's arm64, but a held file can be named for the byte, the mode and the holder. The record
/// locks and the store mutex bind across run units on every host this runtime runs on.</item>
/// </list>
/// </summary>
internal static class HostRegionLocks
{
    // ── The region map: every byte a run unit publishes about a physical file ──────────────────────────────

    /// <summary>The first byte of the lock region. The five Table 19 column bytes of <see cref="OfdColumnLockHost"/>
    /// (<see cref="RunUnitFileLock.WireNumber"/>) occupy [<see cref="RegionBase"/>, <see cref="RegionBase"/> + 5).</summary>
    internal const long RegionBase = 1L << 62;

    /// <summary>The keyed store's cross-run-unit mutex: held exclusively by a connector for the length of one
    /// statement on a store another run unit may write, and for every load and persist of the store, so no run
    /// unit reads a store another is half-way through rewriting and a statement's lock check, operation and lock
    /// action are one step to every other run unit.</summary>
    internal const long StoreMutexByte = RegionBase + 0x100;

    /// <summary>The turn to make a checkpoint of a keyed store that several run units change (<c>CheckpointTurn</c>): held exclusively from its first page to its meta, in between without
    /// <see cref="StoreMutexByte"/>.</summary>
    internal const long CheckpointByte = RegionBase + 0x10A;

    /// <summary>Take the store mutex through <paramref name="endpoint"/>, waiting for another run unit's statement: exclusive
    /// through a writable handle, shared through an <c>OPEN INPUT</c> connector's read-only one (a reader never changes the
    /// store, and Linux refuses an exclusive lock through a read-only descriptor; <see cref="RegionLocks.Hold"/>). It answers
    /// the host's whole answer, so each client reads what it owes: <see cref="RegionLockResult.Ok"/> means the mutex is held
    /// and the caller releases it; a keyed connector reads anything else as no protection against another run unit's writer
    /// but the file lock (<see cref="RegionLockResult.Unavailable"/>: the host cannot carry the lock, docs/conformance DOC-A.1-75), and the
    /// message control system (<c>McsStore</c>) reads <see cref="RegionLockResult.Unavailable"/> as status 92, since its store has no file lock
    /// to fall back on. The one way the mutex is taken.</summary>
    internal static RegionLockResult HoldStoreMutex(RegionLocks endpoint) =>
        endpoint.Hold(StoreMutexByte, exclusive: endpoint.Writable, wait: true);

    /// <summary>The one store-mutex hold around a body that is not a record statement (an OPEN's adoption or creation, a
    /// CLOSE's promotion, a COMMIT or a ROLLBACK, a kept handle given back) through <paramref name="endpoint"/>
    /// (<see cref="HoldStoreMutex"/>), released whatever the body does; a null endpoint (a NO OTHER connector, which has
    /// nobody to exclude, or a kept handle given back early) runs the body without it. A live connector and the state a
    /// CLOSE under commit control kept both come here, so the two arms never disagree on the mutex's rule.</summary>
    internal static T InStoreMutex<T>(RegionLocks? endpoint, Func<T> body)
    {
        var holder = endpoint is not null && HoldStoreMutex(endpoint) == RegionLockResult.Ok ? endpoint : null;
        try { return body(); }
        finally { holder?.Release(StoreMutexByte); }
    }

    /// <summary>"Some connector of this run unit holds a record lock on this file": held shared by every endpoint
    /// that has published at least one record lock, for as long as it holds one. A run unit that wants to know
    /// whether any other run unit may hold a record lock asks this one byte (<see cref="RegionLocks.HeldByAnother"/>)
    /// before it pays for a record identity and a record byte, so the common case, a shared file nobody has locked
    /// anything in, costs one host question per statement.</summary>
    internal const long LockPresenceByte = RegionBase + 0x101;

    /// <summary>A sequential file's entry mutex (<see cref="EntryMutex"/>): held exclusively for a change under a file lock that admits another writer, for
    /// a writable OPEN's entry step and the host open, creation or capture that follows it, a DELETE FILE, a transaction's first change, a capture and a
    /// rollback, and shared for a READ's one record, so that no other transaction begins on the file between a lock test and the header it decides, and a
    /// dead transaction is settled by one run unit at a time. It is a byte of the mutex's own lock file and not of the physical file, which may not exist (a
    /// creation's first change precedes the file, a DELETE FILE removes it).</summary>
    internal const long EntryMutexByte = RegionBase + 0x102;

    /// <summary>"A change is waiting for the entry mutex": held exclusively, on the mutex's lock file, by a request that found
    /// <see cref="EntryMutexByte"/> held, until it has it (<see cref="EntryMutex"/>).</summary>
    internal const long EntryTurnByte = RegionBase + 0x106;

    /// <summary>"An endpoint of the entry mutex has its lock file open": held shared, on that file, for the endpoint's life, and exclusively by the last one while
    /// it takes the file away (<see cref="EntryMutex"/>).</summary>
    internal const long EntryUseByte = RegionBase + 0x107;

    /// <summary>"A connector has unsent records": held shared, on the entry mutex's lock file, from the WRITE that leaves the first record in a connector's empty
    /// input-output areas until they are sent (<see cref="EntryMutex"/>).</summary>
    internal const long EntryUnsentByte = RegionBase + 0x108;

    /// <summary>"A connector is adding at the end of this file": held exclusively, on the sequential file itself, from the look for its end to the end of the write
    /// (<see cref="SharedAppendStream"/>), and while a ROLLBACK restores the file and cuts it (<see cref="FileJournal"/>). It is a byte of the file and not of the entry
    /// mutex's lock file, so it is there where the lock directory cannot be made.</summary>
    internal const long AppendByte = RegionBase + 0x109;

    /// <summary>The endpoint of <see cref="AppendByte"/> on <paramref name="file"/>'s own handle. Null where there is nothing to lock: a device or a pipe has no end that two writers
    /// could both find, and a host without byte locks carries the other bytes in lock files, so there a statement that can make no lock file has no lock at all
    /// (docs/conformance DOC-A.1-75).</summary>
    internal static RegionLocks? OpenTheEnd(FileStream file, bool writable)
    {
        var host = Forced.Value ?? HostOfThisProcess;
        return HasClaims(file) ? host.Open(file.SafeFileHandle, file.Name, writable) : null;
    }

    /// <summary>Whether the end of <paramref name="file"/> has the bytes of this map: <see cref="AppendByte"/> and the claims (<see cref="EndClaim"/>). See <see cref="OpenTheEnd"/>.</summary>
    internal static bool HasClaims(FileStream file) =>
        !ReferenceEquals(Forced.Value ?? HostOfThisProcess, SidecarRegionLocks.Host) && file.SafeFileHandle.Type == FileHandleType.RegularFile;

    /// <summary>Hold <see cref="AppendByte"/>, asked for by <paramref name="ask"/>, which does not wait, through <paramref name="end"/>, an endpoint of <see cref="OpenTheEnd"/>.
    /// It is never waited for in the host: another program may lock the whole file (a backup, a <c>lockf</c>), and so this byte with it, for as long as it likes. A byte that
    /// is held is asked for again after a pause while a connector holds it, which it does for the length of one write. It is another program's lock when it covers a byte that no
    /// connector takes as well (<see cref="IsLockedWhole"/>).</summary>
    /// <param name="end">The endpoint.</param>
    /// <param name="ask">Asks for the byte, without waiting.</param>
    /// <param name="isPatient">Whether to give another program's lock a bounded time to go (null: no time).</param>
    /// <param name="isEnding">Whether the process is being ended, so that a connector's hold has a bounded time too (null: it is not).</param>
    /// <returns><see cref="RegionLockResult.Ok"/>: held. <see cref="RegionLockResult.Unavailable"/>: the host has no such lock here.
    /// <see cref="RegionLockResult.Held"/>: another program's lock, or the time is over.</returns>
    internal static RegionLockResult HoldTheEnd(RegionLocks end, Func<RegionLockResult> ask, Func<bool>? isPatient = null, Func<bool>? isEnding = null)
    {
        for (int tries = 1, bounded = 0; ; tries++)
        {
            var answer = ask();
            if (answer != RegionLockResult.Held) return answer;
            bool isForeign = IsLockedWhole(end);
            if (isForeign && isPatient?.Invoke() != true) return answer;
            if (isForeign || isEnding?.Invoke() == true)
            {
                if (++bounded >= SidecarLockFiles.PublishAttempts) return answer;
                SidecarLockFiles.PauseBeforeRetry(bounded);
            }
            else SidecarLockFiles.PauseBeforeRetry(Math.Min(tries, LongestPauseForAWrite));
        }
    }

    /// <summary>The retry whose pause is the longest one while a connector writes (<see cref="SidecarLockFiles.RetryPauseCeiling"/>).</summary>
    private const int LongestPauseForAWrite = 4;

    /// <summary>Whether a lock of another program covers the file behind <paramref name="endpoint"/>, the bytes of this map with it: it covers a byte that no connector takes. The
    /// byte is chosen at random from a range that nothing else uses, because Windows answers the question by taking the byte, and two that asked for one byte would each
    /// find the other.</summary>
    internal static bool IsLockedWhole(RegionLocks endpoint) =>
        endpoint.HeldByAnother(UnusedRangeStart + Random.Shared.NextInt64(ColumnRangeWidth)) == RegionLockResult.Held;

    /// <summary>"A run unit has this message store open": held shared by every open
    /// message control system session of the run unit's host for the session's life. Held
    /// through the endpoint on <c>mcs.store</c> like <see cref="StoreMutexByte"/>; no keyed store takes it.</summary>
    internal const long McsPresenceByte = RegionBase + 0x103;

    /// <summary>"A requestor is activating this server name": held exclusively, waiting, by the requestor of the 2023
    /// facility that starts a server, through <see cref="Open"/> on the regular file <c>start/&lt;N&gt;.lock</c> of the socket directory, from before its
    /// second enumeration until its server has connected to the notify socket, so two requestors racing to activate one name launch it once. It never
    /// relies on a <c>FileShare.None</c> open, which on Unix is a <c>flock</c> .NET drops when the file system refuses it.</summary>
    internal const long McsStartByte = RegionBase + 0x104;

    /// <summary>"This endpoint keeps the locks of some records in a log": held shared by an endpoint of a host that walks its locks, for as long as
    /// it has a log (<see cref="BoundedRecordLocks"/>).</summary>
    internal const long LockLogByte = RegionBase + 0x105;

    /// <summary>The first byte of the record-lock region; a record's byte is <see cref="RecordLockByte"/>.</summary>
    private const long RecordRegionBase = RegionBase + (1L << 60);

    /// <summary>The record-lock region's width: 2^60 bytes, so the region ends at 2^62 + 2^61, inside a signed
    /// 64-bit file offset.</summary>
    private const long RecordRegionMask = (1L << 60) - 1;

    /// <summary>The byte that stands for a RECORD across run units, §2023:9.1.16's record identity (an RRN, a prime
    /// key value, a sequential ordinal: <c>FileConnector.LastReadRecordId</c>), placed in the record region.
    /// <para><b>Consecutive numbers have consecutive bytes.</b> The digits an identity ends with, <see cref="NumberDigits"/> at most, are a number
    /// that is the byte's place in a block, and the rest of the identity chooses the block. A transaction holds the lock of every record it reads (§2023:9.1.16), and
    /// Linux walks the list of a file's locks at every request but keeps adjacent locks of one holder as one entry, so the records a sequential READ has passed
    /// are one entry. Records that lie apart are bounded by <see cref="BoundedRecordLocks"/>.</para>
    /// <para><b>The block is a hash</b> because a prime key may be any length, and it must be the same in every process, which
    /// <see cref="string.GetHashCode()"/> is not: SHA-256 of the rest's UTF-16 code units and the count of the digits. An identity with no such digits is hashed whole
    /// into the upper half of the region (59 bits); the blocks are the lower half (39 bits, each of 2^20 bytes). Two distinct records of one file share a byte with
    /// probability 2^-59 per pair, or 2^-39 when both end with the same digits, and the only consequence would be an over-cautious '51' across run units
    /// (never a missed one). Within a run unit the identity is compared exactly (<see cref="RecordLockTable"/>).</para></summary>
    internal static long RecordLockByte(string recordId)
    {
        int digits = 0;
        long number = 0;
        for (long unit = 1; digits < Math.Min(NumberDigits, recordId.Length) && char.IsAsciiDigit(recordId[^(digits + 1)]); digits++, unit *= 10)
            number += (recordId[^(digits + 1)] - '0') * unit;
        Span<byte> digest = stackalloc byte[SHA256.HashSizeInBytes];
        string block = string.Concat(recordId.AsSpan(0, recordId.Length - digits), [(char)digits]);
        SHA256.HashData(MemoryMarshal.AsBytes(block.AsSpan()), digest);
        long hashed = BitConverter.ToInt64(digest) & (RecordRegionMask >> 1);
        return RecordRegionBase + (digits == 0 ? hashed | RecordRegionMask / 2 + 1 : hashed >> NumberBits << NumberBits | number);
    }

    /// <summary>How many digits at the end of a record's identity are the place in its block, and the bits that hold every number of them.</summary>
    private const int NumberDigits = 6, NumberBits = 20;

    /// <summary>Whether <paramref name="offset"/> is a byte of the record-lock region (<see cref="RecordLockByte"/>'s range):
    /// the one statement of the region's bounds outside its own constants, for a host that treats record bytes apart.</summary>
    internal static bool IsRecordLockByte(long offset) => offset >= RecordRegionBase && offset <= RecordRegionBase + RecordRegionMask;

    /// <summary>The first byte of the transaction-liveness region:
    /// 2^62 + 2^61, past the record region's end.</summary>
    private const long LivenessRegionBase = RegionBase + (1L << 61);

    /// <summary>The byte that says the owner of a <paramref name="unit"/> is alive: a keyed store's transaction or, on
    /// <c>mcs.store</c>, a message control run unit (<c>PartialReceives</c>); the two kinds of file never share a physical file. One byte per
    /// id, <c>2^62 + 2^61 + (id mod 2^60)</c>, held exclusively through the owner's writable handle for the
    /// life of the transaction or of the session. The owner's endpoint unlocks it explicitly when it gives the handle back
    /// (<see cref="RegionLocks.Dispose"/>, never left to the handle's close), and the operating environment
    /// releases it with the handle when the owner dies (the lock-file host deletes a dead holder's file), so "is this
    /// transaction's owner alive" is one test of one byte, by the same
    /// primitive the record locks use. A transaction's own locks are not here: they are its HOLDINGS, pages of the file,
    /// which must outlive the handle.</summary>
    internal static long OwnerLivenessByte(ulong unit) =>
        LivenessRegionBase + (long)(unit & (ulong)RecordRegionMask);

    /// <summary>The first byte of the Windows Table 19 column region (<see cref="HandleColumnLockHost"/>):
    /// 2^62 + 2^61 + 2^60, past the transaction-liveness region's end. Linux publishes a column as the one byte at
    /// <see cref="RegionBase"/> + its wire number (<see cref="OfdColumnLockHost"/>); a Windows column is a RANGE, because
    /// <c>LockFileEx</c> locks are per handle and a holder must be able to ask "does any holder OTHER than me hold this
    /// column", which one shared byte cannot answer about a column the asker itself holds.</summary>
    internal const long ColumnRegionBase = RegionBase + (1L << 61) + (1L << 60);

    /// <summary>The width of one column's range: 2^32 bytes. A holder publishes by holding exclusively one byte of its
    /// column's range, chosen at random and retried on a collision, so a column has room for as many holders as there
    /// are processes and the chance that two choose one byte is 2^-32 (and costs only a retry).</summary>
    internal const long ColumnRangeWidth = 1L << 32;

    /// <summary>The first byte of the owed-writes range (<see cref="HandleColumnLockHost"/>): the range beside
    /// the last column's, of the same width. A holder whose connector is open in the INPUT mode with a handle open for
    /// writing (an INPUT re-OPEN under an active APPLY COMMIT clause while its transaction stands) holds exclusively
    /// one byte of it, chosen as a column's byte is, for as long as that handle stands; "does any holder OTHER than me hold
    /// one" is then the exact question a host share mode needs answered to yield to a writer
    /// (<see cref="FileLockPosture.WhenOwedWritesAreAdmitted"/>). A wire value between Windows run units, like the columns'
    /// ranges (five of them, <see cref="RunUnitFileLock.WireNumber"/>):
    /// <c>HandleColumnLockHostDriftTests.TheOwedWritesRangeLiesPastEveryColumnsRange</c> holds it past every column's range.</summary>
    internal const long OwedWritesRangeStart = ColumnRegionBase + 5 * ColumnRangeWidth;

    /// <summary>The first byte of the range that no connector holds a byte of (<see cref="IsLockedWhole"/>), past the owed-writes range and of its width.</summary>
    internal const long UnusedRangeStart = OwedWritesRangeStart + ColumnRangeWidth;

    /// <summary>The first byte of the ranges of the claims on the end of a sequential file, one of <see cref="ColumnRangeWidth"/> bytes for each kind (<see cref="EndClaim"/>). A wire
    /// value.</summary>
    internal const long EndClaimsStart = UnusedRangeStart + ColumnRangeWidth;

    // ── The host ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The one choice of host, made once: the per-handle expression where the process shape carries it
    /// (Windows; Linux with open-file-description locks, <see cref="OfdRegionLocks.Available"/>), otherwise the lock
    /// files of <see cref="SidecarRegionLocks"/>. A host is a fact of the process, so the platform question is asked here
    /// and never at a call site.</summary>
    internal static IRegionLockHost HostOfThisProcess { get; } =
        OperatingSystem.IsWindows() || OfdRegionLocks.Available ? HandleRegionLocks.Host : SidecarRegionLocks.Host;

    private static readonly AsyncLocal<IRegionLockHost?> Forced = new();

    /// <summary>Whether a witness forces the lock files of <see cref="SidecarRegionLocks"/>, the host of a Unix without open-file-description locks, on
    /// this flow: the entry mutex then takes that host's lock too.</summary>
    internal static bool ForcesLockFiles => ReferenceEquals(Forced.Value, SidecarRegionLocks.Host);

    /// <summary>Make the endpoint of a connector whose <paramref name="handle"/> is open on
    /// <paramref name="hostPath"/> through the host of this process, or, in a witness, the host
    /// <see cref="Forcing"/> named.</summary>
    internal static RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable)
    {
        var host = Forced.Value ?? HostOfThisProcess;
        var endpoint = host.Open(handle, hostPath, writable);
        return host.HoldCost == HoldCost.Independent
            ? endpoint
            : new BoundedRecordLocks(endpoint, HostFileIdentity.PathOf(handle) ?? hostPath, adjacentAreOne: host.HoldCost == HoldCost.PerRun);
    }

    /// <summary>A witness seam, as <see cref="RunUnitFileLock.Take(IColumnLockHost?, string, FileSharing, FileOpenMode, out RunUnitFileLock?, bool)"/>
    /// is for the file lock: every connector opened on this async flow, until the scope is disposed, gets its endpoint
    /// from <paramref name="host"/>, so the lock-file host can be held to the same record-lock scenarios as the host of
    /// the machine on a machine that is not a Mac. Scoped to the calling flow, so parallel tests do not see each
    /// other's.</summary>
    internal static IDisposable Forcing(IRegionLockHost host)
    {
        var previous = Forced.Value;
        Forced.Value = host;
        return new Scope(previous);
    }

    private sealed class Scope(IRegionLockHost? previous) : IDisposable
    {
        private bool _done;

        public void Dispose()
        {
            if (_done) return;
            _done = true;
            Forced.Value = previous;
        }
    }
}
