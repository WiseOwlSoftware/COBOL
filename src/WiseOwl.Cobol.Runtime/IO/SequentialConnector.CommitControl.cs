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
    /// <summary>The covered connector's host handle: the open connector's, or the one its CLOSE kept (<see cref="_kept"/>).</summary>
    private FileStream? _held;

    /// <summary>The share mode <see cref="_held"/> was taken with.</summary>
    private FileShare _heldShare;

    /// <summary>Whether the connector is closed with what a CLOSE under commit control keeps: <see cref="_held"/> (unless given
    /// back meanwhile), its endpoint and <see cref="_keptFileLock"/>.</summary>
    private bool _kept;

    /// <summary>Whether the OPEN in progress adopted the kept handle (so an unsuccessful OPEN gives it back to the kept state).</summary>
    private bool _adoptedKept;

    /// <summary>The Table 19 run-unit file lock a CLOSE under commit control kept, while <see cref="_kept"/>.</summary>
    private readonly KeptFileLockSlot _keptFileLock = new();

    /// <inheritdoc/>
    /// <remarks>The connector is under commit control and has a handle to keep (an absent OPTIONAL INPUT file has none).</remarks>
    internal override bool CloseKeepsLocks => CommitControlled && _held is not null;

    /// <inheritdoc/>
    private protected override FileShare? KeptHandleShare => _kept && _held is not null ? _heldShare : null;

    /// <inheritdoc/>
    private protected override KeptFileLockSlot? KeptFileLockSlot => _kept ? _keptFileLock : null;

    /// <inheritdoc/>
    /// <remarks>A covered connector's one handle serves every mode of the transaction, so it is opened READ-WRITE whatever the
    /// mode, an INPUT OPEN's included.</remarks>
    private protected override bool WillTakeWritableHandle(FileOpenMode mode) => CommitControlled && (_held?.CanWrite ?? true);

    /// <inheritdoc/>
    /// <remarks>A kept handle on a physical file the path does not name is given back: the path names another file (made after
    /// the kept one was removed or renamed away outside the run unit) or none (the kept one was removed or renamed away and nothing
    /// made in its place), and the OPEN is an ordinary OPEN of the file at the path, or of none (the keyed
    /// twin, <c>KeyedConnector.RetireWhatWasKeptOfAnotherFile</c>, asks the same two cases). A kept handle adopted on an absent path
    /// would write the program's records to the unlinked file, where no reader of the path sees them. Nothing of the transaction lives in the handle.</remarks>
    private protected override void RetireWhatWasKeptOfAnotherFile(FilePresence presence)
    {
        if (!HoldsKeptHandle) return;
        if (presence is FilePresence.Absent
            || (HostFile.IdentityOf(_held!.SafeFileHandle) is { } kept && HostFile.IdentityAt(HostPath) is { } now && kept != now))
            ReleaseKept();
    }

    /// <inheritdoc/>
    /// <remarks>Nothing of the transaction lives in the handle,
    /// so taking it back (<see cref="TakeHeld"/>, with the access and share mode it had) restores the file lock that its share mode
    /// expresses, and the Table 19 one is resumed beside it. An OPEN the probe let take its own handle leaves the
    /// kept state without one (<see cref="HeldStream"/> takes a new handle).</remarks>
    private protected override KeptHandleGiveBack? KeptGiveBack() =>
        _kept ? new HeldGivenBack(this, _held is { } held ? (held.CanWrite ? FileAccess.ReadWrite : FileAccess.Read, _heldShare) : null) : null;

    /// <summary>The kept handle as <see cref="KeptGiveBack"/> found it: its access and share mode (null: none was held); the kept
    /// Table 19 file lock is the base's half (<see cref="KeptHandleGiveBack"/>).</summary>
    private sealed class HeldGivenBack(SequentialConnector owner, (FileAccess Access, FileShare Share)? held)
        : KeptHandleGiveBack(owner._keptFileLock)
    {
        internal override void GiveHandleBack(bool forTheOpen) => owner.GiveBackHeld();

        private protected override void TakeHandleBack()
        {
            if (held is { } h && owner._kept && owner._held is null)
                try { owner.TakeHeld(FileMode.Open, h.Access, h.Share); }
                catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // the window: the kept state stays without its handle
        }
    }

    /// <inheritdoc/>
    private protected override void OpenEnded() => _adoptedKept = false;

    // ── The kept handle ─────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The covered OPEN's host handle: the handle its CLOSE kept, adopted when it was taken with this OPEN's share mode; otherwise a new READ-WRITE handle (READ alone for an INPUT
    /// OPEN the host refuses the write to; a later OPEN OUTPUT through it is then §2023:14.9.27.4 GR3's '37'), opened in <paramref name="mode"/>, which creates the file for a creation.</summary>
    private FileStream HeldStream(FileMode mode)
    {
        if (_held is { } held)
        {
            if (!_kept) return held;
            if (_heldShare == HostShare)
            {
                (_kept, _adoptedKept) = (false, true);
                return held;
            }
            GiveBackHeld();            // a share mode the kept handle was not taken with: the OPEN takes its own
            _kept = false;
        }
        try { return TakeHeld(mode, FileAccess.ReadWrite, HostShare); }
        catch (UnauthorizedAccessException) when (Modes.Mode is FileOpenMode.Input)
        {
            return TakeHeld(FileMode.Open, FileAccess.Read, HostShare);
        }
    }

    /// <summary>Open the covered connector's handle on the medium. One taken <see cref="FileMode.CreateNew"/> makes the file, and is refused where the path already names one
    /// (<see cref="HostFile.IsAlreadyExists"/>).</summary>
    private FileStream TakeHeld(FileMode mode, FileAccess access, FileShare share)
    {
        _held = mode is FileMode.CreateNew
            ? RunUnitChanges.Create(HostPath, LoggedOrganization.Plain, Open)
            : Open();
        _heldShare = share;
        return _held;

        FileStream Open() => Medium.OpenConnectorStream(HostPath, mode, access, share, FileOptions.None);
    }

    // ── The view ──

    /// <summary>The connector is open under commit control: what it changes waits in the run unit's transaction. One that was open when a clause came to name it is under it from its next OPEN on
    /// (§2023:12.4.6.3.4 GR2 lets no program do that).</summary>
    private bool IsCovered => CommitControlled && _held is not null;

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
        : Area.IsVarying ? new(RecordFormKind.Framed, 0) : new(RecordFormKind.Fixed, FixedRecordLength);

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
        if (IsCovered && _held is { CanRead: true } held)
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

    /// <summary>The last record read is one that the run unit's transaction added.</summary>
    private bool _lastReadIsAdded;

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
        (view.LineEnd, view.OpenLineEnd) = (_lineSequential ? new(Encoding.Latin1.GetBytes(_lineEnd), AdvancingDeclared || HasLinageClause) : null, _openLineEnd);

    /// <summary>The CLOSE keeps the handle, its endpoint and the run-unit file lock (§2023:14.9.6.4 GR9, §2023:14.9.7.4 GR4).</summary>
    private void KeepHeld()
    {
        _kept = true;
        _keptFileLock.Keep(KeepRunUnitFileLock());
    }

    /// <summary>The unsuccessful OPEN's handle: back to the kept state when this OPEN adopted it, otherwise given back.</summary>
    private void AbandonHeld()
    {
        if (_adoptedKept)
        {
            (_kept, _adoptedKept) = (true, false);
            return;
        }
        if (!_kept) GiveBackHeld();
    }

    /// <summary>Give the handle back: its endpoint first (every byte unlocked while the handle is open), then
    /// the handle.</summary>
    private void GiveBackHeld()
    {
        try { GiveUpRegions(); }
        finally
        {
            _held?.Dispose();
            _held = null;
        }
    }

    /// <summary>Give back what a CLOSE under COMMIT control kept (§2023:9.1.15: <i>"the file lock is removed by the COMMIT
    /// statement"</i>; §2023:9.1.18.5 at the run unit's end): the record locks published through the kept endpoint, the handle and
    /// the run-unit file lock. Nothing for a connector that is open (its handle is its OPEN's) or kept nothing.</summary>
    internal void ReleaseKept()
    {
        if (!_kept) return;
        _kept = false;
        try
        {
            if (Physical is { } physical && _regions is { } regions) physical.Locks.ReleaseThrough(regions);
            GiveBackHeld();
        }
        finally { _keptFileLock.Release(); }
    }

    /// <summary>Send the whole records in this connector's input-output areas to the operating environment (<c>FileRegistry.ReleaseWaitingRecords</c>); a refusal leaves them there, for the
    /// statement that sends them next.</summary>
    internal void SendWaitingRecords() => _writer?.TrySendWholeRecords();

    // ── What the registry's COMMIT and ROLLBACK ask of the connector ──────────────────────────────────────────────

    /// <summary>The handle the COMMIT brings the changes into the file through; null when the connector holds none.</summary>
    internal FileStream? HandleForCommit => _held;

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
            SeekToRecord(edge.Length, CountRecords(0, edge.Length));
            if (edge.LineEnd.Length > 0) (_codec as LineRecordCodec)?.StandBehindAnUndelimitedLine(edge.Length);
        }
        _lastReadIsAdded = false;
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
                long others = CountRecords(edge.Length, at) - (edge.LineEnd.Length > 0 ? 1 : 0);
                _codec.Shift(edge.First, at - edge.First);
                _readOrdinal += others;
            }
            else if (_codec.ReadPosition > edge.Length)
            {
                // Behind the line end that the view put behind the last line. The records of others may have ended it by another one.
                ((LineRecordCodec)_codec).StandBehindAnUndelimitedLine(edge.Length);
            }
        }
        _lastReadIsAdded = false;
        FillAgain();
    }

    /// <inheritdoc/>
    /// <remarks>An open connector goes on over the same handle, which is its own from now on: a writer adds its records to the file.</remarks>
    internal override void LeaveCommitControl()
    {
        bool wasCovered = Modes.IsOpen && IsCovered;
        base.LeaveCommitControl();
        if (!wasCovered) return;
        var held = _held!;
        _held = null;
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
            _writer = new RecordWriter(HostFile.WriteStreamOf(FileMode.Append, _heldShare, (_, _) => held), FileCharacterSet.Medium,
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
