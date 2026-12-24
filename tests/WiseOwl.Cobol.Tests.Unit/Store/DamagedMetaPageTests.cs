// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>⛔ A DAMAGED META PAGE NEVER OPENS AN OLDER STORE (kb/Work PB9214; docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.6
/// R6 step 1, <see cref="MetaSlots"/>): one of the three meta pages may be lost with nothing lost, and two unreadable are
/// §2023:9.1.13.6 GR1's '30', <i>"A permanent error exists and no further information is available concerning the
/// input-output operation"</i> — never the older slot's state, which for a file loaded and closed once is the EMPTY store. The
/// interrupted writes that leave a meta page torn are <see cref="PagedFileCrashMatrixTests"/>'.</summary>
public class DamagedMetaPageTests
{
    private const uint Page = PageHeader.PageSize;

    /// <summary>A store of <paramref name="generations"/> committed states: 0 is created and never written, 1 loaded and closed
    /// once, each further one opened I-O, given one record more and closed. The slot the newest state is in alternates.</summary>
    private static (byte[] Bytes, string Records) Generations(int generations)
    {
        var medium = StoreKit.NewStore().Medium;
        if (generations > 0) medium = StoreKit.ClosedStore("1=one", "2=two");
        for (int g = 2; g <= generations; g++)
        {
            var (_, status, store) = StoreKit.OpenAs(medium, "G" + g);
            Assert.Equal(StoreStatus.Ok, status);
            Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, g + 1, "r" + g));
            Assert.Equal(StoreStatus.Ok, store!.Close());
        }
        var (_, opened, reader) = StoreKit.OpenAs(medium, "R", writable: false);
        Assert.Equal(StoreStatus.Ok, opened);
        return (medium.Contents(), StoreKit.Show(reader!));
    }

    /// <summary>The state an OPEN finds, "30" when it is refused; <see cref="MetaPage.Describes"/> agrees with it.</summary>
    private static string Opened(byte[] bytes, bool writable)
    {
        var medium = MemoryPageMedium.Holding(bytes);
        var (_, status, store) = StoreKit.OpenAs(medium, "X", writable);
        var described = MetaPage.Describes(new MemoryStream(bytes), out _);
        Assert.Equal(status == StoreStatus.Ok ? StoreFormat.Described : StoreFormat.Damaged, described);
        return status == StoreStatus.Ok ? StoreKit.Show(store!) : "30";
    }

    public static TheoryData<int, bool> States()
    {
        var data = new TheoryData<int, bool>();
        foreach (int generations in new[] { 0, 1, 2, 3, 4 })
            foreach (bool writable in new[] { false, true })
                data.Add(generations, writable);
        return data;
    }

    /// <summary>Any ONE meta page damaged — one byte of its header, of its meta, of its unused tail, a 512-byte block, or the whole
    /// page zeroed — leaves every record of the last CLOSE, whatever slot it is in, and a writable OPEN repairs the page.</summary>
    [Theory]
    [MemberData(nameof(States))]
    public void One_damaged_meta_page_loses_nothing(int generations, bool writable)
    {
        var (good, records) = Generations(generations);
        for (uint p = 0; p < MetaPage.MetaPages; p++)
            foreach (var (name, damage) in Damages())
            {
                var bytes = (byte[])good.Clone();
                damage(bytes.AsSpan((int)(p * Page), (int)Page));
                Assert.True(records == Opened(bytes, writable), $"generation {generations}, page {p}, {name}: {Opened(bytes, writable)}");
                if (!writable) continue;
                // The OPEN I-O's fence and the next CLOSE write the page again: every page then reads, and the record added is there.
                var medium = MemoryPageMedium.Holding(bytes);
                var (_, _, store) = StoreKit.OpenAs(medium, "X");
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, 90, "added"));
                Assert.Equal(StoreStatus.Ok, store!.Close());
                Assert.Equal(records + "90=added;", Opened(medium.Contents(), writable: false));
                var (a, b, work) = StoreKit.MetasAt(medium, medium.LastSeq);
                Assert.True(a is not null && b is not null && work is not null, $"generation {generations}, page {p}, {name}: not repaired");
                StoreKit.AssertR1(medium);
            }
    }

    /// <summary>Any TWO meta pages damaged are '30' and the file is not touched: the state that remains may be an older one.</summary>
    [Theory]
    [MemberData(nameof(States))]
    public void Two_damaged_meta_pages_are_30_and_the_file_is_untouched(int generations, bool writable)
    {
        var (good, _) = Generations(generations);
        for (uint kept = 0; kept < MetaPage.MetaPages; kept++)
        {
            var bytes = (byte[])good.Clone();
            for (uint p = 0; p < MetaPage.MetaPages; p++)
                if (p != kept) bytes[p * Page + 100] ^= 0x10;
            Assert.True("30" == Opened(bytes, writable), $"generation {generations}, page {kept} kept: {Opened(bytes, writable)}");
            var medium = MemoryPageMedium.Holding(bytes);
            StoreKit.OpenAs(medium, "X", writable);
            Assert.True(bytes.AsSpan().SequenceEqual(medium.Contents()), "a refused OPEN wrote");
        }
    }

    /// <summary>The newest slot's write LOST by the medium, so the slot validates with its previous content: page 2 says a newer
    /// state was committed, and the older one is not opened.</summary>
    [Theory]
    [InlineData(1, 1u)]
    [InlineData(2, 0u)]
    [InlineData(3, 1u)]
    [InlineData(4, 0u)]
    public void A_slot_whose_last_write_was_lost_does_not_open_the_older_store(int generations, uint newest)
    {
        var (good, records) = Generations(generations);
        // The slots alternate by the promotions made: the newest slot's previous content is the one its page had when it was
        // last not the newest.
        var older = Generations(generations - 1).Bytes;
        var before = MetaSlots.Of([older[..(int)Page], older[(int)Page..(int)(2 * Page)], older[(int)(2 * Page)..(int)(3 * Page)]]);
        Assert.NotNull(newest == MetaPage.SlotA ? before.A : before.B);
        older.AsSpan((int)(newest * Page), (int)Page).CopyTo(good.AsSpan((int)(newest * Page)));
        foreach (bool writable in new[] { false, true }) Assert.Equal(records, Opened(good, writable));
    }

    /// <summary>All three damaged: '30' while one still says it is a store; all three zeroed say nothing, and the file is no store
    /// this build can interpret (§2023:9.1.13.6 GR7's '39', DOC-A.1-129).</summary>
    [Fact]
    public void Three_damaged_meta_pages_are_30_and_three_zeroed_are_no_store()
    {
        var (bytes, _) = Generations(1);
        for (uint p = 0; p < MetaPage.MetaPages; p++) bytes[p * Page + 100] ^= 0x10;
        Assert.Equal("30", Opened(bytes, writable: true));
        bytes.AsSpan(0, (int)(MetaPage.MetaPages * Page)).Clear();
        Assert.Equal(StoreFormat.Foreign, MetaPage.Describes(new MemoryStream(bytes), out _));
        Assert.Equal(StoreStatus.PermanentError, StoreKit.OpenAs(MemoryPageMedium.Holding(bytes), "X").Status);
    }

    /// <summary>The newest slot lost AND a page the work state needs lost: the ledger of the state that stands in does not verify,
    /// and the older slot is not taken for it ('30').</summary>
    [Fact]
    public void A_lost_slot_whose_stand_in_does_not_verify_is_30_not_the_older_store()
    {
        var (good, records) = Generations(1);
        var newest = MetaSlots.Of([good[..(int)Page], good[(int)Page..(int)(2 * Page)], good[(int)(2 * Page)..(int)(3 * Page)]]);
        Assert.Equal(MetaPage.SlotB, MetaPage.Committed(newest.A, newest.B)!.Value.Slot);
        Assert.False(newest.Work!.LedgerRoot.IsNone);
        good[MetaPage.SlotB * Page + 4000] ^= 0x01;
        Assert.Equal(records, Opened(good, writable: true));
        good[newest.Work.LedgerRoot.Page * Page + 60] ^= 0x01;
        var medium = MemoryPageMedium.Holding(good);
        Assert.Equal(StoreStatus.PermanentError, StoreKit.OpenAs(medium, "X").Status);
        Assert.True(good.AsSpan().SequenceEqual(medium.Contents()), "a refused OPEN wrote");
    }

    /// <summary>Every BIT of the meta pages of a file loaded and closed once, one at a time through a step that visits every
    /// byte: the state is the last CLOSE's.</summary>
    [Fact]
    public void Every_byte_of_every_meta_page_of_a_file_closed_once_may_be_damaged()
    {
        var (good, records) = Generations(1);
        for (int at = 0; at < MetaPage.MetaPages * Page; at++)
        {
            good[at] ^= (byte)(1 << (at % 8));
            Assert.True(records == Opened(good, writable: false), $"byte {at}");
            good[at] ^= (byte)(1 << (at % 8));
        }
    }

    /// <summary>A file whose run unit completed statements and never closed it: page 2 alone names them. A damaged slot loses nothing; a
    /// damaged page 2 is '30' and the file is untouched, whatever the statement was, because its pages are still in the file above the
    /// committed state. With no statement completed since the OPEN's fence page 2 names nothing of its own.</summary>
    [Theory]
    [InlineData(0, false)]
    [InlineData(1, false)]
    [InlineData(1, true)]
    [InlineData(40, false)]
    [InlineData(40, true)]
    public void A_damaged_page_2_of_a_file_never_closed_is_30_when_it_named_records(int statements, bool deletes)
    {
        foreach (int generations in new[] { 0, 1, 2, 3 })
        {
            var medium = MemoryPageMedium.Holding(Generations(generations).Bytes);
            var (_, status, store) = StoreKit.OpenAs(medium, "D");
            Assert.Equal(StoreStatus.Ok, status);
            for (int i = 0; i < statements; i++)
            {
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, 100 + i, "d" + i));
                if (deletes) Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store!, 100 + i));
            }
            string records = StoreKit.Show(store!);
            var good = medium.Contents();
            for (uint p = 0; p < MetaPage.MetaPages; p++)
                foreach (var (name, damage) in Damages())
                    foreach (bool writable in new[] { false, true })
                    {
                        var bytes = (byte[])good.Clone();
                        damage(bytes.AsSpan((int)(p * Page), (int)Page));
                        string expected = p == MetaPage.WorkSlot && statements > 0 ? "30" : records;
                        Assert.True(expected == Opened(bytes, writable), $"generation {generations}, page {p}, {name}, writable {writable}: {Opened(bytes, writable)}");
                    }
        }
    }

    /// <summary>A file cut short at any length never opens as a store of fewer records: it is refused, or a READ meets the missing page. Only
    /// the file of no bytes is an empty one (<see cref="StoreFormat.Empty"/>).</summary>
    [Fact]
    public void A_file_cut_short_never_opens_with_fewer_records()
    {
        foreach (int generations in new[] { 0, 1, 2, 3 })
        {
            var (good, records) = Generations(generations);
            for (int length = 1; length < good.Length; length += length % 512 is 511 or 0 ? 1 : length < 600 ? 7 : 511 - length % 512)
                foreach (bool writable in new[] { false, true })
                {
                    var medium = MemoryPageMedium.Holding(good[..length]);
                    var (_, status, store) = StoreKit.OpenAs(medium, "X", writable);
                    string found = status == StoreStatus.Ok ? StoreKit.Show(store!) : "30";
                    Assert.True(found is "30" or "TORN" || found == records, $"generation {generations}, {length} bytes: {found}");
                    if (length <= Page) Assert.Equal("30", found);
                }
        }
    }

    private delegate void Damage(Span<byte> page);

    private static IEnumerable<(string Name, Damage Apply)> Damages() =>
    [
        ("the kind byte", static p => p[0] ^= 0x04),
        ("the checksum", static p => p[5] ^= 0x80),
        ("the generation", static p => p[52] ^= 0x01),
        ("a root", static p => p[84] ^= 0x01),
        ("an unused zero byte", static p => p[4000] ^= 0x01),
        ("a 512-byte block", static p => p.Slice(512, 512).Fill(0xFF)),
        ("the whole page zeroed", static p => p.Clear()),
    ];
}
