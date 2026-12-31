// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The host's answers to "which physical file is this?" (<see cref="PhysicalFileIdentity"/>) (Linux <c>statx</c> and Windows
/// <c>GetFileInformationByHandleEx(FileIdInfo)</c>) and the one reading of <c>statx</c> in the runtime (the call is <see cref="LibC.Statx"/>), whose file type
/// <see cref="OfdRegionLocks"/> reads as well (<see cref="IsRegularFile"/>). Every answer is null where the host cannot give one:
/// a process shape this binding was not written for (macOS, a 32-bit or other-architecture Linux), a libc without <c>statx</c>
/// (before glibc 2.28), a file system that keeps no file ids, or a path that names nothing; the caller then knows the file by
/// its path alone.
/// </summary>
internal static class HostFileIdentity
{
    // ── Linux: statx(2), whose struct layout is the same on every architecture ──────────────────────────────────────────
    private const int AT_FDCWD = -100;
    private const int AT_EMPTY_PATH = 0x1000;
    private const uint STATX_TYPE = 0x1;
    private const uint STATX_NLINK = 0x4;
    private const uint STATX_INO = 0x100;
    private const uint STATX_SIZE = 0x200;
    private const uint STATX_BTIME = 0x800;
    private const int AT_STATX_FORCE_SYNC = 0x2000;   // a network file system asks its server; every other ignores it
    private const int StatxBytes = 256;          // sizeof(struct statx); the kernel fills the first 144
    private const int StatxMaskOffset = 0;       // stx_mask
    private const int StatxLinksOffset = 16;     // stx_nlink: after mask, blksize, attributes
    private const int StatxModeOffset = 28;      // stx_mode: after mask, blksize, attributes, nlink, uid, gid
    private const int StatxInodeOffset = 32;     // stx_ino
    private const int StatxSizeOffset = 40;      // stx_size
    private const int StatxBirthOffset = 80;     // stx_btime: seconds since 1970 (8), nanoseconds (4)
    private const int StatxDevMajorOffset = 136; // stx_dev_major, then stx_dev_minor
    private const int StatxDevMinorOffset = 140;
    private const int S_IFMT = 0xF000;
    private const int S_IFREG = 0x8000;
    private const int S_IFDIR = 0x4000;

    /// <summary><c>statx</c> of <paramref name="path"/> relative to <paramref name="dirfd"/> (<paramref name="flags"/> as the call
    /// takes them), or null when the call fails or this libc has none.</summary>
    private static byte[]? Statx(int dirfd, string path, int flags, uint mask)
    {
        if (!HostAbi.IsLinux64) return null;
        try
        {
            var buffer = new byte[StatxBytes];
            return LibC.Statx(dirfd, path, flags, mask, buffer) == 0 ? buffer : null;
        }
        catch (EntryPointNotFoundException) { return null; }   // a libc without statx (before glibc 2.28)
        catch (DllNotFoundException) { return null; }          // no libc under this name
    }

    /// <summary>Whether descriptor <paramref name="fd"/> is a REGULAR file (not a device node, a FIFO or a terminal): the
    /// question <see cref="OfdRegionLocks.Open"/> asks before it locks anything; false when it cannot be told.</summary>
    internal static bool IsRegularFile(int fd) => IsOfKind(fd, S_IFREG);

    /// <summary>Whether descriptor <paramref name="fd"/> is a directory, which <c>open(2)</c> gives to a reader; false when it cannot
    /// be told.</summary>
    internal static bool IsDirectory(int fd) => IsOfKind(fd, S_IFDIR);

    private static bool IsOfKind(int fd, int kind) =>
        Statx(fd, "", AT_EMPTY_PATH, STATX_TYPE) is { } status
        && (BitConverter.ToUInt16(status, StatxModeOffset) & S_IFMT) == kind;

    /// <summary>Whether the physical file <paramref name="path"/> names has another name too (a hard link), so that another run unit may have reached it through a
    /// different directory; false when it cannot be told.</summary>
    internal static bool HasAnotherName(string path) =>
        Statx(AT_FDCWD, path, 0, STATX_NLINK) is { } status
        && (BitConverter.ToUInt32(status, StatxMaskOffset) & STATX_NLINK) != 0
        && BitConverter.ToUInt32(status, StatxLinksOffset) > 1;

