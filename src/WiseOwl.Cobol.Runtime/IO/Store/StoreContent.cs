// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A content of a store as a meta or a page of its own has it (<see cref="ContentPage"/>).</summary>
/// <param name="Number">The content's number. A store gives no number twice.</param>
/// <param name="Kind">What the store is with this content.</param>
/// <param name="Prime">The root of the prime tree.</param>
/// <param name="Alternates">The roots of the alternate trees.</param>
/// <param name="LongFrames">The root of the tree of the records that fit no slot.</param>
/// <param name="Since">The root of the tree of the records that other programs wrote while a transaction was giving the store this content (<see cref="TreeId.Since"/>).</param>
internal sealed record ContentState(uint Number, StoreKind Kind, PagePointer Prime, IReadOnlyList<PagePointer> Alternates, PagePointer LongFrames, PagePointer Since)
{
    /// <summary>The transaction that gives the store this content made the file, so nobody has another one to see (<see cref="StoreContent.IsOnlyOne"/>). Nothing of the current content.</summary>
    public bool IsOnlyOne { get; init; }

    /// <summary>A content with no record.</summary>
    public static ContentState Empty(uint number, StoreKind kind) =>
        new(number, kind, PagePointer.None, Enumerable.Repeat(PagePointer.None, kind.AlternateKeyCount).ToArray(), PagePointer.None, PagePointer.None);
}

/// <summary>The records of a store: the trees they are in, and the slots of a relative file. A store has one content that everybody works in (<see cref="PagedFile.Current"/>), and while a transaction
/// replaces it (§2023:14.9.27.4 GR18 under APPLY COMMIT) a second one (<see cref="PagedFile.New"/>), which that transaction alone sees, or, in a file that the transaction created, everybody. The trees of the transactions are the store's.</summary>
internal sealed class StoreContent
{
    /// <summary>The number of the content a store is created with; those that transactions give it follow.</summary>
    public const uint First = 1;

    private readonly PagedFile _file;
    private readonly StoreOrders? _orders;
    private readonly BTree? _prime, _longFrames, _since;
    private readonly BTree?[] _alternates;

    /// <summary>The roots a meta gave: all there is to know of a tree whose order nobody has said.</summary>
    private ContentState _from;

    /// <param name="file">The store.</param>
    /// <param name="state">The content as it was written last.</param>
    /// <param name="orders">The orders of its trees; null when nobody in reach knows them, and then the content can only be dropped.</param>
    public StoreContent(PagedFile file, ContentState state, StoreOrders? orders)
    {
        (_file, _from, _orders) = (file, state, orders);
        _alternates = new BTree?[state.Alternates.Count];
        if (orders is null) return;
        _prime = new BTree(file, orders.Prime, state.Prime);
        _since = new BTree(file, orders.Prime, state.Since);
        Learn(orders);
        if (state.Kind.Slots is not { } layout) return;
        _longFrames = new BTree(file, KeyOrders.Ordinal, state.LongFrames);
        Slots = new RecordSlots(file, this, layout);
    }

    /// <inheritdoc cref="ContentState.Number"/>
    public uint Number => _from.Number;

    /// <inheritdoc cref="ContentState.Kind"/>
    public StoreKind Kind => _from.Kind;

    /// <inheritdoc cref="ContentState.IsOnlyOne"/>
    public bool IsOnlyOne => _from.IsOnlyOne;

    /// <summary>The slots of a relative file's records; null when the records are in the trees.</summary>
    public RecordSlots? Slots { get; private set; }

    /// <summary>How many alternate trees it has.</summary>
    public int Alternates => _alternates.Length;

    /// <summary>The orders of its trees; null when nobody in reach knows them.</summary>
    public StoreOrders? Orders => _orders;

    /// <summary>A statement changed it and the orders of its trees are not known: what the trees hold is not what is in memory.</summary>
    public bool IsBehind { get; private set; }

    /// <summary>Nothing was ever written to it. Asked of a content whose orders are not known.</summary>
    public bool IsUntouched => _from.Prime.IsNone && !IsBehind;

    /// <summary>The tree <paramref name="id"/>; null when it has none, or nobody has said its order.</summary>
    public BTree? Find(byte id) => id switch
    {
        TreeId.Prime => _prime,
        TreeId.LongFrames => _longFrames,
        TreeId.Since => _since,
        _ => id - TreeId.Alternate(0) is var i && (uint)i < (uint)_alternates.Length ? _alternates[i] : null,
    };

