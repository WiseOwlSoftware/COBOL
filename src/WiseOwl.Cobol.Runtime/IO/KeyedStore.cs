// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>What the dead-owner probe of a transaction's liveness byte answers (<see cref="KeyedStore.OwnerOf"/>).</summary>
internal enum OwnerLiveness
{
    /// <summary>The byte is free: the owner gave it back, or died. Its transaction is the dead-owner step's to roll back.</summary>
    Dead,
    /// <summary>Another holder holds the byte: the owner lives.</summary>
    Alive,
    /// <summary>The host cannot carry the lock here, so nobody can say; read as alive.</summary>
    Unknowable,
}

/// <summary>The run unit's handle on one physical file's keyed store engine:
/// one paged store (<see cref="PagedFile"/>, its page cache, its ledger) opened through the
/// handles of the run unit's connectors on the file (<see cref="RunUnitPageMedium"/>), and its trees, which the
/// organization's view names (<see cref="RelativeStore"/>: one tree keyed by the relative record number;
/// <see cref="IndexedStore"/>: the prime tree and one tree per alternate key). Every connector of the run unit over the path
/// attaches to it (<see cref="StoreTable"/>), so a sibling's change is visible at once. Nothing is
/// loaded at OPEN and nothing is persisted at CLOSE: a statement reads the pages it touches and writes the pages it
/// changes, then page 2, in one statement of the page layer however many trees it changes
/// (<see cref="Change"/>).
/// <para>It also carries what the run unit knows about the cross-run-unit mutex of its physical file
/// (ISO §2023:9.1.15, <i>"Multiple paths of access may exist in the same runtime element, contained elements, separate runtime
/// elements within the same run unit, or runtime elements in different run units"</i>): whether a statement of this run
/// unit is already inside it and through which endpoint it is held (<see cref="Statement"/>). Within the run unit the store is the truth; across run units the file is,
/// and the store follows it through page 2.</para></summary>
internal closed class KeyedStore
{
    private readonly RunUnitPageMedium _handles = new();
    private readonly IPageMedium _medium;
    private int _cachePages = PageCache.DefaultPages;
    private bool _coherent;

    protected KeyedStore() => _medium = PageMediumObserver.Observe(_handles);

    /// <summary>The run unit's statements inside the store's cross-run-unit mutex and the endpoint the mutex is held through,
    /// shared by every connector of the run unit on the physical file.</summary>
    internal StoreStatementMutex Statement { get; } = new();

    /// <summary>The paged store, or null while the file holds no store: an absent OPTIONAL file opened INPUT, or a present
    /// file of no bytes opened INPUT (both hold no records, §2023:14.9.27.4 GR13).</summary>
    public PagedFile? File { get; private set; }

    /// <summary>Attach a connector's handle (its §2023:9.1.15 file lock) and its input-output areas, the page cache's floor
    /// (§2023:12.4.5.14.3 GR1: <i>"If the RESERVE clause is specified, the number of input-output areas allocated is equal to
    /// the value of integer-1"</i>).</summary>
    public void AttachHandle(SafeFileHandle handle, bool writable, int areaPages)
    {
        _handles.Attach(handle, writable);
        _cachePages = Math.Max(_cachePages, areaPages);
        File?.ReserveCache(areaPages);
    }

    /// <summary>The OPEN's adoption rule, run by the caller under the store mutex. A live store is shared by every connector of the
    /// run unit, and says nothing of what another run unit did since its last statement: the OPEN enters it as a statement does
    /// (<see cref="PagedFile.Enter"/>: page 2 read, and adopted when another run unit moved it), so what the OPEN does next, the rollback of
    /// dead owners above all, is done to the file as it is. It is opened again when this connector's handle is writable
    /// and the store was opened through no writable handle, or its writable handles all detached and the reader's
    /// re-adoption was refused (<see cref="_fenceOwed"/>): then the store is opened again through it, which fences as
    /// every writable OPEN does. A file of no bytes holds no store yet: a writable connector creates the empty one (three
    /// meta pages, §2023:14.9.27.4 GR17's creation), a reader reads no records.</summary>
    public StoreStatus Open(bool writable, bool coherent, FixedFileAttributes attributes, IKeyOrder holdingsOrder)
    {
        _coherent = coherent;
        OpenedAnOlderState = false;
        if (File is { } live && (!writable || (live.Writable && !_fenceOwed))) return live.Enter(exclusive: writable);
        if (File is null && _medium.Length == 0) return writable ? Create(attributes, coherent, holdingsOrder) : StoreStatus.Ok;
        return Adopt(writable, holdingsOrder);
    }

    /// <summary>Read the physical file's store through the run unit's handles (the adoption rule) and make it the live <see cref="File"/>; a
    /// writable adoption fences, which clears <see cref="_fenceOwed"/>. A refused read leaves the store as it was.</summary>
    private StoreStatus Adopt(bool writable, IKeyOrder holdingsOrder)
    {
        var status = PagedFile.Open(_medium, writable, _coherent, holdingsOrder, out var opened, _cachePages);
        if (status != StoreStatus.Ok) return status;
        File = opened;
        _fenceOwed = false;
        OpenedAnOlderState = opened!.Adoption is { WorkSlot: WorkSlotClass.Descendant, WorkAdopted: false };
        return status;
    }

    /// <summary>Whether the last <see cref="Open"/> read the file and gave up its last statements, whose pages did not verify (a
    /// work slot descending from the committed one was rejected): the connector's to report (<see cref="LostRecords.ReportOlderState"/>).</summary>
    internal bool OpenedAnOlderState { get; private set; }

    /// <summary>A store that holds a standing transaction and no file, but has a writable handle, adopts its file again before the
    /// COMMIT or the ROLLBACK reaches it (§2023:14.9.7.4 GR3, §2023:14.9.36.4 GR3): a re-OPEN that gave the kept handle back
    /// detached the store's last handle, and its unsuccessful end retook the handle though the medium refused the store's
    /// adoption (<c>KeyedConnector.RetakeKeptHandle</c>), so the state a CLOSE kept has its handle, its file lock, its
    /// liveness byte and its record locks, and its store has no file until the connector's next OPEN reads it. Neither statement
    /// depends on that OPEN: it adopts through the writable handle the way <see cref="Open"/> does, and answers the medium's own
    /// refusal if the medium still refuses ('30', §2023:9.1.13.6 GR1). Nothing to do while the store holds its file, holds no
    /// transaction, has no writable handle (the refusal the statements already answer) or the medium holds no bytes (a file lost
    /// outside the run unit holds no store to promote or restore). The caller holds the store mutex.</summary>
    private StoreStatus AdoptAgainForTransaction(IKeyOrder holdingsOrder) =>
        File is not null || Transaction == 0 || !_handles.HasWritable || _medium.Length == 0
            ? StoreStatus.Ok : Adopt(writable: true, holdingsOrder);

    /// <summary><c>OPEN OUTPUT</c>'s creation (§2023:14.9.27.4 GR18, <i>"After the creation of the file, the file contains no
    /// records"</i>), and the creation of a file of no bytes: <see cref="PagedFile.Create"/> through the connector's own
    /// handle, the one truncation.</summary>
    public StoreStatus Create(FixedFileAttributes attributes, bool coherent, IKeyOrder holdingsOrder)
    {
        _coherent = coherent;
        File = null;
        _fenceOwed = false;
        var status = PagedFile.Create(_medium, StoreKind.Of(attributes), coherent, holdingsOrder, out var created, out bool replaced, _cachePages);
        File = created;
        FileReplaced = replaced;
        return status;
    }

    /// <summary>Whether the last <see cref="Create"/> left the physical file other than the previous one, successful or not
    /// (<see cref="PagedFile.Create"/>'s <c>replaced</c>): false only for a creation refused and undone, which leaves the
    /// previous file as it was (§2023:14.9.27.4 GR25); true for one that landed, one whose final sync was refused after the
    /// truncation, and one whose undo the medium refused too, the previous store is gone in all three, so what was kept
    /// over it ends with it (<c>KeyedConnector.Recreate</c>).</summary>
    public bool FileReplaced { get; private set; }

    /// <summary>Detach a connector's handle. The last detach leaves the store with no file; a store left with readers
    /// only is opened again as a reader's (the adoption rule in memory, nothing written), so no reader's statement writes through a
    /// handle that cannot. The caller holds the store mutex. Returns the reader's adoption status, which the
    /// detaching connector's CLOSE answers: a refused read ('30') leaves the store on the
    /// meta it holds, the last completed statement's trees, which a reader's entry reads and never writes
    /// (<see cref="PagedFile.Enter"/>'s shared entry), with its fence owed (<see cref="_fenceOwed"/>), so the run unit's
    /// next writable OPEN opens it again and fences rather than taking it as a live writable store.</summary>
    public StoreStatus DetachHandle(SafeFileHandle handle)
    {
        _handles.Detach(handle);
        if (!_handles.HasHandle)
        {
            File = null;
            _fenceOwed = false;
            return StoreStatus.Ok;
        }
        if (File is not { Writable: true } writer || _handles.HasWritable) return StoreStatus.Ok;
        var status = PagedFile.Open(_medium, writable: false, _coherent, writer.HoldingsOrder, out var reader, _cachePages);
        if (status == StoreStatus.Ok) File = reader;
        else _fenceOwed = true;
        return status;
    }

    /// <summary>The store's <see cref="File"/> is writable but no writable handle has opened it since its last writable
    /// handle detached: the reader's re-adoption was refused (<see cref="DetachHandle"/>). The writable state names the
    /// last completed statement's trees, which the remaining readers keep reading, but no writable OPEN's fence
    /// stands behind it (another run unit may have died over the file since), so the next writable OPEN of the
    /// run unit opens the store again, which fences, and clears this.</summary>
    private bool _fenceOwed;

    /// <summary>One change is one statement of the page layer, however many trees it changes (an INDEXED record is
    /// n + 1 entries, one per tree). The statement's entry first, unless the caller's coherent entry
    /// already read page 2 for it (<paramref name="entered"/>), so every tree the edit builds is rooted in the file as it is
    /// now; then <paramref name="edit"/> edits the trees in memory, handed the file and the first release ordinal the
    /// statement mints (<see cref="PagedFile.ReleaseMint"/>; <paramref name="ordinals"/> of them, §2023:14.9.51.4 GR40); then
    /// <see cref="StatementLanding.Complete"/>, the transaction-free core every client of the engine shares, lands the edits as
    /// one page statement: sized to exactly the pages they write, every edit flushed, every root set and the statement
    /// completed, page 2 last. A torn page or a refused write answers '30' and a boundary '24'
    /// (<see cref="StoreStatus.Boundary"/>), with page 2 naming the previous statement's trees and every pending edit
    /// discarded.
    /// <para>Under COMMIT control the same statement keeps the before-image and the HOLDINGS:
    /// with <paramref name="work"/> the statement also inserts the
    /// record's before-image into the run unit's UNDO tree under (R, identity) unless an entry exists (the first image is
    /// the one to restore), a V entry for every unique alternate key value the change frees, and the same keys → the
    /// transaction id into the file's HOLDINGS tree, so the transaction's locks are pages of the file and outlive its
    /// handle. A first change draws the transaction's id by taking its liveness byte (<see cref="Draw"/>) and claims it
    /// with the statement's other mints; a first change refused before its page 2 gives the byte back, since no entry
    /// carries the id.</para></summary>
    private protected StoreStatus Change(bool entered, int ordinals, Func<PagedFile, ulong, Edit> edit, out bool done,
        TransactionWork? work = null)
    {
        done = false;
        var file = File ?? throw new InvalidOperationException("a keyed store with no file changes nothing");
        if (!entered && file.Enter() is not StoreStatus.Ok and var refusedEntry) return refusedEntry;
        var change = edit(file, file.ReleaseMint);
        if (change.Status != StoreStatus.Ok || !change.Done)
        {
            StatementLanding.Discard(change.Trees);
            return change.Status;
        }
        ulong drawn = 0;
        Holdings? holdings = null;
        if (work is not null)
        {
            if (Transaction == 0 && (drawn = Draw(file, work.Drawer)) == 0)
            {
                StatementLanding.Discard(change.Trees);
                return StoreStatus.PermanentError;
            }
            if (Holdings.Of(file, Transaction == 0 ? drawn : Transaction, firstChange: drawn != 0, work, out holdings)
                is var held && held != StoreStatus.Ok)
            {
                StatementLanding.Discard(change.Trees);
                GiveBack(work.Drawer, drawn);
                return held;
            }
        }
        var status = StatementLanding.Complete(file, change.Trees, ordinals, drawn, holdings);
        if (status != StoreStatus.Ok)
        {
            GiveBack(work?.Drawer, drawn);
            return status;
        }
        if (drawn != 0) (Transaction, _liveness) = (drawn, work!.Drawer);
        done = true;
        return StoreStatus.Ok;
    }

    // ── Transactions: APPLY COMMIT, COMMIT and ROLLBACK on the engine ─────────────────────

    /// <summary>What a record statement through a connector under commit control adds to its page statement: the
    /// endpoint whose writable handle draws (and then holds) the transaction's liveness byte, the record's identity (the
    /// prime key's channel bytes, or the 8-byte relative record number), its before-image (null: the statement creates
    /// it), and the HOLDINGS keys of every unique alternate key value the change frees (<see cref="TransactionKeys.Value"/>).</summary>
    internal sealed record TransactionWork(RegionLocks Drawer, byte[] Identity, byte[]? BeforeImage, IReadOnlyList<byte[]> FreedValues);

    /// <summary>This run unit's open transaction on the physical file (its unit of work on that file): one per (run unit,
    /// physical file), 0 while none. Its liveness byte is held
    /// through <see cref="_liveness"/> until COMMIT or ROLLBACK ends it.</summary>
    public ulong Transaction { get; private set; }

    /// <summary>The store's place in the run unit's order of open stores (<see cref="StoreTable"/>, which stamps it when the
    /// store becomes the run unit's for its physical file; 0 for a store no table holds): the order COMMIT and ROLLBACK take
    /// the run unit's transactions in, one file at a time
    /// (<c>TransactionCoordinator.TransactionHolders</c>). A transaction's store stays in the table from its first change
    /// to its COMMIT or ROLLBACK (a CLOSE under commit control keeps the attachment), so the place is stable for as long as
    /// a transaction stands, whoever holds it: a live connector, or what a CLOSE kept (<see cref="KeptFile"/>).</summary>
    internal long OpenOrder { get; set; }

    /// <summary>The endpoint holding <see cref="Transaction"/>'s liveness byte.</summary>
    private RegionLocks? _liveness;

    /// <summary>The file is marked unacknowledged (a COMMIT's final sync was refused and the reversal was refused too):
    /// until a promotion of this run unit lands, every ROLLBACK answers by a promotion's sync.</summary>
    public bool Unacknowledged { get; private set; }

    /// <summary>Draw a transaction id: the lowest value from the store's
    /// <see cref="PagedFile.TransactionMint"/> whose liveness byte <paramref name="drawer"/> can take exclusively through
    /// its writable handle, a held byte is a live transaction's or a refused attempt's, and is skipped. 0 when no byte
    /// can be taken (a host that cannot carry the lock at all keeps no liveness, so it draws the mint as it stands).</summary>
    private static ulong Draw(PagedFile file, RegionLocks drawer)
    {
        const int MaxSkips = 1 << 16;
        ulong id = file.TransactionMint;
        for (int skips = 0; skips < MaxSkips; skips++, id++)
            switch (drawer.Hold(HostRegionLocks.OwnerLivenessByte(id), exclusive: true, wait: false))
            {
                case RegionLockResult.Ok: return id;
                case RegionLockResult.Unavailable: return id;
            }
        return 0;
    }

    /// <summary>The transaction's liveness byte is held through <paramref name="to"/> from here, the endpoint of the
    /// handle a connector's re-OPEN took after its CLOSE under commit control: the byte the handle the CLOSE kept
    /// still holds moves, and a byte that went with a kept handle given back early (one whose share mode refused the new
    /// handle, <see cref="LivenessGoneWith"/>) is taken again. The caller holds the store mutex, so no other run unit's
    /// dead-owner probe, lock test or draw can find the byte free in between. A handle the host lets hold no exclusive lock
    /// (a read-only one where the lock needs a writable handle) holds it shared, which refuses every other run unit's
    /// exclusive probe and draw alike (<see cref="OwnerOf"/>, <see cref="Draw"/>).
    /// <para>Nothing happens while the byte is held through an endpoint other than <paramref name="from"/>, the one <paramref name="to"/> takes the place of: the
    /// byte stays with the connector that has it, whose handle lasts to the COMMIT or ROLLBACK, and does not follow every connector the run unit opens on the file.</para></summary>
    internal void HoldLivenessThrough(RegionLocks to, RegionLocks? from)
    {
        if (Transaction == 0 || ReferenceEquals(_liveness, to) || _liveness is not null && !ReferenceEquals(_liveness, from)) return;
        long liveness = HostRegionLocks.OwnerLivenessByte(Transaction);
        _liveness?.Release(liveness);
        _liveness = to.Hold(liveness, exclusive: to.CanHoldExclusive, wait: false) == RegionLockResult.Ok ? to : null;
    }

    /// <summary>The liveness byte went with <paramref name="endpoint"/>, a kept handle given back while the transaction
    /// stands (a re-OPEN whose share mode the kept handle refused, a ROLLBACK refused before its handle went): what a death
    /// does to it; <see cref="HoldLivenessThrough"/> takes it again, else the dead-owner step settles it. The endpoint's
    /// disposal, which follows, is what unlocks the byte, explicitly and before its handle closes (<c>KeptFile.GiveBack</c>).</summary>
    internal void LivenessGoneWith(RegionLocks endpoint)
    {
        if (ReferenceEquals(_liveness, endpoint)) _liveness = null;
    }

    /// <summary>A first change refused before its page 2 gives the byte it drew back: no entry carries the id.</summary>
    private static void GiveBack(RegionLocks? drawer, ulong drawn)
    {
        if (drawn != 0) drawer?.Release(HostRegionLocks.OwnerLivenessByte(drawn));
    }

    /// <summary>End this run unit's transaction: its liveness byte given back (only after the transaction's entry has been
    /// removed and that removal promoted).</summary>
    private void EndTransaction()
    {
        GiveBack(_liveness, Transaction);
        (Transaction, _liveness, Unacknowledged, CommitOwed) = (0, null, false, false);
    }

    /// <summary>The run unit's transaction lived in a file that is gone: an
    /// OPEN OUTPUT or a DELETE FILE under commit control captured the physical file into the run unit's transaction journal and
    /// replaced or removed it, so the pages this transaction's UNDO tree lives in are the before file's now, not the file's. A
    /// COMMIT makes the replacement permanent and has nothing of this transaction to promote; a ROLLBACK restores the before
    /// file and rolls the transaction back in it as its dead owner's (<see cref="AdoptRestored"/>). Either way the transaction
    /// ends here: its liveness byte (already gone with the handle given back for the removal, or the creation's) is released.</summary>
    internal void ForgetTransaction() => EndTransaction();

    /// <summary>Adopt the physical file a ROLLBACK restored from its before file:
    /// the journal wrote the bytes the file held at its capture back through <paramref name="through"/>, so every page this store
    /// holds in memory describes a file that is gone. The run unit's transaction in it ends (<see cref="ForgetTransaction"/>), the
    /// store adopts the restored file again (the adoption rule, through a writable handle), and then the dead-owner step runs on it
    /// (<see cref="RollBackDeadOwners"/>): the restored file holds, as it stood at the capture, the run unit's own uncommitted
    /// changes of before the capture (whose liveness byte went with the handle the capture's verb gave back, so its owner reads
    /// as dead to <paramref name="prober"/>) and any dead run unit's, and §2023:14.9.36.4 GR3 restores <i>"the state they were in at
    /// the execution of the last COMMIT statement"</i>. Run under the journal's entry mutex, before the journal's decision
    /// <c>D R</c> (a death between them leaves the journal open, and the next settle restores the file again and the next writable
    /// OPEN's dead-owner step reads it). <paramref name="through"/> is attached for the adoption alone when no connector of the
    /// run unit holds the file (a DELETE FILE removed it), and <paramref name="prober"/> is then made over it.</summary>
    internal StoreStatus AdoptRestored(SafeFileHandle through, RegionLocks? prober, string hostPath, RestoringTreesFactory restoring,
        IKeyOrder holdingsOrder, IHostMedium host)
    {
        bool attachedHere = !_handles.Holds(through);
        if (attachedHere) _handles.Attach(through, writable: true);
        var probing = prober ?? HostRegionLocks.Open(through, hostPath, writable: true);
        try
        {
            ForgetTransaction();
            File = null;
            _fenceOwed = false;
            if (_medium.Length == 0) return StoreStatus.Ok;   // captured with no bytes: no store, no records, nothing to roll back
            return HostRegionLocks.InStoreMutex(_coherent ? probing : null, () =>
            {
                var status = PagedFile.Open(_medium, writable: true, _coherent, holdingsOrder, out var adopted, _cachePages);
                if (status != StoreStatus.Ok) return status;
                File = adopted;
                return RollBackDeadOwners(probing, restoring, host);
            });
        }
        finally
        {
            if (prober is null) probing.Dispose();
            if (attachedHere)
            {
                _handles.Detach(through);
                if (!_handles.HasHandle) File = null;
            }
        }
    }

    /// <summary>A seam for tests that simulate a death the operating environment delivers at an instant of another run
    /// unit's statement: the transaction's liveness byte is released as a dead process's handle releases it, and nothing
    /// else of the run unit is touched (its holdings are pages of the file, and an idle run unit holds no mutex).</summary>
    internal void ReleaseLivenessForWitness()
    {
        GiveBack(_liveness, Transaction);
        _liveness = null;
    }

    /// <summary>The transaction holding HOLDINGS key <paramref name="key"/> (0: none), the lookup of the lock test (made by
    /// every writer and by every reader not IGNORING LOCK): nothing to read while page 2's holdings root
    /// is empty.</summary>
    internal StoreStatus HolderOf(byte[] key, out ulong owner)
    {
        owner = 0;
        if (File is not { } file || file.Meta.HoldingsRoot.IsNone) return StoreStatus.Ok;
        var status = new PagedTree(file, file.HoldingsOrder, file.Meta.HoldingsRoot).TryGet(key, out var value);
        if (value is not null) owner = TransactionKeys.TransactionOf(value);
        return status;
    }

    /// <summary>The dead-owner probe: transaction <paramref name="id"/>'s
    /// liveness byte asked through <paramref name="prober"/> now, and the host's three answers read in this one place, free
    /// is <see cref="OwnerLiveness.Dead"/> (its owner gave the byte back explicitly, or the operating environment released
    /// it with a dead process's handle), held is <see cref="OwnerLiveness.Alive"/>, and a host that cannot carry the lock is
    /// <see cref="OwnerLiveness.Unknowable"/>. A transient host failure is never the third answer: the host asks again
    /// before it answers (<c>OfdRegionLocks.Classify</c>; the lock-file host's bounded publication and observation).</summary>
    internal static OwnerLiveness OwnerOf(RegionLocks prober, ulong id) =>
        prober.HeldByAnother(HostRegionLocks.OwnerLivenessByte(id)) switch
        {
            RegionLockResult.Ok => OwnerLiveness.Dead,
            RegionLockResult.Held => OwnerLiveness.Alive,
            _ => OwnerLiveness.Unknowable,
        };

    /// <summary>Whether the dead-owner step and the lock test may roll transaction <paramref name="id"/> back: only a dead
    /// owner's. An owner the host cannot see is treated as alive, so nothing is rolled back on a guess (its holdings answer
    /// '51', and its transaction stands until its owner ends it).</summary>
    internal static bool MayRollBack(RegionLocks prober, ulong id) => OwnerOf(prober, id) switch
    {
        OwnerLiveness.Dead => true,
        OwnerLiveness.Alive or OwnerLiveness.Unknowable => false,
        _ => throw new InvalidOperationException("an owner liveness the dead-owner step does not read"),
    };

    /// <summary>The rollback statement of the page layer (§2023:14.9.36.4 GR3): transaction <paramref name="id"/>'s UNDO tree walked
    /// once (every R before-image written back under its identity through the organization's
    /// <paramref name="restoring"/> trees, every key the walk met removed from the HOLDINGS tree, the entry removed, the
    /// UNDO pages released) as one statement of the page layer (one generation, atomic). No promotion: lost
    /// to a power loss, the committed state still carries the transaction and the next writable statement or OPEN rolls
    /// it back again; the operation is idempotent (no entry: nothing to do). Run by the owner's ROLLBACK, and by any
    /// writable connector for a dead owner (the dead-owner step and the lock test). The caller's entry ran.</summary>
    internal StoreStatus RollBack(ulong id, RestoringTreesFactory restoring)
    {
        var file = File ?? throw new InvalidOperationException("a keyed store with no file rolls nothing back");
        var trees = restoring(file, file.Meta);
        var status = TransactionRetirement.Of(file, file.Meta, id, trees.Restore, out var retirement);
        if (status != StoreStatus.Ok || retirement is null)
        {
            StatementLanding.Discard(trees.Edited);
            return status;
        }
        status = file.Begin(StatementBound.Of([.. trees.Edited.Select(t => t.Tree), .. retirement.Trees]), out var statement,
            entered: true);
        if (status != StoreStatus.Ok)
        {
            StatementLanding.Discard(trees.Edited);
            retirement.Discard();
            return status;
        }
        var flushed = StatementLanding.Flush(trees.Edited, statement!);
        if (flushed == StoreStatus.Ok) flushed = retirement.Flush(statement!);
        var completed = statement!.Complete();
        return flushed != StoreStatus.Ok ? StoreStatus.PermanentError : completed;
    }

    /// <summary>Settle transaction <paramref name="id"/>, whose run unit has died: roll it back, unless it was prepared for a COMMIT over several
    /// files that was decided (§2023:9.1.18.3: the changes <i>"will remain in that state even in the event of subsequent abnormal
    /// termination"</i>); then commit it. Where the
    /// decide file cannot be read, nobody here can know, and the transaction stays as it is: '30', and standard error
    /// says why (<see cref="Sharing.DecideFile.Look"/>). A prepared transaction's end is promoted, because the file that decides it may be
    /// removed then: the committed slot must not need it any more. The caller's entry ran.</summary>
    internal StoreStatus SettleDeadOwner(ulong id, RestoringTreesFactory restoring, IHostMedium host)
    {
        var file = File ?? throw new InvalidOperationException("a keyed store with no file settles nothing");
        var status = file.PreparedFor(id, out var commit);
        if (status != StoreStatus.Ok) return status;
        if (commit is null) return RollBack(id, restoring);
        status = Sharing.DecideFile.Look(host, commit.DecidePath) switch
        {
            CommitDecision.Committed => file.CommitDecided(id),
            CommitDecision.NotCommitted => RollBack(id, restoring) == StoreStatus.Ok ? file.Promote() : StoreStatus.PermanentError,
            _ => StoreStatus.PermanentError,
        };
        if (status == StoreStatus.Ok) Sharing.DecideFile.NoteSettled(host, commit);
        return status;
    }

    /// <summary>The dead-owner step (§2023:9.1.18.5: <i>"When a run unit terminates abnormally, all file changes made since
    /// the previous commit or, if none, the beginning of the run unit are rolled back for all files for which there are
    /// active APPLY COMMIT clauses."</i>): at the coherent entry of every statement through a
    /// writable handle and at a writable OPEN, under the mutex, once a PROMOTING flag has been resolved, when
    /// page 2's transactions root is not empty, every transaction of another run unit whose liveness byte is free is
    /// settled (<see cref="SettleDeadOwner"/>) before the entering statement proceeds; one whose byte is held is left exactly as it stands.
    /// So is a COMMIT of this run unit that was decided and not carried out (<see cref="CommitOwed"/>): it is tried again first.</summary>
    internal StoreStatus RollBackDeadOwners(RegionLocks prober, RestoringTreesFactory restoring, IHostMedium host)
    {
        if (File is not { Writable: true } file || file.Meta.TransactionsRoot.IsNone) return StoreStatus.Ok;
        if (CommitOwed && CommitDecided(file.HoldingsOrder) != StoreStatus.Ok) return StoreStatus.PermanentError;
        var status = TransactionIds(file, out var ids);
        if (status != StoreStatus.Ok) return status;
        foreach (ulong id in ids)
            if (id != Transaction && MayRollBack(prober, id) && (status = SettleDeadOwner(id, restoring, host)) != StoreStatus.Ok)
                return status;
        return StoreStatus.Ok;
    }

    /// <summary>Whether page 2 names a transaction of another run unit whose owner is dead (a rollback §2023:9.1.18.5 owes the file)
    /// asked through a read-only handle too: nothing is written, so a reader that finds one settles it
    /// through a handle of its own for the purpose (<c>KeyedConnector.SettleDeadOwnersBeside</c>) before it reads on. The caller
    /// holds the store mutex and has entered. Nothing to read while page 2's transactions root is empty, which is every file no
    /// transaction stands in.</summary>
    internal StoreStatus FindDeadOwner(RegionLocks prober, out bool found)
    {
        found = false;
        if (File is not { } file || file.Meta.TransactionsRoot.IsNone) return StoreStatus.Ok;
        var status = TransactionIds(file, out var ids);
        if (status != StoreStatus.Ok) return status;
        found = ids.Any(id => id != Transaction && MayRollBack(prober, id));
        return StoreStatus.Ok;
    }

    /// <summary>The ids of the transactions page 2 names, in the order of the TRANSACTIONS tree (one read of its few pages).</summary>
    private static StoreStatus TransactionIds(PagedFile file, out List<ulong> ids)
    {
        ids = [];
        if (file.Meta.TransactionsRoot.IsNone) return StoreStatus.Ok;
        var status = new PagedTree(file, KeyOrders.Ordinal, file.Meta.TransactionsRoot).First(out var cursor);
        while (status == StoreStatus.Ok && cursor.HasCurrent)
        {
            ids.Add(TransactionKeys.TransactionOf(cursor.Key));
            status = cursor.Next();
        }
        return status;
    }

    /// <summary>COMMIT this run unit's transaction on the file (§2023:14.9.7.4 GR3): the promotion that decides it
    /// (<see cref="PagedFile.Commit"/>). Committed, or reversed by a refused sync 2: the transaction is over and its byte
    /// given back. Refused before the slot write: the transaction stands, intact, for the unconditional ROLLBACK
    /// (§2023:14.6.13.1.3 GR8). The reversal refused too: the file is marked unacknowledged. The caller holds the mutex.</summary>
    internal CommitOutcome Commit(RestoringTreesFactory reverse, IKeyOrder holdingsOrder)
    {
        if (Transaction == 0) return CommitOutcome.Committed;
        if (AdoptAgainForTransaction(holdingsOrder) != StoreStatus.Ok) return CommitOutcome.Refused;
        // A transaction a ROLLBACK is owed (one refused, or its COMMIT left the file unacknowledged) never reaches this
        // promotion: the registry refuses its COMMIT for every storage engine in one place (TransactionCoordinator.CommitHolder).
        // Nor is a transaction whose file the run unit does not hold a writable handle on committed (a
        // re-OPEN refused in its share-mode window): only the dead-owner step can settle it.
        if (File is not { Writable: true } file) return CommitOutcome.Refused;
        var outcome = file.Commit(Transaction, reverse);
        if (outcome is CommitOutcome.Committed or CommitOutcome.Reversed) EndTransaction();
        else if (outcome == CommitOutcome.Unacknowledged) Unacknowledged = true;
        return outcome;
    }

    /// <summary>The COMMIT of this run unit's transaction was decided by a decide file and the medium has refused to carry it out here. The
    /// transaction is committed: it is never rolled back, and every entry tries again.</summary>
    internal bool CommitOwed { get; private set; }

    /// <summary>Prepare this run unit's transaction for <paramref name="commit"/>, a COMMIT over several files
    /// (<see cref="PagedFile.Prepare"/>). The caller holds the mutex.</summary>
    internal StoreStatus Prepare(PreparedCommit commit, IKeyOrder holdingsOrder)
    {
        if (AdoptAgainForTransaction(holdingsOrder) != StoreStatus.Ok || File is not { Writable: true } file) return StoreStatus.PermanentError;
        return file.Prepare(Transaction, commit);
    }

    /// <summary>COMMIT this run unit's transaction, which was prepared and is decided (<see cref="PagedFile.CommitDecided"/>). A refusal
    /// leaves it owed (<see cref="CommitOwed"/>). The caller holds the mutex.</summary>
    internal StoreStatus CommitDecided(IKeyOrder holdingsOrder)
    {
        if (Transaction == 0) return StoreStatus.Ok;
        CommitOwed = true;
        if (AdoptAgainForTransaction(holdingsOrder) != StoreStatus.Ok || File is not { Writable: true } file) return StoreStatus.PermanentError;
        var status = file.CommitDecided(Transaction);
        if (status == StoreStatus.Ok) EndTransaction();
        return status;
    }

    /// <summary>ROLLBACK this run unit's transaction on the file (§2023:14.9.36.4 GR3, <i>"restored to the state they were in at
    /// the execution of the last COMMIT statement or the start of the run unit if no COMMIT statements had previously been
    /// executed"</i>): the ROLLBACK statement, or on a file marked unacknowledged the reversal again and a
    /// promotion answered by its sync (<see cref="PagedFile.RollBackUnacknowledged"/>). Success ends the transaction and
    /// gives the byte back. A refusal ('30'), whether of the statement's entry (which unwinds the claim of a COMMIT that
    /// never landed), of the rollback itself, or because the store has no handle left, leaves it standing for the next attempt or the
    /// dead-owner step, and never committed (<c>TransactionCoordinator.CommitHolder</c>). The caller holds the mutex.</summary>
    internal StoreStatus Rollback(RestoringTreesFactory restoring, IKeyOrder holdingsOrder)
    {
        if (Transaction == 0) return StoreStatus.Ok;
        if (CommitOwed) throw new InvalidOperationException("a transaction whose COMMIT was decided is never rolled back");
        var adopted = AdoptAgainForTransaction(holdingsOrder);
        var status = adopted != StoreStatus.Ok ? adopted
            : File is not { Writable: true } file ? StoreStatus.PermanentError   // no writable handle left: refused
            : Unacknowledged ? file.RollBackUnacknowledged(Transaction, restoring)
            : file.Enter() != StoreStatus.Ok ? StoreStatus.PermanentError   // the statement's entry (unwinds an unlanded COMMIT)
            : RollBack(Transaction, restoring);
        if (status == StoreStatus.Ok) EndTransaction();
        return status;
    }

    /// <summary>The UNDO and HOLDINGS edits one record statement under commit control adds: the run unit's UNDO
    /// tree with the record's before-image and the V entries, the HOLDINGS tree with the same keys, and the
    /// TRANSACTIONS entry naming the UNDO tree, given a placeholder of the pointer's size before the statement begins, so
    /// its page is counted, and the UNDO tree's real root once that tree is flushed (the leaf is already this edit's, so
    /// the second edit changes it in place).</summary>
    private sealed class Holdings : IStatementAddition
    {
        private static readonly byte[] Placeholder = TransactionKeys.Pointer(new PagePointer(uint.MaxValue, ulong.MaxValue));

        private readonly ulong _id;
        private readonly BTree _undo, _transactions, _holdings;

        private Holdings(ulong id, BTree undo, BTree transactions, BTree holdings) =>
            (_id, _undo, _transactions, _holdings) = (id, undo, transactions, holdings);

        public BTree[] Trees => [_undo, _transactions, _holdings];

        public static StoreStatus Of(PagedFile file, ulong id, bool firstChange, TransactionWork work, out Holdings? holdings)
        {
            holdings = null;
            var meta = file.Meta;
            var transactions = new PagedTree(file, KeyOrders.Ordinal, meta.TransactionsRoot);
            var undoRoot = PagePointer.None;
            if (!firstChange)
            {
                var found = transactions.TryGet(TransactionKeys.Transaction(id), out var entry);
                // A live transaction's entry is removed only by its own COMMIT or ROLLBACK, never by another run unit
                // (its byte is held), so a missing one is a file this run unit cannot trust: '30'.
                if (found != StoreStatus.Ok || entry is null) return StoreStatus.PermanentError;
                undoRoot = TransactionKeys.PointerOf(entry);
            }
            var undo = new PagedTree(file, file.HoldingsOrder, undoRoot);
            var held = new PagedTree(file, file.HoldingsOrder, meta.HoldingsRoot);
            byte[] owner = TransactionKeys.Transaction(id);
            var status = Hold(undo, held, TransactionKeys.Record(work.Identity), TransactionKeys.BeforeImage(work.BeforeImage), owner);
            foreach (var value in work.FreedValues)
                if (status == StoreStatus.Ok) status = Hold(undo, held, value, [], owner);
            if (status == StoreStatus.Ok && undo.HasPendingChanges)
                status = transactions.Put(TransactionKeys.Transaction(id), Placeholder);
            if (status != StoreStatus.Ok)
            {
                undo.Discard();
                transactions.Discard();
                held.Discard();
                return status;
            }
            holdings = new Holdings(id, undo, transactions, held);
            return StoreStatus.Ok;
        }

        /// <summary>One holding: the UNDO entry unless one exists (the first image is the one to restore) and the HOLDINGS
        /// entry, in the same breath, the two trees carry the same keys.</summary>
        private static StoreStatus Hold(BTree undo, BTree holdings, byte[] key, byte[] undoValue, byte[] owner)
        {
            var status = undo.Insert(key, undoValue, out _);
            return status == StoreStatus.Ok ? holdings.Insert(key, owner, out _) : status;
        }

        public StoreStatus Flush(PageStatement statement)
        {
            if (_undo.HasPendingChanges)
            {
                if (_undo.Flush(statement, out var undoRoot) is var u && u != StoreStatus.Ok) return Fail(u);
                if (_transactions.Replace(TransactionKeys.Transaction(_id), TransactionKeys.Pointer(undoRoot), out _) is var r
                    && r != StoreStatus.Ok)
                    return Fail(r);
            }
            if (_transactions.Flush(statement, out var transactionsRoot) is var t && t != StoreStatus.Ok) return Fail(t);
            if (_holdings.Flush(statement, out var holdingsRoot) is var h && h != StoreStatus.Ok) return Fail(h);
            statement.SetTransactionsRoot(transactionsRoot);
            statement.SetHoldingsRoot(holdingsRoot);
            return StoreStatus.Ok;
        }

        private StoreStatus Fail(StoreStatus status)
        {
            Discard();
            return status;
        }

        public void Discard()
        {
            foreach (var tree in Trees) tree.Discard();
        }
    }

    /// <summary>The record a cursor stands on, in two parts: its key and, when <paramref name="withValue"/>, its value
    /// bytes (null with no current entry).</summary>
    private protected static StoreStatus Current(BTreeCursor cursor, bool withValue, out byte[]? key, out byte[]? value)
    {
        key = null;
        value = null;
        if (!cursor.HasCurrent) return StoreStatus.Ok;
        key = cursor.Key;
        if (!withValue) return StoreStatus.Ok;
        var status = cursor.ReadValue(out var read);
        value = read;
        return status;
    }
}

