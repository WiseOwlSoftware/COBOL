// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The lock of the directory beside a physical file: who holds it may read and write the transaction logs there, and remove them. A COMMIT holds it from before its section until everything is in the
/// file, so whoever holds it and finds a section that is not applied knows that its run unit is dead. A run unit that dies gives it back.
/// <para>The lock is a byte of the file <c>turn</c>. Whoever finds nothing else in the directory removes both, so a lock that was waited for counts only when the file still has its name.</para>
/// </summary>
internal sealed class LogLock : IDisposable
{
    /// <summary>A WIRE VALUE.</summary>
    internal const string FileName = "turn";

    /// <summary>How long one waits for another: a COMMIT takes as long as its records and syncs do.</summary>
    private static readonly TimeSpan LongestWait = TimeSpan.FromMinutes(1);

    private readonly IHostMedium _medium;
    private readonly FileStream _file;
    private readonly RegionLocks _lock;

    private LogLock(IHostMedium medium, string directory, FileStream file, RegionLocks endpoint) => (_medium, Directory, _file, _lock) = (medium, directory, file, endpoint);

    /// <summary>The directory.</summary>
    internal string Directory { get; }

    /// <summary>Hold the lock of <paramref name="directory"/>, waiting for its holder; null when there is no such directory and <paramref name="makes"/> is false. Throws
    /// <see cref="LogLockTimeoutException"/> when its holder keeps it too long, <see cref="IOException"/> where the host has no such lock, and what a file operation throws where the directory cannot be
    /// written.</summary>
    internal static LogLock? Hold(IHostMedium medium, string directory, bool makes)
    {
        string path = Path.Combine(directory, FileName);
        long started = Environment.TickCount64;
        for (int attempt = 0; ; attempt++)
        {
            SidecarLockFiles.PauseBeforeRetry(Math.Min(attempt, 6));
            if (makes) HostFile.CreateLockDirectory(directory);
            FileStream file;
            try { file = medium.OpenTransient(path, FileMode.OpenOrCreate, FileAccess.ReadWrite); }
            catch (DirectoryNotFoundException) when (!makes) { return null; }
            catch (DirectoryNotFoundException) when (attempt < SidecarLockFiles.PublishAttempts) { continue; }   // its last user has just removed it
            RegionLocks? endpoint = null;
            bool isHeld = false;
            try
            {
                if (!OperatingSystem.IsWindows() && file.Length == 0 && attempt == 0) HostFile.GiveTheDirectorysMode(file.SafeFileHandle, path);
                endpoint = HostRegionLocks.Open(file.SafeFileHandle, path, writable: true);
                for (int asked = 1; ; asked++)
                {
                    var answer = endpoint.Hold(HostRegionLocks.LogLockByte, exclusive: true, wait: false);
                    if (answer is RegionLockResult.Unavailable) throw new IOException($"the host cannot lock '{path}', so it can carry no COMMIT on that file (DOC-A.1-75)");
                    if (answer is RegionLockResult.Ok) break;
                    if (Environment.TickCount64 - started > LongestWait.TotalMilliseconds) throw new LogLockTimeoutException(path);
                    SidecarLockFiles.PauseBeforeRetry(Math.Min(asked, 4));
                }
                isHeld = HostFile.IdentityAt(path) is { } there ? there == HostFile.IdentityOf(file.SafeFileHandle) : File.Exists(path);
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
        try { _lock.Dispose(); }
        finally { _file.Dispose(); }
    }
}

/// <summary>Another program has held the lock of a log's directory for too long.</summary>
internal sealed class LogLockTimeoutException(string path) : IOException($"another program keeps '{path}' locked");
