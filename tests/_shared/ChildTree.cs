// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>One process of a <see cref="ChildTree"/>, as a report names it: its id and its program's name.</summary>
internal readonly record struct TreeMember(int Id, string Name)
{
    public override string ToString() => $"process {Id} ({Name})";
}

/// <summary>
/// ⛔ THE ONE LAUNCHER OF A TEST'S CHILD, AND THE TREE OF PROCESSES IT OWNS (DESIGN-landing-pipeline.md §3.3). The two
/// child-process instruments, <see cref="ProcessObserver"/> and <see cref="LiveProcess"/>, start every child a test runs
/// through <see cref="Start"/>; the one child .NET's start cannot give, a Windows pseudoconsole's, is started suspended by
/// <c>WindowsPseudoConsole</c> and made a tree by <see cref="Adopt"/> before it runs. Nothing else in a test source starts a
/// process (the RepoDrift assembly's <c>ProcessObservationDriftTests</c> reads every committed test source for it).
/// <para>WHY THE TREE. A child is rarely one process: <c>cmd.exe /c probe.cmd</c> runs <c>cobol</c>, a node dry run runs python
/// and git, a build runs its compilers. An observer that measures, kills and waits for the first process reads the shell's
/// 0.0 s of processor time while its child does the work, kills the shell and leaves the child running, and hands its caller a
/// file a killed grandchild still holds. The tree is the unit: its processor time, its live processes, its kill, its end.</para>
/// <para>ON WINDOWS the tree is a job object of its own, made with <c>JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE</c> and no breakaway,
/// whose one handle this host holds and no child inherits. The child is started SUSPENDED, put in the job, and only then
/// resumed: it runs no instruction outside the job, so nothing it does first (node, whose libuv puts its first spawn in a job
/// of its own) keeps it or a descendant out, and every process it starts is born in the job. A job assigned after the child
/// runs loses that race with <c>ERROR_ACCESS_DENIED</c>: the five gate reds of
/// <c>ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm</c>. The host's death closes the job's last handle, and the
/// operating system kills the tree with it (NIST DB205A, run without its MCS definitions, busy-looped a core for five hours
/// after its host and worktree were gone).</para>
/// <para>ON LINUX the tree is a process group: the child calls <c>setsid</c> between its fork and its exec
/// (<see cref="ProcessStartInfo.StartDetached"/>), so it leads a session and a group of its own, and every descendant is in the
/// group unless it makes one of its own (a daemon's <c>setsid</c>). The members are read from <c>/proc</c>; a zombie holds
/// nothing and is not a member (a CI runner's subreaper reaps late). A host that dies does not take the group with it, by
/// decision: the equivalent, <c>PR_SET_PDEATHSIG</c>, fires when the forking THREAD ends, which would kill a healthy child when
/// a test's pool thread retires; the Linux runs are CI's merge group and WSL legs, whose runner ends every process it started.</para>
/// <para>ONLY THE CHILD'S OWN STANDARD HANDLES ARE INHERITED. The start names an explicit handle list
/// (<see cref="ProcessStartInfo.InheritedHandles"/>, empty: the three standard handles and nothing else), which .NET starts under
/// the shared side of its process-start lock. A start that inherits every inheritable handle (the runtime's
/// <c>ServerActivation</c>, run in a test host) takes that lock's exclusive side, so it never runs while this child's pipe ends
/// are inheritable, and no process outside the tree holds a pipe end the observer reads to its end. That is why the start is
/// .NET's own, suspended, and not a <c>CreateProcessW</c> of the harness's with <c>PROC_THREAD_ATTRIBUTE_JOB_LIST</c>: a start
/// outside the lock leaks its inheritable pipe ends into a concurrent one, and the only way into the lock
/// (<c>WindowsProcessStartArguments.Start</c>) hands its arguments as pointers, unsafe code no test project builds.</para>
/// </summary>
internal sealed class ChildTree : IDisposable
{
    /// <summary>How long a wait for the tree's end sleeps before it looks again when nothing it holds can be waited on (a
    /// process it could not open on Windows; every process on Linux, where the group is read, not waited on).</summary>
    private const int PollMs = 10;

