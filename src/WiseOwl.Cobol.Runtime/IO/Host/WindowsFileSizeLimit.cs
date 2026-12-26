// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The largest file of a Windows file system (kb/Work PB9190). NTFS and ReFS refuse a write whose last byte would lie past it with <c>ERROR_INVALID_PARAMETER</c> (87), the word they also have for
/// a request that is wrong in itself, so <see cref="HostFaultClassifier.IsFileSizeLimit"/> asks here whether the size is the reason. Windows has no function that answers the largest size of a
/// file, so it follows from the file system and its cluster size, which the open file's own volume states.
/// </summary>
internal static class WindowsFileSizeLimit
{
    /// <summary>A size no file of the volume can pass, or null for a file system whose limit is not known here, which then gives no reason for a refusal.
    /// <list type="bullet">
    /// <item>NTFS numbers the clusters of a file in 32 bits and keeps the last 64 KB, or the last cluster when that is larger. Measured with clusters of 4 KB: a file has
    /// 17,592,185,978,880 bytes (2^44 less 64 KB) and not one more.</item>
    /// <item>ReFS: 2^54 bytes, measured with clusters of 4 KB. Should a larger cluster allow a larger file, a write that is refused past this size is still one that failed for its size.</item>
    /// </list>
    /// FAT and exFAT are not here: they answer other codes.</summary>
    /// <param name="fileSystem">The file system's name, as its volume states it.</param>
    /// <param name="clusterBytes">The bytes of one allocation unit.</param>
    internal static long? Of(string fileSystem, long clusterBytes) => fileSystem switch
    {
        "NTFS" => (clusterBytes << 32) - Math.Max(64 * 1024, clusterBytes),
        "ReFS" => 1L << 54,
        _ => null,
    };

    /// <summary>Whether a write to <paramref name="file"/> that ends at the offset <paramref name="end"/> goes past the largest file of its volume. False when the volume does not answer.</summary>
    [SupportedOSPlatform("windows")]
    internal static bool IsPassed(SafeFileHandle file, long end) =>
        Volume(file) is { } volume && Of(volume.FileSystem, volume.ClusterBytes) is { } largest && end > largest;

    /// <summary>The name of the file system <paramref name="file"/> is on and the bytes of one allocation unit, or null when the volume does not answer. A file on a share has the server's.</summary>
    [SupportedOSPlatform("windows")]
    internal static (string FileSystem, long ClusterBytes)? Volume(SafeFileHandle file)
    {
        Span<char> name = stackalloc char[261];   // MAX_PATH and its terminator, the size the function's documentation asks for
        if (!Kernel32.GetVolumeInformationByHandle(file, [], 0, 0, 0, 0, name, name.Length)) return null;
        if (NtDll.NtQueryVolumeInformationFile(file, out _, out var size, NtDll.FsSizeInformationBytes, NtDll.FileFsSizeInformation) != 0) return null;
        return (new string(name[..name.IndexOf('\0')]), (long)size.SectorsPerAllocationUnit * size.BytesPerSector);
    }
}
