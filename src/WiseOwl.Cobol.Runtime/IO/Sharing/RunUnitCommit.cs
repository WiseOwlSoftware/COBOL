// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>Where a <see cref="RunUnitCommit"/> stands.</summary>
internal enum CommitProgress
{
    /// <summary>Refused before its decision: no file is changed, and the transaction stands, for a ROLLBACK or another COMMIT.</summary>
    Refused,

    /// <summary>The medium has acknowledged neither the decision nor its withdrawal, so nobody can say whether the COMMIT is decided. Nothing may be done to its files until
    /// <see cref="RunUnitCommit.Continue"/> has had an answer.</summary>
    Unknown,

    /// <summary>Decided, and not yet carried out in every file. It is never taken back; <see cref="RunUnitCommit.Continue"/> tries again.</summary>
    Owed,

    /// <summary>Decided, and in every file.</summary>
    Committed,
}

/// <summary>One file of a <see cref="RunUnitCommit"/>.</summary>
/// <param name="hostPath">The physical file's absolute path.</param>
internal abstract class CommitPart(string hostPath)
{
    internal string HostPath { get; } = hostPath;

    /// <summary>The changes are in the file.</summary>
    internal bool IsFinished { get; private protected set; }

    /// <summary>A store's own COMMIT was refused in a way that only a ROLLBACK can follow: the medium may hold it.</summary>
    internal bool MustBeRolledBack { get; private protected set; }

    /// <summary>Another program has changed what the changes were made to, so the file was left as it is, though the COMMIT was decided.</summary>
    internal bool IsLeftAlone { get; private protected set; }

    /// <summary>The COMMIT was decided, and its log does not have it any more before it was carried out: another program has changed or removed the log. The changes can never be brought into the
    /// file.</summary>
    internal bool IsLost { get; private protected set; }

    internal abstract CommitParticipant Participant { get; }

    /// <summary>Make everything this file needs durable, for a COMMIT that the log of another file decides. Throws <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> where the host
    /// refuses.</summary>
    internal abstract void Prepare(TransactionId id, FirstParticipant first);

    /// <summary>The COMMIT is decided: bring the changes into the file. Can be called again after a refusal, which it throws.</summary>
    internal abstract void Finish();

    /// <summary>The transaction is not committed: take its changes back. The run unit has no handle on a file that the transaction created. Throws what the host refuses, and can be called
    /// again.</summary>
    internal abstract void RollBack();
}

/// <summary>A file whose changes are in a log.</summary>
/// <param name="medium">The run unit's host medium.</param>
/// <param name="changes">The changes.</param>
/// <param name="handle">A handle of the run unit on the file that reads and writes; null when it has none. It stays its connector's.</param>
/// <param name="releaseHandles">Gives back every handle of the run unit on the file, which is to be removed.</param>
/// <param name="commitNewFile">Commits the run unit's transaction on the store in the new file (<see cref="LoggedChanges.NewFile"/>), which nobody else can see; null when there is nothing to commit.</param>
internal sealed class LoggedCommitPart(IHostMedium medium, FileChanges changes, Func<FileStream?> handle, Action releaseHandles, Func<CommitOutcome>? commitNewFile = null) : CommitPart(changes.HostPath)
{
    /// <summary>What the COMMIT holds of the file, from <see cref="Enter"/> to <see cref="LetGo"/>.</summary>
    private LogKeeper? _keeper;
    private PlainFile.EndHold? _end;

    private TransactionLog.Place _place;
    private LogSection? _section;
    private PhysicalFileIdentity? _identity;
    private TransactionId _id;
    private bool _hasSection, _isTried, _wasKept;

    private LoggedChanges Changes => changes.Changes;

    /// <summary>The COMMIT changes the content of a sequential file. Of one that it removes, written before or not, the content is of no account.</summary>
    private bool IsPlain => Changes.Form is not null && Changes.Removed is null;

