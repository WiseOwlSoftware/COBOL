// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE ONE BIT-GRANULAR LAYOUT (ISO §2023:8.5.1.6.3 "Alignment of data items of usage bit"; design D19). A <c>USAGE BIT</c> item occupies BITS — <b>§2023:13.18.60.4 GR5</b>: "The USAGE BIT clause specifies that
/// bits shall be used to represent a boolean data item … The alignment of a data item described with USAGE BIT is
/// specified in 8.5.1.6.3." A boolean item WITHOUT a USAGE clause is a different question and is NOT handled here:
/// §2023:13.18.60.3 SR13(b) implies USAGE DISPLAY and §2023:13.18.60.4 GR7 makes DISPLAY "an alphanumeric coded character
/// set", so one character per boolean position is REQUIRED for it (D-B1's surviving half).
///
/// <para><b>Why a separate walk instead of teaching <c>ImageWidth</c> to add bits.</b> Every other width in this
/// model is a SUM of per-child widths, which works because each child starts where the previous one ended. Bit
/// items break that: two same-level bit items SHARE a byte, and a bit item after anything else skips to the next
/// byte. Position therefore depends on the PREVIOUS sibling's kind and level, which a sum cannot express — so the
/// layout is a cursor walk, and the character widths derive FROM it rather than the other way round.</para>
///
/// <para>⛔ <b>ONLY reached for a subtree that actually contains a USAGE BIT leaf</b>
/// (<see cref="DataItem.HasBitDescendant"/>). Without one there are no sub-byte runs, so this walk and the plain
/// character sum agree BY CONSTRUCTION — gating on it makes the change provably byte-identical for every program
/// that writes no <c>USAGE BIT</c>, which is the entire pre-existing corpus. Same discipline as the scale-0
/// fast path: the new machinery must not perturb the text it is not needed for.</para>
/// </summary>
internal static class BitLayout
{
    /// <summary>Bits per character position. §2023:8.1.2 makes this implementor-specified; WiseOwl COBOL pins <b>8</b>,
    /// consistent with <see cref="DataItem.ByteWidth"/>'s "DISPLAY = 1 byte per character position" and recorded
    /// in <c>docs/CONFORMANCE.md</c> §4.2.16.</summary>
    public const int BitsPerCharacter = 8;

    /// <summary>True when this leaf occupies BITS — a boolean item whose usage is explicitly BIT.</summary>
    public static bool IsBitLeaf(DataItem item) =>
        item.IsElementary && item.Pic is { Category: PicCategory.Boolean, Usage: Usage.Bit };

    /// <summary>True for a bit item in §2023:8.5.1.6.3's sense — "an elementary bit data item or bit group item": a bit
    /// leaf, or a GROUP-USAGE BIT group (§2023:13.18.29.4 GR1a — "a bit group and also a bit data item"; D20).</summary>
    public static bool IsBitItem(DataItem item) => IsBitLeaf(item) || item.GroupUsage is GroupUsage.Bit;

    /// <summary>⛔ A SYNCHRONIZED BIT ITEM HAS ITS BYTES TO ITSELF (§2023:13.18.55.4 GR2): it is aligned "such that no other data item
    /// occupies any of the byte positions between the leftmost and rightmost natural boundaries delimiting this data item", and "the
    /// unused bytes or portions thereof shall not be used for any other data item". Every byte is a natural boundary (docs/conformance
    /// DOC-A.1-197), so the item begins at the first bit of a byte (<see cref="KeepsPosition"/>), the item after it begins at the next
    /// byte (<see cref="SharesByteWith"/>, <see cref="Walk"/>), and each occurrence of a table does the same (GR8a;
    /// <see cref="HoldsByteStart"/>). GR2a counts the unused bits in "the size of any alphanumeric group item, bit group item, …" that
    /// contains the item, and GR6 leaves the size of the item itself alone. ALIGNED (§2023:13.18.1.4 GR1) places the item's first bit and
    /// says nothing of the positions after its last. A SYNCHRONIZED clause on a group is its elementary items' (GR1), so the leaf alone
    /// carries it.</summary>
    private static bool IsSynchronizedBit(DataItem item) => IsBitLeaf(item) && item.Synchronized is not null;

    /// <summary>
    /// ⛔ THE ONE PLACEMENT PREDICATE: does <paramref name="c"/> continue its predecessor's byte, or start a new
    /// one? True is §2023:8.5.1.6.3's ONLY byte-sharing case; false is "the first bit position of the first available
    /// byte", whether the reason is rule 2 (a different-level or non-bit predecessor, or no predecessor at all),
    /// rule 3 (a non-bit item advancing to its natural boundary) or §2023:13.18.1.4 GR1 (an ALIGNED subject).
    ///
    /// <para>⛔ It is a METHOD because the test was previously written out TWICE — once in
    /// <see cref="ExtentBits"/> and once in <see cref="StartBitWithin"/> — which is this repository's most
    /// reproducible defect shape: a dispatch with two arms and only one of them fixed. Adding the ALIGNED case
    /// to one copy and not the other would have made an item's OFFSET disagree with the group's EXTENT, a
    /// silently wrong layout with no diagnostic anywhere.</para>
    ///
    /// <para><b>§2023:13.18.1.4 GR1</b>: "An ALIGNED clause causes the subject of the entry to be aligned on the first
    /// bit of the first available byte boundary. Implicit filler bits may be generated to complete the assignment
    /// of bits as described in 8.5.1.6.3." So an ALIGNED item NEVER shares a byte with its predecessor — one
    /// conjunct, and the round-up both callers already perform does the rest. <b>GR3</b> ("when an ALIGNED clause
    /// is not specified, bit data items are aligned in accordance with 8.5.1.6.3") is the false arm, unchanged.</para>
    ///
    /// <para><b>§2023:13.18.57.4 GR2d</b>: a TYPE subject whose type describes a group "is aligned as though it were a
    /// level 1 item", and §2023:8.5.1.6.3 puts "a level 1 bit group … at the first bit of a byte" — the second conjunct
    /// (<see cref="DataItem.AlignedAsLevelOne"/>).</para>
    ///
    /// <para>⛔ <b>A DYNAMIC-CAPACITY TABLE SHARES NO BYTE, NEITHER WAY.</b> §2023:8.5.1.9.1 SR3: "table data
    /// items are not required to be contiguous in physical memory. The size, location, and time of physical allocation
    /// of a dynamic-capacity table are implementor-defined", so its occurrences are out-of-line storage that cannot
    /// continue the bit position of the item before it, and the item after it cannot continue theirs. This
    /// implementation gives such a table the first bit position of its own byte (§2023:8.5.1.6.3 "all other bit data items"),
    /// each occurrence ceil(n/8) characters of its own (<see cref="RunBits"/>), and so the table has the relative byte
    /// position §2023:8.5.1.12.2 correspondence asks for — the determination recorded in <c>docs/CONFORMANCE.md</c> §7.</para>
    /// </summary>
    public static bool SharesByteWith(DataItem? prev, DataItem c) =>
        prev is not null && !prev.IsDynamicTable                // §2023:8.5.1.9.1 — a dynamic-capacity table is out of line (above)
        && !IsSynchronizedBit(prev)                              // §2023:13.18.55.4 GR2 — its byte is its own
        && KeepsPosition(c)
        && IsBitItem(prev)                                       // §2023:8.5.1.6.3 rules 1 and 2 — both sides bit items…
        && prev.Level == c.Level;                                // …"of the same level"