/// <summary>The run unit's relative store for one physical file, the keyed store engine's view of it:
/// one B+ tree keyed by the relative record
/// number, 8 bytes big-endian, so the ordinal byte order is numeric order (a RELATIVE record is one
/// entry), whose value is the record's frame (<see cref="RecordFraming.EncodeFrame"/>, the one codec).
/// <para>The sparse key space costs nothing: an empty slot is no entry, and a record at a key in the
/// billions is one leaf. Every positional question (the first record at or after a position, the last before it, the
/// highest record number) is a seek on the tree, O(log n) pages, not a walk over every key.</para></summary>
internal sealed class RelativeStore : KeyedStore
{
    // ── Reads ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The frame bytes of record <paramref name="rrn"/>; null when the file holds none.</summary>
    public StoreStatus Get(long rrn, out byte[]? value)
    {
        value = null;
        if (File is null || rrn < 1) return StoreStatus.Ok;
        return Tree().TryGet(Key(rrn), out value);
    }

    /// <summary>The record the seek <paramref name="relation"/> <paramref name="probe"/> finds (a probe below 1 seeks from
    /// 0, below every record number): its number, and its frame bytes when <paramref name="withValue"/>; null when no
    /// record satisfies it.</summary>
    public StoreStatus Seek(long probe, SeekRelation relation, bool withValue, out long? rrn, out byte[]? value)
    {
        rrn = null;
        value = null;
        if (File is null) return StoreStatus.Ok;
        var status = Tree().Seek(Key(Math.Max(probe, 0)), relation, out var cursor);
        return status == StoreStatus.Ok ? Number(cursor, withValue, out rrn, out value) : status;
    }

