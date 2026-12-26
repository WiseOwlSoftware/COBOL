// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.ExceptionServices;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// ⛔ THE RUN UNIT'S COMMIT AND ROLLBACK COORDINATION (§2023:14.9.7, §2023:14.9.36, §2023:9.1.18.5; DESIGN-runtime-library.md
/// 2.2.1.10 and 2.2.2; DESIGN-architecture-review §8.3's FileRegistry row): the run unit's transactions — the
/// keyed stores' and the sequential journals' — found by their holders and committed or rolled back one physical file at a
/// time, the state a CLOSE under commit control kept once its connector left the registry (<see cref="_retired"/>,
/// <see cref="_retiredSequential"/>), the transactions a ROLLBACK is owed (<see cref="_rollbackOwed"/>), and which connectors
/// are under commit control (<see cref="RegisterCommitControl"/>). It is a subsystem of its own beside the open-file table:
/// <see cref="FileRegistry"/> keeps the connectors and hands this type its table through one seam (<see cref="FileRegistry.Connectors"/>, the physical-file table, the
/// store table and the host medium); this type tells the registry when an ending is settled
/// (<see cref="FileRegistry.SettleOwing"/>).
/// </summary>
internal sealed class TransactionCoordinator(FileRegistry registry)
{
    /// <summary>⛔ WHAT A CLOSE UNDER COMMIT CONTROL KEPT THAT NO CONNECTOR HOLDS ANY MORE (<see cref="KeptFile"/>): the connector
    /// left the registry (<see cref="FileRegistry.Connectors"/>) (displaced by a re-registration, dropped with its object) or an ASSIGN USING
    /// associated it with another physical file (<c>OpenStatement.Associate</c>), so the handle that is its file lock,
    /// its attachment to the run unit's store and the transaction in it, and its record locks belong to the file they were kept
    /// on and are found by the name of the file-name that kept them. §2023:12.4.6.3.4 GR5 keeps an APPLY COMMIT clause active after its runtime element is canceled for as long as it
    /// <i>"has not been deactivated by a COMMIT or ROLLBACK statement"</i>, and §2023:14.9.7.4 GR3-GR4 and §2023:9.1.16 give the COMMIT the changes, the
    /// file locks and the record locks of the files those clauses name — so a canceled element's connector is no less
    /// the COMMIT's and the ROLLBACK's for being replaced by its element's next activation. They are found here by
    /// <see cref="TransactionHolders"/> and given back with the rest (<see cref="ReleaseCommitLocks"/>,
    /// <c>FileRegistry.CloseAll</c>); a state dropped with its handle open would be one no COMMIT, ROLLBACK or
    /// run-unit end could ever reach. A connector's OPEN of the same physical file under the same name takes the state over
    /// instead when it can (<see cref="Reclaim"/>).</summary>
    private readonly List<(string Name, KeptFile Kept)> _retired = [];

    /// <summary>⛔ A COVERED SEQUENTIAL CONNECTOR THAT LEFT THE REGISTRY (displaced, or dropped with its object) still
    /// holding what its CLOSE under commit control kept (<see cref="SequentialConnector.ReleaseKept"/>): its handle is the file
    /// lock until the COMMIT or ROLLBACK and the handle a ROLLBACK writes the file through, so it is kept here, as
    /// <see cref="_retired"/> keeps a keyed connector's (DESIGN-runtime-library.md 2.2.2.9).</summary>
    private readonly List<SequentialConnector> _retiredSequential = [];

    /// <summary>⛔ THE TRANSACTIONS A ROLLBACK IS OWED (one rule, one place, for every storage engine: the keyed store's and the
    /// sequential journal's), each told by <see cref="TransactionHolder.Identity"/>: a ROLLBACK of it the medium refused, or a
    /// COMMIT of it whose decision the medium may hold or may not (UNACKNOWLEDGED), or whose reversal is still to be rolled back.
    /// A COMMIT refused before its decision owes nothing: the transaction is intact, and a later COMMIT (a declarative's retry,
    /// when checking kept item 8's ROLLBACK from running) may commit it. <see cref="Commit"/> never commits one (<see cref="CommitHolder"/>); a ROLLBACK that
    /// completes takes it out, and a transaction no holder reaches any more is taken out at the next COMMIT or ROLLBACK.</summary>
    private readonly HashSet<(object Store, ulong Id)> _rollbackOwed = [];

    /// <summary>The run unit's transactions on sequential physical files (<see cref="SequentialTransactions"/>).</summary>
    internal SequentialTransactions Sequential => _sequential ??= new SequentialTransactions(Medium, registry.Stores.NextOrder);

    private SequentialTransactions? _sequential;

    /// <summary>The run unit's host medium: every transaction journal writes through it (<see cref="FileRegistry.Medium"/>).</summary>
    private IHostMedium Medium => registry.Medium;

    /// <summary>Record what a CLOSE under commit control of the connector registered as <paramref name="name"/> kept, as
    /// <see cref="KeyedConnector.KeptSink"/> hands it over when the connector is retired (<see cref="Retire"/>).</summary>
    internal void Keep(string name, KeptFile kept) => _retired.Add((name, kept));

    /// <summary>Whether anything here stands that §2023:9.1.18.5 ends at the run unit's termination: a kept state of a connector
    /// that left the registry, or an open transaction (<see cref="FileRegistry.SettleOwing"/>).</summary>
    internal bool Stand => _retired.Count > 0 || _retiredSequential.Count > 0 || TransactionHolders().Count > 0;

    /// <summary>The retired half of the run unit's own hold on the physical file at <paramref name="host"/> (§2023:14.9.7.4 GR4; the
    /// registered half is <c>SharingPolicy.RunUnitHoldsAgainst</c>'s): whether a retired connector's kept handle still holds the file
    /// and its Table 19 column (null when not known) is one <paramref name="refuses"/> picks.</summary>
    internal bool RetiredHoldAgainst(string host, Func<ExistingSharingColumn?, bool> refuses)
    {
        foreach (var s in _retiredSequential)
            if (s.KeepsTheFile && HostFile.PhysicalFileComparer.Equals(s.HostPath, host) && refuses(s.KeptColumn)) return true;
        foreach (var (_, kept) in _retired)
            if (kept.HoldsTheFile && HostFile.PhysicalFileComparer.Equals(kept.HostPath, host) && refuses(kept.Column)) return true;
        return false;
    }

