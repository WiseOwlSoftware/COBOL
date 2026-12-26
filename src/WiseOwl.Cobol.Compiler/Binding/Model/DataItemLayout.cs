// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The sizes of one data item, as extension members of <see cref="DataItem"/>: the character positions, the bytes and the display text one
/// occurrence takes, and the least and the most a variable-length item can take. A group's size and every offset are
/// <see cref="RecordLayout"/>'s; this type owns the elementary rules under them.</summary>
public static class DataItemLayout
{
    extension(DataItem item)
    {
        /// <summary>⛔ THE MAXIMUM SIZE OF A VARIABLE-LENGTH COMPONENT (<c>CellComponents.IsComponent</c>), in the unit a
        /// layout counts it in — the ONE reader every layout asks (the cell group window, an element shape, a declared
        /// group's contiguous layout): a dynamic-capacity table's maximum capacity in occurrences
        /// (<see cref="OccursSpec.MaxCapacity"/>, §2023:8.5.1.9.1 GR2), a dynamic-length item's maximum size in characters
        /// (<see cref="DataItem.DynMaxSize"/>, §2023:8.5.1.10.1). Two copies of this choice, one per layout, are how the table arm came
        /// to read the OCCURS maximum a dynamic table does not have.</summary>
        public int VariableComponentMax => item.OccursSpec is { IsDynamic: true } dynamic ? dynamic.MaxCapacity : item.DynMaxSize;

        /// <summary>⛔ THE IMAGE UNIT OF AN ITEM'S DATA: how many image characters one of its character
        /// positions occupies in the image of the group that holds it - a variable-length group's current-extent image (what
        /// DISPLAY shows and LENGTH counts), its carrier components, a record image and a cell's component slots. One for an
        /// alphanumeric item (and group), <see cref="PicInfo.BytesPerPosition"/> (two, UTF-16BE, D-N1) for a national item and
        /// two for a GROUP-USAGE NATIONAL group: the image of a group IS its storage, so a national member contributes the
        /// bytes it occupies whether it is fixed or dynamic-length (CONFORMANCE.md A.1 items 57 and 63). The ONE reader of the
        /// unit: the group composer, the contiguous layout of a declared and of a cell-backed group, the dynamic-length
        /// structure (<see cref="RecordLayout.StructureOf"/>) and the space a table element is filled with all ask it.</summary>
        public int ImageUnit => item.Pic?.BytesPerPosition
            ?? PicInfo.BytesPerPositionOf(item.GroupUsage is GroupUsage.National ? Usage.National : Usage.Display);

        /// <summary>The maximum size of a variable-length component in the unit a cell's component SLOT holds it in:
        /// <see cref="extension(DataItem).VariableComponentMax"/> for a dynamic-capacity table (occurrences), and for a
        /// dynamic-length item its maximum size in IMAGE CHARACTERS (<see cref="DataItem.DynMaxSize"/> positions of
        /// <see cref="extension(DataItem).ImageUnit"/> each), because the slot of a national item holds its UTF-16BE image and a store into
        /// it truncates the image on the right at the item's maximum size (§2023:8.5.1.10.4). A layout of the same group divides it
        /// back by the unit (<c>CobolContiguousLayout.Of</c>, the one layout builder of a declared and of a cell-backed group).</summary>
        public int SlotMaxSize => item.OccursSpec is { IsDynamic: true } ? item.VariableComponentMax : item.DynMaxSize * item.ImageUnit;

        /// <summary>The character width of this item's image — meaningful for an <see cref="ImageCapability.extension(DataItem).IsCharacterImage"/> item. For a
        /// group it is the sum of each child's TOTAL image contribution, i.e. the child's per-occurrence image width × its
        /// fixed-OCCURS count (every OCCURS position is part of the group image, ISO §2023:14.9). A numeric-DISPLAY leaf's image
        /// is its digit count plus a separate-sign character when SIGN IS SEPARATE (ISO §2023:13.18.52); an over-punched sign
        /// occupies no extra position. (This is the per-occurrence width of THIS item; a parent multiplies by THIS item's
        /// own OCCURS count.)
        /// <para>⛔ A group's unit is its class's: an ALPHANUMERIC group counts a national position as the
        /// <c>NationalImage.BytesPerNational</c> storage characters it occupies, a <c>GROUP-USAGE NATIONAL</c> group counts
        /// national positions (§2023:13.18.29.4 GR2b). The rule — redefining children, the bit walk, the national unit — is
        /// written ONCE, in <see cref="RecordLayout.ImageWidth"/>; this member is that answer.</para></summary>
        public int ImageWidth => RecordLayout.ImageWidth(item);

