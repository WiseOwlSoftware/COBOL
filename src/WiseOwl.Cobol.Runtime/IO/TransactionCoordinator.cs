// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.ExceptionServices;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The run unit's COMMIT and ROLLBACK coordination (§2023:14.9.7, §2023:14.9.36, §2023:9.1.18.5):
/// the changes of the run unit's transaction to every physical file, a plain file's in its log (<see cref="Changes"/>) and a keyed file's in its own pages, committed all or none
/// (<see cref="RunUnitCommit"/>) or rolled back, a COMMIT that did not end (<see cref="_unfinished"/>), the state a CLOSE under commit control kept once its connector left the registry (<see cref="_retired"/>,
/// <see cref="_retiredSequential"/>), the transactions a ROLLBACK is owed (<see cref="_rollbackOwed"/>), and which connectors
/// are under commit control (<see cref="RegisterCommitControl"/>). It is a subsystem of its own beside the open-file table:
/// <see cref="FileRegistry"/> keeps the connectors and hands this type its table through one seam (<see cref="FileRegistry.Connectors"/>, the physical-file table, the
/// store table and the host medium); this type tells the registry when an ending is settled
/// (<see cref="FileRegistry.SettleOwing"/>).
/// </summary>
internal sealed class TransactionCoordinator(FileRegistry registry)
{
    /// <summary>What a CLOSE under COMMIT control kept that no connector holds any more (<see cref="KeptFile"/>): the connector
    /// left the registry (<see cref="FileRegistry.Connectors"/>) (displaced by a re-registration, dropped with its object) or an ASSIGN USING
    /// associated it with another physical file (<c>OpenStatement.Associate</c>), so the handle that is its file lock,
    /// its attachment to the run unit's store and the transaction in it, and its record locks belong to the file they were kept
    /// on and are found by the name of the file-name that kept them. §2023:12.4.6.3.4 GR5 keeps an APPLY COMMIT clause active after its runtime element is canceled for as long as it
    /// <i>"has not been deactivated by a COMMIT or ROLLBACK statement"</i>, and §2023:14.9.7.4 GR3-GR4 and §2023:9.1.16 give the COMMIT the changes, the
    /// file locks and the record locks of the files those clauses name, so a canceled element's connector is no less
    /// the COMMIT's and the ROLLBACK's for being replaced by its element's next activation. They are found here by
    /// <see cref="TransactionHolders"/> and given back with the rest (<see cref="ReleaseCommitLocks"/>,
    /// <c>FileRegistry.CloseAll</c>); a state dropped with its handle open would be one no COMMIT, ROLLBACK or
    /// run-unit end could ever reach. A connector's OPEN of the same physical file under the same name takes the state over
    /// instead when it can (<see cref="Reclaim"/>).</summary>
    private readonly List<(string Name, KeptFile Kept)> _retired = [];

    /// <summary>A covered sequential connector that left the registry (displaced, or dropped with its object) still
    /// holding what its CLOSE under commit control kept (<see cref="SequentialConnector.ReleaseKept"/>): its handle is the file
    /// lock until the COMMIT or ROLLBACK and the handle a ROLLBACK writes the file through, so it is kept here, as
    /// <see cref="_retired"/> keeps a keyed connector's.</summary>
    private readonly List<SequentialConnector> _retiredSequential = [];

    /// <summary>The transactions a ROLLBACK is owed (one rule, one place, for every storage engine), each told by its store and its id there, or by its <see cref="FileChanges"/>: a ROLLBACK of it the medium refused, or a
    /// COMMIT of it whose decision the medium may hold or may not (unacknowledged), or whose reversal is still to be rolled back.
    /// A COMMIT refused before its decision owes nothing: the transaction is intact, and a later COMMIT (a declarative's retry,
    /// when exception checking kept the ROLLBACK of §2023:14.6.13.1.3 GR8 from running) may commit it. <see cref="Commit()"/> never commits one; a ROLLBACK that
    /// completes takes it out, and a transaction no holder reaches any more is taken out at the next COMMIT or ROLLBACK.</summary>
    private readonly HashSet<(object Store, ulong Id)> _rollbackOwed = [];

    /// <summary>The run unit's changes to its files, which the files get at the COMMIT.</summary>
    internal RunUnitChanges Changes => _changes ??= new RunUnitChanges(Medium, registry.Stores.NextOrder) { CannotBeUsed = CannotBeUsed, IsInUse = IsInUse };

    private RunUnitChanges? _changes;

    /// <summary>The COMMIT that did not end: the medium has not said whether it is decided, or it is decided and not yet in every file (<see cref="RunUnitCommit.Progress"/>). Every statement on
    /// one of its files tries again first (<see cref="CannotBeUsed"/>), and so does every COMMIT and ROLLBACK.</summary>
    private RunUnitCommit? _unfinished;

