// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Runtime.InteropServices;
using System.Text;
using Microsoft.Diagnostics.Runtime;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ WHERE A HUNG CHILD WAITS (kb/Work PB6964). <see cref="ProcessObserver"/> kills a child that outlives its budget, and
/// until this existed it recorded only how much processor time the child had used, how busy the host was and what the
/// child had written, so a file-I/O program that sat 120 s at 1.6-3.3 s of processor time on a half-busy host ended every
/// sighting at "re-gate" with no sign of what it waited on. <see cref="Capture"/> is called BEFORE the kill and writes
/// the stack of every managed thread of the child and of each process it started to a file beside the observation log.
/// <para>HOW. The runtime's own data access (ClrMD, <c>Microsoft.Diagnostics.Runtime</c>) attaches to the process, which it
/// suspends for the read, and walks each thread's stack; a thread blocked in a kernel wait shows the managed frames above
/// the wait, which name the member that called it. No cooperation from the child is needed, and a child that is not a .NET
/// process is reported as one with no managed runtime.</para>
/// <para>BOUNDED, AND NEVER HIDING THE TIMEOUT. The whole capture is limited to <see cref="CaptureBudgetMs"/>, each thread
/// to <see cref="MaxFrames"/> frames and the file to <see cref="MaxFileChars"/> characters. A capture that fails or runs
/// out of time says so in the line it returns; it never throws, and the caller kills the child either way.</para>
/// </summary>
internal static class HungChildStacks
{
    /// <summary>The time the capture of one hung child and its descendants may take, in all.</summary>
    internal const int CaptureBudgetMs = 20_000;

    /// <summary>The most frames written for one thread.</summary>
    internal const int MaxFrames = 64;

    /// <summary>The most characters written to the stack file.</summary>
    internal const int MaxFileChars = 256 * 1024;

    /// <summary>How many threads, and how many frames of each, the one-line summary keeps.</summary>
    private const int SummaryThreads = 4, SummaryFrames = 3;

    /// <summary>Write the stacks of process <paramref name="id"/> and its descendants to a file beside the observation log
    /// and return the line that names it: the file, the count of threads, and the top frames of the first few threads. The
    /// <paramref name="reader"/> reads one process's stacks; it is a parameter so a test steps a failure with no process.
    /// <paramref name="budgetMs"/> bounds the whole capture (<see cref="CaptureBudgetMs"/> for the observer, which kills the child
    /// either way); a test that asserts what the capture READ passes <see cref="Timeout.Infinite"/>, because on a loaded host the
    /// attach alone can outlast any fixed span, and that test's assertion is on the stacks, never the time.</summary>
    internal static string Capture(int id, Func<int, ProcessStacks>? reader = null, int budgetMs = CaptureBudgetMs)
    {
        Func<int, ProcessStacks> read = reader ?? ReadManagedStacks;
        try
        {
            var stacks = new List<ProcessStacks>();
            using var done = new ManualResetEventSlim();
            var worker = new Thread(() =>
            {
                try
                {
                    foreach (int pid in DescendantsOf(id).Prepend(id))
                    {
                        ProcessStacks one;
                        try { one = read(pid); }
                        catch (Exception e) { one = ProcessStacks.Failed(pid, $"{e.GetType().Name}: {e.Message}"); }
                        lock (stacks) stacks.Add(one);
                    }
                }
                finally { done.Set(); }
            }) { IsBackground = true, Name = "hung-child stacks" };
            worker.Start();
            bool finished = done.Wait(budgetMs);
            ProcessStacks[] taken;
            lock (stacks) taken = [.. stacks];
            string file = Path.Combine(Path.GetDirectoryName(Path.GetFullPath(HarnessLog.Path))!,
                string.Create(CultureInfo.InvariantCulture, $"hung-stacks-{id}-{Environment.TickCount64}.txt"));
            File.WriteAllText(file, Render(taken, finished, budgetMs));
            return Summarize(file, taken, finished);
        }
        catch (Exception e)
        {
            return $"stacks: not captured ({e.GetType().Name}: {e.Message})";
        }
    }

    /// <summary>The stack file's text: one block per process, one per thread, innermost frame first.</summary>
    internal static string Render(IReadOnlyList<ProcessStacks> processes, bool finished, int budgetMs = CaptureBudgetMs)
    {
        var text = new StringBuilder();
        foreach (ProcessStacks p in processes)
        {
            text.Append("PROCESS ").Append(p.Id.ToString(CultureInfo.InvariantCulture)).Append(' ').AppendLine(p.Failure ?? "");
            foreach (ThreadStack t in p.Threads)
            {
                text.Append("  THREAD ").Append(t.Id.ToString(CultureInfo.InvariantCulture)).AppendLine();
                foreach (string frame in t.Frames) text.Append("    ").AppendLine(frame);
            }
        }
        if (!finished) text.Append("(the capture ran out of its ").Append(budgetMs).AppendLine(" ms; later processes are missing)");
        return text.Length <= MaxFileChars ? text.ToString() : text.ToString(0, MaxFileChars) + "\n(cut at the file's size limit)\n";
    }

