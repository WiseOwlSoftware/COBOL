// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using OdoTail = WiseOwl.Cobol.Runtime.Values.OdoTail;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>The whole-group character-image codec: the generated
/// <c>AsImage</c>/<c>FromImage</c> pair every image-capable group carries (string leaves verbatim, NATIVE
/// fixed-point leaves through their zoned image profile, a USAGE BIT run through <see cref="BitImageCodec"/>) and the
/// variable-length group's current-extent image, activation-boundary carrier (<c>AsVarImage</c>/<c>FromVarImage</c>) and
/// record layout. The compile-time INITIAL image a byte-addressed area starts at is <see cref="ImageInitializer"/>'s.
/// Wired by <see cref="DataEmitter"/>.</summary>
internal sealed partial class GroupImageCodec(PhysicalModel phys)
{
    /// <summary>Where the OCCURS DEPENDING table lies in a member that holds it as its TRAILING storage
    /// (§2023:13.18.38.3 SR22), read off <see cref="OdoModel.GeometryOf"/>, the one geometry <c>OdoGroupPlace</c> also reads
    /// for a group operand (§2023:13.18.38.4 GR8), so the member's CURRENT image is the same character prefix of its maximum
    /// image the operand takes. It does not take one occurrence's <see cref="DataItemLayout.extension(DataItem).ImageWidth"/>, a national
    /// element's positions, where the image holds its BYTES (the two widths differ).
    /// <para>The table is counted in the member's own unit: CHARACTERS (bytes on the physical basis), or bits when a
    /// USAGE BIT leaf lies in the subtree (§2023:8.5.1.6.3 places a bit item "at the next bit position in storage", so a bit
    /// occurrence shares bytes and the current extent is <c>ceiling(bits / 8)</c> characters, §2023:15.50.4 RV9). Every
    /// consumer asks this record, never the unit.</para></summary>
    /// <param name="Tail">The table as the runtime states it (<see cref="OdoModel.FixedImageTail"/>).</param>
    /// <param name="MemberWidth">The member's emitted field width in characters (its image at the maximum).</param>
    private readonly record struct OdoMemberTail(OdoTail Tail, int MemberWidth)
    {
        public static OdoMemberTail Of(VarPart p) =>
            new(OdoModel.FixedImageTail(p.Item!, RecordTree.OdoTableOnOrBeneath(p.Item!)!), p.Field.Width);

        /// <summary>The character offset in the member where the table starts: the RECORD layout takes the table out of the
        /// fixed run there and makes it its last component (determination D-FRA (ix); <c>CobolContiguousLayout.Of</c> reads
        /// its unit and most units off the tail, <c>OdoTail.RecordUnit</c> / <c>RecordMaxUnits</c>).</summary>
        public int TableStart => MemberWidth - Tail.Width;
    }

    /// <summary>The carrier switches handle every kind a carrier-capable group holds
    /// (<c>DataItem.CurrentExtentImageCapable</c>); a part that reaches one of their default arms is a compiler defect, reported by this exception
    /// and never silently omitted.</summary>
    private static InvalidOperationException ImageOnlyPartInCarrier(VarPart p) =>
        new($"variable-length part '{p.Field.Name}' ({p.Kind}) has an image but no place in the component carrier");

    // ── The VARIABLE-LENGTH GROUP's activation-boundary codec (ISO §2023:14.8.2.2 / §2023:14.8.3.2 via §2023:14.9.4.3
    // SR25) ─────────────────────────────────────────────────────────────────────────────────────

