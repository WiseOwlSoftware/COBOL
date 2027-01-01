// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The handle of a <see cref="HostStream"/> on Linux (<see cref="HostAbi.IsLinux64"/>): <c>open(2)</c>, the share mode, and the
/// truncation, in the order and with the failures of .NET's own open.
/// <para><b>Why the runtime opens it.</b> .NET takes every share mode as a <c>flock</c>, with no way to leave it out for one handle.
/// On a local file system a <c>flock</c> and the byte-range locks of <see cref="OfdRegionLocks"/> do not see each other. On a file
/// system whose server knows only byte-range locks (NFS, SMB, and 9P, which carries the Windows drives of WSL) the kernel sends a
/// <c>flock</c> as a range lock of the whole file (<c>flock(2)</c>, "NFS details" and "CIFS details"). It then covers the bytes this
/// runtime publishes its file and record locks on, and each connector would be refused by its own second lock.</para>
/// <para><b>The share mode there</b> is a range lock too, over the bytes of the file below the region map
/// (<see cref="HostRegionLocks.RegionBase"/>): exclusive for <see cref="FileShare.None"/>, shared for every other value, as .NET's
/// <c>flock</c> is. It meets the share mode of every other handle and the <c>flock</c> of a program outside the protocol, and none of
/// the region map's bytes.</para>
/// </summary>
internal static class LinuxHostHandle
{
    private const int O_WRONLY = 0x1;
    private const int O_RDWR = 0x2;
    private const int O_CREAT = 0x40;
    private const int O_EXCL = 0x80;
    private const int O_CLOEXEC = 0x80000;
    private const int O_SYNC = 0x101000;
    private const uint ReadWriteForAll = 0x1B6;   // 0666, less the process's umask
    private const int LOCK_SH = 1;
    private const int LOCK_EX = 2;
    private const int LOCK_NB = 4;
    private const int LOCK_UN = 8;
    private const int POSIX_FADV_SEQUENTIAL = 2;
    private const int EPERM = 1;
    private const int ENOENT = 2;
    private const int EINTR = 4;
    private const int EBADF = 9;
    private const int EAGAIN = 11;
    private const int EACCES = 13;
    private const int EISDIR = 21;
    private const int EINVAL = 22;
    private const int ENAMETOOLONG = 36;

    /// <summary>Open the file at <paramref name="fullPath"/>. Throws what <see cref="File.OpenHandle(string, FileMode, FileAccess, FileShare, FileOptions, long)"/>
    /// throws, with the host's <c>errno</c> as the <see cref="Exception.HResult"/> of an <see cref="IOException"/>
    /// (<see cref="HostFaultClassifier"/> reads it).</summary>
    internal static SafeFileHandle Open(string fullPath, FileMode mode, FileAccess access, FileShare share, FileOptions options)
    {
        if ((options & ~(FileOptions.SequentialScan | FileOptions.WriteThrough)) != 0)
            throw new ArgumentOutOfRangeException(nameof(options), options, "a host stream on Linux carries only SequentialScan and WriteThrough");
        int flags = O_CLOEXEC
            | access switch { FileAccess.Read => LibC.O_RDONLY, FileAccess.Write => O_WRONLY, _ => O_RDWR }
            | mode switch
            {
                FileMode.CreateNew => O_CREAT | O_EXCL,
                FileMode.Create or FileMode.OpenOrCreate or FileMode.Append => O_CREAT,
                _ => 0,   // Open and Truncate take a file that is there; a truncation waits for the share mode
            }
            | (options.HasFlag(FileOptions.WriteThrough) ? O_SYNC : 0);
        int fd, errno = 0;
        do fd = LibC.Open(fullPath, flags, ReadWriteForAll);
        while (fd < 0 && (errno = Marshal.GetLastPInvokeError()) == EINTR);
        if (fd < 0) throw Refusal(errno, fullPath);
        var handle = new SafeFileHandle(fd, ownsHandle: true);
        try
        {
            if (HostFileIdentity.IsDirectory(fd)) throw Refusal(EISDIR, fullPath);
            if (!TakeShareMode(handle, fd, access, share)) throw Refusal(EAGAIN, fullPath);
            if (mode is FileMode.Create or FileMode.Truncate) Empty(handle, fullPath);
            if (options.HasFlag(FileOptions.SequentialScan)) _ = LibC.PosixFadvise(fd, 0, 0, POSIX_FADV_SEQUENTIAL);   // advice: a refusal changes nothing
            return handle;
        }
        catch
        {
            ReleaseShareMode(handle);
            handle.Dispose();
            throw;
        }
    }

