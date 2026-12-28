// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>
/// The one layout of a variable-length record's contiguous image (docs/conformance/3 determinations D-FRA
/// and D-KWV). A WRITE / RELEASE sends a variable-length record "as though it were in fact
/// contiguous with its neighbors" (ISO §2023:8.5.1.11.2), so a record read back (or a record held in a sort store or
/// an indexed file) carries no marker of where a dynamic member ends. This object is that record type's
/// component layout, emitted once per record type beside its <c>FromContiguousImage</c>, and it answers the two
/// questions every reader of such an image asks:
/// <list type="bullet">
/// <item><see cref="Decompose"/>, the whole record back into its carrier (the READ / RETURN half);</item>
/// <item><see cref="Position"/>, where a fixed member (a SORT/MERGE key, an indexed RECORD KEY) sits in this
/// record, which varies from record to record when a dynamic member precedes it.</item>
/// </list>
/// Both answers read the same two sources, so they agree by construction and a key is found exactly where the
/// decomposition puts it: the record's own extent table (<see cref="RecordExtents"/>, determination D-FRA (v))
/// when it travelled with the record and describes it, every layout then round-trips, whatever
/// number of variable-length members sit on either side of a fixed one, and otherwise the one take step: walking
/// the components left to right, each takes as many whole units (one character position of a dynamic-length item, one
/// element of a dynamic-capacity table) as the record holds beyond the fixed material still to come, up to its
/// maximum.
/// </summary>
/// <param name="FixedTotal">The width of the fixed run, the record with every variable-length component
/// collapsed to nothing (the §2023:8.5.1.12.3 zero-length accounting).</param>
/// <param name="FixedAt">Component k's offset in the fixed run.</param>
/// <param name="Unit">Component k's unit width in image characters: the element width of a table, the image characters of
/// one character position of a dynamic-length item (one alphanumeric, two for a national item's UTF-16BE bytes),
///the unit its fixed form pads and trims by.</param>
/// <param name="MaxUnits">Component k's maximum size in units (§2023:8.5.1.10.1 / the table's maximum capacity).</param>
/// <param name="StructureCodes">Component k's layout code: its DYNAMIC LENGTH STRUCTURE (§2023:12.3.7.4 GR18/GR19) as
/// <see cref="CobolDynStructure.Code"/> when the clause names one, else the bare unit of its data
/// (<see cref="CobolDynStructure.PlainCode"/>: 0 for one image character a position, 32 for a national item's two bytes;
/// §2023:13.18.19.3 SR3, the implementor's structure is the bare data and the extent table), or null when every component
/// is the bare 0. Whether a code names a structure is asked of <see cref="CobolDynStructure.FromCode"/> /
/// <see cref="CobolDynStructure.FromCodes"/>, never <c>code != 0</c>; the pad and trim space of a component derives from the
/// code's unit (<see cref="CobolDynStructure.UnitOf"/>), as a width of two cannot say whether it is a national item
/// or a table of two-character elements.
/// <para>The layout has two forms of the one record. The contiguous image is what a procedural
/// operation on the group sees (§2023:8.5.1.11.2): the data alone. The medium image is what a file or a sort store holds:
/// the contiguous image with each structured component replaced by its length field, data and delimiter
/// (<see cref="CobolDynStructure.Frame"/>). A WRITE / REWRITE / RELEASE converts once on the way out
/// (<see cref="MediumImage"/> + <see cref="MediumExtents"/>); a READ / RETURN converts back once in
/// <see cref="Decompose"/>. An unstructured layout's two forms are the same string, so nothing else changes.</para></param>
/// <param name="Odo">The group's OCCURS DEPENDING table (<see cref="OdoTail"/>), the record's
/// trailing storage (§2023:13.18.38.3 SR22), or <c>default</c> when it holds none. Its two shapes are two layouts:
/// <list type="bullet">
/// <item>elements of a FIXED image (<c>Comps</c> zero): the table is the LAST component, one element per unit up to
/// its maximum, so the record's own length says how many occurrences it holds. The group's activation-boundary
/// carrier (<c>AsVarImage</c>) holds that table in its fixed run, so this layout converts at its two entry points,
/// <see cref="ExtentsOf"/> and <see cref="Decompose"/>.</item>
/// <item>Variable-length elements (<c>Comps</c> above zero): the components are listed at the table's maximum (where
/// a comparison and the activation boundary look for them) and <paramref name="FixedTotal"/> holds every occurrence's
/// fixed run. A record holding N occurrences is laid out by the first <c>Comps</c> × N of the table's components and
/// N occurrences' fixed runs (<see cref="AtCount"/>). The record's length cannot say N, because the elements have no
/// fixed width, so N is the count the record's extent table states by the number of components it describes
/// (<see cref="OdoTail.CountFrom"/>), the maximum for the fixed form of a file of fixed-length records, and otherwise
/// the count the READ / RETURN supplies (<see cref="Decompose"/>, <see cref="StatesCount"/>; determination D-FRA
/// (viii), docs/conformance/3).</item>
/// </list></param>
[GeneratedCodeCallable]
public sealed class CobolContiguousLayout(int FixedTotal, int[] FixedAt, int[] Unit, long[] MaxUnits,
    IReadOnlyList<int>? StructureCodes = null, OdoTail Odo = default)
{
    private readonly CobolDynStructure?[]? _structure = CobolDynStructure.FromCodes(StructureCodes);

    /// <summary>The one builder of a variable-length group's layout from its component list: a declared
    /// group's emitted layout field and a cell-backed group's layout (<c>StorageCell</c>) both call it, so the unit rule
    /// below exists once. <paramref name="runWidth"/> is the group's fixed run, which holds an OCCURS DEPENDING table of
    /// fixed-image elements at its maximum. Component k sits at <paramref name="fixedAt"/>[k] of that run;
    /// <paramref name="tableWidth"/>[k] is its element width when it is a dynamic-capacity table and
    /// <see cref="CellGroupShape.DynamicLengthItem"/> for a dynamic-length item; <paramref name="maxSize"/>[k] is the table's maximum capacity or the item's maximum size in image characters
    /// (§2023:8.5.1.10.1: its maximum size in positions, each <see cref="CobolDynStructure.UnitOf"/> its layout code wide, two
    /// for a national item); <paramref name="layoutCodes"/>[k] is its layout code (<see cref="CobolDynStructure.Code"/>,
    /// or its unit alone, <see cref="CobolDynStructure.PlainCode"/>; ISO §2023:12.3.7.4 GR18/GR19).
    /// <list type="bullet">
    /// <item>A table's unit is its element width and its maximum its capacity; a dynamic-length item's unit is the image
    /// characters of one position and its maximum that many positions of it.</item>
    /// <item>An OCCURS DEPENDING table of fixed-image elements (<paramref name="odo"/>, <c>Comps</c> zero) is the layout's
    /// last component (§2023:13.18.38.3 SR22: the trailing storage), taken out of the fixed run: one element per unit up to
    /// its maximum (<see cref="OdoTail.RecordUnit"/>, <see cref="OdoTail.RecordMaxUnits"/>). A table of variable-length
    /// elements stays in the fixed run at its maximum, its components already listed, and the layout cuts both to the
    /// count a record holds.</item>
    /// </list></summary>
    /// <param name="runWidth">The width of the group's fixed run in characters.</param>
    /// <param name="fixedAt">The 0-based position of each component in the fixed run.</param>
    /// <param name="maxSize">The largest size of each component: the capacity of a table, the characters of a dynamic-length
    /// item.</param>
    /// <param name="layoutCodes">The layout code of each component.</param>
    /// <param name="tableWidth">The element width of each table component, or
    /// <see cref="CellGroupShape.DynamicLengthItem"/>.</param>
    /// <param name="odo">The OCCURS DEPENDING table of the group, or the default value when it has none.</param>
    [GeneratedCodeCallable]
    public static CobolContiguousLayout Of(int runWidth, ReadOnlySpan<int> fixedAt, ReadOnlySpan<int> maxSize,
                                           ReadOnlySpan<int> layoutCodes, ReadOnlySpan<int> tableWidth, OdoTail odo)
    {
        bool tableIsComponent = odo.Present && odo.Comps == 0;
        int comps = fixedAt.Length, n = comps + (tableIsComponent ? 1 : 0);
        var at = new int[n];
        var units = new int[n];
        var max = new long[n];
        for (int k = 0; k < comps; k++)
        {
            at[k] = fixedAt[k];
            bool isTable = CellGroupShape.IsTable(tableWidth[k]);
            int unit = isTable ? tableWidth[k] : CobolDynStructure.UnitOf(layoutCodes[k]);
            units[k] = unit;
            max[k] = isTable ? maxSize[k] : maxSize[k] / unit;
        }
        if (tableIsComponent) { at[comps] = runWidth - odo.Width; units[comps] = odo.RecordUnit; max[comps] = odo.RecordMaxUnits; }
        int[]? structure = null;
        if (layoutCodes.ContainsAnyExcept(0))
        {
            structure = new int[n];
            layoutCodes.CopyTo(structure);
        }
        return new CobolContiguousLayout(tableIsComponent ? runWidth - odo.Width : runWidth, at, units, max, structure, odo);
    }

    /// <summary>Component k's SPACE in image characters a position: the unit its layout code names
    /// (<see cref="CobolDynStructure.UnitOf"/>; two for a national item, whose space is the national space, the pair 00 20),
    /// null when no component's code names one. A component's <c>Unit</c> is something else for a table (its
    /// element width), so the space is never read off it.</summary>
    private readonly int[]? _spaceUnit = StructureCodes is { } codes && codes.Any(c => CobolDynStructure.UnitOf(c) != 1)
        ? [.. codes.Select(CobolDynStructure.UnitOf)] : null;

    /// <summary>The OCCURS DEPENDING table of fixed-image elements is this layout's last component (see <c>Odo</c>).</summary>
    private bool TableIsLastComponent => Odo.Present && Odo.Comps == 0;

    /// <summary>The OCCURS DEPENDING table's elements hold components, listed at its maximum (see <c>Odo</c>): a
    /// record's layout is then <see cref="AtCount"/> at the count the record holds.</summary>
    private bool ElementsHoldComponents => Odo.Present && Odo.Comps > 0;

    /// <summary>The layout of a record whose table of variable-length elements holds <paramref name="count"/>
    /// occurrences (clamped to 0..the maximum, as <see cref="OdoTail.CutAt"/> clamps): the components of the
    /// occurrences beyond it and their fixed runs left out. The table is the record's trailing storage
    /// (§2023:13.18.38.3 SR22), so they are the layout's last ones. A plain layout: it holds no table.</summary>
    private CobolContiguousLayout AtCount(int count)
    {
        int m = FixedAt.Length - Odo.CutComponents(count);
        return new(FixedTotal - Odo.CutAt(count), FixedAt[..m], Unit[..m], MaxUnits[..m],
            StructureCodes is null ? null : [.. StructureCodes.Take(m)]);
    }

    /// <summary>For a table of variable-length elements: the layout at the count <paramref name="extents"/> states
    /// (<see cref="OdoTail.CountFrom"/>), when that table describes <paramref name="record"/> under it, the record's
    /// own statement of how many occurrences it holds; null when it does not.</summary>
    private CobolContiguousLayout? Stated(string? record, RecordExtents? extents) =>
        extents is not null && Odo.CountFrom(extents.Count, FixedAt.Length) is int n && AtCount(n) is var at
            && at.Recorded(record, extents) is not null ? at : null;

    /// <summary>Does any component of this layout have a DYNAMIC LENGTH STRUCTURE: is its medium image different
    /// from its contiguous one.</summary>
    public bool HasStructure => _structure is not null;

    /// <summary>The most characters component k can occupy in the medium image: its maximum data
    /// (§2023:8.5.1.10.1) plus its length field and delimiter. What the fixed form (<see cref="ToFixedForm"/>) pads it to.</summary>
    private long MaxExtent(int k) => MaxUnits[k] * Unit[k] + (_structure?[k]?.Overhead ?? 0);

    /// <summary>The medium image of a record this layout's type sent: the contiguous <paramref name="image"/> with
    /// each structured component framed by its DYNAMIC LENGTH STRUCTURE (§2023:12.3.7.4 GR18 length field before the data,
    /// GR19 delimiter after it). <paramref name="extents"/> is the table that was built over the same image
    /// (<see cref="ExtentsOf"/>); an unstructured layout returns the image itself.</summary>
    /// <param name="image">The characters of the record as the program holds them.</param>
    /// <param name="extents">The table built over the same image.</param>
    /// <exception cref="InvalidOperationException">The table does not describe the image: a record sent through its
    /// own layout always does, so this is a compiler defect, never a program's.</exception>
    public string MediumImage(string image, RecordExtents extents)
    {
        if (_structure is null) return image;
        if (ElementsHoldComponents)
            return (Stated(image, extents)
                ?? throw new InvalidOperationException("the extent table does not describe the record it was built over"))
                .MediumImage(image, extents);
        var lengths = Recorded(image, extents)
            ?? throw new InvalidOperationException("the extent table does not describe the record it was built over");
        var sb = new System.Text.StringBuilder(image.Length + 16);
        int at = 0, fixedDone = 0;
        for (int k = 0; k < FixedAt.Length; k++)
        {
            int lead = FixedAt[k] - fixedDone;
            sb.Append(image, at, lead);
            at += lead;
            fixedDone = FixedAt[k];
            string data = image.Substring(at, lengths[k]);
            sb.Append(_structure[k] is { } st ? st.Frame(data) : data);
            at += lengths[k];
        }
        sb.Append(image, at, image.Length - at);
        return sb.ToString();
    }

    /// <summary>The extent table of the medium image: <paramref name="extents"/> with each structured component's
    /// length increased by its length field and delimiter, so the table describes the characters a file holds
    /// (<see cref="RecordExtents.Describes"/>) and a key behind a structured member is found where it really is
    /// (<see cref="Position"/>). An unstructured layout returns the table itself.</summary>
    /// <param name="extents">The table of the record as the program holds it.</param>
    public RecordExtents MediumExtents(RecordExtents extents)
    {
        if (_structure is null) return extents;
        var lengths = new int[extents.Count];
        for (int k = 0; k < lengths.Length; k++) lengths[k] = extents.Lengths[k] + (_structure[k]?.Overhead ?? 0);
        return new RecordExtents([.. extents.FixedAt], lengths, this) { Elements = extents.Elements, Padded = extents.Padded };
    }

    /// <summary>The extent table of a record of this type (D-FRA (v)): each variable-length
    /// component's fixed-run offset and the length, in characters, of its content in <paramref name="current"/>,
    /// the carrier the record's own <c>AsVarImage()</c> composes, whose components are exactly the ones this layout
    /// lists, in the same flattened order. What a WRITE / REWRITE / RELEASE of the record sends beside its
    /// contiguous image. A carrier holding a table of variable-length elements holds the components of the occurrences
    /// it was composed with (<c>AsVarImage(__odo)</c>), so its table describes exactly those: the count a READ finds
    /// again (<see cref="OdoTail.CountFrom"/>).</summary>
    /// <param name="current">The content of the record as the program holds it.</param>
    [GeneratedCodeCallable]
    public RecordExtents ExtentsOf(CobolVarGroup current)
    {
        if (TableIsLastComponent) current = current.SplitTail(FixedAt[^1]);
        var lengths = new int[ElementsHoldComponents ? Math.Min(FixedAt.Length, current.Components.Length) : FixedAt.Length];
        for (int k = 0; k < lengths.Length; k++) lengths[k] = current.Dyn(k).Length;
        return ExtentsFrom(lengths, current.ElementsAt);
    }

    /// <summary>The extent table of a record whose component lengths are already known: one per component of this
    /// layout, the OCCURS DEPENDING table of fixed-image elements last; for a table of variable-length elements, one per
    /// component of the occurrences the record holds (this layout's first <paramref name="lengths"/>.Length). The door
    /// for a record held in a storage cell, which reads each component's length off its own slot rather than off a
    /// composed carrier.</summary>
    /// <param name="lengths">The current length of each component in characters; the table keeps the array.</param>
    /// <exception cref="ArgumentException">More lengths than this layout has components.</exception>
    public RecordExtents ExtentsFrom(int[] lengths) => ExtentsFrom(lengths, null);

    /// <summary><see cref="ExtentsFrom(int[])"/> of a record whose tables' occurrences may hold components (<see cref="RecordExtents.Elements"/>).</summary>
    internal RecordExtents ExtentsFrom(int[] lengths, Func<int, CobolVarGroup[]?>? elements) =>
        lengths.Length == FixedAt.Length ? new(FixedAt, lengths, this) { Elements = elements }
        : lengths.Length < FixedAt.Length ? new(FixedAt[..lengths.Length], lengths, this) { Elements = elements }
        : throw new ArgumentException("an extent table has at most one length per component of its layout", nameof(lengths));

    /// <summary>The fixed form of a variable-length record: the record as a file of fixed-length records holds it
    /// (determination D-FRA (vi)). ISO §2023:13.18.43.4 GR6 makes every record of a Format 1 file the same
    /// size and §2023:9.1.6 makes the record type and size fixed file attributes that every program using the file
    /// shares, so such a file can neither frame its records as variable-length ones nor carry an extent table: a
    /// second program describing the same file as <c>RECORD CONTAINS 20</c> over <c>PIC X(20)</c> must read the
    /// same bytes. A record with variable-length members therefore occupies the one shape every record of the file
    /// shares, each member at the position it has when it holds its maximum size (§2023:8.5.1.10.1, the number
    /// §2023:13.18.43.4 GR8b sums for the record), padded with spaces, and <see cref="Decompose"/> takes each member back at that width and
    /// drops the padding: a space in a fixed-size field is padding, never data.
    /// <para>The padding is the space of the member's own unit (<see cref="NationalImage.SpacesFor"/>, the unit its
    /// layout code names): the space character for an alphanumeric member, the national space (the UTF-16BE pair) for a
    /// national one, whose image is its two bytes a position (DOC-A.1-63). Returns <paramref name="image"/> unchanged
    /// when <paramref name="extents"/> do not describe it (a record sent through another description, a table read
    /// from a frame), there is then no member boundary to pad at.</para>
    /// <para>A table of variable-length elements is padded through the layout at the count the table states
    /// (<see cref="AtCount"/>): the occurrences the record does not hold lie beyond its end, and the file's fixed
    /// length fills them with spaces, which is exactly their fixed form at the maximum, where a READ decomposes
    /// them.</para></summary>
    /// <param name="image">The record's contiguous image (<c>CurrentImage()</c>).</param>
    /// <param name="extents">The table that was sent with it (<see cref="ExtentsOf"/>).</param>
    public string ToFixedForm(string image, RecordExtents? extents) => Recomposed(image, extents, pad: true);

    /// <summary>The contiguous image (§2023:8.5.1.11.2) of a record whose components may fill their largest size (<see cref="RecordExtents.Padded"/>): the padding is left out.
    /// What a LINE SEQUENTIAL file is given, which keeps no extent table to say that the spaces are padding (determination D-FRA (x)).</summary>
    /// <param name="image">The characters of the record.</param>
    /// <param name="extents">The extent table that came with it, or null.</param>
    public string ToContiguous(string image, RecordExtents? extents) => extents is { Padded: true } ? Recomposed(image, extents, pad: false) : image;

    /// <summary>The record <paramref name="image"/> with each component as this layout has it: filled to its largest size (<paramref name="pad"/>) or at the length of its content.
    /// A record <paramref name="extents"/> do not divide into this layout's components is itself.</summary>
    private string Recomposed(string image, RecordExtents? extents, bool pad)
    {
        if (ElementsHoldComponents) return Stated(image, extents)?.Recomposed(image, extents, pad) ?? image;
        if (Recorded(image, extents) is not { } lengths) return image;
        var sb = new System.Text.StringBuilder(image.Length);
        int at = 0, fixedDone = 0;
        for (int k = 0; k < FixedAt.Length; k++)
        {
            int lead = FixedAt[k] - fixedDone, unit = _spaceUnit?[k] ?? 1;
            sb.Append(Slice(image, at, lead));   // the record may end before the component (RecordExtents.Of)
            string content = FittedTo(k, Slice(image, at + lead, lengths[k]), extents!.Padded);
            sb.Append(content);
            at += lead + lengths[k];
            fixedDone = FixedAt[k];
            if (pad) sb.Append(NationalImage.SpacesFor(Math.Max(0, MaxExtent(k) - content.Length), unit));
        }
        sb.Append(Slice(image, at, image.Length - at));
        return sb.ToString();
    }

    /// <summary>What component k of this layout keeps of <paramref name="content"/>, less the padding of a <paramref name="padded"/> one, and cut where the record came from another
    /// description: "If the maximum length is reached, the value is truncated on the right as necessary" (§2023:8.5.1.10.4), its DYNAMIC LENGTH STRUCTURE about what is left.</summary>
    private string FittedTo(int k, string content, bool padded)
    {
        int unit = _spaceUnit?[k] ?? 1;
        if (_structure?[k] is { } structure)
        {
            if (!padded && content.Length <= MaxExtent(k)) return content;
            string data = structure.ContentOf(content);
            return structure.Frame(data[..(int)Math.Min(data.Length, MaxUnits[k] * Unit[k])]);
        }
        if (padded && !(TableIsLastComponent && k == FixedAt.Length - 1)) content = NationalImage.TrimTrailingSpaces(content, unit);
        return content.Length <= MaxExtent(k) ? content : content[..(int)MaxExtent(k)];
    }

    /// <summary>The extent table of <paramref name="record"/>, a record in this layout's fixed form (<see cref="ToFixedForm"/>): each component at its largest size, its
    /// padding included (<see cref="RecordExtents.Padded"/>). What a record read from a file of fixed-length records takes with it when it moves to another file.</summary>
    /// <param name="record">The characters of the record as the file holds them.</param>
    public RecordExtents FixedFormExtents(string record) =>
        new RecordExtents([.. FixedAt], [.. Enumerable.Range(0, FixedAt.Length).Select(k => (int)Math.Min(int.MaxValue, MaxExtent(k)))], this) { Padded = true }.Of(record.Length);

    /// <summary>The extent table the take step (<see cref="Decompose"/> of a record without a table) gives <paramref name="record"/>: what a READ makes of a record of a file that
    /// keeps no table, so that the record is divided the same way wherever it goes next. Null for a table of variable-length elements, whose number of occurrences the
    /// characters do not say.</summary>
    /// <param name="record">The characters of the record as the file holds them.</param>
    internal RecordExtents? TakenExtents(string record)
    {
        if (ElementsHoldComponents) return null;
        var lengths = new int[FixedAt.Length];
        long excess = Math.Max(0, record.Length - FixedTotal);
        for (int k = 0, at = 0, fixedDone = 0; k < lengths.Length; k++)
        {
            at += FixedAt[k] - fixedDone;
            fixedDone = FixedAt[k];
            lengths[k] = Math.Clamp(ComponentTake(k, record, at, ref excess, recorded: null, fixedForm: false, out _), 0, Math.Max(0, record.Length - at));
            at += lengths[k];
        }
        return new RecordExtents([.. FixedAt], lengths, this);
    }

    /// <summary>A record that came without a table and was filled (<see cref="RecordExtents.End"/>) as it was before the fill, without a table: the form each description divides.</summary>
    private static void Unfilled(ref string record, ref RecordExtents? extents)
    {
        if (extents is not { End: { } end }) return;
        record = record[..Math.Min(end, record.Length)];
        extents = null;
    }

    /// <summary>Whether <paramref name="other"/> divides every record as this layout does: the same components, of the same units and largest sizes, at the same places.</summary>
    /// <param name="other">The layout of another record description.</param>
    public bool DividesAs(CobolContiguousLayout other) =>
        FixedAt.AsSpan().SequenceEqual(other.Places.At) && Unit.AsSpan().SequenceEqual(other.Places.Unit)
        && Enumerable.Range(0, FixedAt.Length).All(k => MaxExtent(k) == other.MaxExtent(k));

    /// <summary>Where the components stand in the fixed run, and the unit of each: what <see cref="DividesAs"/> compares.</summary>
    private (int[] At, int[] Unit) Places => (FixedAt, Unit);

    /// <summary>Whether <paramref name="extents"/> divide <paramref name="record"/> into components of this layout (<see cref="RecordExtents.Describes"/>).</summary>
    /// <param name="record">The characters of the record as the file holds them.</param>
    /// <param name="extents">The extent table that came with it, or null.</param>
    public bool Divides(string record, RecordExtents? extents) =>
        ElementsHoldComponents ? Stated(record, extents) is not null : Recorded(record, extents) is not null;

    /// <summary>The record decomposed into its carrier: <see cref="Split"/>'s rule, by the
    /// record's own <paramref name="extents"/> when they describe it (<see cref="RecordExtents.Describes"/>), by the
    /// take step otherwise. <paramref name="fixedForm"/> says the record is the fixed form of a file of
    /// fixed-length records (<see cref="ToFixedForm"/>): the members then take their maximum widths and each drops
    /// the space padding that fills its field.
    /// <para>A table of variable-length elements (determination D-FRA (viii)) is decomposed at the
    /// count the record states: its extent table's (<see cref="StatesCount"/>), or the maximum for the fixed form,
    /// where every occurrence sits at its fixed-form position. Otherwise it is decomposed at <paramref name="count"/>,
    /// the count the READ / RETURN supplies (clamped to the table's bounds; the maximum by default).</para></summary>
    /// <param name="record">The characters of the record as the file holds them.</param>
    /// <param name="extents">The lengths of the record's variable parts as it was sent, or null when they are not
    /// known.</param>
    /// <param name="fixedForm">Whether the record belongs to a file of fixed-length records, so every part takes its maximum
    /// size.</param>
    /// <param name="count">The number of occurrences to assume when the record does not state it.</param>
    [GeneratedCodeCallable]
    public CobolVarGroup Decompose(string record, RecordExtents? extents = null, bool fixedForm = false,
                                   int count = int.MaxValue)
    {
        Unfilled(ref record, ref extents);
        if (ElementsHoldComponents)
            return (Stated(record, extents) ?? AtCount(fixedForm || InFixedForm(extents) ? Odo.Max : count)).Decompose(record, extents, fixedForm);
        var recorded = Recorded(record, extents);
        var carrier = Split(record, recorded, recorded is null ? fixedForm || InFixedForm(extents) : extents!.Padded);
        return TableIsLastComponent ? carrier.JoinTail(FixedAt[^1]) : carrier;
    }

    /// <summary>Does <paramref name="record"/> itself state how many occurrences of the OCCURS DEPENDING table it
    /// holds, so that <see cref="Decompose"/> ignored its <c>count</c>? Always, unless the table's elements are
    /// variable-length groups: the record's length then says nothing, and only its own extent table (when it travelled
    /// and describes the record) or the fixed form of a file of fixed-length records states the count. When it does
    /// not, the READ / RETURN decomposes the record again at the count data-name-1 gives (determination D-FRA
    /// (viii)).</summary>
    /// <param name="record">The characters of the record as the file holds them.</param>
    /// <param name="extents">The lengths of the record's variable parts as it was sent, or null when they are not
    /// known.</param>
    /// <param name="fixedForm">Whether the record belongs to a file of fixed-length records, so every part takes its maximum
    /// size.</param>
    [GeneratedCodeCallable]
    public bool StatesCount(string record, RecordExtents? extents, bool fixedForm) =>
        !ElementsHoldComponents || fixedForm || InFixedForm(extents) || Stated(record, extents) is not null;

    /// <summary>Whether <paramref name="extents"/> say only that the record is in the fixed form (<see cref="RecordExtents.InFixedForm"/>): each description of it finds its components at their largest sizes.</summary>
    private static bool InFixedForm(RecordExtents? extents) => extents is { Padded: true, Count: 0 };

    /// <summary>The character position, in <paramref name="record"/> (the medium image, the record as the file holds
    /// it), of the fixed material at <paramref name="fixedOffset"/> of the fixed run: that offset plus what every
    /// variable-length component preceding it occupies in this record, its recorded extent when
    /// <paramref name="extents"/> describe the record, the take step's share (or its own structure's) otherwise, the
    /// same sources <see cref="Decompose"/> reads through <see cref="ComponentTake"/>, so a key is found
    /// exactly where the decomposition puts it. A component at <c>FixedAt[k] ≤ fixedOffset</c> precedes the
    /// member, a fixed member cannot start where a following component starts, because it occupies at least one
    /// position of the fixed run first.
    /// <para>A table of variable-length elements lays the record out at the count its extent table states, and at the
    /// table's maximum when no table describes it (§2023:13.18.38.4 GR8 b: a receiving group takes its maximum length),
    /// the layout the READ's first decomposition uses (<see cref="Decompose"/>).</para></summary>
    /// <param name="record">The characters of the record as the file holds them.</param>
    /// <param name="fixedOffset">The 0-based position in the fixed run.</param>
    /// <param name="extents">The lengths of the record's variable parts as it was sent, or null when they are not
    /// known.</param>
    public int Position(string record, int fixedOffset, RecordExtents? extents = null)
    {
        Unfilled(ref record, ref extents);
        if (ElementsHoldComponents)
            return (Stated(record, extents) ?? AtCount(Odo.Max)).Position(record, fixedOffset, extents);
        record ??= "";
        var recorded = Recorded(record, extents);
        long excess = Math.Max(0, record.Length - FixedTotal);
        long at = fixedOffset;
        for (int k = 0; k < FixedAt.Length && FixedAt[k] <= fixedOffset; k++)
            at += ComponentTake(k, record, (int)Math.Min(int.MaxValue, at - fixedOffset + FixedAt[k]), ref excess,
                recorded, fixedForm: false, out _);
        return (int)Math.Min(int.MaxValue, at);
    }

    /// <summary>A file record's contiguous image, decomposed: the READ / RETURN half of a variable-length
    /// record (docs/conformance/3 determination D-FRA). A WRITE sends the record "as
    /// though it were in fact contiguous with its neighbors" (ISO §2023:8.5.1.11.2) (the group's <c>CurrentImage()</c>)
    /// so the characters alone carry no marker of where a dynamic member ends. Two sources can say where:
    /// <list type="bullet">
    /// <item><paramref name="recorded"/>, the record's own extent table's lengths (<see cref="RecordExtents"/>,
    /// D-FRA (v)), which the caller passes only after <see cref="RecordExtents.Describes"/> accepted it for this
    /// record and layout: component k takes exactly the characters it had when the record was sent, so the split is
    /// the exact inverse of the composer for every layout, however many components it has. A record sent at a size of its own
    /// keeps them too: cut, its last items are short or empty, and the characters that fill a longer one are past the fixed run and belong to no item;</item>
    /// <item>otherwise the one take step (<see cref="ContiguousTake"/>): walking the components left to right, each
    /// takes as many whole units (one character of a dynamic-length item, one element of a dynamic-capacity table)
    /// as the record holds beyond the fixed material still to come, up to its maximum, and an OCCURS DEPENDING table at the end what is left, exact for a record with one
    /// variable-length member, wherever it sits; with several, the earlier component takes the excess (the
    /// determination's reading for a record that carries no extent table).</item>
    /// </list>
    /// The fixed material then lands at its own positions.
    /// <para><paramref name="padded"/> marks the record as the fixed form a file of fixed-length records holds
    /// (<see cref="ToFixedForm"/>, D-FRA (vi)), read from that file or, as its table says (<see cref="RecordExtents.Padded"/>), carried on from it:
    /// every member filled its field to its maximum, so each is found at that width, and each then drops the space padding.
    /// The spaces at the end of a component of any other record are its content.</para>
    /// <para>The walk reads this layout's own fields: <c>FixedAt</c>[k] is component k's offset in the fixed run (the
    /// §2023:8.5.1.12.3 zero-length accounting <see cref="CobolVarGroup.Fixed"/> uses), <c>Unit</c>[k] its unit width in
    /// characters, <c>MaxUnits</c>[k] its maximum size in units (§2023:8.5.1.10.1's maximum size / the
    /// table's maximum capacity). A record shorter than the fixed run leaves every component empty and the
    /// fixed run short: <c>FromVarImage</c> space-fills it, as §2023:14.9.30.4 GR15 fills a short line. A recorded
    /// component longer than the receiving item's maximum is carried whole here and truncated on the right by
    /// the item's own receiving store (§2023:8.5.1.10.4, "If the maximum length is reached, the value is truncated on
    /// the right as necessary").</para>
    /// <para><c>_spaceUnit</c>[k] is the image characters of one position of component k's space: one for an
    /// alphanumeric item (and every component when null), two for a national item, whose space is the national space the
    /// fixed form pads it with (<see cref="NationalImage.SpacesFor"/>) and drops (<see cref="NationalImage.TrimTrailingSpaces"/>).</para></summary>
    private CobolVarGroup Split(string record, IReadOnlyList<int>? recorded, bool padded)
    {
        var dyn = new VarComponent[FixedAt.Length];
        var fixedRun = new System.Text.StringBuilder(FixedTotal);
        long excess = Math.Max(0, record.Length - FixedTotal);
        int pos = 0, fpos = 0;
        for (int k = 0; k < dyn.Length; k++)
        {
            int lead = FixedAt[k] - fpos;
            fixedRun.Append(Slice(record, pos, lead));
            pos += lead;
            fpos = FixedAt[k];
            int take = ComponentTake(k, record, pos, ref excess, recorded, padded, out string? data);
            string content = data ?? Slice(record, pos, take);
            pos += take;
            // The fixed form (D-FRA (vi); CobolContiguousLayout.ToFixedForm): the member filled its whole field, and
            // a space in a fixed-size field is padding, never data. ISO's own LINE SEQUENTIAL record does the same
            // (§2023:14.9.51.4 GR21, spaces to the right of the rightmost non-space are not transferred). A component
            // of a file record is a dynamic-length elementary item or the OCCURS DEPENDING table (rejoined to the fixed
            // run afterwards), never a dynamic-capacity table, which "may be defined in any place, other than the file
            // section" (§2023:8.5.1.9.1 SR3), COBOL1526, so the trim never meets a dynamic-capacity table whose
            // blank elements are data; `padded` is true of a file record and nothing else. A structured
            // component (§2023:12.3.7.4 GR18/GR19) is never trimmed: its length field or delimiter says where its data ends,
            // so a trailing space is data, not padding (`data` is non-null for it).
            int position = _spaceUnit?[k] ?? 1;
            if (recorded is not null) content = content[..^(content.Length % position)];   // a record that ends inside a national position holds none of it
            dyn[k] = padded && data is null ? NationalImage.TrimTrailingSpaces(content, position) : content;
        }
        fixedRun.Append(Slice(record, pos, FixedTotal - fpos));
        return new CobolVarGroup(fixedRun.ToString(), dyn);
    }

    /// <summary>The one step of the record walk: how many characters component
    /// <paramref name="k"/> occupies in <paramref name="record"/> at <paramref name="pos"/>, and, for a component
    /// laid out by a DYNAMIC LENGTH STRUCTURE (<see cref="_structure"/>[k], §2023:12.3.7.4 GR18/GR19), its DATA in
    /// <paramref name="data"/> (null for a plain component, whose data is the characters). Three sources, in order:
    /// the record's own extent table (<paramref name="recorded"/>); for a structured component in the fixed form of a
    /// fixed-length file, its whole maximum extent; for one with no table, the structure itself
    /// (<see cref="CobolDynStructure.TakeAt"/>); and for a plain component with no table the take step
    /// (<see cref="ContiguousTake"/>), which leaves the later structured components their minimum (their length field
    /// and delimiter) so the earlier plain one cannot swallow them. <see cref="Split"/> and
    /// <see cref="Position"/> both walk with it, so a key located after a dynamic member lands
    /// exactly where the decomposition puts that member's end. <paramref name="excess"/> is the record's length beyond
    /// its fixed run, less what earlier components took; this charges it.</summary>
    private int ComponentTake(int k, string record, int pos, ref long excess, IReadOnlyList<int>? recorded,
        bool fixedForm, out string? data)
    {
        data = null;
        int unit = Unit[k];
        long maxUnits = MaxUnits[k];
        var st = _structure?[k];
        int take;
        if (recorded is not null)
        {
            take = recorded[k];
            if (st is not null) data = st.ContentOf(Slice(record, pos, take));
        }
        else if (st is not null)
        {
            if (fixedForm)
            {
                take = (int)Math.Min(int.MaxValue, st.Overhead + (unit <= 0 ? 0 : maxUnits * unit));
                data = st.ContentOf(Slice(record, pos, take));
                take = Math.Min(take, Math.Max(0, record.Length - pos));
            }
            else take = st.TakeAt(record, pos, out data);
            excess -= take;
        }
        else
        {
            long later = 0;
            if (_structure is not null)
                for (int j = k + 1; j < _structure.Length; j++) later += _structure[j]?.Overhead ?? 0;
            long available = Math.Max(0, excess - later);
            // The OCCURS DEPENDING table ends the record (§2023:13.18.38.3 SR22), so what is left is its own to the last character, a part of an occurrence included.
            take = TableIsLastComponent && k == FixedAt.Length - 1 ? (int)Math.Min(available, maxUnits * unit) : ContiguousTake(ref available, unit, maxUnits);
            excess -= take;
        }
        return take;
    }

    /// <summary>The one take step of a contiguous record image: how many characters the
    /// next variable-length component takes, whole units of <paramref name="unit"/> characters, as many as the
    /// remaining <paramref name="excess"/> (the record's length beyond its fixed run, less what earlier components
    /// took) holds, up to <paramref name="maxUnits"/>, charged to <paramref name="excess"/>.
    /// <see cref="ComponentTake"/> asks it for a plain component.</summary>
    private static int ContiguousTake(ref long excess, int unit, long maxUnits)
    {
        long units = unit <= 0 ? 0 : Math.Min(excess / unit, maxUnits);
        int take = (int)(units * unit);
        excess -= take;
        return take;
    }

    private static string Slice(string s, int at, int length) =>
        at >= s.Length || length <= 0 ? "" : s.Substring(at, Math.Min(length, s.Length - at));

    /// <summary>The recorded component lengths, when <paramref name="extents"/> is this record's table under this
    /// layout; null otherwise: the one place the §2023:8.5.1.12.2 correspondence test is asked.</summary>
    private IReadOnlyList<int>? Recorded(string? record, RecordExtents? extents) =>
        extents is not null && extents.Describes(record?.Length ?? 0, FixedAt, Unit) ? extents.Lengths : null;
}