    /// <summary>What one member of a variable-length group contributes to its boundary carrier.</summary>
    private enum VarPartKind
    {
        /// <summary>A member with a fixed image: it lands in <c>CobolVarGroup.Fixed</c> at its own offset.</summary>
        Fixed,
        /// <summary>A dynamic-length elementary item: one carried component (§2023:8.5.1.10).</summary>
        DynLeaf,
        /// <summary>A dynamic-capacity table: one carried component, its occurrences concatenated (§2023:8.5.1.9).</summary>
        DynTable,
        /// <summary>A dynamic-capacity table whose elements are variable-length groups, one carried
        /// component, NESTED: its occurrences ride as their own carriers (<c>VarComponent.Elements</c>), because their
        /// count is a run-time quantity and each holds components of its own, so flattening them would move the ordinal
        /// of every later component. §2023:14.6.9.2 moves such a table element by element, a group MOVE per occurrence.</summary>
        DynGroupTable,
        /// <summary>A nested scalar variable-length group, flattened: its own fixed run joins ours and its own
        /// components join ours in place, because §2023:8.5.1.12 is stated over relative byte positions and is blind
        /// to the declaration tree.</summary>
        Nested,
        /// <summary>A FIXED-OCCURS table of variable-length group elements: <c>Occurs</c> times <see cref="Nested"/>,
        /// each occurrence flattened in place in order. The multiplicity is a compile-time fact, so the carrier's
        /// ordinal component list still describes it (§2023:8.5.1.12.2 puts each occurrence's dynamic-length items at
        /// their own relative byte positions).</summary>
        NestedTable,
        /// <summary>A member of FIXED image that holds the group's OCCURS DEPENDING table as its trailing storage
        /// (§2023:13.18.38.3 SR22). Its image is the same recipe as <see cref="Fixed"/>'s, cut to the table's CURRENT
        /// count (<c>__odo</c>); its <see cref="VarPart.FixedWidth"/> is the maximum width, so every offset is the
        /// one the maximum-length formal sees (§2023:14.8.2.2: "the maximum length is used"). In the record layout the
        /// table is the last variable-length component (<see cref="ContiguousLayout"/>).</summary>
        OdoFixed,
        /// <summary>The group's OCCURS DEPENDING table itself, whose elements are variable-length groups:
        /// <see cref="NestedTable"/> at a count that is a parameter. Its image is each of the first <c>__odo</c>
        /// occurrences' own <c>CurrentImage()</c>, in order (§2023:13.18.38.4 GR8); its carrier is those occurrences'
        /// carriers concatenated, and the receiving side takes every occurrence it
        /// has from whatever was carried (<c>FromVarImage</c> loops to the maximum; a slice the carrier does not hold is
        /// the §2023:14.9.25.4 GR9b excess part). Its <see cref="VarPart.FixedWidth"/> / <see cref="VarPart.DynCount"/> are
        /// the maximum's, so every offset is the one the maximum-length formal sees (§2023:14.8.2.2) and the table, the
        /// group's trailing storage (§2023:13.18.38.3 SR22), keeps every earlier component where it is. In the RECORD layout
        /// its components are listed at the maximum and a record holding N occurrences is laid out by the first N
        /// (<see cref="RecordOdo"/>).</summary>
        OdoTable,
    }

    /// <param name="Kind">What the member contributes, which decides which of the others it reads.</param>
    /// <param name="Field">The emitted field, or the leading field of a bit run.</param>
    /// <param name="Item">The member's description, null for a <see cref="VarPartKind.Fixed"/> part.</param>
    /// <param name="FixedWidth">The characters the member adds to the carrier's fixed run, all its occurrences together; 0
    /// for a member that is one component.</param>
    /// <param name="DynCount">The components the member adds to the carrier's ordinal list, all its occurrences
    /// together.</param>
    /// <param name="Occurs">For <see cref="VarPartKind.NestedTable"/>: the occurrence count; else 1.</param>
    private readonly record struct VarPart(
        VarPartKind Kind, PhysicalModel.Physical Field, DataItem? Item, int FixedWidth, int DynCount, int Occurs = 1);

    /// <summary>A variable-length group's members classified, in PHYSICAL order: the one classification the
    /// DISPLAY / WRITE composer (<see cref="CurrentImageMethod"/>), the activation-boundary carrier
    /// (<see cref="AsVarImageMethod"/>, <see cref="FromVarImageMethod"/>) and the record layout (<see cref="ContiguousLayout"/>) all read, so the
    /// format on screen, the crossing and the file image can never disagree about what a member is. The gate that
    /// admits a group (<c>DataItem.CurrentExtentImageCapable</c>) admits the same member shapes.
    /// <para>Memoized per group, for the reason <see cref="PhysicalModel"/>'s list is: a nested
    /// variable-length member's <see cref="VarPart.FixedWidth"/> and <see cref="VarPart.DynCount"/> are each the nested
    /// group's own classification, so without the memo one call at nesting depth D would classify 2^(D+1)-1 groups, and the
    /// emitter asks it again per group of the chain, which makes deep nesting exponentially slow to compile. Every input is a fact of
    /// the declaration (the physical children's names, widths, bit runs and leaf classifications, and the members'
    /// flags; the layout carries no initializer), so one entry per group is exact. <see cref="VarPartsBuilds"/> counts the work the memo bounds.</para></summary>
    private IReadOnlyList<VarPart> VarParts(DataItem group)
    {
        if (_varParts.TryGetValue(group, out var cached)) return cached;
        VarPartsBuilds++;
        var parts = ClassifyVarParts(group);
        _varParts[group] = parts;
        return parts;
    }