    /// <summary>⛔ THE CONJUNCTS OF <see cref="SharesByteWith"/> THAT ARE ABOUT THE SUBJECT ALONE: a bit item that no
    /// rule moves to a byte boundary of its own. Read as the whole answer for a group's FIRST child, whose
    /// predecessor is the group's own start: §2023:8.5.1.6.3 — "the alignment of the start of a group item and the
    /// alignment of the first item within that group, when the first item is a bit data item, are at the same bit
    /// position in storage" — so a first bit child begins wherever the group begins (mid-byte for a bit group that
    /// shares its predecessor's byte), unless it is ALIGNED (§2023:13.18.1.4 GR1), SYNCHRONIZED (§2023:13.18.55.4 GR2), a group-typed TYPE
    /// subject (§2023:13.18.57.4 GR2d) or a dynamic-capacity table (§2023:8.5.1.9.1 SR3).
    /// <para>⛔ The same sentence binds the OTHER direction: a bit group whose first item begins on a
    /// byte boundary begins on that boundary too, so a group keeps its position only when its first item does. Asking
    /// it of the subject alone put <c>05 BA PIC 1(2) USAGE BIT. 05 SUB GROUP-USAGE BIT. 10 TA PIC 1(5) USAGE BIT
    /// ALIGNED.</c>'s SUB at bit 2 and TA at bit 8, a group that began six filler bits before its first item (FUNCTION
    /// LENGTH(SUB) 11, not 5). The filler belongs to the enclosing group, "of the same level number as the next item
    /// within that group" (§2023:8.5.1.6.3). The first child is never a redefiner (a REDEFINES entry follows its target).</para>
    /// <para>Its negation is the "requires a byte boundary" that §2023:13.18.44.3 SR15 compares for a REDEFINES subject
    /// (<c>ResolveRedefinesPass.ScreenRedefinesEntry</c>), so it is public.</para></summary>
    public static bool KeepsPosition(DataItem c) =>
        !c.IsDynamicTable                                       // §2023:8.5.1.9.1 — a dynamic-capacity table is out of line
        && !c.IsAligned                                         // §2023:13.18.1.4 GR1 — an ALIGNED subject never shares
        && !c.AlignedAsLevelOne                                 // §2023:13.18.57.4 GR2d — nor does a group-typed subject
        && !IsSynchronizedBit(c)                                // §2023:13.18.55.4 GR2 — nor a synchronized one
        && IsBitItem(c)
        && (c.IsElementary || c.Children.Count == 0 || KeepsPosition(c.Children[0]));   // §2023:8.5.1.6.3 — a group begins where its first item does

    /// <summary>⛔ THE ONE PLACEMENT DISPATCH: does <paramref name="c"/> continue where the item before it ended
    /// (<see cref="SharesByteWith"/>), or, as a group's first child (<paramref name="prev"/> null), where its group
    /// began (<see cref="KeepsPosition"/>)? False is "the first bit position of the first available byte". The walk,
    /// <see cref="PhaseOf"/> and <see cref="HoldsByteStart"/> all ask it, so the two arms are written once (the dispatch has one spelling).</summary>
    private static bool Continues(DataItem? prev, DataItem c) => prev is null ? KeepsPosition(c) : SharesByteWith(prev, c);

    /// <summary>⛔ THE ONE ANSWER TO "which of these siblings SHARE bytes" (ISO §2023:8.5.1.6.3): a RUN is a maximal
    /// stretch of consecutive same-level bit members — "an elementary bit data item immediately following an
    /// elementary bit data item or bit group item of the same level" — and it is what makes a run's members
    /// occupy ONE image slice instead of one each.
    /// <para>⛔ IT LIVES HERE BECAUSE IT HAS TWO READERS, and it had two SPELLINGS: <c>PhysicalModel</c>'s
    /// physical-field walk (the record-struct / <c>AsImage()</c> lane) computed it, and the compile-time image
    /// SEED — the only composer a Tier-B REDEFINES group ever reaches — did not, so a MIXED bit/character group's
    /// seed padded each bit member to its own byte and every following member shifted. One law,
    /// one computation, two composers.</para>
    /// <para>A REDEFINING sibling is never a run member: it overlays storage its target already placed.</para>
    /// <para>⛔ A run CONTINUES only where <see cref="SharesByteWith"/> says the member shares its predecessor's
    /// byte — the same predicate the extent and offset walks read. The run's image packs its members' carriers
    /// back to back, so a member the placement walks start on a fresh byte (an ALIGNED one, §2023:13.18.1.4 GR1; a
    /// group-typed TYPE subject, §2023:13.18.57.4 GR2d) must LEAD a new run: continuing the run on a same-level test
    /// alone packed <c>05 F PIC 1 USAGE BIT. 05 G PIC 1 USAGE BIT ALIGNED.</c> into ONE byte while
    /// <c>FUNCTION BYTE-LENGTH</c> — the extent walk — counted two.</para></summary>
    public static BitRunMap RunsOf(IEnumerable<DataItem> siblings)
    {
        // ⛔ THE NO-BIT-MEMBER FAST PATH, and it is the same discipline the class header states for the whole
        // walk: without a USAGE BIT member there are no sub-byte runs, so the map is empty BY CONSTRUCTION and
        // the composers behave exactly as they did before runs existed. Both callers run over EVERY sibling list
        // of EVERY program (the physical-field walk and the image seed), and the overwhelming majority of them
        // hold no bit item at all — allocating a dictionary and a set to say so is a cost with nothing to show.
        bool anyBit = false;
        foreach (var s in siblings)
            if (RunMember(s) && s.RedefinesTargetName is null) { anyBit = true; break; }
        if (!anyBit) return BitRunMap.Empty;
        // ⛔ A REDEFINING SIBLING IS TRANSPARENT TO ADJACENCY, exactly as it is to the placement walk (Walk keeps
        // `prev` across it): "immediately following" (§2023:8.5.1.6.3) is asked of the next entry that OCCUPIES storage,
        // because a REDEFINES "allows the same computer storage area to be described by different data description
        // entries" (§2023:13.18.44.1) and adds none. A scan that breaks the run AT the redefiner and starts a new one
        // after it would, for `05 B PIC 1(6). 05 B2 REDEFINES B PIC 1(2). 05 C PIC 1(2).`, lay C at bit 6 (the walk, so
        // FUNCTION LENGTH and every window) but seed and image it as the leader of a run of its own, a byte
        // later — C's VALUE would fall off the end of the group's image.
        var list = new List<DataItem>();
        foreach (var s in siblings)
            if (s.RedefinesTargetName is null) list.Add(s);
        var start = new Dictionary<DataItem, IReadOnlyList<DataItem>>(ReferenceEqualityComparer.Instance);
        var inRun = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        for (int i = 0; i < list.Count; i++)
        {
            if (!RunMember(list[i]) || inRun.Contains(list[i])) continue;
            var run = new List<DataItem> { list[i] };
            for (int j = i + 1; j < list.Count && RunMember(list[j]) && SharesByteWith(list[j - 1], list[j]); j++)
                run.Add(list[j]);
            foreach (var m in run) inRun.Add(m);
            start[list[i]] = run;
        }
        return new BitRunMap(start, inRun);
    }

    /// <summary>A §2023:8.5.1.6.3 RUN member — "an elementary bit data item or bit group item of the same level"
    /// (D20): a bit LEAF, or a GROUP-USAGE BIT group, which contributes its <c>AsBits()</c> carrier and its
    /// exact extent. Only siblings WITHIN a group form runs — level-01 records never share a byte.</summary>
    private static bool RunMember(DataItem x) =>
        !x.IsDynamicTable && (IsBitLeaf(x) || (x.GroupUsage is GroupUsage.Bit && x.Parent is not null));

    /// <summary>The bit positions a §2023:8.5.1.6.3 run MEMBER contributes — a bit leaf's declared boolean positions, a
    /// bit group's exact extent (its as-if PICTURE 1(m) length), times its OCCURS (D20).
    /// <para>⛔ Expressed through <see cref="WidthBits"/> rather than re-reading <c>Pic</c>/<c>AsIfPic</c>: for a
    /// bit item the two spellings are the SAME number by construction (that method's first arm is the bit leaf's
    /// PICTURE length and its group arm is <see cref="ExtentBits"/>, which is exactly what
    /// <see cref="DataItem.AsIfPic"/> reports as §2023:13.18.29.4 GR1b's <c>m</c>), and one spelling means the
    /// per-occurrence extent used as a WIDTH (the Tier-B bit window) and the one used as a STRIDE
    /// (a subscripted bit member) cannot drift apart.</para></summary>
    public static int RunBits(DataItem m) => RecordLayout.ItemSize(RunBitsAt(m, PhaseOf(m)));

