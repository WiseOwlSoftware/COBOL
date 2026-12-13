// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ A FILE A CHILD WROTE IS READ AFTER THE CHILD'S TREE, AND A FILE STILL HELD THEN NAMES ITS HOLDER
/// (DESIGN-landing-pipeline.md §3.3). <see cref="ProcessObserver"/> returns only once the child's tree is empty
/// (<see cref="ChildTree"/>), so no process of the tree holds a file its caller reads after it. A read refused then for
/// another process's hold is refused by a process outside the tree (a scanner, an indexer, a process an earlier test left
/// running), and that is a <see cref="HarnessNonObservationException"/> naming the holder, never an <see cref="IOException"/>
/// a test reports as its own failure: the holder is the cause, not the program under test. On Windows the holders are the
/// Restart Manager's list of the file's users (<c>RmGetList</c>); on Linux the processes whose open descriptors name the
/// file (there a refusal is the advisory lock .NET takes for a <see cref="FileShare"/>, which another .NET process holds).
/// </summary>
internal static class HeldFile
{
    /// <summary><see cref="File.ReadAllBytes"/>, with another process's hold raised as the non-observation that names it.</summary>
    public static byte[] ReadAllBytes(string path) => Read(path, File.ReadAllBytes);

    /// <summary><see cref="File.ReadAllText(string)"/>, with another process's hold raised as the non-observation that names it.</summary>
    public static string ReadAllText(string path) => Read(path, File.ReadAllText);

    private static T Read<T>(string path, Func<string, T> read)
    {
        try { return read(path); }
        catch (IOException e) when (IsHeldByAnother(e))
        {
            string holders = Holders(path);
            HarnessLog.Record($"NON-OBSERVATION  read of {path} :: held by {holders}");
            throw new HarnessNonObservationException(
                "⛔ HARNESS NON-OBSERVATION — this is NOT a value mismatch and NOT a compiler verdict.\n"
                + $"  file    : {path}\n"
                + $"  read    : {e.Message}\n"
                + $"  held by : {holders}\n"
                + "  The child's tree had ended when the file was read, so a process outside it holds the file, and what the\n"
                + $"  file says is not the program's to judge (the observation log at {HarnessLog.Path}).");
        }
    }

    /// <summary>Whether a read's <see cref="IOException"/> is another process's hold: on Windows a sharing or lock violation
    /// (ERROR_SHARING_VIOLATION 32, ERROR_LOCK_VIOLATION 33, the low word of the HRESULT); on Unix the advisory lock .NET
    /// takes for a <see cref="FileShare"/>, refused with <c>EWOULDBLOCK</c> (11, the HRESULT itself).</summary>
    internal static bool IsHeldByAnother(IOException e) =>
        OperatingSystem.IsWindows() ? (e.HResult & 0xFFFF) is 32 or 33 : e.HResult == 11;

    /// <summary>The processes that hold <paramref name="path"/> open, as a report names them; what the platform cannot say,
    /// said.</summary>
    internal static string Holders(string path)
    {
        try
        {
            string full = Path.GetFullPath(path);               // the Restart Manager and /proc both name a file by its full path
            IReadOnlyList<TreeMember> holders = OperatingSystem.IsWindows() ? RestartManager.Holders(full)
                : OperatingSystem.IsLinux() ? DescriptorHolders(full)
                : throw new PlatformNotSupportedException("a file's holders are read on Windows and Linux");
            return holders.Count == 0 ? "no process the platform names (the hold ended before it was asked)" : string.Join(", ", holders);
        }
        catch (Exception e) when (e is Win32Exception or IOException or UnauthorizedAccessException or PlatformNotSupportedException)
        {
            return $"not named ({e.GetType().Name}: {e.Message})";
        }
    }

    /// <summary>Every process whose open descriptors (<c>/proc/&lt;id&gt;/fd</c>) name <paramref name="full"/>, a full path; a
    /// process this host may not read is passed over.</summary>
    [SupportedOSPlatform("linux")]
    private static List<TreeMember> DescriptorHolders(string full)
    {
        var holders = new List<TreeMember>();
        foreach (string entry in Directory.EnumerateDirectories("/proc"))
        {
            if (!int.TryParse(Path.GetFileName(entry), NumberStyles.None, CultureInfo.InvariantCulture, out int id)) continue;
            try
            {
                if (Directory.EnumerateFileSystemEntries(Path.Combine(entry, "fd")).Any(fd => new FileInfo(fd).LinkTarget == full))
                    holders.Add(new TreeMember(id, File.ReadAllText(Path.Combine(entry, "comm")).TrimEnd()));
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { /* gone, or not this host's to read */ }
        }
        return holders;
    }

    /// <summary>The Restart Manager's list of the processes that use a file: a session, the file registered, the list read.</summary>
    [SupportedOSPlatform("windows")]
    private static class RestartManager
    {
        private const int ErrorMoreData = 234;
        private const int SessionKeyChars = 33;                 // CCH_RM_SESSION_KEY + 1

        public static List<TreeMember> Holders(string path)
        {
            var key = new char[SessionKeyChars];
            Check("RmStartSession", RmStartSession(out uint session, 0, key));
            try
            {
                Check("RmRegisterResources", RmRegisterResources(session, 1, [path], 0, IntPtr.Zero, 0, IntPtr.Zero));
                uint count = 0;
                RmProcessInfo[]? found = null;
                while (true)
                {
                    int result = RmGetList(session, out uint needed, ref count, found, out _);
                    if (result == 0) break;
                    if (result != ErrorMoreData) Check("RmGetList", result);
                    found = new RmProcessInfo[needed];
                    count = needed;
                }
                return [.. (found ?? []).Take((int)count).Select(p => new TreeMember(p.Process.ProcessId, p.AppName))];
            }
            finally { _ = RmEndSession(session); }
        }

        private static void Check(string call, int result)
        {
            if (result != 0) throw new Win32Exception(result, $"{call} failed: Win32 error {result} ({new Win32Exception(result).Message})");
        }

        /// <summary>RM_UNIQUE_PROCESS: the id and the start time (a FILETIME, two DWORDs), 12 bytes.</summary>
        [StructLayout(LayoutKind.Sequential)]
        private struct UniqueProcess
        {
            public int ProcessId;
            public uint StartTimeLow;
            public uint StartTimeHigh;
        }

        /// <summary>RM_PROCESS_INFO.</summary>
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        private struct RmProcessInfo
        {
            public UniqueProcess Process;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 256)] public string AppName;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 64)] public string ServiceShortName;
            public int ApplicationType;
            public uint AppStatus;
            public uint TerminalServicesSessionId;
            [MarshalAs(UnmanagedType.Bool)] public bool Restartable;
        }

        [DllImport("rstrtmgr.dll", CharSet = CharSet.Unicode)]
        private static extern int RmStartSession(out uint session, int flags, [Out] char[] sessionKey);

        [DllImport("rstrtmgr.dll")]
        private static extern int RmEndSession(uint session);

        [DllImport("rstrtmgr.dll", CharSet = CharSet.Unicode)]
        private static extern int RmRegisterResources(uint session, uint fileCount,
            [MarshalAs(UnmanagedType.LPArray, ArraySubType = UnmanagedType.LPWStr)] string[] files,
            uint applicationCount, IntPtr applications, uint serviceCount, IntPtr services);

        [DllImport("rstrtmgr.dll")]
        private static extern int RmGetList(uint session, out uint needed, ref uint count, [In, Out] RmProcessInfo[]? processes,
            out uint rebootReasons);
    }
}
