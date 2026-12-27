// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE EXTENT TABLE of a variable-length record (docs/CONFORMANCE.md §3 determination D-FRA (v)).
/// A record with dynamic-length members on BOTH sides of a fixed member — or side by side — is sent as its contiguous
/// image (ISO §2023:8.5.1.11.2), and no split of the characters alone recovers it: <c>"AA" "KEY" "CCCC"</c> and
/// <c>"AAKEY" "CCC" "C"</c> are the same characters. The table travels beside the record, and these pin the four
/// things it owes: the decomposition is the exact inverse of the composer for every layout; a key the members
/// precede is found where the decomposition puts it; a table that does not describe the record received (another
/// layout under §2023:8.5.1.12.2, or a member the record does not hold) is ignored in favour of the take step; and both
/// physical shapes of the framing carry it without it entering the record.
/// </summary>
public sealed class RecordExtentsTests
{
    // A dynamic (max 5) · KY X(3) · C dynamic (max 5) · FILLER X(2): fixed run 5, A at 0, C at 3.
    private static readonly CobolContiguousLayout BothSides = new(5, [0, 3], [1, 1], [5L, 5L]);

    private const string Written = "AA" + "KEY" + "CCCC" + "  ";

    [Fact]
    public void TheTakeStep_CannotInvert_MembersOnBothSides()
    {
        // The measured defect: without the table the earlier member takes the excess and KY reads C's characters.
        var v = BothSides.Decompose(Written);
        Assert.Equal("AAKEY", v.Dyn(0));
        Assert.Equal("CCC  ", v.Fixed);
    }

    [Fact]
    public void TheRecordsOwnTable_RestoresEveryMember()
    {
        var extents = BothSides.ExtentsOf(new CobolVarGroup("KEY  ", ["AA", "CCCC"]));
        var v = BothSides.Decompose(Written, extents);
        Assert.Equal("AA", v.Dyn(0));
        Assert.Equal("CCCC", v.Dyn(1));
        Assert.Equal("KEY  ", v.Fixed);
    }

    [Fact]
    public void AdjacentMembers_RoundTrip()
    {
        // K X(1) · A dynamic · B dynamic: both components at fixed offset 1 — the take step gives A everything.
        var layout = new CobolContiguousLayout(1, [1, 1], [1, 1], [10L, 10L]);
        var extents = new RecordExtents([1, 1], [2, 2]);
        var v = layout.Decompose("K" + "AB" + "CD", extents);
        Assert.Equal("AB", v.Dyn(0));
        Assert.Equal("CD", v.Dyn(1));
        Assert.Equal("ABCD", layout.Decompose("K" + "AB" + "CD").Dyn(0));
    }

    [Fact]
    public void AKey_IsFound_WhereTheDecompositionPutsIt()
    {
        var extents = new RecordExtents([0, 3], [2, 4]);
        int at = BothSides.Position(Written, 0, extents);
        Assert.Equal(2, at);
        Assert.Equal("KEY", Written.Substring(at, 3));
        Assert.NotEqual(2, BothSides.Position(Written, 0));   // the take step's answer, which the table corrects
    }

    [Fact]
    public void ATableForAnotherLayout_DoesNotDescribeTheRecord()
    {
        // §2023:8.5.1.12.2: components correspond only at the same fixed-run positions.
        var other = new RecordExtents([0, 2], [2, 4]);
        Assert.False(other.Describes(Written.Length, [0, 3], [1, 1]));
        Assert.Equal("AAKEY", BothSides.Decompose(Written, other).Dyn(0));   // the take step
    }

    [Fact]
    public void ATableForOtherCharacters_DoesNotDescribeTheRecord()
    {
        // The second member ends at the ninth character: a record of eight does not hold it.
        var extents = new RecordExtents([0, 3], [2, 4]);
        Assert.False(extents.Describes(8, [0, 3], [1, 1]));
        Assert.True(extents.Describes(9, [0, 3], [1, 1]));
        Assert.Equal("AAK", BothSides.Decompose("AAKEYCCC", extents).Dyn(0));   // the take step
    }

    /// <summary>§2023:13.18.43.4 GR13a: the number of bytes of the record is the DEPENDING ON item's, so a record can end before the last item of its description or after it. The table
    /// is that of the characters the record holds, and every member they reach is read back as it was written.</summary>
    [Theory]
    [InlineData(13, 2, 4, "KEY  ")]    // two characters of fill, which belong to no member
    [InlineData(11, 2, 4, "KEY  ")]
    [InlineData(9, 2, 4, "KEY")]       // ends with the second member
    [InlineData(7, 2, 2, "KEY")]       // ends inside it
    [InlineData(5, 2, 0, "KEY")]
    [InlineData(4, 2, 0, "KE")]
    [InlineData(1, 1, 0, "")]          // ends inside the first member
    [InlineData(0, 0, 0, "")]
    public void ARecordOfAnotherSize_HasTheTableOfTheCharactersItHolds(int size, int first, int second, string kept)
    {
        string record = Written.PadRight(13)[..size];
        var framed = RecordArea.Framed(record, Written, BothSides.ExtentsOf(new CobolVarGroup("KEY  ", ["AA", "CCCC"])));
        Assert.Equal([first, second], framed.Extents!.Lengths);
        var read = BothSides.Decompose(record, framed.Extents);
        Assert.Equal("AA"[..first], read.Dyn(0));
        Assert.Equal("CCCC"[..second], read.Dyn(1));
        Assert.Equal(kept, read.Fixed);
    }

