// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Security.Cryptography;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>How the changes of a decided COMMIT went into one file.</summary>
internal enum ApplyResult
{
    /// <summary>They are in the file, and the medium has them.</summary>
    Done,

    /// <summary>Another program has changed what they were made to, so that nobody can tell what is right. The file is left as it is.</summary>
    LeftAlone,

    /// <summary>Another program holds a record that is to be rewritten. Nothing is wrong, and it is to be tried again.</summary>
    Busy,
}

/// <summary>
/// The changes of a decided transaction go into the physical file (§2023:14.9.7.4 GR3, <i>"permanently applies any changes made to the files"</i>): one routine for the run unit's own COMMIT, for
/// its later tries after a refusal, and for whoever finishes the COMMIT of a run unit that died (<see cref="PendingCommits"/>). It can stop at any point and be run again.
/// <para>THE APPENDED RECORDS go into a space that is made first and completed in place (<see cref="LoggedSpace"/>). Programs outside the transaction append to the file at any time, so records
/// that stand in it cannot be told from equal ones of theirs, and what a stopped COMMIT left cannot be cut off once something follows it. The space can: it is made by one write that lengthens the
/// file to its end, its last bytes are a mark that only this transaction has, and whatever others append lands behind it. While it is made and completed the byte at the end of the file
/// (<see cref="HostRegionLocks.AppendByte"/>) is held.</para>
/// </summary>
internal sealed class PlainFileCommit : IDisposable
{
    /// <summary>A WIRE VALUE: how many bytes at the end of the space mark it at most, the last being the true last byte of the records: a program that appends asks it whether the last line is
    /// ended.</summary>
    private const int LongestMark = LoggedSpace.RandomBytes + 1;

    private readonly TransactionLog _log;
    private readonly FileStream _data;
    private readonly bool _ownsData, _isOwner, _writesAgain;
    private readonly RegionLocks? _end;
    private readonly string _hostPath;
    private readonly long _position;
    private bool _holdsTheEnd, _isMeasured;

    /// <param name="log">The transaction's log.</param>
    /// <param name="hostPath">The physical file's absolute path.</param>
    /// <param name="data">A handle on it that reads and writes.</param>
    /// <param name="ownsData">Whether to close the handle at the end; one that is a connector's gets its position back.</param>
    /// <param name="writesAgain">A try before this one was refused. An operating system may forget what a refused sync did not write, and answer the next sync with success; so what stands in the
    /// file already is written once more.</param>
    /// <param name="isOwner">Whether the run unit of the transaction does it, which holds the locks of the records it rewrote.</param>
    internal PlainFileCommit(TransactionLog log, string hostPath, FileStream data, bool ownsData, bool isOwner, bool writesAgain = false)
    {
        (_log, _hostPath, _data, _ownsData, _isOwner, _writesAgain) = (log, hostPath, data, ownsData, isOwner, writesAgain);
        _position = ownsData || !data.CanSeek ? 0 : data.Position;
        _end = HostRegionLocks.OpenTheEnd(data, writable: true);
    }

    private LoggedChanges Changes => _log.Changes;

    /// <summary>What the medium must hold before the COMMIT may be decided: the images before, the replaced content, and what stands before the space for the appended records.
    /// <paramref name="measuresTheSpace"/>: that space is measured too, so that it and the decision are durable with one sync of the log, and the end of the file is held from here until the space is
    /// complete (<see cref="Apply"/>), or until this is disposed.</summary>
    internal void SyncBefore(bool measuresTheSpace)
    {
        if (measuresTheSpace) HoldTheEnd();   // first: what somebody appends after the sync would stand before the space and not be on the medium
        _data.Flush(flushToDisk: true);
        if (!measuresTheSpace) return;
        Measure();
        _isMeasured = true;
    }

    /// <summary>Bring every change into the file, and have the medium acknowledge it. Throws what the host refuses: the COMMIT is decided, so it is owed and tried again.</summary>
    internal ApplyResult Apply()
    {
        if (Changes.Replaced is not null || Changes.AppendedCount > 0)
        {
            HoldTheEnd();
            try
            {
                if (Changes is { Replaced: { } replaced, Space: null } && !CutTheReplacedContent(replaced)) return ApplyResult.LeftAlone;
                BringTheAppendedRecords();
            }
            finally { ReleaseTheEnd(); }
        }
        if (Rewrite() is var result and not ApplyResult.Done) return result;
        _data.Flush(flushToDisk: true);
        return ApplyResult.Done;
    }

