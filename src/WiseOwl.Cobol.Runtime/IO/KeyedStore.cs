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
    private readonly StoreMemory _memory = PageMediumObserver.Memory ?? StoreMemory.OfProcess;
    private int _areaPages;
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
    public PagedFile? File
    {
        get;
        private set
        {
            if (!ReferenceEquals(field, value)) field?.Pages.CloseCache();
            field = value;
        }
    }

    /// <summary>Attach a connector's handle (its §2023:9.1.15 file lock) and its input-output areas, the page cache's floor
    /// (§2023:12.4.5.14.3 GR1: <i>"If the RESERVE clause is specified, the number of input-output areas allocated is equal to
    /// the value of integer-1"</i>).</summary>
    public void AttachHandle(SafeFileHandle handle, bool writable, int areaPages)
    {
        _handles.Attach(handle, writable);
        _areaPages = Math.Max(_areaPages, areaPages);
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
            if (orders.AreOf(live.Current.Kind)) live.Learn(orders);
            var entered = live.Enter();
            return entered == StoreStatus.Ok && writable && !live.Writable ? live.BecomeWriter() : entered;
        }
        if (!PagedFile.TryAskWhetherNeverMade(_medium, out bool empty)) return StoreStatus.PermanentError;
        if (empty) return writable ? Create(attributes, coherent, orders) : StoreStatus.Ok;
        return Adopt(writable, orders);
    }

    /// <summary>Take the store that another run unit has made, since this one opened it to read, in a file of no bytes. The caller holds the store mutex, as in a statement.</summary>
    internal StoreStatus MeetNewStore(StoreOrders orders)
    {
        if (File is not null || !_handles.HasHandle) return StoreStatus.Ok;
        if (!PagedFile.TryAskWhetherNeverMade(_medium, out bool never)) return StoreStatus.PermanentError;
        return never ? StoreStatus.Ok : Adopt(_handles.HasWritable, orders);
    }

    /// <summary>Read the physical file's store through the run unit's handles and make it the live <see cref="File"/>. A refused read leaves the store as it was.</summary>
    private StoreStatus Adopt(bool writable, StoreOrders orders)
    {
        var status = PagedFile.Open(_medium, writable, _coherent, orders, out var opened, _memory);
        if (status != StoreStatus.Ok) return status;
        opened!.Turn = _turn;
        opened.ReserveCache(_areaPages);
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
        var status = PagedFile.Create(_medium, StoreKind.ToCreate(attributes), coherent, orders, out var created, _memory);
        created?.ReserveCache(_areaPages);
        File = created;
        if (File is not null) File.Turn = _turn;
        return status;
    }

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
        file.ForgetSlots();
        return _edits.Clear();
    }

    // ── The contents: OPEN OUTPUT inside a transaction ──────────────────────────────────────────────────────────

    /// <summary>The number of the content that this run unit's transaction gives the file at its COMMIT (<see cref="ReplaceContent"/>); 0 for none.</summary>
    private uint _replaces;

    /// <summary>The content that the statements of a connector see: the one the run unit's transaction is going to give the file, when the connector is under commit control
    /// (<paramref name="covered"/>), or the one that any transaction gives a file that it created, whose records it holds like the ones it adds to any file (<see cref="HolderOf"/>); in every other case the
    /// current one. Null while the file holds no store.</summary>
    private protected StoreContent? Seen(bool covered) =>
        File is not { } file ? null : file.New is { } begun && (begun.IsOnlyOne || Gives(begun, covered)) ? begun : file.Current;

    /// <summary>Whether a statement of a connector is one of the transaction that gives the file the content <paramref name="begun"/>.</summary>
    private bool Gives(StoreContent begun, bool covered) => covered && _replaces != 0 && begun.Number == _replaces;

    /// <summary>The other content that a statement of a connector has to ask and, for an insertion, to change: while a transaction replaces the content, what another program writes goes into both, because it stays when
    /// the old content goes. Null for the replacing transaction itself, which works in its own alone, and when no content is being replaced.</summary>
    private protected StoreContent? Beside(bool covered) => File is { New: { } begun } file && !Gives(begun, covered) ? begun.IsOnlyOne ? file.Current : begun : null;

    /// <summary><see cref="Beside"/> for a REWRITE or DELETE of the record <paramref name="identity"/>: null too when the record there is not one that other programs wrote since the content was begun. The
    /// transaction's own, which has the same key by chance, is left alone.</summary>
    private protected StoreStatus BesideOf(bool covered, byte[] identity, out StoreContent? beside)
    {
        beside = Beside(covered);
        if (beside is null) return StoreStatus.Ok;
        var status = File!.New!.Tree(TreeId.Since).Holds(identity, out bool since);
        if (!since) beside = null;
        return status;
    }

    /// <summary>Whether a connector with the description <paramref name="declared"/> is refused (§2023:14.9.27.4 GR10), <paramref name="areKeysValidated"/> with its keys: the content it would see
    /// (<see cref="Seen"/>) has other attributes, or another program's transaction is giving the file a content that has other ones than now. Nobody can use the file beside that one: a record of the one content is
    /// none of the other. The caller holds the store mutex and has entered.</summary>
    internal bool Refuses(FixedFileAttributes declared, bool areKeysValidated, bool covered)
    {
        if (File is not { } file) return false;
        var seen = Seen(covered);
        return seen!.Kind.RequireAttributes().Conflicts(declared, areKeysValidated)
            || file.New is { } begun && !Gives(begun, covered) && begun.Kind.Conflicts(file.Current.Kind);
    }

    /// <summary>Whether <paramref name="orders"/> are those of the file's content. They are not when an OPEN OUTPUT is going to replace it by another kind.</summary>
    internal bool Describes(StoreOrders orders) => File is not { } file || orders.AreOf(file.Current.Kind);

    /// <summary>OPEN OUTPUT under commit control of a file that holds a store (§2023:14.9.27.4 GR18: <i>"After the creation of the file, the file contains no records"</i>): one record of the log, however many
    /// records the file has. The run unit's transaction, which begins here when there is none, has an empty content from now on. Everybody else goes on with the file as it is until the COMMIT, which makes
    /// the new content, with what others have written since, the file's; a ROLLBACK or the death of the run unit drops it. A second one in the same transaction drops the first one's. What the
    /// transaction writes needs no before-image and holds nothing.
    /// <para><see cref="StoreStatus.UnfinishedTransaction"/> when another transaction is open in the file: its owner has the file open, or keeps it from a CLOSE (Table 19). Dead owners were settled at the
    /// OPEN, but for those of a content this program does not describe; they go with it, or stay as they are after a ROLLBACK.</para>
    /// <para><paramref name="isCreated"/>: the transaction created the file, so there is no content before this one (<see cref="StoreContent.IsOnlyOne"/>).</para></summary>
    internal StoreStatus ReplaceContent(FixedFileAttributes attributes, StoreOrders orders, RegionLocks drawer, bool isCreated)
    {
        var file = File ?? throw new InvalidOperationException("a keyed store with no file has no content to replace");
        var kind = StoreKind.ToCreate(attributes);
        var status = file.Enter();
        if (status != StoreStatus.Ok) return status;
        bool another = file.Current.Kind.Conflicts(kind);
        status = TransactionIds(file, out var ids);
        if (status != StoreStatus.Ok) return status;
        if (ids.Any(id => id != Transaction && !(another && MayRollBack(drawer, id)))) return StoreStatus.UnfinishedTransaction;
        // Of its own only what it did through a connector with the old description, which has the file until the COMMIT (Table 19): that one's ROLLBACK needs the old orders, and here are the new ones.
        if (another && Transaction != 0 && _replaces == 0) return StoreStatus.UnfinishedTransaction;
        ulong drawn = 0;
        if (Transaction == 0 && (drawn = Draw(file, drawer)) == 0) return StoreStatus.PermanentError;
        ulong id = drawn != 0 ? drawn : Transaction;
        var edits = NewStatement(file);
        edits.DrawnTransaction = drawn;
        if (file.New is { } before) edits.Drop(before.Number);
        uint number = file.Begin(edits, kind, orders, isCreated).Number;
        (TransactionEntry.Open with { NewContent = number }).PutInto(edits, id);
        status = file.Execute(edits, out bool done);
        if (!done)
        {
            GiveBack(drawer, drawn);
            return status;
        }
        if (drawn != 0) (Transaction, _liveness) = (drawn, drawer);
        _replaces = number;
        return StoreStatus.Ok;   // a refusal of the checkpoint behind the statement is told by the next one: this one is done
    }

    /// <summary>Do the change <paramref name="edits"/>, one statement of the store however many trees it is of (an INDEXED record is
    /// n + 1 entries, one per tree), minting <paramref name="ordinals"/> release ordinals from <see cref="PagedFile.ReleaseMint"/> on (§2023:14.9.51.4 GR40). A torn page or a refused write answers '30' and a boundary '24'
    /// (<see cref="StoreStatus.Boundary"/>), and nothing was changed unless <paramref name="done"/> says so.
    /// <para>Under COMMIT control (<paramref name="work"/>) the same statement also has the
    /// record's before-image, under the run unit's transaction and (R, identity), unless there is one (the first image is
    /// the one to restore), a V entry for every unique alternate key value the change frees, and the same keys → the
    /// transaction id in the file's HOLDINGS tree, so the transaction's locks are in the file and outlive its
    /// handle. A first change draws the transaction's id by taking its liveness byte (<see cref="Draw"/>); one that is refused gives the byte back, since no entry
    /// carries the id.</para>
    /// <para><paramref name="beside"/>: the other content the edits are of as well (<see cref="Beside"/>); the transaction holds the record in both.</para></summary>
    private protected StoreStatus Complete(PagedFile file, StatementEdits edits, int ordinals, TransactionWork? work, StoreContent? beside, out bool done)
    {
        done = false;
        edits.Ordinals = ordinals;
        ulong drawn = 0;
        if (work is not null)
        {
            if (Transaction == 0 && (drawn = Draw(file, work.Drawer)) == 0) return StoreStatus.PermanentError;
            var held = AddHoldings(file, edits, drawn, work, Seen(covered: true)!, beside);
            if (held != StoreStatus.Ok)
            {
                GiveBack(work.Drawer, drawn);
                return held;
            }
        }
        var status = file.Execute(edits, out done);
        if (done && drawn != 0) (Transaction, _liveness) = (drawn, work!.Drawer);
        else if (!done) GiveBack(work?.Drawer, drawn);
        return status;
    }

    private StoreStatus AddHoldings(PagedFile file, StatementEdits edits, ulong drawn, TransactionWork work, StoreContent seen, StoreContent? beside)
    {
        byte[] owner = TransactionKeys.Transaction(drawn != 0 ? drawn : Transaction);
        if (drawn != 0)
        {
            edits.DrawnTransaction = drawn;
            edits.Put(TreeId.Transactions, owner, TransactionKeys.Entry(TransactionEntry.Open));
        }
        else if (file.Tree(TreeId.Transactions).Holds(owner, out bool stands) is var found && found != StoreStatus.Ok || !stands)
            // A live transaction's entry is removed only by its own COMMIT or ROLLBACK, never by another run unit
            // (its byte is held), so a missing one is a file this run unit cannot trust: '30'.
            return StoreStatus.PermanentError;
        // In the content it gives the file the transaction holds only what others wrote there: its own records are nobody else's before the COMMIT, and a ROLLBACK drops them with the content.
        bool holds = true;
        var status = Gives(seen, covered: true) ? seen.Tree(TreeId.Since).Holds(work.Identity, out holds) : StoreStatus.Ok;
        if (holds && status == StoreStatus.Ok) status = Hold(file, edits, owner, seen, work);
        return beside is not null && status == StoreStatus.Ok ? Hold(file, edits, owner, beside, work) : status;
    }

    private static StoreStatus Hold(PagedFile file, StatementEdits edits, byte[] owner, StoreContent content, TransactionWork work)
    {
        var status = Hold(file, edits, owner, TransactionKeys.In(content.Number, TransactionKeys.Record(work.Identity)), TransactionKeys.BeforeImage(work.BeforeImage));
        foreach (var value in work.FreedValues)
            if (status == StoreStatus.Ok) status = Hold(file, edits, owner, TransactionKeys.In(content.Number, value), []);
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
        (Transaction, _liveness, Unacknowledged, CommitOwed, _replaces) = (0, null, false, false, 0);
    }

    /// <summary>The run unit's transaction is in a file that an OPEN OUTPUT or a DELETE FILE under commit control replaces or removes at the COMMIT. The COMMIT has nothing of it to promote; after a
    /// ROLLBACK the next entry of the file rolls it back as a dead owner's. Either way it ends here for the run unit: its liveness byte, which went with the handle given back, is nobody's.</summary>
    internal void ForgetTransaction() => EndTransaction();

    /// <summary>A seam for tests that simulate a death the operating environment delivers at an instant of another run
    /// unit's statement: the transaction's liveness byte is released as a dead process's handle releases it, and nothing
    /// else of the run unit is touched (its holdings are pages of the file, and an idle run unit holds no mutex).</summary>
    internal void ReleaseLivenessForWitness()
    {
        GiveBack(_liveness, Transaction);
        _liveness = null;
    }

    /// <summary>The transaction holding <paramref name="key"/> (0: none) in a content that a connector's statement asks (<see cref="Seen"/>, <see cref="Beside"/>), the lookup of the lock test (made by
    /// every writer and by every reader not IGNORING LOCK): nothing to look at while the HOLDINGS tree
    /// is empty.</summary>
    internal StoreStatus HolderOf(byte[] key, bool covered, out ulong owner)
    {
        owner = 0;
        if (File is not { } file) return StoreStatus.Ok;
        var status = HolderIn(file, Seen(covered)!, key, out owner);
        if (status != StoreStatus.Ok || owner != 0 || Beside(covered) is not { } beside) return status;
        status = HolderIn(file, beside, key, out owner);
        return status == StoreStatus.Ok && owner == 0 && file.New is { IsOnlyOne: true } begun && TransactionKeys.IsRecord(key) ? GiverOf(file, begun, TransactionKeys.IdentityOf(key), out owner) : status;
    }

    /// <summary>The transaction that gives the file the content <paramref name="begun"/>, when record <paramref name="identity"/> is one of its own there. It has no entry for each of them: they are what other
    /// programs did not write (<see cref="TreeId.Since"/>).</summary>
    private StoreStatus GiverOf(PagedFile file, StoreContent begun, byte[] identity, out ulong owner)
    {
        owner = 0;
        bool there;
        var status = begun.Slots is { } slots ? slots.Holds((long)BinaryPrimitives.ReadUInt64BigEndian(identity), out there) : begun.Tree(TreeId.Prime).Holds(identity, out there);
        if (status != StoreStatus.Ok || !there) return status;
        status = begun.Tree(TreeId.Since).Holds(identity, out bool since);
        if (status != StoreStatus.Ok || since) return status;
        if (_giver.Content != begun.Number)
        {
            if ((status = TransactionIds(file, out var ids)) != StoreStatus.Ok) return status;
            foreach (ulong id in ids)
            {
                if ((status = TransactionEntry.Of(file, id, out var entry)) != StoreStatus.Ok) return status;
                if (entry?.NewContent == begun.Number) _giver = (begun.Number, id);
            }
            if (_giver.Content != begun.Number) return StoreStatus.PermanentError;
        }
        owner = _giver.Transaction;
        return StoreStatus.Ok;
    }

    /// <summary>The transaction that gives the file a content, as it was asked last: a store gives no number twice.</summary>
    private (uint Content, ulong Transaction) _giver;

    private static StoreStatus HolderIn(PagedFile file, StoreContent content, byte[] key, out ulong owner)
    {
        var status = file.Tree(TreeId.Holdings).TryGet(TransactionKeys.In(content.Number, key), out var value);
        owner = value is null ? 0 : TransactionKeys.TransactionOf(value);
        return status;
    }

    /// <summary>Whether a transaction, whoever's, holds anything in the file.</summary>
    internal bool HoldingsMayExist => File is { } file && (file.New is { IsOnlyOne: true } || !file.Tree(TreeId.Holdings).IsEmpty);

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

    /// <summary>The most edits and bytes that one record of the log has for the end of a transaction. The room a record needs is the sum of what each of its edits can change, and two that change the same
    /// pages count twice, so a long record would ask for many times the file.</summary>
    private readonly int _mostEditsToEnd = PageMediumObserver.LargestSettlement ?? 32;
    private const int MostBytesToEnd = 8192;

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
        var status = TransactionEntry.Of(file, id, out var standing);
        if (status != StoreStatus.Ok || standing is null) return status;
        if (standing.State == TransactionState.Committed) restoring = null;   // decided: what is left is given back
        int most = _mostEditsToEnd;
        var begun = standing.NewContent != 0 && file.New is { } other && other.Number == standing.NewContent ? other : null;
        if (begun is not null && restoring is not null)
        {
            // What the transaction did in the content it began goes with that, and what it did in the current one before is undone below.
            var drop = NewStatement(file);
            drop.Drop(begun.Number);
            (standing = TransactionEntry.Open).PutInto(drop, id);
            if ((status = file.Execute(drop, out _, ends: true)) != StoreStatus.Ok) return status;
            begun = null;
        }
        while (true)
        {
            var edits = NewStatement(file);
            bool all = false;
            if (begun is not null)
            {
                edits.Take(begun.Number);
                // Of a content with other attributes nothing is left that a transaction could hold (PagedFile.ChangeContent).
                all = begun.Kind.Conflicts(file.Current.Kind);
            }
            status = file.Tree(TreeId.Undo).Seek(owner, SeekRelation.GreaterOrEqual, out var cursor);
            while (!all && status == StoreStatus.Ok && (edits.Count == 0 || edits.Count < most && edits.Payload.Length < MostBytesToEnd))
            {
                all = !cursor.HasCurrent || TransactionKeys.TransactionOf(cursor.Key) != id;
                if (all) break;
                byte[] undo = cursor.Key, holding = TransactionKeys.HoldingOf(undo);
                // A content that is gone took the record with it.
                var content = TransactionKeys.IsRecord(holding) ? file.ContentOf(TransactionKeys.ContentOf(holding)) : null;
                if (restoring is not null && content is not null)
                {
                    if ((status = cursor.ReadValue(out var value)) != StoreStatus.Ok) break;
                    byte[] identity = TransactionKeys.IdentityOf(holding);
                    byte[]? image = TransactionKeys.ImageOf(value);
                    if ((status = restoring(content, edits, identity, image)) != StoreStatus.Ok) break;
                    if (ReferenceEquals(content, file.New)) MarkSince(edits, content, identity, image is not null);
                }
                // Not in the content that goes with this statement.
                if (content?.Slots is { } slots && (begun is null || ReferenceEquals(content, begun))
                    && (status = slots.Touch((long)BinaryPrimitives.ReadUInt64BigEndian(TransactionKeys.IdentityIn(holding)))) != StoreStatus.Ok) break;
                edits.Delete(TreeId.Holdings, holding);
                edits.Delete(TreeId.Undo, undo);
                status = cursor.Next();
            }
            if (status != StoreStatus.Ok) return status;
            if (all) edits.Delete(TreeId.Transactions, owner);
            else if (restoring is null && standing.State != TransactionState.Committed) TransactionEntry.Committed.PutInto(edits, id);   // more than one record: the decision is in the first
            status = file.Execute(edits, out _, ends: true);
            if (status != StoreStatus.Ok && file.LacksRoom && !file.IsLost && most > 1)
            {
                most = Math.Max(1, most / 4);   // there may be room for a smaller one
                continue;
            }
            if (status != StoreStatus.Ok || all) return status;
            if (restoring is null) standing = TransactionEntry.Committed;
            begun = null;
        }
    }

    /// <summary>Note in <paramref name="edits"/> whether the record <paramref name="identity"/> of the content that is being given to the file is one that other programs wrote (<see cref="TreeId.Since"/>).</summary>
    private protected static void MarkSince(StatementEdits edits, StoreContent begun, byte[] identity, bool isThere)
    {
        edits.In(begun.Number);
        if (isThere) edits.Put(TreeId.Since, identity, []);
        else edits.Delete(TreeId.Since, identity);
    }

    /// <inheritdoc cref="Settle"/>
    internal StoreStatus RollBack(ulong id, RestoreRecord restoring) => Settle(id, restoring);

    /// <summary>End transaction <paramref name="id"/>, which is prepared for a COMMIT over several files that was decided, as committed, and wait for the medium. By then the log that decided may forget
    /// it.</summary>
    private StoreStatus CommitPrepared(PagedFile file, ulong id)
    {
        var status = Settle(id, restoring: null);
        return status == StoreStatus.Ok ? file.Sync() : status;
    }

    /// <summary>Settle transaction <paramref name="id"/>, whose run unit has died: roll it back, unless it was prepared for a COMMIT over several
    /// files that was decided (§2023:9.1.18.3: the changes <i>"will remain in that state even in the event of subsequent abnormal
    /// termination"</i>); then commit it. Where the
    /// log that says so cannot be read, nobody here can know, and the transaction stays as it is: '30', and standard error
    /// says why (<see cref="Sharing.CommitAnswers.Ask"/>). The caller's entry ran.
    /// <para>Without <paramref name="restoring"/>, which a connector has whose description is not the one of the file, no record can be put back: the transaction stays as it is for somebody who can, and only a decided
    /// one that gives the file a content with other attributes is carried out, for that takes the old content away as a whole.</para></summary>
    internal StoreStatus SettleDeadOwner(ulong id, RestoreRecord? restoring, IHostMedium host)
    {
        var file = File ?? throw new InvalidOperationException("a keyed store with no file settles nothing");
        var status = TransactionEntry.Of(file, id, out var entry);
        if (status != StoreStatus.Ok) return status;
        var decision = entry?.Prepared is not { } commit ? CommitDecision.NotCommitted
            : commit.IsDecided ? CommitDecision.Committed : Sharing.CommitAnswers.Ask(host, commit.First, commit.Id);
        if (restoring is null && !(decision is CommitDecision.Committed && file.New is { } begun && begun.Number == entry!.NewContent && begun.Kind.Conflicts(file.Current.Kind))) return StoreStatus.Ok;
        return decision switch
        {
            CommitDecision.Committed => CommitPrepared(file, id),
            CommitDecision.NotCommitted => RollBack(id, restoring!),
            _ => StoreStatus.PermanentError,
        };
    }

    /// <summary>The dead-owner step (§2023:9.1.18.5: <i>"When a run unit terminates abnormally, all file changes made since
    /// the previous commit or, if none, the beginning of the run unit are rolled back for all files for which there are
    /// active APPLY COMMIT clauses."</i>): at the coherent entry of every statement through a
    /// writable handle and at a writable OPEN, under the mutex,
    /// every transaction of another run unit whose liveness byte is free is
    /// settled (<see cref="SettleDeadOwner"/>) before the entering statement proceeds; one whose byte is held is left exactly as it stands.
    /// So is a COMMIT of this run unit that was decided and not carried out (<see cref="CommitOwed"/>): it is tried again first.</summary>
    internal StoreStatus RollBackDeadOwners(RegionLocks prober, RestoreRecord? restoring, IHostMedium host)
    {
        if (File is not { Writable: true } file || file.Tree(TreeId.Transactions).IsEmpty) return StoreStatus.Ok;
        if (CommitOwed && CommitDecided(file.Orders) != StoreStatus.Ok) return StoreStatus.PermanentError;
        var status = TransactionIds(file, out var ids);
        if (status != StoreStatus.Ok) return status;
        foreach (ulong id in ids)
            if (id != Transaction && MayRollBack(prober, id) && (status = SettleDeadOwner(id, restoring, host)) != StoreStatus.Ok)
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
    internal static StoreStatus TransactionIds(PagedFile file, out List<ulong> ids)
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
    /// (§2023:14.6.13.1.3 GR8). The wait refused: the store is lost to this run unit, and what it finds when it reads the file again is what became of the transaction: the next COMMIT or ROLLBACK of
    /// it does that (<see cref="Unacknowledged"/>). Its liveness byte stays held meanwhile, so nobody else ends it. The caller holds the mutex.</summary>
    internal CommitOutcome Commit(StoreOrders orders)
    {
        if (Transaction == 0) return CommitOutcome.Committed;
        // A transaction a ROLLBACK is owed never reaches this: the registry refuses its COMMIT for every storage engine in one place (TransactionCoordinator.CommitHolder).
        if (Ready(orders, out var file) != StoreStatus.Ok) return Unacknowledged ? CommitOutcome.Unacknowledged : CommitOutcome.Refused;
        if (!Unacknowledged && !Stands(file!)) return CommitOutcome.Refused;
        if (Settle(Transaction, restoring: null) != StoreStatus.Ok && !file!.IsLost && (HasEnded(file, out bool ended) != StoreStatus.Ok || !ended)) return CommitOutcome.Refused;
        if (file!.Sync() == StoreStatus.Ok)
        {
            EndTransaction();
            return CommitOutcome.Committed;
        }
        Unacknowledged = true;
        return CommitOutcome.Unacknowledged;
    }

    /// <summary>The COMMIT of this run unit's transaction was decided by the log of another file and the medium has refused to carry it out here. The
    /// transaction is committed: it is never rolled back, and every entry tries again.</summary>
    internal bool CommitOwed { get; private set; }

    /// <summary>Prepare this run unit's transaction for <paramref name="commit"/>, a COMMIT over several files: one record of the log, and one wait for the medium. Refused, the transaction is as it
    /// was or prepared, and either way the ROLLBACK of its run unit undoes it, and that of whoever finds it when that is dead. The caller holds the mutex.</summary>
    internal StoreStatus Prepare(PreparedCommit commit, StoreOrders orders)
    {
        if (Transaction == 0) return StoreStatus.Ok;
        var status = Ready(orders, out var file);
        if (status != StoreStatus.Ok) return status;
        if (!Stands(file!)) return StoreStatus.PermanentError;
        var edits = NewStatement(file!);
        new TransactionEntry(TransactionState.Prepared, commit, _replaces).PutInto(edits, Transaction);
        status = file!.Execute(edits, out _, ends: true);
        return status == StoreStatus.Ok ? file.Sync() : status;
    }

    /// <summary>COMMIT this run unit's transaction, which was prepared and is decided (<see cref="CommitPrepared"/>). A refusal
    /// leaves it owed (<see cref="CommitOwed"/>), and it can be tried again, on a store that was lost as well: that one is read again. The caller holds the mutex.</summary>
    internal StoreStatus CommitDecided(StoreOrders orders)
    {
        if (Transaction == 0) return StoreStatus.Ok;
        CommitOwed = true;
        var status = Ready(orders, out var file);
        if (status == StoreStatus.Ok) status = CommitPrepared(file!, Transaction);
        if (status == StoreStatus.Ok) EndTransaction();
        return status;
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
        if (CommitOwed) throw new InvalidOperationException("a transaction whose COMMIT was decided is never rolled back");
        var status = Ready(orders, out var file);
        bool stood = false;
        if (status == StoreStatus.Ok && Unacknowledged) status = HasEnded(file!, out stood);
        if (status == StoreStatus.Ok) status = RollBack(Transaction, restoring);
        if (status == StoreStatus.Ok && Unacknowledged) status = file!.Sync();
        if (status != StoreStatus.Ok) return status;
        EndTransaction();
        return stood ? StoreStatus.PermanentError : StoreStatus.Ok;
    }

    /// <summary>The store, with all that other run units did in it, for what is done to this run unit's transaction as a whole. A lost one is read again. '30' without a handle that writes: only the
    /// dead-owner step can settle the transaction then.</summary>
    private StoreStatus Ready(StoreOrders orders, out PagedFile? file)
    {
        file = null;
        var status = AdoptAgainForTransaction(orders);
        if (status != StoreStatus.Ok) return status;
        if (File is not { Writable: true } writable) return StoreStatus.PermanentError;
        file = writable;
        return file.Enter();
    }

    /// <summary>Whether <paramref name="file"/> has this run unit's transaction. Its liveness byte goes for a moment when a re-OPEN gives the handle back that a CLOSE kept (<see cref="LivenessGoneWith"/>), and who
    /// enters the file then rolls the transaction back: there is nothing to commit, and only the ROLLBACK ends it. What the file will not say is no yes.</summary>
    private bool Stands(PagedFile file) => TransactionEntry.Of(file, Transaction, out var entry) == StoreStatus.Ok && entry is not null;

    /// <summary>Whether <paramref name="file"/> has this run unit's transaction as committed: its entry says so, or is gone. Nobody else ends it, for its liveness byte is held.</summary>
    private StoreStatus HasEnded(PagedFile file, out bool ended)
    {
        var status = TransactionEntry.Of(file, Transaction, out var entry);
        ended = status == StoreStatus.Ok && entry is null or { State: TransactionState.Committed };
        return status;
    }
}

