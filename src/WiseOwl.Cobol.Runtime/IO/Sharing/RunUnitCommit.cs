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

    /// <summary>The changes are in the file, and the medium has them.</summary>
    internal bool IsFinished { get; private protected set; }

    /// <summary>Another program has changed what the changes were made to, so the file was left as it is, though the COMMIT was decided.</summary>
    internal bool IsLeftAlone { get; private protected set; }

    internal abstract CommitParticipant Participant { get; }

    /// <summary>Make everything the COMMIT needs of this file durable. <paramref name="decision"/> is the decide file and this file's number in it; with null this is the COMMIT's one file, and the
    /// return of this call is the decision. Throws <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> where the host refuses.</summary>
    internal abstract void Prepare(PreparedCommit? decision);

    /// <summary>The COMMIT was refused: give up what was held for it. Where this file alone would have decided, take that back; throws where the host refuses, and nobody can then say whether the COMMIT
    /// is decided.</summary>
    internal abstract void Withdraw(bool wasDeciding);

    /// <summary>The COMMIT is decided, and <see cref="Finish"/> follows, perhaps beside that of other files: what touches more than this file is done here.</summary>
    internal virtual void BeforeFinish() { }

    /// <summary>The COMMIT is decided: bring the changes into the file. Can be called again after a refusal, which it throws. <paramref name="hasDecideFile"/>: the end must be durable, for the decide
    /// file is removed after it.</summary>
    internal abstract void Finish(bool hasDecideFile);

    /// <summary>The transaction is not committed: take its changes back. The run unit has no handle on a file that the transaction created. Throws what the host refuses, and can be called again.
    /// <paramref name="isPrepared"/>: a refused COMMIT has prepared it, so the end must be durable before the decide file goes.</summary>
    internal abstract void RollBack(bool isPrepared);
}

/// <summary>A file whose changes are in a log.</summary>
/// <param name="medium">The run unit's host medium.</param>
/// <param name="changes">The changes.</param>
/// <param name="handle">A handle of the run unit on the file that reads and writes; null when it has none. It stays its connector's.</param>
/// <param name="promoteNewContent">Makes the new content of a relative or indexed file ready to be read by another program, and gives a handle of the run unit on it that writes, or null.</param>
/// <param name="releaseHandles">Gives back every handle of the run unit on the file, which is to be removed.</param>
internal sealed class LoggedCommitPart(IHostMedium medium, FileChanges changes, Func<FileStream?> handle, Func<FileStream?> promoteNewContent, Action releaseHandles) : CommitPart(changes.HostPath)
{
    private PlainFileCommit? _measured;
    private bool _isApplied, _wasRefused;

    private TransactionLog Log => changes.Log;

    internal override CommitParticipant Participant => new(IsStore: false, HostFile.IdentityAt(HostPath), HostPath);

    /// <inheritdoc/>
    internal override void Prepare(PreparedCommit? decision)
    {
        var what = Log.Changes;
        if (what.Created is not null) medium.SyncDirectory(Path.GetDirectoryName(HostPath)!);
        if (changes.NewContentPath is { } newContent) NewContentCommit.Sync(medium, newContent, promoteNewContent());
        else if (what.Removed is null)
        {
            var file = Open(writesAgain: false);
            try
            {
                // One file: where its records will go is measured now, and one sync makes that and the decision durable.
                bool isMeasured = decision is null && what is { Replaced: null, AppendedCount: > 0 };
                file.SyncBefore(isMeasured);
                if (isMeasured) (_measured, file) = (file, null);
            }
            finally { file?.Dispose(); }
        }
        Log.Ask(decision?.DecidePath);
        Log.Sync();
    }

    /// <inheritdoc/>
    internal override void Withdraw(bool wasDeciding)
    {
        DropTheMeasure();
        if (!wasDeciding) return;
        if (Log.Changes.Asked is not null) Log.Withdraw();
        else Log.Sync();   // a withdrawal that was not acknowledged is asked for again
    }

