// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>⛔ A DAMAGED META PAGE NEVER OPENS AN OLDER STORE (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.6, <see cref="MetaSlots"/>): one of the two meta pages may be
/// lost with nothing lost, because the log behind the other leads to every statement, and two unreadable are
/// §2023:9.1.13.6 GR1's '30', <i>"A permanent error exists and no further information is available concerning the
/// input-output operation"</i>. The interrupted writes that leave a meta page torn are <see cref="StatementStoreTests"/>'.</summary>
public class DamagedMetaPageTests
{
    private const uint Page = PageHeader.PageSize;

    /// <summary>A store of <paramref name="closes"/> CLOSEs: 0 is created and never written, 1 loaded and closed
    /// once, each further one opened I-O, given one record more and closed. The slot the newest meta is in alternates.</summary>
    private static (byte[] Bytes, string Records) Closed(int closes)
    {
        var medium = StoreKit.NewStore().Medium;
        if (closes > 0) medium = StoreKit.ClosedStore("1=one", "2=two");
        for (int g = 2; g <= closes; g++)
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

    /// <summary>The records an OPEN finds, "30" when it is refused; <see cref="MetaPage.Describes"/> agrees with it.</summary>
    private static string Opened(byte[] bytes, bool writable)
    {
        var medium = MemoryPageMedium.Holding(bytes);
        var (_, status, store) = StoreKit.OpenAs(medium, "X", writable);
        var described = MetaPage.Describes(new MemoryStream(bytes), out _);
        Assert.Equal(status == StoreStatus.Ok ? StoreFormat.Described : StoreFormat.Damaged, described);
        if (status != StoreStatus.Ok) Assert.True(bytes.AsSpan().SequenceEqual(medium.Contents()), "a refused OPEN wrote");
        return status == StoreStatus.Ok ? StoreKit.Show(store!) : "30";
    }

    /// <summary>Any ONE of the two metas damaged — one byte of its header, of its fields, of its unused tail, a 512-byte block, or the whole
    /// page zeroed — leaves every record of the last CLOSE, whatever slot the newest is in: the other meta leads through the log to the same records. A writable OPEN and its
    /// CLOSE write a new meta over the damaged one.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    [InlineData(4)]
    public void One_damaged_meta_page_loses_nothing(int closes)
    {
        var (good, records) = Closed(closes);
        for (uint p = 0; p < MetaPage.MetaPages; p++)
            foreach (var (name, damage) in Damages())
            {
                var bytes = (byte[])good.Clone();
                damage(bytes.AsSpan((int)(p * Page), (int)Page));
                Assert.True(records == Opened(bytes, writable: false), $"{closes} closes, page {p}, {name}: {Opened(bytes, writable: false)}");
                Assert.True(records == Opened(bytes, writable: true), $"{closes} closes, page {p}, {name}, I-O: {Opened(bytes, writable: true)}");
                var medium = MemoryPageMedium.Holding(bytes);
                var (_, _, store) = StoreKit.OpenAs(medium, "X");
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, 90, "added"));
                Assert.Equal(StoreStatus.Ok, store!.Close());
                Assert.Equal(records + "90=added;", Opened(medium.Contents(), writable: false));
                for (uint slot = 0; slot < MetaPage.MetaPages; slot++)
                    Assert.True(StoreKit.MetaAt(medium, slot, medium.LastSeq) is not null, $"{closes} closes, page {p}, {name}: page {slot} is not repaired");
            }
    }

    /// <summary>Every byte of the two metas of a file loaded and closed once, one at a time, one bit of each: the records are the last CLOSE's.</summary>
    [Fact]
    public void Every_byte_of_either_meta_page_of_a_file_closed_once_may_be_damaged()
    {
        var (good, records) = Closed(1);
        for (int at = 0; at < MetaPage.MetaPages * Page; at++)
        {
            good[at] ^= (byte)(1 << (at % 8));
            Assert.True(records == Opened(good, writable: false), $"byte {at}");
            good[at] ^= (byte)(1 << (at % 8));
        }
    }

    /// <summary>Both metas damaged is '30' while a byte still says it is a store, and the file is not touched: nothing says what of it is whole. Both zeroed, it is
    /// what a power failure leaves of a store that was never durable: in a file of whole pages an empty file (<see cref="MetaSlots.WasNeverMade"/>), in any other no store
    /// (§2023:14.9.27.4 GR10's '39').</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    public void Two_damaged_meta_pages_are_30_and_two_zeroed_are_a_store_never_made(int closes)
    {
        var (bytes, _) = Closed(closes);
        for (uint p = 0; p < MetaPage.MetaPages; p++) bytes[p * Page + 100] ^= 0x10;
        Assert.Equal("30", Opened(bytes, writable: false));
        Assert.Equal("30", Opened(bytes, writable: true));
        bytes.AsSpan(0, (int)(MetaPage.MetaPages * Page)).Clear();
        Assert.Equal(StoreFormat.Empty, MetaPage.Describes(new MemoryStream(bytes), out _));
        Assert.Equal(StoreFormat.Foreign, MetaPage.Describes(new MemoryStream([.. bytes, 1]), out _));
        Assert.Equal(StoreStatus.PermanentError, StoreKit.OpenAs(MemoryPageMedium.Holding(bytes), "X").Status);
    }

    /// <summary>A store that was created and never written has one meta. Damaged, it is '30' to every OPEN: nothing tells it from a store whose
    /// two metas are gone.</summary>
    [Fact]
    public void The_one_meta_page_of_a_store_never_written_damaged_is_30()
    {
        var (good, _) = Closed(0);
        foreach (var (_, damage) in Damages().Where(d => !d.Name.Contains("zeroed")))
        {
            var bytes = (byte[])good.Clone();
            damage(bytes.AsSpan(0, (int)Page));
            var (_, status, store) = StoreKit.OpenAs(MemoryPageMedium.Holding(bytes), "X", writable: false);
            Assert.True(status == StoreStatus.PermanentError || StoreKit.Show(store!) == "", $"{status}");
        }
    }

    /// <summary>A file whose run unit completed statements and never closed it: the log behind the metas has them. Either meta damaged loses none of them.</summary>
    [Theory]
    [InlineData(1, false)]
    [InlineData(1, true)]
    [InlineData(40, false)]
    [InlineData(40, true)]
    public void A_damaged_meta_page_of_a_file_never_closed_loses_no_statement(int statements, bool deletes)
    {
        foreach (int closes in new[] { 1, 2, 3 })
        {
            var medium = MemoryPageMedium.Holding(Closed(closes).Bytes);
            var (_, status, store) = StoreKit.OpenAs(medium, "D");
            Assert.Equal(StoreStatus.Ok, status);
            for (int i = 0; i < statements; i++)
            {
                Assert.Equal(StoreStatus.Ok, StoreKit.Put(store!, 100 + i, "d" + i));
                if (deletes && i % 2 == 0) Assert.Equal(StoreStatus.Ok, StoreKit.Delete(store!, 100 + i));
            }
            string records = StoreKit.Show(store!);
            var good = medium.Contents();
            for (uint p = 0; p < MetaPage.MetaPages; p++)
                foreach (var (name, damage) in Damages())
                    foreach (bool writable in new[] { false, true })
                    {
                        var bytes = (byte[])good.Clone();
                        damage(bytes.AsSpan((int)(p * Page), (int)Page));
                        Assert.True(records == Opened(bytes, writable), $"{closes} closes, page {p}, {name}, writable {writable}: {Opened(bytes, writable)}");
                    }
        }
    }

    /// <summary>A file cut short at any length never opens as a store of fewer records: it is refused, or a READ meets the missing page. Only
    /// the file of no bytes is an empty one (<see cref="StoreFormat.Empty"/>).</summary>
    [Fact]
    public void A_file_cut_short_never_opens_with_fewer_records()
    {
        foreach (int closes in new[] { 0, 1, 2, 3 })
        {
            var (good, records) = Closed(closes);
            for (int length = 1; length < good.Length; length += length % 512 is 511 or 0 ? 1 : length < 600 ? 7 : 511 - length % 512)
                foreach (bool writable in new[] { false, true })
                {
                    var medium = MemoryPageMedium.Holding(good[..length]);
                    var (_, status, store) = StoreKit.OpenAs(medium, "X", writable);
                    string found = status == StoreStatus.Ok ? StoreKit.Show(store!) : "30";
                    Assert.True(found is "30" or "TORN" || found == records, $"{closes} closes, {length} bytes: {found}");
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