/// <summary>The run unit's relative store for one physical file, the keyed store engine's view of it: every record in a slot at a calculated place (<see cref="RecordSlots"/>), under its relative record
/// number. A record is its frame (<see cref="RecordFraming.EncodeFrame"/>, the one codec).
/// <para>A gap in the numbers costs nothing, however long: it takes no room in the file, and every positional question (the first record at or after a position, the last before it, the highest
/// record number) passes it in one step.</para>
/// <para>A file of the form before this one, opened by a connector that only reads, has its records in a tree under their numbers and is read there (<see cref="FormatSix"/>); the first OPEN that may
/// write gives it slots.</para></summary>
internal sealed class RelativeStore : KeyedStore
{
    /// <summary>The records as a connector sees them; <paramref name="covered"/>: it is under commit control (<see cref="KeyedStore.Seen"/>).</summary>
    public RelativeRecords Records(bool covered) => new(Seen(covered));

    /// <summary>Whether number <paramref name="rrn"/> is taken for a WRITE: a record has it in a content that the WRITE goes into, whoever wrote it and whether it is committed or not.</summary>
    public StoreStatus IsTaken(long rrn, bool covered, out bool taken)
    {
        var status = Records(covered).Holds(rrn, out taken);
        return status == StoreStatus.Ok && !taken && Beside(covered) is { } beside ? new RelativeRecords(beside).Holds(rrn, out taken) : status;
    }