    private readonly Members _members;

    private ChildTree(Process root, Members members)
    {
        Root = root;
        _members = members;
    }

    /// <summary>The process the tree was started as: its exit code, its standard streams, its id.</summary>
    public Process Root { get; }

    /// <summary>Start <paramref name="psi"/> as the root of a tree of its own. A start the operating system refuses throws
    /// as <see cref="Process.Start(ProcessStartInfo)"/> does (a <see cref="Win32Exception"/> for a program that cannot be
    /// run); a job the operating system refuses throws a <see cref="Win32Exception"/> naming its call.</summary>
    public static ChildTree Start(ProcessStartInfo psi)
    {
        psi.UseShellExecute = false;
        psi.InheritedHandles = [];
        if (OperatingSystem.IsWindows()) return StartInJob(psi);
        if (!OperatingSystem.IsLinux())
            throw new PlatformNotSupportedException("a child's tree is a job object on Windows and a process group read from /proc on Linux");
        psi.StartDetached = true;
        var root = Process.Start(psi) ?? throw new InvalidOperationException($"no process started for '{ProcessObserver.CommandLine(psi)}'");
        return new ChildTree(root, new GroupMembers(root.Id));
    }

    [SupportedOSPlatform("windows")]
    private static ChildTree StartInJob(ProcessStartInfo psi)
    {
        psi.StartSuspended = true;
        return BornInJob(
            () => Process.Start(psi) ?? throw new InvalidOperationException($"no process started for '{ProcessObserver.CommandLine(psi)}'"),
            root => root.SafeHandle.Resume());
    }

    /// <summary>Make process <paramref name="id"/>, which another start made SUSPENDED, the root of a tree of its own, and let
    /// it run: a child only <c>CreateProcessW</c> starts (a pseudoconsole's: <c>PROC_THREAD_ATTRIBUTE_PSEUDOCONSOLE</c>, which
    /// .NET's start cannot give). It is put in the tree's job, and only then <paramref name="resume"/> resumes its first thread,
    /// so, as with <see cref="Start"/>, it runs no instruction outside the tree. A process that cannot be put in the job is
    /// killed, and the refusal throws a <see cref="Win32Exception"/> naming its call.</summary>
    [SupportedOSPlatform("windows")]
    public static ChildTree Adopt(int id, Action resume) => BornInJob(() => Process.GetProcessById(id), _ => resume());

    /// <summary>The birth of a Windows tree: the root <paramref name="suspended"/> gives, not yet run, is put in a job of its
    /// own and then <paramref name="resume"/>d. A root that cannot be put in the job is killed, and the job released.</summary>
    [SupportedOSPlatform("windows")]
    private static ChildTree BornInJob(Func<Process> suspended, Action<Process> resume)
    {
        var job = JobMembers.Create();
        Process? root = null;
        try
        {
            root = suspended();
            job.Assign(root.SafeHandle);
            resume(root);
            return new ChildTree(root, job);
        }
        catch
        {
            if (root is not null)
            {
                try { root.Kill(); } catch (InvalidOperationException) { /* it ended first */ }
                root.Dispose();
            }
            job.Dispose();
            throw;
        }
    }

    /// <summary>The tree's live processes, the root among them while it runs.</summary>
    public IReadOnlyList<TreeMember> Live() => _members.Live();

    /// <summary>The processor time the tree has used. On Windows the job's own accounting: every process that ran in it,
    /// ended or not. On Linux the group's processes and the children they reaped; a process reaped outside the group (an
    /// orphan the subreaper takes) takes its time with it.</summary>
    public TimeSpan ProcessorTime() => _members.ProcessorTime();