    /// <summary>The lowest (<paramref name="last"/> false) or highest record number the file holds; null when none: the
    /// highest is §2023:14.9.51.4 GR29a's <i>"the highest relative record number existing in the physical file"</i>.</summary>
    public StoreStatus Edge(bool last, out long? rrn)
    {
        rrn = null;
        if (File is null) return StoreStatus.Ok;
        var tree = Tree();
        var status = last ? tree.Last(out var cursor) : tree.First(out cursor);
        return status == StoreStatus.Ok ? Number(cursor, withValue: false, out rrn, out _) : status;
    }

    private static StoreStatus Number(BTreeCursor cursor, bool withValue, out long? rrn, out byte[]? value)
    {
        var status = Current(cursor, withValue, out var key, out value);
        rrn = key is null ? null : (long)BinaryPrimitives.ReadUInt64BigEndian(key);
        return status;
    }

    // ── Changes: one statement each ─────────────────────────────────────────────────────────────────────────────

    /// <summary>Release record <paramref name="rrn"/> (<paramref name="done"/> false when it exists: nothing changes).</summary>
    public StoreStatus Insert(long rrn, byte[] value, bool entered, out bool done, TransactionWork? work = null) =>
        OneTree(tree => (tree.Insert(Key(rrn), value, out bool d), d), entered, out done, work);