    /// <summary>The highest number in the contents that a WRITE goes into, 0 when there is none: one greater is free in all of them.</summary>
    public StoreStatus Highest(bool covered, out long rrn)
    {
        rrn = 0;
        var status = Records(covered).Edge(last: true, out var seen);
        if (status != StoreStatus.Ok) return status;
        long? other = null;
        if (Beside(covered) is { } beside) status = new RelativeRecords(beside).Edge(last: true, out other);
        rrn = Math.Max(seen ?? 0, other ?? 0);
        return status;
    }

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
        bool covered = work is not null;
        var seen = Seen(covered)!;
        status = SlotsOf(seen).Holds(rrn, out bool there);
        if (status != StoreStatus.Ok || there != exists) return status;
        var beside = Beside(covered);
        if (exists) status = BesideOf(covered, Key(rrn), out beside);
        else if (beside is not null && ((status = SlotsOf(beside).Holds(rrn, out bool taken)) != StoreStatus.Ok || taken)) return status;
        if (status == StoreStatus.Ok) status = Edit(seen, edits, rrn, value);
        if (status == StoreStatus.Ok && beside is not null)
        {
            status = Edit(beside, edits, rrn, value);
            if (value is null || !exists) MarkSince(edits, file.New!, Key(rrn), value is not null);
        }
        else if (value is null && ReferenceEquals(seen, file.New)) MarkSince(edits, seen, Key(rrn), false);
        return status == StoreStatus.Ok ? Complete(file, edits, ordinals: 0, work, beside, out done) : status;
    }

    private static StoreStatus Edit(StoreContent content, StatementEdits edits, long rrn, byte[]? value) =>
        value is null ? SlotsOf(content).Delete(edits, rrn) : SlotsOf(content).Put(edits, rrn, value);

    private static RecordSlots SlotsOf(StoreContent content) => content.Slots ?? throw new InvalidOperationException("a relative file that may be written has slots");

    /// <summary>A record's identity in the transaction trees and in the log: the 8-byte big-endian relative record number.</summary>
    public static byte[] Key(long rrn) => KeyOrders.RecordNumberKey((ulong)rrn);

    /// <summary>A ROLLBACK's part of a relative file: a before-image written back under its record
    /// number, or the record taken out.</summary>
    public static StoreStatus Restore(StoreContent content, StatementEdits edits, byte[] identity, byte[]? image) =>
        Edit(content, edits, (long)BinaryPrimitives.ReadUInt64BigEndian(identity), image);
}

