// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// <c>O_APPEND</c>, the append of a Unix host: each write of the handle lands at the end of the file as it stands then, so that two programs that add to one file never write over each other,
/// with no lock and on a host that has none. .NET's <see cref="FileMode.Append"/> is not that: it seeks to the end once, when the file is opened.
/// </summary>
internal static class UnixAppend
{
    private const int F_GETFL = 3, F_SETFL = 4;   // the same on every Unix

    private static int O_APPEND => OperatingSystem.IsLinux() ? 0x400 : 0x8;   // Linux; macOS and the BSDs

    /// <summary>Give <paramref name="handle"/> the append of the host, for good: a write at an offset (<c>pwrite</c>) appends too, so the handle must have no other use. False on a host that
    /// has none (Windows) and where it does not take: the flags are read back, and nothing else is believed.</summary>
    internal static bool Begin(SafeFileHandle handle)
    {
        if (OperatingSystem.IsWindows()) return false;
        bool added = false;
        try
        {
            handle.DangerousAddRef(ref added);
            int fd = (int)handle.DangerousGetHandle();
            int flags = LibC.Fcntl(fd, F_GETFL, 0);
            if (flags < 0) return false;
            if ((flags & O_APPEND) != 0) return true;
            _ = OperatingSystem.IsMacOS() && RuntimeInformation.ProcessArchitecture == Architecture.Arm64
                ? LibC.AppleArmFcntl(fd, F_SETFL, 0, 0, 0, 0, 0, 0, flags | O_APPEND)
                : LibC.Fcntl(fd, F_SETFL, flags | O_APPEND);
            return LibC.Fcntl(fd, F_GETFL, 0) is >= 0 and var now && (now & O_APPEND) != 0;
        }
        catch (Exception e) when (e is EntryPointNotFoundException or DllNotFoundException) { return false; }
        finally { if (added) handle.DangerousRelease(); }
    }
}