        /// <summary>⛔ <b>ISO §2023:8.5.4's STEM, AS A STRUCTURE</b> — "A zero-length item is a data item or a literal
        /// whose minimum length is zero and whose length at runtime is zero." This is the FIRST half, the only half
        /// a description can answer; the second is a run-time test the emitter writes.
        /// <para>The clause then enumerates nine shapes, four of which are GROUPS — item 1 "a group data item
        /// containing only an occurs-depending table in which the number of occurrences is zero", item 2 "a group
        /// data item containing only a subordinate zero-length item", item 5 a zero-character-position
        /// variable-length record, item 7 "a variable-length group containing only dynamic-capacity tables each of
        /// whose current capacity is zero". They are not four cases: they are the ONE sum below reaching zero, which
        /// is why this is written as the recurrence and not as four predicates (CLAUDE.md rule 5 — the shape that
        /// makes the next case automatic). <c>ZeroLengthItemDriftTests</c> pins each of the enumerated shapes
        /// against it.</para>
        /// <para>It mirrors <see cref="extension(DataItem).ImageWidth"/> exactly — the same non-redefining children (§2023:13.18.44: a
        /// redefining child occupies no new storage), the same per-child occurrence multiplier — except that the
        /// multiplier is the MINIMUM occurrence count: integer-1 of an <c>OCCURS … DEPENDING</c> (§2023:13.18.38.3 SR16
        /// allows 0) and zero for a DYNAMIC-capacity table (§2023:8.5.1.9 — its current capacity starts at zero).</para></summary>
        public bool MinimumLengthIsZero =>
            // §2023:8.5.4 items 3 and 4 — an ANY LENGTH or DYNAMIC LENGTH item has no minimum length of its own
            // (§2023:8.5.1.10; §2023:13.18.2.4 GR1 makes an ANY LENGTH item the activating argument's length).
            item.IsDynamicLength || item.IsAnyLength
            || (item.IsElementary ? item.ElementaryImageWidth == 0
                : item.StorageChildren
                          .All(c => c.MinimumOccurrences == 0 || c.MinimumLengthIsZero));

        /// <summary>⛔ THE ONE "fewest occurrences this entry can have at run time" — integer-1 of a Format-2
        /// <c>OCCURS … DEPENDING ON</c> (ISO §2023:13.18.38.3 SR16 permits zero), the MINIMUM CAPACITY of a Format-4
        /// DYNAMIC-capacity table (§2023:13.18.38.4 GR16: "Integer-4 is the minimum capacity of the table. If integer-4
        /// is absent, a value of zero is assumed for it" — the binder stores it as <see cref="OccursSpec.Min"/>), and
        /// the fixed count otherwise. Read by <see cref="extension(DataItem).MinimumLengthIsZero"/> and by the §2023:13.18.43.4 GR8a
        /// minimum record size (<c>RecordLayout.MinRecordSize</c>): <see cref="extension(DataItem).ImageWidth"/> deliberately uses the
        /// MAXIMUM, because §2023:8.5.1.8 fixes the allocated physical capacity at compile time.</summary>
        internal int MinimumOccurrences =>
            item.OccursSpec is { DependingOperand: not null } or { IsDynamic: true } ? item.OccursSpec.Min
            : RecordLayout.Occurrences(item);

        /// <summary>True when this subtree contains a <c>USAGE BIT</c> leaf — the gate that sends a group's width
        /// through the §2023:8.5.1.6.3 bit walk (design D19) instead of the plain character sum. It is the
        /// PROOF that the change is inert for bit-free programs, not an optimization.</summary>
        public bool HasBitDescendant =>
            item.IsElementary ? BitLayout.IsBitLeaf(item) : item.Children.Any(c => c.HasBitDescendant);

