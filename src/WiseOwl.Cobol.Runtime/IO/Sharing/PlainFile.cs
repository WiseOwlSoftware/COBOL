// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// A plain file (sequential, line sequential, print) as a COMMIT and those who finish one work on it: every write of theirs, its end (<see cref="HostRegionLocks.AppendByte"/>), the locks of its
/// records, and its sync.
/// </summary>
internal sealed class PlainFile : IDisposable
{
    private const int PieceBytes = 1024 * 1024;

    private readonly FileStream _file;
    private readonly bool _isBorrowed;
    private readonly string _hostPath, _doubt;
    private readonly RegionLocks? _end;
    private readonly long _position;
    private RegionLocks? _records;
    private int _holdsOfTheEnd;

    /// <param name="hostPath">The physical file's absolute path.</param>
    /// <param name="file">A handle on it that reads and writes.</param>
    /// <param name="isBorrowed">Whether the handle is a connector's of this run unit. It gets its position back at the end, and stays open; and the run unit has the lock of every record that it
    /// rewrote.</param>
    internal PlainFile(string hostPath, FileStream file, bool isBorrowed)
    {
        (_hostPath, _file, _isBorrowed) = (hostPath, file, isBorrowed);
        _position = isBorrowed && file.CanSeek ? file.Position : 0;
        _end = HostRegionLocks.OpenTheEnd(file, writable: true);
        _doubt = DoubtfulSyncs.KeyOf(file, hostPath);
    }

    /// <summary>Which physical file it is.</summary>
    internal PhysicalFileIdentity? Identity => HostFile.IdentityOf(_file.SafeFileHandle);

    /// <summary>The handle.</summary>
    internal FileStream Handle => _file;

    internal long Length => _file.Length;

    /// <summary>Fill <paramref name="into"/> from <paramref name="offset"/> on; returns how many bytes there were.</summary>
    internal int ReadAt(long offset, Span<byte> into)
    {
        _file.Position = offset;
        return _file.ReadAtLeast(into, into.Length, throwOnEndOfStream: false);
    }

    internal void WriteAt(long offset, ReadOnlySpan<byte> bytes)
    {
        _file.Position = offset;
        _file.Write(bytes);
        _file.Flush(flushToDisk: false);
    }

    internal void SetLength(long length) => _file.SetLength(length);

    // ── Durable ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Make everything in the file durable. After a refused sync the places are written again first that the sections of <paramref name="log"/> have put bytes into since its last checkpoint:
    /// what came before is on the medium.</summary>
    internal void Sync(TransactionLog? log)
    {
        try { DoubtfulSyncs.Sync(_file, _doubt, log is { HasRefusedSync: true }, () => WriteAgain(log)); }
        catch (IOException)
        {
            log?.NoteTheRefusedSync();
            throw;
        }
    }

    private void WriteAgain(TransactionLog? log)
    {
        if (log is null) throw new IOException($"the medium has refused what '{_hostPath}' holds, and nothing says which bytes it lacks");
        using var reader = log.ReadWithEverySection(out var sections);
        if (sections.Any(static s => s.Mark is not null)) SetLength(Length);   // the cut of the old content too
        byte[] piece = new byte[PieceBytes];
        foreach (var (from, to) in sections.SelectMany(PlacesOf))
            for (long at = from; at < to; at += piece.Length)
            {
                int read = ReadAt(at, piece.AsSpan(0, (int)Math.Min(piece.Length, to - at)));
                if (read == 0) break;
                WriteAt(at, piece.AsSpan(0, read));
            }
    }

    /// <summary>The places of a space that was given back belong to others.</summary>
    private static IEnumerable<(long From, long To)> PlacesOf(LogSection section)
    {
        if (section.Mark is { } mark) yield return (mark.At, mark.At + mark.Bytes(section.Changes.Form ?? default).Length);
        if (section.Before is { } before) yield return (before.Offset, before.Offset + before.Length);
        if (section.Space is { IsGivenBack: false } space) yield return (space.Offset, space.End);
        foreach (var rewrite in section.Changes.Rewrites) yield return (rewrite.Offset, rewrite.End);
    }

    // ── Its end ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Keep every other program from adding records until the answer is disposed. Holds nest. Throws <see cref="IOException"/> when another program has locked the whole file.</summary>
    internal EndHold HoldTheEnd()
    {
        if (_holdsOfTheEnd == 0 && _end is not null
            && HostRegionLocks.HoldTheEnd(_end, () => _end.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false), isPatient: () => true) is RegionLockResult.Held)
            throw new IOException($"another program has locked '{_hostPath}'");
        _holdsOfTheEnd++;
        return new(this);
    }

    private void ReleaseTheEnd()
    {
        if (--_holdsOfTheEnd == 0) _end?.Release(HostRegionLocks.AppendByte);
    }

    /// <summary>A hold of the end of the file.</summary>
    internal sealed class EndHold(PlainFile file) : IDisposable
    {
        private bool _isReleased;

        public void Dispose()
        {
            if (_isReleased) return;
            _isReleased = true;
            file.ReleaseTheEnd();
        }
    }

    /// <summary>Cut what a dead writer left of a record of <paramref name="form"/> at the end of the file (<see cref="EndOfTheRecords.Cut"/>). The end is held. Throws
    /// <see cref="TornRecordException"/> for a file that is damaged.</summary>
    /// <param name="from">Where the log says that a record begins, which is not so any more when somebody has written the file anew; null when no log says anything.</param>
    /// <param name="form">What tells the records apart.</param>
    /// <param name="log">The log of the transactions, for the sync.</param>
    internal void CutTheUnfinishedRecord(long? from, RecordForm form, TransactionLog? log)
    {
        long length = Length;
        if (form.Kind is not RecordFormKind.Framed || from == length) return;
        long end = EndBehind(length);
        if (end < length) EndOfTheRecords.Cut(_file, end, EndBehind, _hostPath, () => Sync(log));

        long EndBehind(long all) => RecordFraming.EndOfTheRecords(ReadAt, from <= all ? from : null, all, form);
    }

    // ── Its records ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Do <paramref name="body"/> while nobody else can rewrite the record with number <paramref name="ordinal"/>; false, with nothing done, when another program keeps its lock. One record at
    /// a time, for a moment, so it is no part of any order of locks. The run unit of the COMMIT holds the locks of the records that it rewrote.</summary>
    internal bool WithTheRecord(long ordinal, Action body)
    {
        if (_isBorrowed)
        {
            body();
            return true;
        }
        var locks = _records ??= HostRegionLocks.Open(_file.SafeFileHandle, _hostPath, writable: true);
        long record = HostRegionLocks.RecordLockByte(ordinal.ToString(CultureInfo.InvariantCulture));
        for (int attempt = 0; ; attempt++)
        {
            if (attempt == SidecarLockFiles.PublishAttempts) return false;
            SidecarLockFiles.PauseBeforeRetry(attempt);
            if (locks.Hold(record, exclusive: true, wait: false) != RegionLockResult.Held) break;   // held, or a host without record locks
        }
        try { body(); }
        finally { locks.Release(record); }
        return true;
    }

    /// <inheritdoc/>
    public void Dispose()
    {
        if (_holdsOfTheEnd > 0) _end?.Release(HostRegionLocks.AppendByte);
        _holdsOfTheEnd = 0;
        _end?.Dispose();
        _records?.Dispose();
        if (!_isBorrowed) _file.Dispose();
        else if (_file.CanSeek) _file.Position = _position;
    }
}
