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
    /// <summary>Whether transaction <paramref name="id"/> was committed, as the logs beside <paramref name="first"/> say. An answer is on the medium before it is given. No lock is taken: the run unit of
    /// the COMMIT is dead, and nobody removes the answer while somebody may ask.</summary>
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
                    using var log = TransactionLog.Open(medium, Path.Combine(directory, name));
                    if (log is null) continue;
                    if (log.HasDecided(id))
                    {
                        log.Sync();
                        return CommitDecision.Committed;
                    }
                    if (log.IsUnknown) return Unknown(first);
                }
                return CommitDecision.NotCommitted;
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
        return Unknown(first);
    }

    private static CommitDecision Unknown(FirstParticipant first)
    {
        LostRecords.ReportUndecidable(first.Path);
        return CommitDecision.Unknown;
    }

    /// <summary>Have <paramref name="other"/> keep the answers of <paramref name="log"/> itself, on the medium. False when it cannot be reached now: another program holds it, its volume is not there, or
    /// the host refuses it.</summary>
    internal static bool Settle(IHostMedium medium, LogLocks locks, CommitParticipant other, TransactionLog log)
    {
        try
        {
            if (other.Directory is not { } meant || HostFile.IdentityAt(Path.GetDirectoryName(other.Path)!) != meant) return false;
            return other.IsStore ? DecidedTransactions.Note(other.Path, log.HasDecided) : SettleTheLogs(medium, locks, other.Path);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return false; }
    }

    /// <summary>A plain file that is another one's: what is not done in its logs is done, and is on the medium with its answers.</summary>
    private static bool SettleTheLogs(IHostMedium medium, LogLocks locks, string hostPath)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(hostPath);
        if (!locks.Take(directory, makes: false)) return true;   // it has no log any more, so it needs no answer
        foreach (string name in medium.ListNames(directory, TransactionLogFormat.LogPrefix))
        {
            using var log = TransactionLog.Open(medium, Path.Combine(directory, name));
            if (log is null || !log.Sections.Exists(s => s.First is not null)) continue;
            using var keeper = new LogKeeper(medium, hostPath, locks, log);
            if (keeper.CatchUp() is not PendingCommit.None) return false;
            log.Sync();
        }
        return true;
    }
}