    /// <summary>Replace record <paramref name="rrn"/> (<paramref name="done"/> false when it does not exist).</summary>
    public StoreStatus Replace(long rrn, byte[] value, bool entered, out bool done, TransactionWork? work = null) =>
        OneTree(tree => (tree.Replace(Key(rrn), value, out bool d), d), entered, out done, work);

    /// <summary>Remove record <paramref name="rrn"/> (§2023:14.9.10.4 GR5, <i>"the identified record has been logically removed
    /// from the physical file and can no longer be accessed"</i>; <paramref name="done"/> false when it does not exist).</summary>
    public StoreStatus Delete(long rrn, bool entered, out bool done, TransactionWork? work = null) =>
        OneTree(tree => (tree.Delete(Key(rrn), out bool d), d), entered, out done, work);

    private StoreStatus OneTree(Func<BTree, (StoreStatus Status, bool Done)> edit, bool entered, out bool done,
        TransactionWork? work) =>
        Change(entered, ordinals: 0, (_, _) =>
        {
            var tree = Tree();
            var (status, applied) = edit(tree);
            return new Edit(status, applied, [new TreeChange(tree, TreeChange.PrimeRoot)]);
        }, out done, work);

    private BTree Tree() => new PagedTree(File!, KeyOrders.Ordinal, File!.Meta.PrimeRoot);

