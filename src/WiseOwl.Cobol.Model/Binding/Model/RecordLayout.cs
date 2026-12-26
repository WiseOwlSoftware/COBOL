// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The three measures the limit on one data item is decided over (<see cref="RecordLayout.ExceedsSizeLimit"/>): its image in
/// character positions, its storage extent in bytes with every overlay, and the elementary items it holds.</summary>
internal readonly record struct ItemMeasures(long Image, long Extent, long Elementary);

/// <summary>
/// The ONE physical offset/width authority over a record tree (rearchitecture PHASE 05; DESIGN-data-model §2.6).
/// PHASE-FREE since P5 Step 8: leaf widths come from the DECLARED shape (<c>DataItem.ElementaryImageWidth</c>, a
/// pure Pic fact proven equal to the <see cref="StorageForm"/> width by the Step-2 corpus identity #3), so every
/// member here is callable at bind time AND emit time. Consolidates the formerly-duplicated geometry
/// (prove-then-delete: the Step-4/8 corpus asserts + the Sort/Keyed goldens gate each fold before Step 9 deletes
/// the copies): <c>DataItem.ImageWidth</c>'s recursion, <c>OdoModel.PhysicalWidth</c> (the ODO/GR8 physical
/// extent), the Sort geometry (<c>SortPhysicalWidth</c>/<c>SortOffsetInRecord</c>/<c>SortPlainOffset</c>), and the
/// Keyed geometry (<c>KeyedAreaOffset</c>/<c>KeyedKeyIndex</c> + the emitter's <c>KeyedImageOffset</c> twin).
/// <para><b>The Step-8 basis unification (a REAL fix, gated by the failing-first <c>KeyedOffsetSpecTests</c>):</b>
/// the legacy Keyed copies advanced by the redefined item's OWN <see cref="ImageWidth"/>, so a key sitting AFTER a
/// REDEFINES whose redefiner is WIDER than its target got a byte offset that disagreed with the emitted record
/// codec's physical layout — the runtime extracted the WRONG bytes and a same-byte-position operand from a sibling
/// record description failed to match its key. <see cref="OffsetOf"/> sits on the codec-correct
/// <see cref="PhysicalWidth"/> basis (ISO §2023:12.4.5.12.4 GR4 — "the identical BYTE POSITIONS ... in any one record
/// description entry are implicitly referenced as keys for all other record description entries";
/// §2023:14.9.41.3 SR6b — leftmost character position correspondence).</para>
/// </summary>
internal static class RecordLayout
{
    /// <summary>⛔ THE ONE WIDTH RULE of an item's character image — <c>DataItem.ImageWidth</c> IS this (the rule was
    /// written twice, as a mirror the StorageFormPass identity audit compared, and both copies
    /// counted a national leaf ONCE inside an alphanumeric group). Per THIS item's occurrence (a parent multiplies
    /// by this item's own OCCURS count): a leaf's declared image width (digits + separate-sign, or PIC length,
    /// national in POSITIONS); a group's sum over its NON-redefining children of (child contribution × the child's
    /// own fixed-OCCURS count) — every OCCURS position is part of the group image (ISO §2023:14.9), and a REDEFINING
    /// child overlays its target and adds no storage (§2023:13.18.44).
    /// <para>⛔ THE UNIT OF A GROUP'S WIDTH IS ITS OWN CLASS'S. A <c>GROUP-USAGE NATIONAL</c> group is as-if
    /// <c>PICTURE N(m)</c> (§2023:13.18.29.4 GR2b), so its m is NATIONAL POSITIONS and every item beneath it is counted
    /// in them. Any other group is an alphanumeric group (§2023:8.5.2.1: "an alphanumeric group item has class and
    /// category alphanumeric"), moved "exactly as if it were an alphanumeric to alphanumeric elementary move"
    /// (§2023:14.9.25.4 GR4) — a string of STORAGE characters, in which a national position occupies
    /// <c>NationalImage.BytesPerNational</c> of them (§2023:13.18.60.4 GR8, pinned by D-N1). Counting the national leaf once
    /// there would make a group MOVE copy fewer characters than the sending group's image holds, so the trailing
    /// members would be lost (<c>MOVE G5 TO G6</c> would leave <c>B</c> as spaces). Every consumer of a group's
    /// character-image width — MOVE, the receiving store, the boundary windows, ref-mod positions, LENGTH folds,
    /// the Tier-B strides — reads this one answer, so none restates the unit.</para>
    /// <para>The answer is <see cref="ExactImageWidth"/> through <see cref="ItemSize"/>: see the size section below.</para></summary>
    public static int ImageWidth(DataItem item) => ItemSize(ExactImageWidth(item));

    // ── ⛔ THE ONE COMPUTATION OF AN ITEM'S SIZE ─────────────────────────────────────
    //
    // Every size the compiler takes of a data item — its image, its bytes, its storage extent with every overlay, an OCCURS
    // product, a group sum, a REDEFINES comparison, an offset, a record length — is computed HERE, in 64 bits, saturating at
    // long.MaxValue, and an ITEM'S OWN size is narrowed to int by ONE function, ItemSize, which throws an internal compiler error
    // for a value no admitted item can have; a size at a hypothetical count stays long (or goes through SaturatedBound). The limit (MaxCharacterPositions / MaxStorageBytes, D-ITEM-SIZE) is decided by ONE function,
    // ExceedsSizeLimit, in CheckStorageLimitsPass, which runs before any pass that narrows a group's size and stops the
    // compile when it refuses an item (DataDivisionRefused). An int product would wrap: 05 E PIC X(1000) OCCURS 2000000000
    // is 2,000,000,000,000 positions, read as -1,454,759,936, and an over-limit group with a REDEFINES over it would crash the
    // compiler with OverflowException out of a checked Sum. SizeArithmeticDriftTests holds the arithmetic to this file.

    /// <summary>⚠ THE IMPLEMENTOR-DEFINED MAXIMUM number of character positions in ONE DATA ITEM, elementary or group (docs/conformance
    /// determination D-ITEM-SIZE). No edition sets one: §2023:13.18.40.3 SR4 bounds only the WRITTEN character-string, SR14 bounds only
    /// a numeric or fixed-point numeric-edited item's DIGIT positions (1 through 31), an OCCURS integer bounds only its own count, and
    /// Annex A.1 carries no maximum-item-size item, so neither an alphanumeric, alphabetic, national or boolean string nor a group is
    /// bounded by the standard. 2^27 is the largest power of two whose UTF-16 image — two bytes per character position, for
    /// alphanumeric and national alike — stays inside .NET's single-object ceiling, and an item's image is one such string (an
    /// elementary item's value, a group's <c>AsImage</c>). Two screens ask it, each where its size is first known: the PICTURE
    /// expansion of an elementary item (COBOL2148) and the size of a group (COBOL7641, <see
    /// cref="ExceedsSizeLimit"/>).</summary>
    internal const int MaxCharacterPositions = 1 << 27;

    /// <summary>The most bytes one data item's storage occupies, every item that redefines within it included: as many as it may
    /// hold character positions, so that every BIT offset in it (eight to a byte, §2023:8.1.2 as WiseOwl COBOL pins it) is an
    /// <see cref="int"/>. Part of the same limit (D-ITEM-SIZE); a national item of more than 2^26 positions (two bytes each, D-N1)
    /// meets it before its image does.</summary>
    internal const long MaxStorageBytes = MaxCharacterPositions;

