// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A checkpoint while it is made: the pages it will write, each given the lowest free page there is, and the nodes that get them. Nothing of the store changes
/// before the checkpoint's meta is written (<see cref="Settle"/>), so one the host refused leaves every node as it was and every page free.</summary>
/// <param name="generation">The checkpoint's number, the stamp of its pages.</param>
/// <param name="free">The free pages, the checkpoint's own copy.</param>
internal sealed class Checkpoint(ulong generation, PageSet free)
{
    private readonly List<(uint Page, byte[] Bytes, BTreeNode? Node, bool Cached)> _pages = [];

    /// <summary>The number of the checkpoint, the stamp of its pages.</summary>
    public ulong Generation => generation;

    /// <summary>The pages that are still free.</summary>
    public PageSet Free => free;

    /// <summary>Give <paramref name="node"/> a page. Its children have theirs.</summary>
    public PagePointer Add(BTreeNode node) =>
        Add(node.PageToWrite(), node.IsLeaf ? PageKind.Leaf : PageKind.Internal, node.FlagsToWrite(), (ushort)node.Count, (uint)node.RunGoesTo, node.Marks, node, cached: true);

    /// <summary>Give <paramref name="page"/>, whole but for its header, a page of the file.</summary>
    public PagePointer Add(byte[] page, PageKind kind, byte flags, ushort entries, uint next) =>
        Add(page, kind, flags, entries, next, default, null, cached: kind == PageKind.Overflow);

    private PagePointer Add(byte[] page, PageKind kind, byte flags, ushort entries, uint next, TreeMarks marks, BTreeNode? node, bool cached)
    {
        uint self = free.TakeLowest();
        new PageHeader(kind, flags, entries, generation, self, next, marks).Encode(page);
        PageHeader.Seal(page);
        _pages.Add((self, page, node, cached));
        return new PagePointer(self, generation);
    }

    /// <summary>Write the pages, neighbours together; false when the medium refused.</summary>
    public bool Write(PageIo io)
    {
        _pages.Sort(static (x, y) => x.Page.CompareTo(y.Page));
        var run = new List<byte[]>();
        for (int i = 0; i < _pages.Count; i++)
        {
            run.Add(_pages[i].Bytes);
            if (i + 1 < _pages.Count && _pages[i + 1].Page == _pages[i].Page + 1) continue;
            if (!io.TryWriteRun(_pages[i].Page + 1 - (uint)run.Count, run)) return false;
            run.Clear();
        }
        return true;
    }

    /// <summary>The checkpoint's meta is written: the nodes are their pages from now on.</summary>
    public void Settle(PageIo io)
    {
        foreach (var (page, bytes, node, cached) in _pages)
        {
            node?.Settle(new PagePointer(page, generation));
            if (cached) io.Keep(page, bytes, node);
        }
    }
}

/// <summary>A set of pages as a chain of <see cref="PageKind.Free"/> pages: each begins with the generation of the next (8), then its runs, first page (4) and count (4);
/// the header has how many runs, and the next page.</summary>
internal static class FreeList
{
    private const int RunBytes = 8;
    private const int FirstRun = PageHeader.Bytes + sizeof(ulong);

    /// <summary>The runs one page holds.</summary>
    public const int RunsPerPage = (PageHeader.PageSize - FirstRun) / RunBytes;

    /// <summary>The pages a set of <paramref name="runs"/> runs takes.</summary>
    public static int PagesFor(int runs) => (runs + RunsPerPage - 1) / RunsPerPage;

    /// <summary>Hand the set <paramref name="setOf"/> makes to <paramref name="checkpoint"/> as a chain of <paramref name="pages"/> pages; the first of them, or none for no page. The set
    /// is asked for when the chain's own pages are out of the free ones, so that the list of what may be written next never names itself.</summary>
    public static PagePointer Write(Checkpoint checkpoint, int pages, Func<PageSet> setOf, List<PagePointer> chain)
    {
        var taken = new List<uint>(pages);
        for (int i = 0; i < pages; i++) taken.Add(checkpoint.Free.TakeLowest());
        var runs = setOf().Ascending.ToArray();
        checkpoint.Free.Add(taken);   // the lowest pages there are, so the pages below get them
        var next = PagePointer.None;
        for (int i = pages - 1; i >= 0; i--)
        {
            var share = runs.AsSpan(Math.Min(runs.Length, i * RunsPerPage)..Math.Min(runs.Length, (i + 1) * RunsPerPage));
            var page = new byte[PageHeader.PageSize];
            BinaryPrimitives.WriteUInt64LittleEndian(page.AsSpan(PageHeader.Bytes), next.Generation);
            for (int r = 0; r < share.Length; r++) WriteRun(page.AsSpan(FirstRun + r * RunBytes), share[r]);
            next = checkpoint.Add(page, PageKind.Free, 0, (ushort)share.Length, next.Page);
            chain.Add(next);
        }
        return next;
    }

    /// <summary>Read the chain that begins at <paramref name="head"/> into <paramref name="set"/> and its own pages into <paramref name="chain"/>.</summary>
    public static PageCheck Read(PageIo io, PagePointer head, PageSet set, List<PagePointer> chain)
    {
        var page = new byte[PageHeader.PageSize];
        var runs = new List<PageRun>();
        for (var at = head; !at.IsNone;)
        {
            var check = io.ReadAround(at, page);
            if (check != PageCheck.Whole) return check;
            var header = PageHeader.Decode(page);
            if (header.Kind != PageKind.Free || header.Entries > RunsPerPage || chain.Count > 1 << 20) return PageCheck.ChecksumFails;
            for (int i = 0; i < header.Entries; i++) runs.Add(ReadRun(page.AsSpan(FirstRun + i * RunBytes)));
            chain.Add(at);
            at = new PagePointer(header.Next, BinaryPrimitives.ReadUInt64LittleEndian(page.AsSpan(PageHeader.Bytes)));
        }
        set.Add(runs);
        return PageCheck.Whole;
    }

    /// <summary>Put <paramref name="run"/> at <paramref name="at"/>.</summary>
    public static void WriteRun(Span<byte> at, PageRun run)
    {
        BinaryPrimitives.WriteUInt32LittleEndian(at, run.First);
        BinaryPrimitives.WriteUInt32LittleEndian(at[4..], run.Pages);
    }

    /// <summary>The run at <paramref name="at"/>.</summary>
    public static PageRun ReadRun(ReadOnlySpan<byte> at) => new(BinaryPrimitives.ReadUInt32LittleEndian(at), BinaryPrimitives.ReadUInt32LittleEndian(at[4..]));
}
