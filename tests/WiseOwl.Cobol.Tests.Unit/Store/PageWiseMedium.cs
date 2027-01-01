// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>The byte-wise members of <see cref="IPageMedium"/> over its page-wise ones, for a test medium that keeps, counts or refuses pages: a stretch of the
/// log is the pages it lies in, read, changed and written back, and a run is its pages one by one.</summary>
internal static class PageWiseMedium
{
    public static void WriteRun(IPageMedium medium, uint first, IReadOnlyList<byte[]> pages)
    {
        for (int i = 0; i < pages.Count; i++) medium.Write(first + (uint)i, pages[i]);
    }

    public static void ReadAt(IPageMedium medium, long offset, Span<byte> destination)
    {
        var page = new byte[PageHeader.PageSize];
        while (destination.Length > 0)
        {
            int at = (int)(offset % PageHeader.PageSize), share = Math.Min(destination.Length, PageHeader.PageSize - at);
            medium.Read((uint)(offset / PageHeader.PageSize), page);
            page.AsSpan(at, share).CopyTo(destination);
            offset += share;
            destination = destination[share..];
        }
    }

    public static void WriteAt(IPageMedium medium, long offset, ReadOnlySpan<byte> source)
    {
        var page = new byte[PageHeader.PageSize];
        while (source.Length > 0)
        {
            int at = (int)(offset % PageHeader.PageSize), share = Math.Min(source.Length, PageHeader.PageSize - at);
            medium.Read((uint)(offset / PageHeader.PageSize), page);
            source[..share].CopyTo(page.AsSpan(at));
            medium.Write((uint)(offset / PageHeader.PageSize), page);
            offset += share;
            source = source[share..];
        }
    }
}