    /// <summary>The run unit's host medium: every transaction journal writes through it (<see cref="FileRegistry.Medium"/>).</summary>
    private IHostMedium Medium => registry.Medium;

    /// <summary>Record what a CLOSE under commit control of the connector registered as <paramref name="name"/> kept, as
    /// <see cref="KeyedConnector.KeptSink"/> hands it over when the connector is retired (<see cref="Retire"/>).</summary>
    internal void Keep(string name, KeptFile kept) => _retired.Add((name, kept));

    /// <summary>Whether anything here stands that §2023:9.1.18.5 ends at the run unit's termination: a kept state of a connector
    /// that left the registry, or an open transaction (<see cref="FileRegistry.SettleOwing"/>).</summary>
    internal bool Stand => _retired.Count > 0 || _retiredSequential.Count > 0 || _unfinished is not null || Changes.InOrder.Any() || TransactionHolders().Count > 0;

    /// <summary>The retired half of the run unit's own hold on the physical file at <paramref name="host"/> (§2023:14.9.7.4 GR4; the
    /// registered half is <c>SharingPolicy.RunUnitHoldsAgainst</c>'s): whether a retired connector's kept handle still holds the file
    /// and its Table 19 column (null when not known) is one <paramref name="refuses"/> picks. What a connector named <paramref name="except"/> kept is passed over.</summary>
    internal bool RetiredHoldAgainst(string host, Func<ExistingSharingColumn?, bool> refuses, string? except = null)
    {
        foreach (var s in _retiredSequential)
            if (!CobolNames.Same(s.LockOwner, except) && s.KeepsTheFile && HostFile.PhysicalFileComparer.Equals(s.HostPath, host) && refuses(s.KeptColumn)) return true;
        foreach (var (name, kept) in _retired)
            if (!CobolNames.Same(name, except) && kept.HoldsTheFile && HostFile.PhysicalFileComparer.Equals(kept.HostPath, host) && refuses(kept.Column)) return true;
        return false;
    }

    /// <summary>A new run unit (<see cref="FileRegistry.Reset"/>): the run unit's implicit CLOSE gave back what was kept and ended
    /// every transaction it could; the rest are the dead-owner step's.</summary>
    internal void Clear()
    {
        _retired.Clear();
        _retiredSequential.Clear();
        _rollbackOwed.Clear();
        LeaveToTheEntryStep();
    }

    /// <summary>The run unit ends: what is still in its logs is left as its death would leave it, for the entry step of the next program (<see cref="PendingCommits"/>).</summary>
    internal void LeaveToTheEntryStep()
    {
        _unfinished?.Abandon();
        _unfinished = null;
        Changes.Leave();
    }

    /// <summary>A seam for the tests of retirement: the transaction the run unit still has in the file that connector
    /// <paramref name="name"/>'s CLOSE under commit control kept and the coordinator now keeps (<see cref="_retired"/>), 0 when none.</summary>
    internal ulong RetiredTransactionOf(string name) =>
        _retired.Where(r => CobolNames.Same(r.Name, name)).Select(r => r.Kept.OpenTransaction).FirstOrDefault();

    // ── The connectors under commit control ────────────────────────────

    /// <summary>Put a keyed or sequential file connector under COMMIT control, the activation of a runtime element whose APPLY COMMIT
    /// clause names it (§2023:12.4.6.3.4). §2023:9.1.16: <i>"For files subject to commit and
    /// rollback the LOCK clause and the UNLOCK statement shall not be specified and instead an implicit LOCK MODE IS
    /// AUTOMATIC WITH LOCK ON MULTIPLE RECORDS is applied automatically."</i>, so the connector's record-locking posture
    /// is that one, keeping the file control entry's SHARING (a READ then locks its record in the region, §2023:12.4.5.9.4 GR4);
    /// and its WRITE, REWRITE and DELETE keep the record's before-image and hold the record (and every unique key value the
    /// change frees) in the run unit's transaction on the physical file (<see cref="FileConnector.CommitControlled"/>).
    /// Its OPEN sets nothing in the file: commit control is a transaction in the TRANSACTIONS tree, not a property of the
    /// file. A sequential connector's changes are in its run unit's log, and its posture
    /// with no SHARING clause is <c>SHARING WITH NO OTHER</c> for every open mode, INPUT included (the implementor's choice under
    /// §2023:9.1.15: the one handle serves every mode of the transaction, and only the stricter default serves OUTPUT).</summary>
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

