// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>What the host is asked about the place of an open file: room for more of it, what a store through a mapping of it can meet, its sync, and the start of the machine.</summary>
internal static class HostSpace
{
    /// <summary>Make <paramref name="file"/> <paramref name="length"/> bytes long with every byte's room taken on the disk, so that no later write inside the length
    /// meets a full disk. A file that is as long already is left alone.
    /// <para>Windows takes the room when the end of the file is set. On Linux <c>posix_fallocate</c> takes it. On another host the new bytes are written.</para></summary>
    public static void Allocate(SafeFileHandle file, long length)
    {
        long from = RandomAccess.GetLength(file);
        if (from >= length) return;
        if (OperatingSystem.IsWindows()) RandomAccess.SetLength(file, length);
        else if (!HostAbi.IsLinux64 || !Fallocate(file, from, length - from)) WriteZeros(file, from, length);
    }

    private const int EINTR = 4;
    private const int ENODEV = 19;
    private const int EINVAL = 22;
    private const int EOPNOTSUPP = 95;

    /// <summary><c>posix_fallocate</c>; false on a file system that has no such call.</summary>
    private static bool Fallocate(SafeFileHandle file, long from, long bytes)
    {
        bool added = false;
        try
        {
            file.DangerousAddRef(ref added);
            int error;
            do error = LibC.PosixFallocate((int)file.DangerousGetHandle(), from, bytes); while (error == EINTR);
            return error switch
            {
                0 => true,
                ENODEV or EINVAL or EOPNOTSUPP => false,
                _ => throw new IOException(Marshal.GetPInvokeErrorMessage(error), error),
            };
        }
        finally { if (added) file.DangerousRelease(); }
    }

    private static void WriteZeros(SafeFileHandle file, long from, long to)
    {
        var zeros = new byte[(int)Math.Min(1 << 18, to - from)];
        for (long at = from; at < to; at += zeros.Length)
            RandomAccess.Write(file, zeros.AsSpan(0, (int)Math.Min(zeros.Length, to - at)), at);
    }

    /// <summary>What a store through a shared mapping of an allocated part of a file can meet.</summary>
    internal enum MappedWrites
    {
        /// <summary>Something that ends the process where a refused write is a status: a lost connection, a disk somebody pulls out, a full disk.</summary>
        Unsafe,

        /// <summary>Nothing: the file has room of its own.</summary>
        Safe,

        /// <summary>A full disk, where the file shares its blocks with a copy; nothing once the bytes were written, which gives the file blocks of its own.</summary>
        SafeOnceWritten,
    }

    /// <summary>What a store through a mapping of <paramref name="file"/> can meet. The file systems it is safe on are listed; one that is not is unsafe.</summary>
    public static MappedWrites WritesThroughMapping(SafeFileHandle file) =>
        OperatingSystem.IsWindows() ? OnWindows(file) : HostAbi.IsLinux64 ? OnLinux(file) : MappedWrites.Unsafe;

    private const uint FILE_REMOVABLE_MEDIA = 0x1;
    private const uint FILE_REMOTE_DEVICE = 0x10;

    [System.Runtime.Versioning.SupportedOSPlatform("windows")]
    private static MappedWrites OnWindows(SafeFileHandle file)
    {
        if (NtDll.NtQueryVolumeDevice(file, out _, out var device, Unsafe.SizeOf<NtDll.FsDeviceInformation>(), NtDll.FileFsDeviceInformation) != 0
            || (device.Characteristics & (FILE_REMOVABLE_MEDIA | FILE_REMOTE_DEVICE)) != 0)
            return MappedWrites.Unsafe;
        // A compressed or sparse file has no room taken for bytes that were only allocated.
        if ((File.GetAttributes(file) & (FileAttributes.Compressed | FileAttributes.SparseFile)) != 0) return MappedWrites.Unsafe;
        return WindowsFileSizeLimit.Volume(file)?.FileSystem switch
        {
            "NTFS" => MappedWrites.Safe,
            "ReFS" => MappedWrites.SafeOnceWritten,
            _ => MappedWrites.Unsafe,
        };
    }

    private static MappedWrites OnLinux(SafeFileHandle file)
    {
        bool added = false;
        try
        {
            file.DangerousAddRef(ref added);
            Span<byte> status = stackalloc byte[256];
            return LibC.Fstatfs((int)file.DangerousGetHandle(), status) == 0 ? OnLinux(BitConverter.ToUInt32(status)) : MappedWrites.Unsafe;
        }
        finally { if (added) file.DangerousRelease(); }
    }

    /// <summary><see cref="WritesThroughMapping"/> of a file system type: the low 32 bits of <c>f_type</c>, whose values are those of <c>statfs(2)</c>.</summary>
    internal static MappedWrites OnLinux(uint fileSystemType) => fileSystemType switch
    {
        0x0000EF53 => MappedWrites.Safe,              // EXT4_SUPER_MAGIC, and ext2 and ext3
        0x01021994 => MappedWrites.Safe,              // TMPFS_MAGIC
        0x58465342 => MappedWrites.SafeOnceWritten,   // XFS_SUPER_MAGIC
        _ => MappedWrites.Unsafe,
    };

    /// <summary>Make what was written to <paramref name="file"/> durable. <c>fdatasync</c> on Linux, which leaves out what no reader of the bytes needs and takes less than
    /// half the time of <c>fsync</c>.</summary>
    public static void Sync(SafeFileHandle file)
    {
        if (!HostAbi.IsLinux64)
        {
            RandomAccess.FlushToDisk(file);
            return;
        }
        bool added = false;
        try
        {
            file.DangerousAddRef(ref added);
            while (LibC.Fdatasync((int)file.DangerousGetHandle()) != 0)
            {
                int error = Marshal.GetLastPInvokeError();
                if (error is EROFS or EINVAL or ENOTSUP) return;   // a file that cannot be synced, as FlushToDisk reads it
                if (error != EINTR) throw new IOException(Marshal.GetPInvokeErrorMessage(error), error);
            }
        }
        finally { if (added) file.DangerousRelease(); }
    }

    private const int EROFS = 30;
    private const int ENOTSUP = EOPNOTSUPP;

    /// <summary>A value that is another one after every start of this machine and the same until then: what was handed to the operating environment since is still
    /// there, written to the disk or not. All zero when the host does not say.</summary>
    public static Guid Boot { get; } = ReadBoot();

    private static Guid ReadBoot()
    {
        try
        {
            if (OperatingSystem.IsLinux()) return Guid.TryParse(File.ReadAllText("/proc/sys/kernel/random/boot_id").AsSpan().Trim(), out var id) ? id : Guid.Empty;
            if (!OperatingSystem.IsWindows()) return Guid.Empty;
            // The time of the start moves when the clock is set, by what the bias then holds.
            if (NtDll.NtQuerySystemInformation(NtDll.SystemTimeOfDayInformation, out var time, Unsafe.SizeOf<NtDll.TimeOfDayInformation>(), out _) != 0 || time.BootTime == 0)
                return Guid.Empty;
            Span<byte> bytes = stackalloc byte[16];
            BitConverter.TryWriteBytes(bytes, time.BootTime - (long)time.BootTimeBias);
            BitConverter.TryWriteBytes(bytes[8..], Machine());
            return new Guid(bytes);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or DllNotFoundException or EntryPointNotFoundException) { return Guid.Empty; }
    }

    /// <summary>This machine, as a number: two machines can have started at the same time.</summary>
    private static ulong Machine()
    {
        ulong hash = 14695981039346656037;
        foreach (char c in Environment.MachineName) hash = (hash ^ c) * 1099511628211;
        return hash;
    }
}