    /// <summary>A record's identity in the transaction trees and its key in the record-number tree: the 8-byte big-endian
    /// relative record number.</summary>
    public static byte[] Key(long rrn) => KeyOrders.RecordNumberKey((ulong)rrn);

    /// <summary>A ROLLBACK's view of a relative file: one tree, a before-image written back under its record
    /// number, the absent marker a delete.</summary>
    public static RestoringTreesFactory Restoring { get; } =
        (file, meta) => new RecordNumberRestoring(new PagedTree(file, KeyOrders.Ordinal, meta.PrimeRoot));

    private sealed class RecordNumberRestoring(BTree tree) : IRestoringTrees
    {
        public StoreStatus Restore(byte[] identity, byte[]? image) =>
            image is null ? tree.Delete(identity, out _) : tree.Put(identity, image);

        public IReadOnlyList<TreeChange> Edited => [new(tree, TreeChange.PrimeRoot)];
    }
}

/// <summary>The key orders an INDEXED connector's trees are searched and changed under, chosen once at its OPEN:
/// the prime key's order, and per alternate key its own order (<see cref="Alternates"/>, which decides equality, its
/// SUPPRESS WHEN value, a changed key, a duplicate) and the composite order of its tree's entries (<see cref="Trees"/>:
/// the key's order, then the release ordinal).</summary>
internal sealed record IndexedKeyOrders(IKeyOrder Prime, IKeyOrder[] Alternates, IKeyOrder[] Trees);