    /// <summary>Take a file connector out of COMMIT control, the inverse of <see cref="RegisterCommitControl"/>, run when
    /// the last APPLY COMMIT clause naming it is deactivated (<see cref="TransactionControl"/>): §2023:14.9.7.4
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
            c.LeaveCommitControl();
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

    /// <summary>Whether <paramref name="name"/>'s connector is under commit control: "a file subject to an active APPLY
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

    /// <summary>The element's next activation opens what its previous one's CLOSE kept: the
    /// connector a registration displaced is closed and of this run unit, and §2023:9.1.13.9 GR1 owes '61' only against a physical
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

    /// <summary>The holders of this run unit's open transactions (one per physical file) in the order of the run unit's
    /// open stores: the
    /// place <see cref="StoreTable"/> stamped on each file's store (<see cref="KeyedStore.OpenOrder"/>), whoever holds the
    /// transaction now, so a state a CLOSE kept and the registry retired (<see cref="_retired"/>: its connector displaced, or
    /// associated with another file and perhaps holding a later file's transaction open) keeps the place of its file. Neither
    /// the registration order nor the order of the two collections is that order. A
    /// file both a retired state and a registered connector reach has one transaction, told by the retired state's name.
    /// <para>A file is told by its store, never by its path: the transaction lives in the run unit's store of
    /// the physical file, and two physical files can stand at one path in a run unit - one removed or renamed away outside it
    /// while a connector still holds it, and the one made at the path since (<see cref="StoreTable"/>) - each with a transaction
    /// of its own, which a path would have folded into one, leaving the other uncommitted.</para></summary>
    private List<TransactionHolder> TransactionHolders()
    {
        return [.. KeyedTransactionHolders().OrderBy(h => h.Order)];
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
        foreach (var (name, c) in ConnectorsOn(hostPath))
        {
            if (!c.CommitControlled) continue;
            if (c.Modes.IsOpen) return name;
            any ??= name;
        }
        return any;
    }

    /// <summary>Whether <paramref name="hostPath"/> (a connector's, possibly relative or empty) names the physical file at the absolute
    /// <paramref name="physical"/> (<see cref="HostFile.PhysicalFileComparer"/>), or is another name of it by which the transaction changes it.</summary>
    private bool OnPhysicalFile(string hostPath, string physical) =>
        hostPath.Length > 0 && Path.GetFullPath(hostPath) is var full
        && (HostFile.PhysicalFileComparer.Equals(full, physical) || (Changes.OfFull(full) is { } changes && HostFile.PhysicalFileComparer.Equals(changes.HostPath, physical)));

    private readonly Dictionary<string, List<(string Name, FileConnector Connector)>> _byPath = new(HostFile.PhysicalFileComparer);
    private int _byPathIsOf = -1;

    /// <summary>The run unit's connectors on the physical file at the absolute path <paramref name="physical"/> (<see cref="OnPhysicalFile"/>), in a list of the caller's own. They are found by the
    /// path: a COMMIT asks this of each file that it changes, and its cost must not grow with the files that are only open.</summary>
    private List<(string Name, FileConnector Connector)> ConnectorsOn(string physical)
    {
        if (_byPathIsOf != Changes.Associations)
        {
            _byPath.Clear();
            foreach (var (name, c) in registry.Connectors)
            {
                if (c.HostPath.Length == 0) continue;
                string full;
                try { full = Path.GetFullPath(c.HostPath); }
                catch (Exception e) when (e is PathTooLongException or ArgumentException or NotSupportedException) { continue; }   // no path of this host: no file
                if (!_byPath.TryGetValue(full, out var there)) _byPath[full] = there = [];
                there.Add((name, c));
            }
            _byPathIsOf = Changes.Associations;
        }
        return [.. Changes.NamesOf(physical).SelectMany(name => _byPath.GetValueOrDefault(name) ?? [])];
    }

    /// <summary>The keyed connectors under commit control that are open on the new content of the physical file at <paramref name="path"/>.</summary>
    private IEnumerable<KeyedConnector> OnNewContentOf(string path) =>
        ConnectorsOn(path).Select(static on => on.Connector).OfType<KeyedConnector>().Where(static k => k.IsOnNewContent);

    /// <summary>Make the new content of the physical file at <paramref name="path"/> what a program that opens it finds, and give a handle on it that writes, open or kept by a CLOSE; null when
    /// every one only reads: the CLOSE of the last that wrote did it.</summary>
    private FileStream? PromoteNewContent(string path)
    {
        foreach (var k in OnNewContentOf(path))
            if (k.PromoteNewContent() is { } handle) return handle;
        foreach (var (_, kept) in _retired)
            if (kept.NewContentHandle is { } handle && OnPhysicalFile(kept.HostPath, path))
                return kept.PromoteNewContent() == StoreStatus.Ok ? handle : throw new IOException($"the medium refused the new content of '{path}'");
        return null;
    }

