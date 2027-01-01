// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// A sequential file under apply COMMIT. §2023:9.1.18.2:
/// <i>"Apart from sort-merge files and report writer files, any type of file on a mass storage device may be specified"</i>,
/// record sequential, line sequential and the print stream alike. The file holds committed records only; what the run unit's transaction changes waits in
/// <see cref="FileChanges"/> until the COMMIT is decided, so a ROLLBACK, a fatal exception (§2023:14.6.13.1.3 GR8) and the death of the run unit leave nothing to undo in it.
/// <para><b>The kept handle.</b> A covered connector takes one read-write host handle at its first OPEN after
/// the last COMMIT or ROLLBACK and keeps it, across its CLOSE (§2023:14.9.6.4 GR9: <i>"Except when the file is specified in an APPLY
/// COMMIT clause, the file lock and any record locks associated with the file connector referenced by file-name-1 are released
/// by the execution of the CLOSE statement"</i>) and across a re-OPEN, whose reader or writer is rebuilt over it, until the
/// COMMIT (§2023:14.9.7.4 GR4) or ROLLBACK (§2023:9.1.15) releases it (<see cref="ReleaseKept"/>). The COMMIT brings the changes into the file through it.</para>
/// </summary>
internal sealed partial class SequentialConnector
{
    /// <summary>The covered connector's host handle and whose it is.</summary>
    private CoveredHandle? _covered;

    /// <summary>The handle, while the connector has one.</summary>
    private FileStream? HeldFile => _covered switch
    {
        CoveredHandle.Open open => open.File,
        CoveredHandle.Kept kept => kept.File,
        _ => null,
    };

    /// <inheritdoc/>
    /// <remarks>The connector is under commit control and has something to keep (an absent OPTIONAL INPUT file has nothing).</remarks>
    internal override bool CloseKeepsLocks => CommitControlled && _covered is not null;

    /// <inheritdoc/>
    private protected override FileShare? KeptHandleShare => (_covered as CoveredHandle.Kept)?.Share;

    /// <inheritdoc/>
    private protected override KeptFileLockSlot? KeptFileLockSlot => SlotOf(_covered);

    private static KeptFileLockSlot? SlotOf(CoveredHandle? covered) => covered switch
    {
        CoveredHandle.Kept kept => kept.FileLock,
        CoveredHandle.GivenBack gone => gone.FileLock,
        CoveredHandle.Open open => SlotOf(open.Before),
        _ => null,
    };

    /// <inheritdoc/>
    /// <remarks>A covered connector's one handle serves every mode of the transaction, so it is opened READ-WRITE whatever the
    /// mode, an INPUT OPEN's included.</remarks>
    private protected override bool WillTakeWritableHandle(FileOpenMode mode) => CommitControlled && (HeldFile?.CanWrite ?? true);

    /// <inheritdoc/>
    /// <remarks>A kept handle on a physical file the path does not name is given back: the path names another file (made after
    /// the kept one was removed or renamed away outside the run unit) or none (the kept one was removed or renamed away and nothing
    /// made in its place), and the OPEN is an ordinary OPEN of the file at the path, or of none (the keyed
    /// twin, <c>KeyedConnector.RetireWhatWasKeptOfAnotherFile</c>, asks the same two cases). A kept handle adopted on an absent path
    /// would write the program's records to the unlinked file, where no reader of the path sees them. Nothing of the transaction lives in the handle.</remarks>
    private protected override void RetireWhatWasKeptOfAnotherFile(FilePresence presence)
    {
        if (presence is FilePresence.Absent
            || (_covered is CoveredHandle.Kept { File: var file } && HostFile.IdentityOf(file.SafeFileHandle) is { } kept && HostFile.IdentityAt(HostPath) is { } now && kept != now))
            ReleaseKept();
    }

    /// <inheritdoc/>
    /// <remarks>Nothing of the transaction lives in the handle, so taking it again (<see cref="TakeAgain"/>) restores all there is.</remarks>
    private protected override KeptHandleGiveBack? KeptGiveBack() => _covered is CoveredHandle.Kept or CoveredHandle.GivenBack ? new HeldGivenBack(this) : null;