    /// <summary><see cref="RunBits"/> for an item whose first bit lies <paramref name="phase"/> bits into a byte of the
    /// record (see <see cref="PhaseOf"/>) — the form <see cref="Walk"/> reads, which already knows where it is.</summary>
    private static long RunBitsAt(DataItem m, int phase) =>
        m.IsDynamicTable ? RoundUpToByte(WidthBitsAt(m, phase))
        : m.Occurs is not { } n || n <= 1 ? WidthBitsAt(m, phase)
        : TableBitsAt(m, n, phase);

    /// <summary>⛔ THE ONE EXTENT OF <paramref name="occurrences"/> OCCURRENCES of a table, in bits — the distance
    /// from its first bit to the end of its last occurrence: every occurrence but the last takes its
    /// <see cref="StrideBits"/>, the last only its <see cref="WidthBits"/>, and no occurrence at all takes none.
    /// <para>The shape is stated in §2023:8.5.1.6.3: its implicit filler is generated "as needed to advance alignment to a
    /// required natural boundary for the next item within that group", and the last occurrence of a table has no
    /// next occurrence to align, so the padding §2023:13.18.1.4 GR2 ("applies to each occurrence of that item") gives an
    /// ALIGNED occurrence is not part of the extent (<see cref="StrideBits"/> carries the same remark). It was
    /// written out THREE times — here, in <c>RecordLayout.MinExtent</c> and in
    /// <c>ReadEmitter.OdoRecordExceedsMaximum</c> — and the OCCURS DEPENDING LENGTH of a bit group needs it
    /// as a fourth, so it is one method now.</para></summary>
    /// <para>⛔ An ITEM's size, so narrowed by <see cref="RecordLayout.ItemSize"/>: <paramref name="occurrences"/> is a count the table
    /// can hold (at most its maximum). A count past it — a search for the largest count a record length admits — is no item's
    /// size and asks <see cref="TableBitsAtCount"/>, which stays in 64 bits .</para>
    public static int TableBits(DataItem table, int occurrences) => RecordLayout.ItemSize(TableBitsAt(table, occurrences, PhaseOf(table)));

    /// <summary><see cref="TableBits"/> at ANY count, a hypothetical one included, in 64 bits and never narrowed: the extent the
    /// table would have at <paramref name="count"/> occurrences.</summary>
    public static long TableBitsAtCount(DataItem table, long count) => TableBitsAt(table, count, PhaseOf(table));

    private static long TableBitsAt(DataItem table, long occurrences, int phase) =>
        occurrences <= 0 ? 0 : RecordLayout.Plus(RecordLayout.Product(StrideBitsAt(table, phase), occurrences - 1), WidthBitsAt(table, phase));

    /// <summary>The filler bits that pad the LAST occurrence of <paramref name="table"/> to its
    /// <see cref="StrideBits"/> and are not part of its <see cref="TableBits"/> extent: zero unless the table's
    /// occurrences stride whole bytes (an ALIGNED table or member, §2023:13.18.1.4 GR2). The amount an OCCURS DEPENDING extent counted as <c>fixed + count × stride</c> must
    /// give back once at least one occurrence exists. Zero for a SYNCHRONIZED table: the unused bits of its last occurrence
    /// are part of the size of the group that contains it (§2023:13.18.55.4 GR2a), as <see cref="Walk"/> counts them.</summary>
    public static int TrailingFillerBits(DataItem table) => IsSynchronizedBit(table) ? 0 : StrideBits(table) - WidthBits(table);

    /// <summary>⛔ THE CHARACTER POSITIONS A §2023:8.5.1.6.3 RUN OCCUPIES in its group's image — its members' bits packed
    /// back to back and rounded up to a byte, because whatever follows the run is "at the first bit position of the
    /// first available byte" (§2023:8.5.1.6.3; a non-bit item or a bit item of another level never shares the run's last
    /// byte). The ONE spelling, read by the physical-field walk (<c>PhysicalModel</c>: the run leader's slice width)
    /// and the §2023:8.5.1.12 atom builder (<c>VariableLengthCompatibility</c>: the run's place in the group's byte
    /// accounting), so the carrier and the atoms that position things inside it cannot disagree.</summary>
    public static int RunCharacters(IReadOnlyList<DataItem> run) => Characters(RunBitsOf(run));

    /// <summary>The bits a §2023:8.5.1.6.3 run's members occupy, back to back (<see cref="RunBits"/> summed through the one size
    /// computation): what the run's carrier packs before its tail filler.</summary>
    public static int RunBitsOf(IEnumerable<DataItem> run) =>
        RecordLayout.ItemSize(run.Aggregate(0L, (bits, m) => RecordLayout.Plus(bits, RunBitsAt(m, PhaseOf(m)))));

    /// <summary>The stem of a stored implicit filler's CLR field name (<see cref="BitFiller.ClrName"/>): an
    /// emitter-fixed stem and a serial, never a COBOL word, so no user word can meet it.
    /// A synthesized CLR name, neutral as an allocated one is
    /// (DESIGN-backend-abstraction §1.1).</summary>
    public const string FillerClrNameStem = "__bf";

    /// <summary>⛔ THE ONE LIST OF AN OWNER GROUP'S IMPLICIT FILLER BIT POSITIONS THAT HAVE STORAGE (ISO §2023:8.5.1.6.3). §2023:8.5.1.6.3 generates implicit filler "as needed to advance alignment to a required natural boundary for
    /// the next item within that group" and "Following a bit data item that is the last data item in a record that is
    /// an alphanumeric group or strongly-typed group item, as needed to increase the number of bits to fill an integral
    /// number of characters", and says the positions "are implicitly described as a filler elementary bit data item". A
    /// filler item is DATA OF THE GROUP — a group move, a READ of a record or a MOVE of a literal to the group writes it
    /// and the next DISPLAY, comparison or WRITE of the group reads it back — so its positions need a home of their own:
    /// one hidden string of boolean positions per entry of this list, a field of the OWNER's record struct (a REDEFINES
    /// class's shared string backing already holds them: its window is the bytes themselves, <see cref="WindowFillersOf"/>).
    /// <para>Two shapes of position are filler, and every composer of the group's bits (the packed run image, the
    /// elementary bit face of a bit group, the compile-time VALUE slicer) reads THIS list:</para>
    /// <list type="bullet">
    ///   <item><see cref="BitFillerKind.RunTail"/> — the positions after the LAST member of a run, up to the byte the next
    ///     item (or the end of the record) starts on. Present only where the group has something to measure them against:
    ///     a bit group's own extent is exact (its NOTE), so no tail follows its LAST run, unless that run is a SYNCHRONIZED item, whose
    ///     unused bits the group's size includes (§2023:13.18.55.4 GR2a). For a run that holds an OCCURS
    ///     DEPENDING table it is the tail of the run at its MAXIMUM count: the stored field holds the positions beyond the
    ///     maximum extent, which no occurrence owns, and a receiving store moves it with the characters it lies in at every
    ///     count (<c>OdoTail.KeepUnused</c>). At a smaller count the bits that complete the current extent's last character
    ///     are NOT filler: §2023:8.5.1.6.3 puts the filler after "the last data item in a record", the table at its maximum, so
    ///     those bits are the first unused occurrence's, which §2023:13.18.38.4 GR7) calls undefined (docs/CONFORMANCE.md USAGE BIT).</item>
    ///   <item><see cref="BitFillerKind.TablePad"/> — the positions §2023:13.18.1.4 GR2 puts BETWEEN the occurrences of an
    ///     ALIGNED table, or of a table whose elements hold an ALIGNED member (<see cref="StrideBits"/> &gt;
    ///     <see cref="WidthBits"/>): every occurrence but the last is padded to its stride.</item>
    /// </list>
    /// <para>The list holds the positions that have a field: not the ones a Tier-B REDEFINES class stores (a REDEFINES
    /// area, an EXTERNAL or BASED record, a LINKAGE area), whose bits are bytes of the class's one string backing
    /// (<see cref="WindowFillersOf"/>).</para></summary>
    public static IReadOnlyList<BitFiller> FillersOf(DataItem owner) => FillerLists.GetValue(owner, ComputeFillersOf);

