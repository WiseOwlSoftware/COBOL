// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE ONE LOG SEVERAL WRITERS APPEND TO: the runtime's diagnostic sinks that are no COBOL file connector's handle, a
/// message server's log (<c>WISEOWL_COBOL_MCS_LOG</c>, docs/rearchitecture/DESIGN-message-control.md §5.4.5; kb/Work PB4745)
/// and the I-O status trace (<c>WISEOWL_COBOL_IO_TRACE</c>, <see cref="IO.IoStatusTrace"/>; kb/Work PB6883).
/// <c>FileMode.Append</c> only seeks to the end at open and then writes at the stream's own tracked offset (neither
/// <c>FILE_APPEND_DATA</c> on Windows nor <c>O_APPEND</c> on Unix), so two streams opened on one log overwrite each other.
/// This stream is write-only and positions at the end of the file before EVERY write, under one lock, and a process opens
/// ONE of them per log and shares it between its writers (the requestor's drains of the started command's two pipes; every
/// run unit and thread of a process that traces); across processes the position-then-write pair is what remains, which
/// keeps each write whole except for a write that begins in the instant another process's write is between its own seek
/// and its end.
/// <para>It is shared with every other reader, writer and deleter of the path
/// (<see cref="FileShare.ReadWrite"/> | <see cref="FileShare.Delete"/>), so a reader of the log, another writer's handle or a
/// file connector a program opens on the same path is never refused for its sake. It lies outside the file facility
/// (§2023:9.1), so <c>HostFile</c>, the opener of a connector's paths, is not its opener; its failures are
/// <see cref="IOException"/>s each user reports as its own.</para>
/// </summary>
internal sealed class SharedAppendLog : Stream
{
    private readonly FileStream _file;
    private readonly object _gate = new();

    private SharedAppendLog(FileStream file) => _file = file;

    /// <summary>Opens (creating) the log at <paramref name="path"/>, shared with its other writers and readers.</summary>
    internal static SharedAppendLog Open(string path) =>
        new(new FileStream(path, FileMode.OpenOrCreate, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete));

    public override bool CanRead => false;
    public override bool CanSeek => false;
    public override bool CanWrite => true;
    public override long Length => throw new NotSupportedException();
    public override long Position { get => throw new NotSupportedException(); set => throw new NotSupportedException(); }

    public override void Write(ReadOnlySpan<byte> buffer)
    {
        lock (_gate)
        {
            _file.Seek(0, SeekOrigin.End);
            _file.Write(buffer);
            _file.Flush();
        }
    }

    public override void Write(byte[] buffer, int offset, int count) => Write(buffer.AsSpan(offset, count));

    public override ValueTask WriteAsync(ReadOnlyMemory<byte> buffer, CancellationToken cancellationToken = default)
    {
        Write(buffer.Span);
        return ValueTask.CompletedTask;
    }

    public override Task WriteAsync(byte[] buffer, int offset, int count, CancellationToken cancellationToken) =>
        WriteAsync(buffer.AsMemory(offset, count), cancellationToken).AsTask();

    public override void Flush() { }
    public override int Read(byte[] buffer, int offset, int count) => throw new NotSupportedException();
    public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();
    public override void SetLength(long value) => throw new NotSupportedException();

    protected override void Dispose(bool disposing)
    {
        if (disposing) lock (_gate) _file.Dispose();
        base.Dispose(disposing);
    }
}
