// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The transaction journal of a file under apply COMMIT:
/// one run unit's open unit of work on one physical
/// file F, a sequential file's whole transaction and, for a RELATIVE or INDEXED file, its creation or capture (<see cref="OfKeyedFile"/>; the
/// store journals its records itself), kept in three transient files in F's lock directory (<see cref="SidecarLockFiles.LockDirectoryOf"/>),
/// <c>txn-&lt;id&gt;.live</c>, the holder, whose lock is the owner's liveness on every host; <c>txn-&lt;id&gt;.journal</c>, the
/// record, readable by every run unit while its owner lives; and <c>txn-&lt;id&gt;.before</c>, the before file a capture copies F
/// into. F itself stays byte-identical to what a program with no transactions writes (a record sequential file plain
/// bytes, a line sequential file plain text).
/// <para><b>Two phases.</b> In the BASE phase the state at the last COMMIT is <see cref="CommittedLength"/> L, F's
/// length at the transaction's first append, read then and never at the begin, and the first image of each record
/// rewritten that is not the transaction's own append. The first OPEN OUTPUT of an existing file or DELETE file captures F as
/// it then stands (the before file) and ends the base phase: from then on the file is replaced and nothing more is journaled.
/// A transaction whose first change is a creation is replaced from the start, with no before file (START <c>A</c>), and its
/// rollback removes the file.</para>
/// <para><b>The record, little-endian.</b> A header of <see cref="JournalHeaderBytes"/> bytes, magic <c>WOLJ</c>, the format
/// (4), the transaction id (8), the START (<c>P</c> present, <c>A</c> absent), three bytes of zero, a CRC-32C of the 20 before
/// it, then RECORDS, each its kind byte, its payload and a CRC-32C of both: <c>L</c> (the length 8), at most one; <c>R</c>
/// (ordinal 8, offset 8, length 4, the bytes), one per rewritten record of the base phase; <c>K</c> (<c>O</c> or <c>D</c>, the
/// before file's length 8), at most one; and <c>D</c> (<c>C</c> committed, <c>O</c> open again after a reversal, <c>R</c>
/// rolled back), the last whole one of which is the transaction's decision. A torn tail (a short record or a failed
/// checksum) ends the records: each record is synced before the change it precedes, so F is as the records before it say.
/// A torn header is litter with nothing to undo (R1: the header is synced before the first change).</para>
/// <para><b>The write-ahead rules</b>, held by <c>scripts/models/sequential_journal_model.py</c> at every operation
/// and by this class's unit witnesses over the fault-injecting <see cref="IHostMedium"/>: R1 the header and the lock directory
/// synced before the first change (<see cref="Begin"/>); R2 an <c>R</c> record synced before its overwrite
/// (<see cref="NoteImage"/>); R3 the <c>L</c> record synced before the first append and nothing for later ones
/// (<see cref="NoteFirstAppend"/>); R4 the before file, its sync, the directory sync, then the <c>K</c> record and its sync,
/// and only then F truncated or removed (<see cref="Capture"/>); R5 a refused sync of a record handed to the operating
/// environment is fatal, the statement answers '30' and the fatal exception's ROLLBACK (§2023:14.6.13.1.3 GR8) follows
/// (the caller's).</para>
/// <para><b>Who runs what.</b> The owner, the registry of the run unit whose transaction it is, begins it, writes its
/// records, commits it (<see cref="Commit"/>) and rolls it back (<see cref="Rollback"/>). ANY run unit's ENTRY STEP
/// (<see cref="Enter"/>) at a writable OPEN, a DELETE FILE or a covered connector's first change reads every live
/// transaction's holdings from its record and settles every dead one: litter deleted, a decided one retired, an open
/// one rolled back through the entering run unit's own handle on F. Every step that changes F or the journal's names runs under
/// the entry mutex (<see cref="EntryMutex"/>) the caller holds.</para>
/// </summary>
internal sealed class FileJournal
{
    // ── The wire values: two runtime versions must find each other's journals ─────────────────────────────────────

    /// <summary>A WIRE VALUE: the prefix of every file of a transaction in the lock directory.</summary>
    internal const string NamePrefix = "txn-";

    /// <summary>A WIRE VALUE: the holder's suffix.</summary>
    private const string HolderSuffix = ".live";

    /// <summary>A WIRE VALUE: the record's suffix.</summary>
    private const string RecordSuffix = ".journal";

    /// <summary>A WIRE VALUE: the before file's suffix.</summary>
    private const string BeforeSuffix = ".before";

    /// <summary>A WIRE VALUE: the record's format.</summary>
    private const uint Format = 1;

    /// <summary>A WIRE VALUE: the length of the record's header.</summary>
    internal const int JournalHeaderBytes = 24;

    /// <summary>A WIRE VALUE: the record's magic.</summary>
    private static ReadOnlySpan<byte> Magic => "WOLJ"u8;

    private const byte LengthKind = (byte)'L', ImageKind = (byte)'R', CaptureKind = (byte)'K', DecisionKind = (byte)'D';

    /// <summary>The bytes of a record's checksum.</summary>
    private const int ChecksumBytes = 4;

    /// <summary>What F was at the transaction's first change (the header's START byte).</summary>
    internal enum StartState : byte
    {
        /// <summary><c>P</c>: F was present; the base phase begins.</summary>
        Present = (byte)'P',

        /// <summary><c>A</c>: F was absent, and the first change creates it; replaced from the start.</summary>
        Absent = (byte)'A',
    }

    /// <summary>A transaction's decision, as its last whole <c>D</c> record says (none: <see cref="Open"/>).</summary>
    internal enum Decision : byte
    {
        /// <summary>No decision, or <c>O</c>: open again after a reversal (<see cref="Commit"/>).</summary>
        Open = (byte)'O',

        /// <summary><c>C</c>: committed; its retirement is owed.</summary>
        Committed = (byte)'C',