    /// <summary>The tree as a report names it: its processor time and its live processes. Near the budget is spinning, near
    /// zero blocked or starved, and the processes say which program did it.</summary>
    public string Describe()
    {
        try
        {
            IReadOnlyList<TreeMember> live = Live();
            string processes = live.Count == 0 ? "" : ": " + string.Join(", ", live);
            return string.Create(CultureInfo.InvariantCulture,
                $"its tree had used {ProcessorTime().TotalSeconds:0.0} s of processor time; {live.Count} live process(es){processes}");
        }
        catch (Exception e) when (e is Win32Exception or IOException or UnauthorizedAccessException)
        {
            return $"its tree is not readable ({e.GetType().Name}: {e.Message})";
        }
    }

    /// <summary>Wait up to <paramref name="ms"/> for the root to exit and then for the tree to be empty: no process of it runs
    /// and every one has closed its handles. True when it is.</summary>
    public bool WaitForEnd(int ms)
    {
        long deadline = Environment.TickCount64 + ms;
        return Root.WaitForExit(ms) && _members.AwaitEnd(deadline).Count == 0;
    }

    /// <summary>Kill every process of the tree and wait up to <paramref name="ms"/> for it to be empty. Returns the processes
    /// still alive then: none, or the survivors a report names.</summary>
    public IReadOnlyList<TreeMember> Kill(int ms) => _members.KillAndAwaitEnd(Environment.TickCount64 + ms);

    /// <summary>Kill what is left of the tree without waiting, as the host's death would, and release it.</summary>
    public void Dispose()
    {
        _members.Dispose();
        Root.Dispose();
    }

    /// <summary>Wait up to <paramref name="ms"/> for the process <paramref name="id"/> to exit; true when it has, or when no
    /// process has the id. On Windows a process has exited once its process object is signaled, after its handles are closed;
    /// on Linux once <c>/proc</c> has no entry for it or reads it a zombie.</summary>
    public static bool WaitForExitById(int id, int ms)
    {
        if (OperatingSystem.IsWindows()) return JobMembers.WaitForExitById(id, ms);
        if (!OperatingSystem.IsLinux()) throw new PlatformNotSupportedException("a process is read by id on Windows and Linux");
        long deadline = Environment.TickCount64 + ms;
        while (GroupMembers.Running(id))
        {
            if (Environment.TickCount64 >= deadline) return false;
            Thread.Sleep(PollMs);
        }
        return true;
    }

    private static int Remaining(long deadline) => (int)Math.Clamp(deadline - Environment.TickCount64, 0, int.MaxValue);

    /// <summary>The processes of the tree as the operating system keeps them: a job object, or a process group.</summary>
    private abstract class Members : IDisposable
    {
        /// <summary>The tree's live processes now.</summary>
        public abstract IReadOnlyList<TreeMember> Live();

        /// <summary>The processor time the tree has used.</summary>
        public abstract TimeSpan ProcessorTime();

        /// <summary>Wait until the tree is empty or <paramref name="deadline"/> (an <see cref="Environment.TickCount64"/>)
        /// passes. Returns the processes still alive then: none when the tree is empty.</summary>
        public abstract IReadOnlyList<TreeMember> AwaitEnd(long deadline);

        /// <summary>Kill every process of the tree and wait as <see cref="AwaitEnd"/> does.</summary>
        public abstract IReadOnlyList<TreeMember> KillAndAwaitEnd(long deadline);

        /// <summary>Kill what is left without waiting and release what the tree holds.</summary>
        public abstract void Dispose();
    }

