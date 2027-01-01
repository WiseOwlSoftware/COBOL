// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// What is done with the log of one physical file by whoever holds the lock of its directory: carry out its last COMMIT (<see cref="Finish"/>), carry out what somebody left who died, or what a
/// power failure took (<see cref="CatchUp"/>), bring everything to the medium so that the log may forget it (<see cref="Checkpoint"/>), and remove it (<see cref="LetGo"/>). Every COMMIT holds that
/// lock from its section to the end of the section's work, so a section whose work is not done has no owner who is still at it.
/// </summary>
internal sealed class LogKeeper : IDisposable
{
    /// <summary>More bytes of others than this between two COMMITs are not copied into the log: they are brought to the medium instead.</summary>
    internal const int LongestBefore = 1024 * 1024;

    private readonly IHostMedium _medium;
    private readonly LogLocks _locks;
    private readonly string _hostPath, _directory;
    private readonly FileStream? _borrowed;
    private PlainFile? _file;

    /// <param name="medium">The run unit's host medium.</param>
    /// <param name="hostPath">The physical file's absolute path.</param>
    /// <param name="locks">The locks that the caller holds, that of the file's directory among them.</param>
    /// <param name="log">The log, which stays the caller's.</param>
    /// <param name="borrowed">A handle of the run unit on the file that reads and writes, which stays its connector's; null: one is opened when it is needed.</param>
    internal LogKeeper(IHostMedium medium, string hostPath, LogLocks locks, TransactionLog log, FileStream? borrowed = null)
    {
        (_medium, _hostPath, _locks, Log, _borrowed) = (medium, hostPath, locks, log, borrowed);
        _directory = Path.GetDirectoryName(hostPath)!;
        log.HeldBy(locks);
    }

    internal TransactionLog Log { get; }

    /// <summary>The physical file, which is a plain one.</summary>
    internal PlainFile File => _file ??= _borrowed is { } own ? new(_hostPath, own, isBorrowed: true) : new(_hostPath, _medium.OpenAuxiliary(_hostPath, FileMode.Open, FileAccess.ReadWrite), isBorrowed: false);

    /// <summary>The changes of a COMMIT are not in the file, because another program has changed what they were made to.</summary>
    internal bool HasLeftAlone { get; private set; }

    /// <summary>Whether a COMMIT since the last checkpoint has changed records of the file, so that a sync of the file is owed.</summary>
    private bool HasRecords => Log.Sections.HasRecords;

    /// <summary>Whether the log is of the file that the caller means: the one he has open, or the one at the path.</summary>
    private bool IsOfTheFile => Log.Identity is not { } meant || (_borrowed is { } own ? HostFile.IdentityOf(own.SafeFileHandle) : HostFile.IdentityAt(_hostPath)) == meant;

    /// <summary>Whether what the COMMIT wrote is still there for every program: the machine has not been started since. A machine that shares the volume with others does not know when another one was, so
    /// there a living user of the log answers.</summary>
    private bool IsOfThisStart(LogSection section) =>
        section.Boot is { } boot && (boot == _medium.BootId || (_medium.IsKeptByAnotherMachine(_directory) && Log.HasOtherUsers));

    /// <summary>Whether a COMMIT must be brought to the medium before it ends: nobody could tell later whether the machine has failed since.</summary>
    internal static bool MustCheckpointAtOnce(IHostMedium medium, string hostPath) => medium.BootId is null || medium.IsKeptByAnotherMachine(Path.GetDirectoryName(hostPath)!);

