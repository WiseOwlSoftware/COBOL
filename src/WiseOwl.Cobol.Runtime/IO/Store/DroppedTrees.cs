// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The pages of the trees that are no part of the store any more because their content is not (<see cref="StoreContent"/>). A statement drops a content of any size at once: only the roots come
/// here, and every checkpoint finds some of the pages below them and gives them up (<see cref="Work"/>). From there they take the way of every page that a meta on the medium may still need. What is left
/// goes with the checkpoint as a chain of pages, so the work goes on after a CLOSE or a death.</summary>
internal sealed class DroppedTrees(PagedFile file)
{
    private enum Holds : byte
    {
        /// <summary>A page of a tree.</summary>
        Tree = 0,

        /// <summary>The first page that is left of a value's chain.</summary>
        Chain = 1,
    }

    /// <summary>A page whose own pages are not given up yet. <paramref name="ExtentPages"/>: the values of its tree are entries of extents of so many pages; 0: they are not.</summary>
    private readonly record struct Rest(PagePointer Page, Holds Holds, ushort ExtentPages);

    private const int RestBytes = 16;
    private const int FirstRest = PageHeader.Bytes + sizeof(ulong);
    private const int RestsPerPage = (PageHeader.PageSize - FirstRest) / RestBytes;

    /// <summary>The last is taken first, so the list is never longer than a few paths through the trees.</summary>
    private readonly List<Rest> _rest = [];

    /// <summary>The pages the list takes in a checkpoint.</summary>
    public int Pages => (_rest.Count + RestsPerPage - 1) / RestsPerPage;

    /// <summary>Forget everything: a meta is read again.</summary>
    public void Clear() => _rest.Clear();

    /// <summary>Take every page of <paramref name="tree"/>, which is empty from here on.</summary>
    public void Take(BTree tree, uint extentPages)
    {
        Take(tree.ViewRoot, extentPages);
        tree.Adopt(PagePointer.None);
    }

    /// <summary>Take what <paramref name="child"/> leads to. What is changed is on no page and is forgotten here; the pages below it are found without a read.</summary>
    public void Take(BTreeChild child, uint extentPages)
    {
        if (child.IsEmpty) return;
        if (child.Node is not { Dirty: true } node)
        {
            _rest.Add(new Rest(child.Node?.Page ?? child.Pointer, Holds.Tree, (ushort)extentPages));
            return;
        }
        file.CountDirty(-1);
        if (node.IsLeaf)
        {
            TakeValues(node, extentPages);
            return;
        }
        // Every leaf of a tree is equally deep: what one child is, the others are.
        bool leaves = false;
        for (int i = 0; !leaves && !node.LeadsToChains && extentPages == 0 && i < node.ChildCount; i++) leaves = node.Child(i).Node is { IsLeaf: true };
        for (int i = 0; i < node.ChildCount; i++)
        {
            var below = node.Child(i);
            if (leaves && below.Node is not { Dirty: true }) file.GiveUp(below.Node?.Page ?? below.Pointer);
            else Take(below, extentPages);
        }
    }

    private void TakeValues(BTreeNode leaf, uint extentPages)
    {
        for (int i = 0; i < leaf.Count; i++)
        {
            var slot = leaf.Slot(i);
            if (slot.Pending is { } value) file.CountDirty(-OverflowChain.PagesFor(value.Length));
            else if (!slot.IsInline) _rest.Add(new Rest(slot.Head, Holds.Chain, 0));
            else if (extentPages > 0) file.GiveUp(new PageRun(new ExtentEntry(slot.Inline).First, extentPages), new ExtentEntry(slot.Inline).Birth);
        }
    }