    // ── The appended records ──────────────────────────────────────────────────────────────────────────────────────

    private void Measure()
    {
        long length = _data.Length;
        byte[] lead = Changes.AppendedCount == 0 || Changes.LineEnd is not { } rule ? [] : rule.OwedBehind(_data, length).ToArray();
        long records = Changes.AppendedLength + Changes.Others.Sum(o => (long)o.Length);
        _log.Space(length, lead.Length + records, RandomNumberGenerator.GetBytes(LoggedSpace.RandomBytes), lead);
    }

    private void BringTheAppendedRecords()
    {
        bool isMeasured = _isMeasured;
        _isMeasured = false;
        bool isMade = !isMeasured && Changes.Space is { } known && IsMade(known);
        if (!isMade && !isMeasured)
        {
            if (Changes.Space is { } torn) CutATornMark(torn);
            if (Changes.Replaced is null) _data.Flush(flushToDisk: true);
            Measure();
            _log.Sync();
        }
        var space = Changes.Space!;
        if (space.Length == 0) return;
        byte[] mark = MarkOf(space);
        try
        {
            if (!isMade) WriteAt(space.End - mark.Length, mark);
            if (!space.IsDurable)
            {
                _data.Flush(flushToDisk: true);
                _log.SpaceDurable();
            }
            _log.Sync();
            if (isMade) Complete(space, mark);
            else Fill(space, mark);
        }
        catch (IOException) when (!isMade)
        {
            GiveBack(space, mark);
            throw;
        }
    }

    /// <summary>Whether the space was made in this file, by whoever tried before.</summary>
    private bool IsMade(LoggedSpace space)
    {
        if (space.Length == 0) return true;
        bool isWhole = _data.Length >= space.End;
        byte[] mark = MarkOf(space);
        if (isWhole && mark.Length > 1 && StandsAt(space.End - mark.Length, mark)) return true;
        if (space.IsGivenBack) return false;
        if (space.IsDurable) return true;
        // The power failed: the length of the file was saved and the mark was not.
        if (isWhole && IsZero(space)) return true;
        return isWhole && mark.Length == 1 && StandsAt(space.Offset, mark);   // one byte has no room for a mark
    }

    private byte[] MarkOf(LoggedSpace space)
    {
        byte[] mark = new byte[(int)Math.Min(LongestMark, space.Length)];
        space.Random.AsSpan(0, mark.Length - 1).CopyTo(mark);
        ReadBody(space, space.Length - 1, mark.AsSpan(mark.Length - 1));
        return mark;
    }

    private bool StandsAt(long offset, ReadOnlySpan<byte> bytes)
    {
        byte[] have = new byte[bytes.Length];
        _data.Position = offset;
        return _data.ReadAtLeast(have, have.Length, throwOnEndOfStream: false) == have.Length && bytes.SequenceEqual(have);
    }

    private bool IsZero(LoggedSpace space)
    {
        byte[] piece = new byte[(int)Math.Min(space.Length, 1024 * 1024)];
        _data.Position = space.Offset;
        for (long at = 0; at < space.Length; at += piece.Length)
        {
            var part = piece.AsSpan(0, (int)Math.Min(piece.Length, space.Length - at));
            if (_data.ReadAtLeast(part, part.Length, throwOnEndOfStream: false) < part.Length || part.ContainsAnyExcept((byte)0)) return false;
        }
        return true;
    }

    /// <summary>This call made the space, and nothing stands in it but zeros and the mark: write it all, the mark's bytes last.</summary>
    private void Fill(LoggedSpace space, byte[] mark)
    {
        long beforeTheMark = space.Length - mark.Length;
        for (long at = 0; at < space.Length;)
        {
            long end = at < beforeTheMark ? Math.Min(at + LoggedChanges.LargestPiece, beforeTheMark) : space.Length;
            byte[] piece = new byte[(int)(end - at)];
            ReadBody(space, at, piece);
            WriteAt(space.Offset + at, piece);
            at = end;
        }
    }

