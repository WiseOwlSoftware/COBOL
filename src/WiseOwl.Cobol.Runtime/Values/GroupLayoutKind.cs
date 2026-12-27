// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>
/// The kind of one triple of a group's §2023:8.5.1.12 layout: a flat sequence of
/// <c>(kind, chars, elementChars)</c> triples in character positions, left to right, that <see cref="GroupCompatibility.Layout"/>
/// derives from the group's atoms (REDEFINES subtrees dropped, scalar subordinate groups flattened, a table kept whole,
/// consecutive fixed material merged). It answers the storage question (<see cref="GroupCompatibility.LaysOver"/>: can
/// this description be laid over that area) and words a message (<see cref="GroupCompatibility.Describe"/>); the
/// correspondence of a pair is the atoms' (<see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally)"/>, <see cref="VarGroupConversion"/>), which
/// carry every table's element layout.
/// </summary>
internal enum GroupLayoutKind
{
    /// <summary>Fixed material (bytes that are neither a table nor dynamic).</summary>
    Fixed = 0,

    /// <summary>A table with a fixed number of occurrences; chars = its whole width.</summary>
    Table = 1,

    /// <summary>An OCCURS DEPENDING table; chars = its maximum width (§2023:13.18.38.3 SR22 makes it the last atom, so its
    /// current extent is "the rest of the image").</summary>
    OdoTable = 2,

    /// <summary>A dynamic-capacity table (§2023:8.5.1.9); chars = one element's width.</summary>
    DynamicTable = 3,

    /// <summary>A dynamic-length elementary item (§2023:8.5.1.10); chars = 0.</summary>
    DynamicLength = 4,
}
