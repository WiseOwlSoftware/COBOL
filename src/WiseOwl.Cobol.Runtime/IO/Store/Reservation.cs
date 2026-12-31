// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A statement's reservation: its pages, taken in order; what is left at the end is recorded, never lost.</summary>
internal sealed class Reservation(ReservedPage[] pages, ulong pageCount)
{
    private int _next;

    /// <summary>How many reserved pages have been taken.</summary>
    public int Position => _next;

    /// <summary>How many pages are reserved, the taken ones included.</summary>
    public int Count => pages.Length;

    /// <summary>The reserved page <paramref name="index"/>, in the order they are taken.</summary>
    public ReservedPage this[int index] => pages[index];

    /// <summary>The number a <see cref="PageOrigin.Beyond"/> entry carries: page 0 is a meta page, which no reservation
    /// ever lists, and the ledger never lists it either.</summary>
    public const uint BeyondPage = 0;

    /// <summary>Take the next reserved page into <paramref name="page"/>: false (taking nothing) when it is a
    /// <see cref="PageOrigin.Beyond"/> one, the retirement writes past the format's last page; a statement past its
    /// reservation is a caller defect.</summary>
    public bool TryTake(out uint page)
    {
        if (_next >= pages.Length) throw new InvalidOperationException("the statement wrote more pages than it reserved");
        var (number, origin) = pages[_next];
        page = number;
        if (origin == PageOrigin.Beyond) return false;
        _next++;
        return true;
    }

    /// <summary>The page count after the pages taken so far: one past the highest grown page used.</summary>
    public ulong GrownTo
    {
        get
        {
            ulong grown = pageCount;
            for (int i = 0; i < _next; i++)
                if (pages[i].Origin == PageOrigin.Growth) grown = Math.Max(grown, (ulong)pages[i].Page + 1);
            return grown;
        }
    }
}

/// <summary>A page of a <see cref="Reservation"/>, and where it comes from.</summary>
internal readonly record struct ReservedPage(uint Page, PageOrigin Origin);
