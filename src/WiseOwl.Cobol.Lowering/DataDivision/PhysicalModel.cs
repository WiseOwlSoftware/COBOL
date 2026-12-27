// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>The memoized physical-field model of the DATA DIVISION: which C# fields a group or the root forest actually
/// emits (REDEFINES views collapse to their class backing) and each field's image-width contribution. The
/// memoization keeps the emission of nested groups linear in the DATA DIVISION, where recomputing each group's fields
/// at every level would be exponential (CCVS tests nest about 49 levels deep).
/// <para>A layout of the declaration alone. A field's initializer is not part of it: it varies with
/// the occurrence context, the seed recipe, the OPTIONS clause in force and the activation's LOCAL-STORAGE roots, so it
/// is asked of <see cref="FieldInitializer.InitOf"/> where a field is written. Holding it here would make this layout
/// depend on both initializers, which depend on it (a four-type cycle closed by set-once <c>null!</c> properties) and
/// force the memo key to carry all four contexts. The layout sits below both
/// initializers and takes only the emit context.</para></summary>
internal sealed class PhysicalModel(EmitContext ctx)
{
    /// <summary>Memoized physical-field list per group item: the cache that keeps the nested-group emission linear (a
    /// group's width is its children's, recursively). Keyed by the group's identity alone: every member of a
    /// <see cref="Physical"/> is a property of the declaration. The root forest is cached separately in
    /// <see cref="_rootPhysCache"/>.</summary>
    private readonly Dictionary<DataItem, IReadOnlyList<Physical>> _physCache = new(ReferenceEqualityComparer.Instance);
    private IReadOnlyList<Physical>? _rootPhysCache;