    /// <summary>The kept handle's half of a give-back; the kept Table 19 file lock is the base's (<see cref="KeptHandleGiveBack"/>).</summary>
    private sealed class HeldGivenBack(SequentialConnector owner) : KeptHandleGiveBack(owner.KeptFileLockSlot)
    {
        internal override void GiveHandleBack(bool forTheOpen) => owner.GiveBackKept();

        private protected override void TakeHandleBack() => owner.TakeAgain();

        private protected override void HandleLanded() => owner._covered = null;
    }

    /// <inheritdoc/>
    /// <remarks>A file lock that the CLOSE kept and a successful OPEN did not take over ends with it (§2023:14.9.7.4 GR4: <i>"closed and not reopened"</i>).</remarks>
    private protected override void OpenEnded()
    {
        if (_covered is not CoveredHandle.Open { Before: { } before } open) return;
        _covered = open with { Before = null };
        SlotOf(before)?.Release();
    }

    // ── The kept handle ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The covered OPEN's host handle: the handle its CLOSE kept, adopted when it was taken with this OPEN's share mode; otherwise a new READ-WRITE handle (READ alone for an INPUT
    /// OPEN the host refuses the write to; a later OPEN OUTPUT through it is then §2023:14.9.27.4 GR3's '37'), opened in <paramref name="mode"/>, which creates the file for a creation.</summary>
    private FileStream HeldStream(FileMode mode)
    {
        if (_covered is CoveredHandle.Open open) return open.File;
        if (_covered is CoveredHandle.Kept kept && kept.Share == HostShare)
        {
            _covered = new CoveredHandle.Open(kept.File, kept.Share, Before: kept);
            return kept.File;
        }
        GiveBackKept();            // a share mode the kept handle was not taken with: the OPEN takes its own
        FileStream taken;
        try { taken = TakeHandle(mode, FileAccess.ReadWrite, HostShare); }
        catch (UnauthorizedAccessException) when (Modes.Mode is FileOpenMode.Input)
        {
            taken = TakeHandle(FileMode.Open, FileAccess.Read, HostShare);
        }
        _covered = new CoveredHandle.Open(taken, HostShare, Before: _covered);
        return taken;
    }

    /// <summary>Open a handle on the medium. One taken <see cref="FileMode.CreateNew"/> makes the file, and is refused where the path already names one
    /// (<see cref="HostFile.IsAlreadyExists"/>).</summary>
    private FileStream TakeHandle(FileMode mode, FileAccess access, FileShare share)
    {
        return mode is FileMode.CreateNew ? RunUnitChanges.Create(HostPath, Take) : Take();

        FileStream Take() => Medium.OpenConnectorStream(HostPath, mode, access, share, FileOptions.None);
    }

    /// <summary>The OPEN in progress has the endpoint of its handle (<see cref="TakeRegions"/>): the record locks that the CLOSE kept, and that left the host with the kept handle, are published
    /// through it (§2023:9.1.16 releases them at the COMMIT or the ROLLBACK only).</summary>
    private void PublishTheKeptRecordLocks()
    {
        if (_covered is CoveredHandle.Open { Before: CoveredHandle.GivenBack { RecordLocks: { Count: > 0 } ids } } && Physical is { } physical) physical.Locks.Republish(ids, _regions!);
    }

    // ── The view ──

    /// <summary>The connector is open under commit control: what it changes waits in the run unit's transaction. One that was open when a clause came to name it is under it from its next OPEN on
    /// (§2023:12.4.6.3.4 GR2 lets no program do that).</summary>
    private bool IsCovered => CommitControlled && HeldFile is not null;

    /// <summary>The file as the open connector sees it: a reader's always, a writer's under commit control.</summary>
    private FileViewStream View => (FileViewStream)(_reader?.BaseStream ?? _writer!.BaseStream);

    /// <summary>The view of a handle of this connector. The handle a covered connector keeps outlives it. It asks about the COMMITs of others at every fill of the input areas, at COBOL-85 too:
    /// that edition has no sharing facility, and so no question about a lock at each record, but its programs read files that a COMMIT of another program has left unfinished.</summary>
    private FileViewStream ViewOf(FileStream file, bool ownsFile = false) =>
        new(file, HostPath, CommitControlled ? RunUnitChanges : null, Medium, HostFile.AdmitsAnotherWriter(HostShare), ownsFile || !CommitControlled) { Form = FormInTheFile };

