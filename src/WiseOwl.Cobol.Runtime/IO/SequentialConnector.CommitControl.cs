// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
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
internal sealed partial class SequentialConnector : IJournalData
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
    /// <remarks>The entry step itself is <see cref="FileConnector.EnterPhysicalFile"/>'s, the same for every organization.</remarks>
    private protected override void LeaveEntry()
    {
        base.LeaveEntry();
        _adoptedKept = false;
    }

    /// <summary>The covered OPEN's journal step, under the entry mutex: an OPEN OUTPUT of an existing file begins the
    /// transaction if none stands (<see cref="FileJournal.StartState.Present"/>) and captures the file while the transaction
    /// is in its base phase (not yet replaced); the truncation is the writer's, after the capture (<see cref="HeldWriteStream"/>).
    /// An OPEN that creates the file (OUTPUT of an absent file, EXTEND or I-O of an absent OPTIONAL one) begins the transaction
    /// with no file at its start (<see cref="FileJournal.StartState.Absent"/>). Throws
    /// on a refusal: the OPEN answers '30' with the file unaffected. A journal this OPEN begins is <see cref="FileConnector._begunByOpen"/>
    /// until the OPEN ends, withdrawn by an unsuccessful one that did not change the file (<see cref="AbandonOpen"/>).</summary>
    private void BeginCoveredOpen(FileOpenMode mode, bool exists)
    {
        var journal = Journal;
        if (exists)
        {
            if (mode is not FileOpenMode.Output) return;
            journal ??= _begunByOpen = Transactions.Begin(HostPath, FileJournal.StartState.Present, EntryMutex);
            var held = HeldStream(FileMode.Open);
            if (!ClaimTheEnd()) throw new IOException($"another program has locked the whole of '{HostPath}', so no other name of the file would show that a transaction has replaced it");
            journal.Capture(FileJournal.CaptureVerb.OpenOutput, held);
        }
        else if (mode is FileOpenMode.Output || IsOptional && mode is FileOpenMode.Extend or FileOpenMode.IO)
            journal ??= _begunByOpen = Transactions.Begin(HostPath, FileJournal.StartState.Absent, EntryMutex);
    }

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
        if (mode is FileMode.CreateNew) _openChangedFile = true;
        ClaimWhatTheTransactionHas();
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
            _openChangedFile = true;   // the OPEN has changed the file: its journal stands for a fatal exception's ROLLBACK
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
            if (_begunByOpen is not null && !_openChangedFile) GiveUpTheEnd();   // the transaction that claims it is withdrawn with this OPEN
            (_kept, _adoptedKept) = (true, false);
            return;
        }
        if (!_kept) GiveBackHeld();
    }

    /// <summary>Give the handle back: its endpoint first (every byte unlocked while the handle is open), then
    /// the handle.</summary>
    private void GiveBackHeld()
    {
        try
        {
            GiveUpTheEnd();
            GiveUpRegions();
        }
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

    // ── The changes ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The append's journal step, the last before a WRITE's bytes reach the writer. A covered connector
    /// whose run unit has no transaction on the file takes, under the entry mutex, the entry step and the lock test (another
    /// live transaction holds the end: '51'), then begins the transaction (its journal header) and writes the <c>L</c> record,
    /// the committed length (<see cref="BeginAppending"/>); one whose transaction stands writes <c>L</c> at its first append and
    /// nothing after. A connector whose file lock admits another
    /// run unit's writer (<c>SHARING WITH ALL OTHER</c>) meets every other live transaction's END holding: '51'. Every lock test
    /// is <see cref="JournalLockTest(long?, Func{FileJournal.Holding, bool}, bool, Func{EntryMutex, RetryAttempt?})"/>'s, the statement's RETRY phrase applying. Returns the failing status, or null; throws on
    /// a refusal of the journal write (the statement answers '30'). <paramref name="release"/> is what the caller holds until its record is released to the operating
    /// environment (<see cref="UncoveredChangeGuard"/>), null when nothing is.</summary>
    private string? JournalAppend(out IDisposable? release)
    {
        release = null;
        if (ClaimIsOwed) return JournalLockTest(Journal!.Id, EveryHolding, underMutex: false, _claimAgain ??= ClaimAgain);
        bool sharing = HostFile.AdmitsAnotherWriter(HostShare);
        _staysInTheAreas = false;
        if (!CommitControlled)
        {
            if (!sharing) return null;
            _staysInTheAreas = !OtherConnectorsMayShare && !_rest.IsOn && !_lineEndOwed && !_writer!.WouldSend(_recordBytes);
            if (_staysInTheAreas && EnterTheAreas(out var refused))
            {
                release = _areasEntered ??= new AreasEntered(this);
                return refused;
            }
            _staysInTheAreas = false;
            return JournalLockTest(null, EveryHolding, EntryMutexUse.UntilTheRelease, _addAtTheEnd ??= AddAtTheEnd, out release);   // UncoveredChangeGuard, and the end of the file with it
        }
        var journal = Journal;
        if (journal is not { Replaced: true } and not { CommittedLength: not null }) Transactions.SendUnsent(this);   // before L is read, and before the mutex is held, which a send needs
        if (journal is null) return JournalLockTest(null, EveryHolding, underMutex: true, BeginAppending);
        if (!journal.Replaced && journal.CommittedLength is null)
        {
            if (sharing) return JournalLockTest(journal.Id, EveryHolding, underMutex: true, mutex => UnsentKeepsTheEnd(mutex!) ?? TakeTheEnd(mutex, journal));
            return TakeTheEnd(null, journal)?.Status;
        }
        return sharing ? JournalLockTest(journal.Id, EveryHolding, underMutex: false) : null;
    }

    // ── Records that wait in the areas ────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether this connector's areas keep a transaction from the end of the file (<see cref="Host.EntryMutex.HoldUnsent"/>). While they do, they may be sent at any
    /// moment and with no question: no transaction that would take the records back can have begun.</summary>
    private bool HasUnsent => _entry is { HoldsUnsent: true };

    /// <summary>The time in which nothing stays in the areas, because what was there kept a transaction out.</summary>
    private UnsentRest _rest;

    /// <summary>The WRITE whose record is to stay in the areas asks whether a transaction holds the end of the file, and the first record in empty areas takes the byte
    /// that keeps the next transaction from it, under the same hold of the mutex. False when the record may not wait: the host does not give the byte, or a transaction was refused
    /// because of the records that wait (<see cref="Host.EntryMutex.UnsentIsAwaited"/>).
    /// <paramref name="refused"/> is the status of a conflict, or null. Records that wait go out when this WRITE meets a transaction: it may be waiting for
    /// them.</summary>
    private bool EnterTheAreas(out string? refused)
    {
        bool has = HasUnsent;
        refused = has ? JournalLockTest(null, EveryHolding, underMutex: false)
            : AttemptJournalLockTest(null, EveryHolding, EntryMutexUse.None, _ => FirstRecordInTheAreas(out has), out _);
        if (refused is null) return has && _entry is not { UnsentIsAwaited: true };
        SendWaitingRecords();
        return true;
    }

    /// <summary>The first record in empty areas: the end of the file is held while the question is asked whether a transaction has it, by whatever name of the file, and until this
    /// connector has claimed that it has unsent records.</summary>
    private RetryAttempt? FirstRecordInTheAreas(out bool has)
    {
        has = false;
        var shared = (SharedAppendStream)_writer!.BaseStream;
        using var end = shared.TryHoldTheEnd(out _);
        if (end is not null && TransactionByAnotherName(shared) is { } conflict) return conflict;
        has = TakeUnsent();
        return null;
    }

    /// <summary>Whether a transaction can come to the file by a name whose lock file is not this connector's. The sign of its refusal (<see cref="Host.EntryMutex.AnnounceRefusal"/>) would be in
    /// that other lock file, and this connector would keep it out for as long as it writes. So nothing stays in the areas of such a file (<see cref="TakeUnsent"/>).</summary>
    private static bool HasAnotherName(SharedAppendStream shared) => HostFileIdentity.HasAnotherName(shared.Host.SafeFileHandle);

    /// <summary>The conflict with a transaction that has the end of the file and that the lock directory did not show (<see cref="EndClaim.Kind.Transaction"/>), asked under the hold of
    /// the end: it has the file by another name, or this connector, which may make no lock file there, looked before it began. Null when there is none.</summary>
    private RetryAttempt? TransactionByAnotherName(SharedAppendStream shared)
    {
        if (!EndClaim.StandsElsewhere(shared.Host.SafeFileHandle, EndClaim.Kind.Transaction)) return null;
        return Transactions.ClaimsTheEndOf(shared.Host) ? RetryAttempt.InRunUnit(FileStatusCode.RecordLocked) : RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked);
    }

    /// <summary>The last step before a record is sent, under the entry mutex where it can be had: no transaction has the end of the file, and none takes it before the record is there,
    /// because the end is held until the change is released (<see cref="ReleaseOfAnAppend"/>). Where the end is not to be had the write itself decides
    /// (<see cref="SharedAppendStream.HoldTheEnd"/>).</summary>
    private RetryAttempt? AddAtTheEnd(EntryMutex? mutex)
    {
        var shared = (SharedAppendStream)_writer!.BaseStream;
        if (shared.TryHoldTheEnd(out _) is not { } end) return null;
        if (TransactionByAnotherName(shared) is { } conflict)
        {
            end.Dispose();
            return conflict;
        }
        _endOfThisChange = end;
        return null;
    }

    /// <summary><see cref="AddAtTheEnd"/>, made once, and the hold it leaves.</summary>
    private Func<EntryMutex?, RetryAttempt?>? _addAtTheEnd;

    private IDisposable? _endOfThisChange;

    private ReleaseOfAnAppend? _releaseOfAnAppend;

    /// <summary>Gives back what a record that is sent was written under: the end of the file, and then the entry mutex.</summary>
    private sealed class ReleaseOfAnAppend(SequentialConnector connector) : IDisposable
    {
        public void Dispose()
        {
            var end = connector._endOfThisChange;
            connector._endOfThisChange = null;
            try { end?.Dispose(); }
            finally { connector._entry?.Release(); }
        }
    }

    /// <summary>Whether what is in the areas may wait there: the connector has the byte and the claim (<see cref="EndClaim.Kind.UnsentRecords"/>), or takes both under the holds it has, and
    /// no transaction was refused because of them (<see cref="UnsentRest"/>). A file with another name begins a rest, so the host is asked about its names once for each filling of the
    /// areas and once for each rest. A record for a device waits without: no transaction could take it back.</summary>
    private bool TakeUnsent()
    {
        if (_writer!.BaseStream is SharedAppendStream { IsOnADevice: true }) return true;
        if (HasUnsent) return !_entry!.UnsentIsAwaited;
        if (_rest.IsOn || _entry is not { IsHeld: true } entry) return false;
        var shared = _writer.BaseStream as SharedAppendStream;
        if (shared is not null && HasAnotherName(shared))
        {
            _rest.Begin();
            return false;
        }
        if (shared is { HasClaims: true }
            && (!shared.HoldsTheEnd || (_unsentClaim ??= EndClaim.Make(shared.Host.SafeFileHandle, EndClaim.Kind.UnsentRecords, out _)) is null)) return false;
        if (!entry.HoldUnsent())
        {
            GiveUpUnsentClaim();
            return false;
        }
        Transactions.NoteUnsent(this, has: true);
        return true;
    }

    /// <summary>Give the byte back when nothing waits any more.</summary>
    private void GiveUnsentBack()
    {
        if (!HasUnsent || _writer is { IsEmpty: false }) return;
        ForgetUnsent();
        _entry!.ReleaseUnsent();
    }

    /// <summary>The byte is about to go. A transaction it kept out is to find the connector at rest.</summary>
    private void ForgetUnsent()
    {
        GiveUpUnsentClaim();
        if (_entry!.UnsentIsAwaited) _rest.Begin();
        Transactions.NoteUnsent(this, has: false);
    }

    /// <summary>What says to the connectors by every name of the file that this one has unsent records, where the host has claims.</summary>
    private EndClaim? _unsentClaim;

    private void GiveUpUnsentClaim()
    {
        _unsentClaim?.GiveUp();
        _unsentClaim = null;
    }

    /// <summary>Send the whole records in this connector's input-output areas to the operating environment (<c>FileRegistry.ReleaseWaitingRecords</c>,
    /// <see cref="FileJournals.SendUnsent"/>); a refusal leaves them there.</summary>
    internal void SendWaitingRecords()
    {
        lock (_statement)
        {
            using (HoldToSend()) _writer?.TrySendWholeRecords();
            GiveUnsentBack();
        }
    }

    /// <summary>Held by every statement that can find or leave records in the areas (WRITE, CLOSE, and one that sends them), so that <see cref="SendIfAwaited"/> finds the
    /// connector between two statements: its writer, its endpoint of the entry mutex and its claims are then in the state that a statement left.</summary>
    private readonly Lock _statement = new();

    /// <summary><see cref="SendWaitingRecords"/> on another thread than the run unit's, when a transaction was refused because of the records, or could have been by a name that the file has
    /// got since (<see cref="HasAnotherName"/>), and the connector executes no statement. It waits for nothing: a statement in execution sends the records or finds the sign itself, and a mutex that is held is asked for at the next look.</summary>
    internal void SendIfAwaited()
    {
        if (!_statement.TryEnter()) return;
        try
        {
            if (!HasUnsent || !(_entry!.FindsUnsentAwaited() || _writer?.BaseStream is SharedAppendStream shared && HasAnotherName(shared)) || _entry.Hold(exclusive: true, wait: false) != RegionLockResult.Ok) return;
            try { _writer?.TrySendWholeRecords(); }
            finally { _entry.Release(); }
            GiveUnsentBack();
        }
        // No statement can report it. The records stay in the areas, and the statement that sends them next does.
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ObjectDisposedException) { }
        finally { _statement.Exit(); }
    }

    /// <summary>Hold the entry mutex to send what waits in the areas of a connector outside commit control, beside which another writer can be, as the WRITE that sends them
    /// does: a READ of another run unit then finds all of it or nothing, and no transaction begins while it goes out. The hold lasts as long as the write and asks for nothing else, no
    /// transaction either. Null when nothing waits or nobody else can write, and where the mutex cannot be had: the records go out all the same, because no two
    /// connectors add at one place without it either (<see cref="Host.SharedAppendStream"/>).</summary>
    private EntryMutexLease? HoldToSend() =>
        SendsBesideAnotherWriter && (_writer is { IsEmpty: false } || DeviceOnOpenLine) ? TryHoldEntry(exclusive: true) : null;

    private bool SendsBesideAnotherWriter => !CommitControlled && HostPath.Length != 0 && HostFile.AdmitsAnotherWriter(HostShare);

    /// <summary><see cref="HoldToSend"/> at the end of a process that closes no file (<see cref="RecordWriter.ReleaseAll"/>), on another thread than the run
    /// unit's: through an endpoint of its own, because the connector's is the run unit's thread's, and with a bounded number of tries, because the process has been told to
    /// end.</summary>
    private IDisposable? HoldToSendAtTheEnd()
    {
        if (!SendsBesideAnotherWriter) return null;
        var mutex = Medium.EntryMutex(HostPath);
        for (int attempt = 1; mutex.Hold(exclusive: true, wait: false) == RegionLockResult.Held && attempt <= SidecarLockFiles.PublishAttempts; attempt++)
            SidecarLockFiles.PauseBeforeRetry(attempt);
        return _sendersMutex = mutex;
    }

    /// <summary>The endpoint of <see cref="HoldToSendAtTheEnd"/>.</summary>
    private volatile EntryMutex? _sendersMutex;

    /// <summary>What a WRITE whose record stays in the areas holds to its end: a statement that then leaves nothing in them gives the byte back.</summary>
    private AreasEntered? _areasEntered;

    private sealed class AreasEntered(SequentialConnector connector) : IDisposable
    {
        public void Dispose() => connector.GiveUnsentBack();
    }

    /// <summary>The question of a transaction that is about to take the end of the file, under the entry mutex it holds in <paramref name="mutex"/>: the unsent records of
    /// another run unit are a conflict (§2023:9.1.13.8 GR1), because a ROLLBACK would cut off records whose WRITE was successful (§2023:14.9.51.4 GR12). Those of this run unit have
    /// gone out before (<see cref="JournalAppend"/>), so L counts them; one that the host refused to take is a conflict that no wait releases. A refusal leaves a sign for
    /// the other run unit (<see cref="UnsentRest"/>).</summary>
    private RetryAttempt? UnsentKeepsTheEnd(EntryMutex mutex)
    {
        if (Transactions.HasUnsent(this)) return RetryAttempt.InRunUnit(FileStatusCode.RecordLocked);
        switch (mutex.UnsentElsewhere())
        {
            case RegionLockResult.Ok: return null;
            case RegionLockResult.Held:
                if (_rest.SignIsDue()) mutex.AnnounceRefusal();
                return RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked);
            default: throw new IOException($"the host does not say whether another run unit has unsent records for '{HostPath}' (DOC-A.1-75)");
        }
    }

    /// <summary>The run unit's transaction takes the end of the file: its <c>L</c> is what the file holds now. A line that another connector left open is
    /// ended before L, so that it stays ended when the transaction is taken back. Beside another writer L is read under the hold of the end of the file: the host may show a part of a write
    /// in progress, and a ROLLBACK would leave that part.
    /// <para>Under the same hold the claims on the end are asked about and this transaction's is made (<see cref="EndClaim"/>). Unsent records of a connector by another name of the file,
    /// or another run unit's transaction there, are a conflict (§2023:9.1.13.8 GR1). Without one the transaction begins, unless <paramref name="journal"/> stands already.</para>
    /// <para>Another program's lock on the whole file covers the claim too, and is a conflict as well: a transaction without its claim would not be seen by a connector with another
    /// name of the file, and its ROLLBACK would take that connector's records.</para></summary>
    private RetryAttempt? TakeTheEnd(EntryMutex? mutex, FileJournal? journal)
    {
        long committed;
        var shared = _writer!.BaseStream as SharedAppendStream;
        var answer = RegionLockResult.Unavailable;   // nobody else can write, or the host has no claims: the file is known by its name alone
        using (shared?.TryHoldTheEnd(out answer))
        {
            if (answer == RegionLockResult.Held) return RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked);
            if (answer == RegionLockResult.Ok)
            {
                if (EndClaim.StandsElsewhere(shared!.Host.SafeFileHandle, EndClaim.Kind.UnsentRecords)) return RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked);
                if (_transactionClaim is null && TransactionByAnotherName(shared) is { HolderOutsideRunUnit: true } conflict) return conflict;
                if (!ClaimTheEnd()) return RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked);
            }
            try { journal ??= Transactions.Begin(HostPath, FileJournal.StartState.Present, mutex); }
            catch
            {
                GiveUpTheEnd();
                throw;
            }
            _writer.Flush();
            if (shared is not null) EndTheLineTheFileEndsIn()?.Dispose();
            committed = _held!.Length;
        }
        journal.NoteFirstAppend(committed);
        return null;
    }

    /// <summary>What says to the connectors by every name of the file that this run unit's transaction has the end of the file. It is held through <see cref="_held"/>, which outlives
    /// a CLOSE, until the transaction is over.</summary>
    private EndClaim? _transactionClaim;

    /// <summary>Claim the end of the file for the run unit's transaction, where the host has claims and another writer can be on the file. False when another program's lock covers
    /// the claim.</summary>
    private bool ClaimTheEnd()
    {
        if (_transactionClaim is not null || !NeedsAClaim) return true;
        _transactionClaim = EndClaim.Make(_held!.SafeFileHandle, EndClaim.Kind.Transaction, out var answer);
        if (_transactionClaim is not null) Transactions.NoteClaim(this, has: true);
        return answer != RegionLockResult.Held;
    }

    private bool NeedsAClaim => _held is not null && HostFile.AdmitsAnotherWriter(_heldShare) && HostRegionLocks.HasClaims(_held);

    /// <summary>The handle that <see cref="_held"/> is now claims the end when the run unit's transaction has it already (<see cref="TheTransactionHasTheEnd"/>). An OPEN whose handle does not
    /// get the claim leaves it to the next statement that changes the file (<see cref="ClaimIsOwed"/>).</summary>
    private void ClaimWhatTheTransactionHas()
    {
        _claimIsOwed = TheTransactionHasTheEnd && !ClaimTheEnd();
    }

    /// <summary>Whether the run unit's transaction has the end of the file: from an append, or with the whole file, which an OPEN of the transaction created or replaced.</summary>
    private bool TheTransactionHasTheEnd =>
        Journal is { Retired: false } journal && (journal.Replaced || journal.CommittedLength is not null || journal.Start is FileJournal.StartState.Absent);

    /// <summary>Whether another program's lock kept the claim from the handle that an OPEN took. The statements that change the file ask for it again and are not executed without it: '51',
    /// and the RETRY phrase applies.</summary>
    private bool ClaimIsOwed => _claimIsOwed && CommitControlled && TheTransactionHasTheEnd;

    private bool _claimIsOwed;

    private Func<EntryMutex?, RetryAttempt?>? _claimAgain;

    private RetryAttempt? ClaimAgain(EntryMutex? mutex)
    {
        _claimIsOwed = !ClaimTheEnd();
        return _claimIsOwed ? RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked) : null;
    }

    /// <summary>The transaction is over, or the handle that claims for it goes.</summary>
    private void GiveUpTheEnd()
    {
        if (_transactionClaim is null) return;
        Transactions.NoteClaim(this, has: false);
        _transactionClaim.GiveUp();
        _transactionClaim = null;
    }

    /// <summary>Whether the WRITE in progress leaves its record in the connector's areas, so that nothing of it reaches the file: it asks whether a transaction holds the
    /// end of the file, and needs no hold on the entry mutex, which a WRITE that sends the areas takes for all that is in them
    /// (<see cref="ReleaseRecord"/>). Only where no other connector is owed the record at once (<see cref="FileConnector.OtherConnectorsMayShare"/>), and only while the areas
    /// keep a transaction from the end of the file (<see cref="HasUnsent"/>).</summary>
    private bool _staysInTheAreas;

    /// <summary>About how many bytes the WRITE in progress adds to the areas: what decides whether it sends them (<see cref="_staysInTheAreas"/>).</summary>
    private int _recordBytes;

    /// <summary>Every live transaction holds the end of the file, so every holding meets a WRITE.</summary>
    private static readonly Func<FileJournal.Holding, bool> EveryHolding = static _ => true;

    /// <summary>The covered WRITE's first change, under the entry mutex its lock test holds (<see cref="JournalAppend"/>): the
    /// transaction begins and its <c>L</c> is read at this first append. Null, or the conflict with unsent records (<see cref="UnsentKeepsTheEnd"/>); throws on a
    /// refusal of the journal write (the statement answers '30').</summary>
    private RetryAttempt? BeginAppending(EntryMutex? mutex) =>
        UnsentKeepsTheEnd(mutex!) ?? TakeTheEnd(mutex, journal: null);

    /// <summary>The line END a CLOSE writes is a change to the file like a WRITE's (<see cref="CloseCore"/>): a line the last COMMIT left
    /// open ends here, so a ROLLBACK that opens the file again finds the line as the COMMIT left it (§2023:14.9.36.4 GR3) and the
    /// next record does not end it twice. Its journal step is the WRITE's (<see cref="JournalAppend"/>).
    /// <para>Beside another writer the line is ended only while the file still ends in it (<see cref="EndIsMine"/>): the connector whose record followed it has
    /// ended it already (<see cref="EndTheLineTheFileEndsIn"/>), and a line end written behind that record would be a line of its own. The question and the line end are
    /// one step under the hold of the end of the file, and under the entry mutex as well where it can be had, so the CLOSE never waits for a transaction and has no conflict to report: a transaction that has taken the end of the file ended this line
    /// before its L, and one that has not will count the line end. So a covered CLOSE that meets a conflict ends the line of the last COMMIT outside any
    /// transaction. Areas that keep a transaction from the end of the file need neither.</para></summary>
    private void EndTheOpenLine(RecordWriter writer)
    {
        if (HasUnsent || !HostFile.AdmitsAnotherWriter(HostShare))   // HasUnsent: the line is in the areas, or what is there follows it
        {
            if (CommitControlled && JournalAppend(out _) is { } refused) throw new IOException($"the CLOSE of '{HostPath}' could not end its open line: status '{refused}'");
            writer.Write(_lineEnd);
            return;
        }
        if (!EndIsMine) return;   // no transaction begins for nothing
        bool conflict = CommitControlled && JournalAppend(out _) is not null;
        using var held = conflict ? TryHoldEntry(exclusive: true) : null;   // else CloseCore's own hold (HoldToSend), or the transaction's
        using var end = ((SharedAppendStream)writer.BaseStream).HoldTheEnd();
        if (!EndIsMine) return;
        writer.Write(_lineEnd);
        writer.Flush();
        _closeEndedTheCommittedLine = conflict;
    }

    /// <summary>A CLOSE has ended the line of the last COMMIT outside any transaction (<see cref="EndTheOpenLine"/>): a ROLLBACK that opens the file again finds it ended, and
    /// the next record's advance has its first line behind it.</summary>
    private bool _closeEndedTheCommittedLine;

    /// <summary>Whether the file ends where this connector's last release ended, so that the line it left open is the file's last.</summary>
    private bool EndIsMine => HostFile.FileOf(_writer!.BaseStream) is { } file && (!file.CanSeek || file.Length == file.Position);

    /// <summary>The overwrite's journal step, before <see cref="OverwriteInPlace(Stream, long, ReadOnlySpan{byte}, string, bool)"/>
    /// writes the record at <paramref name="anchor"/>: a covered connector whose run unit has no
    /// transaction begins one under the entry mutex (another live transaction holding the record: '51'). A
    /// connector whose file lock admits another run unit's writer meets every other live transaction's holding of the record:
    /// '51'. Every lock test is <see cref="JournalLockTest(long?, Func{FileJournal.Holding, bool}, bool, Func{EntryMutex, RetryAttempt?})"/>'s, the statement's RETRY phrase applying. Returns the failing
    /// status, or null; throws on a refusal of the journal write (the statement answers '30'). <paramref name="release"/> is <see cref="JournalAppend"/>'s.</summary>
    private string? JournalTestOfRecord(long anchor, out IDisposable? release)
    {
        release = null;
        bool sharing = HostFile.AdmitsAnotherWriter(HostShare);
        bool HoldsTheRecord(FileJournal.Holding h) => h.HoldsRecord(_readOrdinal, anchor);
        if (!CommitControlled) return sharing ? UncoveredChangeGuard(HoldsTheRecord, out release) : null;
        if (ClaimIsOwed) return JournalLockTest(Journal!.Id, HoldsTheRecord, underMutex: false, _claimAgain ??= ClaimAgain);
        var journal = Journal;
        if (journal is null)
        {
            return JournalLockTest(null, HoldsTheRecord, underMutex: true, mutex =>
            {
                Transactions.Begin(HostPath, FileJournal.StartState.Present, mutex);   // it takes the end of the file at its first append
                return null;
            });
        }
        return sharing ? JournalLockTest(journal.Id, HoldsTheRecord, underMutex: false) : null;
    }

    /// <summary>The covered REWRITE's second question, with the record at <paramref name="anchor"/> held by the statement: its lock test gave the entry mutex back,
    /// so another transaction could rewrite the record between that test and the hold, and an image taken now would hold the change of that
    /// transaction. Null for an uncovered change, which keeps the mutex to its release.</summary>
    private RetryAttempt? RecordHeldMeanwhile(long anchor) =>
        CommitControlled && HostFile.AdmitsAnotherWriter(HostShare)
            ? FileJournal.Enter(Medium, HostPath, Journal?.Id, _entry).Conflict(h => h.HoldsRecord(_readOrdinal, anchor), Transactions.Of(HostPath)?.Id) : null;

    /// <summary>The image of the record the overwrite replaces: in the base phase of a covered connector's transaction
    /// the record's current <paramref name="length"/> bytes at <paramref name="anchor"/> are journaled and synced before they are
    /// overwritten, the first time the record is rewritten. After every refusal of the statement, because the image makes the
    /// record the transaction's until it ends. Throws on a refusal of the journal write (the statement answers '30').</summary>
    private void JournalImage(Stream stream, long anchor, int length)
    {
        if (!CommitControlled || Journal is not { } journal || !journal.NeedsImage(_readOrdinal, anchor)) return;
        byte[] image = new byte[length];
        long resume = stream.Position;
        stream.Seek(anchor, SeekOrigin.Begin);
        stream.ReadExactly(image);
        stream.Seek(resume, SeekOrigin.Begin);
        journal.NoteImage(_readOrdinal, anchor, image);
    }

    /// <summary>The question a READ asks before it retrieves its record: is it there, and does another live transaction hold it?
    /// <para><paramref name="recordIsThere"/>: a record that is not there has no lock to ask for or about (§2023:9.1.16 locks
    /// records), and a READ at the end of the file that did either would refuse the WRITE that brings the record. So the statement names the record to the lock
    /// table only when the file holds it and no live transaction appended it: such a record stays, whatever happens after the question. Both are read under the
    /// entry mutex, held shared as the retrieval holds it, because a rollback between them could take the record away again.</para>
    /// <para>A READ not IGNORING LOCK through a connector whose file lock admits another
    /// run unit's writer (<c>SHARING WITH ALL OTHER</c>, the one posture under which another transaction can live beside it)
    /// meets every other live transaction's holding of the record it would make available (the whole file once replaced, a
    /// record it rewrote, one it appended) with '51' (§2023:9.1.13.8 GR1), the statement's RETRY phrase applying, and a dead one's is settled before the READ.
    /// Null when the READ may proceed; a transaction can still change the record after that, so the retrieval asks again with the record's bytes in hand
    /// (<see cref="NextFrameNotHeld"/>).</para>
    /// <para>A host refusal of the settle (the file is read-only to this process, the medium refused a page) is the entry's host
    /// failure: '30', a permanent error as every statement's entry gives (<c>KeyedConnector.Enter</c>; §2023:9.1.13.6 GR1), never an
    /// exception out of the statement and never the dead change shown to the reader.</para></summary>
    internal string? ReadHoldingsGate(bool previous, bool ignoringLock, out bool recordIsThere)
    {
        recordIsThere = false;
        try
        {
            long ordinal = TargetReadOrdinal(previous);
            long start = _codec.ReadPosition;
            if (MovesBackward(previous) && !(ordinal > 0 && _reader is { BaseStream: { CanSeek: true } stream } && _codec.TryStartOf(stream, ordinal, out start)))
                return null;   // no record there, or none this form can position on: the READ's own answer
            if (!MeetsAnotherRunUnitsTransactions)
            {
                recordIsThere = HasDataAt(start);
                return null;
            }
            bool there = false;
            string status = RetryDiscipline.RetryLoop(() =>
            {
                using (TryHoldEntry(exclusive: false))
                {
                    var live = FileJournal.Enter(Medium, HostPath, Journal?.Id, _entry);
                    if (!ignoringLock && live.Any && live.Conflict(h => h.HoldsRecord(ordinal, start), Transactions.Of(HostPath)?.Id) is { } conflict) return conflict;
                    there = HasDataAt(start);
                    return RetryAttempt.InRunUnit(FileStatusCode.Success);
                }
            }, StatementRetry.Kind, StatementRetry.Amount, waiter: this);
            recordIsThere = there;
            return status == FileStatusCode.Success ? null : status;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return FileStatusCode.PermanentError; }
    }

    /// <summary>Whether a record starts at byte <paramref name="start"/>, where the last one ends: in every record form any byte there is part of one. The unread
    /// rest of a line is part of a record that is there, and a device that has no length (a FIFO) is asked by reading it.</summary>
    private bool HasDataAt(long start) =>
        _codec is LineRecordCodec { Remainder: not null } || _reader?.BaseStream is not { CanSeek: true } data || start < data.Length;

    /// <summary>The READ in progress found no record (<see cref="ReadHoldingsGate"/>) and asked for no lock. One that has come since is not made available: the
    /// statement runs again and asks (<see cref="MetAHeldRecord"/>).</summary>
    internal bool NoRecordWasThere { private get; set; }

    /// <summary>What the READ in progress does with a record another live transaction holds, as the statement's lock phrases say.</summary>
    internal HeldRecordRule OnHeldRecord { private get; set; }

    /// <summary>Whether the last READ step met a record another live transaction holds and made none available: the statement refuses it, or runs
    /// again after a wait or behind the record (<see cref="OnHeldRecord"/>).</summary>
    internal bool MetAHeldRecord { get; private set; }

    /// <summary>The file position indicator a READ found: the next record's place, the ordinal before it and whether a START set it.</summary>
    private readonly record struct ReadIndicator(long Position, long Ordinal, bool StartEstablished);

    /// <summary>The unsuccessful end of a READ step whose record another transaction holds: '51' with the file position indicator as the READ
    /// found it (§2023:14.9.30.4 GR10), or behind the record when the statement passes over it (GR22).</summary>
    private bool HeldByATransaction(ReadIndicator before)
    {
        if (OnHeldRecord is not HeldRecordRule.PassOver)
        {
            SeekToRecord(before.Position, before.Ordinal);
            _startEstablished = before.StartEstablished;
        }
        Status = FileStatusCode.RecordLocked;
        return false;
    }

    /// <summary>The next physical record as a READ may make it available: one that holds no change of a transaction that lives in another
    /// connector, and none of a transaction whose owner died (§2023:9.1.18.5). Null with <see cref="MetAHeldRecord"/> set for a record held
    /// against the READ, null without it at the end of the data.
    /// <para>The bytes and the answer who changed them are one step. The entry mutex is held shared from the first look to the last, so no transaction
    /// begins, is rolled back or is settled between them (each takes the mutex exclusively), and readers do not wait for each other. A transaction that
    /// was there at the first look can still rewrite or append while the record is read, so its holdings are read again after the bytes:
    /// its journal names a record before the record changes (R2, R3), hence bytes it changed are never delivered as committed ones. One
    /// that commits in between makes them so. A dead owner is settled by the first look, and one that died after it by the first look of another turn, which reads the
    /// record again. Where this host cannot hold the mutex the two looks alone protect the READ (DOC-A.1-75).</para>
    /// <para>A record that is in the connector's areas already needs no hold, for nothing is read from the file (<see cref="FrameInTheAreas"/>).</para></summary>
    private string? NextFrameNotHeld(out RecordExtents? extents)
    {
        if (!MeetsAnotherRunUnitsTransactions) return NextFrame(out _, out extents);
        if (FrameInTheAreas(out extents) is { } inTheAreas) return inTheAreas;
        while (true)
        {
            long start = _codec.ReadPosition;
            using (var entry = TryHoldEntry(exclusive: false))
            {
                FileJournal.Holdings live;
                try { live = FileJournal.Enter(Medium, HostPath, Journal?.Id, _entry); }
                catch (UnauthorizedAccessException refused) { throw new IOException(refused.Message, refused); }   // the settle's host failure is the READ's '30'
                var settled = live.Settled;
                if (settled.Count > 0) SeekToRecord(start, _readOrdinal);   // what the reader had taken from the file ahead of this record may hold what the settle took back
                string? frame;
                bool ownerDied = false;
                try { frame = NextFrame(out _, out extents); }
                catch (TornRecordException) when (OwnerDied()) { (frame, extents, ownerDied) = (null, null, true); }
                if (!ownerDied && (live.Any || entry is null)) ownerDied = OwnerDied();
                if (!ownerDied)
                {
                    if (frame is not null && NoRecordWasThere)
                    {
                        MetAHeldRecord = true;
                        extents = null;
                        return null;
                    }
                    _areasMetATransaction = live.Any;
                    long ordinal = _readOrdinal + 1;
                    if (OnHeldRecord is HeldRecordRule.Deliver
                        || !live.Live.Any(h => frame is null ? h.Whole : h.HoldsRecord(ordinal, start))) return frame;
                    MetAHeldRecord = OnHeldRecord is HeldRecordRule.Refuse || frame is not null;   // nothing to pass over at the end
                    if (frame is not null) _readOrdinal = ordinal;
                    extents = null;
                    return null;
                }

                bool OwnerDied()
                {
                    live = FileJournal.Look(Medium, HostPath, Journal?.Id, _entry, out var died);
                    return died is not null && died.Exists(id => !settled.Contains(id));
                }
            }
            SeekToRecord(start, _readOrdinal);
        }
    }

    /// <summary>Whether the connector's areas were filled while a transaction lived on the file. What it changed in them may since have been taken back
    /// (§2023:14.9.36.4 GR3), so the next READ fills them again.</summary>
    private bool _areasMetATransaction;

    /// <summary>The next record when it is whole in the connector's areas and no transaction has begun on the file since they were filled; null, with the reader as it
    /// was, when it is not known to be. The areas were filled under a hold that met no transaction, so what they hold is committed, and the question whether
    /// one has begun since is asked after the record is taken from them. A connector that owes its reader the file as it stands now has no record in its areas
    /// (<see cref="EnsureReaderCoherent"/>).</summary>
    private string? FrameInTheAreas(out RecordExtents? extents)
    {
        extents = null;
        if (_areasMetATransaction)
        {
            _areasMetATransaction = false;
            FillAgainFrom(_codec.ReadPosition);
        }
        if (AnotherRunUnitMayWrite || NoRecordWasThere || _entry is not { KnewNone: true } entry || _reader is not { BaseStream: { CanSeek: true } medium }) return null;
        long filledTo = medium.Position, start = _codec.ReadPosition;
        if (start >= filledTo) return null;
        string? frame;
        try { frame = NextFrame(out _, out extents); }
        catch (TornRecordException) { frame = null; }
        // A record that ends before the end of the areas was taken from them alone.
        if (frame is not null && medium.Position == filledTo && _codec.ReadPosition < filledTo && entry.NoTransactionSince()) return frame;
        FillAgainFrom(start);
        extents = null;
        return null;

        void FillAgainFrom(long position)
        {
            bool afterStart = _startEstablished;
            SeekToRecord(position, _readOrdinal);
            _startEstablished = afterStart;
        }
    }

    /// <summary>Whether another run unit's transaction can begin, and die, beside this reader while it is open: its file lock admits
    /// another run unit's writer, and it has a file to read (<c>SHARING WITH ALL OTHER</c>). Under any other posture
    /// no writer can open the file beside it, and the dead transactions that stood before its OPEN were settled by the OPEN
    /// (<c>FileConnector.EnterPhysicalFile</c>).</summary>
    private bool MeetsAnotherRunUnitsTransactions => HostFile.AdmitsAnotherWriter(HostShare) && HostPath.Length != 0 && _reader is not null;

    /// <summary>The journal arm of the lock test, under the statement's RETRY phrase (a holding that is held refuses with '51';
    /// §2023:14.7.9.3 GR4b: a record operation conflict is attempted again as GR1 to GR3 specify, and an attempt the
    /// holder permits makes the statement successful). Each attempt is one entry step (<see cref="FileJournal.Enter"/>,
    /// <paramref name="ownId"/> the connector's own transaction, which it never meets): a dead owner's transaction is settled,
    /// and a live one's holding that <paramref name="held"/> picks refuses the attempt (<see cref="FileJournal.Holdings.Conflict"/>:
    /// one of the run unit's own transactions, met through a connector no APPLY COMMIT names, is not waited for). With
    /// <paramref name="underMutex"/> the attempt holds the entry mutex (and <paramref name="proceed"/>, the first change, runs
    /// under it, so no other transaction begins between the test and the change) and gives it back before any wait, so a
    /// waiting statement never keeps another run unit's entry step out. Returns '51' (a RETRY's exhaustion status: '51', or
    /// FOREVER's '52' for the run unit's own holding), the status <paramref name="proceed"/> answered when the first change was
    /// refused (no conflict, so no RETRY), or null when the statement proceeds; throws on
    /// a refusal of the journal write (the statement answers '30').</summary>
    private string? JournalLockTest(long? ownId, Func<FileJournal.Holding, bool> held, bool underMutex, Func<EntryMutex?, RetryAttempt?>? proceed = null) =>
        JournalLockTest(ownId, held, underMutex ? EntryMutexUse.ForTheAttempt : EntryMutexUse.None, proceed, out _);

    /// <summary>How one attempt of the journal lock test holds the entry mutex.</summary>
    private enum EntryMutexUse
    {
        /// <summary>For the attempt's listing at most, and then shared: a covered connector whose own transaction stands (no other can begin beside it), or a WRITE
        /// that changes nothing in the file.</summary>
        None,

        /// <summary>For the attempt and the first change it runs, then given back (a covered connector's first change).</summary>
        ForTheAttempt,

        /// <summary>For the attempt and, on success, kept for the caller until its record is released (<see cref="UncoveredChangeGuard"/>);
        /// where this host cannot hold it, the attempt proceeds without it (DOC-A.1-75's waiting hold).</summary>
        UntilTheRelease,
    }

    private string? JournalLockTest(long? ownId, Func<FileJournal.Holding, bool> held, EntryMutexUse use, Func<EntryMutex?, RetryAttempt?>? proceed,
        out IDisposable? kept)
    {
        kept = null;
        // The common case, a file on which no transaction has begun, is decided here and allocates nothing: one question for a change that needs no hold, a
        // hold and its count for one that does.
        if (use != EntryMutexUse.ForTheAttempt && _entry is { KnewNone: true } known)
        {
            if (use == EntryMutexUse.None)
            {
                if (known.NoTransactionSince()) return null;
            }
            else if (TryHoldEntry(exclusive: true) is { } granted)
            {
                if (known.NoTransactionSince() && proceed?.Invoke(known) is null)
                {
                    kept = proceed is null ? granted : _releaseOfAnAppend ??= new ReleaseOfAnAppend(this);
                    return null;
                }
                granted.Dispose();
            }
        }
        return AttemptJournalLockTest(ownId, held, use, proceed, out kept);
    }

    private string? AttemptJournalLockTest(long? ownId, Func<FileJournal.Holding, bool> held, EntryMutexUse use, Func<EntryMutex?, RetryAttempt?>? proceed,
        out IDisposable? kept)
    {
        long? runUnitsOwn = Transactions.Of(HostPath)?.Id;
        IDisposable? keep = null;
        string status = RetryDiscipline.RetryLoop(() =>
        {
            EntryMutex? mutex;
            IDisposable? lease;   // what gives the mutex back: the connector's own endpoint stays open for the next statement
            switch (use)
            {
                case EntryMutexUse.ForTheAttempt: lease = mutex = Transactions.HoldEntryMutex(HostPath); break;
                case EntryMutexUse.UntilTheRelease: (lease, mutex) = (TryHoldEntry(exclusive: true), _entry); break;
                default: (lease, mutex) = (TryHoldEntry(exclusive: false), _entry); break;   // for the listing alone: what it finds is remembered (EntryMutex.NoteNoTransaction)
            }
            try
            {
                if (FileJournal.Enter(Medium, HostPath, ownId, mutex).Conflict(held, runUnitsOwn) is { } conflict) return conflict;
                if (proceed?.Invoke(mutex) is { } refused) return refused;
                if (use == EntryMutexUse.UntilTheRelease) (keep, lease) = (proceed is null ? lease : _releaseOfAnAppend ??= new ReleaseOfAnAppend(this), null);
                return RetryAttempt.InRunUnit(FileStatusCode.Success);
            }
            finally { lease?.Dispose(); }   // given back before any wait and on a refusal, so a waiting statement keeps no one out
        }, StatementRetry.Kind, StatementRetry.Amount, waiter: this);
        kept = keep;
        return status == FileStatusCode.Success ? null : status;
    }

    /// <summary>The change of a connector no APPLY COMMIT names, under a file lock that admits another run unit's writer: its
    /// lock test and its change are one step under the entry mutex, which
    /// <paramref name="release"/> holds until the caller has released the record to the operating environment (§2023:14.9.51.4 GR12,
    /// §2023:14.9.35.4 GR4). A test made outside it would leave a gap: another run unit's covered WRITE could begin its transaction and
    /// read its committed length L between this test and this write, so the record would land at or past L, outside every holding, and
    /// that transaction's ROLLBACK (or the settle after its death) would truncate it away: a record of a connector with no transaction,
    /// which GR19 (<i>"the added records follow the records present in the physical file when it was opened"</i>) and GR12 keep.
    /// Under the mutex a transaction begins either before the test, which then meets its END holding ('51', the RETRY phrase
    /// applying), or after the release, whose bytes its L then counts. A REWRITE is the same step: a transaction that begins
    /// before its release cannot image the record ahead of this connector's bytes, so its rollback never writes the change away.</summary>
    private string? UncoveredChangeGuard(Func<FileJournal.Holding, bool> held, out IDisposable? release) =>
        JournalLockTest(null, held, EntryMutexUse.UntilTheRelease, proceed: null, out release);

    /// <summary>The connector's endpoint on the entry mutex, kept from the first statement that needs it to the CLOSE (<see cref="GiveUpEntryMutex"/>): it holds the mutex
    /// exclusively for a change and shared for a retrieval, and remembers whether a transaction has begun on the file since the lock directory was last
    /// listed (<see cref="Host.EntryMutex"/>).</summary>
    private EntryMutex? _entry;

    /// <summary>What gives <see cref="_entry"/>'s hold back.</summary>
    private EntryMutexLease? _entryLease;

    /// <summary>Hold the entry mutex through <see cref="_entry"/>; null where this host cannot hold it (a lock directory the process may not create): the statement
    /// proceeds without it, DOC-A.1-75's rule for a waiting hold, and the next statement asks again.</summary>
    private EntryMutexLease? TryHoldEntry(bool exclusive)
    {
        _entry ??= Medium.EntryMutex(HostPath);
        return _entry.Hold(exclusive) == RegionLockResult.Ok ? _entryLease ??= new EntryMutexLease(_entry) : null;
    }

    /// <summary>Close <see cref="_entry"/>: the CLOSE of a connector, or the abandonment of its OPEN.</summary>
    private void GiveUpEntryMutex()
    {
        if (HasUnsent) ForgetUnsent();
        var entry = _entry;
        (_entry, _entryLease) = (null, null);
        entry?.Dispose();
    }

    /// <summary>Gives the entry mutex back to the other run units; disposing it again, or with the mutex not held, does nothing.</summary>
    private sealed class EntryMutexLease(EntryMutex endpoint) : IDisposable
    {
        public void Dispose() => endpoint.Release();
    }

    // ── What the registry's COMMIT and ROLLBACK ask of the connector ──────────────────────────────────────────────

    /// <summary>Release the writer's buffered records to the operating environment for the COMMIT, which syncs them. Throws on a
    /// refusal: the COMMIT is refused before its decision is written, the transaction intact.</summary>
    internal void FlushForCommit() => _writer?.Flush();

    /// <summary>The writer's buffered records before a ROLLBACK, which removes them with the transaction's other appends:
    /// released to the operating environment, or (the medium refusing them) discarded with the writer, which
    /// <see cref="AfterRollback"/> builds again over the restored file. Either way none of them survives the rollback.</summary>
    internal void FlushForRollback()
    {
        try { _writer?.Flush(); }
        catch (IOException)
        {
            _writer!.Abandon();
            _writer = null;            // its buffer is the transaction's own appends; it is never written
            _writerDiscarded = true;
        }
    }

    /// <summary>The ROLLBACK discarded the writer whose buffer the medium refused (<see cref="FlushForRollback"/>).</summary>
    private bool _writerDiscarded;

    /// <summary>The handle the COMMIT syncs the file through; null when the file is not there (a DELETE FILE removed it).</summary>
    internal FileStream? HandleForCommit => _held;

    /// <inheritdoc/>
    /// <remarks>The ROLLBACK writes the file through the kept handle; one a DELETE FILE closed is opened again for the purpose
    /// (and kept, when the connector is closed, until the ROLLBACK's end releases it).</remarks>
    FileStream IJournalData.Writable(bool create)
    {
        if (_held is { CanWrite: true } held) return held;
        GiveBackHeld();
        if (!Modes.IsOpen) _kept = true;
        return TakeHeld(create ? FileMode.OpenOrCreate : FileMode.Open, FileAccess.ReadWrite, Modes.IsOpen ? HostShare : _heldShare);
    }

    /// <inheritdoc/>
    /// <remarks>The file is about to be removed (a creation rolled back, <see cref="FileJournal.StartState.Absent"/>). The OPEN that created it was executed since the
    /// last COMMIT, so the connector is closed by now (<see cref="FileConnector.OpenedSinceTheCommit"/>) and gives back everything
    /// its CLOSE kept: a handle, or a Table 19 column the host publishes through one, refuses the removal.</remarks>
    void IJournalData.Release()
    {
        ReleaseKept();
        if (!Modes.IsOpen) GiveBackHeld();
    }

    /// <summary>The connector that stayed OPEN across its run unit's ROLLBACK, its OPEN the one that stood at the last COMMIT: an
    /// OUTPUT or EXTEND writer's next WRITE lands at the restored end; an I-O or INPUT reader keeps its file position indicator
    /// and its last-read anchors, its buffer re-read from the restored file; a print file's logical page is restored from the
    /// snapshot the last COMMIT or the OPEN took.</summary>
    internal void AfterRollback()
    {
        GiveUpTheEnd();
        if (!Modes.IsOpen) return;
        RestorePageSnapshot();
        if (_writerDiscarded)
        {
            _writerDiscarded = false;
            _writer = OpenWriter(FileMode.Append);   // over the kept handle, at the restored end
        }
        else if (_writer is not null && _held is { CanSeek: true } held && _writer.BaseStream is FileStream) held.Seek(0, SeekOrigin.End);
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
    /// <remarks>The records it has counted on the medium are counted again from the file's start (<see cref="PhysicalOrdinalOfRelease"/>):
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
        GiveUpTheEnd();
        _closeEndedTheCommittedLine = false;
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
        if (_closeEndedTheCommittedLine && DeviceOnOpenLine) (_device, _lineEndedAhead) = (DeviceLine.Fresh, true);
    }
}

/// <summary>What a READ does with a record of a sequential file that another live transaction holds.</summary>
internal enum HeldRecordRule
{
    /// <summary>A record operation conflict, '51', and the RETRY phrase (§2023:14.9.30.4 GR9).</summary>
    Refuse,

    /// <summary>ADVANCING ON LOCK: read and passed over (§2023:14.9.30.4 GR22).</summary>
    PassOver,

    /// <summary>IGNORING LOCK: made available, even if it is locked (§2023:14.9.30.4 GR12).</summary>
    Deliver,
}