    /// <summary>The largest measure an item within the limit has, so the largest value <see cref="ItemSize"/> accepts: its storage in
    /// bits, eight times <see cref="MaxStorageBytes"/> — above every other measure (its image at most
    /// <see cref="MaxCharacterPositions"/>, its bytes and codec span at most <see cref="MaxStorageBytes"/>, an offset less, the
    /// characters of standard data format at most 2.25 per byte, its boolean positions at most its bits).</summary>
    internal const long MaxMeasure = 8L * MaxStorageBytes;

    /// <summary>⛔ THE ONE NARROWING OF AN ITEM'S OWN SIZE to <see cref="int"/>: a measure of a data item the limit has proved in range
    /// (<see cref="ExceedsSizeLimit"/>) — its image, bytes, storage, an offset or occurrence inside it, a count of its real
    /// occurrences — which is at most <see cref="MaxMeasure"/>; any other value means a pass measured an item the limit refused, or
    /// one it has not screened yet, and that is an internal compiler error, never a wrapped or clamped size.
    /// <para>⛔ A computation over a HYPOTHETICAL count — a search for the largest count a record length admits, a maximum, a bound — is
    /// NOT an item's size and never asks this: it stays in 64 bits (<see cref="BitLayout.TableBitsAtCount"/>, <see cref="Product"/>,
    /// <see cref="Plus"/>) and, if the run time needs an int, goes through <see cref="SaturatedBound"/> (
    /// <c>ReadEmitter.OdoRecordExceedsMaximum</c>'s search reached it and a legal 2023 program crashed the compiler).</para></summary>
    public static int ItemSize(long measure) =>
        measure is >= 0 and <= MaxMeasure ? (int)measure
        : throw new InvalidOperationException(
            $"internal compiler error: a data item size of {measure} reached the narrowing to int; only an item within the "
            + $"{MaxCharacterPositions:N0}-position limit may be narrowed (RecordLayout.ItemSize, kb/Work PB5695)");

    /// <summary>⛔ THE ONE CONVERSION OF A RUN-TIME BOUND that is not a data item's size — a dynamic-length item's maximum (Annex A.1 item
    /// 62 allows 1,073,741,791 characters) summed into a record's maximum length, a dynamic-capacity table's expected capacity — to
    /// the int the run time takes: saturated at <see cref="int.MaxValue"/>, the documented ceiling of those bounds.</summary>
    public static int SaturatedBound(long bound) => (int)Math.Clamp(bound, int.MinValue, int.MaxValue);

    /// <summary>The occurrences of one entry: its OCCURS count (an OCCURS DEPENDING table's maximum, §2023:8.5.1.8), one for an entry
    /// with no OCCURS clause and for a dynamic-capacity table (its occurrences are not part of the fixed layout).</summary>
    public static int Occurrences(DataItem item) => item.Occurs ?? 1;

    /// <summary>The OCCURS count an entry declares, zero for an entry with no OCCURS clause (the count a field record carries
    /// when it must tell a table from a single item).</summary>
    public static int DeclaredOccurrences(DataItem item) => item.Occurs ?? 0;

    /// <summary>⛔ AN OFFSET ADVANCED PAST A FIELD: <paramref name="offset"/> plus <paramref name="by"/>, in 64 bits and narrowed as the
    /// position inside an item within the limit that it is (the walks that lay a group's fields out one after another).</summary>
    public static int Advance(long offset, long by) => ItemSize(Plus(offset, by));

    /// <summary>⛔ THE OFFSET OF AN OCCURRENCE: <paramref name="origin"/> plus <paramref name="zeroBasedIndex"/> strides of
    /// <paramref name="stride"/>, in 64 bits and narrowed as the item position it is (the occurrence is one of the table's own, so
    /// the offset lies inside an item within the limit).</summary>
    public static int OccurrenceAt(long origin, long zeroBasedIndex, long stride) => ItemSize(Plus(origin, Product(zeroBasedIndex, stride)));

    /// <summary>⛔ THE OCCURS PRODUCT: <paramref name="perOccurrence"/> for each of <paramref name="item"/>'s
    /// <see cref="Occurrences"/>, in 64 bits.</summary>
    public static long Times(long perOccurrence, DataItem item) => Product(perOccurrence, Occurrences(item));

    /// <summary>A product of two sizes or counts, saturating at <see cref="long.MaxValue"/>.</summary>
    public static long Product(long a, long b) => TableValuePlan.SaturatingMultiply(a, b);

    /// <summary>A sum of two sizes, saturating at <see cref="long.MaxValue"/>.</summary>
    public static long Plus(long a, long b) => TableValuePlan.SaturatingAdd(a, b);

    /// <summary>⛔ THE GROUP SUM: <paramref name="perOccurrence"/> of each of <paramref name="group"/>'s storage children (not one that
    /// REDEFINES, which overlays its target and adds no storage, §2023:13.18.44) times its occurrences.</summary>
    public static long OverStorageChildren(DataItem group, Func<DataItem, long> perOccurrence)
    {
        long sum = 0;
        foreach (var c in group.StorageChildren) sum = Plus(sum, Times(perOccurrence(c), c));
        return sum;
    }

    /// <summary>⛔ THE ONE DECIDER of "this data item is larger than this implementation's limit" (D-ITEM-SIZE): its
    /// <see cref="ItemMeasures"/>. An item is within the limit when its image is at most <see cref="MaxCharacterPositions"/>
    /// characters, its storage extent at most <see cref="MaxStorageBytes"/> bytes and it holds at most
    /// <see cref="MaxCharacterPositions"/> elementary items (a table of dynamic-length items occupies no fixed positions, but each
    /// of its occurrences is a string the program allocates).</summary>
    public static bool ExceedsSizeLimit(DataItem item, out ItemMeasures measures)
    {
        measures = new ItemMeasures(ExactImageWidth(item), ExactExtent(item), ElementaryOccurrences(item));
        return measures.Image > MaxCharacterPositions || measures.Extent > MaxStorageBytes || measures.Elementary > MaxCharacterPositions;
    }

    /// <summary><see cref="ImageWidth"/>'s rule, in 64 bits.</summary>
    public static long ExactImageWidth(DataItem item) =>
        item.IsElementary ? item.ElementaryImageWidth
        // A bit-bearing subtree is laid out by the ONE §2023:8.5.1.6.3 walk, never summed.
        : item.HasBitDescendant ? BitLayout.Characters(BitLayout.ExactExtentBits(item))
        : OverStorageChildren(item, c => ImageContribution(item, c));

    /// <summary><c>DataItem.ByteWidth</c>'s rule, in 64 bits: the item's size in BYTES, the FUNCTION BYTE-LENGTH (§2023:15.14)
    /// authority — a leaf's pinned per-usage width (<c>DataItem.ElementaryByteWidth</c>), a no-THROUGH level-66 alias of a group the
    /// group it renames (§2023:13.18.45.4 GR1), a bit-bearing group its §2023:8.5.1.6.3 characters, any other group the sum of its
    /// storage children's bytes times their occurrences.</summary>
    public static long ExactByteWidth(DataItem item) =>
        item.IsElementary ? item.ElementaryByteWidth
        : item.Renames is { IsAlias: true, From: { } renamed } ? ExactByteWidth(renamed)
        : item.HasBitDescendant ? BitLayout.Characters(BitLayout.ExactExtentBits(item))
        : OverStorageChildren(item, ExactByteWidth);

