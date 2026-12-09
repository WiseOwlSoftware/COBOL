// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>⛔ THE IDENTITY OF ONE EXTERNAL DATA ITEM AS A VALUE WHOSE PARTS STAY APART (kb/Work PB5888 review R1-1): the
/// external record it lies in (<see cref="Record"/>, the record's externalized name, which an <c>AS literal-1</c> makes ANY
/// character-string, periods included), and the storage it occupies in the record (<see cref="Offset"/>, <see cref="Width"/>). ⛔ NO OCCURRENCE IS PART OF IT
/// (kb/Work PB6860): the offset already places the occurrence a COBOL-2002 integer-literal subscript selects, so the item <c>FS-T(2)</c> and
/// a plain <c>FS2</c> at the same characters are one external data item, as PB6771's storage identity says, and a part that restated the
/// subscript would only make them compare unequal. Two items are the same corresponding
/// external data item iff these values are equal, part by part (record equality). ⛔ NO NAME BELOW THE RECORD IS PART OF IT
/// (kb/Work PB6771): "References to an external object from different programs using separate descriptions of the object are
/// always to the same object" (§1985:II.6.2.2.2) and the entries under an external record agree only in the record-name and the size
/// (§1985:X.4.5.4 GR2), so an item another program calls by another name, or reaches through a REDEFINES of the record, is the same
/// external data item when it occupies the same characters. While the identity was one dotted string, the record <c>AS "A.B.C"</c>
/// and item C of the record <c>AS "A.B"</c> both spelled <c>A.B.C@0:4</c>, and two RELATIVE KEY items in two records were taken for one.
/// <para><see cref="Key"/> is the value's encoding for a carrier that holds a string (the run-time descriptor <c>OoEmitter</c>
/// emits, the PADDING segment of <c>FileEntryIdentity</c>): each name is written with its length before it, so the encoding is
/// injective and string equality of two keys is equality of the values; no separator inside a name can move a boundary.</para></summary>
public readonly record struct ExternalDataItemIdentity(string Record, int? Offset, int Width)
{
    /// <summary>The injective encoding: <c>&lt;length&gt;:&lt;record&gt;|&lt;offset or ?&gt;|&lt;width&gt;</c>.
    /// The offset and width are digits, so only the length-prefixed record name holds free text.</summary>
    public string Key =>
        string.Create(CultureInfo.InvariantCulture,
            $"{Record.Length}:{Record}|{(Offset is { } o ? o.ToString(CultureInfo.InvariantCulture) : "?")}|{Width}");
}
