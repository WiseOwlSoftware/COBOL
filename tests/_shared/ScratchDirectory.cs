// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.Loader;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ THE ONE WAY A TEST PROCESS USES THE TEMP DIRECTORY: every test process has ONE temporary root of its own, which
/// <see cref="Path.GetTempPath"/> names in the process and in every process it starts, and the root goes when the process
/// ends. On top of it, <see cref="Create"/> and <see cref="Remove"/> make and remove a scratch directory, and
/// <see cref="LoadAssembly"/> loads a compiled program a test runs in its own process.
///
/// <para><b>What happened.</b> Every test class made its own directory in the machine-wide temp directory and removed it
/// with <c>try { Directory.Delete(dir, recursive: true); } catch { }</c>, about a hundred copies. A delete that failed
/// said nothing, and three things made it fail: a test that loaded the program it compiled into the test host
/// (<c>AssemblyLoadContext.Default.LoadFromAssemblyPath</c>, <c>Assembly.LoadFrom</c>), which maps the file until the
/// process ends, so Windows refuses its delete; a read-only entry; and a test host the gate ends at its first red, which
/// runs no cleanup at all. The scratch directories then came under one directory per host, but every other temporary
/// file still went straight into the machine's temp directory: <c>FileHarness.Tmp</c>'s <c>file-&lt;tag&gt;-&lt;guid&gt;.dat</c>
/// (the Unit and Conformance file tests, the NIST file programs), the runtime's <c>.wolk-&lt;hex&gt;</c> lock directory beside
/// a data file that a fault-injecting test leaves for the next run unit to settle, a compiled program's own temporary
/// files, a harness script's. One host's temp directory held 42.6 GB, about 37 GB of it test leftovers older than a day
/// (kb/Work PB7255). It is the C# twin of the Python self-tests' <c>rmtree(ignore_errors=True)</c> that
/// <c>scripts/scratch_repo.py</c>'s <c>remove_tree</c> and <c>scratch_dir</c> replaced, and this class follows the same rules.</para>
///
/// <para><b>The mechanism.</b>
/// <list type="bullet">
///   <item>The module initializer (<see cref="StartProcessRoot"/>) runs before any other code of the test assembly. It
///     makes the process's root, <c>&lt;system temp&gt;/wiseowl-tests/&lt;pid&gt;-&lt;id&gt;</c> (<see cref="Root"/>),
///     beside a lock file of the same name, <c>&lt;pid&gt;-&lt;id&gt;.lock</c>, which the process holds open exclusively
///     for as long as it runs, and points <c>TMP</c>, <c>TEMP</c> and <c>TMPDIR</c> at the root. <see cref="Path.GetTempPath"/>
///     reads them at every call (<c>TMPDIR</c> on Unix; <c>TMP</c>, then <c>TEMP</c>, through <c>GetTempPath2W</c> on
///     Windows), and a child process inherits them, so every temporary file of the test process, of a compiled COBOL program
///     it runs, of <c>cobc</c> and of a Python harness script (<c>tempfile</c> reads <c>TMPDIR</c>, <c>TEMP</c>, <c>TMP</c>)
///     lands under the root. <c>TestProcessTempRootTests</c> holds it, in this process and in a child test host.</item>
///   <item>A process that inherits a LIVE root (<see cref="RootVariable"/> names one whose lock is held: a test host a test
///     started) uses it and owns nothing, so its files go with its ancestor's root. A second copy of this class in one
///     process (a test assembly that loads another) inherits the same way.</item>
///   <item>"This process has ended" is its lock being free. The operating system releases the lock when the process ends,
///     however it ends, so no process id or start time is compared and a reused pid cannot be mistaken for the process;
///     two test hosts at once (CI shards, parallel local runs, agents in other worktrees) each hold their own lock, so
///     neither ever takes the other's root.</item>
///   <item>The root is removed when the process exits normally, and every process that makes a root first REAPS the root
///     of every process whose lock is free: a crashed or killed run's leftovers go with the next run.</item>
///   <item><see cref="Remove"/> deletes a directory WHOLE, read-only entries included, and REPORTS what it cannot delete
///     (standard error and the harness observation log, <see cref="HarnessLog"/>): never an empty catch.</item>
///   <item><see cref="LoadAssembly"/> loads a compiled program from its bytes, so the test host holds no mapping of the
///     file and its directory can go while the host runs.</item>
/// </list>
/// What is meant to outlive the process stays in the system temp directory, outside every root: the harness observation
/// log and the stacks of a hung child beside it (<see cref="HarnessLog.Path"/>, <see cref="SystemTemp"/>).
/// <c>ScratchDirectoryDriftTests</c> holds every test file to it: no recursive <c>Directory.Delete</c>, no
/// <c>Directory.CreateTempSubdirectory</c> and no assembly load from a path outside this class, and no delete whose
/// failure an empty catch swallows anywhere in the test tree.</para>
/// </summary>
public static class ScratchDirectory
{
    /// <summary>The variable that names a test process's root to the processes it starts.</summary>
    public const string RootVariable = "WISEOWL_COBOL_TEST_TEMP_ROOT";