    /// <summary>Whether the file <paramref name="handle"/> is open on has another name too; false when the host does not tell. Nothing is allocated: a connector asks it once for each
    /// filling of its input-output areas.</summary>
    internal static bool HasAnotherName(SafeFileHandle handle)
    {
        if (OperatingSystem.IsWindows())
            return Kernel32.GetFileInformationByHandleEx(handle, FileStandardInfoClass, out Kernel32.FileStandardInfo info, Marshal.SizeOf<Kernel32.FileStandardInfo>()) && info.NumberOfLinks > 1;
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            if (OperatingSystem.IsMacOS())
            {
                Span<byte> apple = stackalloc byte[AppleStatBytes];
                return AppleStatus(handle, apple) && BitConverter.ToUInt16(apple[AppleLinksOffset..]) > 1;
            }
            if (!HostAbi.IsLinux64) return false;
            Span<byte> status = stackalloc byte[StatxBytes];
            return LibC.StatxWithoutErrno((int)handle.DangerousGetHandle(), "\0"u8, AT_EMPTY_PATH, STATX_NLINK, status) == 0
                && (BitConverter.ToUInt32(status[StatxMaskOffset..]) & STATX_NLINK) != 0 && BitConverter.ToUInt32(status[StatxLinksOffset..]) > 1;
        }
        catch (EntryPointNotFoundException) { return false; }   // a libc without statx (before glibc 2.28)
        finally { if (added) handle.DangerousRelease(); }
    }

    /// <summary>The length of the file <paramref name="handle"/> is open on, or null when the file has no name left (it was removed while it was open). A host that
    /// does not tell how many names a file has answers its length alone, and so does this for a witness of such a host (<paramref name="countsNames"/> false). A
    /// network file system may keep a removed file under a name of its own for as long as this computer has it open: it has a name then. Nothing is allocated: it
    /// is asked once per input-output statement (<see cref="EntryMutex"/>). Throws what the host refuses.</summary>
    internal static long? LengthWhileNamed(SafeFileHandle handle, bool countsNames = true)
    {
        if (countsNames && OperatingSystem.IsMacOS())
        {
            Span<byte> status = stackalloc byte[AppleStatBytes];
            if (AppleStatus(handle, status)) return BitConverter.ToUInt16(status[AppleLinksOffset..]) == 0 ? null : BitConverter.ToInt64(status[AppleSizeOffset..]);
        }
        if (countsNames && HostAbi.IsLinux64)
        {
            bool added = false;
            try
            {
                handle.DangerousAddRef(ref added);
                Span<byte> status = stackalloc byte[StatxBytes];
                const uint asked = STATX_NLINK | STATX_SIZE;
                if (LibC.StatxWithoutErrno((int)handle.DangerousGetHandle(), "\0"u8, AT_EMPTY_PATH | AT_STATX_FORCE_SYNC, asked, status) == 0
                    && (BitConverter.ToUInt32(status[StatxMaskOffset..]) & asked) == asked)
                    return BitConverter.ToUInt32(status[StatxLinksOffset..]) == 0 ? null : BitConverter.ToInt64(status[StatxSizeOffset..]);
            }
            catch (EntryPointNotFoundException) { }   // a libc without statx (before glibc 2.28)
            finally { if (added) handle.DangerousRelease(); }
        }
        return RandomAccess.GetLength(handle);
    }

    /// <summary>Whether two open handles are on one file, by what the host says of each; null when it does not say.</summary>
    internal static bool? AreOneFile(SafeFileHandle one, SafeFileHandle other)
    {
        if (!OperatingSystem.IsMacOS())
            return (Of(one), Of(other)) switch
            {
                (null, null) => null,
                var (a, b) => a == b,   // one the host tells of and one it does not are two: a network file system no longer knows a file another computer removed
            };
        Span<byte> first = stackalloc byte[AppleStatBytes], second = stackalloc byte[AppleStatBytes];
        if (!AppleStatus(one, first) || !AppleStatus(other, second)) return null;
        var inode = AppleInodeOffset..(AppleInodeOffset + sizeof(ulong));
        return first[..AppleModeOffset].SequenceEqual(second[..AppleModeOffset]) && first[inode].SequenceEqual(second[inode]);
    }

    // ── macOS: fstat(2), whose struct is the same on both of its architectures ─────────────────────────────────────────
    private const int AppleStatBytes = 144;      // sizeof(struct stat) with the 64-bit inode
    private const int AppleModeOffset = 4;       // st_mode, after the 4 bytes of st_dev
    private const int AppleLinksOffset = 6;      // st_nlink
    private const int AppleInodeOffset = 8;      // st_ino
    private const int AppleSizeOffset = 96;      // st_size: after uid, gid, rdev and four times

    private static bool AppleStatus(SafeFileHandle handle, Span<byte> status)
    {
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            int fd = (int)handle.DangerousGetHandle();
            return (RuntimeInformation.ProcessArchitecture == Architecture.Arm64 ? LibC.AppleArmFstat(fd, status) : LibC.AppleIntelFstat(fd, status)) == 0;
        }
        catch (EntryPointNotFoundException) { return false; }
        finally { if (added) handle.DangerousRelease(); }
    }

    /// <summary>The path of the physical file <paramref name="handle"/> is open on, with no symbolic link left in it, or null when the host does not say (only Linux
    /// does, in <c>/proc</c>) or the file has been removed: two run units that reached one file through different links derive the same directory from it.</summary>
    internal static string? PathOf(SafeFileHandle handle)
    {
        if (!HostAbi.IsLinux64) return null;
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            return File.ResolveLinkTarget("/proc/self/fd/" + (int)handle.DangerousGetHandle(), returnFinalTarget: false)?.FullName is { } path && File.Exists(path) ? path : null;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ObjectDisposedException) { return null; }
        finally { if (added) handle.DangerousRelease(); }
    }

    /// <summary>The identity in a <c>statx</c> answer, when it carries the inode (<c>STATX_INO</c> in <c>stx_mask</c>; the device
    /// is always filled).</summary>
    private static PhysicalFileIdentity? FromStatx(byte[]? status) =>
        status is not null && (BitConverter.ToUInt32(status, StatxMaskOffset) & STATX_INO) != 0
            ? new PhysicalFileIdentity(
                ((ulong)BitConverter.ToUInt32(status, StatxDevMajorOffset) << 32) | BitConverter.ToUInt32(status, StatxDevMinorOffset),
                BitConverter.ToUInt64(status, StatxInodeOffset), BirthOf(status))
            : null;

    private static long BirthOf(byte[] status) => (BitConverter.ToUInt32(status, StatxMaskOffset) & STATX_BTIME) == 0 ? 0
        : DateTime.UnixEpoch.Ticks + (BitConverter.ToInt64(status, StatxBirthOffset) * TimeSpan.TicksPerSecond) + (BitConverter.ToUInt32(status, StatxBirthOffset + 8) / 100);

    // ── Windows: the volume serial number and the 128-bit file id ────────────────────────────────────────────────────────
    private const int FileStandardInfoClass = 1, FileIdInfoClass = 18;   // FILE_INFO_BY_HANDLE_CLASS
    private const uint FILE_SHARE_ALL = 0x1 | 0x2 | 0x4;   // read, write, delete: the identity open refuses no other handle
    private const uint OPEN_EXISTING = 3;
    private const uint FILE_FLAG_BACKUP_SEMANTICS = 0x02000000;

    [SupportedOSPlatform("windows")]
    private static PhysicalFileIdentity? WindowsIdentity(SafeFileHandle handle) =>
        Kernel32.GetFileInformationByHandleEx(handle, FileIdInfoClass, out Kernel32.FileIdInfo info, Marshal.SizeOf<Kernel32.FileIdInfo>())
            ? new PhysicalFileIdentity(info.VolumeSerialNumber, new UInt128(info.FileIdHigh, info.FileIdLow))
            : null;   // a file system that keeps no file ids answers no identity

    // ── The two questions ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The identity of the physical file <paramref name="handle"/> is open on, or null where the host cannot tell.</summary>
    internal static PhysicalFileIdentity? Of(SafeFileHandle handle)
    {
        if (handle.IsInvalid || handle.IsClosed) return null;
        if (OperatingSystem.IsWindows()) return WindowsIdentity(handle);
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            return FromStatx(Statx((int)handle.DangerousGetHandle(), "", AT_EMPTY_PATH, STATX_INO | STATX_BTIME));
        }
        finally { if (added) handle.DangerousRelease(); }
    }

    /// <summary>The identity of the physical file <paramref name="path"/> names now, or null when it names none or the host
    /// cannot tell. It refuses no other handle and is refused by none: on Windows the open asks for no access (a share mode
    /// arbitrates only read, write and delete access), so a holder under <see cref="FileShare.None"/> (the connector's own
    /// kept handle under SHARING WITH NO OTHER among them) neither refuses it nor is disturbed by it; on Linux nothing is
    /// opened.</summary>
    internal static PhysicalFileIdentity? At(string path)
    {
        if (OperatingSystem.IsWindows())
        {
            string name = path.Length >= 260 && !path.StartsWith(@"\\", StringComparison.Ordinal) ? @"\\?\" + path : path;
            using var probe = Kernel32.CreateFile(name, 0, FILE_SHARE_ALL, IntPtr.Zero, OPEN_EXISTING, FILE_FLAG_BACKUP_SEMANTICS, IntPtr.Zero);
            return probe.IsInvalid ? null : WindowsIdentity(probe);
        }
        return FromStatx(Statx(AT_FDCWD, path, 0, STATX_INO | STATX_BTIME));
    }
}
