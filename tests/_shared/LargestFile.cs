// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.ComponentModel;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
using Xunit;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// A file at, or just below, the largest size its Windows volume allows, which a test writes past (§2023:9.1.13.6 GR3). The file is sparse, so it takes no space, and it is on an
/// NTFS volume: a ReFS file of its own largest size takes minutes to delete. <see cref="Dispose"/> deletes it with its directory. A test that uses it is marked
/// <see cref="LargestFileFactAttribute"/> or <see cref="LargestFileTheoryAttribute"/>, so that a host with no NTFS volume to write to reports it as skipped.
/// </summary>
internal sealed class LargestFile : IDisposable
{
    /// <summary>The largest file of an NTFS volume with clusters of 4 KB, measured: SetEndOfFile takes this size and refuses one byte more.</summary>
    public const long Bytes = 17_592_185_978_880;

    private const uint SetSparse = 0x000900C4;   // FSCTL_SET_SPARSE

    private readonly string _directory;

    /// <summary>Makes the file, <paramref name="below"/> bytes smaller than <see cref="Bytes"/>.</summary>
    public LargestFile(long below = 0)
    {
        _directory = System.IO.Path.Combine(NtfsDirectory ?? throw new InvalidOperationException(SkipReason), "wiseowl-largest-" + Guid.NewGuid().ToString("N")[..12]);
        Directory.CreateDirectory(_directory);
        try
        {
            using var file = File.OpenHandle(Path, FileMode.CreateNew, FileAccess.ReadWrite);
            if (!DeviceIoControl(file, SetSparse, 0, 0, 0, 0, out _, 0)) throw new Win32Exception(Marshal.GetLastPInvokeError());
            RandomAccess.SetLength(file, Bytes - below);
        }
        catch
        {
            Dispose();
            throw;
        }
    }

    /// <summary>Makes the file at <paramref name="path"/> as long as the file system lets it be, up to one page of 4,096 bytes less than 16 TiB, with no space for the new bytes; how many such pages it
    /// has then. NTFS with clusters of 4 KB stops 15 pages before that.</summary>
    public static ulong Lengthen(string path)
    {
        const long Page = 4096, Most = (1L << 44) - Page;
        using var file = File.OpenHandle(path, FileMode.Open, FileAccess.ReadWrite);
        if (OperatingSystem.IsWindows() && !DeviceIoControl(file, SetSparse, 0, 0, 0, 0, out _, 0)) throw new Win32Exception(Marshal.GetLastPInvokeError());
        try { RandomAccess.SetLength(file, Most); }
        catch (Exception e) when (e is IOException or ArgumentException) { RandomAccess.SetLength(file, Bytes); }
        return (ulong)(RandomAccess.GetLength(file) / Page);
    }

    /// <summary>The path of the file.</summary>
    public string Path => System.IO.Path.Combine(_directory, "f.dat");

    /// <summary>Deletes the file.</summary>
    public void Dispose() => ScratchDirectory.Remove(_directory);

    /// <summary>Why a test of the largest file does not run on this host, or null where it runs.</summary>
    public static string? SkipReason => NtfsDirectory is null ? "this host has no NTFS volume with clusters of 4 KB and a temporary directory" : null;

    /// <summary>The test process's temporary directory when it is on such a volume, else the user's own one, which is on the system volume.</summary>
    private static string? NtfsDirectory { get; } = !OperatingSystem.IsWindows() ? null
        : new[] { ScratchDirectory.Root, System.IO.Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Temp") }
            .FirstOrDefault(d => Directory.Exists(d) && System.IO.Path.GetPathRoot(d) is { Length: > 0 } root
                && new DriveInfo(root).DriveFormat == "NTFS" && GetDiskFreeSpaceW(root, out uint sectors, out uint bytes, out _, out _) && sectors * bytes == 4096);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool DeviceIoControl(SafeFileHandle file, uint code, nint input, int inputSize, nint output, int outputSize, out int returned, nint overlapped);

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode, ExactSpelling = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetDiskFreeSpaceW(string root, out uint sectorsPerCluster, out uint bytesPerSector, out uint freeClusters, out uint clusters);
}

/// <summary>A <see cref="FactAttribute"/> for a test that uses a <see cref="LargestFile"/>.</summary>
[AttributeUsage(AttributeTargets.Method)]
internal sealed class LargestFileFactAttribute : FactAttribute
{
    /// <summary>Skips the test where the host has no volume for the file.</summary>
    public LargestFileFactAttribute() => Skip = LargestFile.SkipReason;
}

/// <summary>A <see cref="TheoryAttribute"/> for a test that uses a <see cref="LargestFile"/>.</summary>
[AttributeUsage(AttributeTargets.Method)]
internal sealed class LargestFileTheoryAttribute : TheoryAttribute
{
    /// <summary>Skips the test where the host has no volume for the file.</summary>
    public LargestFileTheoryAttribute() => Skip = LargestFile.SkipReason;
}