    /// <summary>The COMMIT has brought the new content into the physical file: the connectors that are open go on in the file, and the new content is removed.</summary>
    private void GoOnInTheFile(FileChanges changes)
    {
        changes.LetGo();
        foreach (var k in OnNewContentOf(changes.HostPath).ToArray()) k.MoveIntoTheFile();
        ReleaseKeptOn(changes.HostPath);
        changes.RemoveNewContent(Medium);
    }

    /// <summary>Give back what every CLOSE under commit control kept of the physical file at <paramref name="path"/>, which is to be removed.</summary>
    private void ReleaseKeptOn(string path)
    {
        foreach (var (name, c) in ConnectorsOn(path))
        {
            if (c.Modes.IsOpen) continue;
            if (c is KeyedConnector or SequentialConnector { CommitControlled: true }) ReleaseKeptOf(name, c);
        }
        foreach (var s in _retiredSequential.Where(s => OnPhysicalFile(s.HostPath, path)).ToArray())
        {
            _retiredSequential.Remove(s);
            s.ReleaseKept();
        }
        foreach (var retired in _retired.Where(r => OnPhysicalFile(r.Kept.HostPath, path)).ToArray())
        {
            _retired.Remove(retired);
            retired.Kept.Release();
        }
    }

    /// <summary>The covered sequential connectors on the physical file at <paramref name="hostPath"/>, the retired ones included: the open ones before the closed ones that kept their handle.</summary>
    private IEnumerable<SequentialConnector> CoveredOn(string hostPath) =>
        ConnectorsOn(hostPath).Select(static on => on.Connector).OfType<SequentialConnector>().Where(static s => s.CommitControlled)
            .Union(_retiredSequential.Where(s => OnPhysicalFile(s.HostPath, hostPath)))
            .OrderBy(s => s.Modes.IsOpen ? 0 : 1);

    /// <summary>One physical file's transaction of this run unit, the name it is told by and its file's place in the order of
    /// the open stores: the connector that holds it open, or (a connector that is closed and associated with another file, or
    /// replaced) what its CLOSE kept (<see cref="_retired"/>).</summary>
    private readonly record struct TransactionHolder(string Name, KeyedConnector? Connector, KeptFile? Kept, long Order)
    {
        /// <summary>The transaction itself, whoever holds it now: the keyed store and its id (a
        /// connector's and the state its CLOSE kept reach one store, so a transaction keeps its identity across the two).</summary>
        public (object Store, ulong Id) Identity =>
            Connector is { } c ? (c.TransactionStore!, c.OpenTransaction) : (Kept!.Store, Kept.OpenTransaction);

        /// <summary>The physical file's host path: the connector's or the kept state's.</summary>
        public string HostPath => Connector?.HostPath ?? Kept!.HostPath;

        public StoreStatus Prepare(PreparedCommit commit) =>
            Connector is { } c ? c.PrepareTransaction(commit) : Kept!.PrepareTransaction(commit);

        public StoreStatus CommitDecided() =>
            Connector is { } c ? c.CommitDecidedTransaction() : Kept!.CommitDecidedTransaction();

        public CommitOutcome Commit() =>
            Connector is { } c ? c.CommitTransaction() : Kept!.CommitTransaction();

        public StoreStatus Rollback() =>
            Connector is { } c ? c.RollbackTransaction() : Kept!.RollbackTransaction();
    }

    // ── The files of a COMMIT ──────────────────────────────────────────────────────────────────────────────────────

    /// <summary>One physical file with changes of the run unit: the name it is told by, what <see cref="_rollbackOwed"/> knows its transaction by, and its place in a COMMIT.</summary>
    private sealed record ChangedFile(string Name, (object Store, ulong Id) Identity, FileChanges? Logged, CommitPart Part);

