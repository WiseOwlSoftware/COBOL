// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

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
/// <para>The look for the end and the write are one step to every other connector: two that found the same end would write one record over the other's. They are
/// one step under <see cref="HostRegionLocks.AppendByte"/>, which is taken here, where the end is found, so that whatever sends a connector's areas (a WRITE, a CLOSE, a pause, a COMMIT, the
/// end of the process) has it. It is the innermost lock: no other lock is asked for while it is held. A host with no byte locks (<see cref="HostRegionLocks.OpenTheEnd"/>)
/// does not carry it; there the entry mutex, which the statement holds, is what keeps two writers apart (docs/conformance DOC-A.1-75). Where the byte cannot be had, because
/// the file system has no locks or because another program has locked the whole file (<see cref="HostRegionLocks.HoldTheEnd"/>), the entry mutex or the transaction serves as well
/// (<see cref="HoldsApart"/>). Without one of them a record whose WRITE is in progress is not written and its statement is unsuccessful: it could lie over another's, and nobody
/// would be told. Records whose WRITE was successful are sent all the same (<see cref="OwesRecords"/>): kept back they would be lost for certain.</para>
/// </summary>
internal sealed class SharedAppendStream(FileStream inner) : Stream
{
    private readonly FileStream _inner = inner;

    /// <summary>The endpoint of <see cref="HostRegionLocks.AppendByte"/> on this stream's own handle.</summary>
    private readonly RegionLocks? _end = HostRegionLocks.OpenTheEnd(inner, writable: true);

    /// <summary>Whether the stream is on a device or a pipe: it has no end that two writers could both find, and none that a ROLLBACK cuts back.</summary>
    internal bool IsOnADevice { get; } = inner.SafeFileHandle.Type != FileHandleType.RegularFile;

    /// <summary>Whether the connector holds something else that keeps every other writer from the end of the file: the entry mutex, or its run unit's transaction.</summary>
    internal Func<bool> HoldsApart { get; set; } = static () => false;

    /// <summary>Whether the connector's areas hold records whose WRITE was successful.</summary>
    internal Func<bool> OwesRecords { get; set; } = static () => false;

    /// <summary>The process is being ended while this stream's connector still has records: nothing is waited for without a bound, on any thread.</summary>
    internal bool IsEnding { get => _isEnding; set => _isEnding = value; }

    private volatile bool _isEnding;

    /// <summary>The whole point. Reposition at the current end, then write: another connector's record may
    /// have arrived since this stream's last write, and §2023:14.9.51.4 GR19 puts this record after it. What the host took of a write it
    /// refused is cut off again: the WRITE was unsuccessful, and no reader may find a part of its record.</summary>
    public override void Write(byte[] buffer, int offset, int count)
    {
        using var end = HoldTheEnd();
        _inner.Seek(0, SeekOrigin.End);
        if (ReleaseStart < 0) ReleaseStart = _inner.Position;
        long at = _inner.Position;
        try { _inner.Write(buffer, offset, count); }
        catch (IOException)
        {
            CutBackTo(at, count);
            throw;
        }
    }

    /// <summary>Hold the end of the file until the answer is disposed: a caller that asks a question about it, and writes what the answer decides, does both under one hold. Holds of
    /// this stream nest, on any of its threads. Another program's lock on the whole file is waited out for a bounded time, except where the entry mutex or the transaction serves as well and
    /// the host lets the write through such a lock; Windows refuses the write itself. Throws <see cref="IOException"/> where nothing keeps another writer from the end (the class remarks).</summary>
    internal IDisposable HoldTheEnd()
    {
        if (_end is not null && HostRegionLocks.HoldTheEnd(_end, AskForTheEnd, isPatient: () => HostFile.ShareModesAreMandatory || !HoldsApart(), isEnding: () => IsEnding) == RegionLockResult.Ok) return new EndHeld(this);
        if (IsOnADevice || HoldsApart() || OwesRecords()) return new EndHeld(null);
        throw new IOException($"nothing keeps two writers of '{_inner.Name}' apart: the host gives no lock, or another program has locked the whole file (DOC-A.1-75)");
    }

    /// <summary><see cref="HoldTheEnd"/> for a question about the end and the claim that follows from it (<see cref="EndClaim"/>). Null where another program has locked the whole file, and
    /// where the host has no lock here; <paramref name="answer"/> tells the two apart, <see cref="RegionLockResult.Held"/> for the program's lock and
    /// <see cref="RegionLockResult.Unavailable"/> for the host.</summary>
    internal IDisposable? TryHoldTheEnd(out RegionLockResult answer)
    {
        answer = _end is null ? RegionLockResult.Unavailable : HostRegionLocks.HoldTheEnd(_end, AskForTheEnd, isEnding: () => IsEnding);
        return answer == RegionLockResult.Ok ? new EndHeld(this) : null;
    }

    /// <summary>Whether claims on the end of the file are made here (<see cref="HostRegionLocks.HasClaims"/>).</summary>
    internal bool HasClaims => _end is not null;

    /// <summary>Whether this stream holds the end of the file.</summary>
    internal bool HoldsTheEnd => Volatile.Read(ref _holds) > 0;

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

    private sealed class EndHeld(SharedAppendStream? stream) : IDisposable
    {
        private SharedAppendStream? _stream = stream;

        public void Dispose()
        {
            if (Interlocked.Exchange(ref _stream, null) is not { _end: { } end } held) return;
            lock (end)
                if (--held._holds == 0) end.Release(HostRegionLocks.AppendByte);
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

    /// <summary>Cut the part of a refused write of <paramref name="count"/> bytes that begins at <paramref name="at"/> off the file. No other
    /// connector appends meanwhile (<see cref="Write(byte[], int, int)"/> holds the end of the file), and a file that
    /// is longer than a part of the write can make it has got another program's bytes: it is left as it is. A host that refuses the cut leaves the part.</summary>
    private void CutBackTo(long at, int count)
    {
        try
        {
            long part = _inner.Length - at;
            if (part > 0 && part < count) _inner.SetLength(at);
            _inner.Position = at;
        }
        catch (IOException) { }
    }

    /// <summary>The host stream this one writes through (<see cref="HostFile.FileOf"/>): its handle and the access the
    /// host granted it. Read those; never write through it, because a write that skips <see cref="Write(byte[], int, int)"/>
    /// skips the repositioning that is this type's reason to exist.</summary>
    internal FileStream Host => _inner;

    /// <summary>The offset at which the first write since the last <see cref="NextRelease"/> landed, or -1 when
    /// nothing has been written since: the physical place of the record a connector has just released, which
    /// another run unit's appends may have moved past any count this run unit kept
    /// (<c>SequentialConnector.ReleaseRecord</c>).</summary>
    internal long ReleaseStart { get; private set; } = -1;

    /// <summary>Begin measuring the next release's <see cref="ReleaseStart"/>.</summary>
    internal void NextRelease() => ReleaseStart = -1;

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
        if (disposing) _inner.Dispose();
        base.Dispose(disposing);
    }
}