    /// <summary>The list per owner, computed once: the codec asks it for every run and every strided table of a group, and a
    /// recomputation walks the group's runs and placements each time (compile time would grow with the square of the run count). The model is final when code generation asks (no caller binds).</summary>
    private static readonly System.Runtime.CompilerServices.ConditionalWeakTable<DataItem, IReadOnlyList<BitFiller>> FillerLists = new();

    private static IReadOnlyList<BitFiller> ComputeFillersOf(DataItem owner)
    {
        // The serial names are given in list order, which is the owner's member order: deterministic for the emitter's
        // field declaration and for every composer that asks this method again.
        // A Tier-B class's group has no field for any of them: its bits are bytes of the class's one backing (WindowFillersOf).
        if (InTierBClass(owner)) return [];
        int serial = 0;
        return FillerPositions(owner)
            .Select(p => new BitFiller(p.Kind, p.Subject, FillerClrNameStem + serial++, p.StartBit, p.Bits)).ToList();
    }

    /// <summary>One implicit filler position of an owner, wherever it is stored (<see cref="FillerPositions"/>):
    /// <paramref name="StartBit"/> is relative to the owner (meaningful for a bit group) and <paramref name="RelBit"/> to the
    /// first bit of <paramref name="Subject"/> (the run's leader or the table). WHERE it is stored is the OWNER's fact, not the
    /// position's: an owner a Tier-B REDEFINES class holds (a REDEFINES area, an EXTERNAL or BASED record, a LINKAGE area) has
    /// every one of them as bytes of the class's one string backing (no hidden field; <see cref="WindowFillersOf"/> addresses
    /// them), and any other owner has a hidden field for each (<see cref="FillersOf"/>). A run in an owner outside the class
    /// that holds the class's canonical is the second kind: the canonical's own bits are the backing's, and the run's tail
    /// follows them in the owner's layout.</summary>
    private readonly record struct FillerPosition(BitFillerKind Kind, DataItem Subject, int StartBit, int RelBit, int Bits);

    private static bool InTierBClass(DataItem item) => item.Class is { Tier: RedefinesTier.StringCanonical };

    /// <summary>The implicit filler positions of <paramref name="owner"/> in member order, wherever they are stored: the
    /// padding between the occurrences of a strided table (§2023:13.18.1.4 GR2) and the tail after each run whose extent is a
    /// compile-time count; a run holding an OCCURS DEPENDING table is measured at its maximum count (see
    /// <see cref="FillersOf"/>).</summary>
    private static List<FillerPosition> FillerPositions(DataItem owner)
    {
        var found = new List<FillerPosition>();
        if (!owner.IsGroup) return found;
        var children = owner.Children;
        var runs = RunsOf(children);
        if (ReferenceEquals(runs, BitRunMap.Empty)) return found;
        bool bitOwner = owner.GroupUsage is GroupUsage.Bit;
        int phase = bitOwner ? PhaseOf(owner) : 0;
        var starts = bitOwner ? ChildStarts(owner) : null;
        for (int i = 0; i < children.Count; i++)
        {
            var c = children[i];
            if (c.RedefinesTargetName is not null || !(c.IsGroup || c.IsElementary) || !runs.IsInRun(c)) continue;
            int at = starts?[i] ?? 0;
            // The padding between the occurrences of a strided table (§2023:13.18.1.4 GR2).
            if (HasTablePad(c))
                found.Add(new(BitFillerKind.TablePad, c, at + WidthBits(c), WidthBits(c),
                    RecordLayout.ItemSize(RecordLayout.Product(RecordLayout.Occurrences(c) - 1, StrideBits(c) - WidthBits(c)))));
            if (runs.RunLedBy(c) is not { } run) continue;
            int runBits = RunBitsOf(run);
            int tail;
            if (bitOwner)
            {
                // The tail is the gap to the NEXT run's first position. After the last run it is the gap to the end of the group, whose
                // extent is exact: none, but for a SYNCHRONIZED item, whose unused bits that extent includes (§2023:13.18.55.4 GR2a).
                int last = i;
                for (int j = i; j < children.Count; j++)
                    if (ReferenceEquals(children[j], run[^1])) { last = j; break; }
                int next = last + 1;
                while (next < children.Count && children[next].RedefinesTargetName is not null) next++;
                int end = RecordLayout.ItemSize(starts![last] + RunBitsAt(children[last], (phase + starts[last]) % BitsPerCharacter));
                tail = (next < children.Count ? starts[next] : ExtentBits(owner)) - end;
            }
            else tail = RoundUpToByte(runBits) - runBits;
            if (tail > 0) found.Add(new(BitFillerKind.RunTail, run[0], at + runBits, runBits, tail));
        }
        return found;
    }

    /// <summary>⛔ THE IMPLICIT FILLER OF A GROUP A TIER-B CLASS STORES, AS THE ELEMENTARY BIT ITEMS IT IS (ISO §2023:8.5.1.6.3).
    /// In a REDEFINES area, an EXTERNAL or BASED record or a LINKAGE area the group's bits,
    /// filler included, are bytes of the class's string backing, so <see cref="FillersOf"/> has no field for them; a
    /// statement that treats the filler as the items §2023:8.5.1.6.3 says it is (INITIALIZE ... WITH FILLER, §2023:14.9.20.4 GR5a.2)
    /// addresses it as a window of the backing (<see cref="BitFiller.GapItem"/>). A run's tail is one item; the pad between
    /// the occurrences of a strided table is one item per gap (n - 1 of them: each is its own item in the standard), listed
    /// as the FIRST gap and the count, so a statement walks them with the table's own occurrence displacement (one loop at
    /// run time, never one statement per gap: a table of a million occurrences has a million gaps). Empty for an owner the
    /// class does not store.</summary>
    public static IReadOnlyList<WindowFiller> WindowFillersOf(DataItem owner)
    {
        var items = new List<WindowFiller>();
        if (!InTierBClass(owner)) return items;
        foreach (var p in FillerPositions(owner))
            items.Add(p.Kind is BitFillerKind.RunTail
                ? new WindowFiller(p.Subject, BitFiller.GapItem(p.Subject, p.Subject.ClassBitOffset + p.RelBit, p.Bits), Gaps: 0)
                : new WindowFiller(p.Subject, BitFiller.GapItem(p.Subject, p.Subject.ClassBitOffset + WidthBits(p.Subject), StrideBits(p.Subject) - WidthBits(p.Subject)),
                    Gaps: p.Subject.Occurs!.Value - 1));
        return items;
    }

    /// <summary>Whether <paramref name="table"/> has stored padding BETWEEN its occurrences (§2023:13.18.1.4 GR2): more than one
    /// occurrence, each padded to a stride wider than its width. THE one predicate of the TablePad list entry, so the list
    /// (<see cref="FillersOf"/>) and every composer that asks whether a table is strided (<c>BitImageCodec.BitCarrierOf</c>)
    /// agree: a one-occurrence table has no gap to store, whatever its stride.</summary>
    public static bool HasTablePad(DataItem table) =>
        table.Occurs is > 1 && StrideBits(table) > WidthBits(table);

    /// <summary>The stored trailing filler of <paramref name="run"/>, or null when it has none.</summary>
    public static BitFiller? RunTailOf(IReadOnlyList<DataItem> run)
    {
        if (run[0].Parent is not { } owner) return null;
        foreach (var f in FillersOf(owner))
            if (f.Kind is BitFillerKind.RunTail && ReferenceEquals(f.Subject, run[0])) return f;
        return null;
    }