    /// <summary>A field that physically appears in the emitted C#: an item's own field, OR a REDEFINES class's single
    /// character area (which replaces all the class's members). A REDEFINES <i>view</i> yields no physical field
    /// (ISO §2023:13.18.44; never two stored fields per storage area).
    /// One emitted struct field. <paramref name="Width"/> is the field's TOTAL contribution to its group's
    /// character image: element-image-width × <paramref name="Occurs"/> for a fixed-OCCURS table, else the item's own
    /// image width. <paramref name="Occurs"/> is the fixed occurrence count (0 = not a table), so the image facility
    /// knows to concat/distribute across the array's elements. <paramref name="Source"/> is the item whose storage the
    /// field is the storage of: the item itself, or the canonical of a Tier-B class whose backing it is; null on a stored implicit
    /// filler (<paramref name="FillerBits"/>). It is what <see cref="FieldInitializer.InitOf"/> composes the field's
    /// initializer from. <paramref name="NumLeaf"/> is the source leaf when the
    /// field stores a native numeric carrier whose usage has a byte form in the image (DISPLAY, BINARY, PACKED, the
    /// floating-point usages, INDEX), the image facility then encodes/decodes it through <c>NumericImage</c> with the
    /// leaf's <c>NumProfile</c>; null for every string-shaped field (alphanumeric, edited,
    /// <see cref="DataItem.StoreAsImage"/>, a Tier-B class backing) and for nested group structs.</summary>
    /// <param name="Name">The C# name of the field.</param>
    /// <param name="Type">The field's type in the emit tree, an array for a fixed-OCCURS table.</param>
    /// <param name="Width">The characters of the group's image the field takes, all its occurrences together; 0 for a field
    /// another one carries the image of.</param>
    /// <param name="IsGroupStruct">Whether the field is a nested record struct, or an array of one, whose own <c>AsImage</c>
    /// gives the image.</param>
    /// <param name="Source">The item whose storage the field is, null for a stored implicit filler.</param>
    /// <param name="Comment">The comment written beside the emitted field, which names the COBOL item.</param>
    /// <param name="Occurs">The occurrences of a fixed-OCCURS table, 0 for a field that is no table.</param>
    /// <param name="NumLeaf">The leaf of a field that holds a native numeric value, null for every other field.</param>
    /// <param name="BitRun">Set ONLY on the FIRST field of a <c>USAGE BIT</c> run, and it is what lets a run
    /// span several fields while occupying one image slice. §2023:8.5.1.6.3 puts two
    /// same-level bit items at successive BIT positions, they SHARE a byte, so their image cannot be composed
    /// field-by-field the way every other member is. The run's leaves are listed here, the first field carries the
    /// whole run's <see cref="Width"/> (<c>ceil(bits/8)</c>) and emits one <c>CobolBits.Pack</c> over the
    /// concatenated carriers, and the remaining fields carry <c>Width = 0</c> and contribute nothing, so the
    /// group's image width still falls out of a plain sum and no caller needs to know runs exist. Null on every
    /// non-bit field and on the continuation fields of a run.</param>
    /// <param name="NatLeaf">Set on a NATIONAL leaf, and it is what makes the field's slice of the group
    /// image its UTF-16BE BYTES rather than its carrier characters (ISO §2023:13.18.60.4 GR8 leaves the
    /// size of a national character to the implementor and D-N1 pins two bytes, high-order first). The predicate is
    /// <see cref="NationalWindow.PositionsOf"/>: the one national test, shared with the byte-window carriage gate
    /// (<c>RedefinesClassLayout.ByteWindowResidueOf</c>) and with the Tier-B window geometry, so the codec cannot disagree
    /// with them about which leaves are national. It composes with <paramref name="NumLeaf"/> rather than
    /// excluding it (design D-N7): this flag decides how a CHARACTER is serialized, NumLeaf decides
    /// how the carrier becomes characters, and §2023:13.18.60.3 SR12's national-form numeric is both at once, a
    /// native fixed-point carrier whose zoned digit run is written in national characters. Null on every
    /// non-national field.</param>
    /// <param name="SlotLeaf">Set on a class pointer / class object leaf (<see cref="SlotWindow.CarriedBySlot"/>): the
    /// item whose slice of the one-way transfer image <c>GroupImageCodec.AsImageNode</c> renders, the pointer's storage
    /// image (<c>PointerImage</c>, DOC-A.1-216) when <see cref="SlotWindow.CarriesTokenImage"/>, else the reserved
    /// placeholder positions. Null on every other field.</param>
    /// <param name="FillerBits">Non-zero ONLY on a stored implicit filler (ISO §2023:8.5.1.6.3): the hidden string
    /// field of boolean positions that holds <c>BitLayout.FillersOf</c>'s entry (the bits after a run's last member, or
    /// between a strided table's occurrences) whose value is data of the owner group (a group move writes it, the next
    /// read gives it back). It is a field and no part of the image: <see cref="Width"/> is 0 and the run leader's packed
    /// slice (<c>GroupImageCodec.AsImageNode</c>) is what carries its positions; every walk that is one-to-one with the
    /// group's members (a leaf vector) skips it. Initialized to zero positions, §2023:13.18.63's boolean initial state
    /// (<see cref="FieldInitializer.InitOf"/>).</param>
    internal readonly record struct Physical(string Name, EmitType Type, int Width, bool IsGroupStruct, DataItem? Source, string Comment, int Occurs = 0, DataItem? NumLeaf = null, IReadOnlyList<DataItem>? BitRun = null, DataItem? NatLeaf = null, DataItem? SlotLeaf = null, int FillerBits = 0)
    {
    }

    /// <summary>The memoized physical fields of a group's children (the root forest is <see cref="RootPhysicals"/>): one
    /// list per group, built once.</summary>
    public IReadOnlyList<Physical> PhysicalChildrenOf(DataItem owner)
    {
        if (_physCache.TryGetValue(owner, out var cached)) return cached;
        ListBuilds++;
        var list = BuildPhysicals(owner.Children).ToList();
        _physCache[owner] = list;
        return list;
    }

    /// <summary>The memoized physical fields of the top-level (01/77) forest.</summary>
    public IReadOnlyList<Physical> RootPhysicals()
    {
        if (_rootPhysCache is null) { ListBuilds++; _rootPhysCache = BuildPhysicals(ctx.Data.Forest.Roots).ToList(); }
        return _rootPhysCache;
    }

    /// <summary>How many physical-field lists this model has built: the work the memo bounds. With the memo it is one
    /// per group plus one for the root forest, i.e. linear in the
    /// DATA DIVISION; without it the count grows exponentially with nesting depth. A deterministic measure of the
    /// growth rate, read by <c>DeepNestingTests</c>, which therefore needs no wall-clock ceiling.</summary>
    internal int ListBuilds { get; private set; }

    /// <summary>Test seam: when set, receives each model a <see cref="DataEmitter"/> creates. An
    /// <see cref="AsyncLocal{T}"/>, so only the test's own compilation reports to it: the Unit assembly compiles in
    /// parallel, and a process-global hook would hear every other test's models.</summary>
    internal static readonly AsyncLocal<Action<PhysicalModel>?> Observer = new();