    /// <summary>The files with changes of the run unit's transaction, those of a COMMIT that did not end left out: the logged ones, then the keyed ones, each in the order in which the run unit came
    /// to them. <see cref="_rollbackOwed"/> is brought to them: a transaction that no holder reaches any more owes nothing.</summary>
    private List<ChangedFile> ChangedFiles()
    {
        var files = new List<ChangedFile>();
        foreach (var changes in Changes.InOrder.ToArray())
        {
            if (IsUnfinished(changes.HostPath)) continue;
            string path = changes.HostPath;
            var part = new LoggedCommitPart(Medium, changes, () => CoveredOn(path).Select(s => s.HandleForCommit).FirstOrDefault(h => h is { CanRead: true, CanWrite: true }),
                () => changes.Alone is { } held && !HostFile.LeadsTo(path, held.SafeFileHandle) ? throw GoneFromItsPath(path) : PromoteNewContent(path), () => ReleaseKeptOn(path));
            files.Add(new(CoveredNameOf(path) ?? "", (changes, 0), changes, part));
        }
        foreach (var holder in TransactionHolders())
        {
            string path = Path.GetFullPath(holder.HostPath);
            if (IsUnfinished(path)) continue;
            files.Add(new(holder.Name, holder.Identity, null, new StoreCommitPart(path, holder.Commit, holder.Prepare, holder.CommitDecided, holder.Rollback)));
        }
        if (_rollbackOwed.Count > 0) _rollbackOwed.IntersectWith(files.Select(f => f.Identity));
        return files;
    }

    /// <summary>The refusal, before the decision, of a COMMIT of new content whose path does not lead to the file that the transaction holds any more: after such a COMMIT the connector goes on
    /// in the file at the path, which would be another. (Changes in a store's own pages are committed in the file that has them, wherever it is named now: §2023:14.9.7.4 GR3.)</summary>
    private static IOException GoneFromItsPath(string path) => new($"'{path}' does not name the file that the transaction holds");

    private bool IsUnfinished(string fullPath) =>
        _unfinished is { } commit && commit.Parts.Any(p => !p.IsFinished && HostFile.PhysicalFileComparer.Equals(p.HostPath, fullPath));

    /// <summary>Whether no statement can use the physical file at <paramref name="hostPath"/>, because a COMMIT over it did not end and does not end now either: the statement is unsuccessful with '30'
    /// (§2023:9.1.13.6 GR1). Neither a success nor a failure that the medium could contradict later is told.</summary>
    internal bool CannotBeUsed(string hostPath)
    {
        if (_unfinished is null || hostPath.Length == 0) return false;
        string full = Path.GetFullPath(hostPath);
        if (!IsUnfinished(full)) return false;
        ContinueTheUnfinished();
        return IsUnfinished(full);
    }

    /// <summary>Whether the last COMMIT is decided and not yet in every file, and the run unit has changed nothing since: a ROLLBACK has nothing to take back.</summary>
    internal bool HasNothingButADecidedCommit => _unfinished is { Progress: CommitProgress.Owed } && ChangedFiles().Count == 0;

    private void ContinueTheUnfinished()
    {
        if (_unfinished is not { } commit) return;
        commit.Continue();
        Conclude(commit);
    }

    /// <summary>Take over how far <paramref name="commit"/> has come: a file that has its changes is done with, and its connectors go on in it.</summary>
    private void Conclude(RunUnitCommit commit)
    {
        _unfinished = commit.Progress is CommitProgress.Unknown or CommitProgress.Owed ? commit : null;
        if (commit.Progress is CommitProgress.Refused or CommitProgress.Unknown) return;
        foreach (var part in commit.Parts)
        {
            if (!part.IsFinished) continue;
            var connectors = ConnectorsOn(part.HostPath);
            if (Changes.Of(part.HostPath) is { } changes)
            {
                if (changes.NewContentPath is not null) GoOnInTheFile(changes);
                foreach (var s in CoveredOn(part.HostPath)) s.AfterCommit();
                Changes.End(changes);
            }
            foreach (var (name, c) in connectors)
                if (c.CommitControlled) c.NoteCommitted(registry.IsClosedWithLock(name));
        }
    }

    /// <summary>Whether the run unit has the physical file at <paramref name="path"/> open under commit control, or holds what a CLOSE under it kept (<see cref="RunUnitChanges.IsInUse"/>).</summary>
    private bool IsInUse(string path) =>
        ConnectorsOn(path).Exists(static on => on.Connector is { CommitControlled: true } c && (c.Modes.IsOpen || c.KeepsTheFile))
        || _retiredSequential.Exists(s => OnPhysicalFile(s.HostPath, path)) || _retired.Exists(r => OnPhysicalFile(r.Kept.HostPath, path));

    // ── COMMIT ────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The file-name whose I-O status a refused COMMIT or ROLLBACK is told through (§2023:9.1.13.1): the connector registered
    /// under <paramref name="name"/> now, which is the one the program tests.</summary>
    private void TellPermanentError(string name)
    {
        if (registry.Connectors.TryGetValue(name, out var c)) c.SetStatus(FileStatusCode.PermanentError);
    }

    private string Refuse(string name)
    {
        TellPermanentError(name);
        return name;
    }