    /// <inheritdoc/>
    internal override void BeforeFinish()
    {
        if (Log.Changes.Removed is not null) releaseHandles();
    }

    /// <inheritdoc/>
    internal override void Finish(bool hasDecideFile)
    {
        if (!_isApplied) Apply();
        if (!Log.Changes.IsFinished) Log.Finish();
        // A later change may give a rewritten record its old bytes again: a log that came back without its end would then rewrite it once more.
        // And the new content that follows it, once it is in the file, is removed.
        if (hasDecideFile || Log.Changes.HasRewrites || changes.NewContentPath is not null) Log.Sync();
        IsFinished = true;
    }

    /// <inheritdoc/>
    internal override void RollBack(bool isPrepared)
    {
        changes.LetGo();
        if (Log.Changes.Created is { } created) CreatedFile.Remove(medium, HostPath, created.Identity);
        if (!Log.Changes.IsFinished) Log.Finish();
        if (isPrepared) Log.Sync();
        changes.RemoveNewContent(medium);
        IsFinished = true;
    }

    private void Apply()
    {
        if (Log.Changes.Removed is { } removed)
        {
            changes.LetGo();
            RemoveTheFile(medium, HostPath, removed.Identity);
        }
        else if (changes.NewContentPath is { } newContent) NewContentCommit.Apply(medium, newContent, changes.HoldAlone(medium, FileMode.Open, FileAccess.ReadWrite));
        else
        {
            var file = _measured ?? Open(writesAgain: _wasRefused);
            _measured = null;
            _wasRefused = true;
            using (file) IsLeftAlone = file.Apply() is ApplyResult.LeftAlone;
            if (Log.Changes.Space is { } space) changes.NoteApplied(space.Offset + space.Lead.Length);
        }
        _isApplied = true;
    }

    private PlainFileCommit Open(bool writesAgain) => handle() is { CanRead: true, CanWrite: true } own
        ? new(Log, HostPath, own, ownsData: false, isOwner: true, writesAgain)
        : new(Log, HostPath, medium.OpenAuxiliary(HostPath, FileMode.Open, FileAccess.ReadWrite), ownsData: true, isOwner: true, writesAgain);

    private void DropTheMeasure()
    {
        _measured?.Dispose();
        _measured = null;
    }

    /// <summary>Remove the file at <paramref name="hostPath"/> if it is the one with <paramref name="identity"/>, durably.</summary>
    internal static void RemoveTheFile(IHostMedium medium, string hostPath, PhysicalFileIdentity? identity)
    {
        if (HostFile.IdentityAt(hostPath) is { } there && (identity is null || there == identity)) medium.DeleteFile(hostPath);
        medium.SyncDirectory(Path.GetDirectoryName(hostPath)!);
    }
}

/// <summary>A relative or indexed file, whose transaction is in its own pages.</summary>
/// <param name="hostPath">The physical file's absolute path.</param>
/// <param name="commitAlone">Commits the run unit's transaction on it, which no other file is in: the store's own COMMIT.</param>
/// <param name="prepare">Prepares the transaction for a COMMIT over several files.</param>
/// <param name="commit">Commits the prepared transaction.</param>
/// <param name="rollBack">Takes the transaction back, durably where it was prepared.</param>
internal sealed class StoreCommitPart(string hostPath, Func<CommitOutcome> commitAlone, Func<PreparedCommit, StoreStatus> prepare, Func<StoreStatus> commit, Func<StoreStatus> rollBack)
    : CommitPart(hostPath)
{
    private bool _isCommitted;

    internal override CommitParticipant Participant => new(IsStore: true, HostFile.IdentityAt(HostPath), HostPath);

    /// <summary>The store's own COMMIT was refused in a way that only a ROLLBACK can follow: the medium may hold it, or its reversal is not complete.</summary>
    internal bool MustBeRolledBack { get; private set; }

    /// <inheritdoc/>
    internal override void Prepare(PreparedCommit? decision)
    {
        if (decision is not null)
        {
            Require(prepare(decision));
            return;
        }
        var outcome = commitAlone();
        _isCommitted = outcome is CommitOutcome.Committed;
        MustBeRolledBack = outcome is CommitOutcome.Unacknowledged or CommitOutcome.Reversed;
        if (!_isCommitted) Require(StoreStatus.PermanentError);
    }

    /// <inheritdoc/>
    internal override void Withdraw(bool wasDeciding) { }

    /// <inheritdoc/>
    internal override void Finish(bool hasDecideFile)
    {
        if (!_isCommitted) Require(commit());
        IsFinished = true;
    }

    /// <inheritdoc/>
    internal override void RollBack(bool isPrepared)
    {
        Require(rollBack());
        IsFinished = true;
    }

    private void Require(StoreStatus status)
    {
        if (status != StoreStatus.Ok) throw new IOException($"the medium refused a step of the COMMIT or ROLLBACK of '{HostPath}'");
    }
}

