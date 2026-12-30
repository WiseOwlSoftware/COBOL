// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// The lock of a Unix whose kernel has no open-file-description byte ranges (macOS above all): <c>flock</c>, which locks the whole file, belongs to the
/// open file description, waits in the kernel and goes with the description. Its operations have the same values on every Unix.
/// </summary>
internal static class WholeFileLock
{
    private const int LOCK_SH = 1;
    private const int LOCK_EX = 2;
    private const int LOCK_NB = 4;
    private const int LOCK_UN = 8;
    private const int EINTR = 4;

    /// <summary>Lock the file <paramref name="file"/> is open on, waiting for the holders in the way when <paramref name="wait"/>.</summary>
    internal static RegionLockResult Ask(SafeFileHandle file, bool exclusive, bool wait)
    {
        while (true)
        {
            int errno = Call(file, (exclusive ? LOCK_EX : LOCK_SH) | (wait ? 0 : LOCK_NB));
            if (errno == 0) return RegionLockResult.Ok;
            if (errno == HostFaultClassifier.UnixWouldBlock) return RegionLockResult.Held;
            if (errno != EINTR) return RegionLockResult.Unavailable;
        }
    }

    /// <summary>Give the lock back.</summary>
    internal static void Free(SafeFileHandle file) => _ = Call(file, LOCK_UN);

    private static int Call(SafeFileHandle file, int operation)
    {
        bool added = false;
        try
        {
            file.DangerousAddRef(ref added);
            return LibC.LockFile((int)file.DangerousGetHandle(), operation) == 0 ? 0 : Marshal.GetLastPInvokeError();
        }
        finally { if (added) file.DangerousRelease(); }
    }
}
