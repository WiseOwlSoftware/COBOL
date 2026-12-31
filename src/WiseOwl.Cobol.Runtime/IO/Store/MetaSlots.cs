// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The meta pages read together, and what they say: which one is the newest, and whether a store was ever made here.
/// <para>A meta is written when everything it leads to is durable, and into the slot of the older one, so the newest that verifies is whole and there is always one.</para></summary>
internal sealed class MetaSlots
{
    /// <summary>The pages that are read: the metas, and the third one a file of the older format has (<see cref="FormatSix"/>).</summary>
    public const int PagesRead = 3;

    private readonly byte[] _pages;

    private MetaSlots(byte[] pages, long length)
    {
        _pages = pages;
        Length = length;
        MetaPage? a = Readable(MetaPage.SlotA), b = Readable(MetaPage.SlotB);
        NewestSlot = a is null || b is not null && b.Generation > a.Generation ? MetaPage.SlotB : MetaPage.SlotA;
        Newest = NewestSlot == MetaPage.SlotA ? a : b;
    }

    /// <summary>The meta in <paramref name="slot"/>, or null. One whose log is not inside the file is no state of this file: an empty log would be read where the records were.</summary>
    private MetaPage? Readable(uint slot) =>
        MetaPage.Decode(Page(slot), slot) is { } meta && meta.Log.Segments.All(segment => segment.End <= (ulong)Length / PageHeader.PageSize) ? meta : null;

    /// <summary>What <paramref name="pages"/>, the first pages of a file of <paramref name="length"/> bytes, say.</summary>
    public static MetaSlots Of(byte[] pages, long length) => new(pages, length);

    /// <summary>The bytes of page <paramref name="slot"/>, one of the first <see cref="PagesRead"/>.</summary>
    public ReadOnlySpan<byte> Page(uint slot) => _pages.AsSpan((int)slot * PageHeader.PageSize, PageHeader.PageSize);

    /// <summary>How long the file is.</summary>
    public long Length { get; }

    /// <summary>The newest meta; null when neither slot has one.</summary>
    public MetaPage? Newest { get; }

    /// <summary>The slot of <see cref="Newest"/>.</summary>
    public uint NewestSlot { get; }

    /// <summary>The other slot, where the next meta goes.</summary>
    public uint OtherSlot => MetaPage.SlotA + MetaPage.SlotB - NewestSlot;

    /// <summary>The number of the newest meta, 0 when there is none: the next checkpoint's is above it.</summary>
    public ulong Highest => Newest?.Generation ?? 0;

    /// <summary>Whether a store was begun here and never durable, so that nothing in it was promised: a creation writes the first slot and does not wait, and a power failure
    /// can keep the length of the file and lose the page. No meta, and the slot the creation leaves zero is zero. A store
    /// grows by whole pages, so a file of another length is somebody else's.</summary>
    public bool WasNeverMade =>
        Length == 0 || Newest is null && Length >= MetaPage.MetaPages * PageHeader.PageSize && Length % PageHeader.PageSize == 0 && IsBlank(Page(MetaPage.SlotB))
            && (IsBlank(Page(MetaPage.SlotA)) || MetaPage.VersionOf(Page(MetaPage.SlotA)) == MetaPage.FormatVersion);

    /// <summary>What the store is, whatever version of the format it has; null when no meta says.</summary>
    public StoreKind? Kind => Newest?.Kind ?? FormatSix.KindOf(this);

    /// <summary>Whether one of the pages carries the magic of the paged format in a version this build reads.</summary>
    public bool IsPaged
    {
        get
        {
            for (uint slot = 0; slot < PagesRead; slot++)
                if (MetaPage.VersionOf(Page(slot)) is MetaPage.FormatVersion or FormatSix.Version) return true;
            return false;
        }
    }

    private static bool IsBlank(ReadOnlySpan<byte> page) => !page.ContainsAnyExcept((byte)0);
}
