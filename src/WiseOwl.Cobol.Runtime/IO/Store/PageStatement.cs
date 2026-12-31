// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>One statement that changes the file: it writes its pages from its reservation, stamped with its
/// claimed generation, releases the pages its trees stop referencing, sets its roots, and completes with page 2 last.
/// A refused write makes every later write a no-op and the completion answer that refusal ('30', or the boundary when the
/// host said the file cannot grow further); nothing the statement did is reachable. It is the
/// <see cref="IPageSink"/> its trees flush through.</summary>
internal sealed class PageStatement : IPageSink
{
    private readonly PagedFile _store;
    private MetaPage _meta;

    internal PageStatement(PagedFile store, ulong generation, Ledger ledger, BTree freeTree, Reservation reservation, MetaPage meta)
    {
        _store = store;
        Generation = generation;
        Ledger = ledger;
        FreeTree = freeTree;
        Reservation = reservation;
        _meta = meta;
    }

    /// <summary>The statement's claimed generation: the stamp of every page it writes.</summary>
    public ulong Generation { get; }

    /// <summary>Whether the medium refused one of the statement's writes.</summary>
    public bool Refused => Refusal != StoreStatus.Ok;

    /// <summary>What the first refused write answered (<see cref="StoreStatus.Ok"/> while none was).</summary>
    public StoreStatus Refusal { get; private set; } = StoreStatus.Ok;

    internal Ledger Ledger { get; }

    /// <summary>The FREE tree, with the reservation's batch deleted from it (a pending edit the completion flushes).</summary>
    internal BTree FreeTree { get; }

    internal Reservation Reservation { get; }

    internal MetaPage Meta => _meta;

    /// <summary>Write a new page from the reservation, stamped with the statement's generation and listed <c>fresh</c>;
    /// the POINTER to it (none once the statement has been refused). <paramref name="page"/> is the whole page with its body in place, and
    /// nobody changes it afterwards (<see cref="IPageSink.Write"/>). An array of another length than a page's is the caller's defect and is
    /// refused loudly, never cut to fit.</summary>
    public PagePointer Write(PageKind kind, byte[] page, byte flags = 0, ushort entries = 0, uint next = 0,
        TreeMarks marks = default) =>
        Write(kind, page, flags, entries, next, marks, listed: true);

    /// <summary>Write one of the ledger's own pages, which the ledger never lists.</summary>
    internal PagePointer WriteUnlisted(PageKind kind, byte[] page, byte flags, ushort entries, uint next, TreeMarks marks) =>
        Write(kind, page, flags, entries, next, marks, listed: false);

    private PagePointer Write(PageKind kind, byte[] page, byte flags, ushort entries, uint next, TreeMarks marks, bool listed)
    {
        if (page.Length != PageHeader.PageSize)
            throw new ArgumentException($"a page has {PageHeader.PageSize} bytes, not {page.Length}", nameof(page));
        if (Refused) return PagePointer.None;
        if (!Reservation.TryTake(out uint number))
        {
            Refusal = StoreStatus.Boundary;   // the retirement's last page is past the format's
            return PagePointer.None;
        }
        new PageHeader(kind, flags, entries, Generation, number, next, marks).Encode(page);
        PageHeader.Seal(page);
        if (_store.WritePage(number, page) is var written && written != StoreStatus.Ok)
        {
            Refusal = written;
            return PagePointer.None;
        }
        if (listed) Ledger.Set(number, Generation, LedgerState.Fresh);
        return new PagePointer(number, Generation);
    }

    /// <summary>A page the work tree stops referencing (it becomes <c>released</c> or <c>freed</c> in the ledger).</summary>
    public void Release(PagePointer pointer)
    {
        if (!Refused) PagedFile.Supersede(Ledger, pointer);
    }

    /// <summary>A data tree's new root, by its <see cref="TreeChange.Root"/> code: the prime (relative:
    /// record-number) tree's for <see cref="TreeChange.PrimeRoot"/>, else alternate key <paramref name="root"/>'s tree's. The
    /// one reader of the code.</summary>
    public void SetRoot(int root, PagePointer pointer)
    {
        if (root == TreeChange.PrimeRoot)
        {
            _meta = _meta with { PrimeRoot = pointer };
            return;
        }
        var roots = _meta.AlternateRoots.ToArray();
        roots[root] = pointer;
        _meta = _meta with { AlternateRoots = roots };
    }

    /// <summary>The TRANSACTIONS tree's new root.</summary>
    public void SetTransactionsRoot(PagePointer root) => _meta = _meta with { TransactionsRoot = root };

    /// <summary>The HOLDINGS tree's new root.</summary>
    public void SetHoldingsRoot(PagePointer root) => _meta = _meta with { HoldingsRoot = root };

    /// <summary>Write the statement's bookkeeping pages, then page 2 last.</summary>
    public StoreStatus Complete() => _store.Complete(this);

    /// <summary>End the statement without completing it (its caller met a torn read): page 2 still names the previous
    /// statement, and the claim stays raised.</summary>
    public void Abandon() => _store.End(this);
}