    private TransactionLog Log => _keeper!.Log;

    internal override CommitParticipant Participant => CommitParticipant.At(isStore: false, HostPath);

    /// <summary>The directory whose lock the COMMIT holds for this file.</summary>
    internal string Directory { get; } = SidecarLockFiles.LockDirectoryOf(changes.HostPath);

    /// <summary>The identity that the file had when the COMMIT came to it; null when there was none.</summary>
    internal PhysicalFileIdentity? Identity => _identity;

    /// <summary>The lock of the directory is held: take the log, and finish what somebody has left in it. <paramref name="again"/>: the COMMIT is decided and was refused, and this finishes it.</summary>
    internal void Enter(LogLocks locks, RunUnitLogs logs, bool again = false)
    {
        var own = Changes.Removed is null && IsPlain && handle() is { CanRead: true, CanWrite: true } open ? open : null;
        if (!again) _identity = Changes.Removed is { } removed ? removed.Identity : own is not null ? HostFile.IdentityOf(own.SafeFileHandle) : HostFile.IdentityAt(HostPath);
        var log = logs.Of(HostPath, _identity, locks, out _wasKept);
        _keeper = new(medium, HostPath, locks, log, own);
        if (again && Changes.Removed is not null) GiveTheHandlesBack();
        if (_keeper.CatchUp() is not PendingCommit.None) throw PendingCommits.Unfinished(HostPath);
        if (again)
        {
            // Another program may have carried it out, and added to the log since. But that the COMMIT was decided the log must say: who finds nothing there has not finished anything.
            IsLost = !log.HasDecided(_id);
            Conclude();
            return;
        }
        if (log.Length > LongestLog) _keeper.BeginAnew();
    }

    /// <summary>Every log of the COMMIT is taken: hold the end of the file, and see that the medium has what the section will rest on.</summary>
    internal void TakeTheEnd()
    {
        var (keeper, log) = (_keeper!, _keeper!.Log);
        if (IsPlain)
        {
            _end = keeper.File.HoldTheEnd();
            try { keeper.File.CutTheUnfinishedRecord(log.HasBegun ? keeper.KnownEnd() : 0, Changes.Form!.Value, log); }
            catch (TornRecordException) when (Changes.AppendedCount == 0 || Changes.Replaced is { Length: > 0 }) { }   // no record goes behind the damage
        }
        changes.DropTheRewritesOfReplacedContent();
        if (!log.HasBegun)
        {
            if (IsPlain) keeper.File.Sync(null);
            log.Begin(_identity, IsPlain ? keeper.File.Length : 0);
        }
        else if (IsPlain && keeper.IsFileOlderThanTheLog()) keeper.Checkpoint(hasTheFileChanged: true);
        else if (IsPlain && (Changes.HasRewrites ? changes.AdmitsAnotherWriter || !_wasKept : Changes.Replaced is { Length: > 0 }))
            keeper.File.Sync(log);   // what is there may be what others wrote; and after a power failure nobody may find the end of the file before the place of the mark, for what he adds is cut off then
        if (Changes.Created is not null) medium.SyncDirectory(Path.GetDirectoryName(HostPath)!);
        if (Changes.NewFile is not null) BringTheNewFileToTheMedium();
        if (!log.HasHadSections) log.SyncNames();
        else if (Changes.NewFile is not null) medium.SyncDirectory(Directory);
    }

    /// <summary>The new file is complete and durable before the COMMIT is decided, and its name is too, which leaves nothing to do but give it the other path.</summary>
    private void BringTheNewFileToTheMedium()
    {
        var outcome = commitNewFile?.Invoke() ?? CommitOutcome.Committed;
        MustBeRolledBack = outcome is CommitOutcome.Unacknowledged;
        if (outcome is not CommitOutcome.Committed) throw new IOException($"the medium refused the new content of '{HostPath}'");
    }

    /// <summary>A log longer than this is begun anew.</summary>
    private const long LongestLog = 16 * 1024 * 1024;