        /// <summary><c>R</c>: rolled back; its retirement is owed, and it is never rolled back again.</summary>
        RolledBack = (byte)'R',
    }

    /// <summary>The verb that captured F (the <c>K</c> record).</summary>
    internal enum CaptureVerb : byte
    {
        /// <summary><c>O</c>: an OPEN OUTPUT of an existing file.</summary>
        OpenOutput = (byte)'O',

        /// <summary><c>D</c>: a DELETE FILE.</summary>
        DeleteFile = (byte)'D',
    }

    /// <summary>One <c>R</c> record: the first image of a rewritten record.</summary>
    internal readonly record struct Image(long Ordinal, long Offset, byte[] Bytes);

    /// <summary>A record as it stands on the medium (<see cref="ReadRecord"/>): the START, the <c>L</c>, the images, the capture
    /// and the decision.</summary>
    internal sealed record Contents(StartState Start, long? CommittedLength, IReadOnlyList<Image> Images, CaptureVerb? Capture,
        long CapturedLength, Decision Decision)
    {
        /// <summary>The file is replaced: every byte of it is the transaction's own.</summary>
        internal bool Replaced => Start == StartState.Absent || Capture is not null;
    }

    // ── The owner's transaction ──────────────────────────────────────────────────────────────────────────────────

    private readonly IHostMedium _medium;
    private readonly string _directory;
    private SidecarLockFiles.LockFileHolder? _holder;
    private FileStream? _record;
    private readonly HashSet<long> _imaged = [];

    private FileJournal(IHostMedium medium, string hostPath, string directory, long id, StartState start,
        SidecarLockFiles.LockFileHolder holder, FileStream record, bool ofKeyedFile)
    {
        (_medium, HostPath, _directory, Id, Start, _holder, _record) = (medium, hostPath, directory, id, start, holder, record);
        Replaced = start == StartState.Absent;
        OfKeyedFile = ofKeyedFile;
    }

    /// <summary>Whether the physical file is a RELATIVE or INDEXED file: the journal then serves the keyed engine,
    /// its second client, and records only what the keyed store cannot hold of itself, the creation (START <c>A</c>) and the capture
    /// (<c>K</c>) of the verbs that replace or remove the whole file. Its owner's COMMIT and ROLLBACK reach the run unit's keyed
    /// transaction in the file too (<c>TransactionCoordinator.CommitKeyed</c>, <c>RollbackKeyed</c>). In the owner's memory only: a dead
    /// owner's journal is settled the same way whatever the organization, and the next writable OPEN's dead-owner step rolls back
    /// the keyed transaction the restored file holds.</summary>
    internal bool OfKeyedFile { get; }

    /// <summary>The physical file's absolute host path.</summary>
    internal string HostPath { get; }

    /// <summary>The transaction's id: its files' names carry it.</summary>
    internal long Id { get; }

    /// <summary>What F was at the first change.</summary>
    internal StartState Start { get; }

    /// <summary>Whether the file is replaced: a creation, or a capture since.</summary>
    internal bool Replaced { get; private set; }

    /// <summary>L, the committed length the transaction's first append read (R3); null until it appends.</summary>
    internal long? CommittedLength { get; private set; }

    /// <summary>The UNACKNOWLEDGED COMMIT (<see cref="Commit"/>): the decision's sync was refused and so was its reversal, so
    /// the transaction's fate on the medium is unknown. The only statements this run unit then runs on F are the fatal
    /// exception's ROLLBACK (§2023:14.6.13.1.3 GR8) and the termination path's, each of which repeats the reversal first (<see cref="Rollback"/>).</summary>
    internal bool Unacknowledged { get; private set; }

    /// <summary>The lock directory of the physical file at <paramref name="hostPath"/>.</summary>
    internal static string DirectoryOf(string hostPath) => SidecarLockFiles.LockDirectoryOf(hostPath);

    private static string HolderName(long id) => NamePrefix + id.ToString(CultureInfo.InvariantCulture) + HolderSuffix;
    private static string RecordName(long id) => NamePrefix + id.ToString(CultureInfo.InvariantCulture) + RecordSuffix;
    private static string BeforeName(long id) => NamePrefix + id.ToString(CultureInfo.InvariantCulture) + BeforeSuffix;

    /// <summary>The directory F's own name lives in, synced when F is created or removed.</summary>
    private static string FileDirectoryOf(string hostPath) => Path.GetDirectoryName(Path.GetFullPath(hostPath))!;

    /// <summary>Begin a transaction on <paramref name="hostPath"/> (R1): an id no other transaction has or will have
    /// (<see cref="DrawId"/>), the holder published and
    /// held, the record created, the header written and synced, the lock directory synced, before the first byte of F changes or
    /// F is created. The caller holds the entry mutex <paramref name="mutex"/> and has run <see cref="Enter"/>; the mutex counts the transaction before any
    /// of its files is there, so no endpoint goes on taking the lock directory for one without transactions (<see cref="EntryMutex.AnnounceTransaction"/>). A refusal leaves no file behind and
    /// throws: the statement answers '30'.</summary>
    internal static FileJournal Begin(IHostMedium medium, string hostPath, StartState start, EntryMutex? mutex, bool ofKeyedFile = false)
    {
        string directory = DirectoryOf(hostPath);
        // No mutex: the file's own directory is not there (FileConnector.EnterPhysicalFile), and nothing can be made in it.
        if (mutex is null) throw new IOException($"the host cannot hold a transaction's holder in '{directory}' (DOC-A.1-75)");
        mutex.AnnounceTransaction();
        long id = DrawId(medium, directory);
        // The publication's result says why no holder came back: a host that takes no lock here, or twelve tries
        // all lost to another run unit. SidecarLockFiles.Publish counts three ways to lose a try: the unit removed the lock directory,
        // reaped the pending holder file, or held it as it was locked or renamed. Either way the transaction cannot begin and the
        // statement answers '30' with the file unaffected (§2023:14.9.27.4 GR25), but the refusal names the cause that happened.
        var published = medium.PublishHolder(directory, HolderName(id), out var holder);
        if (holder is null)   // the holder is null unless the result is Ok (IHostMedium.PublishHolder)
            throw new IOException(published == RegionLockResult.Held
                ? $"every try to publish a transaction's holder in '{directory}' lost its race to another run unit (it removed the lock directory, or reaped or held the pending holder file)"
                : $"the host cannot hold a transaction's holder in '{directory}' (DOC-A.1-75)");
        FileStream? record = null;
        try
        {
            record = medium.OpenTransient(Path.Combine(directory, RecordName(id)), FileMode.CreateNew, FileAccess.ReadWrite);
            Span<byte> header = stackalloc byte[JournalHeaderBytes];
            Magic.CopyTo(header);
            BinaryPrimitives.WriteUInt32LittleEndian(header[4..], Format);
            BinaryPrimitives.WriteInt64LittleEndian(header[8..], id);
            header[16] = (byte)start;
            BinaryPrimitives.WriteUInt32LittleEndian(header[20..], PageHeader.Crc32C(header[..20]));
            record.Write(header);
            record.Flush(flushToDisk: true);
            medium.SyncDirectory(directory);
        }
        catch
        {
            record?.Dispose();
            medium.RetireName(Path.Combine(directory, RecordName(id)));
            holder.Dispose();
            throw;
        }
        return new FileJournal(medium, Path.GetFullPath(hostPath), directory, id, start, holder, record, ofKeyedFile);
    }