    [Theory]
    [InlineData("1abcyz", "abcy", "1z")]    // four characters for the item, and the one that is left begins an occurrence
    [InlineData("1abcyzw", "abcy", "1zw")]
    [InlineData("1ab", "ab", "1")]
    public void ALine_IsDividedToItsLastCharacter(string line, string item, string rest)
    {
        // Determination D-FRA (x): the record a READ delivers is the line, divided. 05 N PIC 9. 05 D PIC X DYNAMIC LENGTH LIMIT 4. 05 T PIC X(2) OCCURS 1 TO 3 DEPENDING ON N.
        var layout = new CobolContiguousLayout(1, [1, 1], [1, 2], [4L, 3L], Odo: new OdoTail(2, 3));
        var read = layout.Decompose(line);
        Assert.Equal(item, read.Dyn(0));
        Assert.Equal(rest, read.Fixed);
    }

    [Fact]
    public void ARecordThatEndsInsideANationalPosition_HasNoneOfIt()
    {
        var layout = new CobolContiguousLayout(1, [1], [2], [5L], [CobolDynStructure.PlainCode(2)]);
        string image = "K" + NationalImage.Bytes("AB");
        var extents = new RecordExtents([1], [4]).Of(4);
        Assert.Equal([3], extents.Lengths);
        Assert.Equal(NationalImage.Bytes("A"), layout.Decompose(image[..4], extents).Dyn(0));
    }

    [Fact]
    public void AVoidTable_CorrespondsToNoLayout()
    {
        var voided = RecordFraming.VoidExtents(2);
        Assert.False(voided.Describes(Written.Length, [0, 3], [1, 1]));
    }

    /// <summary>A keyed store engine's leaf value carries the record's table outside the record: the value round-trips
    /// the characters and the table, and a record sent without a table comes back without one.</summary>
    [Fact]
    public void TheStoreValue_CarriesTheTable_OutsideTheRecord()
    {
        var extents = new RecordExtents([0, 3], [2, 4]);
        var back = RecordFraming.DecodeFrame(RecordFraming.EncodeFrame(new StoredFrame(Written, extents), 0, null), 0, null);
        Assert.Equal(Written, back!.Value.Image);
        Assert.Equal([2, 4], back.Value.Extents!.Lengths);
        Assert.Equal([0, 3], back.Value.Extents!.FixedAt);
        var plain = RecordFraming.DecodeFrame(RecordFraming.EncodeFrame(new StoredFrame("PLAIN", null), 0, null), 0, null);
        Assert.Equal("PLAIN", plain!.Value.Image);
        Assert.Null(plain.Value.Extents);
    }

    [Fact]
    public void TheStreamFraming_CarriesTheTable_AndTheFrameWalkSkipsIt()
    {
        var extents = new RecordExtents([0, 3], [2, 4]);
        using var medium = new MemoryStream();
        WriteStreamFrame(medium, Written, extents);
        WriteStreamFrame(medium, "PLAIN", null);
        long headBytes = 4 + 4 + (8 * 2);   // length word, table count, two (offset, length) components

        medium.Position = 0;
        var walk = new RecordFraming.StreamMedium(medium);
        Assert.True(RecordFraming.ReadStreamFrame(ref walk, out FrameHead first));
        Assert.Equal(Written.Length, first.PayloadLength);
        Assert.Equal(headBytes, first.HeadBytes);
        Assert.Equal([2, 4], first.Extents!.Lengths);
        Assert.Equal([0, 3], first.Extents!.FixedAt);
        Assert.Equal(Written, Encoding.Latin1.GetString(medium.GetBuffer(), (int)headBytes, Written.Length));
        Assert.True(RecordFraming.ReadStreamFrame(ref walk, out FrameHead second));
        Assert.Equal(5, second.PayloadLength);
        Assert.Null(second.Extents);
        Assert.False(RecordFraming.ReadStreamFrame(ref walk, out _));

        Assert.Equal([0L, headBytes + Written.Length], FrameDecoderDriftTests.IndexedStarts(medium));
        Assert.Equal(2, RecordFraming.CountFrames(medium));
    }

    /// <summary>One stream-level frame as the sequential connector writes it: the one encoder's head, then the
    /// payload's Latin-1 bytes.</summary>
    private static void WriteStreamFrame(Stream medium, string payload, RecordExtents? extents)
    {
        var head = new byte[RecordFraming.FrameHeadBytes(extents, ordinalSlots: 0)];
        RecordFraming.EncodeFrameHead(head, payload.Length, extents, []);
        medium.Write(head);
        medium.Write(Encoding.Latin1.GetBytes(payload));
    }
}
