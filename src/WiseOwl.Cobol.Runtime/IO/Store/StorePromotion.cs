// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The cross-run-unit protocol of one store:
/// a statement's coherent entry with the restart of an interrupted promotion, the promotion into the alternate committed
/// slot with its retirement, the checkpoint and the CLOSE that promote, and the COMMIT with its reversal and the ROLLBACK of
/// an UNACKNOWLEDGED file. It is the one part of the store that knows the transaction trees (<see cref="TransactionRetirement"/>,
/// <see cref="IRestoringTrees"/>). <see cref="PagedFile"/> owns one and enters through it; the changing statement's own
/// reservation, bookkeeping and completion stay the store's (<see cref="PagedFile.Begin"/>).</summary>
internal sealed class StorePromotion(PagedFile file)
{
    /// <summary>This store's own promotion was refused part-way, so page 2 may carry PROMOTING (a NO OTHER store reads
    /// page 2 at its next entry only for this).</summary>
    private bool _promotionPending;

    /// <summary>This store completed a statement since its last promotion (its OPEN's fence included): a CLOSE owes a
    /// promotion only then.</summary>
    private bool _changedSincePromotion;

    /// <summary>A COMMIT's reversal statement landed (the reversal after a refused second sync): the transaction it reversed is gone from page 2
    /// by this run unit's own doing, so a later ROLLBACK of the marked file needs only the promotion.</summary>
    private bool _reversalLanded;

    private PageIo Pages => file.Pages;
    private StoreMints Mints => file.Mints;

    /// <summary>A changing statement completed (<see cref="PagedFile.Complete"/>): the next CLOSE owes a promotion.</summary>
    public void NoteStatementCompleted() => _changedSincePromotion = true;

    // ── The statement's entry ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>A statement's coherent entry, the whole of a READ's: page 2 is read (one page) and compared
    /// with what the store last saw there. A changed <c>generation</c> is another run unit's completed statement,
    /// retirement or fence: the store adopts page 2 (its roots, its ledger) and drops its page cache. A writer also takes
    /// page 2's mints (a <c>stamp mint</c> above the generation is a dead or refused attempt: the next claim goes above
    /// it, nothing is dropped) and resolves a PROMOTING flag first (<see cref="ResolvePromotion"/>). A NO OTHER store has nobody to
    /// adopt from and reads page 2 only to resolve its own refused promotion.
    /// <para>Only an exclusive entry writes. <paramref name="exclusive"/> is whether the caller's hold on the store mutex
    /// excludes every other run unit (or none can exist). A writable store entered by its run unit's INPUT connector, the
    /// store a writable sibling opened, entered under that reader's shared hold, because a read-only handle cannot take an
    /// exclusive lock, adopts page 2 as a writer does (the ledger and the mints are reads) but leaves a
    /// PROMOTING flag to the next exclusive entry or the CLOSE (<see cref="_promotionPending"/>): two run units' readers
    /// each resolving it under shared holds would claim from the same mints and write the same slot and page 2
    /// interleaved, writing over pages a tree still references. The tree page 2 names is a completed statement's either way, so the reader reads it.</para></summary>
    public StoreStatus Enter(bool exclusive)
    {
        if (!file.Coherent && !_promotionPending) return StoreStatus.Ok;
        if (!Pages.TryReadWork(out var work)) return StoreStatus.PermanentError;
        // A torn page 2 under a live store: a reader's entry (a read-only store's, or the shared entry of an INPUT
        // connector into the writable store its sibling opened) keeps the tree it holds (nothing it can follow moved; the
        // statement writes nothing), so its READ answers as any other run unit's reader would; an exclusive entry of a
        // writable store cannot know what another run unit completed before it writes, so it answers '30' (§2023:9.1.13.6
        // item 1).
        if (work is null) return file.Writable && exclusive ? StoreStatus.PermanentError : StoreStatus.Ok;
        if (work.Generation != Mints.LastSeen)
        {
            // A reader adopts the roots; only a writer allocates, so only a writer reads the ledger.
            if (!file.Writable) file.Meta = work;
            else if (Ledger.Load(file, work.LedgerRoot, out var ledger) != PageCheck.Whole) return StoreStatus.PermanentError;
            else file.SetState(work, ledger!);
            Mints.LastSeen = work.Generation;
            Pages.DropCache();
        }
        if (!file.Writable) return StoreStatus.Ok;
        Mints.See(work);
        if (!work.Promoting)
        {
            _promotionPending = false;
            return StoreStatus.Ok;
        }
        if (!exclusive)
        {
            _promotionPending = true;
            return StoreStatus.Ok;
        }
        return ResolvePromotion(work);
    }