    /// <summary>The variables <see cref="Path.GetTempPath"/> and a child's temp lookup read: <c>TMPDIR</c> (.NET on Unix,
    /// Python everywhere, POSIX tools), <c>TMP</c> and <c>TEMP</c> (Windows' <c>GetTempPath2W</c>, Python).</summary>
    public static IReadOnlyList<string> TempVariables { get; } = ["TMPDIR", "TMP", "TEMP"];

    /// <summary>The folder of the system temp directory that holds every test process's root and lock file. Short,
    /// because a root is a prefix of every path a test makes, and an AF_UNIX socket path holds at most 107 bytes
    /// (<c>McsSocketDirectory</c>).</summary>
    private const string HostsFolder = "wiseowl-tests";

    private const string LockSuffix = ".lock";

    /// <summary>The machine's temp directory as the process (or the test process it descends from) found it, before any
    /// root: the place for what is meant to outlive the process.</summary>
    public static string SystemTemp { get; }

    /// <summary>The directory that holds every test process's root and lock file: <c>&lt;system temp&gt;/wiseowl-tests</c>.</summary>
    public static string HostsRoot { get; }

    /// <summary>This process's temporary root: what <see cref="Path.GetTempPath"/> names (without its separator).</summary>
    public static string Root { get; }

    /// <summary>Whether <see cref="Root"/> is an ancestor test process's, inherited through <see cref="RootVariable"/>:
    /// this process neither removes it nor holds its lock.</summary>
    public static bool Inherited { get; }

    static ScratchDirectory()
    {
        if (Environment.GetEnvironmentVariable(RootVariable) is { Length: > 0 } named && LiveRoot(named) is { } live)
        {
            Root = live;
            HostsRoot = Path.GetDirectoryName(live)!;
            SystemTemp = Path.GetDirectoryName(HostsRoot)!;
            Inherited = true;
        }
        else
        {
            // Assigned before StartHost, which may report a root it reaps: HarnessLog's default path reads SystemTemp.
            SystemTemp = Path.TrimEndingDirectorySeparator(Path.GetTempPath());
            HostsRoot = Path.Combine(SystemTemp, HostsFolder);
            Root = StartHost(HostsRoot);
        }
        Environment.SetEnvironmentVariable(RootVariable, Root);
        foreach (string variable in TempVariables)
            Environment.SetEnvironmentVariable(variable, Root);
    }

    /// <summary>⛔ THE MODULE INITIALIZER: the root exists, and <see cref="Path.GetTempPath"/> names it, before any other code
    /// of the assembly runs (a static field that reads the temp path included).</summary>
#pragma warning disable CA2255 // A test assembly is the process's harness, not a library a program loads: the root is its whole job.
    [ModuleInitializer]
#pragma warning restore CA2255
    internal static void StartProcessRoot() => RuntimeHelpers.RunClassConstructor(typeof(ScratchDirectory).TypeHandle);

    /// <summary><paramref name="named"/> as a root to inherit: a directory directly under a <c>wiseowl-tests</c> folder
    /// whose lock its owner still holds; null otherwise (a stale value, a root whose owner has ended, anything else).</summary>
    internal static string? LiveRoot(string named)
    {
        string root = Path.TrimEndingDirectorySeparator(Path.GetFullPath(named));
        if (Path.GetFileName(Path.GetDirectoryName(root)) != HostsFolder || !Directory.Exists(root)) return null;
        return IsHeld(root + LockSuffix) ? root : null;
    }