    /// <inheritdoc/>
    internal override void Prepare(TransactionId id, FirstParticipant first) => Write(id, first, []);

    /// <summary>The section of the first file: its sync is the decision for all.</summary>
    internal void Decide(TransactionId id, IReadOnlyList<CommitParticipant> others) => Write(id, null, others);

    private void Write(TransactionId id, FirstParticipant? first, IReadOnlyList<CommitParticipant> others)
    {
        var before = (Offset: 0L, Bytes: Array.Empty<byte>());
        LoggedSpace? space = null;
        OldContentMark? mark = null;
        IEnumerable<(byte[], IReadOnlyList<int>)> ahead = [];
        if (IsPlain && Changes.Replaced is { Length: > 0 and var old } && _keeper!.File.Length is > 0 and var length)
        {
            // What came behind the old content since the OPEN is of other programs, and goes ahead of the transaction's records: from here on it is the COMMIT's to keep.
            mark = OldContentMark.Behind(length);
            (ahead, _aheadLength) = Ahead(Math.Min(old, length), length);
            space = PlainFileCommit.SpaceAtTheStart(_aheadLength + Changes.AppendedLength);
        }
        else if (IsPlain)
        {
            before.Offset = _keeper!.KnownEnd();
            long theirs = _keeper.File.Length - before.Offset;
            if (theirs > LogKeeper.LongestBefore)
            {
                _keeper.Checkpoint();
                theirs = 0;
            }
            if (theirs > 0)
            {
                before.Bytes = new byte[theirs];
                if (_keeper.File.ReadAt(before.Offset, before.Bytes) < theirs) throw new EndOfStreamException("a file became shorter while its end was held");
            }
            if (Changes.AppendedCount > 0) space = PlainFileCommit.Measure(_keeper.File, Changes, Changes.AppendedLength);
        }
        _id = id;
        _place = Log.End;
        _hasSection = true;
        _section = Log.AppendSection(id, medium.BootId, Changes, before, space, first, others, mark, ahead);
        Log.Sync();
    }

    /// <summary>How many bytes of other programs the COMMIT puts before the transaction's records.</summary>
    private long _aheadLength;

    /// <summary>The records between <paramref name="from"/> and <paramref name="to"/> of the file, in pieces, and how many bytes they are. What ended an unfinished record of the old content is no part of
    /// them; what ends their own last one before the transaction's first is.</summary>
    private (IEnumerable<(byte[], IReadOnlyList<int>)> Pieces, long Length) Ahead(long from, long to)
    {
        var file = _keeper!.File;
        if (from == to) return ([], 0);
        byte[] lead = PlainFileCommit.LeadBehind(file, Changes, from), there = new byte[lead.Length];
        if (lead.Length <= to - from && file.ReadAt(from, there) == there.Length && there.AsSpan().SequenceEqual(lead)) from += lead.Length;
        if (from == to) return ([], 0);
        byte[] end = Changes.AppendedCount == 0 ? [] : PlainFileCommit.LeadBehind(file, Changes, to);
        return (Pieces(), to - from + end.Length);

        IEnumerable<(byte[], IReadOnlyList<int>)> Pieces()
        {
            int most = LoggedChanges.LargestPiece;
            for (long at = from; at < to;)
            {
                byte[] piece = new byte[(int)Math.Min(to - at, most)];
                if (file.ReadAt(at, piece) < piece.Length) throw new EndOfStreamException("a file became shorter while its end was held");
                var lengths = Changes.Form!.Value.Split(piece).Select(static r => r.Length).ToList();
                if (at + piece.Length < to)   // the last one may be a part of a record
                {
                    if (lengths.Count == 1)
                    {
                        most = checked(2 * most);
                        continue;
                    }
                    piece = piece[..^lengths[^1]];
                    lengths.RemoveAt(lengths.Count - 1);
                }
                yield return (piece, lengths);
                at += piece.Length;
            }
            if (end.Length > 0) yield return (end, [end.Length]);
        }
    }