    /// <summary>
    /// The tree as a Windows job object. Its end is read from process objects, never from the job's list alone: Windows drops
    /// a process from the list BEFORE it closes that process's handles, so a killed grandchild still holds the root's output
    /// file after the list reads empty (<c>scripts/process_job.py</c> measured it, 18 kills of 50). A process object is
    /// signaled only once its handle table is run down, and a handle open on it keeps its id from going to another process,
    /// so the wait holds a <c>SYNCHRONIZE</c> handle to every process the job lists, opened BEFORE a kill, and the tree has
    /// ended when the list holds no process this wait has not seen signaled.
    /// </summary>
    [SupportedOSPlatform("windows")]
    private sealed class JobMembers : Members
    {
        private const int JobObjectBasicAccountingInformationClass = 1;
        private const int JobObjectBasicProcessIdListClass = 3;
        private const int JobObjectExtendedLimitInformationClass = 9;
        private const uint JobObjectLimitKillOnJobClose = 0x2000;
        private const uint Synchronize = 0x0010_0000;
        private const uint ProcessQueryLimitedInformation = 0x1000;
        private const int ErrorAccessDenied = 5;
        private const int ErrorMoreData = 234;
        private const uint WaitObject0 = 0;

        /// <summary>The exit code of a process the tree's kill ends, as <see cref="Process.Kill()"/> gives one.</summary>
        private const uint KilledExitCode = 0xFFFF_FFFF;

        private readonly JobHandle _job;

        /// <summary>Every process of the job this host has opened, by id, until the tree is released.</summary>
        private readonly Dictionary<int, SafeProcessHandle> _held = [];

        private JobMembers(JobHandle job) => _job = job;

        /// <summary>A job whose processes die with its last handle and none of which may leave it. A job the operating system
        /// refuses fails loudly: a host that cannot bind its children leaks them silently.</summary>
        public static JobMembers Create()
        {
            JobHandle job = CreateJobObjectW(IntPtr.Zero, null);
            if (job.IsInvalid)
            {
                int error = Marshal.GetLastPInvokeError();
                job.Dispose();
                throw Failure("CreateJobObjectW", error);
            }
            var info = new ExtendedLimitInformation { BasicLimitInformation = new BasicLimitInformation { LimitFlags = JobObjectLimitKillOnJobClose } };
            if (!SetInformationJobObject(job, JobObjectExtendedLimitInformationClass, ref info, (uint)Marshal.SizeOf<ExtendedLimitInformation>()))
            {
                int error = Marshal.GetLastPInvokeError();
                job.Dispose();
                throw Failure("SetInformationJobObject(JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE)", error);
            }
            return new JobMembers(job);
        }

        /// <summary>Put <paramref name="process"/> in the job. The launcher calls it while the process is suspended; a
        /// process that has run and made a job of its own is refused (<c>ERROR_ACCESS_DENIED</c>), which fails loudly.</summary>
        public void Assign(SafeProcessHandle process)
        {
            if (!AssignProcessToJobObject(_job, process)) throw Failure("AssignProcessToJobObject", Marshal.GetLastPInvokeError());
        }

        public override IReadOnlyList<TreeMember> Live() => [.. ListedIds().Select(id => new TreeMember(id, NameOf(id)))];

        public override TimeSpan ProcessorTime()
        {
            if (!QueryInformationJobObject(_job, JobObjectBasicAccountingInformationClass, out BasicAccountingInformation info,
                    Marshal.SizeOf<BasicAccountingInformation>(), IntPtr.Zero))
                throw Failure("QueryInformationJobObject(JobObjectBasicAccountingInformation)", Marshal.GetLastPInvokeError());
            return TimeSpan.FromTicks(info.TotalUserTime + info.TotalKernelTime);   // both in 100 ns units, a tick's
        }

        public override IReadOnlyList<TreeMember> AwaitEnd(long deadline)
        {
            var ended = new HashSet<int>();
            while (true)
            {
                bool unopened = HoldListed();
                var pending = _held.Where(h => !ended.Contains(h.Key)).ToList();
                foreach (var (id, handle) in pending)
                {
                    if (WaitForSingleObject(handle, (uint)Remaining(deadline)) != WaitObject0)
                        return [.. _held.Keys.Where(k => !ended.Contains(k)).Select(k => new TreeMember(k, NameOf(k)))];
                    ended.Add(id);
                }
                if (pending.Count > 0) continue;                // every process it held has ended: list the job again
                if (!unopened)
                {
                    Release();
                    return [];
                }
                if (Environment.TickCount64 >= deadline)
                    return [.. ListedIds().Where(id => !ended.Contains(id)).Select(id => new TreeMember(id, NameOf(id)))];
                Thread.Sleep(PollMs);                           // a listed process it cannot open: look again
            }
        }