    /// <summary>A new run unit (<see cref="FileRegistry.Reset"/>): the run unit's implicit CLOSE gave back what was kept and ended
    /// every transaction it could; the rest are the dead-owner step's.</summary>
    internal void Clear()
    {
        _retired.Clear();
        _retiredSequential.Clear();
        _rollbackOwed.Clear();
    }

    /// <summary>The seam of the retire witnesses: the transaction the run unit still has in the file that connector
    /// <paramref name="name"/>'s CLOSE under commit control kept and the coordinator now keeps (<see cref="_retired"/>), 0 when none.</summary>
    internal ulong RetiredTransactionOf(string name) =>
        _retired.Where(r => CobolNames.Same(r.Name, name)).Select(r => r.Kept.OpenTransaction).FirstOrDefault();

    // ── The connectors under commit control (DESIGN-runtime-library.md 2.2.1.10) ────────────────────────────

    /// <summary>⛔ PUT A KEYED FILE CONNECTOR UNDER COMMIT CONTROL — the activation of a runtime element whose APPLY COMMIT
    /// clause names it (§2023:12.4.6.3.4). §2023:9.1.16: <i>"For files subject to commit and
    /// rollback the LOCK clause and the UNLOCK statement shall not be specified and instead an implicit LOCK MODE IS
    /// AUTOMATIC WITH LOCK ON MULTIPLE RECORDS is applied automatically."</i> — so the connector's record-locking posture
    /// is that one, keeping the file control entry's SHARING (a READ then locks its record in the region, §2023:12.4.5.9.4 GR4);
    /// and its WRITE, REWRITE and DELETE keep the record's before-image and HOLD the record (and every unique key value the
    /// change frees) in the run unit's transaction on the physical file (<see cref="KeyedConnector.CommitControlled"/>).
    /// Its OPEN sets nothing in the file: commit control is a transaction in the TRANSACTIONS tree, not a property of the
    /// file. A SEQUENTIAL connector's changes are its run unit's transaction journal (2.2.2), and its posture
    /// with no SHARING clause is <c>SHARING WITH NO OTHER</c> for every open mode, INPUT included (2.2.2.4: the implementor's,
    /// §2023:9.1.15 — the one handle serves every mode of the transaction, and only the stricter default serves OUTPUT).</summary>
    internal void RegisterCommitControl(string name)
    {
        var c = registry.Require(name);
        if (c is not (KeyedConnector or SequentialConnector)) throw FileRegistry.MisroutedVerb("APPLY COMMIT", name, c);
        registry.Sharing.PutUnderCommitControl(name, c);
        // The state a ROLLBACK before the next COMMIT restores is the connector's at the activation; a connector another active
        // clause names (an EXTERNAL file, §2023:12.4.6.3.4 GR2) keeps the one it has.
        if (!c.CommitControlled) c.NoteCommitted(registry.IsClosedWithLock(name));
        c.CommitControlled = true;
    }

    /// <summary>⛔ TAKE A FILE CONNECTOR OUT OF COMMIT CONTROL — the inverse of <see cref="RegisterCommitControl"/>, run when
    /// the last APPLY COMMIT clause naming it is DEACTIVATED (<see cref="TransactionControl"/>): §2023:14.9.7.4
    /// GR3, <i>"The COMMIT statement also deactivates any APPLY COMMIT clauses in exited initial programs and canceled
    /// runtime elements"</i>, and §2023:14.9.36.4 GR6 for the ROLLBACK. From then on the file is not "specified in" an
    /// active clause, so its changes are not the next ROLLBACK's (§2023:14.9.36.4 GR3: <i>"All files and data-items
    /// referenced in active APPLY COMMIT clauses are restored"</i>), §2023:14.6.13.1.3 GR8 does not apply to it, and
    /// §2023:9.1.16's implicit AUTOMATIC posture gives way to the file control entry's own. The COMMIT or ROLLBACK that
    /// deactivates the clause has already ended the file's transaction and given back what its CLOSE kept; a transaction
    /// whose rollback the medium refused stays owed, found by its open transaction id and not by this flag
    /// (<see cref="_rollbackOwed"/>).</summary>
    internal void ReleaseCommitControl(string name)
    {
        if (registry.Connectors.TryGetValue(name, out var c))
        {
            c.CommitControlled = false;
            c.ForgetCommitted();
        }
        registry.Sharing.TakeOutOfCommitControl(name);
    }

    /// <summary>The runtime element instance that described <paramref name="name"/> has ended (<see cref="TransactionControl.Retire"/>). Its
    /// internal file connector ended with it (§2023:14.9.5.4 GR3, GR9), so there is no open state for a ROLLBACK to restore. An external
    /// one is the run unit's (§2023:13.18.22.4 GR4a) and keeps its own.</summary>
    internal void EndWithItsElement(string name)
    {
        if (!FileRegistryKey.IsExternal(name) && registry.Connectors.TryGetValue(name, out var c)) c.ForgetCommitted();
    }

    /// <summary>Whether <paramref name="name"/>'s connector is under commit control — "a file subject to an active APPLY
    /// COMMIT clause" (§2023:14.6.13.1.3 GR8, <see cref="TransactionControl.RollbackOnFatal"/>).</summary>
    internal bool IsCommitControlled(string name) =>
        registry.Connectors.TryGetValue(name, out var c) && c.CommitControlled;

    // ── What a CLOSE under commit control kept ──────────────────────────────────────────────────────────────

    /// <summary>A connector <paramref name="c"/>, registered as <paramref name="name"/>, is about to leave the registry (displaced, or dropped with its object) after its CLOSE, or to
    /// be associated with another physical file (<c>OpenStatement.Associate</c>): if that CLOSE kept the handle, the locks and the
    /// transaction a CLOSE under commit control keeps, they move to <see cref="_retired"/>, where the next COMMIT or ROLLBACK,
    /// or the run unit's end, ends them (<see cref="ReleaseCommitLocks"/>, <c>FileRegistry.CloseAll</c>). Nothing else leaves a
    /// connector holding anything: every other CLOSE released it all (<c>CloseStatement.SharedClose</c>).</summary>
    internal void Retire(string name, FileConnector? c)
    {
        if (c is KeyedConnector k) k.RetireKept();
        else if (c is SequentialConnector { CloseKeepsLocks: true, Modes.IsOpen: false } covered) _retiredSequential.Add(covered);
    }

