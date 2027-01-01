// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Host;
using Unit = WiseOwl.Cobol.Runtime.IO.Sharing.TransactionLogFormat.Unit;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// What the transaction log of one physical file says (<see cref="TransactionLogFormat"/>), for whoever reads it. Nothing here changes the log, and a log that is only looked at is open for reading
/// alone: whoever does not hold the lock of its directory has no more than this. Who holds it has a <see cref="TransactionLog"/>.
/// <para><b>What a reader without the lock may conclude.</b> Units are added at the end, one COMMIT after the other, and the closing unit of a section comes last. So a section that is in the log is
/// whole, whatever stands behind it; and behind the last whole unit may stand one that a living program is writing at this moment. That says nothing about it, and nothing about an earlier COMMIT: of
/// that one the section was whole when its run unit gave the lock up or died, or it never will be.</para>
/// </summary>
internal class TransactionLogView : ITransactionLogBytes, IDisposable
{
    private protected readonly IHostMedium Medium;

    /// <summary>The open log. What changes it goes through <see cref="TransactionLog"/>, which asks for the lock.</summary>
    private readonly FileStream _file;

    /// <summary>What the log is remembered by when a sync of it is refused.</summary>
    private protected readonly string Doubt;

    /// <summary>Where the last statement of the log ends and the check of its last unit: a section whose closing unit is missing is behind it, and counts for nothing.</summary>
    private protected long _end;
    private protected uint _check;

    /// <summary>Where the closing unit of the last section ends, and its check.</summary>
    private protected (long End, uint Check) _section;

    /// <summary>The file may have bytes behind <see cref="_end"/>.</summary>
    private protected bool _hasTornEnd;

    private protected Guid _name;
    private protected LoggedChanges? _open;

    private protected TransactionLogView(IHostMedium medium, string path, FileStream file, List<LogSection>? every)
    {
        (Medium, Path, _file, Sections) = (medium, path, file, new(every));
        Doubt = DoubtfulSyncs.KeyOf(file, path);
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

    /// <summary>A sync of the file or of the log was refused since the last checkpoint, by whichever run unit.</summary>
    internal bool HasRefusedSync { get; private set; }

    private readonly HashSet<TransactionId> _decided = [];

    /// <summary>Whether the log says that transaction <paramref name="id"/> was committed, before the last checkpoint or since.</summary>
    internal bool HasDecided(TransactionId id) => _decided.Contains(id);

    private readonly HashSet<TransactionId> _decidedForOthers = [];

    /// <summary>The transactions that the log says were committed, and that other files may ask for.</summary>
    internal IReadOnlyCollection<TransactionId> DecidedForOthers => _decidedForOthers;

    /// <summary>The bytes of the log.</summary>
    internal long Length => _end;

    /// <summary>Whether the log has its first unit. One that has not is being made, or is begun anew.</summary>
    internal bool HasBegun => _name != Guid.Empty;

    // ── Reading it ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>Read the log at <paramref name="path"/> as it is now; null when there is none. Throws <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> when the host does not
    /// give it.</summary>
    /// <param name="medium">The run unit's host medium.</param>
    /// <param name="path">The log's path.</param>
    /// <param name="every">Takes every section since the last checkpoint; null: nobody asks for them.</param>
    internal static TransactionLogView? LookAt(IHostMedium medium, string path, List<LogSection>? every = null) =>
        OpenTheFile(medium, path, FileAccess.Read) is { } file ? Read(file, f => new TransactionLogView(medium, path, f, every)) : null;

    private protected static FileStream? OpenTheFile(IHostMedium medium, string path, FileAccess access)
    {
        try { return medium.OpenTransient(path, FileMode.Open, access); }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return null; }
    }

    private protected static T Read<T>(FileStream file, Func<FileStream, T> open) where T : TransactionLogView
    {
        T? log = null;
        try
        {
            log = open(file);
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

    private protected void ReadFrom(long at, uint check)
    {
        if (at == 0) Forget();
        _open = null;
        (_end, _check) = (at, check);
        ChainedUnits.Read(_file, at, check, (unit, payload) =>
        {
            Take((Unit)unit.Kind, payload, unit.PayloadAt);
            if (_open is null) (_end, _check) = (unit.End, unit.Check);
            if ((Unit)unit.Kind is Unit.Section) _section = (unit.End, unit.Check);
        });
        _open = null;
        _hasTornEnd = _file.Length > _end;
    }

    private void Forget()
    {
        Sections.BeginAt(0);
        _decided.Clear();
        _decidedForOthers.Clear();
        (Identity, _name, IsUnknown, HasHadSections, HasHadCreations, HasRefusedSync) = (null, Guid.Empty, false, false, false, false);
    }

    /// <inheritdoc/>
    public void Read(long position, Span<byte> into)
    {
        _file.Position = position;
        _file.ReadExactly(into);
    }

    /// <summary>What this log says is on the medium from here on. It needs no lock, because a sync changes nothing that anybody reads; but what the host has refused once must be written again, and that
    /// is for the holder of the lock. Throws <see cref="IOException"/> then, and when the host refuses it now.</summary>
    internal void MakeDurable()
    {
        using var file = Medium.OpenTransient(Path, FileMode.Open, FileAccess.ReadWrite);   // a host may sync only through a handle that could write
        DoubtfulSyncs.Sync(file, Doubt, HasRefusedSync, () => throw new IOException($"the medium has refused what '{Path}' says, and only the holder of its lock may write it again"));
    }

    /// <inheritdoc/>
    public virtual void Dispose() => _file.Dispose();

    // ── What each unit says ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Take the next unit, whose <paramref name="payload"/> is in the log at <paramref name="at"/>. One that this version does not know, or that says nothing it could mean, makes the log
    /// <see cref="IsUnknown"/>, and nothing behind it is taken.</summary>
    private protected void Take(Unit kind, ReadOnlySpan<byte> payload, long at)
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
                if (section.Others.Count > 0 && !section.IsRedo) _decidedForOthers.Add(section.Id);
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
                _decidedForOthers.Remove(last.Id);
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

    private protected static readonly int HeaderBytes = TransactionLogFormat.Magic.Length + sizeof(ushort) + 16 + TransactionLogFormat.IdentityBytes + 8 + 8;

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
    private protected const int RewriteHeadBytes = 8 + 8 + 4;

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
