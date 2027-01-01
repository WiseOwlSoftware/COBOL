// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>What the entry step found (<see cref="PendingCommits.Enter"/>).</summary>
internal enum PendingCommit
{
    /// <summary>No decided COMMIT is missing in the file.</summary>
    None,

    /// <summary>One is, and another program holds the file or a record it needs: '61' for an OPEN.</summary>
    Held,

    /// <summary>One is, or may be, and this process cannot finish it: '30'.</summary>
    CannotBeFinished,
}

/// <summary>
/// The entry step: before a program uses a physical file, whatever run units left there that died in the middle of a transaction is ended. §2023:9.1.18.5: <i>"When a run unit terminates abnormally,
/// all file changes made since the previous commit or, if none, the beginning of the run unit are rolled back"</i>, which needs no more than to undo what an OPEN created, for nothing else of an
/// undecided transaction is outside its run unit; and a COMMIT that was decided <i>"will remain in that state even in the event of subsequent abnormal termination"</i> (§2023:9.1.18.3), so its changes
/// are brought into the file (<see cref="LogKeeper.CatchUp"/>). A log that no run unit uses any more is removed.
/// <para>The step can die at any point, and the next one goes on from there.</para>
/// </summary>
internal static class PendingCommits
{
    /// <summary>What a statement is refused with that needs the whole content of the file at <paramref name="hostPath"/> while a COMMIT of it cannot be finished.</summary>
    internal static IOException Unfinished(string hostPath) => new($"a COMMIT of '{hostPath}' is unfinished (§2023:9.1.18.3)");

    /// <summary>End what dead run units left of their transactions on the physical file at <paramref name="hostPath"/>. A file that has never been in a transaction, or whose transactions are all over,
    /// costs one question.</summary>
    internal static PendingCommit Enter(IHostMedium medium, string hostPath)
    {
        string full;
        try { full = Path.GetFullPath(hostPath); }
        catch (Exception e) when (e is PathTooLongException or ArgumentException or NotSupportedException) { return PendingCommit.None; }   // no path of this host: the OPEN's own look says so
        if (Path.GetFileName(full).Length == 0) return PendingCommit.None;   // a directory: no file, and no transaction on one
        string directory = SidecarLockFiles.LockDirectoryOf(full);
        if (!Directory.Exists(directory)) return PendingCommit.None;
        try
        {
            var found = EnterTheDirectory(medium, full, directory);
            if (found is PendingCommit.CannotBeFinished) LostRecords.ReportUnfinishable(full);
            return found;
        }
        catch (LogLockTimeoutException) { return PendingCommit.Held; }
        catch (UnauthorizedAccessException) when (!LooksUnfinished(medium, directory)) { return PendingCommit.None; }
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return PendingCommit.Held; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException)
        {
            LostRecords.ReportUnfinishable(full);
            return PendingCommit.CannotBeFinished;
        }
    }

    /// <summary>The run unit has the physical file at <paramref name="fullPath"/> open no more: bring what its COMMITs did to the medium, and remove the log unless another run unit uses it. What the host
    /// refuses here loses nothing: the log stays, and the next OPEN does it.</summary>
    internal static void Leave(IHostMedium medium, string fullPath)
    {
        try { EnterTheDirectory(medium, fullPath, SidecarLockFiles.LockDirectoryOf(fullPath)); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
    }

    /// <summary>Whether the last COMMIT on the file with <paramref name="identity"/> is wholly in it, asked by a program that has had the file open since before that COMMIT and is about to read it, with
    /// the end of the file held so that no COMMIT is at it. No lock is taken.</summary>
    internal static bool IsQuiet(IHostMedium medium, string directory, PhysicalFileIdentity? identity) =>
        !Directory.Exists(directory) || TransactionLog.IsQuiet(medium, Path.Combine(directory, TransactionLogFormat.LogName(identity)));

    /// <summary>Whether something may have to be ended or cleared here.</summary>
    private static bool IsOfATransaction(string name) =>
        name == LogLock.FileName || SidecarLockFiles.IsRetired(name) || Array.Exists(Prefixes, p => name.StartsWith(p, StringComparison.Ordinal));

    private static readonly string[] Prefixes =
        [TransactionLogFormat.LogPrefix, TransactionLogFormat.NotePrefix, TransactionLogFormat.NewContentPrefix, ReplacementNote.Prefix, TransactionLogFormat.SpillPrefix];

    private static PendingCommit EnterTheDirectory(IHostMedium medium, string hostPath, string directory)
    {
        var names = medium.ListNames(directory, "");
        if (names.Count == 0) medium.RetireDirectory(directory);   // its last user died before it could
        if (!names.Any(IsOfATransaction)) return PendingCommit.None;
        using var locks = new LogLocks(medium);
        if (!locks.Take(directory, makes: false)) return PendingCommit.None;
        var result = EndTheLogs(medium, hostPath, directory, locks);
        foreach (string name in medium.ListNames(directory, "").Where(SidecarLockFiles.IsRetired))   // whoever removed them died in the middle of it
            try { medium.DeleteFile(Path.Combine(directory, name)); }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // somebody is at it
        locks.ReleaseAndTidy(directory);
        return result;
    }

    private static PendingCommit EndTheLogs(IHostMedium medium, string hostPath, string directory, LogLocks locks)
    {
        var logs = new List<LogKeeper>();
        try
        {
            var identity = HostFile.IdentityAt(hostPath);
            var worst = PendingCommit.None;
            foreach (string name in medium.ListNames(directory, TransactionLogFormat.LogPrefix))
            {
                if (TransactionLog.Open(medium, Path.Combine(directory, name)) is not { } log) continue;
                var keeper = new LogKeeper(medium, hostPath, locks, log);
                logs.Add(keeper);
                if (log.Identity is { } meant && meant != identity && log.HasOtherUsers) continue;   // of a file that a run unit still has open, though another came to the path: that run unit ends it
                var found = keeper.CatchUp();
                if (found > worst) worst = found;
            }
            if (worst is not PendingCommit.None) return worst;
            bool hadNotes = TransactionNote.EndTheDead(medium, hostPath, id => logs.Exists(k => k.Log.HasDecided(id)));
            if (logs.Exists(k => k.Log.HasHadCreations) || (hadNotes && logs.Count > 0)) medium.SyncDirectory(directory);   // no note comes back without the log that answers it
            foreach (var keeper in logs)
                if (!keeper.Log.HasOtherUsers) keeper.LetGo();
            return PendingCommit.None;
        }
        finally
        {
            foreach (var keeper in logs)
            {
                keeper.Dispose();
                keeper.Log.Dispose();
            }
        }
    }

    /// <summary>A process that may not write beside the file: whether a decided COMMIT, or one it cannot judge, waits here.</summary>
    private static bool LooksUnfinished(IHostMedium medium, string directory)
    {
        try
        {
            foreach (string name in medium.ListNames(directory, TransactionLogFormat.LogPrefix))
            {
                using var log = TransactionLog.Open(medium, Path.Combine(directory, name), FileAccess.Read);
                if (log is { IsUnknown: true } || log?.Last is { IsNotCommitted: false } last && !(last.IsApplied && last.Boot is { } boot && boot == medium.BootId)) return true;
            }
            return false;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return true; }
    }
}
