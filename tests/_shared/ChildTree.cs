// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Text;
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>One process of a <see cref="ChildTree"/>, as a report names it: its id and its program's name.</summary>
internal readonly record struct TreeMember(int Id, string Name)
{
    public override string ToString() => $"process {Id} ({Name})";
}

/// <summary>
/// A process held so a wait sees its own end however late the wait comes, never the end of a process given its id after
/// it: on Windows a handle to its process object, opened while it ran, which keeps its id from going to another process
/// while it is held; on Linux its id and its start time, which a later process with the id does not share. A process that
/// could not be opened is held by its id alone, and its end is never seen: its wait answers false, so a report names it
/// rather than passing it over.
/// </summary>
internal sealed class HeldProcess : IDisposable
{
    private readonly Func<int, bool> _waitForExit;
    private readonly IDisposable? _hold;
    private readonly string? _unseen;

    /// <param name="member">The process, as a report names it.</param>
    /// <param name="waitForExit">Waits up to its argument's milliseconds for the process to exit; true when it has.</param>
    /// <param name="hold">What keeps the process's identity while it is held (a handle), released by <see cref="Dispose"/>.</param>
    internal HeldProcess(TreeMember member, Func<int, bool> waitForExit, IDisposable? hold = null)
    {
        Member = member;
        _waitForExit = waitForExit;
        _hold = hold;
    }

    private HeldProcess(TreeMember member, string unseen) : this(member, _ => false) => _unseen = unseen;

    /// <summary>A process whose end this host cannot see, for the reason <paramref name="unseen"/> gives.</summary>
    public static HeldProcess Unseen(TreeMember member, string unseen) => new(member, unseen);

    public TreeMember Member { get; }

    /// <summary>Wait up to <paramref name="milliseconds"/> for the process to exit; true when it has.</summary>
    public bool WaitForExit(int milliseconds) => _waitForExit(milliseconds);

    public void Dispose() => _hold?.Dispose();

    public override string ToString() => _unseen is null ? Member.ToString() : $"{Member}, whose end cannot be seen ({_unseen})";
}

/// <summary>
/// The processes of a tree still alive when a wait for its end ran out, each held (<see cref="HeldProcess"/>). It outlives
/// the tree it came from: a killed tree is released at once, and the retry waits for these afterwards, on what they hold,
/// never by an id another process may have taken. Disposing it releases what it holds.
/// </summary>
internal sealed class SurvivingTree(IReadOnlyList<HeldProcess> processes) : IDisposable
{
    /// <summary>The processes still alive when the wait ran out.</summary>
    public IReadOnlyList<TreeMember> Processes { get; } = [.. processes.Select(p => p.Member)];

    /// <summary>Whether none was: the tree had ended.</summary>
    public bool IsEmpty => processes.Count == 0;

    /// <summary>Wait up to <paramref name="milliseconds"/>, in all, for every one of them to exit; true when all have. The
    /// first wait has the whole allowance, and each next one what is left of it.</summary>
    public bool WaitForExit(int milliseconds)
    {
        long deadline = Environment.TickCount64 + milliseconds;
        int allowance = milliseconds;
        foreach (HeldProcess process in processes)
        {
            if (!process.WaitForExit(allowance)) return false;
            allowance = (int)Math.Max(0, deadline - Environment.TickCount64);
        }
        return true;
    }

    public void Dispose()
    {
        foreach (HeldProcess process in processes) process.Dispose();
    }

    public override string ToString() => string.Join(", ", processes);
}

/// <summary>
/// ⛔ THE TREE'S MARK ON LINUX, ONE CONTRACT ACROSS TWO LANGUAGES: the environment variable a child tree's root carries and
/// every process of the tree inherits (<see cref="ChildTree"/>), which the scripts' process job writes and reads too
/// (<c>scripts/process_job.py</c>, <c>JOBS_ENV</c>), so a process job inside a test's tree and a test's tree inside a process
/// job are each in the other's. Its value is the ids of the jobs a process is in, outermost first, joined by ':'. An id names
/// the job's OWNER, the process that started it, as <c>&lt;pid&gt;.&lt;start&gt;.&lt;n&gt;</c>: its id, its start in clock
/// ticks since the host booted (no other process of the boot has both) and the count of its jobs. Each member has its twin
/// there (<c>format_job_id</c>, <c>job_owner</c>, <c>parse_jobs</c>, <c>mark_value</c>), and the RepoDrift drift test
/// <c>ProcessObservationDriftTests.TheTreesMark_IsTheProcessJobsMark</c> holds each pair equal.
/// </summary>
internal static class JobMark
{
    /// <summary>The variable. It is no product variable, so no scrub of the product's environment drops it.</summary>
    internal const string Variable = "WISEOWL_PROCESS_JOBS";

