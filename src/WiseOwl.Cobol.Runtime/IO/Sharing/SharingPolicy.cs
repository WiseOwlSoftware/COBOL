// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// Who may OPEN a PHYSICAL file beside WHOM (ISO §2023:9.1.15): the sharing posture each file connector's file control entry
/// declares, the implementor default of one that declares none, and the two admission questions of an OPEN. The first is
/// asked before the connector opens and is about the connectors that hold the file open (<see cref="Refusal"/>), whose answers
/// are the cells of <see cref="Table19"/> ('41' for a COBOL-85 program); the second is asked of a refusal and is about what this run unit still holds of a closed
/// file (<see cref="RunUnitRefusesOpen"/>). The record locks are not decided here: their table is <see cref="RecordLockTable"/> and
/// their protocol <see cref="GovernedStatement"/>.
/// </summary>
internal sealed class SharingPolicy(FileRegistry registry)
{
    /// <summary>The per-connector declared sharing/lock metadata, from the SELECT's SHARING and LOCK MODE clauses
    /// (an absent entry reads as <see cref="ConnectorShare.ImplementorDefault"/>). Presence is not record-locking
    /// participation: that is <see cref="ConnectorShare.RecordLocksSetUnder"/>, which asks for a LOCK MODE clause.</summary>
    private readonly Dictionary<string, ConnectorShare> _connectorShares = new(CobolNames.Comparer);

    // ── COBOL-2002 file sharing / record locking (ISO §2023:9.1.15/§2023:9.1.16/§2023:14.9.27/§2023:14.9.47/§2023:14.7.9) ─────────────
    // The 51/52/61 statuses are defined over "another file connector" (§2023:9.1.13.9): two SELECTs bound
    // to one resolved host path are two distinct connectors over one physical file within one run unit, so the
    // machinery is real. A conflict held by a connector of this run unit cannot clear while the statement runs, so
    // an exhausted retry lands on the conflict's own §2023:9.1.13 status, never a manufactured one; a conflict held
    // outside the run unit (the host's refusal) can clear, and RetryDiscipline.RetryLoop waits for it.
    // See RetryAttempt and RetryDiscipline.ExhaustionStatus.

    /// <summary>The one place Wise Owl COBOL'S IMPLEMENTOR-DEFAULT SHARING mode is named (ISO §2023:9.1.15:
    /// <i>"If no specification is made in either location, the implementor defines the sharing mode in which the
    /// file is opened; the implementor-defined sharing mode may be one of the modes specified in this Working
    /// Draft International Standard or may be a mode completely specified by the implementor."</i>; §2023:14.9.27.4
    /// GR23 sends the OPEN with neither a SHARING phrase nor a SHARING clause to the same implementor choice).
    /// <para>The determination (Annex A.1 items 77 and 131, <c>docs/conformance</c> DOC-A.1-77 / DOC-A.1-131):
    /// the default is <b>a function of the open mode</b> and is always one of §2023:9.1.15's own three
    /// modes, <c>OPEN INPUT</c> establishes SHARING WITH READ ONLY and <c>OPEN OUTPUT</c>, <c>I-O</c> and
    /// <c>EXTEND</c> establish SHARING WITH NO OTHER. It is GnuCOBOL's posture (a file opened for input takes a
    /// shared lock, every other mode an exclusive one; it is chosen because ISO leaves the choice to
    /// the implementor). Because it is a real mode, every arbitration is the plain <see cref="Table19"/> lookup:
    /// there is no undetermined side and no quantifier.</para>
    /// <para>Do not hard-code a mode at a call site instead: that would split one determination into several arms (a
    /// LOCK-MODE-only SELECT, a RETRY-phrase-only OPEN, a clause-less file) that could answer differently. The default
    /// is applied at one read, the attempt of <see cref="OpenStatement"/>, where the OPEN statement's mode is
    /// known.</para>
    /// <para>The default is a function of the edition too
    /// (docs/conformance DOC-A.1-77): the file sharing facility is a COBOL-2002 module
    /// (<see cref="DialectBehavior.FileSharingFacility"/>), so for a program compiled for <paramref name="edition"/>
    /// <c>85</c> the mode is the one that restricts no OTHER RUN UNIT: <see cref="FileSharing.AllOther"/>, whose file lock
    /// (<see cref="FileLockPosture.OfSharingMode"/>, <see cref="FileShare.ReadWrite"/>) refuses no host handle. It stands for
    /// that and nothing more: within the run unit 1985 keys its status 41 to the physical file (§1985:VII.1.3.5, §1985:II.2), so
    /// <see cref="Refusal"/> refuses a second connector's OPEN of an open physical file with '41' before any mode is
    /// asked, and Table 19 is not asked at that edition (<see cref="FileConnector.SharingFacilityInEffect"/>).</para></summary>
    public static FileSharing ImplementorDefaultSharing(FileOpenMode mode, int edition) =>
        !DialectBehaviors.IsActive(DialectBehavior.FileSharingFacility, edition) ? FileSharing.AllOther
        : mode == FileOpenMode.Input ? FileSharing.ReadOnly : FileSharing.NoOther;

