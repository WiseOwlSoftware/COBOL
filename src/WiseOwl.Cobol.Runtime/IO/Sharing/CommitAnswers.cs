// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// Whether a COMMIT over several files was decided. The log of its FIRST file says so, by having the section of the transaction: the one sync of that section decides for all of them (§2023:9.1.18.1:
/// <i>"the changes to the records in those files are interdependent for that unit of work"</i>). Every other file asks there after a death (<see cref="Ask"/>), and the first one's log keeps the
/// answer until each of them has a copy of its own on the medium (<see cref="Settle"/>).
/// </summary>
internal static class CommitAnswers
{
    /// <summary>Whether transaction <paramref name="id"/> was committed, as the logs beside <paramref name="first"/> say. An answer is on the medium before it is given.
    /// <para>No lock is taken, so the logs are only looked at (<see cref="TransactionLogView"/>). The caller holds what the run unit of the COMMIT held of his own file, so that run unit has ended the
    /// COMMIT or is dead: its section is whole in the log, or never will be. Nobody removes an answer before the caller's file has it (<see cref="Settle"/>), and for that he would need what the caller
    /// holds. So a log in which the section is not says that the transaction was not committed, also when others add to that log at this moment.</para></summary>
    internal static CommitDecision Ask(IHostMedium medium, FirstParticipant first, TransactionId id)
    {
        try
        {
            string beside = Path.GetDirectoryName(first.Path)!;
            if (first.Directory is { } meant && HostFile.IdentityAt(beside) == meant)
            {
                string directory = SidecarLockFiles.LockDirectoryOf(first.Path);
                foreach (string name in medium.ListNames(directory, TransactionLogFormat.LogPrefix))
                {
                    using var log = TransactionLogView.LookAt(medium, Path.Combine(directory, name));
                    if (log is null) continue;
                    if (log.HasDecided(id)) return IsDurable(medium, log) ? CommitDecision.Committed : Unknown(first);
                    if (log.IsUnknown) return Unknown(first);
                }
                return CommitDecision.NotCommitted;
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        return Unknown(first);
    }

    /// <summary>Have what <paramref name="log"/> says on the medium. What the host has refused once must be written again, and that is for the holder of the lock. The caller may have a lock that the
    /// present holder waits for, so the lock is taken only when it is free.</summary>
    private static bool IsDurable(IHostMedium medium, TransactionLogView log)
    {
        try
        {
            log.MakeDurable();
            return true;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        using var locks = new LogLocks(medium);
        if (!locks.TakeIfFree(Path.GetDirectoryName(log.Path)!)) return false;
        using var held = TransactionLog.Open(medium, log.Path, locks);
        held?.Sync();
        return held is not null;
    }

    private static CommitDecision Unknown(FirstParticipant first)
    {
        LostRecords.ReportUndecidable(first.Path);
        return CommitDecision.Unknown;
    }

    /// <summary>Have <paramref name="other"/> keep the answers of <paramref name="log"/> itself, on the medium. False when it cannot be reached now: another program holds it, its volume is not there, or
    /// the host refuses it. What <paramref name="log"/> says is on the medium (<see cref="TransactionLog.SyncWhatIsInDoubt"/>).</summary>
    internal static bool Settle(IHostMedium medium, LogLocks locks, CommitParticipant other, TransactionLog log)
    {
        try
        {
            if (other.Directory is not { } meant || HostFile.IdentityAt(Path.GetDirectoryName(other.Path)!) != meant) return false;
            return other.IsStore ? DecidedTransactions.Note(other.Path, log.HasDecided) : SettleTheLogs(medium, locks, other.Path, log);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return false; }
    }

    /// <summary>A plain file that is another one's: what is not done in its logs is done, and is on the medium with its answers.</summary>
    private static bool SettleTheLogs(IHostMedium medium, LogLocks locks, string hostPath, TransactionLog decider)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(hostPath);
        if (!locks.Take(directory, makes: false)) return true;   // it has no log any more, so it needs no answer
        foreach (string name in medium.ListNames(directory, TransactionLogFormat.LogPrefix))
        {
            using var log = TransactionLog.Open(medium, Path.Combine(directory, name), locks);
            if (log is null || !log.Sections.IsAnothers) continue;
            using var keeper = new LogKeeper(medium, hostPath, locks, log);
            if (keeper.CatchUp(decider) is not PendingCommit.None) return false;
            log.Sync();
        }
        return true;
    }
}