/// <summary>The records of a relative file as one connector sees them (<see cref="RelativeStore.Records"/>). <paramref name="content"/>: null while the file holds no store, and then there are none.</summary>
internal readonly struct RelativeRecords(StoreContent? content)
{
    private BTree Numbers => content!.Tree(TreeId.Prime);

    /// <summary>Whether record <paramref name="rrn"/> is there: no record is read for it.</summary>
    public StoreStatus Holds(long rrn, out bool holds)
    {
        holds = false;
        if (content is null || rrn < 1) return StoreStatus.Ok;
        return content.Slots is { } slots ? slots.Holds(rrn, out holds) : Numbers.Holds(RelativeStore.Key(rrn), out holds);
    }

    /// <summary>The frame bytes of record <paramref name="rrn"/>; null when the file holds none.</summary>
    public StoreStatus Get(long rrn, out byte[]? value) => Get(rrn, inOrder: false, out value);

    private StoreStatus Get(long rrn, bool inOrder, out byte[]? value)
    {
        value = null;
        if (content is null || rrn < 1) return StoreStatus.Ok;
        return content.Slots is { } slots ? slots.Get(rrn, inOrder, out value) : Numbers.TryGet(RelativeStore.Key(rrn), out value);
    }

    /// <summary>The record the seek <paramref name="relation"/> <paramref name="probe"/> finds (a probe below 1 seeks from
    /// 0, below every record number): its number, and its frame bytes when <paramref name="withValue"/>; null when no
    /// record satisfies it.</summary>
    public StoreStatus Seek(long probe, SeekRelation relation, bool withValue, out long? rrn, out byte[]? value)
    {
        rrn = null;
        value = null;
        if (content is null) return StoreStatus.Ok;
        BTreeCursor? cursor = null;
        var status = content.Slots is { } slots ? slots.Seek(probe, relation, out rrn) : Numbers.Seek(RelativeStore.Key(Math.Max(probe, 0)), relation, out cursor);
        if (cursor is not null) rrn = NumberAt(cursor);
        return status == StoreStatus.Ok && withValue && rrn is { } found ? Get(found, inOrder: true, out value) : status;
    }

    /// <summary>The lowest (<paramref name="last"/> false) or highest record number the file holds; null when none: the
    /// highest is §2023:14.9.51.4 GR29a's <i>"the highest relative record number existing in the physical file"</i>.</summary>
    public StoreStatus Edge(bool last, out long? rrn)
    {
        rrn = null;
        if (content is null) return StoreStatus.Ok;
        if (content.Slots is { } slots) return slots.Edge(last, out rrn);
        var status = last ? Numbers.Last(out var cursor) : Numbers.First(out cursor);
        rrn = NumberAt(cursor);
        return status;
    }

    private static long? NumberAt(BTreeCursor cursor) => cursor.HasCurrent ? (long)BinaryPrimitives.ReadUInt64BigEndian(cursor.Key) : null;
}