/// <summary>The run unit's INDEXED store for one physical file, the keyed store engine's view of it:
/// the prime tree (the
/// prime key's channel bytes → the record's frame, which carries its ordinal vector) at root[0], and per alternate key a
/// composite tree ((the alternate key's bytes, its 8-byte big-endian release ordinal) → the prime key's bytes) whose root
/// follows that key's descriptor in the meta page. A record is n + 1 entries, one per tree, none in an alternate tree
/// whose key equals its SUPPRESS WHEN value (§2023:12.4.5.6.4 GR6), and every change to them is one statement of the page
/// layer (<see cref="KeyedStore.Change"/>). The release mint (§2023:14.9.51.4 GR40) is the meta page's
/// (<see cref="PagedFile.ReleaseMint"/>), so a WRITE in either run unit takes the next ordinal of the file.
/// <para>The file's key table is the trees' (DOC-A.1-129): a store has exactly one alternate tree per alternate key its
/// meta page records (<see cref="AlternateTrees"/>) and every frame carries one ordinal per recorded key
/// (<see cref="FrameSlots"/>). Under the <c>WISEOWL_COBOL_KEYCHECK</c> opt-out a connector whose description declares a
/// different key table drives these trees by key NUMBER: a declared alternate key with no tree provides no access path,
/// and a tree the description does not declare is not maintained by that connector's statements.</para></summary>
internal sealed class IndexedStore : KeyedStore
{
    /// <summary>The alternate trees the file holds: one per alternate key its meta page records.</summary>
    public int AlternateTrees => File?.Meta.AlternateRoots.Count ?? 0;

