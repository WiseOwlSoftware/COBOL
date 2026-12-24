// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.Interop;

/// <summary>
/// The runtime's one binding of <c>ntdll</c>, for a question <see cref="Kernel32"/> answers only for a path and never for an open file: the allocation unit of the file's volume. The function
/// is documented in the Windows driver kit. Declared as <see cref="Kernel32"/> declares its functions; what an answer means is decided by the class that asks (<c>WindowsFileSizeLimit</c>).
/// </summary>
[SupportedOSPlatform("windows")]
internal static partial class NtDll
{
    private const string Library = "ntdll.dll";

    /// <summary>The information class <c>FileFsSizeInformation</c>.</summary>
    internal const int FileFsSizeInformation = 3;

    /// <summary>The size of <see cref="FsSizeInformation"/>.</summary>
    internal const int FsSizeInformationBytes = 24;

    /// <summary>IO_STATUS_BLOCK.</summary>
    [StructLayout(LayoutKind.Sequential)]
    internal struct IoStatusBlock
    {
        public nint Status;
        public nint Information;
    }

    /// <summary>FILE_FS_SIZE_INFORMATION.</summary>
    [StructLayout(LayoutKind.Sequential)]
    internal struct FsSizeInformation
    {
        public long TotalAllocationUnits;
        public long AvailableAllocationUnits;
        public uint SectorsPerAllocationUnit;
        public uint BytesPerSector;
    }

    /// <summary><c>NtQueryVolumeInformationFile</c> for the <see cref="FileFsSizeInformation"/> class: zero on success.</summary>
    [LibraryImport(Library)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    internal static partial int NtQueryVolumeInformationFile(SafeFileHandle file, out IoStatusBlock status, out FsSizeInformation information, int length, int informationClass);
}
