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
/// all file changes made since the previous commit or, if none, the beginning of the run unit are rolled back"</i>, which for a file with a log needs no more than to forget it; and a COMMIT that
/// was decided <i>"will remain in that state even in the event of subsequent abnormal termination"</i> (§2023:9.1.18.3), so its changes are brought into the file.
/// <para>What is found was written by a run unit that may have died before its sync, so it is made durable before it is acted on. The step can die at any point, and the next one goes on from there.</para>
/// </summary>
internal static class PendingCommits
{
    /// <summary>A WIRE VALUE: the file whose holder ends what dead run units left; every other one waits for it, or it would use a file that is half finished.</summary>
    private const string SettleName = "settle";

    /// <summary>What the name of a log begins with whose changes nobody can bring in: nobody reads it again.</summary>
    private const string OrphanPrefix = "orphan-";

    /// <summary>How long one waits for another: an entry step's length is that of the records it brings in.</summary>
    private static readonly TimeSpan LongestWait = TimeSpan.FromMinutes(1);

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
            var names = medium.ListNames(directory, "");
            if (names.Count == 0) medium.RetireDirectory(directory);   // its last user died before it could
            if (AllLive(medium, directory, names)) return PendingCommit.None;
            using var settle = TakeTheTurn(medium, directory);
            if (settle is null) return PendingCommit.Held;
            var worst = PendingCommit.None;
            foreach (string name in Find(medium, directory))
            {
                string path = Path.Combine(directory, name);
                if (name.StartsWith(TransactionLogFormat.LogPrefix, StringComparison.Ordinal)) worst = Worse(worst, SettleLog(medium, full, path));
                else DecideFile.Sweep(medium, path, (participant, _) => MayNeed(medium, participant, path));
            }
            RemoveLeftContent(medium, directory);
            medium.RetireName(Path.Combine(directory, SettleName));
            settle.Dispose();
            medium.RetireDirectory(directory);
            return worst;
        }
        catch (UnauthorizedAccessException) { return LooksUnfinished(medium, directory) ? CannotFinish(full) : PendingCommit.None; }
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return PendingCommit.Held; }
        catch (IOException) { return CannotFinish(full); }
    }

    private static PendingCommit Worse(PendingCommit one, PendingCommit other) => one > other ? one : other;

    private static PendingCommit CannotFinish(string hostPath)
    {
        LostRecords.ReportUnfinishable(hostPath);
        return PendingCommit.CannotBeFinished;
    }

    /// <summary>Whether something may have to be ended or cleared here: a log, a decide file, or the turn of one who died with it.</summary>
    private static bool IsOfATransaction(string name) =>
        name == SettleName || name.StartsWith(TransactionLogFormat.LogPrefix, StringComparison.Ordinal) || name.StartsWith(TransactionLogFormat.DecisionPrefix, StringComparison.Ordinal);

    /// <summary>Whether nothing among <paramref name="names"/> is to be ended: every log and decide file is held by a run unit that lives. Asked without the turn, for a reader asks at each of its
    /// fills. One who holds the turn also holds, for a moment, what it ends; its turn was there before that, so it is looked for afterwards.</summary>
    private static bool AllLive(IHostMedium medium, string directory, IReadOnlyList<string> names)
    {
        if (!names.Any(IsOfATransaction)) return !names.Any(n => n.StartsWith(TransactionLogFormat.NewContentPrefix, StringComparison.Ordinal));
        return !names.Contains(SettleName)
            && names.Where(IsOfATransaction).All(n => medium.ProbeHolder(Path.Combine(directory, n)) is HostFile.LockFileState.Live)
            && !File.Exists(Path.Combine(directory, SettleName));
    }

    /// <summary>Take over the log at <paramref name="path"/> if its owner is dead. Another program that only asks whether the owner lives refuses it for a moment, and the same question tells that
    /// from an owner who lives.</summary>
    private static HostFile.LockFileState TakeOver(IHostMedium medium, string path, out TransactionLog? log)
    {
        for (int attempt = 0; ; attempt++)
        {
            var state = TransactionLog.TakeOver(medium, path, out log);
            if (state is not HostFile.LockFileState.Live || medium.ProbeHolder(path) is HostFile.LockFileState.Live) return state;
            if (attempt == SidecarLockFiles.PublishAttempts) return HostFile.LockFileState.Unobservable;
            SidecarLockFiles.PauseBeforeRetry(attempt);
        }
    }

    /// <summary>The logs first, then the decide files, which the logs may let go of.</summary>
    private static List<string> Find(IHostMedium medium, string directory) =>
        [.. medium.ListNames(directory, TransactionLogFormat.LogPrefix), .. medium.ListNames(directory, TransactionLogFormat.DecisionPrefix)];

    /// <summary>Hold <see cref="SettleName"/>; null when another program has it for too long.</summary>
    private static FileStream? TakeTheTurn(IHostMedium medium, string directory)
    {
        string path = Path.Combine(directory, SettleName);
        for (var (started, attempt) = (Environment.TickCount64, 0); Environment.TickCount64 - started < LongestWait.TotalMilliseconds; attempt++)
        {
            SidecarLockFiles.PauseBeforeRetry(Math.Min(attempt, 6));
            switch (medium.TakeTransactionLog(path, out var turn))
            {
                case HostFile.LockFileState.Dead when medium.ProbeHolder(path) is HostFile.LockFileState.Live: return turn;
                case HostFile.LockFileState.Dead: turn!.Dispose(); break;   // its last holder had renamed it away
                case HostFile.LockFileState.Gone:
                    try { return medium.CreateTransactionLog(directory, SettleName); }
                    catch (IOException e) when (HostFaultClassifier.IsExistsRefusal(e)) { }
                    break;
                case HostFile.LockFileState.Unobservable: throw new UnauthorizedAccessException($"'{path}' is not to be had");
            }
        }
        return null;
    }

    // ── One log ───────────────────────────────────────────────────────────────────────────────────────────────────

    private static PendingCommit SettleLog(IHostMedium medium, string hostPath, string logPath)
    {
        switch (TakeOver(medium, logPath, out var log))
        {
            case HostFile.LockFileState.Unobservable: return CannotFinish(hostPath);
            case HostFile.LockFileState.Dead: break;
            default: return PendingCommit.None;   // its run unit lives, and the file has nothing of its transaction or all of it
        }
        bool isOver = false;
        try
        {
            var result = Settle(medium, hostPath, log!, out bool isOrphan);
            isOver = result is PendingCommit.None && !isOrphan;
            if (isOrphan)
            {
                string kept = Path.Combine(log!.Directory, OrphanPrefix + Path.GetFileName(logPath));
                medium.Rename(logPath, kept);
                LostRecords.ReportOrphan(hostPath, kept);
            }
            return result;
        }
        catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return PendingCommit.Held; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return CannotFinish(hostPath); }
        finally
        {
            if (isOver)
            {
                if (log!.Changes.Replaced?.NewContentName is { } content) FileChanges.RemoveNewContent(medium, Path.Combine(log.Directory, content));
                log.Remove();
            }
            else log!.Abandon();
        }
    }

    /// <summary>End the transaction of <paramref name="log"/>; <see cref="PendingCommit.None"/> when nobody needs the log any more.</summary>
    /// <param name="medium">The run unit's host medium.</param>
    /// <param name="hostPath">The physical file.</param>
    /// <param name="log">The log, which this process holds.</param>
    /// <param name="isOrphan">The file is not the one the changes were made to, so they are not in it, and the log is to be kept for the user.</param>
    private static PendingCommit Settle(IHostMedium medium, string hostPath, TransactionLog log, out bool isOrphan)
    {
        isOrphan = false;
        var changes = log.Changes;
        if (changes.IsUnknown) return CannotFinish(hostPath);
        if (changes.Header is null) return PendingCommit.None;
        string? decidePath = changes.Asked?.DecisionPath;
        if (changes.IsFinished)
        {
            if (decidePath is null) return PendingCommit.None;
            log.Sync();
            DecideFile.NoteSettled(medium, decidePath, hostPath);
            return PendingCommit.None;
        }
        bool isDecided = changes.Asked is not null;
        if (decidePath is not null)
            switch (DecideFile.Look(medium, decidePath))
            {
                case Store.CommitDecision.Unknown: return PendingCommit.CannotBeFinished;
                case var decision: isDecided = decision is Store.CommitDecision.Committed; break;
            }
        if (!isDecided)
        {
            if (changes.Created is { } created) CreatedFile.Remove(medium, hostPath, created.Identity);
        }
        else
        {
            log.Sync();
            if (BringIn(medium, hostPath, log) is var result && result is ApplyResult.Busy) return PendingCommit.Held;
            isOrphan = result is ApplyResult.LeftAlone;
        }
        if (decidePath is null && (!isDecided || !(changes.HasRewrites || changes.Replaced?.NewContentName is not null))) return PendingCommit.None;
        log.Finish();
        log.Sync();
        if (decidePath is not null) DecideFile.NoteSettled(medium, decidePath, hostPath);
        return PendingCommit.None;
    }

    /// <summary>Bring the changes of a decided COMMIT into the file they were made to. One that was removed or replaced since, by something that knows nothing of the transaction, is not touched.</summary>
    private static ApplyResult BringIn(IHostMedium medium, string hostPath, TransactionLog log)
    {
        var changes = log.Changes;
        if (changes.Removed is { } removed)
        {
            LoggedCommitPart.RemoveTheFile(medium, hostPath, removed.Identity);
            return ApplyResult.Done;
        }
        var meant = changes.Created is { } created ? created.Identity : changes.Header!.Identity;
        if (HostFile.IdentityAt(hostPath) is not { } there || (meant is not null && there != meant)) return ApplyResult.LeftAlone;
        if (changes.Replaced?.NewContentName is { } content)
        {
            string path = Path.Combine(log.Directory, content);
            if (!File.Exists(path)) return ApplyResult.LeftAlone;   // it is removed after the log says that the COMMIT is over
            using var alone = medium.OpenConnectorStream(hostPath, FileMode.Open, FileAccess.ReadWrite, FileShare.None, FileOptions.None);
            NewContentCommit.Apply(medium, path, alone);
            return ApplyResult.Done;
        }
        using var file = new PlainFileCommit(log, hostPath, medium.OpenAuxiliary(hostPath, FileMode.Open, FileAccess.ReadWrite), ownsData: true, isOwner: false);
        return file.Apply();
    }

    /// <summary>A process that may not write beside the file: whether a decided COMMIT, or one it cannot judge, waits here.</summary>
    private static bool LooksUnfinished(IHostMedium medium, string directory)
    {
        try
        {
            foreach (string name in medium.ListNames(directory, TransactionLogFormat.LogPrefix))
            {
                var state = TransactionLog.TakeOver(medium, Path.Combine(directory, name), out var log);
                if (state is HostFile.LockFileState.Unobservable) return true;
                if (log is null) continue;
                var changes = log.Changes;
                log.Abandon();
                if (changes.IsUnknown || changes is { Asked: not null, IsFinished: false }) return true;
            }
            return false;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return true; }
    }

    /// <summary>Remove new content that no log speaks of: the power failed before the log was on the medium. A log is made before the content and goes after it, so where there is content of a
    /// living transaction there is a log.</summary>
    private static void RemoveLeftContent(IHostMedium medium, string directory)
    {
        var left = medium.ListNames(directory, TransactionLogFormat.NewContentPrefix);
        if (left.Count == 0 || medium.ListNames(directory, TransactionLogFormat.LogPrefix).Count > 0) return;
        foreach (string name in left) FileChanges.RemoveNewContent(medium, Path.Combine(directory, name));
    }

    // ── The decide file of a dead run unit ────────────────────────────────────────────────────────────────────────

    /// <summary>Whether what is not in <paramref name="directory"/> is not there at all. The directory of a volume that is not mounted is empty or missing.</summary>
    private static bool IsReachable(string directory)
    {
        try { return Directory.EnumerateFileSystemEntries(directory).Any(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return false; }
    }

    /// <summary>Whether <paramref name="participant"/> may still ask the decide file at <paramref name="decidePath"/>; true when that cannot be told.</summary>
    private static bool MayNeed(IHostMedium medium, CommitParticipant participant, string decidePath)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(participant.Path);
        if (HostFile.IdentityAt(participant.Path) is null && !IsReachable(Path.GetDirectoryName(participant.Path)!)) return true;
        if (participant.IsStore) return true;                                          // its own entry step notes it
        foreach (string name in medium.ListNames(directory, TransactionLogFormat.LogPrefix))
        {
            var state = TransactionLog.TakeOver(medium, Path.Combine(directory, name), out var log);
            if (state is HostFile.LockFileState.Gone) continue;
            if (log is null) return true;
            var changes = log.Changes;
            log.Abandon();
            if (changes.IsUnknown || (changes.Asked?.DecisionPath is { } asked && HostFile.PhysicalFileComparer.Equals(asked, decidePath))) return true;
        }
        return false;
    }
}