    /// <summary>The bytes every occurrence of <paramref name="item"/> occupies: <see cref="OccupiedBits"/>, rounded up to the byte it
    /// ends in. The size a REDEFINES class is allocated by and a RENAMES window measured by (§2023:13.18.44.4 GR1). Never the
    /// occurrence's <c>ByteWidth</c> times the occurrences for a bit item: two occurrences of <c>PIC 1(4) USAGE BIT</c> are one
    /// byte, not two.</summary>
    public static int OccupiedBytes(DataItem item) => ItemSize(BitLayout.Characters(OccupiedBits(item)));

    /// <summary>⛔ THE ONE STORAGE EXTENT OF AN ITEM WITH ITS OCCURRENCES, in bits, the unit §2023:13.18.44.4 GR1 states the storage association
    /// in ("the number of bits required"): a bit item's occurrences follow one another at the next bit position (§2023:8.5.1.6.3;
    /// <see cref="BitLayout.RunBits"/>), any other item's at its bytes.</summary>
    public static long OccupiedBits(DataItem item) =>
        BitLayout.IsBitItem(item) ? BitLayout.RunBits(item)
        : Product(Times(ExactByteWidth(item), item), BitLayout.BitsPerCharacter);

    /// <summary>The bytes <paramref name="item"/>'s storage spans with every item that redefines within it: a leaf its bytes, a
    /// group the sum over its storage children of the larger of the child's own occupied storage and that of each sibling that
    /// redefines it (§2023:13.18.44.4 GR1: the area is the larger of the two). The codec span (<see cref="PhysicalWidth"/>) never
    /// exceeds it, so an item within <see cref="MaxStorageBytes"/> lays out without a wrap.</summary>
    public static long ExactExtent(DataItem item)
    {
        if (!item.IsGroup) return ExactByteWidth(item);
        if (item.HasBitDescendant) return BitLayout.Characters(BitLayout.ExactExtentBits(item));
        long sum = 0;
        var children = item.Children;
        for (int i = 0; i < children.Count; i++)
        {
            var c = children[i];
            if (c.RedefinesTargetName is not null) continue;
            long slot = Times(ExactExtent(c), c);
            // The entries that redefine it follow it "without intervening entries that define new storage areas" (§2023:13.18.44.3
            // SR10), each overlaying its area.
            for (int j = i + 1; j < children.Count && children[j].RedefinesTargetName is not null; j++)
                slot = Math.Max(slot, Times(ExactExtent(children[j]), children[j]));
            sum = Plus(sum, slot);
        }
        return sum;
    }

    /// <summary>The elementary items (counting each occurrence) that <paramref name="item"/>'s storage holds.</summary>
    public static long ElementaryOccurrences(DataItem item) =>
        item.IsElementary ? 1 : OverStorageChildren(item, ElementaryOccurrences);
    /// <summary>The character positions EVERY occurrence of <paramref name="item"/> occupies — <see cref="ImageWidth"/> (one occurrence)
    /// times the occurrences of each table level on its path: the most a reference that names the item without subscripts (a whole
    /// table, <c>PlaceBuilder.WholeTable</c>) can hold, which is what X3.23-1985 USE FOR DEBUGGING general rule 15 sizes DEBUG-CONTENTS
    /// by ("large enough to contain the data required by the following general rules"; rule 24 c). A fixed or OCCURS
    /// DEPENDING level counts its maximum (§2023:8.5.1.8). A dynamic-capacity level has no maximum (§2023:8.5.1.9.1 GR2), so it counts
    /// its expected capacity (TO integer-5), else its initial capacity (FROM integer-4), at least one; an image past the register's
    /// width is truncated by the rule 11 move (docs/CONFORMANCE.md D-DEBUG-WHOLE-TABLE (4)). Equal to <see cref="ImageWidth"/> for an
    /// item in no table.</summary>
    public static long AllOccurrencesImageWidth(DataItem item)
    {
        long width = ExactImageWidth(item);
        foreach (var level in item.SubscriptLevels())
            width = Product(width, level.Occurs ?? (level.OccursSpec is { IsDynamic: true } d ? Math.Max(1, d.ExpectedMax ?? d.InitialCap ?? 1) : 1));
        return width;
    }

    /// <summary>ONE occurrence of <paramref name="child"/> in the character positions of its enclosing
    /// <paramref name="group"/> — see <see cref="ImageWidth"/>: its own width, doubled to storage characters when
    /// the enclosing group is alphanumeric and the child is of class national.</summary>
    private static long ImageContribution(DataItem group, DataItem child)
        => InNationalGroup(group) ? ExactImageWidth(child) : StorageCharacters(child);

    /// <summary>ONE occurrence of <paramref name="item"/> in storage characters: its <see cref="ImageWidth"/>, a national position counted as the
    /// pair it is stored as.</summary>
    public static long StorageCharacters(DataItem item) =>
        IsNationalClass(item) ? Product(ExactImageWidth(item), PicInfo.BytesPerPositionOf(Usage.National)) : ExactImageWidth(item);

    /// <summary>A national item is an elementary item of usage national or a national group
    /// (§2023:13.18.29.4 GR2b treats the group as an elementary national item).</summary>
    public static bool IsNationalClass(DataItem item) =>
        item.IsElementary ? item.Pic?.Usage is Usage.National : InNationalGroup(item);

    /// <summary>The item is a GROUP-USAGE NATIONAL group or beneath one. Asked of the ancestor chain rather than of
    /// the group's own <see cref="DataItem.GroupUsage"/> alone, because usage is propagated to subordinate groups
    /// by a later bind walk (§2023:13.16.4 GR2's implied clause) and a width is a pure function of the declared shape,
    /// callable before it runs.</summary>
    private static bool InNationalGroup(DataItem item)
    {
        for (var p = item; p is not null; p = p.Parent)
            if (p.IsGroup && p.GroupUsage is GroupUsage.National) return true;
        return false;
    }

    /// <summary>The tier-aware PHYSICAL image width of an item — the extent the emitted <c>AsImage()</c>/<c>FromImage()</c>
    /// codec spans (DESIGN §4.2): a REDEFINING child overlays its target and contributes nothing; a Tier-B
    /// <see cref="RedefinesTier.StringCanonical"/> class contributes its ONE backing (class-max
    /// <see cref="RedefinesClass.Width"/>) once at the canonical member. For the class-free common subtree this
    /// equals <see cref="ImageWidth"/>. Mirrors <c>OdoModel.PhysicalWidth</c> / <c>SortPhysicalWidth</c> (the ODO
    /// §2023:13.18.38.4 GR8 extent) — the raw <see cref="ImageWidth"/> would over- or under-count a group containing a
    /// redefines class whose redefiner is wider than the redefined item.</summary>
    public static int PhysicalWidth(DataItem item) => ItemSize(ExactPhysicalWidth(item));

