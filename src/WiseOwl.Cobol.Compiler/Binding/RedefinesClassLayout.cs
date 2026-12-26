// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The layout of a REDEFINES class (ISO §2023:13.18.44): the offset of each overlaid item in the class's shared image, in character positions or
/// in bits, and which classes keep a byte window beside their native fields.
/// </summary>
internal static class RedefinesClassLayout
{
    /// <summary>Assign each item in a redefines class its window offset within the class image and its class link; a
    /// top-level member starts at <paramref name="off"/> (0), a subordinate accumulates by preceding-sibling FULL
    /// extents (per-occurrence image width × OCCURS count — every occurrence is part of the layout). A subordinate
    /// that itself REDEFINES a prior sibling takes the TARGET's offset (redefinition begins at the redefined item's
    /// first position, ISO §2023:13.18.44.4 GR1) and contributes NO width of its own. Every subordinate of a class member
    /// is itself a view (its stored field is suppressed — SR9).</summary>
    internal static void AssignClassOffsets(DataItem item, int off, RedefinesClass cls) =>
        AssignClassBitOffsets(item, off * BitLayout.BitsPerCharacter, cls);

    /// <summary>The walk proper, carrying the offset in BITS — the unit §2023:13.18.44.4 GR1 states the storage
    /// association in ("starts at the first BIT … an area sufficient to contain the number of BITS required").
    /// <para>⛔ <b>IT RUNS NO CURSOR OF ITS OWN.</b> Every child's place is the group's ABSOLUTE offset plus
    /// <see cref="BitLayout.ChildStarts"/> — THE one §2023:8.5.1.6.3 walk, whose cursor is RELATIVE to the group (the
    /// extent of a member is <c>BitLayout.RunBits</c> inside it: a bit leaf's declared boolean positions, an
    /// elementary item's <c>ElementaryByteWidth × 8</c> — where the NATIONAL two-bytes-per-position lives — and a group's cursor extent, each times its OCCURS). A cursor of its own
    /// seeded with the ABSOLUTE bit offset and rounded THAT up to a byte before the first child would place the first member
    /// of a bit group sitting at bit 1 of a shared byte at bit 8 (a store through
    /// `05 P1 PIC 1 USAGE BIT` under `05 S3 GROUP-USAGE BIT` after `05 F3 PIC 1 USAGE BIT` would be lost in a REDEFINES
    /// view): §2023:8.5.1.6.3 puts "the start of a group item and … the first item within that group, when the first
    /// item is a bit data item, … at the same bit position in storage". A subtree with no <c>USAGE BIT</c> leaf
    /// needs no special case: every item there is a whole number of bytes, so the round-up is the identity.</para></summary>
    private static void AssignClassBitOffsets(DataItem item, int bitOff, RedefinesClass cls)
    {
        item.ClassBitOffset = bitOff;
        item.ClassOffset = bitOff / BitLayout.BitsPerCharacter;
        item.Class = cls;
        if (item.Children.Count == 0) return;
        var starts = BitLayout.ChildStarts(item);
        for (int i = 0; i < starts.Length; i++)
        {
            var c = item.Children[i];
            c.IsCanonical = false;
            // -1 is "a REDEFINES name with no sibling target"; an unresolved redefiner is demoted to an ordinary
            // entry (RedefinesTargetName = null, COBOL1654), so no live child can carry it here.
            if (starts[i] < 0)
                throw new InvalidOperationException(
                    $"'{c.DisplayName}' REDEFINES '{c.RedefinesTargetDisplayName}', which is not a sibling in its group");
            AssignClassBitOffsets(c, bitOff + starts[i], cls);
        }
    }