    /// <summary>⛔ THE ELEMENT'S NEXT ACTIVATION OPENS WHAT ITS PREVIOUS ONE'S CLOSE KEPT: the
    /// connector a registration displaced is closed and of THIS run unit, and §2023:9.1.13.9 GR1 owes '61' only against a physical
    /// file <i>"currently open by another file connector"</i>; the handle it kept is what is left of its file lock (§2023:9.1.15),
    /// which prevents OTHER run units. So the OPEN of the replacement under the same name, on the same physical file and
    /// under commit control (<see cref="KeyedConnector.InheritKept"/>) takes the kept state over as a re-OPEN of the
    /// displaced connector would have, rather than meet the kept handle's share mode. It runs at the OPEN (the host path
    /// is the OPEN's: a dynamic ASSIGN, §2023:12.4.5.3 GR3, fixes it only there), once: a retired connector that is not
    /// matched stays in <see cref="_retired"/> for the COMMIT, the ROLLBACK or the run unit's end.</summary>
    internal void Reclaim(string name, FileConnector c)
    {
        if (_retired.Count == 0 || c is not KeyedConnector next) return;
        int at = _retired.FindIndex(r => CobolNames.Same(r.Name, name) && next.InheritKept(r.Kept));
        if (at >= 0) _retired.RemoveAt(at);
    }

    /// <summary>The holders of this run unit's open transactions — one per physical file — in the order of the run unit's
    /// open stores (2.2.1.10, <i>"Files are committed one at a time, in the order of the run unit's open stores"</i>): the
    /// place <see cref="StoreTable"/> stamped on each file's store (<see cref="KeyedStore.OpenOrder"/>), whoever holds the
    /// transaction now, so a state a CLOSE kept and the registry retired (<see cref="_retired"/>: its connector displaced, or
    /// associated with another file and perhaps holding a later file's transaction open) keeps the place of its file. Neither
    /// the registration order nor the order of the two collections is that order. A
    /// file both a retired state and a registered connector reach has ONE transaction, told by the retired state's name.
    /// <para>⛔ A file is told by its STORE, never by its path: the transaction lives in the run unit's store of
    /// the physical file, and two physical files can stand at one path in a run unit - one removed or renamed away outside it
    /// while a connector still holds it, and the one made at the path since (<see cref="StoreTable"/>) - each with a transaction
    /// of its own, which a path would have folded into one, leaving the other uncommitted.</para></summary>
    private List<TransactionHolder> TransactionHolders()
    {
        // ⛔ A FILE'S TRANSACTION JOURNAL (2.2.2.6): the registry's, in the same order, told by the name of the covered connector
        // that holds the file (the one the program tests), or of any covered connector on its path. A RELATIVE or INDEXED file's
        // journal (its creation or capture, 2.2.2.14) and the run unit's keyed transaction in the file are ONE transaction on
        // ONE physical file: the journal's holder commits and rolls back both (CommitKeyed, RollbackKeyed), so the keyed one is
        // not a holder of its own.
        var owners = new List<TransactionHolder>();
        var journaled = new HashSet<string>(HostFile.PhysicalFileComparer);
        if (_sequential is { } sequential)
            foreach (var (journal, order) in sequential.Open)
            {
                owners.Add(new(CoveredNameOf(journal.HostPath) ?? "", null, null, order, journal));
                if (journal.OfKeyedFile) journaled.Add(journal.HostPath);
            }
        owners.AddRange(KeyedTransactionHolders().Where(h => !journaled.Any(path => OnPhysicalFile(h.HostPath, path))));
        return [.. owners.OrderBy(h => h.Order)];
    }

    /// <summary>The run unit's keyed transactions, one per store (<see cref="TransactionHolders"/>): what a CLOSE kept and the
    /// registry retired, then the connectors attached to a store with a transaction standing.</summary>
    private List<TransactionHolder> KeyedTransactionHolders()
    {
        var seen = new HashSet<KeyedStore>(ReferenceEqualityComparer.Instance);
        var owners = new List<TransactionHolder>();
        foreach (var (name, kept) in _retired)
            if (kept.OpenTransaction != 0 && seen.Add(kept.Store)) owners.Add(new(name, null, kept, kept.Store.OpenOrder));
        foreach (var (name, c) in registry.Connectors)
            if (c is KeyedConnector { TransactionStore: { Transaction: not 0 } store } k && seen.Add(store))
                owners.Add(new(name, k, null, store.OpenOrder));
        return owners;
    }

    /// <summary>The name of a covered connector on the physical file at <paramref name="hostPath"/>: an open one first, then one
    /// that holds the handle its CLOSE kept, then any.</summary>
    private string? CoveredNameOf(string hostPath)
    {
        string? any = null;
        foreach (var (name, c) in registry.Connectors)
        {
            if (!c.CommitControlled || !OnPhysicalFile(c.HostPath, hostPath)) continue;
            if (c.Modes.IsOpen) return name;
            any ??= name;
        }
        return any;
    }

    /// <summary>Whether <paramref name="hostPath"/> (a connector's, possibly relative or empty) names the physical file at the absolute
    /// <paramref name="physical"/> (<see cref="HostFile.PhysicalFileComparer"/>).</summary>
    private static bool OnPhysicalFile(string hostPath, string physical) =>
        hostPath.Length > 0 && HostFile.PhysicalFileComparer.Equals(Path.GetFullPath(hostPath), physical);