    /// <summary>The release ordinals each record's frame carries: one per key the meta page records (the prime key's
    /// first, §2023:14.9.30.4 GR26, §2023:14.9.35.4 GR24).</summary>
    public int FrameSlots => File?.Meta.Kind.RequireAttributes().Keys.Count ?? 1;

    /// <summary>The tree of key <paramref name="key"/> (<see cref="TreeChange.PrimeRoot"/> the prime key, else an
    /// alternate key's index) under <paramref name="orders"/>; null when the file holds no store, or no such tree.</summary>
    public BTree? Tree(int key, IndexedKeyOrders orders)
    {
        if (File is not { } file) return null;
        if (key == TreeChange.PrimeRoot) return new PagedTree(file, orders.Prime, file.Meta.PrimeRoot);
        return key < file.Meta.AlternateRoots.Count ? new PagedTree(file, orders.Trees[key], file.Meta.AlternateRoots[key]) : null;
    }

    /// <summary>The frame of the record whose prime key is <paramref name="prime"/>; null when the file holds none.</summary>
    public StoreStatus Get(IndexedKeyOrders orders, ReadOnlySpan<byte> prime, out byte[]? frame) =>
        Get(orders, prime, out _, out frame);

    /// <summary>The frame of the record whose prime key is <paramref name="prime"/> and the key image its prime tree holds
    /// it under (<paramref name="stored"/>): under a collating sequence that makes two key images one, the record is named
    /// by the spelling it was written with, whichever spelling a statement asked for it by (§2023:12.4.5.12.4 GR1). It is the
    /// record's identity for the transactions' holdings and the §2023:9.1.16 record lock; null with no record.</summary>
    public StoreStatus Get(IndexedKeyOrders orders, ReadOnlySpan<byte> prime, out byte[]? stored, out byte[]? frame)
    {
        stored = frame = null;
        return Tree(TreeChange.PrimeRoot, orders) is { } tree ? tree.TryGet(prime, out stored, out frame) : StoreStatus.Ok;
    }

    /// <summary>A cursor of tree <paramref name="key"/> positioned by <paramref name="relation"/> against
    /// <paramref name="probe"/>, with <paramref name="prefix"/> the leading positions of each entry's key part (a START's
    /// partial key, §2023:14.9.41.4 GR17 c) to e); an alternate tree's whole key value, which leaves out the ordinal), or null
    /// when there is no such tree.</summary>
    public StoreStatus Seek(int key, IndexedKeyOrders orders, ReadOnlySpan<byte> probe, SeekRelation relation, bool prefix,
        out BTreeCursor? cursor)
    {
        cursor = null;
        if (Tree(key, orders) is not { } tree) return StoreStatus.Ok;
        var status = tree.Seek(probe, relation, out var c, prefix);
        cursor = c;
        return status;
    }

    /// <summary>A cursor on the first (<paramref name="last"/> false) or last entry of tree <paramref name="key"/>; null
    /// when there is no such tree.</summary>
    public StoreStatus Edge(int key, IndexedKeyOrders orders, bool last, out BTreeCursor? cursor)
    {
        cursor = null;
        if (Tree(key, orders) is not { } tree) return StoreStatus.Ok;
        var status = last ? tree.Last(out var c) : tree.First(out c);
        cursor = c;
        return status;
    }

    /// <summary>The key part and the release ordinal of an alternate tree's entry key.</summary>
    public static (byte[] KeyPart, ulong Ordinal) Split(byte[] entry) =>
        (entry[..^CompositeKeyOrder.OrdinalBytes],
         BinaryPrimitives.ReadUInt64BigEndian(entry.AsSpan(entry.Length - CompositeKeyOrder.OrdinalBytes)));

    // ── Changes: one statement each, n + 1 entries ──────────────────────────────────────────────────────────────

