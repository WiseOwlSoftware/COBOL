// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// A sequential file under apply COMMIT. §2023:9.1.18.2:
/// <i>"Apart from sort-merge files and report writer files, any type of file on a mass storage device may be specified"</i>,
/// record sequential, line sequential and the print stream alike, so a covered connector's changes are its run
/// unit's transaction on the physical file (<see cref="FileJournal"/>, owned by the registry's
/// <see cref="FileJournals"/>), which COMMIT makes permanent and which ROLLBACK, the unconditional ROLLBACK of a fatal
/// exception (§2023:14.6.13.1.3 GR8) and an abnormal termination undo.
/// <para><b>The kept handle.</b> A covered connector takes one read-write host handle at its first OPEN after
/// the last COMMIT or ROLLBACK and keeps it, across its CLOSE (§2023:14.9.6.4 GR9: <i>"Except when the file is specified in an APPLY
/// COMMIT clause, the file lock and any record locks associated with the file connector referenced by file-name-1 are released
/// by the execution of the CLOSE statement"</i>) and across a re-OPEN, whose reader or writer is rebuilt over it, until the
/// COMMIT (§2023:14.9.7.4 GR4) or ROLLBACK (§2023:9.1.15) releases it (<see cref="ReleaseKept"/>); a DELETE FILE closes it before the file
/// is removed, and a creation opens it. The capture reads F through it and the restore writes F through it.</para>
/// <para><b>The changes.</b> A WRITE appends (<see cref="JournalAppend"/>, which journals the committed length at the first
/// append), a REWRITE overwrites in place (<see cref="JournalImage"/> journals the record it replaces), an OPEN OUTPUT of an
/// existing file truncates and a DELETE FILE removes it (both first capture the whole file: <see cref="BeginCoveredOpen"/>,
/// <c>DeleteFileStatement.Execute</c>), and a creation begins a transaction with no file at its start
/// (<see cref="FileJournal.StartState.Absent"/>).</para>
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
    /// would write the program's records to the unlinked file, where no reader of the path sees them. Unlike
    /// the keyed connector's kept state, nothing of the transaction lives in the handle: the journal is the registry's
    /// (<see cref="FileJournals"/>), so there is nothing to retire to it.</remarks>
    private protected override void RetireWhatWasKeptOfAnotherFile(FilePresence presence)
    {
        if (!HoldsKeptHandle) return;
        if (presence is FilePresence.Absent
            || (HostFile.IdentityOf(_held!.SafeFileHandle) is { } kept && HostFile.IdentityAt(HostPath) is { } now && kept != now))
            ReleaseKept();
    }

    /// <inheritdoc/>
    /// <remarks>Nothing of the transaction lives in the handle (the journal is the registry's, <see cref="FileJournals"/>),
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

    /// <summary>The covered OPEN's host handle: the handle its CLOSE kept, adopted when it was taken with this OPEN's
    /// share mode; otherwise a new READ-WRITE handle (READ alone for an INPUT OPEN the host refuses the write to, a later OPEN
    /// OUTPUT through it is then GR3's '37'), opened in <paramref name="mode"/>, which creates the file for a creation.</summary>
    private FileStream HeldStream(FileMode mode)
    {
        if (_held is { } held)
        {
            if (!_kept) return held;   // this OPEN's own already (the capture took it)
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

    /// <summary>Open the covered connector's handle on the medium. A handle taken <see cref="FileMode.CreateNew"/> made the file, which
    /// the OPEN that took it has then changed (<see cref="FileConnector._openChangedFile"/>); one the path already names is refused
    /// (<see cref="HostFile.IsAlreadyExists"/>).</summary>
    private FileStream TakeHeld(FileMode mode, FileAccess access, FileShare share)
    {
        _held = Medium.OpenConnectorStream(HostPath, mode, access, share, FileOptions.None);
        _heldShare = share;
        return _held;
    }

    /// <summary><paramref name="stream"/>, positioned at its start: a reader is rebuilt over a kept handle from the file's start.</summary>
    private static FileStream AtStart(FileStream stream)
    {
        stream.Position = 0;
        return stream;
    }

    /// <summary>The covered writer's stream over the kept handle: an OUTPUT re-open truncates it (after the capture,
    /// <see cref="BeginCoveredOpen"/>), an EXTEND re-open writes at its end, and a posture that admits another writer gets the
    /// repositioning stream (<see cref="HostFile.WriteStreamOf"/>, the one decision). The handle's host mode is the presence probe's:
    /// <see cref="FileMode.CreateNew"/> is a creation decided on an absent probe (an OUTPUT, or an EXTEND of
    /// an absent OPTIONAL file), refusing a file made since; <see cref="FileMode.Append"/> is the EXTEND of a file found present, whose
    /// handle is <see cref="FileMode.Open"/> and refuses a file removed since, where creating it would adopt a file that was never
    /// there (the OPEN is made again, <see cref="FileConnector.Open"/>); <see cref="FileMode.Create"/> is an OUTPUT, whose handle of a
    /// PRESENT file the capture took already (<see cref="BeginCoveredOpen"/>) and which otherwise meets a presence the host could not
    /// tell, where the file may be there and OUTPUT replaces it.</summary>
    private Stream HeldWriteStream(FileMode mode)
    {
        var held = HeldStream(mode switch
        {
            FileMode.CreateNew => FileMode.CreateNew,
            FileMode.Create => FileMode.OpenOrCreate,
            _ => FileMode.Open,
        });
        if (mode == FileMode.Create)
        {
            held.SetLength(0);
            held.Position = 0;
        }
        return HostFile.WriteStreamOf(mode == FileMode.Create ? FileMode.Open : mode, _heldShare, (_, _) => held);
    }

    /// <summary>Count through the covered connector's own handle (which refuses another handle under a share mode that admits no
    /// other connector), its position put back; otherwise through a bookkeeping handle of the medium.</summary>
    private T WithCountingStream<T>(Func<Stream, T> count)
    {
        if (CommitControlled && _held is { CanRead: true } held)
        {
            long position = held.Position;
            try { return count(held); }
            finally { held.Position = position; }
        }
        using var fs = Medium.OpenAuxiliary(HostPath, FileMode.Open, FileAccess.Read);
        return count(fs);
    }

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
    /// or the OPEN, and a reader fills its areas again.</summary>
    internal void AfterRollback()
    {
        if (!Modes.IsOpen) return;
        RestorePageSnapshot();
        if (_reader is { BaseStream.CanSeek: true } reader)
        {
            reader.BaseStream.Seek(_codec.ReadPosition, SeekOrigin.Begin);
            reader.DiscardBufferedData();
        }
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

    /// <summary>The COMMIT made the file's state the one a later ROLLBACK restores, the logical page's included.</summary>
    internal void AfterCommit()
    {
        TakePageSnapshot();
    }

    // ── The logical page's snapshot ──────────────────────────────────────────────────────────────────────────────

    /// <summary>The LINAGE page state (<see cref="LinageControl.State"/>) and the print stream's device line, as the bytes the
    /// last COMMIT or the OPEN left describe them, and whether the file ends in a line the first WRITE of an EXTEND still has to end
    /// (<see cref="EndTheLineTheFileEndsIn"/>), which a line this connector left open is not.</summary>
    private readonly record struct PageState(LinageControl.State Page, DeviceLine Device, bool PrintControl, bool LineEndOwed);

    private PageState CurrentPageState() => new(Linage.Snapshot(), _device, _printControl, _lineEndOwed);

    private PageState _pageSnapshot;

    private void TakePageSnapshot() => _pageSnapshot = CurrentPageState();

    private void RestorePageSnapshot()
    {
        Linage.Restore(_pageSnapshot.Page);
        (_device, _printControl, _lineEndOwed) = (_pageSnapshot.Device, _pageSnapshot.PrintControl, _pageSnapshot.LineEndOwed);
    }
}