    /// <summary>⛔ COMMIT a RELATIVE or INDEXED file's transaction that a creation or a capture journaled (2.2.2.14):
    /// first the run unit's keyed transaction in the file as it stands now, promoted (2.2.1.10) — a transaction that lived in a
    /// file the capture removed or replaced ended with it (a DELETE FILE's removal, <see cref="KeptHandleGiveBack.Removed"/>; an OPEN
    /// OUTPUT's creation, which ends the kept state), and one whose store holds no writable file is REFUSED, never forgotten
    /// (a store left without its handle is not a removed file) — then the journal's own three regions
    /// (2.2.2.6), through a handle of the run unit on the file. The order is what makes the COMMIT atomic: a death between the
    /// two leaves the journal open, and the next entry restores the before file, so the file reads as at the last COMMIT; a
    /// refusal of either is the COMMIT's (item 8's ROLLBACK follows), and a reversed decision is rolled back at once.</summary>
    private CommitOutcome CommitKeyed(SequentialJournal journal)
    {
        foreach (var holder in KeyedTransactionHolders().Where(h => OnPhysicalFile(h.HostPath, journal.HostPath)))
            if (holder.Commit(this) is var keyed and not CommitOutcome.Committed) return keyed;
        var outcome = journal.Commit(KeyedHandleOn(journal.HostPath));
        switch (outcome)
        {
            case CommitOutcome.Committed:
                Sequential.End(journal);
                break;
            case CommitOutcome.Reversed:
                _ = RollbackKeyed(journal);
                break;
        }
        return outcome;
    }

    /// <summary>⛔ ROLL BACK a RELATIVE or INDEXED file's transaction that a creation or a capture journaled (§2023:14.9.36.4 GR3, <i>"restored
    /// to the state they were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT statements
    /// had previously been executed"</i>; 2.2.2.7, 2.2.2.14), under the entry mutex. A capture (<c>K</c>): the journal
    /// restores the before file through a handle of the run unit (<see cref="KeyedJournalData"/>), and before its decision the run
    /// unit's store of the file adopts the restored file and rolls back the keyed transaction it holds — the run unit's uncommitted
    /// changes of before the capture (<see cref="AdoptRestoredStores"/>); the transaction in the replaced file goes with it. A
    /// creation (START <c>A</c>): the run unit's keyed transaction in the file rolled back, every handle of the run unit on the
    /// file given back and the file removed; the connectors that opened it since are closed first (<see cref="CloseOpenedSince"/>).
    /// A journal that never captured (a capture refused
    /// before its <c>K</c>) changed nothing: the keyed transaction rolls back as any does. A refused step leaves the rollback OWED.</summary>
    private StoreStatus RollbackKeyed(SequentialJournal journal)
    {
        string path = journal.HostPath;
        CloseOpenedSince(path);
        var keyed = KeyedTransactionHolders().Where(h => OnPhysicalFile(h.HostPath, path)).ToList();
        try
        {
            using var mutex = Sequential.HoldEntryMutex(path);
            if (!journal.Replaced)
                foreach (var holder in keyed)
                    if (holder.Rollback(this) != StoreStatus.Ok) return StoreStatus.PermanentError;
            using var data = new KeyedJournalData(this, path);
            if (!journal.Rollback(data, f => AdoptRestoredStores(path, f))) return StoreStatus.PermanentError;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return StoreStatus.PermanentError; }
        Sequential.End(journal);
        return StoreStatus.Ok;
    }

    /// <summary>The restore's last step for a keyed file (<see cref="RollbackKeyed"/>): every store of the run unit on the physical
    /// file at <paramref name="path"/> — an attached connector's, a retired kept state's — adopts the file restored through
    /// <paramref name="through"/> and rolls back the transaction it holds (<see cref="KeyedStore.AdoptRestored"/>); with no store
    /// holding it, a covered connector on the path does it through a store made for that alone. False on a refusal.</summary>
    private bool AdoptRestoredStores(string path, FileStream through)
    {
        var seen = new HashSet<KeyedStore>(ReferenceEqualityComparer.Instance);
        KeyedConnector? covered = null;
        foreach (var c in registry.Connectors.Values)
        {
            if (c is not KeyedConnector k || !OnPhysicalFile(k.HostPath, path)) continue;
            if (k.CommitControlled) covered ??= k;
            if (k.TransactionStore is { } store && seen.Add(store) && k.AdoptRestored(through) != StoreStatus.Ok) return false;
        }
        foreach (var (_, kept) in _retired)
            if (OnPhysicalFile(kept.HostPath, path) && seen.Add(kept.Store) && kept.AdoptRestored(through) != StoreStatus.Ok) return false;
        return seen.Count > 0 || covered is null || covered.AdoptRestored(through) == StoreStatus.Ok;
    }

    /// <summary>A writable handle of the run unit on the keyed file at <paramref name="path"/>: an open connector's, or one a CLOSE under
    /// commit control kept; null when it holds none (a DELETE FILE removed the file).</summary>
    private FileStream? KeyedHandleOn(string path) =>
        registry.Connectors.Values.OfType<KeyedConnector>().Where(k => OnPhysicalFile(k.HostPath, path)).Select(k => k.WritableHandle)
            .Concat(_retired.Where(r => OnPhysicalFile(r.Kept.HostPath, path)).Select(r => r.Kept.WritableStream))
            .FirstOrDefault(h => h is not null);

    /// <summary>⛔ THE PHYSICAL FILE AS A KEYED FILE'S JOURNAL ROLLBACK REACHES IT (2.2.2.7; <see cref="IJournalData"/>): a writable handle
    /// the run unit already holds on it (<see cref="KeyedHandleOn"/>) — a host whose share modes are mandatory refuses any other
    /// beside it — else one opened for the purpose and closed with the rollback. Before a creation's removal every handle of the
    /// run unit on the file is given back with what its CLOSE kept (<see cref="ReleaseKeptOn"/>).</summary>
    private sealed class KeyedJournalData(TransactionCoordinator coordinator, string path) : IJournalData, IDisposable
    {
        private readonly SequentialJournal.AuxiliaryData _opened = new(coordinator.Medium, path);

        public FileStream Writable(bool create) => coordinator.KeyedHandleOn(path) ?? _opened.Writable(create);

        public void Release()
        {
            _opened.Release();
            coordinator.ReleaseKeptOn(path);
            coordinator.LeaveTheRemovedFile(path);
        }

        public void Dispose() => _opened.Dispose();
    }