/// <summary>
/// A COMMIT over the files of one transaction (§2023:14.9.7.4 GR3), all of them or none (§2023:9.1.18.1: <i>"the changes to the records in those files are interdependent for that unit of work"</i>).
/// Its steps are kept apart: every file is PREPARED, so that the medium has all that is needed to finish without this run unit; one sync DECIDES; then each file is FINISHED. Before the decision
/// no file is touched and a refusal takes all back; after it nothing is ever taken back, and what the medium refuses is owed.
/// <para>One file decides with the request in its log. Several decide with a file of their own (<see cref="DecideFile"/>).</para>
/// </summary>
internal sealed class RunUnitCommit(IHostMedium medium, IReadOnlyList<CommitPart> parts)
{
    private DecideFile? _decision;
    private bool _wasDeciding;

    internal IReadOnlyList<CommitPart> Parts { get; } = parts;

    internal CommitProgress Progress { get; private set; } = CommitProgress.Refused;

    /// <summary>The file at which the COMMIT was refused, or the first in which it is owed; null when it is complete.</summary>
    internal CommitPart? Failed { get; private set; }

    /// <summary>The decide file of a refused COMMIT, which the logs and the stores still name: it goes once none of them does (<see cref="ForgetTheDecision"/>).</summary>
    internal string? UndecidedPath { get; private set; }

    /// <summary>Execute the COMMIT.</summary>
    internal CommitProgress Run()
    {
        try
        {
            if (Parts.Count > 1) _decision = DecideFile.Create(medium, TransactionId.Draw(), [.. Parts.Select(p => p.Participant)]);
            _wasDeciding = _decision is null;
            var refusals = Each(Parts, (part, number) => part.Prepare(_decision is { } d ? new(d.Id.Value, d.Path, number) : null), stopsAtTheFirst: true);
            if (Array.FindIndex(refusals, r => r is not null) is >= 0 and var at)
            {
                Failed = Parts[at];
                return Withdraw();
            }
            if (_decision is not null)
            {
                _wasDeciding = true;
                _decision.Decide();
            }
        }
        catch (Exception e) when (IsRefusal(e))
        {
            Failed = Parts[0];
            return Withdraw();
        }
        return Finish();
    }

    /// <summary>What a COMMIT that did not end needs: the answer that was not had, or the files in which it is owed.</summary>
    internal CommitProgress Continue() => Progress switch
    {
        CommitProgress.Unknown => Withdraw(),
        CommitProgress.Owed => Finish(),
        _ => Progress,
    };

    private CommitProgress Withdraw() => WithdrawOnce() is CommitProgress.Unknown ? WithdrawOnce() : Progress;

