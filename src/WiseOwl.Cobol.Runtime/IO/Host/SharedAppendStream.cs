// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The append semantics the operating environment has and .NET's <c>FileMode.Append</c> does not: every write
/// lands at the physical end of the file as it stands at that moment, not at an offset captured when the
/// handle was opened. It exists for ISO §2023:14.9.51.4 GR19, <i>"If two or more file connectors for a sequential
/// file add records by sharing the physical file after opening it in extend mode, the added records follow the
/// records present in the physical file when it was opened, but are otherwise in an undefined order"</i>: only
/// the ORDER between two sharing connectors is undefined, so neither may land on top of the other's record.
/// <para>Opened only through <see cref="HostFile.OpenConnectorWriteStream"/>, and only for a connector whose
/// §2023:9.1.15 file lock admits another writer: one that holds the only writable handle there is cannot race
/// anything and does not pay the repositioning.</para>
/// <para>The look for the end and the write are one step to every other connector: two that found the same end would write one record over the other's. Two things make them one,
/// and each is enough. The host puts every write at the end by itself (<see cref="AppendsByItself"/>). And <see cref="HostRegionLocks.AppendByte"/> is held, which is taken here,
/// where the end is found, so that whatever sends a connector's areas (a WRITE, a CLOSE, a pause, the end of the process) has it. It is the innermost lock: no other lock is
/// waited for while it is held. The byte also keeps out a COMMIT that is putting its records there, which the first does not, and lets what the host took of a refused write be cut off
/// again.</para>
/// <para>A host with no byte locks has the first alone (<see cref="HostRegionLocks.OpenTheEnd"/>, docs/conformance DOC-A.1-75), and so has a statement that another program's lock on the
/// whole file keeps from the byte. Where neither is to be had a record whose WRITE is in progress is not written and its statement is unsuccessful: it could lie over another's, and
/// nobody would be told. Only when the process ends are the records sent without either: kept back they would be lost for certain, and what holds the byte then is a connector that was
/// stopped in the middle of its write.</para>
/// </summary>
internal sealed class SharedAppendStream : Stream
{
    private readonly FileStream _inner;

    /// <summary>The endpoint of <see cref="HostRegionLocks.AppendByte"/> on this stream's own handle.</summary>
    private readonly RegionLocks? _end;

    private readonly Func<RegionLockResult> _askForTheEnd;
    private readonly Func<bool> _isPatient, _isEndingNow;

    /// <summary>The stream over <paramref name="inner"/>, a handle that writes nowhere but at the end of the file from now on.</summary>
    internal SharedAppendStream(FileStream inner)
    {
        _inner = inner;
        IsOnADevice = inner.SafeFileHandle.Type != FileHandleType.RegularFile;
        AppendsByItself = !IsOnADevice && UnixAppend.Begin(inner.SafeFileHandle);
        _end = HostRegionLocks.OpenTheEnd(inner, writable: true);
        (_askForTheEnd, _isPatient, _isEndingNow) = (AskForTheEnd, () => !AppendsByItself, () => IsEnding);
    }

    /// <summary>Whether the host puts each write of this handle at the end of the file as it stands, whatever offset the write names.</summary>
    internal bool AppendsByItself { get; }

    /// <summary>Whether the stream is on a device or a pipe: it has no end that two writers could both find.</summary>
    internal bool IsOnADevice { get; }

    /// <summary>The process is being ended while this stream's connector still has records: nothing is waited for without a bound, on any thread.</summary>
    internal bool IsEnding { get => _isEnding; set => _isEnding = value; }

    private volatile bool _isEnding;

    /// <summary>What to do about a last record that another writer left; null for a file whose records nobody told of.</summary>
    internal LastRecord? LastRecord { get; set; }

    /// <summary>Where this stream's last write ended; -1 before the first.</summary>
    private long _writtenTo = -1;