    // ── Carrying out ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Carry out what is not done in the log, before anything is added to it and before the file is used: after a kill the last COMMIT, after a power failure every one since the last checkpoint.
    /// What is found was perhaps never synced, so it is, before it is acted on. <paramref name="decider"/>: the log of another file that the caller holds, which may have decided the last COMMIT; what
    /// it says is on the medium.</summary>
    internal PendingCommit CatchUp(TransactionLog? decider = null)
    {
        Log.Refresh();
        if (Log.IsUnknown) return PendingCommit.CannotBeFinished;
        Log.CutTheTornEnd();
        if (Log.Last is not { } last) return PendingCommit.None;
        if (last.IsApplied && IsOfThisStart(last))
        {
            if (last.IsRedo) Checkpoint();
            return PendingCommit.None;
        }
        Log.Sync();
        if (last is { First: { } first, IsCommitted: false, IsNotCommitted: false })
            switch (decider?.HasDecided(last.Id) is true ? Store.CommitDecision.Committed : CommitAnswers.Ask(_medium, first, last.Id))
            {
                case Store.CommitDecision.Unknown: return PendingCommit.CannotBeFinished;
                case Store.CommitDecision.Committed: Log.Append(TransactionLogFormat.Unit.Committed); break;
                default: Log.Append(TransactionLogFormat.Unit.NotCommitted); break;
            }
        if (!IsOfTheFile) return ForgetTheFile(last, decider);
        if (IsOfThisStart(last))
        {
            if (last.IsNotCommitted) Log.Append(TransactionLogFormat.Unit.Applied);
            else if (Finish(last, isFirst: false) is ApplyResult.Busy) return PendingCommit.Held;
            if (last.IsRedo) Checkpoint();
            return PendingCommit.None;
        }
        if (last.IsNotCommitted)
        {
            if (Log.Sections.Count == 1)
            {
                Log.NoteCheckpoint(Log.Base);
                return PendingCommit.None;
            }
            Log.Append(TransactionLogFormat.Unit.Applied);
        }
        bool isDoneByLooking = IsDoneByLooking(last);
        if (isDoneByLooking && Finish(last, isFirst: false) is ApplyResult.Busy) return PendingCommit.Held;
        // The file whose link was removed has the records of the COMMITs before that.
        if ((!isDoneByLooking || last.Changes is { Removed.Link: not null, IsFileGone: false }) && HasRecords && PowerFailureRedo.Run(_medium, _hostPath, Log, File) is ApplyResult.Busy)
            return PendingCommit.Held;
        Checkpoint();
        return PendingCommit.None;
    }

    /// <summary>Whether the COMMIT removed the file or replaced its content and did not come to an end: what is to be done is seen in the file itself.</summary>
    private bool IsDoneByLooking(LogSection section) =>
        !section.IsNotCommitted && (section.Changes.Removed is not null || (section.Mark is not null && !PlainFileCommit.IsTheOldContentCut(section, File)));

    /// <summary>The file that the log is of is not at the path any more. A removal that the COMMIT owed is done. Anything else goes into the file by another name that it has (a hard link), where one is
    /// found; where none is, it was done to a file that is gone, and the user is told where it is kept.</summary>
    private PendingCommit ForgetTheFile(LogSection last, TransactionLog? decider)
    {
        if (last is { Changes: { Removed: not null, NewFile: not null } or { Removed.Link: not null }, IsNotCommitted: false }) Finish(last, isFirst: false);
        if (last is not { Changes.Removed: not null, IsNotCommitted: false } && HostFile.AnotherNameOf(_hostPath, Log.Identity!.Value) is { } name)
        {
            using var there = new LogKeeper(_medium, name, _locks, Log);
            var found = there.CatchUp(decider);
            HasLeftAlone = there.HasLeftAlone;
            if (found is PendingCommit.None && Log.Sections.Count > 0) there.Checkpoint();   // the next one who comes to this path does not have the file
            return found;
        }
        if (last is not { Changes.Removed: not null, IsNotCommitted: false } && Log.Sections.HasChanges)
        {
            HasLeftAlone = true;
            LostRecords.ReportOrphan(_hostPath, Log.KeepACopy());
        }
        Checkpoint();
        return PendingCommit.None;
    }

    /// <summary>Carry out <paramref name="section"/>, the last COMMIT of the log. Throws what the host refuses, and when the log does not have it any more: only what is in the log can be carried out again
    /// after a death. <paramref name="isFirst"/>: its owner does it, for the first time (<see cref="PlainFileCommit.Apply"/>).</summary>
    internal ApplyResult Finish(LogSection section, bool isFirst)
    {
        RequireTheSection(section);
        var changes = section.Changes;
        var result = ApplyResult.Done;
        if (changes is { Removed: { } replaced, NewFile: { } newFile })
        {
            if (!BringTheNewFile(newFile, replaced.Identity)) result = ApplyResult.LeftAlone;
        }
        else if (changes.Removed is { } removed) Remove(removed, changes.IsFileGone);
        else if (changes.Form is not null)
            using (File.HoldTheEnd())
            {
                result = new PlainFileCommit(Log, File, machineHasFailed: !IsOfThisStart(section)).Apply(isFirst);
                if (result is ApplyResult.Done && section.Mark is not null) ReplacementNote.Tell(_medium, ReplacementNote.PathOf(Path.GetDirectoryName(Log.Path)!, section.Id));
            }
        if (result is ApplyResult.Busy) return result;
        if (result is ApplyResult.LeftAlone)
        {
            HasLeftAlone = true;
            if (_borrowed is null) LostRecords.ReportOrphan(_hostPath, changes.NewFile is { } left ? KeepTheNewFile(left) : Log.KeepACopy());
        }
        RequireTheSection(section);   // what was put into the file was read from it
        Log.Append(TransactionLogFormat.Unit.Applied);
        return result;
    }