    /// <summary>Give back what every CLOSE under commit control kept of the keyed file at <paramref name="path"/> — the registered
    /// connectors' and the retired states' — before a ROLLBACK removes the file a creation made (<see cref="KeyedJournalData"/>).</summary>
    private void ReleaseKeptOn(string path)
    {
        foreach (var (name, c) in registry.Connectors.ToArray())
            if (c is KeyedConnector { Modes.IsOpen: false } k && OnPhysicalFile(k.HostPath, path)) ReleaseKeptOf(name, k);
        foreach (var retired in _retired.Where(r => OnPhysicalFile(r.Kept.HostPath, path)).ToArray())
        {
            retired.Kept.Release();
            _retired.Remove(retired);
        }
    }

    /// <summary>Every keyed connector of the run unit still OPEN on the keyed file at <paramref name="path"/> — one no APPLY COMMIT
    /// clause names; the others are closed (<see cref="CloseOpenedSince"/>) — leaves it before a ROLLBACK removes the file a creation
    /// made (<see cref="KeyedJournalData"/>, <see cref="KeyedConnector.LeaveTheRemovedFile"/>).</summary>
    private void LeaveTheRemovedFile(string path)
    {
        foreach (var c in registry.Connectors.Values)
            if (c is KeyedConnector { Modes.IsOpen: true } k && OnPhysicalFile(k.HostPath, path)) k.LeaveTheRemovedFile();
    }

    /// <summary>The covered sequential connectors on the physical file at <paramref name="hostPath"/>, the retired ones included:
    /// the open one, whose writer the COMMIT and ROLLBACK flush and whose handle they reach the file through, before the closed
    /// ones that kept theirs.</summary>
    private IEnumerable<SequentialConnector> CoveredOn(string hostPath) =>
        registry.Connectors.Values.OfType<SequentialConnector>().Concat(_retiredSequential)
            .Where(s => s.CommitControlled || _retiredSequential.Contains(s))
            .Where(s => s.HostPath.Length > 0 && HostFile.PhysicalFileComparer.Equals(Path.GetFullPath(s.HostPath), hostPath))
            .OrderBy(s => s.Modes.IsOpen ? 0 : 1);

    /// <summary>⛔ COMMIT one sequential file's transaction (DESIGN-runtime-library.md 2.2.2.6): the covered writers' buffers
    /// released, then the journal's three regions through the handle of the covered connector that holds the file (null when a
    /// DELETE FILE removed it). A reversed decision (region 3) is rolled back at once; a COMMIT that leaves the transaction open
    /// answers <see cref="CommitOutcome.Refused"/> or <see cref="CommitOutcome.Unacknowledged"/>, and item 8's ROLLBACK follows.</summary>
    private CommitOutcome CommitSequential(SequentialJournal journal)
    {
        var covered = CoveredOn(journal.HostPath).ToList();
        try { foreach (var c in covered) c.FlushForCommit(); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return CommitOutcome.Refused; }   // region 1
        var outcome = journal.Commit(covered.Select(c => c.HandleForCommit).FirstOrDefault(h => h is not null));
        switch (outcome)
        {
            case CommitOutcome.Committed:
                Sequential.End(journal);
                foreach (var c in covered) c.AfterCommit();
                break;
            case CommitOutcome.Reversed:
                _ = RollbackSequential(journal);
                break;
        }
        return outcome;
    }

    /// <summary>⛔ ROLL BACK one sequential file's transaction (2.2.2.7): the connectors that opened the file since the last COMMIT closed
    /// (<see cref="CloseOpenedSince"/>), then, under the entry mutex, the writers' buffers that stayed open released (their bytes are
    /// the transaction's own appends, which the rollback removes), the journal's one sequence through the handle of the covered
    /// connector that holds the file (or one opened for the purpose), and each connector that stayed open put right
    /// (<see cref="SequentialConnector.AfterRollback"/>). A refused step leaves the rollback OWED: the transaction stays open for the
    /// next COMMIT, ROLLBACK or the run unit's end.</summary>
    private StoreStatus RollbackSequential(SequentialJournal journal)
    {
        CloseOpenedSince(journal.HostPath);
        var covered = CoveredOn(journal.HostPath).ToList();
        try
        {
            foreach (var c in covered) c.FlushForRollback();
            using var mutex = Sequential.HoldEntryMutex(journal.HostPath);
            // A handle opened for the purpose is closed whatever the rollback did: one left open past a
            // refusal would refuse the owed rollback's own START A removal on Windows, and another run unit's exclusive OPEN.
            using var data = new SequentialJournalData(Medium, journal.HostPath, covered);
            if (!journal.Rollback(data)) return StoreStatus.PermanentError;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return StoreStatus.PermanentError; }
        Sequential.End(journal);
        foreach (var c in covered) c.AfterRollback();
        return StoreStatus.Ok;
    }

    /// <summary>⛔ THE PHYSICAL FILE AS A SEQUENTIAL FILE'S JOURNAL ROLLBACK REACHES IT (2.2.2.7; <see cref="IJournalData"/>): through the handle of
    /// the covered connector that holds it, else through one opened for the purpose. Before a creation's removal every covered
    /// connector on the file gives back what it holds of it, for each of their handles refuses the removal where the host's share
    /// modes are mandatory.</summary>
    private sealed class SequentialJournalData(IHostMedium medium, string path, IReadOnlyList<SequentialConnector> covered) : IJournalData, IDisposable
    {
        private readonly SequentialJournal.AuxiliaryData _opened = new(medium, path);

        public FileStream Writable(bool create)
        {
            // An OPTIONAL file's connector open on no file holds none, and is not given one: its file was not there at the COMMIT.
            var holder = covered.FirstOrDefault(c => c.HandleForCommit is not null) ?? covered.FirstOrDefault(c => !c.Modes.IsOpen);
            return holder is null ? _opened.Writable(create) : ((IJournalData)holder).Writable(create);
        }

        public void Release()
        {
            _opened.Release();
            foreach (var c in covered) ((IJournalData)c).Release();
        }

        public void Dispose() => _opened.Dispose();
    }

