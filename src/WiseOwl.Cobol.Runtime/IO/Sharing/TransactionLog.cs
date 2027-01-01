// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Host;
using Unit = WiseOwl.Cobol.Runtime.IO.Sharing.TransactionLogFormat.Unit;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The transaction log of one physical file (<see cref="TransactionLogFormat"/>), and what it says since its last checkpoint. All run units that commit changes to the file write to it, one at a time:
/// whoever reads or writes it holds the lock of its directory (<see cref="LogLock"/>), and reads first what the others have added (<see cref="Refresh"/>).
/// <para>Units go to the host as they are appended, and are not synced: another program sees them at once, and a run unit that dies loses none. <see cref="Sync"/> makes them durable, which is what
/// decides a COMMIT.</para>
/// </summary>
internal sealed class TransactionLog : ITransactionLogBytes, IDisposable
{
    /// <summary>How many bytes of records go into one unit, but for a larger record; and what is written to the host at once.</summary>
    private const int PieceBytes = 1024 * 1024;

    private readonly IHostMedium _medium;
    private readonly FileStream _file;
    private readonly RegionLocks _users;
    private readonly string _doubt;
    private bool _isUser;

    /// <summary>Where the last statement of the log ends and the check of its last unit: a section whose closing unit is missing is behind it, and counts for nothing.</summary>
    private long _end;
    private uint _check;

    /// <summary>The file may have bytes behind <see cref="_end"/>, which are cut off before anything is written.</summary>
    private bool _hasTornEnd;

    private Guid _name;
    private LoggedChanges? _open;

    private TransactionLog(IHostMedium medium, string path, FileStream file, List<LogSection>? every)
    {
        (_medium, Path, _file, Sections) = (medium, path, file, new(every));
        _users = HostRegionLocks.Open(file.SafeFileHandle, path, file.CanWrite);
        _doubt = DoubtfulSyncs.KeyOf(file, path);
    }

    /// <summary>The log's own path.</summary>
    internal string Path { get; }

    /// <summary>The physical file the log is of.</summary>
    internal PhysicalFileIdentity? Identity { get; private set; }

    /// <summary>How many of the file's first bytes were on the medium at the last checkpoint.</summary>
    internal long Base => Sections.Base;

    /// <summary>The log has a whole unit that this version of the runtime does not know: another version wrote it. Nobody may take it for a log in which nothing is to be done.</summary>
    internal bool IsUnknown { get; private set; }

    /// <summary>The COMMITs since the last checkpoint.</summary>
    internal LogSections Sections { get; }

    /// <summary>The last of them, or null.</summary>
    internal LogSection? Last => Sections.Last;

    /// <summary>Whether the log has ever had a section: the names of the log and its directory were durable before that.</summary>
    internal bool HasHadSections { get; private set; }

    /// <summary>Whether one of them created the file: the note of the creation must be gone before the log is (<see cref="TransactionNote"/>).</summary>
    internal bool HasHadCreations { get; private set; }

    /// <summary>Whether the last checkpoint is not known to be durable.</summary>
    internal bool HasUnsyncedUnits { get; private set; }

    /// <summary>A sync of the file or of the log was refused since the last checkpoint, by whichever run unit.</summary>
    internal bool HasRefusedSync { get; private set; }

    private readonly HashSet<TransactionId> _decided = [];

    /// <summary>Whether the log says that transaction <paramref name="id"/> was committed, before the last checkpoint or since.</summary>
    internal bool HasDecided(TransactionId id) => _decided.Contains(id);

    /// <summary>The bytes of the log.</summary>
    internal long Length => _end;

    /// <summary>Whether the log has its first unit. One that has not is being made, or is begun anew.</summary>
    internal bool HasBegun => _name != Guid.Empty;

