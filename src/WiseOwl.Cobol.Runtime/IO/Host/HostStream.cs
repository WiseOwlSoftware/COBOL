// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>A stream on a host file, the type every role of <see cref="HostFile"/> opens. What the operating environment refuses while
/// the file is open leaves it as an <see cref="IOException"/> and as nothing else, so one catch at a statement's boundary with the medium gives every refusal its
/// I-O status (§2023:9.1.13.6). <see cref="FileStream"/> raises some of them as other types: a write past the largest file the
/// process may make is an <see cref="ArgumentOutOfRangeException"/>, and one the host no longer permits an <see cref="UnauthorizedAccessException"/>
/// (<see cref="HostFaultClassifier.IsRefusalOfAnotherType"/>).</summary>
internal class HostStream : FileStream
{
    /// <summary>The path of a stream whose handle the runtime opened (<see cref="LinuxHostHandle"/>), which carries none, and that handle; else null.</summary>
    private readonly string? _path;
    private readonly SafeFileHandle? _opened;

    private protected HostStream(string path, FileMode mode, FileAccess access, FileShare share, int bufferSize, FileOptions options)
        : base(path, mode, access, share, bufferSize, options) { }

    private protected HostStream(SafeFileHandle handle, string path, FileAccess access, int bufferSize) : base(handle, access, bufferSize) =>
        (_path, _opened) = (path, handle);

    /// <summary>Open the host file at <paramref name="path"/> as <see cref="FileStream"/>'s constructor of these arguments does, and
    /// throw what it throws. On Linux the runtime opens the handle itself, because .NET takes the share mode as a <c>flock</c> on every
    /// file system, and on some of them that is a lock on the bytes this runtime locks (<see cref="LinuxHostHandle"/>).</summary>
    internal static HostStream Open(string path, FileMode mode, FileAccess access, FileShare share, int bufferSize, FileOptions options) =>
        Open(path, mode, access, share, options, () => new HostStream(path, mode, access, share, bufferSize, options),
            (handle, full) => new HostStream(handle, full, access, bufferSize));

    /// <summary>Open a stream of a kind of its own: <paramref name="opens"/> has .NET open the file, <paramref name="takes"/> takes the handle the runtime opened and its full path.</summary>
    private protected static T Open<T>(string path, FileMode mode, FileAccess access, FileShare share, FileOptions options, Func<T> opens, Func<SafeFileHandle, string, T> takes)
        where T : HostStream
    {
        if (!HostAbi.IsLinux64) return opens();
        string full = Path.GetFullPath(path);
        var handle = LinuxHostHandle.Open(full, mode, access, share, options);
        try
        {
            var stream = takes(handle, full);
            if (mode == FileMode.Append && stream.CanSeek) stream.Seek(0, SeekOrigin.End);
            return stream;
        }
        catch
        {
            handle.Dispose();
            throw;
        }
    }

    /// <inheritdoc/>
    public override string Name => _path ?? base.Name;

    /// <summary>Close the stream. A share mode the runtime took is given back by name (<see cref="LinuxHostHandle.ReleaseShareMode"/>)
    /// before the handle closes, and after the bytes the stream still holds are written. Idempotent, as every stream's is.</summary>
    protected override void Dispose(bool disposing)
    {
        if (!disposing || _opened is not { IsClosed: false } handle)
        {
            base.Dispose(disposing);
            return;
        }
        try
        {
            if (CanWrite) Flush(flushToDisk: false);
        }
        finally
        {
            LinuxHostHandle.ReleaseShareMode(handle);
            base.Dispose(disposing);
        }
    }

    /// <inheritdoc/>
    public override void Write(byte[] buffer, int offset, int count)
    {
        try { base.Write(buffer, offset, count); }
        catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
    }

    /// <inheritdoc/>
    public override void Write(ReadOnlySpan<byte> buffer)
    {
        try { base.Write(buffer); }
        catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
    }

    /// <inheritdoc/>
    public override void SetLength(long value)
    {
        try { base.SetLength(value); }
        catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
    }

    /// <inheritdoc/>
    public override void Flush(bool flushToDisk)
    {
        try { base.Flush(flushToDisk); }
        catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
    }

    /// <inheritdoc/>
    public override int Read(byte[] buffer, int offset, int count)
    {
        try { return base.Read(buffer, offset, count); }
        catch (Exception e) when (HostFaultClassifier.IsRefusalOfAnotherType(e)) { throw HostFaultClassifier.AsIOException(e); }
    }
}
