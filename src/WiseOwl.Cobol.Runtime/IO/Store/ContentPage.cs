// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The content that a transaction is going to give the store (<see cref="PagedFile.New"/>), as the one page a checkpoint writes for it and as the value of the edit that began it. Its fields are
/// where a meta has those of the current content (<see cref="MetaPage.WriteContent"/>).</summary>
internal static class ContentPage
{
    /// <summary>The bytes of a page that says <paramref name="content"/>, without its header.</summary>
    public static byte[] Encode(ContentState content)
    {
        var page = new byte[PageHeader.PageSize];
        MetaPage.WriteContent(page, content);
        return page;
    }

    /// <summary>What <paramref name="page"/> says; null for a layout no build writes.</summary>
    public static ContentState? Decode(ReadOnlySpan<byte> page) => page.Length == PageHeader.PageSize ? MetaPage.ReadContent(page) : null;

    /// <summary>Give <paramref name="content"/> a page of <paramref name="checkpoint"/>.</summary>
    public static PagePointer Write(Checkpoint checkpoint, ContentState content) => checkpoint.Add(Encode(content), PageKind.Content, 0, 0, 0);

    /// <summary>The content the page at <paramref name="pointer"/> says; null when the page cannot be read.</summary>
    public static ContentState? Read(PageIo io, PagePointer pointer)
    {
        var page = new byte[PageHeader.PageSize];
        return io.ReadAround(pointer, page) == PageCheck.Whole && PageHeader.Decode(page).Kind == PageKind.Content ? Decode(page) : null;
    }
}