    /// <summary>The stored padding between the occurrences of table <paramref name="table"/>, or null when it has none.</summary>
    public static BitFiller? TablePadOf(DataItem table)
    {
        if (table.Parent is not { } owner) return null;
        foreach (var f in FillersOf(owner))
            if (f.Kind is BitFillerKind.TablePad && ReferenceEquals(f.Subject, table)) return f;
        return null;
    }

    /// <summary>The bits the §2023:8.5.1.6.3 run <paramref name="item"/> CONTINUES places before it: the
    /// <see cref="RunBits"/> of the run's earlier members (zero when <paramref name="item"/> leads its run or is in
    /// none). The run is ONE slice of its group's image, at the leader's field (<c>PhysicalModel.Physical.BitRun</c>), so
    /// an item that continues one starts that many bits into the slice: an OCCURS DEPENDING table that continues a run
    /// shares the run's characters, and its tail is measured from the run's start (<c>OdoModel.FixedImageTail</c>).
    /// Read off <see cref="RunsOf"/>, the one run law.</summary>
    public static int BitsBeforeInRun(DataItem item)
    {
        if (item.Parent is not { } parent || RunsOf(parent.Children).RunOf(item) is not { } run) return 0;
        return run.Any(m => ReferenceEquals(m, item)) ? RunBitsOf(run.TakeWhile(m => !ReferenceEquals(m, item))) : 0;
    }

    /// <summary>True when every member of a §2023:8.5.1.6.3 run spans a whole number of bytes per occurrence, so no two
    /// members SHARE a byte and each one starts on a byte boundary — the run is then laid out exactly as the plain
    /// per-item byte sum lays it out (a bit leaf's <see cref="DataItem.ByteWidth"/> is <c>ceil(n / 8)</c>, which is
    /// exact when <c>n</c> is a multiple of 8), and every member keeps a relative byte position of its own. A run that
    /// is not byte-granular has members that start inside a byte, which no byte position names.</summary>
    public static bool IsByteGranular(IReadOnlyList<DataItem> run)
    {
        foreach (var m in run)
            if (WidthBits(m) % BitsPerCharacter != 0) return false;
        return true;
    }

    /// <summary>True for a table of bit items whose occurrences are not each a whole number of bytes, so two of them share a byte
    /// (§2023:8.5.1.6.3) and no byte offset and byte width name one of them.</summary>
    public static bool OccurrencesShareBytes(DataItem item) =>
        item.Occurs is > 1 && IsBitItem(item) && StrideBits(item) % BitsPerCharacter != 0;

    /// <summary>The bit extent of one item PER OCCURRENCE — a bit leaf's declared boolean-position count, else the
    /// item's byte extent expressed in bits. A group defers to <see cref="ExtentBits"/> so a nested bit run is laid
    /// out by the same rules (§2023:8.5.1.6.3 applies "within that group" at every level).
    /// <para>⛔ This is a WIDTH, not a STRIDE. For an ALIGNED multiple-occurrence item the two differ — use
    /// <see cref="StrideBits"/> wherever the number multiplies a subscript.</para></summary>
    public static int WidthBits(DataItem item) => RecordLayout.ItemSize(WidthBitsAt(item, PhaseOf(item)));

    private static long WidthBitsAt(DataItem item, int phase) =>
        IsBitLeaf(item) ? item.Pic!.Length
        : item.IsElementary ? RecordLayout.Product(item.ElementaryByteWidth, BitsPerCharacter)
        : ExtentBitsAt(item, phase);

    /// <summary>
    /// ⛔ THE ONE SUBSCRIPT STRIDE in bits — the distance from one occurrence's first bit to the next
    /// occurrence's first bit. Equal to <see cref="WidthBits"/> for everything except an item whose layout depends on
    /// where in a byte it begins (<see cref="HoldsByteStart"/>), which is exactly what <b>§2023:13.18.1.4 GR2</b> requires:
    /// "An ALIGNED clause specified for a multiple-occurrence data item applies to each occurrence of that item" — so
    /// EVERY occurrence, not just the first, puts the subject at "the first bit of the first available byte boundary"
    /// (GR1), and the stride is the per-occurrence width rounded up to a byte.
    ///
    /// <para>⛔ <b>That includes an ALIGNED MEMBER of a table element</b>: an item subordinate to an
    /// OCCURS entry has an occurrence per occurrence of the entry (§2023:13.18.63.4 GR9) speaks of "every occurrence" of
    /// such an item), so GR2 binds it too. A bit group <c>SUB OCCURS 3</c> holding <c>SA PIC 1. TA PIC 1(5) ALIGNED</c>
    /// that begins at bit 2 is 11 bits (SA 2, filler 3-7, TA 8-12); a stride of 11 started the second occurrence at
    /// bit 13 and its TA at bit 19, inside a byte. A whole-byte stride (16) starts every occurrence at the phase of the
    /// first, so every occurrence's TA is on a byte and every occurrence has the one length of "the subject of the
    /// entry" (§2023:13.18.38.4 GR7). The filler that pads an occurrence to the stride lies between occurrences, like the
    /// implicit FILLER §2023:13.18.55.4 GR8b generates "for each occurrence" of a synchronized table — the DETERMINATION
    /// recorded in <c>docs/CONFORMANCE.md</c> (USAGE BIT).</para>
    ///
    /// <para>Because the two coincide for every item with no such member, converting a call site from
    /// <see cref="WidthBits"/> to this method is provably byte-identical for every program that writes no ALIGNED
    /// clause and no byte-starting member in a bit table, which is the same discipline the class header records for
    /// gating the bit walk on <c>HasBitDescendant</c>.</para>
    ///
    /// <para>⚠ The trailing filler of the LAST occurrence is NOT part of the item's extent: §2023:8.5.1.6.3 generates
    /// implicit filler "as needed to advance alignment to a required natural boundary for the NEXT item", so a
    /// same-level bit item following an ALIGNED table still starts at the next BIT position after the final
    /// occurrence. <see cref="RunBits"/> therefore counts <c>stride × (n−1) + width</c>, not <c>stride × n</c>;
    /// the group's own tail filler is rule 4's round-up, applied once by <see cref="ExtentBits"/>.</para>
    /// </summary>
    public static int StrideBits(DataItem item) => RecordLayout.ItemSize(StrideBitsAt(item, PhaseOf(item)));

    private static long StrideBitsAt(DataItem item, int phase) =>
        HoldsByteStart(item) ? RoundUpToByte(WidthBitsAt(item, phase)) : WidthBitsAt(item, phase);

    /// <summary>True when WHERE IN A BYTE an occurrence of <paramref name="item"/> begins changes its layout: the item,
    /// or a member of it at any depth, is placed at "the first bit position of the first available byte"
    /// (§2023:8.5.1.6.3): an ALIGNED subject (§2023:13.18.1.4 GR1), a SYNCHRONIZED one (§2023:13.18.55.4 GR2), a group-typed TYPE
    /// subject (§2023:13.18.57.4 GR2d), a group
    /// whose first item is one (<see cref="KeepsPosition"/>), or a member that does not share its predecessor's byte.
    /// Such an occurrence is a whole number of bytes from its first bit to the same bit of the next one
    /// (<see cref="StrideBits"/>), so every occurrence begins at the same phase as the first and lays out as the first
    /// does. An item with no such member is packed bit by bit wherever it begins, so its stride is its
    /// width. A non-bit item answers false: its width is already a whole number of bytes. A dynamic-capacity table's
    /// own flag is not asked: it places the table against its NEIGHBOURS (§2023:8.5.1.9.1 SR3), not one occurrence against
    /// the next.</summary>
    private static bool HoldsByteStart(DataItem item)
    {
        if (item.IsAligned || item.AlignedAsLevelOne) return true;   // §2023:13.18.1.4 GR1 / GR2; §2023:13.18.57.4 GR2d
        if (IsSynchronizedBit(item)) return true;                    // §2023:13.18.55.4 GR8a — each occurrence
        if (!IsBitItem(item) || item.IsElementary) return false;
        DataItem? prev = null;
        foreach (var c in item.StorageChildren)                         // a redefiner overlays its target, places nothing (§2023:13.18.44)
        {
            if (!Continues(prev, c)) return true;                       // the walk rounds it up to a byte
            if (HoldsByteStart(c)) return true;
            prev = c;
        }
        return false;
    }