    /// <summary><see cref="PhysicalWidth"/>'s walk, in 64 bits.</summary>
    private static long ExactPhysicalWidth(DataItem item)
    {
        // ⛔ THE CODEC BASIS IS BYTES, NOT CARRIER POSITIONS. This walk is the record/frame
        // geometry — §2023:12.4.5.12.4 GR4 states key correspondence over "the identical BYTE POSITIONS", §2023:14.9.30.4
        // GR14/GR15 state the short/long-record rules over "the number of BYTES in the record", and
        // §2023:14.9.3.4 GR3 allocates "the number of BYTES required to hold an item". ByteWidth IS ImageWidth for
        // every leaf kind but NATIONAL, whose §2023:13.18.60.4 GR8 size this implementation pins at two bytes per
        // position (D-N1) — so this read is byte-identical everywhere else and is the whole of the geometry
        // change that admits a national leaf to a file record. <see cref="ImageWidth"/> stays the CARRIER
        // authority (StorageFormPass's form widths, the §2023:13.18.29.4 GR2b as-if PICTURE N(m) length).
        if (!item.IsGroup) return ExactByteWidth(item);
        // A bit-bearing subtree's extent comes from the §2023:8.5.1.6.3 walk. A REDEFINES class inside such
        // a group is not reachable here: D-N2's byte≠char containment already refuses a sub-byte overlay, and
        // the sub-byte redefiner is explicitly OUT of scope and refused loudly rather than rounded.
        if (item.HasBitDescendant) return BitLayout.Characters(BitLayout.ExactExtentBits(item));
        long w = 0;
        foreach (var c in item.Children) w = Plus(w, ExactPhysicalAdvance(c));
        return w;
    }

    /// <summary>⛔ THE ONE PER-CHILD PHYSICAL ADVANCE: the bytes <paramref name="child"/> adds to its parent's
    /// running position on the codec basis — what <see cref="PhysicalWidth"/> sums and what every offset walk here
    /// (<see cref="OffsetInRootWithEveryIndexOne"/>, <see cref="ContiguousPlaceOf"/>) advances by, so a record's width and the
    /// offsets inside it cannot disagree. It was written three times and the copies had drifted: the width had no redefiner
    /// arm, so a redefining child outside a class (any redefiner asked before <c>ClassifyRedefinesClassesPass</c> runs, which
    /// this phase-free type admits) added its width to the record while adding nothing to the offsets after it.
    /// <list type="bullet">
    ///   <item>A top-level member of a Tier-B (<see cref="RedefinesTier.StringCanonical"/>) class: the CANONICAL member —
    ///     which may itself be a REDEFINER (the classifier picks the class's storage owner, not necessarily the target) —
    ///     contributes the ONE backing at class-max width; every other member nothing. The substitution applies ONLY where
    ///     the child is a class MEMBER (the overlay root): a SUBORDINATE of a member carries an inherited <c>.Class</c> link
    ///     but occupies its own positions inside the member's window (the P5.8 area-class find: skipping subordinates of a
    ///     multi-record FD's synthesized AREA class collapsed the record width to 0).</item>
    ///   <item>A non-canonical member of a Tier-A (<see cref="RedefinesTier.Alias"/>) class: a forwarded view, nothing.</item>
    ///   <item>Any other REDEFINING child: it overlays its target (§2023:13.18.44.4 GR1, "Storage association for the subject
    ///     of the entry starts at the first bit of the data item referenced by data-name-2"), nothing.</item>
    ///   <item>Everything else: one occurrence's <see cref="PhysicalOccurrenceWidth"/> times its OCCURS count.</item>
    /// </list></summary>
    internal static long ExactPhysicalAdvance(DataItem child)
    {
        if (child.Class is { Tier: RedefinesTier.StringCanonical } cls && cls.Members.Contains(child))
            return child.IsCanonical ? cls.Width : 0;
        if (child.IsAliasView)
            return 0;
        if (child.RedefinesTargetName is not null) return 0;
        return Times(ExactPhysicalOccurrenceWidth(child), child);
    }

    /// <summary>ONE OCCURRENCE of <paramref name="item"/> on the PHYSICAL (codec, byte) basis — the per-child
    /// contribution <see cref="PhysicalWidth"/> multiplies by the child's OCCURS count, written once because three
    /// walks need it: <see cref="PhysicalWidth"/>'s sum, <see cref="OffsetOf"/>'s advance, and the §2023:13.18.38.4 GR8
    /// occurs-depending extent (<c>OdoModel.WrapGroup</c>), whose per-occurrence STRIDE has to be in the same unit
    /// as the group image it slices. ⛔ That third reader must not take <c>table.ImageWidth</c> — CHARACTER
    /// positions, which a national leaf counts once where this basis counts it twice (§2023:13.18.60.4 GR8; D-N1) —
    /// against a <see cref="PhysicalWidth"/> total in BYTES: the fixed prefix would come out as the difference and a
    /// zero-occurrence national table would send half its maximum image.</summary>
    internal static int PhysicalOccurrenceWidth(DataItem item) => ItemSize(ExactPhysicalOccurrenceWidth(item));

    internal static long ExactPhysicalOccurrenceWidth(DataItem item) =>
        item.IsGroup ? ExactPhysicalWidth(item) : ExactByteWidth(item);

    /// <summary>The item's character offset within its record AREA on the PHYSICAL (codec) basis: the offset inside
    /// its own 01 root, which IS the area offset because every secondary 01 under an FD is a synthesized REDEFINES
    /// of the first, starting at position 0 (ISO §2023:13.18.44.4 GR1). A REDEFINING child takes its TARGET's offset and
    /// contributes no width; the running position advances by each preceding sibling's PHYSICAL contribution — the
    /// class-max backing width at a Tier-B canonical (matching the emitted record layout), the plain image extent
    /// elsewhere. Null when the item or any ancestor carries OCCURS (no single fixed position — §2023:12.4.5.12.3 SR1 /
    /// §2023:14.9.40.3 SR6b ban OCCURS subjects; mirrors the Sort walk's bail).</summary>
    public static int? OffsetOf(DataItem item) => item.Occurs is null ? FirstOccurrenceOffsetOf(item) : null;

    /// <summary>The offset of <paramref name="item"/>'s FIRST occurrence within its record area — <see cref="OffsetOf"/>
    /// for an item that may itself carry the OCCURS clause, whose first byte position §2023:13.18.38.3 SR20 measures from
    /// ("the first byte position defined by the data description entry containing the OCCURS clause"). Null when an
    /// ANCESTOR carries OCCURS.</summary>
    public static int? FirstOccurrenceOffsetOf(DataItem item)
    {
        // ⛔ A LEVEL-66 ALIAS HAS NO PLACE IN THE CHILD WALK BELOW — it rides its record's Renames66 list, not Children
        // — but it OCCUPIES storage: without THROUGH it is data-name-2's own storage area
        // (§2023:13.18.45.4 GR1), and with THROUGH it is the area that begins where data-name-2 begins (GR2; SR11 puts
        // data-name-3 at or after it). So its offset is data-name-2's, which this walk answers. A RECORD KEY naming
        // an alias has an offset, so registration does not abort the run unit.
        if (item.Renames is { From: { } renamed }) return FirstOccurrenceOffsetOf(renamed);
        for (var p = item.Parent; p is not null; p = p.Parent)
            if (p.Occurs is not null) return null;   // subject to OCCURS ⇒ no single fixed position
        return OffsetInRootWithEveryIndexOne(item);
    }

    /// <summary>The offset in its 01 root of <paramref name="item"/>'s occurrence whose every subscript is 1 — the
    /// <see cref="FirstOccurrenceOffsetOf"/> walk without its OCCURS-ancestor bail. A table element has no ONE position,
    /// so a caller asks this only to build the positions of ALL its occurrences
    /// (<see cref="StorageExtent.OfEveryOccurrence"/>), each the walk's answer plus the occurrence strides.</summary>
    internal static int? OffsetInRootWithEveryIndexOne(DataItem item)
    {
        var placed = PlacedSubject(item);
        long? found = null;
        WalkEveryIndexOne(placed.Root, (node, off) =>
        {
            if (!ReferenceEquals(node, placed)) return true;
            found = off;
            return false;
        });
        return found is { } at ? ItemSize(at / BitLayout.BitsPerCharacter) : null;
    }