/// <summary>The key orders an INDEXED connector's trees are searched and changed under, chosen once at its OPEN:
/// the prime key's order, and per alternate key its own order (<see cref="Alternates"/>, which decides equality, its
/// SUPPRESS WHEN value, a changed key, a duplicate) and the composite order of its tree's entries (<see cref="Trees"/>:
/// the key's order, then the release ordinal).</summary>
internal sealed record IndexedKeyOrders(IKeyOrder Prime, IKeyOrder[] Alternates, IKeyOrder[] Trees);

/// <summary>The records of an INDEXED file as one connector sees them (<see cref="IndexedStore.Records"/>). <paramref name="content"/>: null while the file holds no store, and then there are none.</summary>
internal readonly struct IndexedRecords(StoreContent? content)
{
    /// <summary>The alternate trees the file holds: one per alternate key its meta page records.</summary>
    public int AlternateTrees => content?.Alternates ?? 0;

    /// <summary>The release ordinals each record's frame carries: one per key the meta page records (the prime key's
    /// first, §2023:14.9.30.4 GR26, §2023:14.9.35.4 GR24).</summary>
    public int FrameSlots => content?.Kind.RequireAttributes().Keys.Count ?? 1;

    /// <summary>The tree of key <paramref name="key"/> (<see cref="IndexedStore.PrimeKey"/>, else an
    /// alternate key's index); null when the file holds no store, or no such tree.</summary>
    public BTree? Tree(int key) => key < AlternateTrees ? content?.Find(key == IndexedStore.PrimeKey ? TreeId.Prime : TreeId.Alternate(key)) : null;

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
        return Tree(IndexedStore.PrimeKey) is { } tree ? tree.TryGet(prime, out stored, out frame) : StoreStatus.Ok;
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
}