    /// <summary>The id of the <paramref name="n"/>th job of the process <paramref name="pid"/> that started at
    /// <paramref name="start"/> (clock ticks since boot).</summary>
    internal static string Id(int pid, long start, long n) => string.Create(CultureInfo.InvariantCulture, $"{pid}.{start}.{n}");

    /// <summary>The owner of the job id <paramref name="id"/> (<see cref="Id"/>): its process's id and start. Null for another
    /// shape of id (an id has three parts, the first two ASCII digits), and for a number too large to be a process's id or
    /// start, which names no process either way.</summary>
    internal static (int Pid, long Start)? Owner(string id)
    {
        string[] parts = id.Split('.');
        return parts.Length == 3
               && int.TryParse(parts[0], NumberStyles.None, CultureInfo.InvariantCulture, out int pid)
               && long.TryParse(parts[1], NumberStyles.None, CultureInfo.InvariantCulture, out long start)
            ? (pid, start)
            : null;
    }

    /// <summary>The ids a mark's <paramref name="value"/> names, in order; none for no value.</summary>
    internal static string[] Parse(string? value) => (value ?? "").Split(':', StringSplitOptions.RemoveEmptyEntries);

    /// <summary>The value of the mark of a job started by a process whose own mark's value is <paramref name="inherited"/>:
    /// the jobs it names, outermost first, and the job's own id <paramref name="own"/> after them.</summary>
    internal static string Value(string? inherited, string own) => string.Join(':', Parse(inherited).Append(own));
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
/// <para>ON LINUX the tree is what <c>/proc</c> reads of it, by the membership <c>scripts/process_job.py</c>'s process job reads.
/// The child calls <c>setsid</c> between its fork and its exec (<see cref="ProcessStartInfo.StartDetached"/>), so it leads a
/// session and a group of its own, and its environment carries the tree's MARK (<see cref="JobMark"/>): the ids of the jobs
/// this host is in, with the tree's own id added. Every process of the tree inherits the mark, and a job a member starts (a
/// process job of the scripts', a test host's tree) keeps it and adds its own id. A process is a MEMBER when it is in the
/// child's group while that group stands, or its environment names one of the tree's jobs (its own, and every job a member
/// started: a job's id names its owner), or its parent is a member; so a member that starts a session of its own stays in the
/// tree at any depth, and so does one whose parent exits. <see cref="Live"/>, <see cref="ProcessorTime"/>,
/// <see cref="AwaitEnd"/> and the kill read that one membership. A zombie holds nothing and runs no more (a CI runner's
/// subreaper reaps late). The kill freezes the tree before it kills it, and each signal goes through a pidfd to the process the
/// read found, never to one given its id after the read. THE RESIDUE, a stated limit: a process outside the child's group
/// whose environment names no job of the tree (its environment was replaced at an exec, as <c>env -i</c> and <c>sudo</c> do,
/// or it is not this host's to read) and whose parent is no member (it exited) is outside the tree: the kill does not reach
/// it, <see cref="Live"/> does not list it, and the tree's end does not wait for it. A host that dies does not take the tree
/// with it, by decision: the equivalent, <c>PR_SET_PDEATHSIG</c>, fires when the forking THREAD ends, which would kill a
/// healthy child when a test's pool thread retires; the Linux runs are CI's merge group and WSL legs, whose runner ends every
/// process it started.</para>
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
    /// process it could not open on Windows; every process on Linux, where the tree is read, not waited on).</summary>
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
    /// run); a job the operating system refuses throws a <see cref="Win32Exception"/> naming its call. On Linux the root's
    /// environment carries the tree's mark (<see cref="JobMark.Value"/>), whatever <paramref name="psi"/> says of it.</summary>
    public static ChildTree Start(ProcessStartInfo psi)
    {
        psi.UseShellExecute = false;
        psi.InheritedHandles = [];
        if (OperatingSystem.IsWindows()) return StartInJob(psi);
        if (!OperatingSystem.IsLinux())
            throw new PlatformNotSupportedException("a child's tree is a job object on Windows and the processes /proc reads on Linux");
        psi.StartDetached = true;
        string job = ProcMembers.NewJob();
        psi.Environment[JobMark.Variable] = JobMark.Value(Environment.GetEnvironmentVariable(JobMark.Variable), job);
        var root = Process.Start(psi) ?? throw new InvalidOperationException($"no process started for '{ProcessObserver.CommandLine(psi)}'");
        return new ChildTree(root, ProcMembers.Rooted(root.Id, job));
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

    /// <summary>A look at a Windows root between its start and its assignment to the tree's job, for the launcher's witnesses:
    /// that it has run nothing by then (every thread of it suspended), and that a birth failing there is undone. Set only by
    /// them, for their own flow, and only once every other start of that flow is done: it sees every birth of the flow.</summary>
    internal static readonly AsyncLocal<Action<Process>?> AtBirth = new();

    /// <summary>The birth of a Windows tree: the root <paramref name="suspended"/> gives, not yet run, is put in a job of its
    /// own and then <paramref name="resume"/>d. A birth that fails is undone (<see cref="Abandon"/>), and its own error is
    /// what the caller sees.</summary>
    [SupportedOSPlatform("windows")]
    private static ChildTree BornInJob(Func<Process> suspended, Action<Process> resume)
    {
        var job = JobMembers.Create();
        Process? root = null;
        try
        {
            root = suspended();
            AtBirth.Value?.Invoke(root);
            job.Assign(root.SafeHandle);
            resume(root);
            return new ChildTree(root, job);
        }
        catch
        {
            Abandon(root, job);
            throw;
        }
    }

    /// <summary>Undo a birth that failed: the root, when one was started, is killed (one the job refused is suspended outside
    /// any tree and would wait for ever) and released, and the job is released, as <see cref="Undo"/> orders it.</summary>
    [SupportedOSPlatform("windows")]
    private static void Abandon(Process? root, JobMembers job)
    {
        if (root is null) job.Dispose();
        else Undo($"process {root.Id}", root.Kill, root.Dispose, job.Dispose);
    }

    /// <summary>The undoing of a failed birth, in its order: <paramref name="kill"/> the root, then <paramref name="release"/>
    /// it and <paramref name="releaseJob"/>, both whatever the kill did. A kill that fails too is recorded in the observation
    /// log, never raised: an exception here would replace the birth's own error, which is what the caller reads, and skip
    /// the releases. Apart from the processes it undoes, so a kill that fails can be read: none of a test's processes can be
    /// made to refuse its kill (.NET's kill of a process it cannot open returns without raising).</summary>
    internal static void Undo(string root, Action kill, Action release, Action releaseJob)
    {
        try
        {
            try { kill(); }
            catch (Exception e)
            {
                HarnessLog.Record($"BIRTH-UNDONE  {root} :: its kill after a failed birth failed too ({e.GetType().Name}: {e.Message})");
            }
            finally { release(); }
        }
        finally { releaseJob(); }
    }

    /// <summary>The tree's live processes, the root among them while it runs.</summary>
    public IReadOnlyList<TreeMember> Live() => _members.Live();

    /// <summary>The processor time the tree has used. On Windows the job's own accounting: every process that ran in it,
    /// ended or not. On Linux every member's, a zombie's included, and that of the children each has reaped; a member reaped
    /// by a process outside the tree (an orphan a subreaper takes) takes its time with it.</summary>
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
        if (!Root.WaitForExit(ms)) return false;
        using SurvivingTree left = _members.AwaitEnd(deadline);
        return left.IsEmpty;
    }

