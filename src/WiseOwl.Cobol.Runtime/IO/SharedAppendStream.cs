// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The append semantics the operating environment has and .NET's <c>FileMode.Append</c> does not: EVERY write
/// lands at the physical end of the file as it stands at that moment, not at an offset captured when the
/// handle was opened. It exists for ISO §2023:14.9.51.4 GR19 — <i>"If two or more file connectors for a sequential
/// file add records by sharing the physical file after opening it in extend mode, the added records follow the
/// records present in the physical file when it was opened, but are otherwise in an undefined order"</i>: only
/// the ORDER between two sharing connectors is undefined, so neither may land on top of the other's record.
/// <para>Opened only through <see cref="HostFile.OpenConnectorWriteStream"/>, and only for a connector whose
/// §2023:9.1.15 file lock admits another writer — one that holds the only writable handle there is cannot race
/// anything and does not pay the repositioning.</para>
/// </summary>
internal sealed class SharedAppendStream(FileStream inner) : Stream
{
    private readonly FileStream _inner = inner;

    /// <summary>⛔ THE WHOLE POINT. Reposition at the CURRENT end, then write: another connector's record may
    /// have arrived since this stream's last write, and §2023:14.9.51.4 GR19 puts this record after it.</summary>
    public override void Write(ReadOnlySpan<byte> buffer)
    {
        _inner.Seek(0, SeekOrigin.End);
        if (ReleaseStart < 0) ReleaseStart = _inner.Position;
        _inner.Write(buffer);
    }

    /// <summary>The host stream this one writes through (<see cref="HostFile.FileOf"/>): its handle and the access the
    /// host granted it. ⛔ Read those; never write through it, because a write that skips <see cref="Write(ReadOnlySpan{byte})"/>
    /// skips the repositioning that is this type's reason to exist.</summary>
    internal FileStream Host => _inner;

    /// <summary>The offset at which the first write since the last <see cref="NextRelease"/> landed, or -1 when
    /// nothing has been written since: the physical place of the record a connector has just released, which
    /// another run unit's appends may have moved past any count this run unit kept (kb/Work PB2692,
    /// <c>SequentialConnector.ReleaseRecord</c>).</summary>
    internal long ReleaseStart { get; private set; } = -1;

    /// <summary>Begin measuring the next release's <see cref="ReleaseStart"/>.</summary>
    internal void NextRelease() => ReleaseStart = -1;

    /// <inheritdoc/>
    public override void Write(byte[] buffer, int offset, int count) =>
        Write(new ReadOnlySpan<byte>(buffer, offset, count));

    /// <inheritdoc/>
    public override void WriteByte(byte value) => Write(new ReadOnlySpan<byte>(in value));

    /// <inheritdoc/>
    public override void Flush() => _inner.Flush();
    /// <inheritdoc/>
    public override bool CanRead => false;
    /// <inheritdoc/>
    public override bool CanSeek => false;   // the position is not the caller's to choose — see Write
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