/// <summary>The run unit's INDEXED store for one physical file, the keyed store engine's view of it:
/// the prime tree (the
/// prime key's channel bytes → the record's frame, which carries its ordinal vector), and per alternate key a
/// composite tree ((the alternate key's bytes, its 8-byte big-endian release ordinal) → the prime key's bytes). A record is n + 1 entries, one per tree, none in an alternate tree
/// whose key equals its SUPPRESS WHEN value (§2023:12.4.5.6.4 GR6), and every change to them is one statement of the store
/// (<see cref="KeyedStore.Complete"/>). The release mint (§2023:14.9.51.4 GR40) is the file's
/// (<see cref="PagedFile.ReleaseMint"/>), so a WRITE in either run unit takes the next ordinal of the file.
/// <para>The file's key table is the trees' (DOC-A.1-129): a store has exactly one alternate tree per alternate key its
/// meta page records (<see cref="IndexedRecords.AlternateTrees"/>) and every frame carries one ordinal per recorded key
/// (<see cref="IndexedRecords.FrameSlots"/>). Under the <c>WISEOWL_COBOL_KEYCHECK</c> opt-out a connector whose description declares a
/// different key table drives these trees by key NUMBER: a declared alternate key with no tree provides no access path,
/// and a tree the description does not declare is not maintained by that connector's statements.</para></summary>
internal sealed class IndexedStore : KeyedStore
{
    /// <summary>What names the prime key where an alternate key's index does an alternate key.</summary>
    public const int PrimeKey = -1;