        /// <summary>The character-image width of an elementary item (digit count + a separate-sign position when present
        /// for a signed numeric; otherwise the PICTURE's character length). A pure DECLARED-shape fact (reads only
        /// <see cref="DataItem.Pic"/>) — internal so <see cref="Model.RecordLayout"/>'s leaf arm is PHASE-FREE (P5 Step 8:
        /// callable at bind time, before <see cref="DataItem.Storage"/> exists; the Storage width was built FROM this value and
        /// identity #3 proved them equal corpus-wide).</summary>
        internal int ElementaryImageWidth
        {
            get
            {
                // A DYNAMIC LENGTH item has no fixed character-image width — it contributes no static positions to an
                // enclosing group (§2023:8.5.1.10; its current byte/char length is a runtime value, read via FUNCTION
                // LENGTH/BYTE-LENGTH). Zero keeps the fixed-layout math sound for the standalone-item case.
                if (item.IsDynamicLength) return 0;
                if (item.Pic is not { } pic) return 0;
                // D19 — a USAGE BIT leaf OCCUPIES ceil(n/8) character positions, not n. §2023:13.18.60.4 GR5 makes
                // its representation bits; §2023:8.1.2 leaves bits-per-character to the implementor and WiseOwl COBOL pins 8.
                // ⚠ This is its OCCUPANCY, deliberately NOT what FUNCTION LENGTH returns for it: §2023:15.50.4 RV1 gives an
                // elementary bit item its length in BOOLEAN positions (n). The two coincided while USAGE BIT was
                // stored char-per-bit, which is precisely how the defect stayed invisible — they are read from
                // different members now (IntrinsicBinder's r1 arm reads Pic.Length).
                if (pic is { Category: PicCategory.Boolean, Usage: Usage.Bit })
                    return BitLayout.Characters(pic.Length);
                if (pic.Category is PicCategory.Numeric)
                    // ⛔ ONE WIDTH (V59). An item with a byte form of its own occupies THOSE bytes in the image —
                    // BINARY 1-2-4-8-16, PACKED its BCD nibbles — never a byte per decimal digit. Before this, a
                    // PIC 9(4) COMP claimed 4 image positions while FUNCTION BYTE-LENGTH reported 2, and §2023:15.14.4
                    // GR1 (bytes) and §2023:15.50.4 RV3 (alphanumeric character positions) cannot disagree in a
                    // single-byte-character model. The zoned form's digit run IS its byte form, so it stays digits
                    // plus a SIGN SEPARATE position (§2023:13.18.52; a binary item never carries a separate sign).
                    return pic.ByteForm is NumericByteForm.Binary or NumericByteForm.Packed
                            or NumericByteForm.PackedNoSign or NumericByteForm.Ieee32 or NumericByteForm.Ieee64
                        ? pic.StorageWidth
                        : pic.ZonedWidth;
                return pic.Length;
            }
        }

        /// <summary>The number of CHARACTER positions this item's DISPLAY-STATEMENT / DEVICE text occupies — digits
        /// plus a SIGN SEPARATE position for a numeric item, else the PICTURE length. DISTINCT from
        /// <see cref="extension(DataItem).ImageWidth"/> for exactly the items V59 separated: a <c>PIC 9(4) COMP</c> occupies TWO bytes in
        /// a record and prints FOUR digits, because §2023:14.9.13 DISPLAY transfers the operand's VALUE (a numeric operand
        /// is treated as though moved to an alphanumeric item, §2023:14.9.25.4 GR6) while §2023:15.50.4 RV3 counts the
        /// character positions it OCCUPIES. Read by the text-facing surfaces only — ACCEPT's device window, DISPLAY's
        /// fit, and the Report Writer's print columns (§2023:13.18.14.4 GR9); every storage/record surface uses
        /// <see cref="extension(DataItem).ImageWidth"/>.</summary>
        public int DisplayTextWidth =>
            item.IsElementary && item.Pic is { } pic
                ? DisplayTextWidthOf(pic)
                : item.ImageWidth;   // a group prints its image (its leaves' storage): §2023:8.5.2.1 gives an
                                // alphanumeric group class and category alphanumeric and a usage of display, so its
                                // character positions ARE its leaves' stored representations