    /// <summary>The COMMIT is not decided: take the section of the first file back. Throws where the host refuses, and nobody can then say whether it is decided.</summary>
    internal void TakeTheDecisionBack()
    {
        if (_hasSection) Log.CutBackTo(_place);
        _hasSection = false;
    }

    /// <summary>The COMMIT is not decided, and the first file's log does not say otherwise any more: note it here. What is missing of this, the next one who comes to the log adds.</summary>
    internal void NoteNotCommitted()
    {
        if (!_hasSection) return;
        _hasSection = false;
        try
        {
            if (Log.Last is not { } last || !ReferenceEquals(last, _section)) return;
            Log.Append(TransactionLogFormat.Unit.NotCommitted);
            Log.Append(TransactionLogFormat.Unit.Applied);
        }
        catch (IOException) { }
    }

    /// <summary>The COMMIT is decided, and <see cref="Finish"/> follows, perhaps beside that of other files: what touches more than this file is done here.</summary>
    internal void GiveTheHandlesBack()
    {
        if (Changes.Removed is null) return;
        releaseHandles();
        changes.LetGo();
    }

    /// <inheritdoc/>
    internal override void Finish()
    {
        if (_section is { First: not null, IsCommitted: false }) Log.Append(TransactionLogFormat.Unit.Committed);
        bool isFirst = !_isTried;
        _isTried = true;
        try
        {
            if (_keeper!.Finish(_section!, isFirst) is ApplyResult.Busy) throw new IOException($"another program keeps a record of '{HostPath}'");
            Conclude();
        }
        finally { ReleaseTheEnd(); }   // refused too: whoever finishes it asks for the end again
    }

    private void Conclude()
    {
        Log.OweNoMore();
        IsLeftAlone = _keeper!.HasLeftAlone;
        if ((Log.Last is { } last && last.Id == _section?.Id ? last : _section)?.Space is { } space) changes.NoteApplied(space.Offset + space.Lead.Length + _aheadLength);
        IsFinished = true;
        if (Changes.Created is null) changes.RemoveTheNote();   // that of a creation stays as long as the log
    }