    /// <summary>The space was there: complete it, one record at a time, front to back. One that another program has rewritten since is left, and what somebody has cut off since is not made
    /// again.</summary>
    private void Complete(LoggedSpace space, byte[] mark)
    {
        long markAt = space.Length - mark.Length;
        foreach (var (at, length) in Slots(space))
        {
            byte[] ours = new byte[length], have = new byte[length];
            _data.Position = space.Offset + at;
            if (_data.ReadAtLeast(have, length, throwOnEndOfStream: false) < length) return;
            ReadBody(space, at, ours);
            if (have.AsSpan().SequenceEqual(ours) && !_writesAgain) continue;
            bool isUnfinished = true;
            for (int i = 0; i < length && isUnfinished; i++)
                isUnfinished = have[i] == ours[i] || have[i] == 0 || (at + i >= markAt && have[i] == mark[(int)(at + i - markAt)]);
            if (isUnfinished) WriteAt(space.Offset + at, ours);
        }
    }

    /// <summary>The lead, the transaction's records and those of others behind them, as places in the space.</summary>
    private IEnumerable<(long At, int Length)> Slots(LoggedSpace space)
    {
        if (space.Lead.Length > 0) yield return (0, space.Lead.Length);
        for (int number = 0; number < Changes.AppendedCount; number++)
        {
            var (offset, length) = Changes.AppendedExtent(number);
            if (length > 0) yield return (space.Lead.Length + offset, length);
        }
        long at = space.Lead.Length + Changes.AppendedLength;
        foreach (var others in Changes.Others)
        {
            yield return (at, others.Length);
            at += others.Length;
        }
    }

    /// <summary>Fill <paramref name="into"/> with what belongs into the space from its byte <paramref name="at"/> on.</summary>
    private void ReadBody(LoggedSpace space, long at, Span<byte> into)
    {
        if (at < space.Lead.Length)
        {
            var lead = space.Lead.AsSpan((int)at);
            if (lead.Length > into.Length) lead = lead[..into.Length];
            lead.CopyTo(into);
            at += lead.Length;
            into = into[lead.Length..];
        }
        at -= space.Lead.Length;
        int read = Changes.ReadAppended(at, into);
        at += read - Changes.AppendedLength;
        into = into[read..];
        foreach (var others in Changes.Others)
        {
            if (into.IsEmpty) return;
            if (at < others.Length)
            {
                int taken = (int)Math.Min(others.Length - at, into.Length);
                Changes.ReadOthers(others, (int)at, into[..taken]);
                into = into[taken..];
                at += taken;
            }
            at -= others.Length;
        }
        if (!into.IsEmpty) throw new InvalidOperationException("the space is longer than what goes into it");
    }

    /// <summary>A refusal in the call that made the space, whose hold of the end still stands: while the space is the end of the file and its mark is whole, the file gets its old length, so that
    /// a full disk leaves it as it was. The log says so first: records that others write there later must not be taken for the space.</summary>
    private void GiveBack(LoggedSpace space, byte[] mark)
    {
        try
        {
            if (mark.Length == 1 || !(HoldsATornMark(space, mark) || (_data.Length == space.End && StandsAt(space.End - mark.Length, mark)))) return;
            _log.SpaceGivenBack();
            _log.Sync();
            _data.SetLength(space.Offset);
        }
        catch (IOException) { }   // the space stays, and the next try completes it
    }

    /// <summary>Whether the file ends in the middle of the mark: the host took a part of the write that makes the space, or a power failure left a part of it. Nothing of others stands behind
    /// it, and random bytes are nobody else's.</summary>
    private bool HoldsATornMark(LoggedSpace space, byte[] mark)
    {
        long at = space.End - mark.Length, have = _data.Length - at;
        return have > 0 && have < mark.Length && StandsAt(at, mark.AsSpan(0, (int)have));
    }

    private void CutATornMark(LoggedSpace space)
    {
        if (space.Length > 0 && HoldsATornMark(space, MarkOf(space))) _data.SetLength(space.Offset);
    }