    /// <summary>How the records lie in the file, for whoever finishes a COMMIT of this run unit without knowing its file description, and for the questions about the end of the file. A report file has no
    /// record description (<see cref="_recordDescribed"/>): it is print lines, whatever its RECORD clause says.</summary>
    private RecordForm FormInTheFile =>
        _lineSequential || !_recordDescribed || IsRecordSequentialPrintFile || (!Area.IsVarying && FixedRecordLength == 0) ? new(RecordFormKind.Lines, 0)
        : !Area.IsVarying ? new(RecordFormKind.Fixed, FixedRecordLength)
        : NationalCodeSet is { } converts ? new(RecordFormKind.Framed, converts.MediumLength(Area.VaryMax)) { Smallest = converts.MediumLength(Area.VaryMin) }
        : new(RecordFormKind.Framed, Area.VaryMax) { Smallest = Area.VaryMin };

    /// <summary>The covered writer's view over the kept handle. <paramref name="mode"/> is the presence probe's: <see cref="FileMode.CreateNew"/> is a creation decided on an absent probe and
    /// refuses a file made since; <see cref="FileMode.Append"/> is the EXTEND of a file found present, whose handle refuses a file removed since (the OPEN is made again,
    /// <see cref="FileConnector.Open"/>); <see cref="FileMode.Create"/> is an OUTPUT of a file found present, which replaces what the file holds when the COMMIT comes, and refuses the same. A file that the transaction removes is
    /// there until then, so a creation replaces it too.</summary>
    private FileViewStream HeldWriteView(ref FileMode mode)
    {
        bool isRemoved = Changes is { Changes.Removed: not null };
        var held = HeldStream(mode is FileMode.CreateNew && !isRemoved ? FileMode.CreateNew : FileMode.Open);
        if (isRemoved) mode = FileMode.Create;
        return ViewOf(held);
    }

    /// <summary>Tell the transaction that the OPEN in <paramref name="mode"/> replaces what the file holds. That an OPEN creates the file it has been told before
    /// (<see cref="RunUnitChanges.Create"/>).</summary>
    private static void NoteReplacement(FileViewStream view, FileMode mode)
    {
        if (view.CanSeek && mode is FileMode.Create) view.NoteReplaced();
    }

    /// <summary>Count through the covered connector's view (over its own handle, which refuses another handle under a share mode that admits no
    /// other connector), its position put back; otherwise through a bookkeeping handle of the medium.</summary>
    private T WithCountingStream<T>(Func<Stream, T> count)
    {
        if (IsCovered && _reader?.BaseStream is FileViewStream open)
        {
            long position = open.Position;
            try { return count(open); }
            finally { open.Position = position; }
        }
        if (IsCovered && HeldFile is { CanRead: true } held)
        {
            using var view = ViewOf(held);
            return count(view);
        }
        var file = Medium.OpenAuxiliary(HostPath, FileMode.Open, FileAccess.Read);
        if (CommitControlled)
        {
            using var view = ViewOf(file, ownsFile: true);
            return count(view);
        }
        using (file) return count(file);
    }

    /// <summary>The identity of the last record read when it is one that the run unit's transaction added, and null otherwise.</summary>
    private string? _lastReadAdded;

    /// <summary>Where in the file the line ends that this connector left open at the last COMMIT (<see cref="FileViewStream.OpenLineEnd"/>).</summary>
    private long? _openLineEnd;

    /// <summary>Before a covered WRITE: the last line of the file is ended when the COMMIT adds the first record (<see cref="LineEndRule"/>), and a line that another connector of the
    /// transaction left open is ended here.</summary>
    private void EndTheLineOfTheView()
    {
        if (!_lineSequential) return;
        var view = View;
        TellTheLineEnd(view);
        bool owed = _lineEndOwed;
        (_lineEndOwed, _lineEndWritten) = (false, owed);
        if (!view.HasAdded || view.AddedLast) return;
        if (DeviceOnOpenLine) (_device, _lineEndedAhead) = (DeviceLine.Fresh, true);   // the record that followed the line this connector left open has ended it
        if (!WithCountingStream(EndsInAnOpenLine)) return;
        _writer!.Write(_lineEnd);
        _lineEndedAhead = !owed;
    }

