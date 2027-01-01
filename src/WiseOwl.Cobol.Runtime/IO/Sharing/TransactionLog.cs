// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Host;
using Unit = WiseOwl.Cobol.Runtime.IO.Sharing.TransactionLogFormat.Unit;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The transaction log of one physical file for the holder of the lock of its directory (<see cref="LogLock"/>), who alone writes to it: all run units that commit changes to the file do, one at a time,
/// and each reads first what the others have added (<see cref="Refresh"/>). A run unit keeps the log open from one COMMIT to the next, and tells it for each who holds the lock
/// (<see cref="HeldBy"/>); whatever changes the log without the lock fails (<see cref="Held"/>). Who has no lock reads a <see cref="TransactionLogView"/>, which changes nothing.
/// <para>Units go to the host as they are appended, and are not synced: another program sees them at once, and a run unit that dies loses none. <see cref="Sync"/> makes them durable, which is what
/// decides a COMMIT.</para>
/// </summary>
internal sealed class TransactionLog : TransactionLogView
{
    /// <summary>How many bytes of records go into one unit, but for a larger record; and what is written to the host at once.</summary>
    private const int PieceBytes = 1024 * 1024;

    private readonly FileStream _file;
    private readonly RegionLocks _users;
    private LogLock? _lock;
    private bool _isUser, _isOwed;

    private TransactionLog(IHostMedium medium, string path, FileStream file, LogLocks locks) : base(medium, path, file, every: null)
    {
        _file = file;
        _users = HostRegionLocks.Open(file.SafeFileHandle, path, file.CanWrite);
        HeldBy(locks);
    }

    // ── Who holds it ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whoever does something with the log now has the lock of its directory among <paramref name="locks"/>.</summary>
    internal void HeldBy(LogLocks locks) => _lock = locks.Of(System.IO.Path.GetDirectoryName(Path)!);

    /// <summary>The open log, for what changes it. Without the lock it would take away what a living program is writing at this moment.</summary>
    private FileStream Held => _lock is { IsHeld: true } ? _file : throw new InvalidOperationException($"'{Path}' is changed by a program that does not hold the lock of its directory");

    // ── Opening ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Open the log at <paramref name="path"/>, whose directory's lock is among <paramref name="locks"/>, and read it; null when there is none. Throws <see cref="IOException"/> or
    /// <see cref="UnauthorizedAccessException"/> when the host does not give it.</summary>
    internal static TransactionLog? Open(IHostMedium medium, string path, LogLocks locks) =>
        OpenTheFile(medium, path, FileAccess.ReadWrite) is { } file ? Read(file, f => new TransactionLog(medium, path, f, locks)) : null;

    /// <summary>A second reader of this log, which is the caller's, with every section since the last checkpoint in <paramref name="sections"/>.</summary>
    internal TransactionLogView ReadWithEverySection(out IReadOnlyList<LogSection> sections)
    {
        var every = new List<LogSection>();
        sections = every;
        return LookAt(Medium, Path, every) ?? throw new FileNotFoundException($"'{Path}' has been removed by another program", Path);
    }

    /// <summary>Make the log of the file with <paramref name="identity"/> in <paramref name="directory"/>, whose lock is among <paramref name="locks"/>. It has no unit yet.</summary>
    internal static TransactionLog Create(IHostMedium medium, string directory, PhysicalFileIdentity? identity, LogLocks locks) =>
        Create(medium, System.IO.Path.Combine(directory, TransactionLogFormat.LogName(identity)), locks);

    /// <summary>Make a log beside this one that only keeps answers.</summary>
    internal TransactionLog CreateForAnswers(LogLocks locks) =>
        Create(Medium, System.IO.Path.Combine(System.IO.Path.GetDirectoryName(Path)!, TransactionLogFormat.AnswersPrefix + Guid.NewGuid().ToString("N")), locks);