    /// <summary>Give the new file the path of the one it replaces, in one step that can be done again: it is there already, or the old one is, or none. False for a file that is neither: another program
    /// made it, and it stays.</summary>
    private bool BringTheNewFile(LoggedNewFile newFile, PhysicalFileIdentity? old)
    {
        var there = HostFile.IdentityAt(_hostPath);
        if (there is not null && there == newFile.Identity) return true;
        string waits = PathOf(newFile);
        if (!System.IO.File.Exists(waits) || (there is not null && old is not null && there != old)) return false;
        _medium.MoveFile(waits, _hostPath);
        return true;
    }

    private string PathOf(LoggedNewFile newFile) => Path.Combine(Path.GetDirectoryName(Log.Path)!, newFile.Name);

    /// <summary>The new file could not take its place: give it a name that nobody removes, for the user, and say where it is. Without it there is the log.</summary>
    private string KeepTheNewFile(LoggedNewFile newFile)
    {
        string waits = PathOf(newFile), kept = Path.Combine(Path.GetDirectoryName(Log.Path)!, TransactionLogFormat.OrphanPrefix + Guid.NewGuid().ToString("N"));
        if (!System.IO.File.Exists(waits)) return Log.KeepACopy();
        _medium.MoveFile(waits, kept);
        return kept;
    }

    private void RequireTheSection(LogSection section)
    {
        if (!Log.Has(section)) throw new IOException($"'{Log.Path}' does not have the COMMIT any more that is to be carried out: another program has changed it");
    }

    /// <summary>Remove the file, or the symbolic link by which the DELETE FILE came to it. What another program has put at the path since stays.</summary>
    private void Remove(LoggedFile removed, bool isFileGone)
    {
        if (removed.Link is { } link && HostLinks.IsThere(link.Path, link.Identity)) _medium.DeleteFile(link.Path);
        if (isFileGone && HostFile.IdentityAt(_hostPath) is { } there && (removed.Identity is null || there == removed.Identity)) _medium.DeleteFile(_hostPath);
    }

    // ── Forgetting ────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Bring everything that the log's COMMITs did to the medium, and note that: nothing of it is ever done again. False when the log must stay all the same, because another file of one of them
    /// still needs its answer. <paramref name="hasTheFileChanged"/>: somebody has cut the file or written it anew since, so its length counts, and not what the log says of it.</summary>
    internal bool Checkpoint(bool hasTheFileChanged = false)
    {
        var unsettled = Unsettled();
        var done = Log.Last is { IsNotCommitted: false } last ? last.Changes : null;
        bool isRemoved = done is { IsFileGone: true };
        if (isRemoved) _medium.SyncDirectory(_directory);
        if (done?.Removed?.Link is { } link) _medium.SyncDirectory(Path.GetDirectoryName(link.Path)!);
        if (done?.NewFile is not null) _medium.SyncDirectory(Path.GetDirectoryName(Log.Path)!);   // behind the other: it must not forget the file before that one has it
        if (isRemoved || !IsOfTheFile) NoteTheCheckpoint(0, unsettled);
        else if (HasRecords || hasTheFileChanged)
            using (File.HoldTheEnd())
            {
                // What the log says of the file from now on begins where a record does.
                bool isWhole = true;
                try { File.CutTheUnfinishedRecord(hasTheFileChanged ? null : KnownEndOfARecord(), Log.Sections.Form, Log); }
                catch (TornRecordException) { isWhole = false; }   // it is damaged: the READ that comes there says so, and whoever adds records behind the known end finds it again
                File.Sync(Log);
                NoteTheCheckpoint(isWhole ? File.Length : hasTheFileChanged ? 0 : KnownEnd(), unsettled);
            }
        else if (unsettled.Count == 0 || Log.Last is not { IsRedo: true, IsApplied: true }) NoteTheCheckpoint(KnownEnd(), unsettled);
        return unsettled.Count == 0;
    }