    private readonly Dictionary<DataItem, IReadOnlyList<VarPart>> _varParts = new(ReferenceEqualityComparer.Instance);

    /// <summary>How many variable-length groups this codec has classified (<see cref="VarParts"/>): one per group with
    /// the memo, the deterministic growth measure <c>DeepNestingTests</c> reads, never a clock.</summary>
    internal int VarPartsBuilds { get; private set; }

    /// <summary>Test seam, <see cref="PhysicalModel.Observer"/>'s twin: receives each codec a
    /// <see cref="DataEmitter"/> creates; an <see cref="AsyncLocal{T}"/>, so only the test's own compilation reports to it.</summary>
    internal static readonly AsyncLocal<Action<GroupImageCodec>?> Observer = new();

    private List<VarPart> ClassifyVarParts(DataItem group)
    {
        var composite = group.StorageChildren
            .Where(c => (c.IsGroup || c.IsElementary)
                && (c.IsDynamicTable || c.IsDynamicLength || (c.IsGroup && !c.TransferImageCapable)
                    || RecordTree.HasOdoOnOrBeneath(c)))
            .ToDictionary(c => c.ClrName, StringComparer.Ordinal);
        var parts = new List<VarPart>();
        var runContinuations = new HashSet<string>(StringComparer.Ordinal);
        foreach (var f in phys.PhysicalChildrenOf(group))
        {
            // A §2023:8.5.1.6.3 run is one slice, at its leader's field (PhysicalModel.Physical.BitRun), so the member a
            // run holds is classified there: an OCCURS DEPENDING table that continues a run (05 B PIC 1 USAGE BIT.
            // 05 TB PIC 1 USAGE BIT OCCURS 1 TO 16 DEPENDING ON N.) lives in the leader's characters, which are then
            // the OdoFixed part, cut to the table's count; the continuation's own field holds nothing (classifying the
            // empty continuation would cut "" at a negative length while the leader packed the whole run at the
            // maximum). §2023:13.18.38.3 SR22 makes the table the run's last member.
            DataItem? d;
            if (f.BitRun is { } run)
            {
                foreach (var m in run.Skip(1)) runContinuations.Add(m.ClrName);
                d = run.Select(m => composite.GetValueOrDefault(m.ClrName)).LastOrDefault(x => x is not null);
            }
            else d = runContinuations.Contains(f.Name) ? null : composite.GetValueOrDefault(f.Name);
            if (d is null)
            {
                parts.Add(new VarPart(VarPartKind.Fixed, f, null, f.Width, 0));
                continue;
            }
            parts.Add(d.IsDynamicLength ? new VarPart(VarPartKind.DynLeaf, f, d, 0, 1)
                : d.IsDynamicTable ? new VarPart(d.ElementTransferImageCapable ? VarPartKind.DynTable : VarPartKind.DynGroupTable, f, d, 0, 1)
                : d.TransferImageCapable ? new VarPart(VarPartKind.OdoFixed, f, d, f.Width, 0)
                : d.OccursSpec?.DependingOperand is not null
                    ? new VarPart(VarPartKind.OdoTable, f, d, RecordLayout.ItemSize(RecordLayout.Times(VarFixedWidth(d), d)),
                        RecordLayout.ItemSize(RecordLayout.Times(VarComponentCount(d), d)), RecordLayout.Occurrences(d))
                : d.Occurs is { } n ? new VarPart(VarPartKind.NestedTable, f, d, RecordLayout.ItemSize(RecordLayout.Times(VarFixedWidth(d), d)),
                    RecordLayout.ItemSize(RecordLayout.Times(VarComponentCount(d), d)), n)
                : new VarPart(VarPartKind.Nested, f, d, VarFixedWidth(d), VarComponentCount(d)));
        }
        return parts;
    }

    /// <summary>The OCCURS DEPENDING table the group holds as its trailing storage (§2023:13.18.38.3 SR22), as its record
    /// layout states it (<c>CobolContiguousLayout</c>'s <c>Odo</c>): for elements of a fixed
    /// image <see cref="OdoModel.FixedImageTail"/> over the member that holds it (<see cref="OdoModel.ImageHolder"/>, the
    /// <see cref="VarPartKind.OdoFixed"/> part), which the layout makes its LAST component, taken out of the fixed run
    /// (<see cref="OdoMemberTail.TableStart"/>); for variable-length elements one occurrence's fixed run, the maximum
    /// count and the element's own component count, whose components the layout lists at the maximum
    /// (<see cref="VarPartKind.OdoTable"/>, flattened in place). <c>default</c> for a group without one.</summary>
    private OdoTail RecordOdo(DataItem group) =>
        RecordTree.OdoTableBeneath(group) is not { } t ? default
        : !VariableLengthCompatibility.IsVariableLength(t)
            ? OdoModel.FixedImageTail(OdoModel.ImageHolder(group, t), t)
        : new OdoTail(VarFixedWidth(t), RecordLayout.Occurrences(t), VarComponentCount(t));