    /// <summary>The restart rule, for a PROMOTING flag left by a dead or a refused promoter: both slots are read. A slot
    /// naming page 2's generation means the promotion landed, the sync runs again and its retirement runs, claiming above
    /// the dead one's claim (or, were that claim to pass the ceiling, the promotion runs again); no slot names it and
    /// <c>committing</c> is 0, the promotion runs again from its claim, and so does one that repeats a COMMIT which has landed
    /// (<see cref="MetaPage.RepeatsTheCommitOf"/>); no slot names it and <c>committing</c> is another
    /// transaction, a COMMIT that did not land, unwound: page 2 rewritten with the flag clear and <c>committing</c> 0,
    /// nothing else written (the transaction stands as an ordinary active one).</summary>
    private StoreStatus ResolvePromotion(MetaPage work)
    {
        if (!Pages.TryReadSlots(out var a, out var b)) return StoreStatus.PermanentError;
        bool landed = a?.Generation == work.Generation || b?.Generation == work.Generation;
        if (landed)
        {
            if (!Pages.TrySync()) return StoreStatus.PermanentError;
            if (Mints.NextClaim() > work.Generation + PagedFile.GenerationCeiling)
                return PromoteAt(work with { Promoting = false }, work.Committing, Mints.Claim(), null);
            ulong claim = Mints.Claim();
            var reclaimed = Mints.With(work);
            if (!Pages.TryWriteWork(reclaimed)) return StoreStatus.PermanentError;
            return Retire(work, claim, null);
        }
        if (work.Committing == 0 || work.RepeatsTheCommitOf(MetaPage.Committed(a, b)?.Meta))
            return PromoteAt(work with { Promoting = false }, work.Committing, Mints.Claim(), null);
        var unwound = Mints.With(work with { Promoting = false, Committing = 0 });
        if (!Pages.TryWriteWork(unwound)) return StoreStatus.PermanentError;
        file.Meta = unwound;
        _promotionPending = false;
        return StoreStatus.Ok;
    }

    // ── Promotion ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A checkpoint promotion, after the statement's entry.</summary>
    public StoreStatus Promote()
    {
        if (!file.Writable) throw new InvalidOperationException("an INPUT store promotes nothing");
        if (Enter(exclusive: true) != StoreStatus.Ok) return StoreStatus.PermanentError;
        return PromoteAt(file.Meta, 0, Mints.Claim(), null);
    }

    /// <summary>CLOSE: through a writable handle a promotion, then one more sync, so a closed file's OPEN verifies the
    /// retirement's few pages and nothing else; through an INPUT handle nothing. A store that completed no statement
    /// since its last promotion (its OPEN's fence, or an earlier CLOSE of the run unit's) owes none: page 2 is already
    /// the retirement of that promotion, and the sync alone makes it durable, so a connector that changed nothing never
    /// fails its CLOSE over a page 2 another run unit left torn (§2023:9.1.13.1's permanent error of the
    /// statement that met it is that statement's, DOC-A.1-105).</summary>
    public StoreStatus Close()
    {
        if (!file.Writable) return StoreStatus.Ok;
        if ((_changedSincePromotion || _promotionPending) && Promote() != StoreStatus.Ok) return StoreStatus.PermanentError;
        return Pages.TrySync() ? StoreStatus.Ok : StoreStatus.PermanentError;
    }

    /// <summary>The promotion of <paramref name="state"/> at the claimed generation <paramref name="p"/>: the claim (page
    /// 2 := the state at generation P with PROMOTING set, <c>committing</c> set to <paramref name="committing"/> and
    /// <c>stamp mint</c> = the retirement's claim, the next one above P) → sync → both committed slots read and the state written, with <c>committed generation</c> = P, into
    /// the slot that does not hold the committed meta (decided from the slots as they are now, never from memory) → sync
    /// → the retirement. For the fence, <paramref name="state"/> is the adopted meta and P = F.</summary>
    public StoreStatus PromoteAt(MetaPage state, ulong committing, ulong p, RejectedDescendant? rejected) =>
        PromoteAt(state, committing, p, rejected, reverse: null, out _);