    /// <summary>Wait up to <paramref name="ms"/> for the tree to be empty, without a kill. Returns the processes alive when
    /// the wait ended, held (none when the tree has ended): a process that ended while another was waited on is not among
    /// them.</summary>
    public SurvivingTree AwaitEnd(int ms) => _members.AwaitEnd(Environment.TickCount64 + ms);

    /// <summary>Kill every process of the tree and wait up to <paramref name="ms"/> for it to be empty. Returns the processes
    /// still alive then, held so a later wait sees their own end after the tree is released: none, or the survivors a report
    /// names.</summary>
    public SurvivingTree Kill(int ms) => _members.KillAndAwaitEnd(Environment.TickCount64 + ms);

    /// <summary>Kill what is left of the tree without waiting, as the host's death would, and release it.</summary>
    public void Dispose()
    {
        _members.Dispose();
        Root.Dispose();
    }

    /// <summary>Hold process <paramref name="id"/>, which runs now, so a later wait sees its own end however late it comes
    /// (<see cref="HeldProcess"/>): a witness holds a process of a tree while it runs and waits for it after the tree's kill
    /// or release. Null when no process runs with the id; a process this host may not open fails loudly.</summary>
    public static HeldProcess? Hold(int id)
    {
        if (OperatingSystem.IsWindows()) return JobMembers.Hold(id);
        if (!OperatingSystem.IsLinux()) throw new PlatformNotSupportedException("a process is held on Windows and Linux");
        return ProcMembers.Hold(id);
    }

