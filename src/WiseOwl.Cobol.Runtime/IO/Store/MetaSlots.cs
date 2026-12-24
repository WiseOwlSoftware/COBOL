// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>⛔ THE THREE META PAGES READ TOGETHER, AND THE ONE DECISION OF WHICH STATE OF THE STORE THEY NAME
/// (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.6 R6 step 1). A slot that does not validate is null.
/// <para>⛔ AN INTERRUPTED WRITE LEAVES AT MOST ONE META PAGE UNREADABLE, because every protocol that writes two of them syncs
/// the first before it writes the second (R5: claim, sync, slot, sync, page 2; 2.2.1.16: a creation over a longer file the same).
/// So the three pages tell an interruption from damage:</para>
/// <list type="bullet">
/// <item><b>Page 2 descends from a promotion NEITHER slot names</b> (its base is above both generations). A promotion's slot is
/// acknowledged by a sync before any page 2 carries its generation as a base, so the slot was there and is lost: it was damaged.
/// The older slot is an OLDER STATE — the empty store, for a file loaded and closed once — and is never adopted. Page 2 is a whole
/// state of its own, on the lost base, so it STANDS IN for the slot (<see cref="Work"/>), its ledger and every fresh page verified as
/// a DESCENDANT's are; the next promotion writes the lost slot again. A slot whose write the medium lost, so that it validates with
/// its previous content, is lost the same way. The one other history that leaves such a page 2 is a refused creation whose undo restored
/// both slots and was refused page 2 (2.2.1.16): page 2 is then an empty store over two sound slots, and the slots are the file.</item>
/// <item><b>Page 2 is unreadable and work of a later statement is in the file.</b> Every page carries the generation that wrote it. A
/// promotion at P is followed by its retirement at P + 1, and every statement after it writes above that, so a page above the
/// committed slot's generation + 1 was written by a statement no promotion followed: records answered 00 were in the state page 2 named,
/// and it is lost. The slot is an older state and is not adopted ('30'). No interruption looks so: a process death leaves a page
/// written whole, and a power loss leaves page 2 an older whole page (a meta fits in one sector of the medium).</item>
/// <item><b>Two pages are unreadable.</b> A newer state may have been there and nothing says which: the store is damaged ('30'),
/// a file cut short included.</item>
/// <item><b>Both slots were never written and page 2 is an empty store</b>: the creation in a file of no bytes, which writes page 2 first
/// (<see cref="StoreOpening.Create"/>), was interrupted. The store is that empty one; no file cut short holds a page 2 after two blank slots.</item>
/// <item><b>Otherwise</b> the committed slot with the higher generation.</item>
/// </list></summary>
internal readonly record struct MetaSlots(MetaPage? A, MetaPage? B, MetaPage? Work, bool SlotsBlank)
{
    /// <summary>The three meta pages <paramref name="pages"/> holds.</summary>
    public static MetaSlots Of(byte[][] pages) => new(
        MetaPage.Decode(pages[MetaPage.SlotA], MetaPage.SlotA),
        MetaPage.Decode(pages[MetaPage.SlotB], MetaPage.SlotB),
        MetaPage.Decode(pages[MetaPage.WorkSlot], MetaPage.WorkSlot),
        IsBlank(pages[MetaPage.SlotA]) && IsBlank(pages[MetaPage.SlotB]));

    /// <summary>The state the store is opened from: a committed slot's meta, or page 2 standing in for a lost one
    /// (<paramref name="workStandsIn"/>). Null when no state can be named without risking an older one: the store is damaged, or
    /// is none. <paramref name="holdsWorkAbove"/> answers <see cref="HoldsWorkAbove"/> for the store's file; it reads the whole file, and is
    /// asked only when a meta page is unreadable.</summary>
    public MetaPage? Basis(Func<ulong, bool> holdsWorkAbove, out bool workStandsIn)
    {
        workStandsIn = false;
        if (MetaPage.Committed(A, B) is not { Meta: var committed })
        {
            workStandsIn = SlotsBlank && Work is { IsEmptyStore: true } created && !holdsWorkAbove(created.Generation);
            return workStandsIn ? Work : null;
        }
        if (Work is { } work && work.CommittedGeneration > committed.Generation && !(A is not null && B is not null && work.IsEmptyStore))
        {
            workStandsIn = true;
            return work;
        }
        if (Work is null && (A is null || B is null || holdsWorkAbove(committed.Generation + 1))) return null;
        return committed;
    }

    /// <summary>A read of page <paramref name="page"/> into <paramref name="into"/>, zeros past the end; false when the medium refused it.</summary>
    public delegate bool PageRead(uint page, Span<byte> into);

    /// <summary>Whether a file of <paramref name="length"/> bytes holds, past the meta pages, a page written above
    /// <paramref name="generation"/>, or one that cannot say: refused by the medium, or neither blank nor whole. A refusal never passes
    /// for a file without later work.</summary>
    public static bool HoldsWorkAbove(ulong generation, long length, PageRead read)
    {
        var page = new byte[PageHeader.PageSize];
        for (uint p = MetaPage.MetaPages; (long)p * PageHeader.PageSize < length; p++)
        {
            if (!read(p, page)) return true;
            if (IsBlank(page)) continue;
            if (!PageHeader.ChecksumHolds(page)) return true;
            var header = PageHeader.Decode(page);
            if (header.Self != p || header.Generation > generation) return true;
        }
        return false;
    }

    private static bool IsBlank(ReadOnlySpan<byte> page) => !page.ContainsAnyExcept((byte)0);
}