    private static TransactionLog Create(IHostMedium medium, string path, LogLocks locks)
    {
        var file = medium.OpenTransient(path, FileMode.CreateNew, FileAccess.ReadWrite);
        if (!OperatingSystem.IsWindows()) HostFile.GiveTheDirectorysMode(file.SafeFileHandle, path);
        return Read(file, f => new TransactionLog(medium, path, f, locks));
    }

    /// <summary>Read what other run units have done to the log since this one last looked.</summary>
    internal void Refresh()
    {
        long length = _file.Length;
        if (length == _end && !_hasTornEnd && StandsAtTheEnd()) return;
        if (length > _end && _end > 0 && StandsAtTheEnd() && NameInTheFile() == _name) ReadFrom(_end, _check);
        else ReadFrom(0, 0);
    }

    /// <summary>Whether <paramref name="section"/> is the last one of the log and the file still has it whole. Only a program outside this runtime can have cut it off or written over it while the lock
    /// was held; a cut takes the closing unit, and what is written behind a cut leaves zeros in its place.</summary>
    internal bool Has(LogSection section) => ReferenceEquals(Last, section) && Stands(_section.End, _section.Check);

    private bool StandsAtTheEnd() => _end == 0 || Stands(_end, _check);

    private bool Stands(long end, uint check)
    {
        Span<byte> there = stackalloc byte[ChainedUnits.CheckBytes];
        _file.Position = end - there.Length;
        return _file.ReadAtLeast(there, there.Length, throwOnEndOfStream: false) == there.Length && BinaryPrimitives.ReadUInt32LittleEndian(there) == check;
    }

    private static readonly int NameAt = ChainedUnits.HeadBytes + TransactionLogFormat.Magic.Length + sizeof(ushort);

    private Guid NameInTheFile()
    {
        Span<byte> name = stackalloc byte[16];
        _file.Position = NameAt;
        return _file.ReadAtLeast(name, name.Length, throwOnEndOfStream: false) == name.Length ? new(name) : Guid.Empty;
    }

    // ── Writing ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Begin the log of the file with <paramref name="identity"/>, whose first <paramref name="durable"/> bytes are on the medium.</summary>
    internal void Begin(PhysicalFileIdentity? identity, long durable)
    {
        byte[] payload = new byte[HeaderBytes];
        var rest = payload.AsSpan();
        TransactionLogFormat.Magic.CopyTo(rest);
        BinaryPrimitives.WriteUInt16LittleEndian(rest[TransactionLogFormat.Magic.Length..], TransactionLogFormat.Version);
        rest = rest[(TransactionLogFormat.Magic.Length + sizeof(ushort))..];
        Guid.NewGuid().TryWriteBytes(rest);
        TransactionLogFormat.WriteIdentity(rest[16..], identity);
        BinaryPrimitives.WriteInt64LittleEndian(rest[(16 + TransactionLogFormat.IdentityBytes)..], durable);
        Append(Unit.Header, payload);
    }

    /// <summary>Append the unit <paramref name="kind"/> without a payload.</summary>
    internal void Append(Unit kind) => Append(kind, []);

    /// <summary>Append one unit about the last section. A refusal leaves the log as it was.</summary>
    internal void Append(Unit kind, byte[] payload)
    {
        byte[] unit = new byte[ChainedUnits.Overhead + payload.Length];
        uint check = _check;
        ChainedUnits.Encode(unit, (byte)kind, ref check, payload);
        Write(_end, unit);
        long at = _end + ChainedUnits.HeadBytes;
        (_end, _check, _hasTornEnd) = (_end + unit.Length, check, false);
        Take(kind, payload, at);
    }

    /// <summary>The medium has everything before, and the file has <paramref name="length"/> bytes.</summary>
    internal void NoteCheckpoint(long length)
    {
        byte[] payload = new byte[8];
        BinaryPrimitives.WriteInt64LittleEndian(payload, length);
        Append(Unit.Checkpoint, payload);
    }

    /// <summary>Where the log ends now, for <see cref="CutBackTo"/>.</summary>
    internal readonly record struct Place(long End, uint Check);