    /// <summary>The character width of a variable-length group's FIXED run: its image with every
    /// variable-length component collapsed to nothing. This is the §2023:8.5.1.12.3 accounting the compatibility
    /// relation is stated in ("all dynamic-length elementary items are considered to be of zero length"),
    /// which is exactly why two compatible groups lay this string out the same way.</summary>
    public int VarFixedWidth(DataItem group) => VarParts(group).Sum(p => p.FixedWidth);

    /// <summary>How many variable-length components a group carries, nested groups flattened in.</summary>
    public int VarComponentCount(DataItem group) => VarParts(group).Sum(p => p.DynCount);

    /// <summary>One variable-length component of a declared group's record layout, as <c>CobolContiguousLayout.Of</c> takes
    /// it (the one builder a cell-backed group's layout calls too): its offset in the FIXED run, its maximum
    /// (a table's maximum capacity; a dynamic-length item's maximum size in image characters, <see cref="DataItemLayout.extension(DataItem).SlotMaxSize"/>),
    /// its layout code and its table element width (<see cref="CellComponents.TableWidthOf"/>).</summary>
    private readonly record struct LayoutComponent(int FixedAt, int MaxSize, int LayoutCode, int TableWidth);

    /// <summary>The flattened component list <c>CobolContiguousLayout.Of</c> builds a record's layout from: each
    /// variable-length component's offset in the FIXED run, its maximum, its layout code and its table element width
    /// (<see cref="LayoutComponent"/>). A dynamic-length item's layout code is <see cref="RecordLayout.LayoutCodeOf"/>, the one reader
    /// of what a structured item occupies in a record (its DYNAMIC LENGTH STRUCTURE, ISO §2023:12.3.7.4 GR18/GR19, or the
    /// unit of its image alone - two for a national item); a dynamic-capacity table's is the same call (the bare unit of its elements,
    /// two for a national one) and its layout unit is its element width. Nested scalar variable-length groups flatten in place, the same flattening
    /// <see cref="VarParts"/> gives the carrier. The OCCURS DEPENDING table of fixed-image elements is not listed: the
    /// layout builder makes it the trailing component from the group's tail (<see cref="RecordOdo"/>), and
    /// <paramref name="tails"/> records where the walk found it, which the caller checks against that place.</summary>
    private void ContiguousLayout(DataItem group, int baseAt, List<LayoutComponent> layout, List<int> tails)
    {
        int off = baseAt;
        foreach (var p in VarParts(group))
            switch (p.Kind)
            {
                case VarPartKind.Fixed: off = RecordLayout.Advance(off, p.Field.Width); break;
                case VarPartKind.DynLeaf: layout.Add(new(off, p.Item!.SlotMaxSize, RecordLayout.LayoutCodeOf(p.Item!), CellComponents.TableWidthOf(p.Item!))); break;
                case VarPartKind.DynTable:
                case VarPartKind.DynGroupTable: layout.Add(new(off, p.Item!.VariableComponentMax, RecordLayout.LayoutCodeOf(p.Item!), CellComponents.TableWidthOf(p.Item!))); break;
                case VarPartKind.Nested: ContiguousLayout(p.Item!, off, layout, tails); off = RecordLayout.Advance(off, p.FixedWidth); break;
                case VarPartKind.NestedTable:
                case VarPartKind.OdoTable:   // the components at the table's maximum: where compare / the boundary look for them
                    for (int i = 0; i < p.Occurs; i++)
                        ContiguousLayout(p.Item!, RecordLayout.OccurrenceAt(off, i, p.FixedWidth / p.Occurs), layout, tails);
                    off = RecordLayout.Advance(off, p.FixedWidth);
                    break;
                case VarPartKind.OdoFixed:
                    // The table itself leaves the FIXED run at the character its member starts it.
                    int startChar = OdoMemberTail.Of(p).TableStart;
                    tails.Add(off + startChar);
                    off = RecordLayout.Advance(off, startChar);
                    break;
                default:
                    throw ImageOnlyPartInCarrier(p);
            }
    }
}