    /// <summary>Whether another process holds the lock file <paramref name="lockPath"/>: an exclusive open is refused
    /// exactly while its owner lives (on Linux .NET takes the exclusive open as an flock). The probe takes no
    /// <see cref="FileOptions.DeleteOnClose"/>, so a free lock file is left as it was, for the reaper.</summary>
    private static bool IsHeld(string lockPath)
    {
        try
        {
            using var probe = new FileStream(lockPath, FileMode.Open, FileAccess.ReadWrite, FileShare.None, bufferSize: 1);
            return false;
        }
        catch (FileNotFoundException) { return false; }
        catch (DirectoryNotFoundException) { return false; }
        catch (IOException) { return true; }
        catch (UnauthorizedAccessException) { return false; }
    }

    /// <summary>A new, empty directory under this process's root, its name starting <paramref name="prefix"/>. Remove it
    /// with <see cref="Remove"/>; whatever is left goes with the root.</summary>
    public static string Create(string prefix)
    {
        string path = Path.Combine(Root, prefix + Guid.NewGuid().ToString("N")[..12]);
        Directory.CreateDirectory(path);
        return path;
    }

    /// <summary>Delete <paramref name="path"/> and everything under it, read-only entries included, and report (never
    /// swallow) what cannot go: a file another process holds open, a directory this user may not change. A path that does
    /// not exist, or that another host's reaping removed first, is no error. It never throws, so it can run in a
    /// <c>finally</c> or a <c>Dispose</c> without replacing the test's own failure.</summary>
    public static void Remove(string path)
    {
        if (TryRemove(path) is { } failure)
            HarnessLog.ReportLeft(path, failure, "it goes with this test process's root, or the next test process reaps it once this one has ended");
    }

    /// <summary>Load the assembly at <paramref name="path"/> into the default load context FROM ITS BYTES: the host keeps
    /// no mapping of the file, so the scratch directory holding it can be removed while the host still runs.</summary>
    public static Assembly LoadAssembly(string path) => LoadAssembly(AssemblyLoadContext.Default, path);

    /// <summary>Load the assembly at <paramref name="path"/> into <paramref name="context"/> FROM ITS BYTES, for the same reason: a test's own load context
    /// (an isolated, collectible one) holds no mapping of a build output the next build in the worktree overwrites.</summary>
    public static Assembly LoadAssembly(AssemblyLoadContext context, string path)
    {
        using var image = new MemoryStream(File.ReadAllBytes(path));
        return context.LoadFromStream(image);
    }

    /// <summary>Under <paramref name="root"/>, remove the directory of every test host that has ended, and return their
    /// names. A host that has ended has released its lock, or has no lock file; one that runs holds its lock, so its
    /// directory is never taken from under it. The reaper HOLDS the lock while it removes the directory, and the lock
    /// file goes when it lets go (<see cref="FileOptions.DeleteOnClose"/>): no starting host can take the lock in
    /// between and lose its directory.</summary>
    internal static IReadOnlyList<string> Reap(string root)
    {
        var reaped = new List<string>();
        List<string> entries;
        try { entries = Directory.EnumerateFileSystemEntries(root).ToList(); }
        catch (DirectoryNotFoundException) { return reaped; }
        var names = entries.Select(e => Path.GetFileName(e))
            .Select(n => n.EndsWith(LockSuffix, StringComparison.Ordinal) ? n[..^LockSuffix.Length] : n)
            .Distinct(StringComparer.Ordinal);
        foreach (string name in names)
        {
            string dir = Path.Combine(root, name);
            FileStream? held = null;
            try { held = Hold(dir + LockSuffix, FileMode.Open); }
            catch (FileNotFoundException) { /* no lock file: a leftover, since a host makes its lock before its directory */ }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { continue; }  // held: its host runs
            using (held)
                Remove(dir);
            if (!Directory.Exists(dir)) reaped.Add(name);
        }
        return reaped;
    }