        /// <summary>The item's size in BYTES — the FUNCTION BYTE-LENGTH (§2023:15.14) authority (the D7 byte-vs-position
        /// distinction). A group sums each non-redefining child's byte contribution × its own fixed-OCCURS count
        /// (mirroring <see cref="extension(DataItem).ImageWidth"/>; a REDEFINING child overlays its target and adds no storage,
        /// §2023:13.18.44). Per-usage byte widths are IMPLEMENTOR-DEFINED (§2023:13.18.60.4 GR4/6/7/8/11/12; §2023:8.1.2 even makes
        /// bits-per-byte implementor-specified) — these are WiseOwl COBOL's PINNED, DOCUMENTED widths
        /// (INTRINSICS_DESIGN §BYTE-LENGTH): DISPLAY = 1 byte per character position; a boolean item of
        /// usage DISPLAY (implied by §2023:13.18.60.3 SR13(b) when no USAGE clause is written) = 1 byte per boolean
        /// position, per §2023:13.18.60.4 GR7's "alphanumeric coded character set"; a boolean item of **USAGE BIT** =
        /// <c>ceil(n / 8)</c>, because §2023:13.18.60.4 GR5 says bits SHALL be used and §2023:8.1.2 leaves bits-per-character to
        /// the implementor (WiseOwl COBOL pins 8) — design D19; NATIONAL = 2 bytes per position (UTF-16,
        /// D-N1/D-N3); BINARY/COMP-5/PACKED/BINARY-CHAR..DOUBLE =
        /// their <see cref="Model.PicInfo.StorageWidth"/>; COMP-1/FLOAT-SHORT = 4, COMP-2/FLOAT-LONG/-EXTENDED = 8
        /// (the .NET Single/Double carriers); INDEX / POINTER / PROGRAM-POINTER / FUNCTION-POINTER / OBJECT REFERENCE
        /// = 8 (the 64-bit managed carrier). WiseOwl COBOL has no SYNCHRONIZED physical padding, so a group carries no
        /// implicit-filler bytes (§2023:15.14.4 RV3 is satisfied vacuously).</summary>
        /// <remarks>The rule is <see cref="RecordLayout.ExactByteWidth"/>, the one size computation, in 64 bits, narrowed by
        /// <see cref="RecordLayout.ItemSize"/>: a no-THROUGH level-66 alias of a GROUP item is as wide as the group it
        /// renames (§2023:13.18.45.4 GR1), a bit-bearing subtree is LAID OUT, not summed (D19), and any other group sums its storage
        /// children's bytes times their occurrences.</remarks>
        public int ByteWidth => RecordLayout.ItemSize(RecordLayout.ExactByteWidth(item));

        /// <summary>An elementary item's byte width — the per-usage pinned widths documented on <see cref="extension(DataItem).ByteWidth"/>.</summary>
        internal int ElementaryByteWidth
        {
            get
            {
                if (item.Pic is not { } pic) return 0;
                return pic.Usage switch
                {
                    // One width authority: PicInfo.StorageWidth carries every pinned representation's width —
                    // radix-2/BCD (V59) and the IEEE interchange forms alike.
                    Usage.Binary or Usage.Computational or Usage.Comp5 or Usage.Packed or Usage.BinaryChar or Usage.BinaryShort
                        or Usage.BinaryLong or Usage.BinaryDouble
                        or Usage.Float or Usage.FloatShort or Usage.FloatBinary32
                        or Usage.Double or Usage.FloatLong or Usage.FloatExtended or Usage.FloatBinary64
                        or Usage.Index   // R40: the 8-byte occurrence-number image — one width authority
                        => pic.StorageWidth,
                    // The processor-dependent non-support formats (rejected at ParseUsage, COBOL1564) — their pinned
                    // ISO/IEC 60559 byte widths, so a BYTE-LENGTH fold under an already-errored compile is not off by 1x.
                    Usage.FloatBinary128 or Usage.FloatDecimal34 => 16,   // binary128 / decimal128 = 16 bytes
                    Usage.FloatDecimal16 => 8,                            // decimal64 = 8 bytes
                    Usage.Pointer or Usage.ProgramPointer or Usage.FunctionPointer
                        or Usage.ObjectReference or Usage.MessageTag => PointerByteWidth,   // DOC-A.1-212: the slot rule, 8
                    Usage.National => RecordLayout.ItemSize(RecordLayout.Product(pic.BytesPerPosition, item.ElementaryImageWidth)),   // UTF-16, D-N1/D-N3 — the ONE unit reader
                    _ => item.ElementaryImageWidth,                       // DISPLAY / BIT: 1 byte per character/boolean position
                };
            }
        }
    }

    /// <summary>The ELEMENTARY half of <see cref="extension(DataItem).DisplayTextWidth"/>, as a function of the PICTURE alone — so a
    /// caller holding a <see cref="PicInfo"/> with no item yet (the report-writer §2023:13.18.38.3 SR26 overlap test,
    /// which measures a repeating entry's width before the synthetic print item exists) asks the ONE rule rather
    /// than restating it.</summary>
    public static int DisplayTextWidthOf(PicInfo pic)
        => pic.Category is PicCategory.Numeric ? pic.ZonedWidth : pic.Length;

    /// <summary>The byte width this implementation gives every pointer-class and object-reference item — USAGE
    /// POINTER, PROGRAM-POINTER, FUNCTION-POINTER, OBJECT REFERENCE (§2023:13.18.60.4 GR23, GR24 and GR26 leave each
    /// pointer's "alignment, size, and representation" to the implementor) — and so the width of the unique pointer
    /// item an address-identifier creates
    /// (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1), which the LENGTH / BYTE-LENGTH folds read.</summary>
    internal const int PointerByteWidth = 8;
}
