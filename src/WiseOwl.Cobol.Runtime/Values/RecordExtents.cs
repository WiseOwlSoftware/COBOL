// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>
/// The extent table of one variable-length RECORD, where each of its variable-length components ended when the
/// record was sent (docs/conformance/3 determination D-FRA (v)).
/// <para>A WRITE / REWRITE / RELEASE sends a variable-length group record as its contiguous image (ISO
/// §2023:8.5.1.11.2), and that image carries no marker of where a dynamic member ends: with two or more variable-length
/// components no split of the characters alone can recover the record the program wrote (<c>"AA" "KEY" "CCCC"</c>
/// and <c>"AAKEY" "CCC" "C"</c> are the same characters). The table is the implementor information §2023:9.1.7.2 admits
/// "on the physical storage medium" beside the record, it travels with the record through every file
/// organization that frames its records and through the sort store, and §2023:12.4.5.11.4 GR1 keeps it out of the
/// record area and the record size: the record is still exactly the contiguous image.</para>
/// <para>Component <c>k</c> is described by <see cref="FixedAt"/>[k], its offset in the record's fixed run, the
/// §2023:8.5.1.12.3 zero-length accounting, and <see cref="Lengths"/>[k], its current length in characters.
/// <see cref="CobolContiguousLayout.Decompose"/> honours the table only for a receiving
/// record whose components correspond to it (§2023:8.5.1.12.2, "Two dynamic-length elementary items correspond if they
/// start at the same relative byte positions within their groups"); any other record is split by the D-FRA take step.</para>
/// <para>A record sent at another size than its description's (§2023:13.18.43.4 GR13a) has the table of the characters it holds:
/// <see cref="Of"/> cuts the components with a record cut on the right, and the characters that fill a longer one follow the
/// last item of the description and belong to no component.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class RecordExtents
{
    /// <summary>A table of <paramref name="fixedAt"/>.Length components. The arrays are owned by the table from
    /// here on. <paramref name="layout"/> is the record type's layout, which a table a PROGRAM built (the sending
    /// side of a WRITE, <see cref="CobolContiguousLayout.ExtentsOf"/>) carries so a file of fixed-length records can
    /// ask for the record's fixed form (<see cref="CobolContiguousLayout.ToFixedForm"/>); a table read back from a
    /// frame has none, because a frame records only where each component ended.</summary>
    /// <param name="fixedAt">The 0-based position of each component in the fixed run.</param>
    /// <param name="lengths">The current length of each component in characters.</param>
    /// <param name="layout">The layout of the record's type, or null for a table read back from a file.</param>
    /// <exception cref="ArgumentException">The arrays differ in length, or a length is negative.</exception>
    public RecordExtents(int[] fixedAt, int[] lengths, CobolContiguousLayout? layout = null)
    {
        ArgumentNullException.ThrowIfNull(fixedAt);
        ArgumentNullException.ThrowIfNull(lengths);
        if (fixedAt.Length != lengths.Length)
            throw new ArgumentException("an extent table needs one length per component offset", nameof(lengths));
        foreach (int n in lengths)
            if (n < 0) throw new ArgumentException("a component length is never negative", nameof(lengths));
        FixedAt = fixedAt;
        Lengths = lengths;
        Layout = layout;
    }

    /// <summary>The layout of the record type this table was built over, or null for a table read from a frame
    /// (see the constructor).</summary>
    public CobolContiguousLayout? Layout { get; }

    /// <summary>The medium image of the record this table was built over (<see cref="CobolContiguousLayout.MediumImage"/>):
    /// <paramref name="image"/> (the contiguous <c>CurrentImage</c>) with each component a
    /// DYNAMIC LENGTH STRUCTURE lays out framed by its length field and delimiter (ISO §2023:12.3.7.4 GR18, GR19), which is
    /// what a WRITE / REWRITE / RELEASE hands the file or sort store. A table with no layout, or whose layout has no
    /// structured component, answers the image itself.</summary>
    /// <param name="image">The characters of the record as the program holds them.</param>
    [GeneratedCodeCallable]
    public string MediumImage(string image) => Layout is { HasStructure: true } layout ? layout.MediumImage(image, this) : image;

    /// <summary>The table of that medium image (<see cref="CobolContiguousLayout.MediumExtents"/>): each structured
    /// component's length widened by its length field and delimiter; this table itself when nothing is structured.</summary>
    [GeneratedCodeCallable]
    public RecordExtents Medium() => Layout is { HasStructure: true } layout ? layout.MediumExtents(this) : this;

    /// <summary>The occurrences of component k when it is a table whose occurrences hold components of their own (<see cref="CobolVarGroup.ElementsAt"/>), which the lengths do not
    /// place. Known of the table a program built over such a record, a FROM operand's (§2023:8.5.1.9.1 SR3 keeps a dynamic-capacity table out of a file's own records).</summary>
    internal Func<int, CobolVarGroup[]?>? Elements { get; init; }

    /// <summary>Every component fills its largest size, and the spaces at its end are padding: the table of a record in the fixed form of a file of fixed-length records
    /// (<see cref="CobolContiguousLayout.FixedFormExtents"/>, determination D-FRA (vi)). A record keeps the size it was read with on its way through a SORT or MERGE
    /// (§2023:14.9.40.4 GR12 b, GR15 b), so its padding travels with it and the item that receives a component drops it.</summary>
    public bool Padded { get; init; }

    /// <summary>The table of a record in the fixed form of a file whose record descriptions divide it differently: which of them it was written by is not known, so it names no
    /// component, and each description that receives the record finds its own at their largest sizes.</summary>
    internal static RecordExtents InFixedForm { get; } = new([], []) { Padded = true };

    /// <summary>Where a record that came without a table ends, when a transfer filled it to the width of the file it moves to; null for a table that places its components. The fill
    /// begins "with the first character position after the last character in the record" (§2023:14.9.40.4 GR7, §2023:14.9.24.4 GR2), so it belongs to no component, and
    /// each description that receives the record divides the characters before it.</summary>
    internal int? End { get; init; }

    /// <summary>The table of a record of <paramref name="size"/> characters that came without one and is filled past them (<see cref="End"/>).</summary>
    internal static RecordExtents EndingAt(int size) => new([], []) { End = size };

    /// <summary>Component k's offset in the record's fixed run.</summary>
    public IReadOnlyList<int> FixedAt { get; }

    /// <summary>Component k's current length in characters.</summary>
    public IReadOnlyList<int> Lengths { get; }

    /// <summary>How many variable-length components the table describes.</summary>
    public int Count => FixedAt.Count;

    /// <summary>The characters component <paramref name="k"/> occupies in the record: its length, or, for a table whose occurrences hold components
    /// (<see cref="Elements"/>), the sizes of its occurrences.</summary>
    /// <param name="k">The 0-based index of the component.</param>
    internal int SizeOf(int k) => SizeOf(Lengths[k], Elements?.Invoke(k));

    /// <summary>The characters of a component whose own content has <paramref name="content"/> of them, or whose content is that of <paramref name="occurrences"/>.</summary>
    internal static int SizeOf(int content, CobolVarGroup[]? occurrences) =>
        occurrences is null ? content : occurrences.Sum(o => o.Fixed.Length + o.Components.Sum(c => SizeOf(c.Content.Length, c.Elements)));

    /// <summary>The table of the first <paramref name="size"/> characters of the record this table describes: a component the cut falls in ends there, and one
    /// that starts past it is empty. This table itself when the record ends no component sooner.</summary>
    /// <param name="size">The number of characters the record is cut to; a record longer than the description has no more in any component.</param>
    internal RecordExtents Of(int size)
    {
        var lengths = new int[Count];
        bool same = true;
        long at = 0;   // the characters of the components before this one
        for (int k = 0; k < lengths.Length; k++)
        {
            lengths[k] = (int)Math.Clamp(size - (FixedAt[k] + at), 0, SizeOf(k));
            same &= lengths[k] == Lengths[k];
            at += lengths[k];
        }
        return same ? this : new RecordExtents([.. FixedAt], lengths, Layout) { Padded = Padded, End = End };
    }

    /// <summary>Does this table describe a record of <paramref name="recordLength"/> characters whose components sit at <paramref name="fixedAt"/> of its fixed
    /// run in <paramref name="unit"/>-character units: the §2023:8.5.1.12.2 correspondence (the same components at the same positions of the fixed run, whole units
    /// of each), and every component within the record? The record may end before the last item of the description, and then inside a unit of the component it ends in,
    /// or after it (<see cref="Of"/>).</summary>
    /// <param name="recordLength">The length of the record in characters.</param>
    /// <param name="fixedAt">The 0-based position of each component in the fixed run.</param>
    /// <param name="unit">The number of characters the length of each component is a multiple of.</param>
    public bool Describes(int recordLength, IReadOnlyList<int> fixedAt, IReadOnlyList<int> unit)
    {
        if (fixedAt.Count != Count) return false;
        long before = 0;
        for (int k = 0; k < Count; k++)
        {
            if (FixedAt[k] != fixedAt[k]) return false;
            if (Lengths[k] == 0) continue;
            before += Lengths[k];
            long end = FixedAt[k] + before;
            if (end > recordLength) return false;
            if (unit[k] <= 0 || Lengths[k] % unit[k] != 0 && end != recordLength) return false;
        }
        return true;
    }
}
