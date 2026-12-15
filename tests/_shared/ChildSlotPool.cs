// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Globalization;
using System.Text;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ THE HOST-WIDE CHILD BUDGET, C# SIDE (DESIGN-test-build-ci.md §3.11.3): one machine-wide counting semaphore
/// over the child processes the test assemblies and <c>conformance-suite/harness/run.py</c> start, sized to the host's budget, and
/// the same pool <c>scripts/pipeline/capacity.py</c>'s <c>ChildSlots</c> holds for run.py. Without it, one Conformance test host
/// would run 31 run.py processes at <c>--jobs 8</c>, 203 <c>cobol.exe</c> on 32 processors at 100% CPU, because each of 32
/// partitions sizes its own parallelism and nothing else bounds the sum.
/// </summary>
/// <remarks>
/// <para>
/// THE PROTOCOL (one statement, shared with capacity.py): slot <c>k</c> is the file <c>&lt;git common dir&gt;/cobol-gate-slots/
/// child-slots/&lt;k&gt;.lock</c>, held by an exclusive OS lock on the single byte at offset 2<sup>30</sup> (LockFile on Windows;
/// fcntl <c>F_SETLK</c> on Linux, which is what <see cref="FileStream.Lock"/> and Python's <c>fcntl.lockf</c> both are), with the
/// holder's label written at the start of the file. The OS drops a lock when its holder dies, so nothing is cleaned up by
/// guessing whether a pid is alive. The cap is the directory's <c>cap</c> file when it holds a positive integer, else the
/// processors; <see cref="DirectoryVariable"/> names a throwaway directory for a test.
/// </para>
/// <para>
/// WHO HOLDS ONE: a LEAF child only (<see cref="ObservationBudget.IsLeaf"/>), for its life. A process that starts children that
/// draw slots themselves (run.py) holds none, or 32 of them would hold all 32 slots and starve their own children.
/// </para>
/// <para>
/// POSIX locks belong to the process and are dropped when ANY descriptor of the file closes, and they do not exclude two
/// threads of one process, so a slot is first CLAIMED in memory (<see cref="Claimed"/>, keyed by its full path), and at most one
/// descriptor per slot is ever open in this process.
/// </para>
/// </remarks>
internal sealed class ChildSlotPool
{
    /// <summary>Names the directory a process draws its child slots from instead of the repository's (a test's own).</summary>
    public const string DirectoryVariable = "WISEOWL_COBOL_CHILD_SLOT_DIR";

    /// <summary>Names the file a SUPERVISOR's observer gives it: each wait of a child of it for a slot appends its milliseconds
    /// as one line (written by <c>capacity.py</c>'s <c>ChildSlots</c>, read by <see cref="CreditMs"/>).</summary>
    public const string LedgerVariable = "WISEOWL_COBOL_CHILD_WAIT_LEDGER";

    /// <summary>The file in a slot directory that fixes its cap, when it is not the processors.</summary>
    public const string CapFile = "cap";

    internal const long LockOffset = 1L << 30;
    private const int ErrorLockViolation = unchecked((int)0x80070021);

    /// <summary>The slots this process holds or is probing, by full path.</summary>
    private static readonly ConcurrentDictionary<string, byte> Claimed = new(StringComparer.Ordinal);

    private readonly int? _cap;
    private readonly int _pollMs;

    public ChildSlotPool(string directory, int? cap = null, int pollMs = 50)
    {
        Directory = directory;
        _cap = cap;
        _pollMs = pollMs;
    }

    /// <summary>The slot directory.</summary>
    public string Directory { get; }