    /// <summary>Release a record (§2023:14.9.51.4 GR40): its frame under its prime key and, for every alternate key with a
    /// value in <paramref name="alternates"/> (null: the key's SUPPRESS WHEN value, §2023:12.4.5.6.4 GR6, or a key the file has
    /// no tree for), the entry (that value, the one fresh ordinal) → the prime key, n + 1 inserts in one statement, the
    /// ordinal minted with it. <paramref name="frameOf"/> builds the frame from the ordinal; <paramref name="done"/> is
    /// false when the prime key is present (nothing changes).</summary>
    public StoreStatus Release(bool entered, IndexedKeyOrders orders, byte[] prime, Func<ulong, byte[]> frameOf,
        IReadOnlyList<byte[]?> alternates, out bool done, TransactionWork? work = null) =>
        Change(entered, ordinals: 1, (_, ordinal) =>
        {
            var trees = new List<TreeChange>(alternates.Count + 1);
            var primeTree = Tree(TreeChange.PrimeRoot, orders)!;
            trees.Add(new TreeChange(primeTree, TreeChange.PrimeRoot));
            var status = primeTree.Insert(prime, frameOf(ordinal), out bool inserted);
            if (status != StoreStatus.Ok || !inserted) return new Edit(status, false, trees);
            for (int i = 0; i < alternates.Count && i < AlternateTrees; i++)
            {
                if (alternates[i] is not { } value) continue;
                var tree = Tree(i, orders)!;
                trees.Add(new TreeChange(tree, i));
                status = tree.Insert(CompositeKeyOrder.Compose(value, ordinal), prime, out bool _);
                if (status != StoreStatus.Ok) return new Edit(status, false, trees);
            }
            return new Edit(StoreStatus.Ok, true, trees);
        }, out done, work);

    /// <summary>Replace a record (§2023:14.9.35.4 GR24): its prime entry's frame and, per alternate key the REWRITE changed
    /// (<paramref name="moves"/>), the old entry deleted (null: there was none, the old value was suppressed) and the new
    /// one inserted under the one fresh ordinal when <paramref name="ordinals"/> mints it (null: the new value is
    /// suppressed). A key the REWRITE did not change keeps its entry and its place among its duplicates (GR24 a)) because
    /// nothing touches its tree. <paramref name="done"/> is false when the record does not exist.</summary>
    public StoreStatus Replace(bool entered, IndexedKeyOrders orders, byte[] prime, Func<ulong, byte[]> frameOf, int ordinals,
        IReadOnlyList<(int Key, byte[]? Old, byte[]? New)> moves, out bool done, TransactionWork? work = null) =>
        Change(entered, ordinals, (_, ordinal) =>
        {
            var trees = new List<TreeChange>(moves.Count + 1);
            var primeTree = Tree(TreeChange.PrimeRoot, orders)!;
            trees.Add(new TreeChange(primeTree, TreeChange.PrimeRoot));
            var status = primeTree.Replace(prime, frameOf(ordinal), out bool replaced);
            if (status != StoreStatus.Ok || !replaced) return new Edit(status, false, trees);
            foreach (var (key, old, now) in moves)
            {
                if (key >= AlternateTrees) continue;
                var tree = Tree(key, orders)!;
                trees.Add(new TreeChange(tree, key));
                if (old is not null && (status = tree.Delete(old, out bool _)) != StoreStatus.Ok) return new Edit(status, false, trees);
                if (now is not null
                    && (status = tree.Insert(CompositeKeyOrder.Compose(now, ordinal), prime, out bool _)) != StoreStatus.Ok)
                    return new Edit(status, false, trees);
            }
            return new Edit(StoreStatus.Ok, true, trees);
        }, out done, work);

    /// <summary>Remove a record (§2023:14.9.10.4 GR5): its prime entry and every alternate entry it has
    /// (<paramref name="entries"/>, each an alternate tree's whole entry key), n + 1 deletes in one statement.
    /// <paramref name="done"/> is false when the record does not exist.</summary>
    public StoreStatus Remove(bool entered, IndexedKeyOrders orders, byte[] prime, IReadOnlyList<(int Key, byte[] Entry)> entries,
        out bool done, TransactionWork? work = null) =>
        Change(entered, ordinals: 0, (_, _) =>
        {
            var trees = new List<TreeChange>(entries.Count + 1);
            var primeTree = Tree(TreeChange.PrimeRoot, orders)!;
            trees.Add(new TreeChange(primeTree, TreeChange.PrimeRoot));
            var status = primeTree.Delete(prime, out bool deleted);
            if (status != StoreStatus.Ok || !deleted) return new Edit(status, false, trees);
            foreach (var (key, entry) in entries)
            {
                if (key >= AlternateTrees) continue;
                var tree = Tree(key, orders)!;
                trees.Add(new TreeChange(tree, key));
                if ((status = tree.Delete(entry, out bool _)) != StoreStatus.Ok) return new Edit(status, false, trees);
            }
            return new Edit(StoreStatus.Ok, true, trees);
        }, out done, work);
    /// <summary>A ROLLBACK's view of an indexed file: the prime tree and the alternate trees under
    /// <paramref name="orders"/>. A before-image is written back under its prime key with its old ordinal vector, and the
    /// alternate trees' composite entries are rebuilt from that vector, the record's current entries removed (found from
    /// its current frame) and the image's inserted, so the duplicate order of §2023:14.9.35.4 GR24 is the one at the last
    /// COMMIT (the release mint only ever grows). <paramref name="entriesOf"/> is the connector's: a frame's alternate
    /// entries (its key values and ordinals, suppression applied) given the number of release ordinals the file's frames
    /// carry (its meta page's key table, which the file being restored states), null for a frame it cannot decode ('30').</summary>
    public static RestoringTreesFactory Restoring(IndexedKeyOrders orders,
        Func<int, byte[], IReadOnlyList<(int Key, byte[] Entry)>?> entriesOf) =>
        (file, meta) => new IndexedRestoring(file, meta, orders, entriesOf);

    private sealed class IndexedRestoring(PagedFile file, MetaPage meta, IndexedKeyOrders orders,
        Func<int, byte[], IReadOnlyList<(int Key, byte[] Entry)>?> entriesOf) : IRestoringTrees
    {
        private readonly int _frameSlots = meta.Kind.RequireAttributes().Keys.Count;
        private readonly BTree _prime = new PagedTree(file, orders.Prime, meta.PrimeRoot);
        private readonly SortedDictionary<int, BTree> _alternates = [];

        public IReadOnlyList<TreeChange> Edited =>
            [new(_prime, TreeChange.PrimeRoot), .. _alternates.Select(a => new TreeChange(a.Value, a.Key))];

        /// <summary>Alternate key <paramref name="key"/>'s tree, or null for a key the file records no tree for (the
        /// DOC-A.1-129 opt-out).</summary>
        private BTree? Alternate(int key)
        {
            if (key >= meta.AlternateRoots.Count) return null;
            if (!_alternates.TryGetValue(key, out var tree))
                _alternates[key] = tree = new PagedTree(file, orders.Trees[key], meta.AlternateRoots[key]);
            return tree;
        }

        public StoreStatus Restore(byte[] identity, byte[]? image)
        {
            var status = _prime.TryGet(identity, out var current);
            if (status != StoreStatus.Ok) return status;
            if (current is not null)
            {
                if (entriesOf(_frameSlots, current) is not { } entries) return StoreStatus.PermanentError;
                foreach (var (key, entry) in entries)
                    if (Alternate(key) is { } tree && (status = tree.Delete(entry, out _)) != StoreStatus.Ok) return status;
                if ((status = _prime.Delete(identity, out _)) != StoreStatus.Ok) return status;
            }
            if (image is null) return StoreStatus.Ok;
            if (entriesOf(_frameSlots, image) is not { } restored) return StoreStatus.PermanentError;
            if ((status = _prime.Put(identity, image)) != StoreStatus.Ok) return status;
            foreach (var (key, entry) in restored)
                if (Alternate(key) is { } tree && (status = tree.Insert(entry, identity, out _)) != StoreStatus.Ok) return status;
            return StoreStatus.Ok;
        }
    }
}