    /// <summary><see cref="PromoteAt(MetaPage, ulong, ulong, RejectedDescendant?)"/>, telling a COMMIT's promotion
    /// (<paramref name="committing"/> not 0) how it ended. The COMMIT is decided by
    /// the slot write and answered only by the sync after it: refused before the slot write, the
    /// transaction is intact (<see cref="CommitOutcome.Refused"/>); sync 2 landed, committed whatever becomes of the
    /// retirement (<see cref="CommitOutcome.Committed"/>); sync 2 refused (the operating environment holds the slot, the
    /// medium may or may not) and the COMMIT reverses before it gives the mutex back: its retirement run as the
    /// rollback of the transaction through <paramref name="reverse"/> (page 2 a DESCENDANT of the COMMIT's slot holding the
    /// records as at the previous COMMIT, the entry and its holdings gone), then an ordinary promotion of that page 2
    /// (<see cref="CommitOutcome.Reversed"/>, or <see cref="CommitOutcome.Unacknowledged"/> when the reversal is refused
    /// too). Inside the hold no other entry sees the unacknowledged slot, so nobody completes a COMMIT its owner is told
    /// failed.</summary>
    private StoreStatus PromoteAt(MetaPage state, ulong committing, ulong p, RejectedDescendant? rejected,
        RestoringTreesFactory? reverse, out CommitOutcome outcome)
    {
        outcome = CommitOutcome.Refused;
        Mints.Raise(p);
        ulong retirement = Mints.Claim();
        var claim = Mints.With(state with { Generation = p, Promoting = true, Committing = committing });
        _promotionPending = true;
        if (!Pages.TryWriteWork(claim)) return StoreStatus.PermanentError;
        Mints.LastSeen = p;
        if (!Pages.TrySync()) return StoreStatus.PermanentError;
        if (!Pages.TryReadSlots(out var a, out var b)) return StoreStatus.PermanentError;
        uint target = MetaPage.Committed(a, b) is { Slot: MetaPage.SlotA } ? MetaPage.SlotB : MetaPage.SlotA;
        var slot = claim with { Promoting = false, CommittedGeneration = p };
        if (!Pages.TryWrite(target, slot.Encode(target))) return StoreStatus.PermanentError;
        if (!Pages.TrySync())
        {
            if (committing == 0 || reverse is null) return StoreStatus.PermanentError;
            // The second sync was refused: the reversal, under the mutex this promotion has held since its claim.
            _reversalLanded = Retire(claim, Mints.Claim(), null, reverse) == StoreStatus.Ok;
            outcome = _reversalLanded && PromoteAt(file.Meta, 0, Mints.Claim(), null) == StoreStatus.Ok
                ? CommitOutcome.Reversed : CommitOutcome.Unacknowledged;
            return StoreStatus.PermanentError;
        }
        outcome = CommitOutcome.Committed;
        var retired = Retire(claim, retirement, rejected);
        if (retired == StoreStatus.Ok) _changedSincePromotion = false;
        return committing == 0 ? retired : StoreStatus.Ok;
    }

    // ── COMMIT and the UNACKNOWLEDGED file ─────────────────────────────────────────────────────────────────────────

    /// <summary>COMMIT transaction <paramref name="id"/> on this file (§2023:14.9.7.4 GR3: <i>"The execution of the COMMIT
    /// statement permanently applies any changes made to the files specified in all the active APPLY COMMIT clauses and
    /// releases all record locks associated with those files."</i>): after the
    /// statement's entry, a promotion whose claim carries <c>committing</c> = the id into the committed slot (the one
    /// durable write that decides it) and whose retirement removes the transaction's entry and every holding one walk of
    /// its UNDO tree lists, and releases the UNDO pages (<see cref="Retire"/>). The answer is how the promotion ended (<see cref="PromoteAt(MetaPage, ulong, ulong, RejectedDescendant?, RestoringTreesFactory?, out CommitOutcome)"/>);
    /// <paramref name="reverse"/> is how a refused sync 2 reverses.</summary>
    public CommitOutcome Commit(ulong id, RestoringTreesFactory reverse)
    {
        if (!file.Writable) throw new InvalidOperationException("an INPUT store commits nothing");
        if (Enter(exclusive: true) != StoreStatus.Ok) return CommitOutcome.Refused;
        PromoteAt(file.Meta, id, Mints.Claim(), null, reverse, out var outcome);
        return outcome;
    }