    /// <summary>One physical file's transaction of this run unit, the name it is told by and its file's place in the order of
    /// the open stores: the connector that holds it open, or — a connector that is closed and associated with another file, or
    /// replaced — what its CLOSE kept (<see cref="_retired"/>).</summary>
    private readonly record struct TransactionHolder(string Name, KeyedConnector? Connector, KeptFile? Kept, long Order,
        SequentialJournal? Journal = null)
    {
        /// <summary>The transaction itself, whoever holds it now: the sequential journal, or the keyed store and its id (a
        /// connector's and the state its CLOSE kept reach one store, so a transaction keeps its identity across the two).</summary>
        public (object Store, ulong Id) Identity =>
            Journal is { } j ? (j, 0) : Connector is { } c ? (c.TransactionStore!, c.OpenTransaction) : (Kept!.Store, Kept.OpenTransaction);

        /// <summary>Whether the transaction <paramref name="identity"/> named still stands: its journal not retired, or its store
        /// still holding that id (a keyed COMMIT reversed is over, and its id may be drawn again).</summary>
        public bool Stands((object Store, ulong Id) identity) => Journal is { } j ? !j.Retired : Identity == identity;

        /// <summary>The physical file's host path: the journal's (absolute), the connector's or the kept state's.</summary>
        public string HostPath => Journal?.HostPath ?? Connector?.HostPath ?? Kept!.HostPath;

        public CommitOutcome Commit(TransactionCoordinator coordinator) =>
            Journal is { } j ? j.OfKeyedFile ? coordinator.CommitKeyed(j) : coordinator.CommitSequential(j)
            : Connector is { } c ? c.CommitTransaction() : Kept!.CommitTransaction();

        public StoreStatus Rollback(TransactionCoordinator coordinator) =>
            Journal is { } j ? j.OfKeyedFile ? coordinator.RollbackKeyed(j) : coordinator.RollbackSequential(j)
            : Connector is { } c ? c.RollbackTransaction() : Kept!.RollbackTransaction();
    }

    /// <summary>The file-name whose I-O status a refused COMMIT or ROLLBACK is told through (§2023:9.1.13.1): the connector registered
    /// under <paramref name="name"/> now, which is the one the program tests.</summary>
    private void TellPermanentError(string name)
    {
        if (registry.Connectors.TryGetValue(name, out var c)) c.SetStatus(FileStatusCode.PermanentError);
    }

    /// <summary>⛔ COMMIT (§2023:14.9.7.4 GR3: <i>"The execution of the COMMIT statement permanently applies any changes made to
    /// the files specified in all the active APPLY COMMIT clauses and releases all record locks associated with those
    /// files."</i>; DESIGN-runtime-library.md 2.2.1.10). For every physical file with a transaction of this run unit, one at
    /// a time in the order of the run unit's open stores (per file):
    /// the promotion that decides it. Then the region's READ locks of every connector under commit control (§2023:9.1.16:
    /// <i>"A COMMIT statement releases all record locks for files subject to commit and rollback"</i>) and the handles kept
    /// by connectors closed under commit control (§2023:9.1.15: <i>"the file lock is removed by the COMMIT statement"</i>).
    /// <para>COMMIT has no I-O status (§2023:9.1.13.1), so a COMMIT the medium refuses is told through the refused FILE: its status
    /// '30', the permanent error of §2023:9.1.13.1 in effect, and the name returned — the caller raises EC-I-O-PERMANENT-ERROR
    /// for it, the fatal condition for which §2023:14.6.13.1.3 GR8 executes a ROLLBACK unconditionally (the files after it
    /// are not committed; those before it are). Null when every file committed.</para></summary>
    public string? Commit()
    {
        foreach (var holder in OwedTransactionHolders())
            if (CommitHolder(holder) != CommitOutcome.Committed)
            {
                TellPermanentError(holder.Name);
                return holder.Name;
            }
        ReleaseCommitLocks();
        foreach (var (name, c) in registry.Connectors)
            if (c.CommitControlled) c.NoteCommitted(registry.IsClosedWithLock(name));
        registry.SettleOwing();
        return null;
    }

    /// <summary>⛔ A TRANSACTION A ROLLBACK IS OWED IS NEVER COMMITTED (§2023:14.9.36.4 GR3, <i>"restored to the state they were in at
    /// the execution of the last COMMIT statement"</i>; §2023:14.6.13.1.3 GR8; DESIGN-runtime-library.md 2.2.1.10 and 2.2.2.7),
    /// for every storage engine in this one place: once a ROLLBACK of
    /// it was refused, or its COMMIT left it UNACKNOWLEDGED or reversed and not rolled back (<see cref="_rollbackOwed"/>), the only statements the run unit executes
    /// on it are ROLLBACKs. A later COMMIT, the program's or the implicit one of a run unit that then ends normally (§2023:9.1.18.5),
    /// is refused before it touches the medium, and its caller rolls back again: the changes a ROLLBACK was asked to undo — a
    /// half-run restore among them — are never made permanent.</summary>
    private CommitOutcome CommitHolder(TransactionHolder holder)
    {
        var identity = holder.Identity;   // read first: a keyed COMMIT that ends the transaction gives its id back
        if (_rollbackOwed.Contains(identity)) return CommitOutcome.Refused;
        var outcome = holder.Commit(this);
        if (outcome is CommitOutcome.Unacknowledged or CommitOutcome.Reversed && holder.Stands(identity))
            _rollbackOwed.Add(identity);   // a reversal already rolled back is over
        return outcome;
    }

    /// <summary>This run unit's transactions (<see cref="TransactionHolders"/>), with <see cref="_rollbackOwed"/> brought to them:
    /// a transaction no holder reaches any more (it ended, or the dead-owner step settled it) owes nothing.</summary>
    private List<TransactionHolder> OwedTransactionHolders()
    {
        var holders = TransactionHolders();
        if (_rollbackOwed.Count > 0) _rollbackOwed.IntersectWith(holders.Select(h => h.Identity));
        return holders;
    }

