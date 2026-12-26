// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ ONE DELETE FILE OF ONE FILE CONNECTOR (ISO §2023:14.9.10 Format 2, COBOL-2023), one body for all three organizations: the
/// open connector, the fixed file attributes, the sharing conflict with every other holder of the physical file under
/// the statement's RETRY phrase, and the removal, which under commit control captures the file first
/// (<see cref="DeleteCovered"/>). <see cref="FileRegistry.DeleteFile(string, FileRetryKind, long, bool)"/> makes one.
/// </summary>
internal sealed class DeleteFileStatement(FileRegistry registry, string name, FileRetryKind retryKind, long retryAmount)
{
    /// <summary>Execute the statement; <paramref name="overridden"/> is the GR18 OVERRIDE phrase. Returns the I-O status.</summary>
    public string Execute(bool overridden)
    {
        var c = registry.Require(name);
        // (a DELETE FILE accesses the connector — FUNCTION EXCEPTION-FILE r2a, §2023:15.28.4 — recorded by the status
        // assignment below, the ONE access-recording path)
        // §2023:14.9.10.4 GR14 — "If the file associated with file-name-1 is not present, the execution of the DELETE FILE
        // statement is successful and the I-O status value in the file connector referenced by file-name-1 is set to
        // '05'." A bare `ASSIGN USING data-name-1` connector has NO associated file until one runs: §2023:12.4.5.3 GR3
        // establishes the association at an OPEN, SORT or MERGE and at no other statement, so before the first of
        // those there is no physical file for this statement to find, and GR14 is its own answer. ⛔ The alternative
        // — re-resolving data-name-1 here — would be an implementor EXTENSION to GR3's closed list of associating
        // statements, on the one verb where guessing wrong DESTROYS DATA, and would delete
        // the registration-default `<file-name>.txt` the program never named. GR13's '41' is not skipped by
        // ordering: an unassociated connector cannot be open, because Open associates before it opens.
        if (c.HostPath.Length == 0) { c.SetStatus(FileStatusCode.OptionalFileNotFound); return FileStatusCode.OptionalFileNotFound; }
        string status;
        // '41' GR13 — but a permanent error in effect on the open connector (§2023:9.1.13.1) answers first.
        if (c.Modes.Transition(FileOperation.DeleteFile) is { } alreadyOpen) status = c.PermanentErrorInEffect ?? alreadyOpen;
        else if (ValidateFixedFileAttributes(c, overridden) is { } conflict)
            status = conflict;                                             // '39' GR18 — see the method
        else if (c.CommitControlled)
            status = DeleteCovered(c);   // under commit control: the capture (2.2.2.9, 2.2.2.14)
        // §2023:9.1.13.9 GR2 asks about EVERY other file connector: this run unit's are the registry's to see, and
        // another run unit's only the host's (asked before the delete, because a Unix unlink
        // succeeds over an open file). Inside the retry loop, because another run unit CAN close mid-loop — and
        // each attempt says which holder refused it, since only one outside the run unit can.
        // ⛔ ASKED ONLY AFTER GR13: the host probe cannot tell THIS connector's own handle from a foreign one, so
        // for an open connector it would report an outside holder that never lets go, and RETRY FOREVER would
        // wait for ever on a statement GR13 has already answered '41'.
        // ⛔ THE ENTRY STEP RUNS AT EVERY DELETE FILE (DESIGN-runtime-library.md 2.2.2.8): a dead run
        // unit's transaction on the file is settled first — a creation of its removed, a capture of its restored — so the file
        // this statement deletes is the one the last COMMIT left, and no later settle brings back a file this statement deleted;
        // a live one holds the file against a DELETE FILE ('62', §2023:9.1.13.9 GR2)), this run unit's own (through a connector no APPLY
        // COMMIT names) a holder no RETRY wait releases.
        else if (RetryDiscipline.RetryLoop(() =>
                     OpenByAnotherConnector(c) ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
                     : JournalHoldsAgainstDelete(c) is { } journaled ? journaled
                     : HostFile.IsHeldByAnother(c.HostPath) ? DeleteFileHeld(c)
                     : RetryAttempt.InRunUnit(FileStatusCode.Success), retryKind, retryAmount) is var sharing
                 && sharing != FileStatusCode.Success)
            status = sharing;   // '62' GR15/§2023:9.1.13.9 GR2 — the file is not deleted
        // GR14's '05' is only for a file that is ABSENT, and GR16's '37' is for one that is there but refused —
        // so the presence question has THREE answers, and it is asked through the ONE shared probe
        // (HostFile.Probe): File.Exists swallows every access error and answers false, classifying a
        // PRESENT-but-unobservable file as gone. This statement's twin — the OPEN presence decision in all
        // three connectors — asks the same shared probe;
        // the DELETE FILE arm does too, so the rule is written down only once.
        else
            switch (HostFile.Probe(c.HostPath))
            {
                case FilePresence.Absent:
                    status = FileStatusCode.OptionalFileNotFound;   // '05' GR14 — a SUCCESSFUL completion
                    break;
                case FilePresence.Unauthorized:
                    status = FileStatusCode.PermissionDenied;       // '37' GR16
                    break;
                default:
                    // Present at the probe. The catches remain: the file can still vanish or be locked down
                    // between the probe and the delete, and File.Delete has its own refusal (a read-only file,
                    // a write-protected medium) that no presence probe can see.
                    try
                    {
                        File.Delete(c.HostPath);
                        status = FileStatusCode.Success;
                    }
                    catch (FileNotFoundException) { status = FileStatusCode.OptionalFileNotFound; }      // '05' GR14
                    catch (DirectoryNotFoundException) { status = FileStatusCode.OptionalFileNotFound; } // '05' GR14
                    catch (UnauthorizedAccessException) { status = FileStatusCode.PermissionDenied; }    // '37' GR16
                    catch (IOException ex) { status = HostFaultStatus.DeleteFileStatus(ex); }         // '37' GR17 / '30'
                    break;
            }
        // ⛔ NOTHING ELSE IS DELETED, and the absence is the design (kb/Work PB802). A physical file's §2023:9.1.6
        // fixed file attributes live IN THE FILE — RecordFraming's store header for a keyed file, nothing at all
        // for a sequential one — so destroying the file destroys them, and there is no second artifact that
        // could outlive it and be compared (§2023:14.9.27.4 GR10) against a DIFFERENT file later created at the same
        // path. Under the catalog sidecar this line had to delete a second file across the whole SUCCESS FAMILY
        // (GR14's '05' included, since a stale catalog beside an already-absent file is the same defect by
        // another route); with no sidecar the question does not arise.
        c.SetStatus(status);
        return status;
    }