    // ── Opening ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Open the log at <paramref name="path"/> and read it; null when there is none. Throws <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> when the host does not
    /// give it.</summary>
    internal static TransactionLog? Open(IHostMedium medium, string path, FileAccess access = FileAccess.ReadWrite)
    {
        FileStream file;
        try { file = medium.OpenTransient(path, FileMode.Open, access); }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return null; }
        return Of(medium, path, file);
    }

    /// <summary>A second reader of this log, which is the caller's, with every section since the last checkpoint in <paramref name="sections"/>.</summary>
    internal TransactionLog ReadWithEverySection(out IReadOnlyList<LogSection> sections)
    {
        var every = new List<LogSection>();
        sections = every;
        return Of(_medium, Path, _medium.OpenTransient(Path, FileMode.Open, FileAccess.Read), every);
    }

    /// <summary>Make the log of the file with <paramref name="identity"/> in <paramref name="directory"/>, whose lock the caller holds. It has no unit yet.</summary>
    internal static TransactionLog Create(IHostMedium medium, string directory, PhysicalFileIdentity? identity)
    {
        string path = System.IO.Path.Combine(directory, TransactionLogFormat.LogName(identity));
        var file = medium.OpenTransient(path, FileMode.CreateNew, FileAccess.ReadWrite);
        if (!OperatingSystem.IsWindows()) HostFile.GiveTheDirectorysMode(file.SafeFileHandle, path);
        return Of(medium, path, file);
    }

    private static TransactionLog Of(IHostMedium medium, string path, FileStream file, List<LogSection>? every = null)
    {
        TransactionLog? log = null;
        try
        {
            log = new(medium, path, file, every);
            log.ReadFrom(0, 0);
            return log;
        }
        catch
        {
            if (log is null) file.Dispose();
            else log.Dispose();
            throw;
        }
    }

    /// <summary>Read what other run units have done to the log since this one last looked.</summary>
    internal void Refresh()
    {
        long length = _file.Length;
        if (length == _end && !_hasTornEnd && StandsAtTheEnd()) return;
        if (length > _end && _end > 0 && StandsAtTheEnd() && NameInTheFile() == _name) ReadFrom(_end, _check);
        else ReadFrom(0, 0);
    }

    private bool StandsAtTheEnd()
    {
        if (_end == 0) return true;
        Span<byte> check = stackalloc byte[ChainedUnits.CheckBytes];
        _file.Position = _end - check.Length;
        return _file.ReadAtLeast(check, check.Length, throwOnEndOfStream: false) == check.Length && BinaryPrimitives.ReadUInt32LittleEndian(check) == _check;
    }

    private static readonly int NameAt = ChainedUnits.HeadBytes + TransactionLogFormat.Magic.Length + sizeof(ushort);

    private Guid NameInTheFile()
    {
        Span<byte> name = stackalloc byte[16];
        _file.Position = NameAt;
        return _file.ReadAtLeast(name, name.Length, throwOnEndOfStream: false) == name.Length ? new(name) : Guid.Empty;
    }

    private void ReadFrom(long at, uint check)
    {
        if (at == 0) Forget();
        _open = null;
        (_end, _check) = (at, check);
        ChainedUnits.Read(_file, at, check, (unit, payload) =>
        {
            Take((Unit)unit.Kind, payload, unit.PayloadAt);
            if (_open is null) (_end, _check) = (unit.End, unit.Check);
        });
        _open = null;
        _hasTornEnd = _file.Length > _end;
        HasUnsyncedUnits = true;   // whoever wrote them may have died before his sync
    }

    private void Forget()
    {
        Sections.BeginAt(0);
        _decided.Clear();
        (Identity, _name, IsUnknown, HasHadSections, HasHadCreations, HasRefusedSync) = (null, Guid.Empty, false, false, false, false);
    }

    // ── What each unit says ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Take the next unit, whose <paramref name="payload"/> is in the log at <paramref name="at"/>. One that this version does not know, or that says nothing it could mean, makes the log
    /// <see cref="IsUnknown"/>, and nothing behind it is taken.</summary>
    private void Take(Unit kind, ReadOnlySpan<byte> payload, long at)
    {
        if (!IsUnknown) IsUnknown = !IsTaken(kind, payload, at);
    }

    private bool IsTaken(Unit kind, ReadOnlySpan<byte> payload, long at)
    {
        if (HasBegun == kind is Unit.Header) return false;
        switch (kind)
        {
            case Unit.Header: return TakesHeader(payload);
            case Unit.Records: return TakesRecords(payload, at);
            case Unit.Rewrites: return TakesRewrites(payload, at);
            case Unit.Section:
                if (LogSection.Decode(payload.ToArray(), at, _open ?? new(this)) is not { } section) return false;
                _open = null;
                if (section.IsRedo) Sections.BeginAt(section.Before?.Offset ?? section.Space?.Offset ?? Base);
                Sections.Add(section);
                _decided.Add(section.Id);
                HasHadSections = true;
                HasHadCreations |= section.Changes.Created is not null;
                return true;
            case Unit.Checkpoint when payload.Length == 8 && _open is null:
                Sections.BeginAt(BinaryPrimitives.ReadInt64LittleEndian(payload));
                HasRefusedSync = false;
                return true;
            case Unit.SyncRefused when _open is null: return HasRefusedSync = true;
        }
        if (_open is not null || Last is not { } last) return false;
        switch (kind)
        {
            case Unit.Space when LogSection.DecodeSpace(payload.ToArray()) is { } space:
                last.Space = space;
                return true;
            case Unit.SpaceMade when last.Space is { } made:
                last.Space = made with { IsMade = true, IsGivenBack = false, IsGone = false };
                return true;
            case Unit.SpaceGivenBack when last.Space is { } given:
                last.Space = given with { IsMade = false, IsGivenBack = true };
                return true;
            case Unit.SpaceIsGone when last.Space is { } gone:
                last.Space = gone with { IsGone = true };
                return true;
            case Unit.Others when payload.Length > sizeof(long) && last.Mark is { } mark:
                last.Followers.Add(new(0, at + sizeof(long), payload.Length - sizeof(long)));
                (last.Mark, last.IsMarked, last.Space) = (mark with { At = BinaryPrimitives.ReadInt64LittleEndian(payload) }, false, null);
                return true;
            case Unit.OldContentMarked when last.Mark is not null: return last.IsMarked = true;
            case Unit.Committed: return last.IsCommitted = true;
            case Unit.NotCommitted:
                _decided.Remove(last.Id);
                return last.IsNotCommitted = true;
            case Unit.Applied: return last.IsApplied = true;
            default: return false;
        }
    }

    private bool TakesHeader(ReadOnlySpan<byte> payload)
    {
        var magic = TransactionLogFormat.Magic;
        if (payload.Length != HeaderBytes || !payload.StartsWith(magic) || BinaryPrimitives.ReadUInt16LittleEndian(payload[magic.Length..]) != TransactionLogFormat.Version) return false;
        var rest = payload[(magic.Length + sizeof(ushort))..];
        (_name, Identity) = (new(rest[..16]), TransactionLogFormat.ReadIdentity(rest[16..]));
        Sections.BeginAt(BinaryPrimitives.ReadInt64LittleEndian(rest[(16 + TransactionLogFormat.IdentityBytes)..]));
        return true;
    }

    private static readonly int HeaderBytes = TransactionLogFormat.Magic.Length + sizeof(ushort) + 16 + TransactionLogFormat.IdentityBytes + 8 + 8;

    private bool TakesRecords(ReadOnlySpan<byte> payload, long at)
    {
        if (payload.Length < 4 || BinaryPrimitives.ReadInt32LittleEndian(payload) is not (>= 0 and var count) || payload.Length < 4 + (4L * count)) return false;
        _open ??= new(this);
        long bytes = 4 + (4L * count);
        for (int i = 0; i < count; i++)
        {
            int length = BinaryPrimitives.ReadInt32LittleEndian(payload[(4 + (4 * i))..]);
            if (length < 0 || bytes + length > payload.Length) return false;
            _open.AddAppended(at + bytes, length);
            bytes += length;
        }
        return bytes == payload.Length;
    }

    /// <summary>A WIRE VALUE: the bytes before the images of a rewrite.</summary>
    private const int RewriteHeadBytes = 8 + 8 + 4;

    private bool TakesRewrites(ReadOnlySpan<byte> payload, long at)
    {
        if (payload.Length < 4) return false;
        _open ??= new(this);
        int from = 4;
        for (int i = BinaryPrimitives.ReadInt32LittleEndian(payload); i > 0; i--)
        {
            if (payload.Length - from < RewriteHeadBytes) return false;
            var head = payload[from..];
            int length = BinaryPrimitives.ReadInt32LittleEndian(head[16..]);
            from += RewriteHeadBytes;
            if (length <= 0 || 2L * length > payload.Length - from) return false;
            _open.AddRewrite(new(BinaryPrimitives.ReadInt64LittleEndian(head), BinaryPrimitives.ReadInt64LittleEndian(head[8..]), at + from, length));
            from += 2 * length;
        }
        return from == payload.Length;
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
        }
    }

    private void Write(long position, ReadOnlySpan<byte> bytes)
    {
        if (position == _end) CutTheTornEnd();
        _hasTornEnd = true;
        _file.Position = position;
        _file.Write(bytes);
        HasUnsyncedUnits = true;
    }

    /// <summary>What stands behind the last whole statement of the log was never finished: whoever holds the lock removes it.</summary>
    internal void CutTheTornEnd()
    {
        if (!_hasTornEnd) return;
        _file.SetLength(_end);
        _hasTornEnd = false;
    }

    /// <summary>Take back everything behind <paramref name="place"/>, durably: the COMMIT whose section it was is not decided. Throws <see cref="IOException"/> when the host refuses, and then nobody
    /// can say whether it is.</summary>
    internal void CutBackTo(Place place)
    {
        _file.SetLength(place.End);
        ReadFrom(0, 0);
        Sync();
    }

    /// <summary>Everything before is over, and the medium knows it: the log is empty, and <see cref="Begin"/> follows.</summary>
    internal void Empty()
    {
        _file.SetLength(0);
        ReadFrom(0, 0);
    }

    /// <summary>Make every unit so far durable, whoever wrote it. Throws <see cref="IOException"/> when the host refuses.</summary>
    internal void Sync()
    {
        CutTheTornEnd();
        try { DoubtfulSyncs.Sync(_file, _doubt, HasRefusedSync, WriteAgain); }
        catch (IOException)
        {
            NoteTheRefusedSync();
            throw;
        }
        HasUnsyncedUnits = false;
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
        _medium.SyncDirectory(directory);
        _medium.SyncDirectory(System.IO.Path.GetDirectoryName(directory)!);
    }

    /// <inheritdoc/>
    public void Read(long position, Span<byte> into)
    {
        _file.Position = position;
        _file.ReadExactly(into);
    }

    // ── Who uses it ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>This run unit has the file open and will commit to it again: the log stays while there is such a one. The caller holds the directory's lock.</summary>
    internal void BecomeUser()
    {
        if (!_isUser) _isUser = _users.Hold(HostRegionLocks.LogUserByte, exclusive: false, wait: false) is RegionLockResult.Ok;
    }

    /// <summary>This run unit has the file open no more.</summary>
    internal void StopBeingUser()
    {
        if (_isUser) _users.Release(HostRegionLocks.LogUserByte);
        _isUser = false;
    }

    /// <summary>Whether another run unit uses the log. Not asked while this one does.</summary>
    internal bool HasOtherUsers => _users.HeldByAnother(HostRegionLocks.LogUserByte) is not RegionLockResult.Ok;

    /// <summary>Whether the log still has its name: a program of the operating system can have removed it.</summary>
    internal bool HasItsName => HostFile.IdentityAt(Path) is { } there ? there == HostFile.IdentityOf(_file.SafeFileHandle) : File.Exists(Path);

    /// <summary>Remove the log.</summary>
    internal void Remove() => _medium.RetireName(Path);

    /// <summary>Copy the log to a file beside it that nobody reads again, for the user, and say where.</summary>
    internal string KeepACopy()
    {
        string kept = System.IO.Path.Combine(System.IO.Path.GetDirectoryName(Path)!, TransactionLogFormat.OrphanPrefix + Guid.NewGuid().ToString("N"));
        using var copy = _medium.OpenTransient(kept, FileMode.CreateNew, FileAccess.ReadWrite);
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
    public void Dispose()
    {
        try { _users.Dispose(); }
        finally { _file.Dispose(); }
    }

    // ── A look without the lock ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether nothing is left to do in the log at <paramref name="path"/>, as its last unit says: everything of the last COMMIT is in the file. Asked by a program that has the file open since
    /// this start of the machine, before it reads what a COMMIT may be in the middle of writing, so it reads the end of the log alone and takes no lock. False when it cannot be told.</summary>
    internal static bool IsQuiet(IHostMedium medium, string path)
    {
        if (!File.Exists(path)) return true;
        try
        {
            using var file = medium.OpenTransient(path, FileMode.Open, FileAccess.Read);
            long length = file.Length;
            if (length == 0) return true;
            foreach (var (kind, payload) in new[] { (Unit.Applied, 0), (Unit.Checkpoint, 8) })
            {
                byte[] end = new byte[ChainedUnits.CheckBytes + ChainedUnits.Overhead + payload];
                if (length < end.Length) continue;
                file.Position = length - end.Length;
                file.ReadExactly(end);
                if (ChainedUnits.IsUnit(end.AsSpan(ChainedUnits.CheckBytes), (byte)kind, payload, BinaryPrimitives.ReadUInt32LittleEndian(end))) return true;
            }
            return false;
        }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return true; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return false; }
    }
}