    /// <summary>COMMIT (§2023:14.9.7.4 GR3: <i>"The execution of the COMMIT statement permanently applies any changes made to
    /// the files specified in all the active APPLY COMMIT clauses and releases all record locks associated with those
    /// files."</i>): the changes to every file, all or none (<see cref="RunUnitCommit"/>). Then the region's READ locks of every connector under commit control (§2023:9.1.16:
    /// <i>"A COMMIT statement releases all record locks for files subject to commit and rollback"</i>) and the handles kept
    /// by connectors closed under commit control (§2023:9.1.15: <i>"the file lock is removed by the COMMIT statement"</i>).
    /// <para>COMMIT has no I-O status (§2023:9.1.13.1), so a COMMIT the medium refuses is told through the refused file: its status
    /// '30', the permanent error of §2023:9.1.13.1 in effect, and the name returned, the caller raises EC-I-O-PERMANENT-ERROR
    /// for it, the fatal condition for which §2023:14.6.13.1.3 GR8 executes a ROLLBACK unconditionally. A COMMIT that was decided and is not yet in every file is told so too, and
    /// standard error says it; no ROLLBACK reaches its changes.</para>
    /// <para>A transaction a ROLLBACK is owed is never committed (<see cref="_rollbackOwed"/>; §2023:14.9.36.4 GR3, <i>"restored to the state they were in at
    /// the execution of the last COMMIT statement"</i>): a later COMMIT, the program's or the implicit one of a run unit that then ends normally (§2023:9.1.18.5),
    /// is refused before it touches the medium.</para>
    /// <para>Returns the name of the file the COMMIT is refused for, or null. <paramref name="isDecided"/>: the changes are committed, though perhaps not yet in the file of that name.</para></summary>
    internal string? Commit(out bool isDecided)
    {
        isDecided = false;
        ContinueTheUnfinished();
        if (_unfinished is { Failed: { } still }) return Refuse(CoveredNameOf(still.HostPath) ?? "");
        var files = ChangedFiles();
        if (files.Find(f => _rollbackOwed.Contains(f.Identity)) is { } owed) return Refuse(owed.Name);
        string? failed = null;
        if (files.Count > 0)
        {
            failed = CommitTogether(files, out isDecided);
            if (!isDecided) return Refuse(failed!);
        }
        ReleaseCommitLocks();
        foreach (var (name, c) in registry.Connectors)
        {
            if (!c.CommitControlled || !c.HasRunSinceTheCommit) continue;
            c.NoteCommitted(registry.IsClosedWithLock(name));
            c.HasRunSinceTheCommit = IsOwedOf(c);   // what it holds is then still to be released
        }
        Changes.NextTransaction();
        registry.SettleOwing();
        isDecided = true;
        return failed is null ? null : Refuse(failed);
    }

    /// <inheritdoc cref="Commit(out bool)"/>
    public string? Commit() => Commit(out _);

    /// <summary>Commit the changes to <paramref name="files"/> with one decision (<see cref="RunUnitCommit"/>): which files a decision reaches is the caller's to say, here and nowhere else.
    /// Returns the name of the first that is refused or has its changes not yet, or null.</summary>
    private string? CommitTogether(IReadOnlyList<ChangedFile> files, out bool isDecided)
    {
        var commit = new RunUnitCommit(Medium, Changes.Logs, Changes.Id, [.. files.Select(f => f.Part)]);
        var progress = commit.Run();
        string? failed = commit.Failed is { } first ? files.First(f => ReferenceEquals(f.Part, first)).Name : null;
        foreach (var file in files)
            if (file.Part is StoreCommitPart { MustBeRolledBack: true }) _rollbackOwed.Add(file.Identity);
        Conclude(commit);
        isDecided = progress is CommitProgress.Owed or CommitProgress.Committed;
        if (!isDecided) return failed;
        foreach (var part in commit.Parts)
        {
            if (part.IsLost) LostRecords.ReportLostFromItsLog(part.HostPath);
            else if (part.IsLeftAlone) LostRecords.ReportLeftAlone(part.HostPath);
            else if (!part.IsFinished) LostRecords.ReportOwed(part.HostPath);
        }
        return failed;
    }

    // ── ROLLBACK ──────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>ROLLBACK (§2023:14.9.36.4 GR3: <i>"All files and data-items referenced in active APPLY COMMIT clauses are
    /// restored to the state they were in at the execution of the last COMMIT statement or the start of the run unit if no
    /// COMMIT statements had previously been executed."</i>), the files' half (the data items are the
    /// compiler's). A plain file never had the changes, so its log is told that they are over; a keyed file has its before-images applied again, touching no other run unit's record. Every file opened
    /// since the last COMMIT is closed (<see cref="CloseOpenedSince"/>). Then every file that was open at the last COMMIT and is not now is opened again
    /// (<see cref="ReopenClosedSince"/>), and the region's READ locks (§2023:9.1.16: <i>"A ROLLBACK statement releases all
    /// record locks for files subject to commit and rollback"</i>) and the kept handles are given back.
    /// <para>A file whose ROLLBACK the medium refuses keeps its transaction (the entry step ends it once the run unit is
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