    /// <summary>Whether a refusal to open a process by its id says the process has ended: only <c>ERROR_INVALID_PARAMETER</c>
    /// (87), which <c>OpenProcess</c> gives for an id no process has. Any other refusal (access denied, or a resource the host
    /// has run out of) leaves a live process unopened, and a wait that read it as ended would return while that process still
    /// held the tree's files and pipes.</summary>
    internal static bool OpenRefusalIsAnEnd(int error) => error == ErrorInvalidParameter;

    private const int ErrorInvalidParameter = 87;

    private static int Remaining(long deadline) => (int)Math.Clamp(deadline - Environment.TickCount64, 0, int.MaxValue);

    /// <summary>The processes of the tree as the operating system keeps them: a job object, or what <c>/proc</c> reads of the
    /// group, the mark and the parent link.</summary>
    private abstract class Members : IDisposable
    {
        /// <summary>The tree's live processes now.</summary>
        public abstract IReadOnlyList<TreeMember> Live();

        /// <summary>The processor time the tree has used.</summary>
        public abstract TimeSpan ProcessorTime();

        /// <summary>Wait until the tree is empty or <paramref name="deadline"/> (an <see cref="Environment.TickCount64"/>)
        /// passes. Returns the processes alive then, held by the caller and not by the tree, whose release leaves them open:
        /// none when the tree is empty.</summary>
        public abstract SurvivingTree AwaitEnd(long deadline);

        /// <summary>Kill every process of the tree and wait as <see cref="AwaitEnd"/> does.</summary>
        public abstract SurvivingTree KillAndAwaitEnd(long deadline);

        /// <summary>Kill what is left without waiting and release what the tree holds.</summary>
        public abstract void Dispose();
    }

    /// <summary>
    /// The tree as a Windows job object. Its end is read from process objects, never from the job's list alone: Windows drops
    /// a process from the list BEFORE it closes that process's handles, so a killed grandchild still holds the root's output
    /// file after the list reads empty (<c>scripts/process_job.py</c> measured it, 18 kills of 50). A process object is
    /// signaled only once its handle table is run down, and a handle open on it keeps its id from going to another process,
    /// so the wait holds a <c>SYNCHRONIZE</c> handle to every process the job lists, opened BEFORE a kill, and the tree has
    /// ended when the list holds no process this wait has not seen signaled. A process the wait never listed is never held:
    /// one born after the last listing and gone from the list before the next (a process the kill ends as it is created, a
    /// short-lived grandchild that exits while its parent is waited on) can still be closing its handles when the wait
    /// returns. Only a completion port on the job (<c>JOB_OBJECT_MSG_NEW_PROCESS</c>) names every process born in it, and its
    /// messages are not guaranteed to arrive, so it would not close that gap either; a file such a process still holds is
    /// read through <see cref="HeldFile"/>, which names the holder in a non-observation.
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

        public override SurvivingTree AwaitEnd(long deadline)
        {
            var ended = new HashSet<int>();
            while (true)
            {
                List<Unopened> unopened = HoldListed();
                var pending = _held.Where(h => !ended.Contains(h.Key)).ToList();
                foreach (var (id, handle) in pending)
                {
                    if (WaitForSingleObject(handle, (uint)Remaining(deadline)) != WaitObject0) return Survivors(ended, unopened);
                    ended.Add(id);
                }
                if (pending.Count > 0) continue;                // every process it held has ended: list the job again
                if (unopened.Count == 0)
                {
                    Release();
                    return new SurvivingTree([]);
                }
                if (Environment.TickCount64 >= deadline) return Survivors(ended, unopened);
                Thread.Sleep(PollMs);                           // a listed process it could not open: look again
            }
        }

        public override SurvivingTree KillAndAwaitEnd(long deadline)
        {
            HoldListed();                                       // ⛔ before the kill: a killed process leaves the list first
            if (!TerminateJobObject(_job, KilledExitCode)) throw Failure("TerminateJobObject", Marshal.GetLastPInvokeError());
            return AwaitEnd(deadline);
        }