    /// <summary>The tree <paramref name="id"/>.</summary>
    public BTree Tree(byte id) => Find(id) ?? throw new InvalidOperationException($"the content has no tree {id}, or nobody said its order");

    /// <summary>A statement of the log changes a tree that cannot be found here. Whether that is so because nobody knows the orders of this content.</summary>
    public bool PassOver() => IsBehind |= _orders is null;

    /// <summary>Learn from <paramref name="orders"/> the orders of the alternate trees whose order nobody has said yet.</summary>
    public void Learn(StoreOrders orders)
    {
        for (int i = 0; i < _alternates.Length; i++)
            if (_alternates[i] is null && AlternateOrder(orders, i) is { } order) _alternates[i] = new BTree(_file, order, _from.Alternates[i]);
    }

    /// <summary>The order of alternate tree <paramref name="i"/>: the connector's; or the native one, where the file says so for the key and the prime key's order shows that the file has no CODE-SET;
    /// else nobody knows it.</summary>
    private IKeyOrder? AlternateOrder(StoreOrders orders, int i) =>
        i < orders.Alternates.Count ? orders.Alternates[i]
            : ReferenceEquals(orders.Prime, KeyOrders.Ordinal) && Kind.RequireAttributes().Keys[i + 1].Collation == FixedFileAttributes.NativeFingerprint
                ? new CompositeKeyOrder(KeyOrders.Ordinal) : null;

    private IEnumerable<BTree> Trees => new[] { _prime, _longFrames, _since }.Concat(_alternates).OfType<BTree>();

    /// <summary>The trees stand on the roots of <paramref name="state"/>, which are of the same content, and nothing is changed.</summary>
    public void Adopt(ContentState state)
    {
        _from = state;
        IsBehind = false;
        _prime?.Adopt(state.Prime);
        _longFrames?.Adopt(state.LongFrames);
        _since?.Adopt(state.Since);
        for (int i = 0; i < _alternates.Length; i++) _alternates[i]?.Adopt(state.Alternates[i]);
        if (Slots is { } before) Slots = new RecordSlots(_file, this, Kind.Slots!.Value, before);
    }

    /// <summary>Hand every changed node to <paramref name="checkpoint"/>, and say where the trees begin then.</summary>
    public ContentState Stage(Checkpoint checkpoint) => _from with
    {
        Prime = _prime?.Stage(checkpoint) ?? _from.Prime,
        Alternates = [.. _from.Alternates.Select((root, i) => _alternates[i]?.Stage(checkpoint) ?? root)],
        LongFrames = _longFrames?.Stage(checkpoint) ?? _from.LongFrames,
        Since = _since?.Stage(checkpoint) ?? _from.Since,
    };

    /// <summary>The store has this content no more: its pages and extents go to <paramref name="dropped"/>, and nothing is in its trees any more, whoever still has one.</summary>
    public void LeaveTo(DroppedTrees dropped)
    {
        Leave(dropped, _prime, _from.Prime, Kind.Slots?.PagesPerExtent ?? 0);
        Leave(dropped, _longFrames, _from.LongFrames, 0);
        for (int i = 0; i < _alternates.Length; i++) Leave(dropped, _alternates[i], _from.Alternates[i], 0);
        BecomeCurrent(dropped);
    }

    /// <summary>It is the current content from now on: whose its records are is asked no more.</summary>
    public void BecomeCurrent(DroppedTrees dropped)
    {
        Leave(dropped, _since, _from.Since, 0);
        _from = _from with { Since = PagePointer.None, IsOnlyOne = false };
    }

    private static void Leave(DroppedTrees dropped, BTree? tree, PagePointer root, uint extentPages)
    {
        if (tree is not null) dropped.Take(tree, extentPages);
        else dropped.Take(new BTreeChild(root, null), extentPages);
    }

    /// <summary>Keep no node that is on a page as it is.</summary>
    public void DropClean()
    {
        foreach (var tree in Trees) tree.DropClean();
    }

    /// <summary>Hand every page of the trees to <paramref name="page"/>, and every run of pages that holds slots to <paramref name="extent"/>.</summary>
    public void Reach(Action<PagePointer> page, Action<PageRun> extent)
    {
        foreach (var tree in Trees) tree.Reach(page);
        Slots?.Reach(extent);
    }
}