    /// <summary>The item whose place <see cref="OffsetInRootWithEveryIndexOne"/> answers for <paramref name="item"/>: the item
    /// itself, or for a level-66 alias data-name-2, whose storage the alias begins at (§2023:13.18.45.4 GR1, GR2). Asked by the one-item
    /// answer and by <see cref="RecordOffsets"/>, so the two cannot place an alias two ways.</summary>
    internal static DataItem PlacedSubject(DataItem item)
    {
        while (item.Renames is { From: { } renamed }) item = renamed;
        return item;
    }

    /// <summary>The offset in <paramref name="record"/> of EVERY item of its tree at the item's occurrence whose every subscript
    /// is 1: <see cref="OffsetInRootWithEveryIndexOne"/>'s answer for each item, from one walk, for a caller that places many
    /// items of one record. A level-66 alias rides
    /// <see cref="DataItem.Renames66"/>, not the children, and has no entry. <paramref name="record"/> has no parent.</summary>
    internal static IReadOnlyDictionary<DataItem, int> OffsetsInRootWithEveryIndexOne(DataItem record)
    {
        if (record.Parent is not null)
            throw new InvalidOperationException($"'{record.DisplayName}' is subordinate to '{record.Parent.DisplayName}': "
                + "the offsets of a record's items are measured from the record");
        return OffsetsInGroupWithEveryIndexOne(record);
    }

    /// <summary>The offset from <paramref name="group"/>'s own first byte of <paramref name="group"/> (0) and of every item beneath it, at
    /// the item's occurrence whose every subscript is 1, within one occurrence of <paramref name="group"/>: the one walk
    /// (<see cref="WalkEveryIndexOne"/>) rooted at the group, so an item's offset in an enclosing group is the difference of the two
    /// items' entries. For a caller that lays out a group's own image (the standard-data-format layout,
    /// <c>ItemLength.StandardLayout</c>); a record is the group <see cref="OffsetsInRootWithEveryIndexOne"/> measures
    /// from.</summary>
    internal static IReadOnlyDictionary<DataItem, int> OffsetsInGroupWithEveryIndexOne(DataItem group)
    {
        var offsets = new Dictionary<DataItem, int>(ReferenceEqualityComparer.Instance);
        WalkEveryIndexOne(group, (node, off) =>
        {
            offsets[node] = ItemSize(off / BitLayout.BitsPerCharacter);
            return true;
        });
        return offsets;
    }

    /// <summary><see cref="OffsetsInRootWithEveryIndexOne"/> in BITS, the unit a RENAMES area is tiled in: a bit item may begin inside a byte
    /// (§2023:8.5.1.6.3), which a byte offset does not tell.</summary>
    internal static IReadOnlyDictionary<DataItem, long> BitOffsetsInRootWithEveryIndexOne(DataItem record)
    {
        if (record.Parent is not null)
            throw new InvalidOperationException($"'{record.DisplayName}' is subordinate to '{record.Parent.DisplayName}': "
                + "the offsets of a record's items are measured from the record");
        var offsets = new Dictionary<DataItem, long>(ReferenceEqualityComparer.Instance);
        WalkEveryIndexOne(record, (node, bits) =>
        {
            offsets[node] = bits;
            return true;
        });
        return offsets;
    }

    /// <summary>⛔ THE ONE OFFSET WALK of a record or group: visits <paramref name="origin"/> (at 0) and every item
    /// beneath it in declaration order with the offset, in BITS, of its every-subscript-1 occurrence, until <paramref name="visit"/>
    /// answers false. A REDEFINING child starts where its target does (§2023:13.18.44.4 GR1); the running position advances by
    /// each child's <see cref="ExactPhysicalAdvance"/>, so the offsets and <see cref="PhysicalWidth"/> agree by construction.
    /// <para>⛔ THE CHILDREN OF A GROUP THAT HOLDS A BIT ITEM ARE PLACED BY THE BIT WALK (<see cref="BitLayout.ChildStarts"/>), as
    /// <see cref="PhysicalWidth"/> measures such a group: bit items of one level share bytes (§2023:8.5.1.6.3), so a sum of each
    /// child's own bytes puts every item after them too far on (a record key after <c>PIC 1 USAGE BIT OCCURS 8</c> at byte 8 of
    /// a record that holds it at byte 1). In a byte offset taken from the walk an item that begins inside a byte is at
    /// that byte, as <see cref="DataItem.ClassOffset"/> is.</para></summary>
    private static void WalkEveryIndexOne(DataItem origin, Func<DataItem, long, bool> visit)
    {
        var bits = new Dictionary<DataItem, long>(ReferenceEqualityComparer.Instance);
        Walk(origin, 0);

        bool Walk(DataItem node, long at)
        {
            bits[node] = at;
            if (!visit(node, at)) return false;
            var starts = node.IsGroup && node.HasBitDescendant ? BitLayout.ChildStarts(node) : null;
            long running = at;
            for (int i = 0; i < node.Children.Count; i++)
            {
                var c = node.Children[i];
                long cAt = starts is not null && starts[i] >= 0 ? Plus(at, starts[i])
                    : c.RedefinesTarget is { } t && bits.TryGetValue(t, out long tAt) ? tAt : running;
                if (!Walk(c, cAt)) return false;
                running = Plus(running, Product(ExactPhysicalAdvance(c), BitLayout.BitsPerCharacter));
            }
            return true;
        }
    }

    /// <summary>The PHYSICAL width of a RECORD as its frame/area extent: a record that is itself a member of a
    /// REDEFINES class (a secondary 01 of a multi-record SD/FD — the synthesized area class) spans the ONE shared
    /// backing (class-max width, §2023:9.1.2 records leftmost-aligned in one area); otherwise its own
    /// <see cref="PhysicalWidth"/>. (← <c>SortPhysicalWidth</c>'s item-level rule.)</summary>
    public static int AreaWidth(DataItem record) =>
        record.Class is { Tier: RedefinesTier.StringCanonical } cls && record.IsCanonical
            ? cls.Width
            : PhysicalWidth(record);

    /// <summary>The character offset of <paramref name="target"/> within <paramref name="root"/>'s PHYSICAL
    /// record image — the compile-time key window (ISO §2023:14.9.40.3 SR6e: the same byte positions are the key in
    /// every record). An item inside a REDEFINES class sits at the class anchor's offset plus its
    /// <see cref="DataItem.ClassOffset"/> (a redefinition begins at the redefined item's first position,
    /// §2023:13.18.44.4 GR1; covers keys under a redefining group and keys in a secondary 01 of a multi-01 SD/FD, whose
    /// synthesized class anchors at the first record). Null when the target does not live in
    /// <paramref name="root"/>'s area, or sits under an OCCURS (not a legal key, §2023:14.9.40.3 SR6b/SR6f).
    /// (← <c>SortOffsetInRecord</c>/<c>SortPlainOffset</c>, on the ONE <see cref="OffsetOf"/> walk.)</summary>
    public static int? OffsetInRecord(DataItem root, DataItem target) => OffsetInRecordOfFirstOccurrence(root, target, tableElementAllowed: false);