    /// <summary>
    /// The total bit extent of <paramref name="group"/> — the §2023:8.5.1.6.3 cursor walk over its NON-redefining
    /// children (a redefining child overlays its target and adds no storage, §2023:13.18.44).
    ///
    /// <para>The four placement rules, in the order the standard states them:</para>
    /// <list type="number">
    ///   <item>A bit item <b>immediately following an elementary bit data item or bit group item OF THE SAME
    ///         LEVEL</b> goes at the next bit position — the ONLY case that shares a byte.</item>
    ///   <item>Any OTHER bit item is aligned "at the first bit position of the first available byte" — after a
    ///         character item, after a bit item of a DIFFERENT level, or as the group's first item.</item>
    ///   <item>A non-bit item advances to its natural boundary first; the skipped bits are §2023:8.5.1.6.3's implicit
    ///         filler "as needed to advance alignment to a required natural boundary for the next item".</item>
    ///   <item>A trailing partial byte is filled: "Following a bit data item that is the last data item in a
    ///         record that is an alphanumeric group or strongly-typed group item, as needed to increase the number
    ///         of bits to fill an integral number of characters." §2023:13.18.29.4 GR3 makes every group without a
    ///         GROUP-USAGE clause an alphanumeric group item, so this fires for all of them.</item>
    /// </list>
    /// <para>⚠ Every filler bit counted above is REQUIRED to be counted by <b>§2023:15.50.4 RV5</b> ("the returned
    /// length shall include the number of implicit FILLER positions"). It is counted by construction — the cursor
    /// advances through filler rather than skipping it.</para>
    /// <para>⚠ The NOTE under the trailing-filler rule excludes "the end of a record that is entirely a bit group,
    /// the end of a level 77 item, or the end of a level 1 elementary item" — which is why an ELEMENTARY bit item
    /// never comes through here and keeps its exact bit count (see <see cref="WidthBits"/>).</para>
    /// </summary>
    public static int ExtentBits(DataItem group) => RecordLayout.ItemSize(ExtentBitsAt(group, PhaseOf(group)));

    /// <summary><see cref="ExtentBits"/> in 64 bits, the form the size computation reads (<see cref="RecordLayout.ExactImageWidth"/>), so a
    /// bit group past the limit is measured, never wrapped.</summary>
    public static long ExactExtentBits(DataItem group) => ExtentBitsAt(group, PhaseOf(group));

    private static long ExtentBitsAt(DataItem group, int phase)
    {
        long cursor = Walk(group, phase, null);
        // Rule 4 — the trailing filler: stated for "a record that is an alphanumeric group or strongly-typed group
        // item" (§2023:13.18.29.4 GR3 makes every group WITHOUT a GROUP-USAGE clause alphanumeric), and its NOTE excludes
        // "the end of a record that is entirely a bit group" — so a GROUP-USAGE BIT group (D20) keeps its EXACT
        // bit extent (its PICTURE 1(m) length, §2023:15.50.4 RV1); its character OCCUPANCY is still Characters(extent).
        return group.GroupUsage is GroupUsage.Bit ? cursor : RoundUpToByte(cursor);
    }

    /// <summary>
    /// ⛔ WHERE IN A BYTE OF THE RECORD <paramref name="item"/> BEGINS, in bits (0..7) — the origin every
    /// byte-boundary rule inside a bit group is counted from. §2023:8.5.1.6.3 starts "a bit group item immediately
    /// following a bit group item or elementary bit data item of the same level" at "the next bit position in
    /// storage", so a GROUP-USAGE BIT group can begin in the middle of a byte, and "the alignment of the start of a
    /// group item and the alignment of the first item within that group, when the first item is a bit data item, are
    /// at the same bit position in storage": its first member begins there too. Any other bit item is "at the first
    /// bit position of the first available byte" and an ALIGNED subject is (§2023:13.18.1.4 GR1) "aligned on the first
    /// bit of the first available byte boundary" — a byte boundary of the RECORD, not of the group it sits in. So
    /// the group's walk starts its cursor at this phase and rounds up to the record's bytes (for example
    /// <c>05 BA PIC 1(2). 05 SUB GROUP-USAGE BIT. 10 SA PIC 1. 10 TA PIC 1(5) ALIGNED</c> puts TA at record bit 8,
    /// bit 6 of SUB — not bit 8 of SUB, which is record bit 10).
    /// <para>Only a GROUP-USAGE BIT group can begin mid-byte (a leaf has no interior, and a group that is not a bit
    /// group never shares a byte with its predecessor, <see cref="SharesByteWith"/>), so every other item answers 0
    /// without a walk. The phase is read off the parent's walk at the parent's own phase: the recursion climbs only
    /// through enclosing bit groups, and <see cref="Walk"/> passes the phase it already knows down, never asking
    /// this method again. A table of bit groups is laid out as its FIRST occurrence, and that is exact: a group whose
    /// layout depends on its phase strides whole bytes (<see cref="StrideBits"/>), so every occurrence
    /// begins at the first one's phase, and a group whose layout does not is packed bit by bit at any phase.</para>
    /// </summary>
    private static int PhaseOf(DataItem item)
    {
        if (item.GroupUsage is not GroupUsage.Bit || item.Parent is not { } parent) return 0;
        var siblings = parent.Children;
        int at = -1;
        for (int i = 0; i < siblings.Count && at < 0; i++)
            if (ReferenceEquals(siblings[i], item)) at = i;
        if (at < 0) return 0;
        if (item.RedefinesTargetName is null)
        {
            // The two cheap answers, so a walk is paid only by a group that really continues a predecessor's byte.
            DataItem? prev = null;
            for (int i = at - 1; i >= 0 && prev is null; i--)
                if (siblings[i].RedefinesTargetName is null) prev = siblings[i];
            if (!Continues(prev, item)) return 0;                                               // a byte of its own
            if (prev is null) return PhaseOf(parent);                                           // begins where its group does
        }
        int parentPhase = PhaseOf(parent);
        var starts = new long[siblings.Count];
        Walk(parent, parentPhase, starts);
        return starts[at] < 0 ? 0 : (int)((parentPhase + starts[at]) % BitsPerCharacter);
    }

    /// <summary>The start-bit offset of DIRECT child <paramref name="child"/> within <paramref name="group"/>,
    /// by the same four placement rules as <see cref="ExtentBits"/> — one walk, one law (
    /// §2023:14.9.4.3 SR6/SR8 ask whether a BY REFERENCE bit argument "is aligned on a byte boundary"). A
    /// redefining child overlays its target (§2023:13.18.44.4 GR1), so its offset IS the target's: the one
    /// <see cref="DataItem.RedefinesTarget"/> the LinkRedefinitions pass set, never the written data-name-2 matched again
    /// here (DESIGN-listing.md section 6.7.1), so the link runs before any pass that measures an item. Returns -1 when the
    /// child is not <paramref name="group"/>'s, and for a redefiner whose overlay chain does not reach a non-redefining
    /// sibling: one read before the LinkRedefinitions pass linked it (no pass measures that early; the pass reports and clears
    /// a clause whose data-name-2 it finds nowhere, so after it no redefiner is unlinked) or a chain longer than the walk
    /// follows. Callers must not reject on -1.</summary>
    public static int StartBitWithin(DataItem group, DataItem child)
    {
        var children = group.Children;
        for (int i = 0; i < children.Count; i++)
            if (ReferenceEquals(children[i], child)) return ChildStarts(group)[i];
        return -1;
    }