/// <summary>
/// The files whose sync the host has refused. An operating system may forget what a refused sync did not write and answer the next one with success, so the next sync of such a file, by whichever part
/// of this process, first writes again what it is to make durable. The one place where that is remembered.
/// </summary>
internal static class DoubtfulSyncs
{
    private static readonly HashSet<string> Refused = [];

    /// <summary>What a file is remembered by.</summary>
    internal static string KeyOf(FileStream file, string path) => KeyOf(HostFile.IdentityOf(file.SafeFileHandle), path);

    /// <summary>What the file with <paramref name="identity"/> at <paramref name="path"/> is remembered by.</summary>
    internal static string KeyOf(PhysicalFileIdentity? identity, string path) => identity?.ToString() ?? path;

    private static bool Has(string key)
    {
        lock (Refused) return Refused.Contains(key);
    }

    /// <summary>Sync <paramref name="file"/>, after <paramref name="writeAgain"/> when its last sync was refused, here or, as its log says, in another process.</summary>
    internal static void Sync(FileStream file, string key, bool wasRefusedElsewhere, Action writeAgain)
    {
        if (wasRefusedElsewhere || Has(key)) writeAgain();
        try { file.Flush(flushToDisk: true); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            lock (Refused) Refused.Add(key);
            throw;
        }
        Forget(key);
    }

    /// <summary>Nothing rests on what the medium has of the file any more: it is as every file that no COMMIT has changed.</summary>
    internal static void Forget(string key)
    {
        lock (Refused) Refused.Remove(key);
    }
}