    /// <summary>The one lookup of a connector's posture in the opt-in map, and therefore the one place a connector that never
    /// opted in is given the §2023:12.4.5.9.4 GR1b.2 default rather than a different code path. Every governed
    /// record verb starts here. It is not a <c>TryGetValue</c> whose miss returns the ungoverned body, which would
    /// let a connector with no LOCK MODE clause read, rewrite and DELETE a record another
    /// connector held locked, answering '00' where §2023:9.1.16 makes the record inaccessible: the same
    /// opt-in-overlay shape OPEN avoids, one layer down.</summary>
    internal ConnectorShare ShareOf(string name) =>
        _connectorShares.TryGetValue(name, out var meta) ? meta : ConnectorShare.ImplementorDefault;

    /// <summary>Register a SELECTed file's declared SHARING / LOCK MODE (emitted right after registration, only
    /// for a file that carries either clause). <paramref name="sharing"/> is null for a file with a LOCK MODE
    /// clause and no SHARING clause: the file control entry then specifies no sharing and the OPEN's mode
    /// gives the connector its <see cref="ImplementorDefaultSharing"/>. This is the record-locking
    /// posture only; every connector, registered here or not, is arbitrated against Table 19 by
    /// <see cref="Refusal"/>.</summary>
    public void RegisterSharing(string name, FileSharing? sharing, FileLockMode lockMode, bool multiple) =>
        // The posture is recorded here and derived at the OPEN, never written to the connector here as well.
        // A registration that ran before its connector existed would otherwise leave this map and the connector
        // disagreeing silently, so the attempt of `OpenStatement` reads everything it needs off this map immediately
        // before it calls `c.Open(mode)` (the write-ordinal seeding rides the same read, so a second answer would
        // only drift).
        // And what it records is not the host handle's share mode: "did this SELECT write a SHARING or LOCK MODE
        // clause?" says nothing about §2023:9.1.15's other audience, the file lock against other run units. That share
        // mode is derived by `FileLockPosture` from the arbitrated sharing mode and handed down as
        // `FileConnector.HostShare`; this map's record-locking posture is one of the arbitration's inputs and never the
        // share mode's author.
        _connectorShares[name] = new ConnectorShare(sharing, lockMode, multiple);

    // ── A connector under commit control (kept by TransactionCoordinator.RegisterCommitControl) ──────────────

    /// <summary>The file control entry's own record-locking posture of each connector put under commit control
    /// (<see cref="PutUnderCommitControl"/>), which <see cref="TakeOutOfCommitControl"/> puts back; null when the entry
    /// declared none (<see cref="ConnectorShare.ImplementorDefault"/>).</summary>
    private readonly Dictionary<string, ConnectorShare?> _shareBeforeCommitControl = new(CobolNames.Comparer);

    /// <summary>Give a connector the posture of a file under commit control: record locking AUTOMATIC on MULTIPLE records
    /// (§2023:9.1.16), keeping the file control entry's SHARING; a SEQUENTIAL connector with no SHARING clause is
    /// <c>SHARING WITH NO OTHER</c> for every open mode. Where the host cannot hold the end of a file (<see cref="HostRegionLocks.CanHoldTheEnd"/>) another program's record could come where a COMMIT
    /// writes its own, so there a SEQUENTIAL connector with <c>SHARING WITH ALL OTHER</c> admits readers only (docs/conformance DOC-A.1-75).</summary>
    public void PutUnderCommitControl(string name, FileConnector c)
    {
        _shareBeforeCommitControl.TryAdd(name, _connectorShares.TryGetValue(name, out var declared) ? declared : null);
        var share = ShareOf(name) with { LockMode = FileLockMode.Automatic, Multiple = true };
        if (c is SequentialConnector)
            share = share with { Sharing = share.Sharing is FileSharing.AllOther && !HostRegionLocks.CanHoldTheEnd ? FileSharing.ReadOnly : share.Sharing ?? FileSharing.NoOther };
        _connectorShares[name] = share;
    }

