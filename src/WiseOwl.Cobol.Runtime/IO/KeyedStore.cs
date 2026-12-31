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
/// one store (<see cref="PagedFile"/>) opened through the
/// handles of the run unit's connectors on the file (<see cref="RunUnitPageMedium"/>), and its trees, which the
/// organization's view names (<see cref="RelativeStore"/>: the records in slots, and the tree that says where the slots are;
/// <see cref="IndexedStore"/>: the prime tree and one tree per alternate key). Every connector of the run unit over the path
/// attaches to it (<see cref="StoreTable"/>), so a sibling's change is visible at once. A statement decides what it does on the trees as they stand and then hands the store all its edits together
/// (<see cref="Complete"/>), however many trees they are of.
/// <para>It also carries what the run unit knows about the cross-run-unit mutex of its physical file
/// (ISO §2023:9.1.15, <i>"Multiple paths of access may exist in the same runtime element, contained elements, separate runtime
/// elements within the same run unit, or runtime elements in different run units"</i>): whether a statement of this run
/// unit is already inside it and through which endpoint it is held (<see cref="Statement"/>). Within the run unit the store is the truth; across run units the file is,
/// and the store follows it through the statement log (<see cref="PagedFile.Enter"/>).</para></summary>
internal closed class KeyedStore
{
    private readonly RunUnitPageMedium _handles = new();
    private readonly IPageMedium _medium;
    private int _cachePages = PageMediumObserver.CachePages ?? PageCache.DefaultPages;
    private bool _coherent;

    /// <summary>The run unit's turn to make a checkpoint of a store others change too. Null where nobody takes turns, and every checkpoint is made inside the store mutex from beginning to end.</summary>
    private CheckpointTurn? _turn;

    /// <summary>The run unit is about to enter the store mutex through <paramref name="regions"/>, of a handle that may write: its checkpoints take their turn through it.</summary>
    internal void EnterThrough(RegionLocks regions)
    {
        _turn ??= new();
        _turn.GoThrough(regions);
        if (File is not null) File.Turn = _turn;
    }

    /// <summary>What a statement does last when it began a checkpoint of a store others change too: outside the mutex it waits for the disk, while the others go on, and then it finishes the checkpoint inside. The
    /// statement has its answer. A refusal is that of the next one: the store is lost, and says so when it is entered.</summary>
    internal void FinishOwedCheckpoint(RegionLocks regions)
    {
        if (Statement.Inside || File is not { OwesSync: true } file) return;
        try
        {
            file.SyncOwed();
            HostRegionLocks.InStoreMutex(regions, file.EndOwedCheckpoint);
        }
        catch (Exception failure) when (failure is IOException or UnauthorizedAccessException) { }   // the host's locks: the next statement meets the same and finishes it
    }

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

    /// <summary>OPEN the store, under the store mutex. A live store is shared by every connector of the
    /// run unit, and says nothing of what another run unit did since its last statement: the OPEN enters it as a statement does
    /// (<see cref="PagedFile.Enter"/>), so what the OPEN does next, the rollback of
    /// dead owners above all, is done to the file as it is. One that lost its file's trust (<see cref="PagedFile.IsLost"/>) is read again. A file in which no store was made
    /// (<see cref="MetaSlots.WasNeverMade"/>) holds none: a writable connector creates the empty one
    /// (§2023:14.9.27.4 GR17's creation), a reader reads no records.</summary>
    public StoreStatus Open(bool writable, bool coherent, FixedFileAttributes attributes, StoreOrders orders)
    {
        _coherent |= coherent;   // one connector that lets others in is enough for all of the run unit
        if (_coherent) _handles.LetOthersIn();
        if (File is { IsLost: false } live)
        {
            if (_coherent && !live.Coherent && live.FinishCheckpoint() != StoreStatus.Ok) return StoreStatus.PermanentError;   // one begun when nobody took turns
            live.Coherent = _coherent;
            live.Learn(orders);
            var entered = live.Enter();
            return entered == StoreStatus.Ok && writable && !live.Writable ? live.BecomeWriter() : entered;
        }
        if (!PagedFile.TryAskWhetherNeverMade(_medium, out bool empty)) return StoreStatus.PermanentError;
        if (empty) return writable ? Create(attributes, coherent, orders) : StoreStatus.Ok;
        return Adopt(writable, orders);
    }

    /// <summary>Read the physical file's store through the run unit's handles and make it the live <see cref="File"/>. A refused read leaves the store as it was.</summary>
    private StoreStatus Adopt(bool writable, StoreOrders orders)
    {
        var status = PagedFile.Open(_medium, writable, _coherent, orders, out var opened, _cachePages);
        if (status != StoreStatus.Ok) return status;
        opened!.Turn = _turn;
        File = opened;
        return status;
    }

    /// <summary>A store that holds a standing transaction and no file, but has a writable handle, adopts its file again before the
    /// COMMIT or the ROLLBACK reaches it (§2023:14.9.7.4 GR3, §2023:14.9.36.4 GR3): a re-OPEN that gave the kept handle back
    /// detached the store's last handle, and its unsuccessful end retook the handle though the medium refused the store's
    /// adoption (<c>KeyedConnector.RetakeKeptHandle</c>), so the state a CLOSE kept has its handle, its file lock, its
    /// liveness byte and its record locks, and its store has no file until the connector's next OPEN reads it. Neither statement
    /// depends on that OPEN: it adopts through the writable handle the way <see cref="Open"/> does, and answers the medium's own
    /// refusal if the medium still refuses ('30', §2023:9.1.13.6 GR1). Nothing to do while the store holds its file, holds no
    /// transaction, has no writable handle (the refusal the statements already answer) or the medium holds no bytes (a file lost
    /// outside the run unit holds no store to commit or restore). A store that is lost (<see cref="PagedFile.IsLost"/>) is read again the same way. The caller holds the store mutex.</summary>
    private StoreStatus AdoptAgainForTransaction(StoreOrders orders) =>
        File is { IsLost: false } || Transaction == 0 || !_handles.HasWritable || _medium.Length == 0
            ? StoreStatus.Ok : Adopt(writable: true, orders);

    /// <summary><c>OPEN OUTPUT</c>'s creation (§2023:14.9.27.4 GR18, <i>"After the creation of the file, the file contains no
    /// records"</i>), and the creation in a file no store was made in: <see cref="PagedFile.Create"/> through the connector's own
    /// handle, the one truncation.</summary>
    public StoreStatus Create(FixedFileAttributes attributes, bool coherent, StoreOrders orders)
    {
        _coherent = coherent;
        if (coherent) _handles.LetOthersIn();
        File?.BecomeReader();
        File = null;
        var status = PagedFile.Create(_medium, StoreKind.ToCreate(attributes), coherent, orders, out var created, out bool replaced, _cachePages);
        File = created;
        if (File is not null) File.Turn = _turn;
        FileReplaced = replaced;
        return status;
    }

    /// <summary>Whether the last <see cref="Create"/> left the physical file other than the previous one, successful or not
    /// (<see cref="PagedFile.Create"/>'s <c>replaced</c>): false only for a creation refused and undone, which leaves the
    /// previous file as it was (§2023:14.9.27.4 GR25); true for one that landed, one refused after the
    /// truncation, and one whose undo the medium refused too, the previous store is gone in all three, so what was kept
    /// over it ends with it (<c>KeyedConnector.Recreate</c>).</summary>
    public bool FileReplaced { get; private set; }

    /// <summary>Detach a connector's handle. The last detach leaves the store with no file; with readers left only, they read on in the trees as they are. The views of the statement
    /// log go first: they keep the open file they were made through, and its locks with it. The caller holds the store mutex.</summary>
    public void DetachHandle(SafeFileHandle handle)
    {
        bool writes = _handles.HasWritable;
        if (File is { OwesSync: true } owing) owing.EndOwedCheckpoint();
        _turn?.GoThrough(null);
        File?.ReleaseViews();
        _handles.Detach(handle);
        if (!_handles.HasHandle) File = null;
        else if (writes && !_handles.HasWritable) File?.BecomeReader();
    }

    // ── A change: one statement of the store ────────────────────────────────────────────────────────────────────

    /// <summary>The edits of the statement that is made: one object for every statement of the run unit on the file.</summary>
    private readonly StatementEdits _edits = new();

    /// <summary>Begin a change: the statement's entry, unless the caller's own (<paramref name="entered"/>) was made for it, and no edit yet. The edits are decided on the trees as they stand and
    /// handed over with <see cref="Complete"/>.</summary>
    private protected StoreStatus Begin(bool entered, out PagedFile file, out StatementEdits edits)
    {
        file = File ?? throw new InvalidOperationException("a keyed store with no file changes nothing");
        edits = NewStatement(file);
        return entered ? StoreStatus.Ok : file.Enter();
    }

    /// <summary>No edit yet, of a tree or of a slot.</summary>
    private StatementEdits NewStatement(PagedFile file)
    {
        RelativeStore.SlotsIn(file)?.Forget();
        return _edits.Clear();
    }

    /// <summary>Hand <paramref name="edits"/> to the store, with what they make of a relative file's extents.</summary>
    private static StoreStatus Execute(PagedFile file, StatementEdits edits, out bool done)
    {
        done = false;
        return RelativeStore.SlotsIn(file) is { } slots && !slots.Finish(edits) ? file.Pages.LastRefusal : file.Execute(edits, out done);
    }

    /// <summary>Do the change <paramref name="edits"/>, one statement of the store however many trees it is of (an INDEXED record is
    /// n + 1 entries, one per tree), minting <paramref name="ordinals"/> release ordinals from <see cref="PagedFile.ReleaseMint"/> on (§2023:14.9.51.4 GR40). A torn page or a refused write answers '30' and a boundary '24'
    /// (<see cref="StoreStatus.Boundary"/>), and nothing was changed unless <paramref name="done"/> says so.
    /// <para>Under COMMIT control (<paramref name="work"/>) the same statement also has the
    /// record's before-image, under the run unit's transaction and (R, identity), unless there is one (the first image is
    /// the one to restore), a V entry for every unique alternate key value the change frees, and the same keys → the
    /// transaction id in the file's HOLDINGS tree, so the transaction's locks are in the file and outlive its
    /// handle. A first change draws the transaction's id by taking its liveness byte (<see cref="Draw"/>); one that is refused gives the byte back, since no entry
    /// carries the id.</para></summary>
    private protected StoreStatus Complete(PagedFile file, StatementEdits edits, int ordinals, TransactionWork? work, out bool done)
    {
        done = false;
        edits.Ordinals = ordinals;
        ulong drawn = 0;
        if (work is not null)
        {
            if (Transaction == 0 && (drawn = Draw(file, work.Drawer)) == 0) return StoreStatus.PermanentError;
            var held = AddHoldings(file, edits, drawn, work);
            if (held != StoreStatus.Ok)
            {
                GiveBack(work.Drawer, drawn);
                return held;
            }
        }
        var status = Execute(file, edits, out done);
        if (done && drawn != 0) (Transaction, _liveness) = (drawn, work!.Drawer);
        else if (!done) GiveBack(work?.Drawer, drawn);
        return status;
    }

    private StoreStatus AddHoldings(PagedFile file, StatementEdits edits, ulong drawn, TransactionWork work)
    {
        byte[] owner = TransactionKeys.Transaction(drawn != 0 ? drawn : Transaction);
        if (drawn != 0)
        {
            edits.DrawnTransaction = drawn;
            edits.Put(TreeId.Transactions, owner, TransactionKeys.Entry(TransactionState.Open));
        }
        else if (file.Tree(TreeId.Transactions).Holds(owner, out bool stands) is var found && found != StoreStatus.Ok || !stands)
            // A live transaction's entry is removed only by its own COMMIT or ROLLBACK, never by another run unit
            // (its byte is held), so a missing one is a file this run unit cannot trust: '30'.
            return StoreStatus.PermanentError;
        var status = Hold(file, edits, owner, TransactionKeys.Record(work.Identity), TransactionKeys.BeforeImage(work.BeforeImage));
        foreach (var value in work.FreedValues)
            if (status == StoreStatus.Ok) status = Hold(file, edits, owner, value, []);
        return status;
    }

    /// <summary>One holding: the UNDO entry unless there is one and the HOLDINGS
    /// entry, together, so the two trees have the same keys.</summary>
    private static StoreStatus Hold(PagedFile file, StatementEdits edits, byte[] owner, byte[] holding, byte[] undoValue)
    {
        byte[] undo = TransactionKeys.Undo(owner, holding);
        var status = file.Tree(TreeId.Undo).Holds(undo, out bool kept);
        if (status != StoreStatus.Ok || kept) return status;
        edits.Put(TreeId.Undo, undo, undoValue);
        edits.Put(TreeId.Holdings, holding, owner);
        return StoreStatus.Ok;
    }

    // ── Transactions: APPLY COMMIT, COMMIT and ROLLBACK on the engine ─────────────────────

    /// <summary>What a record statement through a connector under commit control adds to its edits: the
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

    /// <summary>The sync of this run unit's COMMIT was refused: whether it is committed is what the file says when it is read again, and a ROLLBACK is answered only
    /// after a sync.</summary>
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

    /// <summary>A first change that is refused gives the byte it drew back: no entry carries the id.</summary>
    private static void GiveBack(RegionLocks? drawer, ulong drawn)
    {
        if (drawn != 0) drawer?.Release(HostRegionLocks.OwnerLivenessByte(drawn));
    }

    /// <summary>End this run unit's transaction: its liveness byte given back, after the transaction's entry is
    /// removed.</summary>
    private void EndTransaction()
    {
        GiveBack(_liveness, Transaction);
        (Transaction, _liveness, Unacknowledged) = (0, null, false);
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
    internal StoreStatus AdoptRestored(SafeFileHandle through, RegionLocks? prober, string hostPath, RestoreRecord restoring,
        StoreOrders orders)
    {
        bool attachedHere = !_handles.Holds(through);
        if (attachedHere) _handles.Attach(through, writable: true);
        var probing = prober ?? HostRegionLocks.Open(through, hostPath, writable: true);
        try
        {
            ForgetTransaction();
            File?.BecomeReader();
            File = null;
            if (_medium.Length == 0) return StoreStatus.Ok;   // captured with no bytes: no store, no records, nothing to roll back
            return HostRegionLocks.InStoreMutex(_coherent ? probing : null, () =>
            {
                var status = Adopt(writable: true, orders);
                return status == StoreStatus.Ok ? RollBackDeadOwners(probing, restoring) : status;
            });
        }
        finally
        {
            if (prober is null) probing.Dispose();
            if (attachedHere)
            {
                DetachHandle(through);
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
    /// every writer and by every reader not IGNORING LOCK): nothing to look at while the HOLDINGS tree
    /// is empty.</summary>
    internal StoreStatus HolderOf(byte[] key, out ulong owner)
    {
        owner = 0;
        if (File is not { } file) return StoreStatus.Ok;
        var status = file.Tree(TreeId.Holdings).TryGet(key, out var value);
        if (value is not null) owner = TransactionKeys.TransactionOf(value);
        return status;
    }

    /// <summary>Whether a transaction, whoever's, holds anything in the file.</summary>
    internal bool HoldingsMayExist => File is { } file && !file.Tree(TreeId.Holdings).IsEmpty;

    /// <summary>Whether the owner of transaction <paramref name="id"/> is alive: its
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

    /// <summary>The most a statement that gives holdings back puts into one record of the log.</summary>
    private const int LargestSettlement = 1 << 20;

    /// <summary>Roll transaction <paramref name="id"/> back (§2023:14.9.36.4 GR3): every before-image written back through the organization's
    /// <paramref name="restoring"/>, every holding given up, and the transaction's entry removed. Without <paramref name="restoring"/> it is ended as it stands, committed. A long one takes more than one
    /// statement of the store: each gives up the holdings it settled, and the entry goes with the last, so an interruption leaves a transaction that is settled from where it was.
    /// Nothing waits for the medium: after a
    /// power failure the transaction is there and its owner is dead. No entry: nothing to do. Run by the owner's ROLLBACK, and by any
    /// writable connector for a dead owner (the dead-owner step and the lock test). The caller's entry was made.</summary>
    private StoreStatus Settle(ulong id, RestoreRecord? restoring)
    {
        var file = File ?? throw new InvalidOperationException("a keyed store with no file has no transaction");
        byte[] owner = TransactionKeys.Transaction(id);
        var status = file.Tree(TreeId.Transactions).TryGet(owner, out var entry);
        if (status != StoreStatus.Ok || entry is null) return status;
        if (TransactionKeys.EntryOf(id, entry) is not { } standing) return StoreStatus.PermanentError;
        if (standing.State == TransactionState.Committed) restoring = null;   // decided: what is left is given back
        while (true)
        {
            var edits = NewStatement(file);
            status = file.Tree(TreeId.Undo).Seek(owner, SeekRelation.GreaterOrEqual, out var cursor);
            bool all = false;
            while (status == StoreStatus.Ok && edits.Payload.Length < LargestSettlement)
            {
                all = !cursor.HasCurrent || TransactionKeys.TransactionOf(cursor.Key) != id;
                if (all) break;
                byte[] undo = cursor.Key, holding = TransactionKeys.HoldingOf(undo);
                if (restoring is not null && TransactionKeys.IsRecord(holding))
                {
                    if ((status = cursor.ReadValue(out var image)) != StoreStatus.Ok) break;
                    if ((status = restoring(file, edits, TransactionKeys.IdentityOf(holding), TransactionKeys.ImageOf(image))) != StoreStatus.Ok) break;
                }
                edits.Delete(TreeId.Holdings, holding);
                edits.Delete(TreeId.Undo, undo);
                status = cursor.Next();
            }
            if (status != StoreStatus.Ok) return status;
            if (all) edits.Delete(TreeId.Transactions, owner);
            else if (restoring is null && standing.State != TransactionState.Committed)
            {
                // More than one record: the decision is in the first of them.
                edits.Put(TreeId.Transactions, owner, TransactionKeys.Entry(TransactionState.Committed));
                standing = standing with { State = TransactionState.Committed };
            }
            if ((status = Execute(file, edits, out _)) != StoreStatus.Ok || all) return status;
        }
    }

    /// <inheritdoc cref="Settle"/>
    internal StoreStatus RollBack(ulong id, RestoreRecord restoring) => Settle(id, restoring);

    /// <summary>The dead-owner step (§2023:9.1.18.5: <i>"When a run unit terminates abnormally, all file changes made since
    /// the previous commit or, if none, the beginning of the run unit are rolled back for all files for which there are
    /// active APPLY COMMIT clauses."</i>): at the coherent entry of every statement through a
    /// writable handle and at a writable OPEN, under the mutex,
    /// every transaction of another run unit whose liveness byte is free is
    /// rolled back before the entering statement proceeds; one whose byte is held is left exactly as it stands.</summary>
    internal StoreStatus RollBackDeadOwners(RegionLocks prober, RestoreRecord restoring)
    {
        if (File is not { Writable: true } file || file.Tree(TreeId.Transactions).IsEmpty) return StoreStatus.Ok;
        var status = TransactionIds(file, out var ids);
        if (status != StoreStatus.Ok) return status;
        foreach (ulong id in ids)
            if (id != Transaction && MayRollBack(prober, id) && (status = RollBack(id, restoring)) != StoreStatus.Ok)
                return status;
        return StoreStatus.Ok;
    }

    /// <summary>Whether the file has a transaction of another run unit whose owner is dead (a rollback §2023:9.1.18.5 owes the file)
    /// asked through a read-only handle too: nothing is written, so a reader that finds one settles it
    /// through a handle of its own for the purpose (<c>KeyedConnector.SettleDeadOwnersBeside</c>) before it reads on. The caller
    /// holds the store mutex and has entered.</summary>
    internal StoreStatus FindDeadOwner(RegionLocks prober, out bool found)
    {
        found = false;
        if (File is not { } file || file.Tree(TreeId.Transactions).IsEmpty) return StoreStatus.Ok;
        var status = TransactionIds(file, out var ids);
        if (status != StoreStatus.Ok) return status;
        found = ids.Any(id => id != Transaction && MayRollBack(prober, id));
        return StoreStatus.Ok;
    }

    /// <summary>The ids of the transactions in the file, in their order.</summary>
    private static StoreStatus TransactionIds(PagedFile file, out List<ulong> ids)
    {
        ids = [];
        var status = file.Tree(TreeId.Transactions).First(out var cursor);
        while (status == StoreStatus.Ok && cursor.HasCurrent)
        {
            ids.Add(TransactionKeys.TransactionOf(cursor.Key));
            status = cursor.Next();
        }
        return status;
    }

    /// <summary>COMMIT this run unit's transaction on the file (§2023:14.9.7.4 GR3): its end as one record of the log, or as a first one that decides it, and one wait for the medium. Refused before the
    /// record: the transaction stands, intact, for the unconditional ROLLBACK
    /// (§2023:14.6.13.1.3 GR8). The wait refused: the store is lost to this run unit, its liveness byte is given up, and what the next reader of the file
    /// finds is what became of the transaction. The caller holds the mutex.</summary>
    internal CommitOutcome Commit(StoreOrders orders)
    {
        if (Transaction == 0) return CommitOutcome.Committed;
        // A transaction a ROLLBACK is owed never reaches this: the registry refuses its COMMIT for every storage engine in one place (TransactionCoordinator.CommitHolder).
        // Nor is a transaction whose file the run unit does not hold a writable handle on committed (a
        // re-OPEN refused in its share-mode window): only the dead-owner step can settle it.
        if (AdoptAgainForTransaction(orders) != StoreStatus.Ok || File is not { Writable: true } file || file.Enter() != StoreStatus.Ok) return CommitOutcome.Refused;
        if (Settle(Transaction, restoring: null) != StoreStatus.Ok && !file.IsLost
            && (file.Tree(TreeId.Transactions).TryGet(TransactionKeys.Transaction(Transaction), out var entry) != StoreStatus.Ok
                || entry is not null && TransactionKeys.EntryOf(Transaction, entry) is not { State: TransactionState.Committed }))
            return CommitOutcome.Refused;
        if (file.Sync() == StoreStatus.Ok)
        {
            EndTransaction();
            return CommitOutcome.Committed;
        }
        GiveBack(_liveness, Transaction);
        (_liveness, Unacknowledged) = (null, true);
        return CommitOutcome.Unacknowledged;
    }

    /// <summary>ROLLBACK this run unit's transaction on the file (§2023:14.9.36.4 GR3, <i>"restored to the state they were in at
    /// the execution of the last COMMIT statement or the start of the run unit if no COMMIT statements had previously been
    /// executed"</i>). Success ends the transaction and
    /// gives the byte back. A refusal ('30') leaves it standing for the next attempt or the
    /// dead-owner step, and never committed (<c>TransactionCoordinator.CommitHolder</c>). After a COMMIT whose wait was refused the file is read again, and the answer waits for the medium: '30' when the file has that COMMIT, because nothing
    /// takes it back any more. The caller holds the mutex.</summary>
    internal StoreStatus Rollback(RestoreRecord restoring, StoreOrders orders)
    {
        if (Transaction == 0) return StoreStatus.Ok;
        var status = AdoptAgainForTransaction(orders);
        if (status == StoreStatus.Ok) status = File is { Writable: true } file ? file.Enter() : StoreStatus.PermanentError;   // no writable handle left: refused
        bool stood = false;
        if (status == StoreStatus.Ok && Unacknowledged) status = HasEnded(File!, out stood);
        if (status == StoreStatus.Ok) status = RollBack(Transaction, restoring);
        if (status == StoreStatus.Ok && Unacknowledged) status = File!.Sync();
        if (status != StoreStatus.Ok) return status;
        EndTransaction();
        return stood ? StoreStatus.PermanentError : StoreStatus.Ok;
    }

    /// <summary>Whether <paramref name="file"/> has this run unit's transaction as committed: its entry says so, or is gone.</summary>
    private StoreStatus HasEnded(PagedFile file, out bool ended)
    {
        var status = file.Tree(TreeId.Transactions).TryGet(TransactionKeys.Transaction(Transaction), out var entry);
        ended = status == StoreStatus.Ok && (entry is null || TransactionKeys.EntryOf(Transaction, entry) is { State: TransactionState.Committed });
        return status;
    }

    // ── What a COMMIT over several files asks of a store ─────────────────────────────────────────────────────────

    /// <summary>Prepare this run unit's transaction for the COMMIT <paramref name="tid"/>, whose participant <paramref name="participantIndex"/> this store is and which the
    /// file at <paramref name="decidePath"/> decides. May run on a thread of the pool; one store is used by one thread at a time.</summary>
    internal StoreStatus Prepare(Guid tid, int participantIndex, string decidePath, bool sync) => throw new NotImplementedException();

    /// <summary>Commit this run unit's transaction on the store.</summary>
    internal CommitOutcome Commit(bool sync) => throw new NotImplementedException();

    /// <summary>Roll this run unit's transaction back; a prepared one is synced before the answer.</summary>
    internal StoreStatus Rollback() => throw new NotImplementedException();

    /// <summary>Every transaction in the store whose owner is dead.</summary>
    internal IReadOnlyList<DeadTransaction> DeadTransactions() => throw new NotImplementedException();

    /// <summary>End the transaction <paramref name="storeTransactionId"/> of a dead owner, committed or rolled back; a prepared one that is rolled back is synced before the
    /// answer.</summary>
    internal StoreStatus SettleDead(ulong storeTransactionId, bool commit) => throw new NotImplementedException();

    /// <summary>Whether the store holds a prepared transaction of the COMMIT <paramref name="tid"/>, whoever owns it.</summary>
    internal HoldsPrepared AsksFor(Guid tid) => throw new NotImplementedException();

    /// <summary>What the file's head says of the COMMIT that made it and the one replacing it.</summary>
    internal StoreStatus ReadHeadFacts(out HeadFacts facts) => throw new NotImplementedException();

    /// <summary>Make <paramref name="facts"/> the file's head facts.</summary>
    internal StoreStatus SetHeadFacts(HeadFacts facts, bool sync) => throw new NotImplementedException();

    /// <summary>Make everything found in the store durable before something is decided by it.</summary>
    internal StoreStatus Sync() => throw new NotImplementedException();
}

/// <summary>The run unit's relative store for one physical file, the keyed store engine's view of it: every record in a slot at a calculated place (<see cref="RecordSlots"/>), under its relative record
/// number. A record is its frame (<see cref="RecordFraming.EncodeFrame"/>, the one codec).
/// <para>A gap in the numbers costs nothing, however long: it takes no room in the file, and every positional question (the first record at or after a position, the last before it, the highest
/// record number) passes it in one step.</para>
/// <para>A file of the form before this one, opened by a connector that only reads, has its records in a tree under their numbers and is read there (<see cref="FormatSix"/>); the first OPEN that may
/// write gives it slots.</para></summary>
internal sealed class RelativeStore : KeyedStore
{
    // ── Reads ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Whether record <paramref name="rrn"/> is there: no record is read for it.</summary>
    public StoreStatus Holds(long rrn, out bool holds)
    {
        holds = false;
        if (File is not { } file || rrn < 1) return StoreStatus.Ok;
        return RelativeStore.SlotsIn(file) is { } slots ? slots.Holds(rrn, out holds) : file.Tree(TreeId.Prime).Holds(Key(rrn), out holds);
    }

    /// <summary>The frame bytes of record <paramref name="rrn"/>; null when the file holds none.</summary>
    public StoreStatus Get(long rrn, out byte[]? value) => Get(rrn, inOrder: false, out value);

    private StoreStatus Get(long rrn, bool inOrder, out byte[]? value)
    {
        value = null;
        if (File is not { } file || rrn < 1) return StoreStatus.Ok;
        return RelativeStore.SlotsIn(file) is { } slots ? slots.Get(rrn, inOrder, out value) : file.Tree(TreeId.Prime).TryGet(Key(rrn), out value);
    }

    /// <summary>The record the seek <paramref name="relation"/> <paramref name="probe"/> finds (a probe below 1 seeks from
    /// 0, below every record number): its number, and its frame bytes when <paramref name="withValue"/>; null when no
    /// record satisfies it.</summary>
    public StoreStatus Seek(long probe, SeekRelation relation, bool withValue, out long? rrn, out byte[]? value)
    {
        rrn = null;
        value = null;
        if (File is not { } file) return StoreStatus.Ok;
        BTreeCursor? cursor = null;
        var status = RelativeStore.SlotsIn(file) is { } slots ? slots.Seek(probe, relation, out rrn) : file.Tree(TreeId.Prime).Seek(Key(Math.Max(probe, 0)), relation, out cursor);
        if (cursor is not null) rrn = NumberAt(cursor);
        return status == StoreStatus.Ok && withValue && rrn is { } found ? Get(found, inOrder: true, out value) : status;
    }

    /// <summary>The lowest (<paramref name="last"/> false) or highest record number the file holds; null when none: the
    /// highest is §2023:14.9.51.4 GR29a's <i>"the highest relative record number existing in the physical file"</i>.</summary>
    public StoreStatus Edge(bool last, out long? rrn)
    {
        rrn = null;
        if (File is not { } file) return StoreStatus.Ok;
        if (RelativeStore.SlotsIn(file) is { } slots) return slots.Edge(last, out rrn);
        var tree = file.Tree(TreeId.Prime);
        var status = last ? tree.Last(out var cursor) : tree.First(out cursor);
        rrn = NumberAt(cursor);
        return status;
    }

    private static long? NumberAt(BTreeCursor cursor) => cursor.HasCurrent ? (long)BinaryPrimitives.ReadUInt64BigEndian(cursor.Key) : null;

    // ── Changes: one statement each ─────────────────────────────────────────────────────────────────────────────

    /// <summary>Release record <paramref name="rrn"/> (<paramref name="done"/> false when it exists: nothing changes).</summary>
    public StoreStatus Insert(long rrn, byte[] value, bool entered, out bool done, TransactionWork? work = null) =>
        Change(rrn, value, exists: false, entered, out done, work);

    /// <summary>Replace record <paramref name="rrn"/> (<paramref name="done"/> false when it does not exist).</summary>
    public StoreStatus Replace(long rrn, byte[] value, bool entered, out bool done, TransactionWork? work = null) =>
        Change(rrn, value, exists: true, entered, out done, work);

    /// <summary>Remove record <paramref name="rrn"/> (§2023:14.9.10.4 GR5, <i>"the identified record has been logically removed
    /// from the physical file and can no longer be accessed"</i>; <paramref name="done"/> false when it does not exist).</summary>
    public StoreStatus Delete(long rrn, bool entered, out bool done, TransactionWork? work = null) =>
        Change(rrn, null, exists: true, entered, out done, work);

    private StoreStatus Change(long rrn, byte[]? value, bool exists, bool entered, out bool done, TransactionWork? work)
    {
        done = false;
        var status = Begin(entered, out var file, out var edits);
        if (status != StoreStatus.Ok) return status;
        status = SlotsOf(file).Holds(rrn, out bool there);
        if (status != StoreStatus.Ok || there != exists) return status;
        status = Edit(file, edits, rrn, value);
        return status == StoreStatus.Ok ? Complete(file, edits, ordinals: 0, work, out done) : status;
    }

    private static StoreStatus Edit(PagedFile file, StatementEdits edits, long rrn, byte[]? value) =>
        value is null ? SlotsOf(file).Delete(edits, rrn) : SlotsOf(file).Put(edits, rrn, value);

    /// <summary>The slots of <paramref name="file"/>; null when it has none.</summary>
    internal static RecordSlots? SlotsIn(PagedFile file) => (RecordSlots?)file.Slots;

    private static RecordSlots SlotsOf(PagedFile file) => SlotsIn(file) ?? throw new InvalidOperationException("a relative file that may be written has slots");

    /// <summary>A record's identity in the transaction trees and in the log: the 8-byte big-endian relative record number.</summary>
    public static byte[] Key(long rrn) => KeyOrders.RecordNumberKey((ulong)rrn);

    /// <summary>A ROLLBACK's part of a relative file: a before-image written back under its record
    /// number, or the record taken out.</summary>
    public static StoreStatus Restore(PagedFile file, StatementEdits edits, byte[] identity, byte[]? image) =>
        Edit(file, edits, (long)BinaryPrimitives.ReadUInt64BigEndian(identity), image);
}

/// <summary>The key orders an INDEXED connector's trees are searched and changed under, chosen once at its OPEN:
/// the prime key's order, and per alternate key its own order (<see cref="Alternates"/>, which decides equality, its
/// SUPPRESS WHEN value, a changed key, a duplicate) and the composite order of its tree's entries (<see cref="Trees"/>:
/// the key's order, then the release ordinal).</summary>
internal sealed record IndexedKeyOrders(IKeyOrder Prime, IKeyOrder[] Alternates, IKeyOrder[] Trees);

/// <summary>The run unit's INDEXED store for one physical file, the keyed store engine's view of it:
/// the prime tree (the
/// prime key's channel bytes → the record's frame, which carries its ordinal vector), and per alternate key a
/// composite tree ((the alternate key's bytes, its 8-byte big-endian release ordinal) → the prime key's bytes). A record is n + 1 entries, one per tree, none in an alternate tree
/// whose key equals its SUPPRESS WHEN value (§2023:12.4.5.6.4 GR6), and every change to them is one statement of the store
/// (<see cref="KeyedStore.Complete"/>). The release mint (§2023:14.9.51.4 GR40) is the file's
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

    /// <summary>What names the prime key where an alternate key's index does an alternate key.</summary>
    public const int PrimeKey = -1;

    /// <summary>The tree of key <paramref name="key"/> (<see cref="PrimeKey"/>, else an
    /// alternate key's index); null when the file holds no store, or no such tree.</summary>
    public BTree? Tree(int key)
    {
        if (File is not { } file) return null;
        byte id = key == PrimeKey ? TreeId.Prime : TreeId.Alternate(key);
        return key < AlternateTrees && file.HasTree(id) ? file.Tree(id) : null;
    }

    /// <summary>The frame of the record whose prime key is <paramref name="prime"/>; null when the file holds none.</summary>
    public StoreStatus Get(ReadOnlySpan<byte> prime, out byte[]? frame) =>
        Get(prime, out _, out frame);

    /// <summary>The frame of the record whose prime key is <paramref name="prime"/> and the key image its prime tree holds
    /// it under (<paramref name="stored"/>): under a collating sequence that makes two key images one, the record is named
    /// by the spelling it was written with, whichever spelling a statement asked for it by (§2023:12.4.5.12.4 GR1). It is the
    /// record's identity for the transactions' holdings and the §2023:9.1.16 record lock; null with no record.</summary>
    public StoreStatus Get(ReadOnlySpan<byte> prime, out byte[]? stored, out byte[]? frame)
    {
        stored = frame = null;
        return Tree(PrimeKey) is { } tree ? tree.TryGet(prime, out stored, out frame) : StoreStatus.Ok;
    }

    /// <summary>A cursor of tree <paramref name="key"/> positioned by <paramref name="relation"/> against
    /// <paramref name="probe"/>, with <paramref name="prefix"/> the leading positions of each entry's key part (a START's
    /// partial key, §2023:14.9.41.4 GR17 c) to e); an alternate tree's whole key value, which leaves out the ordinal), or null
    /// when there is no such tree.</summary>
    public StoreStatus Seek(int key, ReadOnlySpan<byte> probe, SeekRelation relation, bool prefix,
        out BTreeCursor? cursor)
    {
        cursor = null;
        if (Tree(key) is not { } tree) return StoreStatus.Ok;
        var status = tree.Seek(probe, relation, out var c, prefix);
        cursor = c;
        return status;
    }

    /// <summary>A cursor on the first (<paramref name="last"/> false) or last entry of tree <paramref name="key"/>; null
    /// when there is no such tree.</summary>
    public StoreStatus Edge(int key, bool last, out BTreeCursor? cursor)
    {
        cursor = null;
        if (Tree(key) is not { } tree) return StoreStatus.Ok;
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
    public StoreStatus Release(bool entered, byte[] prime, Func<ulong, byte[]> frameOf,
        IReadOnlyList<byte[]?> alternates, out bool done, TransactionWork? work = null)
    {
        done = false;
        var status = Begin(entered, out var file, out var edits);
        if (status != StoreStatus.Ok) return status;
        status = file.Tree(TreeId.Prime).Holds(prime, out bool there);
        if (status != StoreStatus.Ok || there) return status;
        ulong ordinal = file.ReleaseMint;
        edits.Put(TreeId.Prime, prime, frameOf(ordinal));
        for (int i = 0; i < alternates.Count && i < AlternateTrees; i++)
            if (alternates[i] is { } value) edits.Put(TreeId.Alternate(i), CompositeKeyOrder.Compose(value, ordinal), prime);
        return Complete(file, edits, ordinals: 1, work, out done);
    }

    /// <summary>Replace a record (§2023:14.9.35.4 GR24): its prime entry's frame and, per alternate key the REWRITE changed
    /// (<paramref name="moves"/>), the old entry deleted (null: there was none, the old value was suppressed) and the new
    /// one inserted under the one fresh ordinal when <paramref name="ordinals"/> mints it (null: the new value is
    /// suppressed). A key the REWRITE did not change keeps its entry and its place among its duplicates (GR24 a)) because
    /// nothing touches its tree. <paramref name="done"/> is false when the record does not exist.</summary>
    public StoreStatus Replace(bool entered, byte[] prime, Func<ulong, byte[]> frameOf, int ordinals,
        IReadOnlyList<(int Key, byte[]? Old, byte[]? New)> moves, out bool done, TransactionWork? work = null)
    {
        done = false;
        var status = Begin(entered, out var file, out var edits);
        if (status != StoreStatus.Ok) return status;
        status = file.Tree(TreeId.Prime).Holds(prime, out bool there);
        if (status != StoreStatus.Ok || !there) return status;
        ulong ordinal = file.ReleaseMint;
        edits.Put(TreeId.Prime, prime, frameOf(ordinal));
        foreach (var (key, old, now) in moves)
        {
            if (key >= AlternateTrees) continue;
            if (old is not null) edits.Delete(TreeId.Alternate(key), old);
            if (now is not null) edits.Put(TreeId.Alternate(key), CompositeKeyOrder.Compose(now, ordinal), prime);
        }
        return Complete(file, edits, ordinals, work, out done);
    }

    /// <summary>Remove a record (§2023:14.9.10.4 GR5): its prime entry and every alternate entry it has
    /// (<paramref name="entries"/>, each an alternate tree's whole entry key), n + 1 deletes in one statement.
    /// <paramref name="done"/> is false when the record does not exist.</summary>
    public StoreStatus Remove(bool entered, byte[] prime, IReadOnlyList<(int Key, byte[] Entry)> entries,
        out bool done, TransactionWork? work = null)
    {
        done = false;
        var status = Begin(entered, out var file, out var edits);
        if (status != StoreStatus.Ok) return status;
        status = file.Tree(TreeId.Prime).Holds(prime, out bool there);
        if (status != StoreStatus.Ok || !there) return status;
        edits.Delete(TreeId.Prime, prime);
        foreach (var (key, entry) in entries)
            if (key < AlternateTrees) edits.Delete(TreeId.Alternate(key), entry);
        return Complete(file, edits, ordinals: 0, work, out done);
    }

    /// <summary>A ROLLBACK's part of an indexed file. A before-image is written back under its prime key with its old ordinal vector, and the
    /// alternate trees' composite entries follow from that vector, the record's current entries removed (found from
    /// its current frame) and the image's put in, so the duplicate order of §2023:14.9.35.4 GR24 is the one at the last
    /// COMMIT (the release mint only ever grows). <paramref name="entriesOf"/> is the connector's: a frame's alternate
    /// entries (its key values and ordinals, suppression applied) given the number of release ordinals the file's frames
    /// carry (its meta page's key table, which the file being restored states), null for a frame it cannot decode ('30').</summary>
    public static RestoreRecord Restoring(Func<int, byte[], IReadOnlyList<(int Key, byte[] Entry)>?> entriesOf) => (file, edits, identity, image) =>
    {
        int slots = file.Meta.Kind.RequireAttributes().Keys.Count, trees = file.Meta.AlternateRoots.Count;
        var status = file.Tree(TreeId.Prime).TryGet(identity, out var current);
        if (status != StoreStatus.Ok) return status;
        if (current is not null)
        {
            if (entriesOf(slots, current) is not { } entries) return StoreStatus.PermanentError;
            foreach (var (key, entry) in entries)
                if (key < trees) edits.Delete(TreeId.Alternate(key), entry);
            edits.Delete(TreeId.Prime, identity);   // the record comes back under the spelling its before-image was kept by
        }
        if (image is null) return StoreStatus.Ok;
        if (entriesOf(slots, image) is not { } restored) return StoreStatus.PermanentError;
        edits.Put(TreeId.Prime, identity, image);
        foreach (var (key, entry) in restored)
            if (key < trees) edits.Put(TreeId.Alternate(key), entry, identity);
        return StoreStatus.Ok;
    };
}