    /// <summary>Prepare transaction <paramref name="id"/> for a COMMIT over several files (§2023:14.9.7.4 GR3): one statement rewrites its
    /// entry with the COMMIT that will decide it, and a promotion puts that state into a committed slot. A sync of page 2 alone would
    /// not do: any run unit's next statement writes page 2 again, and a power loss that loses a page of that statement gives the committed
    /// slot, which must hold the prepared transaction once the COMMIT may be decided. <see cref="StoreStatus.Ok"/> only when the medium holds
    /// it; anything else leaves the transaction standing, for a ROLLBACK or a later COMMIT.</summary>
    public StoreStatus Prepare(ulong id, PreparedCommit commit)
    {
        if (!file.Writable) throw new InvalidOperationException("an INPUT store prepares nothing");
        if (Enter(exclusive: true) != StoreStatus.Ok) return StoreStatus.PermanentError;
        var transactions = new PagedTree(file, KeyOrders.Ordinal, file.Meta.TransactionsRoot);
        byte[] key = TransactionKeys.Transaction(id);
        if (transactions.TryGet(key, out var entry) != StoreStatus.Ok || entry is null) return StoreStatus.PermanentError;
        if (transactions.Replace(key, TransactionKeys.Prepared(TransactionKeys.PointerOf(entry), commit), out _) != StoreStatus.Ok)
        {
            transactions.Discard();
            return StoreStatus.PermanentError;
        }
        if (StatementLanding.Complete(file, [], addition: new TransactionPreparation(transactions)) != StoreStatus.Ok)
            return StoreStatus.PermanentError;
        return PromoteAt(file.Meta, 0, Mints.Claim(), null);
    }

    /// <summary>COMMIT transaction <paramref name="id"/>, which the log of another file has decided: <see cref="Commit"/> with no way back. A
    /// refusal leaves the transaction, or a landed slot whose retirement the next entry completes, and the same call finishes either;
    /// a transaction that is gone already is committed.</summary>
    public StoreStatus CommitDecided(ulong id)
    {
        if (!file.Writable) throw new InvalidOperationException("an INPUT store commits nothing");
        if (Enter(exclusive: true) != StoreStatus.Ok) return StoreStatus.PermanentError;
        PromoteAt(file.Meta, id, Mints.Claim(), null, reverse: null, out var outcome);
        return outcome == CommitOutcome.Committed ? StoreStatus.Ok : StoreStatus.PermanentError;
    }

    /// <summary>The ROLLBACK of a file marked UNACKNOWLEDGED (a COMMIT whose second sync was refused and whose reversal was
    /// refused too): the COMMIT's slot may be the committed meta the operating environment holds, which the fence would
    /// finish, so this ROLLBACK reads page 2 under the mutex instead of entering (an entry would complete the landed COMMIT),
    /// runs the reversal again if page 2 still carries transaction <paramref name="id"/> under the PROMOTING flag, then a promotion
    /// of page 2 as it stands (harmless when repeated), and answers by that promotion's sync: <see cref="StoreStatus.Ok"/>
    /// settles the medium on the rollback (the caller clears the mark). Page 2 without the flag, with the entry gone and no
    /// reversal of this run unit's behind it, is another connector's completion of the landed COMMIT, and the answer is
    /// '30': the medium decides its durability.</summary>
    public StoreStatus RollBackUnacknowledged(ulong id, RestoringTreesFactory reverse)
    {
        bool reversed = _reversalLanded;
        if (!Pages.TryReadWork(out var read) || read is not { } work)
            return StoreStatus.PermanentError;
        if (Ledger.Load(file, work.LedgerRoot, out var ledger) != PageCheck.Whole) return StoreStatus.PermanentError;
        file.SetState(work, ledger!);
        Mints.LastSeen = work.Generation;
        Mints.See(work);
        Pages.DropCache();
        if (work.Promoting && work.Committing == id)
        {
            if (Retire(work, Mints.Claim(), null, reverse) != StoreStatus.Ok) return StoreStatus.PermanentError;
            _reversalLanded = true;
        }
        else if (!reversed) return StoreStatus.PermanentError;
        return PromoteAt(file.Meta with { Promoting = false }, 0, Mints.Claim(), null);
    }

