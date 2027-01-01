// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.Interop;

/// <summary>
/// The runtime's one binding of the windows kernel: every <c>kernel32</c> function the runtime
/// calls is declared here once, source-generated (<see cref="LibraryImportAttribute"/>), loaded from System32 only
/// (<see cref="DllImportSearchPath.System32"/>: never a <c>kernel32.dll</c> beside the application), with its <c>BOOL</c>
/// returns and its string marshalling (UTF-16) stated in the declaration. These are the host's words only; what an answer
/// means is decided by the class that asks: <c>WindowsByteRangeLocks</c>, <c>HostFileIdentity</c>, <c>WindowsFileSizeLimit</c>, <c>FolderNamesWatch</c>, <c>PageWriteOut</c>.
/// </summary>
[SupportedOSPlatform("windows")]
internal static partial class Kernel32
{
    private const string Library = "kernel32.dll";

    /// <summary>FILE_ID_INFO: a 64-bit volume serial number and the 16 bytes of FILE_ID_128, spelled as two 64-bit halves so the
    /// layout is the native one (a <see cref="UInt128"/> field would be aligned to 16 bytes and land at the wrong offset).</summary>
    [StructLayout(LayoutKind.Sequential)]
    internal struct FileIdInfo
    {
        public ulong VolumeSerialNumber;
        public ulong FileIdLow;
        public ulong FileIdHigh;
    }

    /// <summary>OVERLAPPED as <c>LockFileEx</c> and <c>UnlockFileEx</c> read it: the 64-bit
    /// offset of the range (<see cref="OffsetLow"/>, <see cref="OffsetHigh"/>) and the event that is set when the call is done. Declared here
    /// rather than borrowed as <see cref="NativeOverlapped"/>, because the source-generated marshaller passes a struct by
    /// reference unconverted only when its own assembly vouches for its layout.</summary>
    [StructLayout(LayoutKind.Sequential)]
    internal struct Overlapped
    {
        public nint Internal;
        public nint InternalHigh;
        public uint OffsetLow;
        public uint OffsetHigh;
        public nint Event;
    }

    /// <summary><c>LockFileEx</c>: lock <c>bytesHigh:bytesLow</c> bytes at the offset <paramref name="overlapped"/> carries.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool LockFileEx(SafeFileHandle file, uint flags, uint reserved, uint bytesLow, uint bytesHigh,
        ref Overlapped overlapped);

    /// <summary><c>UnlockFileEx</c>: unlock exactly a range a <see cref="LockFileEx"/> took.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool UnlockFileEx(SafeFileHandle file, uint reserved, uint bytesLow, uint bytesHigh,
        ref Overlapped overlapped);

    /// <summary><c>GetOverlappedResult</c>: how the call that <paramref name="overlapped"/> was given to ended, waiting for its end.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool GetOverlappedResult(SafeFileHandle file, ref Overlapped overlapped, out uint bytes,
        [MarshalAs(UnmanagedType.Bool)] bool wait);

    /// <summary><c>FlushViewOfFile</c>: write the changed pages of <paramref name="bytes"/> bytes from <paramref name="address"/> on, which lie in a view of a file, and wait until the device has them.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool FlushViewOfFile(nint address, nuint bytes);

    /// <summary><c>GetStdHandle</c>: the process's standard handle of a number (-11 is standard output). The handle is the
    /// process's, not the caller's to close.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    internal static partial nint GetStdHandle(int standardHandle);

    /// <summary><c>GetConsoleMode</c>: the mode of a console handle; false when the handle is no console.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool GetConsoleMode(nint console, out uint mode);

    /// <summary><c>SetConsoleMode</c>: give a console handle a mode; false when the console host refuses it.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool SetConsoleMode(nint console, uint mode);

    /// <summary><c>GetFileType</c>: <c>FILE_TYPE_DISK</c> (1), a character device, a pipe or unknown.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    internal static partial uint GetFileType(SafeFileHandle file);

    /// <summary><c>GetFileInformationByHandleEx</c> for the <c>FileIdInfo</c> class.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool GetFileInformationByHandleEx(SafeFileHandle file, int infoClass, out FileIdInfo info, int size);

    /// <summary><c>GetVolumeInformationByHandleW</c>, asked for the name of the file system alone.</summary>
    [LibraryImport(Library, EntryPoint = "GetVolumeInformationByHandleW", SetLastError = true, StringMarshalling = StringMarshalling.Utf16)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool GetVolumeInformationByHandle(SafeFileHandle file, Span<char> volumeName, int volumeNameSize, nint serialNumber, nint maximumComponentLength,
        nint flags, Span<char> fileSystemName, int fileSystemNameSize);

    /// <summary><c>CreateFileW</c>: a handle (invalid on failure, with the error in <c>GetLastError</c>).</summary>
    [LibraryImport(Library, EntryPoint = "CreateFileW", SetLastError = true, StringMarshalling = StringMarshalling.Utf16)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    internal static partial SafeFileHandle CreateFile(string name, uint access, uint share, IntPtr security, uint disposition,
        uint flags, IntPtr template);

    /// <summary><c>FILE_FLAG_BACKUP_SEMANTICS</c>: what <see cref="CreateFile"/> needs to open a folder.</summary>
    internal const uint FileFlagBackupSemantics = 0x0200_0000;

    /// <summary><c>FILE_NOTIFY_CHANGE_DIR_NAME</c>: a folder is made, removed or renamed.</summary>
    internal const uint FileNotifyChangeDirName = 2;

    /// <summary><c>WAIT_OBJECT_0</c>: what was waited for is there.</summary>
    internal const uint WaitObject0 = 0;

    /// <summary><c>WAIT_TIMEOUT</c>: it is not.</summary>
    internal const uint WaitTimeout = 258;

    /// <summary><c>FindFirstChangeNotificationW</c>: a handle that is signalled when what <paramref name="filter"/> names changes in the folder <paramref name="path"/>.</summary>
    [LibraryImport(Library, EntryPoint = "FindFirstChangeNotificationW", SetLastError = true, StringMarshalling = StringMarshalling.Utf16)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    internal static partial ChangeNotificationHandle FindFirstChangeNotification(string path, [MarshalAs(UnmanagedType.Bool)] bool watchSubtree, uint filter);

    /// <summary><c>FindNextChangeNotification</c>: arm the handle again.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool FindNextChangeNotification(ChangeNotificationHandle notification);

    /// <summary><c>FindCloseChangeNotification</c>.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    [return: MarshalAs(UnmanagedType.Bool)]
    internal static partial bool FindCloseChangeNotification(nint notification);

    /// <summary><c>WaitForSingleObject</c>.</summary>
    [LibraryImport(Library, SetLastError = true)]
    [DefaultDllImportSearchPaths(DllImportSearchPath.System32)]
    internal static partial uint WaitForSingleObject(ChangeNotificationHandle notification, uint milliseconds);
}

/// <summary>The handle of <see cref="Kernel32.FindFirstChangeNotification"/>.</summary>
[SupportedOSPlatform("windows")]
internal sealed class ChangeNotificationHandle() : SafeHandleZeroOrMinusOneIsInvalid(ownsHandle: true)
{
    /// <inheritdoc/>
    protected override bool ReleaseHandle() => Kernel32.FindCloseChangeNotification(handle);
}