    /// <summary>With <paramref name="unsettled"/> files the note is a section without changes that stands for everything before it: it names them, and the log keeps its answers.</summary>
    private void NoteTheCheckpoint(long length, List<CommitParticipant> unsettled)
    {
        if (unsettled.Count == 0)
        {
            Log.NoteCheckpoint(length);
            return;
        }
        using var none = new ChangeBuffer(_medium, _hostPath);
        Log.AppendSection(LogSection.RedoId, _medium.BootId, none.Changes, (0, []), new(length, 0, new byte[LoggedSpace.RandomBytes], []), first: null, unsettled);
        Log.Append(TransactionLogFormat.Unit.Applied);
    }

    /// <summary>The log says of several files that their COMMIT was decided, and forgets it only when each of them has its own copy of the answer on the medium. Those that have not, because they cannot
    /// be reached now.</summary>
    private List<CommitParticipant> Unsettled()
    {
        CommitParticipant[] others = [.. Log.Sections.Others];
        if (others.Length > 0) Log.SyncWhatIsInDoubt();
        return [.. others.Where(o => !CommitAnswers.Settle(_medium, _locks, o, Log))];
    }

    /// <summary>The log has become long: everything goes to the medium, and the log begins again. The notes that it answers go for good before the answer does. What a file must still be told that
    /// cannot be reached goes to a log of its own beside this one, which nobody adds to: the file, or the directory it is in, may be gone for good.</summary>
    internal void BeginAnew()
    {
        if (Log.IsOwedByAnother || (!Checkpoint() && !KeepsTheAnswers())) return;
        if (Log.HasHadCreations) TransactionNote.RemoveTheAnswered(_medium, _hostPath, Log.HasDecided);
        Log.Empty();
    }

    private bool KeepsTheAnswers()
    {
        CommitParticipant[] unsettled = [.. Log.Sections.Others];
        using var kept = Log.CreateForAnswers(_locks);
        try
        {
            using var none = new ChangeBuffer(_medium, _hostPath);
            kept.Begin(identity: null, durable: 0);
            foreach (var id in Log.DecidedForOthers) kept.AppendSection(id, _medium.BootId, none.Changes, (0, []), space: null, first: null, unsettled);
            kept.Append(TransactionLogFormat.Unit.Applied);
            kept.Sync();
            kept.SyncNames();
            return true;
        }
        catch (IOException)
        {
            kept.Remove();   // the long log goes on
            return false;
        }
    }

    /// <summary>Nobody has the file open for its next COMMIT: bring everything to the medium and remove the log.</summary>
    internal void LetGo()
    {
        if (Log.Sections.Count > 0 && !Checkpoint()) return;
        if (Log.HasHadSections) Log.Sync();   // a log that came back without its last checkpoint would do old COMMITs again over later changes
        Log.Remove();
    }

    // ── Its next section ──────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether somebody has cut the file or written it anew since the last COMMIT: what the log holds must not be done again. The end of the file is held.</summary>
    internal bool IsFileOlderThanTheLog()
    {
        if (File.Length < KnownEnd()) return true;
        if (Log.Sections.LastPlaced is not { } last) return false;
        Span<byte> there = stackalloc byte[1];
        return File.ReadAt(last.Space!.End - 1, there) == 0 || there[0] != PlainFileCommit.LastByteOf(Log, last);
    }

    /// <summary>The end of what the medium or the log holds of the file: what stands behind it, others have appended since.</summary>
    internal long KnownEnd() => Log.Sections.KnownEnd;

    /// <summary>The same where a record ends there; null when the log does not show that the file has one. Then nothing tells a few bytes of something else from the beginning of a record.</summary>
    internal long? KnownEndOfARecord() => Log.HasBegun && KnownEnd() is > 0 and var known ? known : null;

    /// <inheritdoc/>
    public void Dispose()
    {
        _file?.Dispose();
        _file = null;
    }
}