    /// <summary>The id of a new transaction, drawn at random from the positive 64-bit values and never one that a name in
    /// <paramref name="directory"/> carries. The files of a transaction are named by its id, so an id is never used twice: a name an owner
    /// retires, a settler removes or a prober asks about after the transaction ended is still that transaction's name, never
    /// the name of one that lives. An id that was free again as soon as its files were gone would give a new transaction the name
    /// the last one's COMMIT is still removing, outside the entry mutex, and the holder of a living transaction would be deleted.</summary>
    private static long DrawId(IHostMedium medium, string directory)
    {
        var taken = medium.ListNames(directory, NamePrefix).Select(IdOf).ToHashSet();
        long id;
        do id = Random.Shared.NextInt64(1, long.MaxValue); while (taken.Contains(id));   // 0 is the entry mutex's directory (EntryMutex.FenceName)
        return id;
    }

    /// <summary>The id a transaction file's name carries, or null for a name that is not one (the entry mutex's directory among them).</summary>
    private static long? IdOf(string name)
    {
        if (!name.StartsWith(NamePrefix, StringComparison.Ordinal)) return null;
        int dot = name.IndexOf('.', NamePrefix.Length);
        return dot > NamePrefix.Length
            && long.TryParse(name.AsSpan(NamePrefix.Length, dot - NamePrefix.Length), NumberStyles.None, CultureInfo.InvariantCulture, out long id)
            && id != 0 ? id : null;
    }

    /// <summary>R3: the first append writes L; no append writes more. <paramref name="length"/> is F's length read
    /// through the writer's handle after the lock test found no other live transaction, so it is the committed length.
    /// The <c>L</c> record is appended and synced before the record is written; a later append, or one in the replaced phase,
    /// writes nothing. Throws on a refusal (R5: '30', fatal).</summary>
    internal void NoteFirstAppend(long length)
    {
        if (Replaced || CommittedLength is not null) return;
        Span<byte> payload = stackalloc byte[8];
        BinaryPrimitives.WriteInt64LittleEndian(payload, length);
        Append(LengthKind, payload);
        CommittedLength = length;   // handed over: the record may be on the medium, so the transaction's rollback truncates to it
        _record!.Flush(flushToDisk: true);
    }

    /// <summary>Whether a REWRITE of the record numbered <paramref name="ordinal"/> at <paramref name="offset"/> needs its image
    /// journaled (R2): the base phase only, a record that is not the transaction's own append (every offset before its
    /// first append, one below L after it), and the first REWRITE of that record only.</summary>
    internal bool NeedsImage(long ordinal, long offset) =>
        !Replaced && (CommittedLength is not { } committed || offset < committed) && !_imaged.Contains(ordinal);

    /// <summary>R2: the image before the overwrite: the record's current <paramref name="bytes"/> at
    /// <paramref name="offset"/> appended as an <c>R</c> record and synced before the overwrite. The ordinal is claimed as soon as
    /// the record is handed over (it may be on the medium). Throws on a refusal (R5: '30', fatal; the overwrite never ran).</summary>
    internal void NoteImage(long ordinal, long offset, ReadOnlySpan<byte> bytes)
    {
        byte[] payload = new byte[20 + bytes.Length];
        BinaryPrimitives.WriteInt64LittleEndian(payload, ordinal);
        BinaryPrimitives.WriteInt64LittleEndian(payload.AsSpan(8), offset);
        BinaryPrimitives.WriteInt32LittleEndian(payload.AsSpan(16), bytes.Length);
        bytes.CopyTo(payload.AsSpan(20));
        Append(ImageKind, payload);
        _imaged.Add(ordinal);
        _record!.Flush(flushToDisk: true);
    }