    private void TellTheLineEnd(FileViewStream view) =>
        (view.LineEnd, view.OpenLineEnd) = (_lineSequential ? EndOfALine : null, _openLineEnd);

    /// <summary>The CLOSE keeps the handle, its endpoint and the run-unit file lock (§2023:14.9.6.4 GR9, §2023:14.9.7.4 GR4).</summary>
    private void KeepHeld()
    {
        if (_covered is CoveredHandle.Open open) _covered = new CoveredHandle.Kept(open.File, open.Share, new KeptFileLockSlot(KeepRunUnitFileLock()));
    }

    /// <summary>The OPEN is unsuccessful: the connector has again what it had before (§2023:14.9.27.4 GR25).</summary>
    private void AbandonHeld()
    {
        if (_covered is CoveredHandle.Open open)
        {
            if (open.Before is CoveredHandle.Kept adopted)
            {
                _covered = adopted;
                return;
            }
            var ids = UnpublishRecordLocks();
            _covered = open.Before is CoveredHandle.GivenBack before ? before with { RecordLocks = [.. before.RecordLocks.Union(ids)] } : null;
            DisposeHandle(open.File);
        }
        TakeAgain();
    }

    /// <summary>Give the kept handle back, so that its share mode refuses nothing; nothing for a connector that keeps none. <see cref="TakeAgain"/> takes it again.</summary>
    private void GiveBackKept()
    {
        if (_covered is not CoveredHandle.Kept kept) return;
        _covered = new CoveredHandle.GivenBack(kept.File.CanWrite ? FileAccess.ReadWrite : FileAccess.Read, kept.Share, kept.FileLock, UnpublishRecordLocks());
        DisposeHandle(kept.File);
    }

    /// <summary>Take the handle again that <see cref="GiveBackKept"/> gave back, with the access and the share mode it had. Another program can have taken the file meanwhile, in a mode that
    /// refuses it; the file lock has no such moment.</summary>
    private void TakeAgain()
    {
        if (_covered is not CoveredHandle.GivenBack gone) return;
        FileStream file;
        try { file = TakeHandle(FileMode.Open, gone.Access, gone.Share); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return; }
        _covered = new CoveredHandle.Kept(file, gone.Share, gone.FileLock);
        TakeRegions(file);
        Physical?.Locks.Republish(gone.RecordLocks, _regions!);
    }

    private List<string> UnpublishRecordLocks() => Physical is { } physical && _regions is { } regions ? physical.Locks.Unpublish(regions) : [];

    /// <summary>Close a handle that the connector has no more: its endpoint first (every byte unlocked while the handle is open), then the handle.</summary>
    private void DisposeHandle(FileStream file)
    {
        try { GiveUpRegions(); }
        finally { file.Dispose(); }
    }

    /// <summary>Give back what a CLOSE under COMMIT control kept (§2023:9.1.15: <i>"the file lock is removed by the COMMIT
    /// statement"</i>; §2023:9.1.18.5 at the run unit's end): the record locks published through the kept endpoint, the handle and
    /// the run-unit file lock. Nothing for a connector that is open (its handle is its OPEN's) or kept nothing.</summary>
    internal void ReleaseKept()
    {
        if (_covered is null or CoveredHandle.Open) return;
        var ending = _covered;
        _covered = null;
        try
        {
            if (ending is not CoveredHandle.Kept kept) return;
            if (Physical is { } physical && _regions is { } regions) physical.Locks.ReleaseThrough(regions);
            DisposeHandle(kept.File);
        }
        finally { SlotOf(ending)!.Release(); }
    }

    /// <summary>Send the whole records in this connector's input-output areas to the operating environment (<c>FileRegistry.ReleaseWaitingRecords</c>); a refusal leaves them there, for the
    /// statement that sends them next.</summary>
    internal void SendWaitingRecords() => _writer?.TrySendWholeRecords();