    /// <summary>Give up pages until <paramref name="reads"/> were read or <paramref name="runs"/> given up, or none is left. A page that the medium will not give stays for the next time; one that is not
    /// what its pointer says is left as it is, for nobody knows what it leads to.</summary>
    public void Work(int reads, long runs)
    {
        while (reads > 0 && runs > 0 && _rest.Count > 0)
        {
            var rest = _rest[^1];
            var page = new byte[PageHeader.PageSize];
            reads--;
            var check = file.Pages.ReadAround(rest.Page, page);
            if (check == PageCheck.Unreadable) return;
            _rest.RemoveAt(_rest.Count - 1);
            if (check != PageCheck.Whole) continue;
            runs--;
            if (rest.Holds == Holds.Chain)
            {
                if (NextOf(page) is { IsNone: false } next) _rest.Add(rest with { Page = next });
            }
            else if (BTreeNode.Decode(page, rest.Page) is not { } node) continue;
            else if (node.IsLeaf)
            {
                TakeValues(node, rest.ExtentPages);
                if (rest.ExtentPages > 0) runs -= node.Count;
            }
            else
            {
                // Leaves that lead to nothing need not be read.
                bool leaves = false;
                if (!node.LeadsToChains && rest.ExtentPages == 0)
                {
                    reads--;
                    var first = new byte[PageHeader.PageSize];
                    leaves = file.Pages.ReadAround(node.Child(0).Pointer, first) == PageCheck.Whole && PageHeader.Decode(first).Kind == PageKind.Leaf;
                }
                for (int i = 0; i < node.ChildCount; i++)
                    if (leaves) file.GiveUp(node.Child(i).Pointer);
                    else _rest.Add(rest with { Page = node.Child(i).Pointer });
                if (leaves) runs -= node.ChildCount;
            }
            file.GiveUp(rest.Page);
        }
    }

    /// <summary>Hand the list to <paramref name="checkpoint"/> as a chain of pages, which go to <paramref name="chain"/>; the first of them, or none.</summary>
    public PagePointer Write(Checkpoint checkpoint, List<PagePointer> chain)
    {
        // The last page first, for each names the next one.
        var next = PagePointer.None;
        for (int first = (Pages - 1) * RestsPerPage; first >= 0; first -= RestsPerPage)
        {
            int count = Math.Min(RestsPerPage, _rest.Count - first);
            var page = new byte[PageHeader.PageSize];
            BinaryPrimitives.WriteUInt64LittleEndian(page.AsSpan(PageHeader.Bytes), next.Generation);
            for (int i = 0; i < count; i++)
            {
                var at = page.AsSpan(FirstRest + i * RestBytes);
                var rest = _rest[first + i];
                rest.Page.Write(at);
                at[PagePointer.Bytes] = (byte)rest.Holds;
                BinaryPrimitives.WriteUInt16LittleEndian(at[(PagePointer.Bytes + 2)..], rest.ExtentPages);
            }
            next = checkpoint.Add(page, PageKind.Dropped, 0, (ushort)count, next.Page);
            chain.Add(next);
        }
        return next;
    }

    /// <summary>Take the list that begins at <paramref name="head"/>, and its own pages into <paramref name="chain"/>.</summary>
    public PageCheck Read(PagePointer head, List<PagePointer> chain)
    {
        var page = new byte[PageHeader.PageSize];
        for (var at = head; !at.IsNone; at = NextOf(page))
        {
            var check = file.Pages.ReadAround(at, page);
            if (check != PageCheck.Whole) return check;
            var header = PageHeader.Decode(page);
            if (header.Kind != PageKind.Dropped || header.Entries > RestsPerPage || chain.Count > 1 << 20) return PageCheck.ChecksumFails;
            for (int i = 0; i < header.Entries; i++)
            {
                var from = page.AsSpan(FirstRest + i * RestBytes);
                _rest.Add(new Rest(PagePointer.Read(from), (Holds)from[PagePointer.Bytes], BinaryPrimitives.ReadUInt16LittleEndian(from[(PagePointer.Bytes + 2)..])));
            }
            chain.Add(at);
        }
        return PageCheck.Whole;
    }

    private static PagePointer NextOf(byte[] page) => new(PageHeader.Decode(page).Next, BinaryPrimitives.ReadUInt64LittleEndian(page.AsSpan(PageHeader.Bytes)));

    /// <summary>Hand every page below the list to <paramref name="page"/> and every extent to <paramref name="extent"/>.</summary>
    public void Reach(Action<PagePointer> page, Action<PageRun> extent)
    {
        foreach (var rest in _rest)
        {
            if (rest.Holds == Holds.Chain)
            {
                var bytes = new byte[PageHeader.PageSize];
                for (var at = rest.Page; !at.IsNone; at = NextOf(bytes))
                {
                    if (file.Pages.ReadAround(at, bytes) != PageCheck.Whole) throw new TornPage(PageCheck.ChecksumFails);
                    page(at);
                }
                continue;
            }
            var tree = new BTree(file, KeyOrders.Ordinal, rest.Page);   // the pages of a tree are found without its order
            tree.Reach(page);
            if (rest.ExtentPages == 0) continue;
            for (var status = tree.First(out var cursor); status == StoreStatus.Ok && cursor.HasCurrent; status = cursor.Next())
                if (cursor.ReadValue(out var value) == StoreStatus.Ok) extent(new PageRun(new ExtentEntry(value).First, rest.ExtentPages));
        }
    }
}