        /// <summary>The processes of the tree the wait did not see end by its deadline: each held process whose object is
        /// not signaled NOW (one that ended while another was waited on is not a survivor), moved out of the tree's hold
        /// into the survivors' so it outlives the tree's release, and each listed process this host could not open.</summary>
        private SurvivingTree Survivors(HashSet<int> ended, List<Unopened> unopened)
        {
            var survivors = new List<HeldProcess>();
            foreach (var (id, handle) in _held.Where(h => !ended.Contains(h.Key)).ToList())
            {
                if (WaitForSingleObject(handle, 0) == WaitObject0) continue;
                _held.Remove(id);
                survivors.Add(Holding(new TreeMember(id, NameOf(id)), handle));
            }
            foreach (var (id, error) in unopened)
                survivors.Add(HeldProcess.Unseen(new TreeMember(id, NameOf(id)), $"not opened: {Failure("OpenProcess", error).Message}"));
            return new SurvivingTree(survivors);
        }

        /// <summary>A process held by its <paramref name="handle"/>, which its wait waits on and its release closes.</summary>
        private static HeldProcess Holding(TreeMember member, SafeProcessHandle handle) =>
            new(member, ms => WaitForSingleObject(handle, (uint)Math.Max(0, ms)) == WaitObject0, handle);