    /// <summary>The start bit of <paramref name="item"/> within its level-01 record: the §2023:8.5.1.6.3 placement
    /// (<see cref="StartBitWithin"/>) summed over its parent chain, with every OCCURS level at its FIRST occurrence; null when a
    /// link of the chain is unmodelled. A redefining item starts where its target does (§2023:13.18.44.4 GR1).</summary>
    public static long? StartBitInRecord(DataItem item)
    {
        long bit = 0;
        for (var d = item; d.Parent is { } parent; d = parent)
        {
            int within = StartBitWithin(parent, d);
            if (within < 0) return null;
            bit += within;
        }
        return bit;
    }

    /// <summary>The start bit of <paramref name="item"/> within its level-01 record at the occurrence the integer-literal
    /// <paramref name="occurrence"/> subscripts select, outermost first: <see cref="StartBitInRecord(DataItem)"/> plus, for each OCCURS
    /// level, the occurrences before the selected one, each the level's stride (<see cref="StrideBits"/> for a usage bit table, whole
    /// bytes for any other). The caller has screened the subscripts (<c>DataBinder.ScreenOperandOccurrence</c>).</summary>
    public static long? StartBitInRecord(DataItem item, IReadOnlyList<int> occurrence)
    {
        if (StartBitInRecord(item) is not { } bit) return null;
        var levels = occurrence.Count == 0 ? [] : item.SubscriptLevels();
        for (int i = 0; i < levels.Count && i < occurrence.Count; i++)
            bit += (occurrence[i] - 1L) * (IsBitItem(levels[i]) ? StrideBits(levels[i])
                : RecordLayout.ExactPhysicalOccurrenceWidth(levels[i]) * (long)BitsPerCharacter);
        return bit;
    }

    /// <summary>⛔ EVERY DIRECT CHILD'S start bit RELATIVE to <paramref name="group"/>, in <c>group.Children</c>
    /// order, from <see cref="Walk"/> — the one §2023:8.5.1.6.3 placement. A redefining child's entry is its target's
    /// (§2023:13.18.44.4 GR1); -1 marks an unresolvable overlay chain, exactly as <see cref="StartBitWithin"/> reports
    /// it. The REDEFINES-class walk (<c>DataBinder.AssignClassOffsets</c>) adds the group's own absolute bit
    /// offset to each — it must not run a cursor of its own.</summary>
    public static int[] ChildStarts(DataItem group)
    {
        var starts = new long[group.Children.Count];
        Walk(group, PhaseOf(group), starts);
        return [.. starts.Select(s => s < 0 ? -1 : RecordLayout.ItemSize(s))];
    }

    /// <summary>
    /// ⛔ THE ONE §2023:8.5.1.6.3 CURSOR WALK over a group's DIRECT children — <see cref="ExtentBits"/>,
    /// <see cref="StartBitWithin"/> and <see cref="ChildStarts"/> all read it, so a placement is written once. It had
    /// THREE copies of the loop: the third, in <c>DataBinder.AssignClassOffsets</c>, started its
    /// cursor at the group's ABSOLUTE bit offset and rounded THAT up to a byte before the first child, so a bit group
    /// placed at bit 1 of a byte (§2023:8.5.1.6.3 — "a bit group item immediately following … elementary bit data item …
    /// of the same level") put its first member at bit 8 instead of bit 1, against "the alignment of the start of a
    /// group item and the alignment of the first item within that group, when the first item is a bit data item, are
    /// at the same bit position in storage". The cursor here is RELATIVE to the group's start, so the first child is
    /// at 0 whatever the group's own offset; callers add their origin.
    /// <para>⛔ The STARTS and the returned extent are relative, but every byte-boundary round-up is of the RECORD
    /// (<paramref name="phase"/> = <see cref="PhaseOf"/> the group: where in a byte the group begins).</para>
    /// <para>When <paramref name="starts"/> is non-null it receives each child's start bit relative to the group;
    /// a child that REDEFINES a sibling takes its target's start, or -1 when the target is not among the siblings.
    /// Returns the cursor after the last non-redefining child, before rule 4's trailing filler.</para></summary>
    private static long Walk(DataItem group, int phase, long[]? starts)
    {
        var children = group.Children;
        long cursor = phase;   // counted from a byte of the RECORD (PhaseOf), so RoundUpToByte is the record's byte boundary
        DataItem? prev = null;
        for (int i = 0; i < children.Count; i++)
        {
            var c = children[i];
            if (c.RedefinesTargetName is not null) continue;   // overlays its target — no advance (§2023:13.18.44)

            // Rule 1 vs 2 (and §2023:13.18.1.4 GR1) — ONE predicate.
            if (!Continues(prev, c)) cursor = RoundUpToByte(cursor);   // rules 2 and 3 — same advance, different reasons
            if (starts is not null) starts[i] = cursor - phase;
            cursor = RecordLayout.Plus(cursor, RunBitsAt(c, (int)(cursor % BitsPerCharacter)));   // width, or the whole-byte stride × (n−1) + width (GR2)
            if (IsSynchronizedBit(c)) cursor = RoundUpToByte(cursor);   // the rest of its byte is no other item's (§2023:13.18.55.4 GR2)
            prev = c;
        }
        if (starts is null) return cursor - phase;
        // A redefining child begins at its target's first position (§2023:13.18.44.4 GR1). §2023:13.18.44.3 SR17 bars a
        // dynamic item under REDEFINES, so chasing the overlay chain terminates.
        for (int i = 0; i < children.Count; i++)
        {
            if (children[i].RedefinesTargetName is null) continue;
            long at = -1;
            var c = children[i];
            for (int hops = 0; hops < 64 && c.RedefinesTargetName is not null; hops++)
            {
                // The target the LinkRedefinitions pass resolved (§2023:13.18.44.3 SR4: a preceding sibling), never the written name
                // matched again here: the model reads the symbol the table resolved (DESIGN-listing.md section 6.7.1).
                int t = c.RedefinesTarget is { } target ? IndexOf(children, target) : -1;
                if (t < 0) break;
                c = children[t];
                if (c.RedefinesTargetName is null) at = starts[t];
            }
            starts[i] = at;
        }
        return cursor - phase;
    }

    private static int IndexOf(IReadOnlyList<DataItem> siblings, DataItem sibling)
    {
        for (int i = 0; i < siblings.Count; i++)
            if (ReferenceEquals(siblings[i], sibling)) return i;
        return -1;
    }

    /// <summary>The next byte boundary at or after <paramref name="bits"/> — "the first bit position of the first
    /// available byte" (§2023:8.5.1.6.3), and equally the implicit-filler advance to a natural boundary. Already
    /// byte-aligned input is returned unchanged, so no phantom filler byte is generated.</summary>
    public static int RoundUpToByte(int bits) => RecordLayout.ItemSize(RoundUpToByte((long)bits));

    private static long RoundUpToByte(long bits) =>
        bits == long.MaxValue ? bits : (bits + BitsPerCharacter - 1) / BitsPerCharacter * BitsPerCharacter;

    /// <summary>The bit offset of <paramref name="item"/> within <paramref name="ancestor"/> — the sum of each
    /// intervening level's <see cref="StartBitWithin"/> placement, so a DEEP descendant is located by the same four
    /// rules as a direct child. Returns -1 when any level cannot be resolved (an unmodelled overlay chain, or
    /// <paramref name="item"/> not being a descendant); callers must not compute a layout from -1.
    /// <para>⛔ This is the honest "fixed prefix" for an OCCURS DEPENDING extent over a bit-bearing subtree
    /// (§2023:13.18.38.4 GR8 read through §2023:8.5.1.6.3), and it is NOT <c>ExtentBits(ancestor) − elem × max</c>: rule 4's
    /// trailing filler belongs AFTER the variable tail, so subtracting the tail from a byte-rounded total charges
    /// the filler to the prefix. The group's own filler is recovered by taking the CEILING of the current extent
    /// (<see cref="Characters"/>), which is what rule 4 says it is.</para></summary>
    public static int StartBitOf(DataItem ancestor, DataItem item)
    {
        int off = 0;
        for (DataItem? n = item; !ReferenceEquals(n, ancestor); n = n.Parent)
        {
            if (n?.Parent is not { } parent) return -1;
            int at = StartBitWithin(parent, n);
            if (at < 0) return -1;
            off = RecordLayout.Advance(off, at);
        }
        return off;
    }