    // ── What the registry's COMMIT and ROLLBACK ask of the connector ──────────────────────────────────────────────

    /// <summary>The handle the COMMIT brings the changes into the file through; null when the connector holds none.</summary>
    internal FileStream? HandleForCommit => HeldFile;

    /// <summary>The connector that stayed OPEN across its run unit's ROLLBACK, its OPEN the one that stood at the last COMMIT: a print file's logical page is that of the last COMMIT
    /// or the OPEN, and a reader fills its areas again. A file position indicator in the records that the transaction had added, which are gone, is behind the last record that the file had
    /// before them.</summary>
    internal void AfterRollback()
    {
        if (!Modes.IsOpen || !IsCovered) return;
        RestorePageSnapshot();
        if (_reader is null) return;
        if (View.Settle() is { } edge && _codec.ReadPosition > edge.Length)
        {
            _codec.ForgetTheFrames();
            long records = CountRecords(0, edge.Length);
            if (_lineSequential || edge.LineEnd.Length == 0) SeekToRecord(edge.Length, records);
            else SeekToRecord(edge.First, records + 1);   // behind the block that is not whole, which was read
            if (edge.LineEnd.Length > 0) (_codec as LineRecordCodec)?.StandBehindAnUndelimitedLine(edge.Length);
        }
        _lastReadAdded = null;
        FillAgain();
    }

    // ── The open state a ROLLBACK restores ──

    /// <summary>The file position indicator (the next record's offset and the ordinal before it, the rest of a line longer than the
    /// record, whether a START set it, an OPEN REVERSED's direction), the logical page, and the ordinal of the last record
    /// released to the physical file (<see cref="OrganizationState"/>).</summary>
    private sealed record SavedState(long ReadPosition, string? Remainder, long ReadOrdinal, bool StartEstablished, bool Reversed,
        long ReversedRecordCount, bool ReversedInapplicable, PageState Page, long ReleasedOrdinal) : OrganizationState;

    /// <inheritdoc/>
    private protected override OrganizationState SaveOrganizationState() => new SavedState(_codec.ReadPosition, (_codec as LineRecordCodec)?.Remainder,
        _readOrdinal, _startEstablished, Reversed, _reversedRecordCount, _reversedInapplicable,
        CurrentPageState(), SharedPhysical?.ReleasedOrdinal ?? 0);

    /// <inheritdoc/>
    private protected override void RestoreOrganizationState(OrganizationState state)
    {
        var saved = (SavedState)state;
        if (_reader is { BaseStream.CanSeek: true })
        {
            SeekToRecord(saved.ReadPosition, saved.ReadOrdinal);
            if (saved.Remainder is { } remainder) ((LineRecordCodec)_codec).KeepRemainder(remainder);
        }
        (_startEstablished, Reversed, _reversedRecordCount, _reversedInapplicable) =
            (saved.StartEstablished, saved.Reversed, saved.ReversedRecordCount, saved.ReversedInapplicable);
        _pageSnapshot = saved.Page;
        RestorePageSnapshot();
        RestoreWriteAnchor(state);
    }

    /// <inheritdoc/>
    /// <remarks>The records it has counted on the medium are counted again from the file's start (<see cref="NextRecordId"/>):
    /// the last one may be gone.</remarks>
    private protected override void RestoreWriteAnchor(OrganizationState state)
    {
        if (_writer is null) return;
        (_countedTo, _recordsBefore) = (0, 0);
        if (SharedPhysical is { } shared) shared.ReleasedOrdinal = ((SavedState)state).ReleasedOrdinal;
    }

    /// <summary>The COMMIT has brought the changes of the run unit into the file: asked between <see cref="FileChanges.NoteApplied"/> and <see cref="Sharing.RunUnitChanges.End"/>. The records
    /// that it added stand behind those that others had added meanwhile, so a file position indicator among them moves with them. The state of the file is the one a later ROLLBACK
    /// restores, the logical page's included.</summary>
    internal void AfterCommit()
    {
        if (!Modes.IsOpen || !IsCovered) return;
        if (RunUnitChanges.Of(HostPath) is { } changes)
        {
            if (_writer is not null && _lineSequential && DeviceOnOpenLine && changes is { Changes.AppendedCount: > 0, AppendedAt: { } at })
            {
                if (ReferenceEquals(changes.LastAppender, View)) _openLineEnd = at + changes.Changes.AppendedLength;
                else (_device, _lineEndedAhead) = (DeviceLine.Fresh, true);   // the record that followed the line has ended it
            }
            if (_reader is not null) FollowTheAddedRecords(changes);
            NoteRelease();
        }
        TakePageSnapshot();
    }