    /// <summary>⛔ ROLLBACK (§2023:14.9.36.4 GR3: <i>"All files and data-items referenced in active APPLY COMMIT clauses are
    /// restored to the state they were in at the execution of the last COMMIT statement or the start of the run unit if no
    /// COMMIT statements had previously been executed."</i>; 2.2.1.10, 2.2.2.7) — the files' half (the data items are the
    /// compiler's). For every physical file with a transaction of this run unit, ONE statement that re-applies the run unit's
    /// before-images and drops its holdings, touching no other run unit's record. Every file opened since the last COMMIT is closed
    /// (<see cref="CloseOpenedSince"/>). Then every file that was open at the last COMMIT and is not now is opened again
    /// (<see cref="ReopenClosedSince"/>), and the region's READ locks (§2023:9.1.16: <i>"A ROLLBACK statement releases all
    /// record locks for files subject to commit and rollback"</i>) and the kept handles are given back.
    /// <para>A file whose ROLLBACK the medium refuses keeps its transaction (the dead-owner step restores it once the run unit is
    /// gone) with what its CLOSE kept, is closed and not opened again, and is told as COMMIT's is: '30' on the file, its name returned. A file that cannot be opened again
    /// is told by its OPEN's I-O status. Every other file is still restored; the first refused one is the name returned.</para>
    /// <para>The refused file, which may be closed now, keeps the mode the ROLLBACK closed it in or tried to open it in for the USE procedure
    /// its status selects (§2023:14.9.49.4 GR6b to GR6e, <see cref="OpenModeMachine.BeginClose"/>), until the statement ends
    /// (<c>CobolFile.EndModeScope</c>).</para></summary>
    public string? Rollback()
    {
        var unrestored = RollbackChanges(out string? refused);
        CloseOpenedSince();
        ReopenClosedSince(unrestored, ref refused);
        ReleaseCommitLocks();
        foreach (var (name, c) in registry.Connectors)
            if (c.CommitControlled && !CobolNames.Same(name, refused)) c.Modes.EndModeScope();
        registry.SettleOwing();
        return refused;
    }

    /// <summary>The changes' half of a ROLLBACK, one physical file at a time (<see cref="Rollback"/>). Returns the host paths of the files
    /// whose ROLLBACK the medium refused, and in <paramref name="refused"/> the name the first of them is told by.</summary>
    private HashSet<string> RollbackChanges(out string? refused)
    {
        refused = null;
        var unrestored = new HashSet<string>(HostFile.PhysicalFileComparer);
        foreach (var holder in OwedTransactionHolders())
        {
            var identity = holder.Identity;
            if (holder.Rollback(this) == StoreStatus.Ok)
            {
                _rollbackOwed.Remove(identity);
                continue;
            }
            _rollbackOwed.Add(identity);
            unrestored.Add(Path.GetFullPath(holder.HostPath));
            TellPermanentError(holder.Name);
            refused ??= holder.Name;
        }
        return unrestored;
    }

    /// <summary>⛔ CLOSE EVERY FILE UNDER COMMIT CONTROL THAT WAS OPENED SINCE THE LAST COMMIT (§2023:9.1.15: <i>"In the case of a file subject to
    /// commit and rollback, where a file was not open prior to the previous commit or if none the start of the run unit and was
    /// subsequently opened, the file lock is released by the ROLLBACK statement"</i>; §2023:14.9.36.4 GR3). A file closed and opened again
    /// since is one of them: the OPEN that stands is not the COMMIT's, which <see cref="ReopenClosedSince"/> then makes again. It is a
    /// CLOSE under commit control, so the handle a ROLLBACK writes the file through is kept until the ROLLBACK's end.
    /// <para>A file with a transaction journal is closed before its changes are rolled back (<paramref name="path"/>, that file): what the
    /// CLOSE writes, a print file's last line end, goes with them, and no handle keeps a file the ROLLBACK removes. Any other file is
    /// closed after them (<paramref name="path"/> null, every file): a keyed CLOSE promotes the store, which is then the restored one.</para></summary>
    private void CloseOpenedSince(string? path = null)
    {
        foreach (var (name, c) in registry.Connectors.ToArray())
            if (c.OpenedSinceTheCommit && (path is null || OnPhysicalFile(c.HostPath, path)))
            {
                c.Modes.BeginClose();
                _ = c.OutsideTheProgram(() => registry.Close(name));   // an unsuccessful CLOSE leaves no open mode either (§2023:14.9.6.4 GR8)
            }
    }

    /// <summary>⛔ OPEN AGAIN EVERY FILE UNDER COMMIT CONTROL THAT WAS OPEN AT THE LAST COMMIT AND IS NOT NOW (§2023:14.9.36.4 GR3, <i>"This includes
    /// the setting of all file and record locks on those files"</i>), in the order of their OPENs, a CLOSE WITH LOCK since undone with
    /// the CLOSE. What the CLOSE of the COMMIT's own OPEN kept is taken over, so its file lock never leaves the run unit; everything
    /// else kept is given back first, for it may refuse the OPEN. A file in <paramref name="unrestored"/> holds changes a ROLLBACK still
    /// owes and stays closed until the ROLLBACK that restores it. An OPEN that is refused (another run unit took the file once
    /// its lock was given up, the medium) leaves the file closed with the OPEN's I-O status and its name in
    /// <paramref name="refused"/> when no file was refused before it; the next ROLLBACK attempts it again.</summary>
    private void ReopenClosedSince(HashSet<string> unrestored, ref string? refused)
    {
        var owed = new List<(string Name, FileConnector Connector, CommittedOpen Open)>();
        foreach (var (name, c) in registry.Connectors)
        {
            if (!c.CommitControlled || c.Committed is not { } committed) continue;
            registry.SetClosedWithLock(name, committed.ClosedWithLock);
            if (c.ClosedSinceTheCommit is { } open && !unrestored.Contains(Path.GetFullPath(open.HostPath))) owed.Add((name, c, open));
            else c.RestoreWriteAnchor();
        }
        if (owed.Count == 0) return;
        List<Exception>? failures = null;
        ReleaseAllKept(ref failures, keep: owed);
        foreach (var (name, c, open) in owed.OrderBy(o => o.Open.Number))
        {
            c.Modes.BeginOpen(open.Mode);
            string status = c.OutsideTheProgram(() => OpenStatement.MakeAgain(registry, name, c, open));
            if (c.Modes.IsOpen) continue;
            c.SetStatus(status);
            refused ??= name;
        }
        Throw(failures);
    }