    /// <summary>The records as a connector sees them; <paramref name="covered"/>: it is under commit control (<see cref="KeyedStore.Seen"/>).</summary>
    public IndexedRecords Records(bool covered) => new(Seen(covered));

    /// <summary>The records of the other content that a WRITE goes into, and that it asks for its keys (<see cref="KeyedStore.Beside"/>); null for none.</summary>
    public IndexedRecords? RecordsBeside(bool covered) => Beside(covered) is { } beside ? new(beside) : null;

    /// <summary><see cref="RecordsBeside(bool)"/> for a REWRITE or DELETE of the record <paramref name="identity"/> (<see cref="KeyedStore.BesideOf"/>).</summary>
    public StoreStatus RecordsBeside(bool covered, byte[] identity, out IndexedRecords? records)
    {
        var status = BesideOf(covered, identity, out var beside);
        records = beside is null ? null : new(beside);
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
        bool covered = work is not null;
        var (seen, beside) = (Seen(covered)!, Beside(covered));
        status = seen.Tree(TreeId.Prime).Holds(prime, out bool there);
        if (status == StoreStatus.Ok && !there && beside is not null) status = beside.Tree(TreeId.Prime).Holds(prime, out there);
        if (status != StoreStatus.Ok || there) return status;
        ulong ordinal = file.ReleaseMint;
        byte[] frame = frameOf(ordinal);
        // One ordinal in both contents: the record has one place among its duplicates.
        void Put(StoreContent content)
        {
            edits.In(content.Number);
            edits.Put(TreeId.Prime, prime, frame);
            for (int i = 0; i < alternates.Count && i < content.Alternates; i++)
                if (alternates[i] is { } value) edits.Put(TreeId.Alternate(i), CompositeKeyOrder.Compose(value, ordinal), prime);
        }
        Put(seen);
        if (beside is not null)
        {
            Put(beside);
            MarkSince(edits, file.New!, prime, true);
        }
        return Complete(file, edits, ordinals: 1, work, beside, out done);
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
        bool covered = work is not null;
        var seen = Seen(covered)!;
        status = seen.Tree(TreeId.Prime).Holds(prime, out bool there);
        if (status != StoreStatus.Ok || !there) return status;
        status = BesideOf(covered, prime, out var beside);
        if (status != StoreStatus.Ok) return status;
        ulong ordinal = file.ReleaseMint;
        byte[] frame = frameOf(ordinal);
        foreach (var content in beside is null ? [seen] : new[] { seen, beside })
        {
            edits.In(content.Number);
            edits.Put(TreeId.Prime, prime, frame);
            foreach (var (key, old, now) in moves)
            {
                if (key >= content.Alternates) continue;
                if (old is not null) edits.Delete(TreeId.Alternate(key), old);
                if (now is not null) edits.Put(TreeId.Alternate(key), CompositeKeyOrder.Compose(now, ordinal), prime);
            }
        }
        return Complete(file, edits, ordinals, work, beside, out done);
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
        bool covered = work is not null;
        var seen = Seen(covered)!;
        status = seen.Tree(TreeId.Prime).Holds(prime, out bool there);
        if (status != StoreStatus.Ok || !there) return status;
        status = BesideOf(covered, prime, out var beside);
        if (status != StoreStatus.Ok) return status;
        foreach (var content in beside is null ? [seen] : new[] { seen, beside })
        {
            edits.In(content.Number);
            edits.Delete(TreeId.Prime, prime);
            foreach (var (key, entry) in entries)
                if (key < content.Alternates) edits.Delete(TreeId.Alternate(key), entry);
            if (ReferenceEquals(content, file.New)) MarkSince(edits, content, prime, false);
        }
        return Complete(file, edits, ordinals: 0, work, beside, out done);
    }