    /// <summary>R4, the capture: under the entry mutex, with no other connector's handle on F, F's bytes are copied
    /// through <paramref name="data"/> (the kept handle) into the before file, the before file synced, the lock directory synced,
    /// THEN the <c>K</c> record appended and synced, and only then may the caller truncate F (an OPEN OUTPUT) or remove it (a
    /// DELETE FILE). A COPY and never a rename: a handle follows the file it was opened on, so a rename would leave the file lock
    /// on the before file and F's name unguarded. A refusal before the <c>K</c> is handed over deletes the before
    /// file (F is intact) and throws; one after it throws with the transaction replaced, since the record may be on the medium
    /// (R5: fatal; the ROLLBACK that follows reads the before file, which holds what F still holds).</summary>
    internal void Capture(CaptureVerb verb, FileStream data)
    {
        if (Replaced) return;
        string before = Path.Combine(_directory, BeforeName(Id));
        bool handed = false;
        try
        {
            long length;
            using (var copy = _medium.OpenTransient(before, FileMode.Create, FileAccess.ReadWrite))
            {
                long position = data.Position;
                data.Position = 0;
                data.CopyTo(copy);
                data.Position = position;
                length = copy.Length;
                copy.Flush(flushToDisk: true);
            }
            _medium.SyncDirectory(_directory);
            Span<byte> payload = stackalloc byte[9];
            payload[0] = (byte)verb;
            BinaryPrimitives.WriteInt64LittleEndian(payload[1..], length);
            Append(CaptureKind, payload);
            handed = true;
            _record!.Flush(flushToDisk: true);
        }
        catch
        {
            if (handed) Replaced = true;
            else _medium.RetireName(before);
            throw;
        }
        Replaced = true;
    }

    /// <summary>Append one record (its kind, its payload and their checksum) to the owner's record. Not synced: the caller
    /// syncs it at the point its rule names.</summary>
    private void Append(byte kind, ReadOnlySpan<byte> payload)
    {
        byte[] unit = new byte[1 + payload.Length + ChecksumBytes];
        unit[0] = kind;
        payload.CopyTo(unit.AsSpan(1));
        BinaryPrimitives.WriteUInt32LittleEndian(unit.AsSpan(1 + payload.Length), PageHeader.Crc32C(unit.AsSpan(0, 1 + payload.Length)));
        _record!.Seek(0, SeekOrigin.End);
        _record.Write(unit);
    }

    private static void AppendDecision(FileStream record, Decision decision)
    {
        Span<byte> unit = stackalloc byte[2 + ChecksumBytes];
        unit[0] = DecisionKind;
        unit[1] = (byte)decision;
        BinaryPrimitives.WriteUInt32LittleEndian(unit[2..], PageHeader.Crc32C(unit[..2]));
        record.Seek(0, SeekOrigin.End);
        record.Write(unit);
    }

