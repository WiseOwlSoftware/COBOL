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
/// <item><b>One slot alone validates.</b> Two pages are unreadable: a newer state may have been there and nothing says which, so
/// the store is damaged ('30') — except where the lone slot is the EMPTY store and no page past the meta pages is a store page:
/// the creation that wrote it was interrupted and there is nothing else to lose.</item>
/// <item><b>Otherwise</b> the committed slot with the higher generation.</item>
/// </list></summary>
internal readonly record struct MetaSlots(MetaPage? A, MetaPage? B, MetaPage? Work)
{
    /// <summary>The three meta pages <paramref name="pages"/> holds.</summary>
    public static MetaSlots Of(byte[][] pages) => new(
        MetaPage.Decode(pages[MetaPage.SlotA], MetaPage.SlotA),
        MetaPage.Decode(pages[MetaPage.SlotB], MetaPage.SlotB),
        MetaPage.Decode(pages[MetaPage.WorkSlot], MetaPage.WorkSlot));

    /// <summary>The state the store is opened from: a committed slot's meta, or page 2 standing in for a lost one
    /// (<paramref name="workStandsIn"/>). Null when no state can be named without risking an older one: the store is damaged, or
    /// is none. <paramref name="holdsStorePages"/> answers whether a page past the meta pages is a store page
    /// (<see cref="IsStorePage"/>) and is asked only of a lone empty slot.</summary>
    public MetaPage? Basis(Func<bool> holdsStorePages, out bool workStandsIn)
    {
        workStandsIn = false;
        if (MetaPage.Committed(A, B) is not { Meta: var committed }) return null;
        if (Work is { } work && work.CommittedGeneration > committed.Generation && !(A is not null && B is not null && work.IsEmptyStore))
        {
            workStandsIn = true;
            return work;
        }
        if (Work is null && (A is null || B is null) && (!committed.IsEmptyStore || holdsStorePages())) return null;
        return committed;
    }

    /// <summary>Whether <paramref name="page"/>, read at page number <paramref name="self"/>, is a page a store wrote: its
    /// checksum holds and it names itself.</summary>
    public static bool IsStorePage(ReadOnlySpan<byte> page, uint self) =>
        PageHeader.ChecksumHolds(page) && PageHeader.Decode(page) is { Kind: PageKind.Meta or PageKind.Internal or PageKind.Leaf or PageKind.Overflow or PageKind.Free } header
        && header.Self == self;
}
