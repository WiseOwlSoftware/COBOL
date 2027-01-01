// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The lock of the directory beside a physical file: who holds it may read and write the transaction logs there, and remove them. A COMMIT holds it from before its section until everything is in the
/// file, so whoever holds it and finds a section that is not applied knows that its run unit is dead. A run unit that dies gives it back.
/// <para>The lock is a byte of the file <c>turn</c>. Whoever finds nothing else in the directory removes both, so a lock that was waited for counts only when the file still has its name.</para>
/// <para>Who cannot have the lock at once stands in a line: it takes the last place, and gives it back when it has the next one, until it has the lock. Nobody gets a place before it has the one
/// behind it, so nobody overtakes another in the line. Who waits says so with a byte in the file. While the file is empty nobody has had to wait, and the lock is asked for at once; from then on
/// everybody joins the line, also the one who has just given the lock back. The places of a run unit that dies are free.</para>
/// </summary>
internal sealed class LogLock : IDisposable
{
    /// <summary>A WIRE VALUE.</summary>
    internal const string FileName = "turn";

    private readonly IHostMedium _medium;
    private readonly FileStream _file;
    private readonly RegionLocks _lock;

    private LogLock(IHostMedium medium, string directory, FileStream file, RegionLocks endpoint) => (_medium, Directory, _file, _lock) = (medium, directory, file, endpoint);

    /// <summary>The directory.</summary>
    internal string Directory { get; }

    /// <summary>Whether the lock has not been given back.</summary>
    internal bool IsHeld { get; private set; } = true;

    /// <summary>Hold the lock of <paramref name="directory"/>, waiting for its holder; null when there is no such directory and <paramref name="makes"/> is false. Throws
    /// <see cref="LogLockTimeoutException"/> when its holder keeps it longer than <paramref name="longest"/>, <see cref="IOException"/> where the host has no such lock, and what a file operation throws where the directory cannot be
    /// written.</summary>
    /// <param name="medium">The run unit's host medium.</param>
    /// <param name="directory">The lock's directory.</param>
    /// <param name="makes">Whether the directory is made when there is none.</param>
    /// <param name="longest">How long the lock is waited for.</param>
    /// <param name="joinsTheLine">False for who asks against the order of the locks: what it holds may be what another one in the line waits for, so it takes no place, and asks only for the lock.</param>
    internal static LogLock? Hold(IHostMedium medium, string directory, bool makes, TimeSpan longest, bool joinsTheLine = true)
    {
        string path = Path.Combine(directory, FileName);
        long started = Environment.TickCount64;
        bool IsOver() => Environment.TickCount64 - started > longest.TotalMilliseconds;
        for (int attempt = 0; ; attempt++)
        {
            if (attempt > 0 && IsOver()) throw new LogLockTimeoutException(path);
            SidecarLockFiles.PauseBeforeRetry(Math.Min(attempt, 6));
            if (makes) HostFile.CreateLockDirectory(directory);
            FileStream file;
            try { file = medium.OpenTransient(path, FileMode.OpenOrCreate, FileAccess.ReadWrite); }
            catch (IOException e) when (HostFaultClassifier.IsRemoved(e))   // its last user has removed it, or is removing it: then the name is there, and nothing can be made in it
            {
                if (makes) continue;
                return null;
            }
            RegionLocks? endpoint = null;
            bool isHeld = false;
            try
            {
                bool hasNobodyWaited = file.Length == 0;
                if (!OperatingSystem.IsWindows() && hasNobodyWaited && attempt == 0) HostFile.GiveTheDirectorysMode(file.SafeFileHandle, path);
                endpoint = HostRegionLocks.Open(file.SafeFileHandle, path, writable: true);
                if (!joinsTheLine) WaitFor(endpoint, 0);
                else if (!hasNobodyWaited || !IsGiven(endpoint, 0))
                {
                    if (hasNobodyWaited) SayThatSomebodyWaits(file);
                    WaitFor(endpoint, HostRegionLocks.LastPlaceInTheLogLine);
                    for (int place = HostRegionLocks.LastPlaceInTheLogLine; place > 0; place--)
                    {
                        WaitFor(endpoint, place - 1);
                        endpoint.Release(HostRegionLocks.LogLineByte(place));
                    }
                }
                isHeld = HostFile.LeadsTo(path, file.SafeFileHandle) && File.Exists(path);   // the second question is for a host that gives no identity
                if (isHeld) return new(medium, directory, file, endpoint);
            }
            finally
            {
                if (!isHeld)
                {
                    endpoint?.Dispose();
                    file.Dispose();
                }
            }
        }

        bool IsGiven(RegionLocks endpoint, int place) => endpoint.Hold(HostRegionLocks.LogLineByte(place), exclusive: true, wait: false) switch
        {
            RegionLockResult.Unavailable => throw new IOException($"the host cannot lock '{path}', so it can carry no COMMIT on that file (DOC-A.1-75)"),
            var answer => answer is RegionLockResult.Ok,
        };

        void WaitFor(RegionLocks endpoint, int place)
        {
            for (int asked = 1; !IsGiven(endpoint, place); asked++)
            {
                if (IsOver()) throw new LogLockTimeoutException(path);
                SidecarLockFiles.PauseBeforeRetry(Math.Min(asked, 4));
            }
        }
    }

    /// <summary>What the host refuses here costs the one who waits only its place in the line: others may come before it.</summary>
    private static void SayThatSomebodyWaits(FileStream file)
    {
        try
        {
            file.Position = 0;
            file.WriteByte(1);
            file.Flush();
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
    }

    /// <summary>Give the lock back, and remove the directory when nothing but the lock is in it.</summary>
    internal void ReleaseAndTidy()
    {
        bool isLast = false;
        try
        {
            isLast = !System.IO.Directory.EnumerateFileSystemEntries(Directory).Any(e => IsOfAnother(Path.GetFileName(e)));
            if (isLast) _medium.RetireName(Path.Combine(Directory, FileName));
        }
        finally { Dispose(); }
        if (isLast) _medium.RetireDirectory(Directory);
    }

    /// <summary>What a removal in progress leaves for a moment is nobody's.</summary>
    private static bool IsOfAnother(string name) => name != FileName && !SidecarLockFiles.IsRetired(name);

    /// <inheritdoc/>
    public void Dispose()
    {
        IsHeld = false;
        try { _lock.Dispose(); }
        finally { _file.Dispose(); }
    }
}

/// <summary>Another program has held the lock of a log's directory for too long.</summary>
internal sealed class LogLockTimeoutException(string path) : IOException($"another program keeps '{path}' locked");
