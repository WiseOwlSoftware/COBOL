// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Globalization;
using System.IO.Pipes;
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
            // The Restart Manager names a file by its full path; /proc by the path the kernel resolved, every link in it followed.
            if (OperatingSystem.IsWindows()) return DescribeHolders(RestartManager.Holders(Path.GetFullPath(path)), []);
            if (OperatingSystem.IsLinux())
            {
                var (holders, unread) = DescriptorHolders(RealPath(path), except: 0);
                return DescribeHolders(holders, unread);
            }
            throw new PlatformNotSupportedException("a file's holders are read on Windows and Linux");
        }
        catch (Exception e) when (e is Win32Exception or IOException or UnauthorizedAccessException or PlatformNotSupportedException)
        {
            return $"not named ({e.GetType().Name}: {e.Message})";
        }
    }

    /// <summary>The processes other than this one that hold the pipe <paramref name="reader"/> reads a child's output from, as a
    /// report names them: on Linux each process whose descriptors name the pipe (<c>pipe:[inode]</c>, the link of this
    /// process's own end). Windows names none: every process that could hold it was in the child's job.</summary>
    internal static string PipeHolders(StreamReader reader)
    {
        if (!OperatingSystem.IsLinux()) return "not named on this platform (every process that could hold it was in the child's job)";
        try
        {
            // The runtime reads a Unix child's output through an anonymous pipe stream whose handle is the descriptor.
            var pipe = (AnonymousPipeClientStream)reader.BaseStream;
            string? link = new FileInfo($"/proc/self/fd/{pipe.SafePipeHandle.DangerousGetHandle()}").LinkTarget;
            if (link is null) return "not named (this process's end of it has no link in /proc/self/fd)";
            var (holders, unread) = DescriptorHolders(link, except: Environment.ProcessId);
            return DescribeHolders(holders, unread);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or InvalidCastException or ObjectDisposedException)
        {
            return $"not named ({e.GetType().Name}: {e.Message})";
        }
    }

    /// <summary>How many of the processes a report could not read it names by id.</summary>
    internal const int MaxNamedUnread = 10;

    /// <summary>The holders of a file or pipe as a report names them. A process whose descriptors this host may not read
    /// (another user's, on Linux) may be a holder too, so the report says how many there were and names the first
    /// <see cref="MaxNamedUnread"/>; only a search that read every process and found none says the hold had ended.</summary>
    internal static string DescribeHolders(IReadOnlyList<TreeMember> holders, IReadOnlyList<int> unread)
    {
        string unreadText = unread.Count == 0 ? "" : $"{unread.Count} process(es) whose descriptors this host may not read ("
            + string.Join(", ", unread.Take(MaxNamedUnread)) + (unread.Count > MaxNamedUnread ? ", …)" : ")");
        if (holders.Count > 0) return string.Join(", ", holders) + (unread.Count == 0 ? "" : $"; not read: {unreadText}");
        return unread.Count == 0
            ? "no process the platform names (the hold ended before it was asked)"
            : $"no process this host could read; not read: {unreadText}";
    }

    /// <summary>Every process but <paramref name="except"/> whose open descriptors (<c>/proc/&lt;id&gt;/fd</c>) link to
    /// <paramref name="target"/>, and every process whose descriptors this host may not read.</summary>
    [SupportedOSPlatform("linux")]
    private static (List<TreeMember> Holders, List<int> Unread) DescriptorHolders(string target, int except)
    {
        var holders = new List<TreeMember>();
        var unread = new List<int>();
        foreach (string entry in Directory.EnumerateDirectories("/proc"))
        {
            if (!int.TryParse(Path.GetFileName(entry), NumberStyles.None, CultureInfo.InvariantCulture, out int id) || id == except)
                continue;
            try
            {
                if (Directory.EnumerateFileSystemEntries(Path.Combine(entry, "fd")).Any(fd => new FileInfo(fd).LinkTarget == target))
                    holders.Add(new TreeMember(id, File.ReadAllText(Path.Combine(entry, "comm")).TrimEnd()));
            }
            catch (UnauthorizedAccessException) { unread.Add(id); }
            catch (IOException) { /* it ended while it was read */ }
        }
        return (holders, unread);
    }

    /// <summary><paramref name="path"/> as the kernel names an open file in <c>/proc/&lt;id&gt;/fd</c>: absolute, with every
    /// symbolic link in it resolved (<c>realpath</c>); its full path when it cannot be resolved.</summary>
    [SupportedOSPlatform("linux")]
    private static string RealPath(string path)
    {
        IntPtr resolved = RealPathOf(path, IntPtr.Zero);
        if (resolved == IntPtr.Zero) return Path.GetFullPath(path);
        try { return Marshal.PtrToStringUTF8(resolved) ?? Path.GetFullPath(path); }
        finally { Free(resolved); }
    }

    [DllImport("libc", EntryPoint = "realpath", SetLastError = true)]
    private static extern IntPtr RealPathOf([MarshalAs(UnmanagedType.LPUTF8Str)] string path, IntPtr resolved);

    [DllImport("libc", EntryPoint = "free")]
    private static extern void Free(IntPtr pointer);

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