    /// <summary>The entry step of a DELETE FILE through a connector no APPLY COMMIT names (2.2.2.8): dead transactions on the file
    /// settled, then a live one's holding answered — '37' (GR16) where the lock directory cannot be listed, '62' (GR15) for any live
    /// transaction, which no RETRY wait releases when it is this run unit's own; null when none lives.</summary>
    private RetryAttempt? JournalHoldsAgainstDelete(FileConnector c)
    {
        SequentialJournal.Holdings holdings;
        // A settle the medium refuses leaves the dead transaction for the next entry: the statement's permanent error ('30').
        try { holdings = SequentialJournal.Enter(registry.Medium, c.HostPath, null, null); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return RetryAttempt.InRunUnit(FileStatusCode.PermanentError); }
        if (holdings.Unlistable) return RetryAttempt.InRunUnit(FileStatusCode.PermissionDenied);
        if (!holdings.Any) return null;
        int? own = registry.Transactions.Sequential.Of(c.HostPath)?.Id;
        return holdings.Live.All(h => h.Id == own)
            ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
            : RetryAttempt.OutsideRunUnit(FileStatusCode.DeleteFileSharing);
    }

    /// <summary>⛔ DELETE FILE OF A FILE UNDER COMMIT CONTROL, OF EITHER ORGANIZATION (DESIGN-runtime-library.md 2.2.2.9, 2.2.2.14).
    /// The NOTE under §2023:14.9.10.4 GR15: <i>"Such files can still be deleted, however if they are, then in the event of a rollback
    /// they will be restored to the state they were in at the last commit or, if none, the start of the run unit"</i> — and
    /// GR15's conflict is a file <i>"locked by another file connector"</i>, which the connector's own kept handle is not. Under
    /// the entry mutex: the entry step, then GR15's sharing conflict ('62', §2023:9.1.13.9 GR2, re-attempted under a RETRY phrase) —
    /// another live transaction on the file (it holds the file: a DELETE FILE needs no other transaction at all, 2.2.2.8),
    /// another connector of this run unit, or another handle than the connector's own kept one; then GR14's '05' for an
    /// absent file; then the transaction begun if none stands and the file CAPTURED in its base phase (R4), the kept file lock
    /// suspended, the file removed and its directory synced. The mutex is held from the successful test to the removal and given
    /// back between RETRY attempts, so the transaction it waits for can roll back meanwhile. The kept handle is given back for
    /// the probe of each attempt (<see cref="FileConnector.GiveBackForRemoval"/>) and TAKEN BACK by every attempt and every step
    /// that does not remove the file, with the file lock : an unsuccessful DELETE FILE leaves the file and the
    /// run unit's transaction on it as the CLOSE left them.
    /// <para>A RELATIVE or INDEXED file is captured the same way (2.2.2.14): its keyed transaction lives in the file's own pages,
    /// so the before file holds it as it stood, and a ROLLBACK restores the file and rolls it back there
    /// (<see cref="TransactionCoordinator.Rollback"/>); the kept handle goes first, the transaction's liveness byte with it, and the transaction ends
    /// with the removal (<see cref="FileConnector.GiveBackForRemoval"/> over <c>KeyedConnector.KeptGiveBack</c>).</para></summary>
    private string DeleteCovered(FileConnector covered)
    {
        string path = Path.GetFullPath(covered.HostPath);
        RegionLocks? mutex = null;
        KeptHandleGiveBack? givenBack = null;
        try
        {
            string sharing = RetryDiscipline.RetryLoop(() =>
            {
                mutex = registry.Transactions.Sequential.HoldEntryMutex(path);
                var holdings = SequentialJournal.Enter(registry.Medium, path, registry.Transactions.Sequential.Of(path)?.Id, mutex);
                RetryAttempt attempt;
                if (holdings.Unlistable) attempt = RetryAttempt.InRunUnit(FileStatusCode.PermissionDenied);   // '37' GR16: no authority to read the lock directory
                else if (holdings.RefusesOpen(exclusive: true) is not null) attempt = RetryAttempt.OutsideRunUnit(FileStatusCode.DeleteFileSharing);
                else if (OpenByAnotherConnector(covered)) attempt = RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing);
                else
                {
                    // The kept handle goes first: its own share mode refuses the host's probe, and a Windows handle not opened for
                    // deletion blocks the removal. Every attempt that does not remove the file takes it back.
                    givenBack = covered.GiveBackForRemoval();
                    attempt = covered.HeldByAnotherAtDelete() ? DeleteFileHeld(covered) : RetryAttempt.InRunUnit(FileStatusCode.Success);
                }
                if (attempt.Status != FileStatusCode.Success)
                {
                    try { givenBack?.Dispose(); }   // under the mutex, so the RETRY wait finds the kept state whole
                    finally
                    {
                        givenBack = null;
                        mutex.Dispose();
                        mutex = null;
                    }
                }
                return attempt;
            }, retryKind, retryAmount);
            if (sharing != FileStatusCode.Success) return sharing;   // '62' GR15 — the file is not deleted
            switch (HostFile.Probe(path))
            {
                case FilePresence.Absent: return FileStatusCode.OptionalFileNotFound;   // '05' GR14 — nothing to capture
                case FilePresence.Unauthorized: return FileStatusCode.PermissionDenied;   // '37' GR16
            }
            var journal = registry.Transactions.Sequential.Of(path)
                ?? registry.Transactions.Sequential.Begin(path, SequentialJournal.StartState.Present, ofKeyedFile: covered is KeyedConnector);
            givenBack?.SuspendFileLock();   // a column published through a handle on the file blocks the removal; the journal's holding is the lock now
            if (!journal.Replaced)
                using (var copy = registry.Medium.OpenAuxiliary(path, FileMode.Open, FileAccess.Read))
                    journal.Capture(SequentialJournal.CaptureVerb.DeleteFile, copy);
            registry.Medium.DeleteFile(path);
            givenBack?.Removed();
            registry.Medium.SyncDirectory(Path.GetDirectoryName(path)!);
            return FileStatusCode.Success;
        }
        catch (UnauthorizedAccessException) { return FileStatusCode.PermissionDenied; }   // '37' GR16
        catch (IOException ex) { return HostFaultStatus.DeleteFileStatus(ex); }          // '37' GR17 / '30'
        finally
        {
            // An unsuccessful DELETE FILE leaves the file and the run unit's transaction on it as the CLOSE left them:
            // what was given back is taken back, under the entry mutex.
            try { givenBack?.Dispose(); }
            finally { mutex?.Dispose(); }
        }
    }

    /// <summary>§2023:14.9.10.4 GR18 — the fixed-file-attribute match a DELETE FILE performs when the OVERRIDE phrase
    /// is NOT specified. Returns the attribute-conflict status ('39') or null when there is no conflict.
    /// <para>⛔ THIS IS THE ONE PLACE THE §2023:14.9.10.4 GR19 VALIDATED SET IS DEFINED, and today that set is EMPTY,
    /// uniformly and by design — the owner determination recorded as the Annex A.1 item 50 row in
    /// docs/CONFORMANCE.md §7 (kb/Work PB192). GR19 obliges the implementor to DEFINE which fixed-file attributes
    /// are validated; it nowhere requires the set to be non-empty, so an empty definition discharges it. With
    /// nothing validated there is nothing to mismatch, so '39' is unreachable from DELETE FILE BY DEFINITION
    /// rather than by omission, and this method returns null on both arms.</para>
    /// <para>The <paramref name="overridden"/> arm is therefore not dead code and must not be "simplified" away:
    /// GR18's second sentence ("If the OVERRIDE phrase is specified, the file attributes are not checked") is a
    /// guarantee the program is entitled to, and carrying it here is what makes a future NON-EMPTY set — the
    /// OPEN statement's own set is non-empty and reads the physical file's format (kb/Work PB802) — a
    /// change to ONE method instead of a silent behaviour change for every program that wrote OVERRIDE to opt
    /// out. A non-empty set plugs in below the guard, and nowhere else.</para></summary>
    private static string? ValidateFixedFileAttributes(FileConnector c, bool overridden)
    {
        if (overridden) return null;   // GR18 — "the file attributes are not checked"
        _ = c;                         // the GR19 validated set is empty (A.1 item 50): nothing to compare
        return null;
    }

    /// <summary>True when a file connector OTHER than the statement's currently has open the physical file that
    /// <paramref name="target"/>'s path names now (§2023:9.1.13.9 GR2 — the DELETE FILE sharing conflict is defined over "another
    /// file connector" plainly, so a non-sharing-registered open connector counts too). ⛔ THE PHYSICAL FILE, NOT THE PATH:
    /// a connector open on a file since removed or renamed away outside the run unit is open on ANOTHER
    /// file than the one the path names, and refuses nobody's DELETE FILE of it. Every successful OPEN is in its file's state
    /// (<see cref="PhysicalFileTable.State.Open"/>) until its CLOSE, so the file's state answers.</summary>
    private bool OpenByAnotherConnector(FileConnector target)
    {
        var file = registry.Physical.For(target.HostPath, HostFile.IdentityAt(target.HostPath));
        foreach (var other in file.Open.Keys)
            if (!CobolNames.Same(other, name)) return true;
        return false;
    }

    /// <summary>The holder of a DELETE FILE's sharing conflict the host reported ('62', §2023:9.1.13.9 GR2): this run unit's own when
    /// it holds the file through what a CLOSE under commit control kept or through its own transaction — no RETRY wait releases
    /// that (DOC-A.1-109) — otherwise another run unit, which can.</summary>
    private RetryAttempt DeleteFileHeld(FileConnector c) =>
        registry.Sharing.RunUnitHoldsAgainst(name, c.HostPath, static _ => true) || registry.Sharing.OwnTransactionRefuses(c, exclusive: true)
            ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
            : RetryAttempt.OutsideRunUnit(FileStatusCode.DeleteFileSharing);
}
