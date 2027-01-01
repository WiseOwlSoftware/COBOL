// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// One DELETE file of one file connector (ISO §2023:14.9.10 Format 2, COBOL-2023), one body for all three organizations: the
/// open connector, the fixed file attributes, the sharing conflict with every other holder of the physical file under
/// the statement's RETRY phrase, and the removal. <see cref="FileRegistry.DeleteFile(string, FileRetryKind, long, bool)"/> makes one.
/// </summary>
internal sealed class DeleteFileStatement(FileRegistry registry, string name, FileRetryKind retryKind, long retryAmount)
{
    /// <summary>Execute the statement; <paramref name="overridden"/> is the GR18 OVERRIDE phrase. Returns the I-O status.</summary>
    public string Execute(bool overridden)
    {
        var c = registry.Require(name);
        // (a DELETE FILE accesses the connector, FUNCTION EXCEPTION-FILE r2a, §2023:15.28.4, recorded by the status
        // assignment below, the one access-recording path)
        // §2023:14.9.10.4 GR14, "If the file associated with file-name-1 is not present, the execution of the DELETE FILE
        // statement is successful and the I-O status value in the file connector referenced by file-name-1 is set to
        // '05'." A bare `ASSIGN USING data-name-1` connector has no associated file until one runs: §2023:12.4.5.3 GR3
        // establishes the association at an OPEN, SORT or MERGE and at no other statement, so before the first of
        // those there is no physical file for this statement to find, and GR14 is its own answer. The alternative
        // (re-resolving data-name-1 here) would be an implementor extension to GR3's closed list of associating
        // statements, on the one verb where guessing wrong DESTROYS DATA, and would delete
        // the registration-default `<file-name>.txt` the program never named. GR13's '41' is not skipped by
        // ordering: an unassociated connector cannot be open, because Open associates before it opens.
        if (c.HostPath.Length == 0) { c.SetStatus(FileStatusCode.OptionalFileNotFound); return FileStatusCode.OptionalFileNotFound; }
        registry.ReleaseWaitingRecords();   // as before an OPEN: the run unit may wait here for one that waits for these records
        string status;
        // '41' GR13: but a permanent error in effect on the open connector (§2023:9.1.13.1) answers first.
        if (c.Modes.Transition(FileOperation.DeleteFile) is { } alreadyOpen) status = c.PermanentErrorInEffect ?? alreadyOpen;
        else if (CannotBeFollowed(c) is { } nowhere) status = nowhere;
        else if (ValidateFixedFileAttributes(c, overridden) is { } conflict)
            status = conflict;                                             // '39' GR18: see the method
        else if (UnfinishedCommit(c) is { } unfinished) status = unfinished;
        else if (c.Link is not null && CannotBeFollowed(c) is { } since) status = since;   // the COMMIT that was finished may have removed the link
        else if (c.CommitControlled) status = DeleteCovered(c);
        // §2023:9.1.13.9 GR2 asks about every other file connector: this run unit's are the registry's to see, and
        // another run unit's only the host's (asked before the delete, because a Unix unlink
        // succeeds over an open file). Inside the retry loop, because another run unit can close mid-loop, and
        // each attempt says which holder refused it, since only one outside the run unit can.
        // Asked only after GR13: the host probe cannot tell this connector's own handle from a foreign one, so
        // for an open connector it would report an outside holder that never lets go, and RETRY FOREVER would
        // wait for ever on a statement GR13 has already answered '41'.
        // This run unit's own transaction, met through a connector no APPLY COMMIT names, is a holder no RETRY wait releases.
        else if (RetryDiscipline.RetryLoop(() =>
                     OpenByAnotherConnector(c) ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
                     : registry.Sharing.OwnTransactionRefuses(c, exclusive: true) ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
                     : HostFile.IsHeldByAnother(c.HostPath) ? DeleteFileHeld(c)
                     : RetryAttempt.InRunUnit(FileStatusCode.Success), retryKind, retryAmount) is var sharing
                 && sharing != FileStatusCode.Success)
            status = sharing;   // '62' GR15/§2023:9.1.13.9 GR2 (the file is not deleted)
        // GR14's '05' is only for a file that is absent, and GR16's '37' is for one that is there but refused,
        // so the presence question has three answers, and it is asked through the one shared probe
        // (HostFile.Probe): File.Exists swallows every access error and answers false, which would classify a
        // present but unobservable file as gone. The OPEN presence decision in all three connectors asks the
        // same probe, so the rule is written down only once.
        else
            switch (HostFile.Probe(c.HostPath))
            {
                case FilePresence.Absent:
                    status = FileStatusCode.OptionalFileNotFound;   // '05' GR14: a successful completion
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
                        File.Delete(c.Link ?? c.HostPath);
                        status = FileStatusCode.Success;
                    }
                    catch (FileNotFoundException) { status = FileStatusCode.OptionalFileNotFound; }      // '05' GR14
                    catch (DirectoryNotFoundException) { status = FileStatusCode.OptionalFileNotFound; } // '05' GR14
                    catch (UnauthorizedAccessException) { status = FileStatusCode.PermissionDenied; }    // '37' GR16
                    catch (IOException ex) { status = HostFaultStatus.DeleteFileStatus(ex); }         // '37' GR17 / '30'
                    break;
            }
        // Nothing else is deleted, and the absence is the design. A physical file's §2023:9.1.6
        // fixed file attributes live IN THE FILE (RecordFraming's store header for a keyed file, nothing at all
        // for a sequential one) so destroying the file destroys them, and there is no second artifact that
        // could outlive it and be compared (§2023:14.9.27.4 GR10) against a different file later created at the same
        // path.
        c.SetStatus(status);
        return status;
    }

    /// <summary>The name leads to what is there when this statement is executed, by links that may have other targets than at the last OPEN. What is asked about the file is asked of the one it leads to;
    /// what is removed is the name, so of a symbolic link (<see cref="FileConnector.Link"/>) the link. '30' (§2023:9.1.13.6 GR1) for links in a circle; null to go on.</summary>
    private string? CannotBeFollowed(FileConnector c)
    {
        try { c.Follow(); }
        catch (IOException ex) { return HostFaultStatus.DeleteFileStatus(ex); }
        registry.Transactions.RetireWhatIsOfAnotherPath(name, c);
        return null;
    }

    /// <summary>The entry step (<see cref="PendingCommits"/>), as at an OPEN: what a run unit that died left of a transaction is ended first, so the file this statement deletes is the one the
    /// last COMMIT left, and nothing brings back a file it deleted. '62' (§2023:9.1.13.9 GR2) while another program holds what is needed for it, '30' when this process cannot finish a
    /// COMMIT that was decided; null to go on.</summary>
    private string? UnfinishedCommit(FileConnector c)
    {
        string? status = null;
        _ = RetryDiscipline.RetryLoop(() =>
        {
            var pending = PendingCommits.Enter(registry.Medium, c.HostPath);
            status = pending switch
            {
                PendingCommit.None => null,
                PendingCommit.Held => FileStatusCode.DeleteFileSharing,
                _ => FileStatusCode.PermanentError,
            };
            return RetryAttempt.OutsideRunUnit(pending is PendingCommit.Held ? FileStatusCode.DeleteFileSharing : FileStatusCode.Success);
        }, retryKind, retryAmount);
        return status;
    }

    /// <summary>DELETE FILE of a file under commit control. §2023:14.9.10.4 GR15's NOTE lets a ROLLBACK restore the file, so it stays until the COMMIT: the statement tells the transaction
    /// that it is removed (<see cref="ChangeBuffer.Removed"/>), after which the run unit's connectors under commit control do not find it, and the transaction holds it against everybody else
    /// (<see cref="FileChanges.HoldAlone"/>). What would refuse the removal is therefore asked here.
    /// <para>GR15's conflict is a file <i>"locked by another file connector"</i>, which the handle that this connector's CLOSE kept is not. That handle is given back for the question, because its
    /// own share mode refuses the host's probe; whatever does not remove the file takes it back, and the file lock with it.</para></summary>
    private string DeleteCovered(FileConnector covered)
    {
        string path = Path.GetFullPath(covered.HostPath);
        var transaction = registry.Transactions.Changes;
        var standing = transaction.Of(path);
        bool isNew = standing is { NewFilePath: not null };   // what the transaction has put in the place of the file it removes is there, and nowhere else
        if (registry.Sharing.IsHeldForARemovedLink(covered)) return FileStatusCode.DeleteFileSharing;          // '62' GR15
        if (!isNew && standing is { Changes.Removed: not null }) return FileStatusCode.OptionalFileNotFound;   // '05' GR14
        KeptHandleGiveBack? givenBack = null;
        FileChanges? changes = null;
        try
        {
            string sharing = RetryDiscipline.RetryLoop(() =>
            {
                if (OpenByAnotherConnector(covered)) return RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing);
                givenBack = covered.GiveBackForRemoval();
                if ((standing is { Alone: not null } && !isNew) || !covered.HeldByAnotherAtDelete()) return RetryAttempt.InRunUnit(FileStatusCode.Success);
                var held = DeleteFileHeld(covered);
                (givenBack, var kept) = (null, givenBack);
                kept?.Dispose();   // the RETRY wait finds what the CLOSE kept whole
                return held;
            }, retryKind, retryAmount);
            if (sharing != FileStatusCode.Success) return sharing;   // '62' GR15: the file is not deleted
            if (isNew)
            {
                givenBack?.SuspendFileLock();
                standing!.DropTheNewFile();
                standing.Log.Removed(WhatIsRemoved(standing.Changes.Removed!.Identity));
                givenBack?.Removed();
                return FileStatusCode.Success;
            }
            switch (HostFile.Probe(path))
            {
                case FilePresence.Absent: return FileStatusCode.OptionalFileNotFound;     // '05' GR14
                case FilePresence.Unauthorized: return FileStatusCode.PermissionDenied;   // '37' GR16
            }
            if (!HostFile.PermitsRemoval(covered.Link ?? path)) return FileStatusCode.PermissionDenied;   // '37' GR16, GR17
            var identity = HostFile.IdentityAt(path);
            changes = transaction.Begin(path, identity);
            givenBack?.SuspendFileLock();   // a column published through a handle on the file is another handle on it
            changes.HoldAlone(registry.Medium);
            changes.Log.Removed(WhatIsRemoved(identity));
            givenBack?.Removed();
            return FileStatusCode.Success;
        }
        catch (UnauthorizedAccessException) { return FileStatusCode.PermissionDenied; }   // '37' GR16
        catch (IOException ex) { return HostFaultStatus.DeleteFileStatus(ex); }          // '37' GR17 / '30'
        finally
        {
            if (changes is { ExcludesOthers: false }) changes.LetGo();
            givenBack?.Dispose();
        }

        LoggedFile WhatIsRemoved(PhysicalFileIdentity? file) =>
            new(file) { Link = covered.Link is { } link ? new(link, HostLinks.IdentityOf(link)) : null };
    }

    /// <summary>§2023:14.9.10.4 GR18: the fixed-file-attribute match a DELETE FILE performs when the OVERRIDE phrase
    /// is not specified. Returns the attribute-conflict status ('39') or null when there is no conflict.
    /// <para>This is the one place the §2023:14.9.10.4 GR19 validated set is defined, and today that set is empty,
    /// uniformly and by design: the determination recorded as the Annex A.1 item 50 row in
    /// docs/conformance/7. GR19 obliges the implementor to DEFINE which fixed-file attributes
    /// are validated; it nowhere requires the set to be non-empty, so an empty definition discharges it. With
    /// nothing validated there is nothing to mismatch, so '39' is unreachable from DELETE file by definition
    /// rather than by omission, and this method returns null on both arms.</para>
    /// <para>The <paramref name="overridden"/> arm is therefore not dead code and must not be "simplified" away:
    /// GR18's second sentence ("If the OVERRIDE phrase is specified, the file attributes are not checked") is a
    /// guarantee the program is entitled to, and carrying it here is what makes a future non-empty set (the
    /// OPEN statement's own set is non-empty and reads the physical file's format) a
    /// change to one method instead of a silent behaviour change for every program that wrote OVERRIDE to opt
    /// out. A non-empty set plugs in below the guard, and nowhere else.</para></summary>
    private static string? ValidateFixedFileAttributes(FileConnector c, bool overridden)
    {
        if (overridden) return null;   // GR18: "the file attributes are not checked"
        _ = c;                         // the GR19 validated set is empty (A.1 item 50): nothing to compare
        return null;
    }

    /// <summary>True when a file connector OTHER than the statement's currently has open the physical file that
    /// <paramref name="target"/>'s path names now (§2023:9.1.13.9 GR2, the DELETE FILE sharing conflict is defined over "another
    /// file connector" plainly, so a non-sharing-registered open connector counts too). The PHYSICAL FILE, not the path:
    /// a connector open on a file since removed or renamed away outside the run unit is open on another
    /// file than the one the path names, and refuses nobody's DELETE FILE of it. Every successful OPEN is in its file's state
    /// (<see cref="PhysicalFileTable.State.Open"/>) until its CLOSE, so the file's state answers.</summary>
    private bool OpenByAnotherConnector(FileConnector target)
    {
        var file = registry.Physical.For(target.HostPath, HostFile.IdentityAt(target.StoredAt));
        return file.IsOpenByAnother(name);
    }

    /// <summary>The holder of a DELETE FILE's sharing conflict the host reported ('62', §2023:9.1.13.9 GR2): this run unit's own when
    /// it holds the file through what a CLOSE under commit control kept or through its own transaction, no RETRY wait releases
    /// that (DOC-A.1-109), otherwise another run unit, which can.</summary>
    private RetryAttempt DeleteFileHeld(FileConnector c) =>
        registry.Sharing.RunUnitHoldsAgainst(name, c.HostPath, static _ => true) || registry.Sharing.OwnTransactionRefuses(c, exclusive: true)
            ? RetryAttempt.InRunUnit(FileStatusCode.DeleteFileSharing)
            : RetryAttempt.OutsideRunUnit(FileStatusCode.DeleteFileSharing);
}