    /// <summary>⛔ THE STORAGE AREA OF <c>RENAMES data-name-2 THROUGH data-name-3</c> IN A RECORD THAT HOLDS A BIT ITEM, in bits of
    /// <paramref name="root"/>: from <paramref name="from"/>'s first bit to the end of <paramref name="thru"/>'s run. §2023:8.5.1.6.3 packs same-level
    /// bit items into shared bytes, so the record's character offset walk (each bit item its own <see cref="DataItem.ByteWidth"/>) does not see where
    /// the area begins or ends; this does. Null for a record with no bit item (whose character walk is exact) and for a layout not resolved.
    /// §2023:13.18.45.3 SR10 requires the area to be an integral number of bytes, and §2023:13.18.45.4 GR2 makes data-name-1 the alphanumeric group
    /// item over it.</summary>
    public static (int StartBit, int Bits)? RenamesArea(DataItem root, DataItem from, DataItem thru)
    {
        if (!root.HasBitDescendant) return null;
        int fromBit = StartBitOf(root, from), thruBit = StartBitOf(root, thru);
        if (fromBit < 0 || thruBit < 0) return null;
        return (fromBit, thruBit + RunBits(thru) - fromBit);
    }

    /// <summary>The character positions a bit extent occupies — the ceiling, which is also the shape
    /// <b>§2023:15.50.4 RV9</b> requires ("if argument-1 does not occupy an integral number of positions, the returned
    /// value is rounded to the next larger integer value"). With rule 4 above the extent is already integral for a
    /// group; the ceiling is what makes an ELEMENTARY bit item's character occupancy right.</summary>
    public static int Characters(int bits) => (int)Characters((long)bits);   // at most int.MaxValue / 8 + 1: always an int

    /// <summary><see cref="Characters(int)"/> in 64 bits.</summary>
    public static long Characters(long bits) => bits == long.MaxValue ? bits : (bits + BitsPerCharacter - 1) / BitsPerCharacter;
}

/// <summary>What kind of implicit filler a <see cref="BitFiller"/> is — see <see cref="BitLayout.FillersOf"/>.</summary>
internal enum BitFillerKind
{
    /// <summary>The positions after the last member of a run, up to the byte the next item starts on (§2023:8.5.1.6.3).</summary>
    RunTail,
    /// <summary>The positions between the occurrences of a strided table (§2023:13.18.1.4 GR2).</summary>
    TablePad,
}

/// <summary>⛔ ONE STORED IMPLICIT FILLER of an owner group (ISO §2023:8.5.1.6.3 — "implicitly described as a filler
/// elementary bit data item"): <paramref name="Subject"/> is the run's LEADER (<see cref="BitFillerKind.RunTail"/>)
/// or the table (<see cref="BitFillerKind.TablePad"/>) it follows; <paramref name="ClrName"/> is the CLR name of the hidden
/// string field of the owner's record struct that holds its <paramref name="Bits"/> boolean positions (an emitter-fixed
/// name, <see cref="BitLayout.FillerClrNameStem"/> and a serial); <paramref name="StartBit"/> is where it begins relative to the
/// owner's first bit (meaningful for a bit group, whose bit face is its own area — the other owners compose by run).</summary>
internal sealed record BitFiller(BitFillerKind Kind, DataItem Subject, string ClrName, int StartBit, int Bits)
{
    private DataItem? _item;

    /// <summary>⛔ THE FILLER AS THE ELEMENTARY BIT DATA ITEM §2023:8.5.1.6.3 SAYS IT IS ("implicitly described as a filler
    /// elementary bit data item"): a nameless boolean item of <see cref="Bits"/> positions whose <see cref="DataItem.ClrName"/>
    /// is the filler's own hidden field (<see cref="ClrName"/>), so a statement that walks a group's elementary items
    /// as receivers (INITIALIZE ... WITH FILLER, §2023:14.9.20.4 GR5a.2) reaches it through the ordinary place cursor and the ordinary MOVE, with no
    /// second storage law. It is in no <c>Children</c> list: the owner's layout is the
    /// <see cref="BitLayout.FillersOf"/> list's, never this item's.</summary>
    public DataItem Item => _item ??= new DataItem
    {
        Level = Subject.Level,
        ClrName = ClrName,
        Pic = new PicInfo(PicCategory.Boolean, Usage.Bit, Length: Bits, Digits: 0, Scale: 0, Signed: false),
        Parent = Subject.Parent,
    };

    /// <summary>⛔ ONE GAP OF A TIER-B CLASS'S IMPLICIT FILLER AS THE ELEMENTARY BIT DATA ITEM §2023:8.5.1.6.3 SAYS IT IS: a nameless
    /// boolean item of <paramref name="bits"/> positions that starts <paramref name="classBit"/> bits into the class's one
    /// string backing (<see cref="DataItem.ClassBitOffset"/>), so the ordinary view cursor and window builder address it
    /// like any other bit member of the class (<see cref="BitLayout.WindowFillersOf"/>). It is in no <c>Children</c> list.</summary>
    public static DataItem GapItem(DataItem subject, int classBit, int bits) => new()
    {
        Level = subject.Level,
        ClrName = "",
        Pic = new PicInfo(PicCategory.Boolean, Usage.Bit, Length: bits, Digits: 0, Scale: 0, Signed: false),
        Parent = subject.Parent,
        Class = subject.Class,
        ClassBitOffset = classBit,
        ClassOffset = classBit / BitLayout.BitsPerCharacter,
    };
}

/// <summary>One implicit filler a Tier-B class stores (<see cref="BitLayout.WindowFillersOf"/>): <paramref name="Item"/> is the
/// elementary bit item at the FIRST of its positions (<see cref="BitFiller.GapItem"/>), <paramref name="Subject"/> the run's
/// leader or the table it follows. <paramref name="Gaps"/> is zero for a run's tail (the one item) and, for the pad of a
/// strided table, how many gaps there are (occurrences - 1): gap k (zero-based) is <paramref name="Item"/> displaced by k
/// occurrences of <paramref name="Subject"/>, which is where a cursor that indexes the table and then takes the item stands.</summary>
internal sealed record WindowFiller(DataItem Subject, DataItem Item, int Gaps);

/// <summary>The §2023:8.5.1.6.3 bit RUNS of one sibling list — see <see cref="BitLayout.RunsOf"/>. A run is keyed by
/// the member that LEADS it; every member of a run (leader included) answers true to
/// <see cref="IsInRun"/>, so a composer emits the run's whole slice at the leader and nothing at the
/// continuations, exactly as <c>PhysicalModel.Physical.BitRun</c> / <c>Width 0</c> express it.</summary>
internal sealed class BitRunMap(IReadOnlyDictionary<DataItem, IReadOnlyList<DataItem>> start, IReadOnlySet<DataItem> inRun)
{
    /// <summary>The map of a sibling list with no <c>USAGE BIT</c> member — shared, because that is nearly every
    /// sibling list in nearly every program and the answer carries no state.</summary>
    public static readonly BitRunMap Empty =
        new(new Dictionary<DataItem, IReadOnlyList<DataItem>>(), new HashSet<DataItem>());

    /// <summary>The run this item LEADS, or null when it leads none (a continuation, or not a bit member).</summary>
    public IReadOnlyList<DataItem>? RunLedBy(DataItem item) => start.TryGetValue(item, out var r) ? r : null;

    /// <summary>The run this item belongs to, as its leader or as a continuation, or null when it is in none.</summary>
    public IReadOnlyList<DataItem>? RunOf(DataItem item) =>
        !inRun.Contains(item) ? null : start.Values.First(r => r.Contains(item, ReferenceEqualityComparer.Instance));

    /// <summary>True when this item belongs to a run — as its leader or as a continuation.</summary>
    public bool IsInRun(DataItem item) => inRun.Contains(item);
}
