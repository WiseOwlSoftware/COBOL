// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// <see cref="TransferRecord.Released"/> is the logical record a WRITE, REWRITE or RELEASE releases
/// at its released length (§2023:13.18.43.4 GR13): a DEPENDING ON item's content cuts the record-area image
/// (GR13 a), otherwise the record is its own size (GR13 b)/c)) and the image is the record. A length past the image
/// releases the image (a record cannot be longer than the area it came from) and never invents characters.
/// Its extent table is cut with it, so an item of varying length the record ends in has the characters that are left of it.
/// </summary>
public sealed class ReleasedRecordTests
{
    [Theory]
    [InlineData("ABCDEFGH", 3, "ABC")]      // GR13 a): the DEPENDING ON item says 3
    [InlineData("ABCDEFGH", 8, "ABCDEFGH")] // equal: the record is the image
    [InlineData("ABCDEFGH", 0, "")]         // a zero-length record
    [InlineData("ABCDEFGH", -1, "ABCDEFGH")] // no DEPENDING ON: GR13 b)/c), the record's own size
    [InlineData("ABCDEFGH", 12, "ABCDEFGH")] // past the image: the image, never a pad
    public void Released_IsTheImageCutToGr13sLength(string image, int length, string expected) =>
        Assert.Equal(expected, TransferRecord.Undivided(image).Released(length).Image);

    /// <summary>A record of two items of varying length, after 3 fixed bytes and after 1 more, that holds "ab" and "cdef": cut to 8 bytes, the second keeps "cd".</summary>
    [Theory]
    [InlineData(-1, "001ab-cdef", new[] { 2, 4 })]
    [InlineData(8, "001ab-cd", new[] { 2, 2 })]
    [InlineData(6, "001ab-", new[] { 2, 0 })]
    [InlineData(4, "001a", new[] { 1, 0 })]
    public void Released_CutsTheExtentTableWithTheRecord(int length, string expected, int[] lengths)
    {
        var released = new TransferRecord("001ab-cdef", new RecordExtents([3, 4], [2, 4])).Released(length);
        Assert.Equal(expected, released.Image);
        Assert.Equal(lengths, released.Extents!.Lengths);
    }
}