    /// <summary>The changes' half of a ROLLBACK (<see cref="Rollback"/>). Returns the host paths of the files
    /// whose ROLLBACK the medium refused, and in <paramref name="refused"/> the name the first of them is told by. A COMMIT of which the medium has not said whether it is decided is asked about first;
    /// while there is no answer its files cannot be rolled back. One that is decided is not this ROLLBACK's.</summary>
    private HashSet<string> RollbackChanges(out string? refused)
    {
        refused = null;
        var unrestored = new HashSet<string>(HostFile.PhysicalFileComparer);
        ContinueTheUnfinished();
        if (_unfinished is { } unfinished)
            foreach (var part in unfinished.Parts.Where(p => !p.IsFinished))
            {
                unrestored.Add(part.HostPath);
                if (unfinished.Progress is not CommitProgress.Unknown || CoveredNameOf(part.HostPath) is not { } name) continue;
                TellPermanentError(name);
                refused ??= name;
            }
        var files = ChangedFiles();
        foreach (var file in files)
        {
            if (file.Logged is not { } changes) continue;
            CloseOpenedSince(changes.HostPath);   // what the CLOSE writes, a print file's last line end, goes with the changes
            if (changes.Changes.Created is not null || changes.NewContentPath is not null) ReleaseKeptOn(changes.HostPath);
        }
        RunUnitCommit.RollBack([.. files.Select(f => f.Part)]);
        foreach (var file in files)
        {
            if (!file.Part.IsFinished)
            {
                _rollbackOwed.Add(file.Identity);
                unrestored.Add(file.Part.HostPath);
                TellPermanentError(file.Name);
                refused ??= file.Name;
                continue;
            }
            _rollbackOwed.Remove(file.Identity);
            if (file.Logged is not { } changes) continue;
            Changes.End(changes);
            foreach (var s in CoveredOn(changes.HostPath)) s.AfterRollback();
        }
        if (files.TrueForAll(f => f.Part.IsFinished)) Changes.NextTransaction();
        return unrestored;
    }

    /// <summary>CLOSE every file under COMMIT control that was opened since the last COMMIT (§2023:9.1.15: <i>"In the case of a file subject to
    /// commit and rollback, where a file was not open prior to the previous commit or if none the start of the run unit and was
    /// subsequently opened, the file lock is released by the ROLLBACK statement"</i>; §2023:14.9.36.4 GR3). A file closed and opened again
    /// since is one of them: the OPEN that stands is not the COMMIT's, which <see cref="ReopenClosedSince"/> then makes again. It is a
    /// CLOSE under commit control, so the handle a ROLLBACK writes the file through is kept until the ROLLBACK's end.
    /// <para>A file whose changes are in a log is closed before they are rolled back (<paramref name="path"/>, that file): what the
    /// CLOSE writes, a print file's last line end, goes with them, and no handle keeps a file the ROLLBACK removes. Any other file is
    /// closed after them (<paramref name="path"/> null, every file): a keyed CLOSE promotes the store, which is then the restored one.</para></summary>
    private void CloseOpenedSince(string? path = null)
    {
        foreach (var (name, c) in path is null ? [.. registry.Connectors.Select(static entry => (entry.Key, entry.Value))] : ConnectorsOn(path))
            if (c.OpenedSinceTheCommit)
            {
                c.Modes.BeginClose();
                _ = c.OutsideTheProgram(() => registry.Close(name));   // an unsuccessful CLOSE leaves no open mode either (§2023:14.9.6.4 GR8)
            }
    }