        public override IReadOnlyList<TreeMember> KillAndAwaitEnd(long deadline)
        {
            HoldListed();                                       // ⛔ before the kill: a killed process leaves the list first
            if (!TerminateJobObject(_job, KilledExitCode)) throw Failure("TerminateJobObject", Marshal.GetLastPInvokeError());
            return AwaitEnd(deadline);
        }

        public override void Dispose()
        {
            Release();
            _job.Dispose();                                     // the last handle: the operating system kills what is left
        }

        private void Release()
        {
            foreach (SafeProcessHandle handle in _held.Values) handle.Dispose();
            _held.Clear();
        }

        /// <summary>Open every process the job lists that this host does not hold yet. True when a listed process that has
        /// not ended could not be opened, so the wait cannot see its end and must look again.</summary>
        private bool HoldListed()
        {
            bool unopened = false;
            foreach (int id in ListedIds())
            {
                if (_held.ContainsKey(id)) continue;
                SafeProcessHandle handle = OpenProcess(Synchronize | ProcessQueryLimitedInformation, false, id);
                if (handle.IsInvalid)
                {
                    unopened |= Marshal.GetLastPInvokeError() == ErrorAccessDenied;   // any other refusal: no such process, it has ended
                    handle.Dispose();
                    continue;
                }
                if (IsProcessInJob(handle, _job, out bool inJob) && inJob) _held[id] = handle;
                else handle.Dispose();                          // the id went to a process outside the tree after it was listed
            }
            return unopened;
        }

        /// <summary>The ids the job lists: its own processes and those of every job nested in it.</summary>
        private List<int> ListedIds()
        {
            // JOBOBJECT_BASIC_PROCESS_ID_LIST: the count of processes assigned, the count listed, then one ULONG_PTR per id. A
            // buffer too small for every id is refused with ERROR_MORE_DATA, and the call is made again with a larger one.
            int capacity = 16;
            while (true)
            {
                var buffer = new byte[8 + capacity * IntPtr.Size];
                if (!QueryInformationJobObject(_job, JobObjectBasicProcessIdListClass, buffer, buffer.Length, IntPtr.Zero))
                {
                    int error = Marshal.GetLastPInvokeError();
                    if (error != ErrorMoreData) throw Failure("QueryInformationJobObject(JobObjectBasicProcessIdList)", error);
                    capacity = Math.Max(capacity * 2, BitConverter.ToInt32(buffer, 0) + 16);
                    continue;
                }
                int listed = BitConverter.ToInt32(buffer, 4);
                var ids = new List<int>(listed);
                for (int i = 0; i < listed; i++)
                    ids.Add(IntPtr.Size == 8 ? (int)BitConverter.ToInt64(buffer, 8 + 8 * i) : BitConverter.ToInt32(buffer, 8 + 4 * i));
                return ids;
            }
        }

        public static bool WaitForExitById(int id, int ms)
        {
            using SafeProcessHandle handle = OpenProcess(Synchronize, false, id);
            if (handle.IsInvalid) return Marshal.GetLastPInvokeError() != ErrorAccessDenied;   // no such process: it has ended
            return WaitForSingleObject(handle, (uint)Math.Max(0, ms)) == WaitObject0;
        }

        private static string NameOf(int id)
        {
            try
            {
                using var process = Process.GetProcessById(id);
                return process.ProcessName;
            }
            catch (Exception e) when (e is ArgumentException or InvalidOperationException) { return "ended"; }
        }

        /// <summary>The failure of a job call, carrying the Win32 error's number AND its system text.</summary>
        private static Win32Exception Failure(string call, int error) =>
            new(error, $"{call} failed: Win32 error {error} ({new Win32Exception(error).Message})");