    /// <summary>Put the file control entry's own posture back (<see cref="PutUnderCommitControl"/>).</summary>
    public void TakeOutOfCommitControl(string name)
    {
        if (!_shareBeforeCommitControl.Remove(name, out var declared)) return;
        if (declared is { } share) _connectorShares[name] = share;
        else _connectorShares.Remove(name);
    }

    /// <summary>Forget what is declared of the connector <paramref name="name"/>, which has left the registry
    /// (<c>FileRegistry.ForgetConnectorState</c>).</summary>
    public void Forget(string name)
    {
        _connectorShares.Remove(name);
        _shareBeforeCommitControl.Remove(name);
    }

    /// <summary>A new run unit (<see cref="FileRegistry.Reset"/>): no connector has a declared posture.</summary>
    public void Clear()
    {
        _connectorShares.Clear();
        _shareBeforeCommitControl.Clear();
    }

    // ── The admission of an OPEN ────────────────────────────────────────────────────────────────────────────

    /// <summary>The one admission of an OPEN against the connectors of this run unit that hold the physical file open: the I-O
    /// status that refuses the OPEN of <paramref name="name"/> (<paramref name="c"/>) in (<paramref name="sharing"/>,
    /// <paramref name="mode"/>) on <paramref name="file"/>, or null when every one of them allows it.</summary>
    public static string? Refusal(string name, FileConnector c, FileSharing sharing, FileOpenMode mode, PhysicalFileTable.State file)
    {
        // Each edition's own text decides a second file connector's OPEN of a PHYSICAL file this run unit holds OPEN.
        // From 2002 the file sharing facility arbitrates it: "the sharing mode and the open mode shall be allowed by all other file
        // connectors that are currently associated with the physical file" (§2002:9.1.14, §2014:9.1.14; 2023 reads "the sharing mode
        // and the open mode of that OPEN statement shall be allowed by all other file connectors", §2023:9.1.15), a refusal is
        // the file sharing conflict condition '61' (§2002:9.1.12.8, §2014:9.1.12.8, §2023:9.1.13.9 GR1), and '41' is keyed to the
        // file connector (§2002:9.1.12.6, §2023:9.1.13.7 GR1: "attempted for a file connector in an open mode"), so it never answers
        // another connector's OPEN. ANSI X3.23-1985 has no sharing facility and keys '41' to the PHYSICAL file: "The terms 'file
        // referenced by file-name' and 'file' mean the physical file regardless of the file-name used in the COBOL program"
        // (§1985:II.2), "each subsequent OPEN statement execution for that same file must be preceded by the execution of a CLOSE
        // statement" (§1985:VII.4.3.4 GR5), and its status 41 is "An OPEN statement is attempted for a file in the open mode"
        // (§1985:VII.1.3.5). So at --std 85 an OPEN of a physical file another connector of the run unit holds open answers '41'
        // whatever the two modes, and the file is not affected.
        // A connector whose optional file was absent at its OPEN is associated with no physical file (§2023:14.9.27.4 GR4, §2002:14.8.26.3 GR2), so from
        // 2002 Table 18 answers the next OPEN, not Table 19. At 85 the file itself is in the open mode after such an OPEN (§1985:VII.4.3.4 GR1).
        // Two ASSIGN values name one physical file exactly when they reach one host path, Wise Owl's mapping (§1985:VII.2.3.3 SR3).
        foreach (var (other, existing) in file.Open)
        {
            if (CobolNames.Same(other, name)) continue;
            string? refusal = !c.SharingFacilityInEffect ? FileStatusCode.FileAlreadyOpen                  // 41: §1985:VII.1.3.5
                : !existing.WithoutFile && Table19.Conflicts(request: (sharing, mode), (existing.Sharing, existing.Mode)) ? FileStatusCode.FileSharingConflict   // 61: §2023:9.1.13.9 GR1
                : null;
            if (refusal is not null) return refusal;
        }
        return null;
    }

    /// <summary>Whether a file lock that a CLOSE under commit control kept refuses an OPEN of <paramref name="name"/> by Table 19: '61' (§2023:9.1.13.9 GR1), or null. <i>"For files specified in
    /// active APPLY COMMIT clauses that have been closed and not reopened prior to the COMMIT statement, the file locks are released"</i> by that COMMIT (§2023:14.9.7.4 GR4), so until then the lock
    /// of the closed connector stands, for the run unit's own connectors as for others and whatever organization they describe. It is asked before the fixed file attributes ('39',
    /// §2023:14.9.27.4 GR10): what the table refuses is no question about the file. The next activation of the element
    /// that the closed connector was of opens the file again under the same name, so that one's own lock is not in its way (<see cref="TransactionCoordinator.Reclaim"/>). The registry answers it and not the host, which has no lock on a file whose new content waits beside it.</summary>
    public string? RefusalByAKeptLock(string name, FileConnector c, FileSharing sharing, FileOpenMode mode) =>
        c.SharingFacilityInEffect && AnotherConnectorHoldsAgainst(name, c.HostPath, RefusedIn(Table19.Row(sharing, mode)), exceptRetired: name) ? FileStatusCode.FileSharingConflict : null;