    /// <summary>The whole point. Reposition at the current end, then write: another connector's record may
    /// have arrived since this stream's last write, and §2023:14.9.51.4 GR19 puts this record after it. What the host took of a write it
    /// refused is cut off again: the WRITE was unsuccessful, and no reader may find a part of its record.</summary>
    public override void Write(byte[] buffer, int offset, int count)
    {
        using var end = HoldTheEnd();
        long at = IsOnADevice ? 0 : _inner.Seek(0, SeekOrigin.End);
        try { _inner.Write(buffer, offset, count); }
        catch (IOException) when (!IsOnADevice)
        {
            CutBackTo(at, buffer.AsSpan(offset, count), end.IsHeld);
            throw;
        }
        _writtenTo = at + count;
        LastRecord?.IsAt(_writtenTo);
    }

    /// <summary>Hold the end of the file until the answer is disposed: a caller that asks a question about it, and writes what the answer decides, does both under one hold. Holds of
    /// this stream nest, on any of its threads. Another program's lock on the whole file is waited out for a bounded time where the host does not append by itself. Throws
    /// <see cref="IOException"/> where nothing keeps another writer from the end (the class remarks).
    /// <para>The last record is whole then, as far as anybody can make it so (<see cref="LastRecord"/>): the question and the write are about the end of the file that records are added at. What a dead
    /// writer left of a record is filled up or cut off.</para></summary>
    internal EndHeld HoldTheEnd()
    {
        for (bool hasEntered = false; ; hasEntered = true)
        {
            var held = HoldTheEndAsItIs();
            if (LastRecord is not { } last || IsOnADevice || _holds > 1 || _inner.Length is var length && length == _writtenTo) return held;
            if (!held.IsHeld)
            {
                if (!IsEnding) WaitForAWholeEnd(last);
                return held;
            }
            bool isWhole = false;
            try
            {
                bool isOfACommit = !hasEntered && last.MayBeOfAnUnfinishedCommit();
                if (!isOfACommit) MakeTheLastRecordWhole(last, length);
                if (!isOfACommit || IsEnding)
                {
                    isWhole = true;
                    return held;
                }
            }
            finally
            {
                if (!isWhole) held.Dispose();
            }
            last.Finish();   // which needs the end itself
        }
    }

    /// <summary>The end is held, so no living program of this runtime is in the middle of its write there. That holds for one that takes no byte too: only a program that no lock keeps away writes
    /// without it, and then this one does not have the byte either. Another tool is seen by what it writes (<see cref="EndOfTheRecords.Cut"/>).</summary>
    private void MakeTheLastRecordWhole(LastRecord last, long length)
    {
        if (last.LackingBehind(length) is > 0 and var lacking)
        {
            _inner.Seek(0, SeekOrigin.End);
            _inner.Write(new byte[lacking]);
            _inner.Flush();
            _writtenTo = length + lacking;
        }
        else if (last.EndBehind(_inner, length) is var end && end < length) _writtenTo = last.CutBehind(_inner, end);
    }

    /// <summary>Without the byte nobody knows whether an unfinished record at the end has a living writer: it is waited for, for about a second in all, and never cut off.</summary>
    private void WaitForAWholeEnd(LastRecord last)
    {
        for (int wait = 1; ; wait *= 2)
        {
            try
            {
                long length = _inner.Length;
                if (last.EndBehind(_inner, length) == length) return;
            }
            catch (TornRecordException) when (wait <= LongestWaitForAWholeEnd) { }
            if (wait > LongestWaitForAWholeEnd) throw new IOException($"'{_inner.Name}' ends in an unfinished record, and nothing keeps its writer away: no record can be added behind it");
            Thread.Sleep(wait);
        }
    }

    /// <summary>The last and longest of the doubling waits for another program's record to be whole, in milliseconds.</summary>
    internal const int LongestWaitForAWholeEnd = 512;

    private EndHeld HoldTheEndAsItIs()
    {
        if (_end is not null && HostRegionLocks.HoldTheEnd(_end, _askForTheEnd, _isPatient, _isEndingNow) == RegionLockResult.Ok) return new EndHeld(this);
        if (IsOnADevice || AppendsByItself || IsEnding) return default;
        throw new IOException($"nothing keeps two writers of '{_inner.Name}' apart: the host gives no lock, or another program has locked the whole file (DOC-A.1-75)");
    }