    private void FollowTheAddedRecords(FileChanges changes)
    {
        if (View.Settle() is { } edge && changes.AppendedAt is { } at)
        {
            if (_codec.ReadPosition > edge.First)
            {
                // What stands between the records of the file and those added is what ends the last line and the records of others.
                long others = CountRecords(edge.Length, at) - (_lineSequential && edge.LineEnd.Length > 0 ? 1 : 0);
                _codec.Shift(edge.First, at - edge.First);
                _readOrdinal += others;
            }
            else if (_codec.ReadPosition > edge.Length)
            {
                // Behind the line end that the view put behind the last line. The records of others may have ended it by another one.
                (_codec as LineRecordCodec)?.StandBehindAnUndelimitedLine(edge.Length);
            }
        }
        _lastReadAdded = null;
        FillAgain();
    }

    /// <inheritdoc/>
    /// <remarks>An open connector goes on over the same handle, which is its own from now on: a writer adds its records to the file.</remarks>
    internal override void LeaveCommitControl()
    {
        var open = Modes.IsOpen && CommitControlled ? _covered as CoveredHandle.Open : null;
        base.LeaveCommitControl();
        if (open is null) return;
        var held = open.File;
        _covered = null;
        if (_reader is { } reader)
        {
            var view = ViewOf(held);
            view.GoOnFrom((FileViewStream)reader.BaseStream);
            _reader = new StreamReader(view, Encoding.Latin1, detectEncodingFromByteOrderMarks: false, IoAreaSizing.InputOutputAreaBuffer(InputOutputAreas));
            reader.Dispose();
            FillAgain();
        }
        if (_writer is { } writer)
        {
            writer.Dispose();
            var join = _lineSequential ? JoinTo(held) : null;
            join?.Follow(_openLineEnd ?? held.Length, isLeftOpen: _openLineEnd is not null);
            _writer = new RecordWriter(BehindTheLastRecord(HostFile.WriteStreamOf(FileMode.Append, open.Share, (_, _) => held), FileMode.Append), FileCharacterSet.Medium,
                IoAreaSizing.InputOutputAreaBuffer(InputOutputAreas), alone: !HostFile.AdmitsAnotherWriter(HostShare), join);
            if (SharedPhysical is { } shared) shared.ReleasedOrdinal = CountRecords(0, long.MaxValue);
        }
    }

    // ── The logical page's snapshot ──────────────────────────────────────────────────────────────────────────────

    /// <summary>The LINAGE page state (<see cref="LinageControl.State"/>) and the print stream's device line, as the bytes the
    /// last COMMIT or the OPEN left describe them, and whether the file ends in a line the first WRITE of an EXTEND still has to end
    /// (<see cref="LineEndRule"/>), which a line this connector left open is not.</summary>
    private readonly record struct PageState(LinageControl.State Page, DeviceLine Device, bool PrintControl, bool LineEndOwed, bool LineEndedAhead, long? OpenLineEnd);

    private PageState CurrentPageState() => new(Linage.Snapshot(), _device, _printControl, _lineEndOwed, _lineEndedAhead, _openLineEnd);

    private PageState _pageSnapshot;

    private void TakePageSnapshot() => _pageSnapshot = CurrentPageState();

    private void RestorePageSnapshot()
    {
        Linage.Restore(_pageSnapshot.Page);
        (_device, _printControl, _lineEndOwed) = (_pageSnapshot.Device, _pageSnapshot.PrintControl, _pageSnapshot.LineEndOwed);
        (_lineEndedAhead, _openLineEnd) = (_pageSnapshot.LineEndedAhead, _pageSnapshot.OpenLineEnd);
    }
}