    /// <summary>The walk of <see cref="OffsetInRecord(DataItem, DataItem)"/>, optionally for a table element's FIRST occurrence — the
    /// start every occurrence's offset adds its <see cref="OccurrenceDisplacement"/> to. The REDEFINES-class branch
    /// is the same walk: a class member's <see cref="DataItem.ClassOffset"/> counts a table element from its first occurrence too.</summary>
    private static int? OffsetInRecordOfFirstOccurrence(DataItem root, DataItem target, bool tableElementAllowed)
    {
        // ⛔ THE OCCURS BAIL IS ASKED OF THE DATA DESCRIPTION, AHEAD OF BOTH BRANCHES. It lived in
        // the plain walk (OffsetOf) only, so the class branch below — taken by EVERY 01 of a multi-record SD/FD,
        // which is a member of the synthesized REDEFINES class — returned the FIRST occurrence's position
        // for an item under OCCURS and a key under a table was accepted with its occurrence discarded. An item
        // subject to OCCURS has no one position in the record whatever its storage form.
        if (target.IsTableElement && !tableElementAllowed) return null;   // §2023:8.4.2.3.3 SR2's own-or-ancestor question, asked of DataItem
        // A level-66 alias is positioned where its data-name-2 is (§2023:13.18.45.4 GR1/GR2; see FirstOccurrenceOffsetOf),
        // and data-name-2 may itself be a member of a REDEFINES class, which the branch below places.
        if (target.Renames is { From: { } renamed }) return OffsetInRecordOfFirstOccurrence(root, renamed, tableElementAllowed);
        if (target.Class is { } cls)
        {
            if (ReferenceEquals(cls.Canonical, root)) return target.ClassOffset;
            if (ReferenceEquals(root.Class, cls)) return target.ClassOffset - root.ClassOffset;
            // The class anchors at its CANONICAL's plain position (the canonical itself carries the class link,
            // so it must resolve through the PLAIN walk — recursing the class branch would never terminate).
            return Plain(root, cls.Canonical) is { } a ? a + target.ClassOffset : null;
        }
        return Plain(root, target);

        static int? Plain(DataItem root, DataItem target)
        {
            for (DataItem? n = target; n is not null; n = n.Parent)
                if (ReferenceEquals(n, root))
                    // under root (an 01 ⇒ area offset 0): the area offset IS the window
                    return target.IsTableElement ? OffsetInRootWithEveryIndexOne(target) : OffsetOf(target);
            return null;
        }
    }

    // ── The variable-length extent law of a record description: record geometry, which FileModel asks;
    //    the layout type never asks the file type for it ─────────────────────────────────────────────────────────────────

    /// <summary>GR8 b)'s maximum for a record with variable-length members: a dynamic-length
    /// item contributes its MAXIMUM size (§2023:8.5.1.10.1 — <see cref="DataItem.DynMaxSize"/> characters, two bytes
    /// each when national, D-N1). Every other member is <see cref="DataItemLayout.extension(DataItem).ByteWidth"/>'s own sum, so this is
    /// that sum with the variable-length members filled in, never a second layout.
    /// <para>⛔ IT IS <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> PLUS THE DYNAMIC-LENGTH LEAVES, NEVER A RE-SUMMATION OF THE
    /// OTHER LEAVES: <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> already lays a bit-bearing
    /// subtree out by the one §2023:8.5.1.6.3 walk (§2023:13.18.43.4 GR4: "the entire byte in which that data item ends") and
    /// counts a dynamic-length leaf as zero bytes, so the maximum is that fixed part plus, for every dynamic-length leaf at
    /// or beneath <paramref name="item"/> that is not a redefinition, its maximum extent
    /// (<see cref="DynamicLeafMaximum"/>) times the occurrence counts between the leaf and the item
    /// (<see cref="DynamicLeafSum"/>). An arm that summed each child's own <c>ByteWidth</c> would give every bit leaf a
    /// byte of its own, so two <c>PIC 1(3) USAGE BIT</c> items beside a dynamic-length item would have minimum 1 and
    /// maximum 12 and a legal <c>RECORD CONTAINS 11</c> would be refused.</para>
    /// <para>⛔ A DYNAMIC-LENGTH ELEMENTARY ITEM IS THE ONLY VARIABLE-LENGTH MEMBER A RECORD CAN HOLD, so this
    /// walk has no dynamic-capacity-table arm: a dynamic-capacity table "may be
    /// defined in any place, other than the file section" (§2023:8.5.1.9.1 SR3), and COBOL1526
    /// (<c>DynamicResolvePass</c>) refuses one under any FD / SD record — written there directly, or
    /// arriving through a TYPE or SAME AS clause — so no record reaches this walk with one
    /// (<c>OccursDynamicGuardTests.FileSectionDynamicTable_EveryRoute_Rejected1526</c> pins every route). Were
    /// that rule ever relaxed, GR8 b)'s maximum for such a table is the implementor's MAXIMUM capacity
    /// (§2023:8.5.1.9.1, DOC-A.1-60), never its TO phrase, which is only the EXPECTED capacity and "may be exceeded
    /// with a nonfatal exception".</para></summary>
    internal static long MaxDynamicExtent(DataItem item) =>
        Times(Plus(ExactByteWidth(item), DynamicLeafSum(item, static leaf => DynamicLeafMaximum(leaf))), item);

    /// <summary>A dynamic-length item's MAXIMUM extent in a record image: its maximum size in bytes (§2023:8.5.1.10.1 —
    /// <see cref="DataItem.DynMaxSize"/> character positions of <see cref="DataItemLayout.extension(DataItem).ImageUnit"/> bytes each)
    /// plus its dynamic length structure (<see cref="StructureOverhead"/>).</summary>
    private static long DynamicLeafMaximum(DataItem leaf) =>
        (long)leaf.DynMaxSize * leaf.ImageUnit + StructureOverhead(leaf);

    /// <summary>⛔ THE ONE WALK OVER THE DYNAMIC-LENGTH LEAVES OF A RECORD DESCRIPTION: the sum of
    /// <paramref name="leafExtent"/> over every dynamic-length item at or beneath <paramref name="item"/> that is not
    /// a redefinition (a redefining entry overlays its target and adds no storage, §2023:13.18.44), each leaf counted once
    /// per occurrence of every table between it and <paramref name="item"/> — the child's own occurrence count,
    /// never <paramref name="item"/>'s, which is the caller's to apply: <see cref="DataItem.Occurs"/> (the maximum)
    /// or, <paramref name="atMinimum"/>, <see cref="DataItemLayout.extension(DataItem).MinimumOccurrences"/>. It is the variable part both
    /// GR8 sums add to <see cref="DataItemLayout.extension(DataItem).ByteWidth"/>: <see cref="MaxDynamicExtent"/> with each leaf's maximum
    /// extent at the maximum occurrence counts, <see cref="MinExtent"/> with each leaf's structure overhead alone
    /// (the data itself is zero bytes at its minimum, §2023:8.5.1.10.1) at the minimum counts.</summary>
    private static long DynamicLeafSum(DataItem item, Func<DataItem, long> leafExtent, bool atMinimum = false) =>
        item.IsDynamicLength ? leafExtent(item)
        : item.IsGroup ? item.StorageChildren
            .Aggregate(0L, (sum, c) => Plus(sum, atMinimum
                ? Product(DynamicLeafSum(c, leafExtent, atMinimum), c.MinimumOccurrences)
                : Times(DynamicLeafSum(c, leafExtent, atMinimum), c)))
        : 0;