    /// <summary>A ROLLBACK's part of an indexed file. A before-image is written back under its prime key with its old ordinal vector, and the
    /// alternate trees' composite entries follow from that vector: of the record's current entries (found from
    /// its current frame) and the image's, those that differ are removed and put in, so the duplicate order of §2023:14.9.35.4 GR24 is the one at the last
    /// COMMIT (the release mint only ever grows). <paramref name="entriesOf"/> is the connector's: a frame's alternate
    /// entries (its key values and ordinals, suppression applied) given the number of release ordinals the file's frames
    /// carry (its meta page's key table, which the file being restored states), null for a frame it cannot decode ('30').</summary>
    public static RestoreRecord Restoring(Func<int, byte[], IReadOnlyList<(int Key, byte[] Entry)>?> entriesOf) => (content, edits, identity, image) =>
    {
        int slots = content.Kind.RequireAttributes().Keys.Count, trees = content.Alternates;
        var status = content.Tree(TreeId.Prime).TryGet(identity, out var current);
        if (status != StoreStatus.Ok) return status;
        if ((current is null ? [] : entriesOf(slots, current)) is not { } now || (image is null ? [] : entriesOf(slots, image)) is not { } before) return StoreStatus.PermanentError;
        edits.In(content.Number);
        // An entry has the value and the record's ordinal under it, so one that both have is the same: the key was not changed, and its tree is not.
        foreach (var (key, entry) in now)
            if (key < trees && !Has(before, key, entry)) edits.Delete(TreeId.Alternate(key), entry);
        if (current is not null) edits.Delete(TreeId.Prime, identity);   // the record comes back under the spelling its before-image was kept by
        if (image is null) return StoreStatus.Ok;
        edits.Put(TreeId.Prime, identity, image);
        foreach (var (key, entry) in before)
            if (key < trees && !Has(now, key, entry)) edits.Put(TreeId.Alternate(key), entry, identity);
        return StoreStatus.Ok;
    };

    private static bool Has(IReadOnlyList<(int Key, byte[] Entry)> entries, int key, byte[] entry)
    {
        foreach (var of in entries)
            if (of.Key == key && of.Entry.AsSpan().SequenceEqual(entry)) return true;
        return false;
    }
}