    /// <summary>The file of <paramref name="handle"/> opened once more, whatever its name is by now, for a mapping: the new handle takes no share mode, and no lock is asked for through it. A mapping
    /// holds the open file it was made through, and Linux keeps the mappings of a killed process for as long as somebody reads its <c>/proc</c> entries (<c>ps</c> does). Made through the
    /// connector's handle, a mapping would keep the dead run unit's file and record locks as long. Null when the host opens it no more.</summary>
    internal static SafeFileHandle? OpenForMapping(SafeFileHandle handle, bool writable)
    {
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            string path = string.Create(CultureInfo.InvariantCulture, $"/proc/self/fd/{handle.DangerousGetHandle()}");
            int fd;
            do fd = LibC.Open(path, O_CLOEXEC | (writable ? O_RDWR : LibC.O_RDONLY));
            while (fd < 0 && Marshal.GetLastPInvokeError() == EINTR);
            return fd < 0 ? null : new SafeFileHandle(fd, ownsHandle: true);
        }
        finally { if (added) handle.DangerousRelease(); }
    }

    /// <summary>Take every byte out of the file. What cannot be truncated (a device, a FIFO) has nothing to lose: .NET passes over the same two answers.</summary>
    internal static void Empty(SafeFileHandle handle, string path)
    {
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            if (LibC.Ftruncate((int)handle.DangerousGetHandle(), 0) != 0 && Marshal.GetLastPInvokeError() is var refused && refused is not (EBADF or EINVAL)) throw Refusal(refused, path);
        }
        finally { if (added) handle.DangerousRelease(); }
    }

    /// <summary>Take <paramref name="share"/> on the open file; false when another handle's share mode refuses it. A host that carries
    /// no such lock leaves the file open without one, as .NET does.
    /// <para>A range lock asks for the access it protects: a descriptor that cannot write gets no exclusive one, and a descriptor that
    /// cannot read no shared one. The first holds a shared lock and asks whether any other handle has the file, which is what
    /// <see cref="FileShare.None"/> requires at the open; the second holds none and asks whether another handle excludes it.</para></summary>
    private static bool TakeShareMode(SafeFileHandle handle, int fd, FileAccess access, FileShare share)
    {
        bool exclusive = share == FileShare.None;
        if (!LocksFilesByRange(fd))
            return LibC.LockFile(fd, (exclusive ? LOCK_EX : LOCK_SH) | LOCK_NB) == 0 || Marshal.GetLastPInvokeError() != EAGAIN;
        const long bytes = HostRegionLocks.RegionBase;
        bool takeable = access.HasFlag(exclusive ? FileAccess.Write : FileAccess.Read);
        if (takeable) return OfdRegionLocks.Hold(handle, 0, exclusive, wait: false, bytes) != RegionLockResult.Held;
        if (exclusive && OfdRegionLocks.Hold(handle, 0, exclusive: false, wait: false, bytes) == RegionLockResult.Held) return false;
        return OfdRegionLocks.HeldByAnother(handle, 0, bytes, against: exclusive) != RegionLockResult.Held;
    }

    /// <summary>Give the share mode of <paramref name="handle"/> back before it is closed: a child process between its <c>fork</c> and
    /// its <c>exec</c> holds a copy of the descriptor, and a lock left to the close would outlive it there
    /// (<see cref="OfdRegionLocks.Release"/>).</summary>
    internal static void ReleaseShareMode(SafeFileHandle handle)
    {
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            int fd = (int)handle.DangerousGetHandle();
            if (LocksFilesByRange(fd)) OfdRegionLocks.Release(handle, 0, HostRegionLocks.RegionBase);
            else _ = LibC.LockFile(fd, LOCK_UN);
        }
        finally { if (added) handle.DangerousRelease(); }
    }

    private static readonly AsyncLocal<bool> Forced = new();

    /// <summary>A witness seam, as <see cref="HostRegionLocks.Forcing"/> is: every handle opened or closed on this async flow until the
    /// scope is disposed takes its share mode as on a file system that locks by range, so the rule is held to on a machine that mounts
    /// none.</summary>
    internal static IDisposable ForcingRangeLocks()
    {
        Forced.Value = true;
        return new Scope();
    }

    private sealed class Scope : IDisposable
    {
        public void Dispose() => Forced.Value = false;
    }

    /// <summary>Does the file system of <paramref name="fd"/> carry a <c>flock</c> as a byte-range lock of the whole file?</summary>
    private static bool LocksFilesByRange(int fd)
    {
        if (Forced.Value) return true;
        Span<byte> status = stackalloc byte[256];
        return LibC.Fstatfs(fd, status) == 0 && LocksFilesByRange(BitConverter.ToUInt32(status));
    }

    /// <summary><see cref="LocksFilesByRange(int)"/> of a file system type: the low 32 bits of <c>f_type</c>, whose values are those of
    /// <c>statfs(2)</c>.</summary>
    internal static bool LocksFilesByRange(uint fileSystemType) => fileSystemType
        is 0x01021997    // V9FS_MAGIC
        or 0x00006969    // NFS_SUPER_MAGIC
        or 0x0000517B    // SMB_SUPER_MAGIC
        or 0xFE534D42    // SMB2_SUPER_MAGIC
        or 0xFF534D42;   // CIFS_SUPER_MAGIC

    /// <summary>The exception .NET's open throws for <paramref name="errno"/>.</summary>
    private static Exception Refusal(int errno, string path)
    {
        string message = $"{Marshal.GetPInvokeErrorMessage(errno)} : '{path}'";
        return errno switch
        {
            ENOENT when Directory.Exists(Path.GetDirectoryName(path)) => new FileNotFoundException(message, path),
            ENOENT => new DirectoryNotFoundException(message),
            EACCES or EPERM or EBADF or EISDIR => new UnauthorizedAccessException(message, new IOException(message, errno)),
            ENAMETOOLONG => new PathTooLongException(message),
            _ => new IOException(message, errno),
        };
    }
}