    /// <summary>The retirement statement, a promotion's last step: an ordinary statement at
    /// <paramref name="claim"/> on the base <paramref name="promoted"/>'s generation. The promoted ledger's
    /// <c>released</c> and <c>freed</c> pages are inserted into the FREE tree (path-copied: the FREE-tree pages it
    /// replaces are committed pages, so they are <c>freed</c> in the new ledger), its <c>fresh</c> entries are dropped
    /// (committed pages now), and the promoted ledger's own pages (referenced by the committed slot until the next
    /// promotion) are <c>freed</c> in the new ledger; at a fence after a rejection, the rejected history's
    /// never-committed pages join the FREE tree too (a page the committed FREE tree already holds is held once). A page
    /// past the promoted state's page count never enters the FREE tree: it is reached by nothing and the next growth
    /// reuses it.
    /// <para>A COMMIT's retirement retires its transaction: when <paramref name="promoted"/>
    /// carries <c>committing</c> = t, the same statement walks t's UNDO tree once and removes t's entry and every holding
    /// the walk lists, R and V alike, and releases the UNDO pages (<see cref="TransactionRetirement"/>), the restart
    /// rule's completion of a landed COMMIT and the OPEN's fence over a promotion source included, since both retire through
    /// here. With <paramref name="reverse"/> it is the COMMIT's reversal instead: the walk re-applies every
    /// before-image of t through the organization's trees, so page 2 holds the records as at the previous COMMIT.</para></summary>
    private StoreStatus Retire(MetaPage promoted, ulong claim, RejectedDescendant? rejected, RestoringTreesFactory? reverse = null)
    {
        if (Ledger.Load(file, promoted.LedgerRoot, out var old) != PageCheck.Whole) return StoreStatus.PermanentError;
        IRestoringTrees? restoring = null;
        TransactionRetirement? retirement = null;
        if (promoted.Committing != 0)
        {
            restoring = reverse?.Invoke(file, promoted);
            if (TransactionRetirement.Of(file, promoted, promoted.Committing, restoring is null ? null : restoring.Restore,
                    out retirement) != StoreStatus.Ok)
            {
                if (restoring is not null) StatementLanding.Discard(restoring.Edited);
                return StoreStatus.PermanentError;
            }
        }
        var transactionTrees = new List<BTree>();
        foreach (var (tree, _) in restoring?.Edited ?? []) transactionTrees.Add(tree);
        if (retirement is not null) transactionTrees.AddRange(retirement.Trees);
        var ownPages = old!.OwnPages;
        var own = ownPages.Select(p => p.Page).ToHashSet();
        var moved = new SortedSet<uint>(old.Pages(LedgerState.Released));
        moved.UnionWith(old.Pages(LedgerState.Freed));
        if (rejected?.Ledger is { } abandoned)
        {
            moved.UnionWith(abandoned.Pages(LedgerState.Fresh));
            moved.UnionWith(abandoned.Pages(LedgerState.Released));
            moved.UnionWith(abandoned.OwnPages.Select(p => p.Page));
        }
        moved.RemoveWhere(p => p < MetaPage.MetaPages || p >= promoted.PageCount || own.Contains(p));
        var ledger = new Ledger(file);
        foreach (var p in ownPages) ledger.Set(p.Page, p.Generation, LedgerState.Freed);
        var free = new PagedTree(file, KeyOrders.Ordinal, promoted.FreeRoot);
        foreach (uint p in moved)
            if (free.Put(KeyOrders.PageKey(p), []) != StoreStatus.Ok) return StoreStatus.PermanentError;
        // A promotion has no '24', and its claim is already taken: it is refused ('30') only if it writes a page past the
        // format's last, never for the bound its reservation is sized to.
        if (PagedFile.Reserve(StatementBound.Of([.. transactionTrees]), ledger, free, promoted.PageCount, BoundaryAt.Take,
                out var reservation) != StoreStatus.Ok)
        {
            foreach (var tree in transactionTrees) tree.Discard();
            return StoreStatus.PermanentError;
        }
        var s = new PageStatement(file, claim, ledger, free, reservation, promoted);
        if (restoring is not null && StatementLanding.Flush(restoring.Edited, s) != StoreStatus.Ok
            || retirement is not null && retirement.Flush(s) != StoreStatus.Ok)
        {
            foreach (var tree in transactionTrees) tree.Discard();
            return StoreStatus.PermanentError;
        }
        if (!PagedFile.WriteBookkeeping(s, out var freeRoot, out var ledgerRoot)) return StoreStatus.PermanentError;
        var retired = Mints.With(s.Meta with
        {
            Generation = claim,
            CommittedGeneration = promoted.Generation,
            Promoting = false,
            // The retirement clears `committing`, in the statement that removed the transaction it names (above).
            Committing = 0,
            FreeRoot = freeRoot,
            LedgerRoot = ledgerRoot,
            PageCount = Math.Max(promoted.PageCount, s.Reservation.GrownTo),
        });
        if (!Pages.TryWriteWork(retired)) return StoreStatus.PermanentError;
        file.SetState(retired, ledger);
        Mints.LastSeen = retired.Generation;
        _promotionPending = false;
        return StoreStatus.Ok;
    }
}
