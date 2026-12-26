// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ ONE CLOSE OF ONE FILE CONNECTOR (ISO §2023:14.9.6), in the form the statement writes, with the prevention of a later OPEN that
/// its LOCK phrase makes. Every CLOSE is one: the statement's own (<see cref="FileRegistry"/>'s CLOSE entries each make one) and
/// the implicit ones of a run unit's end, a displaced connector and a deleted object, which reach it through
/// <see cref="FileRegistry.CloseIfOpen"/>.
/// </summary>
internal readonly struct CloseStatement(FileRegistry registry, string name)
{
    /// <summary>⛔ THE ONE CLOSE DISPATCH — §2023:14.9.6.4 GR3: <i>"The results of executing each type of CLOSE for
    /// each category of physical file are summarized in Table 14, Relationship of categories of physical files
    /// and the format of the CLOSE statement."</i> The cell is looked up in <see cref="Table14"/> from the
    /// written form and the connector's own <see cref="FileConnector.Category"/> (§2023:14.9.6.4 GR2), and its
    /// symbols are then EXECUTED. No written form carries a hand-copied transcription of its own
    /// Non-unit cell: the (b)/(c) columns are represented and the category placement lives
    /// in <see cref="FileConnector.Category"/>.
    ///
    /// <para>§2023:14.9.6.4 GR1 is hoisted here, ahead of every symbol: <i>"The file connector referenced by
    /// file-name-1 shall be open. If the file connector is not open, the CLOSE statement is unsuccessful and
    /// the I-O status indicator for the file connector is set to '42'."</i> One rule, one place — and it is
    /// what keeps <see cref="SharedClose"/>'s lock release off the unsuccessful path, where the connector holds
    /// nothing to release and GR9's "execution of the CLOSE statement" has performed none of its actions.</para></summary>
    public void Execute(CloseFormat format)
    {
        try { CloseCell(format); }
        finally { registry.SettleOwing(); }   // the settlement rides the state transition, not its callers
    }

    private void CloseCell(CloseFormat format)
    {
        var c = registry.Require(name);
        var cell = Table14.Cell(format, c.Category);
        // Table 14's 'N/A' cells are the non-sequential × phrase combinations §2023:14.9.6.3 SR1 forbids at BIND
        // time ("The NO REWIND, REEL, and UNIT phrases may be used only with files that are of sequential
        // organization"), so reaching one is a COMPILER defect, never a program error — the old guard's
        // pattern-match miss silently skipped the status assignment and left the FILE STATUS item stale.
        //
        if (cell.HasFlag(CloseSymbol.NotApplicable))
            throw new InvalidOperationException(
                $"CLOSE {format} reached a {c.Category} connector '{name}' — Table 14 marks that cell N/A and "
                + "§2023:14.9.6.3 SR1 rejects it at bind time (kb/Work PB140/PB235)");
        // Symbols a, b, d and f manipulate a unit, a volume pointer or a reel position. No supported medium is
        // in category (b) or (c) (PhysicalFileCategory), so no reachable cell carries one; performing the rest
        // of such a cell and silently dropping these would be a partial CLOSE reported as a whole one.
        if ((cell & Table14.UnitStructuredOnly) != 0)
            throw new InvalidOperationException(
                $"CLOSE {format} on a {c.Category} file needs Table 14 symbols {cell & Table14.UnitStructuredOnly}, "
                + "which require a reel/unit-structured medium — WiseOwl COBOL supports none (docs/CONFORMANCE.md "
                + "§7, A.1 item 24); a new medium must implement them here (kb/Work PB235)");
        bool absent = c.OptionalNotPresent;   // read BEFORE the close (the FPI state survives it)
        // e) Close unit, non-unit-media branch: "Execution of this statement is considered successful. The file
        // remains in the open mode, the file position indicator is unchanged, the I-O status indicator for the
        // file connector is set to '07', and no other action takes place." (§2023:14.9.6.4 GR3 symbol e). "No other
        // action" is also why this arm does NOT call SharedClose: the connector is still OPEN, so releasing the
        // file lock GR9 gave it — or its record locks — would leave an open connector arbitrating against
        // nothing (§2023:14.9.6.4 GR9's release is the "Close file" symbol c's, which this cell does not contain).
        // §2023:14.9.6.4 GR6: for an ABSENT optional input file "no end-of-file or unit processing is performed",
        // so the '07' that describes unit processing is not owed and the close is the plain-successful '00'.
        if (cell.HasFlag(CloseSymbol.CloseUnit))
        {
            c.SetStatus(c.Modes.Transition(FileOperation.Close)
                        ?? (absent ? FileStatusCode.Success
                        : FileStatusCode.PhraseOnNonReelMedium));
            return;
        }
        // §2023:14.9.6.4 GR1 — the not-open guard, ahead of any closing action.
        if (c.Modes.Transition(FileOperation.Close) is { } notOpen) { c.SetStatus(notOpen); return; }
        // c) Close file: "Closing operations specified by the implementor are executed." WiseOwl COBOL's are
        // documented at docs/CONFORMANCE.md §7, A.1 item 24 (which makes them a required documented
        // item) — flush/persist/dispose in CloseCore, plus the §2023:14.9.6.4 GR9 lock release here.
        SharedClose(c);   // every connector: every successful OPEN registered it
        c.Close();
        // g) Optional phrases ignored: "The CLOSE statement is executed as if none of the optional phrases were
        // present. The I-O status indicator for the file connector is set to '07'." — §2023:9.1.13.2 GR6's
        // phrase-on-a-non-reel-medium warning, which rides a SUCCESSFUL close only (an unsuccessful '30' keeps
        // its own status) and is not owed for the GR6 absent-optional case.
        if (cell.HasFlag(CloseSymbol.PhrasesIgnored) && !absent && c.Status[0] == '0')
            c.SetStatus(FileStatusCode.PhraseOnNonReelMedium);
    }

    /// <summary>Deregister a connector's open entry on CLOSE and release its record locks (§2023:9.1.15's <i>"The file
    /// lock is removed by an explicit or implicit CLOSE statement executed for that file connector"</i> /
    /// §2023:14.9.6.4 GR9). ⛔ UNCONDITIONAL: every successful OPEN registers, so every CLOSE must deregister — a release
    /// gated on a declared posture (<see cref="SharingPolicy.ShareOf"/>) would miss a plain connector, which is registered in every case,
    /// and making the registration total without making the release total would leave a closed
    /// connector arbitrating forever. It runs only inside the CLOSE dispatch, which every close
    /// path enters, with the connector the dispatch already holds — so a displaced registration is
    /// deregistered under its OWN host path, before its replacement is stored.</summary>
    private void SharedClose(FileConnector c)
    {
        if (c.Physical is not { } st) return;   // never opened through this registry: nothing registered
        st.Open.Remove(name);
        // Its record locks go with it, EXCEPT those of a file in an APPLY COMMIT clause: §2023:14.9.6.4 GR9, "Except when the file is specified in an APPLY
        // COMMIT clause, the file lock and any record locks associated with the file connector referenced by file-name-1 are
        // released by the execution of the CLOSE statement", and §2023:9.1.16 releases them at a COMMIT or ROLLBACK
        // (ReleaseCommitLocks), or the run unit's end (CloseAll) - the connector's own decision (FileConnector.CloseKeepsLocks),
        // the one its handle's keeping rests on.
        if (!c.CloseKeepsLocks) st.Locks.ReleaseAll(name);
    }

    /// <summary>CLOSE … WITH LOCK — close, then prevent reopen (a subsequent OPEN is status 38). Only a
    /// SUCCESSFUL close locks: §2023:14.9.6.4 GR1 makes a not-open CLOSE ('42') unsuccessful, and an unsuccessful
    /// CLOSE performs none of its closing actions — an unconditional add would poison every later OPEN of a
    /// file whose CLOSE WITH LOCK failed.
    /// <para>⛔ WHAT IS LOCKED IS A FUNCTION OF THE EDITION (<see cref="DialectBehavior.CloseWithLockLocksFileConnector"/>).
    /// From COBOL-2002 it is the FILE CONNECTOR: §2014:14.9.26.3 GR24 <i>"If the file connector referenced by
    /// file-name-1 is locked by a previously-executed CLOSE statement with the LOCK phrase, the execution of the OPEN statement
    /// is unsuccessful"</i>, so another SELECT of the same physical file still opens it. At COBOL-85 it is the PHYSICAL FILE:
    /// §1985:IX.1.3.4 gives 38 when <i>"an OPEN statement is attempted on a file previously closed with lock"</i>, and §1985:II.2
    /// makes that term <i>"mean the physical file regardless of the file-name used in the COBOL program"</i>, so every OPEN of
    /// the file through any file-name answers 38 for the rest of the run unit. That lock is kept on the physical file's own
    /// state, the one the OPEN arbitrates against (<see cref="LockPreventsOpen"/>), never on a path or a name.</para></summary>
    public void ExecuteWithLock()
    {
        var c = registry.Require(name);
        Execute(CloseFormat.Normal);
        if (c.Status[0] != '0') return;
        if (DialectBehaviors.IsActive(DialectBehavior.CloseWithLockLocksFileConnector, c.Edition)) registry.SetClosedWithLock(name, true);
        else
            // A successful CLOSE closed an open connector, and every OPEN associates its connector with the physical file
            // before it opens it (OpenStatement), so a closed connector with no physical file is a runtime defect.
            (c.Physical ?? throw new InvalidOperationException($"CLOSE WITH LOCK of '{name}': the connector has no physical file"))
                .ClosedWithLock = true;
    }

    /// <summary>Whether a CLOSE WITH LOCK prevents this OPEN of the connector <paramref name="name"/> (<paramref name="c"/>) on
    /// the physical file <paramref name="file"/> (<see cref="ExecuteWithLock"/>): from COBOL-2002 the connector is locked
    /// (§2014:14.9.26.3 GR24), at COBOL-85 the physical file (§1985:IX.1.3.4, §1985:II.2).</summary>
    public static bool LockPreventsOpen(FileRegistry registry, string name, FileConnector c, PhysicalFileTable.State file) =>
        DialectBehaviors.IsActive(DialectBehavior.CloseWithLockLocksFileConnector, c.Edition)
            ? registry.IsClosedWithLock(name)
            : file.ClosedWithLock;
}