    private RegionLockResult AskForTheEnd()
    {
        lock (_end!)
        {
            if (_holds == 0 && _end.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false) is var answer and not RegionLockResult.Ok) return answer;
            _holds++;
            return RegionLockResult.Ok;
        }
    }

    /// <summary>How many holds of the end are not given back.</summary>
    private int _holds;

    /// <summary>A hold of the end of the file, given back once by its owner.</summary>
    internal readonly struct EndHeld(SharedAppendStream? stream) : IDisposable
    {
        /// <summary>Whether <see cref="HostRegionLocks.AppendByte"/> is held; else the host's own append keeps the writers apart.</summary>
        internal bool IsHeld => stream is not null;

        /// <inheritdoc/>
        public void Dispose()
        {
            if (stream is null) return;
            lock (stream._end!)
                if (--stream._holds == 0) stream._end.Release(HostRegionLocks.AppendByte);
        }
    }

    /// <summary>Ask <paramref name="question"/> while no connector is in the middle of a write at the end of the file behind <paramref name="file"/>: a host may show the length of a file that
    /// grows before all of a write is in it. <paramref name="file"/> is a handle of the caller's own, open for reading. Where the byte cannot be had the question is asked all the
    /// same.</summary>
    internal static T BetweenWrites<T>(FileStream file, Func<T> question)
    {
        using var end = HostRegionLocks.OpenTheEnd(file, writable: false);
        if (end is not null) HostRegionLocks.HoldTheEnd(end, () => end.Hold(HostRegionLocks.AppendByte, exclusive: false, wait: false));
        return question();
    }

    /// <summary>Cut what the host took of the refused write of <paramref name="records"/> at <paramref name="at"/> off the file. No other connector appends meanwhile where the end is
    /// held (<paramref name="isHeld"/>); where it is not, what is cut is looked at first. A file that is longer than a part of the write can make it has another program's bytes, and is left
    /// as it is. A host that refuses the cut leaves the part.</summary>
    private void CutBackTo(long at, ReadOnlySpan<byte> records, bool isHeld)
    {
        try
        {
            long part = _inner.Length - at;
            if (part > 0 && part < records.Length && (isHeld || Holds(at, records[..(int)part]))) _inner.SetLength(at);
            _inner.Position = at;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
    }

    private bool Holds(long at, ReadOnlySpan<byte> part)
    {
        using var file = HostFile.OpenAuxiliary(_inner.Name, FileMode.Open, FileAccess.Read);
        byte[] there = new byte[part.Length];
        file.Position = at;
        return file.ReadAtLeast(there, there.Length, throwOnEndOfStream: false) == there.Length && part.SequenceEqual(there);
    }

    /// <summary>The host stream this one writes through (<see cref="HostFile.FileOf"/>): its handle and the access the
    /// host granted it. Read those; never write through it, because a write that skips <see cref="Write(byte[], int, int)"/>
    /// skips the repositioning that is this type's reason to exist.</summary>
    internal FileStream Host => _inner;

    /// <inheritdoc/>
    public override void Write(ReadOnlySpan<byte> buffer) => Write(buffer.ToArray(), 0, buffer.Length);

    /// <inheritdoc/>
    public override void WriteByte(byte value) => Write([value], 0, 1);

    /// <inheritdoc/>
    public override void Flush() => _inner.Flush();
    /// <inheritdoc/>
    public override bool CanRead => false;
    /// <inheritdoc/>
    public override bool CanSeek => false;   // the position is not the caller's to choose, see Write
    /// <inheritdoc/>
    public override bool CanWrite => true;
    /// <inheritdoc/>
    public override long Length => _inner.Length;
    /// <inheritdoc/>
    public override long Position { get => _inner.Position; set => throw new NotSupportedException(); }
    /// <inheritdoc/>
    public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
    /// <inheritdoc/>
    public override void SetLength(long value) => throw new NotSupportedException();
    /// <inheritdoc/>
    public override int Read(byte[] buffer, int offset, int count) => throw new NotSupportedException();

    /// <inheritdoc/>
    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            _inner.Dispose();
            LastRecord?.Dispose();
        }
        base.Dispose(disposing);
    }
}
