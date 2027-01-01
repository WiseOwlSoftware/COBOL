// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// One OPEN of one file connector (ISO §2023:14.9.27), and the one writing of what an OPEN does before and after the
/// connector's own <see cref="FileConnector.Open"/>: the association with the physical file, the sharing rules' admission
/// (<see cref="SharingPolicy.Refusal"/>), the RETRY phrase, the LINAGE page and the tape phrases. <see cref="FileRegistry"/>'s three
/// OPEN entries each make one and <see cref="Execute"/> it; a ROLLBACK makes one to open a file again as it was at the last
/// COMMIT (<see cref="MakeAgain"/>).
/// </summary>
/// <param name="registry">The run unit's open-file table.</param>
/// <param name="name">The registered connector the statement names.</param>
/// <param name="mode">The open mode the statement writes.</param>
/// <param name="sharingOverride">The statement's SHARING phrase, or null.</param>
/// <param name="page">The executing element's LINAGE operand values, or null when its FD has no LINAGE clause.</param>
internal sealed class OpenStatement(FileRegistry registry, string name, FileOpenMode mode, FileSharing? sharingOverride,
    Func<LinagePage>? page)
{
    /// <summary>The one OPEN dispatch (ISO §2023:14.9.27). Every OPEN (phrase-bearing or plain) arbitrates against
    /// the physical-file registry, because §2023:9.1.15's gate is written over the physical file and not over the
    /// connectors that opted in: <i>"Before access to a shared physical file is allowed through an OPEN statement,
    /// the sharing mode and the open mode of that OPEN statement shall be allowed by ALL OTHER FILE CONNECTORS
    /// that are currently associated with the physical file"</i>. If the table were an opt-in overlay consulted
    /// only for connectors carrying a SHARING/LOCK MODE clause, declaring <c>SHARING WITH NO OTHER</c> would make a file
    /// strictly LESS protected than declaring nothing: the clause would turn the connector's OS handle shareable and
    /// then hand arbitration to a table that could not see the plain connector coming.
    /// <para>The RETRY discipline wraps the whole attempt (§2023:14.7.9.3): with no RETRY phrase GR4a makes no further
    /// attempt, so the plain <see cref="FileRegistry.Open"/> is the same code path with <see cref="FileRetryKind.None"/>. The
    /// GC-deferred per-object close drains first, on this (mutator) thread, for both entries, not
    /// only the plain one.</para>
    /// <para>A SHARING or RETRY phrase registers no record-locking posture. Whether the opened
    /// connector is a record-locking participant is derived at <see cref="Attempt"/> from the posture the
    /// file control entry registered and the sharing mode this open is arbitrated under
    /// (<see cref="ConnectorShare.RecordLocksSetUnder"/>); an OPEN phrase can change the mode but cannot write a LOCK MODE clause, and
    /// §2023:12.4.5.9.4 GR1b.1 says that with a SHARING phrase and no LOCK MODE clause <i>"no record locks are set"</i>.
    /// The phrase registers no lock-less posture on the spot, which would make the connector a participant (and so
    /// pay the whole-file record count of a sequential <c>OPEN EXTEND</c>) for the life of the run unit.</para>
    /// <para><paramref name="tape"/> carries the statement's WITH NO REWIND phrase, applied by
    /// <see cref="NoRewindPhraseEffect"/> after the arbitrated open. It rides here rather than at either entry
    /// point because SHARING/RETRY and NO REWIND are independent phrases of one general format (§2023:14.9.27.2), so
    /// an OPEN may write both and the '07' overlay has to reach the arbitrated path as well as the plain one.
    /// The overlay is self-guarding: §2023:14.9.27.4 GR25a owns an unsuccessful open's status, so
    /// <see cref="NoRewindPhraseEffect"/> writes '07' only over a status whose first digit is '0'.</para></summary>
    public void Execute(FileRetryKind retryKind, long retryAmount, OpenTapePhrase tape, string assign, bool assignDynamic)
    {
        registry.DrainPendingObjectCloses();   // reclaim any GC-finalized per-object connectors on this (mutator) thread first
        registry.NoteOwing();
        try { ExecuteArbitrated(retryKind, retryAmount, tape, assign, assignDynamic); }
        finally { registry.SettleOwing(); }   // an OPEN that opened nothing (status 35, 41, a refused association) owes nothing
    }

    private void ExecuteArbitrated(FileRetryKind retryKind, long retryAmount, OpenTapePhrase tape, string assign, bool assignDynamic)
    {
        if (RefusedAsAlreadyOpen()) return;   // §2023:14.9.27.4 GR2: before anything below touches the connector
        registry.ReleaseWaitingRecords();   // the file this OPEN reads or adds to may be one another connector is writing
        // §2023:14.9.27.4 GR26 → §2023:12.4.5.3 GR3, and before the Table-19 arbitration: a sharing conflict is defined
        // over "another file connector" holding the PHYSICAL FILE this OPEN names (§2023:9.1.13.9), so the association
        // this statement establishes has to stand before the physical-file table is consulted. Outside the RETRY
        // loop: data-name-1's content is read once per OPEN statement (GR3 b), not once per retry attempt.
        // One call site for every entry point: the plain Open and OpenShared both execute here.
        if (!Associate(assign, assignDynamic)) return;
        // The REVERSED phrase reaches the connector before its OPEN body runs, because the position it asks for
        // needs a record count, and nothing after a successful open may read the physical file (the rule
        // below, in Attempt). Set on every open, so it describes this statement only.
        if (registry.Require(name) is SequentialConnector sequential)
        {
            sequential.ReversedRequested = tape == OpenTapePhrase.Reversed;
            // The executing element's LINAGE operands are null exactly when its FD has no LINAGE clause
            // (LinageArg), and a LINAGE file's line end is the host newline, not the record sequential print
            // stream's line feed (SequentialConnector.SelectLineEnd).
            sequential.HasLinageClause = page is not null;
        }
        // Attempt sets the connector status on the terminal attempt, and RetryLoop lands an exhausted
        // retry on the conflict's own status (§2023:14.7.9.3 closing paragraph → §2023:9.1.13.9 GR1 = '61'), so there is
        // nothing left to override afterwards, no `if (status == Deadlock) SetStatus(…)` line is needed
        // to re-assert a '52', which RetryLoop never manufactures.
        _ = RetryDiscipline.RetryLoop(Attempt, retryKind, retryAmount);
        // The one tape-phrase effect site, one arm per §2023:14.9.27.2 alternative and never a second copy.
        // Both arms run after the arbitrated open
        // because both describe what the OPEN leaves behind (a status overlay and a file position) and both
        // are self-guarding on an unsuccessful open, whose status and whose "file is not affected" §2023:14.9.27.4
        // GR25 a) owns.
        switch (tape)
        {
            case OpenTapePhrase.NoRewind: NoRewindPhraseEffect(); break;
            case OpenTapePhrase.Reversed: ReversedPhraseEffect(); break;
        }
    }

    /// <summary>§2023:14.9.27.4 GR2 is decided first, and alone: <i>"The file connector referenced by
    /// file-name-1 shall not be open. If it is open, the execution of the OPEN statement is unsuccessful and the I-O
    /// status associated with file-name-1 is set to '41'"</i>, and GR25: <i>"If the execution of the OPEN statement is
    /// unsuccessful, the file is not affected"</i>. An OPEN of an open connector therefore reaches nothing the OPEN
    /// would otherwise establish, no Table 19 arbitration (which would answer '61' over GR2's '41' when a sibling
    /// connector's mode refused the new request; GR2 precedes the sharing rules, docs/conformance DOC-A.1-104),
    /// no record-locking posture from an OPEN phrase, no REVERSED or LINAGE request, no physical-file association and
    /// no sharing mode: none of those is written onto the still-open connector before
    /// <see cref="FileConnector.Open"/> refuses it, or the unsuccessful OPEN would change how the open file shares, locks
    /// and releases its records. The answer itself is the connector's own already-open arm (its §2023:9.1.13.1 permanent
    /// error replay first, else '41').</summary>
    private bool RefusedAsAlreadyOpen()
    {
        var c = registry.Require(name);   // an unregistered name is a compiler defect and loud
        if (!c.Modes.IsOpen) return false;
        _ = c.Open(mode);
        return true;
    }

    /// <summary>
    /// ISO §2023:12.4.5.3 GR3, reached from §2023:14.9.27.4 GR26 (the one place a statement establishes the connector's
    /// association with a physical file, with exactly one caller) <see cref="Execute"/>, the single OPEN dispatch
    /// that <see cref="FileRegistry.Open"/>, <see cref="FileRegistry.OpenTape"/>, <see cref="FileRegistry.OpenShared"/> and the emitted SORT/MERGE
    /// implicit opens (§2023:14.9.40.4 GR12a/GR15a, §2023:14.9.24.4 GR7a) all funnel through. <see cref="DeleteFileStatement"/> does not
    /// associate: §2023:12.4.5.3 GR3's list of associating statements is closed (OPEN, SORT, MERGE), so it reads the
    /// standing association and takes §2023:14.9.10.4 GR14's '05' when there is none. Returns false when the association
    /// could not be made: the connector then carries the
    /// §2023:9.1.13.6 GR2 '31' status and the statement does not proceed, GR3's closing sentence, "the OPEN, SORT, or
    /// MERGE statement is unsuccessful".
    /// <para>An unregistered name falls through to the caller's own <see cref="FileRegistry.Require"/>, which reports the compiler
    /// defect loudly; this method never invents a status for one.</para>
    /// <para>The specification is the STATEMENT'S argument, rendered by the emitter from the file control entry of
    /// the runtime element executing this OPEN, never connector state. GR3 a) and b) both name that element, and one
    /// file connector can be described by several of them (§2023:13.18.22.4 GR4 a: an EXTERNAL file connector is one object
    /// per run unit); a connector-held source would answer with whichever element installed it last.</para>
    /// </summary>
    private bool Associate(string assign, bool assignDynamic)
    {
        if (!registry.Connectors.TryGetValue(name, out var c)) return true;
        if (c.Associate(assign, assignDynamic) is { } failed)
        {
            c.SetStatus(failed);   // '31' - the status assignment is also the §2023:15.28.4 RV2a access record
            return false;
        }
        // What the CLOSE kept belongs to the physical file it was kept on (§2023:9.1.15, §2023:14.9.7.4 GR4): the
        // association has just moved to another one, so the OPEN about to run is an ordinary OPEN of that file: it adopts neither
        // the old file's handle nor its store - while the old file's transaction, record locks and file lock stay the COMMIT's and
        // the ROLLBACK's, as a replaced connector's do (TransactionCoordinator.Retire).
        registry.Transactions.RetireWhatIsOfAnotherPath(name, c);
        return true;
    }

    /// <summary>The arbitrated OPEN body: one attempt under the RETRY discipline. Returns the resulting I-O status
    /// and who holds a conflict; on a Table-19 conflict returns 61 without opening the connector, leaving the file
    /// <i>"not affected"</i> (§2023:14.9.27.4 GR25).</summary>
    private RetryAttempt Attempt()
    {
        var c = registry.Require(name);   // an unregistered name is a compiler defect and loud
        // §2023:9.1.15 / §2023:14.9.27.4 GR23: the OPEN's SHARING phrase overrides the file control entry's SHARING
        // clause; with neither, the implementor default, which is a function of this open's mode (see
        // SharingPolicy.ImplementorDefaultSharing) and so is one of the three modes Table 19 prints.
        var posture = registry.Sharing.ShareOf(name);
        FileSharing sharing = sharingOverride ?? posture.Sharing ?? SharingPolicy.ImplementorDefaultSharing(mode, c.Edition);
        if (Admit(c, sharing, posture) is { } refusal)
        {
            c.SetStatus(refusal);
            return RetryAttempt.InRunUnit(refusal);   // held by this run unit
        }
        // The registration is gated on the STATUS, not on `IsOpen`. A re-OPEN of a connector that is already
        // open is unsuccessful with '41' (§2023:9.1.13.7 GR1) and FileConnector.Open leaves the connector in its
        // original mode, but `IsOpen` is true throughout, so gating on it re-registered the connector under the
        // mode and sharing of the failed request and every later arbitration used them.
        // And the §2023:9.1.15 file lock, before the handle that carries it exists. The share mode of
        // a host handle is fixed when the handle is created, so the posture of this connector's sharing mode is
        // handed down here, ahead of c.Open. It is the posture of the mode alone: Table 19 has just admitted this
        // open against every connector already open on the physical file, and for every pair of the three modes it
        // admits, each side's base posture already admits the other's access (FileLockPostureDriftTests proves
        // that over the printed table), so no sibling's handle is ever rebuilt (there is no
        // widening for an undetermined default). The SHARING MODE itself is what is handed down:
        // the connector derives its handle's share mode from it (FileConnector.HostShare) and, in c.Open, the
        // cross-run-unit region lock (RunUnitFileLock), so the two halves of the file lock cannot
        // disagree about which mode this OPEN is under.
        c.HostSharing = sharing;
        // At --std 85 a LINAGE value-rule violation refuses the OPEN (DialectBehavior.LinageViolatingOpenLeavesFileOpen):
        // the '90' it answers is an unsuccessful statement of §1985:VII.1.3.5 GR5, so no open mode results (§1985:VII.4.3.4 GR1) and the
        // connector is never opened. RefusedAsAlreadyOpen answered '41' above, so the connector is not open here. From 2002 the
        // OPEN succeeds and the page model below reports the violation with the connector open.
        // The operands are read once per OPEN, through the statement's delegate (LinagePage.cs): at --std 85 before the open
        // the refusal decides, otherwise at its completion and only when it succeeded (§2002:13.16.32.3 GR6b 1).
        LinagePage? read = null;
        LinagePage Page(SequentialConnector connector, Func<LinagePage> evaluate, bool beforeOpen) => read ??= connector.PageAtOpen(evaluate, beforeOpen);
        string? linageRefusal = mode == FileOpenMode.Output && page is { } linage && c is SequentialConnector refused
            && !DialectBehaviors.IsActive(DialectBehavior.LinageViolatingOpenLeavesFileOpen, c.Edition)
            ? refused.RefuseOpenForLinage(Page(refused, linage, beforeOpen: true)) : null;
        bool isRefusedHere = false;
        string status = linageRefusal ?? c.Open(mode, AssociateAgain);
        if (status[0] == '0')   // the success family '00'/'05'/'07': §2023:9.1.13.2
        {
            var st = c.Physical!;
            st.Open[name] = (sharing, mode, c.OptionalNotPresent);   // register only a successful open
            c.OpenNumber = registry.NextOpenNumber();
            if (st.Identity is null && c.FileLock is { } held) registry.Physical.Learn(st, HostFile.IdentityOf(held.SafeFileHandle));   // the handle tells which file
            // nothing after c.Open(mode) may touch the physical file. A record-locking
            // participant that is SEQUENTIAL needs its write-ordinal base (§2023:9.1.16 lock identity for the records
            // it releases; §2023:14.9.51.4 GR18/GR19, EXTEND appends continue the numbering the file had "when it
            // was opened"), and that base is not measured here, from a second handle on a path the connector
            // has just opened for WRITE: the operating environment can refuse the measurement, and because
            // this line is outside FileConnector.Open's try the refusal would escape the run unit as an unhandled
            // IOException instead of as §2023:9.1.13.6 GR1's '30'. It lives in SequentialConnector.OpenCore,
            // before that connector's own writer exists; the only work left after a successful open is
            // arbitration bookkeeping and the LINAGE page model, neither of which reads a byte off the host.
            // ISO §2023:13.18.34.4 GR6b 1: the LINAGE operand values are read "at the completion of an OPEN statement
            // with the OUTPUT phrase", so the page model is established here, with the page the executing element's
            // own LINAGE clause evaluated to, and only for an open that actually succeeded.
            // And the page model can make the OPEN unsuccessful. §2023:13.18.34.4 GR6b 1 reads the
            // operands "at the completion of" this OPEN and GR6 b) 2 applies its two value rules to them: a
            // violation sets EC-I-O-LINAGE to exist, so the statement has to report an unsuccessful I-O status
            // for §2023:9.1.12's exception processing to see it at all. The connector stays OPEN, GR6 b) 2's counter
            // "remains at that value until the file is closed" and its "all subsequent WRITE statements
            // referencing the file" both presuppose an open file connector, so this replaces only the status,
            // after every piece of successful-open bookkeeping above has run.
            if (mode == FileOpenMode.Output && page is { } pg && c is SequentialConnector sq
                && sq.BeginLinagePage(Page(sq, pg, beforeOpen: false)) is { } linageStatus)
                status = linageStatus;
        }
        // A '61' from the connector's own OPEN is the host refusing the handle (FileConnector.Open's
        // HostFaultClassifier.IsSharingRefusal arm), a refused file lock, or an unfinished COMMIT that the entry step cannot take over yet: the Table 19 arbiter
        // above has already admitted this open against every OPEN connector of this run unit, so the holder is outside
        // it and can release, unless the run unit itself holds the file against this OPEN, through what
        // a CLOSE under commit control kept or through its own transaction (SharingPolicy.RunUnitRefusesOpen), which no wait releases.
        return new RetryAttempt(status,
            HolderOutsideRunUnit: status == FileStatusCode.FileSharingConflict && !isRefusedHere && !registry.Sharing.RunUnitRefusesOpen(name, c, sharing, mode));

        string? AssociateAgain()
        {
            var refused = c.Follow();
            registry.Transactions.RetireWhatIsOfAnotherPath(name, c);
            refused ??= Admit(c, sharing, posture);
            isRefusedHere = refused is not null;
            return refused;
        }
    }

    /// <summary>Associate the connector with the physical file that its path leads to at this instant, when the run unit's own connectors admit the OPEN of that file: a file removed or renamed
    /// away outside the run unit and another made at the path is another file, with none of the first one's Table 19 entries or locks. Returns the I-O status when they do not, or null.</summary>
    private string? Admit(FileConnector c, FileSharing sharing, ConnectorShare posture)
    {
        var st = registry.Physical.For(c.HostPath, HostFile.IdentityAt(c.StoredAt));
        // ≤2014 CLOSE WITH LOCK: the file connector is locked from 2002, the physical file at 85.
        if (CloseStatement.LockPreventsOpen(registry, name, c, st)) return FileStatusCode.FileLocked;
        if (registry.Sharing.IsHeldForARemovedLink(c)) return FileStatusCode.FileSharingConflict;
        if ((SharingPolicy.Refusal(name, c, sharing, mode, st) ?? registry.Sharing.RefusalByAKeptLock(name, c, sharing, mode)) is { } refusal) return refusal;
        // §2023:9.1.15 / §2023:12.4.5.9.4 participation, derived from the one rule that says when record locks are set
        // (RecordLocksSetUnder, the question LocksEffective asks at every I-O statement), at the one moment it is
        // read: for this open's arbitrated sharing mode, so a SHARING clause alone, a SHARING or RETRY phrase and the
        // NO OTHER mode (GR1 a), GR1 b) 1., GR3) all leave the connector a non-participant.
        // The connector's OpenCore consults it for the release-ordinal mint and the write-ordinal seeding,
        // and this line is its only writer, so it cannot outlive, or lag, the posture map. What it hands over
        // is the physical file's own shared state, not a bare bit: a participant needs the
        // §2023:14.9.51.4 GR19 release-ordinal mint that lives on it, and participation is this being non-null, so
        // the two cannot disagree. It says nothing about the host handle, that is the file lock
        // below, derived rather than declared.
        // Two facts, one writer. The physical file's shared state goes to every connector:
        // Table 19 has just arbitrated this open over it, and the read-coherence rule written on it
        // (State.ReleaseGeneration) is a rule about the medium, which a clause-less pair sharing one file
        // under the implementor default sharing is on exactly as much as a SHARING WITH ALL OTHER pair. The second argument is
        // the record-locking posture, and only the §2023:9.1.16 questions read it through `SharedPhysical`.
        registry.Transactions.Reclaim(name, c);
        c.AssociatePhysical(st, name, posture.RecordLocksSetUnder(sharing));
        return null;
    }

    /// <summary>Make the OPEN that stood at the last COMMIT again, for a ROLLBACK (§2023:14.9.36.4 GR3): the
    /// physical file, the sharing mode and the open mode it had, through the one OPEN arbitration
    /// (<see cref="Attempt"/>), so its file lock is established and refused as any OPEN's is. No statement phrase is
    /// evaluated again. A file open OUTPUT is opened as EXTEND opens it, for an OUTPUT opening would replace the committed records;
    /// a file open in either mode is in one column of Table 19. A file that was there and is gone (removed outside the run unit) is '35',
    /// and an OPTIONAL one is not created. The status is the connector's; the file is open when it is successful.</summary>
    public static void MakeAgain(FileRegistry registry, string name, FileConnector c, CommittedOpen open)
    {
        c.AssociateAsCommitted(open);
        registry.Transactions.RetireWhatIsOfAnotherPath(name, c);
        if (!open.NotPresent && HostFile.Probe(open.HostPath) is FilePresence.Absent)
        {
            c.SetStatus(FileStatusCode.FileNotFound);
            return;
        }
        registry.NoteOwing();
        var mode = open.Mode is FileOpenMode.Output ? FileOpenMode.Extend : open.Mode;
        _ = new OpenStatement(registry, name, mode, open.Sharing, page: null).Attempt();
        if (!c.Modes.IsOpen) return;
        c.ResumeAsCommitted(open);
        if (c.Physical is { } st) st.Open[name] = (open.Sharing, open.Mode, c.OptionalNotPresent);
    }

    // ── The tape phrases ────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The one site for the OPEN statement's NO REWIND phrase: §2023:14.9.27.4 GR11 and GR12, keyed on
    /// the same medium model the CLOSE arm's Table 14 is keyed on (<see cref="PhysicalFileCategory"/>), so the
    /// two statements cannot hold different positions on one phrase. Every OPEN entry point reaches it, because
    /// SHARING/RETRY and NO REWIND are independent phrases of one general format and a statement may write both.
    ///
    /// <para>GR11: <i>"The NO REWIND phrase will be ignored if it does not apply to the storage medium on which
    /// the file resides. If the NO REWIND phrase is ignored, the OPEN statement is successful and the I-O status
    /// associated with file-name-1 is set to '07'."</i> §2023:9.1.13.2 GR6 fixes what "does not apply to the
    /// storage medium" means ('07' is <i>"An OPEN or CLOSE statement … successfully executed but … an OPEN
    /// statement with the NO REWIND phrase references a physical file on a non-reel/unit medium"</i>) so the
    /// medium the phrase does not apply to is exactly category (a) <see cref="PhysicalFileCategory.NonUnit"/>,
    /// the only category any supported connector reports for a sequential file.</para>
    ///
    /// <para>GR12 governs the other medium: <i>"If the storage medium for the file permits rewinding …"</i>,
    /// i.e. the unit-structured categories (b)/(c). No supported medium is in either (the same closure
    /// <c>CloseCell</c>'s <c>UnitStructuredOnly</c> guard rests on) so reaching GR12 b) here would mean a
    /// new medium had been added without implementing its suppress-the-repositioning arm, and that is loud
    /// rather than a silent plain open. Category (d) is unreachable from the other side: §2023:14.9.27.3 SR5 rejects
    /// the phrase on a non-sequential file at bind time (COBOL1802).</para>
    ///
    /// <para>The '07' rides a successful open only. §2023:14.9.27.4 GR25a makes an unsuccessful OPEN place "a
    /// value … to indicate the condition that caused the OPEN statement to be unsuccessful", which GR11's
    /// warning must not displace, hence the '0' first-digit test, the same guard the CLOSE arm's symbol g
    /// carries. Within the successful values it does displace: §2023:9.1.13.2 item 4 a)'s '05' (an OPTIONAL INPUT
    /// file that is not present) is a description in the status-value clause, while GR11 is an explicit
    /// assignment in the statement's own general rules, and §2023:14.9.27.4 assigns '05' only in GR17, whose EXTEND/
    /// I-O modes SR6 excludes from carrying the phrase at all. The determination is recorded in
    /// docs/conformance §3.</para></summary>
    private void NoRewindPhraseEffect()
    {
        var c = registry.Require(name);
        if (c.Category is not PhysicalFileCategory.NonUnit)
            throw new InvalidOperationException(
                $"OPEN WITH NO REWIND reached a {c.Category} connector '{name}' — §2023:14.9.27.4 GR11 answers only "
                + "for a non-reel/unit medium (§2023:9.1.13.2 item 6) and §2023:14.9.27.4 GR12b's suppress-the-repositioning arm is "
                + "unimplemented because no supported medium permits rewinding (Wise Owl COBOL's conformance statement, A.1 "
                + "item 24); a new medium must implement it here");
        if (c.Status[0] == '0') c.SetStatus(FileStatusCode.PhraseOnNonReelMedium);
    }

    /// <summary>The one site for the OPEN statement's COBOL-85 REVERSED phrase: <i>the file is positioned at
    /// its END, and every subsequent READ makes the preceding record available, the at end condition arising at
    /// the file's first record</i>. The phrase was deleted by ISO 2002 (gate
    /// <c>open-reversed-removed-2002</c>/COBOL0902), so this runs only under <c>--std 85</c>.
    ///
    /// <para>It is a positioning, not a second READ path. §2023:14.9.30.4 GR21c already defines retrieval in the
    /// decreasing direction (<i>"the first existing record in the physical file whose relative key number is
    /// … less than the file position indicator if PREVIOUS is specified"</i>) and
    /// <see cref="SequentialConnector"/> implements it for
    /// <c>READ … PREVIOUS</c>. REVERSED therefore sets the connector's retrieval direction and its file position
    /// indicator and adds no retrieval code at all: a second backward walk would be the same rule written twice,
    /// and the two would drift on the very edge cases (RECORD VARYING framing, the at-end boundary) the existing
    /// one has goldens for.</para>
    ///
    /// <para>The connector is a <see cref="SequentialConnector"/> by construction, the binder admits REVERSED
    /// for RECORD sequential organization only (COBOL2210), because the backward walk §2023:14.9.30.3 SR7 denies
    /// to LINE SEQUENTIAL is exactly the walk this phrase establishes, so anything else here is a compiler
    /// defect and loud, the same posture <see cref="NoRewindPhraseEffect"/> takes for an unexpected medium.
    /// §2023:14.9.27.4 GR25a owns an unsuccessful open's status and its "the file is not affected", so an
    /// unsuccessful OPEN is left alone rather than repositioned.</para></summary>
    private void ReversedPhraseEffect()
    {
        var c = registry.Require(name);
        if (c.Status[0] != '0') return;   // §2023:14.9.27.4 GR25a: the file is not affected
        if (c is not SequentialConnector f)
            throw FileRegistry.MisroutedVerb("OPEN REVERSED", name, c);
        f.PositionReversed();   // self-guarding: §1985:VII.4.3.4 GR10, a medium that cannot be positioned ignores the phrase
    }
}
