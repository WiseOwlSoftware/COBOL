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
/// end of the process) has it. It is the innermost lock: nothing else is asked for while it is held. A host with no byte locks (<see cref="HostRegionLocks.HostOfThisProcess"/>)
/// does not carry it; there the entry mutex, which the statement holds, is what keeps two writers apart (docs/conformance DOC-A.1-75).</para>
/// </summary>
internal sealed class SharedAppendStream(FileStream inner) : Stream
{
    private readonly FileStream _inner = inner;

    /// <summary>The endpoint of <see cref="HostRegionLocks.AppendByte"/> on this stream's own handle.</summary>
    private readonly RegionLocks? _end = HostRegionLocks.ForcesLockFiles ? null : HandleRegionLocks.Host.Open(inner.SafeFileHandle, inner.Name, writable: true);

    /// <summary>The whole point. Reposition at the current end, then write: another connector's record may
    /// have arrived since this stream's last write, and §2023:14.9.51.4 GR19 puts this record after it. What the host took of a write it
    /// refused is cut off again: the WRITE was unsuccessful, and no reader may find a part of its record.</summary>
    public override void Write(byte[] buffer, int offset, int count)
    {
        _end?.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: true);
        try
        {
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
        finally { _end?.Release(HostRegionLocks.AppendByte); }
    }

    /// <summary>Ask <paramref name="question"/> while no connector is in the middle of a write at the end of the file behind <paramref name="file"/>: a host may show the length of a file that
    /// grows before all of a write is in it. <paramref name="file"/> is a handle of the caller's own, open for reading.</summary>
    internal static T BetweenWrites<T>(FileStream file, Func<T> question)
    {
        using var end = HostRegionLocks.ForcesLockFiles ? null : HandleRegionLocks.Host.Open(file.SafeFileHandle, file.Name, writable: false);
        end?.Hold(HostRegionLocks.AppendByte, exclusive: false, wait: true);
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