        private sealed class JobHandle : SafeHandleZeroOrMinusOneIsInvalid
        {
            public JobHandle() : base(ownsHandle: true) { }

            protected override bool ReleaseHandle() => CloseHandle(handle);
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct BasicLimitInformation
        {
            public long PerProcessUserTimeLimit;
            public long PerJobUserTimeLimit;
            public uint LimitFlags;
            public UIntPtr MinimumWorkingSetSize;
            public UIntPtr MaximumWorkingSetSize;
            public uint ActiveProcessLimit;
            public UIntPtr Affinity;
            public uint PriorityClass;
            public uint SchedulingClass;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct IoCounters
        {
            public ulong ReadOperationCount, WriteOperationCount, OtherOperationCount;
            public ulong ReadTransferCount, WriteTransferCount, OtherTransferCount;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct ExtendedLimitInformation
        {
            public BasicLimitInformation BasicLimitInformation;
            public IoCounters IoInfo;
            public UIntPtr ProcessMemoryLimit;
            public UIntPtr JobMemoryLimit;
            public UIntPtr PeakProcessMemoryUsed;
            public UIntPtr PeakJobMemoryUsed;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct BasicAccountingInformation
        {
            public long TotalUserTime;
            public long TotalKernelTime;
            public long ThisPeriodTotalUserTime;
            public long ThisPeriodTotalKernelTime;
            public uint TotalPageFaultCount;
            public uint TotalProcesses;
            public uint ActiveProcesses;
            public uint TotalTerminatedProcesses;
        }

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        private static extern JobHandle CreateJobObjectW(IntPtr attributes, string? name);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool SetInformationJobObject(JobHandle job, int infoClass, ref ExtendedLimitInformation info, uint length);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool QueryInformationJobObject(JobHandle job, int infoClass, out BasicAccountingInformation info, int length,
            IntPtr returnLength);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool QueryInformationJobObject(JobHandle job, int infoClass, byte[] info, int length, IntPtr returnLength);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool AssignProcessToJobObject(JobHandle job, SafeProcessHandle process);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool IsProcessInJob(SafeProcessHandle process, JobHandle job, out bool result);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool TerminateJobObject(JobHandle job, uint exitCode);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern SafeProcessHandle OpenProcess(uint access, bool inheritHandle, int processId);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern uint WaitForSingleObject(SafeProcessHandle handle, uint milliseconds);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool CloseHandle(IntPtr handle);
    }

    /// <summary>The tree as a Linux process group whose id is the root's: every process <c>/proc</c> reads in the group, a zombie
    /// excepted. The kill is one <c>kill(-group, SIGKILL)</c>, and the end is the group read empty. A group read empty is
    /// never read or signaled again: its id may then go to another process's group.</summary>
    [SupportedOSPlatform("linux")]
    private sealed class GroupMembers(int group) : Members
    {
        private const int SigKill = 9;
        private const int NoSignal = 0;                         // kill's existence probe: no signal is sent
        private const int NoSuchProcess = 3;                    // ESRCH: the group has no process left
        private const int ClockTicksName = 2;                   // _SC_CLK_TCK

        /// <summary>The longest sleep of a wait for a group that has not ended: each look reads every <c>/proc/&lt;id&gt;/stat</c>
        /// of the host, so a wait for a lingering process looks ever less often, up to this.</summary>
        private const int MaxPollMs = 200;

        /// <summary>The clock ticks per second <c>/proc</c> counts processor time in.</summary>
        private static readonly Lazy<long> ClockTicks = new(() => SysConf(ClockTicksName) is > 0 and long ticks
            ? ticks
            : throw new Win32Exception(Marshal.GetLastPInvokeError(), "sysconf(_SC_CLK_TCK) failed"));

        /// <summary>The group was read empty.</summary>
        private bool _ended;

        /// <summary>The group's processor time when it was last read: what an ended group reports.</summary>
        private TimeSpan _processorTime;

        public override IReadOnlyList<TreeMember> Live() => _ended ? [] : [.. Scan().Where(p => !p.Zombie).Select(p => p.Member)];

        public override TimeSpan ProcessorTime()
        {
            if (!_ended) _processorTime = TimeSpan.FromSeconds(Scan().Sum(p => p.Ticks) / (double)ClockTicks.Value);
            return _processorTime;
        }

        public override IReadOnlyList<TreeMember> AwaitEnd(long deadline)
        {
            for (int poll = PollMs; ; poll = Math.Min(poll * 2, MaxPollMs))
            {
                IReadOnlyList<TreeMember> live = Empty() ? [] : Live();
                if (live.Count == 0)
                {
                    _ended = true;
                    return live;
                }
                if (Environment.TickCount64 >= deadline) return live;
                Thread.Sleep(Math.Min(poll, Remaining(deadline)));
            }
        }

        public override IReadOnlyList<TreeMember> KillAndAwaitEnd(long deadline)
        {
            KillGroup();
            return AwaitEnd(deadline);
        }

        public override void Dispose()
        {
            if (Live().Count > 0) KillGroup();
        }

        /// <summary>Whether the group holds no process at all, a zombie included: <c>kill(-group, 0)</c> answers ESRCH. The
        /// common end (the root exited and was reaped, and started nothing that outlived it) is then known with no read of
        /// <c>/proc</c>.</summary>
        private bool Empty() => _ended || (SysKill(-group, NoSignal) != 0 && Marshal.GetLastPInvokeError() == NoSuchProcess);

        private void KillGroup()
        {
            if (_ended || SysKill(-group, SigKill) == 0) return;
            int error = Marshal.GetLastPInvokeError();
            if (error != NoSuchProcess) throw new Win32Exception(error, $"kill(-{group}, SIGKILL) failed: errno {error}");
        }

        /// <summary>Whether the process <paramref name="id"/> runs: <c>/proc</c> has it and does not read it a zombie.</summary>
        public static bool Running(int id) => Stat(id) is { } stat && !stat.Zombie;

        /// <summary>Every process of the group, zombies included (their processor time is not yet any parent's).</summary>
        private IEnumerable<GroupProcess> Scan()
        {
            foreach (string entry in Directory.EnumerateDirectories("/proc"))
            {
                if (!int.TryParse(Path.GetFileName(entry), NumberStyles.None, CultureInfo.InvariantCulture, out int id)) continue;
                if (Stat(id) is { } stat && stat.Group == group) yield return stat;
            }
        }

        /// <summary><c>/proc/&lt;id&gt;/stat</c>, read; null when the process has gone. The fields after the program's name,
        /// which may hold spaces and parentheses, are split after its LAST closing parenthesis: state, parent, group, …, and
        /// the four processor times (its own user and system, its reaped children's user and system) at 11 to 14.</summary>
        private static GroupProcess? Stat(int id)
        {
            string text;
            try { text = File.ReadAllText($"/proc/{id}/stat"); }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return null; }
            int open = text.IndexOf('(', StringComparison.Ordinal);
            int close = text.LastIndexOf(')');
            if (open < 0 || close < open) return null;
            string[] fields = text[(close + 2)..].Split(' ');
            long ticks = 0;
            for (int i = 11; i <= 14; i++) ticks += long.Parse(fields[i], CultureInfo.InvariantCulture);
            return new GroupProcess(new TreeMember(id, text[(open + 1)..close]), int.Parse(fields[2], CultureInfo.InvariantCulture),
                fields[0] is "Z" or "X", ticks);
        }

        private sealed record GroupProcess(TreeMember Member, int Group, bool Zombie, long Ticks);

        [DllImport("libc", EntryPoint = "kill", SetLastError = true)]
        private static extern int SysKill(int pid, int signal);

        [DllImport("libc", EntryPoint = "sysconf", SetLastError = true)]
        private static extern long SysConf(int name);
    }
}
