// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// One governed RECORD statement, and the one writing of the ISO §2023:9.1.16 record-lock protocol of READ, WRITE, REWRITE and
/// DELETE on every organization: the connector the statement names, the lock metadata of its file control entry, the state of
/// the physical file and the RETRY phrase, held for the statement's length (<see cref="Begin"/> to <see cref="Dispose"/>), with
/// every question and action of the protocol a member here: the release at the beginning, the conflict check, the ceiling, the
/// grant and the completion rules. <see cref="FileRegistry"/>'s five governed entries open one and call its verb; who holds a
/// lock is <see cref="RecordLockTable"/>'s, and the operation on the file the connector's (<see cref="FileConnector.WriteOperation"/>
/// and its siblings).
/// </summary>
internal readonly struct GovernedStatement : IDisposable
{
    private readonly FileRegistry _registry;
    private readonly string _name;
    private readonly FileConnector _connector;
    private readonly ConnectorShare _share;
    private readonly PhysicalFileTable.State _file;
    private readonly FileRetryKind _retryKind;
    private readonly long _retryAmount;
    private readonly StoreStatement _statement;

    private GovernedStatement(FileRegistry registry, string name, FileConnector connector, FileRetryKind retryKind, long retryAmount,
        StoreStatement statement)
    {
        (_registry, _name, _connector, _retryKind, _retryAmount, _statement) = (registry, name, connector, retryKind, retryAmount, statement);
        _share = registry.Sharing.ShareOf(name);
        _file = registry.PhysicalOf(connector);
        _file.Locks.BeginStatement();
    }

    /// <summary>ENTER a governed statement of the connector registered as <paramref name="name"/>, the one preamble of the five
    /// governed entries: the connector's
    /// store statement (<see cref="FileConnector.BeginStatement"/>: one step to every other run unit), then the
    /// statement's RETRY phrase, handed to the connector for the statement's length (<see cref="FileConnector.StatementRetry"/>:
    /// the test of the transaction holdings applies it) and cleared by the disposal; then the lock metadata of the connector
    /// (§2023:12.4.5.9.4 GR1b.2 for a clause-less one, never an early exit) and the state of the file its last OPEN arbitrated
    /// (§2023:12.4.5.3 GR3 associates at the OPEN).</summary>
    public static GovernedStatement Begin(FileRegistry registry, string name, FileRetryKind retryKind, long retryAmount)
    {
        var c = registry.Require(name);   // unregistered = compiler defect, never an invented '30'
        var statement = c.BeginStatement();   // one step to every other run unit
        c.StatementRetry = (retryKind, retryAmount);
        try { return new GovernedStatement(registry, name, c, retryKind, retryAmount, statement); }
        catch
        {
            End(c, statement);
            throw;
        }
    }

    /// <summary>End the statement <see cref="Begin"/> opened: clears the RETRY phrase and the operand entry the statement named
    /// (<see cref="FileRegistry.NameOperandEntry"/>), then leaves the connector's store statement.</summary>
    public void Dispose()
    {
        try { _file.Locks.EndStatement(); }   // inside the store statement, as every lock is taken and given back
        finally { End(_connector, _statement); }
    }

    private static void End(FileConnector c, StoreStatement statement)
    {
        c.StatementRetry = default;
        c.NamedOperandEntry = null;
        c.FoundUnlocked = null;
        statement.Dispose();
    }

    // ── The four verbs ──────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The one governed READ: the record-lock protocol of <see cref="FileRegistry.ReadShared"/> (Format 1) and
    /// <see cref="FileRegistry.ReadKeyedShared"/> (Format 2), written once. The two
    /// formats differ only in how the record identified for access is named before the read
    /// (<see cref="ReadRetrieval.PeekRecordId"/>) and how it is retrieved (<see cref="ReadRetrieval.Retrieve"/>); the order of the lock legs is
    /// §2023:14.9.30.4 GR9/GR10/GR11 and §2023:12.4.5.9.4 GR6/GR7 for both, so a lock rule fixed here holds for both formats
    /// (the two formats share one body, so a fix lands once). <paramref name="advancingOnLock"/> is false for
    /// Format 2, whose general format has no ADVANCING phrase (§2023:14.9.30.2; §2023:14.9.30.3 SR6).</summary>
    public string Read(in ReadRetrieval read, FileRecordLock phrase, bool advancingOnLock, bool ignoringLock, out string image)
    {
        image = "";
        var c = _connector;
        c.RecordLockHeldBeforeRead = null;   // this READ has run no lock action yet (ApplyPostReadLockActions sets it)
        // §2023:14.9.30.4 GR11a / §2023:12.4.5.9.4 GR6: released by the execution of the statement, so before anything
        // can make it unsuccessful, exactly as the three mutating verbs do it.
        ReleasePriorRecordLocks();
        bool setsLock = _share.ReadSetsRecordLock(phrase) && LocksEffective;
        // What the retrieval does with a record of a sequential file another transaction holds (SequentialConnector.NextFrameNotHeld).
        var sequential = c as SequentialConnector;
        if (sequential is not null)
            sequential.OnHeldRecord = ignoringLock ? HeldRecordRule.Deliver : advancingOnLock ? HeldRecordRule.PassOver : HeldRecordRule.Refuse;
        bool held = false;   // the last retrieval refused a record for a transaction's holding
        while (true)
        {
            // The pre-read legs. ADVANCING ON LOCK takes neither peek nor conflict check: GR22 rules the
            // conflict condition out and its skip-scan below is post-read on every organization. Nor does a READ on a
            // connector whose permanent error is in effect (NoLockQuestion).
            string peek = advancingOnLock || NoLockQuestion(setsLock) ? "" : read.PeekRecordId(c);
            // A sequential file's transactions hold their records in their journals, and the retrieval has the last word on them. The
            // question is asked before it where the READ asks for or about the record's lock (a lock on a record a transaction holds would refuse
            // that transaction's own statements, and one on a record that is not there the WRITE that brings it), and after a refusal, where the RETRY
            // phrase waits.
            if (sequential is not null)
            {
                bool there = true;
                if ((held || peek.Length > 0) && !advancingOnLock && JournalConflict(read.Previous, ignoringLock, out there) is { } journaled)
                    return NoRecord(journaled, out image);    // GR10: nothing has moved
                sequential.NoRecordWasThere = peek.Length > 0 && !there;
                if (!there) peek = "";
            }
            if (peek.Length > 0)
            {
                if (!GrantAnswers(setsLock) && ConflictOnLockedRecord(peek, ignoringLock) is { } pre)
                    return NoRecord(pre, out image);      // GR10: nothing has moved, so a),c),d) hold by construction
                if (HoldingsConflict(peek, ignoringLock, out bool reevaluate) is { } heldInFile)
                    return NoRecord(heldInFile, out image);     // GR10: nothing has moved
                if (reevaluate) continue;   // a dead holder was rolled back: the record to read is named again
                if (PreflightReadLock(peek, setsLock) is { } predenied)
                {
                    c.ApplyUnsuccessfulReadPosition();   // §2023:12.4.5.9.4 GR7 unsuccessful → §2023:14.9.30.4 GR18
                    return NoRecord(predenied, out image);
                }
                if (GrantReadLockBeforeRetrieval(peek, setsLock) is { } taken)
                    return NoRecord(taken, out image);    // GR9/GR10: a record operation conflict; nothing has moved
            }
            string status;
            try { status = read.Retrieve(c, out image); }
            catch when (peek.Length > 0 && c.RecordLockHeldBeforeRead is not null)
            {
                ReleaseUnusedReadLockGrant(peek);   // a condition of the program's SELECT WHEN text ended the READ: no record is made available
                throw;
            }
            string recId = Succeeded(status) ? c.LastReadRecordId : "";
            if (peek.Length > 0 && recId != peek && c.RecordLockHeldBeforeRead is not null)
                ReleaseUnusedReadLockGrant(peek);           // the granted record was not made available
            held = sequential is { MetAHeldRecord: true };
            if (held) continue;                             // GR22: passed over; else asked again before the next retrieval, with RETRY
            if (!Succeeded(status)) return status;          // at end (GR24), invalid key (§2023:9.1.14), a mode failure
            if (advancingOnLock && !ignoringLock && c is KeyedConnector keyed && keyed.HeldByATransaction(recId)) continue;   // GR22
            // Nothing of this run unit's own is left to do for a READ that sets no lock on a file on which it holds none, and a lock of another run
            // unit is asked for after the retrieval by the skip-scan alone: the host is not asked a second time for any other READ.
            if (advancingOnLock ? !RecordLocksGovern : !LocksEffective && _file.Locks.Count == 0) return status;
            if (recId.Length == 0) return status;           // no record identity to govern
            // §2023:14.9.30.4 GR22: the one ADVANCING on lock skip-scan, reached by all three organizations. The
            // locked record has been read, so the file position indicator has advanced, which is exactly what
            // "as if the locked record were read" requires; the same READ statement then runs again.
            if (advancingOnLock && !ignoringLock && HolderOf(recId) != RecordLockHolder.None) continue;
            // The ceiling is tested at the earliest point the target record is known: before the read where the
            // peek ran (this call is then a no-op), and here on the two paths that take no peek, GR22's
            // skip-scan, whose record is settled only now, and a physical file holding no locks at all, where
            // only the run-unit limit could still deny. Either way it is the same one rule, and GR18's
            // invalidation is then the only way a position the retrieval advanced can stop naming a record this
            // unsuccessful READ never made available.
            if (peek.Length == 0 && PreflightReadLock(recId, setsLock) is { } denied)
            {
                c.ApplyUnsuccessfulReadPosition();
                return NoRecord(denied, out image);   // a 53/54 lock denial is an unsuccessful READ (§2023:12.4.5.9.4 GR7), no record available
            }
            if (peek.Length == 0) _registry.ReadLockWindow?.Invoke(_name);   // the test seam before the skip-scan's grant
            if (ApplyPostReadLockActions(recId, phrase, setsLock) is not { } refused) return status;   // GR11 b)/c)/d)
            // Only a grant no peek preceded can be refused here. GR22's skip-scan meets another run unit's lock taken
            // after its test exactly as it meets one taken before it: "as if the locked record were read and then the
            // same READ statement were executed".
            if (advancingOnLock && refused == FileStatusCode.RecordLocked) continue;
            c.ApplyUnsuccessfulReadPosition();
            return NoRecord(refused, out image);   // a refused grant makes no record available
        }

        // An unsuccessful READ makes no record available.
        static string NoRecord(string status, out string image)
        {
            image = "";
            return status;
        }
    }

    /// <summary>The governed WRITE (<see cref="FileRegistry.WriteShared"/>).</summary>
    public string Write(string image, int length, FileRecordLock phrase, Func<LinagePage>? page, WriteAdvance advance,
        RecordExtents? extents, bool nationalRecord, int namedEntry, bool implicitRecord)
    {
        var c = _connector;
        ReleasePriorRecordLocks();   // §2023:14.9.51.4 GR10 / §2023:12.4.5.9.4 GR6
        // GR11. Under commit control the WRITE's implied lock is the transaction's holding of the
        // record, written into the file by the WRITE itself, never a region byte that dies with the handle.
        bool wantLock = phrase == FileRecordLock.WithLock && LocksEffective && c is not KeyedConnector { CommitControlled: true };
        // A file of FIXED-length records carries a variable-length record in its fixed form (D-FRA (vi)).
        var (medium, mediumExtents) = c.Area.FixedForm(image, extents);
        string status;
        // GR11: the record's lock, held before the record is there. A WRITE that sets none has nothing to hold: no connector can have
        // locked a record that does not exist, and the general rules of WRITE state no conflict for one.
        using var hold = wantLock ? new RecordHold(this, setsLock: true) : null;
        using (new RecordStaging(c, hold, namedEntry, implicitRecord ? image : null))
            status = c.WriteOperation(medium, length, page, advance, mediumExtents, nationalRecord);
        if (Succeeded(status)) hold?.Keep();
        return status;
    }

    /// <summary>The governed REWRITE (<see cref="FileRegistry.RewriteShared"/>).</summary>
    public string Rewrite(string image, int length, FileRecordLock phrase, RecordExtents? extents, bool nationalRecord, int namedEntry,
        bool implicitRecord)
    {
        var c = _connector;
        // The record identity costs an allocation on the keyed organizations, so it is taken only when some
        // §2023:9.1.16 question can have a non-trivial answer; with no lock on the file and none to set, every arm
        // below is a no-op whatever the target is.
        string target = MutationTarget(image, extents);
        ReleasePriorRecordLocks(target);   // §2023:14.9.35.4 GR12a.2 (released at the beginning of the statement)
        // §2023:14.9.35.4 GR11: the one conflict check; GR14 then keeps the record, the record area and the file
        // position indicator untouched, which holds because nothing has been committed yet.
        if (target.Length > 0 && ConflictOnLockedRecord(target, ignoringLock: false) is { } conflict) return conflict;
        var (medium, mediumExtents) = c.Area.FixedForm(image, extents);   // D-FRA (vi), as Write
        bool setsLock = target.Length > 0 && phrase == FileRecordLock.WithLock && LocksEffective;
        // Post-conflict-check any surviving lock on the target is this connector's own: re-lock is idempotent per §2023:9.1.16
        // (a locked record "may be re-accessed by the same file connector that holds the lock"), so only a genuinely NEW
        // lock is gated.
        bool newLock = setsLock && !_file.Locks.IsHeld(target);
        string status;
        // GR11 / GR12c: the record is held from before the change; the lock the statement sets is kept at completion.
        using var hold = newLock || AnotherRunUnitMayLockTheRecord ? new RecordHold(this, newLock) : null;
        using (new RecordStaging(c, hold, namedEntry, implicitRecord ? image : null))
            status = c.RewriteOperation(medium, length, mediumExtents, nationalRecord);
        if (target.Length == 0 || !Succeeded(status)) return status;
        hold?.Keep();
        if (setsLock) return status;
        if (!_share.Multiple || phrase == FileRecordLock.WithNoLock)
            _file.Locks.Release(_name, target);                              // GR12a1 (single) / GR12b (multiple + NO LOCK)
        return status;
    }

    /// <summary>The governed DELETE RECORD (<see cref="FileRegistry.DeleteShared"/>).</summary>
    public string Delete(string keyedRecordImage, RecordExtents? areaExtents)
    {
        var c = _connector;
        string target = MutationTarget(keyedRecordImage, areaExtents);
        ReleasePriorRecordLocks(target);   // §2023:14.9.10.4 GR7a.2 (released at the beginning of the statement)
        // §2023:14.9.10.4 GR6: the one conflict check; GR6 b)/c) then leave the record present and the record
        // area unaffected, which holds because nothing has been committed yet.
        if (target.Length > 0 && ConflictOnLockedRecord(target, ignoringLock: false) is { } conflict) return conflict;
        string status;
        using var hold = AnotherRunUnitMayLockTheRecord ? new RecordHold(this, setsLock: false) : null;   // GR6, as Rewrite
        using (new RecordStaging(c, hold, RecordFormat.BySelectWhen, implicitRecord: null))
            status = c.DeleteOperation(keyedRecordImage, areaExtents);
        // GR7a1/GR7b: the deleted record's lock releases at completion, "if record locks are in effect and the file is
        // not subject to an active APPLY COMMIT clause": under one, the lock stays until COMMIT or ROLLBACK.
        if (target.Length > 0 && Succeeded(status) && c is not KeyedConnector { CommitControlled: true })
            _file.Locks.Release(_name, target);
        return status;
    }

    // ── The statements that only end record locks ───────────────────────────────────────────────────────────

    /// <summary>A READ whose record has just landed in the record area and whose OCCURS DEPENDING ON item then
    /// makes it too long is unsuccessful with '34' (§2023:9.1.13.6 item 4 b): <i>"A READ statement is unsuccessfully
    /// executed because the records are variable in length because of an OCCURS DEPENDING ON clause in the record
    /// in the associated record description entry and the associated DEPENDING ON item contains a value that makes
    /// the number of bytes in the record exceed the value specified or implied by the file description
    /// entry"</i>. The connector cannot see the record's layout: the generated READ evaluates the
    /// predicate where the record description is known and reports the outcome here, so the one I-O status
    /// assignment path assigns it (and, the connector being open, starts the permanent error of §2023:9.1.13.1).
    /// It is an unsuccessful READ, so §2023:14.9.30.4 GR18's "no valid record position" applies.
    /// Returns the status.</summary>
    public static string ReadExceedsRecordMaximum(FileRegistry registry, string name)
    {
        var c = registry.Require(name);
        // The governed READ already ran its record-lock actions (GR11 b)/c)/d), they speak of the successful execution)
        // before the verdict was known; an unsuccessful READ acquires none (the pre-flight denials above say the same),
        // so the record's lock goes back to what this READ found, released when the READ took it, kept when an earlier
        // READ WITH LOCK took it under multiple record locking (§2023:14.9.30.4 GR11b)/GR9: another connector's READ of it
        // must still answer '51'), and re-taken when GR11 b)'s NO LOCK release had given it up.
        if (c.RecordLockHeldBeforeRead is { } held && c.LastReadRecordId is { Length: > 0 } lockedId)
        {
            using var statement = c.BeginStatement();   // no lock is taken between another run unit's lock test and its change
            var st = registry.PhysicalOf(c);
            if (held) st.Locks.Acquire(name, lockedId, c);
            else st.Locks.Release(name, lockedId);
        }
        c.ApplyUnsuccessfulReadPosition();
        c.SetStatus(FileStatusCode.PermanentBoundary);
        return FileStatusCode.PermanentBoundary;
    }

    /// <summary>UNLOCK file [RECORD[S]] (§2023:14.9.47.4 GR1): release every record lock this connector holds and set
    /// status 00; UNLOCK of a file not open is status 42 (§2023:9.1.13.7 GR2). §2023:14.9.47.4 GR3 makes the I-O status
    /// update unconditional, so an unregistered name is a compiler defect and goes through <see cref="FileRegistry.Require"/>
    /// like every other entry: returning quietly would set no status and raise nothing for a statement that did
    /// nothing.</summary>
    public static void Unlock(FileRegistry registry, string name)
    {
        var c = registry.Require(name);
        if (c.Modes.Transition(FileOperation.Unlock) is { } notOpen) { c.SetStatus(notOpen); return; }
        // §2023:9.1.13.1: a permanent error in effect makes UNLOCK unsuccessful too, with the status that began it;
        // it releases nothing, like every statement the condition holds.
        if (c.PermanentErrorInEffect is { } stuck) { c.SetStatus(stuck); return; }
        registry.PhysicalOf(c).Locks.ReleaseAll(name);
        c.SetStatus(FileStatusCode.Success);
    }

    /// <summary>The hold OF A WRITE, REWRITE or DELETE on the RECORD it changes (<see cref="FileConnector.RecordHold"/>): taken by the
    /// organization before its change, so that the last test for another connector's lock and the change are one step
    /// (§2023:14.9.35.4 GR11, §2023:14.9.10.4 GR6; the test before the organization's own rules, <see cref="ConflictOnLockedRecord"/>, only orders
    /// the statuses).
    /// <para>For a statement that sets a NEW lock (§2023:14.9.51.4 GR11, §2023:14.9.35.4 GR12 c)) the hold is that lock, and it stands if the
    /// statement succeeds: setting it is part of the statement's operation (§2023:12.4.5.9.4 GR8), so no statement answers success
    /// without it. For any other it lasts as long as the change, and is no record lock: it meets no ceiling (GR7) and is
    /// not in the run unit's table. A record this connector has locked is held already, and one that was found unlocked in a statement no other run unit's
    /// can come into (<see cref="FileConnector.FoundUnlocked"/>) needs no hold.</para></summary>
    private sealed class RecordHold(GovernedStatement statement, bool setsLock) : IRecordHold, IDisposable
    {
        private string? _taken;

        /// <summary>The ceiling of §2023:12.4.5.9.4 GR7 for the lock the statement sets, which a statement evaluated again after a wait
        /// does not meet in its own lock.</summary>
        public string? Ceiling() => setsLock && _taken is null ? statement.LockCeilingRefusal() : null;

        public RetryAttempt Attempt(string recId)
        {
            if (recId.Length == 0 || _taken == recId || statement._file.Locks.HeldBy(statement._name, recId))
                return RetryAttempt.InRunUnit(FileStatusCode.Success);
            Dispose();   // a statement evaluated again may name another record
            if (setsLock)
            {
                var answer = statement.GrantAttempt(recId);
                if (answer.Status == FileStatusCode.Success) _taken = recId;
                return answer;
            }
            if (statement._file.Locks.IsHeld(recId)) return RetryAttempt.InRunUnit(FileStatusCode.RecordLocked);
            if (statement._connector.FoundUnlocked is { } unlocked && (unlocked == recId || unlocked == FileConnector.EveryRecord))
                return RetryAttempt.InRunUnit(FileStatusCode.Success);
            switch (RecordLockTable.HoldForChange(recId, statement._connector))
            {
                case RegionLockResult.Held: return RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked);
                case RegionLockResult.Ok: _taken = recId; break;
            }
            return RetryAttempt.InRunUnit(FileStatusCode.Success);
        }

        public void ChangeMade()
        {
            if (!setsLock) Dispose();
        }

        /// <summary>The statement succeeded: the lock it sets stands.</summary>
        public void Keep()
        {
            if (setsLock) _taken = null;
        }

        /// <summary>Give the record back: a lock the statement did not keep, or the hold of its change.</summary>
        public void Dispose()
        {
            if (_taken is not { } recId) return;
            _taken = null;
            if (setsLock) statement._file.Locks.Release(statement._name, recId);
            else RecordLockTable.EndChange(recId, statement._connector);
        }
    }

    /// <summary>What a WRITE, REWRITE or DELETE hands its organization beside the record, cleared when the operation ends:
    /// <para>its hold on the record (<see cref="FileConnector.RecordHold"/>), and the ceiling of the lock it sets
    /// (<see cref="FileConnector.CommitGate"/>).
    /// §2023:12.4.5.9.4 GR7's ceiling ('54' / '53') is the last check of such a statement, and the statement still fails before
    /// the file changes (§2023:14.9.51.4 GR15, §2023:14.9.35.4 GR14): the organization asks the gate once its own rules have passed,
    /// immediately before it changes the file. It is not asked ahead of the organization: a record that breaks GR14's size rule
    /// would answer '54' where DOC-A.1-104 (2) gives '44', and a permanent error in effect (§2023:9.1.13.1) is replayed by the
    /// organization before the gate is reached, so no lock is pre-flighted for that statement either;</para>
    /// <para>the record entry the statement named; and the record of an implicit WRITE or REWRITE as the program sent it, ahead of
    /// the fixed form, which is what its length is measured on.</para></summary>
    private readonly struct RecordStaging : IDisposable
    {
        private readonly FileConnector _connector;

        public RecordStaging(FileConnector connector, RecordHold? hold, int namedEntry, string? implicitRecord)
        {
            _connector = connector;
            connector.CommitGate = hold is null ? null : hold.Ceiling;
            connector.RecordHold = hold;
            connector.NamedRecordEntry = namedEntry;
            connector.ImplicitRecord = implicitRecord;
        }

        public void Dispose()
        {
            _connector.CommitGate = null;
            _connector.RecordHold = null;
            _connector.NamedRecordEntry = RecordFormat.BySelectWhen;
            _connector.ImplicitRecord = null;
        }
    }

    /// <summary>Whether <paramref name="status"/> is a successful completion (§2023:9.1.13.2, first digit 0).</summary>
    private static bool Succeeded(string status) => status.Length > 0 && status[0] == '0';

    // ── The rules of the protocol ───────────────────────────────────────────────────────────────────────────

    /// <summary>The one §2023:12.4.5.9.4 GR6 site (<i>"Execution of any I-O statement except START releases any
    /// previously locked record in that file for that file connector"</i>) for all four governed record verbs.
    /// The rule is tied to execution, not to success: §2023:14.9.30.4 GR11a restates it for READ without any
    /// success qualifier, and the standard qualifies deliberately elsewhere in the very same rule (GR11 b) "at
    /// the completion of the successful execution", GR11 c)/d) "a successfully accessed record"). It is written
    /// once, and not on the success side of its caller's guard, which would let an at-end or
    /// otherwise failing READ keep a lock the standard has already released.
    /// <para>GR7's multiple record locking releases nothing here: <i>"a file connector is permitted to have
    /// more than one record of a file locked"</i>. <paramref name="except"/> is the mutating verbs' target,
    /// whose own lock their statement rules release at completion instead (§2023:14.9.35.4 GR12a.1),
    /// §2023:14.9.10.4 GR7a.1).</para></summary>
    private void ReleasePriorRecordLocks(string? except = null)
    {
        if (_share.Multiple) return;                                              // §2023:12.4.5.9.4 GR7
        _file.Locks.ReleaseAll(_name, except);
    }

    /// <summary>Whether a governed statement asks no §2023:9.1.16 lock question before its verb: no record of the physical file
    /// is locked, or the connector's permanent error is in effect. §2023:9.1.13.1 keeps that condition <i>"in effect for all
    /// subsequent input-output operations on the file"</i>, and docs/conformance DOC-A.1-105 makes it outrank every other
    /// status the statement would have taken (a '51' for a record another connector holds among them) and says the
    /// statement <i>"does not touch the physical file"</i>: so no peek reads the record's identity from the file, no
    /// conflict check answers '51' or waits out a RETRY, and the verb replays the condition through its own precondition
    /// (<see cref="FileConnector.PermanentErrorReplay"/>). The READ peeks ask it here; the
    /// REWRITE and DELETE bodies reach it through <see cref="MutationTarget"/>, so the permanent-error half of the rule is
    /// written once, in <see cref="PermanentErrorOutranksLocks"/>.
    /// <para>A READ that sets a lock (<paramref name="readSetsLock"/>) asks the question even of a file that holds none: its
    /// grant is itself a conflict test, taken before the retrieval (<see cref="GrantReadLockBeforeRetrieval"/>),
    /// and another run unit can lock the record after "no record is locked" was answered.</para></summary>
    private bool NoLockQuestion(bool readSetsLock) => PermanentErrorOutranksLocks || (!readSetsLock && NoRecordIsLocked);

    /// <summary>The one writing of "A PERMANENT ERROR IN EFFECT ASKS NO §2023:9.1.16 LOCK QUESTION": the
    /// condition <i>"remains in effect for all subsequent input-output operations on the file"</i> (§2023:9.1.13.1) and
    /// docs/conformance DOC-A.1-105 makes it outrank the '51' a locked record would answer. Every governed verb's
    /// lock question, the READ peeks (<see cref="NoLockQuestion"/>) and the REWRITE / DELETE target
    /// (<see cref="MutationTarget"/>), begins here, before any lock table or host presence byte is consulted.</summary>
    private bool PermanentErrorOutranksLocks => _connector.PermanentErrorInEffect is not null;

    /// <summary>The lock identity of the RECORD a governed REWRITE or DELETE targets, taken in the one place either body
    /// takes it (§2023:14.9.35.4 GR11 "the record identified for rewriting", §2023:14.9.10.4 GR6 "the record identified for
    /// deletion"): "" when no §2023:9.1.16 question can have a non-trivial answer (<see cref="RecordLocksGovern"/>,
    /// which keeps the key- or ordinal-string allocation off the plain path) and while the connector's
    /// permanent error is in effect (<see cref="PermanentErrorOutranksLocks"/>: not even the host's presence byte is
    /// asked, and the verb then replays the condition through its own open-mode precondition,
    /// <see cref="FileConnector.MutationTargetRecordId"/>'s guard). A non-empty target therefore already means "no
    /// permanent error in effect", which the conflict check needs and does not re-test.</summary>
    private string MutationTarget(string image, RecordExtents? extents)
    {
        if (PermanentErrorOutranksLocks) return "";
        if (RecordLocksGovern) return _connector.MutationTargetRecordId(image, extents);
        NoteUnlocked(FileConnector.EveryRecord);
        return "";
    }

    /// <summary>Note that no other connector has <paramref name="recId"/> locked, when that stays true until this statement changes the record or waits
    /// (<see cref="FileConnector.FoundUnlocked"/>).</summary>
    private void NoteUnlocked(string recId)
    {
        if (_connector.IsAloneInStatement) _connector.FoundUnlocked = recId;
    }

    /// <summary>No record of this physical file is locked by ANY connector, so §2023:14.9.30.4 GR9's conflict
    /// condition (<i>"the record identified for access is locked by another file connector"</i>) cannot exist
    /// however the read is going to select its record. The governed reads then skip the pre-read peek entirely:
    /// it is a second run of the organization's GR21/GR32 selection, and on a walk whose selection is already
    /// linear in the position that doubles the cost of every read on a sharing-active file for an answer that
    /// is fixed.
    /// <para>It does not skip the §2023:12.4.5.9.4 GR7 ceiling, which the caller still tests after the retrieval:
    /// the run-unit limit counts locks on OTHER physical files, so an empty table here does not settle it. That
    /// is sound because GR7's denial is not the record operation conflict condition, so §2023:14.9.30.4 GR10a never
    /// governed it, GR18 does, and the caller applies GR18 by invalidating the position the retrieval
    /// advanced.</para>
    /// <para>Nor while a transaction may hold a record of the file IN THE FILE (a keyed store's HOLDINGS tree is not
    /// empty): those locks are pages, not region bytes, and the READ asks them through
    /// its peek (<see cref="HoldingsConflict"/>).</para></summary>
    private bool NoRecordIsLocked => _file.Locks.Count == 0 && !AnotherRunUnitMayLock && !_connector.HoldingsMayExist;

    /// <summary>Does a file connector of another run unit hold a lock on a record of this connector's physical
    /// file? Only possible when this connector publishes and tests record locks across run units
    /// (<c>RecordLocks</c>) and its own sharing mode admits another connector at all, under
    /// <c>SHARING WITH NO OTHER</c> nobody else is there (§2023:9.1.15 GR1, "exclusive access"), and §2023:12.4.5.9.4 GR3 makes
    /// the LOCK MODE clause of no effect, and then the host's presence byte answers it in one question. When it
    /// does, the hot-path shortcuts below that read "this run unit's table is empty" as "no record is locked" no
    /// longer hold, and the governed verbs ask the host about the record itself.</summary>
    private bool AnotherRunUnitMayLock =>
        _connector.HostSharing != FileSharing.NoOther && RecordLockTable.AnotherRunUnitHoldsLocks(_connector);

    /// <summary>Whether a file connector of another run unit can lock a record of the file between this statement's test and its change:
    /// this connector's sharing mode admits one and its handle carries the region locks. A connector of this run unit cannot,
    /// for the run unit executes one statement at a time.</summary>
    private bool AnotherRunUnitMayLockTheRecord => _connector.HostSharing != FileSharing.NoOther && _connector.RecordLocks is not null;

    /// <summary>The HOT-PATH gate of §2023:9.1.16 governance: is there ANY record-lock question for this
    /// statement to answer? Only two things can make one: some connector holds a lock on this physical file
    /// (so a conflict, a GR21 e)-style release or a self re-access is possible), or this connector may acquire
    /// one (<see cref="LocksEffective"/>). When neither holds, every governed action below is provably a no-op:
    /// the conflict check finds an empty table, the releases release nothing, and the acquisition arms are shut
    /// by <see cref="LocksEffective"/>.
    /// <para>It exists because governance is unconditional: every connector consults
    /// the physical file's lock table, so the overwhelmingly common case (a program whose files nobody shares)
    /// has to cost a <c>Count</c> test and nothing more. In particular it keeps
    /// <c>FileConnector.MutationTargetRecordId</c> and <c>LastReadRecordId</c> off the plain REWRITE / DELETE /
    /// READ paths, which on the keyed organizations allocate a key or an ordinal string per statement.</para></summary>
    private bool RecordLocksGovern => LocksEffective || !NoRecordIsLocked;

    /// <summary>Whether this connector sets record locks: §2023:12.4.5.9.4 GR1 a) and b) 1., with no LOCK MODE clause a
    /// SHARING clause/phrase means no record locks are set (and the implementor default here is likewise none);
    /// GR3, a connector open in the sharing-with-no-other mode has exclusive access, so its LOCK MODE has no
    /// effect. With no clause at all the posture is <see cref="ConnectorShare.ImplementorDefault"/>, whose
    /// <see cref="FileLockMode.None"/> takes the GR1 a)/b) 1. arm for the same reason.
    /// <para>It governs acquisition only. Conflict checks against locks OTHER connectors hold are never
    /// disabled: §2023:9.1.16 makes a locked record inaccessible to another file connector with no qualification
    /// on that connector's own lock mode, and §2023:12.4.5.9.4 GR1 a)/b) 1. are worded to say only that no locks are
    /// <b>set</b>. The governed verbs therefore never return to the ungoverned body when the connector is not in the
    /// posture map: that would leave this check unreached.</para>
    /// <para>determination. §2023:14.9.30.4 GR9, §2023:14.9.35.4 GR11 and §2023:14.9.10.4 GR6 each open <i>"If record
    /// locking is enabled for the … file connector"</i>, and §2023:14.9.30.4 GR7 sends that question to §2023:12.4.5.9.
    /// READ AS A PROPERTY OF THE ENVIRONMENT, the processor supports record locking (§2023:12.4.5.9.4 GR2) and the
    /// physical file is not open in the sharing-with-no-other mode (GR3), not as "this connector's own clause
    /// causes it to acquire locks". The rejected reading makes §2023:9.1.16's unqualified sentence false for any
    /// program that simply omits LOCK MODE, i.e. record locking would be unenforceable against exactly the
    /// programs it exists to constrain, and it would give GR1 a)'s narrow "no record locks are set" a scope its
    /// words do not have.</para></summary>
    // A connector that is not open has no sharing mode in effect (§2023:9.1.15, "The sharing mode specifies the
    // types of operations that may be performed on the shared physical file through other file connectors
    // throughout the duration of this OPEN") so it sets no record lock: its statement fails on its own
    // open-mode rule ('47'/'48'/'49') before any lock is reached.
    private bool LocksEffective => _file.Open.TryGetValue(_name, out var open) && _share.RecordLocksSetUnder(open.Sharing);

    /// <summary>The one RECORD-OPERATION-CONFLICT check, for every verb that states it and every
    /// organization: is the record identified by the statement locked by another file connector? The three
    /// statements word one rule identically (§2023:14.9.30.4 GR9 "the record identified for access", §2023:14.9.35.4 GR11
    /// "the record identified for rewriting", §2023:14.9.10.4 GR6 "the record identified for deletion") each
    /// continuing "the result of the operation depends on the presence or absence of the RETRY phrase" and each
    /// ending in the record operation conflict condition (§2023:9.1.13.8). (WRITE states none: §2023:9.1.13.8 GR1 is an
    /// attempt to ACCESS a record, the §2023:14.9.51.4 general rules define no such leg, and GR33/GR42 say the
    /// invalid-key checks ignore record locks.)
    /// <para>GR9 gives the answer in two delegated halves ("If the RETRY phrase is specified, additional
    /// attempts may be made to read the record as specified in the rules in 14.7.9" and "The I-O status is set
    /// in accordance with the rules for the RETRY phrase") so both go to <see cref="RetryDiscipline.RetryLoop"/>, and this
    /// method contributes only the conflict predicate and the status assignment. It must never name a status
    /// per retry form: in one run unit the holder cannot release mid-loop, so every form exhausts, but which
    /// status they exhaust to differs by form and by conflict class and is <c>RetryDiscipline.ExhaustionStatus</c>'s to
    /// decide. Returns the conflict status (already stored on the connector) or null when the operation may
    /// proceed. IGNORING LOCK short-circuits it, and only READ has that phrase: §2023:14.9.30.4 GR12 makes "the
    /// requested record … available, even if it is locked".</para>
    /// <para>every caller asks it before committing anything, that is what makes the three
    /// statements' "unchanged" rules (§2023:14.9.30.4 GR10 a)/d), §2023:14.9.35.4 GR14, §2023:14.9.10.4 GR6b) true by
    /// construction rather than by repair.</para></summary>
    private string? ConflictOnLockedRecord(string recId, bool ignoringLock)
    {
        if (ignoringLock) return null;                                       // §2023:14.9.30.4 GR12
        if (HolderOf(recId) != RecordLockHolder.None)
        {
            string conflict = ConflictAfterRetries(recId);
            if (conflict != FileStatusCode.Success) return Refuse(conflict);
        }
        NoteUnlocked(recId);
        return null;
    }

    /// <summary>Whether <see cref="GrantReadLockBeforeRetrieval"/> gives the answer <see cref="ConflictOnLockedRecord"/> would: the READ takes the record's lock, and no ceiling refuses it
    /// first (a locked record is '51' also for a connector that may set no more locks). Taking the lock is the test, so the host is asked once.</summary>
    private bool GrantAnswers(bool setsLock) => setsLock && _file.Locks.Preflight(_name, _connector) == FileStatusCode.Success;

    /// <summary>The status a record another connector holds leaves once the statement's RETRY phrase is spent, success when it
    /// was given back. Who holds it decides what a RETRY may wait for: a connector of this run unit cannot give the lock back
    /// while this statement waits, a connector of another run unit can, and the wait lets go of the store's statement mutex, or
    /// that run unit could never execute the statement that releases it.</summary>
    private string ConflictAfterRetries(string recId)
    {
        var statement = this;
        return RetryDiscipline.RetryLoop(
            () => statement.HolderOf(recId) switch
            {
                RecordLockHolder.None => RetryAttempt.InRunUnit(FileStatusCode.Success),
                RecordLockHolder.ThisRunUnit => RetryAttempt.InRunUnit(FileStatusCode.RecordLocked),
                _ => RetryAttempt.OutsideRunUnit(FileStatusCode.RecordLocked),
            },
            _retryKind, _retryAmount, waiter: _connector);
    }

    /// <summary>Who but this connector holds the lock on <paramref name="recId"/> (<see cref="RecordLockTable.HolderOf"/>).</summary>
    private RecordLockHolder HolderOf(string recId) => _file.Locks.HolderOf(_name, recId, _connector);

    /// <summary>The statement is unsuccessful with <paramref name="status"/>, a refusal the lock protocol decided: it is stored on the
    /// connector, which drops the '43' gate, and returned. Every caller decides before committing anything, so §2023:14.9.30.4
    /// GR10 a)/d) hold with no action at all.</summary>
    private string Refuse(string status)
    {
        _connector.SetStatus(status);
        return status;
    }

    /// <summary>The HOLDINGS half of a READ's lock test:
    /// a record a transaction changed is held IN THE FILE, not
    /// in the region, and a READ that does not ignore locks meets it with '51' while its owner lives (§2023:9.1.16: <i>"The
    /// implementor may specify circumstances other than a locked logical record that result in the return of a locked
    /// record status."</i>; DOC-A.1-152) (its RETRY phrase applying) and, through a writable handle, rolls a dead owner back at
    /// the test (<paramref name="reevaluate"/>: the record to read is named again). IGNORING LOCK tests nothing (§2023:14.9.30.4 GR12:
    /// it ignores a live owner's lock); a dead owner's change is not in the file for it either, because the statement's ENTRY
    /// settled every dead owner before any test ran (<c>KeyedConnector.Enter</c>; §2023:9.1.18.5). Returns the conflict
    /// status (already stored on the connector) or null. A SEQUENTIAL file's transactions hold their records in their journals
    /// instead (<see cref="JournalConflict"/>).</summary>
    private string? HoldingsConflict(string recId, bool ignoringLock, out bool reevaluate)
    {
        reevaluate = false;
        return !ignoringLock && _connector is KeyedConnector keyed && keyed.ReadHoldingsGate(recId, out reevaluate) is { } held
            ? Refuse(held) : null;
    }

    /// <summary>The journal half of a SEQUENTIAL READ's lock test:
    /// a record another live transaction on the file rewrote or appended is held in its journal, not in the region, so the
    /// record-lock tables (and the peek they gate) do not see it; a READ that does not ignore locks, through a connector whose
    /// file lock admits another run unit's writer, meets it with '51' (§2023:9.1.13.8 GR1; §2023:9.1.16's implementor-specified
    /// circumstance, DOC-A.1-152) and settles a dead owner's transaction first (<see cref="SequentialConnector.ReadHoldingsGate"/>).
    /// A connector whose permanent error is in effect
    /// asks no lock question (§2023:9.1.13.1). Returns the conflict status (stored on the connector) or null, and in
    /// <paramref name="recordIsThere"/> whether there is a record to ask about.</summary>
    private string? JournalConflict(bool previous, bool ignoringLock, out bool recordIsThere)
    {
        recordIsThere = true;
        return _connector is SequentialConnector sequential && !PermanentErrorOutranksLocks
            && sequential.ReadHoldingsGate(previous, ignoringLock, out recordIsThere) is { } held ? Refuse(held) : null;
    }

    /// <summary>The §2023:12.4.5.9.4 GR7 record-lock ceiling, tested against the record a READ has identified but not
    /// yet made available: <i>"Any I-O statement that attempts to obtain a record lock that would exceed either
    /// limit is unsuccessful and receives an I-O status that indicates that condition"</i> ('53'/'54',
    /// §2023:9.1.13.8 items 3/4). Returns the denial status (already stored on the connector) or null.
    /// <para>It is a pre-flight, not a post-read repair, and the same shape
    /// <see cref="Write"/> and <see cref="Rewrite"/> use. A '53'/'54' READ is unsuccessful
    /// but it is not the record operation conflict condition GR9 defines (that one is "the record identified
    /// for access is locked by ANOTHER file connector", where these two are this connector's own lock COUNT)
    /// so §2023:14.9.30.4 GR10a does not exempt it and GR18 applies in full: the file position indicator is set to
    /// indicate that no valid record position has been established. Denying after the physical step would leave a
    /// successfully-advanced position behind a failure status, and the next sequential READ would silently skip the
    /// record the denial had already consumed.</para>
    /// <para>A record this connector already holds is exempt: re-locking it changes no count (a conflict with
    /// another connector was refused before this point), exactly as the REWRITE arm reasons.</para>
    /// <para>The ceiling itself is <see cref="LockCeilingRefusal"/>'s, with the statement's RETRY phrase.</para></summary>
    private string? PreflightReadLock(string recId, bool setsLock) =>
        setsLock && recId.Length > 0 && !_file.Locks.IsHeld(recId) && LockCeilingRefusal() is { } refusal ? Refuse(refusal) : null;

    /// <summary>The one JUDGMENT OF the §2023:12.4.5.9.4 GR7 record-lock ceiling for a statement that requests a new
    /// lock, READ, WRITE and REWRITE alike: <see cref="RecordLockTable.Preflight"/>
    /// answers whether one more lock would exceed a limit, and <see cref="RetryDiscipline.RetryLoop"/> lands it. '53' and '54' are
    /// record operation conflict conditions on the standard's own definition (§2023:9.1.13.8 items 3/4, "Record
    /// operation conflict condition with unsuccessful completion"), and §2023:14.7.9.3 GR4 engages on any such
    /// condition, so the statement's RETRY phrase is applied to them here and not decided at three call sites.
    /// The attempt is <see cref="RetryAttempt.InRunUnit"/>: the count is this connector's and this run unit's own,
    /// which no re-attempt inside the executing statement can lower, so every form exhausts to the ceiling's own
    /// status (<c>RetryDiscipline.ExhaustionStatus</c> turns only a '51' under FOREVER into the deadlock '52'), the loop
    /// is the rule's one home, not a way to a different answer. The connector goes with its name: the commit posture's
    /// exemption from the ceiling is <see cref="RecordLockTable.Preflight"/>'s, stated once.
    /// <para>Returns the refusal, or null when the lock may be set; it acquires nothing. It is the
    /// <see cref="FileConnector.CommitGate"/> of a WRITE or REWRITE that requests a NEW record lock, which is set only when the
    /// statement has succeeded.</para></summary>
    private string? LockCeilingRefusal()
    {
        var statement = this;
        string status = RetryDiscipline.RetryLoop(
            () => RetryAttempt.InRunUnit(statement._file.Locks.Preflight(statement._name, statement._connector)), _retryKind, _retryAmount);
        return status == FileStatusCode.Success ? null : status;
    }

    /// <summary>The GRANT is the conflict test, taken before the retrieval. A READ that sets a
    /// lock on the record a peek named takes that lock here, before the position moves, and a refusal is the record operation
    /// conflict condition of §2023:14.9.30.4 GR9 like any other, so its RETRY phrase applies (§2023:14.9.30.4 GR9,
    /// <i>"If the RETRY phrase is specified, additional attempts may be made to read the record"</i>; the attempts are
    /// §2023:14.7.9.3's). The retrieval not having run, §2023:14.9.30.4 GR10a's <i>"The file position indicator is
    /// unchanged"</i> holds by construction. <see cref="ConflictOnLockedRecord"/> before it is a test
    /// and this a test-and-set: on a connector with no store statement (a sequential file, <see cref="FileConnector.BeginStatement"/>)
    /// another run unit can take the record between the two, and the host's refusal is the one answer that cannot be stale.
    /// Granting after the retrieval instead would make the same '51' keep the position or lose it, and honor RETRY or not, by
    /// timing alone. Records what the READ found in <see cref="FileConnector.RecordLockHeldBeforeRead"/> first, so an
    /// unsuccessful retrieval (<see cref="ReleaseUnusedReadLockGrant"/>) or a later '34' (<see cref="GovernedStatement.ReadExceedsRecordMaximum"/>)
    /// puts the lock back as it was. Returns the conflict status, stored on the connector, or null.</summary>
    private string? GrantReadLockBeforeRetrieval(string peek, bool setsLock)
    {
        if (!setsLock) return null;
        _connector.RecordLockHeldBeforeRead = _file.Locks.HeldBy(_name, peek);
        string granted = GrantAfterRetries(peek);
        if (granted == FileStatusCode.Success) return null;
        _connector.RecordLockHeldBeforeRead = null;   // this READ ran no lock action after all
        return Refuse(granted);
    }

    /// <summary>The status of taking the lock on <paramref name="peek"/>, the statement's RETRY phrase applied.</summary>
    private string GrantAfterRetries(string peek)
    {
        var statement = this;
        return RetryDiscipline.RetryLoop(() => statement.GrantAttempt(peek), _retryKind, _retryAmount, waiter: _connector);
    }

    /// <summary>One attempt to take the lock on <paramref name="recId"/>, with who refuses it.</summary>
    private RetryAttempt GrantAttempt(string recId)
    {
        _registry.ReadLockWindow?.Invoke(_name);   // the test seam at each attempt
        string status = _file.Locks.Acquire(_name, recId, _connector);
        // A '51' this run unit's table does not explain is the host's: another run unit holds the record.
        return status == FileStatusCode.RecordLocked && !_file.Locks.IsHeld(recId)
            ? RetryAttempt.OutsideRunUnit(status) : RetryAttempt.InRunUnit(status);
    }

    /// <summary>Give back a lock <see cref="GrantReadLockBeforeRetrieval"/> took for a record the retrieval then did not make
    /// available (an unsuccessful READ acquires no lock: GR11 speaks of the successfully accessed record), unless this
    /// connector already held it when the READ began.</summary>
    private void ReleaseUnusedReadLockGrant(string peek)
    {
        if (_connector.RecordLockHeldBeforeRead == false) _file.Locks.Release(_name, peek);
        _connector.RecordLockHeldBeforeRead = null;
    }

    /// <summary>The §2023:14.9.30.4 GR11 b)/c)/d) actions on the record a READ has just made available, shared by
    /// both governed formats: GR11 c)/d) set the lock (its ceiling already pre-flighted); GR11 b), under
    /// multiple record locking, WITH NO LOCK releases a lock this connector already held on the record accessed,
    /// "at the completion of the successful execution of the READ statement".
    /// <para>GR11 a)'s release is not here: it is tied to execution, so it fires at the top of the statement,
    /// see <see cref="ReleasePriorRecordLocks"/>.</para>
    /// <para>A refused grant is the READ's status, never dropped. A READ that answers success holds the
    /// lock it was required to set (§2023:14.9.30.4 GR11c, "the record lock associated with a successfully accessed record is
    /// set"; §2023:9.1.16). Where a peek named the record, <see cref="GrantReadLockBeforeRetrieval"/> already holds it, so this
    /// grant is the idempotent self re-lock. Where none did (§2023:14.9.30.4 GR22's skip-scan, which tests after the
    /// retrieval by its own model) the grant is the conflict test, and a refusal is returned for that caller to treat as a
    /// locked record. Returns that status, stored on the connector, or null when the READ holds what it set.</para></summary>
    private string? ApplyPostReadLockActions(string recId, FileRecordLock phrase, bool setsLock)
    {
        // What this READ found: so an unsuccessful verdict reached after these actions (ReadExceedsRecordMaximum) restores it.
        // (GrantReadLockBeforeRetrieval took it first when a peek named the record, before its own grant.)
        _connector.RecordLockHeldBeforeRead ??= _file.Locks.HeldBy(_name, recId);
        if (setsLock)
        {
            string granted = _file.Locks.Acquire(_name, recId, _connector);           // GR11 c)/d)
            return granted == FileStatusCode.Success ? null : Refuse(granted);
        }
        if (_share.Multiple && phrase == FileRecordLock.WithNoLock) _file.Locks.Release(_name, recId);   // GR11 b)
        return null;
    }
}
