// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
using System.Diagnostics;
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ THE ONE PLACE A TEST HOST TIES THE CHILDREN IT STARTS TO ITS OWN LIFETIME (kb/Work PB5057, PB6117). The two
/// child-process instruments, <see cref="ProcessObserver"/> and <see cref="LiveProcess"/>, call <see cref="BindHost"/>
/// BEFORE they start a process, so the process is born bound.
/// <para>WHY. The only kill of a program child used to be the budget kill inside <see cref="ProcessObserver.Observe"/>
/// and <see cref="LiveProcess.Dispose"/>, and both run in the test host: a host that died first (a gate stopped, a
/// worktree's run torn down, a crashed testhost) left its child running with nothing to stop it. NIST DB205A, run without
/// its MCS definitions, drains an unknown queue for ever (§1985:XIV.3.5.4 GR5c sends control past NO DATA on every
/// RECEIVE), and one such orphan busy-looped a core for over five hours after its worktree was deleted.</para>
/// <para>HOW, on Windows: one job object per host, created with <c>JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE</c>, which the HOST
/// ITSELF joins before its first child starts, and whose handle it holds for its whole life and never closes. A process a
/// job member starts is in the job from its creation, so every child, and every descendant of a child, is in it with no
/// window between its start and its binding. A process's handles are closed by the operating system when the process
/// ends, however it ends, so the host's death closes the job's last handle and the operating system kills every process
/// in the job. A host already in a job (the gate's slot holder puts its whole tree in one, <c>scripts/process_job.py</c>;
/// a terminal or the test runner may too) nests this job inside it, which Windows 8 and later allow; a host whose outer
/// job refuses fails loudly, naming the error.</para>
/// <para>⛔ NOT AFTER THE START (kb/Work PB6117). The binding used to assign each child to the job after
/// <c>Process.Start</c> returned, on the belief that no child could act before it. A child can: once a node process has
/// spawned its first child (libuv puts that child in a kill-on-close job of its own), Windows refuses to assign the node
/// process to another job with <c>ERROR_ACCESS_DENIED</c>, the error of a job that is neither empty nor in the hierarchy
/// of jobs the process is already in. On a loaded host the starting thread lost that race to
/// <c>test_wf_r2_review.mjs</c>, whose first statement spawns <c>python --version</c>: five gate reds of
/// <c>ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm</c>, and 25 refusals in 40 starts when a probe held the
/// assignment back up to 100 ms. A child that started a descendant before the assignment also left that descendant
/// unbound.</para>
/// <para>NOT on Linux, by decision (kb/Work PB5057's addendum of 2026-11-21): the equivalent, <c>PR_SET_PDEATHSIG</c>, must
/// be set between <c>fork</c> and <c>exec</c>, which <c>Process.Start</c> does not expose, and it fires when the forking
/// THREAD ends, not the process: a test's thread-pool thread retires while its child still runs, which would kill a
/// healthy child mid-test. The Linux runs are CI's merge group and the WSL legs of <c>linux-gate.sh</c>, whose runner or
/// distribution ends every process it started.</para>
/// </summary>
internal static class HostBoundChildren
{
    /// <summary>The host's job, created and joined before the first child starts and never disposed: its handle closes
    /// when the host ends. A failure to create or join it is cached and rethrown at every start: a host that cannot bind
    /// its children would leak them silently again.</summary>
    private static readonly Lazy<KillOnCloseJob?> HostJob = new(JoinHostJob, LazyThreadSafetyMode.ExecutionAndPublication);

    private static KillOnCloseJob? JoinHostJob()
    {
        if (!OperatingSystem.IsWindows()) return null;
        var job = KillOnCloseJob.Create();
        job.AssignCurrentProcess();
        return job;
    }

    /// <summary>Put this host in its kill-on-close job, once, so the child it is about to start is born in it. Call it
    /// BEFORE <c>Process.Start</c>: after the start is too late (kb/Work PB6117).</summary>
    public static void BindHost() => _ = HostJob.Value;

    /// <summary>The host's job, joined by this read if it was not yet; null on a host that is not Windows. The drift
    /// tests read it to prove the host and its children are in it.</summary>
    internal static KillOnCloseJob? Job => HostJob.Value;
}

/// <summary>A Windows job object whose processes the operating system kills when its last handle closes
/// (<c>JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE</c>). <see cref="HostBoundChildren"/> holds one for the host's life;
/// <see cref="Dispose"/> is the host's death in miniature, which is how the drift test proves the kill.</summary>
internal sealed class KillOnCloseJob : IDisposable
{
    private const int JobObjectExtendedLimitInformation = 9;
    private const uint JobObjectLimitKillOnJobClose = 0x2000;