    /// <summary>Every file has its changes: what must not wait for a later checkpoint is brought to the medium. What the host refuses here stays in the log.</summary>
    internal void BringAtOnce()
    {
        if (_keeper is null) return;
        if (Log.Last is { } own && own.Id == _id) own.AreItsStoresSettled = true;   // of an earlier one each store is asked, once
        if (IsLeftAlone || IsLost || Log.Last is not { } last || !(last.IsBroughtAtOnce || LogKeeper.MustCheckpointAtOnce(medium, HostPath))) return;
        try { _keeper.Checkpoint(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
    }

    private void ReleaseTheEnd()
    {
        _end?.Dispose();
        _end = null;
    }

    /// <summary>Give back what is held of the file. The log stays the run unit's, and keeps its answer while the COMMIT is decided and not carried out (<paramref name="isOwed"/>).</summary>
    internal void LetGo(bool isOwed)
    {
        if (isOwed && !IsFinished && _keeper is not null) Log.Owe();
        ReleaseTheEnd();
        _keeper?.Dispose();
        _keeper = null;
    }

    /// <inheritdoc/>
    internal override void RollBack()
    {
        changes.LetGo();
        changes.DropTheNewFile();
        if (Changes.Created is { } created) CreatedFile.Remove(medium, HostPath, created.Identity);
        changes.RemoveTheNote();
        IsFinished = true;
    }
}

/// <summary>The creation of a relative or indexed file by the transaction, which its store's part of a COMMIT or ROLLBACK is the whole of: the store says whether its content was committed
/// (<see cref="PagedFile.HasNoRecords"/>), so the creation needs no log and no decision of its own.</summary>
/// <param name="medium">The run unit's host medium.</param>
/// <param name="changes">What the transaction did to the file: it created it.</param>
/// <param name="releaseHandles">Gives back every handle of the run unit on the file, which is to be removed.</param>
internal sealed class StoreCreation(IHostMedium medium, FileChanges changes, Action releaseHandles)
{
    /// <summary>The name of the file is on the medium before its content is committed.</summary>
    internal void MakeDurable() => medium.SyncDirectory(Path.GetDirectoryName(changes.HostPath)!);

    /// <summary>The file stays.</summary>
    internal void IsCommitted() => changes.RemoveTheNote();

    /// <summary>The store has been rolled back: the file goes, unless it is somebody's now.</summary>
    internal void TakeBack()
    {
        releaseHandles();
        if (changes.Changes.Created is { } created) CreatedFile.Remove(medium, changes.HostPath, created.Identity);
        changes.RemoveTheNote();
    }
}

/// <summary>A relative or indexed file, whose transaction is in its own pages.</summary>
/// <param name="hostPath">The physical file's absolute path.</param>
/// <param name="commitAlone">Commits the run unit's transaction on it, which no other file is in: the store's own COMMIT.</param>
/// <param name="prepare">Prepares the transaction for a COMMIT over several files.</param>
/// <param name="commit">Commits the prepared transaction, durably.</param>
/// <param name="rollBack">Takes the transaction back.</param>
/// <param name="creation">The creation of the file, when the transaction created it; it is committed and taken back with the store.</param>
internal sealed class StoreCommitPart(string hostPath, Func<CommitOutcome> commitAlone, Func<PreparedCommit, StoreStatus> prepare, Func<StoreStatus> commit, Func<StoreStatus> rollBack,
    StoreCreation? creation = null)
    : CommitPart(hostPath)
{
    internal override CommitParticipant Participant => CommitParticipant.At(isStore: true, HostPath);

    /// <summary>The COMMIT has no other file: the store decides.</summary>
    internal void CommitAlone()
    {
        creation?.MakeDurable();
        var outcome = commitAlone();
        MustBeRolledBack = outcome is CommitOutcome.Unacknowledged;
        if (outcome is not CommitOutcome.Committed) Require(StoreStatus.PermanentError);
        creation?.IsCommitted();
        IsFinished = true;
    }

    /// <inheritdoc/>
    internal override void Prepare(TransactionId id, FirstParticipant first)
    {
        creation?.MakeDurable();
        Require(prepare(new(id, first)));
    }

    /// <inheritdoc/>
    internal override void Finish()
    {
        Require(commit());
        creation?.IsCommitted();
        IsFinished = true;
    }

    /// <inheritdoc/>
    internal override void RollBack()
    {
        Require(rollBack());
        creation?.TakeBack();
        IsFinished = true;
    }

    private void Require(StoreStatus status)
    {
        if (status != StoreStatus.Ok) throw new IOException($"the medium refused a step of the COMMIT or ROLLBACK of '{HostPath}'");
    }
}

/// <summary>
/// A COMMIT over the files of one transaction (§2023:14.9.7.4 GR3), all of them or none (§2023:9.1.18.1: <i>"the changes to the records in those files are interdependent for that unit of work"</i>).
/// Its steps are kept apart: every file but the first is PREPARED, so that the medium has all that is needed to finish without this run unit; the sync of the first file's section DECIDES; then each
/// file is FINISHED. Before the decision no file is touched and a refusal takes all back; after it nothing is ever taken back, and what the medium refuses is owed.
/// <para>One relative or indexed file alone decides by its own COMMIT. Several of them and no other file have a log beside the first of them that has nothing but the decision.</para>
/// <para>The locks of all logs are taken before the end of any file is held, the locks in the order of their places (<see cref="LogLockPlace"/>) and the ends in the order of the files' identities, so no
/// two COMMITs wait for each other, whatever names they know the files by.</para>
/// </summary>
internal sealed class RunUnitCommit
{
    private readonly IHostMedium _medium;
    private readonly RunUnitLogs _logs;
    private readonly TransactionId _id;

    /// <summary>The files with a log, in the order of their locks; the first of them decides.</summary>
    private readonly List<LoggedCommitPart> _logged;

    private readonly bool _isAlone;
    private LogLocks? _locks;

    /// <param name="medium">The run unit's host medium.</param>
    /// <param name="logs">The run unit's logs.</param>
    /// <param name="id">The transaction.</param>
    /// <param name="parts">Its files, at least one.</param>
    internal RunUnitCommit(IHostMedium medium, RunUnitLogs logs, TransactionId id, IReadOnlyList<CommitPart> parts)
    {
        (_medium, _logs, _id, Parts) = (medium, logs, id, parts);
        _isAlone = parts is [StoreCommitPart];
        _logged = [.. parts.OfType<LoggedCommitPart>()];
        if (_logged.Count == 0 && !_isAlone)
        {
            string beside = parts.Select(static p => p.HostPath).MinBy(static path => LogLockPlace.Of(SidecarLockFiles.LockDirectoryOf(path)))!;
            _logged.Add(new(medium, new(medium, beside, 0), static () => null, static () => { }));
        }
        if (_logged.Count > 1) _logged = [.. _logged.OrderBy(static p => LogLockPlace.Of(p.Directory))];
    }

    internal IReadOnlyList<CommitPart> Parts { get; }

    internal CommitProgress Progress { get; private set; } = CommitProgress.Refused;

    /// <summary>The file at which the COMMIT was refused, or the first in which it is owed; null when it is complete.</summary>
    internal CommitPart? Failed { get; private set; }

    private LoggedCommitPart Decider => _logged[0];

    /// <summary>Execute the COMMIT.</summary>
    internal CommitProgress Run()
    {
        CommitPart at = _isAlone ? Parts[0] : Decider;
        try
        {
            if (_isAlone)
            {
                ((StoreCommitPart)Parts[0]).CommitAlone();
                return Progress = CommitProgress.Committed;
            }
            _locks = new(_medium);
            foreach (var part in _logged)
            {
                at = part;
                _locks.Take(part.Directory, makes: true);
            }
            foreach (var part in _logged)
            {
                at = part;
                part.Enter(_locks, _logs);
            }
            PhysicalFileIdentity? before = null;
            foreach (var part in _logged.OrderBy(static p => p.Identity, Comparer<PhysicalFileIdentity?>.Create(PhysicalFileIdentity.Order)))
            {
                at = part;
                if (part.Identity is { } file && file == before) throw new IOException($"'{part.HostPath}' is another file of the same COMMIT by a second name, and the COMMIT would wait for itself");
                before = part.Identity;
                part.TakeTheEnd();
            }
            at = Decider;
            var others = Parts.Where(p => !ReferenceEquals(p, Decider)).ToList();
            var first = FirstParticipant.At(Decider.HostPath);
            var refusals = Each(others, part => part.Prepare(_id, first), stopsAtTheFirst: true);
            if (Array.FindIndex(refusals, static r => r is not null) is >= 0 and var refused)
            {
                at = others[refused];
                throw refusals[refused]!;
            }
            Decider.Decide(_id, [.. others.Select(p => p.Participant)]);
        }
        catch (Exception e) when (IsRefusal(e))
        {
            Failed = Parts.Contains(at) ? at : Parts[0];
            return Withdraw();
        }
        return Finish();
    }

    /// <summary>What a COMMIT that did not end needs: the answer that was not had, or the files in which it is owed.</summary>
    internal CommitProgress Continue() => Progress switch
    {
        CommitProgress.Unknown => Withdraw(),
        CommitProgress.Owed => FinishAgain(),
        _ => Progress,
    };

    /// <summary>A refusal that has passed is not worth telling, so what is not taken back is tried twice. So is what is not finished.</summary>
    private CommitProgress Withdraw() => WithdrawOnce() is CommitProgress.Unknown ? WithdrawOnce() : Progress;

    private CommitProgress WithdrawOnce()
    {
        if (!_isAlone)
        {
            // While nobody can say whether the COMMIT is decided, its locks are kept: no other program may finish it, or build on it.
            try { Decider.TakeTheDecisionBack(); }
            catch (Exception e) when (IsRefusal(e)) { return Progress = CommitProgress.Unknown; }
            foreach (var part in _logged.Skip(1)) part.NoteNotCommitted();
            LetGo(isOwed: false);
        }
        return Progress = CommitProgress.Refused;
    }

    private CommitProgress Finish()
    {
        foreach (var part in _logged) part.GiveTheHandlesBack();
        var all = Parts.Contains(Decider) ? Parts : [Decider, .. Parts];
        Each(all, static part => part.Finish(), stopsAtTheFirst: false);
        return Settle() is CommitProgress.Owed ? FinishAgain() : Progress;
    }

    private CommitProgress FinishAgain()
    {
        _locks = new(_medium);
        foreach (var part in _logged)
        {
            try
            {
                _locks.Take(part.Directory, makes: true);
                part.Enter(_locks, _logs, again: true);
            }
            catch (Exception e) when (IsRefusal(e)) { }
        }
        Each([.. Parts.OfType<StoreCommitPart>().Where(p => !p.IsFinished)], static part => part.Finish(), stopsAtTheFirst: false);
        return Settle();
    }

    private CommitProgress Settle()
    {
        bool isComplete = Parts.All(p => p.IsFinished) && Decider.IsFinished;
        if (isComplete)   // before that no log may forget the answer
            foreach (var part in _logged) part.BringAtOnce();
        LetGo(isOwed: !isComplete);
        Failed = Parts.FirstOrDefault(p => !p.IsFinished) ?? Parts.FirstOrDefault(p => p.IsLost || p.IsLeftAlone);
        return Progress = isComplete ? CommitProgress.Committed : CommitProgress.Owed;
    }

    private void LetGo(bool isOwed)
    {
        foreach (var part in _logged) part.LetGo(isOwed);
        _locks?.Dispose();
        _locks = null;
    }

    /// <summary>The run unit ends while the COMMIT did not: let go of what it holds, so that the entry step can finish what is left.</summary>
    internal void Abandon() => LetGo(isOwed: false);

    /// <summary>Execute a ROLLBACK of the parts (§2023:14.9.36.4 GR3), every one whatever becomes of another; it can be repeated for those that the host refused, which are not
    /// <see cref="CommitPart.IsFinished"/>.</summary>
    internal static void RollBack(IReadOnlyList<CommitPart> parts)
    {
        foreach (var part in parts.Where(p => !p.IsFinished))
        {
            try { part.RollBack(); }
            catch (Exception e) when (IsRefusal(e)) { }
        }
    }

    /// <summary>Do <paramref name="step"/> for each part, on several threads where the medium allows it: the parts are different files, so their syncs need not wait for each other. Returns what the
    /// host refused of each.</summary>
    private Exception?[] Each(IReadOnlyList<CommitPart> among, Action<CommitPart> step, bool stopsAtTheFirst)
    {
        var refusals = new Exception?[among.Count];
        void Do(int number)
        {
            try { step(among[number]); }
            catch (Exception e) when (IsRefusal(e)) { refusals[number] = e; }
        }
        if (among.Count > 1 && _medium.AllowsSeveralThreads) Parallel.For(0, among.Count, Do);
        else
            for (int i = 0; i < among.Count && !(stopsAtTheFirst && i > 0 && refusals[i - 1] is not null); i++) Do(i);
        return refusals;
    }

    private static bool IsRefusal(Exception e) => e is IOException or UnauthorizedAccessException;
}