    /// <summary>The cap in force: the constructor's, else the directory's <see cref="CapFile"/> (the governor writes it as the
    /// host's budget: <c>scripts/pipeline/capacity.py</c> <c>ensure_child_cap</c>), else the processors. A malformed
    /// file is an error, never a silent default.</summary>
    public int Cap
    {
        get
        {
            if (_cap is int fixedCap) return fixedCap;
            string path = Path.Combine(Directory, CapFile);
            if (!File.Exists(path)) return Environment.ProcessorCount;
            string text = File.ReadAllText(path).Trim();
            return int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out int cap) && cap >= 1
                ? cap
                : throw new InvalidOperationException($"{path} holds '{text}', not a positive integer; delete it for the processors");
        }
    }

    /// <summary>The pool this process draws from: <see cref="DirectoryVariable"/>'s directory, else the repository's.</summary>
    public static ChildSlotPool Host { get; } = new(HostDirectory());

    private static string HostDirectory()
    {
        string? named = Environment.GetEnvironmentVariable(DirectoryVariable);
        return !string.IsNullOrWhiteSpace(named) ? named : Path.Combine(GitCommonDirectory(TestRepo.Root), "cobol-gate-slots", "child-slots");
    }

    /// <summary>The git common directory of the checkout at <paramref name="root"/>, read from the files git keeps (no process:
    /// the observer asks for a slot before it starts one). <c>.git</c> is the directory itself in a main checkout, and a file
    /// <c>gitdir: &lt;worktree git dir&gt;</c> in a linked worktree, whose <c>commondir</c> file names the common one.</summary>
    internal static string GitCommonDirectory(string root)
    {
        string dotGit = Path.Combine(root, ".git");
        if (System.IO.Directory.Exists(dotGit)) return Path.GetFullPath(dotGit);
        if (File.Exists(dotGit))
        {
            string line = File.ReadLines(dotGit).FirstOrDefault(l => l.StartsWith("gitdir:", StringComparison.Ordinal)) ?? "";
            string gitDir = Path.GetFullPath(Path.Combine(root, line["gitdir:".Length..].Trim()));
            string commonFile = Path.Combine(gitDir, "commondir");
            return File.Exists(commonFile)
                ? Path.GetFullPath(Path.Combine(gitDir, File.ReadAllText(commonFile).Trim()))
                : gitDir;
        }
        throw new InvalidOperationException(
            $"{root} is not a git checkout, so the host-wide child budget has no slot directory; set {DirectoryVariable} to one (kb/Work PB6807).");
    }

    internal static void ReleaseClaim(string path) => Claimed.TryRemove(path, out _);

    /// <summary>A free slot below the cap now, or null.</summary>
    public ChildSlotHold? TryAcquire(string label, int cap)
    {
        System.IO.Directory.CreateDirectory(Directory);
        for (int k = 0; k < cap; k++)
        {
            string path = Path.Combine(Directory, $"{k}.lock");
            if (!Claimed.TryAdd(path, 0)) continue;
            FileStream? fs = null;
            try
            {
                fs = new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.ReadWrite);
                if (TryLock(fs))
                {
                    WriteLabel(fs, label);
                    return new ChildSlotHold(path, fs, k);
                }
            }
            catch
            {
                fs?.Dispose();
                Claimed.TryRemove(path, out _);
                throw;
            }
            fs.Dispose();
            Claimed.TryRemove(path, out _);
        }
        return null;
    }

    /// <summary>Wait for a free slot and take it; the caller starts its process, and its clock, only after this returns. (The
    /// waits of a supervisor's children are recorded by the children themselves, in <c>capacity.py</c>'s <c>ChildSlots</c>.)</summary>
    public ChildSlotHold Acquire(string label)
    {
        long start = Environment.TickCount64;
        while (true)
        {
            ChildSlotHold? got = TryAcquire(label, Cap);
            if (got is not null)
            {
                got.WaitedMs = Environment.TickCount64 - start;
                return got;
            }
            Thread.Sleep((int)(_pollMs * (0.5 + Random.Shared.NextDouble())));
        }
    }

    /// <summary>Every held slot's label, by index, probed from a process that holds none of them.</summary>
    public IReadOnlyDictionary<int, string> Held()
    {
        var held = new SortedDictionary<int, string>();
        if (!System.IO.Directory.Exists(Directory)) return held;
        foreach (string path in System.IO.Directory.EnumerateFiles(Directory, "*.lock"))
        {
            if (!int.TryParse(Path.GetFileNameWithoutExtension(path), NumberStyles.None, CultureInfo.InvariantCulture, out int k)) continue;
            if (!Claimed.TryAdd(path, 0)) { held[k] = "(held by this process)"; continue; }
            try
            {
                using var fs = new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.ReadWrite);
                if (TryLock(fs)) UnlockByte(fs);
                else held[k] = ReadLabel(path);
            }
            finally { Claimed.TryRemove(path, out _); }
        }
        return held;
    }

    /// <summary>The OS byte-range lock (LockFile on Windows, fcntl on Linux). macOS has neither under .NET, and this repository
    /// builds and gates on Windows and Linux only.</summary>
    private static void LockByte(FileStream fs)
    {
        if (OperatingSystem.IsMacOS()) throw new PlatformNotSupportedException("the child budget's byte-range lock has no macOS arm");
        fs.Lock(LockOffset, 1);
    }

    internal static void UnlockByte(FileStream fs)
    {
        if (OperatingSystem.IsMacOS()) throw new PlatformNotSupportedException("the child budget's byte-range lock has no macOS arm");
        fs.Unlock(LockOffset, 1);
    }

    private static bool TryLock(FileStream fs)
    {
        try
        {
            LockByte(fs);
            return true;
        }
        catch (IOException e) when (!OperatingSystem.IsWindows() || e.HResult == ErrorLockViolation)
        {
            return false;
        }
    }

    private static void WriteLabel(FileStream fs, string label)
    {
        byte[] data = Encoding.UTF8.GetBytes(label);
        fs.Position = 0;
        fs.Write(data, 0, data.Length);
        fs.SetLength(data.Length);
        fs.Flush();
    }

    private static string ReadLabel(string path)
    {
        try
        {
            using var fs = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            using var reader = new StreamReader(fs, Encoding.UTF8);
            return reader.ReadToEnd().Trim();
        }
        catch (IOException) { return ""; }
    }

    /// <summary>The milliseconds a supervisor's budget is credited with: the waits its children recorded in
    /// <paramref name="ledgerFile"/>, divided by the supervisor's parallelism (the waits of <paramref name="parallel"/>
    /// concurrent children overlap), rounded up. A missing or partly written ledger credits what it holds.</summary>
    public static long CreditMs(string ledgerFile, int parallel)
    {
        if (!File.Exists(ledgerFile)) return 0;
        long total = 0;
        try
        {
            using var fs = new FileStream(ledgerFile, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
            using var reader = new StreamReader(fs, Encoding.ASCII);
            while (reader.ReadLine() is { } line)
                if (long.TryParse(line, NumberStyles.None, CultureInfo.InvariantCulture, out long ms)) total += ms;
        }
        catch (IOException) { /* being appended to: the next look reads more */ }
        return (total + parallel - 1) / Math.Max(1, parallel);
    }
}

/// <summary>One held child slot; dispose it when the process it covers has exited. The OS releases it if the holder dies.</summary>
internal sealed class ChildSlotHold : IDisposable
{
    private readonly string _path;
    private FileStream? _file;

    internal ChildSlotHold(string path, FileStream file, int index)
    {
        _path = path;
        _file = file;
        Index = index;
    }

    /// <summary>The slot's index in its pool.</summary>
    public int Index { get; }

    /// <summary>How long the acquire waited.</summary>
    public long WaitedMs { get; internal set; }

    public void Dispose()
    {
        FileStream? file = Interlocked.Exchange(ref _file, null);
        if (file is null) return;
        try
        {
            ChildSlotPool.UnlockByte(file);
            file.Dispose();
        }
        finally { ChildSlotPool.ReleaseClaim(_path); }
    }
}