    private IntPtr _handle;

    private KillOnCloseJob(IntPtr handle) => _handle = handle;

    /// <summary>Create the job. A job the operating system refuses fails loudly: a host that cannot bind its children
    /// would leak them silently again.</summary>
    public static KillOnCloseJob Create()
    {
        if (!OperatingSystem.IsWindows())
            throw new PlatformNotSupportedException("A job object is a Windows mechanism (kb/Work PB5057).");
        IntPtr handle = CreateJobObjectW(IntPtr.Zero, null);
        if (handle == IntPtr.Zero) throw Failure("CreateJobObjectW", Marshal.GetLastWin32Error());
        var info = new JobObjectExtendedLimitInformationData
        {
            BasicLimitInformation = new JobObjectBasicLimitInformation { LimitFlags = JobObjectLimitKillOnJobClose },
        };
        if (!SetInformationJobObject(handle, JobObjectExtendedLimitInformation, ref info,
                (uint)Marshal.SizeOf<JobObjectExtendedLimitInformationData>()))
        {
            int error = Marshal.GetLastWin32Error();
            CloseHandle(handle);
            throw Failure("SetInformationJobObject(JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE)", error);
        }
        return new KillOnCloseJob(handle);
    }

    /// <summary>Put THIS process in the job, so every process it starts from now on is born in it. A refusal fails
    /// loudly: an outer job that does not let this one nest inside it is named by its error.</summary>
    public void AssignCurrentProcess()
    {
        ObjectDisposedException.ThrowIf(_handle == IntPtr.Zero, this);
        if (AssignProcessToJobObject(_handle, GetCurrentProcess())) return;
        throw Failure($"AssignProcessToJobObject for this host (process {Environment.ProcessId})", Marshal.GetLastWin32Error());
    }

    /// <summary>Put <paramref name="process"/>, already running, in the job: the drift test's way to put a stand-in
    /// child in a job of its own, never an instrument's (they use <see cref="HostBoundChildren.BindHost"/>). It is sound
    /// only for a process that joins no job of its own before the call, which is why no instrument binds this way
    /// (kb/Work PB6117). A process that has already exited needs no binding; any other refusal fails loudly.</summary>
    public void Assign(Process process)
    {
        ObjectDisposedException.ThrowIf(_handle == IntPtr.Zero, this);
        if (AssignProcessToJobObject(_handle, process.Handle)) return;
        int error = Marshal.GetLastWin32Error();
        if (process.HasExited) return;
        throw Failure($"AssignProcessToJobObject for process {process.Id}", error);
    }

    /// <summary>Whether <paramref name="process"/> is in this job (a job nested inside it counts).</summary>
    public bool Contains(Process process) => Contains(process.Handle);

    /// <summary>Whether this process, the host, is in this job.</summary>
    public bool ContainsCurrentProcess() => Contains(GetCurrentProcess());

    private bool Contains(IntPtr processHandle)
    {
        ObjectDisposedException.ThrowIf(_handle == IntPtr.Zero, this);
        if (IsProcessInJob(processHandle, _handle, out bool result)) return result;
        throw Failure("IsProcessInJob", Marshal.GetLastWin32Error());
    }

    /// <summary>The failure of a job call, carrying the Win32 error's number AND its system text. The message given to
    /// <c>Win32Exception(int, string)</c> replaces both, which left five reds of kb/Work PB6117 unclassifiable.</summary>
    private static Win32Exception Failure(string call, int error) =>
        new(error, $"{call} failed: Win32 error {error} ({new Win32Exception(error).Message})");

    public void Dispose()
    {
        if (_handle == IntPtr.Zero) return;
        CloseHandle(_handle);
        _handle = IntPtr.Zero;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct JobObjectBasicLimitInformation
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
    private struct JobObjectExtendedLimitInformationData
    {
        public JobObjectBasicLimitInformation BasicLimitInformation;
        public IoCounters IoInfo;
        public UIntPtr ProcessMemoryLimit;
        public UIntPtr JobMemoryLimit;
        public UIntPtr PeakProcessMemoryUsed;
        public UIntPtr PeakJobMemoryUsed;
    }

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    private static extern IntPtr CreateJobObjectW(IntPtr attributes, string? name);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool SetInformationJobObject(IntPtr job, int infoClass,
        ref JobObjectExtendedLimitInformationData info, uint length);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool AssignProcessToJobObject(IntPtr job, IntPtr process);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool IsProcessInJob(IntPtr process, IntPtr job, out bool result);

    [DllImport("kernel32.dll")]
    private static extern IntPtr GetCurrentProcess();

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool CloseHandle(IntPtr handle);
}