    /// <summary>Make this process's root under <paramref name="hostsRoot"/> (after reaping the root of every process that
    /// has ended) and hold its lock until the process ends; at a normal exit the root goes, then the lock. The name is the
    /// pid (for a reader) and six hex digits (the lock's <see cref="FileMode.CreateNew"/> refuses a name in use, and the
    /// next try draws another).</summary>
    private static string StartHost(string hostsRoot)
    {
        foreach (string name in Reap(hostsRoot))
            HarnessLog.Record($"SCRATCH-REAPED  {Path.Combine(hostsRoot, name)} :: its test process has ended");
        Directory.CreateDirectory(hostsRoot);
        for (int attempt = 1; ; attempt++)
        {
            string host = Path.Combine(hostsRoot, $"{Environment.ProcessId}-{Guid.NewGuid().ToString("N")[..6]}");
            // The lock first, then the directory: a root never exists without its lock file while its process runs, so
            // a directory with no lock file is a leftover. On Linux .NET creates the file and THEN locks it (flock), and a
            // reaper that took it in that instant deletes it when it lets go: then the lock fails, or the file is gone
            // once the directory exists, and this process starts again under a new name.
            FileStream held;
            try { held = Hold(host + LockSuffix, FileMode.CreateNew); }
            catch (IOException) when (attempt < 3) { continue; }
            Directory.CreateDirectory(host);
            if (!File.Exists(host + LockSuffix))
            {
                held.Dispose();
                Remove(host);
                if (attempt < 3) continue;
                throw new IOException($"the test process's root lock {host}{LockSuffix} was taken three times while starting");
            }
            AppDomain.CurrentDomain.ProcessExit += (_, _) =>
            {
                RemoveRoot(hostsRoot, host);
                held.Dispose();
            };
            return host;
        }
    }

    /// <summary>⛔ THE ONE DELETE OF A WHOLE ROOT AT EXIT, guarded: <paramref name="host"/> must be a direct, named child of
    /// a <c>wiseowl-tests</c> folder <paramref name="hostsRoot"/> of a non-empty temp directory, so no wrong value can make it
    /// delete anything else.</summary>
    private static void RemoveRoot(string hostsRoot, string host)
    {
        string full = Path.GetFullPath(host);
        string? parent = Path.GetDirectoryName(full);
        if (Path.GetFileName(full).Length == 0 || parent is null
            || !string.Equals(parent, Path.GetFullPath(hostsRoot), StringComparison.Ordinal)
            || Path.GetFileName(parent) != HostsFolder || Path.GetDirectoryName(parent) is not { Length: > 0 })
        {
            HarnessLog.Record($"SCRATCH-LEFT  {host} :: not a test process root under {hostsRoot}, so it is not deleted");
            return;
        }
        Remove(full);
    }
    /// <summary>Open <paramref name="lockPath"/> exclusively, deleted when closed. The operating system releases it when
    /// the holding process ends, however it ends (on Linux .NET takes it as an flock).</summary>
    private static FileStream Hold(string lockPath, FileMode mode) =>
        new(lockPath, mode, FileAccess.ReadWrite, FileShare.None, bufferSize: 1, FileOptions.DeleteOnClose);

    /// <summary>The deletion and its one retry: the exception that kept the directory <paramref name="path"/> from going,
    /// or null.</summary>
    internal static Exception? TryRemove(string path)
    {
        if (!Directory.Exists(path)) return null;
        try
        {
            Directory.Delete(path, recursive: true);
            return null;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            if (!Directory.Exists(path)) return null;
        }
        // A read-only entry refuses its delete on Windows, and a directory without write permission refuses the delete of
        // what it holds on Linux: make every entry writable, the directory itself included, and delete once more.
        try
        {
            var all = new EnumerationOptions { RecurseSubdirectories = true, IgnoreInaccessible = true, AttributesToSkip = 0 };
            var top = new DirectoryInfo(path);
            foreach (FileSystemInfo entry in top.EnumerateFileSystemInfos("*", all).Prepend(top))
                if (entry.Attributes.HasFlag(FileAttributes.ReadOnly))
                    entry.Attributes &= ~FileAttributes.ReadOnly;
            Directory.Delete(path, recursive: true);
            return null;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            return Directory.Exists(path) ? e : null;
        }
    }
}