    /// <summary>OPEN again every file under COMMIT control that was open at the last COMMIT and is not now (§2023:14.9.36.4 GR3, <i>"This includes
    /// the setting of all file and record locks on those files"</i>), in the order of their OPENs, a CLOSE with lock since undone with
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
            else if (c.HasRunSinceTheCommit) c.RestoreWriteAnchor();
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
        Changes.LeaveTheClosed();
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
        foreach (var (name, c) in registry.Connectors)
        {
            if (keep is not null && c.KeptIsTheCommitsOwn && IsOpenedAgain(c, keep)) continue;
            if (!atRunUnitEnd && (!c.HasRunSinceTheCommit || IsOwedOf(c))) continue;
            try
            {
                if (c is KeyedConnector or SequentialConnector && c.CommitControlled) ReleaseKeptOf(name, c);
            }
            catch (Exception failure) { (failures ??= []).Add(failure); }
        }
        foreach (var s in _retiredSequential.ToArray())
        {
            if (!atRunUnitEnd && IsUnfinishedAt(s.HostPath)) continue;
            _retiredSequential.Remove(s);
            try { s.ReleaseKept(); }
            catch (Exception failure) { (failures ??= []).Add(failure); }
        }
        // A keyed connector associated with another file since left what its CLOSE kept here, for its OPEN of the COMMIT's file to take over (Reclaim).
        bool ItsOpenTakesOver((string Name, KeptFile Kept) retired) => keep is not null && keep.Exists(k =>
            CobolNames.Same(k.Name, retired.Name) && HostFile.PhysicalFileComparer.Equals(k.Open.HostPath, retired.Kept.HostPath));
        foreach (var retired in _retired.ToArray())
        {
            if (ItsOpenTakesOver(retired) || (!atRunUnitEnd && (IsOwed(retired.Kept.Store) || IsUnfinishedAt(retired.Kept.HostPath)))) continue;
            _retired.Remove(retired);
            // A retired connector's key can leave the registry (CloseAndDrop) or name another file by now (Associate), so the kept
            // state gives back its record locks itself, by its own owner name and physical-file state.
            try { retired.Kept.Release(); }
            catch (Exception failure) { (failures ??= []).Add(failure); }
        }
    }

    private static bool IsOpenedAgain(FileConnector c, List<(string Name, FileConnector Connector, CommittedOpen Open)> owed) => owed.Exists(k => ReferenceEquals(k.Connector, c));

    /// <summary>Whether the physical file of <paramref name="c"/> still waits for the end of a COMMIT or ROLLBACK, which needs what the connector holds.</summary>
    private bool IsOwedOf(FileConnector c) => IsUnfinishedAt(c.HostPath) || (c is KeyedConnector { TransactionStore: { } store } && IsOwed(store));

    /// <summary>Whether a COMMIT over the physical file at <paramref name="hostPath"/> did not end: what the run unit holds of the file stays until it does.</summary>
    private bool IsUnfinishedAt(string hostPath) => _unfinished is not null && hostPath.Length > 0 && IsUnfinished(Path.GetFullPath(hostPath));

    /// <summary>Whether a ROLLBACK is owed the transaction the run unit has in <paramref name="store"/> (<see cref="_rollbackOwed"/>).</summary>
    private bool IsOwed(KeyedStore store) => store.Transaction != 0 && _rollbackOwed.Contains((store, store.Transaction));

    /// <summary>What a registered connector under commit control holds at a COMMIT, a ROLLBACK or the run unit's end (§2023:9.1.16,
    /// <i>"A COMMIT statement releases all record locks for files subject to commit and rollback"</i>; §2023:9.1.18.5): the record
    /// locks of its OPEN file (the table's, by name, which also covers a lock no host published) and then everything its CLOSE
    /// kept, which <see cref="KeptFile.Release"/> gives back, as it does for every other path that ends a kept state
    /// (<see cref="KeyedConnector.ReleaseKept"/>). A connector retired from the registry is ended in
    /// <see cref="ReleaseAllKept"/> by its kept state alone, because its key may name another file or none.</summary>
    private void ReleaseKeptOf(string name, FileConnector c)
    {
        registry.ReleaseAllForConnector(name);
        if (c is KeyedConnector k) k.ReleaseKept();
        else ((SequentialConnector)c).ReleaseKept();
    }

    /// <summary>The run unit's transactions at its termination (§2023:9.1.18.5: <i>"When a run unit terminates normally, all file
    /// changes are permanently committed. When a run unit terminates abnormally, all file changes made since the previous
    /// commit or, if none, the beginning of the run unit are rolled back for all files for which there are active APPLY
    /// COMMIT clauses."</i>): committed, or (abnormal) the file-only ROLLBACK of §2023:14.6.12 (a COMMIT refused at the end is
    /// rolled back too, by §2023:14.6.13.1.3 GR8's rule). No file is opened again: the run unit's implicit CLOSEs follow
    /// (<see cref="FileRegistry.CloseAll"/>). What the runtime cannot reach (a kill, a power loss) is the
    /// entry step's. Returns the status of a refused commit of a normal termination, else null: a COMMIT that was decided is told on standard error by itself.</summary>
    internal string? EndTransactions(bool abnormal)
    {
        string? refused = !abnormal && Commit(out bool isDecided) is { } name && !isDecided ? name : null;
        if (!abnormal && refused is null) return null;
        _ = RollbackChanges(out _);
        CloseOpenedSince();
        ReleaseCommitLocks();
        registry.SettleOwing();
        return refused;
    }
}