    /// <summary>A refusal that has passed is not worth telling, so what is not taken back is tried twice. So is <see cref="Finish"/>.</summary>
    private CommitProgress WithdrawOnce()
    {
        try
        {
            foreach (var part in Parts) part.Withdraw(_wasDeciding && _decision is null);
            if (_decision is { } decision)
            {
                if (_wasDeciding) decision.Withdraw();
                UndecidedPath = decision.Path;
                decision.Dispose();   // whoever settles a file of a run unit that died after this must be able to read that nothing was decided
                _decision = null;
            }
            _wasDeciding = false;
            return Progress = CommitProgress.Refused;
        }
        catch (Exception e) when (IsRefusal(e)) { return Progress = CommitProgress.Unknown; }
    }

    private CommitProgress Finish() => FinishOnce() is CommitProgress.Owed ? FinishOnce() : Progress;

    private CommitProgress FinishOnce()
    {
        var unfinished = Parts.Where(p => !p.IsFinished).ToList();
        foreach (var part in unfinished) part.BeforeFinish();
        Each(unfinished, (part, _) => part.Finish(_decision is not null), stopsAtTheFirst: false);
        Failed = Parts.FirstOrDefault(p => !p.IsFinished) ?? Parts.FirstOrDefault(p => p.IsLeftAlone);
        if (_decision is { } decision)
        {
            bool isDone = Parts.All(p => p.IsFinished);
            try
            {
                if (isDone) decision.Remove();
                else
                    for (int i = 0; i < Parts.Count; i++)
                        if (Parts[i].IsFinished) decision.NoteSettled(i);
            }
            catch (Exception e) when (IsRefusal(e)) { }   // a note that is missing, and a file that stays, are the entry step's
            if (isDone)
            {
                decision.Dispose();
                _decision = null;
            }
        }
        return Progress = Parts.All(p => p.IsFinished) ? CommitProgress.Committed : CommitProgress.Owed;
    }

    /// <summary>The run unit ends while the COMMIT is owed: let go of the decide file, so that the entry step can finish what is left.</summary>
    internal void Abandon()
    {
        _decision?.Dispose();
        _decision = null;
    }

    /// <summary>Execute a ROLLBACK of the parts (§2023:14.9.36.4 GR3), every one whatever becomes of another; it can be repeated for those that the host refused, which are not
    /// <see cref="CommitPart.IsFinished"/>. <paramref name="isPrepared"/>: a refused COMMIT has prepared some of them (<see cref="UndecidedPath"/>).</summary>
    internal static void RollBack(IReadOnlyList<CommitPart> parts, bool isPrepared)
    {
        foreach (var part in parts.Where(p => !p.IsFinished))
        {
            try { part.RollBack(isPrepared); }
            catch (Exception e) when (IsRefusal(e)) { }
        }
    }

    /// <summary>No log and no store names the decide file at <paramref name="undecidedPath"/> any more, and the medium holds it so: remove it. One that the host does not give up is the entry
    /// step's of the file it lies beside.</summary>
    internal static void ForgetTheDecision(IHostMedium medium, string undecidedPath)
    {
        try
        {
            medium.RetireName(undecidedPath);
            medium.RetireDirectory(Path.GetDirectoryName(undecidedPath)!);
        }
        catch (Exception e) when (IsRefusal(e)) { }
    }

    /// <summary>Do <paramref name="step"/> for each part, on several threads where the medium allows it: the parts are different files, so their syncs need not wait for each other. Returns what the
    /// host refused of each.</summary>
    private Exception?[] Each(IReadOnlyList<CommitPart> among, Action<CommitPart, int> step, bool stopsAtTheFirst)
    {
        var refusals = new Exception?[among.Count];
        void Do(int number)
        {
            try { step(among[number], number); }
            catch (Exception e) when (IsRefusal(e)) { refusals[number] = e; }
        }
        if (among.Count > 1 && medium.AllowsSeveralThreads) Parallel.For(0, among.Count, Do);
        else
            for (int i = 0; i < among.Count && !(stopsAtTheFirst && i > 0 && refusals[i - 1] is not null); i++) Do(i);
        return refusals;
    }

    private static bool IsRefusal(Exception e) => e is IOException or UnauthorizedAccessException;
}