    /// <summary>Where the log ends.</summary>
    internal Place End => new(_end, _check);

    /// <summary>Append the section of one COMMIT: its changes, then the unit that closes it. Nothing of it counts before that one. A refusal leaves what is written behind the end, where nobody
    /// reads it.</summary>
    /// <param name="id">The transaction.</param>
    /// <param name="boot">This start of the machine.</param>
    /// <param name="changes">The changes to the file.</param>
    /// <param name="before">What others appended to the file since the section before, and where it stands.</param>
    /// <param name="space">Where the appended records go.</param>
    /// <param name="first">The file whose log decides; null when it is this one.</param>
    /// <param name="others">The other files of the COMMIT, in the log of the first.</param>
    /// <param name="mark">What goes behind the content that the COMMIT replaces; null when it replaces none.</param>
    /// <param name="ahead">Records of other programs that go before the appended ones.</param>
    internal LogSection AppendSection(TransactionId id, Guid? boot, LoggedChanges changes, (long Offset, byte[] Bytes) before, LoggedSpace? space, FirstParticipant? first,
        IReadOnlyList<CommitParticipant> others, OldContentMark? mark = null, IEnumerable<(byte[] Bytes, IReadOnlyList<int> Lengths)>? ahead = null)
    {
        var writer = new SectionWriter(this);
        try
        {
            foreach (var (bytes, lengths) in ahead ?? []) writer.Records(bytes, lengths);
            for (int number = 0; number < changes.AppendedCount;) number = writer.Records(changes, number);
            writer.Rewrites(changes);
            writer.Unit(Unit.Section, LogSection.Encode(id, boot, changes, before.Offset, before.Bytes, space, first, others, mark));
            writer.Send();
        }
        finally { _open = null; }
        return Last!;
    }

    /// <summary>The units of one section on their way to the file, in as few writes as they need.</summary>
    private sealed class SectionWriter(TransactionLog log)
    {
        private readonly MemoryStream _waiting = new();
        private readonly List<(Unit Kind, int PayloadAt, int Length)> _units = [];
        private long _at = log._end;
        private uint _chained = log._check;

        internal void Unit(Unit kind, ReadOnlySpan<byte> payload)
        {
            byte[] unit = new byte[ChainedUnits.Overhead + payload.Length];
            ChainedUnits.Encode(unit, (byte)kind, ref _chained, payload);
            if (_waiting.Length > 0 && _waiting.Length + unit.Length > PieceBytes) Flush();
            _units.Add((kind, (int)_waiting.Length + ChainedUnits.HeadBytes, payload.Length));
            _waiting.Write(unit);
            if (_waiting.Length > PieceBytes) Flush();
        }

        /// <summary>One unit with the appended records from <paramref name="from"/> on, as many as go into a piece; returns the number of the next one.</summary>
        internal int Records(LoggedChanges changes, int from)
        {
            long start = changes.AppendedExtent(from).Offset;
            int next = from + 1;
            while (next < changes.AppendedCount && changes.AppendedExtent(next) is var (offset, length) && offset + length - start <= PieceBytes) next++;
            var (last, lastLength) = changes.AppendedExtent(next - 1);
            byte[] records = new byte[checked((int)(last + lastLength - start))];
            changes.ReadAppended(start, records);
            Records(records, [.. Enumerable.Range(from, next - from).Select(i => changes.AppendedExtent(i).Length)]);
            return next;
        }

        /// <summary>One unit with <paramref name="records"/>, which are as long as <paramref name="lengths"/> says.</summary>
        internal void Records(byte[] records, IReadOnlyList<int> lengths)
        {
            byte[] payload = new byte[checked(4 + (4 * lengths.Count) + records.Length)];
            BinaryPrimitives.WriteInt32LittleEndian(payload, lengths.Count);
            for (int i = 0; i < lengths.Count; i++) BinaryPrimitives.WriteInt32LittleEndian(payload.AsSpan(4 + (4 * i)), lengths[i]);
            records.CopyTo(payload, 4 + (4 * lengths.Count));
            Unit(TransactionLogFormat.Unit.Records, payload);
        }