    // ── Replaced content ──────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>OPEN OUTPUT replaced the content: cut it. What others have appended behind it since is no part of it (their WRITE statements were successful) and follows the transaction's
    /// records. A file that is shorter than the replaced content has been cut already, and what it holds came later. False when the file holds something else than the replaced content.</summary>
    private bool CutTheReplacedContent(LoggedReplacement replaced)
    {
        long length = _data.Length, old = replaced.Before.Length;
        if (old > 0 && length >= old)
        {
            if (!replaced.Before.IsPartlyAtTheStartOf(_data)) return false;
            long known = old + Changes.Others.Sum(o => (long)o.Length);
            if (length > known)
            {
                _data.Flush(flushToDisk: true);
                for (long at = known; at < length;)
                {
                    byte[] piece = new byte[(int)Math.Min(length - at, LoggedChanges.LargestPiece)];
                    _data.Position = at;
                    _data.ReadExactly(piece);
                    _log.Others(at, piece);
                    at += piece.Length;
                }
                _log.Sync();
            }
            _data.SetLength(0);
        }
        _data.Flush(flushToDisk: true);
        return true;
    }

    // ── Rewritten records ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Write each rewritten place that still holds what it held before. One that holds something else has been rewritten since. The settler of a dead run unit's COMMIT asks for the lock
    /// of each record, one at a time, so that the look and the write are one step for every other program.</summary>
    private ApplyResult Rewrite()
    {
        if (!Changes.HasRewrites) return ApplyResult.Done;
        using var locks = _isOwner ? null : HostRegionLocks.Open(_data.SafeFileHandle, _hostPath, writable: true);
        foreach (var rewrite in Changes.Rewrites)
        {
            long record = HostRegionLocks.RecordLockByte(rewrite.Ordinal.ToString(System.Globalization.CultureInfo.InvariantCulture));
            if (locks is not null && !HoldTheRecord(locks, record)) return ApplyResult.Busy;
            try
            {
                byte[] after = Changes.BytesAfter(rewrite);
                if (IsStillToBeRewritten(rewrite.Offset, Changes.BytesBefore(rewrite), after)) WriteAt(rewrite.Offset, after);
            }
            finally { locks?.Release(record); }
        }
        return ApplyResult.Done;
    }

    /// <summary>Whether the place holds the bytes <paramref name="before"/>, or a part of the medium's blocks of them and the rest of <paramref name="after"/>, which a power failure in the write
    /// leaves.</summary>
    private bool IsStillToBeRewritten(long offset, byte[] before, byte[] after)
    {
        byte[] have = new byte[before.Length];
        _data.Position = offset;
        if (_data.ReadAtLeast(have, have.Length, throwOnEndOfStream: false) < have.Length) return false;
        for (int at = 0, end; at < have.Length; at = end)
        {
            end = (int)Math.Min(have.Length, ((offset + at) / MediumBlock + 1) * MediumBlock - offset);
            var block = have.AsSpan(at..end);
            if (!block.SequenceEqual(before.AsSpan(at..end)) && !block.SequenceEqual(after.AsSpan(at..end))) return false;
        }
        return _writesAgain || !have.AsSpan().SequenceEqual(after);
    }

    /// <summary>The smallest unit that a medium writes whole or not at all.</summary>
    private const int MediumBlock = 512;

    private static bool HoldTheRecord(RegionLocks locks, long record)
    {
        for (int attempt = 0; attempt < SidecarLockFiles.PublishAttempts; attempt++)
        {
            SidecarLockFiles.PauseBeforeRetry(attempt);
            if (locks.Hold(record, exclusive: true, wait: false) != RegionLockResult.Held) return true;   // held, or a host without record locks
        }
        return false;
    }

    // ── The handle ────────────────────────────────────────────────────────────────────────────────────────────────

    private void WriteAt(long offset, ReadOnlySpan<byte> bytes)
    {
        _data.Position = offset;
        _data.Write(bytes);
        _data.Flush(flushToDisk: false);
    }

    private void HoldTheEnd()
    {
        if (_holdsTheEnd || _end is null) return;
        var answer = HostRegionLocks.HoldTheEnd(_end, () => _end.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false), isPatient: () => true);
        if (answer == RegionLockResult.Held) throw new IOException($"another program has locked '{_hostPath}'");
        _holdsTheEnd = answer == RegionLockResult.Ok;
    }

    private void ReleaseTheEnd()
    {
        if (!_holdsTheEnd) return;
        _holdsTheEnd = false;
        _end!.Release(HostRegionLocks.AppendByte);
    }

    public void Dispose()
    {
        ReleaseTheEnd();
        _end?.Dispose();
        if (_ownsData) _data.Dispose();
        else if (_data.CanSeek) _data.Position = _position;
    }
}