    private static string Summarize(string file, IReadOnlyList<ProcessStacks> processes, bool finished)
    {
        int threads = processes.Sum(p => p.Threads.Count);
        var line = new StringBuilder($"stacks: {file} ({processes.Count} process(es), {threads} managed thread(s)");
        if (!finished) line.Append(", capture out of time");
        foreach (ProcessStacks p in processes.Where(p => p.Failure is not null))
            line.Append("; process ").Append(p.Id.ToString(CultureInfo.InvariantCulture)).Append(" not read: ").Append(p.Failure);
        line.Append(')');
        string[] tops = [.. processes.SelectMany(p => p.Threads).Where(t => t.Frames.Count > 0).Take(SummaryThreads)
            .Select(t => string.Join(" < ", t.Frames.Take(SummaryFrames)))];
        if (tops.Length > 0) line.Append(" top: ").Append(string.Join(" ⏎ ", tops));
        return line.ToString();
    }

    /// <summary>The managed threads of one process, read through the runtime's data access.</summary>
    private static ProcessStacks ReadManagedStacks(int pid)
    {
        using DataTarget target = DataTarget.AttachToProcess(pid, suspend: true);
        if (target.ClrVersions.Length == 0) return ProcessStacks.Failed(pid, "no managed runtime in the process");
        var threads = new List<ThreadStack>();
        foreach (ClrInfo info in target.ClrVersions)
        {
            using ClrRuntime runtime = info.CreateRuntime();
            foreach (ClrThread thread in runtime.Threads)
            {
                var frames = new List<string>();
                foreach (ClrStackFrame frame in thread.EnumerateStackTrace(includeContext: false, maxFrames: MaxFrames))
                    frames.Add(frame.ToString() ?? "(unnamed frame)");
                threads.Add(new ThreadStack((int)thread.OSThreadId, frames));
            }
        }
        return new ProcessStacks(pid, threads, null);
    }

    /// <summary>The ids of every process that descends from <paramref name="id"/>.</summary>
    internal static IReadOnlyList<int> DescendantsOf(int id)
    {
        Dictionary<int, int> parents = ParentsOfAllProcesses();
        var found = new List<int>();
        var frontier = new Queue<int>([id]);
        while (frontier.TryDequeue(out int parent))
            foreach (int child in parents.Where(kv => kv.Value == parent && kv.Key != id && !found.Contains(kv.Key)).Select(kv => kv.Key).ToList())
            {
                found.Add(child);
                frontier.Enqueue(child);
            }
        return found;
    }

    private static Dictionary<int, int> ParentsOfAllProcesses()
    {
        var parents = new Dictionary<int, int>();
        if (OperatingSystem.IsWindows())
        {
            IntPtr snapshot = CreateToolhelp32Snapshot(0x2 /* TH32CS_SNAPPROCESS */, 0);
            if (snapshot == new IntPtr(-1)) return parents;
            try
            {
                var entry = new ProcessEntry32 { Size = (uint)Marshal.SizeOf<ProcessEntry32>() };
                for (bool more = Process32First(snapshot, ref entry); more; more = Process32Next(snapshot, ref entry))
                    parents[(int)entry.ProcessId] = (int)entry.ParentProcessId;
            }
            finally { CloseHandle(snapshot); }
        }
        else if (Directory.Exists("/proc"))
        {
            foreach (string dir in Directory.EnumerateDirectories("/proc"))
            {
                if (!int.TryParse(Path.GetFileName(dir), NumberStyles.None, CultureInfo.InvariantCulture, out int pid)) continue;
                try
                {
                    // "pid (comm) state ppid ...": comm may hold spaces and parentheses, so read after its LAST ')'.
                    string stat = File.ReadAllText(Path.Combine(dir, "stat"));
                    string[] after = stat[(stat.LastIndexOf(')') + 2)..].Split(' ');
                    parents[pid] = int.Parse(after[1], CultureInfo.InvariantCulture);
                }
                catch (Exception e) when (e is IOException or UnauthorizedAccessException or FormatException or ArgumentOutOfRangeException) { }
            }
        }
        return parents;
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct ProcessEntry32
    {
        public uint Size, Usage, ProcessId;
        public UIntPtr DefaultHeapId;
        public uint ModuleId, Threads, ParentProcessId;
        public int PriorityClassBase;
        public uint Flags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)] public string ExeFile;
    }

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern IntPtr CreateToolhelp32Snapshot(uint flags, uint processId);

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool Process32First(IntPtr snapshot, ref ProcessEntry32 entry);

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool Process32Next(IntPtr snapshot, ref ProcessEntry32 entry);

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool CloseHandle(IntPtr handle);
}

/// <summary>One managed thread's stack, innermost frame first.</summary>
internal sealed record ThreadStack(int Id, IReadOnlyList<string> Frames);

/// <summary>The managed stacks of one process, or why they could not be read.</summary>
internal sealed record ProcessStacks(int Id, IReadOnlyList<ThreadStack> Threads, string? Failure)
{
    internal static ProcessStacks Failed(int id, string why) => new(id, [], why);
}