    /// <summary>The structure overhead of every dynamic-length item at or beneath <paramref name="item"/> that is
    /// not a redefinition, at the minimum occurrence counts — <see cref="MinExtent"/>'s variable part.</summary>
    internal static long MinimumStructureOverhead(DataItem item) =>
        DynamicLeafSum(item, static leaf => StructureOverhead(leaf), atMinimum: true);

    /// <summary>⛔ THE ONE READER OF THE DYNAMIC LENGTH STRUCTURE A DYNAMIC-LENGTH ITEM OCCUPIES IN A RECORD IMAGE
    /// (ISO §2023:12.3.7.4 GR18 length field, GR19 delimiter; docs/CONFORMANCE.md §3 D-DL3): the runtime
    /// layout of <paramref name="item"/>'s named structure over the item's image unit, or null for an item that names
    /// none (§2023:13.18.19.3 SR3 — the implementor's structure, which is the bare data and the frame's extent table) or
    /// is not dynamic-length. The record-image codec's component table, the size accounting
    /// (<see cref="StructureOverhead"/>) and the elementary-record WRITE / READ arms all ask it, so what an item
    /// occupies is written once.</summary>
    internal static WiseOwl.Cobol.Runtime.CobolDynStructure? StructureOf(DataItem item) =>
        item is { IsDynamicLength: true, DynStructure: { } s } ? s.Layout(item.ImageUnit) : null;

    /// <summary>⛔ THE LAYOUT CODE OF ONE VARIABLE-LENGTH COMPONENT of a cell-backed group's window
    /// (<c>VarGroupWindow.DynStructure</c>): the item's structure code (<see cref="StructureOf"/>) when its
    /// clause names a structure, else the bare unit code of its data (<see cref="DataItemLayout.extension(DataItem).ImageUnit"/>: two for a
    /// national item); for a dynamic-capacity table the bare unit of its elements (two for a national one: what its
    /// space-filled element is made of, ISO §2023:14.6.9.4), its layout unit being its element width. The cell's layout reads
    /// each component's unit off it (<c>CobolContiguousLayout.Of</c>, the one layout builder); a declared group's
    /// layout passes this same code for every variable-length component, a table included (<c>GroupImageCodec.ContiguousLayout</c>).</summary>
    internal static int LayoutCodeOf(DataItem component) =>
        component.IsDynamicTable ? WiseOwl.Cobol.Runtime.CobolDynStructure.PlainCode(component.ImageUnit)
        : StructureOf(component)?.Code ?? WiseOwl.Cobol.Runtime.CobolDynStructure.PlainCode(component.ImageUnit);

    /// <summary>The characters <paramref name="item"/>'s DYNAMIC LENGTH STRUCTURE adds around its data in a record
    /// (length field + delimiter) — 0 for an item with none. Counted by <see cref="MaxDynamicExtent"/> and
    /// <see cref="MinExtent"/>, because the record on the medium physically contains them (§2023:12.3.7.4 GR18: "data
    /// described with dynamic-length-structure-name-1 is prefixed by a length field"), so §2023:13.18.43.4 GR8's size of
    /// the record, and every bound derived from it, includes them.</summary>
    internal static int StructureOverhead(DataItem item) => StructureOf(item)?.Overhead ?? 0;

    /// <summary>Is any component of <paramref name="record"/>'s image laid out by a DYNAMIC LENGTH STRUCTURE — so its
    /// MEDIUM image (what a file holds) is not its contiguous one? The record itself when it is a
    /// structured dynamic-length item, else a group with such a member that is not a redefinition (the members the
    /// record-image layout lists). THE compile-time gate for every medium-form emit: a record that answers false
    /// renders exactly as before.</summary>
    internal static bool CarriesStructure(DataItem record) =>
        record.IsDynamicLength ? StructureOf(record) is not null
        : record.IsGroup && record.StorageChildren.Any(CarriesStructure);

    /// <summary>A record description whose size varies at run time — a dynamic-length elementary item or a
    /// variable-length group (§2023:8.5.1.12.1). The subset of <see cref="IsOutOfLineRecord"/> that makes the implied
    /// RECORD clause Format 2 (<see cref="FileModel.ImpliesVariableFormat"/>).</summary>
    public static bool IsVariableLengthRecord(DataItem record) =>
        record.IsDynamicLength || (record.IsGroup && RecordTree.HasVariableLengthSubordinate(record));

    /// <summary>The MAXIMUM byte size of one record description (ISO §2023:13.18.43.4 GR8b): "The maximum number of
    /// table elements described in the record is used in the summation above to determine the maximum number of
    /// bytes associated with the record description" — the twin of <see cref="MinRecordSize"/>, and the quantity
    /// §2023:13.18.43.3 SR3 and SR4's upper arm compare against.
    /// <para>⛔ IT IS <see cref="DataItemLayout.extension(DataItem).ByteWidth"/>, not a second summation, and this member exists to say so
    /// ONCE: GR8's opening sentence is "the sum of the number of bytes in all elementary data items EXCLUDING
    /// REDEFINITIONS AND RENAMINGS", which is exactly the sum <c>ByteWidth</c> already computes (it skips every
    /// <c>RedefinesTargetName is not null</c> child, and lays a bit-bearing subtree out by the §2023:8.5.1.6.3 walk,
    /// which is GR4's "the entire byte in which that data item ends"), and an occurs-depending table's
    /// <see cref="DataItem.Occurs"/> is its MAXIMUM occurrence count, which is GR8 b)'s own choice.</para>
    /// <para>⛔ IN BYTES, NEVER CHARACTER POSITIONS: GR3 sizes a record by "the number of bytes
    /// required to store the logical record, regardless of the types of characters used". This read
    /// <see cref="DataItemLayout.extension(DataItem).ImageWidth"/> — the CARRIER's character positions, which count a national position
    /// once where D-N1 stores two bytes — so a national record measured half its size against the RECORD
    /// integers: legal source was refused and oversize source accepted.</para></summary>
    internal static int MaxRecordSize(DataItem item) =>
        IsVariableLengthRecord(item) ? SaturatedBound(MaxDynamicExtent(item)) : item.ByteWidth;

    /// <summary>The MINIMUM byte size of one record description (ISO §2023:13.18.43.4 GR8a): "The minimum number of
    /// table elements described in the record is used in the summation above to determine the minimum number of
    /// bytes associated with the record description" — the twin of <see cref="MaxRecordSize"/> (a bare
    /// <c>RECORD IS VARYING</c> over an ODO record — RL211A — has minimum 120, not its 140-byte maximum).
    /// <para>⛔ It is <see cref="DataItemLayout.extension(DataItem).ByteWidth"/> with the varying tables at their minimum, NOT a second
    /// re-summation of leaves: wherever no table varies beneath an item, the item's minimum IS
    /// its <c>ByteWidth</c> — BYTES (GR3, so a national position counts two, D-N1) laid out by the one
    /// §2023:8.5.1.6.3 walk (GR4, so two 3-bit items share a byte). The re-summation this replaced counted each leaf
    /// in character positions and rounded each bit leaf to a byte of its own, so a record of two
    /// <c>PIC 1(3) USAGE BIT</c> items had minimum 2 and maximum 1 and no WRITE of it could succeed.</para></summary>
    internal static int MinRecordSize(DataItem item) => SaturatedBound(MinExtent(item));