        internal void Rewrites(LoggedChanges changes)
        {
            using var group = new MemoryStream();
            int count = 0;
            Span<byte> head = stackalloc byte[RewriteHeadBytes];
            foreach (var rewrite in changes.Rewrites)
            {
                if (count == 0) group.Write(head[..4]);   // the place of the count
                BinaryPrimitives.WriteInt64LittleEndian(head, rewrite.Offset);
                BinaryPrimitives.WriteInt64LittleEndian(head[8..], rewrite.Ordinal);
                BinaryPrimitives.WriteInt32LittleEndian(head[16..], rewrite.Length);
                group.Write(head);
                group.Write(changes.BytesBefore(rewrite));
                group.Write(changes.BytesAfter(rewrite));
                count++;
                if (group.Length > PieceBytes) Close();
            }
            if (count > 0) Close();

            void Close()
            {
                byte[] payload = group.ToArray();
                BinaryPrimitives.WriteInt32LittleEndian(payload, count);
                Unit(TransactionLogFormat.Unit.Rewrites, payload);
                group.SetLength(0);
                count = 0;
            }
        }

        /// <summary>Hand what waits to the host, and take it: nothing of it counts before the closing unit.</summary>
        private void Flush()
        {
            byte[] bytes = _waiting.ToArray();
            log.Write(_at, bytes);
            foreach (var (kind, payloadAt, length) in _units) log.Take(kind, bytes.AsSpan(payloadAt, length), _at + payloadAt);
            _at += bytes.Length;
            _waiting.SetLength(0);
            _units.Clear();
        }

        /// <summary>The section is whole: it is the log's from here on.</summary>
        internal void Send()
        {
            if (_waiting.Length > 0) Flush();
            (log._end, log._check, log._hasTornEnd) = (_at, _chained, false);
            log._section = (_at, _chained);
        }
    }

    private void Write(long position, ReadOnlySpan<byte> bytes)
    {
        if (position == _end) CutTheTornEnd();
        _hasTornEnd = true;
        var file = Held;
        file.Position = position;
        file.Write(bytes);
    }

    /// <summary>What stands behind the last whole statement of the log was never finished: whoever holds the lock removes it.</summary>
    internal void CutTheTornEnd()
    {
        if (!_hasTornEnd) return;
        Held.SetLength(_end);
        _hasTornEnd = false;
    }

    /// <summary>Take back everything behind <paramref name="place"/>, durably: the COMMIT whose section it was is not decided. Throws <see cref="IOException"/> when the host refuses, and then nobody
    /// can say whether it is.</summary>
    internal void CutBackTo(Place place)
    {
        Held.SetLength(place.End);
        ReadFrom(0, 0);
        Sync();
    }

    /// <summary>Everything before is over, and the medium knows it: the log is empty, and <see cref="Begin"/> follows.</summary>
    internal void Empty()
    {
        Held.SetLength(0);
        ReadFrom(0, 0);
    }

    /// <summary>Make every unit so far durable, whoever wrote it. Throws <see cref="IOException"/> when the host refuses.</summary>
    internal void Sync()
    {
        CutTheTornEnd();
        try { DoubtfulSyncs.Sync(Held, Doubt, HasRefusedSync, WriteAgain); }
        catch (IOException)
        {
            NoteTheRefusedSync();
            throw;
        }
    }

    /// <summary>Somebody is about to rest on what the log says. That was made durable when it was decided, unless the host refused a sync since: then it is written again.</summary>
    internal void SyncWhatIsInDoubt()
    {
        if (HasRefusedSync || DoubtfulSyncs.Has(Doubt)) Sync();
    }

    /// <summary>The host has refused a sync of the file or of the log. This process remembers it by itself; the other run units read it here, if the host takes the note.</summary>
    internal void NoteTheRefusedSync()
    {
        if (HasRefusedSync || !HasBegun) return;
        try { Append(Unit.SyncRefused); }
        catch (IOException) { }
    }

