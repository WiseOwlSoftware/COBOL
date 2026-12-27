// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// One record on its way between a record area, a file and the sort store: its characters, and how they divide into the items
/// of a record that holds items of varying length (docs/conformance/3 determination D-FRA (v)).
/// <para>The two never travel apart. The contiguous image of such a record (ISO §2023:8.5.1.11.2) does not say where an item
/// ends, so a record handed on without its division would be divided by a guess, and a key behind an item of varying length
/// would be read from the wrong characters. Every entry that takes a record from the program or hands one to it therefore takes
/// or returns this type, and a record without a division says so (<see cref="Undivided"/>).</para>
/// </summary>
/// <param name="Image">The characters of the record.</param>
/// <param name="Extents">The extent table of the record, or null for a record without items of varying length and for one whose
/// file keeps no table.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct TransferRecord([property: GeneratedCodeCallable] string Image, [property: GeneratedCodeCallable] RecordExtents? Extents)
{
    /// <summary>A record that has no items of varying length, or whose division is not known.</summary>
    /// <param name="image">The characters of the record.</param>
    [GeneratedCodeCallable]
    public static TransferRecord Undivided(string image) => new(image, null);

    /// <summary>The logical record a WRITE, REWRITE or RELEASE releases, at its released length, which the rule "also available as
    /// a record of other files referenced in the same SAME RECORD AREA clause" makes available in the other records of the area
    /// (§2023:14.9.51.4 GR4, §2023:14.9.35.4 GR6, §2023:14.9.32.4 GR3): cut to the length a DEPENDING ON item names
    /// (§2023:13.18.43.4 GR13 a), with the table of the characters it still holds. A record cannot be longer than the area it was
    /// released from, so a length past the image releases the image.</summary>
    /// <param name="length">The record's length in bytes, or below 0 when no DEPENDING ON item gives it.</param>
    [GeneratedCodeCallable]
    public TransferRecord Released(int length) => length < 0 || length >= Image.Length ? this : new(Image[..length], Extents?.Of(length));
}