    /// <summary>What COMMIT and ROLLBACK both release: every region record lock of a connector under commit control (its
    /// READ locks; a change's lock is a holding, already gone with the transaction) and every handle kept by a connector
    /// closed under commit control.</summary>
    private void ReleaseCommitLocks()
    {
        List<Exception>? failures = null;
        ReleaseAllKept(ref failures);
        Throw(failures);
    }

    /// <summary>The failures <see cref="ReleaseAllKept"/> collected, once every release was attempted.</summary>
    private static void Throw(List<Exception>? failures)
    {
        if (failures is [var only]) ExceptionDispatchInfo.Throw(only);
        if (failures is not null)
            throw new AggregateException("the release of what a CLOSE under commit control kept failed for more than one file", failures);
    }

    /// <summary>Give back everything every connector under commit control holds past a CLOSE (<see cref="ReleaseKeptOf"/>), the
    /// retired ones included (<see cref="_retired"/>), whether or not one release fails: a failure is collected into
    /// <paramref name="failures"/>, never allowed to leave a later connector holding its handle. A release that threw has
    /// spent its kept state all the same (<see cref="KeyedConnector.ReleaseKept"/>), so the list ends empty.
    /// <paramref name="keep"/>: the files a ROLLBACK is about to open again, whose OPEN takes over what the CLOSE of the
    /// COMMIT's own OPEN kept (<see cref="ReopenClosedSince"/>); that stays. What was kept of a keyed file whose transaction a ROLLBACK is
    /// owed stays too, for the next ROLLBACK restores the file through it, except <paramref name="atRunUnitEnd"/>, which leaves the
    /// transaction to the dead-owner step.</summary>
    internal void ReleaseAllKept(ref List<Exception>? failures, List<(string Name, FileConnector Connector, CommittedOpen Open)>? keep = null,
        bool atRunUnitEnd = false)
    {
        foreach (var (name, c) in registry.Connectors.ToArray())
        {
            if (keep is not null && c.KeptIsTheCommitsOwn && keep.Exists(k => ReferenceEquals(k.Connector, c))) continue;
            if (!atRunUnitEnd && c is KeyedConnector { TransactionStore: { } store } && IsOwed(store)) continue;
            try
            {
                if (c is KeyedConnector { CommitControlled: true } k) ReleaseKeptOf(name, k);
                else if (c is SequentialConnector { CommitControlled: true } s)
                {
                    registry.ReleaseAllForConnector(name);
                    s.ReleaseKept();
                }
            }
            catch (Exception failure) { (failures ??= []).Add(failure); }
        }
        foreach (var s in _retiredSequential.ToArray())
        {
            try { s.ReleaseKept(); }
            catch (Exception failure) { (failures ??= []).Add(failure); }
        }
        _retiredSequential.Clear();
        // A keyed connector associated with another file since left what its CLOSE kept here, for its OPEN of the COMMIT's file to take over (Reclaim).
        bool ItsOpenTakesOver((string Name, KeptFile Kept) retired) => keep is not null && keep.Exists(k =>
            CobolNames.Same(k.Name, retired.Name) && HostFile.PhysicalFileComparer.Equals(k.Open.HostPath, retired.Kept.HostPath));
        foreach (var retired in _retired.ToArray())
        {
            if (ItsOpenTakesOver(retired) || (!atRunUnitEnd && IsOwed(retired.Kept.Store))) continue;
            _retired.Remove(retired);
            // A retired connector's key can leave the registry (CloseAndDrop) or name another file by now (Associate), so the kept
            // state gives back its record locks itself, by its own owner name and physical-file state.
            try { retired.Kept.Release(); }
            catch (Exception failure) { (failures ??= []).Add(failure); }
        }
    }

    /// <summary>Whether a ROLLBACK is owed the transaction the run unit has in <paramref name="store"/> (<see cref="_rollbackOwed"/>).</summary>
    private bool IsOwed(KeyedStore store) => store.Transaction != 0 && _rollbackOwed.Contains((store, store.Transaction));

    /// <summary>What a registered keyed connector under commit control holds at a COMMIT, a ROLLBACK or the run unit's end (§2023:9.1.16,
    /// <i>"A COMMIT statement releases all record locks for files subject to commit and rollback"</i>; §2023:9.1.18.5): the record
    /// locks of its OPEN file — the table's, by name, which also covers a lock no host published — and then everything its CLOSE
    /// kept, which <see cref="KeptFile.Release"/> gives back, as it does for every other path that ends a kept state
    /// (<see cref="KeyedConnector.ReleaseKept"/>). A connector retired from the registry is ended in
    /// <see cref="ReleaseAllKept"/> by its kept state alone, because its key may name another file or none.</summary>
    private void ReleaseKeptOf(string name, KeyedConnector k)
    {
        registry.ReleaseAllForConnector(name);
        k.ReleaseKept();
    }

    /// <summary>The run unit's transactions at its TERMINATION (§2023:9.1.18.5: <i>"When a run unit terminates normally, all file
    /// changes are permanently committed. When a run unit terminates abnormally, all file changes made since the previous
    /// commit or, if none, the beginning of the run unit are rolled back for all files for which there are active APPLY
    /// COMMIT clauses."</i>): committed, or — abnormal — the file-only ROLLBACK of §2023:14.6.12 (a COMMIT refused at the end is
    /// rolled back too, by §2023:14.6.13.1.3 GR8's rule). No file is opened again: the run unit's implicit CLOSEs follow
    /// (<see cref="FileRegistry.CloseAll"/>). What the runtime cannot reach (a kill, a power loss) is the
    /// dead-owner step's. Returns the status of a refused commit of a normal termination, else null.</summary>
    internal string? EndTransactions(bool abnormal)
    {
        string? refused = abnormal ? null : Commit();
        if (!abnormal && refused is null) return null;
        _ = RollbackChanges(out _);
        CloseOpenedSince();
        ReleaseCommitLocks();
        registry.SettleOwing();
        return refused;
    }
}