    /// <summary>The physical fields a run of sibling items emits: skip REDEFINES views; substitute a Tier-B class's one
    /// character area (emitted once, at the canonical) for the whole class; a Tier-A view forwards to its canonical's
    /// field. The class's numeric <c>NumProfile</c>s are still emitted elsewhere (RecordStructEmitter.ProfiledItems).</summary>
    private IEnumerable<Physical> BuildPhysicals(IEnumerable<DataItem> items)
    {
        // The §2023:8.5.1.6.3 bit runs in this sibling list, keyed by the leaf that starts each one. A run is
        // a maximal stretch of consecutive USAGE BIT leaves at the same level: exactly the items the standard puts
        // at successive bit positions, i.e. the ones that share bytes. Computed once so the emit loop below can
        // stay a straight per-child walk, and computed by BitLayout, because the compile-time image SEED needs
        // the same answer.
        var siblings = items as IList<DataItem> ?? items.ToList();
        var runs = BitLayout.RunsOf(siblings);
        // The owner's stored implicit filler (§2023:8.5.1.6.3): the root forest has no owner and no filler.
        var fillers = !ReferenceEquals(runs, BitRunMap.Empty) && siblings[0].Parent is { } owner ? BitLayout.FillersOf(owner) : [];

        foreach (var c in siblings)
        {
            if (!(c.IsGroup || c.IsElementary)) continue;
            if (c.Class is { Tier: RedefinesTier.StringCanonical } cls)
            {
                // The whole redefines class is one character area (the canonical's VALUE seeds it, SR9); every member
                // is a window over it. A non-canonical Tier-B member yields no field.
                if (c.IsCanonical)
                {
                    // A BIT item that shares its byte (§2023:8.5.1.6.3) stays in its run, whoever stores it. The class is
                    // one character area of the canonical's own bits (§2023:13.18.44.4 GR1, the subject's storage starts
                    // "at the first bit of the data item referenced by data-name-2"), so the backing is the run
                    // member's field: it leads the run's slice when it leads the run, and contributes none when it
                    // continues one (BitImageCodec.BitCarrierOf / RunMemberFromBits read the bits out of and
                    // back into it). A byte field of its own, with the run still counting the item, would make the
                    // group's image one byte wider than its storage and leave the run packer naming a field that
                    // does not exist.
                    if (runs.IsInRun(c))
                    {
                        var run = runs.RunLedBy(c);
                        yield return new Physical(cls.BackingClrName, RuntimeRefs.Types.CharacterArea, run is null ? 0 : BitLayout.RunCharacters(run), false,
                            c, $"REDEFINES backing for {c.CobolName}", 0, null, run);
                        // The canonical may lead a run whose tail follows its bits in this group's layout.
                        foreach (var filler in FillerFieldsOf(fillers, c, c.CobolName ?? "FILLER"))
                            yield return filler;
                    }
                    else
                        yield return new Physical(cls.BackingClrName, RuntimeRefs.Types.CharacterArea, cls.Width, false, c, $"REDEFINES backing for {c.CobolName}");
                }
                continue;
            }
            if (c.IsAliasView)
                continue;   // a Tier-A view forwards to the canonical's stored field
            string comment = c.CobolName is { } n ? $"{n}{(c.Occurs is { } o ? $" OCCURS {o}" : "")}" : "FILLER";
            // For a group child, use its PHYSICAL image width (skips its own redefines views, counts a contained
            // backing once): the raw DataItem.ImageWidth over-counts a group that contains a redefines class. A fixed
            // OCCURS table contributes its per-occurrence image width × the count to the group image (ISO §2023:14.9).
            // The width is in bytes, not carrier positions: AsImage()/FromImage() is the storage face of a
            // group (a numeric leaf contributes its radix-2 / BCD / IEEE bytes, a USAGE BIT run its packed bytes)
            // and a NATIONAL position occupies two of those bytes (ISO §2023:13.18.60.4 GR8 leaves the size to the
            // implementor; D-N1 pins two, UTF-16BE). ByteWidth equals ImageWidth for every other leaf kind.
            // The carrier face of a national group is AsNat()
            // (§2023:13.18.29.4 GR2b), exactly as a bit group's carrier face is AsBits().
            int elemWidth = c.IsGroup ? PhysicalImageWidth(c) : c.ByteWidth;
            int occurs = RecordLayout.DeclaredOccurrences(c);
            int width = RecordLayout.ItemSize(RecordLayout.Times(elemWidth, c));
            // A native numeric field (not a group, not a StoreAsImage leaf): its slice of the group image is its
            // byte form (zoned digits, radix-2, BCD, IEEE), encoded/decoded through NumericImage. The test is
            // PicInfo.HasImageByteForm, the one image predicate, derived from the ByteForm table, so it admits
            // every numeric usage with a byte form, COMP-5 and BINARY-CHAR through BINARY-DOUBLE (unsigned wide
            // carriers ulong/UInt128 included), the floating-point usages, and INDEX (ByteForm Binary, 8 bytes; see
            // DataItem.IsImageCapable). The carrier's C# type name is not consulted. StoreAsImage leaves are
            // string-stored and take the pass-through arm, as do edited items.
            // A national leaf's slice is its bytes. It is found by the one national test, so the codec, the
            // byte-window gate and the Tier-B window geometry share one answer about which leaves are national.
            // natLeaf and numLeaf are orthogonal and compose (design D-N7): natLeaf says how a
            // character is serialized (UTF-16BE pairs), numLeaf says how the carrier becomes characters (the
            // zoned/radix-2/BCD/IEEE image). §2023:13.18.60.3 SR12's national-form numeric is both, so numLeaf
            // is asked whether or not natLeaf is null.
            DataItem? natLeaf = !c.IsGroup && NationalWindow.PositionsOf(c) is not null ? c : null;
            DataItem? numLeaf = !c.IsGroup && !c.StoreAsImage && c.Pic is { HasImageByteForm: true } ? c : null;
            // A USAGE BIT leaf's image is the PACKED run it belongs to, not its own carrier. The run's
            // leader carries the whole run's byte width; a continuation carries 0, so the group's image width is
            // still a plain sum of Width and every downstream caller is unchanged.
            if (runs.IsInRun(c))
            {
                var run = runs.RunLedBy(c);
                // A bit GROUP member keeps its record-struct type (IsGroupStruct), its own AsImage/FromImage still exist
                // for the standalone (record) case, but inside the run its slice is the run's.
                yield return new Physical(c.ClrName, c.FieldTreeType(), run is null ? 0 : BitLayout.RunCharacters(run),
                    c.IsGroup, c, comment, occurs, null, run);
                // The implicit filler this member opens or pads has a field of its own (§2023:8.5.1.6.3), see
                // Physical.FillerBits: the positions after the run's last member (asked of its leader) and the ones
                // between a strided table's occurrences (asked of the table).
                foreach (var filler in FillerFieldsOf(fillers, c, comment))
                    yield return filler;
                continue;
            }
            // A class pointer/object leaf: its slice of the one-way transfer image is its pointer image
            // or its reserved placeholder positions (D-SLOT) - GroupImageCodec.SlotImageOf, the same recipe
            // the storage seed uses.
            yield return new Physical(c.ClrName, c.FieldTreeType(), width, c.IsGroup, c, comment, occurs, numLeaf, null, natLeaf,
                SlotWindow.CarriedBySlot(c) ? c : null);
        }
    }

    /// <summary>The hidden string fields of the stored implicit fillers whose subject is <paramref name="subject"/> (the run it
    /// leads, the table it is), see <see cref="Physical.FillerBits"/>.</summary>
    private static IEnumerable<Physical> FillerFieldsOf(IReadOnlyList<BitFiller> fillers, DataItem subject, string comment)
    {
        foreach (var filler in fillers)
            if (ReferenceEquals(filler.Subject, subject))
                yield return new Physical(filler.ClrName, SeedNodes.StringType, 0, false, null,
                    $"implicit filler bits after {comment} (§2023:8.5.1.6.3)", 0, null, null, null, null, filler.Bits);
    }

    /// <summary>The emitted character-image width of an item: a leaf's own width; a group's = the sum of its physical
    /// fields (a contained REDEFINES class contributes its single backing width once, its views nothing).</summary>
    private int PhysicalImageWidth(DataItem item) =>
        item.IsGroup ? RecordLayout.ItemSize(PhysicalChildrenOf(item).Aggregate(0L, (sum, f) => RecordLayout.Plus(sum, f.Width))) : item.ByteWidth;

}