    /// <summary>GR8 a)'s summation, per occurrence of <paramref name="item"/> (a parent multiplies by the item's
    /// own <see cref="DataItemLayout.extension(DataItem).MinimumOccurrences"/>). Three arms, the first two adding
    /// <see cref="MinimumStructureOverhead"/> (a dynamic-length item is zero bytes at its minimum, but its length
    /// field and delimiter are not, <see cref="StructureOverhead"/>):
    /// <list type="bullet">
    ///   <item>no table varies beneath the item — its <see cref="DataItemLayout.extension(DataItem).ByteWidth"/>, the fixed GR8 sum;</item>
    ///   <item>a bit-bearing subtree over an occurs-depending table — the §2023:8.5.1.6.3 placement of that table (the
    ///         record's unique trailing variable part, §2023:13.18.38.3 SR22) plus its minimum run, rounded up to the
    ///         byte it ends in (GR4) — counted in BITS for the reason <see cref="OdoModel.WrapGroup"/> gives: a
    ///         character sum of shared-byte bit runs over-counts;</item>
    ///   <item>otherwise the sum over the non-redefining children, each at its minimum occurrence count.</item>
    /// </list></summary>
    private static long MinExtent(DataItem item) =>
        item.IsElementary || !RecordTree.HasOdoBeneath(item)
            ? Plus(ExactByteWidth(item), MinimumStructureOverhead(item))
        : item.HasBitDescendant && RecordTree.OdoTableBeneath(item) is { OccursSpec: { } os } table
                && BitLayout.StartBitOf(item, table) is >= 0 and var start
            ? BitLayout.Characters(start
                + BitLayout.TableBits(table, os.Min)) + MinimumStructureOverhead(item)
        : item.StorageChildren
            .Aggregate(0L, (sum, c) => Plus(sum, Product(MinExtent(c), c.MinimumOccurrences)));

    /// <summary>⛔ THE ONE "does this record have a fixed character window?" predicate — D-FRA
    /// (docs/CONFORMANCE.md §3). A record description that is a dynamic-length elementary item,
    /// a variable-length group (§2023:8.5.1.12.1), or an elementary item of a pointer class is an OUT-OF-LINE record:
    /// it does not overlay the file's character record area, so bind time does NOT make it an implicit
    /// redefinition of the first record (§2023:13.18.33.4 GR3 / §2023:12.4.6.4.4 GR2).
    /// <para>The standard permits exactly this placement: "Dynamic-length elementary items may be physically
    /// located in memory within the record they are subordinate to, or they may be located elsewhere in the
    /// computer's memory" (§2023:8.5.1.10.3), a dynamic-length item's internal structure is implementor-defined
    /// (§2023:8.5.1.10.2), and a pointer-class item holds a managed reference with no character image
    /// (CONFORMANCE.md A.1 items 210/216). The ONE area is realized at the transfer boundary, where it is
    /// observable: a READ / RETURN makes the record available in EVERY record of the area
    /// (<see cref="FileModel.OutOfLineRecords"/>), and a WRITE / REWRITE / RELEASE of an out-of-line record sends its
    /// contiguous image (§2023:8.5.1.11.2).</para></summary>
    public static bool IsOutOfLineRecord(DataItem record) =>
        IsVariableLengthRecord(record) || (record.IsElementary && SlotWindow.CarriedBySlot(record));

    /// <summary>⛔ THE BYTES FROM A TABLE ELEMENT'S FIRST OCCURRENCE TO THE OCCURRENCE THE INTEGER-LITERAL SUBSCRIPTS SELECT:
    /// the sum, over the OCCURS levels of <paramref name="item"/> outermost first, of the occurrence number
    /// less one times that level's physical occurrence width — the stride <see cref="StorageExtent.OfEveryOccurrence"/> records
    /// per level. Zero for no subscripts. The caller has screened the subscripts (<c>DataNameOccurrences.ScreenOperandOccurrence</c>).</summary>
    public static int OccurrenceDisplacement(DataItem item, IReadOnlyList<int> occurrence)
    {
        if (occurrence.Count == 0) return 0;
        var levels = item.SubscriptLevels();
        long bytes = 0;
        for (int i = 0; i < levels.Count && i < occurrence.Count; i++)
            bytes = Plus(bytes, Product(occurrence[i] - 1, ExactPhysicalOccurrenceWidth(levels[i])));
        return ItemSize(bytes);
    }

    /// <summary>The offset of <paramref name="item"/> in its 01 record when it is written with the integer-literal
    /// <paramref name="occurrence"/> subscripts (COBOL-2002, §2002:5.1.3): <see cref="OffsetOf"/> for no subscripts,
    /// else the offset of the item's first occurrence (the same walk as <see cref="OffsetInRecord(DataItem, DataItem)"/>, REDEFINES
    /// classes included) plus <see cref="OccurrenceDisplacement"/>. Null for an item that is not a table element.</summary>
    public static int? OffsetOf(DataItem item, IReadOnlyList<int> occurrence)
    {
        if (occurrence.Count == 0) return OffsetOf(item);
        if (!item.IsTableElement) return null;
        var root = item.Root;
        return OffsetInRecordOfFirstOccurrence(root, item, tableElementAllowed: true) is { } first
            ? first + OccurrenceDisplacement(item, occurrence) : null;
    }

    /// <summary><see cref="OffsetInRecord(DataItem, DataItem)"/> for the occurrence the subscripts select: the
    /// plain walk's first occurrence plus <see cref="OccurrenceDisplacement"/> when the item lies in <paramref name="root"/>.</summary>
    public static int? OffsetInRecord(DataItem root, DataItem target, IReadOnlyList<int> occurrence)
    {
        if (occurrence.Count == 0) return OffsetInRecord(root, target);
        return target.IsTableElement && OffsetInRecordOfFirstOccurrence(root, target, tableElementAllowed: true) is { } first
            ? first + OccurrenceDisplacement(target, occurrence) : null;
    }

    /// <summary>True when the item is <i>subject to an OCCURS clause</i> — it or any ancestor carries one. THE
    /// ONE predicate for that phrase (ISO §2023:14.9.41.3 SR4 <i>"Data-name-1 or record-key-name-1 shall not be
    /// subject to any OCCURS clauses"</i>; §2023:12.4.5.13.3 SR1, the RELATIVE KEY twin). Kept apart from
    /// <see cref="OffsetOf"/>'s own OCCURS bail, which answers a different question ("this item has no single
    /// fixed position") — folding the two is what made an SR4 violation report itself as an SR6 failure under a
    /// sentence that was FALSE of the operand.</summary>
    public static bool IsSubjectToOccurs(DataItem item) => OccursSubjectOf(item) is not null;

    /// <summary>The entry whose OCCURS clause <paramref name="item"/> is subject to — the item itself or its nearest
    /// ancestor that carries one — or null. ANY format of the clause counts (§2023:13.18.38: fixed, occurs-depending and
    /// Format-4 dynamic-capacity alike), so the test is <see cref="DataItem.IsTable"/>, never <c>Occurs</c> alone:
    /// <c>Occurs</c> is null for a dynamic-capacity table, and asking it let an item under OCCURS DYNAMIC pass every
    /// "subject to an OCCURS clause" rule (the CONTROL SR3 arm fell into the same trap).</summary>
    /// <remarks>The innermost of SR3's levels (<see cref="DataItem.SubscriptLevels"/>, the one walk).</remarks>
    public static DataItem? OccursSubjectOf(DataItem item) => item.SubscriptLevels() is [.., var innermost] ? innermost : null;
}