    private void WriteAgain()
    {
        byte[] piece = new byte[(int)Math.Min(_end, PieceBytes)];
        for (long at = 0; at < _end; at += piece.Length)
        {
            var part = piece.AsSpan(0, (int)Math.Min(piece.Length, _end - at));
            _file.Position = at;
            _file.ReadExactly(part);
            _file.Position = at;
            _file.Write(part);
        }
    }

    /// <summary>The names of the log and of its directory are on the medium from here on.</summary>
    internal void SyncNames()
    {
        string directory = System.IO.Path.GetDirectoryName(Path)!;
        Medium.SyncDirectory(directory);
        Medium.SyncDirectory(System.IO.Path.GetDirectoryName(directory)!);
    }

    // ── Who uses it ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>This run unit has the file open and will commit to it again: the log stays while there is such a one. The caller holds the directory's lock.</summary>
    internal void BecomeUser()
    {
        _ = Held;
        if (!_isUser) _isUser = _users.Hold(HostRegionLocks.LogUserByte, exclusive: false, wait: false) is RegionLockResult.Ok;
    }

    /// <summary>This run unit has the file open no more.</summary>
    internal void StopBeingUser()
    {
        if (_isUser) _users.Release(HostRegionLocks.LogUserByte);
        _isUser = false;
    }

    /// <summary>The last COMMIT of the log is this run unit's, and the host has refused to have it carried out: the run unit gives the lock back and will ask the log later what became of it, so nobody
    /// may forget that COMMIT meanwhile (<see cref="IsOwedByAnother"/>), though anybody may carry it out.</summary>
    internal void Owe()
    {
        _ = Held;
        if (!_isOwed) _isOwed = _users.Hold(HostRegionLocks.LogOwedByte, exclusive: false, wait: false) is RegionLockResult.Ok;
    }

    /// <summary>The run unit knows what became of its COMMIT.</summary>
    internal void OweNoMore()
    {
        if (_isOwed) _users.Release(HostRegionLocks.LogOwedByte);
        _isOwed = false;
    }

    /// <summary>Whether another run unit that lives will ask the log what became of its COMMIT.</summary>
    internal bool IsOwedByAnother => _users.HeldByAnother(HostRegionLocks.LogOwedByte) is not RegionLockResult.Ok;

    /// <summary>Whether another run unit uses the log. Not asked while this one does.</summary>
    internal bool HasOtherUsers => _users.HeldByAnother(HostRegionLocks.LogUserByte) is not RegionLockResult.Ok;

    /// <summary>Whether the log still has its name: a program of the operating system can have removed it.</summary>
    internal bool HasItsName => HostFile.IdentityAt(Path) is { } there ? there == HostFile.IdentityOf(_file.SafeFileHandle) : File.Exists(Path);

    /// <summary>Remove the log.</summary>
    internal void Remove()
    {
        _ = Held;
        Medium.RetireName(Path);
    }

    /// <summary>Copy the log to a file beside it that nobody reads again, for the user, and say where.</summary>
    internal string KeepACopy()
    {
        string kept = System.IO.Path.Combine(System.IO.Path.GetDirectoryName(Path)!, TransactionLogFormat.OrphanPrefix + Guid.NewGuid().ToString("N"));
        using var copy = Medium.OpenTransient(kept, FileMode.CreateNew, FileAccess.ReadWrite);
        byte[] piece = new byte[(int)Math.Max(1, Math.Min(_end, PieceBytes))];
        for (long at = 0; at < _end; at += piece.Length)
        {
            var part = piece.AsSpan(0, (int)Math.Min(piece.Length, _end - at));
            Read(at, part);
            copy.Write(part);
        }
        copy.Flush(flushToDisk: true);
        return kept;
    }

    /// <inheritdoc/>
    public override void Dispose()
    {
        try { _users?.Dispose(); }   // null when the host gave no endpoint, and the constructor failed
        finally { base.Dispose(); }
    }
}