    /// <summary>COMMIT, in three regions. (1) F synced through <paramref name="data"/> (null when F is absent:
    /// a DELETE FILE removed it) (the caller flushed the writer's buffer) and F's directory synced, so a file the transaction
    /// created or removed is created or removed on the medium too; (2) the decision: <c>D C</c> appended and the record synced;
    /// (3) the retirement. A refusal before the decision is handed over is <see cref="CommitOutcome.Refused"/> (region 1: the
    /// transaction is intact, the COMMIT is unsuccessful and the ROLLBACK that follows restores from the journal). A refused sync of the
    /// handed-over decision (region 3) REVERSES it, <c>D O</c> appended and synced, and the caller then rolls back
    /// (<see cref="CommitOutcome.Reversed"/>), or, when the reversal is refused too, marks the transaction
    /// <see cref="Unacknowledged"/> and touches nothing (<see cref="CommitOutcome.Unacknowledged"/>). A decision synced is
    /// <see cref="CommitOutcome.Committed"/> whatever becomes of the retirement: a journal left reading <c>C</c> is retired by the
    /// next entry, or by its own owner's next entry step.</summary>
    internal CommitOutcome Commit(FileStream? data)
    {
        var record = _record!;
        try
        {
            data?.Flush(flushToDisk: true);
            _medium.SyncDirectory(FileDirectoryOf(HostPath));
            AppendDecision(record, Decision.Committed);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return CommitOutcome.Refused; }
        try { record.Flush(flushToDisk: true); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            try
            {
                AppendDecision(record, Decision.Open);
                record.Flush(flushToDisk: true);
            }
            catch (Exception again) when (again is IOException or UnauthorizedAccessException)
            {
                Unacknowledged = true;
                return CommitOutcome.Unacknowledged;
            }
            return CommitOutcome.Reversed;
        }
        try { Retire(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // region 2: the next entry completes it
        return CommitOutcome.Committed;
    }

    /// <summary>The owner's ROLLBACK under the entry mutex the caller holds: an unacknowledged COMMIT's reversal first
    /// (<see cref="Unacknowledged"/>: <c>D O</c> appended and synced, or nothing at all is touched), then the one idempotent
    /// sequence of <see cref="RollBack"/> from what the record says, through <paramref name="data"/>. Returns false when the
    /// medium refused a step: the rollback is owed, the transaction stays open and its holder held, and the next COMMIT,
    /// ROLLBACK or termination runs it again before anything else. <paramref name="restored"/>, when given, runs once a capture
    /// has been restored and synced and before the decision <c>D R</c> (a keyed file's store adopts the restored file and rolls
    /// back the transaction it holds); it answers false when it is refused, and the rollback is then owed.</summary>
    internal bool Rollback(IJournalData data, Func<FileStream, bool>? restored = null)
    {
        if (Retired) return true;
        try
        {
            if (Unacknowledged)
            {
                AppendDecision(_record!, Decision.Open);
                _record!.Flush(flushToDisk: true);
                Unacknowledged = false;
            }
            var contents = ReadRecord(_record!) ?? throw new IOException($"the record of transaction {Id} on '{HostPath}' could not be read back");
            RollBack(_medium, HostPath, _directory, Id, contents, data, _record!, restored);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return false; }
        // Rolled back: the record reads R, so a retirement the medium refuses is completed by the next entry.
        try { Retire(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        return true;
    }

    /// <summary>The retirement (the last step of COMMIT and of ROLLBACK): the before file, the record and the holder deleted in that order and
    /// the lock directory synced; the directory goes with its last file (<see cref="SidecarLockFiles.LockFileHolder"/>).</summary>
    private void Retire()
    {
        try
        {
            _medium.RetireName(Path.Combine(_directory, BeforeName(Id)));
            _record?.Dispose();
            _record = null;
            _medium.RetireName(Path.Combine(_directory, RecordName(Id)));
            _medium.SyncDirectory(_directory);
        }
        finally
        {
            // The holder goes whatever the deletions did: the decision is on the medium, so a dead holder's leftovers are the
            // next entry's to retire, while a holder kept alive would read as a live transaction to every other run unit.
            _record?.Dispose();
            _record = null;
            _holder?.Dispose();
            _holder = null;
        }
    }

    /// <summary>Whether the transaction is over: committed or rolled back and retired.</summary>
    internal bool Retired => _holder is null;

    /// <summary>WITHDRAW a transaction whose first change did not happen: an OPEN under commit control
    /// began it for a creation or a capture and is unsuccessful with the file not affected (§2023:14.9.27.4 GR25: <i>"If the execution of
    /// the OPEN statement is unsuccessful, the file is not affected"</i>), refused before it created the file, a capture refused
    /// before its <c>K</c> was handed over, or a creation refused and undone. The file is as the journal's start says, so nothing
    /// is restored: the decision <c>D R</c> is appended and synced and the journal retired. A refusal leaves the journal open for
    /// the run unit's next COMMIT (which makes the unchanged file permanent) or ROLLBACK (which restores what is already there);
    /// so does a death, for the next entry.</summary>
    internal void Withdraw()
    {
        if (Retired) return;
        try
        {
            AppendDecision(_record!, Decision.RolledBack);
            _record!.Flush(flushToDisk: true);
            Retire();
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
    }

    // ── The rollback sequence, run by the owner or by whoever settles a dead owner's journal ─────────────────────────

    /// <summary>The one ROLLBACK sequence, idempotent at every step, run by the owner (<see cref="Rollback"/>) or by the
    /// entering run unit for a dead owner (<see cref="Settle"/>): (1) a whole <c>K</c>, F is replaced by the before file, created
    /// if absent and truncated if present, through <paramref name="data"/>; a before file with no whole <c>K</c> is litter (F was
    /// never truncated, R4) and deleted; (2) START <c>P</c>, every image written back at its offset (one at or past F's end is
    /// left to the truncation), F truncated to L when the record has one (F is never shorter than it: only an appending
    /// transaction's rollback truncates, to its own L, and two transactions never append at once), F synced and its directory
    /// synced; START <c>A</c>, F removed (the owner's handle released first) and its directory synced; (3) <c>D R</c> appended
    /// and synced, so a journal a power loss resurrects after its before file went is retired and never rolled back again.
    /// The retirement is the caller's.
    /// <para>Every caller holds the entry mutex. A connector that cannot have it (DOC-A.1-75) adds its records under <see cref="HostRegionLocks.AppendByte"/> alone, so F is restored and
    /// truncated under that byte too: a cut between such a connector's look for the end of F and its write would leave the bytes between L and the old end zero.</para>
    /// <para>F shorter than L is left as it stands. In a run of the protocol F is
    /// never shorter (the model asserts it at every rollback), but L is read from the operating environment's view of F, which
    /// counts another connector's appends that were released and never synced (an uncovered writer's CLOSE flushes, it does
    /// not sync); a power loss then takes them, and F ends shorter than L. None of the transaction's appends, which all lie
    /// past L, survived, so there is nothing to truncate, and a truncation to L would EXTEND F with zero bytes. Refusing
    /// instead would leave the dead transaction unsettled for good: every later writable OPEN, DELETE FILE and covered first
    /// change of the file would answer '30' until an administrator removed the lock directory.</para></summary>
    private static void RollBack(IHostMedium medium, string hostPath, string directory, long id, Contents contents, IJournalData data,
        FileStream record, Func<FileStream, bool>? restored = null)
    {
        string before = Path.Combine(directory, BeforeName(id));
        FileStream? restoredThrough = null;
        if (contents.Capture is not null)
        {
            var f = restoredThrough = data.Writable(create: true);
            using var copy = medium.OpenTransient(before, FileMode.Open, FileAccess.Read);
            if (copy.Length != contents.CapturedLength)
                throw new IOException($"the before file of transaction {id} on '{hostPath}' holds {copy.Length} bytes where its capture recorded {contents.CapturedLength}");
            WhileNoRecordIsAdded(f, () =>
            {
                f.SetLength(0);
                f.Position = 0;
                copy.CopyTo(f);
            });
        }
        else medium.RetireName(before);
        if (contents.Start == StartState.Present)
        {
            var f = data.Writable(create: false);
            WhileNoRecordIsAdded(f, () =>
            {
                foreach (var image in contents.Images)
                {
                    if (image.Offset >= f.Length) continue;
                    f.Position = image.Offset;
                    f.Write(image.Bytes);
                }
                if (contents.CommittedLength is long committed && f.Length >= committed) f.SetLength(committed);
            });
            f.Flush(flushToDisk: true);
            medium.SyncDirectory(FileDirectoryOf(hostPath));
            if (restoredThrough is not null && restored is not null && !restored(restoredThrough))
                throw new IOException($"the store of the restored '{hostPath}' could not adopt it (transaction {id})");
        }
        else
        {
            data.Release();
            medium.DeleteFile(hostPath);
            medium.SyncDirectory(FileDirectoryOf(hostPath));
        }
        AppendDecision(record, Decision.RolledBack);
        record.Flush(flushToDisk: true);
    }

    /// <summary>Make <paramref name="change"/> to F while no connector looks for its end or writes there (<see cref="RollBack"/>).</summary>
    private static void WhileNoRecordIsAdded(FileStream file, Action change)
    {
        using var end = HostRegionLocks.OpenTheEnd(file, writable: true);
        // Refused, or locked whole by another program: a connector without the mutex writes no new record there (SharedAppendStream).
        if (end is not null) HostRegionLocks.HoldTheEnd(end, () => end.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false));
        change();
    }

    /// <summary>Read a record as it stands: null for a header that is short, of another magic or format, or whose
    /// checksum fails, litter with nothing to undo; otherwise its contents up to the first torn record.</summary>
    internal static Contents? ReadRecord(Stream record)
    {
        record.Position = 0;
        var reader = new BufferedStream(record, 64 * 1024);
        Span<byte> header = stackalloc byte[JournalHeaderBytes];
        if (!Fill(reader, header) || !header[..4].SequenceEqual(Magic)
            || BinaryPrimitives.ReadUInt32LittleEndian(header[4..]) != Format
            || BinaryPrimitives.ReadUInt32LittleEndian(header[20..]) != PageHeader.Crc32C(header[..20])
            || header[16] is not ((byte)StartState.Present or (byte)StartState.Absent))
            return null;
        var start = (StartState)header[16];
        long? committed = null;
        var images = new List<Image>();
        CaptureVerb? capture = null;
        long captured = 0;
        var decision = Decision.Open;
        while (NextRecord(reader) is { } unit)
        {
            var payload = unit.AsSpan(1, unit.Length - 1 - ChecksumBytes);
            switch (unit[0])
            {
                case LengthKind: committed ??= BinaryPrimitives.ReadInt64LittleEndian(payload); break;
                case ImageKind:
                    images.Add(new Image(BinaryPrimitives.ReadInt64LittleEndian(payload), BinaryPrimitives.ReadInt64LittleEndian(payload[8..]),
                        payload[20..].ToArray()));
                    break;
                case CaptureKind:
                    capture ??= (CaptureVerb)payload[0];
                    captured = BinaryPrimitives.ReadInt64LittleEndian(payload[1..]);
                    break;
                case DecisionKind: decision = (Decision)payload[0]; break;
            }
        }
        return new Contents(start, committed, images, capture, captured, decision);
    }

    /// <summary>The next whole record, or null at the end or at a torn one (a short record, an unknown kind, a failed checksum).</summary>
    private static byte[]? NextRecord(Stream reader)
    {
        int kind = reader.ReadByte();
        int payload;
        switch (kind)
        {
            case LengthKind: payload = 8; break;
            case CaptureKind: payload = 9; break;
            case DecisionKind: payload = 1; break;
            case ImageKind:
                Span<byte> head = stackalloc byte[20];
                if (!Fill(reader, head)) return null;
                // The length word is untrusted (a torn or damaged tail): it is judged in long arithmetic against what the record still
                // holds, and against the largest array, before anything is allocated, so a wrapped or oversized word is a torn tail
                // (the records end here) and never an overflow, an out-of-memory or an allocation the record cannot fill.
                int length = BinaryPrimitives.ReadInt32LittleEndian(head[16..]);
                long unitLength = 1L + 20 + length + ChecksumBytes;
                if (length < 0 || unitLength > Array.MaxLength || length + (long)ChecksumBytes > reader.Length - reader.Position) return null;
                byte[] image = new byte[unitLength];
                image[0] = ImageKind;
                head.CopyTo(image.AsSpan(1));
                return Fill(reader, image.AsSpan(21)) && Whole(image) ? image : null;
            default: return null;
        }
        byte[] unit = new byte[1 + payload + ChecksumBytes];
        unit[0] = (byte)kind;
        return Fill(reader, unit.AsSpan(1)) && Whole(unit) ? unit : null;
    }

    /// <summary>Read exactly <paramref name="into"/>'s length, or false at the end of the record (a torn tail).</summary>
    private static bool Fill(Stream reader, Span<byte> into) =>
        reader.ReadAtLeast(into, into.Length, throwOnEndOfStream: false) == into.Length;

    private static bool Whole(byte[] unit) =>
        BinaryPrimitives.ReadUInt32LittleEndian(unit.AsSpan(unit.Length - ChecksumBytes)) == PageHeader.Crc32C(unit.AsSpan(0, unit.Length - ChecksumBytes));

    // ── The entry step: live holdings read, dead transactions settled ───────────────────────────────────────────────

    /// <summary>A live transaction's holdings as its record says them: the whole file once replaced (or when its
    /// record is one this process may not read), the end of the file always,
    /// every record it rewrote, by its ordinal, and every record at or past L once it has appended. <see cref="Id"/> is the transaction's
    /// id in the lock directory (<see cref="NoId"/> when the directory itself cannot be listed): the lock test tells by it a
    /// holding of the tester's own run unit, which no wait can release (<see cref="Holdings.Conflict"/>).</summary>
    internal readonly record struct Holding(long Id, bool Whole, long? CommittedLength, IReadOnlySet<long> RewrittenOrdinals)
    {
        /// <summary>Whether a READ not IGNORING LOCK or a REWRITE of the record numbered <paramref name="ordinal"/>, which
        /// starts at <paramref name="start"/>, meets this holding. A record is told by its ordinal, the identity its record lock has too
        /// (§2023:9.1.16), and never by the place its image was taken from: that place depends on the record's form
        /// (a frame's length word and extent table, the byte-order mark ahead of a first line).</summary>
        internal bool HoldsRecord(long ordinal, long start) =>
            Whole || RewrittenOrdinals.Contains(ordinal) || (CommittedLength is long committed && start >= committed);
    }

    /// <summary>The id of a holding whose transaction is not known (a lock directory this process may not list).</summary>
    internal const long NoId = -1;

    /// <summary>What the entry step found: the holdings of every live transaction on the file other than the caller's own.</summary>
    internal sealed class Holdings(IReadOnlyList<Holding> live, bool unlistable = false)
    {
        /// <summary>No live transaction other than the caller's.</summary>
        internal static readonly Holdings None = new([]);

        /// <summary>The lock directory cannot be listed by this process: whatever lives there holds the whole file.</summary>
        internal static readonly Holdings Unreadable = new([WholeFileOf(NoId)], unlistable: true);

        /// <summary>Whether the lock directory could not be listed (<see cref="Unreadable"/>): the process lacks the authority
        /// the entry step needs, which an OPEN answers as such ('37', §2023:9.1.13.6 GR6b) rather than as a sharing conflict.</summary>
        internal bool Unlistable { get; } = unlistable;

        /// <summary>The dead transactions this entry step settled. One whose name the host does not let this process remove is still listed; it holds nothing, and is
        /// not settled again by the statement.</summary>
        internal IReadOnlyList<long> Settled { get; init; } = [];

        /// <summary>The live transactions' holdings.</summary>
        internal IReadOnlyList<Holding> Live { get; } = live;

        /// <summary>Whether any other transaction lives: it holds the end of the file, so a WRITE answers '51'.</summary>
        internal bool Any => Live.Count > 0;

        /// <summary>The '61' a writable OPEN or a DELETE FILE meets: any live transaction for an OPEN OUTPUT or a DELETE
        /// FILE (<paramref name="exclusive"/>), a replaced one for any other writable OPEN; null when the OPEN may proceed.</summary>
        internal string? RefusesOpen(bool exclusive) =>
            Live.Any(h => exclusive || h.Whole) ? FileStatusCode.FileSharingConflict : null;

        /// <summary>The lock test's answer (a held record is '51', and RETRY applies): null when no holding <paramref name="held"/>
        /// picks lives; otherwise the record operation conflict '51' (§2023:9.1.13.8 GR1), its holder outside the run unit, a holder a
        /// RETRY phrase waits for (§2023:14.7.9.3 GR1 to GR3), unless every such holding is the run unit's own transaction
        /// <paramref name="runUnitsOwn"/>, met through a connector no APPLY COMMIT clause names, which cannot end while the
        /// statement runs: a RETRY makes no wait for it, and FOREVER ends with the deadlock '52' (A.1 item 109).</summary>
        internal RetryAttempt? Conflict(Func<Holding, bool> held, long? runUnitsOwn)
        {
            bool any = false, outside = false;
            foreach (var holding in Live)
                if (held(holding))
                {
                    any = true;
                    outside |= holding.Id != runUnitsOwn;
                }
            return !any ? null
                : outside ? RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked) : RetryAttempt.InRunUnit(FileStatusCode.RecordLocked);
        }
    }

    /// <summary>The ENTRY STEP on the physical file <paramref name="hostPath"/>: the lock directory listed for
    /// transaction files (<see cref="Look"/>), and for every id but <paramref name="ownId"/> (the caller's own transaction, when the caller is a
    /// connector under commit control): its holder held → a live transaction, whose holdings are read from its record; its
    /// holder free → settled from its record (<see cref="Settle"/>) under the entry mutex, held exclusively, and the directory listed again. A holder this process cannot observe, or a live record it cannot
    /// read, holds the whole file: a refusal, never a silent proceed ('51' or '61' until the owner or an administrator
    /// removes the directory).
    /// <para><paramref name="mutex"/> is the caller's endpoint, and a caller that holds the mutex passes the one it holds it with. A settle holds the mutex through
    /// that same endpoint, so no caller waits for itself: a shared hold becomes an exclusive one and stays with the caller, and what the caller read under it
    /// before is to be read again; a mutex that was not held is given back. It spares the listing, held or not, while no transaction has begun on the file since
    /// the last one (<see cref="EntryMutex.NoTransactionSince"/>). Null for a step that stands alone: the settle then makes an endpoint for itself.</para></summary>
    internal static Holdings Enter(IHostMedium medium, string hostPath, long? ownId, EntryMutex? mutex)
    {
        List<long>? settled = null;
        while (true)
        {
            var live = Look(medium, hostPath, ownId, mutex, out var dead);
            if (settled is not null) dead?.RemoveAll(settled.Contains);
            if (dead is not { Count: > 0 }) return settled is null ? live : new Holdings(live.Live, live.Unlistable) { Settled = settled };
            SettleUnderMutex(medium, hostPath, DirectoryOf(hostPath), dead, mutex);
            (settled ??= []).AddRange(dead);
        }
    }

    /// <summary>The first half of the entry step (<see cref="Enter"/>): the holdings of the live transactions on the file other than
    /// <paramref name="ownId"/>, and in <paramref name="dead"/> the ids of those whose owner is dead (null: none), nothing settled. A READ
    /// asks it after its record's bytes, when a dead owner means that they are to be read again.</summary>
    internal static Holdings Look(IHostMedium medium, string hostPath, long? ownId, EntryMutex? mutex, out List<long>? dead)
    {
        dead = null;
        if (mutex is not null && mutex.NoTransactionSince()) return Holdings.None;
        string directory;
        IReadOnlyList<string> names;
        try
        {
            directory = DirectoryOf(hostPath);
            names = medium.ListNames(directory, NamePrefix);
        }
        catch (UnauthorizedAccessException) { return Holdings.Unreadable; }
        // A spelling the host cannot make absolute, or has no directory beside (a root: "C:/", "/"), names no file, so no transaction
        // lives on it: the OPEN's own probe answers for it (a data-name-1 holds an arbitrary string, §2023:12.4.5.3 GR3b).
        // The three exception types are SidecarRegionLocks's own set for the same call.
        catch (Exception e) when (e is PathTooLongException or ArgumentException or NotSupportedException) { return Holdings.None; }
        var ids = new SortedSet<long>();
        foreach (string name in names)
            if (IdOf(name) is long id && id != ownId) ids.Add(id);
        if (mutex is null && names.Contains(EntryMutex.FenceName)) EntryMutex.RetireUnused(medium.EntryMutex(hostPath));
        if (ids.Count == 0)
        {
            mutex?.NoteNoTransaction();
            return Holdings.None;
        }
        var live = new List<Holding>();
        foreach (long id in ids)
        {
            string holder = Path.Combine(directory, HolderName(id));
            var state = medium.ProbeHolder(holder);
            switch (state)
            {
                case HostFile.LockFileState.Live:
                    if (HoldingOf(medium, id, Path.Combine(directory, RecordName(id))) is { } holding) live.Add(holding);
                    break;
                case HostFile.LockFileState.Unobservable:
                    live.Add(WholeFileOf(id));
                    break;
                default:
                    (dead ??= []).Add(id);
                    break;
            }
        }
        return live.Count == 0 ? Holdings.None : new Holdings(live);
    }

    private static readonly IReadOnlySet<long> NoOrdinals = new HashSet<long>();

    /// <summary>The holding of the transaction <paramref name="id"/> whose record cannot be read: the whole file.</summary>
    private static Holding WholeFileOf(long id) => new(id, true, null, NoOrdinals);

    /// <summary>A live transaction's holding, read from its record. Null when the record is not there or its header is not complete: the transaction has changed
    /// nothing yet, because its record is on the medium before its first change (<see cref="Begin"/>), or it has ended and all it changed is committed or restored
    /// (<see cref="Retire"/>). So it holds nothing, however long its run unit takes to go on, as such a record of a dead transaction leaves nothing to undo
    /// (<see cref="Settle"/>). A record that is there and cannot be read, or that this version did not write, holds the whole file.</summary>
    private static Holding? HoldingOf(IHostMedium medium, long id, string recordPath)
    {
        try
        {
            using var record = medium.OpenTransient(recordPath, FileMode.Open, FileAccess.Read);
            if (record.Length < JournalHeaderBytes) return null;
            return ReadRecord(record) is { } contents
                ? new Holding(id, contents.Replaced, contents.CommittedLength, contents.Images.Select(i => i.Ordinal).ToHashSet())
                : WholeFileOf(id);
        }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return null; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return WholeFileOf(id); }
    }

    /// <summary>Settle the dead transactions <paramref name="ids"/> under the entry mutex, held exclusively through the caller's endpoint
    /// <paramref name="mutex"/> or one of its own (<see cref="Enter"/>); those that live after all are taken out of the list. A run unit of previews 1 and 2 settles under their form of
    /// the mutex (<see cref="EntryMutex"/>), which is taken too.</summary>
    private static void SettleUnderMutex(IHostMedium medium, string hostPath, string directory, List<long> ids, EntryMutex? mutex)
    {
        using var own = mutex is null ? medium.EntryMutex(hostPath) : null;
        var endpoint = mutex ?? own!;
        bool wasHeld = endpoint.IsHeld;
        using var older = SidecarRegionLocks.ForPath(hostPath);
        try
        {
            if (endpoint.Hold(exclusive: true) != RegionLockResult.Ok) throw NotHeld();
            if (older.Hold(HostRegionLocks.EntryMutexByte, exclusive: true, wait: true) != RegionLockResult.Ok) throw NotHeld();
            // Probed again under the mutex: an owner retiring its own transaction, or another settler, may have finished it.
            ids.RemoveAll(id => medium.ProbeHolder(Path.Combine(directory, HolderName(id))) is HostFile.LockFileState.Live or HostFile.LockFileState.Unobservable);
            foreach (long id in ids) Settle(medium, hostPath, directory, id);
        }
        finally { if (!wasHeld) endpoint.Release(); }

        IOException NotHeld() => new($"the entry mutex of '{hostPath}' cannot be held here (DOC-A.1-75)");
    }

    /// <summary>Settle a dead transaction, whoever runs it: no record, or a torn header → litter (the holder, a before
    /// file, the record: deleted); the decision <c>C</c> or <c>R</c> → the retirement completed; open → the rollback of
    /// <see cref="RollBack"/> through this run unit's own short-lived writable handle on F, then the retirement. The caller holds
    /// the entry mutex. Throws when the medium refuses a step: the journal stays and the next entry runs the same sequence.</summary>
    private static void Settle(IHostMedium medium, string hostPath, string directory, long id)
    {
        string recordPath = Path.Combine(directory, RecordName(id));
        Contents? contents = null;
        FileStream? record = null;
        try
        {
            try { record = medium.OpenTransient(recordPath, FileMode.Open, FileAccess.ReadWrite); }
            catch (FileNotFoundException) { }
            if (record is not null) contents = ReadRecord(record);
            if (contents is { Decision: Decision.Open } open)
            {
                using var data = new AuxiliaryData(medium, hostPath);
                RollBack(medium, hostPath, directory, id, open, data, record!);
            }
        }
        finally { record?.Dispose(); }
        medium.RetireName(Path.Combine(directory, BeforeName(id)));
        medium.RetireName(recordPath);
        medium.RetireName(Path.Combine(directory, HolderName(id)));
        medium.SyncDirectory(directory);
        medium.RetireDirectory(directory);
    }

    /// <summary>The physical file as a dead owner's settle reaches it, a short-lived writable handle of the entering run unit,
    /// opened for the purpose when the owner is dead and closed with the settle, and as the owner's own ROLLBACK reaches it once no covered connector holds the
    /// file (<c>TransactionCoordinator.RollbackSequential</c>), closed with that rollback whatever it did.</summary>
    internal sealed class AuxiliaryData(IHostMedium medium, string hostPath) : IJournalData, IDisposable
    {
        private FileStream? _handle;

        public FileStream Writable(bool create) =>
            _handle ??= medium.OpenAuxiliary(hostPath, create ? FileMode.OpenOrCreate : FileMode.Open, FileAccess.ReadWrite);

        public void Release()
        {
            _handle?.Dispose();
            _handle = null;
        }

        public void Dispose() => Release();
    }
}

/// <summary>The physical file as a ROLLBACK reaches it: the owner's kept handle (or one
/// opened for the purpose when a DELETE FILE closed it) or the entering run unit's own handle for a dead owner's journal.</summary>
internal interface IJournalData
{
    /// <summary>A writable handle on F; <paramref name="create"/> creates F when it is absent (the restore of a capture).</summary>
    FileStream Writable(bool create);

    /// <summary>Close the handle before F is removed (a Windows handle not opened for deletion blocks the removal).</summary>
    void Release();
}