    private static Func<ExistingSharingColumn?, bool> RefusedIn(OpenRequestRow row) =>
        column => column is { } held && Table19.Cell(row, held) == OpenSharingOutcome.UnsuccessfulOpen;

    /// <summary>Does this run unit itself refuse an OPEN of <paramref name="name"/> in (<paramref name="sharing"/>,
    /// <paramref name="mode"/>) (§2023:14.7.9.3 GR3: a RETRY waits only for a holder outside the
    /// run unit, the one kind that can release while the statement runs; DOC-A.1-109)? Through what a CLOSE under commit
    /// control kept, whose Table 19 column refuses the request (<see cref="RunUnitHoldsAgainst"/>), or through its own
    /// transaction on the file (<see cref="OwnTransactionRefuses"/>), which only a writable OPEN meets, unless the
    /// transaction removes the file.</summary>
    public bool RunUnitRefusesOpen(string name, FileConnector c, FileSharing sharing, FileOpenMode mode)
    {
        return IsHeldAlone(c) || RunUnitHoldsAgainst(name, c.HostPath, RefusedIn(Table19.Row(sharing, mode)))
            || (mode is not FileOpenMode.Input && OwnTransactionRefuses(c, exclusive: mode is FileOpenMode.Output));
    }

    /// <summary>Whether the run unit's transaction removes a symbolic link to the file of <paramref name="c"/>, a connector under commit control that came to the file by another name. The file stays when
    /// the link goes, but until the COMMIT the transaction holds it alone (<see cref="FileChanges.HoldAlone"/>), for which the host refuses every other connector.</summary>
    public bool IsHeldForARemovedLink(FileConnector c) =>
        c.CommitControlled && registry.Transactions.Changes.Of(c.HostPath) is { Changes.Removed.Link: { } removed } && !HostFile.PhysicalFileComparer.Equals(removed.Path, c.Link);

    /// <summary>Whether the run unit's transaction holds the file of <paramref name="c"/> alone until the COMMIT (<see cref="FileChanges.HoldAlone"/>), because it removes the file or a name of it by which
    /// this connector did not come.</summary>
    public bool IsHeldAlone(FileConnector c) => IsHeldForARemovedLink(c)
        || (registry.Transactions.Changes.Of(c.HostPath) is { } own ? !c.CommitControlled && own.ExcludesOthers : registry.Transactions.Changes.HoldsByAnotherName(c.HostPath));

    /// <summary>The run unit's own hold on a PHYSICAL file (§2023:14.9.7.4 GR4: a file lock a CLOSE under commit control kept stands
    /// until the COMMIT or ROLLBACK): whether what a CLOSE kept on the physical file at <paramref name="host"/>, by any connector
    /// but <paramref name="name"/>, registered or retired (<see cref="TransactionCoordinator.Retire"/>), still holds the file and its Table 19 column
    /// (null when not known) is one <paramref name="refuses"/> picks.</summary>
    public bool RunUnitHoldsAgainst(string name, string host, Func<ExistingSharingColumn?, bool> refuses) =>
        AnotherConnectorHoldsAgainst(name, host, refuses, exceptRetired: null);

    private bool AnotherConnectorHoldsAgainst(string name, string host, Func<ExistingSharingColumn?, bool> refuses, string? exceptRetired)
    {
        foreach (var (other, x) in registry.Connectors)
            if (!CobolNames.Same(other, name) && !x.Modes.IsOpen && x.KeepsTheFile && HostFile.PhysicalFileComparer.Equals(x.HostPath, host)
                && refuses(x.KeptColumn))
                return true;
        return registry.Transactions.RetiredHoldAgainst(host, refuses, exceptRetired);
    }

    /// <summary>The run unit's own transaction journal on a file of either organization refuses a writable OPEN, or with
    /// <paramref name="exclusive"/> an OPEN OUTPUT or a DELETE FILE, of a connector that does not cover it (a transaction
    /// that replaced the file refuses every writable OPEN, and any live one an exclusive request); a covered
    /// connector's own transaction is the one it changes the file in.</summary>
    public bool OwnTransactionRefuses(FileConnector c, bool exclusive) =>
        !c.CommitControlled && registry.Transactions.Changes.Of(c.HostPath) is { } own && (exclusive || own.Changes.Replaced is not null);
}
