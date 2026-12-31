// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ THE ENGINE'S SECOND CLIENT: THE MESSAGE STORE IS A KIND OF PAGED STORE, AND ITS STATEMENT LANDS THROUGH THE SAME CORE AS
/// A KEYED FILE'S (docs/rearchitecture/DESIGN-communication-facility.md §8; DESIGN-runtime-library.md 2.2.1.19).
/// The meta page's organization byte is the store's <see cref="StoreKind"/>: <c>R</c> and <c>I</c> for the files of
/// ISO/IEC 1989:2023 §2023:9.1.6's organizations and <c>M</c> for the message store, which records no fixed file attributes.
/// §2023:14.9.27.4 GR10 makes a physical file whose attributes conflict with the description a conflict at OPEN, so a COBOL OPEN of
/// an <c>M</c> store answers '39' (<see cref="StoreFormat.Message"/>), and the engine refuses a store of the other family
/// rather than misread it. A statement of the message store is one record of its log like any other, and after a refusal the store says whether the statement is in the log.
/// </summary>
public sealed class StoreKindTests
{
    private static readonly StoreOrders Order = StoreOrders.Messages;

    /// <summary>A fresh medium holding a new empty MESSAGE store, created through unit A's handle.</summary>
    private static (MemoryPageMedium Medium, MemoryPageMedium.Handle Handle, PagedFile Store) NewMessageStore()
    {
        var medium = new MemoryPageMedium();
        var handle = medium.Open("A");
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(handle, StoreKind.Message, coherent: true, Order, out var store, out _));
        return (medium, handle, store!);
    }

    /// <summary>One statement of a client with no transaction.</summary>
    private static StoreStatus Statement(PagedFile store, int id, string text) => StoreKit.Put(store, id, text);

    /// <summary>Reseal <paramref name="page"/> after a test changed bytes inside it.</summary>
    private static byte[] Resealed(byte[] page)
    {
        PageHeader.Seal(page);
        return page;
    }

    [Fact]
    public void The_message_store_writes_M_F_zero_sizes_and_no_keys_at_the_offsets_a_files_meta_page_uses()
    {
        var (medium, _, file) = NewMessageStore();
        Assert.Equal(StoreStatus.Ok, file.MakeCheckpoint());   // the creation writes one meta, the first checkpoint the other
        for (uint p = 0; p < MetaPage.MetaPages; p++)
        {
            var page = medium.Snapshot(p);
            Assert.Equal((byte)'M', page[40]);                        // the organization byte
            Assert.Equal((byte)'F', page[41]);                        // the record-type byte
            Assert.Equal(0, BinaryPrimitives.ReadInt32LittleEndian(page.AsSpan(42)));   // the minimum record size
            Assert.Equal(0, BinaryPrimitives.ReadInt32LittleEndian(page.AsSpan(46)));   // the maximum record size
            Assert.Equal(0, BinaryPrimitives.ReadUInt16LittleEndian(page.AsSpan(50)));  // the key count
            Assert.True(page.AsSpan(MetaPage.KeysOffset).IndexOfAnyExcept((byte)0) < 0, "no key descriptor and no alternate root");
            var decoded = MetaPage.Decode(page, p)!;
            Assert.True(decoded.Kind.IsMessage);
            Assert.Empty(decoded.AlternateRoots);
            Assert.Null(decoded.Kind.File);
        }
    }

    [Fact]
    public void A_file_store_keeps_its_organization_bytes()
    {
        var (medium, _, _) = StoreKit.NewStore();
        Assert.Equal((byte)'R', medium.Snapshot(MetaPage.SlotA)[40]);
        Assert.False(MetaPage.Decode(medium.Snapshot(MetaPage.SlotA), MetaPage.SlotA)!.Kind.IsMessage);
        var indexed = new MemoryPageMedium();
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(indexed.Open("A"), StoreKind.Of(StoreKit.TwoKeyIndexed), true, Order, out _, out _));
        Assert.Equal((byte)'I', indexed.Snapshot(MetaPage.SlotA)[40]);
    }

    [Theory]
    [InlineData(41, (byte)'V')]   // a varying record type
    [InlineData(42, (byte)1)]     // a minimum record size
    [InlineData(46, (byte)1)]     // a maximum record size
    [InlineData(50, (byte)1)]     // a key count
    public void An_M_slot_whose_file_fields_are_not_the_message_stores_does_not_validate(int offset, byte value)
    {
        var (medium, _, file) = NewMessageStore();
        var page = medium.Snapshot(MetaPage.SlotA);
        Assert.NotNull(MetaPage.Decode(page, MetaPage.SlotA));
        page[offset] = value;
        Assert.Null(MetaPage.Decode(Resealed(page), MetaPage.SlotA));
    }

    [Fact]
    public void An_unknown_organization_byte_is_still_no_slot()
    {
        var (medium, _, _) = NewMessageStore();
        var page = medium.Snapshot(MetaPage.SlotA);
        page[40] = (byte)'X';
        Assert.Null(MetaPage.Decode(Resealed(page), MetaPage.SlotA));
    }

    [Fact]
    public void A_store_kind_and_a_message_meta_format_without_throwing()
    {
        // A record's synthesized ToString reads every public property: the message store's kind must not throw there.
        Assert.False(string.IsNullOrEmpty(StoreKind.Message.ToString()));
        var (_, _, store) = NewMessageStore();
        Assert.False(string.IsNullOrEmpty(store.Meta.ToString()));
        Assert.Throws<InvalidOperationException>(() => StoreKind.Message.RequireAttributes());
    }

    [Fact]
    public void A_message_store_is_a_Message_format_to_a_COBOL_OPEN_and_a_keyed_store_is_Described()
    {
        string dir = ScratchDirectory.Create("pb4734-store-kind");
        try
        {
            string message = Path.Combine(dir, "mcs.store"), keyed = Path.Combine(dir, "keyed.dat");
            File.WriteAllBytes(message, NewMessageStore().Medium.Contents());
            File.WriteAllBytes(keyed, StoreKit.NewStore().Medium.Contents());
            Assert.Equal(StoreFormat.Message, StoreKit.DescribesAt(message, out var none));
            Assert.Null(none);
            Assert.Equal(StoreFormat.Described, StoreKit.DescribesAt(keyed, out var recorded));
            Assert.False(recorded!.Conflicts(StoreKit.Relative));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void Open_adopts_a_store_of_its_own_family_and_refuses_the_other_one_writing_nothing()
    {
        var (messages, _, _) = NewMessageStore();
        var keyed = StoreKit.ClosedStore("1=one");
        foreach (bool writable in new[] { false, true })
        {
            Assert.Equal(StoreStatus.Ok, PagedFile.Open(messages.Open("B"), writable, true, Order, out var adopted, messageStore: true));
            Assert.True(adopted!.Meta.Kind.IsMessage);
            Assert.Equal(StoreStatus.Ok, PagedFile.Open(keyed.Open("B"), writable, true, Order, out var file));
            Assert.False(file!.Meta.Kind.IsMessage);
            // The other family: '30' (the MCS answers it with 92 until `cobol mcs reset`), and nothing is written.
            long beforeRefusals = messages.LastSeq + keyed.LastSeq;
            Assert.Equal(StoreStatus.PermanentError, PagedFile.Open(messages.Open("C"), writable, true, Order, out var misread));
            Assert.Null(misread);
            Assert.Equal(StoreStatus.PermanentError, PagedFile.Open(keyed.Open("C"), writable, true, Order, out misread, messageStore: true));
            Assert.Null(misread);
            Assert.Equal(beforeRefusals, messages.LastSeq + keyed.LastSeq);
        }
    }

    /// <summary>A message store does its statements as a file does: a refusal at any operation leaves the messages as they were and the next statement goes on, whether the host
    /// took the bytes before it refused or not. A record that arrived although the host said no is a statement: every other run unit would read it.</summary>
    [Fact]
    public void A_refused_statement_leaves_the_messages_as_they_were_unless_its_record_arrived()
    {
        foreach (bool tookIt in new[] { false, true })
        {
            var medium = new MemoryPageMedium();
            var host = new RefusingLog(medium.Open("A")) { TakesIt = tookIt };
            Assert.Equal(StoreStatus.Ok, PagedFile.Create(host, StoreKind.Message, true, Order, out var store, out _));
            Assert.Equal(StoreStatus.Ok, Statement(store!, 1, "one"));
            host.Armed = true;
            Assert.Equal(tookIt ? StoreStatus.Ok : StoreStatus.PermanentError, Statement(store!, 2, "two"));
            Assert.True(host.Refused);
            host.Armed = false;
            Assert.False(store!.IsStatementInDoubt);
            string expected = tookIt ? "1=one;2=two;" : "1=one;";
            Assert.Equal(expected, StoreKit.Show(store));
            Assert.Equal(StoreStatus.Ok, PagedFile.Open(medium.Open("B"), writable: false, coherent: true, Order, out var reopened, messageStore: true));
            Assert.Equal(expected, StoreKit.Show(reopened!));
            Assert.Equal(StoreStatus.Ok, Statement(store, 3, "three"));
            Assert.Equal(expected + "3=three;", StoreKit.Show(store));
        }
    }

    /// <summary>Neither the write of the record nor the read that asks whether it arrived is answered: the store is lost and says that the statement is in doubt, and the next
    /// OPEN finds it exactly when the bytes are there.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_statement_nobody_can_tell_about_is_in_doubt_and_the_next_open_finds_it_when_it_arrived(bool tookIt)
    {
        var medium = new MemoryPageMedium();
        var host = new RefusingLog(medium.Open("A")) { TakesIt = tookIt, RefusesReads = true };
        Assert.Equal(StoreStatus.Ok, PagedFile.Create(host, StoreKind.Message, true, Order, out var store, out _));
        Assert.Equal(StoreStatus.Ok, Statement(store!, 1, "one"));
        host.Armed = true;
        Assert.Equal(StoreStatus.PermanentError, Statement(store!, 2, "two"));
        host.Armed = false;
        Assert.True(store!.IsStatementInDoubt);
        Assert.True(store.IsLost);
        Assert.Equal(StoreStatus.PermanentError, Statement(store, 3, "three"));
        Assert.Equal(StoreStatus.Ok, PagedFile.Open(medium.Open("B"), writable: false, coherent: true, Order, out var reopened, messageStore: true));
        Assert.Equal(tookIt ? "1=one;2=two;" : "1=one;", StoreKit.Show(reopened!));
    }

    /// <summary>The first write of the log while <see cref="Armed"/> is refused, before or after the medium took its bytes; with <see cref="RefusesReads"/>
    /// every read of the log behind it is refused as well.</summary>
    private sealed class RefusingLog(IPageMedium inner) : IPageMedium
    {
        public bool Armed { get; set; }
        public bool TakesIt { get; init; }
        public bool RefusesReads { get; init; }
        public bool Refused { get; private set; }
        public long Length => inner.Length;
        public void Read(uint page, Span<byte> destination) => inner.Read(page, destination);
        public void Write(uint page, ReadOnlySpan<byte> source) => inner.Write(page, source);
        public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => inner.WriteRun(first, pages);
        public void Allocate(long length) => inner.Allocate(length);

        /// <summary>None: the log is written, so that this medium sees every record.</summary>
        public ILogView? Map(long offset, int length, int? storedFrom) => null;
        public void Sync() => inner.Sync();
        public void SetLength(long bytes) => inner.SetLength(bytes);

        public void ReadAt(long offset, Span<byte> destination)
        {
            if (Armed && Refused && RefusesReads) throw new IOException("refused");
            inner.ReadAt(offset, destination);
        }

        public void WriteAt(long offset, ReadOnlySpan<byte> source)
        {
            bool refuse = Armed && !Refused;
            if (!refuse || TakesIt) inner.WriteAt(offset, source);
            if (!refuse) return;
            Refused = true;
            throw new IOException("refused");
        }
    }
}
