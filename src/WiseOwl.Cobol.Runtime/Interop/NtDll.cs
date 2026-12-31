// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.Interop;

/// <summary>
/// The runtime's one binding of <c>ntdll</c>, for questions <see cref="Kernel32"/> does not answer for an open file: the allocation unit of the file's volume and the kind of device it is on, and the time of the machine's start. The functions
/// are documented in the Windows driver kit. Declared as <see cref="Kernel32"/> declares its functions; what an answer means is decided by the class that asks (<c>WindowsFileSizeLimit</c>, <c>HostSpace</c>).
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

    /// <summary>The information class <c>FileFsDeviceInformation</c>.</summary>
    internal const int FileFsDeviceInformation = 4;

    /// <summary>FILE_FS_DEVICE_INFORMATION.</summary>
    [StructLayout(LayoutKind.Sequential)]
    internal struct FsDeviceInformation
    {
        public uint DeviceType;
        public uint Characteristics;
    }

    /// <summary><c>NtQueryVolumeInformationFile</c> for the <see cref="FileFsDeviceInformation"/> class: zero on success.</summary>
    [LibraryImport(Library, EntryPoint = "NtQueryVolumeInformationFile")]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    internal static partial int NtQueryVolumeDevice(SafeFileHandle file, out IoStatusBlock status, out FsDeviceInformation information, int length, int informationClass);

    /// <summary>The information class <c>SystemTimeOfDayInformation</c>.</summary>
    internal const int SystemTimeOfDayInformation = 3;

    /// <summary>SYSTEM_TIMEOFDAY_INFORMATION.</summary>
    [StructLayout(LayoutKind.Sequential)]
    internal struct TimeOfDayInformation
    {
        public long BootTime;
        public long CurrentTime;
        public long TimeZoneBias;
        public uint TimeZoneId;
        public uint Reserved;
        public ulong BootTimeBias;
        public ulong SleepTimeBias;
    }

    /// <summary><c>NtQuerySystemInformation</c> for the <see cref="SystemTimeOfDayInformation"/> class: zero on success.</summary>
    [LibraryImport(Library)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    internal static partial int NtQuerySystemInformation(int informationClass, out TimeOfDayInformation information, int length, out int returned);
}
