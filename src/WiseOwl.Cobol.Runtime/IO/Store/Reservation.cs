// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A statement's RESERVATION (R2): its pages, taken in order; what is left at the end is recorded, never lost.</summary>
internal sealed class Reservation(List<(uint Page, PageOrigin Origin)> pages, ulong pageCount)
{
    private int _next;

    /// <summary>How many reserved pages have been taken.</summary>
    public int Position => _next;

    /// <summary>The number a <see cref="PageOrigin.Beyond"/> entry carries: page 0 is a meta page, which no reservation
    /// ever lists, and the ledger never lists it either.</summary>
    public const uint BeyondPage = 0;

    /// <summary>Take the next reserved page into <paramref name="page"/>: false (taking nothing) when it is a
    /// <see cref="PageOrigin.Beyond"/> one — the retirement writes past the format's last page; a statement past its
    /// reservation is a caller defect.</summary>
    public bool TryTake(out uint page)
    {
        if (_next >= pages.Count) throw new InvalidOperationException("the statement wrote more pages than it reserved");
        var (number, origin) = pages[_next];
        page = number;
        if (origin == PageOrigin.Beyond) return false;
        _next++;
        return true;
    }

    /// <summary>The pages not taken yet, in the order they will be taken.</summary>
    public List<(uint Page, PageOrigin Origin)> Remaining() => pages.GetRange(_next, pages.Count - _next);

    /// <summary>The page count after the pages taken so far: one past the highest grown page used.</summary>
    public ulong GrownTo => pages.Take(_next).Where(p => p.Origin == PageOrigin.Growth)
        .Select(p => (ulong)p.Page + 1).DefaultIfEmpty(pageCount).Max();
}