        /// <summary><see cref="ChildTree.Hold"/> on Windows: a <c>SYNCHRONIZE</c> handle to the process, opened by id.</summary>
        public static HeldProcess? Hold(int id)
        {
            SafeProcessHandle handle = OpenProcess(Synchronize | ProcessQueryLimitedInformation, false, id);
            if (!handle.IsInvalid) return Holding(new TreeMember(id, NameOf(id)), handle);
            int error = Marshal.GetLastPInvokeError();
            handle.Dispose();
            return OpenRefusalIsAnEnd(error) ? null : throw Failure($"OpenProcess({id})", error);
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

        /// <summary>A process the job listed that this host could not open, and the refusal's Win32 error.</summary>
        private readonly record struct Unopened(int Id, int Error);

        /// <summary>Open every process the job lists that this host does not hold yet. Returns each listed process it could
        /// not open and that is not known to have ended (<see cref="OpenRefusalIsAnEnd"/>), or whose membership it could not
        /// read: the wait cannot see its end, so it looks again until its deadline, and names it if it is listed then.</summary>
        private List<Unopened> HoldListed()
        {
            var unopened = new List<Unopened>();
            foreach (int id in ListedIds())
            {
                if (_held.ContainsKey(id)) continue;
                SafeProcessHandle handle = OpenProcess(Synchronize | ProcessQueryLimitedInformation, false, id);
                if (handle.IsInvalid)
                {
                    int error = Marshal.GetLastPInvokeError();
                    handle.Dispose();
                    if (!OpenRefusalIsAnEnd(error)) unopened.Add(new Unopened(id, error));
                    continue;
                }
                if (!IsProcessInJob(handle, _job, out bool inJob))
                {
                    unopened.Add(new Unopened(id, Marshal.GetLastPInvokeError()));
                    handle.Dispose();
                }
                else if (inJob) _held[id] = handle;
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

    /// <summary>
    /// The tree as Linux's <c>/proc</c> reads it, the membership <c>scripts/process_job.py</c>'s <c>_PosixTree</c> reads (the
    /// <see cref="ChildTree"/> summary): THE ONE READ of its members (<see cref="Read"/>), which <see cref="Live"/>,
    /// <see cref="ProcessorTime"/>, <see cref="AwaitEnd"/> and the kill all use. The tree's jobs are its own and every job a
    /// member started, read to a fixpoint, and a process read once as a member stays the owner of the jobs it started after it
    /// has exited. THE GROUP STANDS until a read finds it empty (<c>kill(-group, 0)</c> answers ESRCH) or finds its id held by
    /// a process that started at another time than the root: a group's id is never handed to another process while the group
    /// holds one, so a group read empty, or an id reused, is never read or signaled again. A tree read with no member running
    /// has ended and is not read again: what is left of it is zombies, which start nothing.
    /// </summary>
    [SupportedOSPlatform("linux")]
    private sealed class ProcMembers(int group, long? rootStart, string job) : Members
    {
        private const int SigKill = 9;
        private const int SigStop = 19;
        private const int NoSignal = 0;                         // kill's existence probe: no signal is sent
        private const int NotPermitted = 1;                     // EPERM: a process this host may not signal
        private const int NoSuchProcess = 3;                    // ESRCH: no such process, or a group with none left
        private const int ClockTicksName = 2;                   // _SC_CLK_TCK

        /// <summary>The longest sleep of a wait for a tree that has not ended: each look reads every process of the host in
        /// <c>/proc</c>, so a wait for a lingering process looks ever less often, up to this.</summary>
        private const int MaxPollMs = 200;

        /// <summary>How long the release's kill goes on freezing a tree whose members keep starting processes: past it, what
        /// it stopped is killed and the rest runs on, as it would after the host's death.</summary>
        private const int ReleaseBoundMs = 5_000;

        /// <summary>The clock ticks per second <c>/proc</c> counts processor time in.</summary>
        private static readonly Lazy<long> ClockTicks = new(() => SysConf(ClockTicksName) is > 0 and long ticks
            ? ticks
            : throw new Win32Exception(Marshal.GetLastPInvokeError(), "sysconf(_SC_CLK_TCK) failed"));

        /// <summary>This host's start, in clock ticks since boot: with its id, the owner its jobs' ids name.</summary>
        private static readonly Lazy<long> HostStart = new(() => Stat(Environment.ProcessId)?.StartTime
            ?? throw new IOException($"/proc/{Environment.ProcessId}/stat, this host's own, cannot be read"));

        /// <summary>The entry of an environment block that sets the mark, up to its value.</summary>
        private static readonly byte[] MarkEntry = Encoding.ASCII.GetBytes(JobMark.Variable + "=");

        /// <summary>The count of the jobs this host has started (<see cref="NewJob"/>).</summary>
        private static long s_jobs;

        /// <summary>Held by a read: a report may read the tree while the test's thread kills it.</summary>
        private readonly Lock _reading = new();

        /// <summary>The tree's jobs: its own, and every job a process read as a member started.</summary>
        private readonly HashSet<string> _jobs = [job];

        /// <summary>Every process a read found a member, by its id and start: the owners of the jobs the tree holds.</summary>
        private readonly HashSet<(int Id, long Start)> _owners = [];

        /// <summary>A read found the group empty, or its id held by a process that is not the root.</summary>
        private bool _groupEnded;

        /// <summary>A read found no member running.</summary>
        private bool _ended;

        /// <summary>The tree's processor time when it was last read: what an ended tree reports.</summary>
        private TimeSpan _processorTime;

        /// <summary>The id of a job this host starts (<see cref="JobMark.Id"/>), which names this host as its owner.</summary>
        public static string NewJob() => JobMark.Id(Environment.ProcessId, HostStart.Value, Interlocked.Increment(ref s_jobs));

        /// <summary>The tree of the root <paramref name="id"/>, started with the mark of its own job <paramref name="job"/>.
        /// The group's id is the root's, and the root's start, read now, tells the group's own leader from a later process
        /// given its id. A root already gone (the runtime reaps an exited child at once) leaves its start unknown, and the
        /// group is then known ended only when a read finds it empty.</summary>
        public static ProcMembers Rooted(int id, string job) => new(id, Stat(id)?.StartTime, job);

        public override IReadOnlyList<TreeMember> Live() => _ended ? [] : [.. Read().Where(p => !p.Zombie).Select(p => p.Member)];

        public override TimeSpan ProcessorTime()
        {
            if (!_ended) _processorTime = TimeSpan.FromSeconds(Read().Sum(p => p.Ticks) / (double)ClockTicks.Value);
            return _processorTime;
        }

        public override SurvivingTree AwaitEnd(long deadline) => Await(deadline, killed: null);

        public override SurvivingTree KillAndAwaitEnd(long deadline) => Await(deadline, FreezeAndKill(deadline));

        public override void Dispose()
        {
            if (!_ended) FreezeAndKill(Environment.TickCount64 + ReleaseBoundMs);
        }

        /// <summary>Wait until no member runs, or <paramref name="deadline"/> passes. A kill's wait names what the kill
        /// signaled in <paramref name="killed"/>, and a member it reads still running that the kill did not signal is killed
        /// too. Returns the members running when the wait ended, held: none when the tree has ended.</summary>
        private SurvivingTree Await(long deadline, HashSet<(int Id, long Start)>? killed)
        {
            for (int poll = PollMs; ; poll = Math.Min(poll * 2, MaxPollMs))
            {
                List<ProcStat> running = _ended ? [] : [.. Read().Where(p => !p.Zombie)];
                if (running.Count == 0)
                {
                    _ended = true;
                    return new SurvivingTree([]);
                }
                if (killed is not null)
                    foreach (ProcStat p in running)
                        if (p.Member.Id != Environment.ProcessId && killed.Add((p.Member.Id, p.StartTime)))
                            SignalExact(p.Member.Id, p.StartTime, SigKill);
                if (Environment.TickCount64 >= deadline) return new SurvivingTree([.. running.Select(Holding)]);
                Thread.Sleep(Math.Min(poll, Remaining(deadline)));
            }
        }

        /// <summary>Kill every member, FREEZE then KILL, as <c>_PosixTree.end</c> does. Each running member is stopped
        /// (SIGSTOP) and the tree read again, until a read finds no running member it has not stopped: a stopped process
        /// starts nothing, and a child one started before its stop is read with that parent still there to link it, so the last
        /// read holds every member, and each is then killed (SIGKILL). A kill without the freeze can end a parent before its
        /// newest child is read, and that child, given to another parent, then falls outside the read. Past
        /// <paramref name="deadline"/> the freeze stops and what it stopped is killed. No signal goes to this host, and each
        /// goes to a process the read just found (<see cref="SignalExact"/>). Returns the processes it signaled.</summary>
        private HashSet<(int Id, long Start)> FreezeAndKill(long deadline)
        {
            var stopped = new HashSet<(int Id, long Start)>();
            try
            {
                while (true)
                {
                    List<(int Id, long Start)> fresh = [.. Read()
                        .Where(p => !p.Zombie && p.Member.Id != Environment.ProcessId)
                        .Select(p => (p.Member.Id, p.StartTime))
                        .Where(p => !stopped.Contains(p))];
                    if (fresh.Count == 0) break;
                    foreach (var (id, start) in fresh) SignalExact(id, start, SigStop);
                    stopped.UnionWith(fresh);
                    if (Environment.TickCount64 >= deadline) break;
                }
            }
            finally
            {
                foreach (var (id, start) in stopped) SignalExact(id, start, SigKill);
            }
            return stopped;
        }

        /// <summary>THE ONE READ (the class's summary): every member as <c>/proc</c> reads it now, by id, a zombie included. A
        /// process is a member when it is in the group while the group stands, or its environment names one of the tree's
        /// jobs, or its parent is a member; the tree's jobs grow by every job whose owner is a member, to a fixpoint.</summary>
        private List<ProcStat> Read()
        {
            lock (_reading)
            {
                if (!_groupEnded && SysKill(-group, NoSignal) != 0 && Marshal.GetLastPInvokeError() == NoSuchProcess)
                    _groupEnded = true;
                var procs = new Dictionary<int, ProcStat>();
                foreach (string entry in Directory.EnumerateDirectories("/proc"))
                {
                    if (!int.TryParse(Path.GetFileName(entry), NumberStyles.None, CultureInfo.InvariantCulture, out int id)) continue;
                    if (Stat(id) is { } stat) procs[id] = stat;
                }
                if (rootStart is { } start && procs.TryGetValue(group, out ProcStat? leader) && leader.StartTime != start)
                    _groupEnded = true;
                Dictionary<int, string[]> jobs = procs.Keys.ToDictionary(id => id, EnvironJobs);
                ILookup<int, int> children = procs.Values.ToLookup(p => p.Parent, p => p.Member.Id);
                HashSet<int> members = [.. procs.Values
                    .Where(p => (!_groupEnded && p.Group == group) || _jobs.Overlaps(jobs[p.Member.Id]))
                    .Select(p => p.Member.Id)];
                var todo = new Stack<int>(members);
                while (todo.Count > 0)
                {
                    while (todo.TryPop(out int id))             // every descendant of a member, by parent link
                        foreach (int child in children[id])
                            if (members.Add(child)) todo.Push(child);
                    foreach (int id in members) _owners.Add((id, procs[id].StartTime));
                    foreach (string[] named in jobs.Values)     // every job a member started
                        foreach (string j in named)
                            if (JobMark.Owner(j) is { } owner && _owners.Contains(owner)) _jobs.Add(j);
                    foreach (var (id, named) in jobs)           // every process of one of the tree's jobs
                        if (!members.Contains(id) && _jobs.Overlaps(named) && members.Add(id)) todo.Push(id);
                }
                return [.. members.Order().Select(id => procs[id])];
            }
        }

        /// <summary>The jobs the environment process <paramref name="id"/> was started with names
        /// (<c>/proc/&lt;id&gt;/environ</c>, <see cref="JobMark.Variable"/>): none when it names none or cannot be read (the
        /// process has exited or is a zombie, or it is not this host's to read).</summary>
        private static string[] EnvironJobs(int id)
        {
            byte[] block;
            try { block = File.ReadAllBytes($"/proc/{id}/environ"); }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return []; }
            ReadOnlySpan<byte> rest = block;
            while (!rest.IsEmpty)
            {
                int end = rest.IndexOf((byte)0);
                ReadOnlySpan<byte> entry = end < 0 ? rest : rest[..end];
                if (entry.StartsWith(MarkEntry)) return JobMark.Parse(Encoding.ASCII.GetString(entry[MarkEntry.Length..]));
                rest = end < 0 ? [] : rest[(end + 1)..];
            }
            return [];
        }

        /// <summary>Send <paramref name="signal"/> to process <paramref name="id"/> only while it is the process a read found
        /// there, the one that started at <paramref name="start"/>, as <c>detached.signal_exact</c> does: a pidfd is opened
        /// first and the process read again, and the signal goes through the pidfd, so it reaches the process the read saw or
        /// none, never one given the id after it. .NET signals a process by its id (<see cref="Process.Kill()"/> and
        /// <c>SafeProcessHandle.Signal</c> are <c>kill(2)</c>), so the pidfd calls are glibc's own (2.36 and later; Linux 5.3).
        /// True when it was sent; false when that process is gone or is not this host's to signal.</summary>
        private static bool SignalExact(int id, long start, int signal)
        {
            int pidfd = PidfdOpen(id, 0);
            if (pidfd < 0)
            {
                int error = Marshal.GetLastPInvokeError();
                return error == NoSuchProcess
                    ? false
                    : throw new Win32Exception(error, $"pidfd_open({id}) failed: errno {error}");
            }
            try
            {
                if (Stat(id) is not { } now || now.StartTime != start) return false;
                if (PidfdSendSignal(pidfd, signal, IntPtr.Zero, 0) == 0) return true;
                int error = Marshal.GetLastPInvokeError();
                return error is NoSuchProcess or NotPermitted
                    ? false
                    : throw new Win32Exception(error, $"pidfd_send_signal({id}, {signal}) failed: errno {error}");
            }
            finally { Close(pidfd); }
        }

        /// <summary>A member held by its id and its start time, which a later process with the id does not share: its wait
        /// reads <c>/proc</c> until the id has no entry, reads a zombie, or reads another process.</summary>
        private static HeldProcess Holding(ProcStat process) =>
            new(process.Member, ms => AwaitGone(process.Member.Id, process.StartTime, Environment.TickCount64 + ms));

        /// <summary><see cref="ChildTree.Hold"/> on Linux: the process's id and start time, read from <c>/proc</c>; null
        /// when it has no entry or reads a zombie, which has exited.</summary>
        public static HeldProcess? Hold(int id) => Stat(id) is { Zombie: false } process ? Holding(process) : null;

        private static bool AwaitGone(int id, long startTime, long deadline)
        {
            for (int poll = PollMs; ; poll = Math.Min(poll * 2, MaxPollMs))
            {
                if (Stat(id) is not { Zombie: false } process || process.StartTime != startTime) return true;
                if (Environment.TickCount64 >= deadline) return false;
                Thread.Sleep(Math.Min(poll, Remaining(deadline)));
            }
        }

        /// <summary><c>/proc/&lt;id&gt;/stat</c>, read; null when the process has gone. The fields after the program's name,
        /// which may hold spaces and parentheses, are split after its LAST closing parenthesis: state, parent, group, …, the
        /// four processor times (its own user and system, its reaped children's user and system) at 11 to 14, and its start
        /// time, in clock ticks since the host booted, at 19.</summary>
        private static ProcStat? Stat(int id)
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
            return new ProcStat(new TreeMember(id, text[(open + 1)..close]), int.Parse(fields[1], CultureInfo.InvariantCulture),
                int.Parse(fields[2], CultureInfo.InvariantCulture), fields[0] is "Z" or "X", ticks,
                long.Parse(fields[19], CultureInfo.InvariantCulture));
        }

        /// <summary>What <c>/proc/&lt;id&gt;/stat</c> says of a process (<see cref="Stat"/>).</summary>
        private sealed record ProcStat(TreeMember Member, int Parent, int Group, bool Zombie, long Ticks, long StartTime);

        // DllImport, not LibraryImport: the generated stub needs AllowUnsafeBlocks, which no test project sets.
        [DllImport("libc", EntryPoint = "kill", SetLastError = true)]
        private static extern int SysKill(int pid, int signal);

        [DllImport("libc", EntryPoint = "sysconf", SetLastError = true)]
        private static extern long SysConf(int name);

        [DllImport("libc", EntryPoint = "pidfd_open", SetLastError = true)]
        private static extern int PidfdOpen(int pid, uint flags);

        [DllImport("libc", EntryPoint = "pidfd_send_signal", SetLastError = true)]
        private static extern int PidfdSendSignal(int pidfd, int signal, IntPtr info, uint flags);

        [DllImport("libc", EntryPoint = "close", SetLastError = true)]
        private static extern int Close(int fd);
    }
}