    /// <summary>⛔ THE ONE BYTE-WINDOW CARRIAGE GATE — the single answer to "may this LEAF ride a shared
    /// byte-window storage area?", returning null when it may and the residue clause naming why not when it
    /// may not. Both surfaces that ask the question ask it here: <see cref="ClassifyRedefinesClassesPass.ComputeTier"/> (a REDEFINES class
    /// over one string canonical, §2023:13.18.44.4 GR1 — "Storage association for the subject of the entry starts
    /// at the first bit of the data item referenced by data-name-2 and continues over an area sufficient to
    /// contain the number of bits required") and <c>ForceStringCanonical</c> (the EXTERNAL run-unit cell, the
    /// ADDRESS-OF-taken per-instance cell, and the BASED pointer-deref bridge whose area ALLOCATE obtains,
    /// §2023:14.9.3.4 GR3 — "the amount of storage to be allocated is the number of bytes required to hold an item
    /// as described by data-name-1").
    /// <para>⛔ IT IS ONE PREDICATE BECAUSE TWO WOULD DRIFT. A DENY-list in ComputeTier and an
    /// ALLOW-list in the cell forcer's local <c>CellCapable</c> would diverge, the repo's two-arm dispatch shape. The
    /// consequence would be rejects-legal-source: `01 R BASED. 05 B PIC 1(8) USAGE BIT.` drawing COBOL1695 at bind
    /// while the byte-identical REDEFINES spelling compiled and ran, even though §2023:13.18.5.3 SR1/SR2 restrict a
    /// BASED subject to exactly "shall not be of class object" and "shall not be a dynamic-length elementary
    /// item or a variable-length group" and §2023:14.9.3.3 SR1 asks only for the BASED clause — no rule anywhere
    /// conditions BASED, EXTERNAL or ADDRESS OF on a subordinate's USAGE. Two smaller divergences have the same
    /// shape: a Pic-less leaf and a NATIONAL-usage numeric would be denied by the
    /// cell and admitted by REDEFINES.</para>
    /// <para>The ALLOW-list direction is deliberate and must stay: a category added to the model with no
    /// pinned byte image has to be DENIED by default, never silently laid out as a zero-width alias.
    /// <c>ByteWindowResidueDriftTests</c> pins that both callers route through here.</para>
    /// <para>⛔ THE THIRD CALLER IS <see cref="GateFileRecordByteSurfacePass.Run"/> — the FD/SD record gate. It screens with this predicate, with no
    /// message or hand-written population of its own; national RIDES (the record codec lays a national position
    /// out as its two UTF-16BE bytes), and a pointer leaf in a file record, which is not image-capable (every WRITE and
    /// READ of it would be the Tier-C runtime loud), draws a bind diagnostic that names the
    /// leaf. Three callers, ONE predicate.</para></summary>
    internal static string? ByteWindowResidueOf(DataItem leaf)
    {
        // ⛔ A POINTER-CLASS LEAF RIDES — the pointer third of this gate. Its
        // value is a managed reference and has no byte image, so it does not ride the BYTES: it rides the SAME
        // storage area's MANAGED SLOTS, keyed by the very byte offset its reserved bytes occupy
        // (Place.SlotWindow → StorageCell.SlotAt / CobolPtr.SlotRead). The area's byte quantity is unchanged —
        // §2023:14.9.3.4 GR3's "the amount of storage to be allocated is the number of bytes required to hold an
        // item as described by data-name-1" is satisfied by the item's own 8-byte managed-carrier width — and
        // GR9's "data items of class object or class pointer in the allocated storage are initialized to null"
        // holds by construction, since an unwritten slot reads null.
        // ⚠ THE CARRIER IS A SECOND, DIFFERENT QUESTION, and it is NOT asked here: the slots live on a
        // StorageCell, which the three CELL surfaces have and a REDEFINES class's stored character area does
        // not. ComputeTier asks it, once, and §2023:13.18.44.3 SR12/SR14 plus §2023:13.18.60.3 SR14 make its refusal
        // unreachable on conforming source (see Place.SlotWindow.CarriedBySlot for the three-rule derivation).
        // A USAGE FUNCTION-POINTER entry is staged at declaration (the P13 band) and never gains a PicInfo;
        // an elementary item with no bound representation has no image to window.
        if (leaf.Pic is not { } p)
            return $"a leaf with no bound representation ('{leaf.DisplayName}' — the staged "
                + "USAGE band; ISO §2023:13.18.60)";
        // ⛔ NATIONAL RIDES, IN BOTH ITS SPELLINGS — asked
        // through THE ONE national-window test rather than re-listing the population here. A national position
        // occupies TWO bytes of the byte-addressed area (§2023:13.18.60.4 GR8 leaves the size to the implementor —
        // "National characters shall be represented in the storage of the computer as characters of a uniform
        // size equal to or a multiple of the size of characters in the computer's alphanumeric character set" —
        // and D-N1 pins two), and that is now the window's own geometry: the class walk advances by the
        // member's STORAGE extent (BitLayout.RunBits → WidthBits → ElementaryByteWidth, already 2n for
        // national), the class width is the members' maximum ByteWidth, and Place.NationalWindow transcodes the
        // pair through NationalImage.ReadWindow/NatWriteWindow — the same UTF-16BE serialization CONVERT's
        // raw-storage channel and FUNCTION BYTE-LENGTH already answer with.
        // ⛔ ONE PREDICATE, because the gate and the geometry must not be able to disagree about WHICH leaves
        // are national. The two spellings are the CATEGORY (PIC N / USAGE NATIONAL) and the national-form
        // NUMERIC (PIC 9 USAGE NATIONAL, §2023:13.18.60.3 SR12 — staged loud earlier at COBOL0899, so this arm is
        // the derived storage answer for the day that stage lifts rather than an observable one today).
        if (NationalWindow.PositionsOf(leaf) is not null) return null;
        // ⛔ THE POINTER FAMILY RIDES THE SLOTS — asked through THE ONE population test, never re-listed here,
        // for the same reason the national arm above is: the gate and the geometry that carries
        // it must not be able to disagree about WHICH leaves are which.
        if (SlotWindow.CarriedBySlot(leaf)) return null;
        return p.Category switch
        {
            // One byte per character position (the documented item-209 serialization); an edited image is
            // its own characters.
            PicCategory.Alphanumeric or PicCategory.NumericEdited => null,
            // ⛔ BOOLEAN RIDES, IN BOTH ITS REPRESENTATIONS. A DISPLAY boolean is one
            // '0'/'1' character per position and byte==char holds (D-B1). A USAGE BIT run is a SUB-BYTE
            // packing, and that packing is already laid out and windowed: §2023:13.18.60.4 GR5 ("The USAGE BIT
            // clause specifies that bits shall be used to represent a boolean data item"), §2023:8.5.1.6.3's
            // cursor ("an elementary bit data item immediately following an elementary bit data item or bit
            // group item of the same level" takes the next bit position, everything else the first bit of
            // the first available byte) and §2023:13.18.29.4 GR1c ("Data items contained within a bit group are
            // allocated in storage in accordance with the rules specified in 8.5.1.6.3") are walked by
            // BitLayout.ChildStarts — the SAME walk this predicate's two callers share — and the
            // resulting window is read/written by CobolBits.ReadWindow/WriteWindow over the class backing
            // (D19 for the layout and the window). DataItem.ImageWidth is already the
            // ceil(bits/8) byte extent, so the area a cell allocates for such a record is GR3's byte
            // quantity by construction.
            PicCategory.Boolean => null,
            // Every NUMERIC usage carries a pinned byte form —
            // THE ONE image predicate, never a hand-rolled usage union.
            PicCategory.Numeric when p.HasImageByteForm => null,
            _ => $"a leaf of category {ItemCategory.CategoryName(p)} and usage {UsageFamilies.UsageWord(p.Usage)} with no pinned byte image "
                + "(ISO §2023:13.18.60.4 — no representation this model can lay out in a byte window)",
        };
    }
}
